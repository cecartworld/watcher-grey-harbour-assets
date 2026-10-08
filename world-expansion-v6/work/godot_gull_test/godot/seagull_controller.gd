extends Node3D
class_name SeagullController
## Grey Harbour v6 seagull. Random, data-driven state machine; one per gull, created by GullManager (gull_manager.gd)
## from gull_spots.json - either taken over from a passing gulls.gd flock (take_over) or spawned standalone (spawn).
## Child 0 must be an instance of seagull_v6.glb (forward = -Z, feet at origin) with an AnimationPlayer holding
## Flap, Glide, Land, IdleLook, Hop, PeckEat, TakeOff.
##
## Air:    FLY_THROUGH (a sky path, optionally reversed) -> CIRCLE (laps round a sky circle) -> APPROACH a landing spot -> LAND
## Ground: IDLE_LOOK <-> WALK (wander) ; food within notice radius -> WALK_TO_FOOD -> PECK (2-3 loops) -> eat -> IDLE_LOOK
##         -> TAKEOFF when ground time is used up, or at once when the player comes within flee_radius (FLEE)
## Exit:   off along a path to a spawn point -> GONE (hidden) -> manager respawns it later.

signal state_changed(gull: Node3D, old_state: String, new_state: String)
signal food_eaten(gull: Node3D, food_id: String)
signal fled(gull: Node3D, player_distance: float)
## v6.1: emitted once when the landing glide ends and the gull stands on its spot (LAND -> IDLE_LOOK)
signal landed(gull: Node3D, spot_id: String, spot_kind: String)

enum S { GONE, FLY_THROUGH, CIRCLE, APPROACH, LAND, IDLE_LOOK, WALK, WALK_TO_FOOD, PECK, TAKEOFF, FLEE }
const NAMES := ["GONE", "FLY_THROUGH", "CIRCLE", "APPROACH", "LAND", "IDLE_LOOK", "WALK", "WALK_TO_FOOD", "PECK", "TAKEOFF", "FLEE"]
const LOOPS := ["Flap", "Glide", "IdleLook", "Hop", "PeckEat"]
const LAND_LEN := 0.833
const TAKEOFF_LEN := 0.75
const PECK_LEN := 1.5
const BEAK_REACH := 0.27     # metres from the origin to where the peck meets the ground

@export var flee_radius := 3.0
@export var food_notice_radius := 5.0
@export var fly_speed := 7.5
@export var glide_speed := 8.5
@export var walk_speed := 0.45
@export var turn_rate_deg := 110.0
@export var anim_blend := 0.18
@export var max_bank_deg := 28.0
@export var avoid_obstacles := true      ## look-ahead ray (manager.probe_ahead) - climbs over roofs / cliffs
@export var min_flight_y := -1.3        ## stay above the water (y -1.7) except while landing

var free_when_gone := false               ## taken-over gulls are freed when they leave; standalone ones respawn

var manager: Node = null
var model: Node3D
var anim: AnimationPlayer
var rng := RandomNumberGenerator.new()
var state: int = S.GONE
var state_t := 0.0
var heading := Vector3.FORWARD
var speed := 0.0
var path: Array = []
var path_i := 0
var path_then := "exit"          # what to do at the end of a path: exit | circle | approach
var circ: Dictionary = {}
var circ_ang := 0.0
var circ_left := 0.0
var circ_dir := 1.0
var circ_h := 10.0
var spot: Dictionary = {}
var ground_time := 0.0
var ground_budget := 10.0
var idle_left := 3.0
var walk_target := Vector3.ZERO
var turn_to := Vector3.ZERO
var food_id := ""
var pecks_left := 0
var seg_from := Vector3.ZERO
var seg_to := Vector3.ZERO
var flap_left := 0.0
var flapping := true
var bank := 0.0
var cur_anim := ""
var stats := {"time_in": {}, "transitions": 0, "anims": {}, "eaten": 0, "fled": 0, "landed": 0, "flee_dist": []}


func setup(mgr: Node, seed_value: int) -> void:
	manager = mgr
	rng.seed = seed_value
	var p: Dictionary = mgr.params
	flee_radius = float(p.get("flee_radius", flee_radius))
	food_notice_radius = float(p.get("food_notice_radius", food_notice_radius))
	walk_speed = float(p.get("walk_speed", walk_speed))
	fly_speed = float(p.get("fly_speed", fly_speed))
	glide_speed = float(p.get("glide_speed", glide_speed))
	turn_rate_deg = float(p.get("turn_rate_deg", turn_rate_deg))


func _ready() -> void:
	model = get_child(0) as Node3D
	anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim:
		for n in LOOPS:
			if anim.has_animation(n):
				anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	visible = false


# ---------------------------------------------------------------- helpers
func _rr(a: Array) -> float:
	return rng.randf_range(float(a[0]), float(a[1]))


func _play(n: String, speed_scale := 1.0) -> void:
	if anim == null or not anim.has_animation(n):
		return
	if n != cur_anim or not anim.is_playing():
		anim.play(n, anim_blend, speed_scale)
		cur_anim = n
		stats.anims[n] = int(stats.anims.get(n, 0)) + 1
	else:
		anim.speed_scale = speed_scale


func _set_state(s: int) -> void:
	if s == state:
		return
	var old: String = NAMES[state]
	state = s
	state_t = 0.0
	stats.transitions += 1
	state_changed.emit(self, old, NAMES[s])


func is_grounded() -> bool:
	return state in [S.IDLE_LOOK, S.WALK, S.WALK_TO_FOOD, S.PECK, S.LAND]


func state_name() -> String:
	return NAMES[state]


func _v(a) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _face_flat(dir: Vector3, dt: float, rate_deg := 260.0) -> void:
	dir.y = 0.0
	if dir.length() < 1e-4:
		return
	var h := Vector3(heading.x, 0.0, heading.z)
	if h.length() < 1e-4:
		h = dir
	heading = h.normalized().slerp(dir.normalized(), clampf(deg_to_rad(rate_deg) * dt / maxf(h.normalized().angle_to(dir.normalized()), 1e-3), 0.0, 1.0))
	_orient(0.0, true)


func _orient(bank_rad: float, flat: bool) -> void:
	var f := heading
	if flat:
		f.y = 0.0
	if f.length() < 1e-4:
		return
	basis = Basis.looking_at(f.normalized(), Vector3.UP)
	if model:
		model.rotation = Vector3(0.0, 0.0, bank_rad)


func _steer(target: Vector3, spd: float, dt: float) -> float:
	## fly toward target with a limited turn rate; returns the remaining distance
	var to := target - global_position
	var d := to.length()
	if d < 1e-3:
		return 0.0
	var want := to / d
	# look ahead along the heading; climb and turn away from anything solid (needs colliders, optional)
	var probe: Dictionary = manager.probe_ahead(global_position, heading, maxf(7.0, spd * 1.2)) if avoid_obstacles else {}
	var turn_mul := 1.0
	if not probe.is_empty() and d > 3.0:
		var n: Vector3 = probe.normal
		want = (want + Vector3.UP * 1.6 + Vector3(n.x, 0.0, n.z) * 0.8).normalized()
		turn_mul = 2.0
		stats.avoid = int(stats.get("avoid", 0)) + 1
	if d < 3.0:
		turn_mul *= 1.0 + 4.0 * (1.0 - d / 3.0)   # tighten up close to a waypoint so it can't orbit it
	var ang := heading.angle_to(want)
	var max_a := deg_to_rad(turn_rate_deg) * dt * turn_mul
	var old_h := heading
	heading = want if ang <= max_a else heading.slerp(want, max_a / ang).normalized()
	# bank into the turn (signed yaw rate)
	var yaw_rate := old_h.cross(heading).y / maxf(dt, 1e-4)
	bank = lerpf(bank, clampf(yaw_rate * 0.5, -1.0, 1.0) * deg_to_rad(max_bank_deg), clampf(dt * 3.0, 0.0, 1.0))
	global_position += heading * spd * dt
	if global_position.y < min_flight_y:
		global_position.y = min_flight_y
		if heading.y < 0.0:
			heading = Vector3(heading.x, 0.0, heading.z).normalized()
	_orient(bank, false)
	# flap when climbing or when the flap timer says so, otherwise glide
	flap_left -= dt
	if flap_left <= 0.0:
		flapping = not flapping
		flap_left = rng.randf_range(1.2, 3.0) if flapping else rng.randf_range(1.5, 4.5)
	_play("Flap" if (flapping or heading.y > 0.12) else "Glide", 1.0 if spd < 8.0 else 1.15)
	return d


# ---------------------------------------------------------------- entry points used by the manager
func spawn() -> void:
	visible = true
	var sp: Vector3 = manager.random_spawn(rng)
	global_position = sp
	var r := rng.randf()
	if r < 0.5:
		var pth: Array = manager.random_path(rng)
		path = pth
		path_i = 0
		global_position = path[0]
		path_then = "exit" if rng.randf() < 0.35 else ("circle" if rng.randf() < 0.6 else "approach")
		_set_state(S.FLY_THROUGH)
	else:
		_start_circle()
		path = [sp, manager.circle_point(circ, circ_ang, circ_h)]
		path_i = 0
		path_then = "circle"
		_set_state(S.FLY_THROUGH)
	heading = (path[min(1, path.size() - 1)] - global_position).normalized()
	speed = fly_speed
	flapping = true
	flap_left = rng.randf_range(1.0, 2.5)


func take_over(xform: Transform3D, velocity: Vector3, model_scale := 1.0) -> bool:
	## continue a gull that a gulls.gd flock was flying: same place and direction, then come in to land.
	## Returns false (and leaves itself GONE) if no landing spot is free.
	model.scale = Vector3.ONE * model_scale
	global_position = xform.origin
	heading = velocity.normalized() if velocity.length() > 0.1 else -xform.basis.z
	speed = velocity.length()
	visible = true
	free_when_gone = true
	flapping = false
	flap_left = rng.randf_range(0.8, 2.0)
	_orient(0.0, false)
	_play("Glide")
	if _try_approach():
		return true
	visible = false
	return false


func _start_circle() -> void:
	circ = manager.random_circle(rng)
	circ_dir = 1.0 if rng.randf() < 0.5 else -1.0
	circ_h = _rr(circ.height)
	circ_left = TAU * _rr(manager.params.get("circle_laps", [1, 3]))
	var c := _v(circ.centre)
	var off := global_position - c
	circ_ang = atan2(off.z, off.x)


func _go_exit() -> void:
	path = [global_position, manager.nearest_spawn(global_position, rng)]
	path_i = 0
	path_then = "exit"
	_set_state(S.FLY_THROUGH)


func _try_approach() -> bool:
	var s: Dictionary = manager.pick_spot(self, rng)
	if s.is_empty():
		return false
	spot = s
	var p := _v(s.pos)
	var dirs: Array = s.get("approach_dirs_deg", [0])
	# prefer the clear approach direction on the side the gull is coming from; if the way to its start point is
	# blocked (roofs, cliffs), go up over the spot first
	var from := global_position - p
	var best_a := deg_to_rad(float(dirs[rng.randi() % dirs.size()]))
	var best_score := -INF
	for dd in dirs:
		var aa := deg_to_rad(float(dd))
		var far_c := p + Vector3(cos(aa) * 10.0, 6.0, sin(aa) * 10.0)
		var score := Vector2(cos(aa), sin(aa)).dot(Vector2(from.x, from.z).normalized()) + rng.randf_range(0.0, 0.35)
		if manager.segment_clear(global_position, far_c):
			score += 2.0
		if score > best_score:
			best_score = score
			best_a = aa
	var a := best_a
	var far := p + Vector3(cos(a) * 10.0, 6.0, sin(a) * 10.0)
	var near := p + Vector3(cos(a) * 2.2, 0.9, sin(a) * 2.2)
	path = [global_position]
	if not manager.segment_clear(global_position, far):
		var over := Vector3(p.x, maxf(p.y + 16.0, global_position.y), p.z) + Vector3(cos(a), 0.0, sin(a)) * 6.0
		if not manager.segment_clear(global_position, over):
			path.append(Vector3(global_position.x, maxf(global_position.y, p.y + 16.0) + 4.0, global_position.z))
		path.append(over)
	path.append(far)
	path.append(near)
	path_i = 1
	_set_state(S.APPROACH)
	return true


# ---------------------------------------------------------------- per-frame
func _physics_process(dt: float) -> void:
	if manager == null:
		return
	state_t += dt
	var nm: String = NAMES[state]
	stats.time_in[nm] = float(stats.time_in.get(nm, 0.0)) + dt
	var pp: Vector3 = manager.player_pos()
	var pd := Vector3(pp.x - global_position.x, 0.0, pp.z - global_position.z).length()
	var pdy := absf(pp.y - global_position.y)
	match state:
		S.GONE:
			pass
		S.FLY_THROUGH:
			var tgt: Vector3 = path[path_i]
			if _steer(tgt, fly_speed if flapping else glide_speed, dt) < 2.5:
				path_i += 1
				if path_i >= path.size():
					if path_then == "circle":
						_start_circle()
						_set_state(S.CIRCLE)
					elif path_then == "approach" and _try_approach():
						pass
					else:
						visible = false
						_set_state(S.GONE)
						manager.on_gull_gone(self)
		S.CIRCLE:
			var r := float(circ.radius)
			var dang := circ_dir * glide_speed / r * dt
			circ_ang += dang
			circ_left -= absf(dang)
			_steer(manager.circle_point(circ, circ_ang + circ_dir * 0.35, circ_h), glide_speed, dt)
			if circ_left <= 0.0:
				if rng.randf() < float(manager.params.get("land_chance", 0.6)) and _try_approach():
					pass
				elif rng.randf() < 0.3:
					_start_circle()
				else:
					_go_exit()
		S.APPROACH:
			var p := _v(spot.pos)
			if state_t > 40.0 or (Vector3(pp.x - p.x, 0.0, pp.z - p.z).length() < flee_radius + 1.0 and pdy < 2.5):
				manager.release_spot(self)
				spot = {}
				_start_circle()
				_set_state(S.CIRCLE)
			else:
				var tgt: Vector3 = path[path_i]
				var dist_to_spot := global_position.distance_to(p)
				var spd := lerpf(3.2, glide_speed, clampf(dist_to_spot / 14.0, 0.0, 1.0))
				if _steer(tgt, spd, dt) < (1.2 if path_i < path.size() - 1 else 0.35):
					path_i += 1
					if path_i >= path.size():
						seg_from = global_position
						seg_to = p
						_play("Land")
						_set_state(S.LAND)
		S.LAND:
			var u := clampf(state_t / LAND_LEN, 0.0, 1.0)
			var e := 1.0 - (1.0 - u) * (1.0 - u)
			global_position = seg_from.lerp(seg_to, e)
			bank = lerpf(bank, 0.0, clampf(dt * 8.0, 0.0, 1.0))
			_orient(bank, true)
			if u >= 1.0:
				global_position = seg_to
				stats.landed += 1
				ground_time = 0.0
				ground_budget = _rr(manager.params.get("ground_time_s", [6, 22]))
				idle_left = _rr(manager.params.get("idle_look_s", [2, 6]))
				_play("IdleLook")
				_set_state(S.IDLE_LOOK)
				landed.emit(self, String(spot.get("id", "")), String(spot.get("kind", "")))
		S.IDLE_LOOK, S.WALK, S.WALK_TO_FOOD, S.PECK:
			ground_time += dt
			if pd < flee_radius and pdy < 2.5:
				stats.fled += 1
				stats.flee_dist.append(snappedf(pd, 0.01))
				fled.emit(self, pd)
				_start_takeoff(true)
				return
			_ground_step(dt)
		S.TAKEOFF, S.FLEE:
			var u := clampf(state_t / TAKEOFF_LEN, 0.0, 1.0)
			global_position = seg_from.lerp(seg_to, u * u)
			_orient(0.0, true)
			if u >= 1.0:
				if state == S.FLEE:
					var away := Vector3(global_position.x - pp.x, 0.0, global_position.z - pp.z)
					if away.length() < 0.1:
						away = heading
					away = away.normalized()
					path = [global_position, global_position + away * 22.0 + Vector3.UP * 9.0]
					path_i = 1
					path_then = "circle" if rng.randf() < 0.6 else "exit"
					_set_state(S.FLY_THROUGH)
				else:
					if rng.randf() < 0.5:
						_start_circle()
						_set_state(S.CIRCLE)
					else:
						_go_exit()
				flapping = true
				flap_left = rng.randf_range(1.5, 3.0)


func _start_takeoff(flee: bool) -> void:
	if food_id != "":
		manager.release_food(food_id, self)
		food_id = ""
	manager.release_spot(self)
	var away := heading
	if flee:
		var pp: Vector3 = manager.player_pos()
		away = Vector3(global_position.x - pp.x, 0.0, global_position.z - pp.z)
		if away.length() < 0.05:
			away = -heading
	away.y = 0.0
	away = away.normalized() if away.length() > 1e-3 else Vector3.FORWARD
	heading = away
	_orient(0.0, true)
	seg_from = global_position
	seg_to = global_position + away * 0.9 + Vector3.UP * 0.55
	heading = (away + Vector3.UP * 0.35).normalized()
	_play("TakeOff")
	spot = {}
	_set_state(S.FLEE if flee else S.TAKEOFF)


func _ground_step(dt: float) -> void:
	match state:
		S.IDLE_LOOK:
			_play("IdleLook")
			if turn_to != Vector3.ZERO:
				_face_flat(turn_to, dt, 90.0)
				if Vector3(heading.x, 0.0, heading.z).normalized().dot(Vector3(turn_to.x, 0.0, turn_to.z).normalized()) > 0.999:
					turn_to = Vector3.ZERO
			idle_left -= dt
			if idle_left <= 0.0:
				var walkable := bool(spot.get("walkable", false))
				var fid: String = manager.find_food(global_position, food_notice_radius, self) if walkable else ""
				if fid != "" and manager.claim_food(fid, self):
					food_id = fid
					walk_target = manager.food_pos(fid)
					_set_state(S.WALK_TO_FOOD)
				elif ground_time > ground_budget:
					_start_takeoff(false)
				elif walkable and rng.randf() < 0.5:
					var a := rng.randf() * TAU
					var r := rng.randf_range(0.4, float(spot.get("walk_radius", 1.0)))
					var c := _v(spot.pos)
					walk_target = Vector3(c.x + cos(a) * r, c.y, c.z + sin(a) * r)
					walk_target = manager.clamp_walk(spot, walk_target)
					_set_state(S.WALK)
				else:
					idle_left = _rr(manager.params.get("idle_look_s", [2, 6]))
					turn_to = heading.rotated(Vector3.UP, rng.randf_range(-1.4, 1.4))   # turn on the spot, keep looking
		S.WALK, S.WALK_TO_FOOD:
			if state == S.WALK_TO_FOOD and not manager.food_available(food_id, self):
				food_id = ""
				idle_left = 1.0
				_set_state(S.IDLE_LOOK)
				return
			var stop := BEAK_REACH if state == S.WALK_TO_FOOD else 0.05
			var to := walk_target - global_position
			to.y = 0.0
			_face_flat(to, dt)
			if to.length() <= stop + 0.01:
				if state == S.WALK_TO_FOOD:
					pecks_left = rng.randi_range(2, 3)
					_play("PeckEat")
					_set_state(S.PECK)
				else:
					idle_left = _rr(manager.params.get("idle_look_s", [2, 6]))
					_set_state(S.IDLE_LOOK)
				return
			# only walk once roughly facing the target (gulls turn, then step)
			var facing := Vector3(heading.x, 0.0, heading.z).normalized().dot(to.normalized())
			_play("Hop" if facing > 0.6 else "IdleLook")
			if facing > 0.6:
				var step := minf(walk_speed * dt, to.length() - stop)
				var np := global_position + to.normalized() * step
				np.y = manager.ground_height(np, global_position.y) if bool(spot.get("snap_ground", true)) else global_position.y
				global_position = np
		S.PECK:
			_play("PeckEat")
			_face_flat(walk_target - global_position, dt)
			if state_t >= PECK_LEN * pecks_left:
				manager.consume_food(food_id, self)
				stats.eaten += 1
				food_eaten.emit(self, food_id)
				food_id = ""
				idle_left = _rr(manager.params.get("idle_look_s", [2, 6]))
				_set_state(S.IDLE_LOOK)

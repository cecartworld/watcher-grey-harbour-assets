extends CharacterBody3D
## Grey Harbour v5 townsperson: follows its routes_v5.json waypoints, steers around other townsfolk and the
## player (predictive separation steering + a keep-right sidestep for head-on meetings; optional
## NavigationAgent3D RVO avoidance), collides with the world, pauses for idle variants, and stops at its
## meeting spot to face its partner and play <Name>_Talk / <Name>_Listen.  Spawned and coordinated by
## townsfolk_manager.gd (it owns pairings, timing and subtitles).  Godot 4.x; standalone, no godot-pier deps.
## The step-up helper is adapted from godot-pier's scripts/player.gd (itself from Kenney's Starter Kit, MIT).
## godot-pier copy (1 Oct 2026): the step helper probes a foot-radius ahead, like player.gd (stair-top lip fix).

signal arrived(npc, index: int)

enum State { WALK, PAUSE, WAIT, CHAT }

# ---- tuning (overridden from routes_v5.json "rules")
var sep_radius := 1.6            # m, other townsfolk inside this push us away
var player_radius := 2.0         # m, the player gets a wider berth
var sep_weight := 1.4
var lookahead_s := 3.0           # predictive avoidance horizon
var sidestep := 0.55             # head-on keep-right strength
var head_on_dot := -0.6
var arrive_radius := 0.35
var stuck_s := 4.0
var turn_rate := deg_to_rad(220.0)
var step_height := 0.42          # same as godot-pier's player: v4 boardwalk edges are ~0.3 m
var use_nav_avoidance := false   # true: NavigationAgent3D RVO (needs a navigation map); false: own steering

# ---- identity / data
var npc_id := ""
var display_name := ""
var move_speed := 0.6
var walk_ground_speed := 0.6
var gait := "steady"
var points: PackedVector3Array = PackedVector3Array()
var loop := false
var meet_index := -1
var pauses := {}                 # point index -> {seconds, clip}
var idx := 0                     # index of the point we are walking towards
var dir := 1
var manager: Node = null

# ---- runtime
var state := State.WALK
var state_timer := 0.0
var face_point := Vector3.ZERO
var has_face := false
var anim: AnimationPlayer = null
var clips := {}
var model: Node3D = null
var gravity_v := 0.0
var _cur_anim := ""
var _pause_clip := ""
var _dart_t := 0.0
var _speed_mul := 1.0
var _best_d := INF
var _stuck_t := 0.0
var _stuck_count := 0
var _wall_t := 0.0
var _nav: NavigationAgent3D = null
var _safe_vel := Vector3.ZERO
var _rng := RandomNumberGenerator.new()
var _foot_radius := 0.28
var stats := {"stuck_events": 0, "skipped_points": 0, "steps": 0, "climb_assists": 0}


func setup(cfg: Dictionary, route: Dictionary, model_scene: Node3D, rules: Dictionary, mgr: Node, seed_: int) -> void:
	manager = mgr
	npc_id = cfg["name"]
	display_name = cfg.get("display_name", npc_id)
	move_speed = float(cfg["move_speed_mps"])
	walk_ground_speed = float(cfg["walk_ground_speed_mps"])
	gait = cfg.get("gait", "steady")
	clips = cfg["anims"]
	loop = route["mode"] == "loop"
	meet_index = int(route.get("meet_index", -1))
	for p in route["points"]:
		points.append(Vector3(p[0], p[1], p[2]))
	for pz in route.get("pauses", []):
		pauses[int(pz["index"])] = {"seconds": float(pz["seconds"]), "clip": pz["clip"]}
	var sep: Dictionary = rules.get("separation", {})
	sep_radius = float(sep.get("radius_m", sep_radius))
	player_radius = float(sep.get("player_radius_m", player_radius))
	sep_weight = float(sep.get("weight", sep_weight))
	sidestep = float(sep.get("sidestep_m", sidestep))
	head_on_dot = float(sep.get("head_on_dot", head_on_dot))
	stuck_s = float(sep.get("stuck_s", stuck_s))
	arrive_radius = float(rules.get("arrive_radius_m", arrive_radius))
	turn_rate = deg_to_rad(float(rules.get("face_turn_deg_per_s", 220.0)))
	_rng.seed = seed_
	name = npc_id
	# collision: world on layer 1, townsfolk on their own layer (default 6) so they can be masked separately
	var layer_bit := int(rules.get("collision_layer_bit", 6))
	collision_layer = 1 << (layer_bit - 1)
	collision_mask = 0
	for b in rules.get("collision_mask_bits", [1, layer_bit]):
		collision_mask |= 1 << (int(b) - 1)
	var cap := CapsuleShape3D.new()
	var h := float(cfg.get("height_m", 1.6))
	cap.radius = float(rules.get("capsule", {}).get("radius_m", 0.28)) * clampf(h / 1.7, 0.75, 1.0)
	cap.height = maxf(h - 0.05, cap.radius * 2.0 + 0.1)
	_foot_radius = cap.radius
	var cs := CollisionShape3D.new()
	cs.shape = cap
	cs.position.y = cap.height * 0.5
	add_child(cs)
	floor_max_angle = deg_to_rad(50.0)       # same as godot-pier's player: the 37.5 deg stair ramps are floor
	floor_snap_length = 0.45
	safe_margin = 0.02
	# the model: GLB root, facing +Z
	model = model_scene
	add_child(model)
	var aps := model.find_children("*", "AnimationPlayer", true, false)
	if aps.size() > 0:
		anim = aps[0] as AnimationPlayer
		for an in anim.get_animation_list():      # glTF clips import as play-once: make them loop
			var a := anim.get_animation(an)
			if a:
				a.loop_mode = Animation.LOOP_LINEAR
	if use_nav_avoidance:
		_nav = NavigationAgent3D.new()
		_nav.avoidance_enabled = true
		_nav.radius = sep_radius * 0.45
		_nav.neighbor_distance = sep_radius * 3.0
		_nav.time_horizon_agents = lookahead_s
		_nav.max_speed = move_speed * 1.3
		_nav.velocity_computed.connect(func(v: Vector3) -> void: _safe_vel = v)
		add_child(_nav)
	# start state
	var st: Dictionary = cfg.get("start", {})
	var i0 := int(st.get("index", 0))
	dir = int(st.get("dir", 1))
	var nxt := _next_index(i0)
	var a0 := points[i0]
	var b0 := points[nxt]
	var off := float(st.get("offset_m", 0.0))
	var L := a0.distance_to(b0)
	position = a0.lerp(b0, clampf(off / L, 0.0, 1.0) if L > 0.001 else 0.0) + Vector3(0, 0.05, 0)
	idx = nxt
	_face_now(points[idx] - position)
	_play(clips["walk"])


func _next_index(i: int) -> int:
	var j := i + dir
	if loop:
		return posmod(j, points.size())
	if j < 0 or j >= points.size():
		dir = -dir
		j = i + dir
	return j


func _play(clip: String, blend := 0.3) -> void:
	if anim == null or clip == _cur_anim or not anim.has_animation(clip):
		return
	anim.play(clip, blend)
	_cur_anim = clip


func flat_velocity() -> Vector3:
	return Vector3(velocity.x, 0.0, velocity.z)


# ---------------------------------------------------------------- states (called by the manager)
func start_pause(seconds: float, clip: String) -> void:
	state = State.PAUSE
	state_timer = seconds
	_pause_clip = clip
	_play(clip if clip != "" else clips["idle"])


func start_wait(seconds: float, partner_point: Vector3) -> void:
	state = State.WAIT
	state_timer = seconds
	face_point = partner_point
	has_face = true
	_play(clips["idle"])


func start_chat(partner_pos: Vector3) -> void:
	state = State.CHAT
	face_point = partner_pos
	has_face = true
	set_talking(false)


func set_talking(talking: bool) -> void:
	_play(clips["talk"] if talking else clips["listen"], 0.35)


func resume() -> void:
	state = State.WALK
	has_face = false
	idx = _next_index(idx)
	_best_d = INF
	_stuck_t = 0.0
	_play(clips["walk"])


func is_waiting() -> bool:
	return state == State.WAIT


# ---------------------------------------------------------------- per frame
func _physics_process(delta: float) -> void:
	if points.is_empty():
		return
	gravity_v = 0.0 if is_on_floor() else minf(gravity_v + 20.0 * delta, 30.0)
	var want := Vector3.ZERO
	match state:
		State.WALK:
			want = _walk_velocity(delta)
		State.PAUSE, State.WAIT:
			state_timer -= delta
			if state == State.PAUSE and _pause_clip != "" and anim and _cur_anim == _pause_clip \
					and anim.current_animation_position > anim.current_animation_length - 0.35 and state_timer > 1.0:
				_play(clips["idle"], 0.4)              # an idle variant plays once, then plain Idle until the pause ends
			if state_timer <= 0.0:
				if state == State.WAIT and manager:
					manager.on_wait_timeout(self)
				resume()
			want = _separation(Vector3.ZERO, 0.0) * 0.35   # shuffle aside a little if someone is pressing in
		State.CHAT:
			want = _separation(Vector3.ZERO, 0.0) * 0.2
	var v := want
	if _nav and state == State.WALK:
		_nav.velocity = v
		v = _safe_vel
	v.y = -gravity_v
	velocity = v
	_try_step(Vector3(v.x, 0.0, v.z) * delta * 2.0)
	move_and_slide()
	# facing: travel direction while walking, the partner while waiting / chatting
	var look := Vector3.ZERO
	if has_face and state != State.WALK:
		look = face_point - global_position
	elif flat_velocity().length() > 0.08:
		look = flat_velocity()
	if look.length() > 0.01:
		var target_yaw := atan2(look.x, look.z)       # +Z of the model points along `look`
		rotation.y = rotate_toward(rotation.y, target_yaw, turn_rate * delta)
	if anim and _cur_anim == clips["walk"]:
		var s := flat_velocity().length()
		anim.speed_scale = clampf(s / maxf(walk_ground_speed, 0.05), 0.45, 1.6) if s > 0.05 else 0.0
		if s <= 0.05 and state == State.WALK:
			anim.speed_scale = 1.0
			_play(clips["idle"], 0.2)
	elif anim:
		anim.speed_scale = 1.0
		if state == State.WALK and flat_velocity().length() > 0.12:
			_play(clips["walk"], 0.2)
	if global_position.y < -6.0 and manager:      # fell into the harbour: put back on the route
		global_position = points[idx] + Vector3(0, 0.3, 0)
		velocity = Vector3.ZERO


func _walk_velocity(delta: float) -> Vector3:
	var tgt := points[idx]
	var to_t := tgt - global_position
	to_t.y = 0.0
	var d := to_t.length()
	if d < arrive_radius:
		var reached := idx
		_best_d = INF
		_stuck_t = 0.0
		_stuck_count = 0
		arrived.emit(self, reached)
		if state == State.WALK:                    # the manager may have switched us to PAUSE / WAIT
			idx = _next_index(idx)
		return Vector3.ZERO
	# gaits: the boy darts (burst / coast / stop-and-look), everyone else walks steadily
	_speed_mul = 1.0
	if gait == "dart":
		_dart_t += delta
		var ph := fmod(_dart_t, 3.6)
		_speed_mul = 1.3 if ph < 1.7 else (0.95 if ph < 3.0 else 0.0)
	var spd := move_speed * _speed_mul
	var fwd := to_t / d
	var want := fwd * spd
	if spd > 0.0:
		want = _separation(want, spd)
	# climb assist: held up at a lip (stair flight -> landing seam, boardwalk edge) with the waypoint above us:
	# lift a little, like the step helper, so the capsule clears the lip
	var dy := tgt.y - global_position.y
	if dy > 0.04 and d < 3.0 and is_on_floor() and is_on_wall() and get_real_velocity().length() < 0.3 * move_speed:
		_wall_t += delta
		if _wall_t > 0.3:
			global_position.y += minf(dy + 0.04, 0.12)
			_wall_t = 0.0
			stats["climb_assists"] += 1
	else:
		_wall_t = 0.0
	# stuck watchdog: no progress towards the waypoint for stuck_s
	if d < _best_d - 0.15:
		_best_d = d
		_stuck_t = 0.0
	else:
		_stuck_t += delta
		if _stuck_t > stuck_s:
			_stuck_t = 0.0
			_stuck_count += 1
			stats["stuck_events"] += 1
			if _stuck_count >= 2 and idx != meet_index and absf(dy) < 0.5:
				stats["skipped_points"] += 1
				idx = _next_index(idx)          # give up on this point, carry on to the next
				_best_d = INF
	return want


## Steering: (1) separation push from anyone inside the radius, (2) predictive dodge from anyone whose
## closest approach in the next lookahead_s is under ~1 m, with a keep-right bias when meeting head-on,
## (3) slow down behind someone standing in the way.  `want` is the waypoint velocity, `spd` its speed.
func _separation(want: Vector3, spd: float) -> Vector3:
	if manager == null:
		return want
	var push := Vector3.ZERO
	var dodge := Vector3.ZERO
	var brake := 1.0
	var fwd := want.normalized() if want.length() > 0.01 else Vector3(sin(rotation.y), 0.0, cos(rotation.y))
	var right := Vector3(-fwd.z, 0.0, fwd.x)
	var my_v := Vector3(want.x, 0.0, want.z)
	for o in manager.neighbours_of(self):
		var op: Vector3 = o["pos"]
		var ov: Vector3 = o["vel"]
		var R: float = o.get("r", player_radius if o["player"] else sep_radius)
		var rel := op - global_position
		rel.y = 0.0
		var L := rel.length()
		if L > R + lookahead_s * 1.5 or L < 0.001:
			continue
		if L < R:
			push -= rel / L * (R - L) / R
		var ahead := fwd.dot(rel / L)
		# predicted closest approach
		var rv := ov - my_v
		var rv2 := rv.length_squared()
		if rv2 > 0.0004:
			var tca := -rel.dot(rv) / rv2
			if tca > 0.0 and tca < lookahead_s:
				var miss := rel + rv * tca
				var md := miss.length()
				var lim := 1.1 if not o["player"] else 1.4
				if md < lim:
					var away := -miss / md if md > 0.05 else right * -1.0
					var w := (1.0 - tca / lookahead_s) * (lim - md) / lim
					dodge += away * w
					if ov.length() > 0.1 and fwd.dot(ov.normalized()) < head_on_dot and ahead > 0.5:
						dodge += right * sidestep * w     # head-on: both keep right (pass port to port, as at sea)
		if ahead > 0.6 and L < 0.9 and ov.length() < 0.15:
			brake = minf(brake, clampf((L - 0.45) / 0.45, 0.25, 1.0))
	var v := want * brake + (push * sep_weight + dodge) * maxf(spd, 0.35)
	if spd > 0.0:
		# never walk backwards along the route; cap the speed
		var along := v.dot(fwd)
		if along < -0.1 * spd:
			v -= fwd * (along + 0.1 * spd)
		if v.length() > spd * 1.15:
			v = v.normalized() * spd * 1.15
	return v


func _face_now(d: Vector3) -> void:
	if Vector2(d.x, d.z).length() > 0.01:
		rotation.y = atan2(d.x, d.z)


## Step up a low ledge (kerbs, boardwalk edges): if blocked by something wall-like but free step_height
## higher, lift onto it; floor snap brings us down the far side.
func _try_step(motion: Vector3) -> void:
	if step_height <= 0.0 or not is_on_floor() or motion.length() < 0.004:
		return
	var hit := KinematicCollision3D.new()
	if not test_move(global_transform, motion, hit):
		return
	if absf(hit.get_normal().y) > 0.7:
		return
	if hit.get_collider() is CharacterBody3D:
		return                                   # another person, not a ledge
	var up := Vector3.UP * step_height
	if test_move(global_transform, up):
		return
	# godot-pier: probe far enough ahead that the capsule's round foot is over the ledge (as in player.gd), or the
	# body lifts, rests on the edge and slides back off (the Sailor at the stair-top lip, 0.31 m, coming down from
	# the lookout); if that far probe is blocked (side-on onto a ramp), fall back to the short probe
	var raised := global_transform.translated(up)
	for reach in [motion.normalized() * maxf(motion.length(), _foot_radius + 0.08), motion]:
		if test_move(raised, reach):
			continue
		var down := KinematicCollision3D.new()
		if test_move(raised.translated(reach), -up, down):
			var rise := step_height - down.get_travel().length()
			if rise > 0.03:
				global_position.y += rise + 0.01
				global_position += reach * 0.5 if reach.length() > motion.length() else Vector3.ZERO   # onto the ledge, not balanced on its rim
				stats["steps"] += 1
				return

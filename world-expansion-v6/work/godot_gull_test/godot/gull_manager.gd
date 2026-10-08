extends Node3D
class_name GullManager
## Grey Harbour v6 landing-gull add-on. Reads gull_spots.json (Godot coordinates), places the food scraps from
## gull_food_v6.glb and runs SeagullControllers (seagull_controller.gd, each holding a seagull_v6.glb instance) that land
## on the pier rails / deck / beach / sea wall, look around, hop to food and peck it, and flee from the player.
##
## Two ways to get gulls (both can run together):
##  * TAKEOVER (default when `flock_source` points at godot-pier's gulls.gd node): while a gulls.gd flock passes over
##    the harbour, now and then one bird is lifted out of that flock - its dictionary is removed from gulls.gd's
##    `_flock` array (so gulls.gd stops animating it) and its procedural node is hidden - and a SeagullController
##    carries on from the same position / direction and comes in to land. gulls.gd itself is not modified; it keeps
##    scheduling, flying and crying for the rest of the flock and frees its flock root as usual.
##  * STANDALONE: `standalone_count` gulls of its own that spawn on the sky ring, fly through / circle / land, leave
##    and respawn. Use this if gulls.gd is absent (or for tests).
##   var m := GullManager.new(); m.gull_scene = load("res://gulls/seagull_v6.glb"); m.food_scene = load("res://gulls/gull_food_v6.glb")
##   m.flock_source = ^"../Gulls"; m.player_path = ^"../Player"; add_child(m)

signal food_eaten(food_id: String, gull: Node3D)

@export_file("*.json") var spots_path := "res://gulls/gull_spots.json"
@export var gull_scene: PackedScene
@export var food_scene: PackedScene
@export var player_path: NodePath
@export var flock_source: NodePath             ## godot-pier's gulls.gd node ("Gulls" in main.tscn); empty = no takeover
@export var takeover_chance := 0.55            ## per flock pass: chance that some of its gulls peel off to land
@export var max_takeover_per_pass := 2
@export var take_lone_birds := true          ## gulls.gd keeps flying an emptied flock root harmlessly until it times out
@export var max_landing_gulls := 4             ## cap on taken-over gulls alive at once
@export var takeover_radius := 45.0            ## only take birds that are within this of a free landing spot
@export var standalone_count := 0              ## own gulls (spawn / circle / land / leave / respawn)
@export var gull_count := 0                    ## (old name for standalone_count, kept for compatibility)
@export var rng_seed := 0                       ## 0 = randomize
@export var use_ground_ray := true             ## snap walking gulls to colliders below (falls back to the spot height);
                                               ## v6.1: spots with "snap_ground": false (sea-wall coping) never ray-snap
@export_flags_3d_physics var ground_mask := 1
@export var place_food := true
@export var debug := false

var data: Dictionary = {}
var params: Dictionary = {}
var spots: Array = []
var food: Dictionary = {}        # id -> {node, pos, type, active, claimed_by, respawn_at, eaten}
var gulls: Array = []
var spot_owner: Dictionary = {}  # spot id -> gull
var player: Node3D
var clock := 0.0
var rng := RandomNumberGenerator.new()
var _respawn: Dictionary = {}    # gull -> time
var flock: Node = null
var _pass_root = null
var _pass_left := 0
var _pass_last_pos := {}
var _lander_id := 0
## gulls.gd builds a ~1.3 m-span bird and scales it 1.35-1.6; seagull_v6.glb is 1.6 m at scale 1 -> match the span
@export var flock_scale_match := 0.81

signal gull_added(gull: Node3D)
signal taken_over(gull: Node3D)
## v6.1 relays of every gull's own signals, so a listener (gull cries etc.) connects once, here:
signal gull_landed(gull: Node3D, spot_id: String, spot_kind: String)   # LAND -> IDLE_LOOK on a landing spot
signal gull_ate(gull: Node3D, food_id: String)                          # same moment as food_eaten(food_id, gull)
signal gull_fled(gull: Node3D, player_distance: float)                  # player came within flee_radius; FLEE starts
signal gull_state_changed(gull: Node3D, old_state: String, new_state: String)


func _ready() -> void:
	var f := FileAccess.open(spots_path, FileAccess.READ)
	if f == null:
		push_error("GullManager: cannot open %s" % spots_path)
		return
	data = JSON.parse_string(f.get_as_text())
	params = data.get("params", {})
	spots = data.get("landing_spots", [])
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	if player_path != NodePath():
		player = get_node_or_null(player_path) as Node3D
	for fs in data.get("food_spots", []):
		_add_food(fs)
	if flock_source != NodePath():
		flock = get_node_or_null(flock_source)
	var n := mini(maxi(standalone_count, gull_count), int(params.get("max_gulls", 8)))
	for i in n:
		var g := _new_gull("Gull%d" % i)
		_respawn[g] = clock + rng.randf_range(0.0, 6.0) * i * 0.5


func _new_gull(nm: String) -> SeagullController:
	var g := SeagullController.new()
	g.name = nm
	g.add_child(gull_scene.instantiate())
	add_child(g)
	g.setup(self, rng.randi())
	g.landed.connect(func(gg: Node3D, sid: String, sk: String) -> void: gull_landed.emit(gg, sid, sk))
	g.food_eaten.connect(func(gg: Node3D, fid: String) -> void: gull_ate.emit(gg, fid))
	g.fled.connect(func(gg: Node3D, d: float) -> void: gull_fled.emit(gg, d))
	g.state_changed.connect(func(gg: Node3D, a: String, b: String) -> void: gull_state_changed.emit(gg, a, b))
	gulls.append(g)
	gull_added.emit(g)
	return g


# ---------------------------------------------------------------- gulls.gd takeover
func _takeover_step() -> void:
	if not is_instance_valid(flock) or not flock.has_method("is_flying"):
		return
	var root = flock.get("_flock_root")
	if not flock.is_flying() or root == null:
		_pass_root = null
		return
	if root != _pass_root:          # a new pass: decide once whether (and how many) birds peel off
		_pass_root = root
		_pass_left = rng.randi_range(1, max_takeover_per_pass) if rng.randf() < takeover_chance else 0
		if debug: print("[gull-lander] pass, flock %d, will take %d" % [(flock.get("_flock") as Array).size(), _pass_left])
		_pass_last_pos = {}
	if _pass_left <= 0:
		return
	var alive := 0
	for g in gulls:
		if g.free_when_gone:
			alive += 1
	if alive >= max_landing_gulls:
		return
	var fl = flock.get("_flock")
	if typeof(fl) != TYPE_ARRAY or (fl as Array).is_empty():
		return
	if (fl as Array).size() == 1 and not take_lone_birds:   # optionally leave a lone bird (and its cries) to gulls.gd
		return
	var arr: Array = fl
	for i in arr.size():
		var gd: Dictionary = arr[i]
		var n := gd.get("node") as Node3D
		if n == null:
			continue
		var p := n.global_position
		var last: Vector3 = _pass_last_pos.get(n, p)
		_pass_last_pos[n] = p
		if not _near_free_spot(p, takeover_radius):
			continue
		if rng.randf() > 0.02:      # spread the take-offs over the pass (~1 per second per eligible bird at 60 fps)
			continue
		var vel := (p - last) * float(Engine.physics_ticks_per_second)
		if vel.length() < 0.5:
			vel = -(flock.get("_flock_root") as Node3D).global_basis.z * float(flock.get("_speed"))
		var g := _new_gull("Lander%d" % _lander_id)
		_lander_id += 1
		var sc := n.scale.x * flock_scale_match
		if g.take_over(n.global_transform, vel, sc):
			arr.remove_at(i)        # gulls.gd stops animating it (it only iterates _flock)
			n.visible = false
			_pass_left -= 1
			taken_over.emit(g)
		else:
			if debug: print("[gull-lander] no free spot for a takeover")
			gulls.erase(g)
			g.queue_free()
		return


func _near_free_spot(p: Vector3, r: float) -> bool:
	for s in spots:
		if spot_owner.has(s.id):
			continue
		var q := _v(s.pos)
		if Vector2(q.x - p.x, q.z - p.z).length() < r:
			return true
	return false


func _add_food(fs: Dictionary) -> void:
	var node: Node3D = null
	if place_food and food_scene:
		var inst := food_scene.instantiate()
		var keep := inst.find_child(String(fs.type), true, false) as Node3D
		if keep:
			keep.get_parent().remove_child(keep)
			keep.owner = null
			inst.free()
			node = keep
			node.name = String(fs.id)
			add_child(node)
			node.global_position = _v(fs.pos)
			node.rotation.y = deg_to_rad(float(fs.get("yaw_deg", 0.0)))
		else:
			inst.free()
	food[String(fs.id)] = {"node": node, "pos": _v(fs.pos), "type": fs.type, "active": true, "claimed_by": null,
		"respawn_at": -1.0, "respawn_s": fs.get("respawn_s", [45, 120]), "eaten": 0}


func _v(a) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _physics_process(dt: float) -> void:
	clock += dt
	if flock_source != NodePath():
		_takeover_step()
	for g in gulls:
		if g.state == SeagullController.S.GONE and _respawn.has(g) and clock >= float(_respawn[g]):
			_respawn.erase(g)
			g.spawn()
	for id in food:
		var fd: Dictionary = food[id]
		if not fd.active and fd.respawn_at > 0.0 and clock >= fd.respawn_at:
			fd.active = true
			fd.respawn_at = -1.0
			if fd.node:
				fd.node.visible = true


# ---------------------------------------------------------------- queries used by SeagullController
func player_pos() -> Vector3:
	return player.global_position if is_instance_valid(player) else Vector3(1e6, 0, 1e6)


func random_spawn(r: RandomNumberGenerator) -> Vector3:
	var sp: Array = data.sky.spawn_points
	return _v(sp[r.randi() % sp.size()])


func nearest_spawn(p: Vector3, r: RandomNumberGenerator) -> Vector3:
	var best := Vector3.ZERO
	var bd := INF
	for s in data.sky.spawn_points:
		var v := _v(s)
		var d := v.distance_to(p) * r.randf_range(0.8, 1.25)
		if d < bd:
			bd = d
			best = v
	return best


func random_path(r: RandomNumberGenerator) -> Array:
	var ps: Array = data.sky.flythrough_paths
	var src: Array = ps[r.randi() % ps.size()]
	var out: Array = []
	for q in src:
		var v := _v(q)
		out.append(v + Vector3(r.randf_range(-3, 3), r.randf_range(-1.5, 1.5), r.randf_range(-3, 3)))
	if r.randf() < 0.5:
		out.reverse()
	return out


func random_circle(r: RandomNumberGenerator) -> Dictionary:
	var cs: Array = data.sky.circles
	return cs[r.randi() % cs.size()]


func circle_point(c: Dictionary, ang: float, h: float) -> Vector3:
	var ce := _v(c.centre)
	var rad := float(c.radius)
	return Vector3(ce.x + cos(ang) * rad, h, ce.z + sin(ang) * rad)


func pick_spot(g: Node3D, r: RandomNumberGenerator) -> Dictionary:
	## free spots, weighted: ground spots with uneaten food nearby x3, away from the player
	var pp := player_pos()
	var cands: Array = []
	var weights: Array = []
	var tot := 0.0
	for s in spots:
		if spot_owner.has(s.id) or not bool(s.get("approach_ok", true)):
			continue
		var p := _v(s.pos)
		if Vector2(p.x - pp.x, p.z - pp.z).length() < float(params.get("flee_radius", 3.0)) + 3.0:
			continue
		var w := 1.0
		if bool(s.get("walkable", false)) and find_food(p, float(params.get("food_notice_radius", 5.0)), null) != "":
			w = 3.0
		cands.append(s)
		weights.append(w)
		tot += w
	if cands.is_empty():
		return {}
	var x := r.randf() * tot
	for i in cands.size():
		x -= weights[i]
		if x <= 0.0:
			spot_owner[cands[i].id] = g
			return cands[i]
	spot_owner[cands[-1].id] = g
	return cands[-1]


func release_spot(g: Node3D) -> void:
	for k in spot_owner.keys():
		if spot_owner[k] == g:
			spot_owner.erase(k)


func find_food(p: Vector3, radius: float, g: Node3D) -> String:
	var best := ""
	var bd := radius
	for id in food:
		var fd: Dictionary = food[id]
		if not fd.active or (fd.claimed_by != null and fd.claimed_by != g):
			continue
		if absf(fd.pos.y - p.y) > 0.6:
			continue
		var d := Vector2(fd.pos.x - p.x, fd.pos.z - p.z).length()
		if d < bd:
			bd = d
			best = id
	return best


func claim_food(id: String, g: Node3D) -> bool:
	if not food.has(id) or not food[id].active or (food[id].claimed_by != null and food[id].claimed_by != g):
		return false
	food[id].claimed_by = g
	return true


func release_food(id: String, g: Node3D) -> void:
	if food.has(id) and food[id].claimed_by == g:
		food[id].claimed_by = null


func food_available(id: String, g: Node3D) -> bool:
	return food.has(id) and food[id].active and food[id].claimed_by == g


func food_pos(id: String) -> Vector3:
	return food[id].pos


func consume_food(id: String, g: Node3D) -> void:
	if not food.has(id):
		return
	var fd: Dictionary = food[id]
	fd.active = false
	fd.claimed_by = null
	fd.eaten += 1
	fd.respawn_at = clock + rng.randf_range(float(fd.respawn_s[0]), float(fd.respawn_s[1]))
	if fd.node:
		fd.node.visible = false
	food_eaten.emit(id, g)


func clamp_walk(s: Dictionary, p: Vector3) -> Vector3:
	## deck spots stay between the rails
	if String(s.kind) == "deck":
		p.x = clampf(p.x, -1.05, 1.05)
	return p


func ground_height(p: Vector3, fallback: float) -> float:
	if not use_ground_ray or not is_inside_tree():
		return fallback
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.6, p + Vector3.DOWN * 0.8, ground_mask)
	var hit := space.intersect_ray(q)
	return float(hit.position.y) if hit else fallback


func segment_clear(a: Vector3, b: Vector3) -> bool:
	if not use_ground_ray or not is_inside_tree():
		return true
	var q := PhysicsRayQueryParameters3D.create(a, b, ground_mask)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func probe_ahead(p: Vector3, dir: Vector3, dist: float) -> Dictionary:
	if not use_ground_ray or not is_inside_tree():
		return {}
	var q := PhysicsRayQueryParameters3D.create(p, p + dir.normalized() * dist, ground_mask)
	return get_world_3d().direct_space_state.intersect_ray(q)


func on_gull_gone(g: Node3D) -> void:
	release_spot(g)
	if g.free_when_gone:
		gulls.erase(g)
		_respawn.erase(g)
		g.queue_free()
		return
	var d: Array = params.get("respawn_delay_s", [4, 18])
	_respawn[g] = clock + rng.randf_range(float(d[0]), float(d[1]))

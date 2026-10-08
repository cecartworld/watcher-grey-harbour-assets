extends SceneTree
## TEMPORARY headless test (v6 copy, NOT godot-pier). Arg 3 = colliders GLB (res://assets/...), arg 4 = "flat" to keep v5 landing flattening.
## Also logs WHERE every stuck event / climb assist happens (stuck_log in the report). v4 colliders + godot-pier's pier deck boxes
## (main.gd) + pier prop boxes, the v5 manager / controller from res://townsfolk_v5/godot, and a scripted
## "player" capsule that walks the pier and the quay through the NPC lanes without avoiding anyone.
## Logs pairwise minimum NPC distances, NPC-player distances, meetings, waits, stuck events and falls.
## godot --headless --path . --fixed-fps 60 -s test_sim.gd -- <sim_seconds> <out.json> [nav]

var world: Node3D
var mgr: Node3D
var player: CharacterBody3D
var t := 0.0
var sim_t := 120.0
var out_path := "res://sim_report.json"
var report_windows := [120.0]
var ppath: Array[Vector3] = []
var pi_ := 1
var pdir := 1
var pairs_min := {}          # "A-B" -> {d, t, ctx}
var player_min := {}
var overall := {}
var partner_min := {}
var traj := []
var sample_t := 0.0
var falls := []
var start_wall := 0
var walked := {}
var last_pos := {}
var max_y := {}
var window_snap := {}
var stuck_log := []
var prev_stats := {}
var cols_path := "res://assets/harbour-world-v5-colliders.glb"


var _ready_done := false
var args: PackedStringArray


func _initialize() -> void:
	args = OS.get_cmdline_user_args()


func _setup() -> void:
	if args.size() > 0: sim_t = float(args[0])
	if args.size() > 1: out_path = args[1]
	report_windows = [120.0, sim_t]
	if args.size() > 2 and args[2] != "": cols_path = args[2]
	start_wall = Time.get_ticks_msec()
	world = Node3D.new()
	world.name = "World"
	root.add_child(world)
	var cols: Node = (load(cols_path) as PackedScene).instantiate()
	world.add_child(cols)
	if args.size() <= 3 or args[3] == "flat":
		_flatten_landings(cols)
	print("[test] colliders ", cols_path)
	# godot-pier main.gd: deck, rope rails, end wall, the two gap blockers at the landward end
	_box(Vector3(0, -0.15, -15), Vector3(2.78, 0.3, 62))
	_box(Vector3(-1.42, 0.7, -36.5), Vector3(0.12, 1.4, 19.0))
	_box(Vector3(-1.42, 0.7, -4.0), Vector3(0.12, 1.4, 40.0))
	_box(Vector3(1.42, 0.7, -15), Vector3(0.12, 1.4, 62))
	_box(Vector3(0, 0.7, -46.1), Vector3(2.9, 1.4, 0.2))
	_box(Vector3(-1.8, 0.6, 16.0), Vector3(0.8, 1.2, 0.3))
	_box(Vector3(1.8, 0.6, 16.0), Vector3(0.8, 1.2, 0.3))
	var props = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pier_props.json"))
	for p in props:
		_box(Vector3(p["center"][0], p["center"][1], p["center"][2]), Vector3(p["size"][0], p["size"][1], p["size"][2]))
	# scripted player: godot-pier's revenant capsule size, layer 1, ghost-like (walks a fixed path, no avoidance)
	player = CharacterBody3D.new()
	player.name = "Player"
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.6
	cs.shape = cap
	cs.position.y = 0.8
	player.add_child(cs)
	player.floor_max_angle = deg_to_rad(50.0)
	player.floor_snap_length = 0.45
	world.add_child(player)
	for b in [[0.0, 12.0], [0.1, -14.0], [2.5, -19.6], [10.0, -21.0], [-20.0, -21.2]]:
		ppath.append(Vector3(b[0], 0.0, -b[1]))      # Blender (x, y) -> Godot (x, -, -y)
	player.global_position = ppath[0] + Vector3(0, 0.1, 0)
	mgr = Node3D.new()
	mgr.name = "TownsfolkV5"
	mgr.set_script(load("res://townsfolk_v5/godot/townsfolk_manager.gd"))
	mgr.data_dir = "res://townsfolk_v5"
	mgr.player_path = NodePath("../Player")
	mgr.use_navigation_avoidance = false
	world.add_child(mgr)
	print("[test] npcs spawned: ", mgr.npcs.size(), " nav=", mgr.use_navigation_avoidance)
	for id in mgr.npcs:
		walked[id] = 0.0
		max_y[id] = -99.0


func _flatten_landings(cols: Node) -> void:
	for b in cols.find_children("*StairLanding*", "StaticBody3D", true, false):
		var body := b as StaticBody3D
		var bb := AABB()
		var first := true
		for c in body.find_children("*", "CollisionShape3D", true, false):
			var cs := c as CollisionShape3D
			if cs.shape is ConvexPolygonShape3D:
				for p in (cs.shape as ConvexPolygonShape3D).points:
					var w: Vector3 = cs.global_transform * p
					if first:
						bb = AABB(w, Vector3.ZERO)
						first = false
					else:
						bb = bb.expand(w)
		if first:
			continue
		body.get_parent().remove_child(body)
		body.free()
		_box(Vector3(bb.get_center().x, bb.end.y - 0.15, bb.get_center().z), Vector3(bb.size.x, 0.3, bb.size.z))


func _box(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	world.add_child(body)
	body.global_position = center


func _move_player(delta: float) -> void:
	var tgt := ppath[pi_]
	var to := tgt - player.global_position
	to.y = 0.0
	if to.length() < 0.4:
		if pi_ + pdir < 0 or pi_ + pdir >= ppath.size():
			pdir = -pdir
		pi_ += pdir
		return
	var v := to.normalized() * 2.0
	v.y = 0.0 if player.is_on_floor() else player.velocity.y - 20.0 * delta
	player.velocity = v
	player.move_and_slide()


func _physics_process(delta: float) -> bool:
	if not _ready_done:
		_ready_done = true
		_setup()
		return false
	t += delta
	_move_player(delta)
	var ids: Array = mgr.npcs.keys()
	for id in ids:
		var n = mgr.npcs[id]
		var p: Vector3 = n.global_position
		if last_pos.has(id):
			walked[id] += Vector2(p.x - last_pos[id].x, p.z - last_pos[id].z).length()
		last_pos[id] = p
		max_y[id] = maxf(max_y[id], p.y)
		var stn: Dictionary = n.stats
		var pst: Dictionary = prev_stats.get(id, {})
		for k in ["stuck_events", "climb_assists", "skipped_points"]:
			if int(stn[k]) > int(pst.get(k, 0)):
				stuck_log.append([snappedf(t, 0.1), id, k, snappedf(p.x, 0.01), snappedf(-p.z, 0.01), snappedf(p.y, 0.01), n.idx])
		prev_stats[id] = stn.duplicate()
		if p.y < -3.0:
			falls.append([snappedf(t, 0.1), id])
		var dp := Vector2(p.x - player.global_position.x, p.z - player.global_position.z).length()
		if dp < float(player_min.get(id, {"d": 99.0})["d"]):
			player_min[id] = {"d": snappedf(dp, 0.01), "t": snappedf(t, 0.1)}
	for i in range(ids.size()):
		for j in range(i + 1, ids.size()):
			var a = mgr.npcs[ids[i]]
			var b = mgr.npcs[ids[j]]
			var d := Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length()
			var key := "%s-%s" % [ids[i], ids[j]]
			var partners: bool = mgr.partner_of.get(ids[i], "x") == mgr.partner_of.get(ids[j], "y")
			if partners:
				if d < float(partner_min.get(key, {"d": 99.0})["d"]):
					partner_min[key] = {"d": snappedf(d, 0.01), "t": snappedf(t, 0.1), "states": [a.state, b.state]}
				continue
			if d < float(pairs_min.get(key, {"d": 99.0})["d"]):
				pairs_min[key] = {"d": snappedf(d, 0.01), "t": snappedf(t, 0.1),
					"at_blender": [snappedf(a.global_position.x, 0.1), snappedf(-a.global_position.z, 0.1)]}
	sample_t -= delta
	if sample_t <= 0.0:
		sample_t = 0.5
		var row := [snappedf(t, 0.1)]
		for id in ids:
			var p: Vector3 = mgr.npcs[id].global_position
			row.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01), mgr.npcs[id].state])
		row.append([snappedf(player.global_position.x, 0.01), snappedf(player.global_position.y, 0.01), snappedf(player.global_position.z, 0.01), -1])
		traj.append(row)
	for w in report_windows:
		if t >= w and not window_snap.has(str(w)):
			window_snap[str(w)] = _summary()
	if t >= sim_t:
		var rep := {"sim_seconds": sim_t, "wall_ms": Time.get_ticks_msec() - start_wall, "npc_order": ids, "windows": window_snap,
			"trajectory_every_0_5s": traj, "stuck_log": stuck_log, "colliders": cols_path}
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(JSON.stringify(rep))
		f.close()
		print("[test] done ", JSON.stringify(window_snap))
		quit(0)
		return true
	return false


func _summary() -> Dictionary:
	var gmin := {"d": 99.0}
	for k in pairs_min:
		if pairs_min[k]["d"] < gmin["d"]:
			gmin = pairs_min[k].duplicate()
			gmin["pair"] = k
	var pmin := {"d": 99.0}
	for k in player_min:
		if player_min[k]["d"] < pmin["d"]:
			pmin = player_min[k].duplicate()
			pmin["npc"] = k
	var st := {}
	var meets := {}
	for id in mgr.npcs:
		st[id] = mgr.npcs[id].stats.duplicate()
	for pid in mgr.pairs:
		meets[pid] = mgr.pairs[pid]["meets"].duplicate()
	return {"t": snappedf(t, 0.1), "min_npc_npc": gmin, "per_pair_min": pairs_min.duplicate(true), "partners_min": partner_min.duplicate(true),
		"min_npc_player": pmin, "per_npc_player_min": player_min.duplicate(true), "meetings": meets, "events": mgr.log_events.duplicate(),
		"npc_stats": st, "walked_m": walked.duplicate(), "max_height": max_y.duplicate(), "falls": falls.duplicate()}

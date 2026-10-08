extends SceneTree
## Two-state INT_TAVERN walker: default (EVENT_MeatClown disabled + regulars) and event (convention on).
## Patrons are instanced at seat empties from assets/chars/*.glb. NOT for godot-pier.
var body: CharacterBody3D
const SI := Vector3(-0.065, 0.05, 35.7)
var legs := [
	["spawn_to_bar", SI, [Vector3(0.3, 0, 39.0)], "reach"],
	["bar_push", Vector3(0.3, 0.05, 39.0), [Vector3(0.3, 0, 40.8)], "blocked"],
	["spawn_to_hearth_ia", SI, [Vector3(2.4, 0, 35.5), Vector3(3.45, 0, 35.62)], "reach"],
	["hearth_to_wheel_ia", Vector3(3.45, 0.05, 35.62), [Vector3(4.0, 0, 35.3)], "reach"],
	["spawn_to_notice_ia", SI, [Vector3(0.0, 0, 38.9), Vector3(-3.0, 0, 38.9), Vector3(-3.6, 0, 39.2), Vector3(-4.2, 0, 39.8)], "reach"],
	["notice_to_musician_ia", Vector3(-4.2, 0.05, 39.8), [Vector3(-3.6, 0, 39.2), Vector3(-3.3, 0, 38.35)], "reach"],
	["spawn_to_shove_ia", SI, [Vector3(-0.4, 0, 36.9), Vector3(-2.35, 0, 36.9), Vector3(-2.4, 0, 35.32), Vector3(-4.0, 0, 35.35)], "reach"],
	["spawn_to_menu_ia", SI, [Vector3(0.0, 0, 38.9), Vector3(-3.0, 0, 38.9), Vector3(-3.55, 0, 38.95)], "reach"],
	["front_wall_push", SI, [Vector3(-0.065, 0, 33.4)], "blocked"],
	["stairs_push", Vector3(3.0, 0.05, 38.7), [Vector3(4.5, 0, 39.6)], "blocked"],
	["kitchen_door_push", Vector3(-4.0, 0.05, 41.0), [Vector3(-4.0, 0, 42.6)], "blocked"],
	["window_seat_push", Vector3(-3.0, 0.05, 35.6), [Vector3(-3.0, 0, 34.0)], "blocked"],
	["back_to_spawn", Vector3(0.3, 0.05, 39.0), [SI], "reach"],
]
var patrons := {
	"Hook": "INT_TAVERN_Seat_Hook", "OldJory": "INT_TAVERN_Seat_OldJory", "Silas": "INT_TAVERN_Seat_Silas",
	"Ned": "INT_TAVERN_Seat_Ned", "DozyDan": "INT_TAVERN_Seat_DozyDan", "Barnaby": "INT_TAVERN_Seat_Barnaby",
	"Peg": "INT_TAVERN_Seat_Peg",
}
var attendees := {
	"Brisket": "EVENT_MeatClown_Seat_Brisket", "Saveloy": "EVENT_MeatClown_Seat_Saveloy",
	"Chuckles": "EVENT_MeatClown_Seat_Chuckles", "Gristle": "EVENT_MeatClown_Seat_Gristle",
	"Mortadella": "EVENT_MeatClown_Seat_Mortadella",
}
var hide_on_event := ["OldJory", "Silas", "Ned", "Barnaby", "DozyDan"]
var room: Node3D
var placed: Dictionary = {}
var res := {}

func _find(n: String) -> Node:
	return room.find_child(n, true, false)

func _instance_char(file: String, seat_name: String) -> Node3D:
	var sc: PackedScene = load("res://assets/chars/%s.glb" % file)
	if sc == null:
		push_warning("missing char " + file); return null
	var seat := _find(seat_name)
	if seat == null:
		push_warning("missing seat " + seat_name); return null
	var inst: Node3D = sc.instantiate()
	seat.add_child(inst)
	inst.transform = Transform3D.IDENTITY
	return inst

func _set_col_enabled(n: Node, on: bool) -> void:
	if n == null: return
	n.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	for c in n.find_children("*", "CollisionShape3D", true, false):
		(c as CollisionShape3D).disabled = not on
	for c in n.find_children("*", "CollisionObject3D", true, false):
		(c as CollisionObject3D).collision_layer = 1 if on else 0
		(c as CollisionObject3D).collision_mask = 1 if on else 0

func _place_all() -> void:
	for nm in patrons:
		var f := "INT_TAVERN_Patron_%s" % nm
		placed[nm] = _instance_char(f, patrons[nm])
	for nm in attendees:
		var f := "EVENT_MeatClown_Attendee_%s" % nm
		placed[nm] = _instance_char(f, attendees[nm])

func _apply_default() -> void:
	var ev := _find("EVENT_MeatClown")
	_set_col_enabled(ev, false)
	if ev: ev.visible = false
	var sd := _find("INT_TAVERN_Sign_Default")
	if sd: sd.visible = true
	for nm in patrons:
		_set_col_enabled(placed.get(nm), true)
		if placed.get(nm): placed[nm].visible = true
	for nm in attendees:
		_set_col_enabled(placed.get(nm), false)
		if placed.get(nm): placed[nm].visible = false

func _apply_event() -> void:
	var ev := _find("EVENT_MeatClown")
	_set_col_enabled(ev, true)
	if ev: ev.visible = true
	var sd := _find("INT_TAVERN_Sign_Default")
	if sd: sd.visible = false
	for nm in patrons:
		var on: bool = nm not in hide_on_event
		_set_col_enabled(placed.get(nm), on)
		if placed.get(nm): placed[nm].visible = on
	for nm in attendees:
		_set_col_enabled(placed.get(nm), true)
		if placed.get(nm): placed[nm].visible = true

func _run_legs(tag: String) -> Dictionary:
	var out := {}
	for L in legs:
		body.global_position = L[1]; body.velocity = Vector3.ZERO
		for i in 20: await physics_frame
		var ymin := 99.0; var ymax := -99.0; var t := 0.0; var stuck := 0.0
		for wp in L[2]:
			var tgt: Vector3 = wp
			var lastp := body.global_position
			while t < 30.0:
				var p := body.global_position
				var d := Vector3(tgt.x - p.x, 0, tgt.z - p.z)
				if d.length() < 0.06: break
				var v := d.normalized() * 1.4
				body.velocity.x = v.x; body.velocity.z = v.z
				body.velocity.y = 0.0 if body.is_on_floor() else body.velocity.y - 9.8 / 60.0
				body.move_and_slide()
				await physics_frame
				t += 1.0 / 60.0
				ymin = minf(ymin, body.global_position.y); ymax = maxf(ymax, body.global_position.y)
				if body.global_position.distance_to(lastp) < 0.002: stuck += 1.0 / 60.0
				else: stuck = 0.0
				lastp = body.global_position
				if stuck > 1.5: break
			if stuck > 1.5: break
		var p2 := body.global_position
		var last_t: Vector3 = L[2][-1]
		var dist := Vector2(p2.x - last_t.x, p2.z - last_t.z).length()
		var ok := (dist < 0.1) if L[3] == "reach" else (dist > 0.25 and ymin > -0.1)
		ok = ok and ymin > -0.1 and ymax < 0.2
		out[L[0]] = {"expect": L[3], "end": [snappedf(p2.x, 0.001), snappedf(p2.y, 0.001), snappedf(p2.z, 0.001)],
			"dist_to_target": snappedf(dist, 0.001), "y_min": snappedf(ymin, 0.001), "y_max": snappedf(ymax, 0.001),
			"time_s": snappedf(t, 0.01), "pass": ok}
	var n_pass := 0; var n_tot := 0
	for k in out:
		n_tot += 1
		if out[k]["pass"]: n_pass += 1
	out["_summary"] = {"pass": n_pass, "total": n_tot, "all_pass": n_pass == n_tot, "state": tag}
	return out

func _initialize() -> void:
	var sc: PackedScene = load("res://assets/INT_TAVERN.glb")
	room = sc.instantiate(); root.add_child(room)
	_place_all()
	var n := 0
	for c in room.find_children("*", "CollisionShape3D", true, false): n += 1
	res["collision_shapes_room"] = n
	body = CharacterBody3D.new()
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.3; cap.height = 1.75
	cs.shape = cap; cs.position.y = 0.875; body.add_child(cs)
	body.floor_snap_length = 0.3; body.floor_max_angle = deg_to_rad(46.0); body.safe_margin = 0.01
	root.add_child(body)
	_run.call_deferred()

func _run() -> void:
	_apply_default()
	for i in 10: await physics_frame
	res["default"] = await _run_legs("default")
	_apply_event()
	for i in 10: await physics_frame
	res["event"] = await _run_legs("event")
	res["all_pass"] = res["default"]["_summary"]["all_pass"] and res["event"]["_summary"]["all_pass"]
	var f := FileAccess.open("res://tavern_walker_report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	print("TAVWALK4 ", JSON.stringify(res.get("default", {}).get("_summary", {}), ""), " ", JSON.stringify(res.get("event", {}).get("_summary", {}), ""))
	quit(0)

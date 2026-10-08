extends SceneTree
## TEMPORARY headless walker test for INT_TAVERN (NOT godot-pier): loads glb/INT_TAVERN.glb (its -convcolonly colliders),
## a CharacterBody3D capsule (r 0.3, h 1.75, 1.4 m/s) walks scripted legs between the empties.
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
var res := {}
func _initialize() -> void:
	var sc: PackedScene = load("res://assets/INT_TAVERN.glb")
	var inst := sc.instantiate(); root.add_child(inst)
	var n := 0
	for c in inst.find_children("*", "CollisionShape3D", true, false): n += 1
	res["collision_shapes"] = n
	body = CharacterBody3D.new()
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.3; cap.height = 1.75
	cs.shape = cap; cs.position.y = 0.875; body.add_child(cs)
	body.floor_snap_length = 0.3; body.floor_max_angle = deg_to_rad(46.0); body.safe_margin = 0.01
	root.add_child(body)
	_run.call_deferred()
func _run() -> void:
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
		res[L[0]] = {"expect": L[3], "end": [snappedf(p2.x, 0.001), snappedf(p2.y, 0.001), snappedf(p2.z, 0.001)], "dist_to_target": snappedf(dist, 0.001),
			"y_min": snappedf(ymin, 0.001), "y_max": snappedf(ymax, 0.001), "time_s": snappedf(t, 0.01), "pass": ok}
	var f := FileAccess.open("res://tavern_walker_report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	print("TAVWALK ", JSON.stringify(res))
	quit(0)

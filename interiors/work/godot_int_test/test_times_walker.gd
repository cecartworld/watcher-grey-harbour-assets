extends SceneTree
## TEMPORARY headless walker test for INT_TIMES (NOT godot-pier): loads glb/INT_TIMES.glb (its -convcolonly colliders),
## a CharacterBody3D capsule (r 0.3, h 1.75, 1.4 m/s) walks scripted legs between the empties.
var body: CharacterBody3D
const SI := Vector3(15.18, 0.05, 28.05)
var legs := [
	["spawn_to_counter_ia", SI, [Vector3(15.7, 0, 29.15)], "reach"],
	["counter_push", Vector3(15.7, 0.05, 29.15), [Vector3(15.7, 0, 30.6)], "blocked"],
	["spawn_to_typewriter_ia", SI, [Vector3(14.2, 0, 28.8), Vector3(13.0, 0, 28.75)], "reach"],
	["spawn_to_wallphone_ia", SI, [Vector3(16.75, 0, 29.0)], "reach"],
	["spawn_to_frontpages_east_ia", SI, [Vector3(16.35, 0, 29.0)], "reach"],
	["spawn_to_todays_issue_ia", SI, [Vector3(14.0, 0, 29.0), Vector3(10.1, 0, 29.0)], "reach"],
	["issue_to_backissue_rack_ia", Vector3(10.1, 0.05, 29.0), [Vector3(9.75, 0, 28.1)], "reach"],
	["rack_to_frontpages_ia", Vector3(9.75, 0.05, 28.1), [Vector3(9.9, 0, 28.55)], "reach"],
	["spawn_to_ticker_ia", SI, [Vector3(14.0, 0, 29.0), Vector3(11.2, 0, 28.9), Vector3(10.9, 0, 28.0)], "reach"],
	["front_wall_push", SI, [Vector3(15.18, 0, 26.0)], "blocked"],
	["spawn_to_press_ia", SI, [Vector3(14.0, 0, 29.1), Vector3(12.7, 0, 29.3), Vector3(12.7, 0, 30.65), Vector3(15.7, 0, 30.7), Vector3(15.7, 0, 32.17)], "reach"],
	["press_to_candlestick_ia", Vector3(15.7, 0.05, 32.17), [Vector3(15.75, 0, 30.75)], "reach"],
	["hall_to_linotype_ia", Vector3(12.7, 0.05, 30.65), [Vector3(12.7, 0, 31.36), Vector3(10.75, 0, 31.36), Vector3(10.75, 0, 32.45)], "reach"],
	["linotype_to_typecases_ia", Vector3(10.75, 0.05, 32.45), [Vector3(10.75, 0, 33.45), Vector3(10.4, 0, 33.45)], "reach"],
	["typecases_to_cabinets_ia", Vector3(10.4, 0.05, 33.45), [Vector3(12.7, 0, 33.45)], "reach"],
	["press_push", Vector3(12.7, 0.05, 31.36), [Vector3(12.7, 0, 32.4)], "blocked"],
	["stairs_push", Vector3(10.75, 0.05, 31.36), [Vector3(10.75, 0, 30.4)], "blocked"],
	["partition_push", Vector3(15.7, 0.05, 30.7), [Vector3(15.7, 0, 29.9)], "blocked"],
	["paper_stock_push", Vector3(12.7, 0.05, 33.45), [Vector3(16.6, 0, 33.45)], "blocked"],
	["back_to_spawn", Vector3(12.7, 0.05, 30.65), [Vector3(12.7, 0, 29.3), SI], "reach"],
]
var res := {}
func _initialize() -> void:
	var sc: PackedScene = load("res://assets/INT_TIMES.glb")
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
	var f := FileAccess.open("res://times_walker_report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	print("TIMESWALK ", JSON.stringify(res))
	quit(0)

extends SceneTree
## TEMPORARY headless walker test (v6.1, NOT godot-pier): v6.1 colliders only; a CharacterBody3D capsule (r 0.3, h 1.75,
## 1.4 m/s, floor snap, max floor angle 46 deg) walks scripted legs. Reports where each leg ends and whether it stayed up.
var body: CharacterBody3D
var legs := [
	["pier_to_door", Vector3(0.0, 0.05, -25.8), [Vector3(-1.0, 0, -26.0), Vector3(-1.71, 0, -26.15)], "reach"],
	["door_push", Vector3(-1.71, 0.3, -26.15), [Vector3(-3.0, 0, -26.4)], "blocked"],
	["off_south_west", Vector3(-1.75, 0.05, -25.0), [Vector3(-3.2, 0, -24.8)], "blocked"],
	["off_south", Vector3(-1.8, 0.05, -25.6), [Vector3(-1.8, 0, -23.6)], "blocked"],
	["north_rail", Vector3(-1.9, 0.05, -26.5), [Vector3(-1.9, 0, -27.8)], "blocked"],
	["door_to_pier", Vector3(-1.71, 0.3, -26.15), [Vector3(-1.0, 0, -26.0), Vector3(0.3, 0, -25.6)], "reach"],
]
var res := {}
func _initialize() -> void:
	var cols: PackedScene = load("res://assets/harbour-world-v6-colliders.glb")
	root.add_child(cols.instantiate())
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
			while t < 25.0:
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
		res[L[0]] = {"expect": L[3], "end": [snappedf(p2.x, 0.001), snappedf(p2.y, 0.001), snappedf(p2.z, 0.001)], "dist_to_target": snappedf(dist, 0.001),
			"y_min": snappedf(ymin, 0.001), "y_max": snappedf(ymax, 0.001), "time_s": snappedf(t, 0.01), "on_floor": body.is_on_floor(), "pass": ok}
	var f := FileAccess.open("res://shack_walker_report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	print("SHACKWALK ", JSON.stringify(res))
	quit(0)

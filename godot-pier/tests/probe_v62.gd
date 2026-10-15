extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 30:
		await physics_frame
	var ss: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	for x in [15.18, -15.215, -15.5, -0.065]:
		for y in [0.3, 1.0, 1.8]:
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, y, 20.0 if x != -0.065 else 28.0), Vector3(x, y, 40.0))
			var r := ss.intersect_ray(q)
			print("PROBE front x=%.3f y=%.1f -> %s %s" % [x, y, str(r.get("position")), str(r.get("collider").name if r.has("collider") else "")])
		var q2 := PhysicsRayQueryParameters3D.create(Vector3(x, 3.0, 25.8 if x != -0.065 else 33.9), Vector3(x, -2.0, 25.8 if x != -0.065 else 33.9))
		var r2 := ss.intersect_ray(q2)
		print("PROBE step x=%.3f -> %s %s" % [x, str(r2.get("position")), str(r2.get("collider").name if r2.has("collider") else "")])
	for z in [50.6, 51.0, 51.5, 52.0, 52.5, 53.0, 53.4]:
		for x in [-9.2, -8.86, -8.4, -7.96, -7.6]:
			var q3 := PhysicsRayQueryParameters3D.create(Vector3(x, 20.0, z), Vector3(x, 0.0, z))
			var r3 := ss.intersect_ray(q3)
			print("PROBE apron x=%.2f z=%.2f -> y %s %s" % [x, z, str(snappedf(r3.get("position", Vector3(0, -99, 0)).y, 0.01)), str(r3.get("collider").name if r3.has("collider") else "")])
	quit(0)

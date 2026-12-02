extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_small_ship.gd -- OUTDIR
## CEC t232u: pier gap, side-on sails, leveled bow.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("shot ", path)

func _aabb(holder: Node3D) -> AABB:
	var ab := AABB(); var first := true
	for mmi in holder.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := (mmi as MultiMeshInstance3D).multimesh
		var local: AABB = mm.mesh.get_aabb()
		for i in mm.instance_count:
			var xf := (mmi as Node3D).global_transform * mm.get_instance_transform(i)
			var a := xf * local
			ab = a if first else ab.merge(a); first = false
	return ab

func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 20: await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 12: await process_frame
	var ship := world.main.get_node_or_null("PropDressing/Prop_small_ship") as Node3D
	if ship == null:
		print("SMALL_SHIP retired; the canoe is preview_sea_scorpions_fisherman.gd")
		quit()
		return
	var ab := _aabb(ship)
	var c := ab.get_center()
	var gap := -13.5 - (ab.position.x + ab.size.x)
	print("SMALL_SHIP aabb ", ab, " centre ", c, " rail_gap ", gap, " meshes ", ship.get_child_count())
	# From the middle pier, the view the box shot was taken from: ship to port, pier running seaward.
	await _shot(world, o + "/01_pier_gap.png", Vector3(-11.3, 1.65, c.z + 7.5), c + Vector3(0.2, 0.2, -1.0), 50.0)
	# Broadside along the sail normal (local +Z after the 60° yaw points east-of-north).
	var side := Vector3(0.866, 0.0, 0.5)
	await _shot(world, o + "/02_sails_side.png", c + side * 11.0 + Vector3(0, 2.4, 0), c + Vector3(0, 0.9, 0), 36.0)
	# Outside the hull, at the waterline, looking along the bow. The hull's west end is the low-x corner.
	await _shot(world, o + "/03_bow_waterline.png", Vector3(ab.position.x - 3.5, -0.9, ab.end.z + 2.0), Vector3(ab.position.x + 4.0, -1.55, ab.end.z - 3.0), 42.0)
	quit()

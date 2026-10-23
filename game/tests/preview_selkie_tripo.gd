extends SceneTree
## xvfb: godot --path game -s res://tests/preview_selkie_tripo.gd -- OUTDIR
## Standalone Selkie Tripo preview (harbour-finish-selkie-tripo). Does NOT touch main.tscn: Selkie is instanced at
## runtime beside the Watcher on the pier, shot at noon + dark (front / 3-4 / back), then the Watcher's Kimodo walk
## (same 53-bone Human.rig_export) is retargeted onto her and rendered in place.
const SELKIE := "res://assets/selkie/selkie-tripo.glb"
const WALK_GLB := "res://assets/watcher/watcher_walk_kimodo.glb"
const WALK_NAME := "Watcher_Walk_Kimodo"
const CYCLE_S := 41.0 / 24.0
const SCALE := 0.87   # Watcher cleanup scaled the rig x0.87 for Selkie (1.70 m)
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _walk_anim(sel: Node3D, ap: AnimationPlayer) -> Animation:
	var skel := sel.find_child("*", true, false) as Node
	skel = sel.find_children("*", "Skeleton3D", true, false)[0]
	var sp := str(ap.get_node(ap.root_node).get_path_to(skel))
	var src: Node = load(WALK_GLB).instantiate()
	var a: Animation = (src.find_child("AnimationPlayer", true, false) as AnimationPlayer).get_animation(WALK_NAME).duplicate(true)
	src.free()
	var t0 := a.length - CYCLE_S
	for t in range(a.get_track_count() - 1, -1, -1):
		var parts := str(a.track_get_path(t)).split(":")
		if parts.size() < 2: a.remove_track(t); continue
		# rotations only: the Watcher pelvis position keys are in his rest space and throw her off the pier (bone offsets differ: arm chain refitted, rig x0.87)
		if a.track_get_type(t) == Animation.TYPE_SCALE_3D or (a.track_get_type(t) == Animation.TYPE_POSITION_3D):
			a.remove_track(t); continue
		a.track_set_path(t, NodePath(sp + ":" + parts[1]))
	for t in a.get_track_count():
		for k in range(a.track_get_key_count(t) - 1, -1, -1):
			if a.track_get_key_time(t, k) < t0 - 0.001: a.track_remove_key(t, k)
		for k in a.track_get_key_count(t): a.track_set_key_time(t, k, a.track_get_key_time(t, k) - t0)
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D:
			var n := a.track_get_key_count(t)
			var p0: Vector3 = a.track_get_key_value(t, 0); var dr: Vector3 = a.track_get_key_value(t, n - 1) - p0; dr.z = 0
			for k in n:
				var v: Vector3 = a.track_get_key_value(t, k) - dr * (float(k) / max(n - 1, 1))
				a.track_set_key_value(t, k, v * SCALE)
	a.length = CYCLE_S
	a.loop_mode = Animation.LOOP_LINEAR
	return a
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(o + "/walk")
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	var w: Node3D = m.get_node("Watcher")
	var fwd: Vector3 = w.global_transform.basis.z.normalized()
	var side: Vector3 = fwd.cross(Vector3.UP).normalized()
	var sel: Node3D = load(SELKIE).instantiate()
	m.add_child(sel)
	var sp: Vector3 = w.global_position + side * 1.6
	sel.global_position = sp
	sel.look_at(sp + fwd, Vector3.UP, true)   # glTF front (+Z) toward the camera side
	var tris := 0
	for mi in sel.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		for s in mesh.get_surface_count(): tris += mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size() / 3
	print("[selkie] tris=%d meshes=%d" % [tris, sel.find_children("*", "MeshInstance3D", true, false).size()])
	var c := sp + Vector3(0, 0.9, 0)
	for period in ([] if OS.get_environment("SELKIE_WALK_ONLY") == "1" else ["noon", "dark"]):
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		await _shot(world, "%s/%s_front.png" % [o, period], c + fwd * 3.2 + Vector3(0, 0.5, 0), c, 40.0)
		await _shot(world, "%s/%s_34.png" % [o, period], c + (fwd + side).normalized() * 3.2 + Vector3(0, 0.5, 0), c, 40.0)
		await _shot(world, "%s/%s_back.png" % [o, period], c - fwd * 3.2 + Vector3(0, 0.5, 0), c, 40.0)
		await _shot(world, "%s/%s_face.png" % [o, period], sp + Vector3(0, 1.55, 0) + fwd * 0.9, sp + Vector3(0, 1.5, 0), 35.0)
		await _shot(world, "%s/%s_wide.png" % [o, period], c + fwd * 6.0 - side * 1.0 + Vector3(0, 0.8, 0), c - side * 0.8, 50.0)
	m.day_night.set_period("noon", true)
	var ap := AnimationPlayer.new(); sel.add_child(ap)
	var lib := AnimationLibrary.new(); lib.add_animation("walk", _walk_anim(sel, ap)); ap.add_animation_library("", lib)
	ap.play("walk")
	w.visible = false
	for i in 10: await process_frame
	for f in 82:
		await process_frame
		var cam := c + (fwd + side * 1.4).normalized() * 3.4 + Vector3(0, 0.3, 0)
		world.set_camera(cam, c, 40.0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/walk/f_%04d.png" % [o, f])
	quit()

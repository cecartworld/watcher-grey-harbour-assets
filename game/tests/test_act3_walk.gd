extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_act3_walk.gd
## Act 3 Watcher: Kimodo walk clip loaded + in place + looping, plays when moving, idle when still;
## Beach drops the "The Watcher" hotspot in Act 3.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m); if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 5: await process_frame
	world.apply_act(3)
	var ap: AnimationPlayer = world._anim
	ok(ap != null and ap.has_animation("Watcher_Walk_Kimodo"), "Kimodo walk added to the Watcher's AnimationPlayer")
	var a: Animation = ap.get_animation("Watcher_Walk_Kimodo")
	ok(a.loop_mode == Animation.LOOP_LINEAR and a.length > 1.0 and a.length < 2.5, "one looping stride cycle (%.2f s)" % a.length)
	var bound := 0
	var skel: Skeleton3D = ap.get_node(ap.root_node).find_child("Skeleton3D", true, false)
	for t in a.get_track_count():
		var bn := str(a.track_get_path(t)).split(":")
		if bn.size() > 1 and skel.find_bone(bn[1]) >= 0 and ap.get_node(ap.root_node).get_node_or_null(bn[0]) == skel: bound += 1
	ok(bound >= a.get_track_count() * 0.9, "tracks bound to the Watcher skeleton (%d/%d)" % [bound, a.get_track_count()])
	for t in a.get_track_count():
		if str(a.track_get_path(t)).ends_with(":pelvis") and a.track_get_type(t) == Animation.TYPE_POSITION_3D:
			var p0: Vector3 = a.track_get_key_value(t, 0); var p1: Vector3 = a.track_get_key_value(t, a.track_get_key_count(t) - 1)
			ok(Vector2(p1.x - p0.x, p1.y - p0.y).length() < 0.02, "in place: pelvis horizontal drift removed")
	ok(world.walk_speed_native != 0.7 and world.walk_speed_native > 0.3 and world.walk_speed_native < 1.5, "native stride speed %.2f m/s" % world.walk_speed_native)
	for i in 10: await physics_frame
	ok(not world.walking and ap.current_animation == world._idle, "standing still: idle (%s)" % ap.current_animation)
	world.place_player(Vector3(30, 0.2, 28)); world.walk_to(Vector3(36, 0, 28))
	for i in 30: await physics_frame
	ok(world.walking and ap.current_animation == "Watcher_Walk_Kimodo", "moving: walk (%s, speed_scale %.2f)" % [ap.current_animation, ap.speed_scale])
	world.target = Vector3.INF
	for i in 60: await physics_frame
	ok(not world.walking and ap.current_animation == world._idle, "stopped: back to idle")
	ok(world.player.movement_speed <= 1.5, "Act 3 walking pace %.1f m/s" % world.player.movement_speed)
	var src := FileAccess.get_file_as_string("res://game/rooms/beach/room_beach.gd")
	ok("Globals.act >= 3" in src and "d[0] != \"The Watcher\"" in src, "Beach drops The Watcher hotspot in Act 3")
	ok(FileAccess.get_file_as_bytes("res://assets/watcher/watcher_walk_kimodo.glb").size() < 200000, "walk asset light for phones")
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)

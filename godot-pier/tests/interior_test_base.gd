extends SceneTree
## Shared steps for tests/test_interior_times.gd and test_interior_arcade.gd (the v6.1 test_interior_tavern pattern):
## walk up the quay (background load), walk into the doorway, SpawnIn at the POCKET, town hidden + paused,
## HarbourAudio indoors; walk round with the camera kept inside the room; walk back out -> SpawnOut, town back;
## a tap on the door goes in again.

var main: Node
var p: CharacterBody3D
var door
var it: Node3D
var ha: Node
var ok := true


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	pass


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(label: String, cond: bool, extra := "") -> void:
	print("%-62s %s %s" % [label, "ok" if cond else "FAIL", extra])
	ok = ok and cond


func _walk_until(dir: Vector2, max_s: float, cond: Callable, steer := Callable()) -> bool:
	for i in int(max_s * 60.0):
		p.autopilot_input = steer.call() if steer.is_valid() else dir
		await physics_frame
		if cond.call():
			p.autopilot_input = Vector2.ZERO
			return true
	p.autopilot_input = Vector2.ZERO
	return false


## the zone HarbourAudio would play (top of its zone stack, as _update_zone picks it); current_zone itself only
## changes once Cornelius gives the zone tracks in npc_config.cfg
func _ha_best() -> String:
	if ha == null:
		return ""
	var best: Node = null
	for z in ha.get("_zone_stack"):
		if is_instance_valid(z) and (best == null or z.music_priority >= best.music_priority):
			best = z
	return String(best.zone_name) if best else String(ha.default_zone)


func _press_interact() -> void:
	for pressed in [true, false]:
		var ev := InputEventAction.new()
		ev.action = "interact"
		ev.pressed = pressed
		root.push_input(ev)
		await physics_frame


func _tap(sp: Vector2) -> void:
	for pressed in [true, false]:
		var ev := InputEventScreenTouch.new()
		ev.position = sp
		ev.pressed = pressed
		root.push_input(ev, true)   # viewport coordinates
		await physics_frame


func _boot(door_name: String) -> void:
	create_timer(300.0).timeout.connect(func() -> void:
		print("RESULT: FAIL (watchdog 300 s)")
		quit(1))
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(30)
	p = main.get_node("Player")
	p.view = null                       # autopilot input in world axes (y = +Z)
	door = main.get_node_or_null(door_name)
	if door == null:
		print("RESULT: FAIL (no %s)" % door_name)
		quit(1)
		await create_timer(5.0).timeout
	ha = root.get_node_or_null("HarbourAudio")


## from `start` on the quay walk +Z into the doorway; checks the load, entry, spawn, hidden town, audio, exit trigger
func _walk_in(start: Vector3, label: String) -> void:
	var town: Node3D = main.get_node("Town")
	p.global_position = start
	await _frames(40)
	_check("background load requested within 12 m", door.requested)
	await _frames(60)
	_check("scene loaded before the door", door.load_ms >= 0, "(%d ms)" % door.load_ms)
	var t0 := Time.get_ticks_msec()
	var got_in: bool = await _walk_until(Vector2(0, 1), 10.0, func() -> bool: return door.inside)
	_check("walk-in trigger enters (no key)", got_in, "(%.1f s, last outside pos %s)" % [(Time.get_ticks_msec() - t0) / 1000.0, p.global_position])
	await _frames(40)
	it = door.interior
	if it == null:
		_check("interior instanced", false)
		return
	var spawn: Vector3 = it.empty_global(door.prefix + "_SpawnIn")
	_check("player at SpawnIn (+POCKET %s)" % door.POCKET, p.global_position.distance_to(spawn) < 0.4, "pos %s spawn %s" % [p.global_position, spawn])
	_check("town hidden + paused, not freed", is_instance_valid(town) and not town.visible and town.process_mode == Node.PROCESS_MODE_DISABLED and door.town_hidden > 5, "(%d nodes)" % door.town_hidden)
	_check("other doors not hidden (group interior_sys)", main.get_node("InteriorDoor").process_mode != Node.PROCESS_MODE_DISABLED)
	var tc: Node = main.get_node_or_null("TownColliders")
	_check("town colliders out of physics (disabled)", tc == null or not tc.can_process())
	_check("HarbourAudio indoors", ha == null or ha.indoors, "" if ha == null else "(zone %s)" % ha.current_zone)
	print("  %s: %d tris, %d surfaces; music zones (world) %s" % [label, it.tris, it.draw_surfaces, str(it.zones_world())])
	var ex: Area3D = it.exit_area
	var exs: Vector3 = ((ex.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
	_check("exit trigger >= 0.6 m deep", exs.z >= 0.6, "(%s at %s)" % [exs, ex.global_position])


## walk legs in world axes; the floor must hold and the camera stay inside lo..hi (room coordinates)
func _walk_room(legs: Array, lo_r: Vector3, hi_r: Vector3) -> void:
	var cam: Camera3D = main.get_node("View/Camera")
	var cam_ok := true
	var worst := ""
	var on_floor := 0
	var frames := 0
	var lo: Vector3 = it.global_position + lo_r
	var hi: Vector3 = it.global_position + hi_r
	for leg in legs:
		for i in int(leg[1] * 60.0):
			p.autopilot_input = leg[0]
			await physics_frame
			frames += 1
			if p.is_on_floor():
				on_floor += 1
			var c := cam.global_position
			if i > 20 and (c.x < lo.x or c.x > hi.x or c.z < lo.z or c.z > hi.z or c.y > hi.y):
				cam_ok = false
				worst = "cam %s (room %s)" % [c, c - it.global_position]
	p.autopilot_input = Vector2.ZERO
	await _frames(20)
	_check("floor holds inside", on_floor > frames * 0.9 and absf(p.global_position.y) < 0.2, "(y %.3f, %d/%d on floor)" % [p.global_position.y, on_floor, frames])
	_check("camera stays inside the room", cam_ok, worst)
	_check("still inside (no early exit)", door.inside)


func _walk_out() -> void:
	var town: Node3D = main.get_node("Town")
	await _frames(30)
	var target: Vector3 = it.empty_global(door.prefix + "_DoorOut")
	var got_out: bool = await _walk_until(Vector2(0, -1), 12.0, func() -> bool: return not door.inside,
		func() -> Vector2: return Vector2(clampf((target.x - p.global_position.x) * 2.0, -0.7, 0.7), -1))
	await _frames(40)
	var so: Vector3 = it.empty_pos(door.prefix + "_SpawnOut")
	_check("exit trigger leaves", got_out)
	_check("player at SpawnOut", Vector2(p.global_position.x - so.x, p.global_position.z - so.z).length() < 0.45, "pos %s" % p.global_position)
	_check("town shown + running again", town.visible and town.can_process() and main.get_node("Harbour").visible)
	_check("HarbourAudio outdoors", ha == null or not ha.indoors, "" if ha == null else "(zone %s)" % ha.current_zone)
	_check("interior kept loaded, hidden + disabled", is_instance_valid(it) and not it.visible and it.process_mode == Node.PROCESS_MODE_DISABLED)


func _tap_in_and_leave() -> void:
	await _frames(70)
	var c3d: Camera3D = main.get_viewport().get_camera_3d()
	var sp := c3d.unproject_position(door.DOOR + Vector3(0, 1.1, 0))
	await _tap(sp)
	await _frames(60)
	_check("tap on the door enters", door.inside, "(tap at %s)" % sp)
	await _frames(70)
	door.leave()
	await _frames(60)
	_check("leave again", not door.inside and door.entries == 2 and door.exits == 2, "(entries %d exits %d)" % [door.entries, door.exits])

extends SceneTree
## Headless walk test for the cliff stairs (three switchback flights + landings, invisible ramp colliders built by
## main.gd from assets/town/town_lamps.json "stairs"):  godot --headless --path . -s res://tests/test_stairs.gd
## Walks from the stair foot up flight 1 -> landing 1 -> flight 2 -> landing 2 -> flight 3 -> the top landing and
## along it toward the cliff top, then all the way back down, checking the height reached at each stage.

var _ok := true
var p: CharacterBody3D


func _initialize() -> void:
	_run.call_deferred()


func _walk(dir: Vector2, until: Callable, max_sec: float) -> float:
	p.autopilot_input = dir
	var t := 0.0
	while t < max_sec and not until.call():
		await physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	p.autopilot_input = Vector2.ZERO
	if t >= max_sec:   # report what stopped us
		for i in p.get_slide_collision_count():
			var c := p.get_slide_collision(i)
			print("   blocked by %s normal=%s at %s" % [(c.get_collider() as Node).get_path() if c.get_collider() is Node else c.get_collider(), c.get_normal(), c.get_position()])
	return t


func _check(label: String, min_y: float) -> void:
	for i in 20:
		await physics_frame
	var ok := p.global_position.y > min_y and p.is_on_floor()
	print("%-28s pos=%s on_floor=%s %s" % [label, p.global_position, p.is_on_floor(), "ok" if ok else "FAIL (want y > %.2f)" % min_y])
	if not ok:
		_ok = false


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	p = main.get_node("Player")
	p.view = null              # world-aligned input for the test
	p.movement_speed = 2.6
	var ramps: int = main._ramps.size()
	print("stair ramps: ", ramps)
	if ramps != 3 and not main._town_v4:   # v4: Ops' colliders GLB carries the 37.5 deg ramps instead
		_ok = false
		print("FAIL: expected 3 stair ramps")
	p.global_position = Vector3(-13.2, 0.3, 43.18)
	for i in 40:
		await physics_frame
	await _check("stair foot", -0.2)
	var t := await _walk(Vector2(1, 0), func(): return p.global_position.x > -7.4, 8.0)
	await _check("landing 1 (%.1fs)" % t, 3.5)
	await _walk(Vector2(0, 1), func(): return p.global_position.z > 44.5, 3.0)
	t = await _walk(Vector2(-1, 0), func(): return p.global_position.x < -12.9, 8.0)
	await _check("landing 2 (%.1fs)" % t, 7.5)
	await _walk(Vector2(0, 1), func(): return p.global_position.z > 45.8, 3.0)
	t = await _walk(Vector2(1, 0), func(): return p.global_position.x > -7.3, 8.0)
	await _check("top landing (%.1fs)" % t, 11.5)
	t = await _walk(Vector2(0, 1), func(): return p.global_position.z > 50.5, 6.0)
	await _check("along the top (%.1fs)" % t, 11.5)
	# and back down again
	await _walk(Vector2(0, -1), func(): return p.global_position.z < 46.1, 6.0)
	t = await _walk(Vector2(-1, 0), func(): return p.global_position.x < -12.9, 8.0)
	await _check("down to landing 2 (%.1fs)" % t, 7.5)
	await _walk(Vector2(0, -1), func(): return p.global_position.z < 44.5, 3.0)
	t = await _walk(Vector2(1, 0), func(): return p.global_position.x > -7.4, 8.0)
	await _check("down to landing 1 (%.1fs)" % t, 3.5)
	await _walk(Vector2(0, -1), func(): return p.global_position.z < 43.2, 3.0)
	t = await _walk(Vector2(-1, 0), func(): return p.global_position.x < -13.0, 8.0)
	await _check("back at the foot (%.1fs)" % t, -0.2)
	if p.global_position.y > 0.5:
		_ok = false
		print("FAIL: did not get back down")
	print("RESULT: %s" % ("PASS" if _ok else "FAIL"))
	quit(0 if _ok else 1)

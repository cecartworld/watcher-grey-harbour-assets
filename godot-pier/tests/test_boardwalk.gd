extends SceneTree
## Headless test for the beach boardwalk (v5: Ops ramped the ledges, COL_V5_BeachBoardwalkRamp_0..4):  godot --headless --path . -s res://tests/test_boardwalk.gd
## Its collider boxes stand ~0.3 m proud of the shingle. The player's step-up (player.gd step_height 0.42)
## must carry the ghost from the shingle up onto the boards side-on, along them, and back down.

var _ok := true


func _initialize() -> void:
	_run.call_deferred()


func _walk(p: CharacterBody3D, dir: Vector2, until: Callable, max_sec: float) -> float:
	p.autopilot_input = dir
	var t := 0.0
	while t < max_sec and not until.call():
		await physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	p.autopilot_input = Vector2.ZERO
	return t


func _check(label: String, p: CharacterBody3D, cond: bool, t: float) -> void:
	print("%-26s pos=%s on_floor=%s (%.1fs) %s" % [label, p.global_position, p.is_on_floor(), t, "ok" if cond else "FAIL"])
	if not cond:
		_ok = false


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var p: CharacterBody3D = main.get_node("Player")
	p.view = null
	p.movement_speed = 2.6
	if not main.has_node("TownColliders"):
		print("SKIP: v3 town (no boardwalk colliders)")
		quit(0)
		return
	var seg: StaticBody3D = main.get_node("TownColliders").find_child("GH_COL_V5_BeachBoardwalkRamp_3", true, false)
	_check("boardwalk collider", p, seg != null, 0.0)
	if seg == null:
		print("RESULT: FAIL")
		quit(1)
		return
	# boardwalk segment 3: centre ~(28.2, -0.50, 28.9), top ~-0.35, running along (0.91, 0, -0.41)
	var perp := Vector2(0.41, 0.91)           # landward, across the boards
	var along := Vector2(-0.91, 0.41)         # towards the step bridge
	p.global_position = Vector3(28.2 - perp.x * 2.5, 0.4, 28.9 - perp.y * 2.5)
	for i in 60:
		await physics_frame
	var shingle := p.global_position.y
	_check("on the shingle", p, p.is_on_floor() and shingle < -0.45, 0.0)
	var t := await _walk(p, perp, func(): return p.global_position.y > shingle + 0.2 and p.is_on_floor() and (Vector2(p.global_position.x, p.global_position.z) - Vector2(28.2, 28.9)).dot(perp) > -0.2, 4.0)
	_check("stepped up onto the boards", p, p.global_position.y > shingle + 0.2 and t < 4.0, t)
	t = await _walk(p, along, func(): return p.global_position.x < 24.6, 4.0)
	_check("along the boards", p, p.global_position.x < 24.6 and p.global_position.y > -0.45, t)
	t = await _walk(p, -perp, func(): return p.global_position.y < -0.6 and p.is_on_floor(), 4.0)
	_check("back down to the shingle", p, p.global_position.y < -0.6 and t < 4.0, t)
	print("RESULT: %s" % ("PASS" if _ok else "FAIL"))
	quit(0 if _ok else 1)

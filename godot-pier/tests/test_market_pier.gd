extends SceneTree
## The Market pier (scripts/market_pier.gd): step off the main pier's east side at z 6 onto the branch, walk the
## aisle to the bottled-fog booth at the far end, check the booth counters and rails stop you, and that the main
## pier's east rail still holds away from the junction.
##   godot --headless --path . -s res://tests/test_market_pier.gd

var p: CharacterBody3D
var ok := true


func _initialize() -> void:
	_run.call_deferred()


func _walk(dir: Vector2, sec: float) -> void:
	p.autopilot_input = dir
	for i in int(sec * Engine.physics_ticks_per_second):
		await physics_frame
	p.autopilot_input = Vector2.ZERO
	for i in 10:
		await physics_frame


func _check(label: String, cond: bool) -> void:
	print("%-44s pos=%s floor=%s %s" % [label, p.global_position, p.is_on_floor(), "ok" if cond else "FAIL"])
	ok = ok and cond


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	p = main.get_node("Player")
	p.view = null
	p.movement_speed = 2.6
	p.global_position = Vector3(0, 0.3, 6.0)
	for i in 30: await physics_frame
	# 1. east off the pier, through the entrance arch, down the aisle to the far booth (its counter at x ~12.3 since v5)
	await _walk(Vector2(1, 0), 6.0)
	_check("down the aisle to the fog booth (x 11..12.4)", p.global_position.x > 11.0 and p.global_position.x < 12.4 and p.global_position.y > -0.15 and p.is_on_floor())
	# 2. sideways into a booth counter (south row, front at z 4.34): stopped in the aisle
	await _walk(Vector2(0, -1), 2.0)
	_check("south booth counter stops you (z > 4.2)", p.global_position.z > 4.2 and p.global_position.y > -0.15)
	await _walk(Vector2(0, 1), 3.0)
	_check("north booth counter stops you (z < 7.8)", p.global_position.z < 7.8 and p.global_position.y > -0.15)
	# 3. back to the main pier
	p.global_position = Vector3(8.0, 0.3, 6.0)
	for i in 20: await physics_frame
	await _walk(Vector2(-1, 0), 4.5)
	_check("back on the main pier (x < 1.2)", p.global_position.x < 1.2 and p.global_position.x > -1.4 and p.global_position.y > -0.15)
	# 4. the pier's east rail still holds either side of the junction
	for z in [0.5, 12.0, -20.0]:
		p.global_position = Vector3(0, 0.3, z)
		for i in 20: await physics_frame
		await _walk(Vector2(1, 0), 2.0)
		_check("east rail at z %.1f holds (x < 1.45)" % z, p.global_position.x < 1.45)
	# 4. v5 PIER_SLOT check: Ops' future pier slots (empties in town.glb, 2.78 m wide) must stay clear of the branch
	const MP := preload("res://scripts/market_pier.gd")
	for slot in ["PIER_SLOT_E1", "PIER_SLOT_W1", "PIER_SLOT_W2"]:
		var n := main.find_child(slot, true, false) as Node3D
		_check("%s found in the town" % slot, n != null)
		if n:
			var sx: float = n.global_position.x
			var gap: float = (sx - 1.39) - MP.X1 if sx > 0 else -1.0
			if sx > 0:
				print("  %s x %.2f..%.2f, Market pier ends at x %.2f: clear by %.2f m" % [slot, sx - 1.39, sx + 1.39, MP.X1, gap])
				_check("Market pier clear of %s (> 0.3 m)" % slot, gap > 0.3)
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

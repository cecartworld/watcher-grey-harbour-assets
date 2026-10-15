extends SceneTree
## The storehouse beside the pier (scripts/pier_shed.gd): walk off the deck across the plank landing up to
## the door, check the shed wall and the landing guards stop you, and that the rail still holds elsewhere.
##   godot --headless --path . -s res://tests/test_pier_shed.gd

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
	print("%-40s pos=%s floor=%s %s" % [label, p.global_position, p.is_on_floor(), "ok" if cond else "FAIL"])
	ok = ok and cond


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	p = main.get_node("Player")
	p.view = null
	p.movement_speed = 2.6
	# 1. from the deck centre opposite the door, glide west onto the landing and up to the door
	p.global_position = Vector3(0, 0.3, -25.6)
	for i in 30: await physics_frame
	await _walk(Vector2(-1, 0), 3.0)
	_check("at the door (x -1.6..-2.0)", p.global_position.x < -1.55 and p.global_position.x > -2.0 and p.global_position.y > -0.15 and p.is_on_floor())
	# 2. along the landing toward the town: the guard stops you at the shed corner
	await _walk(Vector2(0, 1), 2.0)
	_check("landing guard (z < -24.5)", p.global_position.z < -24.5 and p.global_position.y > -0.15)
	# 3. and the other way: the guard at the far side
	await _walk(Vector2(0, -1), 3.0)
	_check("landing guard far side (z > -27.0)", p.global_position.z > -27.0 and p.global_position.y > -0.15)
	# 4. the rail still holds away from the gap
	p.global_position = Vector3(0, 0.3, -20)
	for i in 30: await physics_frame
	await _walk(Vector2(-1, 0), 2.0)
	_check("west rail at z -20 holds (x > -1.45)", p.global_position.x > -1.45)
	p.global_position = Vector3(0, 0.3, -31)
	for i in 30: await physics_frame
	await _walk(Vector2(-1, 0), 2.0)
	_check("west rail at z -31 holds (x > -1.45)", p.global_position.x > -1.45)
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

extends SceneTree
## Headless walk test for the town (v3 or v4):  godot --headless --path . -s res://tests/test_town_walk.gd
## 1) the player stands on the plaza (trimesh ground from the town GLB's "-col" chunks),
## 2) walks from the plaza down onto the pier (no wall at the pier's landward end),
## 3) walking into the Ship Chandler's front (z = 34) is blocked by its wall collider.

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


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var p: CharacterBody3D = main.get_node("Player")
	p.movement_speed = 3.2
	# v3 kept trimesh "-col" chunks under Town; v4 instances town_colliders_v4.glb as TownColliders
	var cols := main.get_node("Town").find_children("*", "StaticBody3D", true, false).size()
	if main.has_node("TownColliders"):
		cols += main.get_node("TownColliders").find_children("*", "StaticBody3D", true, false).size()
	print("town static bodies: ", cols)
	if cols < 10:
		_ok = false
		print("FAIL: town colliders missing")
	for i in 60:
		await physics_frame
	print("start %s on_floor=%s" % [p.global_position, p.is_on_floor()])
	if not p.is_on_floor() or p.global_position.y < -0.5:
		_ok = false
		print("FAIL: not standing on the plaza")
	await _walk(p, Vector2(0, -1), func(): return p.global_position.z < 8.0, 12.0)
	print("after walking to the pier: %s" % p.global_position)
	if p.global_position.z > 8.0 or p.global_position.y < -0.5:
		_ok = false
		print("FAIL: could not walk from the town onto the pier")
	# v6.1: the Tavern (ex-Chandlery) door is now the way into INT_TAVERN (tests/test_interior_tavern.gd); here it
	# stays a plain door so the walk checks the front's collider
	# (v6.2: the Times and Arcade doors too)
	for dn in ["InteriorDoor", "InteriorDoorTimes", "InteriorDoorArcade"]:
		if main.has_node(dn):
			main.get_node(dn).enabled = false
	await _walk(p, Vector2(0, 1), func(): return p.global_position.z > 36.0, 14.0)
	print("after walking into the chandlery: %s" % p.global_position)
	if p.global_position.z > 35.0:
		_ok = false
		print("FAIL: walked through the chandlery wall")
	print("RESULT: %s" % ("PASS" if _ok else "FAIL"))
	quit(0 if _ok else 1)

extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_act3_swap.gd
## Builds the demo world the Popochiu rooms use and checks the Act 3 body swap (Revenant -> Watcher).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m); if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 5: await process_frame
	var w: Node3D = world.main.get_node("Watcher")
	ok(w.get_parent() == world.main and world.player.get_node("Figure").visible, "acts 1-2: Revenant body, Watcher on the pier")
	world.apply_act(2)
	ok(not world.act3, "act 2 leaves the Revenant")
	world.apply_act(3)
	for i in 3: await physics_frame
	ok(w.get_parent() == world.player, "act 3: Watcher model is the player body")
	ok(not world.player.get_node("Figure").visible and not world.player.get_node("GhostLight").visible, "Revenant figure + ghost light hidden")
	ok(w.get_node_or_null("Body") == null and w.get_node_or_null("TalkZone") == null, "Watcher pier collider/talk zone removed")
	ok(w.get("look_target") == null, "Watcher no longer looks at the player (himself)")
	world.apply_act(3)
	ok(w.get_parent() == world.player, "apply_act idempotent")
	world.place_player(Vector3(30, 0.2, 28))
	world.walk_to(Vector3(33, 0, 28))
	for i in 60: await physics_frame
	var d := Vector2(w.global_position.x - world.player.global_position.x, w.global_position.z - world.player.global_position.z).length()
	ok(d < 0.01 and world.player.global_position.x > 30.3, "Watcher body moves with the player (moved %.2f m)" % (world.player.global_position.x - 30))
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)

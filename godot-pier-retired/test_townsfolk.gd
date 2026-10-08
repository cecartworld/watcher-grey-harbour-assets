extends SceneTree
## Townsfolk timing (scripts/townsfolk.gd): run 15 minutes of game time and check the two children on the shared
## beach loop never come within 2 m of each other, and that the adults' paces differ.
##   godot --headless --path . -s res://tests/test_townsfolk.gd

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var tf := Node3D.new()
	tf.set_script(load("res://scripts/townsfolk.gd"))
	root.add_child(tf)
	tf.set_process(false)
	await process_frame
	var girl: Node3D = tf.get_node("GirlPinafore")
	var boy: Node3D = tf.get_node("BoyCap")
	var min_d := INF
	var dt := 1.0 / 30.0
	var stops := 0
	for i in int(900.0 / dt):
		tf.step(dt)
		min_d = minf(min_d, girl.global_position.distance_to(boy.global_position))
	for f in tf._folk:
		print("  %-17s speed %.3f m/s kid=%s" % [f["node"].name, f["speed"], f["kid"]])
	var speeds := {}
	for f in tf._folk:
		speeds[snappedf(f["speed"], 0.001)] = true
	print("children: closest approach over 15 min = %.2f m" % min_d)
	var ok: bool = min_d > 2.0 and speeds.size() >= 6
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

extends SceneTree
## v6 render counters (needs a real renderer): draw calls / primitives / objects per frame at a few camera spots,
## with the v6 look and with F8's v5 look (no ink quad, no sky).
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 -s res://tests/look_perf_v6.gd

const SPOTS := {"street": [Vector3(-2, 1.5, 31), Vector3(-1, 1.0, 10)], "pier_head": [Vector3(0.5, 2.0, -40), Vector3(0, 0.5, -120)],
	"quay_east": [Vector3(20, 2.0, 22), Vector3(-10, 1.0, 22)], "bureau": [Vector3(43.5, 1.2, 30.4), Vector3(46.8, 0.0, 32.6)]}


func _initialize() -> void:
	_run.call_deferred()


func _m(id: int) -> int:
	return int(Performance.get_monitor(id))


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 30: await process_frame
	var view: Node3D = main.get_node("View")
	view.set_physics_process(false)
	var cam: Camera3D = view.get_node("Camera")
	var look: Node = main.get_node("LookV6")
	for v6 in [true, false]:
		look.set_v6(v6)
		for k in SPOTS:
			cam.global_position = SPOTS[k][0]
			cam.look_at(SPOTS[k][1], Vector3.UP)
			for i in 8: await process_frame
			print("perf look=%s %-10s draw_calls %4d  primitives %7d  objects %4d" % ["v6" if v6 else "v5", k,
				_m(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), _m(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), _m(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	quit(0)

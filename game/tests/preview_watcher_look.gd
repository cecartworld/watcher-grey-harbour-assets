extends SceneTree
## xvfb: godot --path game -s res://tests/preview_watcher_look.gd -- OUTDIR
## Before/after previews of the Watcher look (front, side, face) on a plain grey backdrop.
const NPC := preload("res://scripts/watcher_npc.gd")
const GLB := preload("res://assets/watcher/watcher-game.glb")
var out := "/tmp"
func _init() -> void: _run.call_deferred()
func _make() -> Node3D:
	var w := Node3D.new(); w.set_script(NPC)
	var m: Node3D = GLB.instantiate(); m.name = "Model"; w.add_child(m)
	var tz := Area3D.new(); tz.name = "TalkZone"; w.add_child(tz)
	return w
func _run() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 0: out = a[0]
	root.size = Vector2i(900, 1200)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.78, 0.78, 0.78)
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.62); env.environment.ambient_light_energy = 0.6
	root.add_child(env)
	for n in root.get_children():   # hide Popochiu GUI layers in previews
		if n is CanvasLayer: n.visible = false
		for c in n.get_children(): if c is CanvasLayer: c.visible = false
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-35, 30, 0); root.add_child(sun)
	var cam := Camera3D.new(); root.add_child(cam)
	var w := _make(); root.add_child(w)
	for i in 30: await process_frame
	await _shots(cam, "before")
	GHWatcherLook.apply(w)
	print("height %.4f m" % GHWatcherLook.height_of(w))
	for i in 10: await process_frame
	await _shots(cam, "after")
	quit()
func _shots(cam: Camera3D, tag: String) -> void:
	for v in [["front", Vector3(0, 1.0, 3.6), Vector3(0, 0.95, 0), 40.0], ["side", Vector3(3.6, 1.0, 0), Vector3(0, 0.95, 0), 40.0],
			["face", Vector3(0, 1.74, 0.75), Vector3(0, 1.70, 0), 30.0]]:
		cam.fov = v[3]; cam.look_at_from_position(v[1], v[2])
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/watcher_%s_%s.png" % [out, tag, v[0]])

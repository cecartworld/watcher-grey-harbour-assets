extends SceneTree
## v6.3 preview stills (CEC 10-16): sand Bureau, orange/red crabs, lighthouse peninsula. Needs a renderer:
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 -s res://tests/look_v63_stills.gd -- --out=DIR
var shots := [
	["v63_bureau_outside", Vector3(50.5, 1.4, 35.2), Vector3(46.8, 0.35, 32.6)],
	["v63_bureau_crabs_peek", Vector3(47.9, 0.9, 33.3), Vector3(46.8, 0.15, 32.6)],
	["v63_lighthouse_west", Vector3(-38, 9, -55), Vector3(-12.5, 5, -47)],
	["v63_lighthouse_from_sea", Vector3(-2, 7, -72), Vector3(-12.5, 6, -47)],
]
func _initialize(): _run.call_deferred()
func _run():
	var out := "res://docs/v6"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 30: await process_frame
	var b = main.get_node("BureauOfSand")
	print("[v63] sand_surfaces=", b.sand_surfaces, " crab_shells=", b.crab_shells, " peninsula=", main.has_node("LighthousePeninsula"))
	var sv := SubViewport.new(); sv.size = Vector2i(1280, 720); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.world_3d = main.get_viewport().world_3d; root.add_child(sv)
	var cam := Camera3D.new(); sv.add_child(cam); cam.current = true; cam.fov = 55; cam.far = 400
	for s in shots:
		for n in b._peek_nodes: n.visible = not String(s[0]).contains("peek")
		cam.global_position = s[1]; cam.look_at(s[2])
		for i in (90 if String(s[0]).contains("peek") else 20): await process_frame
		sv.get_texture().get_image().save_png(ProjectSettings.globalize_path(out) + "/" + s[0] + ".png")
		print("[v63] saved ", s[0])
	quit()

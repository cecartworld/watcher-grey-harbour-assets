extends SceneTree
## v6.2 PSY-CORP fade check: the rig from the beach (46, 1.75, 24) at noon and twilight, v6.1 vs v6.2 script.
## Renders 960x540 PNGs (needs a display: xvfb-run) and prints the rig's mean colour vs the fog colour.
const LOOKS := {
	"noon": {"bg": Color(0.71, 0.75, 0.79), "amb": Color(0.78, 0.8, 0.82), "amb_mul": 1.55, "fog": Color(0.73, 0.76, 0.79), "sun": Color(1.0, 0.95, 0.86), "sun_e": 1.5, "sun_from": Vector3(8, 30, 14)},
	"twilight": {"bg": Color(0.43, 0.47, 0.52), "amb": Color(0.5, 0.56, 0.64), "amb_mul": 1.0, "fog": Color(0.47, 0.51, 0.56), "sun": Color(0.72, 0.8, 0.93), "sun_e": 0.55, "sun_from": Vector3(-6, 14, -70)},
}
var res := {}
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	root.size = Vector2i(960, 540)
	for ver in ["v61", "v62"]:
		for per in ["noon", "twilight"]:
			var l: Dictionary = LOOKS[per]
			var scene := Node3D.new(); root.add_child(scene)
			var we := WorldEnvironment.new(); var env := Environment.new()
			env.background_mode = Environment.BG_COLOR; env.background_color = l["bg"]
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = l["amb"]; env.ambient_light_energy = 0.55 * l["amb_mul"]
			env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_exposure = 1.05
			env.fog_enabled = true; env.fog_light_color = l["fog"]; env.fog_density = 0.042 * 0.4
			we.environment = env; scene.add_child(we)
			var sun := DirectionalLight3D.new(); sun.light_color = l["sun"]; sun.light_energy = l["sun_e"]; scene.add_child(sun)
			sun.look_at_from_position(l["sun_from"], Vector3(0, 0, -20), Vector3.UP)
			var cam := Camera3D.new(); cam.fov = 20.0; cam.far = 1000.0; scene.add_child(cam)
			cam.look_at_from_position(Vector3(46, 1.75, 24), Vector3(2, 14, -236), Vector3.UP); cam.current = true
			var rig := Node3D.new(); rig.set_script(load("res://scripts/psycorp_rig%s.gd" % ("_v61" if ver == "v61" else "")))
			rig.set("glb_path", "res://psycorp/psycorp_rig_v6.glb"); rig.set("fog_color", l["fog"]); scene.add_child(rig)
			for i in 12: await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.save_png("res://out_%s_%s.png" % [ver, per])
			# rig pixels: those that differ from the background by > 0.02 (the rig is the only object)
			var bgc := img.get_pixel(5, 5); var s := Vector3.ZERO; var n := 0
			for y in range(0, 540, 2):
				for x in range(0, 960, 2):
					var c := img.get_pixel(x, y)
					if absf(c.r - bgc.r) + absf(c.g - bgc.g) + absf(c.b - bgc.b) > 0.06:
						s += Vector3(c.r, c.g, c.b); n += 1
			var m := s / maxf(n, 1)
			res["%s_%s" % [ver, per]] = {"rig_pixels": n, "rig_mean_srgb": [snappedf(m.x, 0.001), snappedf(m.y, 0.001), snappedf(m.z, 0.001)],
				"bg_srgb": [snappedf(bgc.r, 0.001), snappedf(bgc.g, 0.001), snappedf(bgc.b, 0.001)], "fade": rig.get("fade") if ver == "v62" else null}
			scene.queue_free(); await process_frame
	var f := FileAccess.open("res://psy62_report.json", FileAccess.WRITE); f.store_string(JSON.stringify(res, " "))
	print("PSY62 ", JSON.stringify(res))
	quit(0)

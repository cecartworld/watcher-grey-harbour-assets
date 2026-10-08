extends SceneTree
## look-dev: one townsperson GLB on its own, lit simply. env NPC=GentlemanTopHat HIDE=base.002 CLIP=Walk T=0.3
var t := 0.0
var shot := 0
func _initialize() -> void:
	var id := OS.get_environment("NPC")
	var n := (load("res://assets/townsfolk_v5/townsfolk/%s.glb" % id) as PackedScene).instantiate() as Node3D
	root.add_child(n)
	if OS.get_environment("GROW") == "1":
		load("res://scripts/townsfolk_manager.gd").reduce_clipping(n)
	for h in OS.get_environment("HIDE").split(",", false):
		for m in n.find_children(h, "MeshInstance3D", true, false):
			m.visible = false
	for m in n.find_children("*", "MeshInstance3D", true, false):
		print("mesh ", m.name, " skin=", (m as MeshInstance3D).skin != null, " aabb=", (m as MeshInstance3D).get_aabb())
	var ap := n.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	ap.play("%s_%s" % [id, OS.get_environment("CLIP")])
	ap.seek(float(OS.get_environment("T")), true)
	ap.pause()
	var cam := Camera3D.new()
	root.add_child(cam)
	var cp := OS.get_environment("CAM").split_floats(",") if OS.get_environment("CAM") != "" else PackedFloat64Array([1.6, 1.1, 1.6])
	cam.look_at_from_position(Vector3(cp[0], cp[1], cp[2]), Vector3(0, 0.75, 0))
	var l := DirectionalLight3D.new()
	root.add_child(l)
	l.rotation_degrees = Vector3(-40, 30, 0)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.6, 0.65, 0.7)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.6, 0.6)
	we.environment = e
	root.add_child(we)
func _process(d: float) -> bool:
	t += d
	if t > 0.5 and shot == 0:
		shot = 1
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png(OS.get_environment("OUT"))
		return true
	return shot == 1 and t > 1.0

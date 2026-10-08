extends SceneTree
## look-dev: walk-cycle contact frames of one townsperson (clothing clipping checks), side + 3/4 back views.
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 480x640 -s res://tests/dbg_folk_sheet.gd
##   env NPC=WomanBonnet CLIP=Walk OUT=/tmp/dir GROW=1 N=6
var n: Node3D
var ap: AnimationPlayer
var cam: Camera3D
var frames := []
var k := 0
var wait := 0
var out := ""
func _initialize() -> void:
	var id := OS.get_environment("NPC")
	out = OS.get_environment("OUT")
	DirAccess.make_dir_recursive_absolute(out)
	n = (load("res://assets/townsfolk_v5/townsfolk/%s.glb" % id) as PackedScene).instantiate() as Node3D
	root.add_child(n)
	if OS.get_environment("GROW") != "0":
		load("res://scripts/townsfolk_manager.gd").reduce_clipping(n)
	ap = n.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var clip := "%s_%s" % [id, OS.get_environment("CLIP") if OS.get_environment("CLIP") != "" else "Walk"]
	ap.play(clip)
	var L := ap.current_animation_length
	var cnt := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 6
	for view in ["side", "back34", "front34"]:
		for i in cnt:
			frames.append([view, L * float(i) / cnt])
	ap.pause()
	cam = Camera3D.new()
	cam.fov = 40
	root.add_child(cam)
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
	_pose(0)
func _pose(i: int) -> void:
	var f: Array = frames[i]
	ap.seek(f[1], true)
	var h := 0.8
	var pos := {"side": Vector3(3.2, 1.0, 0.0), "back34": Vector3(-2.2, 1.1, -2.4), "front34": Vector3(2.2, 1.1, 2.4)}[f[0]] as Vector3
	cam.look_at_from_position(pos, Vector3(0, h, 0))
func _process(_d: float) -> bool:
	wait += 1
	if wait < 3:
		return false
	var img := root.get_viewport().get_texture().get_image()
	var f: Array = frames[k]
	img.save_png(out.path_join("%s_%02d.png" % [f[0], k % (frames.size() / 3)]))
	k += 1
	wait = 0
	if k >= frames.size():
		return true
	_pose(k)
	return false

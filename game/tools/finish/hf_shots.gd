extends Node
## harbour-finish: before/after night shots + node probe (read-only). Run:
##   godot --path . res://tools/finish/hf_shots.tscn -- --out=/workspace/harbour-finish --tag=before
const MAIN := preload("res://scenes/main.tscn")
const SHOTS := [
	["beach_dark", Vector3(33, 9, 47.5), Vector3(36.5, 0, 32)],
	["mainpier_dark", Vector3(0, 3.5, 22), Vector3(0, 0, -20)],
	["beach_eye_dark", Vector3(35, 1.6, 36), Vector3(42, 0.8, 26)],
]
const BUREAU_SHOTS := [
	["bureau_close", Vector3(40.2, 1.1, 32.4), Vector3(39.26, 0.25, 30.6)],
	["bureau_wide", Vector3(37.5, 3.0, 36.0), Vector3(39.26, 0.2, 30.6)],
]
var args := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var main := MAIN.instantiate()
	add_child(main)
	GHBeachTan.apply(main)
	GHWorldV2.apply(main)     # same runtime layers as rooms/demo/demo_world.gd
	GHLayoutV3.apply(main)
	await _frames(30)
	var dn = main.get("day_night")
	if dn:
		dn.period_seconds = 0.0
		dn.set_period(String(args.get("tod", "dark")), true)
	var player: Node3D = main.get_node("Player")
	player.visible = false
	player.process_mode = Node.PROCESS_MODE_DISABLED
	var view: Node3D = main.get_node("View")
	view.process_mode = Node.PROCESS_MODE_DISABLED
	var cam: Camera3D = view.get_node("Camera")
	cam.far = 1200; cam.fov = 55
	for s in (BUREAU_SHOTS if args.get("set", "") == "bureau" else SHOTS):
		player.global_position = s[1] + Vector3(0, -200, 0)
		cam.global_transform = Transform3D(Basis.looking_at(s[2] - s[1], Vector3.UP), s[1])
		await _frames(45)
		get_viewport().get_texture().get_image().save_png("%s/%s_%s_%s.png" % [args.get("out", "/tmp"), s[0], args.get("tod", "dark"), args.get("tag", "x")])
		if s[0] == "beach_dark" and args.has("probe"):
			_probe(main, cam)
	get_tree().quit()
func _probe(root: Node, cam: Camera3D) -> void:
	var vs := get_viewport().get_visible_rect().size
	for t in [Vector2(705, 215), Vector2(415, 280), Vector2(795, 260)]:
		_probe_at(root, cam, t / Vector2(1024, 576) * vs, vs)
func _probe_at(root: Node, cam: Camera3D, px: Vector2, vs: Vector2) -> void:
	print("[probe] --- target ", px, " vs ", vs)
	var seen := {}
	for n in root.find_children("*", "VisualInstance3D", true, false):
		var v := n as VisualInstance3D
		if not v.is_visible_in_tree(): continue
		var c := v.global_transform * v.get_aabb().get_center()
		if cam.is_position_behind(c): continue
		var p := cam.unproject_position(c)
		if p.distance_to(px) < 25 * vs.x / 1024.0:
			var path := String(v.get_path()).split("/")
			var key := "/".join(path.slice(0, mini(6, path.size())))
			if not seen.has(key):
				seen[key] = 1
				print("[probe] ", key, " | ", v.name, " at ", c, " px ", p)
func _frames(n: int) -> void:
	for i in n: await get_tree().process_frame

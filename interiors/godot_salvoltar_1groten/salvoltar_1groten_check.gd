extends SceneTree
## Headless check for Salvoltar's 1 Groten cabinet + figure. Not part of godot-pier.
## Loads the GLBs from disk, parents the figure on the mount, plays Salvoltar_Speak,
## and confirms the Ink fortune still contains the Ep52 silver line.

func _initialize() -> void:
	var root_dir := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	var report := {}
	var cab := _load_glb(root_dir + "/glb/INT_ARCADE_Salvoltar_1Groten_Cabinet.glb")
	var fig := _load_glb(root_dir + "/glb/Salvoltar_1Groten_Figure_PLACEHOLDER.glb")
	root.add_child(cab)
	var mount := _find(cab, "FigureMount")
	var orb := _find(cab, "Orb_Glow")
	report["figure_mount_found"] = mount != null
	report["orb_glow_found"] = orb != null
	if mount != null:
		mount.add_child(fig)
	else:
		root.add_child(fig)
	var players := fig.find_children("*", "AnimationPlayer", true, false)
	var skeletons := fig.find_children("*", "Skeleton3D", true, false)
	report["animation_players"] = players.size()
	report["skeletons"] = skeletons.size()
	if players.size() > 0:
		var ap := players[0] as AnimationPlayer
		report["animations"] = ap.get_animation_list()
		for nm in ap.get_animation_list():
			report["len_" + nm] = snappedf(ap.get_animation(nm).length, 0.001)
		if skeletons.size() > 0:
			var sk := skeletons[0] as Skeleton3D
			report["bones"] = sk.get_bone_count()
			var jaw := sk.find_bone("jaw")
			ap.play("Salvoltar_Speak")
			ap.seek(1.0, true)
			if jaw >= 0:
				report["jaw_rot_deg_at_speak_1s"] = snappedf(rad_to_deg(sk.get_bone_pose_rotation(jaw).get_angle()), 0.1)
	var ink_path := root_dir + "/dialogue/salvoltar_1groten_fortune.ink.json"
	var ink_text := FileAccess.get_file_as_string(ink_path)
	report["ink_speaker_is_salvoltar"] = ink_text.find("Salvoltar:") >= 0
	report["ink_names_balthazar"] = ink_text.find("Balthazar") >= 0
	report["ink_has_silver_line"] = ink_text.find("heavy with silver") >= 0
	report["ink_has_keep_watch"] = ink_text.find("Keep watch") >= 0
	var f := FileAccess.open(root_dir + "/glb/Salvoltar_1Groten_godot_report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(report, "\t"))
	print("SALVOLTAR_1GROTEN_REPORT ", JSON.stringify(report))
	if not report.get("figure_mount_found", false) or report.get("bones", 0) != 19:
		quit(1)
	if not report.get("ink_has_silver_line", false) or not report.get("ink_speaker_is_salvoltar", false):
		quit(1)
	if report.get("ink_names_balthazar", false):
		quit(1)
	quit(0)

func _load_glb(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(path, state)
	if err != OK:
		push_error("gltf load failed %s %s" % [err, path])
		quit(1)
	return doc.generate_scene(state)

func _find(node: Node, needle: String) -> Node:
	if needle in node.name:
		return node
	for c in node.get_children():
		var hit := _find(c, needle)
		if hit != null:
			return hit
	return null

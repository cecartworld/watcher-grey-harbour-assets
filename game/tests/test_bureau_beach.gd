extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_bureau_beach.gd
## CEC 16 Oct Bureau dressing: light sand apron (not black), wooden lunch table, 6-10 pale shells, the note shell
## (Look / Pick up -> note + Journal "bureau_shell_note" on Debts).
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	var b: Node3D = w.main.bureau
	var bb := b.get_node_or_null("BureauBeach")
	ok(bb != null, "Bureau beach dressing built")
	var apron := bb.get_node_or_null("SandApron") as MeshInstance3D if bb else null
	ok(apron != null and apron.material_override is ShaderMaterial, "sand apron with the beach shader")
	if apron:
		var sm := apron.material_override as ShaderMaterial
		var sv: Vector3 = sm.get_shader_parameter("sand")
		var beach := GHBureauBeach.sample_beach_albedo(b)
		var dv := Vector3(beach.r, beach.g, beach.b) - sv
		ok(maxf(absf(dv.x), maxf(absf(dv.y), absf(dv.z))) < 0.02, "apron colour matches the main beach albedo (%s vs %s)" % [sv, beach])
		ok(sv.x > sv.y and sv.y > sv.z, "apron is warm tan, not grey (%s)" % sv)
		ok(not sm.shader.code.contains("void light()") and sm.shader.code.contains("diffuse_burley"), "apron lit like the town ground (built-in burley), so value matches")
		ok(sm.shader.code.contains("shadows_disabled"), "apron ignores the moon shadows that made it black")
		var a := apron.get_aabb()
		ok(a.size.x > 4.0 and absf(a.get_center().x - b.global_position.x) < 0.2, "apron centred under the Bureau (%.1f m)" % a.size.x)
	var spot := (b.get("_castle") as Node3D).find_child("BUREAU_LunchSpot", true, false) as MeshInstance3D
	var tm := spot.get_surface_override_material(0) as ShaderMaterial
	ok(tm != null and tm.resource_name == "BureauLunchWood", "lunch table material overridden by script")
	if tm:
		var wood: Color = tm.get_shader_parameter("wood")
		ok(wood.r > wood.g and wood.g > wood.b and wood.get_luminance() > 0.4, "table is light brown wood")
	for sh in bb.find_children("Shell_*", "Node3D", false, false):
		var mm := (sh.get_child(0) as MeshInstance3D).material_override as StandardMaterial3D
		ok(mm.albedo_color.r > mm.albedo_color.b + 0.1, "%s is cream / bone, not blue-white" % sh.name)
		break
	var shells := bb.find_children("Shell_*", "Node3D", false, false) if bb else []
	ok(shells.size() >= 6 and shells.size() <= 10, "%d seashells" % shells.size())
	var near := 0
	for s in shells:
		if Vector2(s.global_position.x - b.global_position.x, s.global_position.z - b.global_position.z).length() < 2.0: near += 1
	ok(near == shells.size(), "all shells near the Bureau / table")
	var ns := bb.get_node_or_null("Shell_Note") as Node3D if bb else null
	var hs := ns.get_node_or_null("Hook_ShellNote") as GHHotspot if ns else null
	ok(hs != null and hs.collision_layer == 2 and not hs.look_only, "note shell is a Look / Use target")
	ok(hs != null and hs.get_meta("npc_kind") == "shell_note", "note shell routes through GHNpcHooks")
	GHJournal.reset()
	var r := GHBureauBeach.reveal(ns)
	ok(not String(r.text).contains("PLACEHOLDER") and String(r.text).contains("Bureau of Sand") and String(r.text).contains("Paper is not lunch"), "rolled note revealed (final text, no placeholder marker)")
	ok(not String(GHJournal.def("bureau_shell_note").status).contains("PLACEHOLDER"), "journal entry final")
	ok(GHJournal.has_entry("bureau_shell_note") and GHJournal.def("bureau_shell_note").page == "Debts", "Journal: bureau_shell_note on Debts")
	ok(ns.get_meta("found", false) and (ns.get_node("Note") as Node3D).scale.x > 1.0, "note shown out of the shell")
	# CEC 16 Oct: verb bar hidden by default; left-click default action without it
	var gui := root.find_child("9VerbPanel", true, false) as Control
	ok(gui == null or not gui.is_visible_in_tree(), "verb bar hidden")
	var DR = load("res://rooms/demo/demo_room.gd")
	var V := NineVerbCommands.Commands
	ok(DR.default_command(hs) == V.PICK_UP, "left-click on the note shell picks it up")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)

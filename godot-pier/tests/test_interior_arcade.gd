extends "res://tests/interior_test_base.gd"
## v6.2 INT_ARCADE: the quay Arcade door (x -15.215, not the brief's -15.5) in the real game: walk-in, SpawnIn at the
## (800, 0, 0) pocket, town paused, audio indoors (int_arcade, int_arcade_salvoltar at the cabinet), camera kept
## inside, Salvoltar's cabinet + swappable figure on their mounts, and his interaction: walk up (Sleep -> Wake ->
## Idle), interact -> Wake -> Gaze -> Speak (fortune card from dialogue/salvoltar_fortunes.json) -> Dispense -> Idle,
## walk off -> Sleep. Walk out, tap in.
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_interior_arcade.gd -- --audio_headless=true --whale_in=9999


func _run() -> void:
	await _boot("InteriorDoorArcade")
	print("=== INT_ARCADE interior ===")
	_check("door at Ops' measured x -15.215 (not -15.5)", absf(door.DOOR.x + 15.215) < 0.001, "(door %s, trigger %s)" % [door.DOOR, door.enter_area.global_position])
	_check("own pocket, apart from the Tavern's and the Times'", door.POCKET.distance_to(main.get_node("InteriorDoor").POCKET) >= 100.0 and door.POCKET.distance_to(main.get_node("InteriorDoorTimes").POCKET) >= 100.0, "(%s)" % door.POCKET)
	await _walk_in(Vector3(-15.215, 0.3, 20.5), "INT_ARCADE")
	if it == null:
		print("RESULT: FAIL")
		quit(1)
		return
	var zw: Dictionary = it.zones_world()
	_check("music zones int_arcade + int_arcade_salvoltar", zw.has("int_arcade") and zw.has("int_arcade_salvoltar") and it.zone.zone_name == "int_arcade", str(zw))
	_check("HarbourAudio zone stack top = int_arcade at the door", ha == null or _ha_best() == "int_arcade", "" if ha == null else "(top %s, playing %s)" % [_ha_best(), ha.current_zone])
	_check("bake_gain 0.85-0.9", it.bake_gain >= 0.85 and it.bake_gain <= 0.9, "(%.2f)" % it.bake_gain)
	# cabinet + figure on their mounts
	var fm: Vector3 = it.global_transform * Vector3(-15.215, 1.18, 34.0)
	_check("cabinet on CabinetMount, figure on FigureMount (-15.215, 1.18, 34.0)", it.cabinet != null and it.figure != null and it.figure.global_position.distance_to(fm) < 0.01, "(figure %s)" % (it.figure.global_position - it.global_position if it.figure else Vector3.ZERO))
	_check("figure loaded from one constant path (swappable)", it.FIGURE_PATH == "res://assets/interiors/Salvoltar_Figure_PLACEHOLDER.glb" and it.figure.scene_file_path == it.FIGURE_PATH)
	_check("orb is its own glowing node + purple light", it.orb != null and it.orb.get_parent() != it.figure and not it.figure.is_ancestor_of(it.orb) and it._orb_mat != null and it.orb_light != null and it.orb_light.light_color.b > 0.9)
	_check("glass is transparent, no cull, no depth write (%d)" % it.glass_mats.size(), it.glass_mats.size() > 0 and it.glass_mats.all(func(m): return m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and m.cull_mode == BaseMaterial3D.CULL_DISABLED and m.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_DISABLED))
	var ftris := 0
	var fbones := 0
	for mi in it.figure.find_children("*", "MeshInstance3D", true, false):
		ftris += mi.mesh.get_faces().size() / 3
	for sk in it.figure.find_children("*", "Skeleton3D", true, false):
		fbones += sk.get_bone_count()
	_check("Salvoltar figure v3 (Ops: 3,507 tris, 19 bones)", ftris == 3507 and fbones == 19, "(%d tris, %d bones)" % [ftris, fbones])
	var moving := []
	for c in ["Salvoltar_Idle", "Salvoltar_Fortune", "Salvoltar_Sleep", "Salvoltar_Wake", "Salvoltar_Gaze", "Salvoltar_Speak", "Salvoltar_Dispense"]:
		var a: Animation = it.anim.get_animation(c) if it.anim and it.anim.has_animation(c) else null
		var live := 0
		if a:
			for t in a.get_track_count():
				if a.track_get_key_count(t) > 1 and a.track_get_key_value(t, 0) != a.track_get_key_value(t, a.track_get_key_count(t) / 2):
					live += 1
		moving.append("%s %d" % [c.trim_prefix("Salvoltar_"), live])
	_check("every v3 clip has moving tracks", moving.all(func(m): return int(m.get_slice(" ", 1)) > 0), "(%s)" % ", ".join(moving))
	_check("all 7 Salvoltar clips", it.anim != null and ["Salvoltar_Idle", "Salvoltar_Fortune", "Salvoltar_Sleep", "Salvoltar_Wake", "Salvoltar_Gaze", "Salvoltar_Speak", "Salvoltar_Dispense"].all(func(c): return it.anim.has_animation(c)))
	_check("fortunes json: DRAFT pending CEC approval, ~10, no voice", String(it.fortune_meta.get("status", "")).begins_with("DRAFT") and it.fortunes.size() >= 8 and it.fortune_meta.get("voice") == null, "(%d)" % it.fortunes.size())
	_check("Salvoltar asleep when nobody is near", it.state == "sleep" and it.anim.current_animation == "Salvoltar_Sleep")
	# walk the room (aisle, then across), camera inside
	await _walk_room([[Vector2(0, 1), 0.6], [Vector2(1, 0), 1.0], [Vector2(-1, 0), 1.6], [Vector2(1, 0), 0.6], [Vector2(0, -1), 0.3]],
		Vector3(-18.2, 0, 27.1), Vector3(-9.5, 4.0, 34.5))
	# up the aisle to Salvoltar: he wakes and idles
	var ia: Vector3 = it.empty_global("INT_ARCADE_IA_Salvoltar")
	p.global_position = Vector3(ia.x, 0.05, it.global_position.z + 29.0)
	main.set("_safe_pos", p.global_position)
	await _frames(20)
	var reached: bool = await _walk_until(Vector2(0, 1), 6.0,
		func() -> bool: return Vector2(p.global_position.x - ia.x, p.global_position.z - ia.z).length() < 0.35,
		func() -> Vector2: return Vector2(clampf((ia.x - p.global_position.x) * 2.0, -0.7, 0.7), 1))
	await _frames(int(1.4 * 60))
	var d_ia := Vector2(p.global_position.x - ia.x, p.global_position.z - ia.z).length()
	_check("walk up the aisle to IA_Salvoltar", reached or d_ia < 1.0, "(%.2f m, pos %s)" % [d_ia, p.global_position - it.global_position])
	_check("walking up wakes him: Sleep -> Wake -> Idle", it.state == "idle" and it.sequence_log.slice(-2) == ["Salvoltar_Wake", "Salvoltar_Idle"], str(it.sequence_log))
	_check("HarbourAudio zone stack top = int_arcade_salvoltar at the cabinet", ha == null or _ha_best() == "int_arcade_salvoltar", "" if ha == null else "(top %s, playing %s)" % [_ha_best(), ha.current_zone])
	# the fortune
	var n0: int = it.sequence_log.size()
	await _press_interact()
	await _frames(10)
	_check("interact -> Wake", it.state == "wake" and it.last_charge.begins_with("free"), "(%s, charge: %s)" % [it.state, it.last_charge])
	var card_seen := false
	var card_txt := ""
	var states := []
	for i in int(12.0 * 60):
		await physics_frame
		if states.is_empty() or states[-1] != it.state:
			states.append(it.state)
		if it.state == "speak" and it.card_visible():
			if card_txt == "":
				print("  card: ", it.card_debug())
				card_seen = it._card.get_global_rect().size.y > 60.0 and it._card.get_global_rect().position.x > 0.0
			card_txt = it.card_text()
		if it.state == "idle" and i > 60:
			break
	var seq: Array = it.sequence_log.slice(n0)
	_check("Wake -> Gaze -> Speak -> Dispense -> Idle", seq == ["Salvoltar_Wake", "Salvoltar_Gaze", "Salvoltar_Speak", "Salvoltar_Dispense", "Salvoltar_Idle"], "%s %s" % [seq, states])
	var in_json: bool = it.fortunes.any(func(f): return f["text"] == card_txt)
	_check("fortune card on screen during Speak, text from the json", card_seen and in_json, "\"%s\"" % card_txt)
	_check("card still up after Dispense; one fortune told", it.card_visible() and it.fortunes_told == 1)
	# walk off: Idle, then Sleep after 8 s with nobody within 4 m
	p.global_position = it.empty_global("INT_ARCADE_SpawnIn") + Vector3(0, 0.05, 0)
	main.set("_safe_pos", p.global_position)
	await _frames(60 * 3)
	_check("walked off: card gone, still Idle", not it.card_visible() and it.state == "idle")
	await _frames(int(6.5 * 60))
	_check("nobody near for 8 s -> Sleep", it.state == "sleep" and it.anim.current_animation == "Salvoltar_Sleep", "(%s)" % it.state)
	# a tap on Salvoltar (mobile) from the IA spot asks too
	p.global_position = it.empty_global("INT_ARCADE_IA_Salvoltar") + Vector3(0, 0.05, -0.1)
	main.set("_safe_pos", p.global_position)
	await _frames(int(1.6 * 60))
	var c3d: Camera3D = main.get_viewport().get_camera_3d()
	var op: Vector3 = it.orb.global_position + Vector3(0, 0.15, 0)
	await _tap(c3d.unproject_position(op))
	await _frames(10)
	_check("tap on Salvoltar asks for a fortune", it.state == "wake" and it._in_fortune, "(%s, orb on screen %s)" % [it.state, not c3d.is_position_behind(op)])
	await _frames(int(11.5 * 60))
	_check("second fortune told", it.fortunes_told == 2 and it.state == "idle", "(%s, told %d)" % [it.state, it.fortunes_told])
	p.global_position = it.empty_global("INT_ARCADE_SpawnIn") + Vector3(0, 0.05, 0)
	main.set("_safe_pos", p.global_position)
	await _frames(30)
	await _walk_out()
	await _tap_in_and_leave()
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

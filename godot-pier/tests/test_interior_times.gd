extends "res://tests/interior_test_base.gd"
## v6.2 INT_TIMES: the quay Times door (x 15.18, not the brief's 15.4) in the real game: walk-in, SpawnIn at the
## (700, 0, 0) pocket, town paused, audio indoors (int_times), camera kept inside (front office + press hall), the
## desk lamps by period; interiors v4: the counter band needs no lift, Chair_01..03 face their desks; the press lever run (interact at IA_Press), the candlestick phone ring, walk out, tap in.
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_interior_times.gd -- --audio_headless=true --whale_in=9999


func _run() -> void:
	await _boot("InteriorDoorTimes")
	print("=== INT_TIMES interior ===")
	_check("door at Ops' measured x 15.18 (not 15.4), quay front", absf(door.DOOR.x - 15.18) < 0.001 and absf(door.DOOR.z - 26.4) < 0.15, "(door %s, trigger %s)" % [door.DOOR, door.enter_area.global_position])
	_check("own pocket, apart from the Tavern's", door.POCKET.distance_to(main.get_node("InteriorDoor").POCKET) >= 100.0, "(%s)" % door.POCKET)
	await _walk_in(Vector3(15.18, 0.3, 20.5), "INT_TIMES")
	if it == null:
		print("RESULT: FAIL")
		quit(1)
		return
	_check("music zone int_times on the pocket box", it.zone != null and it.zone.zone_name == "int_times", str(it.zone_bounds_world()))
	_check("HarbourAudio zone stack top = int_times", ha == null or _ha_best() == "int_times", "" if ha == null else "(top %s, playing %s: no int_times tracks yet)" % [_ha_best(), ha.current_zone])
	_check("bake_gain 1.0 (v2 bright bake)", is_equal_approx(it.bake_gain, 1.0))
	# interiors v4: Ops' regenerated bake lights the counter band itself -> our 1.8x lift is off
	var band := []
	var room_l := []
	for mi in it.find_children("INT_TIMES_*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		for si in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(si)
			if a[Mesh.ARRAY_COLOR] == null or (a[Mesh.ARRAY_COLOR] as PackedColorArray).is_empty():
				continue
			var cols: PackedColorArray = a[Mesh.ARRAY_COLOR]
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for i in V.size():
				var v: Vector3 = mi.global_transform * V[i] - it.global_position
				var l := 0.2126 * cols[i].r + 0.7152 * cols[i].g + 0.0722 * cols[i].b
				if nm in ["INT_TIMES_Partition", "INT_TIMES_Shell", "INT_TIMES_CounterFlap"] and v.x > it.COUNTER_LO.x and v.x < it.COUNTER_HI.x and v.y < it.COUNTER_HI.y and v.z > it.COUNTER_LO.z and v.z < it.COUNTER_HI.z:
					band.append(l)
				elif v.y < 2.0:
					room_l.append(l)
	band.sort()
	room_l.sort()
	var bm: float = band[band.size() / 2] if band.size() else 0.0
	var rm: float = room_l[room_l.size() / 2] if room_l.size() else 0.0
	_check("counter band baked bright (no 1.8x lift needed): lift off", it.counter_verts == 0 and is_equal_approx(it.counter_gain, 1.0) and band.size() > 100 and bm >= rm,
		"(band median %.3f over %d verts, room below 2 m %.3f)" % [bm, band.size(), rm])
	# Ops' PROGRESS: Chair_01 faces the typewriter desk (-Z), 02 the Linotype (-X), 03 the roll-top (+X); measured from
	# the geometry (back-rest centroid -> seat centroid) against the furniture centres in INT_TIMES.json must_haves
	var desks := {"INT_TIMES_Chair_01": Vector2(13.0, 27.95), "INT_TIMES_Chair_02": Vector2(9.57, 32.45), "INT_TIMES_Chair_03": Vector2(16.95, 31.3)}
	var worst := 1.0
	var lines := []
	for cn in desks:
		var ch := it.find_child(cn, true, false) as MeshInstance3D
		if ch == null:
			worst = -1.0
			lines.append(cn + " missing")
			continue
		var back := Vector3.ZERO
		var nb := 0
		var seat := Vector3.ZERO
		var ns := 0
		for si in ch.mesh.get_surface_count():
			for v in ch.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
				var g: Vector3 = ch.global_transform * v - it.global_position
				if g.y > 0.62:
					back += g
					nb += 1
				elif g.y > 0.3 and g.y < 0.52:
					seat += g
					ns += 1
		var f := seat / maxf(ns, 1) - back / maxf(nb, 1)
		var fv := Vector2(f.x, f.z).normalized()
		var cp := ch.global_position - it.global_position
		var dv: Vector2 = (desks[cn] - Vector2(cp.x, cp.z)).normalized()
		worst = minf(worst, fv.dot(dv))
		lines.append("%s front (%.2f, %.2f) dot %.2f" % [cn.trim_prefix("INT_TIMES_"), fv.x, fv.y, fv.dot(dv)])
	_check("Chair_01..03 face their desks (dot > 0.9)", worst > 0.9, "(%s)" % ", ".join(lines))
	# lamps by period
	var tg: Node3D = it.find_child("INT_TIMES_TypistLamp_Glow", true, false)
	var eg: Node3D = it.find_child("INT_TIMES_EditorLamp_Glow", true, false)
	var pg: Node3D = it.find_child("INT_TIMES_PressPendant_Glow", true, false)
	it.set_period("dark")
	var dark_ok: bool = tg != null and eg != null and pg != null and not tg.visible and eg.visible and pg.visible and not it.get_node("Light_TypistLamp").visible and it.get_node("Light_EditorLamp").visible and not it.get_node("Light_Window").visible
	it.set_period("noon")
	var noon_ok: bool = tg != null and tg.visible and it.get_node("Light_TypistLamp").visible and it.get_node("Light_Window").visible
	_check("dark: typist lamp + glow off, editor lamp + pendant on", dark_ok)
	_check("noon: all lamps + window light on", noon_ok)
	# front office walk (world axes: y = +Z into the room)
	await _walk_room([[Vector2(0, 1), 0.5], [Vector2(-1, 0), 1.4], [Vector2(1, 0), 2.2], [Vector2(-1, 0), 0.8], [Vector2(0, -1), 0.4]],
		Vector3(8.95, 0, 26.85), Vector3(17.35, 3.0, 30.2))
	# the press: teleport to IA_Press in the hall (the counter is in the way), interact
	var spot: Vector3 = it.empty_global("INT_TIMES_IA_Press")
	p.global_position = spot + Vector3(0, 0.05, 0)
	main.set("_safe_pos", p.global_position)
	await _frames(30)
	_check("the GLB has INT_TIMES_Press_Lever", it.has_lever())
	var lever: Node3D = it.find_child("INT_TIMES_Press_Lever", true, false)
	var rest: Basis = lever.transform.basis if lever else Basis()
	await _press_interact()
	await _frames(50)
	var mid_ang: float = rest.get_rotation_quaternion().angle_to(lever.transform.basis.get_rotation_quaternion()) if lever else 0.0
	_check("interact at IA_Press pulls the lever (press run)", it.press_cycles == 1 and it.pressing and mid_ang > 0.3, "(lever %.2f rad)" % mid_ang)
	await _frames(int(3.3 * 60))
	var end_ang: float = rest.get_rotation_quaternion().angle_to(lever.transform.basis.get_rotation_quaternion()) if lever else 1.0
	_check("lever back at rest after the 3 s run", not it.pressing and end_ang < 0.01)
	# and a tap on the press (mobile) runs it again
	var c3d: Camera3D = main.get_viewport().get_camera_3d()
	var lp: Vector3 = lever.global_position + Vector3(0, 0.4, 0)
	var on_screen: bool = not c3d.is_position_behind(lp)
	await _tap(c3d.unproject_position(lp))
	await _frames(10)
	_check("tap on the press runs it too", it.press_cycles == 2, "(on screen %s, cycles %d)" % [on_screen, it.press_cycles])
	await _frames(int(3.3 * 60))
	# the press hall: walk about, camera inside (ceiling 5.6)
	await _walk_room([[Vector2(0, -1), 0.6], [Vector2(-1, 0), 1.0], [Vector2(1, 0), 1.0], [Vector2(0, 1), 0.4]],
		Vector3(8.95, 0, 26.85), Vector3(17.35, 5.6, 34.45))
	# the candlestick phone rings on its own timer
	var phone: Node3D = it.find_child("INT_TIMES_CandlestickPhone", true, false)
	var ph0: Transform3D = phone.transform if phone else Transform3D()
	it._next_ring = 0.3
	var moved := false
	for i in 90:
		await physics_frame
		if phone and not phone.transform.is_equal_approx(ph0):
			moved = true
	_check("the candlestick phone rings (shake + bell)", it.phone_rings == 1 and moved and it.get_node_or_null("PhoneBell") != null, "(rings %d)" % it.phone_rings)
	await _frames(int(2.6 * 60))
	_check("phone back on its base after the ring", phone == null or phone.transform.is_equal_approx(ph0))
	# back to the door and out
	p.global_position = it.empty_global("INT_TIMES_SpawnIn") + Vector3(0, 0.05, 0)
	main.set("_safe_pos", p.global_position)
	await _walk_out()
	await _tap_in_and_leave()
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

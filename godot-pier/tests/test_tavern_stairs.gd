extends "res://tests/interior_test_base.gd"
## CEC 8 Oct: the Tavern stairs must not be blocked (a mysterious person walks up and down them) and the Times
## front page must follow what we are investigating (interior_tavern.gd _open_stairs, interior_times.gd front page).
##  1. Tavern: rope + PRIVATE sign stripped, stairs collider is a ramp, hearth collider trimmed, StairStranger spot
##  2. the player walks from the bar end to the foot and climbs the flight (until the 6th-tread stop)
##  3. the stranger's path (STAIRS_PATH): a slim body (r 0.17 m, knees to chest) hits no room collider or patron
##  4. Times: headline whale by default; MEAT Clown event -> the board and the press caption both say MEAT Clown
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_tavern_stairs.gd -- --audio_headless=true --whale_in=9999


var real_state := ""


func _run() -> void:
	await _boot("InteriorDoor")
	real_state = main.dialogue.state_path
	main.dialogue.state_path = "user://test_tavern_stairs_state.json"   # keep the player's save out of this
	main.day_night.set_period("noon", true)
	for f in main.MEAT_CLOWN_FLAGS:
		main.dialogue.flags.erase(f)
	await _walk_in(Vector3(-0.065, 0.3, 26.0), "INT_TAVERN")
	if it == null:
		_end()
		return
	print("=== tavern stairs ===")
	_check("rope + PRIVATE sign triangles stripped", it.stripped_tris >= 10, "(%d tris)" % it.stripped_tris)
	_check("stairs collider reshaped (ramp + stop), hearth trimmed", it.stairs_open)
	_check("NPCSpots/StairStranger spot", it.find_child("StairStranger", true, false) != null)
	# 2. walk: bar end -> foot -> up
	var P: Vector3 = it.global_position
	p.global_position = P + Vector3(3.35, 0.05, 38.8)
	p.velocity = Vector3.ZERO
	main.set("_safe_pos", p.global_position)
	await _frames(20)
	var path: PackedVector3Array = it.stairs_path_global()
	var best_y := -1.0
	var wp := 1
	var reached_foot := false
	for i in int(9.0 * 60):
		var tgt := path[mini(wp, path.size() - 1)]
		var d := tgt - p.global_position
		if Vector2(d.x, d.z).length() < 0.12 and wp < path.size() - 1:
			wp += 1
		p.autopilot_input = Vector2(d.x, d.z).normalized()
		await physics_frame
		best_y = maxf(best_y, p.global_position.y - P.y)
		if wp >= 3:
			reached_foot = true
	p.autopilot_input = Vector2.ZERO
	var rp := p.global_position - P
	_check("player reaches the stair foot from the room", reached_foot, "(waypoint %d)" % wp)
	_check("player climbs the flight (>= 0.9 m up, stops below the beam)", best_y >= 0.9 and best_y < 1.6,
		"(max feet y %.2f, end room pos %s)" % [best_y, rp])
	# back down to the floor
	for i in int(4.0 * 60):
		var d := path[0] - p.global_position
		p.autopilot_input = Vector2(d.x, d.z).normalized()
		await physics_frame
	p.autopilot_input = Vector2.ZERO
	await _frames(20)
	_check("and walks back down to the floor", absf(p.global_position.y - P.y) < 0.12, "(y %.2f)" % (p.global_position.y - P.y))
	# 3. stranger path clearance (default + event)
	for ev in [false, true]:
		it.set_meat_clown_event(ev)
		await _frames(3)
		var hits := _path_hits(path)
		_check("stranger path clear (%s)" % ("MEAT Clown event" if ev else "default"), hits.is_empty(), str(hits))
	it.set_meat_clown_event(false)
	await door.leave()
	await _frames(40)
	# 4. Times front page
	print("=== Times front page ===")
	var td = main.times_door
	p.global_position = td.DOOR + Vector3(0, 0.05, -1.4)
	await td.enter()
	await _frames(30)
	var ti: Node3D = td.interior
	var lb: Label3D = ti.find_child("Headline", true, false)
	_check("default headline: WHALE SEEN OFF THE PIER", ti.headline_id == "whale" and lb != null and lb.text.contains("WHALE SEEN OFF THE PIER"))
	ti.pull_press()
	await _frames(2)
	_check("press caption matches the board (whale)", ti._hint.text.contains("WHALE SEEN OFF THE PIER"))
	await _frames(200)
	main.dialogue.set_flag("meat_clown_event_active", true)
	ti.pull_press()
	await _frames(2)
	_check("MEAT Clown event -> board + caption say MEAT Clown", ti.headline_id == "meat_clown_event"
		and lb.text.contains("MEAT Clown Convention") and ti._hint.text.contains("MEAT Clown Convention"), lb.text.replace("\n", " | "))
	main.dialogue.set_flag("meat_clown_event_active", false)
	ti.set_story_headline("salvoltar")
	_check("story override (set_story_headline) wins", lb.text.contains("SAYS SALVOLTAR"))
	ti.set_story_headline("")
	_check("back to the whale", lb.text.contains("WHALE"))
	await td.leave()
	_end()


func _path_hits(path: PackedVector3Array) -> Array:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var sh := CapsuleShape3D.new()
	sh.radius = 0.17
	sh.height = 0.9                     # knees (0.3) .. chest (1.2): the stairwell's beam/ceiling hide the head higher up
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	var out := {}
	for s in range(path.size() - 1):
		for k in 12:
			var pt := path[s].lerp(path[s + 1], k / 12.0)
			if pt.y - it.global_position.y > 1.4:
				break                     # into the dark: out of sight
			q.transform = Transform3D(Basis.IDENTITY, pt + Vector3(0, 0.3 + 0.45, 0))
			for h in space.intersect_shape(q, 8):
				var n := String(h.collider.name)
				if n.contains("Floor") or n.contains("Stairs") or h.collider == p:
					continue
				out[n] = out.get(n, 0) + 1
	return out.keys().map(func(k): return "%s x%d" % [k, out[k]])


func _end() -> void:
	for f in main.MEAT_CLOWN_FLAGS:
		main.dialogue.flags.erase(f)
	main.dialogue.state_path = real_state
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_tavern_stairs_state.json"))
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

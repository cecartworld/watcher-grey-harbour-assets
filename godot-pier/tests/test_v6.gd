extends SceneTree
## v6 integration in the real game (scenes/main.tscn with Ops' v6 world, colliders, townsfolk, gulls and whale):
##  1. wiring: v6 harbour set + colliders, GullManager at /root/Main/GullManager next to Gulls, Whale, LookV6, SeaRing
##  2. the player walks the whole pier out and back, then all three cliff-stair flights (Ops' v6 flight ramps) up and
##     back down, without falling (the fall recovery in main.gd never fires)
##  3. gulls land, walk / peck and take off (standalone + flocks taken over from gulls.gd), and flee the player
##  4. the whale surfaces only inside its band (whale_band.json segments), forced with appear()
##  5. the clock cycles through all four periods (period_seconds shortened)
##  6. the 8 townsfolk keep walking for the whole run with no stuck events
##  7. the Bureau of Sand: roof / front wall / sign shown from afar, hidden within 2.4 m, back after; crabs inside walls
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_v6.gd -- --audio_headless=true --whale_in=9999

var ok := true
var main: Node
var p: CharacterBody3D
var falls := 0
var min_y := INF
var gull_states := {}
var gull_flees := 0
var gull_food := 0
var takeovers := 0
var relay_ate := 0
var relay_fled := 0
var folk_start := {}
var folk_path := {}
var folk_last := {}


func _initialize() -> void:
	_run.call_deferred()


func _check(label: String, cond: bool) -> void:
	print("%-62s %s" % [label, "ok" if cond else "FAIL"])
	ok = ok and cond


func _frames(n: int) -> void:
	for i in n:
		await physics_frame
		_track()


func _track() -> void:
	if p.global_position.y < -1.0:
		falls += 1
	var tf: Node = main.get_node_or_null("Townsfolk")
	if tf:
		for id in tf.npcs:
			var n: Node3D = tf.npcs[id]
			var q := n.global_position
			if folk_last.has(id):
				folk_path[id] = folk_path.get(id, 0.0) + q.distance_to(folk_last[id])
			folk_last[id] = q


func _walk(dir: Vector2, until: Callable, max_sec: float) -> float:
	p.autopilot_input = dir
	var t := 0.0
	while t < max_sec and not until.call():
		await physics_frame
		_track()
		if p.is_on_floor():
			min_y = minf(min_y, p.global_position.y)
		t += 1.0 / Engine.physics_ticks_per_second
	p.autopilot_input = Vector2.ZERO
	return t


func _on_gull(g: Node3D) -> void:
	if not g.state_changed.is_connected(_on_state):
		g.state_changed.connect(_on_state)
		g.fled.connect(func(_g, _d): gull_flees += 1)
		g.food_eaten.connect(func(_g, _f): gull_food += 1)


func _on_state(_g: Node3D, _old: String, new_state: String) -> void:
	gull_states[new_state] = gull_states.get(new_state, 0) + 1


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	p = main.get_node("Player")
	p.view = null
	p.movement_speed = 2.6
	main.get_node("BureauOfSand").lunch_in = 1e9     # crabs stay at their desks for the walls check
	# ---- 1. wiring
	print("=== 1. wiring ===")
	var gm: Node = root.get_node_or_null("Main/GullManager")
	_check("GullManager at /root/Main/GullManager", gm != null)
	_check("GullManager is a sibling of Gulls", gm != null and main.get_node_or_null("Gulls") != null and gm.get_parent() == main.get_node("Gulls").get_parent())
	_check("Whale, LookV6, SeaRing present", main.get_node_or_null("Whale") != null and main.get_node_or_null("LookV6") != null and main.get_node_or_null("SeaRing") != null)
	var cols: Node = main.get_node_or_null("TownColliders")
	_check("v6 colliders: 3 flight ramps + 2 stair-top aprons", cols != null and cols.find_children("*V6_FlightRamp*", "StaticBody3D", true, false).size() == 3 and cols.find_children("*V6_StairTopApron*", "StaticBody3D", true, false).size() == 2)
	# ---- v6.1 delivery
	_check("v6.1: W stair-top apron COL_V61_StairTopApron_W", cols != null and cols.find_children("*V61_StairTopApron_W*", "StaticBody3D", true, false).size() == 1)
	_check("v6.1: no TelephonePole_2 hull", cols != null and cols.find_children("*TelephonePole_2*", "StaticBody3D", true, false).is_empty())
	var shack := cols.find_children("*V61_PierShack*", "StaticBody3D", true, false).size() if cols else 0
	var shed: Node = main.get_node_or_null("PierShed")
	_check("v6.1: one pier shed - Ops' baked shack (%d colliders) + our lantern only" % shack, shack == 7 and main.pier_shed_mode == "v61_baked+lantern" \
		and shed != null and shed.find_child("DoorLantern", true, false) != null and shed.find_child("DoorHood", true, false) == null \
		and shed.find_children("*", "StaticBody3D", true, false).is_empty())
	var psy: Node = main.get_node_or_null("PsyCorpRig")
	_check("v6.1: PSY-CORP rig at (2, -1.7, -236)", psy != null and psy.get_child_count() > 0 and (psy.get_child(0) as Node3D).global_position.distance_to(Vector3(2.0, -1.7, -236.0)) < 0.01)
	var glow := main.get_node("Town").find_children("TownGlow*", "MeshInstance3D", true, false)
	_check("v6.1: Arcade bulbs lit (TownGlow chunks %d, %d tris)" % [glow.size(), main._town_glow_tris], glow.size() > 0 and main._town_glow_tris > 1000)
	_check("v6.1: Tavern door -> INT_TAVERN wired", main.get_node_or_null("InteriorDoor") != null)
	var td: Node = main.get_node_or_null("InteriorDoorTimes")
	var ad: Node = main.get_node_or_null("InteriorDoorArcade")
	_check("v6.2: Times door x 15.18 -> INT_TIMES, Arcade door x -15.215 -> INT_ARCADE", td != null and ad != null and absf(td.DOOR.x - 15.18) < 0.001 and absf(ad.DOOR.x + 15.215) < 0.001 \
		and td.SCENE.ends_with("int_times.tscn") and ad.SCENE.ends_with("int_arcade.tscn"))
	var body: Array = psy.get("_body") if psy else []
	var glows: Array = psy.get("_mats") if psy else []
	_check("v6.2: PSY-CORP body on Ops' psycorp_fade shader (%d), glows emissive (%d)" % [body.size(), glows.size()], body.size() > 0 and glows.size() > 0 \
		and (body[0] as ShaderMaterial).shader.resource_path.ends_with("psycorp_fade.gdshader"))
	var base: Script = (gm.get_script() as Script).get_base_script() if gm and gm.get_script() else null
	var native := []
	for sig in ["gull_landed", "gull_ate", "gull_fled", "gull_state_changed", "taken_over"]:
		if base and base.has_script_signal(sig):
			native.append(sig)
	_check("v6.1: Ops' GullManager declares %s" % [native], native.size() == 5)
	_check("one pier deck collider", cols != null and cols.find_children("*PierMain_Deck*", "StaticBody3D", true, false).size() == 1)
	var harb: Node = main.get_node_or_null("Harbour")
	_check("v6 harbour set (no static GH_Gull* meshes)", harb != null and harb.scene_file_path.ends_with("harbour-set-v6.glb") and harb.find_children("GH_Gull*", "", true, false).is_empty())
	var tf: Node = main.get_node("Townsfolk")
	_check("8 townsfolk from assets/townsfolk_v6", tf.npcs.size() == 8 and String(tf.data_dir).ends_with("townsfolk_v6"))
	gm.gull_added.connect(_on_gull)
	gm.taken_over.connect(func(_g): takeovers += 1)
	_check("GullManager signals for HarbourAudio: taken_over, gull_ate, gull_fled", gm.has_signal("taken_over") and gm.has_signal("gull_ate") and gm.has_signal("gull_fled"))
	gm.connect("gull_ate", func(g, _f): relay_ate += int(g is Node3D))
	gm.connect("gull_fled", func(g, _d): relay_fled += int(g is Node3D))
	for g in gm.gulls:
		_on_gull(g)
	# ---- 2. walking: pier out and back, stairs up and down
	print("=== 2. pier + stairs ===")
	p.global_position = Vector3(0, 0.4, 20)
	await _frames(40)
	var t := await _walk(Vector2(0, -1), func(): return p.global_position.z < -42.0, 40.0)
	_check("pier: town end -> pier head z < -42 (%.1f s, at %s)" % [t, p.global_position], p.global_position.z < -42.0 and p.global_position.y > -0.3)
	t = await _walk(Vector2(0, 1), func(): return p.global_position.z > 20.0, 40.0)
	_check("pier: back to the quay z > 20 (%.1f s)" % t, p.global_position.z > 20.0)
	_check("pier: lowest floor %.2f (deck ~0, no drop into the sea)" % min_y, min_y > -0.4)
	p.global_position = Vector3(-13.2, 0.3, 43.18)
	await _frames(40)
	var route := [[Vector2(1, 0), func(): return p.global_position.x > -7.4, 3.5, "flight 1 -> landing 1"],
		[Vector2(0, 1), func(): return p.global_position.z > 44.5, -99.0, ""],
		[Vector2(-1, 0), func(): return p.global_position.x < -12.9, 7.5, "flight 2 -> landing 2"],
		[Vector2(0, 1), func(): return p.global_position.z > 45.8, -99.0, ""],
		[Vector2(1, 0), func(): return p.global_position.x > -7.3, 11.5, "flight 3 -> top landing"],
		[Vector2(0, 1), func(): return p.global_position.z > 50.5, 11.5, "onto the stair-top apron"],
		[Vector2(0, -1), func(): return p.global_position.z < 46.1, -99.0, ""],
		[Vector2(-1, 0), func(): return p.global_position.x < -12.9, 7.5, "down flight 3 -> landing 2"],
		[Vector2(0, -1), func(): return p.global_position.z < 44.5, -99.0, ""],
		[Vector2(1, 0), func(): return p.global_position.x > -7.4, 3.5, "down flight 2 -> landing 1"],
		[Vector2(0, -1), func(): return p.global_position.z < 43.2, -99.0, ""],
		[Vector2(-1, 0), func(): return p.global_position.x < -13.0, -0.2, "down flight 1 -> the foot"]]
	for st in route:
		t = await _walk(st[0], st[1], 8.0)
		if st[3] != "":
			await _frames(20)
			var good: bool = p.global_position.y > float(st[2]) and p.is_on_floor() and (st[3] != "down flight 1 -> the foot" or p.global_position.y < 0.5)
			_check("stairs: %s (%.1f s, y %.2f)" % [st[3], t, p.global_position.y], good)
	# ---- 2b. v6.2: the player over Ops' v6.1 west stair-top apron (COL_V61_StairTopApron_W, x -8.86..-7.96,
	# z 50.9..53.1): from the lip (top 13.163) west down off it onto the heath and back, at three z lines
	print("=== 2b. W stair-top apron ===")
	for zl in [51.3, 52.0, 52.7]:
		p.global_position = Vector3(-7.5, 13.4, zl)
		await _frames(40)
		var y0 := p.global_position.y
		var lo := INF
		var t_w := 0.0
		var t_e := 0.0
		var ok_w := true
		p.autopilot_input = Vector2(-1, 0)
		while p.global_position.x > -9.6 and t_w < 4.0:
			await _frames(1)
			t_w += 1.0 / 60.0
			lo = minf(lo, p.global_position.y)
		var west_y := p.global_position.y
		p.autopilot_input = Vector2(1, 0)
		while p.global_position.x < -7.5 and t_e < 4.0:
			await _frames(1)
			t_e += 1.0 / 60.0
			lo = minf(lo, p.global_position.y)
		p.autopilot_input = Vector2.ZERO
		await _frames(20)
		ok_w = t_w < 4.0 and t_e < 4.0 and lo > 12.4 and absf(p.global_position.z - zl) < 0.35 and p.is_on_floor() and p.global_position.y > 12.9
		_check("v6.2 apron W z %.1f: lip y %.2f -> west y %.2f (%.1f s) -> back (%.1f s), lowest %.2f" % [zl, y0, west_y, t_w, t_e, lo], ok_w)
	# ---- 3. gulls
	print("=== 3. gulls ===")
	p.global_position = Vector3(-6, 0.4, 27)      # plaza, off the pier: the gulls are free to land
	gm.takeover_chance = 1.0
	var gulls_node: Node = main.get_node("Gulls")
	for k in 6:
		if gulls_node.has_method("spawn_flock"):
			gulls_node.spawn_flock(Vector3(0, 0, -15), 3, 0.0, 6.0)
		await _frames(60 * 20)
	print("  gull states seen: ", gull_states, "  takeovers ", takeovers, "  food eaten ", gull_food, "  gulls ", gm.gulls.size())
	_check("gulls land (LAND)", gull_states.get("LAND", 0) > 0)
	_check("gulls walk or peck on the ground", gull_states.get("WALK", 0) + gull_states.get("PECK", 0) + gull_states.get("WALK_TO_FOOD", 0) > 0)
	_check("gulls take off again (TAKEOFF)", gull_states.get("TAKEOFF", 0) > 0)
	# walk the player at a landed gull: it must flee
	var landed: Node3D = null
	for k in 60 * 40:
		for g in gm.gulls:
			if g.is_grounded():
				landed = g
				break
		if landed:
			break
		await _frames(1)
	if landed:
		var f0 := gull_flees
		p.global_position = landed.global_position + Vector3(0, 0.4, 2.0)
		await _frames(60 * 2)
		_check("a landed gull flees the player (%d)" % (gull_flees - f0), gull_flees > f0 or gull_states.get("FLEE", 0) > 0)
	else:
		_check("a landed gull to test fleeing", false)
	_check("relays fired: gull_ate %d (food eaten %d), gull_fled %d (flees %d)" % [relay_ate, gull_food, relay_fled, gull_flees], relay_ate > 0 and relay_fled > 0 and relay_fled == gull_flees)
	# ---- 4. whale
	print("=== 4. whale ===")
	var wc: Node = main.get_node("Whale")
	wc.enabled = false
	var segs: Array = wc.band.segments
	var outside := 0
	var samples := 0
	var farthest_out := 0.0
	var nearest := INF
	var whale_n := 3
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--whale_n="):
			whale_n = int(a.get_slice("=", 1))
	for k in whale_n:
		while wc.is_active():
			await _frames(1)
		_check("whale appear() #%d" % (k + 1), wc.appear())
		var sk: Array = wc.whale.find_children("*", "Skeleton3D", true, false)
		var skel: Skeleton3D = sk[0] if sk.size() > 0 else null
		while wc.is_active():
			await _frames(3)
			if not wc.is_active() or not wc.whale.visible:
				break                     # the sequence ended during the wait (hidden, root offset already applied)
			var q: Vector3 = skel.global_transform * skel.get_bone_global_pose(0).origin if skel else wc.whale.global_position
			samples += 1
			nearest = minf(nearest, Vector2(q.x, q.z).distance_to(Vector2(0, -15)))
			var best := INF
			for s in segs:
				var dx := maxf(maxf(float(s.x[0]) - q.x, q.x - float(s.x[1])), 0.0)
				var dz := maxf(maxf(float(s.z[0]) - q.z, q.z - float(s.z[1])), 0.0)
				best = minf(best, Vector2(dx, dz).length())
			if best > 3.0:
				outside += 1
				print("  whale outside by %.1f m at %s, seq %s clip %s left %.2f, anim pos %.2f / %.2f" % [best, q, wc._seq, wc.anim.current_animation, wc._clip_left, wc.anim.current_animation_position, wc.anim.current_animation_length])
			farthest_out = maxf(farthest_out, best)
	print("  appearances ", wc.appear_log)
	_check("whale stays in its band: %d samples, %d outside (> 3 m), worst %.1f m, nearest %.0f m from the pier" % [samples, outside, farthest_out, nearest], samples > 50 and outside == 0)
	# ---- 5. day / night
	print("=== 5. day / night ===")
	var dn: Node = main.get_node("DayNight")
	var seen := {dn.period: true}
	dn.period_seconds = 3.0
	dn.blend_seconds = 0.5
	for k in 60 * 16:
		await _frames(1)
		seen[dn.period] = true
	dn.period_seconds = 240.0
	_check("clock cycles all four periods: %s" % [seen.keys()], seen.size() == 4)
	# ---- 7. the Bureau of Sand peek
	print("=== 7. Bureau of Sand ===")
	var b: Node3D = main.get_node("BureauOfSand")
	var c: Vector3 = b.ROOT_POS
	var yaw: float = deg_to_rad(b.ROOT_YAW)
	var front := Vector3(sin(yaw), 0, cos(yaw))
	var tops: Array = b._peek_nodes
	_check("peek nodes: roof, front wall, sign (%d)" % tops.size(), tops.size() == 3)
	p.global_position = c + front * 6.0 + Vector3(0, 0.5, 0)
	await _frames(30)
	var shut: bool = not b.peek and tops.all(func(n): return n.visible)
	_check("6 m away: closed (roof, front wall, sign shown)", shut)
	p.global_position = c + front * 3.0 + Vector3(0, 0.5, 0)
	await _frames(30)
	_check("3.0 m away: still closed", not b.peek)
	p.global_position = c + front * 2.0 + Vector3(0, 0.5, 0)
	await _frames(30)
	_check("2.0 m away: open (top hidden)", b.peek and tops.all(func(n): return not n.visible))
	p.global_position = c + front * 6.0 + Vector3(0, 0.5, 0)
	await _frames(30)
	_check("back at 6 m: closed again", not b.peek and tops.all(func(n): return n.visible))
	_check("castle GLB hulls dropped (world's GH_COL_V5_Bureau_* used): kept %d" % b.castle_hulls_kept, b.castle_hulls_kept == 0)
	var cast: Node = b.get_node("Castle")
	var walls := cast.find_child("BUREAU_Walls", true, false) as MeshInstance3D
	var wa := walls.global_transform * walls.get_aabb()
	var inside := 0
	for id in b.crabs:
		var cp: Vector3 = b.crab_pos(id)
		if wa.grow(0.01).has_point(Vector3(cp.x, wa.position.y + 0.01, cp.z)):
			inside += 1
	_check("crabs at their desks inside the walls' bounds (%d / %d)" % [inside, b.crabs.size()], inside == b.crabs.size() and b.crabs.size() == 5)
	# ---- 6. townsfolk over the whole run
	print("=== 6. townsfolk ===")
	var stuck := 0
	var least := INF
	for id in tf.npcs:
		var n = tf.npcs[id]
		stuck += int(n.stats.get("stuck_events", 0))
		least = minf(least, folk_path.get(id, 0.0))
		print("  %-10s walked %.0f m, stuck %d, steps %d" % [id, folk_path.get(id, 0.0), n.stats.get("stuck_events", 0), n.stats.get("steps", 0)])
	_check("townsfolk all walked (least %.0f m) with 0 stuck events (%d)" % [least, stuck], least > 30.0 and stuck == 0)
	_check("player never fell (%d frames below y -1)" % falls, falls == 0)
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

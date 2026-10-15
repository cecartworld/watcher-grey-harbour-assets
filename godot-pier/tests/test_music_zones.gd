extends SceneTree
## Music zones from npc_config.cfg [music_zone_bounds] against the real layout:
##   godot --headless --path . -s res://tests/test_music_zones.gd -- --audio_headless=true
## Moves the player through the town in an order a walk would take (so the box entered last wins) and checks
## HarbourAudio.current_zone at each stop.

const STOPS := [
	[Vector3(0, 0.3, -10), "pier"],
	[Vector3(0, 0.3, 15.0), "pier"],          # the pier box ends at z 16
	[Vector3(-20, 0.3, 18), "quay_street"],
	[Vector3(-14, 0.3, 22), "grey_harbour_arcade"],
	[Vector3(-20, 0.3, 18), "quay_street"],
	[Vector3(-27.6, 0.3, 22), "warehouse_no3"],
	[Vector3(-20, 0.3, 18), "quay_street"],
	[Vector3(0, 0.3, 18), "quay_street"],     # the pier head is quay; the plaza starts at z 23.5
	[Vector3(0, 0.3, 28), "plaza"],
	[Vector3(7.2, 0.3, 29), "bureau_of_sand"],
	[Vector3(0, 0.3, 28), "plaza"],
	[Vector3(0, 0.3, 32.5), "ship_chandler"],
	[Vector3(0, 0.3, 28), "plaza"],
	[Vector3(0, 0.3, 24.2), "town_1840s_fronts"],  # spawn point: plaza edge inside the frontage
	[Vector3(0, 0.3, 18), "quay_street"],
	[Vector3(12.9, 0.3, 18), "quay_street"],
	[Vector3(12.9, 0.3, 25), "grey_harbour_times"],
	[Vector3(12.9, 0.3, 18), "quay_street"],
	[Vector3(-19.8, 0.3, 22), "town_1840s_fronts"],  # between Warehouse No. 3 and the Tavern
	[Vector3(-14, 0.3, 22), "grey_harbour_arcade"],      # building beats frontage
	[Vector3(0, 0.3, 22), "town_1840s_fronts"],     # quay overlap, frontage wins
	[Vector3(0, 0.3, 20), "quay_street"],
	[Vector3(30, 0.3, 22), "net_sheds"],
	[Vector3(39.7, 0.3, 25.3), "phone_booth"],
	[Vector3(46.4, 0.3, 32.7), "bureau_of_sand_castle"],
	[Vector3(10, 0.3, 6), "market_pier"],
	[Vector3(-42, 0.5, 10), "boathouse"],
	[Vector3(-19.75, 0.3, 36), "net_alley"],
	[Vector3(-7.25, 0.3, 38), "stair_alley"],
	[Vector3(-10, 6.0, 47.5), "cliff_stairs"],
	[Vector3(-30, 13.3, 65), "cliff_heath"],
	[Vector3(-2, 13.6, 52), "cliff_lookout"],
	[Vector3(35, 0.3, 37), "net_sheds"],          # v6 beach
	[Vector3(-57, 0.3, 5), "coves"],
	[Vector3(0, 0.3, -10), "pier"],
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main      # HarbourAudio builds the config boxes once a current scene exists
	for i in 10:
		await process_frame
	var ha := root.get_node_or_null("HarbourAudio")
	if ha == null:
		print("RESULT: FAIL (no HarbourAudio autoload)")
		quit(1)
		return
	var zones := get_nodes_in_group("music_zone").map(func(n): return n.zone_name)
	print("music zones in the scene: ", zones)
	var p: CharacterBody3D = main.get_node("Player")
	p.set_physics_process(false)
	var ok := true
	for s in STOPS:
		p.global_position = s[0]
		for i in 6:
			await physics_frame
		var got: String = ha.current_zone
		var good: bool = got == s[1]
		ok = ok and good
		print("%-22s want %-20s got %-20s %s" % [str(s[0]), s[1], got, "ok" if good else "FAIL"])
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

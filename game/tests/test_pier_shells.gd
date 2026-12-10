extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_pier_shells.gd
## Pier shells for PUZZLES Piers 1-5: reused decks, one new E1 deck, Marker3D anchors, clearance.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	OS.set_environment("GH_SHIP_DEPART", "0")
	OS.set_environment("GH_PIER_SHELLS", "0")
	var dummy := Node3D.new()
	root.add_child(dummy)
	ok(not GHPierShells.enabled(), "GH_PIER_SHELLS=0 disables the layer")
	ok(GHPierShells.apply(dummy) == null, "apply is a no-op when disabled")
	dummy.free()
	OS.set_environment("GH_PIER_SHELLS", "")
	OS.set_environment("GH_PIER4_FERRIS", "0")
	ok(not GHPierShells.ferris_enabled(), "GH_PIER4_FERRIS=0 disables the Pier 4 wheel")
	OS.set_environment("GH_PIER4_FERRIS", "")
	ok(GHPierShells.ferris_enabled(), "Pier 4 wheel is on when the toggle is unset")

	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	ok(w.main.has_meta("pier_shells") and w.main.get_meta("pier_shells") == true, "layout_v3 applied GHPierShells")
	var layer := w.main.get_node_or_null("PierShells") as GHPierShells
	ok(layer != null, "PierShells node is on main")
	if layer == null:
		print("RESULT: FAIL (%d)" % fails); quit(fails); return
	ok(GHPierShells.attach(w) == layer, "attach is idempotent")
	ok(w.main.get_node_or_null("PierShells") == layer, "no second PierShells node")

	# Reused / unchanged decks
	var b1 := w.main.get_node_or_null("BuildingPier") as Node3D
	var b2 := w.main.get_node_or_null("MiddlePier") as Node3D
	ok(b1 != null and b1.get_meta("playable") == true, "Pier 1 reuses walkable BuildingPier")
	ok(b2 != null and b2.get_meta("playable") == true, "Pier 2 reuses walkable MiddlePier (code true, not visible-only)")
	ok(w.main.get_node_or_null("Pier4") != null and w.main.get_node("Pier4").get_meta("playable") == true, "Pier 4 new walkable deck")
	ok(w.main.get_node_or_null("CavePier") != null and w.main.get_node("CavePier").get_meta("playable") == false, "Cave pier still look-only")
	ok(w.main.get_node_or_null("FarSidePier") != null and w.main.get_node("FarSidePier").get_meta("playable") == false, "Far-side pier still look-only")
	ok(w.main.find_child("UnusedSlot_W1", true, false) != null, "PIER_SLOT_W1 left as unused marker")
	ok(w.main.get_node_or_null("Pier5") == null and w.main.get_node_or_null("Pier5Jetty") == null, "no Pier 5 jetty (would clip the boardwalk / BuildingPier)")
	ok(layer.get_meta("pier4_shifted") == false and is_zero_approx(GHPierShells.PIER4_SHIFT_M), "Pier 4 not shifted off E1")
	ok(layer.get_meta("pier5_jetty_built") == false, "Pier 5 jetty flag is off")

	ok(is_equal_approx(GHPierShells.PIER4_A.x, 15.5) and is_equal_approx(GHPierShells.PIER4_B.z, -4.03), "Pier 4 at PIER_SLOT_E1 15.5, 15.97 to -4.03")
	# Market clearance: west rail at 15.5-1.45 = 14.05, market ends 13.70
	ok(GHPierShells.PIER4_A.x - 1.45 > 13.70, "Pier 4 west rail clear of the Market east edge (%.2f > 13.70)" % (GHPierShells.PIER4_A.x - 1.45))

	# Anchors: named Marker3D. Art under them belongs to GHPierDressing, not the shell.
	var expected := {
		"Pier1_Anchors": ["Booth", "MoonPhone", "FerryStage", "Tender", "CoffeeBench", "SteamRacer", "PlatformBarrow", "HaltHatchProposed", "End", "NewspaperBox", "DockLantern", "MooringBollard", "Lifebuoy", "Pier1_BoatSlot_A", "Pier1_BoatSlot_B", "Pier1_Dockworker_A", "Pier1_Dockworker_B"],
		"Pier2_Anchors": ["CrateStack", "GoodsShed", "CargoCrane", "NetPiles", "HumanfishBucket", "FinkmanSpectacles", "CellarHatch", "Fishermen", "TourSloop", "NewspaperBox", "DockLantern", "MooringBollard", "Lifebuoy", "Pier2_BoatSlot_A", "Pier2_BoatSlot_B", "Pier2_Dockworker_A", "Pier2_Dockworker_B"],
		"Pier3_Anchors": ["NewspaperBox", "DockLantern", "MooringBollard", "Lifebuoy", "Pier3_BoatSlot_A", "Pier3_BoatSlot_B", "Pier3_Dockworker_A", "Pier3_Dockworker_B"],
		"Pier4_Anchors": ["PromenadeShelter", "PromenadeBench", "EvidencePolaroid", "Minstrels", "BarrelOrgan", "NightLanternLine", "NellMotor", "StorkLanding", "FerrisSlot", "TicketBooth", "Fishermen", "NewspaperBox", "DockLantern", "MooringBollard", "Lifebuoy", "Pier4_BoatSlot_A", "Pier4_BoatSlot_B", "Pier4_Dockworker_A", "Pier4_Dockworker_B"],
		"Pier5_Anchors": ["Slipway", "CanoeLaunch", "Rowboat", "Dinghy", "BoatShed", "BarnacledBeams", "TideLineBottle", "KelpPiles", "Fishermen", "NewspaperBox", "DockLantern", "MooringBollard", "Lifebuoy", "Pier5_BoatSlot_A", "Pier5_BoatSlot_B", "Pier5_Dockworker_A", "Pier5_Dockworker_B"],
	}
	var lh_min := GHPierShells.closest_existing_to_lighthouse()
	var pen_min := GHPierShells.closest_existing_to_peninsula()
	var rig_min := GHPierShells.closest_existing_to_rig()
	ok(lh_min > 160.0 and rig_min > 420.0, "existing closest ends: LH %.1f m, peninsula %.1f m, rig %.1f m" % [lh_min, pen_min, rig_min])

	var new_ends: Array[Vector3] = [GHPierShells.PIER4_B, GHPierShells.PIER5_SLIP]
	for p in new_ends:
		ok(GHPierShells.dist_to_lighthouse(p) + 0.05 >= lh_min, "new end %s not closer to the lighthouse than existing (%.1f >= %.1f)" % [p, GHPierShells.dist_to_lighthouse(p), lh_min])
		ok(GHPierShells.dist_to_peninsula(p) + 0.05 >= pen_min, "new end %s not closer to the peninsula than existing (%.1f >= %.1f)" % [p, GHPierShells.dist_to_peninsula(p), pen_min])
		ok(GHPierShells.dist_to_rig(p) + 0.05 >= rig_min, "new end %s not closer to the Sealab rig than existing (%.1f >= %.1f)" % [p, GHPierShells.dist_to_rig(p), rig_min])
		ok(not GHPierShells.in_stage_keepout(p), "new end %s is outside the Eighth Channel keep-out" % p)

	for grp in expected:
		var g: Node3D = layer.get_node_or_null(grp)
		ok(g != null, "%s is present" % grp)
		if g == null: continue
		var stray: Array = []
		for mi in g.find_children("*", "MeshInstance3D", true, false):
			var owned := false
			var n: Node = mi
			while n and n != g:
				if n.has_meta("pier_dressing"):
					owned = true
					break
				n = n.get_parent()
			if not owned:
				stray.append(String(mi.name))
		ok(stray.is_empty(), "%s art meshes belong to pier dressing only (%s)" % [grp, stray])
		for nm in expected[grp]:
			var m: Node = g.get_node_or_null(nm)
			ok(m is Marker3D, "%s/%s is a Marker3D" % [grp, nm])
			if m is Marker3D:
				var gp: Vector3 = (m as Marker3D).global_position
				ok(not GHPierShells.in_stage_keepout(gp), "%s/%s is outside the Eighth Channel keep-out" % [grp, nm])
				if String(nm).contains("BoatSlot"):
					ok(GHPierShells.dist_to_lighthouse(gp) + 0.05 >= lh_min, "%s not closer to the lighthouse than existing (%.1f)" % [nm, GHPierShells.dist_to_lighthouse(gp)])
					ok(GHPierShells.dist_to_peninsula(gp) + 0.05 >= pen_min, "%s not closer to the peninsula than existing (%.1f)" % [nm, GHPierShells.dist_to_peninsula(gp)])
					ok(GHPierShells.dist_to_rig(gp) + 0.05 >= rig_min, "%s not closer to the Sealab rig than existing (%.1f)" % [nm, GHPierShells.dist_to_rig(gp)])

	# Signs
	for i in range(1, 6):
		var s: Node = layer.get_node_or_null("Sign_Pier%d" % i)
		ok(s != null, "PIER %d sign is present" % i)
		if s:
			var lab := s.find_child("Text", true, false) as Label3D
			ok(lab != null and lab.text == "PIER %d" % i, "sign reads PIER %d" % i)

	# Walkability: stand on reused decks and the new Pier 4, including the boardwalk crossing
	for tp in [
		Vector3(-42.5, 0.6, -16.8),   # BuildingPier / Pier 1
		Vector3(-12.0, 0.6, -20.0),   # MiddlePier / Pier 2
		Vector3(0.0, 0.6, 0.8),       # Pier 3 / boardwalk crossing
		Vector3(15.5, 0.6, 0.8),      # Pier 4 x boardwalk (y 0 tie-in)
		Vector3(15.5, 1.0, 8.6),      # Pier 4 raised span over the library shore path
		Vector3(15.5, 1.0, 15.1),     # Pier 4 landward ramp
		Vector3(15.5, 1.0, 5.1),      # Pier 4 seaward ramp
		Vector3(15.5, 0.6, -2.0),     # Pier 4 seaward end
	]:
		w.place_player(tp)
		for i in 40: await physics_frame
		ok(w.player.global_position.y > -0.3, "stands on deck at %s (y %.2f)" % [tp, w.player.global_position.y])

	# Pier 4 layered raise: headroom over the spit, boardwalk still at y 0, anchors follow the deck
	ok(is_equal_approx(GHPierShells.pier4_deck_y(8.6), GHPierShells.PIER4_RAISE), "pier4_deck_y at shore path z 8.6 is the raised span (%.2f)" % GHPierShells.pier4_deck_y(8.6))
	ok(is_equal_approx(GHPierShells.pier4_deck_y(0.8), GHPierShells.DECK), "pier4_deck_y at the boardwalk is y 0")
	ok(is_equal_approx(GHPierShells.pier4_deck_y(-4.03), GHPierShells.DECK), "pier4_deck_y at the seaward end is y 0")
	ok(w.main.get_node_or_null("Pier4Landward") != null, "Pier 4 raised landward span is present")
	ok(w.main.get_node_or_null("Pier4RampLandward") != null and w.main.get_node_or_null("Pier4RampSeaward") != null, "Pier 4 ramps are present")
	var dw_a: Node = layer.get_node_or_null("Pier4_Anchors/Pier4_Dockworker_A")
	ok(dw_a is Marker3D and is_equal_approx((dw_a as Marker3D).global_position.y, GHPierShells.PIER4_RAISE), "Pier4_Dockworker_A sits on the raised span")
	var boat4: Node = layer.get_node_or_null("Pier4_Anchors/Pier4_BoatSlot_A")
	ok(boat4 is Marker3D and is_equal_approx((boat4 as Marker3D).global_position.y, GHPierShells.DECK), "Pier4_BoatSlot_A stays at water y 0")
	var minstrel: Node = layer.get_node_or_null("Pier4_Anchors/Minstrels")
	ok(minstrel is Marker3D and is_equal_approx((minstrel as Marker3D).global_position.y, GHPierShells.PIER4_RAISE), "Minstrels sit on the raised span")

	# Pier5_BoatSlot_A is an empty marker. PF_Rowboat_Boathouse is not a live node name.
	var slot5: Node = layer.get_node_or_null("Pier5_Anchors/Pier5_BoatSlot_A")
	ok(slot5 is Marker3D and (slot5 as Marker3D).get_child_count() == 0, "Pier5_BoatSlot_A is an empty Marker3D (no boat mesh, no lookup)")
	ok(w.find_child("PF_Rowboat_Boathouse", true, false) == null, "PF_Rowboat_Boathouse is not a live node; the slot does not expect it")

	# Walk the 18 x 12 m T-head (tied at z -4.03)
	for tp in [
		Vector3(15.5, 0.6, -8.0),    # mid T-head
		Vector3(15.5, 0.6, -15.0),   # seaward, just landward of the hub
		Vector3(8.5, 0.6, -10.0),    # west apron
		Vector3(22.5, 0.6, -10.0),   # east apron
	]:
		w.place_player(tp)
		for i in 40: await physics_frame
		ok(w.player.global_position.y > -0.3, "stands on Pier 4 T-head at %s (y %.2f)" % [tp, w.player.global_position.y])

	# Wheel-only T-head and 18 m Ferris (GH_PIER4_FERRIS on by default)
	ok(layer.get_meta("pier4_ferris") == true, "Pier 4 ferris meta is on")
	ok(w.main.get_node_or_null("Pier4FerrisDeck") != null, "Pier 4 T-head deck is present")
	ok(w.main.get_node("Pier4FerrisDeck").get_meta("playable") == true, "Pier 4 T-head is walkable")
	var ferris: Node = layer.get_node_or_null("Pier4Ferris")
	ok(ferris != null, "Pier4Ferris is on the shell layer")
	ok(layer.find_child("FerrisWheel", true, false) != null, "18 m Ferris wheel exists when the toggle is on")
	var top_cam: Node = layer.find_child("Pier4_FerrisTop_Camera", true, false)
	ok(top_cam is Marker3D, "Pier4_FerrisTop_Camera is a Marker3D")
	if top_cam is Marker3D:
		var tc: Vector3 = (top_cam as Marker3D).global_position
		ok(is_equal_approx(tc.x, GHPierShells.PIER4_WHEEL_C.x) and is_equal_approx(tc.z, GHPierShells.PIER4_WHEEL_C.z), "camera marker is over the hub xz")
		ok(absf(tc.y - (GHPierShells.PIER4_WHEEL_C.y + GHPierShells.PIER4_WHEEL_R)) < 0.05, "camera marker is at the wheel top (y %.2f)" % tc.y)
	var hub_c := Vector3(15.5, 11.0, -10.03)
	ok(GHPierShells.PIER4_WHEEL_C.is_equal_approx(hub_c), "hub is the T-head centre (15.5, 11, -10.03)")
	ok(GHPier4Ferris.HUB.is_equal_approx(GHPierShells.PIER4_WHEEL_C), "wheel hub matches the shell hub")
	ok(is_equal_approx(GHPierShells.PIER4_WHEEL_R, 9.0), "wheel radius is 9 m (18 m across)")
	ok(is_equal_approx(GHPier4Ferris.RADIUS, 9.0), "wheel was not scaled down")
	ok(is_equal_approx(GHPierShells.PIER4_THEAD_Z1, -4.03), "T-head is tied to the current seaward end at z -4.03")
	ok(is_equal_approx(GHPierShells.PIER4_THEAD_X1 - GHPierShells.PIER4_THEAD_X0, 18.0), "T-head is 18 m wide")
	ok(is_equal_approx(GHPierShells.PIER4_THEAD_Z1 - GHPierShells.PIER4_THEAD_Z0, 12.0), "T-head is 12 m deep")
	# The platform still reaches south of Sloop A (mesh z -11.80) and stays north of the
	# scenic galleon bowsprit (z -25.77). The centred hub shares the sloop's z, but the
	# wheel's west rim (x 6.5) stays east of Sloop A's berth (x 4.9).
	ok(GHPierShells.PIER4_THEAD_Z0 < -11.80 and GHPierShells.PIER4_THEAD_Z0 > -25.77, "T-head stays south of Sloop A and north of the scenic galleon")
	ok(GHPierShells.PIER4_WHEEL_C.x - GHPierShells.PIER4_WHEEL_R > 4.9, "centred wheel stays east of Sloop A")
	var fx0 := 1.0e9
	var fx1 := -1.0e9
	var fz0 := 1.0e9
	var fz1 := -1.0e9
	var foot_list := GHPier4Ferris.feet()
	ok(foot_list.size() == 4, "four A-frame feet")
	for f in foot_list:
		fx0 = minf(fx0, f.x); fx1 = maxf(fx1, f.x)
		fz0 = minf(fz0, f.z); fz1 = maxf(fz1, f.z)
		ok(is_zero_approx(f.y), "foot %s rests on the deck top" % f)
		ok(f.x > GHPierShells.PIER4_THEAD_X0 and f.x < GHPierShells.PIER4_THEAD_X1, "foot %s is inside the T-head in x" % f)
		ok(f.z > GHPierShells.PIER4_THEAD_Z0 and f.z < GHPierShells.PIER4_THEAD_Z1, "foot %s is on the deck, not over the water" % f)
	ok(fx1 - fx0 < GHPierShells.PIER4_THEAD_W and fz1 - fz0 < GHPierShells.PIER4_THEAD_D, "A-frame footprint (%.2f x %.2f m) fits the 18 x 12 deck" % [fx1 - fx0, fz1 - fz0])
	var stilts := 0
	for mi in (ferris as Node).find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		if mesh is CylinderMesh and (mesh as CylinderMesh).height > 2.0 and (mi as Node3D).global_position.y < 0.0:
			stilts += 1
	ok(stilts == 0, "no seaward water stilts under the wheel")
	var deck := w.main.get_node("Pier4FerrisDeck") as Node3D
	var harbour := w.main.get_node("Harbour") as Node
	var src_posts := harbour.find_child("GH_PierPosts", true, false) as MeshInstance3D
	var src_deck := harbour.find_child("GH_PierDeck", true, false) as MeshInstance3D
	ok((deck.get_node("Strip0_PierDeck") as MeshInstance3D).mesh == src_deck.mesh, "T-head deck planks are the shared pier mesh")
	var src_top := src_posts.get_aabb().position.y + src_posts.get_aabb().size.y
	ok(src_top > 0.8, "shared pier post mesh still has its uprights (top y %.2f)" % src_top)
	for strip in deck.get_children():
		if not (strip is MeshInstance3D) or not String(strip.name).ends_with("PierPosts"):
			continue
		var pile := strip as MeshInstance3D
		ok(pile.mesh != src_posts.mesh, "%s is a clipped copy, not the shared mesh" % pile.name)
		var ab := pile.get_aabb()
		ok(ab.position.y < -2.0, "%s piles still run down into the water (y %.2f)" % [pile.name, ab.position.y])
		ok(ab.position.y + ab.size.y <= 0.05, "%s has no upright above the deck (top y %.2f)" % [pile.name, ab.position.y + ab.size.y])
	var rail := deck.get_node("Pier4TheadRail") as Node3D
	ok(rail != null, "perimeter rail is on the T-head")
	var posts: Array = rail.get_meta("posts")
	var spans: Array = rail.get_meta("spans")
	var gap: Vector2 = rail.get_meta("gap_x")
	ok(posts.size() >= 28 and spans.size() == posts.size() - 1, "rail posts %d, ropes %d (one opening)" % [posts.size(), spans.size()])
	var in_gap := 0
	for p in posts:
		var at: Vector3 = p
		if absf(at.z - GHPierShells.PIER4_THEAD_Z1) < 0.3 and at.x > gap.x + 0.15 and at.x < gap.y - 0.15:
			in_gap += 1
		var box := AABB(at + Vector3(-0.1, 0.0, -0.1), Vector3(0.2, GHPierShells.RAIL_POST_H, 0.2))
		ok(GHPier4Ferris.post_conflict(box) == "", "rail post %s clears the wheel" % at)
	ok(in_gap == 0, "stem opening has no rail post")
	for span in spans:
		var a: Vector3 = span[0]
		var b: Vector3 = span[1]
		var dist := Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))
		ok(dist >= 1.5 and dist <= 2.05, "rope span %.2f m is between 1.5 and 2 m" % dist)
		var crosses := (a.x < gap.x and b.x > gap.y) or (b.x < gap.x and a.x > gap.y)
		ok(not crosses, "rope does not cross the stem opening")
		var rope_box := AABB(Vector3(minf(a.x, b.x), 0.4, minf(a.z, b.z)), Vector3(absf(b.x - a.x) + 0.05, 0.7, absf(b.z - a.z) + 0.05))
		ok(GHPier4Ferris.post_conflict(rope_box) == "", "rope %s -> %s clears the wheel" % [a, b])
	# Existing seaward anchors and boat slots stay put
	var slot_b: Node = layer.get_node_or_null("Pier4_Anchors/Pier4_BoatSlot_B")
	ok(slot_b is Marker3D and absf((slot_b as Marker3D).global_position.x - 19.10) < 0.05 and absf((slot_b as Marker3D).global_position.z - -1.03) < 0.05, "Pier4_BoatSlot_B stays at 19.10, -1.03")
	var fslot: Node = layer.get_node_or_null("Pier4_Anchors/FerrisSlot")
	ok(fslot is Marker3D and absf((fslot as Marker3D).global_position.z - -0.43) < 0.05, "FerrisSlot marker stays on the existing seaward deck")
	# CEC clearance rules for every T-head corner and the hub
	for p in GHPierShells.pier4_ferris_clearance_points():
		ok(GHPierShells.dist_to_lighthouse(p) + 0.05 >= lh_min, "T-head point %s not closer to the lighthouse than existing (%.1f >= %.1f)" % [p, GHPierShells.dist_to_lighthouse(p), lh_min])
		ok(GHPierShells.dist_to_peninsula(p) + 0.05 >= pen_min, "T-head point %s not closer to the peninsula than existing (%.1f >= %.1f)" % [p, GHPierShells.dist_to_peninsula(p), pen_min])
		ok(GHPierShells.dist_to_rig(p) + 0.05 >= rig_min, "T-head point %s not closer to the Sealab rig than existing (%.1f >= %.1f)" % [p, GHPierShells.dist_to_rig(p), rig_min])
		ok(not GHPierShells.in_stage_keepout(p), "T-head point %s is outside the Eighth Channel keep-out" % p)
	# MiddlePier CarnivalPier / wheel is not spawned or moved by this layer
	ok(w.main.get_node_or_null("CarnivalPier") == null, "no MiddlePier CarnivalPier is spawned by the shell layer")

	# Inspira: StorkLanding, P2.120 (Minstrels / BarrelOrgan) and P2.45 (EvidencePolaroid)
	# stay reachable. The T-head must not cover or block those anchors.
	for nm in ["StorkLanding", "Minstrels", "BarrelOrgan", "EvidencePolaroid"]:
		var mk: Node = layer.get_node_or_null("Pier4_Anchors/%s" % nm)
		ok(mk is Marker3D, "%s anchor is present" % nm)
		if not (mk is Marker3D):
			continue
		var ap: Vector3 = (mk as Marker3D).global_position
		ok(ap.z > GHPierShells.PIER4_THEAD_Z1 - 0.01, "%s stays landward of the T-head (z %.2f > %.2f)" % [nm, ap.z, GHPierShells.PIER4_THEAD_Z1])
		w.place_player(ap + Vector3(0, 0.6, 0))
		for i in 40: await physics_frame
		ok(w.player.global_position.y > -0.3, "player can stand at %s (y %.2f)" % [nm, w.player.global_position.y])
		var dxz := Vector2(w.player.global_position.x, w.player.global_position.z).distance_to(Vector2(ap.x, ap.z))
		ok(dxz < 1.5, "player stays at %s xz (drift %.2f m)" % [nm, dxz])

	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)

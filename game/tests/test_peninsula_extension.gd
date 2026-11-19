extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_peninsula_extension.gd
## Lighthouse peninsula extension + SilverSliver saucer clearing.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	OS.set_environment("GH_SHIP_DEPART", "0")
	OS.set_environment("GH_PENINSULA_EXT", "0")
	var dummy := Node3D.new()
	root.add_child(dummy)
	ok(not GHPeninsulaExtension.enabled(), "GH_PENINSULA_EXT=0 disables the layer")
	ok(GHPeninsulaExtension.apply(dummy) == null, "apply is a no-op when disabled")
	dummy.free()
	OS.set_environment("GH_PENINSULA_EXT", "")
	ok(GHPeninsulaExtension.enabled(), "layer is on when the toggle is unset")

	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 24: await process_frame
	ok(w.main.has_meta("peninsula_extension") and w.main.get_meta("peninsula_extension") == true, "layout_v3 applied GHPeninsulaExtension")
	var layer: GHPeninsulaExtension = w.main.get_node_or_null("PeninsulaExtension") as GHPeninsulaExtension
	ok(layer != null, "PeninsulaExtension node is on main")
	if layer == null:
		print("RESULT: FAIL (%d)" % fails); quit(fails); return
	ok(GHPeninsulaExtension.attach(w) == layer, "attach is idempotent")
	ok(w.main.get_node_or_null("PeninsulaExtension") == layer, "no second PeninsulaExtension node")

	# Existing land / lighthouse / spit were not moved or edited.
	var pen: Node3D = w.main.get_node_or_null("NorthPeninsula") as Node3D
	ok(pen != null, "NorthPeninsula still present")
	if pen:
		var ab: AABB = AABB(); var first: bool = true
		for mi in pen.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			ab = a if first else ab.merge(a); first = false
		ok(abs(ab.position.x - GHPeninsulaExtension.OLD_X.x) < 0.2 and abs(ab.end.x - GHPeninsulaExtension.OLD_X.y) < 0.2, "existing peninsula AABB x unchanged (%.2f..%.2f)" % [ab.position.x, ab.end.x])
		ok(abs(ab.position.z - GHPeninsulaExtension.OLD_Z.x) < 0.2 and abs(ab.end.z - GHPeninsulaExtension.OLD_Z.y) < 0.2, "existing peninsula AABB z unchanged (%.2f..%.2f)" % [ab.position.z, ab.end.z])
		ok(pen.get_child_count() == 56, "NorthPeninsula child count unchanged (%d)" % pen.get_child_count())
	var lh: MeshInstance3D = w.main.get_node_or_null("Harbour/GH_LHTower") as MeshInstance3D
	if lh:
		var lc: Vector3 = (lh.global_transform * lh.get_aabb()).get_center()
		ok(Vector2(lc.x, lc.z).distance_to(Vector2(-150.0, -170.0)) < 8.0, "lighthouse still at LH4 (%.1f, %.1f)" % [lc.x, lc.z])
	var spit: Node3D = w.main.get_node_or_null("Spit") as Node3D
	ok(spit != null and spit.get_child_count() == 8, "existing spit lobes unchanged")

	var spot: Marker3D = layer.get_node_or_null("SaucerSpot") as Marker3D
	ok(spot != null, "SaucerSpot marker is present")
	if spot:
		ok(spot.get_script() == null, "SaucerSpot has no script")
		ok(spot.get_child_count() == 0, "SaucerSpot has no child mesh or hooks")
		ok(abs(spot.global_position.x - GHPeninsulaExtension.PAD_C.x) < 0.05 and abs(spot.global_position.z - GHPeninsulaExtension.PAD_C.z) < 0.05, "SaucerSpot at the clearing centre (%.2f, %.2f, %.2f)" % [spot.global_position.x, spot.global_position.y, spot.global_position.z])
		ok(spot.global_position.y > 1.5 and spot.global_position.y < 7.0, "SaucerSpot is on the new ground (y %.2f)" % spot.global_position.y)
		ok(layer.find_child("SilverSliver", true, false) == null and layer.find_child("Saucer", true, false) == null, "no saucer mesh")

	# Seam: the new pad overlaps the existing west / seaward lip.
	var seam: Vector3 = Vector3(-166.0, 0.0, -186.0)
	ok(GHPeninsulaExtension.xz_dist_to_pad(seam) < 2.0, "new land joins the existing peninsula at the west / seaward lip (gap %.2f m)" % GHPeninsulaExtension.xz_dist_to_pad(seam))
	# The pad itself sits west / seaward of the old AABB, not toward town.
	ok(GHPeninsulaExtension.PAD_C.x < GHPeninsulaExtension.OLD_X.x or GHPeninsulaExtension.PAD_C.z < GHPeninsulaExtension.OLD_Z.x, "new pad centre is west or seaward of the existing peninsula")

	# t298u: no pier end closer than the existing FarSidePier floor.
	ok(abs(GHPeninsulaExtension.xz_dist_to_old(Vector3(-108, 0, -10)) - 144.91) < 0.2, "existing FarSidePier distance is still 144.9 m")
	for e in GHPeninsulaExtension.PIER_ENDS:
		var d: float = GHPeninsulaExtension.xz_dist_to_grown(e[1])
		ok(d >= GHPeninsulaExtension.FAR_SIDE_MIN - 0.05, "%s is %.2f m from the grown peninsula (>= 144.9)" % [e[0], d])
	ok(abs(GHPeninsulaExtension.lh_to_rig() - 331.06) < 0.2, "lighthouse still 331 m from the Sealab rig")
	var rig_d: float = GHPeninsulaExtension.grown_to_rig()
	ok(rig_d > 240.0, "new land stays well clear of the rig (%.1f m)" % rig_d)

	# Walkable clearing (the existing mound is walkable; the visual spit lobes are not).
	if spot:
		w.place_player(spot.global_position + Vector3(0, 1.2, 0))
		for i in 40: await physics_frame
		var got: Vector3 = w.player.global_position
		var drift: float = Vector2(got.x, got.z).distance_to(Vector2(spot.global_position.x, spot.global_position.z))
		ok(got.y > 1.0 and got.y < 8.0, "stands at SaucerSpot (y %.2f)" % got.y)
		ok(drift < 2.0, "stand drift at SaucerSpot is %.2f m" % drift)
		# A point on the clearing, 4 m off centre, still on the pad.
		var off: Vector3 = spot.global_position + Vector3(4, 1.2, 0)
		w.place_player(off)
		for i in 40: await physics_frame
		got = w.player.global_position
		ok(got.y > 1.0 and Vector2(got.x, got.z).distance_to(Vector2(off.x, off.z)) < 2.0, "stands on the clearing (y %.2f)" % got.y)

	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)


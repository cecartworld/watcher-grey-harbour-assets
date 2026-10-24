extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_beach_tan.gd
## CEC 23 Oct: whole beach in the Bureau's light tan; crosshatch sand layer + Bureau shells kept.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	var m: Node3D = w.main
	ok(int(m.get_meta("beach_tan", 0)) > 5000, "beach vertices recoloured (%d)" % int(m.get_meta("beach_tan", 0)))
	var left := 0; var tan := 0; var hatched := true
	for n in m.get_node("Town").get_children():
		if not (n is MeshInstance3D and String(n.name).begins_with("TownGround")): continue
		var mi := n as MeshInstance3D
		if mi.material_overlay == null: hatched = false
		for si in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(si)
			var col = a[Mesh.ARRAY_COLOR]; var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if col == null: continue
			for i in v.size():
				var y := (mi.global_transform * v[i]).y
				if GHBeachTan.is_sand(col[i], y): left += 1
				elif y <= GHBeachTan.MAX_Y and Vector3(col[i].r - GHBeachTan.TAN.r, col[i].g - GHBeachTan.TAN.g, col[i].b - GHBeachTan.TAN.b).length() < 0.03: tan += 1
	ok(left == 0, "no dark / grey beach vertex colour left (%d)" % left)
	ok(tan > 5000, "beach is one tan (%d vertices)" % tan)
	ok(hatched, "crosshatch overlay still on every TownGround mesh")
	var bb: Node = m.bureau.get_node_or_null("BureauBeach")
	var shells := 0
	if bb: for c in bb.get_children(): if String(c.name).begins_with("Shell"): shells += 1
	ok(shells >= 6, "Bureau seashells kept (%d)" % shells)
	print("RESULT ", "OK" if fails == 0 else "FAILED %d" % fails)
	quit(fails)

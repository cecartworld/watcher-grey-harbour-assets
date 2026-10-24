extends SceneTree
## Headless: godot --path game -s res://tests/test_cliff_windows.gd
## CEC 22 Oct: cliff-facing backs/sides get period windows (non-destructive decals), dim lamplight in some at night.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _near(a: Color, b: Color) -> bool: return absf(a.r-b.r) + absf(a.g-b.g) + absf(a.b-b.b) < 0.03
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	var body_count := w.find_children("GH_COL_*", "StaticBody3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var c := w.main.get_node_or_null("CliffWindows") as GHCliffWindows
	ok(c != null, "CliffWindows attached by GHNpcHooks")
	print("buildings ", c.buildings_done, " panes ", c.windows.size(), " lit ", c.lit_count())
	ok(c.buildings_done.has("GH_COL_CoalShed"), "red stilt house (Vane's home) has windows")
	var shed := c.windows.filter(func(x): return x.building == "GH_COL_CoalShed")
	ok(shed.any(func(x): return x.face == "back") and shed.any(func(x): return x.face != "back"), "stilt house: back + side panes")
	ok(c.buildings_done.size() >= 6, "every cliff-facing building done (%d)" % c.buildings_done.size())
	ok(c.windows.all(func(x): return x.face == "back" or x.pos.z > GHCliffWindows.body_aabb(w.find_child(x.building, true, false)).get_center().z - 0.01), "side panes only on the cliff half, street fronts untouched")
	ok(c.windows.all(func(x): return absf(x.normal.y) < 0.2), "panes upright on walls (no roofs)")
	# non-destructive + phone-light
	ok(w.find_children("GH_COL_*", "StaticBody3D", true, false).size() == body_count, "no building geometry/colliders added or removed")
	ok(c.find_children("*", "CollisionObject3D", true, false).is_empty(), "no colliders, no door/interaction (exterior only)")
	ok(c.find_children("*", "Area3D", true, false).is_empty() and c.find_children("*", "MeshInstance3D", true, false).is_empty(), "no hotspots, no loose meshes")
	var mms := c.find_children("*", "MultiMeshInstance3D", true, false)
	ok(mms.size() == 3, "3 MultiMeshes")
	ok(mms.all(func(m): return (m as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF), "no shadows")
	for col in [GHCliffWindows.FRAME_COL, GHCliffWindows.GLASS_DAY]: ok(col.s < 0.35 and col.v < 0.3, "murky palette %s" % col.to_html(false))
	ok(GHCliffWindows.GLASS_LIT.s < 0.6 and GHCliffWindows.GLASS_LIT.v < 0.6, "lamplight is dim + desaturated")
	ok(c.lit_count() > 0 and c.lit_count() < c.windows.size(), "SOME panes lit (%d/%d)" % [c.lit_count(), c.windows.size()])
	# day / night
	var dn = w.main.get("day_night")
	var li: int = c.windows.find(c.windows.filter(func(x): return x.lit)[0])
	dn.set_period("noon", true)
	await create_timer(0.6).timeout
	ok(c.glow < 0.01 and c.glass_color(li).is_equal_approx(GHCliffWindows.GLASS_DAY), "by day lit panes are dark glass")
	dn.set_period("dark", true)
	await create_timer(0.6).timeout
	ok(c.glow > 0.95, "at night glow follows lamp_mul (%.2f)" % c.glow)
	ok(c.glass_color(li).r > GHCliffWindows.GLASS_DAY.r + 0.2, "lit pane warm at night")
	var unlit: int = c.windows.find(c.windows.filter(func(x): return not x.lit)[0])
	ok(c.glass_color(unlit).is_equal_approx(GHCliffWindows.GLASS_DAY), "unlit pane stays dark at night")
	# swap hook
	c.exclude = ["GH_COL_CoalShed"]; c.rebuild()
	ok(not c.buildings_done.has("GH_COL_CoalShed") and c.windows.size() > 0, "swap hook: stilt house panes removable via exclude + rebuild()")
	ok(c.get_children().size() == 3, "rebuild leaves exactly 3 MultiMeshes")
	print("RESULT: ", "OK (0 fails)" if fails == 0 else "FAILED (%d fails)" % fails)
	quit(1 if fails else 0)

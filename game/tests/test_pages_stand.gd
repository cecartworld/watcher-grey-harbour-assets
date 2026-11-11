extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_pages_stand.gd
## Professor Pages pages_rig_v1 at Liquid Lief stand; telescope gate intact; feet on deck.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	GHLiefStand.store_override = {"telescope_saw_pages_stand": true}
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 50: await process_frame
	GHNpcHooks.attach(w)
	for i in 20: await process_frame
	var st = w.main.get_node_or_null("LiefStand") as GHLiefStand
	ok(st != null, "GHLiefStand attached")
	if st == null:
		print("fails=", fails); quit(fails); return
	ok(st.visible, "stand visible after telescope_saw_pages_stand")
	ok(st.pages != null and st.pages.get_node_or_null("Pages") != null, "pages_rig_v1 instanced as Pages")
	ok(st.table != null and st.crate != null and st.echo != null, "Echo/table/crate primitives kept")
	ok(GHLiefStand.flag("telescope_saw_pages_stand"), "FLAG_SCOPE still telescope_saw_pages_stand")
	ok(not st.placed_pages.is_empty(), "GHNpcPlacement returned Pages spot")
	var floor_nm := String(st.placed_pages.get("floor", ""))
	ok(GHNpcPlacement.is_floor_name(floor_nm), "Pages on walkable floor (%s)" % floor_nm)
	ok(GHNpcPlacement.is_clear(w, st.pages.global_position, 0.5), "Pages standing clear")
	ok(GHRigRestPose.bone_count(st.pages) >= 40, "Pages skeleton bones>=40 (got %d)" % GHRigRestPose.bone_count(st.pages))
	var clips: Array = GHRigRestPose.has_clips(st.pages)
	ok(clips.is_empty(), "no shipped idle clips on pages_rig_v1 (rest pose path)")
	var dy := GHRigRestPose.upperarm_dir_y(st.pages, "l")
	ok(dy < -0.35, "left upperarm hangs after rest pose (dir.y=%.2f)" % dy)
	# Gate still works when flag cleared
	GHLiefStand.store_override = {}
	st._apply_gate()
	ok(not st.visible, "stand hidden without telescope flag")
	GHLiefStand.store_override = {"telescope_saw_pages_stand": true}
	st._apply_gate()
	ok(st.visible, "stand reopens with flag")
	var look: Array = st.interact("pages", "look")
	ok(look.size() == 1 and String(look[0]).contains("laboratory coat"), "Pages look line")
	print("PLACE ", st.pages.global_position, " floor=", floor_nm)
	print("fails=", fails)
	quit(fails)

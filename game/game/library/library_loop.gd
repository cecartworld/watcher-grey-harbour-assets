class_name GHLibraryLoop
extends Node3D
## CEC 22 Oct: the Octopus Librarian book loop, additive in the existing Pier Library + shoreline (PUZZLES P2.80-P2.89).
## No new landscape; all new figures/props are native primitives except the reused wooden-bench-02e2c8.glb (pier bench).
## * The female Octopus Librarian (existing Pier Library desk) lends 3 soggy washed-up books, one at a time
##   (LibraryState). Talk = borrow / return; the returns slot = shelving for 1 Groten a day (guaranteed income) and the
##   old MISSING pamphlet for her brother Oliver (held at the PSY-CORP Sea Lab, Tank Room B).
## * Ambient bark under the pier: "Return your books on time!"
## * Student crabs at recess (noon) collect soggy books on the shore near the Bureau; their MISSING signs are for Juniper.
## * A Bureau-Crab late collector (fine, late notice) and Bureau reception (second stamp, 2 Groten).
## * Watcher reading sightings 2 (Main pier bench) and 3 (Pages' table, off-hours): additive poses, a new open-page
##   state each, readable over his shoulder (Look, or just walking close); a Bureau-Crab walks up and states the fine,
##   hands over the notice (sighting 3: taps his shoe with a claw first). Non-hostile.

const LS := preload("res://game/library/library_state.gd")
const BENCH_GLB := "res://assets/props/wooden-bench-02e2c8.glb"
const PIER_BENCH := Vector3(1.15, 0.0, -20.0)    # Main pier deck (y 0), seaward half, clear of his post at z -43.6
const PIER_BENCH_YAW := -90.0
const BARK := "Return your books on time!"
const BARK_EVERY_S := 22.0
const BARK_NEAR_M := 16.0
const SIGHT_M := 14.0
const LOOK_LIBRARIAN := "The Octopus Librarian, below the boards: spectacles on a chain, three arms turning pages, two stamping cards, one pointing a little crab back to its seat."
const LOOK_SLOT := "A returns slot in a barnacled post, mouth stuffed with damp spines. Something papery is wedged behind it."
const PAMPHLET := "MISSING: OLIVER MANTLEBY.\nOctopus, eight arms, ink-stained.\nLast seen near the Sea Lab.\n\n(sun-faded; someone has circled a letter \"B\" in pencil)"
const JUNIPER := "MISSING: JUNIPER.\nCrab. Wife. Went for a walk on the pier.\nPlease bring her home."
const CRAB_BARKS := ["Book! Wet book!", "This one has a fish in it.", "Miss Rowena says carry flat.", "Miss Juniper lost. We made signs."]
const CRAB_FINE := "Bureau of Sand, sir. One Groten a day, late. Fee is fee."
const CRAB_HANDS := "The crab hands the Watcher a pink late notice: \"1 GROTEN PER DAY. TWO STAMPS REQUIRED.\""
const CRAB_TAP := "Tap. Tap. A claw, on the toe of his boot."

var main: Node3D
var world: Node3D
var library_pos := Vector3.ZERO
var bark_label: Label3D
var students: Node3D
var collector: Node3D
var readers := {}            # n -> GHReadingWatcher
var active_sighting := 0
var time_scale := 1.0
var _bark_t := 0.0
var _beat_running := false
var bench: Node3D

static func flag(f: String) -> bool: return bool(LS.flags().get(f, false))
static func set_flag(f: String) -> void: LS.flags()[f] = true

static func attach(w: Node3D) -> GHLibraryLoop:
	var m: Node3D = w.main
	if m.has_node("LibraryLoop"): return m.get_node("LibraryLoop")
	var l := GHLibraryLoop.new(); l.name = "LibraryLoop"; l.main = m; l.world = w
	m.add_child(l)
	l._build()
	return l

# ------------------------------------------------------------ helpers
func _mat(c: Color, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9
	if emit > 0.0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = emit
	return m
func _box(p: Node3D, size: Vector3, pos: Vector3, c: Color, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size; mi.mesh = b; mi.material_override = _mat(c); mi.position = pos
	if nm != "": mi.name = nm
	p.add_child(mi); return mi
func _label(p: Node3D, t: String, pos: Vector3, px := 0.003, size := 32, col := Color("#2b2723"), bill := false) -> Label3D:
	var l := Label3D.new(); l.text = t; l.position = pos; l.pixel_size = px; l.font_size = size; l.modulate = col; l.outline_size = 0
	if bill: l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	p.add_child(l); return l
func _hot(n: String, kind: String, at: Vector3, size: Vector3, look: String, walk := Vector3.INF, talk := false) -> GHHotspot:
	var hs := GHHotspot.new(); hs.setup(n, Vector3.ZERO, size, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_layer = 1 << 1; hs.collision_mask = 0; hs.monitoring = false
	add_child(hs); hs.global_position = at
	hs.walk_to = at if walk == Vector3.INF else walk
	hs.set_meta("npc_id", kind); hs.set_meta("npc_kind", kind); hs.set_meta("talkable", talk); hs.set_meta("handler", self)
	return hs
func _crab(p: Node3D, nm: String, pos: Vector3, scale := 1.0) -> Node3D:
	var c := Node3D.new(); c.name = nm; p.add_child(c); c.position = pos; c.scale = Vector3.ONE * scale
	var sm := SphereMesh.new(); sm.radius = 0.09; sm.height = 0.1
	var body := MeshInstance3D.new(); body.mesh = sm; body.material_override = _mat(Color("#a8452f")); body.position.y = 0.06; c.add_child(body)
	for s in [-1, 1]:
		var cl := _box(c, Vector3(0.05, 0.035, 0.05), Vector3(s * 0.09, 0.07, 0.07), Color("#8f3a28")); cl.name = "Claw_%d" % s
	return c

# ------------------------------------------------------------ build
func _build() -> void:
	library_pos = GHLayoutV4.LIBRARY
	var lib := main.find_child("PierLibrary", true, false) as Node3D
	if lib: library_pos = lib.global_position
	var deck_spot := Vector3(library_pos.x - 1.8, 0.35, library_pos.z - 0.4)   # the Market deck above her (talk through the boards)
	_hot("Octopus Librarian", "librarian", library_pos + Vector3(0, 0.6, 0), Vector3(1.4, 1.2, 1.2), LOOK_LIBRARIAN, deck_spot, true)
	var slot := Node3D.new(); slot.name = "ReturnsSlot"; add_child(slot); slot.global_position = library_pos + Vector3(-0.9, 0, 0.9)
	_box(slot, Vector3(0.16, 0.9, 0.16), Vector3(0, 0.45, 0), Color("#4a3c30"), "Post")
	_box(slot, Vector3(0.18, 0.05, 0.12), Vector3(0, 0.75, 0.05), Color("#1f1c1a"), "Mouth")
	var pam := _box(slot, Vector3(0.12, 0.16, 0.005), Vector3(0, 0.6, -0.085), Color("#c9bea3"), "Pamphlet")
	pam.visible = not flag("find_missing_brother_pamphlet")
	_hot("Returns slot", "returns_slot", slot.global_position + Vector3(0, 0.6, 0), Vector3(0.5, 0.9, 0.5), LOOK_SLOT, deck_spot)
	bark_label = _label(self, "", library_pos + Vector3(0, 1.4, 0), 0.004, 34, Color("#a9b4bd"), true); bark_label.name = "LibrarianBark"; bark_label.visible = false
	_build_shore()
	_build_signs()
	_build_sightings()
	var dn = main.get("day_night")
	if dn and dn.has_signal("period_changed"): dn.period_changed.connect(_on_period)

func _bureau_pos() -> Vector3:
	var b = main.get("bureau")
	return (b as Node3D).global_position if b else Vector3(40.0, -0.36, 30.6)

func _build_shore() -> void:
	var bp := _bureau_pos()
	students = Node3D.new(); students.name = "StudentCrabs"; add_child(students)
	students.global_position = Vector3(bp.x + 1.5, bp.y + 0.3, bp.z - 2.2)
	var cols := [Color("#3d4a55"), Color("#4b3f38"), Color("#5a5246")]
	for i in 3:
		var c := _crab(students, "Student_%d" % i, Vector3(i * 0.45 - 0.45, 0, (i % 2) * 0.3), 1.0)
		_box(c, Vector3(0.12, 0.03, 0.16), Vector3(0, 0.14, 0), cols[i], "SoggyBook")
	var sb := _label(students, "\"%s\"" % CRAB_BARKS[0], Vector3(0, 0.7, 0), 0.003, 30, Color("#a9b4bd"), true); sb.name = "StudentBark"
	_hot("Student crabs", "students", students.global_position + Vector3(0, 0.15, 0), Vector3(1.6, 0.5, 1.0), "Little crabs at recess, each dragging a soggy book up the sand, sideways and proud.", Vector3.INF, true)
	collector = _crab(self, "LateCollector", Vector3.ZERO, 1.25)
	collector.global_position = Vector3(bp.x - 1.2, bp.y + 0.3, bp.z + 0.9)
	_box(collector, Vector3(0.1, 0.004, 0.13), Vector3(0.0, 0.135, 0), Color("#d9a5a5"), "PinkNotice")
	_hot("Bureau-Crab (late collector)", "collector", collector.global_position + Vector3(0, 0.12, 0), Vector3(0.5, 0.4, 0.5), "A Bureau-Crab in a tiny visor, a stack of pink notices under one claw.", Vector3.INF, true)
	_hot("Bureau reception", "reception", bp + Vector3(0, 0.5, 1.2), Vector3(0.6, 0.6, 0.4), "A slot in the sandcastle wall marked RECEPTION, and a rubber stamp the size of a crab.")

func _build_signs() -> void:
	var bp := _bureau_pos()
	var spots := [bp + Vector3(-2.4, 0.3, -1.0), Vector3(2.0, 0.35, 3.0), Vector3(1.2, 0.0, -8.0)]   # Bureau shore, Market deck, Main pier
	for i in spots.size():
		var s := Node3D.new(); s.name = "MissingJuniper_%d" % i; add_child(s); s.global_position = spots[i]
		_box(s, Vector3(0.05, 0.9, 0.05), Vector3(0, 0.45, 0), Color("#4a3c30"))
		_box(s, Vector3(0.36, 0.44, 0.01), Vector3(0, 0.95, 0.03), Color("#c9bea3"), "Paper")
		var l := _label(s, "MISSING:\nJUNIPER", Vector3(0, 1.02, 0.037), 0.0022, 40, Color("#5e2f28")); l.name = "Text"
		_hot("MISSING poster", "juniper_sign", s.global_position + Vector3(0, 0.95, 0), Vector3(0.45, 0.5, 0.2), JUNIPER)

# ------------------------------------------------------------ sightings 2 and 3
func _build_sightings() -> void:
	if ResourceLoader.exists(BENCH_GLB):
		bench = (load(BENCH_GLB) as PackedScene).instantiate(); bench.name = "PierBench"; add_child(bench)
		bench.global_position = PIER_BENCH; bench.rotation_degrees.y = PIER_BENCH_YAW
	var r2 := GHReadingWatcher.make(main, PIER_BENCH + Vector3(0, 0.45, 0) + Vector3(-0.1, 0, 0), PIER_BENCH_YAW, true, "ReadingWatcher_Pier")
	var stand: Node3D = main.get_node_or_null("LiefStand")
	var r3_pos := Vector3(4.0, 0.35, 7.1)
	var r3_yaw := 180.0
	if stand:
		r3_pos = stand.global_position + stand.global_transform.basis.x * -1.1 + stand.global_transform.basis.z * 0.9
		r3_yaw = stand.rotation_degrees.y
	var r3 := GHReadingWatcher.make(main, r3_pos, r3_yaw, false, "ReadingWatcher_Pages")
	readers = {2: r2, 3: r3}
	for n in readers:
		var r: GHReadingWatcher = readers[n]
		r.visible = false
		var book := Node3D.new(); book.name = "Book"; r.add_child(book); book.position = r.hands_mid_local()
		book.rotation_degrees.x = -50
		var pg := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.3, 0.012, 0.21); pg.mesh = bm; pg.material_override = _mat(Color("#b9b1a0")); book.add_child(pg)
		var sg: Dictionary = LS.sightings()[n - 1]
		var hs := _hot("The Watcher, reading", "reader_%d" % n, r.global_position + Vector3(0, 0.9, 0), Vector3(0.8, 1.6, 0.8), "", r.global_position + r.global_transform.basis.z * 1.2)
		hs.look_text = "Over his shoulder: %s\n%s" % [sg.page, sg.note]
		hs.set_meta("reader", n); r.set_meta("hook", hs)
		var crab := _crab(r, "FineCrab", Vector3(1.6, 0.0, 1.2) - Vector3(0, r.global_position.y - (PIER_BENCH.y if n == 2 else r3_pos.y), 0), 1.2)
		crab.visible = false
		r.set_meta("crab", crab)
		var say := _label(r, "", Vector3(0, 1.9, 0.3), 0.0035, 30, Color("#d9cfc0"), true); say.name = "Say"

## Which sighting should be on: 2 after CS.18; 3 after 2 + the Liquid Lief table seen. -1 none.
func want_sighting() -> int:
	if bool(world.get("act3")): return -1
	if not flag(GHOldManCover.ID): return -1
	if not flag("watcher_sighting_2"): return 2
	if not flag("watcher_sighting_3") and flag("lief_table_seen"): return 3
	return -1

func _set_active(n: int) -> void:
	if n == active_sighting: return
	if active_sighting > 0:
		var old: GHReadingWatcher = readers[active_sighting]
		old.visible = false; (old.get_meta("hook") as CollisionObject3D).collision_layer = 0
		old.restore_post(main)
		if active_sighting == 3: _stand_off_hours(false)
	active_sighting = maxi(n, 0)
	if n > 0:
		var r: GHReadingWatcher = readers[n]
		r.visible = true; (r.get_meta("hook") as CollisionObject3D).collision_layer = 1 << 1
		r.hide_post(main)
		if n == 3: _stand_off_hours(true)

## Sighting 3 is "off-hours" at Pages' table: the table and crate stay, Pages and the Echo are away.
func _stand_off_hours(on: bool) -> void:
	var st: Node3D = main.get_node_or_null("LiefStand")
	if st == null: return
	for nm in ["ProfessorPages", "HoodedEcho"]:
		var n := st.get_node_or_null(nm) as Node3D
		if n: n.visible = not on
	for nm in ["Hook_pages", "Hook_echo"]:
		var h := st.get_node_or_null(nm) as CollisionObject3D
		if h: h.collision_layer = 0 if on else 1 << 1
	st.set_process(not on)

func sighted(n: int) -> bool:
	var p: Node3D = world.get("player"); var cam: Camera3D = world.get("cam")
	var r: GHReadingWatcher = readers.get(n)
	if p == null or r == null or not r.visible: return false
	return p.global_position.distance_to(r.global_position) <= SIGHT_M and (cam == null or cam.is_position_in_frustum(r.head_world()))

## The Bureau-Crab beat: walks up, (3: taps his shoe), states the fine, hands the notice. Then the sighting is done.
func crab_beat(n: int) -> void:
	if _beat_running: return
	_beat_running = true
	var r: GHReadingWatcher = readers[n]
	var crab: Node3D = r.get_meta("crab")
	var say: Label3D = r.get_node("Say")
	crab.visible = true
	var foot := Vector3(0.12, crab.position.y, 0.42)
	var tw := create_tween(); tw.tween_property(crab, "position", foot, 1.6 / time_scale)
	await tw.finished
	if n == 3:
		say.text = CRAB_TAP
		for k in 2:
			var t2 := create_tween(); t2.tween_property(crab.get_node("Claw_1"), "position:y", 0.13, 0.12 / time_scale); t2.tween_property(crab.get_node("Claw_1"), "position:y", 0.07, 0.12 / time_scale)
			await t2.finished
		set_flag("crab_tapped_shoe")
	say.text = "\"%s\"" % CRAB_FINE
	await get_tree().create_timer(1.6 / time_scale).timeout
	say.text = CRAB_HANDS
	for f in LS.sightings()[n - 1].flags: set_flag(String(f))
	set_flag("watcher_late_notice_%d" % n)
	await get_tree().create_timer(1.6 / time_scale).timeout
	say.text = ""
	var back := create_tween(); back.tween_property(crab, "position", Vector3(1.6, crab.position.y, 1.2), 1.4 / time_scale)
	await back.finished
	crab.visible = false
	set_flag("watcher_sighting_%d" % n)
	_beat_running = false

func _process(dt: float) -> void:
	# sightings
	if not _beat_running:
		var want := want_sighting()
		var p: Node3D = world.get("player")
		if want != active_sighting:
			# don't pop him off a bench in plain view: switch only while the player is far from both spots
			if active_sighting <= 0 or (p and p.global_position.distance_to(readers[active_sighting].global_position) > 25.0): _set_active(want)
		if active_sighting > 0 and not flag("watcher_sighting_%d" % active_sighting) and sighted(active_sighting):
			crab_beat(active_sighting)
	# Librarian's bark
	_bark_t += dt
	var pl: Node3D = world.get("player")
	if pl and pl.global_position.distance_to(library_pos) < BARK_NEAR_M and _bark_t >= BARK_EVERY_S / time_scale:
		bark()
	# recess: students on the shore at noon (always if there is no clock)
	var dn = main.get("day_night")
	students.visible = dn == null or String(dn.get("period")) in ["noon", "morning"]

func bark() -> void:
	_bark_t = 0.0
	bark_label.text = BARK; bark_label.visible = true
	get_tree().create_timer(3.0 / time_scale).timeout.connect(func(): if is_instance_valid(bark_label): bark_label.visible = false)

func _on_period(p: String) -> void:
	if p == "morning": LS.advance_day()

# ------------------------------------------------------------ verbs (GHNpcHooks generic handler)
func _inv(item: String, add := true) -> void:
	var tr := get_tree().root
	var c := tr.get_node_or_null("C"); var inv := tr.get_node_or_null("I")
	if inv == null or c == null or c.get("player") == null: return
	var it = inv.get_item_instance(item)
	if it == null: return
	if add: inv.add_item(it)
	elif inv.is_item_in_inventory(item): it.remove()

func interact(kind: String, verb: String) -> Array:
	match kind:
		"librarian":
			if verb == "look": return [LOOK_LIBRARIAN]
			if verb not in ["talk", "use", "take"]: return []
			var s = LS.S()
			if String(s.borrowed_book) != "":
				var id := String(s.borrowed_book)
				var r = LS.return_book()
				if r.ok: _inv(String(LS.book(id).item), false)
				return ["Octopus Librarian: \"%s\"" % r.line]
			if not LS.can_borrow(): return ["Octopus Librarian: \"Your card shows a case still open, dear. The Bureau's stamp first.\""]
			var nb = LS.borrow()
			if nb == "": return ["Octopus Librarian: \"You've read all three! I'm almost cross. Almost.\""]
			_inv(String(LS.book(nb).item))
			return ["Octopus Librarian: \"One at a time, dear, like grief. This one's barely dry: %s. Back in %d days, or the Bureau comes calling.\"" % [LS.book(nb).title, LS.LOAN_DAYS]]
		"returns_slot":
			if verb == "look": return [LOOK_SLOT]
			if verb not in ["use", "take"]: return []
			var out := []
			if not flag("find_missing_brother_pamphlet") and flag("library_borrowing"):
				set_flag("find_missing_brother_pamphlet"); set_flag("librarian_brother_thread")
				var pam := get_node_or_null("ReturnsSlot/Pamphlet") as Node3D
				if pam: pam.visible = false
				out.append("Behind the slot, a pamphlet, sun-faded soft as cloth:\n" + PAMPHLET)
			out.append(LS.shelve().line)
			return out
		"collector":
			if verb == "look": return ["A Bureau-Crab in a tiny visor, a stack of pink notices under one claw."]
			if verb not in ["talk", "use"]: return []
			if LS.late_days() <= 0: return ["Bureau-Crab: \"Nothing owing. Yet. The Bureau is patient. The Bureau is also counting.\""]
			var r = LS.collect_fine()
			if r.ok: _inv("LateNotice")
			return ["Bureau-Crab: \"%s\"" % r.line]
		"reception":
			if verb == "look": return ["A slot in the sandcastle wall marked RECEPTION, and a rubber stamp the size of a crab."]
			if verb not in ["use", "talk"]: return []
			var r = LS.bureau_stamp()
			return ["Reception crab: \"%s\"" % r.line]
		"students":
			if verb == "look": return ["Little crabs at recess, each dragging a soggy book up the sand, sideways and proud."]
			if verb != "talk": return []
			var i = LS.day() % CRAB_BARKS.size()
			var t = CRAB_BARKS[i if flag("library_borrowing") else 0]
			(students.get_node("StudentBark") as Label3D).text = "\"%s\"" % t
			return ["Student crab: \"%s\"" % t]
		"juniper_sign":
			if verb == "look" or verb == "use" or verb == "take":
				set_flag("missing_juniper_signs"); return [JUNIPER]
			return []
	if kind.begins_with("reader_"):
		var n := int(kind.trim_prefix("reader_"))
		var sg: Dictionary = LS.sightings()[n - 1]
		if verb == "look": set_flag("watcher_sighting_%d_read" % n); return ["Over his shoulder: " + String(sg.page), String(sg.note)]
		if verb == "talk": return ["He turns a page, very slowly, the way the sea turns a stone."]
	return []

# ------------------------------------------------------------ reading a borrowed book / the notice (inventory click)
## Pages for book id; sets examine_book_N and, with its context flag, clue_fragment_N (P2.83).
static func examine_book(id: String) -> Array:
	var b = LS.book(id)
	if b.is_empty(): return []
	var n := String(id).trim_prefix("B")
	set_flag("examine_book_" + n)
	for c in b.context_any:
		if flag(String(c)): set_flag(String(b.clue_flag))
	var kept = LS.days_kept() if String(LS.S().borrowed_book) == id else 3
	var very := flag("very_late_" + id)
	if flag("clue_fragment_1") and flag("clue_fragment_2") and flag("clue_fragment_3"): set_flag("cross_reference")
	return GHBookView.book_pages(b, kept, very)

static func notice_pages() -> Array:
	var s = LS.S()
	return GHBookView.notice_pages(bool(s.stamp_library), bool(s.stamp_bureau), int(s.fine_paid))

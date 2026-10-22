class_name GHOldManCover
extends Node
## old_man_cover_cutscene = CS.18 (id assigned via Inspira, 22 Oct).
## CEC via Grok Bot 22 Oct: the first time the player sees the Watcher reading, a short (~7 s) native-camera beat:
##   1) push in from the room camera to his hands and the open pages (his margin notes in pencil),
##   2) cut to the front cover, title clearly readable (self-made cover: 3D Label3D + a brief UI card for this shot only),
##   3) hold, 4) hand control back on the same spot, position and inventory unchanged.
## REQ first_watcher_reading_sighting -> PLAY old_man_cover_cutscene -> UNLOCK book_recognized. Plays once; click skips.
## Never interrupts: deferred until the player has been idle IDLE_S (no walk, no verb busy, no talk, no lens view).
## Sighting 1 (canon 22 Oct): the Watcher sits reading on the existing BEACH bench (GH_PF_BeachBench) in an additive
## seated, book-holding pose (GHReadingWatcher). His pier post (binoculars, lens anchors) is hidden, never moved, until the
## cutscene ends (or you reach the post first); then he is back at his post. Book: a procedural prop in his hands.
## Text rule: the cover shows only title + author; pages are generic printed lines (no quoted text) + his own margin notes.
## Ambient harbour keeps playing; no music sting fits (only full tracks exist), no new voice.

const ID := "old_man_cover_cutscene"
const CS := "CS.18"
const REQ := "first_watcher_reading_sighting"
const UNLOCK := "book_recognized"
const UNLOCK2 := "know_pier_library"
const BENCH_SEAT := Vector3(36.5, 0.5, 30.6)   # GH_PF_BeachBench seat top (GHLayoutV3.BENCH)
const BENCH_YAW := 180.0                        # faces the sea
const POST_NEAR_M := 12.0                        # reach his post before seeing him read: he is simply back there
const SIGHT_M := 16.0            # within this range and on screen = he's been seen
const IDLE_S := 1.5
const LENGTH_S := 7.2
const T_COVER := 3.0             # cut to the cover
const T_FADE := 6.6              # card fades, camera returns at LENGTH_S
const MARGIN_NOTES := [
	"the sea keeps no ledger, yet I am ever in arrears.",
	"Mem: 1 Groten to the Octopus. -W.",
]
const COVER_TITLE := "THE OLD MAN\nAND THE SEA"
const COVER_AUTHOR := "ERNEST HEMINGWAY"
const COVER_STAMP := "PIER LIBRARY, beneath the Market pier\nDue back on the day stamped.\nLate: 1 Groten per day."
const INK := Color("#2b2723")
const COVER_COL := Color("#3d4a55")    # murky harbour blue
const SPINE_COL := Color("#4b3f38")    # damp brown
const PAPER := Color("#b9b1a0")        # grey, sea-worn paper

static var _fallback := {}
static var store_override = null

var main: Node3D
var world: Node3D
var watcher: Node3D               # the reading Watcher on the bench (GHReadingWatcher)
var reader: GHReadingWatcher
var post: Node3D
var book: Node3D
var open_book: Node3D
var closed_book: Node3D
var playing := false
var time_scale := 1.0            # tests speed it up
var _idle_t := 0.0
var _skip := false
var _layer: CanvasLayer
var card: Control
var last_shot := ""              # "pages" / "cover" (tests + screenshots)

# ------------------------------------------------------------ flags
static func _flags() -> Dictionary:
	if store_override is Dictionary: return store_override
	var ml := Engine.get_main_loop()
	var g: Node = ml.root.get_node_or_null("Globals") if ml is SceneTree else null
	return g.watcher_flags if g and g.get("watcher_flags") is Dictionary else _fallback

static func flag(f: String) -> bool: return bool(_flags().get(f, false))
static func set_flag(f: String) -> void: _flags()[f] = true
static func reset() -> void:
	for f in [REQ, ID, UNLOCK, UNLOCK2]: _flags().erase(f)

static func attach(w: Node3D) -> GHOldManCover:
	var m: Node3D = w.main
	if m.has_node("OldManCover"): return m.get_node("OldManCover")
	var c := GHOldManCover.new(); c.name = "OldManCover"; c.main = m; c.world = w
	m.add_child(c)
	c._build()
	return c

# ------------------------------------------------------------ the book (procedural; self-made cover)
func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm
	mi.material_override = _mat(c); mi.position = pos
	if nm != "": mi.name = nm
	parent.add_child(mi)
	return mi

func _label(parent: Node3D, text: String, px: float, pos: Vector3, col: Color, size := 32) -> Label3D:
	var l := Label3D.new(); l.text = text; l.pixel_size = px; l.font_size = size; l.modulate = col
	l.outline_size = 0; l.shaded = false; l.double_sided = false; l.position = pos
	l.autowrap_mode = TextServer.AUTOWRAP_OFF; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func _build() -> void:
	post = main.get_node_or_null("Watcher") as Node3D
	reader = GHReadingWatcher.make(main, BENCH_SEAT, BENCH_YAW, true, "ReadingWatcher_Beach")
	watcher = reader
	book = Node3D.new(); book.name = "OMATS_Book"
	watcher.add_child(book)
	book.position = reader.hands_mid_local()
	# open: two pages in a shallow V, tilted up toward his eyes
	open_book = Node3D.new(); open_book.name = "Open"; book.add_child(open_book)
	open_book.rotation_degrees = Vector3(-50, 0, 0)
	for s in [-1, 1]:
		var pg := Node3D.new(); pg.name = "Page_%s" % ("L" if s < 0 else "R"); open_book.add_child(pg)
		pg.rotation_degrees = Vector3(0, 0, -s * 8.0)
		_box(pg, Vector3(0.15, 0.012, 0.21), Vector3(s * 0.076, -0.008, 0), COVER_COL)     # board
		_box(pg, Vector3(0.14, 0.006, 0.2), Vector3(s * 0.074, 0.002, 0), PAPER)          # paper block
		for i in 12:   # printed lines (unreadable at this size; no quoted text)
			_box(pg, Vector3(0.088 if i % 5 != 4 else 0.05, 0.001, 0.0035), Vector3(s * 0.066, 0.0056, -0.082 + i * 0.0135), Color("#5d5750"))
		var note := _label(pg, MARGIN_NOTES[0 if s < 0 else 1], 0.0002, Vector3(s * 0.074, 0.0062, 0.084), Color("#2c3c50"), 30)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD; note.width = 0.12 / 0.0002
		note.name = "MarginNote_%s" % ("L" if s < 0 else "R")
		note.rotation_degrees = Vector3(-90, 180, 0)   # pencilled across the head of the page, facing the reader
	# closed: the front cover, shown to camera in the cover shot
	closed_book = Node3D.new(); closed_book.name = "Closed"; book.add_child(closed_book)
	closed_book.visible = false
	closed_book.position = Vector3(0, 0.06, 0.08)   # held up, in front of his fingers, for the cover shot
	_box(closed_book, Vector3(0.15, 0.21, 0.028), Vector3.ZERO, COVER_COL, "Cover")
	_box(closed_book, Vector3(0.012, 0.212, 0.03), Vector3(-0.075, 0, 0), SPINE_COL, "Spine")
	_box(closed_book, Vector3(0.13, 0.002, 0.024), Vector3(0.002, 0.1055, 0), PAPER)   # page edges
	_box(closed_book, Vector3(0.11, 0.022, 0.001), Vector3(0, -0.035, 0.0145), Color("#5e6a70"), "SeaBand")
	var t := _label(closed_book, COVER_TITLE, 0.00036, Vector3(0, 0.045, 0.0152), PAPER, 40); t.name = "CoverTitle"
	var a := _label(closed_book, COVER_AUTHOR, 0.00026, Vector3(0, -0.075, 0.0152), Color("#a99f8a"), 28); a.name = "CoverAuthor"
	update_reading()

## Reading = Acts 1-2, he isn't the player body, and you aren't close enough to be talking with him.
func reading() -> bool:
	return reader != null and reader.visible and not bool(world.get("act3"))

## On the bench until the cutscene has played (or you got to his post first); otherwise at his post.
func update_reading() -> void:
	if reader == null or playing: return
	var on_bench := not flag(ID) and not bool(world.get("act3"))
	if on_bench and post:
		var p: Node3D = world.get("player")
		if p and Vector2(p.global_position.x - post.global_position.x, p.global_position.z - post.global_position.z).length() < POST_NEAR_M and not flag(REQ):
			_flags()["missed_bench_reading"] = true
		if flag("missed_bench_reading"): on_bench = false
	reader.visible = on_bench
	if on_bench: reader.hide_post(main)
	else: reader.restore_post(main)

# ------------------------------------------------------------ trigger
func sighted() -> bool:
	if not reading(): return false
	var p: Node3D = world.get("player"); var cam: Camera3D = world.get("cam")
	if p == null or cam == null: return false
	var head := reader.head_world()
	return p.global_position.distance_to(watcher.global_position) <= SIGHT_M and cam.is_position_in_frustum(head)

func _room() -> Node:
	var n: Node = world
	while n:
		if "_busy" in n and n.has_method("_setup_world"): return n   # GHDemoRoom (no hard ref: keeps Popochiu out of harnesses)
		n = n.get_parent()
	return null

## No walk target, standing still, no verb in progress, no talk, no lens / booth view, no other overlay.
func player_idle() -> bool:
	var p: CharacterBody3D = world.get("player")
	if world.get("target") != Vector3.INF: return false
	if p and Vector2(p.velocity.x, p.velocity.z).length() > 0.15: return false
	var r := _room()
	if r and bool(r.get("_busy")): return false
	var lens := main.get_node_or_null("Lens")
	if lens and String(lens.get("viewing")) != "": return false
	var tree := get_tree()
	for nm in ["LensView", "WatcherTalk", "JournalPage"]:
		if tree.root.find_child(nm, true, false): return false
	var d := tree.root.get_node_or_null("D")
	if d and d.get("current_dialog") != null: return false
	return true

func _process(dt: float) -> void:
	if playing: return
	update_reading()
	if flag(ID): return
	if not flag(REQ):
		if sighted(): set_flag(REQ)
		else: return
	_idle_t = _idle_t + dt if player_idle() else 0.0
	if _idle_t >= IDLE_S / time_scale: play()

# ------------------------------------------------------------ play
func _inventory() -> Array:
	var i := get_tree().root.get_node_or_null("I")
	var out := []
	if i and i.get("items") is Array:
		for it in i.items: out.append(str(it))
	return out

func snapshot() -> Dictionary:
	var p: Node3D = world.get("player")
	return {"pos": p.global_position if p else Vector3.ZERO, "inv": _inventory()}

func skip() -> void: _skip = true

func _wait(t: float) -> bool:
	var end := Time.get_ticks_msec() + int(t / time_scale * 1000.0)
	while Time.get_ticks_msec() < end:
		if _skip: return false
		await get_tree().process_frame
	return not _skip

func _shot_pages() -> Array:   # [pos, look_at]
	var b := book.global_transform
	var up := watcher.global_transform.basis.y
	var fw := watcher.global_transform.basis.z.normalized()
	var c := b.origin + up * 0.02
	return [c - fw * 0.2 + up * 0.5, c]

func _shot_cover() -> Array:
	var c := closed_book.global_position
	var fw := watcher.global_transform.basis.z.normalized()
	return [c + fw * 0.42 + Vector3(0, 0.02, 0), c]

func _build_overlay() -> void:
	_layer = CanvasLayer.new(); _layer.layer = 80; _layer.name = "OldManCoverView"
	get_tree().root.add_child(_layer)
	var catcher := Control.new(); catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: skip())
	_layer.add_child(catcher)
	var hint := Label.new(); hint.text = "click to skip"; hint.modulate = Color(0.75, 0.75, 0.72, 0.55)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); hint.position = Vector2(-120, -34)
	catcher.add_child(hint)
	# the cover card (this shot only): self-made, murky palette
	card = PanelContainer.new(); card.name = "CoverCard"
	var sb := StyleBoxFlat.new(); sb.bg_color = COVER_COL; sb.border_color = SPINE_COL
	sb.set_border_width_all(10); sb.set_content_margin_all(26); sb.set_corner_radius_all(3)
	card.add_theme_stylebox_override("panel", sb)
	card.custom_minimum_size = Vector2(300, 420)
	card.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	card.position = Vector2(-380, -210)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 22)
	card.add_child(v)
	for row in [[COVER_TITLE, 34, PAPER], ["~ ~ ~", 22, Color("#7d8a90")], [COVER_AUTHOR, 18, Color("#a99f8a")], [COVER_STAMP, 12, Color("#8a8476")]]:
		var l := Label.new(); l.text = row[0]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", row[1]); l.add_theme_color_override("font_color", row[2])
		v.add_child(l)
	card.modulate.a = 0.0; card.visible = false
	catcher.add_child(card)

func play() -> void:
	if playing or flag(ID) or watcher == null: return
	playing = true; _skip = false
	set_flag(REQ)
	var p: CharacterBody3D = world.get("player")
	var snap := snapshot()
	var room := _room()
	if room: room.set("_busy", true)
	world.set("target", Vector3.INF)
	if p:
		p.velocity = Vector3.ZERO
		p.set("autopilot_input", Vector2.ZERO)
		p.set_physics_process(false)
	var cam: Camera3D = world.get("cam")
	var was_pinned := bool(world.get("_pinned"))
	var cam_xf: Transform3D = world.get("_cam_xf") if was_pinned else cam.global_transform
	var fov := cam.fov
	book.visible = true; open_book.visible = true; closed_book.visible = false
	_build_overlay()
	# 1) push in to the hands and the open pages
	var sp := _shot_pages()
	var from := cam.global_transform
	var to := Transform3D(Basis.looking_at(sp[1] - sp[0], Vector3.UP), sp[0])
	last_shot = "pages"
	var t0 := Time.get_ticks_msec()
	while not _skip:
		var k := clampf((Time.get_ticks_msec() - t0) / 1000.0 * time_scale / 2.2, 0.0, 1.0)
		var e := k * k * (3.0 - 2.0 * k)
		var xf := from.interpolate_with(to, e)
		world.call("set_camera", xf.origin, xf.origin - xf.basis.z, lerpf(fov, 40.0, e))
		if k >= 1.0: break
		await get_tree().process_frame
	if not _skip: await _wait(T_COVER - 2.2)
	# 2) cut to the front cover; 3) hold
	if not _skip:
		open_book.visible = false; closed_book.visible = true
		var cs := _shot_cover()
		world.call("set_camera", cs[0], cs[1], 38.0)
		last_shot = "cover"
		card.visible = true
		var tw := create_tween(); tw.tween_property(card, "modulate:a", 1.0, 0.35 / time_scale)
		if await _wait(T_FADE - T_COVER):
			var tw2 := create_tween(); tw2.tween_property(card, "modulate:a", 0.0, 0.4 / time_scale)
			await _wait(LENGTH_S - T_FADE)
	_finish(p, snap, cam, cam_xf, was_pinned, fov, room)

func _finish(p: CharacterBody3D, snap: Dictionary, cam: Camera3D, cam_xf: Transform3D, was_pinned: bool, fov: float, room: Node) -> void:
	# 4) back to the room camera, same spot, same pockets
	world.set("_cam_xf", cam_xf); world.set("_pinned", was_pinned)
	cam.global_transform = cam_xf; cam.fov = fov
	open_book.visible = true; closed_book.visible = false
	if p:
		p.global_position = snap.pos; p.velocity = Vector3.ZERO
		p.set_physics_process(true)
	if _layer: _layer.queue_free(); _layer = null
	set_flag(ID); set_flag(UNLOCK); set_flag(UNLOCK2)
	if room: room.set("_busy", false)
	playing = false
	last_shot = ""
	update_reading()

class_name GHLiefStand
extends Node3D
## CS.19 pages_liquid_lief_table (PUZZLES P2.77-P2.79, DIALOGUE_LORE 1.18). A reusable stand: Professor Pages (white lab
## coat, spectacles, a stack of loose papers) at his own folding table handing out free Liquid Lief sample jars "as a
## tonic for the fog", a crate stamped LIQUID LIEF, and a Hooded Echo supervising. No signs, no officials (Bernays).
## The misspelling is never explained. Placement comes from stand_slots.json (pier/day slots); slot 1 = Market deck.
## * Pages never faces the Echo and never turns his back on the crate (he turns toward the visitor within a clamp).
## * The Echo idles facing the crate; pocketing an extra jar makes him step closer ONCE, mutter "...Count." and stop.
## * Mutters: a separate, short coded-mutter block (not Pages' dialogue). Player idle near the stand + not provoked ->
##   1-2 fragments per visit, each sets its echo_frag_* flag (persists). REQ observe_pier_long_enough (any 2 frags) +
##   later_cave_or_selkie_context (P2.38 cave or F_SELKIE_KNOWN) -> UNLOCK hooded_echo_hideout_path.
## All placeholder geometry is native Godot primitives (no new GLB, so no Blender QA step applies).

const SLOTS := "res://game/pier_pages/stand_slots.json"
const FRAGS := "res://game/pier_pages/echo_fragments.json"
const CS := "CS.19"
const ID := "pages_liquid_lief_table"
const VISIT_IN_M := 8.0
const VISIT_OUT_M := 20.0
const MUTTER_IDLE_S := 6.0
const MUTTERS_PER_VISIT := 2
const PAGES_YAW_MIN := -60.0      # Pages turns toward you within [MIN, MAX] off the table front: the crate (front-left)
const PAGES_YAW_MAX := 15.0       # stays in front of him, the Echo (back-right) stays behind his shoulder
const MUTTER_SHOW_S := 4.0
## CEC 22 Oct canon: the FIRST sighting of Pages' table is through Vane's coin telescope ("pages_stand" view).
## Until telescope_saw_pages_stand the stand (Pages, table, crate, Echo) is not on the pier and CS.19 can't run.
const FLAG_SCOPE := "telescope_saw_pages_stand"
const RIG := "res://scenes/characters_rig_v1/pages_rig_v1.tscn"

const LOOK_PAGES := "A gentleman in a white laboratory coat and spectacles, a sheaf of loose papers under one arm, smiling at everyone as though they owed him a kindness."
const LOOK_TABLE := "A folding table with neat rows of little jars, each glowing a sickly green. No sign. No price. Just jars, and a smile."
const LOOK_CRATE := "A sea-damp crate, stencilled LIQUID LIEF. The Professor stands so it's never behind him."
const LOOK_ECHO := "A hooded figure, very still, face turned toward the crate. Not toward anyone. Toward the crate."
const PAGES_HELLO := [
	"Professor Pages: \"Oh, good morning! Do have one. A refreshing tonic for the fog. It's free, of course.\"",
	"Professor Pages: \"Calm, sir! Bottled calm. Brewed, steeped, approved, and very nearly patented. One sip and the fog feels like a blanket instead of a question.\"",
]
const PAGES_ROTATE := [
	["Professor Pages: \"Free? Goodness, it's simply a kindness. Everyone looks so tired lately. So many of us walk the piers alone.\"", "Professor Pages: \"The fishermen had theirs this morning. The Bureau takes theirs at lunch. One hates to be the only one without.\""],
	["Professor Pages: \"Who? Lovely fog today. Have you tried the tonic?\""],
	["Professor Pages: \"I am, I confess, an inveterate enthusiast of public composure. A calm harbour is a civil harbour, and a civil harbour, sir, is very nearly a contented one.\""],
]
const PAGES_GIVE := "Professor Pages: \"Splendid! One per customer. Do return the jar; we're terribly sentimental about jars.\""
const PAGES_GHOST := "Professor Pages: \"One per customer! Two per ghost, if ghosts drank.\" (He says it to the fog. He can't see me.)"
const PAGES_ALREADY := "Professor Pages: \"You have yours, I see. Capital. Do tell your neighbours; nobody likes to be the only one without.\""
const TAKE_FIRST := "I take a jar from the end of the row. Nobody stops me. Nobody seems to notice."
const TAKE_EXTRA := "I pocket another jar."
const ECHO_COUNT := "...Count."
const ECHO_TALK := "The hood doesn't turn. It's still facing the crate."
const CRATE_USE := "The lid is nailed down, and the hooded one shifts his weight. I leave it be."

static var _fallback := {}
static var store_override = null

var main: Node3D
var world: Node3D
var slot: Dictionary
var pages: Node3D
var echo: Node3D
var crate: Node3D
var table: Node3D
var jars: Array = []
var mutter_label: Label3D
var time_scale := 1.0
var echo_stepped := false
var visit := 0
var _in_visit := false
var _mutters_this_visit := 0
var _idle_t := 0.0
var _rot := 0
var _echo_home := Vector3.ZERO
var placed_pages: Dictionary = {}

# ------------------------------------------------------------ flags (Globals.watcher_flags, persisted)
static func _flags() -> Dictionary:
	if store_override is Dictionary: return store_override
	var ml := Engine.get_main_loop()
	var g: Node = ml.root.get_node_or_null("Globals") if ml is SceneTree else null
	return g.watcher_flags if g and g.get("watcher_flags") is Dictionary else _fallback
static func flag(f: String) -> bool: return bool(_flags().get(f, false))
static func set_flag(f: String, v = true) -> void: _flags()[f] = v
static func num(f: String) -> int: return int(_flags().get(f, 0))

static func slots() -> Array:
	return (JSON.parse_string(FileAccess.get_file_as_string(SLOTS)) as Dictionary).slots
static func fragments() -> Array:
	return (JSON.parse_string(FileAccess.get_file_as_string(FRAGS)) as Dictionary).fragments

## Which slot is live now (first match on day + period), or {}.
static func pick_slot(day := "any", period := "any") -> Dictionary:
	for s in slots():
		var dok: bool = "any" in s.days or day in s.days
		var pok: bool = "any" in s.periods or period in s.periods
		if dok and pok: return s
	return {}

static func attach(w: Node3D, slot_id := "") -> GHLiefStand:
	var m: Node3D = w.main
	if m.has_node("LiefStand"): return m.get_node("LiefStand")
	var s := {}
	for x in slots():
		if slot_id == "" or x.id == slot_id: s = x; break
	if s.is_empty(): return null
	var st := GHLiefStand.new(); st.name = "LiefStand"; st.main = m; st.world = w; st.slot = s
	m.add_child(st)
	st._build()
	return st

# ------------------------------------------------------------ build (placeholders, murky palette)
func _mat(c: Color, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9
	if emit > 0.0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = emit
	return m
func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, c: Color, nm := "", emit := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = _mat(c, emit); mi.position = pos
	if nm != "": mi.name = nm
	parent.add_child(mi); return mi
func _box(p: Node3D, size: Vector3, pos: Vector3, c: Color, nm := "") -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = size; return _mesh(p, b, pos, c, nm)
func _cyl(p: Node3D, r: float, h: float, pos: Vector3, c: Color, nm := "", emit := 0.0) -> MeshInstance3D:
	var cm := CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = h; return _mesh(p, cm, pos, c, nm, emit)
func _hot(n: String, kind: String, at: Vector3, size: Vector3, look: String, talk := false) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(n, Vector3.ZERO, size, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_layer = 1 << (int(world.get("HOTSPOT_LAYER")) - 1) if world.get("HOTSPOT_LAYER") != null else 2
	hs.collision_mask = 0; hs.monitoring = false
	add_child(hs); hs.global_position = at
	var front := global_transform.basis.z.normalized()
	hs.walk_to = global_position + front * 1.6
	hs.set_meta("npc_id", kind); hs.set_meta("npc_kind", kind); hs.set_meta("talkable", talk); hs.set_meta("handler", self)
	return hs

func _build() -> void:
	var p: Array = slot.pos
	global_position = Vector3(p[0], p[1], p[2])
	rotation_degrees.y = float(slot.yaw) + 180.0   # this node's +Z = the table front, toward visitors
	# folding table (Pages' own) + jars
	table = Node3D.new(); table.name = "Table"; add_child(table)
	_box(table, Vector3(1.4, 0.04, 0.7), Vector3(0, 0.74, 0), Color("#5b4a3a"), "Top")
	for sx in [-0.62, 0.62]:
		for sz in [-0.28, 0.28]: _box(table, Vector3(0.04, 0.72, 0.04), Vector3(sx, 0.36, sz), Color("#4a3c30"))
	for i in 6:
		var j := Node3D.new(); j.name = "Jar_%d" % i; table.add_child(j)
		j.position = Vector3(-0.5 + i * 0.2, 0.83, 0.12 if i % 2 == 0 else -0.06)
		_cyl(j, 0.045, 0.13, Vector3.ZERO, Color("#7fbf6a"), "Glass", 1.4)
		_cyl(j, 0.03, 0.03, Vector3(0, 0.08, 0), Color("#5b4636"), "Cork")
		jars.append(j)
	# Pages behind the table: arthur-rig pages_rig_v1 (CEC 2026-11-05 2:49 PM). Feet on real deck via GHNpcPlacement.
	# Echo / table / crate stay primitive until art pass. Telescope gate FLAG_SCOPE unchanged.
	pages = Node3D.new(); pages.name = "ProfessorPages"; add_child(pages)
	var ps: PackedScene = load(RIG)
	if ps == null:
		push_error("GHLiefStand: missing %s — falling back to empty Pages node" % RIG)
	else:
		var rig: Node3D = ps.instantiate()
		rig.name = "Pages"
		pages.add_child(rig)
	# Hint: behind table front (+Z here is visitor-facing; Pages stands at local -Z)
	var hint: Vector3 = global_position + global_transform.basis * Vector3(0.0, 0.0, -0.75)
	# Table is primitive (no collider); keep_out only soft — hint is 0.75 m behind centre so radius must be <0.75.
	placed_pages = GHNpcPlacement.place_on_ground(world, hint, {
		"radius": 0.45,
		"height": 1.75,
		"prefer_y_max": 2.5,
		"keep_out": [[global_position, 0.55]],
	})
	if placed_pages.is_empty():
		push_error("GHLiefStand: no clear deck near Pages hint %s" % hint)
		pages.global_position = hint
	else:
		pages.global_position = placed_pages.position
		print("[lief_stand] Pages at %s floor=%s nudged=%s (hint %s)" % [
			placed_pages.position, placed_pages.floor, placed_pages.nudged, hint])
	pages.rotation_degrees.y = 0.0  # face table front (+Z local); _turn_pages clamps yaw later
	_restore_pages_props()
	call_deferred("_pose_pages")
	# crate beside him, front-left of his body: always in front of his shoulders
	crate = Node3D.new(); crate.name = "LiefCrate"; add_child(crate)
	crate.position = Vector3(-1.05, 0, -0.35)
	_box(crate, Vector3(0.6, 0.45, 0.45), Vector3(0, 0.225, 0), Color("#5a4a3a"), "Box")
	var st := Label3D.new(); st.text = "LIQUID LIEF"; st.font_size = 64; st.pixel_size = 0.0022
	st.modulate = Color("#2b2723"); st.outline_size = 0; st.position = Vector3(0, 0.25, 0.228); st.name = "Stencil"
	crate.add_child(st)
	# the Hooded Echo: off Pages' back-right, never in his view, facing the crate
	echo = Node3D.new(); echo.name = "HoodedEcho"; add_child(echo)
	echo.position = Vector3(1.6, 0, -1.9)
	var robe := CylinderMesh.new(); robe.top_radius = 0.12; robe.bottom_radius = 0.34; robe.height = 1.55
	_mesh(echo, robe, Vector3(0, 0.78, 0), Color("#2f3238"), "Robe")
	var hood := SphereMesh.new(); hood.radius = 0.17; hood.height = 0.4
	_mesh(echo, hood, Vector3(0, 1.62, 0), Color("#24272c"), "Hood")
	_box(echo, Vector3(0.18, 0.16, 0.06), Vector3(0, 1.6, 0.13), Color("#0c0d10"), "HoodShadow")
	_echo_home = echo.position
	_face_crate()
	mutter_label = Label3D.new(); mutter_label.name = "Mutter"; mutter_label.font_size = 36; mutter_label.pixel_size = 0.004
	mutter_label.modulate = Color("#9aa4ad"); mutter_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mutter_label.position = Vector3(0, 2.05, 0); mutter_label.visible = false
	echo.add_child(mutter_label)
	# hotspots
	_hot("Professor Pages", "pages", pages.global_position + Vector3(0, 1.1, 0), Vector3(0.6, 1.8, 0.6), LOOK_PAGES, true)
	_hot("Jars of tonic", "lief_jar", table.global_position + Vector3(0, 0.85, 0), Vector3(1.4, 0.3, 0.7), LOOK_TABLE)
	_hot("Crate", "lief_crate", crate.global_position + Vector3(0, 0.25, 0), Vector3(0.7, 0.55, 0.55), LOOK_CRATE)
	_hot("Hooded figure", "echo", echo.global_position + Vector3(0, 0.9, 0), Vector3(0.7, 1.8, 0.7), LOOK_ECHO, true)
	_hooks = get_children().filter(func(c): return String(c.name).begins_with("Hook_"))
	_apply_gate()

var _hooks: Array = []

## The rig wears the coat. These nodes are the loose papers plus the coat hem and spectacles
## the stand test still addresses (ProfessorPages/LabCoat, LoosePapers, Spectacle).
func _restore_pages_props() -> void:
	var hem := _box(pages, Vector3(0.30, 0.05, 0.07), Vector3(0, 0.38, -0.14), Color("#d8d4cc"), "LabCoat")
	hem.rotation_degrees = Vector3(10, 0, 0)
	var papers := _box(pages, Vector3(0.18, 0.014, 0.24), Vector3(0.24, 1.02, 0.12), Color("#cfc6b4"), "LoosePapers")
	papers.rotation_degrees = Vector3(72, 16, 8)
	var spec := Node3D.new(); spec.name = "Spectacle"; pages.add_child(spec)
	spec.position = Vector3(0, 1.58, 0.1)
	for gx in [-0.045, 0.045]:
		var lens := _cyl(spec, 0.028, 0.006, Vector3(gx, 0, 0), Color("#1a1c20"))
		lens.rotation_degrees.x = 90
	_box(spec, Vector3(0.09, 0.008, 0.008), Vector3(0, 0.012, 0), Color("#1a1c20"), "Bridge")

func _pose_pages() -> void:
	if pages:
		GHRigRestPose.apply(pages)

var _open := false
var lens_reveal := false
static func revealed() -> bool: return flag(FLAG_SCOPE)

## Visible + live only once seen through the telescope (lens_reveal: shown, not live, during that view).
func _apply_gate() -> void:
	_open = revealed()
	visible = _open or lens_reveal
	for h in _hooks:
		if is_instance_valid(h): (h as CollisionObject3D).collision_layer = (1 << (int(world.get("HOTSPOT_LAYER")) - 1) if world.get("HOTSPOT_LAYER") != null else 2) if _open else 0
	if _open: set_flag("lief_table_seen")

func set_lens_reveal(on: bool) -> void:
	lens_reveal = on; _apply_gate()

func _face_crate() -> void:
	var t := crate.global_position; t.y = echo.global_position.y
	echo.look_at(t, Vector3.UP, true)   # model faces +Z

# ------------------------------------------------------------ facing rules
func _player() -> Node3D: return world.get("player")

func _process(dt: float) -> void:
	if not _open:
		if revealed(): _apply_gate()
		if not _open: return
	_face_crate()
	_turn_pages()
	_visits_and_mutters(dt)

## Pages turns toward the visitor, clamped to the table front, so the crate is never behind him and the
## Echo is never in front of him. GHNpcPlacement may stand him off the old (0, 0, -0.75) mark; the yaw is
## then slid onto the arc that still satisfies both rules.
func _turn_pages() -> void:
	var p := _player()
	var yaw := 0.0
	if p:
		var d := to_local(p.global_position) - pages.position
		if Vector2(d.x, d.z).length() < 12.0: yaw = clampf(rad_to_deg(atan2(d.x, d.z)), PAGES_YAW_MIN, PAGES_YAW_MAX)
	if not _yaw_rules(yaw):
		var best := yaw
		var best_d := 999.0
		for i in 180:
			var y := -180.0 + float(i) * 2.0
			if not _yaw_rules(y): continue
			var dd := absf(wrapf(y - yaw, -180.0, 180.0))
			if dd < best_d:
				best_d = dd
				best = y
		yaw = best
	pages.rotation_degrees.y = yaw

func _yaw_rules(yaw: float) -> bool:
	var fwd := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw)))
	var to_e := to_local(echo.global_position) - pages.position
	var to_c := to_local(crate.global_position) - pages.position
	to_e.y = 0.0
	to_c.y = 0.0
	if to_e.length() < 0.05 or to_c.length() < 0.05: return true
	return fwd.dot(to_e.normalized()) <= -0.04 and fwd.dot(to_c.normalized()) >= 0.04

## Unit facing of a figure in world space (+Z model front).
static func facing(n: Node3D) -> Vector3: return n.global_transform.basis.z.normalized()
func pages_faces_echo() -> bool:
	var to_e := (echo.global_position - pages.global_position); to_e.y = 0
	return facing(pages).dot(to_e.normalized()) > 0.0
func pages_back_to_crate() -> bool:
	var to_c := (crate.global_position - pages.global_position); to_c.y = 0
	return facing(pages).dot(to_c.normalized()) < 0.0
func echo_sees_crate() -> bool:
	var to_c := (crate.global_position - echo.global_position); to_c.y = 0
	return facing(echo).dot(to_c.normalized()) > 0.95

# ------------------------------------------------------------ verbs (GHNpcHooks generic handler)
func _act() -> int:
	if bool(world.get("act3")): return 3
	var g: Node = get_tree().root.get_node_or_null("Globals")
	return int(g.act) if g else (3 if bool(world.get("act3")) else 1)

func interact(kind: String, verb: String) -> Array:
	match kind:
		"pages":
			if verb == "look": return [LOOK_PAGES]
			if verb != "talk": return []
			if _act() < 3: return [PAGES_GHOST]
			if not flag("lief_taken"):
				var out: Array = PAGES_HELLO.duplicate(); out.append(PAGES_GIVE)
				_give_jar(); return out
			_rot = (_rot + 1) % PAGES_ROTATE.size()
			var r: Array = PAGES_ROTATE[_rot].duplicate(); r.append(PAGES_ALREADY); return r
		"lief_jar":
			if verb == "look": return [LOOK_TABLE]
			if verb in ["take", "use"]:
				if not flag("lief_taken"): _give_jar(); return [TAKE_FIRST]
				_give_jar(true)
				return [TAKE_EXTRA] + (["The hooded one takes a single step toward the crate. \"%s\"" % ECHO_COUNT] if echo_stepped and num("lief_extra") == 1 else [])
			return []
		"lief_crate":
			if verb == "look": return [LOOK_CRATE]
			if verb in ["use", "take"]:
				set_flag("echo_provoked"); return [CRATE_USE]
			return []
		"echo":
			if verb == "look": return [LOOK_ECHO]
			if verb == "talk": return [ECHO_TALK]
			return []
	return []

## One jar into the pockets (Popochiu I.LiquidLief when present). extra = a second / third pocketed jar.
func _give_jar(extra := false) -> void:
	set_flag("lief_taken"); set_flag("has_liquid_lief")
	set_flag("lief_jars_taken", num("lief_jars_taken") + 1)
	if extra:
		set_flag("lief_extra", num("lief_extra") + 1)
		if not echo_stepped: _echo_step()
	for j in jars:
		if (j as Node3D).visible: (j as Node3D).visible = false; break
	var tr := get_tree().root
	var c := tr.get_node_or_null("C"); var inv := tr.get_node_or_null("I")
	if inv and c and c.get("player") != null:
		var it = inv.get_item_instance("LiquidLief")
		if it: inv.add_item(it)

## Once: one step toward the crate, then stop and keep watching it. Supervising, not hostile.
func _echo_step() -> void:
	echo_stepped = true
	var to_c := crate.position - _echo_home; to_c.y = 0
	var dest := _echo_home + to_c.normalized() * 0.6
	if is_inside_tree(): create_tween().tween_property(echo, "position", dest, 0.8 / time_scale)
	else: echo.position = dest
	_say_mutter(ECHO_COUNT)

# ------------------------------------------------------------ the coded-mutter block (separate from Pages' talk)
func _catcher() -> Array:
	var who := ["any", "watcher" if _act() >= 3 else "revenant"]
	if flag("F_CORVUS_ALLY"): who.append("magdalene")
	return who

static func visit_ok(v, n: int) -> bool:
	var s := str(v)
	if s == "any": return true
	if s.ends_with("+"): return n >= int(float(s.trim_suffix("+")))
	return n >= int(float(s))

## Next fragment this visit can catch, or {}.
func next_fragment() -> Dictionary:
	var who := _catcher()
	for f in fragments():
		if flag(String(f.flag_id)): continue
		if not visit_ok(f.visit, visit): continue
		var ok := false
		for w in who:
			if String(f.caught_by).contains(w): ok = true
		if ok: return f
	return {}

func _player_idle() -> bool:
	var p: CharacterBody3D = world.get("player")
	if world.get("target") != Vector3.INF: return false
	return p == null or Vector2(p.velocity.x, p.velocity.z).length() < 0.15

func _visits_and_mutters(dt: float) -> void:
	var p := _player()
	if p == null: return
	var d := Vector2(p.global_position.x - global_position.x, p.global_position.z - global_position.z).length()
	if not _in_visit and d <= VISIT_IN_M:
		_in_visit = true; visit = num("lief_visits") + 1; set_flag("lief_visits", visit); _mutters_this_visit = 0; _idle_t = 0.0
	elif _in_visit and d >= VISIT_OUT_M:
		_in_visit = false
	if not _in_visit or d > VISIT_IN_M or flag("echo_provoked") or _mutters_this_visit >= MUTTERS_PER_VISIT: return
	_idle_t = _idle_t + minf(dt, 0.1) if _player_idle() else 0.0  # frame-time cap: a slow frame must not count as idling
	if _idle_t >= MUTTER_IDLE_S / time_scale:
		_idle_t = 0.0
		mutter()

## Mutter the next catchable fragment (sets its flag). Returns the fragment or {}.
func mutter() -> Dictionary:
	var f := next_fragment()
	if f.is_empty(): return {}
	_mutters_this_visit += 1
	set_flag(String(f.flag_id))
	_say_mutter(String(f.text))
	check_unlock()
	return f

func _say_mutter(t: String) -> void:
	mutter_label.text = "\"%s\"" % t; mutter_label.visible = true
	if is_inside_tree():
		get_tree().create_timer(MUTTER_SHOW_S / time_scale).timeout.connect(func(): if is_instance_valid(mutter_label): mutter_label.visible = false)

static func frags_caught() -> int:
	var n := 0
	for f in fragments(): if flag(String(f.flag_id)): n += 1
	return n

## REQ observe_pier_long_enough + later_cave_or_selkie_context -> UNLOCK hooded_echo_hideout_path (P2.79).
static func check_unlock() -> bool:
	if frags_caught() >= 2: set_flag("observe_pier_long_enough")
	if flag("P2.38") or flag("cave_found") or flag("F_SELKIE_KNOWN") or flag("telescope_saw_selkie_cave"): set_flag("later_cave_or_selkie_context")
	if flag("observe_pier_long_enough") and flag("later_cave_or_selkie_context"): set_flag("hooded_echo_hideout_path")
	return flag("hooded_echo_hideout_path")

# ------------------------------------------------------------ the jar (I.LiquidLief): drunk or kept, per jar
## Drink one pocketed jar: a minor restorative (calms one rattled NPC once / steadies the Revenant). Never required.
static func drink() -> String:
	if num("lief_jars_taken") - num("lief_jars_drunk") <= 0: return ""
	set_flag("lief_jars_drunk", num("lief_jars_drunk") + 1)
	set_flag("lief_drunk"); set_flag("lief_calm_ready")
	_sync_kept()
	return "A sip. Pennies and lime, and something underneath. The fog in my head lies down like a tired dog."
static func _sync_kept() -> void:
	set_flag("lief_jars_kept", maxi(0, num("lief_jars_taken") - num("lief_jars_drunk")))
	set_flag("lief_kept", num("lief_jars_kept") > 0)

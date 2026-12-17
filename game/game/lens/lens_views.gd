class_name GHLens
extends Node3D
## The Watcher's binoculars (PUZZLES P1.02 F_LENSES; CEC 17 Oct): he never hands them over, he raises them and the
## Revenant borrows the view. Left-click his binoculars (chest-height hotspot on the pier-end Watcher; his body below
## stays "talk") -> choose a view. Phone-light: one pinned telephoto camera or a painted 2D panel, plus a mask shader.
##  * "blimp" (P1.07): the PSY-CORP airship drifts across the far sky now and then (GHLens blimp, PERIOD/CROSS below).
##    While it passes, the view goes INSIDE the gondola window [CANON]: a gull scientist writes the code slowly.
##    Seeing all of it -> GHJournal.trigger("lens:blimp_window") -> crate_code.
##  * "lighthouse" (P2.10): after dark the lamp blinks the number in groups (4 blinks, pause, 3 blinks: 43). One full
##    count -> GHJournal.trigger("lens:lighthouse_night") -> lamp_number. By day: "It's sleeping."
## Both codes are read from journal_entries.json ("code" of crate_code / lamp_number): the one place to swap them.
## Signals for Cornelius: lens_raised(view_id), lens_lowered, blimp_digit(i, digit), lamp_blink(on).
## Vane's coin telescope (Cliff Lookout, P2.94; CEC 22 Oct) shares this node: view_telescope(id), TELESCOPE_VIEWS.
##  * "selkie_cave": looking down at the bush row under the cliff stairs, the cave mouth and its path just readable.
##    Seeing it: REQ telescope_saw_selkie_cave -> UNLOCK selkie_cave_path (GHCaveFoliage; the ground gap appears).
##  * "blimp": the same gondola window as the binoculars, zoomed from the telescope; ONLY while the airship is
##    actually crossing (blimp_passing()), otherwise the telescope just shows the empty sky.
## Alternates left alone on purpose: the EF2 Library-pilings path and STRUCTURE's "bushes around the lighthouse".

signal lens_raised(view_id: String)
signal lens_lowered
signal blimp_digit(i: int, digit: String)
signal lamp_blink(on: bool)

const VIEWS := ["blimp", "lighthouse", "lobster_ship", "sea_lab"]
const VIEW_NAMES := {"blimp": "The airship", "lighthouse": "The lighthouse", "bureau_lunch": "The Bureau lunch table",
	"lobster_ship": "The lobster ship", "sea_lab": "The Sea Lab"}
## P1.02 look-only. Foreshadowing: no flag, no Act 2 unlock.
const LOBSTER_LOOK := "A lobster ship on the grey water, pots stacked on the deck, riding the swell. It does not come in. I am only looking."
const SEALAB_LOOK := "The PSY-CORP Sea Lab, out where the water goes dark: glass, a crane, one lit window. Nothing here opens it."
## Vane's coin telescope (top of the cliff stairs, beside GHLookout.KEEPER_POS); eye just past the rail.
const TELESCOPE_EYE := Vector3(-9.0, 14.8, 48.2)   # coin telescope at the lookout rail, leaning out over the stairs
const TELESCOPE_VIEWS := ["selkie_cave", "pages_stand", "blimp", "moon", "lighthouse_details", "sealab_rig", "bureau_shells", "sirena_buoy", GHCoinTelescope.COVERED_WHEEL_ID]
const TELESCOPE_NAMES := {"selkie_cave": "Down, below the stairs", "pages_stand": "Out over the Market pier", "blimp": "The airship, close",
	"moon": "Up, at the moon", "lighthouse_details": "The lighthouse gallery", "sealab_rig": "Out to the PSY-CORP rig",
	"bureau_shells": "Down on the Bureau sands", "sirena_buoy": "The buoy off the Library pier",
	GHCoinTelescope.COVERED_WHEEL_ID: GHCoinTelescope.COVERED_WHEEL_NAME}
## Telescope-stairs pass (CEC canon 17 Oct, t153u/t154u): flavour views, each sets telescope_saw_<id> only (no gate
## depends on them yet). Availability: moon only after dark; lighthouse gallery + Sirena only by day (Sirena only
## while she is actually on the buoy); rig / Bureau sands only if their nodes exist.
const SCOPE_MOON := "The moon, close: a wrecked galleon keeled over in the grey dust. A peg-legged mariner hops away from it like a spooked dog. Beside the wreck, a telephone booth, its little light on."
const SCOPE_GALLERY := "The lighthouse by day: the gallery rail, the keeper's window, brass gears of the lamp standing still. Someone has chalked a 4 and a 3 on the lantern glass."
const SCOPE_RIG := "The PSY-CORP rig on the horizon: a crane arm, a row of lit portholes, and one small figure on the deck, looking straight back."
const SCOPE_SHELLS := "The Bureau's sands: pale shells scattered like dropped paperclips. One sits too neatly. A crab glances at it, then away, very casually."
const SCOPE_SIRENA := "The buoy off the Library pier: Sirena sits on the rim in the daylight, singing to the gulls. She stops, and waves at the telescope."
const SCOPE_EMPTY_BUOY := "Just the buoy, nodding in the swell. Gulls. No one."
const MOON_POS := Vector3(-60.0, 150.0, -400.0)     # where the scope points when there is no moon node
## Planned telescope views (TODO stubs, not offered yet): id -> note.
const TELESCOPE_TODO := {
	"warehouse_roof": "TODO: Warehouse No. 3 roof, the broken stairs (P2.90-P2.92).",
	"pier_watcher": "TODO: the Watcher at the pier end, telescope still turned toward the pier (P2.93).",
}
const SCOPE_PAGES := "Out on the Market pier: a gentleman in a white coat at a folding table, pressing little green jars into passing hands. A crate at his elbow. A hooded figure stands very still nearby."
const SCOPE_CAVE := "Down below the stairs, the bushes part: a trodden path to a low dark mouth in the rock. Crumbs. A blanket thread."
const SCOPE_SKY := "Just sky. Cloud, and more cloud. The airship isn't up."
const BLIMP_PERIOD := 240.0      # s per Day-cycle loop; it drifts across for BLIMP_CROSS of them
const BLIMP_CROSS := 120.0
const BLIMP_Y := 46.0
const BLIMP_Z := -230.0
const BLIMP_X := Vector2(-190.0, 190.0)
const LAMP_FALLBACK := Vector3(-150.0, 23.0, -170.0)
const BLINK_ON := 0.32
const BLINK_OFF := 0.32
const GROUP_GAP := 1.1
const CYCLE_GAP := 2.2
const NEAR_M := 4.5
const LOOK_BINOCULARS := "His binoculars: old brass, on a strap round his neck. He raises them for no one. Almost no one."
const NO_JOURNAL := "He keeps the binoculars to his eyes. Mine, the stance says. Maybe if I had something of his to trade looks for."
const TOO_FAR := "The Watcher's out at the end of the main pier. I'd have to stand beside him to borrow the view."
const RAISE := "The Watcher raises his binoculars and holds still, so I can look along them."
const BLIMP_GONE := "Gone. It'll drift back; everything here does."
const BLIMP_DONE := "He underlines it twice and lets the curtain fall. %s. People only write that slowly when it's a secret."
const LIGHT_DAY := "It's sleeping. Lighthouses are nocturnal."
const LIGHT_DONE := "Four, then three. Forty-three, over and over, like it's been counting a long time."

static var time_scale := 1.0     # tests / previews speed the views up
static var require_journal := true

var main: Node3D
var world: Node3D
var watcher: Node3D
var hook: GHHotspot
var blimp: Node3D
var blimp_phase := 30.0          # starts mid-pass so it's findable early
var lamp: MeshInstance3D
var lamp_light: OmniLight3D
var lamp_pos := LAMP_FALLBACK
var _lamp_t := 0.0
var viewing := ""
var overlay: CanvasLayer

static func attach(w: Node3D) -> GHLens:
	var m: Node3D = w.main
	if m.has_node("Lens"): return m.get_node("Lens")
	var l := GHLens.new(); l.name = "Lens"; l.main = m; l.world = w
	m.add_child(l)
	l._build()
	return l

static func code_of(entry: String) -> String:
	return String(GHJournal.def(entry).get("code", ""))

func _mat(c: Color, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.85
	if emit > 0.0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = emit
	return m

func _build() -> void:
	watcher = main.get_node_or_null("Watcher") as Node3D
	var lr := main.find_child("GH_LHLampRoom", true, false) as MeshInstance3D
	if lr: lamp_pos = (lr.global_transform * lr.get_aabb()).get_center()
	_build_lamp()
	_build_blimp()
	if watcher: _build_hook()

func _build_hook() -> void:
	hook = GHHotspot.new()
	hook.setup("Watcher's binoculars", Vector3.ZERO, Vector3(0.9, 0.7, 0.9), LOOK_BINOCULARS, "", false)
	hook.name = "Hook_Binoculars"
	hook.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hook.collision_mask = 0; hook.monitoring = false
	add_child(hook); hook.global_position = watcher.global_position + Vector3(0, 1.65, 0)
	hook.walk_to = watcher.global_position + Vector3(0, 0, 1.6)
	hook.set_meta("npc_id", "binoculars"); hook.set_meta("npc_kind", "binoculars"); hook.set_meta("talkable", false)
	hook.set_meta("lens", self)
	# the room's own "The Watcher" hotspot: keep it to his body below the binoculars, and make left-click talk
	# (it was look-only, so with the verb bar hidden left-click only walked to him)
	var wh := main.get_node_or_null("The_Watcher") as GHHotspot
	if wh:
		wh.set_meta("npc_id", "Watcher"); wh.set_meta("npc_kind", "watcher"); wh.set_meta("talkable", true)
		var cs := wh.get_child(0) as CollisionShape3D
		if cs and cs.shape is BoxShape3D:
			var bs := (cs.shape as BoxShape3D).duplicate() as BoxShape3D
			bs.size.y = 1.3; cs.shape = bs; cs.position.y = -0.35

func _build_lamp() -> void:
	lamp = MeshInstance3D.new(); lamp.name = "LensLamp"
	var sm := SphereMesh.new(); sm.radius = 1.5; sm.height = 3.0; lamp.mesh = sm
	var lm := _mat(Color("#ffd98a"), 0.0)
	# The lantern room is an opaque box, so the flash sits just proud of it on the harbour side, unfogged.
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.disable_fog = true
	lamp.material_override = lm; lamp.visible = false
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lamp)
	var toward := (_eye() - lamp_pos) * Vector3(1, 0, 1)
	lamp.global_position = lamp_pos + toward.normalized() * 2.4
	lamp_light = OmniLight3D.new(); lamp_light.light_color = Color("#ffd98a"); lamp_light.omni_range = 18.0
	lamp_light.light_energy = 0.0; lamp_light.shadow_enabled = false
	add_child(lamp_light); lamp_light.global_position = lamp_pos

func _build_blimp() -> void:
	blimp = Node3D.new(); blimp.name = "Blimp"; add_child(blimp)
	var env := SphereMesh.new(); env.radius = 1.0; env.height = 2.0; env.radial_segments = 20; env.rings = 10
	var e := MeshInstance3D.new(); e.mesh = env; e.scale = Vector3(11.0, 3.4, 3.4); e.material_override = _mat(Color("#8a8574"))
	blimp.add_child(e)
	for f in [-1.0, 1.0]:   # tail fins
		var fin := BoxMesh.new(); fin.size = Vector3(2.4, 2.6, 0.12)
		var fm := MeshInstance3D.new(); fm.mesh = fin; fm.position = Vector3(-10.0, 0, 0); fm.rotation_degrees.x = 90.0 * (f + 1.0) * 0.5
		fm.material_override = _mat(Color("#5f5a4c")); blimp.add_child(fm)
	var gb := BoxMesh.new(); gb.size = Vector3(5.0, 1.4, 1.6)
	var g := MeshInstance3D.new(); g.mesh = gb; g.position = Vector3(0, -4.2, 0); g.material_override = _mat(Color("#3b2f26"))
	blimp.add_child(g)
	var wb := BoxMesh.new(); wb.size = Vector3(1.0, 0.6, 1.7)
	var win := MeshInstance3D.new(); win.mesh = wb; win.position = Vector3(0.6, -4.15, 0); win.material_override = _mat(Color("#ffcf7a"), 1.6)
	blimp.add_child(win)
	var lb := Label3D.new(); lb.text = "PSY-CORP"; lb.font_size = 160; lb.pixel_size = 0.02; lb.modulate = Color("#e8dcc0")
	lb.outline_size = 0; lb.position = Vector3(0, 0, 3.45); blimp.add_child(lb)
	_place_blimp()

func blimp_passing() -> bool:
	return fmod(blimp_phase, BLIMP_PERIOD) < BLIMP_CROSS

func _place_blimp() -> void:
	var p := fmod(blimp_phase, BLIMP_PERIOD)
	blimp.visible = p < BLIMP_CROSS
	blimp.global_position = Vector3(lerpf(BLIMP_X.x, BLIMP_X.y, clampf(p / BLIMP_CROSS, 0.0, 1.0)), BLIMP_Y, BLIMP_Z)

func _period() -> String:
	var dn = main.get("day_night")
	return String(dn.get("period")) if dn and dn.get("period") != null else "twilight"

func is_night() -> bool: return _period() == "dark"

## Blink pattern for a number: per digit n blinks, GROUP_GAP between digits, CYCLE_GAP after. [on_s, off_s] list.
static func blink_steps(code: String) -> Array:
	var out := []
	var digits := code.replace("-", "")
	for i in digits.length():
		var n := int(digits[i])
		for k in n: out.append([BLINK_ON, BLINK_OFF + ((GROUP_GAP if i < digits.length() - 1 else CYCLE_GAP) if k == n - 1 else 0.0)])
	return out

static func cycle_s(code: String) -> float:
	var t := 0.0
	for s in blink_steps(code): t += s[0] + s[1]
	return t

func lamp_on_at(t: float) -> bool:
	var steps := blink_steps(code_of("lamp_number"))
	var c := fmod(t, cycle_s(code_of("lamp_number")))
	for s in steps:
		if c < s[0]: return true
		c -= s[0]
		if c < s[1]: return false
		c -= s[1]
	return false

var _was_on := false
func _process(dt: float) -> void:
	blimp_phase += dt
	_place_blimp()
	if is_night():
		_lamp_t += dt * (time_scale if viewing == "lighthouse" else 1.0)
		var on := lamp_on_at(_lamp_t)
		(lamp.material_override as StandardMaterial3D).emission_energy_multiplier = 6.0 if on else 0.15
		lamp.visible = on
		lamp_light.light_energy = 3.0 if on else 0.0
		if on != _was_on: _was_on = on; lamp_blink.emit(on)
	else:
		(lamp.material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
		lamp.visible = false
		lamp_light.light_energy = 0.0

# ------------------------------------------------------------ use
func _popochiu_player() -> Node:
	var c := get_tree().root.get_node_or_null("C")
	return c.get("player") if c else null

func has_journal() -> bool:
	if not require_journal: return true
	var inv := get_tree().root.get_node_or_null("I")
	if inv == null or _popochiu_player() == null: return true      # harness without Popochiu: no gate
	return inv.is_item_in_inventory("Journal")

func near() -> bool:
	var p: Node3D = world.get("player")
	if p == null or watcher == null: return true
	var d := p.global_position - watcher.global_position
	return Vector2(d.x, d.z).length() <= NEAR_M and absf(d.y) < 2.5

## Gate before raising the lenses: "" = fine, else the line to say.
func refuse() -> String:
	if not near(): return TOO_FAR
	if not has_journal(): return NO_JOURNAL
	return ""

func _wait(t: float) -> void:
	await get_tree().create_timer(maxf(t / time_scale, 0.01)).timeout

func _mask_layer() -> CanvasLayer:
	var cl := CanvasLayer.new(); cl.layer = 70; cl.name = "LensView"
	get_tree().root.add_child(cl)
	return cl

func _mask(cl: CanvasLayer) -> void:
	var cr := ColorRect.new(); cr.set_anchors_preset(Control.PRESET_FULL_RECT); cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new(); sm.shader = preload("res://game/lens/lens_mask.gdshader")
	var vs := get_viewport().get_visible_rect().size
	sm.set_shader_parameter("aspect", vs.x / maxf(vs.y, 1.0))
	sm.set_shader_parameter("radius", 0.42); sm.set_shader_parameter("sep", 0.29)
	sm.set_shader_parameter("ink", Color("#16120f"))
	cr.material = sm; cl.add_child(cr)

func _caption(cl: CanvasLayer, t: String) -> Label:
	var lb := Label.new(); lb.text = t
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.anchor_left = 0.1; lb.anchor_right = 0.9; lb.anchor_top = 0.86; lb.anchor_bottom = 0.98
	lb.add_theme_font_size_override("font_size", 24); lb.add_theme_color_override("font_color", Color("#e8dcc0"))
	lb.add_theme_color_override("font_outline_color", Color("#16120f")); lb.add_theme_constant_override("outline_size", 8)
	cl.add_child(lb)
	return lb

## Pick a view (2 buttons + Lower). Returns "" for none.
func choose() -> String:
	var cl := _mask_layer()
	var box := VBoxContainer.new(); box.set_anchors_preset(Control.PRESET_CENTER); box.add_theme_constant_override("separation", 12)
	var picked := [""]
	var done := [false]
	for id in offer_ids() + ["lower"]:
		var b := Button.new(); b.text = VIEW_NAMES.get(id, "Lower the binoculars"); b.custom_minimum_size = Vector2(320, 48)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(func(): picked[0] = "" if id == "lower" else id; done[0] = true)
		box.add_child(b)
	cl.add_child(box); box.position -= box.get_combined_minimum_size() * 0.5
	_caption(cl, RAISE)
	overlay = cl
	while not done[0] and is_instance_valid(cl): await get_tree().process_frame
	if is_instance_valid(cl): cl.queue_free()
	overlay = null
	return picked[0]

## Look through the lenses at one view. {inked: Array, line: String}.
func view(id: String) -> Dictionary:
	viewing = id
	lens_raised.emit(id)
	var r: Dictionary
	if id == "blimp": r = await _view_blimp()
	elif id == "selkie_cave": r = await _view_scope_cave()
	elif id == "pages_stand": r = await _view_scope_pages()
	elif id == "scope_blimp": r = await _view_scope_blimp()
	elif id == "moon": r = await _view_scope_moon()
	elif id == "lighthouse_details": r = await _scope_look(lamp_pos + Vector3(0, -1.0, 0), 14.0, SCOPE_GALLERY, id, 70.0, 0.05)
	elif id == "sealab_rig": r = await _scope_look(_rig_pos() + Vector3(0, 6.0, 0), 40.0, SCOPE_RIG, id, 60.0)
	elif id == "bureau_shells": r = await _scope_look(_node_pos("BureauBeach", Vector3.ZERO) + Vector3(0, 0.3, 0), 40.0, SCOPE_SHELLS, id, 2.2, 1.3)
	elif id == "sirena_buoy": r = await _view_scope_sirena()
	elif id == GHCoinTelescope.COVERED_WHEEL_ID: r = await _view_covered_wheel()
	elif id == "bureau_lunch": r = await _view_lunch()
	elif id == "lobster_ship": r = _view_lobster_ship()
	elif id == "sea_lab": r = _view_sea_lab()
	else: r = await _view_lighthouse()
	viewing = ""
	lens_lowered.emit()
	return r

## Ids offered in the binocular menu. bureau_lunch is the P1.04 self-advertisement (Arthur's plate comes later).
func offer_ids() -> Array:
	var ids: Array = []
	for id in VIEWS:
		ids.append(id)
	if GHAct1Chain.enabled():
		ids.append("bureau_lunch")
	return ids

func _view_lunch() -> Dictionary:
	GHAct1Chain.note_lunch_seen()
	return {"inked": [], "line": "The Bureau lunch table, from his lenses: clerks, a bare cloth, nobody talking. A sweet would open the hour."}

func _view_lobster_ship() -> Dictionary:
	return {"inked": [], "line": LOBSTER_LOOK}

func _view_sea_lab() -> Dictionary:
	return {"inked": [], "line": SEALAB_LOOK}

func _pin(pos: Vector3, at: Vector3, fov: float) -> Array:
	var cam: Camera3D = world.get("cam")
	var saved := [cam.global_transform, cam.fov, world.get("_pinned"), world.get("_cam_xf")]
	world.set_camera(pos, at, fov)
	return saved

func _unpin(saved: Array) -> void:
	var cam: Camera3D = world.get("cam")
	cam.fov = saved[1]; world.set("_cam_xf", saved[3]); world.set("_pinned", saved[2]); cam.global_transform = saved[0]

## Just in front of the Watcher's face, toward the target (from inside his head the camera sees his hat).
func _eye(target := LAMP_FALLBACK) -> Vector3:
	var base := (watcher.global_position if watcher else Vector3(-0.35, 0, -43.6)) + Vector3(0, 1.8, 0)
	var d := (target - base) * Vector3(1, 0, 1)
	return base + (d.normalized() * 0.9 if d.length() > 0.1 else Vector3.ZERO)

func story_act() -> int:
	if world != null and bool(world.get("act3")): return 3
	var g := get_tree().root.get_node_or_null("Globals") if is_inside_tree() else null
	return int(g.act) if g and g.get("act") != null else 1

## Telescope views on offer right now: the airship only while it is crossing.
## The covered wheel is an Act 2 tease only (coin telescope); it is not a ride.
func telescope_views() -> Array:
	var out := []
	for id in TELESCOPE_VIEWS:
		if id == "blimp" and not blimp_passing(): continue
		if id == "moon" and not is_night(): continue
		if id in ["lighthouse_details", "sirena_buoy"] and is_night(): continue
		if id == "sirena_buoy" and not _sirena_here(): continue
		if id == "sealab_rig" and main.find_child("PsyCorpRig", true, false) == null: continue
		if id == "bureau_shells" and main.find_child("BureauBeach", true, false) == null: continue
		if id == GHCoinTelescope.COVERED_WHEEL_ID and not GHCoinTelescope.offer_covered_wheel(story_act()): continue
		out.append(id)
	return out

## Look through Vane's coin telescope. {inked, line, flags}.
func view_telescope(id: String) -> Dictionary:
	return await view("scope_blimp" if id == "blimp" else id)

func _view_scope_cave() -> Dictionary:
	var fol := GHCaveFoliage.attach(world)
	fol.set_lens_reveal(true)
	var saved := _pin(TELESCOPE_EYE, GHCaveFoliage.CAVE_POS + Vector3(0, 0.3, -1.25), 24.0)
	var cl := _mask_layer(); overlay = cl
	_mask(cl)
	_caption(cl, SCOPE_CAVE)
	await _wait(2.6)
	GHCaveFoliage.telescope_saw()
	cl.queue_free(); overlay = null
	_unpin(saved)
	fol.set_lens_reveal(false)
	return {"inked": [], "line": SCOPE_CAVE, "flags": [GHCaveFoliage.FLAG_SAW, GHCaveFoliage.FLAG_PATH]}

## CEC 22 Oct: first sighting of Pages' Liquid Lief table (CS.19 stand) is through the telescope. Sets
## telescope_saw_pages_stand, which puts the stand on the pier (GHLiefStand gate).
func _view_scope_pages() -> Dictionary:
	var st = main.get_node_or_null("LiefStand")
	if st == null: return {"inked": [], "line": SCOPE_SKY}
	st.set_lens_reveal(true)
	var pg: Node3D = st.get("pages")
	var jar := MeshInstance3D.new(); jar.name = "ScopeSampleJar"
	var jm := CylinderMesh.new(); jm.top_radius = 0.05; jm.bottom_radius = 0.05; jm.height = 0.12; jar.mesh = jm
	jar.material_override = _mat(Color("#7f9a52"), 1.2)
	if pg: pg.add_child(jar); jar.position = Vector3(0.28, 1.05, 0.38)   # held out: handing out a sample
	var at: Vector3 = (st as Node3D).global_position + Vector3(0, 0.9, 0)
	var saved := _pin(TELESCOPE_EYE, at, 9.0)
	var cl := _mask_layer(); overlay = cl
	_mask(cl)
	_caption(cl, SCOPE_PAGES)
	await _wait(2.6)
	GHLiefStand.set_flag(GHLiefStand.FLAG_SCOPE)
	cl.queue_free(); overlay = null
	_unpin(saved)
	jar.queue_free()
	st.set_lens_reveal(false)
	return {"inked": [], "line": SCOPE_PAGES, "flags": [GHLiefStand.FLAG_SCOPE]}

static func saw_flag(id: String) -> String: return "telescope_saw_" + id

func _set_saw(id: String) -> void:
	GHLiefStand.set_flag(saw_flag(id))

func _node_pos(nm: String, fallback: Vector3) -> Vector3:
	var n := main.find_child(nm, true, false) as Node3D
	return n.global_position if n else fallback

func _rig_pos() -> Vector3:
	var p = main.find_child("PsyCorpRig", true, false)
	var r = p.get("_rig") if p else null
	return (r as Node3D).global_position if r is Node3D else Vector3(-10.0, -1.85, -470.0)

func _sirena_here() -> bool:
	var b = main.find_child("SirenaBuoy", true, false)
	return b != null and b.has_method("is_present") and bool(b.is_present())

## One pinned telephoto look from the coin telescope with a caption. Sets telescope_saw_<id>.
## Nearby poles, roofs and rocks block the long sightline, so the camera sits `near` m from the target on the
## telescope's side, raised so it looks down a little the way the cliff-top scope does (nothing in front of it).
func _scope_look(at: Vector3, fov: float, line: String, id: String, near := 22.0, rise := 0.45) -> Dictionary:
	var eye := TELESCOPE_EYE
	var flat := (TELESCOPE_EYE - at) * Vector3(1, 0, 1)
	if TELESCOPE_EYE.distance_to(at) > near and flat.length() > 0.1:
		eye = at + flat.normalized() * near + Vector3(0, near * rise, 0)
	var saved := _pin(eye, at, fov)
	var cl := _mask_layer(); overlay = cl
	_mask(cl); _caption(cl, line)
	await _wait(2.6)
	_set_saw(id)
	cl.queue_free(); overlay = null
	_unpin(saved)
	return {"inked": [], "line": line, "flags": [saw_flag(id)]}

## PROPOSED Act 2. Canvas over the Pier 4 hub for this look only, then the live wheel is restored.
func _view_covered_wheel() -> Dictionary:
	var at := GHCoinTelescope.covered_wheel_at()
	var ferris := main.find_child("Pier4Ferris", true, false) as Node3D
	var was_visible := true
	if ferris:
		was_visible = ferris.visible
		ferris.visible = false
	var canvas := MeshInstance3D.new(); canvas.name = "CoveredWheelCanvas"
	var box := BoxMesh.new(); box.size = Vector3(4.0, 10.0, 1.6); canvas.mesh = box
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#8a8272"); mat.roughness = 0.95
	canvas.material_override = mat
	canvas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.add_child(canvas)
	canvas.global_position = at
	var r := await _scope_look(at, 22.0, GHCoinTelescope.COVERED_WHEEL_LINE, GHCoinTelescope.COVERED_WHEEL_ID, 16.0, 0.15)
	if is_instance_valid(canvas): canvas.free()
	if ferris: ferris.visible = was_visible
	return r

func _view_scope_sirena() -> Dictionary:
	var at := _node_pos("SirenaBuoy", Vector3.ZERO) + Vector3(0, 2.2, 0)
	if not _sirena_here(): return await _scope_look(at, 30.0, SCOPE_EMPTY_BUOY, "buoy_empty", 10.0)
	return await _scope_look(at, 30.0, SCOPE_SIRENA, "sirena_buoy", 10.0)

## The moon is painted (phone-light 2D panel inside the lens mask): wreck, peg-leg mariner, lit booth.
func _view_scope_moon() -> Dictionary:
	var saved := _pin(TELESCOPE_EYE, MOON_POS, 4.0)
	var cl := _mask_layer(); overlay = cl
	var panel := Control.new(); panel.set_anchors_preset(Control.PRESET_FULL_RECT); panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.name = "MoonPanel"; panel.draw.connect(func(): _paint_moon(panel))
	cl.add_child(panel)
	_mask(cl); _caption(cl, SCOPE_MOON)
	await _wait(3.0)
	_set_saw("moon")
	cl.queue_free(); overlay = null
	_unpin(saved)
	return {"inked": [], "line": SCOPE_MOON, "flags": [saw_flag("moon")]}

func _paint_moon(c: Control) -> void:
	var s := c.size; var u := s.y / 720.0; var m := s * 0.5
	c.draw_rect(Rect2(Vector2.ZERO, s), Color("#141a22"))
	c.draw_circle(m, 330 * u, Color("#8d8a80"))                       # moon face, murky bone-grey
	for cr in [[-140, -120, 46], [120, -60, 30], [40, 150, 58], [-200, 90, 24], [190, 140, 20]]:
		c.draw_circle(m + Vector2(cr[0], cr[1]) * u, cr[2] * u, Color("#6f6c64"))
	var g := m + Vector2(-60, 60) * u                                  # the galleon, keeled over
	c.draw_colored_polygon(PackedVector2Array([g + Vector2(-150, 0) * u, g + Vector2(130, -40) * u, g + Vector2(110, 30) * u, g + Vector2(-120, 50) * u]), Color("#3b2c22"))
	c.draw_line(g + Vector2(-20, 10) * u, g + Vector2(-90, -170) * u, Color("#2a201a"), 9 * u)
	c.draw_line(g + Vector2(60, -10) * u, g + Vector2(30, -150) * u, Color("#2a201a"), 7 * u)
	c.draw_colored_polygon(PackedVector2Array([g + Vector2(-86, -160) * u, g + Vector2(-20, -120) * u, g + Vector2(-70, -80) * u]), Color("#a79c86"))
	var p := m + Vector2(150, 40) * u                                  # peg-leg mariner, mid-hop
	c.draw_rect(Rect2(p + Vector2(-14, -60) * u, Vector2(28, 50) * u), Color("#4a3a2c"))
	c.draw_circle(p + Vector2(0, -74) * u, 14 * u, Color("#b49a7c"))
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-22, -84) * u, p + Vector2(22, -84) * u, p + Vector2(0, -100) * u]), Color("#1d1814"))
	c.draw_line(p + Vector2(-6, -10) * u, p + Vector2(-16, 26) * u, Color("#4a3a2c"), 9 * u)
	c.draw_line(p + Vector2(8, -10) * u, p + Vector2(26, 22) * u, Color("#7a6a52"), 5 * u)
	var b := m + Vector2(-230, -10) * u                                # telephone booth, its lamp lit
	c.draw_rect(Rect2(b + Vector2(-22, -90) * u, Vector2(44, 90) * u), Color("#3e4a52"))
	c.draw_rect(Rect2(b + Vector2(-14, -78) * u, Vector2(28, 50) * u), Color("#5f6f74"))
	c.draw_circle(b + Vector2(0, -98) * u, 7 * u, Color("#e0c078"))

## Telescope on the airship: same gondola interior as the binoculars (gull scientist at the slate).
## TODO(crew): more airship crew in the painted cabin (pilot gull at the wheel, a second figure by the hatch);
## TODO(clues): clue spots in the cabin (manifest on the wall, a Sea Lab rig chart, the crate stencil).
func _view_scope_blimp() -> Dictionary:
	if not blimp_passing():
		var saved := _pin(TELESCOPE_EYE, Vector3(TELESCOPE_EYE.x, BLIMP_Y, BLIMP_Z), 9.0)
		var cl0 := _mask_layer(); overlay = cl0; _mask(cl0); _caption(cl0, SCOPE_SKY)
		await _wait(2.2)
		cl0.queue_free(); overlay = null; _unpin(saved)
		return {"inked": [], "line": SCOPE_SKY}
	var gon := blimp.global_position + Vector3(0.6, -4.15, 0)
	var saved2 := _pin(TELESCOPE_EYE, gon, 2.0)
	await _wait(0.8)
	var r := await _view_blimp()
	_unpin(saved2)
	return r

func _view_lighthouse() -> Dictionary:
	var saved := _pin(_eye(lamp_pos), lamp_pos + Vector3(0, -9.0, 0), 13.0)
	var cl := _mask_layer(); overlay = cl
	_mask(cl)
	var cap := _caption(cl, "")
	var out := {"inked": [], "line": LIGHT_DAY}
	if not is_night():
		cap.text = LIGHT_DAY
		await _wait(2.5)
	else:
		_lamp_t = cycle_s(code_of("lamp_number")) - 0.6   # start just before a count begins
		cap.text = "..."
		await _wait(cycle_s(code_of("lamp_number")) + 0.8)
		out.inked = GHJournal.trigger("lens:lighthouse_night")
		out.line = LIGHT_DONE
		cap.text = LIGHT_DONE
		await _wait(2.0)
	cl.queue_free(); overlay = null
	_unpin(saved)
	return out

## The gondola window, painted: dark cabin, a lamp, a gull scientist in a white coat at a slate, the digits appearing.
func _view_blimp() -> Dictionary:
	var out := {"inked": [], "line": BLIMP_GONE}
	if not blimp_passing():
		var saved := _pin(_eye(Vector3(0, BLIMP_Y, BLIMP_Z)), Vector3(0, BLIMP_Y - 6.0, BLIMP_Z), 9.0)
		var cl0 := _mask_layer(); _mask(cl0); _caption(cl0, BLIMP_GONE)
		await _wait(2.2)
		cl0.queue_free(); _unpin(saved)
		return out
	var cl := _mask_layer(); overlay = cl
	var panel := Control.new(); panel.set_anchors_preset(Control.PRESET_FULL_RECT); cl.add_child(panel)
	var code := code_of("crate_code")
	var digits := code.replace("-", "")
	var shown := [""]
	panel.draw.connect(func(): _paint_cabin(panel, String(shown[0])))
	_mask(cl)
	var cap := _caption(cl, "Inside the gondola window: a gull in a white coat, chalk in one wing, writing very slowly.")
	panel.queue_redraw()
	await _wait(1.6)
	for i in digits.length():
		shown[0] = (shown[0] + "-" if i > 0 else "") + digits[i]
		blimp_digit.emit(i, digits[i])
		panel.queue_redraw()
		await _wait(1.1)
	out.inked = GHJournal.trigger("lens:blimp_window")
	out.line = BLIMP_DONE % code
	cap.text = out.line
	await _wait(2.4)
	cl.queue_free(); overlay = null
	return out

func _paint_cabin(c: Control, written: String) -> void:
	var s := c.size
	var u := s.y / 720.0
	c.draw_rect(Rect2(Vector2.ZERO, s), Color("#2a211b"))
	# window frame (bone) over the cabin, warm lamp glow
	var win := Rect2(s.x * 0.5 - 430 * u, s.y * 0.5 - 250 * u, 860 * u, 470 * u)
	c.draw_rect(win, Color("#4a3a2c"))
	c.draw_circle(Vector2(win.position.x + 120 * u, win.position.y + 90 * u), 140 * u, Color(1.0, 0.81, 0.48, 0.18))
	c.draw_circle(Vector2(win.position.x + 120 * u, win.position.y + 90 * u), 26 * u, Color("#ffcf7a"))
	# slate on the far wall
	var slate := Rect2(win.position.x + 330 * u, win.position.y + 70 * u, 420 * u, 230 * u)
	c.draw_rect(slate.grow(10 * u), Color("#6b4e33"))
	c.draw_rect(slate, Color("#1f2522"))
	if written != "":
		var f := ThemeDB.fallback_font
		c.draw_string(f, slate.position + Vector2(30 * u, 160 * u), written, HORIZONTAL_ALIGNMENT_LEFT, -1, int(110 * u), Color("#e8dcc0"))
	# the gull scientist: white coat, grey head, yellow beak, one wing raised to the slate
	var gx := win.position.x + 230 * u; var gy := win.position.y + 300 * u
	c.draw_rect(Rect2(gx - 60 * u, gy - 40 * u, 120 * u, 200 * u), Color("#e8e4d8"))
	c.draw_circle(Vector2(gx, gy - 80 * u), 52 * u, Color("#d9d8d2"))
	c.draw_circle(Vector2(gx + 18 * u, gy - 92 * u), 7 * u, Color("#16120f"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(gx + 44 * u, gy - 86 * u), Vector2(gx + 100 * u, gy - 74 * u), Vector2(gx + 44 * u, gy - 66 * u)]), Color("#e0a93a"))
	c.draw_line(Vector2(gx + 50 * u, gy - 10 * u), Vector2(win.position.x + 330 * u, win.position.y + 200 * u), Color("#e8e4d8"), 22 * u)
	# crew (CEC 17 Oct): pilot gull at the wheel, a hooded figure by the hatch; clue spots on the wall
	var px := win.end.x - 90 * u; var py := win.end.y - 120 * u
	c.draw_arc(Vector2(px - 70 * u, py + 10 * u), 46 * u, 0.0, TAU, 16, Color("#6b4e33"), 8 * u)
	c.draw_rect(Rect2(px - 40 * u, py - 30 * u, 80 * u, 140 * u), Color("#3e4a52"))
	c.draw_circle(Vector2(px, py - 60 * u), 36 * u, Color("#d9d8d2"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(px - 30 * u, py - 64 * u), Vector2(px - 72 * u, py - 56 * u), Vector2(px - 30 * u, py - 48 * u)]), Color("#e0a93a"))
	var hx := win.position.x + 70 * u
	c.draw_colored_polygon(PackedVector2Array([Vector2(hx, win.end.y - 20 * u), Vector2(hx + 70 * u, win.end.y - 20 * u), Vector2(hx + 35 * u, win.end.y - 230 * u)]), Color("#1d1814"))
	c.draw_rect(Rect2(slate.position.x, slate.end.y + 30 * u, 120 * u, 80 * u), Color("#c9b98f"))   # manifest
	c.draw_rect(Rect2(slate.position.x + 150 * u, slate.end.y + 30 * u, 150 * u, 80 * u), Color("#7f8f94"))   # rig chart
	# window frame + PSY-CORP stencil on the sill
	c.draw_rect(win, Color("#e8dcc0"), false, 14 * u)
	c.draw_string(ThemeDB.fallback_font, Vector2(win.position.x + 20 * u, win.end.y + 50 * u), "PSY-CORP  AIRSHIP  No. 2", HORIZONTAL_ALIGNMENT_LEFT, -1, int(30 * u), Color("#c9b98f"))

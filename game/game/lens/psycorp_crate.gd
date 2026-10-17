class_name GHCrate
extends Node3D
## P2.16 PSY-CORP Pharmaceuticals crate (CEC 17 Oct): washed up on the beach (R1.01) from the first Day of Act 2
## [CANON timing; force_present for previews/tests]. A four-dial combination lock, GHCrateLock: the Revenant dials the
## journal's crate_code (the airship window, GHLens) -> the lid swings up, three neon jars (I.neon_jar x3).
## Left-click = Use (open), right-click = Look. Persists via dialogue flag psycorp_crate_open.
## Signals for Cornelius: dials_turned(ok: bool), lid_opened.

signal dials_turned(ok: bool)
signal lid_opened

const SPOT := Vector2(34.0, 34.6)          # beach sand, a few metres down from the Bureau of Sand
const NEAR_M := 3.0
const LOOK_CLOSED := "A PSY-CORP Pharmaceuticals crate, washed up and barnacled already. A four-dial combination lock, very new."
const LOOK_OPEN := "Open. Wet straw, and the faint green glow of what's left in it."
const TOO_FAR := "The crate's down on the sand. I'd have to go to it."
const DIALING := "I turn the dials to the number from the journal: %s."
const JARS := "I take all three. Carefully. I'm dead, not reckless."
static var force_present := false

var main: Node3D
var world: Node3D
var lock := GHCrateLock.new()
var lid: Node3D
var jars: Node3D
var hook: GHHotspot

static func present() -> bool:
	if force_present: return true
	var g := (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Globals")
	return g != null and int(g.get("act")) >= 2

static func attach(w: Node3D) -> GHCrate:
	var m: Node3D = w.main
	if m.has_node("PsyCorpCrate"): return m.get_node("PsyCorpCrate")
	if not present(): return null
	var c := GHCrate.new(); c.name = "PsyCorpCrate"; c.main = m; c.world = w
	m.add_child(c)
	c._build()
	return c

func _mat(col: Color, emit := 0.0) -> StandardMaterial3D:
	var mm := StandardMaterial3D.new(); mm.albedo_color = col; mm.roughness = 0.9
	if emit > 0.0: mm.emission_enabled = true; mm.emission = col; mm.emission_energy_multiplier = emit
	return mm

func _box(parent: Node3D, size: Vector3, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm
	mi.material_override = _mat(col); mi.position = pos; parent.add_child(mi)
	return mi

func _ground(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 20, z), Vector3(x, -10, z))
	var h: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(q)
	return float(h.position.y) if h.has("position") else 0.0

func _build() -> void:
	global_position = Vector3(SPOT.x, _ground(SPOT.x, SPOT.y) - 0.05, SPOT.y)
	rotation_degrees = Vector3(0, -24, 4)    # beached at a slant
	var wood := Color("#6b5236"); var dark := Color("#3b2c1e")
	_box(self, Vector3(0.95, 0.5, 0.62), Vector3(0, 0.25, 0), wood)
	for x in [-0.42, 0.42]: _box(self, Vector3(0.08, 0.52, 0.64), Vector3(x, 0.26, 0), dark)
	for f in [-1.0, 1.0]:
		var l := Label3D.new(); l.text = "PSY-CORP\nPHARMACEUTICALS"; l.font_size = 26; l.pixel_size = 0.0035
		l.modulate = Color("#e8dcc0"); l.outline_size = 0
		l.position = Vector3(0, 0.27, f * 0.315); l.rotation_degrees.y = 0.0 if f > 0 else 180.0
		add_child(l)
	_box(self, Vector3(0.14, 0.12, 0.05), Vector3(0, 0.36, 0.335), Color("#b08a4a")).name = "Lock"
	for i in 4: _box(self, Vector3(0.022, 0.04, 0.02), Vector3(-0.045 + i * 0.03, 0.36, 0.365), Color("#16120f"))
	jars = Node3D.new(); jars.name = "Jars"; add_child(jars); jars.visible = false
	for i in 3:
		var cm := CylinderMesh.new(); cm.top_radius = 0.07; cm.bottom_radius = 0.07; cm.height = 0.22
		var j := MeshInstance3D.new(); j.mesh = cm; j.material_override = _mat(Color("#7dff5a"), 3.0)
		j.position = Vector3(-0.22 + i * 0.22, 0.5, 0); jars.add_child(j)
	var glow := OmniLight3D.new(); glow.light_color = Color("#7dff5a"); glow.light_energy = 1.2; glow.omni_range = 2.2
	glow.position = Vector3(0, 0.75, 0); jars.add_child(glow)
	lid = Node3D.new(); lid.name = "LidHinge"; lid.position = Vector3(0, 0.5, -0.31); add_child(lid)
	_box(lid, Vector3(0.97, 0.06, 0.64), Vector3(0, 0.03, 0.31), wood)
	var col := StaticBody3D.new(); var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(0.95, 0.55, 0.62)
	cs.shape = sh; col.add_child(cs); col.position = Vector3(0, 0.27, 0); add_child(col)
	hook = GHHotspot.new()
	hook.setup("PSY-CORP crate", Vector3.ZERO, Vector3(1.1, 0.8, 0.8), LOOK_CLOSED, "", false)
	hook.name = "Hook_PsyCorpCrate"
	hook.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hook.collision_mask = 0; hook.monitoring = false
	add_child(hook); hook.position = Vector3(0, 0.4, 0)
	hook.walk_to = global_position + Vector3(0, 0, 1.0)
	hook.set_meta("npc_id", "psycorp_crate"); hook.set_meta("npc_kind", "psycorp_crate"); hook.set_meta("talkable", false)
	hook.set_meta("crate", self)
	if _flag("psycorp_crate_open"): _show_open(true)

func _runner() -> Node: return main.get("dialogue") if "dialogue" in main else null
func _flag(f: String) -> bool:
	var r := _runner()
	return r != null and r.get("flags") is Dictionary and r.flags.has(f)

func look_line() -> String: return LOOK_OPEN if lock.opened else LOOK_CLOSED

func near() -> bool:
	var p: Node3D = world.get("player")
	if p == null: return true
	var d := p.global_position - global_position
	return Vector2(d.x, d.z).length() <= NEAR_M and absf(d.y) < 2.0

func _show_open(instant := false) -> void:
	lock.opened = true
	jars.visible = true
	hook.look_text = LOOK_OPEN
	if instant or not is_inside_tree(): lid.rotation_degrees.x = -105.0
	else: create_tween().tween_property(lid, "rotation_degrees:x", -105.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Use: dial the journal code (or fail without it). Lines to say.
func use() -> Array:
	if lock.opened: return [lock.try_code("").line]
	if not near(): return [TOO_FAR]
	var has := GHJournal.has_entry(GHCrateLock.ENTRY)
	var code := String(GHJournal.def(GHCrateLock.ENTRY).code) if has else ""
	var r: Dictionary = lock.try_code(code)
	dials_turned.emit(bool(r.ok))
	if not r.ok: return [r.line]
	_show_open()
	lid_opened.emit()
	var rn := _runner()
	if rn and rn.has_method("set_flag"): rn.set_flag("psycorp_crate_open")
	_give_jars(r.get("gives", []).size())
	return [DIALING % code, r.line, JARS]

func _give_jars(n: int) -> void:
	var rn := _runner()
	if rn and rn.has_method("set_flag"): rn.set_flag("has_neon_jars")
	var tr := get_tree().root
	var c := tr.get_node_or_null("C"); var inv := tr.get_node_or_null("I")
	if inv and c and c.get("player") != null:
		var it = inv.get_item_instance("NeonJar")
		if it: inv.add_item(it, n)

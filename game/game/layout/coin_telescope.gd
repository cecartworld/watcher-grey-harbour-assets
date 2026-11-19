class_name GHCoinTelescope
extends Node3D
## CEC 22 Oct: Vane's coin telescope on the lookout rail (new nodes only, no colliders but its hotspot).
## Live only once the lookout is reachable (GHLookout.unlocked() or gate_open). Each look costs 1 Groten
## (LibraryState); the FIRST look is free, so the Selkie-cave view can never be soft-locked behind money.
## At 0 Groten: a polite refusal, nothing else happens. Brass plate: "Property of The Bureau of Sand".
const LS := preload("res://game/library/library_state.gd")
const POS := Vector3(-9.0, 0.0, 48.75)   # y found by ray at build (lookout floor at the rail)
const COST := 1
const FLAG_FREE_USED := "coin_scope_first_look_used"
const PLATE_TEXT := "Property of The Bureau of Sand"
const LOOK := "A brass coin telescope bolted to the rail, aimed down past the stairs. A stamped plate on the barrel."
const FREE_LINE := "The slot is jammed open. The first look is on the house, it seems."
const PAID_LINE := "I drop a Groten in the slot. Clunk. The shutter opens."
const REFUSE_LINE := "The slot will not take a promise. One Groten, kindly, and the Bureau of Sand will lend you its eye. Come back when your pockets have opinions."
const CLOSED_LINE := "The telescope is up on the lookout, and the lookout is chained shut."
const NOTHING_LINE := "Nothing out there worth a Groten just now."
## PROPOSED Act 2 tease (CEC 19 Nov). Canvas on the Pier 4 hub. No ride.
const COVERED_WHEEL_ID := "covered_wheel"
const COVERED_WHEEL_NAME := "Out to Pier 4"
const COVERED_WHEEL_LINE := "Carpenters on Pier 4, and a wheel under canvas. It does not turn. There is no ticket, and no seat."
static func covered_wheel_at() -> Vector3:
	return GHPier4Ferris.HUB
static func offer_covered_wheel(act: int) -> bool:
	return act == 2

var main: Node3D
var world: Node3D
var hotspot: GHHotspot
var plate: Label3D
var _layer := 0

static func attach(w: Node3D) -> GHCoinTelescope:
	var m: Node3D = w.main
	if m.has_node("CoinTelescope"): return m.get_node("CoinTelescope")
	var t := GHCoinTelescope.new(); t.name = "CoinTelescope"; t.main = m; t.world = w
	m.add_child(t)
	t._build()
	return t

## The first look at each story view (Selkie cave, Pages' stand) is free, so neither can be soft-locked by money.
const FREE_VIEWS := ["selkie_cave", "pages_stand"]
static func first_used(id := "selkie_cave") -> bool: return bool(LS.flags().get(FLAG_FREE_USED if id == "selkie_cave" else FLAG_FREE_USED + "_" + id, false))

func lookout() -> Node: return main.get_node_or_null("Lookout")
func lens() -> Node: return main.get_node_or_null("Lens")

func reachable() -> bool:
	var lk = lookout()
	return lk != null and (bool(lk.get("gate_open")) or lk.unlocked())

## {ok: bool, free: bool, line: String}; charges nothing unless ok.
func pay(id := "selkie_cave") -> Dictionary:
	if not reachable(): return {"ok": false, "free": false, "line": CLOSED_LINE}
	if id in FREE_VIEWS and not first_used(id):
		LS.flags()[FLAG_FREE_USED if id == "selkie_cave" else FLAG_FREE_USED + "_" + id] = true
		return {"ok": true, "free": true, "line": FREE_LINE}
	if LS.groten() < COST: return {"ok": false, "free": false, "line": REFUSE_LINE}
	LS.add_groten(-COST)
	return {"ok": true, "free": false, "line": PAID_LINE}

## Pay, then look. Returns {lines: Array, view: Dictionary}.
func use(id := "") -> Dictionary:
	var l = lens()
	var views: Array = l.telescope_views() if l else []
	if views.is_empty(): return {"lines": [NOTHING_LINE], "view": {}}
	if id == "": id = String(views[0]) if views.size() == 1 else await choose(views)
	if id == "": return {"lines": [], "view": {}}   # stepped back: nothing charged
	if not id in views: return {"lines": [NOTHING_LINE], "view": {}}
	var p := pay(id)
	if not p.ok: return {"lines": [p.line], "view": {}}
	var r: Dictionary = await l.view_telescope(id)
	return {"lines": [p.line, String(r.get("line", ""))], "view": r}

func choose(views: Array) -> String:
	var l = lens()
	var cl: CanvasLayer = l._mask_layer()
	var box := VBoxContainer.new(); box.set_anchors_preset(Control.PRESET_CENTER); box.add_theme_constant_override("separation", 12)
	var picked := [""]; var done := [false]
	for id in views + ["step_back"]:
		var b := Button.new(); b.text = GHLens.TELESCOPE_NAMES.get(id, "Step back"); b.custom_minimum_size = Vector2(320, 48)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(func(): picked[0] = "" if id == "step_back" else id; done[0] = true)
		box.add_child(b)
	cl.add_child(box); box.position -= box.get_combined_minimum_size() * 0.5
	while not done[0] and is_instance_valid(cl): await get_tree().process_frame
	if is_instance_valid(cl): cl.queue_free()
	return picked[0]

func _mat(c: Color, metal := 0.0, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.metallic = metal; m.roughness = rough
	return m

func _floor_y(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 30, z), Vector3(x, -5, z))
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return float(hit.position.y) if hit else GHLookout.KEEPER_POS.y

func _build() -> void:
	global_position = Vector3(POS.x, _floor_y(POS.x, POS.z), POS.z)
	rotation_degrees.y = 180.0   # faces seaward-down over the stairs (toward -z)
	var brass := _mat(Color("#7d6a45"), 0.6, 0.55); var iron := _mat(Color("#3a3d40"), 0.4, 0.8)
	var post := CylinderMesh.new(); post.top_radius = 0.06; post.bottom_radius = 0.12; post.height = 1.15; post.radial_segments = 8
	var mi := MeshInstance3D.new(); mi.mesh = post; mi.material_override = iron; mi.position.y = 0.575; add_child(mi)
	var head := BoxMesh.new(); head.size = Vector3(0.42, 0.2, 0.26)
	var hd := MeshInstance3D.new(); hd.name = "CoinBox"; hd.mesh = head; hd.material_override = iron; hd.position.y = 1.22; add_child(hd)
	var tube := CylinderMesh.new(); tube.top_radius = 0.055; tube.bottom_radius = 0.085; tube.height = 0.7; tube.radial_segments = 10
	var tb := MeshInstance3D.new(); tb.name = "Barrel"; tb.mesh = tube; tb.material_override = brass
	tb.position = Vector3(0, 1.36, 0.12); tb.rotation_degrees = Vector3(78, 0, 0); add_child(tb)
	# stamped plate on the coin box, facing the viewer standing behind the scope (+z local)
	var pm := BoxMesh.new(); pm.size = Vector3(0.36, 0.065, 0.006)
	var pl := MeshInstance3D.new(); pl.name = "StampPlate"; pl.mesh = pm; pl.material_override = _mat(Color("#c4b183"), 0.3, 0.5)
	pl.position = Vector3(0, 0.98, -0.125); pl.rotation_degrees.y = 180.0; add_child(pl)
	var brk := BoxMesh.new(); brk.size = Vector3(0.08, 0.05, 0.1)
	var bk := MeshInstance3D.new(); bk.name = "PlateBracket"; bk.mesh = brk; bk.material_override = iron; bk.position = Vector3(0, 0.98, -0.07); add_child(bk)
	plate = Label3D.new(); plate.name = "PlateText"; plate.text = PLATE_TEXT
	plate.set_meta("reads", PLATE_TEXT)
	plate.font_size = 32; plate.pixel_size = 0.00068; plate.outline_size = 0; plate.modulate = Color("#231c14")
	plate.position = Vector3(0, 0, 0.0045); plate.double_sided = false
	pl.add_child(plate)
	hotspot = GHHotspot.new()
	hotspot.setup("Coin telescope", Vector3.ZERO, Vector3(0.7, 1.6, 0.7), LOOK, "", false)
	hotspot.name = "Hook_coin_telescope"; hotspot.look_only = false
	_layer = 1 << (world.HOTSPOT_LAYER - 1)
	hotspot.collision_mask = 0; hotspot.monitoring = false
	add_child(hotspot); hotspot.position = Vector3(0, 0.9, 0)
	hotspot.set_meta("npc_id", "coin_telescope"); hotspot.set_meta("npc_kind", "coin_telescope")
	hotspot.set_meta("talkable", false); hotspot.set_meta("scope", self)
	_sync()

func clickable() -> bool: return hotspot != null and hotspot.collision_layer != 0 and hotspot.monitorable

func _sync() -> void:
	if hotspot: hotspot.collision_layer = _layer if reachable() else 0

func _process(_d: float) -> void: _sync()

class_name GHAct3Tideline
extends Node3D
## PROPOSED (CEC 19 Nov LOW). P3.02's three blank photographs get their captions as look-at text.
## The Return When Ready crate washes up with them and opens in Act 3. No new room.
## Contents are props and journal lines. Halt's own board is not touched; it already chalks Later.
const CRATE_GLB := "res://assets/props/dressing/ph_wooden_crate_02.glb"
const CAPTION_A := "I have been here. I have not yet been here."
const CAPTION_B := "Keep the line."
const CAPTION_C := "Return when ready."
const LOOK_A := "A wet photograph. In a later hand: \"%s\"" % CAPTION_A
const LOOK_B := "A wet photograph. Coat and binoculars, face turned away. In a later hand: \"%s\"" % CAPTION_B
const LOOK_C := "A wet photograph. A beach, and a guest holding a black rose. In a later hand: \"%s\"" % CAPTION_C
const LOOK_CLOSED := "A crate on the tideline, stencilled RETURN WHEN READY. Shut."
const LOOK_OPEN := "Open. A slate, a ticket, a blank strip, a dry petal."
const LOOK_SLATE := "A folded departure-board slate. The chalk is one word: LATER."
const LOOK_TICKET := "One third-class single. Unpunched. No year, and no destination."
const LOOK_STRIP := "A strip of blank messenger paper. Nothing written on it yet."
const LOOK_PETAL := "One dry black-rose petal. Not a whole flower."
const OPEN_LINE := "The lid gives. Inside: a slate chalked LATER, an unpunched ticket, a blank messenger strip, and one dry black-rose petal."
const TOO_SOON := "Stencilled RETURN WHEN READY. It will not open before the night."
const EMPTY := "The tideline is empty of paper."
const PHOTOS := [
	["photo_a", Vector2(28.4, 18.2), LOOK_A],
	["photo_b", Vector2(30.2, 18.7), LOOK_B],
	["photo_c", Vector2(32.0, 17.9), LOOK_C],
]
const CRATE_AT := Vector2(25.6, 18.0)
const TRIGGERS := {
	"photo_a": "tideline:photo_a",
	"photo_b": "tideline:photo_b",
	"photo_c": "tideline:photo_c",
	"slate": "tideline:later_slate",
	"ticket": "tideline:undated_ticket",
	"strip": "tideline:blank_strip",
	"petal": "tideline:rose_petal",
}

var world: Node3D
var opened := false
var _layer := 0

static func attach(w: Node3D) -> GHAct3Tideline:
	var m: Node3D = w.main
	if m.has_node("Act3Tideline"): return m.get_node("Act3Tideline")
	var n := GHAct3Tideline.new(); n.name = "Act3Tideline"; n.world = w
	m.add_child(n)
	n._build()
	n.sync_act()
	return n

func story_act() -> int:
	if world and bool(world.get("act3")): return 3
	var g := get_tree().root.get_node_or_null("Globals") if is_inside_tree() else null
	return int(g.act) if g and g.get("act") != null else 1

func shown() -> bool:
	return story_act() >= 3

func sync_act() -> void:
	visible = shown()
	var layer := 0
	if shown(): layer = _layer
	for hs in find_children("Hook_*", "Area3D", true, false):
		var kind := String(hs.get_meta("npc_kind", ""))
		var inside := kind == "slate" or kind == "ticket" or kind == "strip" or kind == "petal"
		hs.collision_layer = 0 if (not shown() or (inside and not opened)) else layer

func interact(kind: String, verb: String) -> Array:
	if not shown() and (kind.begins_with("photo") or kind == "crate"):
		return [EMPTY if kind.begins_with("photo") else TOO_SOON]
	if verb == "look":
		var line := _look(kind)
		if line == "": return []
		_ink(kind)
		return [line]
	if verb == "use" and kind == "crate":
		return open_crate().lines
	return []

func open_crate() -> Dictionary:
	if story_act() < 3:
		return {"ok": false, "lines": [TOO_SOON]}
	opened = true
	var contents := get_node_or_null("Crate/Contents") as Node3D
	if contents: contents.visible = true
	sync_act()
	return {"ok": true, "lines": [OPEN_LINE]}

func _look(kind: String) -> String:
	match kind:
		"photo_a": return LOOK_A
		"photo_b": return LOOK_B
		"photo_c": return LOOK_C
		"crate": return LOOK_OPEN if opened else LOOK_CLOSED
		"slate": return LOOK_SLATE
		"ticket": return LOOK_TICKET
		"strip": return LOOK_STRIP
		"petal": return LOOK_PETAL
	return ""

func _ink(kind: String) -> void:
	if TRIGGERS.has(kind): GHJournal.trigger(String(TRIGGERS[kind]), false)

func _process(_d: float) -> void:
	sync_act()

func _ground(x: float, z: float) -> float:
	var space := get_world_3d().direct_space_state if is_inside_tree() else null
	if space == null: return 0.05
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 30, z), Vector3(x, -8, z))
	var hit := space.intersect_ray(q)
	return float(hit.position.y) + 0.02 if hit else 0.05

func _build() -> void:
	_layer = 1 << (world.HOTSPOT_LAYER - 1)
	for row in PHOTOS:
		var id: String = row[0]
		var at: Vector2 = row[1]
		var n := Node3D.new(); n.name = id
		add_child(n)
		n.global_position = Vector3(at.x, _ground(at.x, at.y), at.y)
		_paper(n)
		_hotspot(n, id, id, String(row[2]), Vector3(0.35, 0.08, 0.28))
	var crate := Node3D.new(); crate.name = "Crate"
	add_child(crate)
	crate.global_position = Vector3(CRATE_AT.x, _ground(CRATE_AT.x, CRATE_AT.y), CRATE_AT.y)
	crate.rotation_degrees = Vector3(0, 18, 3)
	_crate_mesh(crate)
	var stencil := Label3D.new(); stencil.name = "Stencil"; stencil.text = "RETURN WHEN READY"
	stencil.font_size = 48; stencil.pixel_size = 0.0022; stencil.modulate = Color("#1c1814"); stencil.outline_size = 0
	crate.add_child(stencil)
	stencil.position = Vector3(0, 0.34, 0.28)
	_hotspot(crate, "Return When Ready", "crate", LOOK_CLOSED, Vector3(0.9, 0.7, 0.7))
	var contents := Node3D.new(); contents.name = "Contents"; contents.visible = false
	crate.add_child(contents)
	_bit(contents, "slate", Vector3(-0.16, 0.42, 0), Vector3(0.22, 0.02, 0.16), Color("#2b2f2c"), LOOK_SLATE, "LATER")
	_bit(contents, "ticket", Vector3(0.02, 0.44, 0.02), Vector3(0.16, 0.008, 0.08), Color("#e6d7b0"), LOOK_TICKET, "")
	_bit(contents, "strip", Vector3(0.16, 0.43, -0.02), Vector3(0.2, 0.006, 0.05), Color("#f4efe4"), LOOK_STRIP, "")
	_bit(contents, "petal", Vector3(0.0, 0.45, 0.1), Vector3(0.06, 0.008, 0.04), Color("#2a1218"), LOOK_PETAL, "")
	sync_act()

func _paper(parent: Node3D) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new(); box.size = Vector3(0.28, 0.012, 0.2)
	mi.mesh = box
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#d9d3c4"); mat.roughness = 0.9
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

func _crate_mesh(crate: Node3D) -> void:
	var ps := load(CRATE_GLB) as PackedScene
	if ps == null:
		_paper(crate)
		return
	var mesh := ps.instantiate() as Node3D
	mesh.name = "CrateMesh"
	crate.add_child(mesh)
	mesh.scale = Vector3.ONE * 0.55
	for gi in mesh.find_children("*", "GeometryInstance3D", true, false):
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for body in mesh.find_children("*", "CollisionObject3D", true, false):
		body.collision_layer = 0
		body.collision_mask = 0

func _bit(parent: Node3D, kind: String, pos: Vector3, size: Vector3, color: Color, look: String, chalk: String) -> void:
	var n := Node3D.new(); n.name = kind
	parent.add_child(n)
	n.position = pos
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new(); box.size = size
	mi.mesh = box
	var mat := StandardMaterial3D.new(); mat.albedo_color = color; mat.roughness = 0.85
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	if chalk != "":
		var lab := Label3D.new(); lab.text = chalk; lab.font_size = 32; lab.pixel_size = 0.0014
		lab.modulate = Color("#e8e2d4"); lab.outline_size = 0
		n.add_child(lab); lab.position = Vector3(0, size.y, 0)
	_hotspot(n, kind, kind, look, size + Vector3(0.08, 0.08, 0.08))

func _hotspot(parent: Node3D, label: String, kind: String, look: String, size: Vector3) -> void:
	var hs := GHHotspot.new()
	hs.setup(label, Vector3.ZERO, size, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_mask = 0
	hs.monitoring = false
	hs.collision_layer = 0
	parent.add_child(hs)
	hs.set_meta("npc_id", kind)
	hs.set_meta("npc_kind", kind)
	hs.set_meta("handler", self)
	hs.set_meta("talkable", false)

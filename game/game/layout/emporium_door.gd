class_name GHEmporiumDoor
extends Node3D
## A1-PL5 (Brautigan sets Round 1, 3 Dec 2026): Great Gordo's Sweet Emporium front door, locked until P1.06.
## The Emporium shell (GHGordoEmporium) has a 1.8 m door gap with no door. This layer adds a pair of plain timber
## leaves in that gap (hinged at the jambs, swing inward), a solid collider while locked, and one door hotspot with a
## plain Eye line. No glow: unlit-free materials, no emissive, no light. When GHHarbourPass.emporium_locked() is false the leaves swing
## open, the collider goes, and a left-click walks you in. The shell, its walls, trim, sign and anchors are untouched.
## Off: GH_EMPORIUM_DOOR=0 (the old open gap). Follows GH_GORDO_EMPORIUM (no shell, no door).

const LOOK_LOCKED := "The Emporium's front door: two timber leaves, shut and locked."
const USE_LOCKED := "Locked."
const LOOK_OPEN := "The Emporium's front door stands open."
const C_LEAF := Color("#4a3b2e")
const C_PANEL := Color("#3a2f26")
const C_CARD := Color("#d8c9a8")
const LEAF_W := 0.86            # each leaf, hinge at x = +-0.86 (inside the 0.08 m gold trim)
const LEAF_H := 2.10
const LEAF_T := 0.05
const OPEN_DEG := 100.0
const CHECK_S := 0.5

var world: Node3D
var shop: GHGordoEmporium
var leaves: Array[Node3D] = []
var body: StaticBody3D
var hook: GHHotspot
var card: Label3D
var locked := true
var _t := 0.0

static func enabled() -> bool:
	return OS.get_environment("GH_EMPORIUM_DOOR") != "0"

static func attach(w: Node3D) -> GHEmporiumDoor:
	if w == null or w.get("main") == null or not enabled(): return null
	var m: Node3D = w.main
	var s := m.get_node_or_null("GordoEmporium") as GHGordoEmporium
	if s == null: return null
	var origin := s.get_node_or_null("Emporium_RoomOrigin") as Node3D
	if origin == null: return null
	if origin.has_node("EmporiumDoor"): return origin.get_node("EmporiumDoor")
	var n := GHEmporiumDoor.new()
	n.name = "EmporiumDoor"
	n.world = w
	n.shop = s
	origin.add_child(n)   # shop-local: front wall at z 0, door gap x -0.9 .. 0.9
	n._build()
	n.sync()
	return n

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _build() -> void:
	for side_v in [-1.0, 1.0]:
		var side: float = side_v
		var hinge := Node3D.new()
		hinge.name = "Leaf_W" if side < 0 else "Leaf_E"
		add_child(hinge)
		hinge.position = Vector3(side * LEAF_W, 0.0, 0.0)
		var cx := -side * LEAF_W * 0.5   # leaf centre, toward the middle of the gap
		_box(hinge, Vector3(LEAF_W - 0.01, LEAF_H, LEAF_T), Vector3(cx, LEAF_H * 0.5, 0.0), C_LEAF)
		for py_v in [0.45, 1.35]:   # two raised panels per leaf, both faces
			var py: float = py_v
			for pz_v in [-1.0, 1.0]:
				var pz: float = pz_v
				_box(hinge, Vector3(LEAF_W - 0.22, 0.62 if py > 1.0 else 0.5, 0.012), Vector3(cx, py + (0.06 if py > 1.0 else 0.0), pz * (LEAF_T * 0.5 + 0.006)), C_PANEL)
		_box(hinge, Vector3(0.03, 0.12, 0.03), Vector3(-side * (LEAF_W - 0.09), 1.0, -(LEAF_T * 0.5 + 0.02)), C_PANEL)   # pull
		leaves.append(hinge)
	body = StaticBody3D.new()
	body.name = "EmporiumDoorBody"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new(); bx.size = Vector3(LEAF_W * 2.0, LEAF_H, 0.12)
	cs.shape = bx
	cs.position = Vector3(0.0, LEAF_H * 0.5, 0.0)
	body.add_child(cs)
	card = Label3D.new()   # small painted card on the street face; shaded, so it does not glow at night
	card.name = "ClosedCard"
	card.text = "CLOSED"
	card.font_size = 36
	card.pixel_size = 0.006
	card.modulate = Color("#2a1c10")
	card.outline_size = 0
	card.shaded = true
	card.double_sided = false
	card.position = Vector3(0.0, 1.55, -(LEAF_T * 0.5 + 0.02))
	card.rotation_degrees = Vector3(0, 180, 0)   # faces the street (-Z)
	add_child(card)
	_box(card, Vector3(0.34, 0.12, 0.006), Vector3(0, 0, -0.004), C_CARD).rotation_degrees = Vector3.ZERO
	hook = GHHotspot.new()
	hook.setup("Emporium door", Vector3.ZERO, Vector3(1.8, 2.1, 0.6), LOOK_LOCKED, "", false)
	hook.name = "Hook_emporium_door"
	hook.collision_layer = 1 << (int(world.HOTSPOT_LAYER) - 1) if world and world.get("HOTSPOT_LAYER") != null else 2
	hook.collision_mask = 0
	hook.monitoring = false
	add_child(hook)
	hook.position = Vector3(0.0, 1.05, -0.2)
	hook.set_meta("npc_id", "emporium_door")
	hook.set_meta("npc_kind", "emporium_door")
	hook.set_meta("handler", self)
	hook.set_meta("talkable", false)

func sync() -> void:
	var want_locked := GHHarbourPass.emporium_locked(world)   # Watcher's GHAreaGate.emporium_locked() when present
	if want_locked == locked and _built_once: return
	_built_once = true
	locked = want_locked
	for i in leaves.size():
		var side: float = -1.0 if i == 0 else 1.0
		# West leaf (hinge x -0.86) and east leaf (hinge x +0.86) both swing into the shop (+Z).
		leaves[i].rotation_degrees.y = 0.0 if locked else side * OPEN_DEG
	(body.get_child(0) as CollisionShape3D).disabled = not locked
	card.visible = locked
	hook.look_text = LOOK_LOCKED if locked else LOOK_OPEN
	hook.look_only = not locked              # open: left-click walks in (GHDemoRoom default command)
	hook.walk_to = to_global(Vector3(0.0, 0.0, -1.0)) if locked else to_global(Vector3(0.0, 0.0, 1.2))

var _built_once := false

func _process(dt: float) -> void:
	_t += dt
	if _t < CHECK_S: return
	_t = 0.0
	sync()

func interact(kind: String, verb: String) -> Array:
	if kind != "emporium_door": return []
	if verb == "look": return [LOOK_LOCKED if locked else LOOK_OPEN]
	if verb == "use": return [USE_LOCKED] if locked else []
	return []

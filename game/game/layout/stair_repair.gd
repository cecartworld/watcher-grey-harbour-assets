class_name GHStairRepair
extends Node3D
## CEC 23 Oct (t235u): the cliff stairs get a SECOND solution. GHLookout's chain + key gate (R2.10, P2.34/P2.35) is
## untouched; this is an alternative. Corwin Sable, a salvage merchant (name per Inspira, 23 Oct), has set up a tool
## barrow at the foot of the stairs. Talk to him (he talks, and lets slip a few hints), carry his planks to the
## stairs, and he patches the rotten bottom flight around the chain post: the staple pulls out of the rot and the
## chain drops. Same opened state as the key: GHLookout.open_gate() (gate_open, collider off, chain in the weeds).
## Opening the stairs does NOT deliver Plume's message: neither route sets lookout_unlocked at the gate; Vane sets it
## when told (P2.93/94, Wren ending), and this route never grants I.brother_lantern, so P2.42 still needs Alistair.
## Persists via main meta / dialogue flag "stairs_repaired" + journal stairs_repaired.
## Signals for Cornelius: merchant_line(line_id) (voice/lookout/<id>.ogg), hammering() during the repair.

signal merchant_line(line_id: String)
signal hammering
signal repaired

const MERCHANT_POS := Vector3(-10.4, 0.0, 41.2)   # beside the Stair Alley foot, clear of the gate box
const PLANKS_POS := Vector3(-11.6, 0.0, 40.2)
const NEAR_M := 4.0
const LOOK_MERCHANT := "Corwin Sable, a salvage merchant, on an upturned crate, a barrow of tools and planks at his knee. He's watching the stairs like they owe him money."
const LOOK_PLANKS := "A stack of sound planks, a coil of rope and a tin of nails. Better wood than the stairs have seen in years."
const LOOK_PLANKS_TAKEN := "Just the barrow now. The planks are with me."
const TOO_FAR := "The merchant's at the foot of the cliff stairs, off Stair Alley. I'd have to go there."
const TOO_FAR_PLANKS := "The planks are in the barrow at the foot of the cliff stairs."
## PLACEHOLDER lines, ids for voicing. Hints only: nothing here adds or changes canon.
const M_PITCH := [
	{"id": "merchant_pitch_01", "text": "Those stairs? Chain at the bottom, rot all the way up. The chain's the honest part."},
	{"id": "merchant_pitch_02", "text": "Old Vane locked himself up there. Gave the key to his brother, they say. Brothers. Never ask one Brackett about the other."},
	{"id": "merchant_pitch_03", "text": "But a chain's only as good as the post it's nailed to, and that post is more mushroom than oak. Fetch me those planks and I'll mend the bottom flight. No key needed."}]
const M_WAIT := [{"id": "merchant_wait", "text": "Planks are in the barrow. I don't carry. I supervise."}]
## Acts 1-2 the player is the Revenant: unseen by most, can't carry for long (energy rule). Act 3 the Watcher.
const M_REPAIR_WATCHER_01 := {"id": "merchant_repair_01", "text": "Hold that end. Steady... there. You're light as fog, friend. Good for ladders."}
const M_REPAIR_REVENANT_01 := {"id": "merchant_repair_01_revenant", "text": "...Did that plank just float? Never mind. Never mind."}
const M_REPAIR := [
	{"id": "merchant_repair_02", "text": "Funny thing about that lookout. There's a telescope up top. Folk who look through it come down quiet, like they've seen the moon looking back."},
	{"id": "merchant_repair_03", "text": "And mind the third step from the top. I didn't touch that one. It bites, and it's earned it."},
	{"id": "merchant_repair_04", "text": "The keeper won't open his mouth for planks, mind. His brother has something that'll do it."}]
const M_AFTER := [{"id": "merchant_after", "text": "Stairs are open. Whether he'll talk to you up there is another job entirely."}]
const M_ALREADY := [{"id": "merchant_already", "text": "Got the chain down already? Then you don't need me. Pity. I had a speech."}]

var main: Node3D
var lookout: GHLookout
var merchant: Node3D
var planks: Node3D
var _player: Node3D
var _world: Node3D
var met := false
var carrying := false

static func attach(world: Node3D) -> GHStairRepair:
	var m: Node3D = world.main
	if m.has_node("StairRepair"): return m.get_node("StairRepair")
	var lk := m.get_node_or_null("Lookout") as GHLookout
	if lk == null: lk = GHLookout.attach(world)
	var s := GHStairRepair.new(); s.name = "StairRepair"; s.main = m; s.lookout = lk
	m.add_child(s)
	s._player = world.get("player"); s._world = world
	s._build(world)
	return s

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new(); bm.size = size
	var mi := MeshInstance3D.new(); mi.mesh = bm; mi.material_override = _mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); mi.position = pos; mi.rotation_degrees = rot
	return mi

func _hook(world: Node3D, nm: String, kind: String, at: Vector3, size: Vector3, look: String, talk: bool) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(nm, Vector3.ZERO, size, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hs.collision_mask = 0; hs.monitoring = false
	hs.look_only = false
	add_child(hs); hs.global_position = at
	hs.set_meta("npc_id", kind); hs.set_meta("npc_kind", kind); hs.set_meta("talkable", talk); hs.set_meta("stair_repair", self)
	return hs

## ~20 boxes/capsules total, no shadows, no colliders but hotspots.
func _build(world: Node3D) -> void:
	var wood := Color("#6b5a44"); var dark := Color("#3d3328"); var iron := Color("#4a4a4c")
	merchant = Node3D.new(); merchant.name = "CorwinSable"; add_child(merchant)
	merchant.global_position = MERCHANT_POS; merchant.rotation_degrees.y = 230.0
	var body := CapsuleMesh.new(); body.radius = 0.23; body.height = 1.3
	var bmi := MeshInstance3D.new(); bmi.mesh = body; bmi.material_override = _mat(Color("#4a4236")); merchant.add_child(bmi); bmi.position = Vector3(0, 0.95, 0)
	var head := SphereMesh.new(); head.radius = 0.13; head.height = 0.26
	var hmi := MeshInstance3D.new(); hmi.mesh = head; hmi.material_override = _mat(Color("#e8dcc0")); merchant.add_child(hmi); hmi.position = Vector3(0, 1.72, 0)
	_box(merchant, Vector3(0.34, 0.08, 0.34), Vector3(0, 1.86, 0), Color("#2a2622"))   # flat cap
	_box(merchant, Vector3(0.42, 0.3, 0.12), Vector3(0, 0.95, 0.2), Color("#7a5a3a"))   # tool apron
	_box(merchant, Vector3(0.5, 0.4, 0.5), Vector3(0, 0.2, 0), dark)                    # upturned crate
	planks = Node3D.new(); planks.name = "PlankBarrow"; add_child(planks); planks.global_position = PLANKS_POS
	_box(planks, Vector3(0.7, 0.3, 1.1), Vector3(0, 0.35, 0), dark)                     # barrow tub
	_box(planks, Vector3(0.08, 0.5, 0.08), Vector3(0, 0.25, 0.65), iron, Vector3(30, 0, 0))   # wheel strut
	var stack := Node3D.new(); stack.name = "Planks"; planks.add_child(stack)
	for i in 4: _box(stack, Vector3(0.22, 0.04, 1.6), Vector3(-0.15 + 0.1 * i, 0.54 + 0.045 * i, -0.1), wood, Vector3(0, 4.0 * (i - 1.5), 0))
	_box(planks, Vector3(0.1, 0.1, 0.1), Vector3(0.22, 0.56, 0.4), iron)                # tin of nails
	_box(planks, Vector3(0.05, 0.03, 0.34), Vector3(-0.22, 0.56, 0.42), iron, Vector3(0, 30, 0))   # hammer
	var patch := Node3D.new(); patch.name = "RepairPatch"; patch.visible = false; add_child(patch)
	for i in 3: _box(patch, Vector3(1.1, 0.05, 0.26), Vector3(-13.1, 0.25 + 0.2 * i, 44.4 + 0.3 * i), wood)   # fresh treads
	_hook(world, "Corwin Sable", "crafty_merchant", MERCHANT_POS + Vector3(0, 0.9, 0), Vector3(0.8, 1.8, 0.8), LOOK_MERCHANT, true)
	_hook(world, "Planks", "repair_planks", PLANKS_POS + Vector3(0, 0.5, 0), Vector3(0.9, 0.8, 1.4), LOOK_PLANKS, false)
	_sync()

func is_repaired() -> bool:
	var r := _runner()
	return main.has_meta("stairs_repaired") or GHJournal.has_entry("stairs_repaired") or (r != null and r.get("flags") is Dictionary and r.flags.has("stairs_repaired"))

func _runner() -> Node:
	return main.get("dialogue") if main and "dialogue" in main else null

func _sync() -> void:
	if is_repaired():
		(get_node("RepairPatch") as Node3D).visible = true
		planks.get_node("Planks").visible = false
		if not lookout.gate_open: lookout.open_gate()

func _process(_dt: float) -> void: _sync()

func near(kind: String) -> bool:
	if _player == null or not is_instance_valid(_player): return true
	var at := MERCHANT_POS if kind == "crafty_merchant" else PLANKS_POS
	var d := _player.global_position - at
	return Vector2(d.x, d.z).length() <= NEAR_M and absf(d.y) < 2.5

func look_line(kind: String) -> String:
	if kind == "repair_planks": return LOOK_PLANKS_TAKEN if (carrying or is_repaired()) else LOOK_PLANKS
	return LOOK_MERCHANT

func _say(seq: Array, out: Array) -> void:
	for d in seq:
		merchant_line.emit(String(d.id))
		out.append("Corwin Sable: \"%s\"" % d.text)

func is_watcher() -> bool:
	if _world != null and is_instance_valid(_world) and _world.get("act3") != null: return bool(_world.get("act3"))
	var g: Node = Engine.get_main_loop().root.get_node_or_null("Globals") if Engine.get_main_loop() is SceneTree else null
	return g != null and int(g.get("act")) >= 3

func _repair_seq() -> Array:
	return [M_REPAIR_WATCHER_01 if is_watcher() else M_REPAIR_REVENANT_01] + M_REPAIR

func repair() -> void:
	main.set_meta("stairs_repaired", true)
	var r := _runner()
	if r and r.has_method("set_flag"): r.set_flag("stairs_repaired")
	GHJournal.trigger("lookout:stairs_repaired")
	carrying = false
	hammering.emit()
	_sync()
	repaired.emit()

func interact(kind: String) -> Array:
	_sync()
	if not near(kind): return [TOO_FAR if kind == "crafty_merchant" else TOO_FAR_PLANKS]
	var out := []
	if kind == "repair_planks":
		if is_repaired() or lookout.gate_open: return ["The stairs are open. The planks can stay where they are."]
		if carrying: return ["I've already got an armful."]
		if not met: return ["Somebody's planks. I'm a ghost, not a thief. I'd ask first."]
		carrying = true
		planks.get_node("Planks").visible = false
		return ["I gather up the planks. They're heavier than they look, or I'm lighter than I was."]
	if is_repaired(): _say(M_AFTER, out); return out
	if lookout.gate_open: _say(M_ALREADY, out); return out
	if carrying:
		if is_watcher(): out.append("I lay the planks at his feet. He doesn't get up until the last one's down.")
		else: out.append("I hold the planks up for him, just long enough. The light in me gutters, and they drop into place.")
		_say(_repair_seq(), out)
		repair()
		out.append("Three new treads, a mallet, a groan of rotten oak. The chain post comes up out of the mud and the chain drops into the weeds.")
		return out
	if met: _say(M_WAIT, out); return out
	met = true
	_say(M_PITCH, out)
	return out

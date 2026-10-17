class_name GHLookout
extends Node3D
## Lookout errand (CEC 16 Oct). Canon names: Vane Brackett, Lookout keeper (PUZZLES R2.10, Cliff stairs & Lookout).
##  * The cliff stairs (TownColliders GH_COL_V6_FlightRamp_0..2 + StairTopRamp, foot at about (-13, 0, 43.2), reached
##    from the north end of Stair Alley) are chained until journal entry wrong_number_lookout (the salesman's wrong
##    number on the Pier 1 booth). Before then: "not my business".
##  * Top of the cliff (y ~12.8): Vane Brackett by the shed. Tell him Plume rang -> dialogue flag "lookout_unlocked" and
##    journal lookout_open.
## Signals for Cornelius: stair_creak(step: int, pos: Vector3) every ~0.55 m climbed on the rickety stairs,
## gate_opened (the chain drops), keeper_line(line_id).
## NOTE (for CEC): canon P2.34/P2.35 gate these stairs with I.lookout_key from Alistair Brackett; this errand is the
## new gate requested 16 Oct. The key chain is untouched (not built in code yet).

signal stair_creak(step: int, pos: Vector3)
signal gate_opened
signal keeper_line(line_id: String)

const GATE_CENTRE := Vector3(-13.1, 1.1, 43.25)
const GATE_SIZE := Vector3(2.6, 2.2, 1.5)
const STAIR_ZONE := AABB(Vector3(-14.2, 0.2, 42.4), Vector3(8.4, 13.5, 9.0))
const STEP_M := 0.55
const KEEPER_POS := Vector3(-2.4, 12.82, 52.7)
const LOOK_GATE := "A rusty chain across the foot of the cliff stairs. A tin sign: LOOKOUT CLOSED. KEEPER NOT RECEIVING."
const LOOK_GATE_OPEN := "The chain lies in the weeds. The stairs go up the cliff in rickety switchbacks."
const LOOK_KEEPER := "Vane Brackett, the lookout keeper. Eyes on the horizon, back to the town. He hasn't blinked since I got up here."
## PLACEHOLDER dialogue, ids for voicing (voice/lookout/<id>.ogg).
const KEEPER_CLOSED := [{"id": "vane_closed", "text": "Lookout's closed. I'm looking out. Go away."}]
const KEEPER_REPLY := [
	{"id": "vane_reply_01", "text": "...Who said that? The wind? Nobody comes up here but the wind."},
	{"id": "vane_reply_02", "text": "Plume. Percy Plume. Rang the pier box looking for me, did he."},
	{"id": "vane_reply_03", "text": "That shark sold my brother a sea shanty in 'ninety-eight. It floated off with Alistair still in the bath."},
	{"id": "vane_reply_04", "text": "Tell him, tell the wind, then: I'm not buying. I've got a lookout. It doesn't leak. Much."},
	{"id": "vane_reply_05", "text": "...Ha. First good laugh I've had in years. All right, wind. Sit, look, use the telescope. Mind the third step down, it bites."}]
const KEEPER_AFTER := [{"id": "vane_after", "text": "Telescope's yours, wind. Don't fog the lens."}]

var main: Node3D
var gate_body: StaticBody3D
var chain: Node3D
var keeper: Node3D
var gate_open := false
var steps := 0
var _last := Vector3.INF
var _player: Node3D

static func attach(world: Node3D) -> GHLookout:
	var m: Node3D = world.main
	if m.has_node("Lookout"): return m.get_node("Lookout")
	var l := GHLookout.new(); l.name = "Lookout"; l.main = m
	m.add_child(l)
	l._player = world.get("player")
	l._build(world)
	return l

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9
	return m

func _prim(parent: Node3D, mesh: Mesh, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = _mat(c)
	parent.add_child(mi); mi.position = pos; mi.rotation_degrees = rot
	return mi

func _hook(world: Node3D, nm: String, kind: String, at: Vector3, size: Vector3, look: String, talk: bool) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(nm, Vector3.ZERO, size, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hs.collision_mask = 0; hs.monitoring = false
	hs.look_only = false
	add_child(hs); hs.global_position = at
	hs.set_meta("npc_id", kind); hs.set_meta("npc_kind", kind); hs.set_meta("talkable", talk); hs.set_meta("lookout", self)
	return hs

func _build(world: Node3D) -> void:
	# gate: invisible blocker + posts, sagging chain, tin sign
	gate_body = StaticBody3D.new(); gate_body.name = "StairGate"
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = GATE_SIZE; cs.shape = bs
	gate_body.add_child(cs); add_child(gate_body); gate_body.global_position = GATE_CENTRE
	chain = Node3D.new(); chain.name = "GateChain"; add_child(chain)
	var post := CylinderMesh.new(); post.top_radius = 0.06; post.bottom_radius = 0.07; post.height = 1.2; post.radial_segments = 6
	var wood := Color("#5b4630"); var rust := Color("#6a3b22")
	var a := Vector3(-14.4, 0, 42.5); var b := Vector3(-11.8, 0, 42.5); var c := Vector3(-14.4, 0, 44.0)
	for p in [a, b, c]: _prim(self, post, p + Vector3(0, 0.6, 0), wood).name = "GatePost"
	for seg in [[a, b], [a, c]]:
		var p0: Vector3 = seg[0]; var p1: Vector3 = seg[1]
		for i in 9:   # links along a sag
			var t := (i + 0.5) / 9.0
			var q := p0.lerp(p1, t) + Vector3(0, 1.05 - 0.25 * sin(t * PI), 0)
			var link := TorusMesh.new(); link.inner_radius = 0.025; link.outer_radius = 0.05; link.rings = 6; link.ring_segments = 4
			_prim(chain, link, q, rust, Vector3(90 if i % 2 else 0, rad_to_deg((p1 - p0).signed_angle_to(Vector3.RIGHT, Vector3.DOWN)), 0))
	var board := BoxMesh.new(); board.size = Vector3(0.8, 0.32, 0.03)
	var sign := _prim(chain, board, a.lerp(b, 0.5) + Vector3(0, 0.62, -0.03), Color("#c9b98f"))
	sign.name = "GateSign"
	for f in [-1.0, 1.0]:
		var l := Label3D.new(); l.text = "LOOKOUT CLOSED\nKEEPER NOT RECEIVING"; l.font_size = 22; l.pixel_size = 0.0045
		l.modulate = Color("#16120f"); l.outline_size = 0
		l.position = Vector3(0, 0, f * 0.02); l.rotation_degrees = Vector3(0, 0 if f < 0 else 180, 0)
		if f < 0: l.rotation_degrees.y = 180.0
		else: l.rotation_degrees.y = 0.0
		sign.add_child(l)
	_hook(world, "Cliff stairs", "lookout_gate", Vector3(-13.6, 0.9, 42.9), Vector3(1.6, 1.8, 1.6), LOOK_GATE, false)
	# Vane Brackett: placeholder figure (oilskin coat, bone face, brass telescope)
	keeper = Node3D.new(); keeper.name = "VaneBrackett"; add_child(keeper); keeper.global_position = KEEPER_POS
	keeper.rotation_degrees.y = 200.0
	var coat := CapsuleMesh.new(); coat.radius = 0.24; coat.height = 1.45
	_prim(keeper, coat, Vector3(0, 0.73, 0), Color("#2f3b33"))
	var head := SphereMesh.new(); head.radius = 0.13; head.height = 0.26
	_prim(keeper, head, Vector3(0, 1.58, 0), Color("#e8dcc0"))
	var hat := CylinderMesh.new(); hat.top_radius = 0.12; hat.bottom_radius = 0.2; hat.height = 0.1
	_prim(keeper, hat, Vector3(0, 1.72, 0), Color("#16120f"))
	var scope := CylinderMesh.new(); scope.top_radius = 0.03; scope.bottom_radius = 0.045; scope.height = 0.5
	_prim(keeper, scope, Vector3(0.12, 1.5, 0.3), Color("#b08a4a"), Vector3(80, 0, 0))
	_hook(world, "Vane Brackett", "lookout_keeper", KEEPER_POS + Vector3(0, 0.95, 0), Vector3(0.8, 1.9, 0.8), LOOK_KEEPER, true)
	_sync()

func has_message() -> bool: return GHJournal.has_entry("wrong_number_lookout")

func _runner() -> Node:
	return main.get("dialogue") if main and "dialogue" in main else null

func unlocked() -> bool:
	var r := _runner()
	return (r != null and r.get("flags") is Dictionary and r.flags.has("lookout_unlocked")) or main.has_meta("lookout_unlocked") or GHJournal.has_entry("lookout_open")

func _sync() -> void:
	var want := has_message() or unlocked()
	if want == gate_open: return
	gate_open = want
	(gate_body.get_child(0) as CollisionShape3D).disabled = want
	for n in chain.get_children():   # the chain drops into the weeds
		if n is Node3D: (n as Node3D).position.y = 0.05 if want else (n as Node3D).position.y
	if want: gate_opened.emit()

func _process(_dt: float) -> void:
	_sync()
	if _player == null or not is_instance_valid(_player): return
	var p := _player.global_position
	if not STAIR_ZONE.has_point(p): _last = Vector3.INF; return
	if _last == Vector3.INF: _last = p; return
	if p.distance_to(_last) >= STEP_M:
		steps += 1; _last = p
		stair_creak.emit(steps, p)

func look_line(kind: String) -> String:
	if kind == "lookout_gate": return LOOK_GATE_OPEN if gate_open else LOOK_GATE
	return LOOK_KEEPER

## Lines spoken for USE/TALK on the gate or the keeper. Talking to Vane with the message delivers it.
func interact(kind: String) -> Array:
	_sync()
	if kind == "lookout_gate":
		return ["The chain's down. The stairs creak just looking at them."] if gate_open else \
			[LOOK_GATE, "Not my business. Nobody's sent me up there."]
	var seq: Array
	var out := []
	if unlocked(): seq = KEEPER_AFTER
	elif has_message():
		out.append("I tell him, quietly, into the wind: Percy Plume rang. About a shanty.")
		seq = KEEPER_REPLY
		var r := _runner()
		if r and r.has_method("set_flag"): r.set_flag("lookout_unlocked")
		main.set_meta("lookout_unlocked", true)
		GHJournal.trigger("lookout:message_delivered")
	else:
		seq = KEEPER_CLOSED
	for d in seq:
		keeper_line.emit(String(d.id))
		out.append("Vane Brackett: \"%s\"" % d.text)
	if seq == KEEPER_CLOSED: out.append("He's talking to the wind. I've nothing to tell him.")
	return out

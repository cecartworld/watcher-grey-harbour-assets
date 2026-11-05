class_name GHLookout
extends Node3D
## Lookout errand (CEC 16 Oct). Canon names: Vane Brackett, Lookout keeper (PUZZLES R2.10, Cliff stairs & Lookout).
##  * The cliff stairs (TownColliders GH_COL_V6_FlightRamp_0..2 + StairTopRamp, foot at about (-13, 0, 43.2), reached
##    from the north end of Stair Alley) are chained and padlocked (P2.35). CEC 16 Oct: the chain comes down (Use on it)
##    only with BOTH journal entry wrong_number_lookout (Plume's wrong number on the Pier 1 booth) AND I.lookout_key.
##  * I.lookout_key (P2.34): Alistair Brackett, the lantern merchant (Market pier, LAMPS & LANTERNS booth). The canon
##    trigger (Finkman's Bottle of Laughter) isn't built yet, so for now telling Alistair about Plume's call for his
##    brother gets the key (inventory item LookoutKey + journal lookout_key). Swap in the bottle trade later.
##  * Top of the cliff (y ~12.8): Vane Brackett (arthur-rig vane_rig_v1) by the coin telescope. Tell him Plume rang ->
##    dialogue flag "lookout_unlocked" and journal lookout_open. Shack R2.10a later.
## Signals for Cornelius: stair_creak(step: int, pos: Vector3) every ~0.55 m climbed on the rickety stairs,
## gate_opened (the chain drops), keeper_line(line_id).
## alistair_line(line_id) for his voice clips.

signal stair_creak(step: int, pos: Vector3)
signal gate_opened
signal keeper_line(line_id: String)
signal alistair_line(line_id: String)

const RIG := "res://scenes/characters_rig_v1/vane_rig_v1.tscn"
## Hint for the cliff Lookout apron (R2.10). Feet snapped via GHNpcPlacement (CEC Nov 5).
## Shack R2.10a is OUT OF SCOPE this pass.
const GATE_CENTRE := Vector3(-13.1, 1.1, 43.25)
const GATE_SIZE := Vector3(2.6, 2.2, 1.5)
const STAIR_ZONE := AABB(Vector3(-14.2, 0.2, 42.4), Vector3(8.4, 13.5, 9.0))
const STEP_M := 0.55
const KEEPER_POS := Vector3(-2.4, 12.82, 52.7)  # legacy apron hint (pre-telescope)
const NEAR_SCOPE := Vector3(-7.2, 12.8, 50.2)  # CEC pt348u: stand by coin telescope
const LOOK_GATE := "A rusty chain across the foot of the cliff stairs. A tin sign: LOOKOUT CLOSED. KEEPER NOT RECEIVING."
const LOOK_GATE_OPEN := "The chain lies in the weeds. The stairs go up the cliff in rickety switchbacks."
const LOOK_ALISTAIR := "Alistair Brackett, the lantern merchant. Gloomy as a wet wick, polishing a lantern that's already clean."
const MERCHANT_SPOT := Vector3(11.2, 0.0, 3.25)   # MarketPier local: behind the LAMPS & LANTERNS counter
## Chain lines per state (CEC 16 Oct). "none" also gets the canon P2.35 line.
const GATE_CALL_ONLY := "I've a message for him, but the chain's padlocked."
const GATE_KEY_ONLY := "A key, and no reason to climb."
const GATE_BOTH_LOOK := "Padlocked. But I've the key, and a message to deliver."
const GATE_DROP := "The key turns. The padlock falls open and the chain drops into the weeds."
const GATE_UNION := "Ghosts walk through walls. Not through padlocks. Union rules."
## Alistair, PLACEHOLDER, ids for voicing (voice/lookout/<id>.ogg).
const ALISTAIR_GLOOM := [{"id": "alistair_gloom", "text": "Lamps and lanterns. Light, for people who've still somewhere to go."}]
const ALISTAIR_KEY := [
	{"id": "alistair_key_01", "text": "Plume? Percy Plume? The man who sold me a sea shanty with a bath in it."},
	{"id": "alistair_key_02", "text": "I was in that bath when she slipped her moorings. Drifted right past the lookout, soap and all. Vane laughed so hard the flag came down. We haven't spoken since."},
	{"id": "alistair_key_03", "text": "And now Plume's after him. Somebody ought to warn the old goat. Here: the key to his chain. He gave it me the day he locked himself in. 'For emergencies.'"},
	{"id": "alistair_key_04", "text": "A salesman counts. Tell him... tell him the bath still floats."}]
const ALISTAIR_AFTER := [{"id": "alistair_after", "text": "Go on, then. Mind the third step from the top. It bit me too, once."}]
const LOOK_KEEPER := "Vane Brackett, the lookout keeper — dark naval coat, brass buttons catching the fog light. Eyes on the horizon, back to the town. He hasn't blinked since I got up here."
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
var world: Node3D
var gate_body: StaticBody3D
var chain: Node3D
var keeper: Node3D
var alistair: Node3D
var placed: Dictionary = {}  # GHNpcPlacement result for Vane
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
	l.world = world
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
	# Vane Brackett: arthur-rig vane_rig_v1 (CEC Nov 5). Feet on Land via GHNpcPlacement.
	# Stand BESIDE the coin telescope (pt348u) — not on it. Rest pose (arms down): glb has bones, no anim clips.
	keeper = Node3D.new(); keeper.name = "VaneBrackett"; add_child(keeper)
	var ps: PackedScene = load(RIG)
	var rig: Node3D = null
	if ps == null:
		push_error("GHLookout: missing %s — leaving empty VaneBrackett" % RIG)
	else:
		rig = ps.instantiate()
		rig.name = "Vane"
		keeper.add_child(rig)
	var telescope := Vector3(-9.0, 12.8, 48.75)   # GHCoinTelescope.POS xz (usable scope)
	var signpost := Vector3(-3.9, 12.8, 52.7)
	var stair_top := Vector3(-6.7, 12.8, 51.8)
	var cliff_scope := Vector3(7.0, 12.8, 53.6)
	# Hint: a step inland/right of the coin telescope so he can look through it with the player
	var near_scope := Vector3(-7.2, 12.8, 50.2)
	placed = GHNpcPlacement.place_on_ground(world, near_scope, {
		"radius": 0.65,
		"height": 1.75,
		"prefer_y_max": 14.5,
		"keep_out": [[telescope, 1.35], [signpost, 1.6], [stair_top, 2.0], [cliff_scope, 2.0]],
	})
	if placed.is_empty():
		push_error("GHLookout: no clear ground near telescope %s" % near_scope)
		keeper.global_position = near_scope
	else:
		keeper.global_position = placed.position
		print("[lookout] Vane at %s floor=%s nudged=%s (hint %s, scope %s)" % [
			placed.position, placed.floor, placed.nudged, near_scope, telescope])
	# Face seaward toward the scope / harbour (coin telescope yaw ~180)
	keeper.rotation_degrees.y = 185.0
	if rig:
		# Defer one frame: Skeleton3D global binds need the node in-tree with final xform.
		call_deferred("_pose_vane")
	_hook(world, "Vane Brackett", "lookout_keeper", keeper.global_position + Vector3(0, 0.95, 0), Vector3(0.8, 1.9, 0.8), LOOK_KEEPER, true)

func _pose_vane() -> void:
	if keeper:
		GHVaneRestPose.apply(keeper)
	_build_alistair(world)
	_sync()

func _figure(nm: String, at: Vector3, coat: Color, yaw: float) -> Node3D:
	var f := Node3D.new(); f.name = nm; add_child(f); f.global_position = at; f.rotation_degrees.y = yaw
	var body := CapsuleMesh.new(); body.radius = 0.23; body.height = 1.42
	_prim(f, body, Vector3(0, 0.71, 0), coat)
	var head := SphereMesh.new(); head.radius = 0.13; head.height = 0.26
	_prim(f, head, Vector3(0, 1.55, 0), Color("#e8dcc0"))
	return f

## Alistair Brackett behind the LAMPS & LANTERNS counter (placeholder figure, like Vane): faces the aisle.
func _build_alistair(world: Node3D) -> void:
	var mp := main.find_child("MarketPier", true, false) as Node3D
	var at := mp.to_global(MERCHANT_SPOT) if mp else MERCHANT_SPOT
	alistair = _figure("AlistairBrackett", at, Color("#3a2f3f"), 0.0)
	var scarf := BoxMesh.new(); scarf.size = Vector3(0.36, 0.08, 0.3)
	_prim(alistair, scarf, Vector3(0, 1.36, 0), Color("#6e2a22"))
	_hook(world, "Alistair Brackett", "lantern_merchant", at + Vector3(0, 0.9, 0), Vector3(0.8, 1.8, 0.8), LOOK_ALISTAIR, true)

## I.lookout_key: Popochiu inventory item "LookoutKey" (when the Popochiu player exists), else the dialogue flag
## has_lookout_key / journal lookout_key (headless 3D demo, tests).
func has_key() -> bool:
	if GHJournal.has_entry("lookout_key") or main.has_meta("has_lookout_key"): return true
	var r := _runner()
	if r != null and r.get("flags") is Dictionary and r.flags.has("has_lookout_key"): return true
	var inv := get_tree().root.get_node_or_null("I") if is_inside_tree() else null
	return inv != null and _popochiu_player() != null and inv.is_item_in_inventory("LookoutKey")

func _popochiu_player() -> Node:
	var c := get_tree().root.get_node_or_null("C") if is_inside_tree() else null
	return c.get("player") if c else null

func give_key() -> void:
	main.set_meta("has_lookout_key", true)
	var r := _runner()
	if r and r.has_method("set_flag"): r.set_flag("has_lookout_key")
	GHJournal.trigger("give:lookout_key")
	var inv := get_tree().root.get_node_or_null("I") if is_inside_tree() else null
	if inv and _popochiu_player() != null:
		var it = inv.get_item_instance("LookoutKey")
		if it: inv.add_item(it)

func gate_state() -> String:
	if gate_open: return "open"
	var m := has_message(); var k := has_key()
	return "both" if m and k else ("call" if m else ("key" if k else "none"))

func has_message() -> bool: return GHJournal.has_entry("wrong_number_lookout")

func _runner() -> Node:
	return main.get("dialogue") if main and "dialogue" in main else null

func unlocked() -> bool:
	var r := _runner()
	return (r != null and r.get("flags") is Dictionary and r.flags.has("lookout_unlocked")) or main.has_meta("lookout_unlocked") or GHJournal.has_entry("lookout_open")

## Progress already made (Vane met) keeps the chain down on reload; otherwise only Use with call + key drops it.
func _sync() -> void:
	if unlocked() and not gate_open: open_gate()

func open_gate() -> void:
	if gate_open: return
	gate_open = true
	(gate_body.get_child(0) as CollisionShape3D).disabled = true
	for n in chain.get_children():   # the chain drops into the weeds
		if n is Node3D: (n as Node3D).position.y = 0.05
	gate_opened.emit()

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
	if kind == "lantern_merchant": return LOOK_ALISTAIR
	if kind != "lookout_gate": return LOOK_KEEPER
	match gate_state():
		"open": return LOOK_GATE_OPEN
		"call": return GATE_CALL_ONLY
		"key": return GATE_KEY_ONLY
		"both": return GATE_BOTH_LOOK
	return LOOK_GATE

func _alistair() -> Array:
	var out := []
	var seq: Array = ALISTAIR_GLOOM
	if has_key(): seq = ALISTAIR_AFTER
	elif has_message():
		out.append("I tell him, into the lantern smoke: Percy Plume rang the pier box, looking for his brother.")
		seq = ALISTAIR_KEY
	for d in seq:
		alistair_line.emit(String(d.id))
		out.append("Alistair Brackett: \"%s\"" % d.text)
	if seq == ALISTAIR_KEY:
		give_key()
		out.append("He sets an old iron key on the counter, and doesn't look to see who takes it. I take it.")
	elif seq == ALISTAIR_GLOOM: out.append("He's talking to his lanterns. I've nothing to tell him.")
	return out

## Hotspots pick through walls at any range, so the errand checks the player is actually there (QA 17 Oct): no
## telling Vane from the beach 12 m below, no unlocking the chain from the pier.
const NEAR_M := {"lookout_gate": 4.0, "lantern_merchant": 4.0, "lookout_keeper": 5.0}
const TOO_FAR := {"lookout_gate": "The chained stairs are at the foot of the cliff, off Stair Alley. I'd have to go there.",
	"lantern_merchant": "Alistair's at his lantern stall on the Market pier. I'd have to go there to tell him anything.",
	"lookout_keeper": "Vane's up on the Lookout, a cliff above me. I'd have to climb to tell him anything."}

func near(kind: String) -> bool:
	if _player == null or not is_instance_valid(_player): return true
	var at: Vector3 = (keeper.global_position if kind == "lookout_keeper" else
		(alistair.global_position if kind == "lantern_merchant" else GATE_CENTRE))
	var d := _player.global_position - at
	return Vector2(d.x, d.z).length() <= float(NEAR_M[kind]) and absf(d.y) < 2.5

## Lines spoken for USE/TALK on the gate or the keeper. Talking to Vane with the message delivers it.
func interact(kind: String) -> Array:
	_sync()
	if NEAR_M.has(kind) and not near(kind): return [TOO_FAR[kind]]
	if kind == "lantern_merchant": return _alistair()
	if kind == "lookout_gate":
		match gate_state():
			"open": return ["The chain's down. The stairs creak just looking at them."]
			"call": return [GATE_CALL_ONLY]
			"key": return [GATE_KEY_ONLY]
			"both":
				open_gate()
				return [GATE_DROP]
		return [LOOK_GATE, GATE_UNION, "Not my business. Nobody's sent me up there."]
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

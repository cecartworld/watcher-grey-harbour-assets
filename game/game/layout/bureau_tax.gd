class_name GHBureauTax
extends Node
## PROPOSED (CEC 19 Nov, t302u / act-balance LOW). Bureau-Crab loiter tax on the apron that is already there.
## One free warning, then 1 Groten (LibraryState), same purse as the coin telescope.
## Walk off, sit the far beach bench, or hold today's permit, and nothing is taken.
## The Revenant is never charged. Act 1 is the warning only.
const LS := preload("res://game/library/library_state.gd")
const RADIUS := 2.4
const BENCH_R := 1.6
const WARN_S := 5.0
const CHARGE_S := 5.0
const COST := 1
## PROPOSED spoken lines. The crab's "Loitering tax, if you please" is the line from the 12 Nov note.
const WARN_ACT1 := "A Bureau-Crab coughs at a tourist, not at me. \"Loitering tax, if you please.\""
const WARN_ACT3 := "A Bureau-Crab taps my boot. \"Loitering tax, if you please, you'd best move or pay.\""
const IMMUNE := "A Bureau-Crab looks at the empty apron, puzzled, and walks off."
const CHARGE_LINE := "The crab takes one Groten and tucks a tiny notice into the sand."
const BROKE_LINE := "The crab holds out a claw. One Groten, kindly. My pockets have no opinion yet."
const PERMIT_BOUGHT := "\"Permit to Remain, Embarrassingly Close.\" One Groten. The crab stamps it for today."
const PERMIT_HELD := "The day permit is already stamped. The crab looks elsewhere."
const PERMIT_REFUSE := "A permit costs one Groten, kindly, when your pockets have opinions."
const PERMIT_LOOK := "A crab-sized card: Permit to Remain, Embarrassingly Close. One Groten, and only for today."

var world: Node3D
var _state: Dictionary = fresh_state()
var _layer := 0

static func fresh_state() -> Dictionary:
	return {"dwell": 0.0, "warned_stay": false, "charged_stay": false}

static func attach(w: Node3D) -> GHBureauTax:
	var m: Node3D = w.main
	if m.has_node("BureauTax"): return m.get_node("BureauTax")
	var n := GHBureauTax.new(); n.name = "BureauTax"; n.world = w
	m.add_child(n)
	n._build()
	return n

static func on_far_bench(pos: Vector3) -> bool:
	var b := GHLayoutV3.BENCH
	return Vector2(pos.x - b.x, pos.z - b.z).length() <= BENCH_R

static func in_apron(pos: Vector3, centre: Vector3) -> bool:
	return Vector2(pos.x - centre.x, pos.z - centre.z).length() <= RADIUS

static func has_permit() -> bool:
	return int(LS.flags().get("day_permit_day", -999)) == LS.day()

static func warned_today() -> bool:
	return int(LS.flags().get("loiter_warn_day", -999)) == LS.day()

static func _clear_stay(state: Dictionary) -> void:
	state.dwell = 0.0
	state.warned_stay = false
	state.charged_stay = false

## One event per call. state is mutated. took is Groten removed (never negative).
static func evaluate(state: Dictionary, pos: Vector3, centre: Vector3, dt: float, act: int, revenant: bool) -> Dictionary:
	if on_far_bench(pos):
		_clear_stay(state)
		return {"kind": "seated", "line": "", "took": 0}
	if has_permit():
		_clear_stay(state)
		return {"kind": "permit", "line": "", "took": 0}
	if not in_apron(pos, centre):
		_clear_stay(state)
		return {"kind": "clear", "line": "", "took": 0}
	state.dwell = float(state.dwell) + dt
	if revenant or act < 3:
		if act <= 1:
			if float(state.dwell) >= WARN_S and not bool(state.warned_stay):
				state.warned_stay = true
				return {"kind": "warn", "line": WARN_ACT1, "took": 0}
			return {"kind": "dwell", "line": "", "took": 0}
		if float(state.dwell) >= WARN_S and not bool(state.warned_stay):
			state.warned_stay = true
			return {"kind": "immune", "line": IMMUNE, "took": 0}
		return {"kind": "dwell", "line": "", "took": 0}
	if not warned_today():
		if float(state.dwell) >= WARN_S and not bool(state.warned_stay):
			state.warned_stay = true
			LS.flags()["loiter_warn_day"] = LS.day()
			return {"kind": "warn", "line": WARN_ACT3, "took": 0}
		return {"kind": "dwell", "line": "", "took": 0}
	if bool(state.charged_stay):
		return {"kind": "dwell", "line": "", "took": 0}
	var threshold := CHARGE_S if not bool(state.warned_stay) else WARN_S + CHARGE_S
	if float(state.dwell) < threshold:
		return {"kind": "dwell", "line": "", "took": 0}
	state.charged_stay = true
	if LS.groten() < COST:
		return {"kind": "broke", "line": BROKE_LINE, "took": 0}
	LS.add_groten(-COST)
	return {"kind": "charge", "line": CHARGE_LINE, "took": COST}

static func buy_permit() -> Dictionary:
	if has_permit(): return {"ok": true, "paid": 0, "line": PERMIT_HELD}
	if LS.groten() < COST: return {"ok": false, "paid": 0, "line": PERMIT_REFUSE}
	LS.add_groten(-COST)
	LS.flags()["day_permit_day"] = LS.day()
	return {"ok": true, "paid": COST, "line": PERMIT_BOUGHT}

func reset_stay() -> void:
	_state = fresh_state()

func step(dt: float) -> Dictionary:
	var pos := Vector3.ZERO
	var p = world.get("player") if world else null
	if p is Node3D: pos = (p as Node3D).global_position
	return evaluate(_state, pos, _centre(), dt, _act(), _revenant())

func interact(kind: String, verb: String) -> Array:
	if kind != "day_permit": return []
	if verb == "look": return [PERMIT_LOOK]
	if verb != "use": return []
	return [String(buy_permit().line)]

func _centre() -> Vector3:
	var b = world.main.get("bureau") if world and world.main else null
	return (b as Node3D).global_position if b is Node3D else GHLayoutV3.bureau_pos()

func _act() -> int:
	if world and bool(world.get("act3")): return 3
	var g := get_tree().root.get_node_or_null("Globals") if is_inside_tree() else null
	return int(g.act) if g and g.get("act") != null else 1

func _revenant() -> bool:
	return not (world and bool(world.get("act3")))

func _process(delta: float) -> void:
	var permit := get_node_or_null("Hook_day_permit") as CollisionObject3D
	if permit:
		permit.collision_layer = _layer if _act() >= 3 and not _revenant() else 0
	var r := step(delta)
	if String(r.get("line", "")) == "": return
	var c := get_tree().root.get_node_or_null("C")
	if c and c.get("player") and c.player.has_method("say"):
		c.player.say(String(r.line))

func _build() -> void:
	_layer = 1 << (world.HOTSPOT_LAYER - 1)
	var hs := GHHotspot.new()
	hs.setup("Day permit", Vector3.ZERO, Vector3(0.4, 0.3, 0.4), PERMIT_LOOK, "", false)
	hs.name = "Hook_day_permit"
	hs.collision_mask = 0
	hs.monitoring = false
	hs.collision_layer = _layer
	add_child(hs)
	hs.global_position = _centre() + Vector3(0.9, 0.4, 0.4)
	hs.set_meta("npc_id", "day_permit")
	hs.set_meta("npc_kind", "day_permit")
	hs.set_meta("handler", self)
	hs.set_meta("talkable", false)

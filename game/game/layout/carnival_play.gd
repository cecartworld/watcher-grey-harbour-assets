class_name GHCarnivalPlay
extends Node
## PROPOSED (CEC 19 Nov LOW). The Act 3 wheel stays where carnival_pier.gd already hides it.
## The ride copies the coin-telescope look: first story look free, then 1 Groten, lines only.
## No gondola camera, no character swap. The Revenant is a weight in the next seat.
## Stalls 2 and 3 take 1 Groten and hand back a prize line. Doors stay locked.
const LS := preload("res://game/library/library_state.gd")
const COST := 1
const FLAG_FREE := "ferris_first_look_used"
## Existing canon (P2.137 / DIALOGUE_LORE). Not a new line.
const WHEELMAN := "Hold your hats, ladies. Hold your ladies, gents."
## PROPOSED spoken lines.
const SQUEAK := "The seat squeaks at the top."
const YARD_ROOF := "From the top: a fenced yard on the lighthouse side of the Woods, and a pale flash that is not a roof."
const YARD_DISC := "The next seat takes a weight I cannot see. The journal keeps what that seat would have read: a round, too-smooth disc under the branches."
const FREE_LINE := "The first look from the top is on the house. One Groten would have covered the pair."
const PAID_LINE := "One Groten covers the pair. The wheelman takes it."
const REFUSE := "The wheelman smiles. One Groten, kindly, when your pockets have opinions."
const REVENANT_RIDE := "The wheel is not mine to buy. I am not the one in the seat."
const HIDDEN := "There is no wheel to ride yet."
const STRIKER := "The bell rings. A paper flag, salt-stiff. Nothing I was required to win."
const HOOPLA := "Three rings. One catches a cheap shell. The barker is already looking past me."
const GAG := "I can rattle the pointer. It shivers and settles. No prize."
const STALL_REFUSE := "The barker smiles. One Groten a turn, kindly, when your pockets have opinions."
const REVENANT_HOOP := "The rings are not mine to throw."
const LOOK_WHEEL := "A copper wheel, patinated, eight gondolas. It turns. The nearest seat is empty, and the one beside it looks empty too."
const LOOK_STRIKER := "High Striker. A bell, a puck, a paper flag."
const LOOK_HOOPLA := "Hoopla. Three rings, and bottles that do not need to be won."

var world: Node3D
var pier: GHCarnivalPier
var _hotspots: Array[GHHotspot] = []

static func attach(w: Node3D) -> GHCarnivalPlay:
	var m: Node3D = w.main
	if m.has_node("CarnivalPlay"): return m.get_node("CarnivalPlay")
	var pier := m.get_node_or_null("CarnivalPier") as GHCarnivalPier
	if pier == null: return null
	var n := GHCarnivalPlay.new(); n.name = "CarnivalPlay"; n.world = w; n.pier = pier
	m.add_child(n)
	n._build()
	return n

func _watcher() -> bool:
	return world != null and bool(world.get("act3"))

func _up() -> bool:
	return pier != null and pier.active

func ride() -> Dictionary:
	if not _watcher():
		return {"ok": false, "free": false, "took": 0, "lines": [REVENANT_RIDE]}
	if not _up():
		return {"ok": false, "free": false, "took": 0, "lines": [HIDDEN]}
	var free := not bool(LS.flags().get(FLAG_FREE, false))
	if free:
		LS.flags()[FLAG_FREE] = true
		GHJournal.trigger("ferris:yard_roof", false)
		GHJournal.trigger("ferris:yard_disc", false)
		return {"ok": true, "free": true, "took": 0, "lines": [FREE_LINE, WHEELMAN, SQUEAK, YARD_ROOF, YARD_DISC]}
	if LS.groten() < COST:
		return {"ok": false, "free": false, "took": 0, "lines": [REFUSE]}
	LS.add_groten(-COST)
	return {"ok": true, "free": false, "took": COST, "lines": [PAID_LINE, WHEELMAN, SQUEAK]}

func play_stall(id: String, revenant: bool) -> Dictionary:
	if revenant:
		if id == "carnival_slot_2":
			return {"ok": true, "took": 0, "line": GAG}
		return {"ok": false, "took": 0, "line": REVENANT_HOOP}
	if LS.groten() < COST:
		return {"ok": false, "took": 0, "line": STALL_REFUSE}
	LS.add_groten(-COST)
	return {"ok": true, "took": COST, "line": STRIKER if id == "carnival_slot_2" else HOOPLA}

func interact(kind: String, verb: String) -> Array:
	if kind == "ferris_ride":
		if verb == "look": return [LOOK_WHEEL]
		if verb != "use": return []
		var lines: Array = ride().lines
		return lines
	if kind in ["carnival_slot_2", "carnival_slot_3"]:
		if verb == "look": return [LOOK_STRIKER if kind == "carnival_slot_2" else LOOK_HOOPLA]
		if verb != "use": return []
		return [String(play_stall(kind, not _watcher()).line)]
	return []

func sync_hotspots() -> void:
	var layer := 0
	if _up(): layer = 1 << (int(world.HOTSPOT_LAYER) - 1)
	for hs in _hotspots:
		hs.collision_layer = layer

func _process(_d: float) -> void:
	sync_hotspots()

func _build() -> void:
	var ride_hs := _hook(pier, "Ferris wheel", "ferris_ride", Vector3(GHCarnivalPier.WHEEL_C.x, 1.2, GHCarnivalPier.WHEEL_C.z + 2.0), LOOK_WHEEL)
	_hotspots.append(ride_hs)
	for s in pier.slots:
		var id := String(s.id)
		if id != "carnival_slot_2" and id != "carnival_slot_3": continue
		var look := LOOK_STRIKER if id == "carnival_slot_2" else LOOK_HOOPLA
		var hs := _hook(s.marker, "High Striker" if id == "carnival_slot_2" else "Hoopla", id, Vector3.ZERO, look)
		_hotspots.append(hs)
	sync_hotspots()

func _hook(parent: Node3D, label: String, kind: String, pos: Vector3, look: String) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(label, pos, Vector3(0.9, 1.4, 0.9), look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_mask = 0
	hs.monitoring = false
	hs.collision_layer = 0
	parent.add_child(hs)
	hs.set_meta("npc_id", kind)
	hs.set_meta("npc_kind", kind)
	hs.set_meta("handler", self)
	hs.set_meta("talkable", false)
	return hs

class_name GHCarnivalPlay
extends Node
## PROPOSED (CEC 19 Nov). The Act 3 ride is the Pier 4 wheel, not the MiddlePier one.
## First look from Pier4_FerrisTop_Camera is free; later looks cost 1 Groten.
## The camera looks at B1, the forest west of the Lookout. No saucer. No stall prizes.
## The Revenant is a weight in the next seat, not a second playable character.
const LS := preload("res://game/library/library_state.gd")
const COST := 1
const FLAG_FREE := "ferris_first_look_used"
## West of the Lookout telescope (x -9), inside GHLookoutForest's belt (x -22..16, z 53.8..64.5).
const B1_FOREST := Vector3(-18.0, 14.0, 59.0)
## Existing canon (P2.137 / DIALOGUE_LORE). Not a new line.
const WHEELMAN := "Hold your hats, ladies. Hold your ladies, gents."
## PROPOSED spoken lines.
const SQUEAK := "The seat squeaks at the top."
const B1_LINE := "From the top: the forest west of the Lookout. The pines there do not read the same from the ground."
const UNSEEN := "The next seat takes a weight I cannot see. He does not name the trees."
const FREE_LINE := "The first look from the top is on the house. One Groten would have covered the pair."
const PAID_LINE := "One Groten covers the pair. The wheelman takes it."
const REFUSE := "The wheelman smiles. One Groten, kindly, when your pockets have opinions."
const REVENANT_RIDE := "The wheel is not mine to buy. I am not the one in the seat."
const HIDDEN := "There is no wheel to ride yet."
const LOOK_WHEEL := "The Pier 4 wheel, copper and tall. The nearest seat is empty, and the one beside it looks empty too."

var world: Node3D
var _hotspots: Array[GHHotspot] = []

static func attach(w: Node3D) -> GHCarnivalPlay:
	var m: Node3D = w.main
	if m.has_node("CarnivalPlay"): return m.get_node("CarnivalPlay")
	var n := GHCarnivalPlay.new(); n.name = "CarnivalPlay"; n.world = w
	m.add_child(n)
	n._build()
	return n

func _watcher() -> bool:
	return world != null and bool(world.get("act3"))

func _ferris() -> Node3D:
	return world.main.find_child("Pier4Ferris", true, false) as Node3D if world and world.main else null

func _top_cam() -> Marker3D:
	var ferris := _ferris()
	return ferris.get_node_or_null("Pier4_FerrisTop_Camera") as Marker3D if ferris else null

func _up() -> bool:
	return _ferris() != null and _top_cam() != null and _ferris().visible

func ride() -> Dictionary:
	if not _watcher():
		return {"ok": false, "free": false, "took": 0, "lines": [REVENANT_RIDE], "eye": Vector3.ZERO, "target": Vector3.ZERO}
	var cam := _top_cam()
	if not _up() or cam == null:
		return {"ok": false, "free": false, "took": 0, "lines": [HIDDEN], "eye": Vector3.ZERO, "target": Vector3.ZERO}
	var free := not bool(LS.flags().get(FLAG_FREE, false))
	if free:
		LS.flags()[FLAG_FREE] = true
		GHJournal.trigger("ferris:b1_forest", false)
		GHJournal.trigger("ferris:unseen_seat", false)
		await _show_top(cam)
		return {"ok": true, "free": true, "took": 0, "lines": [FREE_LINE, WHEELMAN, SQUEAK, B1_LINE, UNSEEN], "eye": cam.global_position, "target": B1_FOREST}
	if LS.groten() < COST:
		return {"ok": false, "free": false, "took": 0, "lines": [REFUSE], "eye": cam.global_position, "target": B1_FOREST}
	LS.add_groten(-COST)
	await _show_top(cam)
	return {"ok": true, "free": false, "took": COST, "lines": [PAID_LINE, WHEELMAN, SQUEAK], "eye": cam.global_position, "target": B1_FOREST}

func interact(kind: String, verb: String) -> Array:
	if kind != "ferris_ride": return []
	if verb == "look": return [LOOK_WHEEL]
	if verb != "use": return []
	var lines: Array = (await ride()).lines
	return lines

func sync_hotspots() -> void:
	var layer := 0
	if _watcher() and _up(): layer = 1 << (int(world.HOTSPOT_LAYER) - 1)
	for hs in _hotspots:
		hs.collision_layer = layer

func _process(_d: float) -> void:
	sync_hotspots()

func _show_top(cam: Node3D) -> void:
	if world == null or not world.has_method("set_camera"): return
	var world_cam: Camera3D = world.get("cam")
	if world_cam == null: return
	var saved := [world_cam.global_transform, world_cam.fov, world.get("_pinned"), world.get("_cam_xf")]
	world.set_camera(cam.global_position, B1_FOREST, 28.0)
	var limit := 0.45 / maxf(GHLens.time_scale, 0.01)
	var t := 0.0
	while t < limit:
		await get_tree().process_frame
		t += get_process_delta_time()
	world_cam.fov = saved[1]
	world.set("_cam_xf", saved[3])
	world.set("_pinned", saved[2])
	world_cam.global_transform = saved[0]

func _build() -> void:
	var ferris := _ferris()
	if ferris == null: return
	var step := GHPier4Ferris.HUB + Vector3(0.0, -9.6, 3.2)
	_hotspots.append(_hook(ferris, "Ferris wheel", "ferris_ride", step, LOOK_WHEEL))
	sync_hotspots()

func _hook(parent: Node3D, label: String, kind: String, pos: Vector3, look: String) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(label, pos, Vector3(1.4, 1.6, 1.4), look, "", false)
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

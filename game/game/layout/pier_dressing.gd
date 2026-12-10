class_name GHPierDressing
extends Node3D
## Art-only dressing for PUZZLES Piers 1, 2, 4 and the Pier 5 slipway.
## Looks up Brautigan's Marker3D anchors under GHPierShells at runtime and parents
## props to those markers. Pier 3, the Lookout, wildlife_dressing.gd, and the baked
## landscape are not touched. No hotspots, dialogue, flags, or puzzle logic.
## Meshes are only files already under res://assets/. Missing shortlist rows use the
## in-game stand-in from the 12 Nov 2026 inventory, or the anchor is left empty.
## Disable with GH_PIER_DRESSING=0.
##
## TODO: dockworker talk bubbles. GHPolyforkPathFollow can show one reversed line when
## two walkers meet. These copies do not meet anyone and carry no line. No new dialogue.

const DRESS := "res://assets/props/dressing/"
const PF := "res://assets/props/polyfork/"
const PFX := "res://assets/props/polyfork_extras/"
const WILD := "res://assets/props/polyfork_wildlife/"
const CART := "res://assets/kenney/fantasy-town/cart.glb"
const WATER_Y := -1.95
const WALK_CLEAR := 0.72

const WALKER_FILES := {
	"fisherman_waders": PFX + "fisherman-in-waders-6dc25e.glb",
	"cove_trader": PFX + "cove-trader-0f94a6.glb",
	"hanga_roa": PFX + "hanga-roa-fisherman-e56812.glb",
	"lake_angler": PFX + "lake-angler-1c4740.glb",
}

var holders: Array[Node3D] = []
var empty := {}          # "pier:Anchor" -> why it was left empty
var ride_keep := {}      # Pier 4 marker names the dressing must not cover
var skipped: Array = []
var intrusions: Array = []
var used_files: Array = []
var tagged := {}         # slot name -> NodePath of an existing hull
var draw_calls := 0

var _main: Node3D
var _holders_by := {}
var _parts := {}
var _bobs: Array[Node3D] = []
var _tints := {}
var _walk_helper: GHPolyforkExtras
var _queue: Array = []
var _bob_t := 0.0
var _tag_tries := 0
var _tags_done := false
var _row_searched := false


static func enabled() -> bool:
	return OS.get_environment("GH_PIER_DRESSING") != "0"


static func apply(main: Node3D) -> Node3D:
	if main == null or not enabled():
		return null
	var existing := main.get_node_or_null("PierDressing") as GHPierDressing
	if existing:
		existing._tag_existing(main)
		return existing
	if main.get_node_or_null("PierShells") == null:
		return null
	var layer := GHPierDressing.new()
	layer.name = "PierDressing"
	layer._main = main
	main.add_child(layer)
	layer._build()
	return layer


func _process(dt: float) -> void:
	_bob_t += dt
	for bob in _bobs:
		if not is_instance_valid(bob):
			continue
		var base: float = bob.get_meta("bob_y")
		var phase: float = bob.get_meta("bob_phase")
		bob.position.y = base + sin(_bob_t * 1.15 + phase) * 0.065
	if not _tags_done:
		_tag_tries += 1
		_tags_done = _tag_existing(_main) or _tag_tries > 180


func _build() -> void:
	_pier1()
	_pier2()
	_pier4()
	_pier5()
	_flush_batches()
	_audit()
	if _walk_helper:
		_walk_helper.free()
		_walk_helper = null
	set_meta("draw_calls", draw_calls)
	_tag_existing(_main)


# ---------------------------------------------------------------- pier moods
func _pier1() -> void:
	# Arrivals and messages. Cool wet timber, paper, tar-brown rope. Not a cargo yard.
	_empty(1, "Booth", "hotspot; the live dial-out booth stays on Pier 3")
	_empty(1, "MoonPhone", "hotspot; no separate phone mesh besides the live booth")
	_empty(1, "HaltHatchProposed", "hotspot; the live Halt hatch stays on PierMain")
	_empty(1, "Tender", "the ferry tender hull is Pier1_BoatSlot_A; no second boat")
	_empty(1, "NewspaperBox", "a Times box is already on the Building pier approach")
	_prop(1, "FerryStage", DRESS + "polyfork/dock-platform-section-b36e7c.glb", {
		"h": 0.48, "yaw": "along", "yaw_add": 90.0, "mode": "water", "kind": "water", "shifts": [-0.85, 0.85],
	})
	_prop(1, "CoffeeBench", DRESS + "ph_painted_wooden_bench.glb", {"h": 0.85, "yaw": "along", "yaw_add": 90.0, "mode": "rail"})
	_prop(1, "SteamRacer", DRESS + "polyfork/hitching-rail-run-fc2f66.glb", {"h": 0.95, "yaw": "along", "yaw_add": 90.0, "mode": "rail"})
	_prop(1, "SteamRacer", DRESS + "coiled_rope.glb", {"h": 0.22, "yaw": "along", "mode": "rail", "shifts": [0.85]})
	# Platform barrow is MISSING. Ungraded Kenney cart, flattened to the murky palette.
	_prop(1, "PlatformBarrow", CART, {
		"h": 0.72, "yaw": "along", "mode": "rail", "tint": Color(0.36, 0.32, 0.27, 1),
	})
	# Rope ladder is MISSING. Wooden ladder stands in, leaned off the walk.
	_prop(1, "End", DRESS + "ph_wooden_ladder_02.glb", {
		"h": 2.3, "yaw": "along", "mode": "rail", "tilt": Vector3(-8, 0, 16),
	})
	_prop(1, "End", DRESS + "coiled_rope.glb", {"h": 0.2, "yaw": 18.0, "mode": "rail", "shifts": [0.75]})
	_prop(1, "DockLantern", PF + "seafront-lamp-post-28bada.glb", {"h": 3.7, "mode": "stay"})
	_prop(1, "MooringBollard", PF + "mooring-bollard-2d4bc9.glb", {"h": 0.64, "mode": "stay"})
	_prop(1, "Lifebuoy", PF + "lifebuoy-on-a-post-57421b.glb", {"h": 1.5, "mode": "stay"})
	# Sailboat tender is not under res://assets. Plain large rowboat; k_mast-ropes reads as a cross.
	_boat(1, "Pier1_BoatSlot_A", [
		{"path": DRESS + "k_boat-row-large.glb", "h": 0.85},
	])
	_oil_lights(1, "DockLantern", 2.9)
	_boat(1, "Pier1_BoatSlot_B", [{"path": DRESS + "k_boat-row-small.glb", "h": 0.62}])
	_walker(1, "Pier1_Dockworker_A", "fisherman_waders")
	_walker(1, "Pier1_Dockworker_B", "cove_trader")


func _pier2() -> void:
	# Work. Hessian, iron, wet plank. No carnival colour. q_small_ship is not instanced again.
	_empty(2, "Pier2_BoatSlot_A", "existing q_small_ship_sailed is tagged as slot A; not duplicated")
	_empty(2, "FinkmanSpectacles", "hotspot; no spectacles mesh")
	_empty(2, "CellarHatch", "hotspot; a hatch mesh would read as an entrance")
	_empty(2, "GoodsShed", "MISSING goods-shed / dock-warehouse; no in-game stand-in")
	_empty(2, "CargoCrane", "MISSING dock-cargo-crane; no in-game stand-in")
	_empty(2, "TourSloop", "the tour hull is the sloop on Pier2_BoatSlot_B; no second sloop")
	_empty(2, "NewspaperBox", "a Times box is already on the Middle pier approach")
	_prop(2, "CrateStack", PFX + "cargo-crate-9afc44.glb", {
		"h": 0.55, "yaw": "along", "mode": "rail", "shifts": [-0.55, 0.55], "stack_n": 2, "stack_h": 0.52,
	})
	_prop(2, "CrateStack", DRESS + "ph_wooden_crate_02.glb", {
		"h": 0.5, "yaw": 24.0, "mode": "rail", "shifts": [1.2], "stack_n": 2, "stack_h": 0.48,
	})
	_prop(2, "CrateStack", CART, {
		"h": 0.72, "yaw": "along", "mode": "rail", "shifts": [-1.55], "tint": Color(0.36, 0.32, 0.27, 1),
	})
	_prop(2, "CrateStack", DRESS + "ph_wooden_ladder_02.glb", {
		"h": 2.15, "yaw": "along", "mode": "rail", "shifts": [1.85], "tilt": Vector3(0, 0, 18),
	})
	_prop(2, "NetPiles", PF + "net-pile-0bd489.glb", {
		"h": 0.58, "yaw": "along", "yaw_add": 90.0, "mode": "rail", "shifts": [-0.7, 0.85],
	})
	_prop(2, "NetPiles", PF + "lobster-pot-stack-d870f0.glb", {"h": 0.82, "yaw": -8.0, "mode": "rail", "shifts": [1.2]})
	_prop(2, "HumanfishBucket", DRESS + "ph_wooden_bucket_01.glb", {"h": 0.36, "mode": "rail"})
	_prop(2, "Fishermen", DRESS + "k_tool-paddle.glb", {
		"h": 1.45, "yaw": "along", "mode": "rail", "tilt": Vector3(0, 0, 70),
	})
	_prop(2, "Fishermen", DRESS + "coiled_rope.glb", {"h": 0.2, "mode": "rail", "shifts": [0.55]})
	_prop(2, "DockLantern", PF + "seafront-lamp-post-28bada.glb", {"h": 3.7, "mode": "stay"})
	_oil_lights(2, "DockLantern", 2.9)
	_prop(2, "MooringBollard", PF + "mooring-bollard-2d4bc9.glb", {"h": 0.64, "mode": "stay"})
	_prop(2, "Lifebuoy", PF + "lifebuoy-on-a-post-57421b.glb", {"h": 1.5, "mode": "stay"})
	# Grappling hook is MISSING and has no stand-in. Sloop sits further off the rail than the slot.
	_boat(2, "Pier2_BoatSlot_B", [
		{"path": PF + "pirate-sloop-d8ead0.glb", "h": 4.4, "lift": -0.2},
	], {"mode": "out"})
	_walker(2, "Pier2_Dockworker_A", "hanga_roa")
	_walker(2, "Pier2_Dockworker_B", "fisherman_waders")


func _pier4() -> void:
	# Leisure by day, a thin lantern line for the night. Lighter than Pier 2. No Ferris.
	# The live wheel is the Pier 4 T-head. These markers stay clear; nothing is parented onto them.
	_ride_keep("FerrisSlot")
	_ride_keep("TicketBooth")
	_empty(4, "PromenadeShelter", "MISSING promenade-shelter; no in-game stand-in")
	_empty(4, "BarrelOrgan", "MISSING barrel-organ-cart; no in-game stand-in")
	_empty(4, "Minstrels", "no minstrel mesh; the organ cart is missing")
	_empty(4, "EvidencePolaroid", "hotspot; no Polaroid mesh")
	_empty(4, "NellMotor", "no night-motor mesh")
	_prop(4, "PromenadeBench", DRESS + "ph_painted_wooden_bench.glb", {"h": 0.85, "yaw": "along", "yaw_add": 90.0, "mode": "rail"})
	_prop(4, "NightLanternLine", DRESS + "polyfork/hooded-lantern-b60021.glb", {
		"h": 0.42, "mode": "boat_rail", "lift": 1.35, "shifts": [-6.0, -3.2, -0.4, 2.2],
	})
	_oil_lights(4, "NightLanternLine", 1.7, {"mode": "boat_rail", "shifts": [-6.0, -3.2, -0.4, 2.2]})
	# Stork is MISSING a satchel. Pigeon is the in-game perch stand-in.
	_prop(4, "StorkLanding", WILD + "pigeon-base.glb", {
		"h": 0.34, "longest": true, "yaw": 25.0, "mode": "rail",
	})
	_prop(4, "NewspaperBox", PFX + "newspaper-box-3f2c0e.glb", {"h": 1.05, "yaw": -90.0, "mode": "stay"})
	_prop(4, "DockLantern", PF + "seafront-lamp-post-28bada.glb", {"h": 3.7, "mode": "stay"})
	_oil_lights(4, "DockLantern", 2.9)
	_prop(4, "MooringBollard", PF + "mooring-bollard-2d4bc9.glb", {"h": 0.64, "mode": "stay"})
	_prop(4, "Lifebuoy", PF + "lifebuoy-on-a-post-57421b.glb", {"h": 1.5, "mode": "stay"})
	_prop(4, "Fishermen", DRESS + "coiled_rope.glb", {"h": 0.2, "mode": "rail"})
	# Preferred period hulls are MISSING. Kenney rowboats are the stand-ins.
	_boat(4, "Pier4_BoatSlot_A", [{"path": DRESS + "k_boat-row-small.glb", "h": 0.62}])
	_boat(4, "Pier4_BoatSlot_B", [
		{"path": DRESS + "k_boat-row-large.glb", "h": 0.85},
	])
	_walker(4, "Pier4_Dockworker_A", "lake_angler")
	_walker(4, "Pier4_Dockworker_B", "fisherman_waders")


func _pier5() -> void:
	# Craft and departure. Damp slip, weed at the waterline, nets off the launch path.
	_empty(5, "Pier5_BoatSlot_A", "baked PF_Rowboat_Boathouse is kept and tagged; not replaced")
	_empty(5, "Slipway", "canoe / row launch path stays clear")
	_empty(5, "CanoeLaunch", "launch path stays clear")
	_empty(5, "BoatShed", "MISSING boat-shed / open woodshed; no in-game stand-in")
	_empty(5, "Dinghy", "MISSING rowing-dinghy; Rowboat and Pier5_BoatSlot_B already use the Kenney hulls")
	_boat(5, "Rowboat", [{"path": DRESS + "k_boat-row-small.glb", "h": 0.58}], {"mode": "out", "along": 1.5})
	_boat(5, "Pier5_BoatSlot_B", [
		{"path": DRESS + "k_boat-row-large.glb", "h": 0.85},
	])
	# No kelp GLB. Anemones, urchins, shells and a net pile are the waterline stand-in.
	# Ghost-net drape is MISSING; the net pile stands in. Drying rack is not in res://assets.
	_prop(5, "KelpPiles", WILD + "sea-anemone-base.glb", {
		"h": 0.30, "longest": true, "kind": "kelp", "mode": "stay", "side_j": 0.2,
		"shifts": [-0.5, -0.15, 0.2, 0.55, 0.9], "tint": Color(0.26, 0.33, 0.25, 1),
	})
	_prop(5, "KelpPiles", DRESS + "polyfork/shell-scatter-6d36b7.glb", {
		"h": 0.42, "longest": true, "kind": "kelp", "mode": "stay", "lift": 0.2,
		"shifts": [-0.25, 0.45], "yaw": 30.0,
	})
	_prop(5, "KelpPiles", DRESS + "polyfork/blue-linckia-starfish-e07dd3.glb", {
		"h": 0.2, "longest": true, "kind": "kelp", "mode": "stay", "lift": 0.28,
		"shifts": [0.1, 0.7], "tint": Color(0.32, 0.34, 0.30, 1),
	})
	_prop(5, "KelpPiles", PF + "net-pile-0bd489.glb", {"h": 0.55, "yaw": "along", "yaw_add": 90.0, "mode": "stay", "shifts": [0.15]})
	_prop(5, "KelpPiles", PF + "lobster-pot-stack-d870f0.glb", {"h": 0.72, "mode": "stay", "shifts": [-0.75]})
	_prop(5, "KelpPiles", DRESS + "lobster_pot.glb", {"h": 0.36, "mode": "stay", "shifts": [1.0, 1.35]})
	_prop(5, "BarnacledBeams", WILD + "sea-urchin-base.glb", {
		"h": 0.16, "longest": true, "kind": "kelp", "mode": "rail", "lift": 0.45, "side_j": 0.16,
		"shifts": [-0.55, -0.2, 0.15, 0.5, 0.85, 1.15], "tint": Color(0.43, 0.41, 0.37, 1),
	})
	_prop(5, "BarnacledBeams", WILD + "sea-anemone-base.glb", {
		"h": 0.24, "longest": true, "kind": "kelp", "mode": "rail", "lift": 0.15,
		"shifts": [-0.35, 0.3, 0.8], "tint": Color(0.24, 0.31, 0.24, 1),
	})
	# Rustic ladder is MISSING. The wooden ladder leans beside the piles, off the slip.
	_prop(5, "BarnacledBeams", DRESS + "ph_wooden_ladder_02.glb", {
		"h": 2.1, "yaw": "along", "mode": "rail", "tilt": Vector3(-14, 0, 8), "shifts": [1.6],
	})
	_prop(5, "TideLineBottle", DRESS + "q_prop_bottle.glb", {
		"h": 0.26, "yaw": 35.0, "mode": "stay", "kind": "kelp", "lift": 1.2, "tilt": Vector3(0, 0, 78),
	})
	_prop(5, "Fishermen", DRESS + "k_tool-paddle.glb", {
		"h": 1.4, "yaw": "along", "mode": "rail", "tilt": Vector3(0, 0, 68),
	})
	_prop(5, "Fishermen", DRESS + "coiled_rope.glb", {"h": 0.2, "mode": "rail", "shifts": [0.5]})
	_prop(5, "Fishermen", DRESS + "ph_wooden_bucket_01.glb", {"h": 0.36, "mode": "rail", "shifts": [-0.5]})
	_prop(5, "Fishermen", DRESS + "q_barrel.glb", {"h": 0.78, "mode": "rail", "shifts": [1.05]})
	_prop(5, "NewspaperBox", PFX + "newspaper-box-3f2c0e.glb", {"h": 1.05, "yaw": 90.0, "mode": "stay"})
	_prop(5, "DockLantern", DRESS + "polyfork/hooded-lantern-b60021.glb", {"h": 0.42, "mode": "stay", "lift": 1.55})
	_oil_lights(5, "DockLantern", 1.85)
	_prop(5, "MooringBollard", PF + "mooring-bollard-2d4bc9.glb", {"h": 0.64, "mode": "stay"})
	_prop(5, "Lifebuoy", PF + "lifebuoy-on-a-post-57421b.glb", {"h": 1.5, "mode": "stay"})
	_walker(5, "Pier5_Dockworker_A", "fisherman_waders")
	_walker(5, "Pier5_Dockworker_B", "hanga_roa")


# ---------------------------------------------------------------- placement
const OIL := Color(1.0, 0.64, 0.30)

## Dim amber pool at a lantern. Shadows stay off. Does not touch the world environment or the sun.
func _oil_lights(pier: int, anchor: String, height: float, o: Dictionary = {}) -> void:
	var marker := _marker(pier, anchor)
	if marker == null:
		return
	var holder := _holder(pier, anchor, marker)
	var shifts: Array = o.get("shifts", [0.0])
	var mode := String(o.get("mode", "stay"))
	for shift in shifts:
		var world := _world_at(pier, marker, mode, float(shift), 0.0)
		world.y = height
		if _blocks_ride(pier, anchor, world):
			continue
		var lamp := OmniLight3D.new()
		lamp.name = "OilLight_%d_%d" % [pier, holder.get_child_count()]
		lamp.position = world - marker.global_position
		lamp.light_color = OIL
		lamp.light_energy = 0.85
		lamp.omni_range = 4.4
		lamp.omni_attenuation = 1.8
		lamp.shadow_enabled = false
		holder.add_child(lamp)


func _empty(pier: int, anchor: String, why: String) -> void:
	empty["%d:%s" % [pier, anchor]] = why


func _ride_keep(anchor: String) -> void:
	ride_keep[anchor] = true


## T-head apron plus the stem centreline that walks onto it. The wheel stands on that apron.
static func in_pier4_ride(p: Vector3) -> bool:
	var on_apron := p.x >= GHPierShells.PIER4_THEAD_X0 - 0.2 and p.x <= GHPierShells.PIER4_THEAD_X1 + 0.2
	on_apron = on_apron and p.z <= GHPierShells.PIER4_THEAD_Z1 + 0.15 and p.z >= GHPierShells.PIER4_THEAD_Z0 - 0.5
	if on_apron:
		return true
	return absf(p.x - GHPierShells.PIER4_X) < 0.75 and p.z <= -0.2 and p.z >= GHPierShells.PIER4_THEAD_Z1


func _prop(pier: int, anchor: String, path: String, o: Dictionary = {}) -> void:
	var info := _mesh_info(path)
	if not bool(info.get("ok", false)):
		skipped.append({"anchor": "%d:%s" % [pier, anchor], "file": path, "why": "missing mesh"})
		return
	var marker := _marker(pier, anchor)
	if marker == null:
		skipped.append({"anchor": "%d:%s" % [pier, anchor], "why": "no marker"})
		return
	var holder := _holder(pier, anchor, marker)
	var mode := String(o.get("mode", "stay"))
	var kind := String(o.get("kind", "deck"))
	var shifts: Array = o.get("shifts", [0.0])
	var yaw := _resolve_yaw(pier, o.get("yaw", 0.0)) + float(o.get("yaw_add", 0.0))
	var hgt := float(o.get("h", 1.0))
	var tilt: Vector3 = o.get("tilt", Vector3.ZERO)
	var lift := float(o.get("lift", 0.0))
	var longest := bool(o.get("longest", false))
	var side_j := float(o.get("side_j", 0.0))
	var stack_n := maxi(int(o.get("stack_n", 1)), 1)
	var stack_h := float(o.get("stack_h", 0.0))
	var tint: Color = o.get("tint", Color(0, 0, 0, 0))
	var xfs: Array = []
	var bi := 0
	for shift in shifts:
		for si in stack_n:
			var side_m := 0.0
			if side_j != 0.0:
				side_m = side_j if bi % 2 == 0 else -side_j
			var world := _world_at(pier, marker, mode, float(shift), side_m)
			world.y = _surface_y(world, kind) + lift + float(si) * stack_h
			_note_clearance(pier, anchor, world, kind)
			if _blocks_ride(pier, anchor, world):
				continue
			var local := world - marker.global_position
			xfs.append(_fit(info, hgt, yaw, tilt, local, longest))
			bi += 1
	_queue_mm(holder, path, xfs, tint)


func _boat(pier: int, anchor: String, parts: Array, o: Dictionary = {}) -> void:
	var marker := _marker(pier, anchor)
	if marker == null:
		skipped.append({"anchor": "%d:%s" % [pier, anchor], "why": "no marker"})
		return
	var world := _world_at(pier, marker, String(o.get("mode", "stay")), float(o.get("along", 0.0)), float(o.get("side", 0.0)))
	world.y = WATER_Y + float(o.get("sink", 0.0))
	if _blocks_ride(pier, anchor, world):
		return
	_note_clearance(pier, anchor, world, "boat")
	var holder := _holder(pier, anchor, marker)
	var bob := Node3D.new()
	bob.name = "Bob"
	bob.position = world - marker.global_position
	bob.set_meta("bob", true)
	bob.set_meta("bob_y", bob.position.y)
	bob.set_meta("bob_phase", float(absi(hash("%d:%s" % [pier, anchor])) % 100) / 14.0)
	holder.add_child(bob)
	_bobs.append(bob)
	var yaw := _boat_yaw(pier) + float(o.get("yaw_add", 0.0))
	for part in parts:
		var path := String(part.path)
		var info := _mesh_info(path)
		if not bool(info.get("ok", false)):
			skipped.append({"anchor": "%d:%s" % [pier, anchor], "file": path, "why": "missing mesh"})
			continue
		var local := Vector3(0.0, float(part.get("lift", 0.0)), 0.0)
		var xf := _fit(info, float(part.h), yaw + float(part.get("yaw_add", 0.0)), Vector3.ZERO, local, false)
		_put_mm(bob, path, [xf], Color(0, 0, 0, 0))


func _walker(pier: int, anchor: String, id: String) -> void:
	var marker := _marker(pier, anchor)
	if marker == null:
		skipped.append({"anchor": "%d:%s" % [pier, anchor], "why": "no marker"})
		return
	var path := String(WALKER_FILES[id])
	var ps := load(path) as PackedScene
	if ps == null:
		skipped.append({"anchor": "%d:%s" % [pier, anchor], "file": path, "why": "missing mesh"})
		return
	var model := ps.instantiate() as Node3D
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh:
			GHPropDressing._vc_albedo(mi.mesh)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for col in model.find_children("*", "CollisionObject3D", true, false):
		col.free()
	var ab := _aabb_of(model)
	var fit := 1.0
	if ab.size.y < 1.35 or ab.size.y > 2.15:
		fit = 1.72 / maxf(ab.size.y, 0.001)
	model.scale = Vector3.ONE * fit
	model.position = Vector3(-ab.get_center().x, -ab.position.y, -ab.get_center().z) * fit
	if _walk_helper == null:
		_walk_helper = GHPolyforkExtras.new()
		_walk_helper._donor = _walk_helper._donor_walk()
	var holder := _holder(pier, anchor, marker)
	holder.set_meta("walker_id", id)
	var follower := GHPolyforkPathFollow.new()
	follower.name = "Walker"
	holder.add_child(follower)
	follower.add_child(model)
	follower.model = model
	follower._foot_y = model.position.y
	follower.anim = _walk_helper._bind_walk(model)
	follower.walk_tracks = _walk_helper._enabled_tracks(follower.anim)
	var frame := _frame(pier)
	var along: Vector3 = frame.along
	var side: Vector3 = frame.side
	var signed := _signed_dist(pier, marker.global_position)
	var sign := signf(signed) if absf(signed) > 0.05 else _boat_sign(pier)
	var shift := side * (1.35 * sign - signed)
	var p0 := marker.global_position + shift - along * 0.48
	var p1 := marker.global_position + shift + along * 0.48
	p0.y = _deck_y(p0, marker)
	p1.y = _deck_y(p1, marker)
	for p in [p0, p1]:
		if absf(_signed_dist(pier, p)) < 0.85:
			intrusions.append("walker %d:%s" % [pier, anchor])
		_blocks_ride(pier, anchor, p)
	# Empty murmur: no talk bubble, no new dialogue. See the TODO on this script.
	follower.setup(PackedVector3Array([p0, p1]), -1, "", 0, 1, "", 0.36)
	_remember(path)
	draw_calls += model.find_children("*", "MeshInstance3D", true, false).size()


func _holder(pier: int, anchor: String, marker: Marker3D) -> Node3D:
	var key := "%d:%s" % [pier, anchor]
	if _holders_by.has(key):
		return _holders_by[key]
	var holder := Node3D.new()
	holder.name = "Dress"
	holder.set_meta("pier_dressing", true)
	holder.set_meta("anchor", anchor)
	holder.set_meta("pier", pier)
	marker.add_child(holder)
	holders.append(holder)
	_holders_by[key] = holder
	return holder


func _marker(pier: int, anchor: String) -> Marker3D:
	var shells := _main.get_node_or_null("PierShells")
	if shells == null:
		return null
	var group := shells.get_node_or_null("Pier%d_Anchors" % pier)
	if group == null:
		return null
	return group.get_node_or_null(anchor) as Marker3D


func _queue_mm(space: Node3D, path: String, xforms: Array, tint: Color) -> void:
	for xf in xforms:
		_queue.append({"space": space, "path": path, "xf": xf, "tint": tint})


## One MultiMesh per source mesh (and tint). Repeats share a draw call. Boats stay
## on their bob nodes so the tween can move them; everything else is queued.
func _flush_batches() -> void:
	var groups := {}
	for item in _queue:
		var space := item.space as Node3D
		if space == null or not is_instance_valid(space):
			continue
		var tint: Color = item.tint
		var key := String(item.path) + "#" + tint.to_html()
		if not groups.has(key):
			groups[key] = {"path": item.path, "tint": tint, "xfs": []}
		var world_xf: Transform3D = space.global_transform * (item.xf as Transform3D)
		groups[key].xfs.append(global_transform.affine_inverse() * world_xf)
	var root := Node3D.new()
	root.name = "Batches"
	add_child(root)
	for key in groups:
		var g: Dictionary = groups[key]
		_put_mm(root, String(g.path), g.xfs, g.tint)
	_queue.clear()


func _put_mm(parent: Node3D, path: String, xforms: Array, tint: Color) -> void:
	var info: Dictionary = _mesh_info(path)
	if not bool(info.get("ok", false)) or xforms.is_empty():
		return
	var bucket := Node3D.new()
	bucket.name = path.get_file().get_basename()
	parent.add_child(bucket)
	var mat: StandardMaterial3D = _tint_mat(tint) if tint.a > 0.01 else null
	for part in info.parts:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part[0]
		mm.instance_count = xforms.size()
		for i in xforms.size():
			mm.set_instance_transform(i, xforms[i] * part[1])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 85.0
		if mat:
			mmi.material_override = mat
		bucket.add_child(mmi)
		draw_calls += 1
	_remember(path)


func _mesh_info(path: String) -> Dictionary:
	if _parts.has(path):
		return _parts[path]
	var ps := load(path) as PackedScene
	if ps == null:
		var missing := {"ok": false, "parts": [], "aabb": AABB()}
		_parts[path] = missing
		return missing
	var scn := ps.instantiate()
	var parts: Array = []
	var ab := AABB()
	var got := false
	for mi in scn.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		GHPropDressing._vc_albedo(mi.mesh)
		var rel := GHPropDressing._rel(scn, mi)
		var box: AABB = rel * (mi.mesh as Mesh).get_aabb()
		ab = box if not got else ab.merge(box)
		got = true
		parts.append([mi.mesh, rel])
	scn.free()
	var info := {"ok": got, "parts": parts, "aabb": ab}
	_parts[path] = info
	return info


func _fit(info: Dictionary, height: float, yaw_deg: float, tilt: Vector3, local_pos: Vector3, longest: bool) -> Transform3D:
	var ab: AABB = info.aabb
	var span := maxf(ab.size.x, maxf(ab.size.y, ab.size.z)) if longest else ab.size.y
	var s := height / maxf(span, 0.001)
	var basis := Basis.from_euler(Vector3(0.0, deg_to_rad(yaw_deg), 0.0))
	if tilt != Vector3.ZERO:
		basis = basis * Basis.from_euler(Vector3(deg_to_rad(tilt.x), deg_to_rad(tilt.y), deg_to_rad(tilt.z)))
	basis = basis.scaled(Vector3.ONE * s)
	var origin := local_pos - basis * Vector3(ab.get_center().x, ab.position.y, ab.get_center().z)
	return Transform3D(basis, origin)


func _aabb_of(root: Node) -> AABB:
	var ab := AABB()
	var got := false
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh == null:
			continue
		var box: AABB = GHPropDressing._rel(root, mi) * (mi as MeshInstance3D).mesh.get_aabb()
		ab = box if not got else ab.merge(box)
		got = true
	return ab


func _tint_mat(tint: Color) -> StandardMaterial3D:
	var key := tint.to_html()
	if _tints.has(key):
		return _tints[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint.r, tint.g, tint.b, 1.0)
	mat.roughness = 0.96
	_tints[key] = mat
	return mat


func _remember(path: String) -> void:
	var file := path.get_file()
	if file not in used_files:
		used_files.append(file)


# ---------------------------------------------------------------- geometry
func _axis(pier: int) -> Array:
	match pier:
		1:
			return [GHPierShells.PIER1_A, GHPierShells.PIER1_B]
		2:
			return [GHPierShells.PIER2_A, GHPierShells.PIER2_B]
		4:
			return [GHPierShells.PIER4_A, GHPierShells.PIER4_B]
		_:
			var slip := GHPierShells.PIER5_SLIP
			return [Vector3(slip.x, 0.0, 16.0), Vector3(slip.x, 0.0, 4.0)]


func _frame(pier: int) -> Dictionary:
	var ax: Array = _axis(pier)
	var along: Vector3 = ax[1] - ax[0]
	along.y = 0.0
	along = along.normalized()
	return {"along": along, "side": GHPierShells.harbour_side(ax[0], ax[1])}


func _boat_sign(pier: int) -> float:
	return -1.0 if pier == 5 else 1.0


func _signed_dist(pier: int, p: Vector3) -> float:
	var ax: Array = _axis(pier)
	var a: Vector3 = ax[0]
	var b: Vector3 = ax[1]
	var side: Vector3 = GHPierShells.harbour_side(a, b)
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var rel := Vector2(p.x - a.x, p.z - a.z)
	var t := clampf(rel.dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	var proj := Vector2(a.x, a.z) + ab * t
	return (Vector2(p.x, p.z) - proj).dot(Vector2(side.x, side.z))


func _world_at(pier: int, marker: Marker3D, mode: String, along_m: float, side_m: float) -> Vector3:
	var frame := _frame(pier)
	var along: Vector3 = frame.along
	var side: Vector3 = frame.side
	var signed := _signed_dist(pier, marker.global_position)
	var boat := _boat_sign(pier)
	var extra := Vector3.ZERO
	if mode == "rail" and absf(signed) < 0.95:
		extra = side * (1.32 * -boat - signed)
	elif mode == "boat_rail" and absf(signed) < 0.95:
		extra = side * (1.28 * boat - signed)
	elif mode == "water":
		extra = side * (3.15 * boat - signed)
	elif mode == "out":
		extra = side * (1.7 * boat)
	return marker.global_position + extra + along * along_m + side * side_m


func _surface_y(world: Vector3, kind: String) -> float:
	if kind == "water" or kind == "boat":
		return WATER_Y
	if kind == "kelp":
		return -1.55
	var fy := _floor(world.x, world.z)
	if not is_nan(fy) and fy > -1.15 and fy < 2.0:
		return fy
	return 0.02


func _deck_y(p: Vector3, marker: Marker3D) -> float:
	var fy := _floor(p.x, p.z)
	if not is_nan(fy) and fy > -0.55 and fy < 1.8:
		return fy
	return marker.global_position.y


func _floor(x: float, z: float) -> float:
	var world := get_world_3d()
	if world == null:
		return NAN
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 30.0, z), Vector3(x, -8.0, z))
	var hit := world.direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return NAN
	return hit.position.y


func _note_clearance(pier: int, anchor: String, world: Vector3, kind: String) -> void:
	var dist := absf(_signed_dist(pier, world))
	var bad := false
	if kind == "deck":
		bad = dist < WALK_CLEAR
	elif kind == "boat":
		bad = dist < 2.0
	elif kind == "kelp":
		bad = dist < 0.65
	if bad:
		intrusions.append("%s %d:%s dist %.2f" % [kind, pier, anchor, dist])


func _blocks_ride(pier: int, anchor: String, world: Vector3) -> bool:
	if pier != 4 or not in_pier4_ride(world):
		return false
	intrusions.append("ride %d:%s" % [pier, anchor])
	return true


func _resolve_yaw(pier: int, yaw) -> float:
	if yaw is String:
		if String(yaw) == "along":
			var along: Vector3 = _frame(pier).along
			return rad_to_deg(atan2(along.x, along.z))
		if String(yaw) == "boat":
			return _boat_yaw(pier)
		return 0.0
	return float(yaw)


func _boat_yaw(pier: int) -> float:
	var bow: Vector3 = _frame(pier).along
	var origin: Vector3 = _axis(pier)[0]
	var to_rig := GHPierShells.RIG4 - origin
	to_rig.y = 0.0
	if to_rig.length() > 0.01 and bow.dot(to_rig.normalized()) > 0.45:
		bow = -bow
	if pier == 5:
		bow = GHPierShells.LH4 - origin
		bow.y = 0.0
	return rad_to_deg(atan2(bow.x, bow.z))


func _audit() -> void:
	var shells := _main.get_node_or_null("PierShells")
	if shells == null:
		return
	for pier in [1, 2, 4, 5]:
		var group := shells.get_node_or_null("Pier%d_Anchors" % pier)
		if group == null:
			continue
		for child in group.get_children():
			if not (child is Marker3D):
				continue
			var key := "%d:%s" % [pier, child.name]
			var has := child.get_node_or_null("Dress") != null
			var kept: bool = ride_keep.has(String(child.name))
			if has and (empty.has(key) or kept):
				skipped.append({"anchor": key, "why": "dressed and listed clear"})
			elif not has and not empty.has(key) and not kept:
				skipped.append({"anchor": key, "why": "undecided"})


func _tag_existing(main: Node3D) -> bool:
	if main == null:
		return false
	var ship_ok := tagged.has("Pier2_BoatSlot_A")
	var row_ok := tagged.has("Pier5_BoatSlot_A")
	if not ship_ok:
		var prop := main.get_node_or_null("PropDressing")
		var ship := prop.get_node_or_null("Prop_small_ship") if prop else null
		if ship:
			ship.set_meta("pier_boat_slot", "Pier2_BoatSlot_A")
			tagged["Pier2_BoatSlot_A"] = ship.get_path()
			ship_ok = true
	if not row_ok and not _row_searched:
		_row_searched = true
		var row := main.find_child("PF_Rowboat_Boathouse", true, false)
		if row and not _under_dressing(row):
			row.set_meta("pier_boat_slot", "Pier5_BoatSlot_A")
			tagged["Pier5_BoatSlot_A"] = row.get_path()
			row_ok = true
	# The sailed hull appears only after GHPropDressing. Keep looking for that.
	# The baked rowboat is either in the town scene at startup or it is not.
	return ship_ok and (row_ok or _row_searched)


func _under_dressing(node: Node) -> bool:
	var cursor := node
	while cursor:
		if cursor.has_meta("pier_dressing"):
			return true
		cursor = cursor.get_parent()
	return false

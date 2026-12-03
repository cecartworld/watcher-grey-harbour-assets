class_name GHHarbourPass
extends RefCounted
## Adapter between Brautigan's Act 1 layers (boundary, Emporium door, Thomasina's walk) and Watcher's Act 1 spine.
## Sets Round 1 (3 Dec 2026). Watcher owns the puzzle flow and the area gating: GHAreaGate (open(area),
## emporium_locked(), cast_visible()) and GHAct1Chain (receptionist_play, card_delivered()), PR #28
## (cursor/act1-spine-round1-6b84). Those classes are NOT on main yet, so this file never names them in code (that would
## not parse without them): it finds them by class name at run time (ProjectSettings global classes) and calls them.
##  * Spine present: every "is this open?" answer comes from GHAreaGate; Brautigan's layers only supply geometry.
##  * Spine absent (today's main): the old, tiny fallback so the layers still work alone: open once the story is in
##    Act 2+ or Globals.watcher_flags["harbour_pass"] is set. This file never grants the pass.
## Tests can inject a fake gate or chain with set_gate_override() / set_chain_override().

const LS := preload("res://game/library/library_state.gd")
const FLAG := "harbour_pass"

static var _gate_override: Script = null
static var _chain_override: Script = null
static var _cache := {}

static func set_gate_override(s: Script) -> void:
	_gate_override = s

static func set_chain_override(s: Script) -> void:
	_chain_override = s

static func _find_class(cls: String) -> Script:
	if _cache.has(cls): return _cache[cls]
	var found: Script = null
	for g in ProjectSettings.get_global_class_list():
		if String(g.get("class", "")) == cls:
			found = load(String(g.get("path", ""))) as Script
			break
	_cache[cls] = found
	return found

## Watcher's GHAreaGate, or null.
static func gate() -> Script:
	return _gate_override if _gate_override != null else _find_class("GHAreaGate")

## Watcher's GHAct1Chain, or null.
static func chain() -> Script:
	return _chain_override if _chain_override != null else _find_class("GHAct1Chain")

static func has_gate() -> bool:
	return gate() != null

## Story act: world.act3 wins, then Globals.act, else 1 (same rule as GHBureauTax / GHLens.story_act).
static func story_act(world: Node = null) -> int:
	if world != null and bool(world.get("act3")): return 3
	var ml := Engine.get_main_loop()
	var g: Node = ml.root.get_node_or_null("Globals") if ml is SceneTree else null
	return int(g.act) if g and g.get("act") != null else 1

## Fallback only (no spine): leave to wander = Act 2+ or the flag.
static func granted(world: Node = null) -> bool:
	return story_act(world) >= 2 or bool(LS.flags().get(FLAG, false))

## Is this named area walkable right now? Names are GHAreaGate's: beach, pier3_end, bureau_lunch, library, plaza,
## market, arcade, tavern, pier1, pier2, pier4, pier5, emporium.
static func area_open(area: String, world: Node = null) -> bool:
	var g := gate()
	if g != null: return bool(g.call("open", area))
	return true if area in ["beach", "pier3_end", "bureau_lunch", "library"] else granted(world)

## The line GHAreaGate wants said for a shut area ("" = use ours).
static func deny_line(area: String) -> String:
	var g := gate()
	if g != null:
		var r = g.call("try_enter", area)
		if r is Dictionary: return String(r.get("line", ""))
	return ""

static func emporium_locked(world: Node = null) -> bool:
	var g := gate()
	if g != null: return bool(g.call("emporium_locked"))
	return not granted(world)

## The spine has handed over the pass (its flag), only meaningful with the spine present.
static func spine_pass_given() -> bool:
	var g := gate()
	return g != null and not bool(g.call("emporium_locked"))

## Test / preview helper only (fallback mode). The real grant is the Form 8 flow.
static func set_granted(on: bool) -> void:
	LS.flags()[FLAG] = on

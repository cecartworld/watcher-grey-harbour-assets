class_name GHAreaGate
extends RefCounted
## S4 / A1-PL6. Logic and flags only. Brautigan's boundary and the Emporium door call these;
## this round does not add walls or door meshes.
## Act 1: beach, Pier 3 end, Bureau lunch table, the sand under the Market pier.
## The Pier Library doorway waits for high tide. Dusk / the pass: A2.0 town.
## First Act 2 day (W_CRATE): piers 1, 2, 4. The Halt hatch is the built node on Pier 3.
## Pier 5 stays shut until a later beat calls GHTideClock.set_flag("pier5_open").

const BUMP_LINE := "Nobody leaves the beach without a form. The sand insists."
## Brautigan PR #29. Looked up by path. Missing on main until that branch lands.
const HATCH_PATH := "HaltDepot/HaltHatch"
const LIBRARY_DOOR_PATH := "PierLibrary/Hook_PierLibrary"
const NEED := {
	"beach": "T_DAY1_LOW",
	"pier3_end": "T_DAY1_LOW",
	"bureau_lunch": "T_DAY1_LOW",
	"library": "T_DAY1_LOW",
	"library_sand": "T_DAY1_LOW",
	"halt_hatch": "T_DAY1_LOW",
	"library_door": "T_DAY1_HIGH",
	"plaza": "T_DAY1_DUSK",
	"market": "T_DAY1_DUSK",
	"arcade": "T_DAY1_DUSK",
	"tavern": "T_DAY1_DUSK",
	"pier1": "W_CRATE",
	"pier2": "W_CRATE",
	"pier4": "W_CRATE",
	"pier5": "pier5_open",
	"emporium": "I.harbour_pass",
}
const DENY := {
	"library_door": "The under-pier steps are still dry sand. High tide makes them a door.",
	"plaza": BUMP_LINE,
	"market": BUMP_LINE,
	"arcade": BUMP_LINE,
	"tavern": BUMP_LINE,
	"pier1": "That pier is for another day's tide.",
	"pier2": "That pier is for another day's tide.",
	"pier4": "That pier is for another day's tide.",
	"pier5": "The slipway is quiet. Not this tide.",
	"emporium": "The shop door is shut. Closed, and nothing about it glows.",
}
const ACT2_CAST := ["Finkman", "OldTobias"]

## #29's areas, used only while the spine is switched off.
## library_sand is the sand the boundary already allows. halt_hatch is the hatch on the pier3_end deck.
## library_door stays out: that doorway still waits for high tide.
const SET_OPEN := ["beach", "pier3_end", "bureau_lunch", "library", "library_sand", "halt_hatch"]

static func open(area: String) -> bool:
	if not GHAct1Chain.enabled():
		return _set_fallback(area)
	if area == "emporium":
		return harbour_pass_open()
	var need := String(NEED.get(area, ""))
	if need == "":
		return false
	return GHTideClock.reached(need)

## Spine off: the set's own gate. Act 1 ground stays open. The rest waits for Act 2+ or the harbour_pass flag.
static func _set_fallback(area: String) -> bool:
	if area in SET_OPEN:
		return true
	return GHHarbourPass.granted()

## Hook for a boundary volume: true means stop the player and say try_enter().line.
static func boundary_blocks(area: String) -> bool:
	return not open(area)

static func try_enter(area: String) -> Dictionary:
	var ok := open(area)
	return {"ok": ok, "area": area, "line": "" if ok else String(DENY.get(area, BUMP_LINE))}

static var _warned := {}

## Built hatch on Pier 3 (GHHaltDepot.HATCH_POS stands). Open with the Pier 3 deck.
static func hatch_open(world = null) -> bool:
	if _find(world, HATCH_PATH) == null:
		_warn(HATCH_PATH)
	return open("halt_hatch")

## Sand under the Market pier is library / library_sand. Only this doorway waits for high tide.
static func library_door_open(world = null) -> bool:
	if _find(world, LIBRARY_DOOR_PATH) == null:
		_warn(LIBRARY_DOOR_PATH)
	return open("library_door")

static func _find(world, path: String) -> Node:
	var main: Node = world.main if world != null and world.get("main") != null else null
	if main == null:
		var ml := Engine.get_main_loop()
		if ml is SceneTree:
			main = (ml as SceneTree).root.find_child("Main", true, false)
	if main == null:
		return null
	return main.get_node_or_null(path)

static func _warn(path: String) -> void:
	if _warned.has(path):
		return
	_warned[path] = true
	push_warning("GHAreaGate: %s is not in the tree. The gate step is a no-op until that node lands." % path)

## Hook for the Emporium door.
## The pass and the Form 8 stamp both wait on the Gordo rescue (P1.09).
static func harbour_pass_open() -> bool:
	return GHTideClock.reached("I.harbour_pass") and GHTideClock.reached("F_GORDO_RESCUED")

## Spine on: locked until the pass and the rescue. Spine off: #29's own rule (locked until Act 2+ or the harbour_pass flag).
static func emporium_locked() -> bool:
	if not GHAct1Chain.enabled():
		return not GHHarbourPass.granted()
	return not harbour_pass_open()

static func story_act(world = null) -> int:
	if world != null and bool(world.get("act3")):
		return 3
	var g := GHTideClock._globals()
	if g and g.get("act") != null:
		return int(g.act)
	return 1

## A1-PE8. Finkman and Old Tobias are not in Act 1, including as silent figures.
static func cast_visible(who: String, world = null) -> bool:
	if not GHAct1Chain.enabled():
		return true
	if who in ACT2_CAST:
		return story_act(world) >= 2
	return true

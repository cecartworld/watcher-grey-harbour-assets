class_name GHAreaGate
extends RefCounted
## S4 / A1-PL6. Logic and flags only. Brautigan's boundary and the Emporium door call these;
## this round does not add walls or door meshes.
## Act 1: beach, Pier 3 end, Bureau lunch table.
## High tide: Pier Library. Dusk / the pass: A2.0 town. First Act 2 day (W_CRATE): piers 1, 2, 4.
## Pier 5 stays shut until a later beat calls GHTideClock.set_flag("pier5_open").

const NEED := {
	"beach": "T_DAY1_LOW",
	"pier3_end": "T_DAY1_LOW",
	"bureau_lunch": "T_DAY1_LOW",
	"library": "T_DAY1_HIGH",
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
	"library": "The under-pier steps are still dry sand. High tide makes them a door.",
	"plaza": "The sand hasn't stamped a pass. The town can wait.",
	"market": "The sand hasn't stamped a pass. The town can wait.",
	"arcade": "The sand hasn't stamped a pass. The town can wait.",
	"tavern": "The sand hasn't stamped a pass. The town can wait.",
	"pier1": "That pier is for another day's tide.",
	"pier2": "That pier is for another day's tide.",
	"pier4": "That pier is for another day's tide.",
	"pier5": "The slipway is quiet. Not this tide.",
	"emporium": "The shop door is shut. Closed, and nothing about it glows.",
}
const ACT2_CAST := ["Finkman", "OldTobias"]

static func open(area: String) -> bool:
	if not GHAct1Chain.enabled():
		return true
	var need := String(NEED.get(area, ""))
	if need == "":
		return false
	return GHTideClock.reached(need)

## Hook for a boundary volume: true means stop the player and say try_enter().line.
static func boundary_blocks(area: String) -> bool:
	return not open(area)

static func try_enter(area: String) -> Dictionary:
	var ok := open(area)
	return {"ok": ok, "area": area, "line": "" if ok else String(DENY.get(area, "The sand hasn't stamped a pass for that yet."))}

## Hook for the Emporium door. Locked until the harbour pass, and only while the spine is on.
static func emporium_locked() -> bool:
	return GHAct1Chain.enabled() and not GHTideClock.reached("I.harbour_pass")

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

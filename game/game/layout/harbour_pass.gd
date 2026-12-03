class_name GHHarbourPass
extends RefCounted
## P1.06 gate (Brautigan sets Round 1, 3 Dec 2026). One shared answer to "has the Revenant got leave to wander?" for
## the Act 1 boundary (A1-PL6) and the Emporium door (A1-PL5). This file does NOT grant the pass: Form 8 ->
## `I.harbour_pass` -> `T_DAY1_DUSK` is A1-TH9 (Watcher) / A1-TH15 (Arthur). That flow only has to set
## Globals.watcher_flags["harbour_pass"] = true (or move the story to Act 2); both layers here follow it.

const LS := preload("res://game/library/library_state.gd")
const FLAG := "harbour_pass"

## Story act: world.act3 wins, then Globals.act, else 1 (same rule as GHBureauTax / GHLens.story_act).
static func story_act(world: Node = null) -> int:
	if world != null and bool(world.get("act3")): return 3
	var ml := Engine.get_main_loop()
	var g: Node = ml.root.get_node_or_null("Globals") if ml is SceneTree else null
	return int(g.act) if g and g.get("act") != null else 1

static func granted(world: Node = null) -> bool:
	return story_act(world) >= 2 or bool(LS.flags().get(FLAG, false))

## Test / preview helper only. The real grant is the Form 8 flow.
static func set_granted(on: bool) -> void:
	LS.flags()[FLAG] = on

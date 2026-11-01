class_name GHMordecaiMask
extends RefCounted
## P2.274 (CEC approved 2026-11-01): Mordecai Crowley, the Salvoltar addict (P2.52), wants the paper Salvoltar mask
## from Dorcas Pica's prize shelf (I.prize_mask, 22 tickets, P2.240) but feeds every token to Salvoltar and never
## saves the tickets. Give him the mask: it leaves the inventory and he trades P2.52 favour 1 early, for free:
## the stolen ship's name and mooring (journal rummage_ship = J.rummage_ship). Not a Kraken Claw prize.
## Gap: Dorcas's counter, tickets and the full P2.52 token favours aren't in code yet; the mask is a plain item.

const ITEM := "PrizeMask"
const ENTRY := "rummage_ship"
const LOOK := "Mordecai Crowley, a sailor with salt in his beard, feeding token after token to Salvoltar."
const WANT := "That paper mask on the prize shelf, Salvoltar's own face. Twenty-two tickets. Every token I get, he eats first."
const THANKS := "His face, in my hands. Now he has to look back at me. A favour for a favour, then. Lean close."
const HAND_OVER := "I hold out the paper mask. He snatches it before I can change my mind."
const AFTER := "Salvoltar's face hangs on my hook now. We're square."

static func given() -> bool: return GHJournal.has_entry(ENTRY)

## Pure: what Mordecai says on Talk/Give. {line, gives(bool)}
static func respond(has_mask: bool) -> Dictionary:
	if given(): return {"line": AFTER, "gives": false}
	return {"line": THANKS if has_mask else WANT, "gives": has_mask}

## Takes the mask (when an inventory is given) and grants the favour once. Returns true on the first give.
static func give(inv: Node = null, feedback := true) -> bool:
	if given(): return false
	if inv and inv.has_method("is_item_in_inventory") and inv.is_item_in_inventory(ITEM):
		var it = inv.get_item_instance(ITEM)
		if it: await it.remove()
	return GHJournal.trigger("give:prize_mask", feedback).has(ENTRY)

class_name GHAct2Chain
extends RefCounted
## Act 2 spine (A2-TH1, TH4, TH5, TH11, TH15–TH18). Flags and stub hooks. No new meshes.
## Act 3 content is not started; the tour only calls set_act(3).
## Off: GH_ACT2_SPINE=0. The pure steps still run when called; clicks and hover do not.

const GHOST := {"talk": "Overhear %s", "use": "Nudge %s", "take": "Knock %s loose", "walk": "Drift toward %s"}
const WATCH := {"talk": "Question %s", "use": "Try %s", "take": "Pick up %s", "walk": "Step toward %s"}

static func enabled() -> bool:
	return OS.get_environment("GH_ACT2_SPINE") != "0"

static func attach(_w: Node3D) -> void:
	pass

static func night_pending() -> bool:
	return enabled() and GHAreaGate.story_act() >= 2 and GHTideClock.reached("T_DAY1_DUSK") and not GHTideClock.reached("W_FOG_LIFT")

static func sit_night() -> Array:
	if not GHTideClock.reached("T_NIGHT"):
		GHTideClock.fire("T_NIGHT")
		return ["I sit by the hearth. The harbour becomes night."]
	if not GHTideClock.reached("T_DEEP_NIGHT"):
		GHTideClock.fire("T_DEEP_NIGHT")
		return ["I sit again. The night goes deep."]
	GHTideClock.fire("T_NIGHT")
	return ["I sit. Another night comes in."]

static func watcher_playing() -> bool:
	if GHAreaGate.story_act() >= 3:
		return true
	var ml := Engine.get_main_loop()
	var c = ml.root.get_node_or_null("C") if ml is SceneTree else null
	if c and c.get("player") != null and String(c.player.script_name) == "Watcher":
		return true
	return false

static func action_label(action: String, who: String, watcher: bool) -> String:
	var table: Dictionary = WATCH if watcher else GHOST
	return String(table.get(action, "%s")) % who

static func hover_for(hs) -> String:
	if hs == null or not enabled():
		return ""
	var act := GHAreaGate.story_act()
	if act < 2:
		return ""
	var who := String(hs.get("display_name"))
	if who == "":
		who = "that"
	var action := "walk"
	var kind := String(hs.get_meta("npc_kind", ""))
	if bool(hs.get_meta("talkable", false)) or kind == "siren":
		action = "talk"
	elif hs.has_meta("rest_spot") and GHRestSpot.offered(String(hs.get_meta("rest_spot", ""))):
		action = "use"
	elif hs.get("look_only") == false:
		action = "use"
	# Act 3 is the Watcher. His labels stay. The Revenant set does not.
	return action_label(action, who, act >= 3 or watcher_playing())

# --- Thread A (A2-TH1) ---
static func hear_widower() -> Dictionary:
	if not GHTideClock.reached("T_DAY1_DUSK"):
		return {"ok": false, "lines": ["The clerks aren't speaking of a wife yet. The beach pass comes first."]}
	GHTideClock.set_flag("p201")
	return {"ok": true, "lines": ["A clerk, quietly: his wife Juniper walked out on the pier. The pier came back alone."]}

static func see_anklet() -> Dictionary:
	GHTideClock.set_flag("F_ANKLET_SEEN")
	GHJournal.trigger("overheard:Scientist", false)
	return {"ok": true, "lines": ["He eats with too much pleasure. Shells on the plate. I won't get closer."]}

static func doze_scientist() -> Dictionary:
	if not GHTideClock.reached("F_ANKLET_SEEN"):
		return {"ok": false, "lines": ["He's eating. I should look at the plate before I feed him anything."]}
	if not GHTideClock.reached("p201"):
		return {"ok": false, "lines": ["Shells on a plate. Someone at the lunch table lost a wife who wore shells."]}
	if not GHAct1Chain.holding_jelly():
		return {"ok": false, "lines": ["He won't doze for a speech. Something sweet on the tray. The beach still drops them."]}
	if GHTideClock.reached("p203"):
		return {"ok": true, "already": true, "lines": ["The anklet and the badge are already mine. The sweet is still in my pocket."]}
	GHTideClock.set_flag("p203")
	GHTideClock.set_flag("I.shell_anklet")
	GHTideClock.set_flag("I.psycorp_badge")
	GHAct1Chain.queue_pocket("ShellAnklet")
	GHAct1Chain.queue_pocket("PsycorpBadge")
	return {"ok": true, "lines": ["The sweet goes on the tray. He dozes. A shell anklet, and a badge, come away in my hand. The candy I keep."]}

static func begin_form12() -> Dictionary:
	if not GHTideClock.has_item("I.shell_anklet"):
		return {"ok": false, "waiting": false, "lines": ["Grief is a form. I don't have what she wore."]}
	if GHTideClock.has_item("I.canoe_permit"):
		return {"ok": true, "waiting": false, "lines": ["The permit is already stamped."]}
	var table := GHAct1Chain._find(null, "BureauOfSand/LunchTable")
	if table and table.has_method("receptionist_play"):
		table.call("receptionist_play", "12")
		return {"ok": true, "waiting": true, "lines": ["Thomasina Pâris is coming out with another notecard."]}
	if table == null:
		GHAct1Chain._warn("BureauOfSand/LunchTable")
	if GHAct1Chain.receptionist_play.is_valid():
		GHAct1Chain.receptionist_play.call("12")
		return {"ok": true, "waiting": true, "lines": ["Thomasina Pâris is coming out with another notecard."]}
	return deliver_form12()

static func deliver_form12() -> Dictionary:
	GHTideClock.set_flag("form12_card")
	return {"ok": true, "waiting": false, "lines": ["She leaves Form 12 on the lunch table."], "card": {"form": "12", "text": "FORM 12 — Widowed, Regrettably\nName: ________\nSign on the X.", "sign": "X"}}

static func sign_form12() -> Dictionary:
	if not GHTideClock.reached("form12_card"):
		return {"ok": false, "lines": ["There's no second card on the table."]}
	if not GHTideClock.has_item("I.canoe_permit"):
		GHTideClock.set_flag("I.canoe_permit")
		GHAct1Chain.queue_pocket("CanoePermit")
	return {"ok": true, "lines": ["She stamps it. \"Form 12: Widowed, Regrettably.\" The canoe permit stays on the table, then in my hand."]}

# --- Groten, nuggets, fortune, fishermen (TH4, TH5) ---
static func purse() -> int:
	return int(GHTideClock.S().get("groten", 0))

static func add_groten(n: int) -> void:
	GHTideClock.S()["groten"] = purse() + n

static func cash_bookmark() -> Dictionary:
	if not GHTideClock.has_item("I.groten_bookmark"):
		return {"ok": false, "lines": ["The cashier smiles at empty hands."]}
	if GHTideClock.reached("bookmark_cashed"):
		return {"ok": true, "already": true, "lines": ["That coin already became a Groten."]}
	GHTideClock.set_flag("bookmark_cashed")
	add_groten(1)
	return {"ok": true, "lines": ["Old money still spends. One Groten."]}

static func beachcomb() -> Dictionary:
	var d := GHTideClock.day()
	if int(GHTideClock.S().get("beachcomb_day", -1)) == d:
		return {"ok": true, "already": true, "lines": ["The tide line is picked clean until the next day."]}
	GHTideClock.S()["beachcomb_day"] = d
	add_groten(1)
	return {"ok": true, "lines": ["The sea pays in small change. One Groten."]}

static func buy_nuggets() -> Dictionary:
	if purse() < 1:
		return {"ok": false, "lines": ["One Groten for the bait tin. The tide line pays, once a day."]}
	add_groten(-1)
	GHTideClock.set_flag("I.meat_nuggets")
	GHAct1Chain.queue_pocket("MeatNuggets")
	return {"ok": true, "lines": ["A tin of nuggets. \"Ingredients: yes.\""]}

static func buy_fortune() -> Dictionary:
	if GHTideClock.has_item("I.fortune_ticket"):
		return {"ok": true, "already": true, "lines": ["I already have the ticket. WHAT THE SEA SWALLOWS, IT KEEPS IN A CABINET."]}
	if purse() < 2:
		return {"ok": false, "lines": ["Salvoltar wants two Groten. I have %d. Nothing was taken." % purse()]}
	add_groten(-2)
	GHTideClock.set_flag("I.fortune_ticket")
	GHAct1Chain.queue_pocket("FortuneTicket")
	return {"ok": true, "lines": ["The ball speaks. WHAT THE SEA SWALLOWS, IT KEEPS IN A CABINET."]}

static func hire_fishermen() -> Dictionary:
	var need := []
	if not GHTideClock.has_item("I.fortune_ticket"):
		need.append("the fortune")
	if not GHTideClock.has_item("I.meat_nuggets"):
		need.append("the nuggets")
	if not need.is_empty():
		return {"ok": false, "lines": ["They won't row yet. Still need %s. Nothing leaves my pocket." % ", ".join(need)]}
	GHTideClock.set_flag("F_FISHERMEN_HIRED")
	return {"ok": true, "lines": ["The machine said so, and the tin is lunch. They'll row. The tin stays with me for later."]}

# --- Thread C, KEY C (TH11) ---
static func lamp_known() -> bool:
	return GHTideClock.reached("lamp_read") or GHJournal.has_entry("lamp_number")

static func calm_caller() -> Dictionary:
	if not GHTideClock.reached("T_NIGHT"):
		return {"ok": false, "lines": ["The booth is empty in the daylight. Night comes if I sit the tavern hearth."]}
	if not GHAct1Chain.holding_jelly():
		return {"ok": false, "lines": ["A sweet under the door would calm him. The beach still leaves Jelly Joys, and I keep the ones I have."]}
	GHTideClock.set_flag("p211")
	return {"ok": true, "lines": ["The whisper becomes words: the light stopped answering. They dig for the line. The candy stays in my pocket."]}

static func join_dig() -> Dictionary:
	if not GHTideClock.reached("p211"):
		return {"ok": false, "lines": ["Nobody is digging for me yet. The booth, at night, first."]}
	if not GHTideClock.reached("T_DEEP_NIGHT"):
		return {"ok": false, "lines": ["It's night, not deep night. Sit the hearth again."]}
	GHTideClock.set_flag("p212")
	GHTideClock.S()["dig_night"] = int(GHTideClock.S().night_n)
	return {"ok": true, "lines": ["They find the wire cut, running west toward the light."]}

static func scene_b() -> Dictionary:
	if not GHTideClock.reached("p212"):
		return {"ok": false, "lines": ["The dig hasn't happened."]}
	if int(GHTideClock.S().night_n) <= int(GHTideClock.S().get("dig_night", 0)):
		return {"ok": false, "lines": ["They come back the next night. The beach line can wait."]}
	GHTideClock.set_flag("p213")
	return {"ok": true, "lines": ["The beach line is dead. The pier booth still has a voice."]}

static func dial_lamp(number: String) -> Dictionary:
	if not lamp_known():
		return {"ok": false, "lines": ["I haven't watched the light count yet. Nothing is dialled."]}
	if number != GHLens.code_of("lamp_number"):
		return {"ok": false, "lines": ["A breath on the line. \"Wrong tide.\" I still have the number."]}
	if not GHTideClock.reached("p213"):
		return {"ok": false, "lines": ["The beach line is cut. The pier booth answers this, once the diggers have said so."]}
	GHTideClock.set_flag("W_FOG_LIFT")
	return {"ok": true, "lines": ["Nobody speaks. The lamp blinks back. The fog will lift."]}

# --- Canoe (TH15) ---
static func launch_canoe() -> Dictionary:
	var need := []
	if not GHTideClock.has_item("I.canoe_permit"):
		need.append("the permit")
	if not GHTideClock.reached("F_FISHERMEN_HIRED"):
		need.append("the two anglers")
	if not GHTideClock.reached("W_FOG_LIFT"):
		need.append("a clear dawn")
	if not need.is_empty():
		return {"ok": false, "lines": ["Not yet. Still need %s." % ", ".join(need)]}
	GHTideClock.set_flag("W_WHALE")
	GHTideClock.set_flag("pier5_open")
	GHTideClock.set_flag("I.polaroid_whale")
	GHAct1Chain.queue_pocket("PolaroidWhale")
	return {"ok": true, "lines": ["We launch. The whale surfaces beside the pier. A picture of it falls into my hand."]}

# --- Rummage (TH16) ---
static func meet_rummage() -> Dictionary:
	if not GHTideClock.reached("W_WHALE"):
		return {"ok": false, "lines": ["The whale's mouth isn't here yet."]}
	GHTideClock.set_flag("p221")
	return {"ok": true, "lines": ["He can see me. Mind the peg. He collects what nobody else has, and he answers only what I actually ask."]}

static func barter(item: String) -> Dictionary:
	if not GHTideClock.reached("p221"):
		return {"ok": false, "lines": ["There's no one in the whale to trade with."]}
	if watcher_playing():
		return {"ok": false, "lines": ["He looks at me kindly, and past me. \"That bargain is for the one I already see. Not today.\""]}
	if item == "JellyJoy" or item == "Groten":
		return {"ok": false, "lines": ["He won't trade for that. \"I have nine hundred of those,\" he says, if it's sweet. The Groten is for the ship fund. Nothing leaves my pocket."]}
	if item != "NeonJar" and item != "PolaroidWhale":
		return {"ok": false, "lines": ["He trades only in one-of-a-kinds. This isn't one."]}
	if item == "NeonJar" and not _holds_unique_jar():
		return {"ok": false, "lines": ["I don't have a neon jar to show him."]}
	if item == "PolaroidWhale" and not GHTideClock.has_item("I.polaroid_whale"):
		return {"ok": false, "lines": ["I don't have the picture of his house."]}
	if GHTideClock.reached("F_RUMMAGE_TRADE"):
		return {"ok": true, "already": true, "lines": ["The key is already mine."]}
	GHTideClock.set_flag("F_RUMMAGE_TRADE")
	GHTideClock.set_flag("I.lighthouse_key")
	if item == "NeonJar":
		GHTideClock.set_flag("rummage_jar_given")
	GHAct1Chain.queue_pocket("LighthouseKey")
	var shelf := " He sets the neon jar on the shelf. Given." if item == "NeonJar" else ""
	return {"ok": true, "lines": ["He takes the one-of-a-kind and leaves me the lighthouse key. I keep a jar back, for later." + shelf]}

static func office_look() -> Dictionary:
	if GHTideClock.reached("rummage_jar_given"):
		return {"ok": true, "given": true, "lines": ["The neon jar is on his shelf. Given. It still glows."]}
	return {"ok": true, "given": false, "lines": ["His shelf. Nothing of mine is up there."]}

static func _holds_unique_jar() -> bool:
	if GHTideClock.reached("I.neon_jar"):
		return true
	var ml := Engine.get_main_loop()
	var inv = ml.root.get_node_or_null("I") if ml is SceneTree else null
	return inv != null and inv.has_method("is_item_in_inventory") and bool(inv.is_item_in_inventory("NeonJar"))

static func ask_rummage(question: String) -> Dictionary:
	if not GHTideClock.reached("p221"):
		return {"ok": false, "lines": ["The whale is empty of answers."]}
	if not GHTideClock.reached("F_RUMMAGE_TRADE"):
		if not GHTideClock.has_item("I.lighthouse_key"):
			return {"ok": false, "lines": ["\"Specific, please.\" He nods at a key on a hook. Bring him something nobody else has."]}
		return {"ok": false, "lines": ["\"Specific, please.\""]}
	var q := question.to_lower()
	if q == "" or q == "meaning" or q.contains("meaning of life"):
		return {"ok": false, "lines": ["\"Specific, please.\""]}
	GHTideClock.set_flag("rummage_asked_" + q.replace(" ", "_"))
	if q.contains("light"):
		GHTideClock.set_flag("F_RUMMAGE_LIGHT_FOR")
		return {"ok": true, "hook": light_answer_hook(), "lines": ["He heard the question. What the light is for is kept for the lamp and the ending. Not spoken on this shore."]}
	return {"ok": true, "lines": ["He answers that one, no more than I asked, and the journal keeps it."]}

## Flag only. P3.03 and Ending 1 read this hook. No Act 3 answer is written here.
static func light_answer_hook() -> String:
	return "p3_03_ending_1" if GHTideClock.reached("F_RUMMAGE_LIGHT_FOR") else ""

# --- Hawthorne (TH17) and the tour (TH18) ---
static func read_note() -> Dictionary:
	GHTideClock.set_flag("F_NOTE_READ")
	return {"ok": true, "lines": ["The keeper locked himself out. The key is his to turn. He wants a call, once I have his number off the beach."]}

static func found_clue(slot: String) -> Dictionary:
	if slot not in ["bush", "print", "worm"]:
		return {"ok": false, "lines": ["That isn't one of the three marks."]}
	GHTideClock.set_flag("clue_" + slot)
	return {"ok": true, "lines": ["A piece of his number, from the %s. The other marks can wait their turn." % slot]}

## One T1 and one T2 per P2.24 slot. A found slot stops hinting.
static func clue_hint(slot: String) -> Dictionary:
	if slot not in ["bush", "print", "worm"]:
		return {"tier": 0, "slot": slot, "text": "", "found": false}
	if GHTideClock.reached("clue_" + slot):
		return {"tier": 0, "slot": slot, "text": "", "found": true}
	var flags: Dictionary = GHTideClock.S().flags
	var key := "clue_hint_" + slot
	var tier := mini(int(flags.get(key, 0)) + 1, 2)
	flags[key] = tier
	var text := "Something of his number is still on the lighthouse beach." if tier == 1 else "Look at the %s on the lighthouse beach." % slot
	if slot == "print" and tier == 2:
		text = "Look at the footprint on the lighthouse beach."
	elif slot == "worm" and tier == 2:
		text = "Look under the worm spot on the lighthouse beach."
	elif slot == "bush" and tier == 2:
		text = "Look in the bush on the lighthouse beach."
	return {"tier": tier, "slot": slot, "text": text, "found": false}

static func revenant_labels_active() -> bool:
	return enabled() and GHAreaGate.story_act() == 2 and not watcher_playing()

static func allow_swap() -> Dictionary:
	if GHAreaGate.story_act() >= 3:
		return {"ok": false, "lines": ["The night is his alone. There is no swapping back."]}
	return {"ok": true, "lines": []}

static func number_complete() -> bool:
	return GHTideClock.reached("clue_bush") and GHTideClock.reached("clue_print") and GHTideClock.reached("clue_worm")

static func phone_hawthorne() -> Dictionary:
	if not GHTideClock.has_item("I.lighthouse_key"):
		return {"ok": false, "lines": ["I have nothing of his to give back. The call can wait."]}
	if not GHTideClock.reached("F_NOTE_READ"):
		return {"ok": false, "lines": ["I haven't read the door. I don't know who I'm ringing."]}
	if not number_complete():
		return {"ok": false, "lines": ["The number is still in pieces on the beach: a bush, a print, the worm dig."]}
	GHTideClock.set_flag("p218")
	return {"ok": true, "lines": ["Hawthorne Melody answers. He will meet the man who brings the key. Not a ghost."]}

static func ask_knot() -> Dictionary:
	if not GHTideClock.reached("p218"):
		return {"ok": false, "lines": ["The Watcher hasn't been asked to row yet. The knot can wait."]}
	GHTideClock.set_flag("I.knot_book")
	return {"ok": true, "lines": ["He lends the knot-book long enough to tie the boat. \"The Hangman's Apology. Page 9.\""]}

static func row_to_light() -> Dictionary:
	if not GHTideClock.reached("p218"):
		return {"ok": false, "lines": ["Nobody is waiting at the lighthouse. Phone him first."]}
	if not GHTideClock.has_item("I.knot_book"):
		return {"ok": false, "lines": ["The boat wants a knot. Ask the Watcher for the book. The call still stands."]}
	GHTideClock.set_flag("rowed")
	return {"ok": true, "lines": ["The Watcher rows. I drift ahead. The boat stays tied."]}

static func tour() -> Dictionary:
	if not GHTideClock.reached("p218") or not GHTideClock.reached("rowed"):
		return {"ok": false, "lines": ["He can't see me. The Watcher brings the key, after the call and the row."]}
	if not GHTideClock.reached("toured"):
		GHTideClock.set_flag("toured")
		var g := GHTideClock._globals()
		if g and g.has_method("set_act"):
			g.set_act(3)
		elif g:
			g.act = 3
	return {"ok": true, "lines": ["The Watcher hands him the key. The door opens. \"Come back any time.\" The tour ends, and play passes to the Watcher."]}

static func give_item(item: String, kind: String) -> Variant:
	if not enabled() or item == "":
		return null
	if item == "JellyJoy" and kind == "scientist":
		return doze_scientist()
	if item == "JellyJoy" and kind == "rummage":
		return barter("JellyJoy")
	if item == "ShellAnklet" and kind in ["widower", "lunch_table", "thomasina"]:
		return begin_form12()
	if item == "MeatNuggets" and kind == "fishermen":
		return hire_fishermen()
	if item == "FortuneTicket" and kind == "fishermen":
		return hire_fishermen()
	if item == "NeonJar" and kind == "rummage":
		return barter("NeonJar")
	if item == "PolaroidWhale" and kind == "rummage":
		return barter("PolaroidWhale")
	if item == "LighthouseKey" and kind == "lighthouse_door":
		return {"ok": false, "lines": ["It's his key to turn. I won't break in on a man's light."]}
	return null

class_name GHAct3Chain
extends RefCounted
## Act 3 CORE flags. No dialogue, no meshes, no new canon names.
## Off: GH_ACT3_SPINE=0.

const BAND_ID := "band_placeholder"
const STAGE_ID := "stage_placeholder"
const PLAQUE_ID := "plaque_hook"
const EPILOGUE_ID := "epilogue_hook"
const WALKER_3 := "walker_3"
const HOLD_S := 20

static func enabled() -> bool:
	return GHTideClock.a3_on()

static func _off() -> Dictionary:
	return {"ok": false, "disabled": true}

static func _need_night() -> Dictionary:
	if not enabled():
		return _off()
	if GHAreaGate.story_act() < 3:
		return {"ok": false, "reason": "need_act"}
	if not GHTideClock.reached("A3_NIGHT"):
		return {"ok": false, "reason": "need_night"}
	return {"ok": true}

static func lock_in() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("watcher_locked")
	GHTideClock.set_flag("I.journal")
	GHTideClock.set_flag("I.watcher_lamp")
	GHTideClock.set_flag("I.binoculars")
	GHTideClock.set_flag("lighthouse_key_handed")
	if not GHTideClock.reached("F_SPECS") and not GHTideClock.reached("F_LOUPE"):
		GHTideClock.set_flag("spare_lens_lent")
	return {"ok": true, "carried": ["I.journal", "I.watcher_lamp", "I.binoculars"]}

static func _hour(id: String) -> bool:
	return GHTideClock.reached(id)

static func _lens() -> bool:
	return GHTideClock.reached("F_SPECS") or GHTideClock.reached("F_LOUPE") or GHTideClock.reached("spare_lens_lent")

# --- clock waits. 01:30 only after the bell. 01:00 is the Ferris check only. ---
static func next_wait() -> String:
	if not enabled() or not GHTideClock.reached("A3_NIGHT"):
		return ""
	if not _hour("A3_2300"):
		return "A3_2300"
	if not _hour("A3_0000"):
		return "A3_0000"
	if not _hour("A3_0100") and not GHTideClock.reached("ferris_saucer_spot"):
		return "A3_0100"
	if GHTideClock.reached("tide_right") and not _hour("A3_0130"):
		return "A3_0130"
	return ""

static func wait_ready() -> bool:
	return next_wait() != ""

static func sit_and_wait() -> Dictionary:
	var id := next_wait()
	if id == "":
		return {"ok": false, "reason": "nothing_pending"}
	var fired: Dictionary = GHTideClock.fire(id)
	return {"ok": fired.ok, "hour": id, "rang_bell": false, "opened_choice": false}

# --- 21:00 ---
static func light_lamp() -> Dictionary:
	if not enabled():
		return _off()
	if GHAreaGate.story_act() < 3:
		return {"ok": false, "reason": "need_act"}
	GHTideClock.fire("A3_NIGHT")
	return {"ok": true, "saucer": saucer_visible()}

static func fold_messengers() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	bureau_tax()
	GHTideClock.set_flag("messenger_photo_a")
	GHTideClock.set_flag("messenger_photo_b")
	GHTideClock.set_flag("messenger_photo_c")
	return {"ok": true}

static func bureau_tax() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("bureau_tax_warned"):
		GHTideClock.set_flag("bureau_tax_warned")
		return {"ok": true, "charged": false}
	if GHAct2Chain.purse() >= 1:
		GHAct2Chain.add_groten(-1)
		return {"ok": true, "charged": true}
	return {"ok": true, "charged": false, "short": true}

static func read_log() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	if not _lens():
		return {"ok": false, "reason": "need_lens"}
	GHTideClock.set_flag("J.logbook_maker")
	var enriched := GHTideClock.reached("F_RUMMAGE_LIGHT_FOR")
	if enriched:
		GHTideClock.set_flag("log_enriched")
	return {"ok": true, "enriched": enriched}

# --- 22:00 ---
static func knock_library() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	if not _hour("A3_2200"):
		return {"ok": false, "reason": "need_2200"}
	GHTideClock.set_flag("library_night_open")
	return {"ok": true}

static func wet_ink() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("library_night_open"):
		return {"ok": false, "reason": "need_library"}
	if not _lens():
		return {"ok": false, "reason": "need_lens"}
	GHTideClock.set_flag("J.note30_hand")
	GHTideClock.set_flag("I.future_pen")
	if GHTideClock.reached("marginalia_complete"):
		GHTideClock.set_flag("ink_enriched")
	return {"ok": true}

static func light_41() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	if not GHTideClock.has_item("I.watcher_lamp"):
		return {"ok": false, "reason": "need_lamp"}
	if not GHTideClock.has_item("I.future_pen") and not _hour("A3_2200"):
		return {"ok": false, "reason": "need_2200_or_pen"}
	GHTideClock.set_flag("lamp41_lit")
	return {"ok": true}

# --- 23:00 ---
static func begin_hold(id: String) -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.S()["hold_id"] = id
	if int(GHTideClock.S().get("hold_" + id, 0)) < 0:
		GHTideClock.S()["hold_" + id] = 0
	return {"ok": true, "progress": hold_progress(id)}

static func hold_progress(id: String) -> int:
	return int(GHTideClock.S().get("hold_" + id, 0))

static func tick_hold(id: String, seconds: int) -> Dictionary:
	if not enabled():
		return _off()
	if String(GHTideClock.S().get("hold_id", "")) != id:
		return {"ok": false, "reason": "need_begin"}
	var n := mini(hold_progress(id) + seconds, HOLD_S)
	GHTideClock.S()["hold_" + id] = n
	var done := n >= HOLD_S
	if done:
		_hold_out(id)
	return {"ok": true, "progress": n, "done": done}

static func cancel_hold(id: String) -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.S()["hold_id"] = ""
	return {"ok": true, "progress": hold_progress(id)}

static func _hold_out(id: String) -> void:
	if id == "song":
		GHTideClock.set_flag("heard_pale_song")
		if not GHTideClock.reached("radio_0915"):
			GHTideClock.set_flag("hummed_waltz")
	elif id == "sentence":
		GHTideClock.set_flag("sentence_finished")

static func hear_song() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	if not GHTideClock.reached("lamp41_lit") or not _hour("A3_2300"):
		return {"ok": false, "reason": "need_2300"}
	begin_hold("song")
	return tick_hold("song", HOLD_S)

static func older_reflection() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("heard_pale_song"):
		return {"ok": false, "reason": "need_song"}
	GHTideClock.set_flag("J.older_reflection")
	if GHTideClock.reached("F_SPIRIT_SIGHT"):
		GHTideClock.set_flag("reflection_sharpened")
	return {"ok": true, "sharpened": GHTideClock.reached("F_SPIRIT_SIGHT"), "pier2_vortex": false}

# --- 00:00 ---
static func form_procession() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("J.older_reflection") or not _hour("A3_0000"):
		return {"ok": false, "reason": "need_midnight"}
	GHTideClock.set_flag("procession_on")
	if not GHTideClock.reached("p2_204"):
		GHTideClock.set_flag("nimbus_ledger_closed")
	if not GHTideClock.reached("p2_219"):
		GHTideClock.set_flag("merriweather_follow")
	GHTideClock.S()["procession_walkers"] = ["nimbus", "echoes", WALKER_3]
	GHTideClock.S()["procession_met_n"] = 3
	return {"ok": true, "met": 3, "third": WALKER_3}

static func red_booth() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("procession_on"):
		return {"ok": false, "reason": "need_procession"}
	if not GHTideClock.has_item("I.binoculars"):
		return {"ok": false, "reason": "need_binoculars"}
	GHTideClock.set_flag("J.red_booth_voice")
	GHTideClock.set_flag("pier1_rang")
	if GHTideClock.reached("p2_205_spliced"):
		GHTideClock.set_flag("beach_booth_rang")
	return {"ok": true}

static func woods_last() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("procession_on"):
		return {"ok": false, "reason": "need_procession"}
	GHTideClock.set_flag("J.woods_last")
	if GHTideClock.reached("p2_157"):
		GHTideClock.set_flag("woods_one_more")
	return {"ok": true}

static func cross() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("procession_on"):
		return {"ok": false, "reason": "need_procession"}
	if not GHTideClock.reached("J.red_booth_voice") or not GHTideClock.reached("J.woods_last"):
		return {"ok": false, "reason": "need_town_side"}
	if not GHTideClock.reached("ferris_saucer_spot") and not _hour("A3_0100"):
		return {"ok": false, "reason": "need_ferris_or_0100"}
	GHTideClock.set_flag("crossing_done")
	return {"ok": true}

# --- 01:00 ---
static func give_rose() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("I.black_rose")
	GHTideClock.set_flag("rose_from_widow")
	return {"ok": true}

static func hold_sentence() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("J.older_reflection") or int(GHTideClock.S().get("procession_met_n", 0)) < 3:
		return {"ok": false, "reason": "need_three"}
	if not GHTideClock.reached("crossing_done"):
		return {"ok": false, "reason": "need_crossing"}
	if not GHTideClock.has_item("I.black_rose"):
		give_rose()
	begin_hold("sentence")
	return tick_hold("sentence", HOLD_S)

static func ring_bell() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("sentence_finished"):
		return {"ok": false, "reason": "need_sentence"}
	GHTideClock.set_flag("tide_right")
	return {"ok": true}

static func choose(which: String) -> Dictionary:
	if not enabled():
		return _off()
	if which != "rest" and which != "stay":
		return {"ok": false, "reason": "need_choice"}
	if not GHTideClock.reached("tide_right"):
		return {"ok": false, "reason": "need_tide_right", "rang_bell": false}
	GHTideClock.set_flag("revenant_" + which)
	return {"ok": true, "choice": which}

static func _chose() -> bool:
	return GHTideClock.reached("revenant_rest") or GHTideClock.reached("revenant_stay")

static func ending_open(n: int) -> bool:
	if n == 6:
		return GHTideClock.reached("sentence_finished")
	if not _chose():
		return false
	if n == 1:
		var lamp := GHTideClock.reached("J.lamp_number") or _journal("lamp_number")
		return lamp and (GHTideClock.reached("toured") or GHTideClock.reached("lighthouse_key_handed")) and GHTideClock.reached("J.logbook_maker")
	if n == 2:
		return _all(["F_SELKIE_KNOWN", "J.watcher_supplies", "J.siren_buoy", "J.not_sirena", "I.white_lace", "J.selkie_reply", "I.atlantean_pearl"])
	if n == 3:
		return _all(["J.psycorp_photo", "J.ghost_photo", "I.psycorp_photo", "I.neon_jar", "I.pages_memo"]) and (GHTideClock.reached("I.corvus_report") or GHTideClock.reached("J.corvus_postscript"))
	if n == 4:
		return _all(["J.mantleby", "J.frog_answers", "J.oliver_reply"]) and _notes()
	if n == 5:
		return _all(["J.keeper_tale", "J.rummage_ship", "J.vane_dream", "I.brother_lantern", "J.vane_reply", "J.rummage_reply", "J.rummage_final"])
	return false

static func _all(ids: Array) -> bool:
	for id in ids:
		if not GHTideClock.reached(String(id)):
			return false
	return true

static func _notes() -> bool:
	for i in range(1, 6):
		if not GHTideClock.reached("J.octo_note_%d" % i):
			return false
	return true

static func _journal(id: String) -> bool:
	return GHJournal.has_entry(id) if GHJournal else false

static func ending_menu() -> Dictionary:
	if not enabled():
		return _off()
	if not _chose():
		return {"ok": false, "reason": "need_choice", "endings": []}
	var open: Array = []
	for n in [1, 2, 3, 4, 5]:
		if ending_open(n):
			open.append(n)
	if ending_open(6):
		open.append(6)
	return {"ok": true, "endings": open}

# --- parallel ---
static func ride_ferris() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	var again := GHTideClock.reached("ferris_saucer_spot")
	if again and GHAct2Chain.purse() < 1:
		return {"ok": false, "reason": "need_groten", "kept": true}
	if again:
		GHAct2Chain.add_groten(-1)
	GHTideClock.set_flag("ferris_saucer_spot")
	GHTideClock.set_flag("ferris_unseen_seat")
	return {"ok": true, "after_crossing": GHTideClock.reached("crossing_done")}

static func saucer_visible() -> bool:
	return GHTideClock.reached("ferris_saucer_spot")

static func throw_popcorn() -> Dictionary:
	var gate := _need_night()
	if not gate.ok:
		return gate
	GHTideClock.S()["throw_stub"] = true
	GHTideClock.set_flag("I.copper_wire")
	return {"ok": true, "thrown": "stub"}

# --- CEC-pending stubs. Ids only. ---
static func stubs() -> Dictionary:
	return {
		"piano": "piano_stub",
		"stage": STAGE_ID,
		"band": BAND_ID,
		"plaque": PLAQUE_ID,
		"epilogue": EPILOGUE_ID,
		"third": WALKER_3,
		"saucer_before_ferris": false,
	}

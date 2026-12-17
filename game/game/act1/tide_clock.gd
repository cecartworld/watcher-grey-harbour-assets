class_name GHTideClock
extends RefCounted
## S3 / A1-TH1. Milestone clock (PUZZLES §1.3). Time moves only when a story beat or a rest spot fires
## a milestone. Act 3's A3_NIGHT hour clock is not part of this round.
## Store: Globals.watcher_flags["act1"] (saved with the game). Off with the rest of the spine: GH_ACT1_SPINE=0.

const DAY1 := ["T_DAY1_LOW", "T_DAY1_HIGH", "T_DAY1_DUSK"]

static func _globals() -> Node:
	var ml := Engine.get_main_loop()
	return ml.root.get_node_or_null("Globals") if ml is SceneTree else null

static func _flags() -> Dictionary:
	var g := _globals()
	if g and g.get("watcher_flags") is Dictionary:
		return g.watcher_flags
	if not Engine.has_meta("gh_act1_fallback"):
		Engine.set_meta("gh_act1_fallback", {})
	return Engine.get_meta("gh_act1_fallback")

static func _fresh() -> Dictionary:
	return {"tide": "T_DAY1_LOW", "day": 1, "night_n": 0, "deep_n": 0, "deep_open": false,
		"bottle_n": 1, "flags": {"T_DAY1_LOW": true}}

static func S() -> Dictionary:
	var root := _flags()
	if not root.has("act1") or not (root["act1"] is Dictionary):
		root["act1"] = _fresh()
	return root["act1"]

static func reset() -> void:
	_flags()["act1"] = _fresh()
	var g := _globals()
	if g and g.get("act") != null:
		g.act = 1

static func current() -> String:
	return String(S().tide)

static func day() -> int:
	return int(S().day)

static func reached(id: String) -> bool:
	if id in DAY1:
		return DAY1.find(current()) >= DAY1.find(id)
	return bool(S().flags.get(id, false))

static func set_flag(id: String) -> void:
	S().flags[id] = true

static func has_item(id: String) -> bool:
	return reached(id)

static func fire(id: String) -> Dictionary:
	if id == "A3_NIGHT" or id.begins_with("A3_"):
		return _a3(id)
	if id == "T_DAY1_HIGH":
		return _high()
	if id == "T_DAY1_DUSK":
		if not reached("T_DAY1_HIGH"):
			_high()
		return _dusk()
	if id == "T_NIGHT":
		if not reached("T_DAY1_DUSK"):
			return {"ok": false, "already": false, "id": id}
		return _night()
	if id == "T_DEEP_NIGHT":
		if not bool(S().deep_open):
			return {"ok": false, "already": false, "id": id}
		return _deep()
	if id == "T_DAY":
		if not reached("T_DAY1_DUSK"):
			return {"ok": false, "already": false, "id": id}
		return _day()
	set_flag(id)
	return {"ok": true, "already": false, "id": id}

static func _whale() -> void:
	set_flag("W_WHALE_BREACH")
	S().flags["W_WHALE_BREACH_N"] = int(S().flags.get("W_WHALE_BREACH_N", 0)) + 1

static func _high() -> Dictionary:
	if reached("T_DAY1_HIGH"):
		return {"ok": true, "already": true, "id": "T_DAY1_HIGH"}
	S().tide = "T_DAY1_HIGH"
	set_flag("T_DAY1_HIGH")
	set_flag("W_BOTTLE_1")
	_whale()
	return {"ok": true, "already": false, "id": "T_DAY1_HIGH"}

static func _dusk() -> Dictionary:
	if current() == "T_DAY1_DUSK":
		return {"ok": true, "already": true, "id": "T_DAY1_DUSK"}
	S().tide = "T_DAY1_DUSK"
	set_flag("T_DAY1_DUSK")
	_whale()
	if GHAct1Chain.free_build_end():
		GHAct1Chain.show_end_card()
	else:
		_open_act(2)
	return {"ok": true, "already": false, "id": "T_DAY1_DUSK"}

static func _open_act(n: int) -> void:
	var g := _globals()
	if g == null or g.get("act") == null:
		return
	if int(g.act) >= n:
		return
	g.act = n
	if g.has_signal("act_changed"):
		g.act_changed.emit(n)

static func _night() -> Dictionary:
	var n := int(S().night_n) + 1
	S().night_n = n
	S().deep_open = true
	set_flag("T_NIGHT")
	set_flag("T_NIGHT_%d" % n)
	_whale()
	return {"ok": true, "already": false, "id": "T_NIGHT_%d" % n}

static func _deep() -> Dictionary:
	var n := int(S().deep_n) + 1
	S().deep_n = n
	S().deep_open = false
	set_flag("T_DEEP_NIGHT")
	set_flag("T_DEEP_NIGHT_%d" % n)
	return {"ok": true, "already": false, "id": "T_DEEP_NIGHT_%d" % n}

## First call after dusk is Act 2 day 2 (day 1 was the beach). Flags only: no spawns.
static func _day() -> Dictionary:
	S().day = day() + 1
	var d := day()
	set_flag("T_DAY")
	set_flag("T_DAY_%d" % d)
	if not reached("W_CRATE"):
		set_flag("W_CRATE")
	set_flag("W_FINKMAN")
	set_flag("W_FINKMAN_%d" % d)
	set_flag("W_PAPER")
	set_flag("W_PAPER_%d" % d)
	set_flag("W_WALRUS_DIVE")
	if d % 2 == 0:
		set_flag("W_MARKET_DAY")
		set_flag("W_MARKET_DAY_%d" % d)
		var b := int(S().bottle_n) + 1
		S().bottle_n = b
		set_flag("W_BOTTLE_%d" % b)
	if d % 3 == 0:
		set_flag("W_TOURISTS")
		set_flag("W_TOURISTS_%d" % d)
		set_flag("W_SEAHORSE")
	if d % 2 == 0 or d % 3 == 0:
		set_flag("W_FERRY")
		set_flag("W_FERRY_%d" % d)
	_whale()
	return {"ok": true, "already": false, "id": "T_DAY_%d" % d}

const A3_MARKS := ["A3_2100", "A3_2200", "A3_2300", "A3_0000", "A3_0100", "A3_0130", "A3_0200"]

static func a3_on() -> bool:
	return OS.get_environment("GH_ACT3_SPINE") != "0"

static func _a3(id: String) -> Dictionary:
	if not a3_on():
		return {"ok": false, "already": false, "id": id}
	if id == "A3_NIGHT":
		var already := reached("A3_NIGHT")
		set_flag("A3_NIGHT")
		_a3_to(0)
		return {"ok": true, "already": already, "id": id}
	var at := A3_MARKS.find(id)
	if at < 0 or not reached("A3_NIGHT"):
		return {"ok": false, "already": false, "id": id}
	var had := reached(id)
	_a3_to(at)
	return {"ok": true, "already": had, "id": id}

static func _a3_to(at: int) -> void:
	for i in range(at + 1):
		set_flag(A3_MARKS[i])
	S()["a3_at"] = at

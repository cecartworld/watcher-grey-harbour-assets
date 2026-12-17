class_name GHAct1Chain
extends Node
## Act 1 spine beats that sit on the clock: P1.01 hand-over, P1.02 ask, P1.04 crab hook,
## P1.05 dues, P1.06 Form 8 at the lunch table. The Bureau is never entered.
## Thomasina's walk and the card art belong to other builders; receptionist_play and make_card() are the hooks.
## Off: GH_ACT1_SPINE=0 (journal pickup, lenses, crabs, gates and cast all go back to the previous flow).

const CANT_LIFT := "Waterlogged. I can't lift it. The Watcher can. I should tell him it's by the ladder."
const WRING := "He walks over, coat flapping, wrings the journal out, and reads a page."
const KEEP_IT := "Keep it, until some of my questions are answered."
const ASK_LINE := "May I see what you see?"
const ASK_OK := "He lets me stand at his shoulder. The brass stays on his neck."
const BINOC_GAG := "Mine. You may look; you may not keep."
const NO_NUMBER := "We'd tell you, but you didn't take a number."
const HARD_UP := "A clerk, around the candy: \"Library hours are the high tide, dear. We're hard up for quiet, and the water is the only clerk who keeps them.\""
const DRAWER_LOOK := "A card in the drawer: \"Salvoltarr, due Jul 30, 1822.\" The ink is older than the pier."
const ASK_JOURNAL := "Thomasina Pâris taps the table. \"And the book, dear. The sand likes a signature it already knows.\""
const ON_HER_WAY := "Thomasina Pâris is coming out the front door."
const CARD_LEFT := "Thomasina Pâris leaves a notecard on the lunch table."
const STAMP := "She takes the card, stamps it, and leaves the harbour pass on the table. \"Cause of death?\" \"Pending.\" \"Excellent.\""
const FORM := "FORM 8 — Permit to Leave the Beach\nName: ________\nCause of death: Pending\nSign on the X."
const FORM12 := "FORM 12 — Widowed, Regrettably\nName: ________\nSign on the X."
const LUNCH_LOOK := "A crab-sized table outside the Bureau. Nobody goes in. The clerks eat here."

static var receptionist_play: Callable = Callable()
static var _pockets: Array = []
static var _card_host: Control = null

var world: Node3D

static func enabled() -> bool:
	return OS.get_environment("GH_ACT1_SPINE") != "0"

static func attach(w: Node3D) -> GHAct1Chain:
	var m: Node3D = w.main
	if m.has_node("Act1Spine"):
		var have := m.get_node("Act1Spine") as GHAct1Chain
		have.bind(w)
		return have
	var n := GHAct1Chain.new()
	n.name = "Act1Spine"
	m.add_child(n)
	n.bind(w)
	return n

func bind(w: Node3D) -> void:
	world = w
	if not enabled():
		return
	var bench: Node = w.main.get_node_or_null("Old_wooden_bench")
	if bench:
		bench.set_meta("rest_spot", "beach_bench")
		bench.set_meta("npc_id", "BeachBench")
		bench.set_meta("npc_kind", "beach_bench")
		bench.set_meta("handler", self)
	_hotspot(w, "Hook_CardDrawer", "Card drawer", "card_drawer", GHLayoutV4.LIBRARY + Vector3(0.4, 0.6, 0.2), Vector3(0.5, 0.35, 0.3), DRAWER_LOOK)
	_bind_brautigan(w)

func _lunch_pos(w: Node3D) -> Vector3:
	var spot: Node3D = w.main.find_child("BUREAU_LunchSpot", true, false) as Node3D
	if spot:
		return spot.global_position + Vector3(0, 0.35, 0)
	return Vector3(39.3, 0.45, 30.6)

func _hotspot(w: Node3D, node_name: String, label: String, kind: String, pos: Vector3, size: Vector3, look: String) -> void:
	if w.main.has_node(node_name):
		return
	var hs := GHHotspot.new()
	hs.setup(label, Vector3.ZERO, size, look, "", false)
	hs.name = node_name
	hs.collision_layer = 1 << (w.HOTSPOT_LAYER - 1)
	hs.collision_mask = 0
	hs.monitoring = false
	w.main.add_child(hs)
	hs.global_position = pos
	hs.set_meta("npc_id", node_name)
	hs.set_meta("npc_kind", kind)
	hs.set_meta("handler", self)
	hs.set_meta("talkable", kind == "card_drawer")

func interact(kind: String, verb: String) -> Array:
	if kind == "beach_bench":
		if verb == "use":
			return GHRestSpot.use("beach_bench")
		return []
	if kind == "lunch_table":
		if verb == "look":
			return [LUNCH_LOOK]
		if verb == "use":
			return ["They'd talk, if I had something sweet and had seen them at it."]
		return []
	if kind == "card_drawer":
		if verb == "look":
			return [DRAWER_LOOK]
		if verb in ["use", "talk", "take"]:
			return forgive_salvoltar().lines
		return []
	if kind == "form_card":
		if verb == "look":
			return [FORM]
		if verb == "use":
			return use_card("form8")
		return []
	return []

static func spot_journal() -> void:
	GHTideClock.set_flag("journal_spotted")

static func hover_journal() -> String:
	if enabled() and not GHTideClock.reached("journal_handed"):
		return "Tell the Watcher"
	return ""

static func hover_watcher() -> String:
	if not enabled():
		return ""
	if GHTideClock.reached("journal_handed") and GHTideClock.reached("journal_return_said") and not lenses_ready():
		return ASK_LINE
	if GHTideClock.reached("journal_spotted") and not GHTideClock.reached("journal_handed"):
		return "Your journal's by the ladder."
	return ""

static func take_journal() -> Dictionary:
	spot_journal()
	return {"ok": false, "lines": [CANT_LIFT]}

static func talk_watcher() -> Dictionary:
	if not GHTideClock.reached("journal_handed"):
		if not GHTideClock.reached("journal_spotted"):
			return {"ok": false, "handled": false, "lines": ["He watches the lighthouse. I haven't told him where it is."]}
		GHTideClock.set_flag("journal_handed")
		GHTideClock.set_flag("I.journal")
		queue_pocket("Journal")
		return {"ok": true, "walk": true, "lines": [WRING, KEEP_IT]}
	if not GHTideClock.reached("journal_return_said"):
		GHTideClock.set_flag("journal_return_said")
		return {"ok": true, "lines": [KEEP_IT]}
	if not lenses_ready():
		GHTideClock.set_flag("F_LENSES")
		return {"ok": true, "lines": [ASK_OK]}
	return {"ok": false, "handled": false, "lines": []}

static func lenses_ready() -> bool:
	return GHTideClock.reached("F_LENSES")

static func binoculars_blocked() -> String:
	if not enabled() or lenses_ready():
		return ""
	return BINOC_GAG

static func note_lunch_seen() -> void:
	GHTideClock.set_flag("lunch_seen")

static func set_holding_jelly(on: bool) -> void:
	if on:
		GHTideClock.set_flag("holding_jelly")
	else:
		GHTideClock.S().flags.erase("holding_jelly")

static func holding_jelly() -> bool:
	if GHTideClock.reached("holding_jelly"):
		return true
	var ml := Engine.get_main_loop()
	var inv = ml.root.get_node_or_null("I") if ml is SceneTree else null
	if inv and inv.has_method("is_item_in_inventory"):
		return bool(inv.is_item_in_inventory("JellyJoy"))
	return false

## Which of the three high-tide conditions is still missing. "" when the gate can be tried or is already open.
static func high_tide_gap() -> String:
	if GHTideClock.reached("p104_done") or GHTideClock.reached("T_DAY1_HIGH"):
		return ""
	if not lenses_ready():
		return "lenses"
	if not GHTideClock.reached("lunch_seen"):
		return "lunch"
	if not holding_jelly():
		return "jelly"
	return ""

## T1 is the nudge. T2 names the action. A new missing piece starts again at T1.
static func tide_hint() -> Dictionary:
	var gap := high_tide_gap()
	if gap == "":
		return {"tier": 0, "gap": "", "text": ""}
	var flags: Dictionary = GHTideClock.S().flags
	if String(flags.get("tide_hint_gap", "")) != gap:
		flags["tide_hint_gap"] = gap
		flags["tide_hint_tier"] = 0
	var tier := mini(int(flags.get("tide_hint_tier", 0)) + 1, 2)
	flags["tide_hint_tier"] = tier
	var text := _tide_line(gap, tier)
	flags["tide_hint_text"] = text
	return {"tier": tier, "gap": gap, "text": text}

static func _tide_line(gap: String, tier: int) -> String:
	if gap == "lenses":
		return "The man at the pier end sees farther than I do. I should ask him." if tier == 1 else "Say to the Watcher: May I see what you see?"
	if gap == "lunch":
		return "The clerks eat somewhere a longer eye could find." if tier == 1 else "Raise the Watcher's lenses and look at the Bureau lunch table."
	if gap == "jelly":
		return "Sweets fall on the beach. The crowd never takes all of them." if tier == 1 else "Pick up a Jelly Joy on the sand. Three fall each day, and one is always left."
	return ""

## Three drops a day. Missing the rush still leaves one. A new day refills the three. The candy is never lost.
static func claim_jelly() -> Dictionary:
	_jelly_day()
	if holding_jelly():
		return {"ok": true, "already": true, "left": jelly_drops_left(), "lines": ["I already have a Jelly Joy. The sky will drop more."]}
	var n := int(GHTideClock.S().flags.get("jelly_drops", 0))
	GHTideClock.S().flags["jelly_drops"] = mini(n + 1, 3)
	set_holding_jelly(true)
	var line := "A Jelly Joy on the sand. The crowd left it." if n >= 3 else "A Jelly Joy, before the crowd finishes."
	return {"ok": true, "already": false, "left": jelly_drops_left(), "lines": [line]}

static func jelly_drops_left() -> int:
	_jelly_day()
	return 3 - int(GHTideClock.S().flags.get("jelly_drops", 0))

static func _jelly_day() -> void:
	var d := GHTideClock.day()
	if int(GHTideClock.S().get("jelly_day", -1)) == d:
		return
	GHTideClock.S()["jelly_day"] = d
	GHTideClock.S().flags["jelly_drops"] = 0

static func offer_jelly() -> Dictionary:
	var gap := high_tide_gap()
	if gap != "":
		var h := tide_hint()
		var lines := [NO_NUMBER]
		if String(h.get("text", "")) != "":
			lines.append(h.text)
		return {"ok": false, "gap": gap, "lines": lines}
	if GHTideClock.reached("p104_done"):
		return {"ok": true, "already": true, "lines": ["They are still talking. The tide has made up its mind."]}
	GHTideClock.set_flag("p104_done")
	GHTideClock.fire("T_DAY1_HIGH")
	GHJournal.trigger("overheard:BureauCrab", false)
	return {"ok": true, "lines": [HARD_UP]}

static func forgive_salvoltar() -> Dictionary:
	if not GHTideClock.reached("T_DAY1_HIGH"):
		return {"ok": false, "lines": ["The under-pier steps are still dry sand. The library door is not a door yet."]}
	if GHTideClock.reached("p105_done"):
		return {"ok": true, "already": true, "lines": ["The debt is already forgiven."]}
	GHTideClock.set_flag("p105_done")
	GHTideClock.set_flag("I.tide_table")
	GHTideClock.set_flag("I.groten_bookmark")
	queue_pocket("TideTable")
	queue_pocket("GrotenBookmark")
	GHJournal.trigger("overheard:OctopusLibrarian", false)
	return {"ok": true, "lines": ["She stamps the card closed. \"Scuttlebutt, dear. A machine can owe a library a lifetime.\""]}

static func give_item(item: String, kind: String) -> Variant:
	if not enabled() or item == "":
		return null
	if kind in ["lunch_table", "thomasina", "receptionist", "form_card"]:
		if _find(null, LUNCH_HOOK) == null:
			_warn(LUNCH_HOOK)
	if item == "JellyJoy" and kind == "crab":
		return offer_jelly()
	if item == "TideTable" and kind in ["lunch_table", "thomasina", "receptionist", "crab", "form_card"]:
		return _with_journal_then_form()
	if item == "Journal" and kind in ["lunch_table", "thomasina", "receptionist", "form_card"]:
		if not GHTideClock.has_item("I.tide_table"):
			return {"ok": false, "waiting": false, "lines": ["The journal alone isn't the form. The tide table first."]}
		return _with_journal_then_form()
	return null

static func _with_journal_then_form() -> Dictionary:
	if not GHTideClock.has_item("I.tide_table"):
		return {"ok": false, "waiting": false, "lines": ["She waits. The form wants a tide table."]}
	if not GHTideClock.has_item("I.journal"):
		return {"ok": false, "waiting": false, "lines": [ASK_JOURNAL]}
	return _begin_form()

static func _begin_form() -> Dictionary:
	if GHTideClock.has_item("I.harbour_pass"):
		return {"ok": true, "waiting": false, "lines": ["The pass is already on the table."]}
	var table := _find(null, "BureauOfSand/LunchTable")
	if table and table.has_method("receptionist_play"):
		table.call("receptionist_play", "8")
		return {"ok": true, "waiting": true, "lines": [ON_HER_WAY]}
	if table == null:
		_warn("BureauOfSand/LunchTable")
	if receptionist_play.is_valid():
		receptionist_play.call("8")
		return {"ok": true, "waiting": true, "lines": [ON_HER_WAY]}
	return card_delivered()

static func card_delivered() -> Dictionary:
	GHTideClock.set_flag("form8_card")
	_bind_card()
	return {"ok": true, "waiting": false, "lines": [CARD_LEFT], "card": {"form": "8", "text": FORM, "sign": "X"}}

static func _spine() -> GHAct1Chain:
	var ml := Engine.get_main_loop()
	if not (ml is SceneTree):
		return null
	return ml.root.find_child("Act1Spine", true, false) as GHAct1Chain

## PR #29 node paths. Missing: warn once and leave the flag step running.
const LUNCH_HOOK := "BureauOfSand/LunchTable/Hook_lunch_table"
const CARD_HOOKS := ["BureauOfSand/LunchTable/FormCard_form8", "BureauOfSand/LunchTable/FormCard_form12"]
static var _missing_warned := {}

func _bind_brautigan(w: Node3D) -> void:
	# #29 owns the lunch hotspot (handler, kind, id). The spine does not rewrite that meta.
	if GHAct1Chain._find(w, LUNCH_HOOK) == null:
		GHAct1Chain._warn(LUNCH_HOOK)
	GHAct1Chain._bind_card(w)

static func _bind_card(w = null) -> void:
	var found := false
	for path in CARD_HOOKS:
		var card := _find(w, path)
		if card == null:
			continue
		found = true
		card.set_meta("npc_kind", "form_card")
		card.set_meta("npc_id", path)
	if not found:
		_warn(CARD_HOOKS[0])

static func _find(w, path: String) -> Node:
	var main: Node = null
	if w != null and w.get("main") != null:
		main = w.main
	if main == null:
		var spine := _spine()
		if spine and spine.world:
			main = spine.world.main
	if main == null:
		var ml := Engine.get_main_loop()
		if ml is SceneTree:
			main = (ml as SceneTree).root.find_child("Main", true, false)
	if main == null:
		return null
	return main.get_node_or_null(path)

static func _warn(path: String) -> void:
	if _missing_warned.has(path):
		return
	_missing_warned[path] = true
	push_warning("GHAct1Chain: %s is not in the tree. Hotspot bind is a no-op; the flag step still runs." % path)

## The card is on the table. Using it opens the close-up (A1-TH15). The X signs; Close or Esc puts it down.
static func use_card(form_id: String) -> Array:
	if form_id == "form12":
		if not GHTideClock.reached("form12_card"):
			return ["There's no second card on the table."]
		_show_card("form12")
		return [FORM12]
	if not GHTideClock.reached("form8_card"):
		return ["There's no card on the table."]
	_show_card("form8")
	return [FORM]

static func card_open() -> bool:
	return _card_host != null and is_instance_valid(_card_host)

static func card_host() -> Control:
	return _card_host if card_open() else null

static func dismiss_card() -> void:
	if not card_open():
		_card_host = null
		return
	var host := _card_host
	_card_host = null
	var layer = host.get_meta("layer", null)
	if is_instance_valid(host):
		host.queue_free()
	if layer != null and is_instance_valid(layer):
		layer.queue_free()

## The X on the close-up. Form 8 stamps the pass and fires dusk; Form 12 stamps the permit.
static func press_sign(form_id: String = "") -> Dictionary:
	var fid := form_id
	if fid == "" and card_open():
		fid = String(_card_host.get_meta("form_id", "form8"))
	if fid == "":
		fid = "form8"
	var result: Dictionary = GHAct2Chain.sign_form12() if fid == "form12" else sign_form()
	if bool(result.get("ok", false)):
		dismiss_card()
	return result

static func _show_card(form_id: String) -> void:
	dismiss_card()
	var ml := Engine.get_main_loop()
	if not (ml is SceneTree):
		return
	var layer := CanvasLayer.new()
	layer.layer = 100
	layer.name = "FormCardCloseup"
	(ml as SceneTree).root.add_child(layer)
	var card := make_card(form_id)
	card.set_meta("layer", layer)
	layer.add_child(card)
	_card_host = card

static func sign_form() -> Dictionary:
	_bind_card()
	if not GHTideClock.reached("form8_card"):
		return {"ok": false, "lines": ["There's no card on the table."]}
	if not GHTideClock.has_item("I.harbour_pass"):
		GHTideClock.set_flag("I.harbour_pass")
		queue_pocket("HarbourPass")
		GHTideClock.fire("T_DAY1_DUSK")
	return {"ok": true, "lines": [STAMP]}

static func make_card(form_id: String = "form8") -> Control:
	var fid := "form12" if form_id == "form12" else "form8"
	var root := Control.new()
	root.name = "FormCardCloseup"
	var esc := GDScript.new()
	esc.source_code = "extends Control\nfunc _unhandled_input(ev: InputEvent) -> void:\n\tif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_ESCAPE:\n\t\tGHAct1Chain.dismiss_card()\n\t\tget_viewport().set_input_as_handled()\n"
	esc.reload()
	root.set_script(esc)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_right = 1280
	root.offset_bottom = 720
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_meta("form_id", fid)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.06, 0.08, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	var panel := Panel.new()
	panel.name = "CardSheet"
	panel.position = Vector2(360, 170)
	panel.size = Vector2(560, 380)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#efe4cc")
	paper.set_corner_radius_all(6)
	paper.content_margin_left = 28
	paper.content_margin_right = 28
	paper.content_margin_top = 24
	paper.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", paper)
	root.add_child(panel)
	var label := Label.new()
	label.name = "CardText"
	label.text = FORM12 if fid == "form12" else FORM
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(36, 32)
	label.size = Vector2(488, 200)
	label.add_theme_color_override("font_color", Color("#2a2219"))
	label.add_theme_font_size_override("font_size", 26)
	panel.add_child(label)
	var mark := Button.new()
	mark.name = "SignX"
	mark.text = "X"
	mark.position = Vector2(36, 250)
	mark.size = Vector2(88, 64)
	mark.add_theme_font_size_override("font_size", 32)
	mark.pressed.connect(func(): press_sign(fid))
	panel.add_child(mark)
	var hint := Label.new()
	hint.text = "Sign on the X"
	hint.position = Vector2(140, 268)
	hint.size = Vector2(240, 36)
	hint.add_theme_color_override("font_color", Color("#2a2219"))
	hint.add_theme_font_size_override("font_size", 20)
	panel.add_child(hint)
	var shut := Button.new()
	shut.name = "CloseCard"
	shut.text = "Close"
	shut.position = Vector2(400, 258)
	shut.size = Vector2(120, 48)
	shut.pressed.connect(func(): dismiss_card())
	panel.add_child(shut)
	return root

static func queue_pocket(script_name: String) -> void:
	if script_name not in _pockets:
		_pockets.append(script_name)

static func flush_pockets() -> void:
	var names: Array = _pockets.duplicate()
	_pockets.clear()
	var ml := Engine.get_main_loop()
	if not (ml is SceneTree):
		return
	var inv = ml.root.get_node_or_null("I")
	var c = ml.root.get_node_or_null("C")
	if inv == null or c == null or c.get("player") == null:
		return
	for n in names:
		if inv.is_item_in_inventory(String(n)):
			continue
		var inst = inv.get_item_instance(String(n))
		if inst:
			await inv.add_item(inst)

static func play_fetch(world: Node3D) -> void:
	if world == null or bool(world.get("act3")):
		return
	var watcher: Node3D = world.main.get_node_or_null("Watcher") as Node3D
	if watcher == null:
		return
	var home := watcher.global_position
	var dest := Vector3(37.7, home.y, 31.5)
	var lump: Node3D = world.main.get_node_or_null("Watchers_Journal") as Node3D
	if lump:
		dest = Vector3(lump.global_position.x, home.y, lump.global_position.z)
	await _glide(watcher, dest)
	await _glide(watcher, home)

static func _glide(body: Node3D, to: Vector3) -> void:
	var guard := 0
	while body.global_position.distance_to(to) > 0.45 and guard < 400:
		var step := to - body.global_position
		body.global_position += step.normalized() * minf(0.85, step.length())
		await body.get_tree().physics_frame
		guard += 1
	body.global_position = to

class_name GHWatcherTalk
extends CanvasLayer
## The Watcher conversation as a Popochiu dialog (step 1 of the handoff).
## - Tree: GHWatcherTree over the canon res://dialogue/watcher.json (same ids as the demo).
## - Watcher line: murky subtitle panel ("The Watcher") + his recorded voice on the Voice bus, music ducked.
## - Revenant replies: Popochiu inline dialog (D.show_inline_dialog) in the 9-verb dialog menu.
## - Topics persist: flags in Globals.watcher_flags (saved by Popochiu).
## - Canon: only the Watcher can see the Revenant (Globals.can_see_revenant).
## - PROTOTYPE ONLY: an optional "Speak freely" choice opens the demo's local-AI free-talk
##   (res://scripts/llm_client.gd). Shown only when Globals.free_talk_enabled() (debug builds / project
##   setting grey_harbour/prototype_free_talk). The shipped game must not depend on it.

signal finished

const FREE_TALK_TEXT := "[PROTOTYPE] Speak freely... (local AI)"
const LLM := preload("res://scripts/llm_client.gd")

var tree: GHWatcherTree
var shown: Array[String] = []      # line ids shown this conversation (tests)
var _panel: PanelContainer
var _name: Label
var _text: Label
var _voice: AudioStreamPlayer
var _llm: Node

func _init() -> void:
	layer = 5
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.10, 0.12, 0.86)      # murky grey-blue
	sb.border_color = Color(0.36, 0.31, 0.25)         # weathered brown
	sb.set_border_width_all(2); sb.set_content_margin_all(18); sb.set_corner_radius_all(4)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.anchor_left = 0.12; _panel.anchor_right = 0.88; _panel.anchor_top = 0.04
	_panel.offset_top = 0
	add_child(_panel)
	var vb := VBoxContainer.new(); _panel.add_child(vb)
	_name = Label.new(); _name.text = "The Watcher"
	_name.add_theme_color_override("font_color", Color(0.62, 0.68, 0.74)); _name.add_theme_font_size_override("font_size", 26)
	_text = Label.new(); _text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_color_override("font_color", Color(0.86, 0.83, 0.76)); _text.add_theme_font_size_override("font_size", 32)
	vb.add_child(_name); vb.add_child(_text)
	_panel.visible = false
	_voice = AudioStreamPlayer.new()
	add_child(_voice)

func _ready() -> void:
	var bus := "Voice"
	if AudioServer.get_bus_index(bus) < 0 and has_node("/root/HarbourAudio"):
		var ha = get_node("/root/HarbourAudio")
		if ha.has_method("ensure_voice_bus"): ha.ensure_voice_bus()
	_voice.bus = bus if AudioServer.get_bus_index(bus) >= 0 else "Master"
	tree = GHWatcherTree.new(Globals.watcher_flags)

## Run the whole conversation (await it). entry "" = first meeting or return greeting.
func run(entry := "") -> void:
	_duck(true)
	var id := tree.resolve(entry if entry != "" else tree.entry())
	while id != "":
		var n: Dictionary = tree.nodes[id]
		if tree.node_type(n) != "menu":
			show_line(id)
		var nx := tree.follow(n)
		match nx.kind:
			"choices":
				var ch: Array = nx.choices
				var texts: Array = ch.map(func(c): return str(c["text"]))
				if Globals.free_talk_enabled(): texts.append(FREE_TALK_TEXT)
				var opt: PopochiuDialogOption = await D.show_inline_dialog(texts)
				var i := int(opt.id)
				if i >= ch.size():
					await free_talk()
					continue          # back to the same menu
				_voice.stop()
				tree.set_flag(ch[i].get("set_flag"))
				id = tree.resolve(str(ch[i]["next"]))
			"continue":
				await D.show_inline_dialog(["Continue."])
				_voice.stop(); id = nx.next
			_:
				await D.show_inline_dialog(["Step back."])
				id = ""
	_voice.stop()
	_panel.visible = false
	_duck(false)
	finished.emit()
	queue_free()

func show_line(id: String) -> void:
	var n: Dictionary = tree.nodes[id]
	tree.set_flag(n.get("set_flag"))
	tree.set_flag("met_watcher")
	shown.append(id)
	_panel.visible = true
	_name.text = "The Watcher"
	_text.text = str(n.get("text", ""))
	var p := tree.voice_path(n)
	_voice.stop()
	if ResourceLoader.exists(p):
		_voice.stream = load(p); _voice.play()
	print("[watcher_talk] %s: %s" % [id, _text.text.replace("\n", " / ")])

## PROTOTYPE ONLY. Free-text chat with the demo's LLM client (local server per npc_config.cfg [llm]).
func free_talk() -> void:
	_voice.stop()
	if _llm == null:
		_llm = LLM.new(); add_child(_llm)
	var box := VBoxContainer.new()
	box.anchor_left = 0.2; box.anchor_right = 0.8; box.anchor_top = 0.62
	add_child(box)
	var tag := Label.new()
	tag.text = "PROTOTYPE: local-AI free-talk. Not canon, not voiced, not in the shipped game. Empty line = back."
	tag.add_theme_color_override("font_color", Color(0.85, 0.55, 0.4))
	var le := LineEdit.new(); le.placeholder_text = "Say something to the Watcher..."
	box.add_child(tag); box.add_child(le)
	_name.text = "The Watcher (free-talk prototype)"
	le.grab_focus()
	while true:
		var said: String = await le.text_submitted
		le.clear()
		if said.strip_edges() == "": break
		_text.text = "..."
		_llm.ask(said)
		var r: Array = await _llm.reply_ready
		_text.text = str(r[0]) if r.size() > 0 else "..."
	box.queue_free()
	_name.text = "The Watcher"

func _duck(on: bool) -> void:
	var ha := get_node_or_null("/root/HarbourAudio")
	if ha and ha.has_method("duck_for_dialogue"): ha.duck_for_dialogue(on)

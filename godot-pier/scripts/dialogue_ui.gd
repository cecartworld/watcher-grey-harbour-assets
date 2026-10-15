extends CanvasLayer
## Prompt + dialogue box. Built in code so it is easy to restyle in one place.
## Two modes: preset (scripts/dialogue_runner.gd: the Watcher's lines plus choice buttons; mouse, touch, keys 1-9,
## gamepad) and the debug LLM mode (free text in the LineEdit). Barks show as a subtitle while the box is closed.
## Voiced lines type out on the clip's own clock (voice_clock = DialogueRunner.voice_position): the text's phrases are
## paired with the clip's speech spans (align_phrases()); group k types over span k and holds through the pause
## after it (reveal_count()), so the words
## appear as he says them; without spans they type evenly over the clip. Advance (tap / click the
## text, Space, Enter, gamepad A) first completes the text, then asks the runner to stop the audio
## (advance_requested). Touch: tap the prompt to speak, tap the text to advance, "Step back" closes the box.

signal submitted(text: String)
signal closed
signal choice_picked(index: int)
signal advance_requested           # the text is complete: the runner skips the audio / continues
signal speak_requested             # the prompt was tapped / clicked (touch has no E key)

var prompt_label: Label
var panel: PanelContainer
var log_label: RichTextLabel
var input: LineEdit
var thinking_label: Label
var hint_label: Label
var choice_box: HFlowContainer
var bark_label: Label
var is_open := false
var preset := false
var _bark_t := 0.0
var _think_t := 0.0
var _typing := ""
var _typed := 0.0
var _log_bbcode := ""             # the whole conversation (kept for the record; the box shows one page of it)
const LOG_FONT_SIZE := 19
const LOG_LINES := 5                # page height in lines: the longest line (212 chars) + its question fit at 1280 wide
var _page_player := ""             # bbcode of the player's line on the page ("" = none)
var _page_line := ""               # the Watcher's line on the page (plain text, whole)
var _page_shown := 0                # characters of it revealed so far
var _pages_key := ""               # cache key of _page_starts (line, player line, text area size)
var _page_starts: Array = [0]       # where each page of a line too long for the box starts
var _page_with_player := true       # the player's line still fits on the page with the Watcher's
var _type_cps := 38.0              # characters per second for the current line (paced to its clip when voiced)
var voice_clock: Callable          # seconds into the playing clip, -1 when quiet (set by the runner)
var _spans: Array = []             # speech spans [[start, end], ...] of the line typing now ([] = even pace)
var _ends: Array = []              # character index where each phrase of that line ends
var _delay := 0.0
var _voiced := false
var _clock_seen := false
var voice_active := false          # set by the runner while a voiced line plays
var touch := false                 # a touch screen: touch wording in the prompt and hint
var close_button: Button
var _advance_ms := -1000
var _prompt_press := false


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	prompt_label = Label.new()
	prompt_label.text = "[E]  speak with the Watcher"
	prompt_label.add_theme_font_size_override("font_size", 22)
	prompt_label.add_theme_color_override("font_color", Color(0.93, 0.9, 0.82))
	prompt_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	prompt_label.add_theme_constant_override("shadow_offset_x", 2)
	prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.offset_top = -90
	prompt_label.offset_bottom = -50
	prompt_label.offset_left = -300
	prompt_label.offset_right = 300
	prompt_label.visible = false
	prompt_label.mouse_filter = Control.MOUSE_FILTER_STOP   # tap / click the prompt to speak (phones, mouse)
	prompt_label.gui_input.connect(_on_prompt_input)
	root.add_child(prompt_label)
	touch = DisplayServer.is_touchscreen_available()
	if touch:
		prompt_label.text = "Tap to speak with the Watcher"

	panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.08, 0.86)
	sb.border_color = Color(0.78, 0.55, 0.25, 0.65)
	sb.set_border_width_all(1)
	sb.border_width_top = 2
	sb.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", sb)
	panel.anchor_left = 0.16
	panel.anchor_right = 0.84
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_top = -250
	panel.offset_bottom = -24
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN   # extra choice rows push the box up, not off screen
	panel.visible = false
	root.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "THE WATCHER"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(0.85, 0.62, 0.32))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	close_button = Button.new()          # touch has no Esc: a way out at any point in a chain
	close_button.text = "Step back"
	close_button.flat = true
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.custom_minimum_size = Vector2(96, 34)
	close_button.add_theme_font_size_override("font_size", 14)
	close_button.add_theme_color_override("font_color", Color(0.6, 0.63, 0.67))
	close_button.pressed.connect(func(): if is_open: close())
	head.add_child(close_button)

	# The text area shows one page: the player's last choice and the Watcher's line (see _render_page()). It is a
	# fixed LOG_LINES lines tall, never scrolls, and clips to itself, so text can never leave the box; the panel
	# grows upwards for the choice rows instead of squeezing the text.
	panel.clip_contents = true
	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.scroll_active = false
	log_label.scroll_following = false
	log_label.clip_contents = true
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_vertical = Control.SIZE_FILL
	log_label.add_theme_font_size_override("normal_font_size", LOG_FONT_SIZE)
	log_label.add_theme_font_size_override("italics_font_size", LOG_FONT_SIZE)
	log_label.add_theme_color_override("default_color", Color(0.86, 0.88, 0.9))
	log_label.mouse_filter = Control.MOUSE_FILTER_PASS    # the tap goes on to the panel (advance)
	vb.add_child(log_label)
	var lf: Font = log_label.get_theme_font("italics_font")
	var line_h := lf.get_height(LOG_FONT_SIZE) + log_label.get_theme_constant("line_separation")
	log_label.custom_minimum_size = Vector2(0, ceilf(LOG_LINES * line_h) + 2.0)
	log_label.resized.connect(_on_log_resized)

	thinking_label = Label.new()
	thinking_label.add_theme_font_size_override("font_size", 17)
	thinking_label.add_theme_color_override("font_color", Color(0.62, 0.66, 0.72))
	thinking_label.visible = false
	vb.add_child(thinking_label)

	input = LineEdit.new()
	input.placeholder_text = "Say something to the Watcher, then press Enter"
	input.add_theme_font_size_override("font_size", 18)
	input.max_length = 200
	input.text_submitted.connect(_on_submit)
	vb.add_child(input)

	choice_box = HFlowContainer.new()
	choice_box.add_theme_constant_override("h_separation", 10)
	choice_box.add_theme_constant_override("v_separation", 8)
	choice_box.visible = false
	vb.add_child(choice_box)

	hint_label = Label.new()
	hint_label.text = "Enter: speak    Esc: step back"
	hint_label.add_theme_font_size_override("font_size", 13)
	hint_label.add_theme_color_override("font_color", Color(0.5, 0.53, 0.57))
	vb.add_child(hint_label)

	bark_label = Label.new()
	bark_label.add_theme_font_size_override("font_size", 20)
	bark_label.add_theme_color_override("font_color", Color(0.85, 0.75, 0.58))
	bark_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	bark_label.add_theme_constant_override("shadow_offset_x", 2)
	bark_label.add_theme_constant_override("shadow_offset_y", 2)
	bark_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bark_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bark_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bark_label.offset_top = -170
	bark_label.offset_bottom = -96
	bark_label.offset_left = -420
	bark_label.offset_right = 420
	bark_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bark_label.visible = false
	root.add_child(bark_label)
	panel.gui_input.connect(_on_panel_input)


func show_prompt(on: bool) -> void:
	prompt_label.visible = on and not is_open


## `preset_mode` true: no text field, the runner adds lines and choice buttons (dialogue_runner.gd).
func open(greeting: String, preset_mode := false) -> void:
	is_open = true
	preset = preset_mode
	prompt_label.visible = false
	bark_label.visible = false
	panel.visible = true
	_log_bbcode = ""
	_page_player = ""
	_page_line = ""
	_page_shown = 0
	_pages_key = ""
	log_label.text = ""
	clear_choices()
	if greeting != "":
		_start_typing(greeting)
	input.visible = not preset
	input.editable = true
	if preset:
		hint_label.text = "Tap the text to skip    Tap a choice" if touch else "Click / Space: skip    Click or 1-9: choose    Esc: step back"
	else:
		hint_label.text = "Enter: speak    Esc: step back"
	if input.visible:
		input.grab_focus()


func close() -> void:
	is_open = false
	panel.visible = false
	input.release_focus()
	clear_choices()
	set_thinking(false)
	closed.emit()


func set_thinking(on: bool) -> void:
	thinking_label.visible = on
	input.editable = not on
	_think_t = 0.0
	if not on and is_open and input.visible:
		input.grab_focus()


func add_player_line(t: String) -> void:
	_flush_typing()
	_log_bbcode += "[color=#8f98a3]You:[/color] %s\n" % _esc(t)
	_page_player = "[color=#8f98a3]You:[/color] %s" % _esc(t)   # a new page: the question, then his answer
	_page_line = ""
	_page_shown = 0
	_render_page()


## `seconds` > 0: type the line out over that long (its voice clip), after `delay`; else at the default speed.
func add_watcher_line(t: String, seconds := 0.0, delay := 0.0, spans: Array = []) -> void:
	_start_typing(t)
	_type_cps = t.length() / seconds if seconds > 0.0 else 38.0
	_typed = -delay * _type_cps
	_delay = delay
	_voiced = seconds > 0.0
	_clock_seen = false
	_spans = spans
	_ends = []
	if not spans.is_empty():
		var al := align_phrases(spans, phrase_ends(t))
		if not al.is_empty():
			_spans = al[0]
			_ends = al[1]


## Where each phrase ends: after , . ; : ? ! followed by a space, a line break or the end, and at line breaks.
static func phrase_ends(t: String) -> Array:
	var ends := []
	for i in t.length():
		var c := t[i]
		if c in ",.;:?!" and (i + 1 == t.length() or t[i + 1] == " " or t[i + 1] == "\n"):
			ends.append(i + 1)
		elif c == "\n" and (ends.is_empty() or ends.back() != i):
			ends.append(i)
	if ends.is_empty() or ends.back() != t.length():
		ends.append(t.length())
	return ends


const ALIGN_MAX_RATE_RATIO := 2.5   # a phrase group typing > 2.5x faster/slower than the line's average = no match


## Pair the line's phrases with the clip's speech spans: returns [spans, ends] with one phrase group per span
## (reveal_count() then types group k over span k and holds through the pause after it), or [] when they cannot be
## paired believably (the reveal then follows the time spoken). More spans than phrases (a breath, a pause inside a
## phrase): the closest spans merge across their shortest gaps. Fewer spans than phrases (commas he runs through):
## the phrases group so each span's typing speed stays nearest the line's average (dynamic programming, log-rate).
static func align_phrases(spans: Array, ends: Array) -> Array:
	if spans.is_empty() or ends.is_empty():
		return []
	var sp := []
	for s in spans:
		sp.append([float(s[0]), float(s[1])])
	while sp.size() > ends.size():
		var g := 0
		for i in range(1, sp.size() - 1):
			if sp[i + 1][0] - sp[i][1] < sp[g + 1][0] - sp[g][1]:
				g = i
		sp[g] = [sp[g][0], sp[g + 1][1]]
		sp.remove_at(g + 1)
	var length := int(ends.back())
	var spoken := 0.0
	for s in sp:
		spoken += s[1] - s[0]
	if spoken <= 0.0 or length <= 0:
		return []
	var rate := length / spoken
	var m := sp.size()
	var n := ends.size()
	var e := [0]
	e.append_array(ends)
	var INF := 1e18
	var best := []
	var arg := []
	for k in m + 1:
		var row := []
		row.resize(n + 1)
		row.fill(INF)
		best.append(row)
		var ar := []
		ar.resize(n + 1)
		ar.fill(0)
		arg.append(ar)
	best[0][0] = 0.0
	for k in range(1, m + 1):
		var d := maxf(sp[k - 1][1] - sp[k - 1][0], 0.001)
		for j in range(k, n - (m - k) + 1):
			for i in range(k - 1, j):
				if best[k - 1][i] >= INF:
					continue
				var r := (int(e[j]) - int(e[i])) / d
				var c: float = best[k - 1][i] + pow(log(maxf(r, 0.001) / rate), 2.0)
				if c < best[k][j]:
					best[k][j] = c
					arg[k][j] = i
	var cut := []
	var j := n
	for k in range(m, 0, -1):
		cut.push_front(int(e[j]))
		j = arg[k][j]
	var start := 0
	for k in m:
		var chars := int(cut[k]) - start
		var r: float = chars / maxf(sp[k][1] - sp[k][0], 0.001) / rate
		# a group of 4 characters or fewer ("So.", "Ah,") may be said slowly: not a sign of a bad pairing
		if chars > 4 and (r > ALIGN_MAX_RATE_RATIO or r < 1.0 / ALIGN_MAX_RATE_RATIO):
			return []
		start = int(cut[k])
	return [sp, cut]


## Characters of a `length`-character line to show `clock` seconds into its clip. When the phrase groups match the
## speech spans one to one (align_phrases()), group k types over span k and waits at its end through the pause;
## otherwise (ends = []) the text keeps pace with the time he has actually spoken (still holding in every pause).
static func reveal_count(length: int, spans: Array, ends: Array, clock: float) -> int:
	if spans.is_empty():
		return length
	if ends.size() == spans.size():
		var start := 0
		for k in spans.size():
			var a := float(spans[k][0])
			var b := float(spans[k][1])
			if clock < a:
				return start
			if clock < b:
				return start + int((int(ends[k]) - start) * (clock - a) / maxf(b - a, 0.01))
			start = int(ends[k])
		return length
	var total := 0.0
	var spoken := 0.0
	for sp in spans:
		var a := float(sp[0])
		var b := float(sp[1])
		total += b - a
		spoken += clampf(clock - a, 0.0, b - a)
	return length if total <= 0.0 or spoken >= total - 0.001 else int(length * spoken / total)


## True while a line is still typing or the voice is drawing breath: the runner waits before showing choices.
func is_busy() -> bool:
	return _typing != "" or thinking_label.visible


func is_typing() -> bool:
	return _typing != ""


## Is there something for advance to do (text still typing or the voice still playing)?
func can_advance() -> bool:
	return _typing != "" or voice_active


## Tap / click / Space / Enter / gamepad A: complete the text first; once it is complete, the runner stops the
## audio (and then takes "Continue."). One press does one step.
func advance() -> void:
	if not is_open:
		return
	if _typing != "":
		_flush_typing()
	else:
		advance_requested.emit()


## Choice buttons under the log (preset mode). Index order = the runner's choice order.
func show_choices(texts: Array) -> void:
	clear_choices()
	for i in texts.size():
		var b := Button.new()
		b.text = ("%d.  %s" % [i + 1, texts[i]]) if texts.size() > 1 else str(texts[i])
		b.add_theme_font_size_override("font_size", 17)
		b.custom_minimum_size = Vector2(0, 40)          # finger-sized on phones
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(_on_choice.bind(i))
		choice_box.add_child(b)
	choice_box.visible = texts.size() > 0
	if choice_box.get_child_count() > 0:
		(choice_box.get_child(0) as Button).grab_focus.call_deferred()   # keyboard / gamepad start here


func clear_choices() -> void:
	if choice_box == null:
		return
	for c in choice_box.get_children():
		choice_box.remove_child(c)
		c.queue_free()
	choice_box.visible = false


func choice_count() -> int:
	return choice_box.get_child_count() if choice_box else 0


func _on_choice(i: int) -> void:
	if is_open:
		choice_picked.emit(i)


## A Watcher bark as a subtitle while the box is closed.
func show_bark(t: String, seconds := 4.0) -> void:
	if is_open:
		return
	bark_label.text = t
	bark_label.visible = true
	_bark_t = seconds


func _on_panel_input(event: InputEvent) -> void:
	# click / tap the text: advance one step (a tap can arrive as both a touch and an emulated mouse press)
	var tap: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and event.pressed)
	if not tap or not preset:
		if tap:
			_flush_typing()
		return
	var now := Time.get_ticks_msec()
	if now - _advance_ms < 150:
		return
	_advance_ms = now
	panel.accept_event()
	advance()


func _on_prompt_input(event: InputEvent) -> void:
	var down: bool = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch
	if not down or is_open or not prompt_label.visible:
		return
	if event.pressed:
		_prompt_press = true
	elif _prompt_press:
		_prompt_press = false
		prompt_label.accept_event()
		speak_requested.emit()


func _start_typing(t: String) -> void:
	_flush_typing()
	_typing = t
	_typed = 0.0
	if _page_line != "":                # his next line without a question in between: a fresh page
		_page_player = ""
	_page_line = t
	_page_shown = 0
	_render_page()


func _flush_typing() -> void:
	if _typing != "":
		_log_bbcode += "[i]%s[/i]\n" % _esc(_typing)   # no "The Watcher:" prefix: the box header already names him
		_typing = ""
		_page_shown = _page_line.length()
		_render_page()


func _process(delta: float) -> void:
	if _bark_t > 0.0:
		_bark_t -= delta
		if _bark_t <= 0.0 or is_open:
			bark_label.visible = false
	if thinking_label.visible:
		_think_t += delta
		var dots := int(_think_t * 2.5) % 4
		thinking_label.text = "the Watcher considers" + ".".repeat(dots)
	if _typing != "":
		var clk := -1.0
		if _voiced and voice_clock.is_valid():
			clk = float(voice_clock.call())
		var n: int
		if clk >= 0.0:                 # on the clip's own clock
			_clock_seen = true
			n = reveal_count(_typing.length(), _spans, _ends, clk) if not _spans.is_empty() \
				else int((clk - _delay) * _type_cps)
			_typed = n
		elif _clock_seen:              # the clip has ended: the line is complete
			n = _typing.length()
		else:                          # text only, or the clip has not started yet
			_typed += delta * _type_cps
			n = int(_typed) if not _voiced or _spans.is_empty() else 0
		n = maxi(0, n)
		if n >= _typing.length():
			_flush_typing()
		elif n != _page_shown:
			_page_shown = n
			_render_page()


## Show the current page: the player's question (when it still fits) and the Watcher's line revealed so far. A
## line too long for the box is split into pages at phrase ends (sentence, comma) that fit whole; each later page
## starts with "...", and the page turns as the voice reaches it. Nothing ever scrolls, so no half-cut lines.
func _render_page() -> void:
	if log_label == null:
		return
	if _page_line == "":
		log_label.text = _page_player
		return
	_paginate()
	var s := 0
	for st in _page_starts:
		if int(st) < _page_shown or int(st) == 0:
			s = int(st)
	log_label.text = _page_bbcode(s, _page_shown)


func _page_bbcode(start: int, upto: int) -> String:
	var body := _page_line.substr(start, maxi(0, upto - start)).strip_edges(true, false)
	var t := ("[i]...%s[/i]" % _esc(body)) if start > 0 else ("[i]%s[/i]" % _esc(body))
	if start == 0 and _page_with_player and _page_player != "":
		t = _page_player + "\n" + t
	return t


## Work out the pages of _page_line for the text area's current size (cached).
func _paginate() -> void:
	var key := "%s|%s|%s" % [_page_line, _page_player, str(log_label.size)]
	if key == _pages_key:
		return
	_pages_key = key
	_page_starts = [0]
	_page_with_player = true
	if log_label.size.x < 50.0:          # not laid out yet: one page (resized re-runs this)
		return
	var n := _page_line.length()
	if _fits(_page_bbcode(0, n)):
		return
	_page_with_player = false
	if _fits(_page_bbcode(0, n)):
		return
	var cuts: Array = phrase_ends(_page_line)
	var words := []
	for i in n:
		if _page_line[i] == " ":
			words.append(i)
	var s := 0
	while s < n:
		var best := -1
		for e in cuts:                   # the furthest phrase end that still fits
			if int(e) > s and _fits(_page_bbcode(s, int(e))):
				best = int(e)
		if best < 0:                     # one phrase alone is too long: break at the furthest word that fits
			for w in words:
				if int(w) > s and _fits(_page_bbcode(s, int(w))):
					best = int(w)
		if best < 0 or best >= n:
			break
		s = best
		_page_starts.append(s)


func _on_log_resized() -> void:
	_pages_key = ""
	_render_page()


func _fits(bb: String) -> bool:
	log_label.text = bb
	return log_label.get_content_height() <= log_label.size.y + 0.5


## The page's text area and its content, for tests: [text area rect, content height, panel rect] (global).
func page_metrics() -> Array:
	return [log_label.get_global_rect(), float(log_label.get_content_height()), panel.get_global_rect()]


func _on_submit(t: String) -> void:
	t = t.strip_edges()
	if t == "" or not input.editable:
		return
	input.text = ""
	add_player_line(t)
	submitted.emit(t)


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()


func _input(event: InputEvent) -> void:
	# Esc also works while the LineEdit has focus
	if is_open and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()
		return
	# preset mode: number keys pick a choice; Space / Enter / gamepad A advance while the line is typing or
	# speaking (afterwards they press the focused button as usual)
	if not (is_open and preset):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.keycode
		if k >= KEY_1 and k <= KEY_9 and k - KEY_1 < choice_count():
			get_viewport().set_input_as_handled()
			_on_choice(k - KEY_1)
			return
	if can_advance() and not event.is_echo() and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		advance()


static func _esc(t: String) -> String:
	return t.replace("[", "[lb]")

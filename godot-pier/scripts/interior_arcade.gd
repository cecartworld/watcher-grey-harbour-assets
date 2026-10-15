extends "res://scripts/interior_room.gd"
## INT_ARCADE, the Grey Harbour Arcade in the quay building (Ops' assets/interiors/INT_ARCADE.glb v1 + .json),
## scenes/int_arcade.tscn. Shared set-up in interior_room.gd; bake_gain 0.88 (Ops: 0.85-0.9 matches the street).
##  * Salvoltar's cabinet (INT_ARCADE_Salvoltar_Cabinet.glb) is instanced on the room's
##    INT_ARCADE_Salvoltar_CabinetMount and the figure on the cabinet's INT_ARCADE_Salvoltar_FigureMount, both with
##    identity transforms (FigureMount ends up at (-15.215, 1.18, 34.0) in room coordinates). The figure is
##    swappable: it is loaded from FIGURE_PATH only (CEC's reference replaces the placeholder later; mount, orb and
##    clip names stay). The orb (INT_ARCADE_Salvoltar_Orb_Glow) is the cabinet's own node with its own material:
##    it pulses, with a purple OmniLight3D at INT_ARCADE_Salvoltar_Light_Orb.
##  * *_Glass: alpha, no cull, no depth write (base class) so the bell jar does not hide him.
##  * Salvoltar: step up to IA_Salvoltar (within 1.3 m) and tap him or press interact ->
##    Wake (1 s) -> Gaze (3 s, the orb flares) -> Speak (2 s or longer: the fortune types out on a card) ->
##    Dispense (2 s, the ticket) -> Idle. The card text comes from res://dialogue/salvoltar_fortunes.json (DRAFT
##    pending CEC approval, text only - no voice). Nobody within 4 m for 8 s -> Sleep (loop); walking up -> Wake ->
##    Idle. Groten: COST_GROTEN is charged through _try_charge() only if a Groten system exists (none yet: free).
##  * Not built by Ops (nothing here): NPC models (Cashier, Captain, kids, queue - spots only), Balthazar,
##    orchestrion, carousel, popcorn cart, hanging whale, 3rd skee-ball lane, mini-games / flip-books.

const FIGURE_PATH := "res://assets/interiors/Salvoltar_Figure_PLACEHOLDER.glb"   # swap this one path for CEC's figure
const CABINET_PATH := "res://assets/interiors/INT_ARCADE_Salvoltar_Cabinet.glb"
const FORTUNES_PATH := "res://dialogue/salvoltar_fortunes.json"
const COST_GROTEN := 2
const IA_DIST := 1.3
const AWARE_DIST := 4.0
const SLEEP_AFTER := 8.0
const ORB_COLOR := Color(0.62, 0.30, 0.95)
const CLIP_S := {"Salvoltar_Wake": 1.0, "Salvoltar_Gaze": 3.0, "Salvoltar_Speak": 2.0, "Salvoltar_Dispense": 2.0}

var cabinet: Node3D
var figure: Node3D
var figure_mount: Node3D
var anim: AnimationPlayer
var orb: MeshInstance3D
var orb_light: OmniLight3D
var fortunes: Array = []
var fortune_meta: Dictionary = {}
var state := "sleep"            # sleep / idle / wake / gaze / speak / dispense
var sequence_log: Array[String] = []
var fortunes_told := 0
var last_fortune := ""
var last_charge := ""
var next_fortune := -1          # tests / stills: force a card index
var _in_fortune := false
var _state_t := 0.0
var _state_len := 0.0
var _away_t := 0.0
var _orb_mat: StandardMaterial3D
var _orb_base := 1.0
var _orb_flare := 0.0
var _t := 0.0
var _rng := RandomNumberGenerator.new()
var _bag: Array = []
var _card_layer: CanvasLayer
var _card: PanelContainer
var _card_text: Label
var _card_t := -1.0
var _card_hold := 0.0


func _init_room() -> void:
	prefix = "INT_ARCADE"
	json_path = "res://assets/interiors/INT_ARCADE.json"
	bake_gain = 0.88
	window_colors = {"morning": Color(0.56, 0.58, 0.62), "noon": Color(0.58, 0.6, 0.64),
		"twilight": Color(0.3, 0.31, 0.4), "dark": Color(0.06, 0.07, 0.12)}


func _before_materials() -> void:
	var mount := find_child("INT_ARCADE_Salvoltar_CabinetMount", true, false) as Node3D
	if mount == null:   # fall back to the json empty
		mount = Node3D.new()
		mount.name = "INT_ARCADE_Salvoltar_CabinetMount"
		add_child(mount)
		mount.position = empty_pos("INT_ARCADE_Salvoltar_CabinetMount")
		mount.rotation_degrees.y = 180.0
	var cps := load(CABINET_PATH) as PackedScene
	if cps:
		cabinet = cps.instantiate() as Node3D
		cabinet.name = "SalvoltarCabinet"
		mount.add_child(cabinet)
		cabinet.transform = Transform3D.IDENTITY
		figure_mount = cabinet.find_child("INT_ARCADE_Salvoltar_FigureMount", true, false) as Node3D
	if figure_mount == null:
		figure_mount = mount
	set_figure(FIGURE_PATH)


## put a figure GLB on the FigureMount (identity), replacing the current one; returns false if it will not load
func set_figure(path: String) -> bool:
	var fps: PackedScene = null
	if ResourceLoader.exists(path):
		fps = load(path) as PackedScene
	if fps == null:
		push_warning("[arcade] Salvoltar figure missing: " + path)
		return false
	if figure:
		figure.queue_free()
	figure = fps.instantiate() as Node3D
	figure.name = "SalvoltarFigure"
	figure_mount.add_child(figure)
	figure.transform = Transform3D.IDENTITY
	var aps := figure.find_children("*", "AnimationPlayer", true, false)
	anim = aps[0] as AnimationPlayer if aps.size() > 0 else null
	if anim:
		for c in ["Salvoltar_Idle", "Salvoltar_Sleep", "Salvoltar_Speak"]:
			if anim.has_animation(c):
				anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	return true


func _lights() -> void:
	add_omni("INT_ARCADE_Light_Bulbs_W", Color(1.0, 0.7, 0.42), 0.3, 6.0)
	add_omni("INT_ARCADE_Light_Bulbs_E", Color(1.0, 0.7, 0.42), 0.3, 6.0)
	orb_light = OmniLight3D.new()
	orb_light.name = "Light_Orb"
	orb_light.light_color = ORB_COLOR
	orb_light.light_energy = 0.35
	orb_light.omni_range = 3.0
	orb_light.shadow_enabled = false
	var lo: Node3D = null
	if cabinet:
		lo = cabinet.find_child("INT_ARCADE_Salvoltar_Light_Orb", true, false) as Node3D
	if lo:
		lo.add_child(orb_light)
	else:
		add_child(orb_light)
		orb_light.position = empty_pos("INT_ARCADE_Light_Orb")


func _room_ready() -> void:
	if cabinet:
		orb = cabinet.find_child("INT_ARCADE_Salvoltar_Orb_Glow", true, false) as MeshInstance3D
	if orb:   # its own material so the pulse touches nothing else
		var m := orb.get_active_material(0) as StandardMaterial3D
		if m:
			_orb_mat = m.duplicate() as StandardMaterial3D
			_orb_mat.emission_enabled = true
			if _orb_mat.emission == Color.BLACK:
				_orb_mat.emission = ORB_COLOR
			_orb_base = maxf(_orb_mat.emission_energy_multiplier, 0.5)
			for i in orb.mesh.get_surface_count():
				orb.set_surface_override_material(i, _orb_mat)
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(FORTUNES_PATH))
	fortune_meta = parsed if parsed is Dictionary else {}
	fortunes = fortune_meta.get("fortunes", [])
	_rng.randomize()
	_build_card()
	_play("Salvoltar_Sleep")
	state = "sleep"


func _play(clip: String) -> void:
	sequence_log.append(clip)
	if anim and anim.has_animation(clip):
		anim.play(clip, 0.15)


func _go(st: String, clip: String, seconds: float) -> void:
	state = st
	_state_t = 0.0
	_state_len = seconds
	_play(clip)


## Groten hook: charge only if a Groten system exists (none yet -> free)
func _try_charge() -> bool:
	var g: Node = get_node_or_null("/root/Groten")
	if g == null:
		g = get_node_or_null("/root/GrotenWallet")
	if g and g.has_method("spend"):
		if not g.spend(COST_GROTEN):
			last_charge = "short"
			show_hint("Salvoltar wants %d Groten" % COST_GROTEN)
			return false
		last_charge = "paid %d" % COST_GROTEN
		return true
	last_charge = "free (no Groten system yet)"
	return true


## the player asks for a fortune; false if he is busy or it could not be paid
func interact() -> bool:
	if _in_fortune or not _try_charge():
		return false
	_in_fortune = true
	_hide_card()
	_go("wake", "Salvoltar_Wake", CLIP_S["Salvoltar_Wake"])
	print("[arcade] Salvoltar wakes for a fortune (%s)" % last_charge)
	return true


func _pick_fortune() -> String:
	if fortunes.is_empty():
		return "Salvoltar sees... nothing. Come back when the fog lifts."
	var i := next_fortune
	if i < 0 or i >= fortunes.size():
		if _bag.is_empty():
			_bag = range(fortunes.size())
			_bag.shuffle()
		i = _bag.pop_back()
	next_fortune = -1
	var f = fortunes[i]
	return String(f.get("text", "")) if f is Dictionary else String(f)


func _unhandled_input(event: InputEvent) -> void:
	if player == null or not is_visible_in_tree():
		return
	var near := flat_dist_to("INT_ARCADE_IA_Salvoltar") <= IA_DIST
	var target := (orb.global_position if orb else empty_global("INT_ARCADE_Light_Orb")) + Vector3(0, 0.15, 0)
	if near and (event.is_action_pressed("interact") or tap_near(event, target, 0.35)):
		get_viewport().set_input_as_handled()
		if card_visible() and not _in_fortune:
			_hide_card()
		else:
			interact()


func _process(delta: float) -> void:
	_t += delta
	_state_t += delta
	var d := flat_dist_to("INT_ARCADE_IA_Salvoltar")
	var aware := d < AWARE_DIST
	_away_t = 0.0 if aware else _away_t + delta
	match state:
		"wake":
			if _state_t >= _state_len:
				if _in_fortune:
					_go("gaze", "Salvoltar_Gaze", CLIP_S["Salvoltar_Gaze"])
				else:
					_go("idle", "Salvoltar_Idle", 0.0)
		"gaze":
			if _state_t >= _state_len:
				last_fortune = _pick_fortune()
				_show_card(last_fortune)
				# Speak loops while the card types out (no voice yet): at least the clip, ~30 characters a second
				_go("speak", "Salvoltar_Speak", maxf(CLIP_S["Salvoltar_Speak"], last_fortune.length() / 30.0))
		"speak":
			if _state_t >= _state_len:
				_go("dispense", "Salvoltar_Dispense", CLIP_S["Salvoltar_Dispense"])
		"dispense":
			if _state_t >= _state_len:
				_in_fortune = false
				fortunes_told += 1
				_card_hold = 7.0
				_go("idle", "Salvoltar_Idle", 0.0)
		"idle":
			if _away_t >= SLEEP_AFTER:
				_go("sleep", "Salvoltar_Sleep", 0.0)
		"sleep":
			if aware and player:
				_go("wake", "Salvoltar_Wake", CLIP_S["Salvoltar_Wake"])
	# the orb: a slow pulse, flaring through Gaze / Speak, dim asleep
	var tgt := 1.0 if state in ["gaze", "speak"] else 0.0
	_orb_flare = move_toward(_orb_flare, tgt, delta * 2.0)
	var sleepy := 0.55 if state == "sleep" else 1.0
	var pulse := sleepy * (0.85 + 0.15 * sin(_t * 2.1)) * (1.0 + 1.6 * _orb_flare * (0.8 + 0.2 * sin(_t * 9.0)))
	if _orb_mat:
		_orb_mat.emission_energy_multiplier = _orb_base * pulse
	if orb_light:
		orb_light.light_energy = 0.35 * pulse
	# the card: types out, then fades after a while (or when you walk off)
	if _card_t >= 0.0:
		_card_t += delta
		_card_text.visible_ratio = clampf(_card_t * 30.0 / maxf(1.0, _card_text.text.length()), 0.0, 1.0)
		if not _in_fortune:
			_card_hold -= delta
			if _card_hold <= 0.0 or d > AWARE_DIST:
				_hide_card()
	if player:
		if d <= IA_DIST and not _in_fortune and not card_visible():
			show_hint("Tap Salvoltar (or interact) for your fortune - %d Groten, free tonight" % COST_GROTEN)
		else:
			show_hint("")


func card_visible() -> bool:
	return _card != null and _card.is_visible_in_tree()


func card_debug() -> String:
	return "in_tree %s vis %s vis_tree %s rect %s layer in_tree %s vis %s parent %s layer parent %s" % [_card.is_inside_tree(), _card.visible,
		_card.is_visible_in_tree(), _card.get_global_rect(), _card_layer.is_inside_tree(), _card_layer.visible, _card.get_parent(), _card_layer.get_parent()]


func card_text() -> String:
	return _card_text.text if _card_text else ""


func _build_card() -> void:
	_card_layer = CanvasLayer.new()
	_card_layer.layer = 106
	add_child(_card_layer)
	_card = PanelContainer.new()
	_card.name = "FortuneCard"
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)   # low on the screen: Salvoltar stays in view above it
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_card.offset_left = -250
	_card.offset_right = 250
	_card.offset_top = -200
	_card.offset_bottom = -28
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.89, 0.78, 0.97)
	sb.border_color = Color(0.33, 0.14, 0.45)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 8
	_card.add_theme_stylebox_override("panel", sb)
	_card_layer.add_child(_card)
	var font := load("res://assets/fonts/CrimsonText-Bold.ttf") as Font
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_card.add_child(vb)
	var head := Label.new()
	head.text = "~ %s ~" % String(fortune_meta.get("card_header", "SALVOLTAR SEES ALL"))
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", Color(0.33, 0.14, 0.45))
	head.add_theme_font_size_override("font_size", 22)
	_card_text = Label.new()
	_card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_text.custom_minimum_size = Vector2(450, 0)
	_card_text.add_theme_color_override("font_color", Color(0.12, 0.09, 0.1))
	_card_text.add_theme_font_size_override("font_size", 26)
	var foot := Label.new()
	foot.text = String(fortune_meta.get("card_footer", ""))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_color_override("font_color", Color(0.35, 0.3, 0.3))
	foot.add_theme_font_size_override("font_size", 15)
	for l in [head, _card_text, foot]:
		if font:
			l.add_theme_font_override("font", font)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(l)
	_card.visible = false


func _show_card(text: String) -> void:
	_card_text.text = text
	_card_text.visible_ratio = 0.0
	_card_t = 0.0
	_card.visible = true
	_card.modulate.a = 0.0
	create_tween().tween_property(_card, "modulate:a", 1.0, 0.25)


func _hide_card() -> void:
	_card_t = -1.0
	if _card:
		_card.visible = false


func _on_left() -> void:
	_hide_card()
	_in_fortune = false
	_go("sleep", "Salvoltar_Sleep", 0.0)

class_name GHTitleScreen
extends Control
## Main-scene entry. New Game loads the beach. Continue only when a Popochiu save exists.
## Coat A Watcher: the empty CoatASlot is reserved for Arthur's rig. Do not instance the old Watcher model.

const START_ROOM := "res://game/rooms/beach/room_beach.tscn"
const TITLE := "The Watcher of Grey Harbour"

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.name = "Backdrop"
	bg.color = Color(0.07, 0.09, 0.13)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# Coat A Watcher: reserved layout slot. Arthur's rig lands here.
	# Do not show the old Watcher model or any Watcher render.
	var coat := Control.new()
	coat.name = "CoatASlot"
	coat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coat.anchor_left = 0.5
	coat.anchor_right = 0.5
	coat.anchor_top = 0.5
	coat.anchor_bottom = 0.5
	coat.offset_left = -620
	coat.offset_right = -300
	coat.offset_top = -220
	coat.offset_bottom = 220
	add_child(coat)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var col := VBoxContainer.new()
	col.name = "TitleColumn"
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 28)
	center.add_child(col)
	var title := Label.new()
	title.name = "TitleLabel"
	title.text = TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color("#d5dde4"))
	col.add_child(title)
	var menu := VBoxContainer.new()
	menu.name = "Menu"
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	menu.add_theme_constant_override("separation", 12)
	col.add_child(menu)
	var new_game := _button("NewGame", "New Game")
	new_game.pressed.connect(_on_new_game)
	menu.add_child(new_game)
	var cont := _button("Continue", "Continue")
	cont.visible = has_save()
	cont.pressed.connect(_on_continue)
	menu.add_child(cont)
	var quit := _button("Quit", "Quit")
	quit.pressed.connect(_on_quit)
	menu.add_child(quit)

static func has_save() -> bool:
	for i in range(1, 5):
		if FileAccess.file_exists("user://save_%d.json" % i):
			return true
	return false

static func first_slot() -> int:
	for i in range(1, 5):
		if FileAccess.file_exists("user://save_%d.json" % i):
			return i
	return 0

func _button(node_name: String, text: String) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	b.custom_minimum_size = Vector2(280, 48)
	b.add_theme_font_size_override("font_size", 22)
	return b

func _on_new_game() -> void:
	GHTideClock.reset()
	get_tree().change_scene_to_file(START_ROOM)

func _on_continue() -> void:
	var slot := first_slot()
	if slot == 0:
		return
	var e := get_node_or_null("/root/E")
	if e and e.has_method("load_game"):
		e.load_game(slot)

func _on_quit() -> void:
	get_tree().quit()

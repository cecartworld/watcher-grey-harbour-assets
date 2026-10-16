## Fast travel (Return to Monkey Island style): a "Map" button, top-left, opens a list of Grey Harbour
## views; picking one jumps to that Popochiu room. Add destinations to DESTINATIONS.
extends CanvasLayer

const DESTINATIONS := [["Beach", "The Beach"], ["Arcade", "Grey Harbour Arcade"], ["Tavern", "Grey Harbour Tavern"], ["Times", "Grey Harbour Times"]]

var panel: PanelContainer

func _ready() -> void:
	layer = 5
	var btn := Button.new()
	btn.text = "Map"
	btn.position = Vector2(24, 24)
	btn.add_theme_font_size_override("font_size", 32)
	add_child(btn)
	panel = PanelContainer.new()
	panel.position = Vector2(24, 90)
	panel.visible = false
	add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new(); title.text = "Grey Harbour"; title.add_theme_font_size_override("font_size", 30)
	box.add_child(title)
	for d in DESTINATIONS:
		var b := Button.new()
		b.text = d[1]
		b.add_theme_font_size_override("font_size", 28)
		b.disabled = R.current and R.current.script_name == d[0]
		b.pressed.connect(func(): panel.visible = false; R.goto_room(d[0]))
		box.add_child(b)
	btn.pressed.connect(func(): panel.visible = not panel.visible)

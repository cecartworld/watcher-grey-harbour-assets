extends "dialog_menu.gd"

## Fix (Watcher dialog, Oct 15): the base remove_options() sets size.y = 0 on this full-rect Control,
## which threw the bottom-anchored options panel off the top of the screen (y = -98). Keep the full rect.
func remove_options(_dialog: PopochiuDialog = null) -> void:
	await super(_dialog)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _create_options(options := [], autoshow := false) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await super(options, autoshow)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_container.position.y = size.y - panel_container.size.y

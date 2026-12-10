# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## A Groten coin used as a bookmark. The date on it is 1822.

const Data := preload('inventory_item_groten_bookmark_state.gd')

var state: Data = load("res://game/inventory_items/groten_bookmark/inventory_item_groten_bookmark.tres")

func _on_click() -> void:
	E.command_fallback()

func _on_right_click() -> void:
	E.command_fallback()

func _on_middle_click() -> void:
	E.command_fallback()

func _on_item_used(_item: PopochiuInventoryItem) -> void:
	E.command_fallback()

func _on_added_to_inventory() -> void:
	pass

func _on_discard() -> void:
	pass

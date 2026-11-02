# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## I.jelly_joy: PSY-CORP Jelly Joys, 3-bag from Dorcas (6 tickets). TODO(P1.04/P2.03/P2.11/P2.34): the puzzles that use a Jelly Joy are not built yet.

const Data := preload('inventory_item_jelly_joy_state.gd')

var state: Data = load("res://game/inventory_items/jelly_joy/inventory_item_jelly_joy.tres")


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

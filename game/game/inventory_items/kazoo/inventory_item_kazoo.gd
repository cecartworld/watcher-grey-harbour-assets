# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## Finkman's Wonder Kazoo (P2.51), 15 tickets at Dorcas. TODO(P2.34): Finkman's trade-back for a Bottle of Laughter is not built.

const Data := preload('inventory_item_kazoo_state.gd')

var state: Data = load("res://game/inventory_items/kazoo/inventory_item_kazoo.tres")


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

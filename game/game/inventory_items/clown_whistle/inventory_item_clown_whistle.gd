# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## MEAT Clown whistle (P2.51), 10 tickets. TODO(P2.31): calls the MEAT Clown on Market Day; not built.

const Data := preload('inventory_item_clown_whistle_state.gd')

var state: Data = load("res://game/inventory_items/clown_whistle/inventory_item_clown_whistle.tres")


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

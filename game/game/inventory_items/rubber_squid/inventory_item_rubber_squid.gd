# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## Rubber squid (P2.51), 5 tickets. TODO(P2.31): show the MEAT Clown on Market Day for free meat nuggets; Market Day/MEAT Clown not built.

const Data := preload('inventory_item_rubber_squid_state.gd')

var state: Data = load("res://game/inventory_items/rubber_squid/inventory_item_rubber_squid.tres")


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

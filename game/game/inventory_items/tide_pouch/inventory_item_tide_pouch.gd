# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## I.tide_pouch (P2.51), 30 tickets: +1 inventory slot. TODO: the 9-verb grid has no capacity cap yet (MIN_SLOTS 16), so it is a flag only.

const Data := preload('inventory_item_tide_pouch_state.gd')

var state: Data = load("res://game/inventory_items/tide_pouch/inventory_item_tide_pouch.tres")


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

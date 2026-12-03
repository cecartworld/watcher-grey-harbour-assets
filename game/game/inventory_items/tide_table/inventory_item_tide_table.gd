# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## A tide table, inked on oilcloth. The library lends the sea to people who pay their debts.

const Data := preload('inventory_item_tide_table_state.gd')

var state: Data = load("res://game/inventory_items/tide_table/inventory_item_tide_table.tres")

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

# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## Form 8, stamped. A permit to leave the beach.

const Data := preload('inventory_item_harbour_pass_state.gd')

var state: Data = load("res://game/inventory_items/harbour_pass/inventory_item_harbour_pass.tres")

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

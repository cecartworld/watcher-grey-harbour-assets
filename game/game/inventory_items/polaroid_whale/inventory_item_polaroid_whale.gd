# @popochiu-docs-ignore-class
extends PopochiuInventoryItem

const Data := preload('inventory_item_polaroid_whale_state.gd')

var state: Data = load("res://game/inventory_items/polaroid_whale/inventory_item_polaroid_whale.tres")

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

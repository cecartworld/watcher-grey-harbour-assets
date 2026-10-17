# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## I.lookout_key (PUZZLES P2.34 -> P2.35): the stair-gate key from Alistair Brackett, the lantern merchant. Opens the
## padlocked chain at the foot of the cliff stairs together with journal entry wrong_number_lookout (GHLookout).

const Data := preload('inventory_item_lookout_key_state.gd')

var state: Data = load("res://game/inventory_items/lookout_key/inventory_item_lookout_key.tres")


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

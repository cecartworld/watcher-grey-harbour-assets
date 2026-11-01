# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## I.prize_mask (PUZZLES P2.240 -> P2.274): the paper Salvoltar mask from Dorcas Pica's prize shelf (22 tickets).
## Give it to Mordecai Crowley in the Arcade (GHMordecaiMask). Not a Kraken Claw prize.

const Data := preload('inventory_item_prize_mask_state.gd')

var state: Data = load("res://game/inventory_items/prize_mask/inventory_item_prize_mask.tres")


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

# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## I.liquid_lief (PUZZLES P2.77, CS.19): PSY-CORP's free sample tonic from Professor Pages' table. Optional minor
## restorative. Click = drink one (lief_drunk; jar consumed); jars not drunk count as kept (lief_kept). GHLiefStand.drink().

const Data := preload('inventory_item_liquid_lief_state.gd')

var state: Data = load("res://game/inventory_items/liquid_lief/inventory_item_liquid_lief.tres")


func _on_click() -> void:
	var line := GHLiefStand.drink()
	if line == "": return
	remove()
	await C.player.say(line)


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

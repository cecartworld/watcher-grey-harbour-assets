# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## I.neon_jar x3 (PUZZLES P2.16): glowing neon-green PSY-CORP jars from the washed-up crate (GHCrate). Toxic.

const Data := preload('inventory_item_neon_jar_state.gd')

var state: Data = load("res://game/inventory_items/neon_jar/inventory_item_neon_jar.tres")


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

# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## 'A Present from Grey Harbour' shell, 9 tickets. TODO(P2.197): leave on the Plaza bench, Ebenezer returns a lost item early; Ebenezer not built.

const Data := preload('inventory_item_souvenir_shell_state.gd')

var state: Data = load("res://game/inventory_items/souvenir_shell/inventory_item_souvenir_shell.tres")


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

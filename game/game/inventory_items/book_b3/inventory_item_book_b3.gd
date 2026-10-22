# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## Library copy B3, Tide Tables & Tenancies of Grey Harbour, 1911. Click to read. (CEC 22 Oct library loop, GHLibraryLoop)

const Data := preload('inventory_item_book_b3_state.gd')

var state: Data = load("res://game/inventory_items/book_b3/inventory_item_book_b3.tres")


func _on_click() -> void:
	## CEC 22 Oct library loop: read it (cover / inside cover / margins, or the notice's two stamp boxes)
	GHBookView.open(get_tree(), GHLibraryLoop.examine_book("B3"))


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

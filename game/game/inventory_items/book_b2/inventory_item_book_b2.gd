# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## Library copy B2, Twenty Thousand Leagues Under the Sea. Click to read. (CEC 22 Oct library loop, GHLibraryLoop)

const Data := preload('inventory_item_book_b2_state.gd')

var state: Data = load("res://game/inventory_items/book_b2/inventory_item_book_b2.tres")


func _on_click() -> void:
	## CEC 22 Oct library loop: read it (cover / inside cover / margins, or the notice's two stamp boxes)
	GHBookView.open(get_tree(), GHLibraryLoop.examine_book("B2"))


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

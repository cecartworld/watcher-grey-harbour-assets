# @popochiu-docs-ignore-class
extends PopochiuInventoryItem
## The pink late notice: two stamp boxes, Library and Bureau. Click to read. (CEC 22 Oct library loop, GHLibraryLoop)

const Data := preload('inventory_item_late_notice_state.gd')

var state: Data = load("res://game/inventory_items/late_notice/inventory_item_late_notice.tres")


func _on_click() -> void:
	## CEC 22 Oct library loop: read it (cover / inside cover / margins, or the notice's two stamp boxes)
	GHBookView.open(get_tree(), GHLibraryLoop.notice_pages())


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

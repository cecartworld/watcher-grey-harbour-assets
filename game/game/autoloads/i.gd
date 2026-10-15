@tool
extends "res://addons/popochiu/engine/interfaces/i_inventory.gd"

# classes ----
const PIIJournal := preload("res://game/inventory_items/journal/inventory_item_journal.gd")
# ---- classes

# nodes ----
var Journal: PIIJournal : get = get_Journal
# ---- nodes

# functions ----
func get_Journal() -> PIIJournal: return get_item_instance("Journal")
# ---- functions


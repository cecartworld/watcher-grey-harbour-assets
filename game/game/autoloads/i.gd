@tool
extends "res://addons/popochiu/engine/interfaces/i_inventory.gd"

# classes ----
const PIIJournal := preload("res://game/inventory_items/journal/inventory_item_journal.gd")
const PIILookoutKey := preload("res://game/inventory_items/lookout_key/inventory_item_lookout_key.gd")
# ---- classes

# nodes ----
var Journal: PIIJournal : get = get_Journal
var LookoutKey: PIILookoutKey : get = get_LookoutKey
# ---- nodes

# functions ----
func get_Journal() -> PIIJournal: return get_item_instance("Journal")
func get_LookoutKey() -> PIILookoutKey: return get_item_instance("LookoutKey")
# ---- functions


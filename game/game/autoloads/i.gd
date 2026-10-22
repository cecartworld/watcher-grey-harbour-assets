@tool
extends "res://addons/popochiu/engine/interfaces/i_inventory.gd"

# classes ----
const PIIJournal := preload("res://game/inventory_items/journal/inventory_item_journal.gd")
const PIILookoutKey := preload("res://game/inventory_items/lookout_key/inventory_item_lookout_key.gd")
const PIINeonJar := preload("res://game/inventory_items/neon_jar/inventory_item_neon_jar.gd")
const PIILiquidLief := preload("res://game/inventory_items/liquid_lief/inventory_item_liquid_lief.gd")
# ---- classes

# nodes ----
var Journal: PIIJournal : get = get_Journal
var LookoutKey: PIILookoutKey : get = get_LookoutKey
var NeonJar: PIINeonJar : get = get_NeonJar
var LiquidLief: PIILiquidLief : get = get_LiquidLief
# ---- nodes

# functions ----
func get_Journal() -> PIIJournal: return get_item_instance("Journal")
func get_LookoutKey() -> PIILookoutKey: return get_item_instance("LookoutKey")
func get_NeonJar() -> PIINeonJar: return get_item_instance("NeonJar")
func get_LiquidLief() -> PIILiquidLief: return get_item_instance("LiquidLief")
# ---- functions


@tool
extends "res://addons/popochiu/engine/interfaces/i_inventory.gd"

# classes ----
const PIIJournal := preload("res://game/inventory_items/journal/inventory_item_journal.gd")
const PIILookoutKey := preload("res://game/inventory_items/lookout_key/inventory_item_lookout_key.gd")
const PIINeonJar := preload("res://game/inventory_items/neon_jar/inventory_item_neon_jar.gd")
const PIILiquidLief := preload("res://game/inventory_items/liquid_lief/inventory_item_liquid_lief.gd")
const PIIBookB1 := preload("res://game/inventory_items/book_b1/inventory_item_book_b1.gd")
const PIIBookB2 := preload("res://game/inventory_items/book_b2/inventory_item_book_b2.gd")
const PIIBookB3 := preload("res://game/inventory_items/book_b3/inventory_item_book_b3.gd")
const PIILateNotice := preload("res://game/inventory_items/late_notice/inventory_item_late_notice.gd")
const PIIPrizeMask := preload("res://game/inventory_items/prize_mask/inventory_item_prize_mask.gd")
# ---- classes

# nodes ----
var Journal: PIIJournal : get = get_Journal
var LookoutKey: PIILookoutKey : get = get_LookoutKey
var NeonJar: PIINeonJar : get = get_NeonJar
var LiquidLief: PIILiquidLief : get = get_LiquidLief
var BookB1: PIIBookB1 : get = get_BookB1
var BookB2: PIIBookB2 : get = get_BookB2
var BookB3: PIIBookB3 : get = get_BookB3
var LateNotice: PIILateNotice : get = get_LateNotice
var PrizeMask: PIIPrizeMask : get = get_PrizeMask
# ---- nodes

# functions ----
func get_Journal() -> PIIJournal: return get_item_instance("Journal")
func get_LookoutKey() -> PIILookoutKey: return get_item_instance("LookoutKey")
func get_NeonJar() -> PIINeonJar: return get_item_instance("NeonJar")
func get_LiquidLief() -> PIILiquidLief: return get_item_instance("LiquidLief")
func get_BookB1() -> PIIBookB1: return get_item_instance("BookB1")
func get_BookB2() -> PIIBookB2: return get_item_instance("BookB2")
func get_BookB3() -> PIIBookB3: return get_item_instance("BookB3")
func get_LateNotice() -> PIILateNotice: return get_item_instance("LateNotice")
func get_PrizeMask() -> PIIPrizeMask: return get_item_instance("PrizeMask")
# ---- functions


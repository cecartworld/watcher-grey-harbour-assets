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
const PIIKazoo := preload("res://game/inventory_items/kazoo/inventory_item_kazoo.gd")
const PIIJellyJoy := preload("res://game/inventory_items/jelly_joy/inventory_item_jelly_joy.gd")
const PIIRubberSquid := preload("res://game/inventory_items/rubber_squid/inventory_item_rubber_squid.gd")
const PIIClownWhistle := preload("res://game/inventory_items/clown_whistle/inventory_item_clown_whistle.gd")
const PIITidePouch := preload("res://game/inventory_items/tide_pouch/inventory_item_tide_pouch.gd")
const PIISouvenirShell := preload("res://game/inventory_items/souvenir_shell/inventory_item_souvenir_shell.gd")
const PIITideTable := preload("res://game/inventory_items/tide_table/inventory_item_tide_table.gd")
const PIIGrotenBookmark := preload("res://game/inventory_items/groten_bookmark/inventory_item_groten_bookmark.gd")
const PIIHarbourPass := preload("res://game/inventory_items/harbour_pass/inventory_item_harbour_pass.gd")
const PIIShellAnklet := preload("res://game/inventory_items/shell_anklet/inventory_item_shell_anklet.gd")
const PIIPsycorpBadge := preload("res://game/inventory_items/psycorp_badge/inventory_item_psycorp_badge.gd")
const PIICanoePermit := preload("res://game/inventory_items/canoe_permit/inventory_item_canoe_permit.gd")
const PIIMeatNuggets := preload("res://game/inventory_items/meat_nuggets/inventory_item_meat_nuggets.gd")
const PIIFortuneTicket := preload("res://game/inventory_items/fortune_ticket/inventory_item_fortune_ticket.gd")
const PIIPolaroidWhale := preload("res://game/inventory_items/polaroid_whale/inventory_item_polaroid_whale.gd")
const PIILighthouseKey := preload("res://game/inventory_items/lighthouse_key/inventory_item_lighthouse_key.gd")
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
var Kazoo: PIIKazoo : get = get_Kazoo
var JellyJoy: PIIJellyJoy : get = get_JellyJoy
var RubberSquid: PIIRubberSquid : get = get_RubberSquid
var ClownWhistle: PIIClownWhistle : get = get_ClownWhistle
var TidePouch: PIITidePouch : get = get_TidePouch
var SouvenirShell: PIISouvenirShell : get = get_SouvenirShell
var TideTable: PIITideTable : get = get_TideTable
var GrotenBookmark: PIIGrotenBookmark : get = get_GrotenBookmark
var HarbourPass: PIIHarbourPass : get = get_HarbourPass
var ShellAnklet: PIIShellAnklet : get = get_ShellAnklet
var PsycorpBadge: PIIPsycorpBadge : get = get_PsycorpBadge
var CanoePermit: PIICanoePermit : get = get_CanoePermit
var MeatNuggets: PIIMeatNuggets : get = get_MeatNuggets
var FortuneTicket: PIIFortuneTicket : get = get_FortuneTicket
var PolaroidWhale: PIIPolaroidWhale : get = get_PolaroidWhale
var LighthouseKey: PIILighthouseKey : get = get_LighthouseKey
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
func get_Kazoo() -> PIIKazoo: return get_item_instance("Kazoo")
func get_JellyJoy() -> PIIJellyJoy: return get_item_instance("JellyJoy")
func get_RubberSquid() -> PIIRubberSquid: return get_item_instance("RubberSquid")
func get_ClownWhistle() -> PIIClownWhistle: return get_item_instance("ClownWhistle")
func get_TidePouch() -> PIITidePouch: return get_item_instance("TidePouch")
func get_SouvenirShell() -> PIISouvenirShell: return get_item_instance("SouvenirShell")
func get_TideTable() -> PIITideTable: return get_item_instance("TideTable")
func get_GrotenBookmark() -> PIIGrotenBookmark: return get_item_instance("GrotenBookmark")
func get_HarbourPass() -> PIIHarbourPass: return get_item_instance("HarbourPass")
func get_ShellAnklet() -> PIIShellAnklet: return get_item_instance("ShellAnklet")
func get_PsycorpBadge() -> PIIPsycorpBadge: return get_item_instance("PsycorpBadge")
func get_CanoePermit() -> PIICanoePermit: return get_item_instance("CanoePermit")
func get_MeatNuggets() -> PIIMeatNuggets: return get_item_instance("MeatNuggets")
func get_FortuneTicket() -> PIIFortuneTicket: return get_item_instance("FortuneTicket")
func get_PolaroidWhale() -> PIIPolaroidWhale: return get_item_instance("PolaroidWhale")
func get_LighthouseKey() -> PIILighthouseKey: return get_item_instance("LighthouseKey")
# ---- functions


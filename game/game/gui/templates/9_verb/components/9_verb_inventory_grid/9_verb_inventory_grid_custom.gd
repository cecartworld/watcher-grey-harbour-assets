@tool
extends "9_verb_inventory_grid.gd"
## Grey Harbour fix (22 Oct): PopochiuInventoryGrid names every empty slot "[Empty Slot]00", but sibling names must be
## unique, so Godot renames all but one ("[Empty Slot]01", "@...") and the stock _find_first_empty_slot() (exact name
## match) only ever found ONE free slot: the 2nd item held at once printed "No empty slot found" and never showed.
## Here a slot is empty when it holds no inventory item, whatever its name. MIN_SLOTS covers every item a player can
## hold at once (tests/test_inventory_capacity.gd).

const MIN_SLOTS := 16

func _ready() -> void:
	if number_of_slots < MIN_SLOTS: number_of_slots = MIN_SLOTS
	super()

func _find_first_empty_slot() -> Control:
	for slot: Control in box.get_children():
		var used := false
		for c in slot.get_children():
			if c is PopochiuInventoryItem: used = true
		if not used: return slot
	return null

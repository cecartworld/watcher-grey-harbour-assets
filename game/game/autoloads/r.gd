@tool
extends "res://addons/popochiu/engine/interfaces/i_room.gd"

# classes ----
const PRBeach := preload("res://game/rooms/beach/room_beach.gd")
const PRArcade := preload("res://game/rooms/arcade/room_arcade.gd")
const PRTavern := preload("res://game/rooms/tavern/room_tavern.gd")
const PRTimes := preload("res://game/rooms/times/room_times.gd")
# ---- classes

# nodes ----
var Beach: PRBeach : get = get_Beach
var Arcade: PRArcade : get = get_Arcade
var Tavern: PRTavern : get = get_Tavern
var Times: PRTimes : get = get_Times
# ---- nodes

# functions ----
func get_Beach() -> PRBeach: return get_runtime_room("Beach")
func get_Arcade() -> PRArcade: return get_runtime_room("Arcade")
func get_Tavern() -> PRTavern: return get_runtime_room("Tavern")
func get_Times() -> PRTimes: return get_runtime_room("Times")
# ---- functions


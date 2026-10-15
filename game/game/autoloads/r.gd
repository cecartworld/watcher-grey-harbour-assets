@tool
extends "res://addons/popochiu/engine/interfaces/i_room.gd"

# classes ----
const PRBeach := preload("res://game/rooms/beach/room_beach.gd")
const PRArcade := preload("res://game/rooms/arcade/room_arcade.gd")
# ---- classes

# nodes ----
var Beach: PRBeach : get = get_Beach
var Arcade: PRArcade : get = get_Arcade
# ---- nodes

# functions ----
func get_Beach() -> PRBeach: return get_runtime_room("Beach")
func get_Arcade() -> PRArcade: return get_runtime_room("Arcade")
# ---- functions


@tool
extends "res://addons/popochiu/engine/interfaces/i_room.gd"

# classes ----
const PRBeach := preload("res://game/rooms/beach/room_beach.gd")
# ---- classes

# nodes ----
var Beach: PRBeach : get = get_Beach
# ---- nodes

# functions ----
func get_Beach() -> PRBeach: return get_runtime_room("Beach")
# ---- functions


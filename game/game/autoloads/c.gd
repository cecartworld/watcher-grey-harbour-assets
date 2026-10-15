@tool
extends "res://addons/popochiu/engine/interfaces/i_character.gd"

# classes ----
const PCWatcher := preload("res://game/characters/watcher/character_watcher.gd")
# ---- classes

# nodes ----
var Watcher: PCWatcher : get = get_Watcher
# ---- nodes

# functions ----
func get_Watcher() -> PCWatcher: return get_runtime_character("Watcher")
# ---- functions


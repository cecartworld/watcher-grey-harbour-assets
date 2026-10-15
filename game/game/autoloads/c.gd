@tool
extends "res://addons/popochiu/engine/interfaces/i_character.gd"

# classes ----
const PCWatcher := preload("res://game/characters/watcher/character_watcher.gd")
const PCRevenant := preload("res://game/characters/revenant/character_revenant.gd")
# ---- classes

# nodes ----
var Watcher: PCWatcher : get = get_Watcher
var Revenant: PCRevenant : get = get_Revenant
# ---- nodes

# functions ----
func get_Watcher() -> PCWatcher: return get_runtime_character("Watcher")
func get_Revenant() -> PCRevenant: return get_runtime_character("Revenant")
# ---- functions


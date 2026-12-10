extends Node
## Game-wide state (saved/loaded automatically by Popochiu: every script var here is persisted).

signal act_changed(new_act: int)

## Story act: 1 and 2 = you play THE REVENANT; 3 = you play THE WATCHER.
var act := 1

## Popochiu script_name of the playable character for an act.
func player_for_act(n: int) -> String:
	return "Watcher" if n >= 3 else "Revenant"

## Advance/set the act and swap the Popochiu player accordingly.
## Usage from any script: Globals.set_act(3)
func set_act(n: int) -> void:
	act = n
	if n >= 3:
		var chain = load("res://game/act1/act3_chain.gd")
		if chain and bool(chain.call("enabled")):
			chain.call("lock_in")
	var pc := C.get_character(player_for_act(n))
	if pc and C.player != pc:
		C.player = pc
		# Re-enter the current room so Popochiu places the new PC in it.
		if R.current:
			R.goto_room(R.current.script_name)
			return
	act_changed.emit(n)


## Watcher conversation topic flags (game/dialogs/watcher). Persisted with the save.
var watcher_flags := {}

## Canon: only the Watcher can see the Revenant (rule lives in GHWatcherTree.SEES_REVENANT).
func can_see_revenant(npc: String) -> bool:
	return GHWatcherTree.can_see_revenant(npc)

## PROTOTYPE gate for the demo's local-AI free-talk choice. Off in release exports unless the
## project setting grey_harbour/prototype_free_talk is set true. The shipped game must not rely on it.
func free_talk_enabled() -> bool:
	return bool(ProjectSettings.get_setting("grey_harbour/prototype_free_talk", OS.is_debug_build()))

## Start the Watcher conversation (await it). Usable from any room.
func talk_to_watcher(entry := "") -> void:
	var t := GHWatcherTalk.new()
	get_tree().root.add_child(t)
	await t.run(entry)

## Watcher's Journal (PUZZLES.md 1.1): clue entries + hint levels, stored in watcher_flags["journal"].
func journal_add(puzzle_id: String, hint_level: int) -> void: GHJournal.journal_add(puzzle_id, hint_level)
func journal_has(entry_id: String) -> bool: return GHJournal.has_entry(entry_id)
func journal_event(event: String) -> Array: return GHJournal.trigger(event)

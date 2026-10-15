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
	var pc := C.get_character(player_for_act(n))
	if pc and C.player != pc:
		C.player = pc
		# Re-enter the current room so Popochiu places the new PC in it.
		if R.current:
			R.goto_room(R.current.script_name)
			return
	act_changed.emit(n)

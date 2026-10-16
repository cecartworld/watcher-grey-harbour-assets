@tool
extends GHDemoRoom
## Grey Harbour Tavern: fixed angle on the demo's INT_TAVERN v4 (scripts/interior_tavern.gd), pocket (600, 0, 0).
## Stairs are open (interior_tavern._open_stairs); the mysterious stranger's spot is the 3rd tread (STRANGER_SPOT),
## held by a dim look-only placeholder until CEC picks the character. Patrons are look-only (they can't see a ghost).

const Data := preload('room_tavern_state.gd')
const POCKET := Vector3(600, 0, 0)
const IT := preload("res://scripts/interior_tavern.gd")
const PATRON_LOOK := {
	"Hook": "A one-handed old salt nursing a dark rum. He looks straight through you.",
	"OldJory": "Old Jory, mumbling a sea shanty into his tankard.",
	"Silas": "Silas, a sour sailor, counting coins that aren't his.",
	"Ned": "Ned, a deckhand, drinking like the tide owes him money.",
	"DozyDan": "Dozy Dan, asleep upright. Even awake he wouldn't see you.",
	"Barnaby": "Barnaby, a barrel of a man with a barrel of ale.",
	"Peg": "Peg, the bartender, polishing a glass that will never be clean.",
}

var state: Data = load("res://game/rooms/tavern/room_tavern.tres")
var interior: Node3D
var stranger: MeshInstance3D

func _setup_world() -> void:
	var door = world.main.get("interior_door")
	await door.enter()
	interior = door.interior
	GHTavernDressing.apply(interior)   # 5 patrons + bartender Peg, Victrola + records (NW corner)
	world.place_player(POCKET + Vector3(2.0, 0.1, 37.2))   # beside the near tables, clear of the stairs view
	world.set_camera(POCKET + Vector3(1.4, 2.3, 34.6), POCKET + Vector3(4.2, 1.2, 38.9), 66.0)   # bar + open stairs, stranger on step 3
	var spot: Array = IT.STRANGER_SPOT["godot"]
	var sp := POCKET + Vector3(spot[0], spot[1], spot[2])
	stranger = MeshInstance3D.new()   # PLACEHOLDER: hooded silhouette on the 3rd step
	var cm := CapsuleMesh.new(); cm.radius = 0.24; cm.height = 1.7
	var m := StandardMaterial3D.new(); m.albedo_color = Color("#4a5059"); m.roughness = 1.0; cm.material = m
	stranger.mesh = cm
	world.main.add_child(stranger)
	stranger.global_position = sp + Vector3(0, 0.85, 0)
	var list := [
		["Stairs", POCKET + Vector3(4.45, 1.6, 40.0), Vector3(1.0, 3.2, 3.2),
			"Narrow stairs climbing into the dark. Nothing blocks them now.", "", true, true],
		["Stranger on the stairs", sp + Vector3(0, 0.9, 0), Vector3(0.7, 1.9, 0.7),
			"A figure on the third step, half in shadow. Waiting for someone. (Placeholder: character to come.)", "", true, true],
		["Bar", interior.empty_global("INT_TAVERN_IA_Bar") + Vector3(0, 1.0, 0.5), Vector3(3.0, 1.2, 0.8),
			"A scarred bar, sticky with a century of rum.", "", true, true],
		["Hearth", interior.empty_global("INT_TAVERN_IA_Hearth") + Vector3(0.5, 0.8, 0.6), Vector3(1.0, 1.6, 1.0),
			"A low fire. It doesn't warm you. Nothing does any more.", "", true, true],
		["Victrola", POCKET + GHTavernDressing.VICTROLA_POS + Vector3(0, 0.9, 0), Vector3(0.8, 1.8, 0.8),
			"An old Victrola on its stand, the horn dented. A stack of records leans beside it.", "", true, true],
		["Tavern door", interior.empty_global("INT_TAVERN_SpawnIn") + Vector3(0, 1.2, -1.2), Vector3(2, 2.4, 0.6),
			"The door back out to the plaza.", "", true, true],
	]
	for k in interior.patrons_present():
		var n: Node3D = interior.patrons[k]["node"]
		list.append([str(k), n.global_position + Vector3(0, 0.9, 0), Vector3(0.8, 1.6, 0.8),
			PATRON_LOOK.get(str(k), "%s, one of the Tavern regulars. Clowns, by the look of it." % k), "", true, true])
	world.add_hotspots(list)
	for k in interior.patrons_present():   # same hook structure as townsfolk, talkable=false (look-only for now)
		var phs: Node = world.main.get_node_or_null(str(k).replace(" ", "_"))
		if phs: GHNpcHooks.tag(phs, str(k), "clown" if interior.patrons[k].get("event", false) else "patron")
	if OS.get_cmdline_user_args().has("--wide"):   # preview angle: whole room, bar, patrons, Victrola corner
		world.set_camera(POCKET + Vector3(4.3, 2.7, 34.7), POCKET + Vector3(-3.0, 0.8, 40.6), 70.0)
	if OS.get_cmdline_user_args().has("--victrola"):   # preview angle: the Victrola corner
		world.set_camera(POCKET + Vector3(-1.6, 1.7, 38.7), POCKET + GHTavernDressing.VICTROLA_POS + Vector3(0, 0.9, 0), 55.0)
	await get_tree().create_timer(0.8).timeout   # the door's fade re-spawns the player at SpawnIn; re-place after it
	world.place_player(POCKET + Vector3(2.0, 0.1, 37.2))

func _verb(hs, cmd: int) -> bool:
	if hs.name == "Tavern_door" and cmd in [V.OPEN, V.USE, V.WALK_TO]:
		R.goto_room("Beach")
		return true
	if cmd == V.TALK_TO and not Globals.can_see_revenant(hs.name):   # canon: only the Watcher sees the Revenant
		await C.player.say("They can't see me. Nobody here can.")
		return true
	return false

func _on_room_exited() -> void: pass
func _on_restore_from_savegame() -> void: pass

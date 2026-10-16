@tool
extends GHDemoRoom
## Grey Harbour Times: fixed angle on the demo's INT_TIMES (scripts/interior_times.gd), pocket (700, 0, 0).
## The LATEST EDITION board's headline follows story flags (interior_times.current_headline()); our Popochiu
## flags (Globals.watcher_flags) are fed into the demo flag store first. Ezra Platen is a look-only PLACEHOLDER
## at the press (his topics await CEC).

const Data := preload('room_times_state.gd')
const POCKET := Vector3(700, 0, 0)

var state: Data = load("res://game/rooms/times/room_times.tres")
var interior: Node3D
var ezra: MeshInstance3D

func _setup_world() -> void:
	var door = world.main.get("times_door")
	await door.enter()
	interior = door.interior
	world.place_player(interior.empty_global("INT_TIMES_SpawnIn") + Vector3(-0.9, 0.1, 0.4))   # by the door, clear of the press view
	_main_cam()
	sync_headline()
	var press: Vector3 = interior.empty_global("INT_TIMES_IA_Press")
	ezra = MeshInstance3D.new()   # PLACEHOLDER: Mr. Ezra Platen ("Ink-Thumb Ezra") by the press
	var cm := CapsuleMesh.new(); cm.radius = 0.25; cm.height = 1.75
	var m := StandardMaterial3D.new(); m.albedo_color = Color("#3a3128"); m.roughness = 1.0; cm.material = m
	ezra.mesh = cm
	world.main.add_child(ezra)
	ezra.global_position = press + Vector3(-0.6, 0.88, -0.5)
	world.add_hotspots([
		["LATEST EDITION board", interior.empty_global("INT_TIMES_IA_FrontPagesEast") + Vector3(0.5, 1.5, 0), Vector3(0.3, 1.2, 1.4),
			"", "", true, true],
		["Printing press", press + Vector3(0.6, 1.0, 0), Vector3(1.6, 2.0, 1.6),
			"The great iron press. It smells of ink and hot oil.", "", true, true],
		["Ezra Platen", ezra.global_position + Vector3(0, 0.1, 0), Vector3(0.7, 1.9, 0.7),
			"Mr. Ezra Platen, \"Ink-Thumb Ezra\", squinting at a proof. He hasn't noticed you. (Placeholder.)", "", true, true],
		["Times door", interior.empty_global("INT_TIMES_SpawnIn") + Vector3(0, 1.2, -1.2), Vector3(2, 2.4, 0.6),
			"The door back out to the quay.", "", true, true],
	])
	if OS.get_cmdline_user_args().has("--board"): board_cam()   # screenshot hook for the second angle

func _main_cam() -> void: world.set_camera(POCKET + Vector3(11.0, 2.0, 28.2), POCKET + Vector3(15.6, 1.1, 30.8), 64.0)
## Second angle: close on the LATEST EDITION board (east wall) so the headline is readable.
func board_cam() -> void:
	var b: Vector3 = interior.empty_global("INT_TIMES_IA_FrontPagesEast")
	world.set_camera(b + Vector3(-1.4, 1.55, 0), b + Vector3(1.0, 1.5, 0), 50.0)

## Push Popochiu story flags into the demo's flag store and refresh the board. Returns the headline text.
func sync_headline() -> String:
	var dlg = world.main.get("dialogue")
	if dlg:
		for f in Globals.watcher_flags: dlg.flags[f] = true
	interior.refresh_headline()
	return interior.headline_text()

func _verb(hs, cmd: int) -> bool:
	if hs.name == "LATEST_EDITION_board" and cmd == V.LOOK_AT:
		board_cam()
		await C.player.say("LATEST EDITION: %s" % sync_headline())
		_main_cam()
		return true
	if hs.name == "Times_door" and cmd in [V.OPEN, V.USE, V.WALK_TO]:
		R.goto_room("Beach")
		return true
	if cmd == V.TALK_TO and not Globals.can_see_revenant(hs.name):
		await C.player.say("He can't see me. Nobody here can.")
		return true
	return false

func _on_room_exited() -> void: pass
func _on_restore_from_savegame() -> void: pass

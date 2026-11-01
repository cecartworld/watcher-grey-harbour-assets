@tool
extends GHDemoRoom
## Grey Harbour Arcade: the demo's INT_ARCADE interior (scripts/interior_arcade.gd) with Salvoltar's cabinet.
## Entered through the demo's own Arcade door (pocket 800, 0, 0); the camera is pinned inside.

const Data := preload('room_arcade_state.gd')
const POCKET := Vector3(800, 0, 0)

var state: Data = load("res://game/rooms/arcade/room_arcade.tres")
var interior: Node3D

func _setup_world() -> void:
	var door = world.main.get("arcade_door")
	await door.enter()
	interior = door.interior
	world.place_player(interior.empty_global("INT_ARCADE_SpawnIn") + Vector3(0.9, 0.1, 2.2))  # step aside, clear of the camera
	world.set_camera(POCKET + Vector3(-15.2, 2.0, 27.4), POCKET + Vector3(-15.215, 1.1, 34.0), 62.0)
	var ia: Vector3 = interior.empty_global("INT_ARCADE_IA_Salvoltar")
	world.add_hotspots([
		["Salvoltar", POCKET + Vector3(-15.215, 1.3, 34.0), Vector3(1.4, 2.2, 1.0),
			"Salvoltar, the fortune-teller, asleep behind the glass. His orb glows a faint purple.",
			"", false, true],
		["Mordecai Crowley", POCKET + Vector3(-13.6, 0.9, 33.4), Vector3(0.8, 1.8, 0.8),
			GHMordecaiMask.LOOK, "", false, true],   # P2.274
		["Arcade door", interior.empty_global("INT_ARCADE_SpawnIn") + Vector3(0, 1.2, -0.6), Vector3(2, 2.4, 0.6),
			"The door back out to the quay.", "", true, true],
	])
	for c in world.main.get_children():
		if c is Area3D and c.name in ["Salvoltar", "Arcade_door"]:
			if c.name == "Salvoltar": c.walk_to = ia

func _verb(hs, cmd: int) -> bool:
	if hs.name == "Salvoltar" and cmd in [V.USE, V.TALK_TO, V.PUSH, V.PULL, V.GIVE]:
		world.walk_to(hs.walk_to)
		await world.arrived
		if not interior.interact():
			await C.player.say("He's busy reading someone else's fate.")
		return true
	if hs.name == "Mordecai_Crowley" and cmd in [V.TALK_TO, V.GIVE]:   # P2.274: the mask for the ship's mooring
		var has_mask := I.is_item_in_inventory(GHMordecaiMask.ITEM)
		var r := GHMordecaiMask.respond(has_mask)
		if r.gives: await C.player.say(GHMordecaiMask.HAND_OVER)
		await C.player.say("\"%s\"" % r.line)   # someone else's words are quoted (GHNpcHooks convention)
		if r.gives: await GHMordecaiMask.give(I)
		return true
	if hs.name == "Arcade_door" and cmd in [V.OPEN, V.USE, V.WALK_TO]:
		R.goto_room("Beach")
		return true
	return false

func _on_room_exited() -> void: pass
func _on_restore_from_savegame() -> void: pass

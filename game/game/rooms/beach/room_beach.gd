@tool
extends GHDemoRoom
## Beach (Act 1 opening): a fast-travel angle onto the canon demo world's shingle beach.

const Data := preload('room_beach_state.gd')
const BEACH_DEFS := preload("res://rooms/beach/beach_room.gd")   # HOTSPOTS list (look/use text, pier scope)

var state: Data = load("res://game/rooms/beach/room_beach.tres")
var journal: MeshInstance3D

func _setup_world() -> void:
	world.set_camera(Vector3(33, 9, 47.5), Vector3(36.5, 0, 32))
	world.place_player(Vector3(30, 0.2, 28))
	var list: Array = BEACH_DEFS.HOTSPOTS.duplicate(true)
	for d in list:   # the demo's Watcher stands at the end of the main pier (canon)
		if d[0] == "The Watcher": d[1] = Vector3(-0.35, 1.0, -43.6)
	if Globals.act >= 3:   # Act 3: you ARE the Watcher; no hotspot to talk to yourself
		list = list.filter(func(d): return d[0] != "The Watcher")
	if state.journal_taken:
		list = list.filter(func(d): return d[0] != "Watcher's Journal")
	world.add_hotspots(list)
	if not state.journal_taken:   # the half-buried journal, layered onto the demo beach
		journal = MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(0.22, 0.05, 0.3)
		var m := StandardMaterial3D.new(); m.albedo_color = Color("#4a3426"); bm.material = m
		journal.mesh = bm
		journal.position = Vector3(37.7, 0.03, 31.5)
		journal.rotation_degrees = Vector3(18, 35, 0)
		world.main.add_child(journal)

func _verb(hs, cmd: int) -> bool:
	if hs.name == "Watchers_Journal" and cmd in [V.PICK_UP, V.USE, V.OPEN, V.PULL] and not state.journal_taken:
		if GHAct1Chain.enabled():
			var refused: Dictionary = GHAct1Chain.take_journal()
			await C.player.say(String(refused.lines[0]))
			return true
		world.walk_to(hs.walk_to)
		await world.arrived
		state.journal_taken = true
		if journal: journal.queue_free()
		hs.queue_free()
		await I.Journal.add()
		await C.player.say(hs.use_text)
		return true
	if hs.name == "The_Watcher" and cmd == V.TALK_TO and Globals.act < 3:
		if GHAct1Chain.enabled():
			var beat: Dictionary = GHAct1Chain.talk_watcher()
			if beat.ok:
				if beat.get("walk", false):
					await GHAct1Chain.play_fetch(world)
					state.journal_taken = true
					if journal: journal.queue_free(); journal = null
					var lump: Node = world.main.get_node_or_null("Watchers_Journal")
					if lump: lump.queue_free()
				for l in beat.lines:
					await C.player.say(String(l))
				await GHAct1Chain.flush_pockets()
				return true
		world.walk_to(hs.walk_to + Vector3(0, 0, 2.5))   # out along the pier to him (give up after 20 s)
		var t := get_tree().create_timer(20.0)
		while world.target != Vector3.INF and t.time_left > 0.0: await get_tree().process_frame
		world.target = Vector3.INF
		await Globals.talk_to_watcher()
		return true
	return false

func _on_room_transition_finished() -> void:
	if not Engine.is_editor_hint() and OS.get_cmdline_user_args().has("--talk-watcher"):
		Globals.talk_to_watcher()   # screenshot/test hook: open the conversation without the walk
	super()

func _on_room_exited() -> void: pass
func _on_restore_from_savegame() -> void: pass

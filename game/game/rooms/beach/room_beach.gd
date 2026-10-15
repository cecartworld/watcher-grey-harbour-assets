@tool
extends PopochiuRoom
## Beach (Act 1 opening). Popochiu 2D room whose background is the 3D beach
## (res://rooms/beach/beach.tscn) rendered in a SubViewport. Clicks on the
## background are raycast into the 3D camera and routed through Popochiu's
## 9-verb commands; the Popochiu PC (Revenant; Watcher in Act 3) is kept glued to the 3D player body's
## head so overhead dialogue, inventory and saves stay Popochiu-native.

const Data := preload('room_beach_state.gd')
const BEACH_3D := preload("res://rooms/beach/beach.tscn")
const V := NineVerbCommands.Commands

var state: Data = load("res://game/rooms/beach/room_beach.tres")
var beach3d: Node3D
var svc: SubViewportContainer
var _busy := false


#region Virtual ####################################################################################
func _on_room_entered() -> void:
	if Engine.is_editor_hint(): return
	var layer := CanvasLayer.new()
	layer.layer = -1  # behind the room's 2D world (PC, dialogue) and the GUI
	add_child(layer)
	svc = SubViewportContainer.new()
	svc.stretch = true
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	svc.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(svc)
	var sv := SubViewport.new()
	sv.size = Vector2i(width, height)
	sv.handle_input_locally = false
	svc.add_child(sv)
	beach3d = BEACH_3D.instantiate()
	beach3d.embedded = true
	sv.add_child(beach3d)
	if state.journal_taken:
		beach3d.take_journal()
	svc.gui_input.connect(_on_bg_input)
	Globals.act_changed.connect(_on_act_changed)
	_on_act_changed(Globals.act)


## Acts 1-2: player = THE REVENANT, the Watcher is an NPC on the middle pier.
## Act 3: player = THE WATCHER (Globals.set_act(3) swaps the Popochiu PC; this swaps the 3D body).
func _on_act_changed(act: int) -> void:
	beach3d.set_player_body(act >= 3)
	if C.player:
		C.player.can_move = false   # walking happens in 3D
		C.player.modulate.a = 0.0   # 2D sprite hidden; the 3D model is the visual


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint(): return
	if OS.get_cmdline_user_args().has("--screenshot"):
		for i in 30: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[-1])
		get_tree().quit()


func _on_room_exited() -> void:
	pass


func _on_restore_from_savegame() -> void:
	if beach3d and state.journal_taken:
		beach3d.take_journal()
#endregion


func _process(_dt: float) -> void:
	if Engine.is_editor_hint() or beach3d == null or C.player == null: return
	C.player.position = _to_room(beach3d.watcher_head_screen())


func _to_room(p: Vector2) -> Vector2:
	return p * Vector2(width, height) / svc.size if svc and svc.size.x > 0 else p


func _to_sv(p: Vector2) -> Vector2:
	return p * Vector2(width, height) / svc.size


func _on_bg_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var h: Dictionary = beach3d.pick(_to_sv(ev.position))
		var hs = h.get("hotspot")
		G.show_hover_text("%s %s" % [E.get_current_command_name(), hs.display_name] if hs else E.get_current_command_name())
		return
	if not (ev is InputEventMouseButton and ev.pressed) or _busy: return
	svc.accept_event()
	var hit: Dictionary = beach3d.pick(_to_sv(ev.position))
	if hit.is_empty(): return
	var hs = hit.hotspot
	var cmd: int = E.current_command
	if ev.button_index == MOUSE_BUTTON_RIGHT:
		cmd = V.LOOK_AT if hs else V.WALK_TO  # 9-verb "suggested command"
	if hs == null or cmd == V.WALK_TO:
		if hs and not hs.reachable:
			_busy = true
			await C.player.say("I can't get out there from here.")
			_busy = false
			return
		beach3d.walk_to(hit.position if hs == null else hs.walk_to)
		return
	_busy = true
	await _run_verb(hs, cmd)
	_busy = false
	E.current_command = V.WALK_TO


func _run_verb(hs, cmd: int) -> void:
	match cmd:
		V.LOOK_AT:
			await C.player.say(hs.look_text)
		V.PICK_UP, V.USE, V.OPEN, V.PULL:
			if hs.look_only:
				await C.player.say("I can only look at that from here.")
			elif hs.name == "Watchers_Journal" and not state.journal_taken:
				beach3d.walk_to(hs.walk_to)
				await beach3d.arrived
				state.journal_taken = true
				beach3d.take_journal()
				await I.Journal.add()
				await C.player.say(hs.use_text)
		V.TALK_TO:
			if hs.name == "The_Watcher":
				await C.player.say("Hello? ...Hello!")
				await G.show_system_text("The Watcher doesn't turn around. His eyes stay on the lighthouse.")
			else:
				await C.player.say("It doesn't answer. Not in daylight, anyway.")
		_:
			await C.player.say("I don't think that would help.")

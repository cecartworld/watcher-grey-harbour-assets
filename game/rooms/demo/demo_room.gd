@tool
## Shared Popochiu-room bridge: SubViewport background showing the canon demo world (demo_world.gd),
## 2D clicks -> 3D raycast -> walk / 9-verb commands, overhead dialogue glued to the 3D player,
## and a Map button for fast travel (rooms/demo/fast_travel.gd).
class_name GHDemoRoom
extends PopochiuRoom

const DEMO_WORLD := preload("res://rooms/demo/demo_world.gd")
const FAST_TRAVEL := preload("res://rooms/demo/fast_travel.gd")
const V := NineVerbCommands.Commands

var world: Node3D
var svc: SubViewportContainer
var _busy := false
var world_ready := false   # set once _setup_world (door fades, camera preset) has finished

# ---- override in rooms ----
func _setup_world() -> void: pass           # set camera, place player, add hotspots
func _verb(_hs, _cmd: int) -> bool: return false   # room-specific verbs; true = handled

func _on_room_entered() -> void:
	if Engine.is_editor_hint(): return
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	svc = SubViewportContainer.new()
	svc.stretch = true
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	svc.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(svc)
	var sv := SubViewport.new()
	sv.size = Vector2i(width, height)
	sv.handle_input_locally = false
	sv.audio_listener_enable_3d = true
	svc.add_child(sv)
	world = DEMO_WORLD.new()
	sv.add_child(world)
	svc.gui_input.connect(_on_bg_input)
	if C.player:
		C.player.can_move = false
		C.player.modulate.a = 0.0
	var ft := FAST_TRAVEL.new()
	add_child(ft)
	await get_tree().process_frame
	if OS.get_cmdline_user_args().has("--act3"): Globals.act = 3   # screenshot/test hook
	world.apply_act(Globals.act)
	if not Globals.act_changed.is_connected(world.apply_act): Globals.act_changed.connect(world.apply_act)
	await _setup_world()
	world_ready = true

func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint(): return
	var args := OS.get_cmdline_user_args()
	if args.has("--screenshot"):
		while not world_ready: await get_tree().process_frame
		for i in 90: await get_tree().process_frame
		var out: String = args[-1] if script_name == "Beach" else args[-1].replace(".png", "_%s.png" % script_name.to_lower())
		get_viewport().get_texture().get_image().save_png(out)
		var gi := args.find("--goto")   # -- --goto Tavern --screenshot out.png : start in another room
		if gi >= 0 and script_name == "Beach":
			R.goto_room(args[gi + 1])
			return
		if args.has("--then-arcade") and script_name != "Arcade":
			R.goto_room("Arcade")
			return
		get_tree().quit()

func _process(_dt: float) -> void:
	if Engine.is_editor_hint() or world == null or world.cam == null or C.player == null: return
	C.player.position = world.head_screen() * Vector2(width, height) / Vector2(svc.size)

func _sv(p: Vector2) -> Vector2:
	return p * Vector2(width, height) / Vector2(svc.size)

func _on_bg_input(ev: InputEvent) -> void:
	if world == null: return
	if ev is InputEventMouseMotion:
		var h: Dictionary = world.pick(_sv(ev.position))
		var hs = h.get("hotspot")
		G.show_hover_text("%s %s" % [E.get_current_command_name(), hs.display_name] if hs else E.get_current_command_name())
		return
	if not (ev is InputEventMouseButton and ev.pressed) or _busy: return
	svc.accept_event()
	var hit: Dictionary = world.pick(_sv(ev.position))
	if hit.is_empty(): return
	var hs = hit.hotspot
	var cmd: int = E.current_command
	if ev.button_index == MOUSE_BUTTON_RIGHT:
		cmd = V.LOOK_AT if hs else V.WALK_TO
	if hs == null or cmd == V.WALK_TO:
		if hs and not hs.reachable:
			_busy = true
			await C.player.say("I can't get out there from here.")
			_busy = false
			return
		world.walk_to(hit.position if hs == null else hs.walk_to)
		return
	_busy = true
	if not await _verb(hs, cmd):
		match cmd:
			V.LOOK_AT: await C.player.say(hs.look_text)
			V.TALK_TO: await C.player.say("It doesn't answer.")
			_:
				await C.player.say("I can only look at that from here." if hs.look_only else "I don't think that would help.")
	_busy = false
	E.current_command = V.WALK_TO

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
const GUI_SCRIPT := preload("res://game/gui/gui.gd")

## Default left-click action on a hotspot when the verb bar is hidden: talk to talkable NPCs (and Sirena), pick up /
## use things that aren't look-only (the Bureau shell note), otherwise walk there as before. Right-click always looks.
static func hover_for(hs) -> String:
	if hs == null: return ""
	if hs.has_meta("rest_spot") and GHRestSpot.offered(String(hs.get_meta("rest_spot", ""))):
		return GHRestSpot.HOVER
	if GHAct1Chain.enabled():
		if String(hs.name) == "Watchers_Journal": return GHAct1Chain.hover_journal()
		if String(hs.name) == "The_Watcher": return GHAct1Chain.hover_watcher()
	if GHAct2Chain.enabled() and GHAreaGate.story_act() >= 2:
		return GHAct2Chain.hover_for(hs)
	return ""

static func default_command(hs) -> int:
	if hs == null: return V.WALK_TO
	if hs.has_meta("rest_spot") and GHRestSpot.offered(String(hs.get_meta("rest_spot", ""))):
		return V.USE
	if hs.has_meta("npc_kind"):
		var k := String(hs.get_meta("npc_kind"))
		if k == "shell_note": return V.PICK_UP
		if k == "phone_booth": return V.USE
		if bool(hs.get_meta("talkable", false)) or k == "siren": return V.TALK_TO
	if not hs.look_only: return V.USE
	return V.WALK_TO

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
	GHNpcHooks.attach(world)   # talk/look hooks riding on the townsfolk + Bureau-Crabs (CEC via Ops 16 Oct)
	world_ready = true
	_walk_demo()   # not awaited: Popochiu waits for _on_room_entered before the room transition

## Capture hook: -- --walk-demo x,z;x,z (world coords). Gives up on a point after 8 s.
func _walk_demo() -> void:
	var wi := OS.get_cmdline_user_args().find("--walk-demo")   # capture hook: -- --walk-demo x,z;x,z (world coords)
	if wi >= 0 and not (script_name == "Beach" and OS.get_cmdline_user_args().has("--goto")):
		for i in 100: await get_tree().process_frame
		for pt in OS.get_cmdline_user_args()[wi + 1].split(";"):
			var v := pt.split_floats(",")
			world.walk_to(Vector3(v[0], 0, v[1]))
			var t := get_tree().create_timer(8.0)
			while world.target != Vector3.INF and t.time_left > 0.0: await get_tree().physics_frame
			world.target = Vector3.INF
			for i in 36: await get_tree().physics_frame

func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint(): return
	var args := OS.get_cmdline_user_args()
	if args.has("--goto") and not args.has("--screenshot") and script_name == "Beach":
		while not world_ready: await get_tree().process_frame
		for i in 30: await get_tree().process_frame
		R.goto_room(args[args.find("--goto") + 1])   # capture runs (--write-movie) start in another room
		return
	if args.has("--screenshot"):
		while not world_ready: await get_tree().process_frame
		for i in 90: await get_tree().process_frame
		var fdi := args.find("--frames")
		if fdi >= 0 and (not args.has("--goto") or script_name != "Beach"):   # capture: N frames as jpgs, then quit
			for n in int(args[fdi + 2]):
				await get_tree().process_frame
				get_viewport().get_texture().get_image().save_jpg("%s/f%05d.jpg" % [args[fdi + 1], n], 0.9)
			get_tree().quit()
			return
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

func _chain_use(hs) -> Variant:
	if hs == null or not GHAct1Chain.enabled(): return null
	var inv = get_node_or_null("/root/I")
	if inv == null: return null
	var active = inv.get("active")
	if active == null: return null
	var kind := String(hs.get_meta("npc_kind", ""))
	var item := String(active.script_name)
	var used = GHAct1Chain.give_item(item, kind)
	if used == null:
		used = GHAct2Chain.give_item(item, kind)
	return used

func _on_bg_input(ev: InputEvent) -> void:
	if world == null: return
	if ev is InputEventMouseMotion:
		var h: Dictionary = world.pick(_sv(ev.position))
		var hs = h.get("hotspot")
		var custom := hover_for(hs)
		if custom != "":
			G.show_hover_text(custom)
		else:
			G.show_hover_text("%s %s" % [E.get_current_command_name(), hs.display_name] if hs else E.get_current_command_name())
		return
	if not (ev is InputEventMouseButton and ev.pressed) or _busy: return
	svc.accept_event()
	var hit: Dictionary = world.pick(_sv(ev.position))
	if hit.is_empty(): return
	var hs = hit.hotspot
	var chain = _chain_use(hs)
	if chain is Dictionary:
		_busy = true
		for l in chain.lines:
			await C.player.say(String(l))
		await GHAct1Chain.flush_pockets()
		_busy = false
		E.current_command = V.WALK_TO
		return
	var cmd: int = E.current_command
	if ev.button_index == MOUSE_BUTTON_RIGHT:
		cmd = V.LOOK_AT if hs else V.WALK_TO
	elif hs and cmd == V.WALK_TO and not GUI_SCRIPT.verb_bar_enabled():
		cmd = default_command(hs)   # no verb bar (CEC 16 Oct): left-click a hotspot = its default action
	if hs == null or cmd == V.WALK_TO:
		if hs and not hs.reachable:
			_busy = true
			await C.player.say("I can't get out there from here.")
			_busy = false
			return
		world.walk_to(hit.position if hs == null else hs.walk_to)
		return
	_busy = true
	if not await _verb(hs, cmd) and not await GHNpcHooks.handle(self, hs, cmd):
		match cmd:
			V.LOOK_AT: await C.player.say(hs.look_text)
			V.TALK_TO: await C.player.say("It doesn't answer.")
			_:
				await C.player.say("I can only look at that from here." if hs.look_only else "I don't think that would help.")
	_busy = false
	E.current_command = V.WALK_TO

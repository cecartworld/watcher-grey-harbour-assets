extends Node3D
## A building door -> one of Ops' interiors, each its own scene parked off the map at its own POCKET.
## v6.1 wrote this for the plaza Tavern; v6.2 made it per-instance (configure()) for three doors (main.gd):
##   InteriorDoor        Tavern  res://scenes/int_tavern.tscn  door (-0.065, 0, 34.1)   POCKET (600, 0, 0)
##   InteriorDoorTimes   Times   res://scenes/int_times.tscn   door (15.18, 0, 26.31)   POCKET (700, 0, 0)
##   InteriorDoorArcade  Arcade  res://scenes/int_arcade.tscn  door (-15.215, 0, 26.40) POCKET (800, 0, 0)
## (DOOR = the face of the exterior collider in front of the visible leaf: the player capsule stops 0.3 m short.)
##  * Background load: once the player is within PRELOAD_DIST of the door the interior scene is requested on a
##    loader thread (ResourceLoader.load_threaded_request); entering only instantiates it (first time).
##  * Going in: walk into the doorway (EnterTrigger on the step, no key) or tap / click the door when close
##    (TAP_DIST; a hint shows). The screen fades to black (FADE s), the town is hidden and paused - every 3D child
##    of Main except the player, camera, the doors + interiors (group "interior_sys") and the Area3D music zones
##    gets visible = false and PROCESS_MODE_DISABLED (bodies leave the physics space, timers / tweens / animations
##    hold); nothing is freed - and the player is put on <PREFIX>_SpawnIn facing into the room.
##    HarbourAudio.set_indoors(true).
##  * Going out: the ExitTrigger at DoorOut (0.8 m deep) or a tap on the door inside: fade, the town comes back
##    exactly as it was, the player stands on <PREFIX>_SpawnOut facing the quay / plaza; set_indoors(false). The
##    interior stays loaded (hidden, disabled) for the next visit. A 1 s cooldown stops instant re-entry.
##  * Only one interior at a time: a door will not open while main.indoors_lock is set by another.
##  * The pockets are far off the map and 100 m apart, above y -3 (main.gd's fall recovery).

signal entered_interior
signal left_interior

var SCENE := "res://scenes/int_tavern.tscn"
var DOOR := Vector3(-0.065, 0.0, 34.1)    # exterior door face (Ops' measured centre x -0.065; step z 33.67..34.1)
var POCKET := Vector3(600.0, 0.0, 0.0)
var prefix := "INT_TAVERN"                 # Ops' empty prefix (<prefix>_SpawnIn, _SpawnOut, _DoorOut)
var title := "the Tavern"
var node_name := "IntTavern"
const PRELOAD_DIST := 12.0
const TAP_DIST := 2.2
const FADE := 0.35
const COOLDOWN := 1.0

var main: Node3D
var player: CharacterBody3D
var view: Node3D
var interior: Node3D
var hint_enabled := true          # false: no "Tap the door" label (look-dev stills from Ops' camera empties)
var enabled := true               # false: the door is just a door (tests that walk into the Tavern front)
var inside := false
var busy := false
var requested := false
var entries := 0
var exits := 0
var town_hidden := 0              # nodes hidden on the last entry (tests)
var load_ms := -1                 # time from the threaded request to "loaded" (tests / report)
var _req_ms := 0
var _cool := 0.0
var _hidden: Array = []          # [node, visible, process_mode]
var _fade: ColorRect
var _hint: Label
var _press_pos := Vector2.ZERO
var _press_ms := 0
var enter_area: Area3D


## per-door settings; call before setup() (defaults = the plaza Tavern)
func configure(prefix_: String, scene: String, door: Vector3, pocket: Vector3, title_: String, node_name_: String) -> void:
	prefix = prefix_
	SCENE = scene
	DOOR = door
	POCKET = pocket
	title = title_
	node_name = node_name_


func setup(m: Node3D, p: CharacterBody3D, v: Node3D) -> void:
	add_to_group("interior_sys")
	main = m
	player = p
	view = v
	enter_area = Area3D.new()
	enter_area.name = "EnterTrigger"
	enter_area.monitorable = false
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.3, 2.0, 0.7)       # on the step in front of the door face (Tavern z 33.4..34.1)
	cs.shape = box
	enter_area.add_child(cs)
	add_child(enter_area)
	enter_area.global_position = DOOR + Vector3(0, 1.0, -0.35)
	enter_area.body_entered.connect(func(b: Node) -> void:
		if b.is_in_group("player"):
			enter())
	var layer := CanvasLayer.new()
	layer.layer = 110
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.offset_left = -220
	_hint.offset_right = 220
	_hint.offset_top = -86
	_hint.offset_bottom = -56
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_hint.add_theme_constant_override("outline_size", 6)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	layer.add_child(_hint)


func _door_point() -> Vector3:
	if inside and interior:
		return interior.empty_global(prefix + "_DoorOut")
	return DOOR


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _process(delta: float) -> void:
	if player == null:
		return
	_cool = maxf(0.0, _cool - delta)
	if not requested and _flat_dist(player.global_position, DOOR) < PRELOAD_DIST:
		requested = true
		_req_ms = Time.get_ticks_msec()
		ResourceLoader.load_threaded_request(SCENE)
		print("[interior] %s: background load started (player %.1f m from the door)" % [title, _flat_dist(player.global_position, DOOR)])
	if requested and load_ms < 0 and ResourceLoader.load_threaded_get_status(SCENE) == ResourceLoader.THREAD_LOAD_LOADED:
		load_ms = Time.get_ticks_msec() - _req_ms
		print("[interior] %s: loaded in the background in %d ms" % [title, load_ms])
	# standing in a trigger when the cooldown ends (body_entered fired during the fade) still counts
	if not busy and _cool <= 0.0:
		if inside and interior and interior.exit_area.overlaps_body(player):
			leave()
		elif not inside and enabled and enter_area.overlaps_body(player):
			enter()
	var near: bool = hint_enabled and not busy and (inside or (enabled and not main.get("indoors_lock"))) and _flat_dist(player.global_position, _door_point()) < TAP_DIST
	_hint.visible = near
	if near:
		_hint.text = "Tap the door to go out" if inside else "Tap the door to go in"


## mobile / mouse: a short tap (not an orbit drag) near the door when the player is close
func _unhandled_input(event: InputEvent) -> void:
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	else:
		return
	if pressed:
		_press_pos = pos
		_press_ms = Time.get_ticks_msec()
		return
	if not released or busy or pos.distance_to(_press_pos) > 14.0 or Time.get_ticks_msec() - _press_ms > 450:
		return
	if _flat_dist(player.global_position, _door_point()) > TAP_DIST or not (inside or enabled):
		return
	var cam := get_viewport().get_camera_3d()
	var vs := get_viewport().get_visible_rect().size
	var dp := _door_point() + Vector3(0, 1.1, 0)
	var on_door := cam != null and not cam.is_position_behind(dp) and cam.unproject_position(dp).distance_to(pos) < vs.y * 0.3
	if on_door:
		get_viewport().set_input_as_handled()
		if inside:
			leave()
		else:
			enter()


func _get_interior() -> Node3D:
	if interior:
		return interior
	if not requested:
		requested = true
		_req_ms = Time.get_ticks_msec()
		ResourceLoader.load_threaded_request(SCENE)
	var ps := ResourceLoader.load_threaded_get(SCENE) as PackedScene   # blocks only if the walk-in beat the loader
	if ps == null:
		push_warning("[interior] could not load " + SCENE)
		return null
	interior = ps.instantiate() as Node3D
	interior.name = node_name
	interior.add_to_group("interior_sys")
	main.add_child(interior)
	interior.global_position = POCKET
	interior.exit_requested.connect(leave)
	print("[interior] %s instanced at %s: %d tris, %d surfaces; music zones (world) %s" % [title, POCKET,
		interior.tris, interior.draw_surfaces, str(interior.zones_world())])
	return interior


func _fade_to(a: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", a, FADE).set_trans(Tween.TRANS_SINE)
	await tw.finished


func _audio(on: bool) -> void:
	var ha := get_node_or_null("/root/HarbourAudio")
	if ha == null:
		return
	if interior and interior.zone:
		if on and ha.has_method("zone_entered"):
			ha.zone_entered(interior.zone)
		elif not on and ha.has_method("zone_exited"):
			for z in interior.zones:          # the room zone and any sub-zone (int_arcade_salvoltar)
				ha.zone_exited(z)
	if ha.has_method("set_indoors"):
		ha.set_indoors(on)


func _place_player(pos: Vector3, face_plus_z: bool) -> void:
	player.velocity = Vector3.ZERO
	player.autopilot_input = Vector2.ZERO
	player.global_position = pos + Vector3(0, 0.05, 0)
	player.rotation_direction = 0.0 if face_plus_z else PI
	player.rotation.y = player.rotation_direction
	main.set("_safe_pos", pos + Vector3(0, 0.05, 0))
	# camera: View at yaw 180 looks toward +Z (into the room inside; outside it stands in front of the player,
	# looking back at the door), snapped so it doesn't swing across the cut
	view.camera_rotation.y = 180.0
	view.rotation_degrees = view.camera_rotation
	view.position = player.position + Vector3(0, 1.45, 0)


func enter() -> void:
	if busy or inside or _cool > 0.0 or not enabled or main.get("indoors_lock"):
		return
	busy = true
	await _fade_to(1.0)
	if _get_interior() == null:
		await _fade_to(0.0)
		busy = false
		return
	_hidden.clear()
	for c in main.get_children():
		if not (c is Node3D) or c == player or c == view or c.is_in_group("interior_sys") or c is Area3D:
			continue
		var n := c as Node3D
		_hidden.append([n, n.visible, n.process_mode])
		n.visible = false
		n.process_mode = Node.PROCESS_MODE_DISABLED
	town_hidden = _hidden.size()
	interior.visible = true
	interior.process_mode = Node.PROCESS_MODE_INHERIT
	var dn = main.get("day_night")
	if dn:
		interior.set_period(String(dn.period))
	main.set("indoors_lock", true)
	view.set("indoor", true)
	_place_player(interior.empty_global(prefix + "_SpawnIn"), true)
	inside = true
	entries += 1
	if interior.has_method("on_entered"):
		interior.on_entered(player)
	_audio(true)
	print("[interior] entered %s (%d town nodes hidden + paused)" % [title, town_hidden])
	entered_interior.emit()
	for i in 3:
		await get_tree().physics_frame
	await _fade_to(0.0)
	_cool = COOLDOWN
	busy = false


func leave() -> void:
	if busy or not inside or _cool > 0.0:
		return
	busy = true
	await _fade_to(1.0)
	for h in _hidden:
		var n: Node3D = h[0]
		if is_instance_valid(n):
			n.visible = h[1]
			n.process_mode = h[2]
	_hidden.clear()
	if interior.has_method("on_left"):
		interior.on_left()
	_audio(false)
	view.set("indoor", false)
	main.set("indoors_lock", false)
	_place_player(DOOR + Vector3(0, 0, -1.4) if interior == null else interior.empty_pos(prefix + "_SpawnOut"), false)
	inside = false
	exits += 1
	print("[interior] left %s" % title)
	left_interior.emit()
	for i in 3:
		await get_tree().physics_frame
	interior.visible = false
	interior.process_mode = Node.PROCESS_MODE_DISABLED
	await _fade_to(0.0)
	_cool = COOLDOWN
	busy = false

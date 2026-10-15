extends Node3D
## The MEAT Clown flyer washed up on the beach (Ops' assets/interiors/MeatClown_Flyer_Beach.glb: the flyer mesh +
## its sand heaps at the origin, FLYER_Interact, and the three world spots FLYER_Spot_A/B/C on the beach).
## main.gd adds this while meat_clown_flyer_found is not set. It parents the flyer meshes under one spot (random,
## or `-- --flyer_spot=A|B|C`), snapped to the ground below the spot. Pick-up: walk onto it (WALK_PICK m), or tap
## it / press interact within TAP_DIST m (a hint shows within HINT_DIST). Picking it up hides it and shows
## Ops' MeatClown_Flyer_inspect.png full screen (tap / click / any key closes it; the player stands still while it
## is open), and calls main.found_meat_clown_flyer() (sets meat_clown_flyer_found).

const SCENE := "res://assets/interiors/MeatClown_Flyer_Beach.glb"
const INSPECT := "res://assets/interiors/MeatClown_Flyer_inspect.png"
const SPOTS := ["FLYER_Spot_A", "FLYER_Spot_B", "FLYER_Spot_C"]
const WALK_PICK := 0.8
const TAP_DIST := 6.0
const HINT_DIST := 3.0

signal picked_up
signal inspect_closed

var main: Node
var player: Node3D
var spot := ""
var spot_node: Node3D
var item: Node3D           # the flyer + sand, under the chosen spot
var interact: Node3D       # FLYER_Interact
var picked := false
var inspect_open := false
var inspect_layer: CanvasLayer
var _glb: Node3D
var _hint: Label
var _press_pos := Vector2.ZERO
var _press_ms := 0
var _close_armed := false


func setup(main_: Node, player_: Node3D, which := "") -> void:
	main = main_
	player = player_
	_glb = (load(SCENE) as PackedScene).instantiate() as Node3D
	_glb.name = "FlyerGLB"
	add_child(_glb)
	if which == "" or not ("FLYER_Spot_" + which.to_upper()) in SPOTS:
		which = ["A", "B", "C"][randi() % 3]
	spot = "FLYER_Spot_" + which.to_upper()
	spot_node = _glb.find_child(spot, true, false) as Node3D
	item = Node3D.new()
	item.name = "Flyer"
	spot_node.add_child(item)
	for nm in ["MeatClown_Flyer_Beach", "MeatClown_Flyer_Sand", "FLYER_Interact"]:
		var n := _glb.find_child(nm, true, false) as Node3D
		if n:
			var local := n.transform
			n.get_parent().remove_child(n)
			item.add_child(n)
			n.transform = local
			if n is MeshInstance3D:
				(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	interact = item.get_node_or_null("FLYER_Interact") as Node3D
	_make_hint()
	_snap_to_ground.call_deferred()
	print("[flyer] MEAT Clown flyer at %s %s" % [spot, spot_node.global_position])


## sit on whatever is below the spot (the beach), in case the sand there is not exactly at Ops' spot height
func _snap_to_ground() -> void:
	await get_tree().physics_frame
	var from := spot_node.global_position + Vector3(0, 2.0, 0)
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3(0, -6.0, 0))
	if player is CollisionObject3D:
		q.exclude = [(player as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		item.global_position.y = hit.position.y
		print("[flyer] ground under %s at y %.3f (spot y %.3f)" % [spot, hit.position.y, spot_node.global_position.y])


func pick_point() -> Vector3:
	return interact.global_position if interact else item.global_position


func flat_dist() -> float:
	if player == null:
		return INF
	var a := player.global_position
	var b := pick_point()
	return Vector2(a.x - b.x, a.z - b.z).length() if absf(a.y - b.y) < 1.6 else INF


func _process(_delta: float) -> void:
	if picked or player == null or not is_visible_in_tree():
		return
	var d := flat_dist()
	_hint.visible = d < HINT_DIST
	if d < WALK_PICK:
		pick_up()


func _unhandled_input(event: InputEvent) -> void:
	if inspect_open:
		if _inspect_event(event):
			get_viewport().set_input_as_handled()
		return
	if picked or player == null or not is_visible_in_tree():
		return
	if event.is_action_pressed("interact") and flat_dist() < HINT_DIST:
		get_viewport().set_input_as_handled()
		pick_up()
	elif _tapped(event) and flat_dist() < TAP_DIST:
		get_viewport().set_input_as_handled()
		pick_up()


## while the flyer is open: a key, or a tap / click that started after it opened (the pick-up tap's own release
## or its emulated mouse twin must not close it at once), closes it
func _inspect_event(event: InputEvent) -> bool:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			close_inspect()
		return true
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed:
			_close_armed = true
		elif _close_armed:
			close_inspect()
		return true
	if event.is_action_pressed("interact"):
		close_inspect()
		return true
	return false


## a short tap / click near the flyer on screen (not an orbit drag)
func _tapped(event: InputEvent) -> bool:
	var pos := Vector2.ZERO
	var pressed := false
	if event is InputEventScreenTouch:
		pos = event.position
		pressed = event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
		pressed = event.pressed
	else:
		return false
	if pressed:
		_press_pos = pos
		_press_ms = Time.get_ticks_msec()
		return false
	if pos.distance_to(_press_pos) > 14.0 or Time.get_ticks_msec() - _press_ms > 450:
		return false
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(pick_point()):
		return false
	return cam.unproject_position(pick_point()).distance_to(pos) < get_viewport().get_visible_rect().size.y * 0.12


func pick_up() -> void:
	if picked:
		return
	picked = true
	item.visible = false
	_hint.visible = false
	print("[flyer] picked up at %s" % spot)
	show_inspect()
	picked_up.emit()
	if main and main.has_method("found_meat_clown_flyer"):
		main.found_meat_clown_flyer()


func show_inspect() -> void:
	inspect_open = true
	_close_armed = false
	if player and "controls_enabled" in player:
		player.controls_enabled = false
	inspect_layer = CanvasLayer.new()
	inspect_layer.name = "FlyerInspect"
	inspect_layer.layer = 110
	add_child(inspect_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.03, 0.88)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP     # over the game UI: clicks / taps close the flyer, nothing below
	bg.gui_input.connect(func(e: InputEvent) -> void:
		if inspect_open and _inspect_event(e):
			bg.accept_event())
	inspect_layer.add_child(bg)
	var tr := TextureRect.new()
	tr.name = "Flyer"
	tr.texture = load(INSPECT) as Texture2D
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 24
	tr.offset_right = -24
	tr.offset_top = 24
	tr.offset_bottom = -58
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspect_layer.add_child(tr)
	var l := Label.new()
	l.text = "Tap to close"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	l.offset_left = -200
	l.offset_right = 200
	l.offset_top = -50
	l.offset_bottom = -18
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspect_layer.add_child(l)


func close_inspect() -> void:
	if not inspect_open:
		return
	inspect_open = false
	if inspect_layer:
		inspect_layer.queue_free()
		inspect_layer = null
	if player and "controls_enabled" in player:
		player.controls_enabled = true
	inspect_closed.emit()
	queue_free.call_deferred()   # nothing left on the beach


func _make_hint() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 104
	add_child(layer)
	_hint = Label.new()
	_hint.text = "A soggy flyer in the sand. Tap it to pick it up."
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.offset_left = -300
	_hint.offset_right = 300
	_hint.offset_top = -124
	_hint.offset_bottom = -94
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_hint.add_theme_constant_override("outline_size", 6)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	layer.add_child(_hint)

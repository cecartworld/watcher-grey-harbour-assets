extends SceneTree
## Godot debug shots of the cloth rigs. Not the comparison look.
## The Nov 2 walks CEC okayed are Blender EEVEE: world grey 0.42, one sun at
## energy 3.2, no fill. These shots add an ambient fill, so the same materials
## read shiny. Compare with that EEVEE recipe, not with frames from this script.
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_cloth_walk.gd -- OUTDIR
var _cam: Camera3D
var _src_skel: Skeleton3D
var _src_player: AnimationPlayer
var _out: String

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	_out = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(900, 900)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.44, 0.48)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.62, 0.66)
	env.ambient_light_energy = 0.85
	var world := World3D.new()
	world.environment = env
	root.world_3d = world
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.current = true
	root.add_child(_cam)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-48, 35, 0)
	key.light_energy = 1.15
	root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, -150, 0)
	fill.light_energy = 0.45
	root.add_child(fill)
	_load_walk()
	for i in 8:
		await process_frame
	await _human("ingrid", "res://scenes/characters_rig_v1/ingrid_rig_v1.tscn", "res://scenes/characters_rig_v1/ingrid_rig_v2.tscn")
	await _human("pages", "res://scenes/characters_rig_v1/pages_rig_v1.tscn", "res://scenes/characters_rig_v1/pages_rig_v2.tscn")
	await _tobias()
	print("PREVIEW DONE")
	quit()

func _load_walk() -> void:
	var ps: PackedScene = load("res://assets/characters/watcher-walk-anim-v2.glb")
	var inst := ps.instantiate()
	inst.visible = false
	inst.position = Vector3(0, -20, 0)
	root.add_child(inst)
	var players: Array = inst.find_children("*", "AnimationPlayer", true, false)
	_src_player = players[0]
	var skels: Array = inst.find_children("*", "Skeleton3D", true, false)
	_src_skel = skels[0]
	var names: PackedStringArray = _src_player.get_animation_list()
	print("walk clips ", names)
	var clip := "Watcher_WalkCycle_InPlace" if names.has("Watcher_WalkCycle_InPlace") else String(names[0])
	var anim := _src_player.get_animation(clip)
	anim.loop_mode = Animation.LOOP_LINEAR
	_src_player.play(clip)
	print("playing ", clip, " length ", anim.length)

func _human(tag: String, before_path: String, after_path: String) -> void:
	var before: Node3D = await _spawn(before_path)
	_frame_side(before)
	_pose_stride(_skel(before), 34.0)
	for i in 8:
		await process_frame
	await _shot(tag + "_before_stride.png")
	before.queue_free()
	var after: Node3D = await _spawn(after_path)
	_frame_side(after)
	_pose_stride(_skel(after), 34.0)
	for i in 28:
		await process_frame
	await _shot(tag + "_after_stride.png")
	_clear_stride(_skel(after))
	# Walk: retarget the shared in-place cycle. Springs see a continuous stride.
	_src_player.seek(0.0, true)
	for i in 36:
		_retarget(_skel(after))
		await process_frame
	for s in 6:
		_retarget(_skel(after))
		await process_frame
		for _k in 4:
			_retarget(_skel(after))
			await process_frame
		await _shot("%s_after_walk_%02d.png" % [tag, s])
	# One before-walk frame at the same cycle time, for the stiff cloth.
	var t := _src_player.current_animation_position
	after.visible = false
	var stiff: Node3D = await _spawn(before_path)
	_frame_side(stiff)
	_src_player.seek(t, true)
	await process_frame
	_retarget(_skel(stiff))
	await process_frame
	await _shot(tag + "_before_walk.png")
	stiff.queue_free()
	after.queue_free()

func _tobias() -> void:
	# Mild wave, spring locked: the stiff slither the side-view cycle had.
	var mild_ps: PackedScene = load("res://scenes/characters_rig_v1/old_tobias_rig_v2.tscn")
	var mild := mild_ps.instantiate()
	mild.slither_deg = 7.0
	mild.yaw_deg = 3.0
	mild.spring_stiffness = 40.0
	mild.spring_drag = 0.9
	root.add_child(mild)
	_hide_pail(mild)
	mild.play_walk(true)
	await _capture_wave(mild, "tobias_before")
	mild.queue_free()
	var strong: Node3D = await _spawn("res://scenes/characters_rig_v1/old_tobias_rig_v2.tscn")
	_hide_pail(strong)
	strong.play_walk(true)
	await _capture_wave(strong, "tobias_after")
	strong.queue_free()

func _capture_wave(body: Node, tag: String) -> void:
	var marks := [0.15, 0.40, 0.65, 0.90, 1.15, 1.40]
	var next := 0
	var guard := 0
	while next < marks.size() and guard < 400:
		await process_frame
		guard += 1
		_frame_eel(body)
		if body._t >= marks[next]:
			await _shot("%s_%02d.png" % [tag, next])
			next += 1

func _spawn(path: String) -> Node3D:
	var inst: Node3D = load(path).instantiate()
	root.add_child(inst)
	for i in 3:
		await process_frame
	return inst

func _frame_eel(n: Node) -> void:
	var skel := _skel(n)
	var head_i := skel.find_bone("head")
	var tail_i := skel.find_bone("spine_09")
	if head_i < 0 or tail_i < 0:
		_frame_side(n as Node3D)
		return
	skel.force_update_all_bone_transforms()
	var xf := skel.global_transform
	var head: Vector3 = xf * skel.get_bone_global_pose(head_i).origin
	var tail: Vector3 = xf * skel.get_bone_global_pose(tail_i).origin
	var mid := (head + tail) * 0.5
	var along := tail - head
	along.y = 0.0
	if along.length() < 0.05:
		along = Vector3(1, 0, 0)
	along = along.normalized()
	var side := Vector3(-along.z, 0.0, along.x)
	var length := head.distance_to(tail)
	var fit: float = length
	if fit < 0.55:
		fit = 0.55
	_cam.size = fit * 1.55
	_cam.global_position = mid + side * (fit + 0.6) + Vector3(0, 0.08, 0)
	_cam.look_at(mid, Vector3.UP)

func _hide_pail(n: Node) -> void:
	var p := n.find_child("Pail", true, false)
	if p:
		p.visible = false

func _skel(n: Node) -> Skeleton3D:
	return n.find_children("*", "Skeleton3D", true, false)[0]

func _frame_side(n: Node3D) -> void:
	var box := _aabb(n)
	var center := box.get_center()
	print("aabb ", n.name, " size ", box.size, " center ", center)
	var side := Vector3.ZERO
	var view_w: float = box.size.z
	var view_h: float = box.size.y
	# Flat body (the eel) is shown from the side of its long axis. People face +Z, so +X is profile.
	var long_h: float = box.size.x if box.size.x > box.size.z else box.size.z
	if box.size.y < long_h * 0.55:
		if box.size.x >= box.size.z:
			side = Vector3(0, 0, long_h)
			view_w = box.size.x
		else:
			side = Vector3(long_h, 0, 0)
			view_w = box.size.z
	else:
		side = Vector3(long_h, 0, 0)
		view_w = box.size.z
	var fit: float = view_w
	if view_h > fit:
		fit = view_h
	_cam.size = fit * 1.28
	_cam.global_position = center + side
	_cam.look_at(center, Vector3.UP)

func _aabb(n: Node) -> AABB:
	var box := AABB()
	var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		if not (mi as MeshInstance3D).visible:
			continue
		var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		if first:
			box = a
			first = false
		else:
			box = box.merge(a)
	return box

func _swing_axis(skel: Skeleton3D) -> Vector3:
	var thigh := skel.find_bone("thigh_l")
	var foot := skel.find_bone("foot_l")
	skel.force_update_all_bone_transforms()
	var base := skel.get_bone_global_pose(foot).origin
	var best := Vector3(1, 0, 0)
	var best_d := -1.0
	for axis in [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]:
		skel.set_bone_pose_rotation(thigh, Quaternion(axis, 0.5))
		skel.force_update_all_bone_transforms()
		var d: float = (skel.get_bone_global_pose(foot).origin - base).length()
		if d > best_d:
			best_d = d
			best = axis
		skel.set_bone_pose_rotation(thigh, Quaternion.IDENTITY)
	skel.force_update_all_bone_transforms()
	return best

func _pose_stride(skel: Skeleton3D, deg: float) -> void:
	var axis := _swing_axis(skel)
	print("stride axis ", axis)
	for side in ["l", "r"]:
		var sign := 1.0 if side == "l" else -1.0
		var idx := skel.find_bone("thigh_" + side)
		skel.set_bone_pose_rotation(idx, Quaternion(axis, deg_to_rad(deg) * sign))
	skel.force_update_all_bone_transforms()

func _clear_stride(skel: Skeleton3D) -> void:
	for side in ["l", "r"]:
		var idx := skel.find_bone("thigh_" + side)
		if idx >= 0:
			skel.set_bone_pose_rotation(idx, Quaternion.IDENTITY)

func _retarget(dst: Skeleton3D) -> void:
	for i in _src_skel.get_bone_count():
		var name := _src_skel.get_bone_name(i)
		var j := dst.find_bone(name)
		if j < 0:
			continue
		dst.set_bone_pose_rotation(j, _src_skel.get_bone_pose_rotation(i))

func _shot(name: String) -> void:
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := _out + "/" + name
	root.get_texture().get_image().save_png(path)
	print("shot ", path)

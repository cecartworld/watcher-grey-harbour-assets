## Hosts the canon godot-pier demo world (res://scenes/main.tscn, copied verbatim from ../godot-pier)
## inside a Popochiu room's SubViewport, seen from a fixed "fast-travel" camera angle.
## The demo keeps its own look (town_period / ink_v6 / sky_v6 / water), day-night, gulls, townsfolk,
## Watcher NPC, Revenant player, interiors and HarbourAudio music zones. We only:
##   * freeze its orbit camera and pin the Camera3D to a preset,
##   * drive the demo Player with world-space autopilot input toward a clicked point,
##   * add Popochiu-routed hotspots (Area3D, layer 2).
extends Node3D

const MAIN := preload("res://scenes/main.tscn")
const Hotspot := preload("res://scripts/hotspot.gd")
const HOTSPOT_LAYER := 2

signal arrived

var main: Node3D
var player: CharacterBody3D
var cam: Camera3D
var target := Vector3.INF
var _cam_xf: Transform3D
var _pinned := false

func _ready() -> void:
	main = MAIN.instantiate()
	add_child(main)
	player = main.get_node("Player")
	player.view = null                     # autopilot input becomes world-space
	# CEC 16 Oct: nobody walks through anybody. Townsfolk (layer 6) already collide with each other and the world
	# and steer around the player; the player now collides with them too (it only masked the world, layer 1).
	player.collision_mask |= 1 << 5
	var view: Node3D = main.get_node("View")
	view.set_physics_process(false)
	view.set_process_unhandled_input(false)
	cam = view.get_node("Camera")
	var w := main.get_node_or_null("Watcher") as Node3D
	if w: GHWatcherLook.apply(w)
	GHBeachTan.apply(main)                # CEC 23 Oct: whole beach in the Bureau of Sand's light tan (vertex colours, runtime)
	GHWorldV2.apply(main)                 # Bureau sand/shading, orange-red crabs, north peninsula + beam          # CEC v2 look + 1.905 m (pier NPC and Act 3 body: same node)
	GHLayoutV3.apply(main)                # CEC 16 Oct layout: lighthouse west, 2.5 ft Bureau by the bench, 3 piers, buoy + Sirena, far whale
	GHStorefronts.attach(main, player)     # storefront see-through near the Times / Arcade / Tavern doors (fc6a02f)
	GHCrosshatch.apply(main)              # CEC 22 Oct crosshatched-ink texture layer (overlay only; GH_CROSSHATCH=0 off)

## Pin the camera at pos looking at look_at_pt (world coords of the demo).
func set_camera(pos: Vector3, look_at_pt: Vector3, fov := 55.0) -> void:
	cam.fov = fov
	_cam_xf = Transform3D(Basis.looking_at(look_at_pt - pos, Vector3.UP), pos)
	_pinned = true
	cam.global_transform = _cam_xf

## Act 3 body swap (CEC: Acts 1-2 you are the Revenant, Act 3 you are the Watcher).
## The demo's Watcher NPC (scenes/main.tscn "Watcher", watcher_npc.gd keeps his idle + breathing) is moved onto the
## demo Player body; the Revenant figure, its ghost light, his pier collider and talk zone go. Idempotent.
## Watcher walk clip (Kimodo) is HANDOFF step 4: for now he moves in his idle pose.
var act3 := false
func apply_act(n: int) -> void:
	if n < 3 or act3: return
	var w := main.get_node_or_null("Watcher") as Node3D
	if w == null: return
	act3 = true
	w.set("look_target", null)
	for c in ["TalkZone", "Body"]:
		var nd := w.get_node_or_null(c)
		if nd: w.remove_child(nd); nd.queue_free()
	for c in ["Figure", "GhostLight"]:
		var nd := player.get_node_or_null(c) as Node3D
		if nd: nd.visible = false
	w.reparent(player, false)
	w.transform = Transform3D.IDENTITY   # both face local +Z
	w.position.y = -0.1                  # player origin floats 0.1 m (revenant hover); boots on the boards
	player.movement_speed = WALK_SPEED
	_setup_walk(w)
	print("[act] body swap: Watcher is the player body (walk clip %s)" % ("on" if _walk != "" else "MISSING"))

# ---- Kimodo walk (HANDOFF step 4). Source: kimodo-test/pockets-v5 walk_natural_A (Kimodo-SOMA, NVIDIA Open Model
# License), one 41-frame stride cycle exported armature-only (assets/watcher/watcher_walk_kimodo.glb, ~60 KB).
const WALK_GLB := "res://assets/watcher/watcher_walk_kimodo.glb"
const WALK_NAME := "Watcher_Walk_Kimodo"
const WALK_SPEED := 1.1          # m/s for the Act 3 Watcher (the Revenant glides at 2.6)
const CYCLE_S := 41.0 / 24.0  # the exported stride cycle (export script picks left-foot contacts 69 -> 110)
const BLEND_S := 0.3             # idle <-> walk crossfade
var _anim: AnimationPlayer
var _walk := ""
var _idle := ""
var walk_speed_native := 0.7     # m/s the clip covers at speed_scale 1 (measured from its pelvis drift)
var walking := false

func _setup_walk(w: Node3D) -> void:
	_anim = w.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null or not ResourceLoader.exists(WALK_GLB): return
	_idle = str(w.get("idle_clip")) if _anim.has_animation(str(w.get("idle_clip"))) else ""
	if _idle == "":
		for nm in _anim.get_animation_list():
			if "idle" in nm.to_lower():
				_idle = nm
				break
	var dst := w.find_child("Skeleton3D", true, false) as Skeleton3D
	var src_scene: Node = load(WALK_GLB).instantiate()
	var sap := src_scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if sap == null or not sap.has_animation(WALK_NAME) or dst == null:
		src_scene.free(); return
	_measure_kimodo_speed(sap.get_animation(WALK_NAME))
	# The coat rig is Y-up and its rest axes are not the old Z-up 53-bone rig, so Kimodo's local
	# keys cannot be copied onto it. Sample the world-space swing and write it into the new rests.
	var built: Animation = _retarget_kimodo(w, src_scene, sap, dst) if dst.find_bone("coat_0_0") >= 0 else _legacy_kimodo(sap.get_animation(WALK_NAME))
	src_scene.free()
	if built == null:
		return
	var lib: AnimationLibrary = _anim.get_animation_library("")
	if lib == null:
		lib = AnimationLibrary.new(); _anim.add_animation_library("", lib)
	if lib.has_animation(WALK_NAME):
		lib.remove_animation(WALK_NAME)
	lib.add_animation(WALK_NAME, built)
	_walk = WALK_NAME

func _measure_kimodo_speed(src: Animation) -> void:
	var a: Animation = src.duplicate(true)
	var t0 := a.length - CYCLE_S
	for t in a.get_track_count():
		for k in range(a.track_get_key_count(t) - 1, -1, -1):
			if a.track_get_key_time(t, k) < t0 - 0.001:
				a.track_remove_key(t, k)
		for k in a.track_get_key_count(t):
			a.track_set_key_time(t, k, a.track_get_key_time(t, k) - t0)
	a.length = CYCLE_S
	for t in a.get_track_count():
		var parts := str(a.track_get_path(t)).split(":")
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and parts.size() > 1 and parts[1] == "pelvis":
			var n := a.track_get_key_count(t)
			if n > 1:
				var drift: Vector3 = a.track_get_key_value(t, n - 1) - a.track_get_key_value(t, 0)
				drift.z = 0.0
				if drift.length() > 0.05:
					walk_speed_native = drift.length() / maxf(a.length, 0.1)

func _track_prefix() -> String:
	var names: Array = [_idle] if _idle != "" else []
	names.append_array(_anim.get_animation_list())
	for nm in names:
		if typeof(nm) != TYPE_STRING or not _anim.has_animation(nm):
			continue
		var ref := _anim.get_animation(nm)
		for t in ref.get_track_count():
			var s := str(ref.track_get_path(t))
			if ":" in s:
				return s.split(":")[0]
	var skel := _anim.find_child("Skeleton3D", true, false) as Skeleton3D
	var root := _anim.get_node(_anim.root_node) as Node
	return str(root.get_path_to(skel)) if skel and root else "Skeleton3D"

func _ortho(b: Basis) -> Basis:
	var x := b.x.normalized()
	var y := b.y.normalized()
	var z := x.cross(y)
	if z.length() < 1e-6:
		return Basis.IDENTITY
	z = z.normalized()
	y = z.cross(x).normalized()
	return Basis(x, y, z)

## World-space delta from the Kimodo skeleton, applied onto the coat rig's own rest pose.
func _retarget_kimodo(host: Node3D, src_scene: Node, sap: AnimationPlayer, dst: Skeleton3D) -> Animation:
	var src := src_scene.find_child("Skeleton3D", true, false) as Skeleton3D
	if src == null:
		return null
	host.add_child(src_scene)
	src_scene.visible = false
	var src_anim := sap.get_animation(WALK_NAME)
	var t0 := src_anim.length - CYCLE_S
	var frames := 21
	var names: Array = []
	for i in dst.get_bone_count():
		var nm := dst.get_bone_name(i)
		if nm.begins_with("coat"):
			continue
		if src.find_bone(nm) >= 0:
			names.append(nm)
	names.sort_custom(func(a, b): return _bone_depth(dst, dst.find_bone(a)) < _bone_depth(dst, dst.find_bone(b)))
	var prefix := _track_prefix()
	var anim := Animation.new()
	anim.length = CYCLE_S
	anim.loop_mode = Animation.LOOP_LINEAR
	var rot_track := {}
	var prev_q := {}
	for nm in names:
		var ti := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(ti, NodePath(prefix + ":" + nm))
		anim.track_set_interpolation_type(ti, Animation.INTERPOLATION_LINEAR)
		rot_track[nm] = ti
		prev_q[nm] = Quaternion.IDENTITY
	sap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	sap.play(WALK_NAME)
	var swing := 0.0
	for f in frames:
		var u := float(f) / float(frames - 1)
		sap.seek(t0 + u * CYCLE_S, true)
		src.force_update_all_bone_transforms()
		for nm in names:
			var si := src.find_bone(nm)
			var di := dst.find_bone(nm)
			var delta := _ortho(src.get_bone_global_pose(si).basis) * _ortho(src.get_bone_global_rest(si).basis).inverse()
			var parent := dst.get_bone_parent(di)
			var parent_b := Basis.IDENTITY
			if parent >= 0:
				parent_b = _ortho(dst.get_bone_global_pose(parent).basis)
			var desired := _ortho(delta) * _ortho(dst.get_bone_global_rest(di).basis)
			# Pose rotation in Godot 4.7 is the full local basis, which already includes rest.
			var q := (parent_b.inverse() * desired).orthonormalized().get_rotation_quaternion()
			var prev: Quaternion = prev_q[nm]
			if prev.x * q.x + prev.y * q.y + prev.z * q.z + prev.w * q.w < 0.0:
				q = -q
			prev_q[nm] = q
			dst.set_bone_pose_rotation(di, q)
			dst.force_update_all_bone_transforms()
			anim.rotation_track_insert_key(rot_track[nm], u * CYCLE_S, q)
			if nm == "thigh_l":
				var rq := dst.get_bone_rest(di).basis.get_rotation_quaternion()
				var qd := absf(q.x * rq.x + q.y * rq.y + q.z * rq.z + q.w * rq.w)
				swing = maxf(swing, 2.0 * acos(clampf(qd, 0.0, 1.0)))
	dst.reset_bone_poses()
	print("[act] kimodo retarget onto coat rig, thigh swing %.1f deg, stride %.2f m/s" % [rad_to_deg(swing), walk_speed_native])
	return anim

func _bone_depth(skel: Skeleton3D, bone: int) -> int:
	var d := 0
	var p := skel.get_bone_parent(bone)
	while p >= 0:
		d += 1
		p = skel.get_bone_parent(p)
	return d

func _legacy_kimodo(src: Animation) -> Animation:
	var a: Animation = src.duplicate(true)
	var t0 := a.length - CYCLE_S
	for t in a.get_track_count():
		for k in range(a.track_get_key_count(t) - 1, -1, -1):
			if a.track_get_key_time(t, k) < t0 - 0.001:
				a.track_remove_key(t, k)
		for k in a.track_get_key_count(t):
			a.track_set_key_time(t, k, a.track_get_key_time(t, k) - t0)
	a.length = CYCLE_S
	var skel_path := _track_prefix()
	for t in range(a.get_track_count() - 1, -1, -1):
		var parts := str(a.track_get_path(t)).split(":")
		if skel_path != "" and parts.size() > 1:
			var skel := _anim.find_child("Skeleton3D", true, false) as Skeleton3D
			if skel and skel.find_bone(parts[1]) < 0:
				a.remove_track(t)
				continue
			a.track_set_path(t, NodePath(skel_path + ":" + parts[1]))
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and parts.size() > 1 and parts[1] in ["pelvis", "Root"]:
			var n := a.track_get_key_count(t)
			if n > 1:
				var p0: Vector3 = a.track_get_key_value(t, 0)
				var p1: Vector3 = a.track_get_key_value(t, n - 1)
				var drift := p1 - p0
				drift.z = 0.0
				for k in n:
					var f := float(k) / float(n - 1)
					var v: Vector3 = a.track_get_key_value(t, k)
					a.track_set_key_value(t, k, Vector3(v.x - drift.x * f, v.y - drift.y * f, v.z))
	a.loop_mode = Animation.LOOP_LINEAR
	return a

## Called every physics frame in Act 3: walk while moving, idle while still (crossfaded), stride matched to speed.
func _drive_walk() -> void:
	if _anim == null or _walk == "": return
	var sp := Vector2(player.velocity.x, player.velocity.z).length()
	var want := sp > 0.25
	if want != walking:
		walking = want
		if walking: _anim.play(_walk, BLEND_S)
		elif _idle != "": _anim.play(_idle, BLEND_S)
	_anim.speed_scale = clampf(sp / walk_speed_native, 0.6, 2.2) if walking else 1.0

func place_player(pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	target = Vector3.INF

func add_hotspots(list: Array) -> void:
	for d in list:
		var hs := Hotspot.new()
		main.add_child(hs.setup(d[0], d[1], d[2], d[3], d[4], d[5]))
		hs.collision_layer = 1 << (HOTSPOT_LAYER - 1)
		hs.collision_mask = 0
		hs.monitoring = false
		if d.size() > 6: hs.reachable = d[6]

## {} or {hotspot, position}. Hotspots first (areas on layer 2 only), then solid ground.
func pick(screen_pos: Vector2) -> Dictionary:
	var from := cam.project_ray_origin(screen_pos)
	var to := from + cam.project_ray_normal(screen_pos) * 600.0
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to, 1 << (HOTSPOT_LAYER - 1))
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var h := space.intersect_ray(q)
	var g := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF, [player.get_rid()]))
	if not h.is_empty():
		return {hotspot = h.collider, position = h.position}
	if not g.is_empty():
		return {hotspot = null, position = g.position}
	return {}

func walk_to(p: Vector3) -> void:
	target = p

func head_screen() -> Vector2:
	return cam.unproject_position(player.global_position + Vector3.UP * 1.9)

func _physics_process(_dt: float) -> void:
	if _pinned: cam.global_transform = _cam_xf
	if act3: _drive_walk()
	if player == null: return
	if target == Vector3.INF:
		player.autopilot_input = Vector2.ZERO
		return
	var d := target - player.global_position
	d.y = 0
	if d.length() < 0.35:
		target = Vector3.INF
		player.autopilot_input = Vector2.ZERO
		arrived.emit()
		return
	var n := d.normalized()
	player.autopilot_input = Vector2(n.x, n.z)

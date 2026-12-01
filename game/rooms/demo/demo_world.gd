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
var _view: Node3D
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
	_view = main.get_node("View")
	_view.set_physics_process(false)
	_view.set_process_unhandled_input(false)
	cam = _view.get_node("Camera")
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
	var src_scene: Node = load(WALK_GLB).instantiate()
	var sap := src_scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if sap == null or not sap.has_animation(WALK_NAME):
		src_scene.free(); return
	var a: Animation = sap.get_animation(WALK_NAME).duplicate(true)
	src_scene.free()
	# glTF keeps the source frame times (cycle = frames 69-110 at 24 fps, ending at a.length) and Godot's importer
	# pads a key at 0: drop the pre-cycle keys and shift the cycle to start at 0
	var t0 := a.length - CYCLE_S
	for t in a.get_track_count():
		for k in range(a.track_get_key_count(t) - 1, -1, -1):
			if a.track_get_key_time(t, k) < t0 - 0.001: a.track_remove_key(t, k)
		for k in a.track_get_key_count(t):
			a.track_set_key_time(t, k, a.track_get_key_time(t, k) - t0)
	a.length = CYCLE_S
	# retarget track paths onto the Watcher's own skeleton path (same 53-bone rig, names match)
	var skel_path := ""
	var ref: Animation = _anim.get_animation(_idle) if _idle != "" else null
	if ref and ref.get_track_count() > 0:
		skel_path = str(ref.track_get_path(0)).split(":")[0]
	for t in a.get_track_count():
		var parts := str(a.track_get_path(t)).split(":")
		if skel_path != "" and parts.size() > 1:
			a.track_set_path(t, NodePath(skel_path + ":" + parts[1]))
		# in-place: remove the pelvis's ground-plane travel (root motion) so the body drives position.
		# The rig's Root is Z-up (Blender), so in pelvis-parent space the ground plane is X/Y and Z is height.
		if a.track_get_type(t) == Animation.TYPE_POSITION_3D and parts.size() > 1 and parts[1] in ["pelvis", "Root"]:
			var n := a.track_get_key_count(t)
			if n > 1:
				var p0: Vector3 = a.track_get_key_value(t, 0)
				var p1: Vector3 = a.track_get_key_value(t, n - 1)
				var drift := p1 - p0
				drift.z = 0.0
				if parts[1] == "pelvis" and drift.length() > 0.05:
					walk_speed_native = drift.length() / maxf(a.length, 0.1)
				for k in n:
					var f := float(k) / float(n - 1)
					var v: Vector3 = a.track_get_key_value(t, k)
					a.track_set_key_value(t, k, Vector3(v.x - drift.x * f, v.y - drift.y * f, v.z))
	a.loop_mode = Animation.LOOP_LINEAR
	var lib: AnimationLibrary = _anim.get_animation_library("")
	if lib == null:
		lib = AnimationLibrary.new(); _anim.add_animation_library("", lib)
	lib.add_animation(WALK_NAME, a)
	_walk = WALK_NAME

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
	# Shop interiors move the pier View. Outdoors the room keeps its pinned camera.
	var indoors := main != null and bool(main.get("indoors_lock"))
	if indoors:
		if _view and not _view.is_physics_processing():
			_view.set_physics_process(true)
	else:
		if _view and _view.is_physics_processing():
			_view.set_physics_process(false)
		if _pinned:
			cam.global_transform = _cam_xf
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

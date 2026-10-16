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
	var view: Node3D = main.get_node("View")
	view.set_physics_process(false)
	view.set_process_unhandled_input(false)
	cam = view.get_node("Camera")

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
	print("[act] body swap: Watcher is the player body")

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

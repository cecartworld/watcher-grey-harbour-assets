## Beach room - Act 1 opening (Day 1, low tide).
## 3D room built on the existing harbour-world-v6 landscape (unchanged, instanced as-is).
extends Node3D

const WORLD := preload("res://assets/world/harbour-world-v6.glb")
const COLLIDERS := preload("res://assets/world/harbour-world-v6-colliders.glb")
const WATCHER := preload("res://assets/characters/watcher-walk-anim-v2.glb")
const BENCH := preload("res://assets/props/wooden-bench-02e2c8.glb")
const Hotspot := preload("res://scripts/hotspot.gd")

const SPEED := 1.6
var watcher: Node3D
var anim: AnimationPlayer
var target := Vector3.INF
var label: Label
var journal_taken := false
var journal: Node3D
var cam: Camera3D
## True when hosted in the Popochiu RoomBeach SubViewport (Popochiu owns input/UI then).
var embedded := false
signal arrived

func _ready() -> void:
	var world := WORLD.instantiate()
	add_child(world)
	GHCel.apply_world(world)
	# Sea: dark slate plane at the v6 water level (scene addition, GLB untouched).
	var sea := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(900, 900)
	sea.mesh = pm
	sea.position = Vector3(0, -1.7, -150)
	sea.material_override = GHCel.toon(Color("#42484f"))
	add_child(sea)
	var col := COLLIDERS.instantiate()
	col.visible = false
	add_child(col)
	_make_ground(col)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#a3a6b0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#c9ccd4")
	e.ambient_light_energy = 0.0
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = false  # fog is done in the ink post pass
	e.fog_light_color = Color("#b4b3c2")
	e.fog_density = 0.008
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.0
	add_child(sun)

	# Old wooden bench, east end of the beach, journal half-buried beside it.
	var bench := BENCH.instantiate()
	bench.position = Vector3(43.5, _ground_y(43.5, 37.0), 37.0)
	bench.rotation_degrees.y = -90
	add_child(bench)
	GHCel.apply_hero(bench, Color("#4d4349"))
	journal = MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.22, 0.05, 0.3)
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#5a3b26")
	bm.material = mat
	journal.mesh = bm
	journal.position = Vector3(43.0, _ground_y(43.0, 36.0) + 0.01, 36.0)
	journal.rotation_degrees = Vector3(18, 35, 0)  # tilted, half in the sand
	add_child(journal)
	GHCel.apply_hero(journal, Color("#5a3b26"), 0.008)

	_add_hotspots()

	watcher = WATCHER.instantiate()
	watcher.position = Vector3(30, _ground_y(30, 28), 28)
	add_child(watcher)
	GHCel.apply_hero(watcher, Color("#5e5e5e"), 0.015)
	anim = watcher.find_child("AnimationPlayer", true, false)

	cam = Camera3D.new()
	cam.fov = 55
	add_child(cam)
	cam.position = Vector3(33, 9.0, 47.5)   # nudged back so bench/journal clear the 9-verb panel
	cam.look_at(Vector3(36.5, 0.0, 32.0))
	cam.current = true
	cam.far = 600
	# Full-screen ink pass (outlines, hatching, paper grain, sea fog).
	var post := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2, 2); q.flip_faces = true
	post.mesh = q
	post.extra_cull_margin = 16384
	var pmat := ShaderMaterial.new(); pmat.shader = preload("res://shaders/ink_post.gdshader")
	post.material_override = pmat
	cam.add_child(post)

	if embedded:
		return
	var ui := CanvasLayer.new(); add_child(ui)
	label = Label.new()
	label.position = Vector2(20, 640)
	label.add_theme_font_size_override("font_size", 22)
	label.text = "Grey Harbour beach. Left-click: walk / look. Right-click: use."
	ui.add_child(label)

	if OS.get_cmdline_user_args().has("--screenshot"):
		_screenshot()

func _add_hotspots() -> void:
	var h := [
		["Watcher's Journal", Vector3(43.0, 0.2, 36.0), Vector3(0.8, 0.6, 0.8),
			"A leather journal, half-buried in the sand by the old bench. The pages flutter, though there is no wind.",
			"You dig it out and brush off the sand. The Watcher's Journal.", false],
		["Old wooden bench", Vector3(43.5, 0.5, 37.0), Vector3(2.0, 1.2, 1.0),
			"An old wooden bench, salt-grey. Someone sat here a long time, watching.", "", true],
		["The piers", Vector3(5, 1, -10), Vector3(30, 4, 60),
			"Five piers reach into the fog. Something waits at the end of each one.", "", true],
		["Lighthouse", Vector3(20, 15, -150), Vector3(30, 40, 30),
			"Far to the north, the lighthouse. Its lamp turns, though no keeper has been seen in years.", "", true],
		["Beach telephone booth", Vector3(40, 1.5, 25.5), Vector3(4, 3.5, 4),
			"A telephone booth on the sand, tangled in dead tree limbs. It rings only at night.", "", true],
		["Bureau of Sand", Vector3(46.8, 1, 32.6), Vector3(6, 3, 6),
			"The Bureau of Sand. Tiny crabs in tiny ties stamp tiny forms. Closed for lunch.", "", true],
	]
	for d in h:
		var hs := Hotspot.new()
		add_child(hs.setup(d[0], d[1], d[2], d[3], d[4], d[5]))

func _make_ground(root: Node) -> void:
	for m in root.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).create_trimesh_collision()

func _ground_y(x: float, z: float) -> float:
	# Physics isn't stepped yet in _ready, so fall back to 0 (deck/quay level).
	return 0.0

func _unhandled_input(ev: InputEvent) -> void:
	if embedded: return
	if ev is InputEventMouseButton and ev.pressed:
		var from := cam.project_ray_origin(ev.position)
		var to := from + cam.project_ray_normal(ev.position) * 500.0
		var space := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.collide_with_areas = true
		var hit := space.intersect_ray(q)
		if hit.is_empty(): return
		var c = hit.collider
		if c is Hotspot:
			_on_hotspot(c, ev.button_index == MOUSE_BUTTON_RIGHT)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			target = hit.position

func _on_hotspot(hs, use: bool) -> void:
	if use and not hs.look_only:
		if hs.display_name == "Watcher's Journal" and not journal_taken:
			journal_taken = true
			journal.visible = false
			label.text = hs.use_text
			return
	label.text = "%s: %s" % [hs.display_name, hs.look_text]

func _physics_process(dt: float) -> void:
	if target == Vector3.INF or watcher == null: return
	var d := target - watcher.global_position
	d.y = 0
	if d.length() < 0.1:
		target = Vector3.INF
		if anim: anim.stop()
		arrived.emit()
		return
	watcher.look_at(watcher.global_position - d, Vector3.UP)  # model faces +Z
	watcher.global_position += d.normalized() * min(SPEED * dt, d.length())
	var q := PhysicsRayQueryParameters3D.create(watcher.global_position + Vector3.UP * 5, watcher.global_position + Vector3.DOWN * 10)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty(): watcher.global_position.y = hit.position.y
	if anim and not anim.is_playing() and anim.get_animation_list().size() > 0:
		anim.play(anim.get_animation_list()[0])

func _screenshot() -> void:
	for i in 30: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[-1])
	get_tree().quit()


# ---- API used by the Popochiu bridge (game/rooms/beach/room_beach.gd) ----
## Raycast from a viewport-space point. Returns {} or {hotspot=GHHotspot|null, position=Vector3}.
func pick(screen_pos: Vector2) -> Dictionary:
	var from := cam.project_ray_origin(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(from, from + cam.project_ray_normal(screen_pos) * 500.0)
	q.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty(): return {}
	return {hotspot = hit.collider if hit.collider is Hotspot else null, position = hit.position}

func walk_to(pos: Vector3) -> void:
	target = pos

func is_walking() -> bool:
	return target != Vector3.INF

## Viewport-space point above the Watcher's head (for Popochiu overhead dialogue).
func watcher_head_screen() -> Vector2:
	return cam.unproject_position(watcher.global_position + Vector3.UP * 1.9)

func take_journal() -> void:
	journal_taken = true
	journal.visible = false
	var hs := get_node_or_null("Watchers_Journal")
	if hs: hs.queue_free()

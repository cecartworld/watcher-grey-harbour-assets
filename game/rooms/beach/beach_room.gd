## Beach room - Act 1 opening (Day 1, low tide).
## 3D room built on the existing harbour-world-v6 landscape (unchanged, instanced as-is).
extends Node3D

const WORLD := preload("res://assets/world/harbour-world-v6.glb")
const COLLIDERS := preload("res://assets/world/harbour-world-v6-colliders.glb")
const WATCHER := preload("res://assets/characters/watcher-walk-anim-v2.glb")
const REVENANT := preload("res://assets/characters/revenant.glb")  # godot-pier round 5 (final)
const REVENANT_SCRIPT := preload("res://scripts/revenant.gd")
const Hotspot := preload("res://scripts/hotspot.gd")

const SPEED := 1.6
var watcher: Node3D  # the body the player currently controls
var revenant_body: Node3D
var revenant_ghost: Node3D  # revenant.gd instance
var _last_pos := Vector3.ZERO
var watcher_body: Node3D
const WATCHER_NPC_POS := Vector3(0.4, 0.0, -22.0)
const LIGHTHOUSE_POS := Vector3(-48.0, 14.8, -44.0)   # CEC 16 Oct: far west, off the peninsula (GHLayoutV3)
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
	e.background_color = Color("#9a9fa3")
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

	# Journal half-buried beside the built old wooden bench.
	# Built bench GH_PF_BeachBench (36.5, 0.1, 30.6) is reused; it gets the hero ink outline.
	var built_bench := world.find_child("GH_PF_BeachBench*", true, false)
	if built_bench: GHCel.apply_hero(built_bench, Color("#3e3833"))
	journal = MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.22, 0.05, 0.3)
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#5a3b26")
	bm.material = mat
	journal.mesh = bm
	journal.position = Vector3(37.7, 0.03, 31.5)
	journal.rotation_degrees = Vector3(18, 35, 0)  # tilted, half in the sand
	add_child(journal)
	GHCel.apply_hero(journal, Color("#5a3b26"), 0.008)

	_add_hotspots()

	# The Revenant (player, Acts 1-2): godot-pier round-5 hooded burial robe, ghost shader, glide/float, mist.
	# RevenantBody moves; its child "Ghost" (revenant.gd) hovers/bobs/leans locally and drives its own clips.
	revenant_body = Node3D.new()
	revenant_body.name = "RevenantBody"
	revenant_body.position = Vector3(30, 0, 28)
	add_child(revenant_body)
	revenant_ghost = REVENANT.instantiate()
	revenant_ghost.name = "Ghost"
	revenant_ghost.set_script(REVENANT_SCRIPT)
	revenant_body.add_child(revenant_ghost)
	_last_pos = revenant_body.position
	# The Watcher (NPC in Acts 1-2, player in Act 3): on the main pier, looking north at the lighthouse.
	watcher_body = WATCHER.instantiate()
	watcher_body.name = "WatcherBody"
	watcher_body.position = WATCHER_NPC_POS
	add_child(watcher_body)
	watcher_body.look_at(watcher_body.global_position + (watcher_body.global_position - LIGHTHOUSE_POS) * Vector3(1, 0, 1), Vector3.UP)  # model faces +Z
	GHCel.apply_hero(watcher_body, Color("#4f4f52"), 0.015)
	set_player_body(false)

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
	var pmat := ShaderMaterial.new(); pmat.shader = preload("res://shaders/ink_post_gh.gdshader")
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

## [name, pos, size, look, use, look_only, reachable]
## Pier scope (CEC 16 Oct, t124u + v4.1, GHLayoutV4): FIVE piers - Building pier, Middle pier, Main pier (booth,
## the Watcher; the Market branch with the Pier Library on the sand beneath), Cave pier, Far-side pier (fog, no
## hotspot) - all joined by the Boardwalk. Playable: Main/Market, Building, Middle (+ the Boardwalk).
## The old five-pier hotspots (First / Fourth / Farthest) are retired; the beach booth is the other booth.
const HOTSPOTS := [
	["Watcher's Journal", Vector3(37.7, 0.2, 31.5), Vector3(0.8, 0.6, 0.8),
		"A leather journal, half-buried in the sand by the old bench. The pages flutter, though there is no wind.",
		"You dig it out and brush off the sand. The Watcher's Journal.", false, true],
	["Old wooden bench", Vector3(36.5, 0.5, 30.6), Vector3(2.0, 1.2, 1.0),
		"An old wooden bench, salt-grey. Someone sat here a long time, watching.", "", true, true],
	["The Watcher", WATCHER_NPC_POS + Vector3(0, 1, 0), Vector3(1.0, 2.0, 1.0),
		"A tall figure in a long coat on the main pier, staring at the lighthouse. He hasn't moved since you woke.", "", true, true],
	["Pier Library", GHLayoutV4.LIBRARY + Vector3(0, -0.4, 0), Vector3(2.0, 1.2, 1.5),
		"Down on the sand under the Market pier, between the stilts: lamplight and shelves. Something with too many arms keeps books here, and little crabs come to learn.", "", true, false],
	["Building pier", Vector3(-42.5, 0.5, -16.8), Vector3(3.5, 2.0, 36.0),
		"A long pier from the old building's door out to the pirate ship. They're making ready to sail.", "", true, true],
	["Middle pier", Vector3(-12.0, 0.5, -13.3), Vector3(3.5, 2.0, 25.4),
		"A plain pier between the Building pier and the Main pier.", "", true, true],
	["Boardwalk", Vector3(-14.0, 0.5, 0.8), Vector3(60.0, 2.0, 2.8),
		"The boardwalk along the waterfront. Every pier starts from it.", "", true, true],
	["Cave pier", Vector3(-60.0, 0.5, 0.8), Vector3(32.0, 2.0, 3.0),
		"Planks running into a black mouth in the cliff. Something on the other side, in the fog.", "", true, false],
	["Market pier", Vector3(7.5, 0.5, 6.0), Vector3(12.0, 2.0, 7.0),
		"The Market pier, stalls shuttered. Nothing for you there today.", "", true, true],
	["Main pier", Vector3(0.0, 0.5, -15.0), Vector3(3.5, 2.0, 62.0),
		"The main pier, an old telephone booth halfway out.", "", true, true],
	["Buoy", Vector3(37.0, 0.5, -32.0), Vector3(3.0, 3.5, 3.0),
		"A barnacled buoy a hundred feet out, broad enough to sit on. Sometimes someone does, and sings.", "", true, false],
	["Lighthouse", GHLayoutV4.LH4 + Vector3(-2.0, 14.8, -2.0), Vector3(6, 16, 6),
		"Far to the north-west, the lighthouse at the end of its long rocky spit. Someone still keeps it, they say: a light burns in the tall rooms below the lamp.", "", true, false],
	["Beach telephone booth", Vector3(39.5, 1.2, 25.5), Vector3(2.5, 3.2, 3.0),
		"A telephone booth on the sand, tangled in dead tree limbs. It rings only at night.", "", true, true],
	["Bureau of Sand", Vector3(39.26, 0.0, 30.6), Vector3(1.6, 1.0, 1.6),
		"The Bureau of Sand, a sandcastle two and a half feet tall, three feet from the bench. Tiny crabs in tiny ties stamp tiny forms. Closed for lunch.", "", true, true],
]

func _add_hotspots() -> void:
	for d in HOTSPOTS:
		var hs := Hotspot.new()
		add_child(hs.setup(d[0], d[1], d[2], d[3], d[4], d[5]))
		hs.reachable = d[6]

## Act switch: false = Revenant is the player body (Acts 1-2), true = Watcher (Act 3).
func set_player_body(is_watcher: bool) -> void:
	if anim: anim.stop()
	target = Vector3.INF
	watcher = watcher_body if is_watcher else revenant_body
	# The Revenant's clips are driven by revenant.gd (set_motion), the Watcher's here.
	anim = watcher.find_child("AnimationPlayer", true, false) if is_watcher else null
	revenant_body.visible = not is_watcher  # in Act 3 the Revenant is gone from the beach
	var npc_hs := get_node_or_null("The_Watcher")
	if npc_hs: npc_hs.input_ray_pickable = not is_watcher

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
	if watcher == revenant_body and revenant_ghost:
		var sp: float = Vector2(revenant_body.global_position.x - _last_pos.x, revenant_body.global_position.z - _last_pos.z).length() / max(dt, 0.0001)
		_last_pos = revenant_body.global_position
		revenant_ghost.set_motion(sp, dt)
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

## Viewport-space point above the player body's head (for Popochiu overhead dialogue).
func watcher_head_screen() -> Vector2:
	return cam.unproject_position(watcher.global_position + Vector3.UP * 1.9)

func take_journal() -> void:
	journal_taken = true
	journal.visible = false
	var hs := get_node_or_null("Watchers_Journal")
	if hs: hs.queue_free()

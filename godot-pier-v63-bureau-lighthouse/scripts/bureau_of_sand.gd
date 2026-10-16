extends Node3D
## v5: THE BUREAU OF SAND, Ops' 0.93 m crab-run office in a sandcastle on the shingle beach
## (assets/bureau/, from ../world-expansion-v5-townsfolk/bureau/). Root at Godot (46.8, -0.231, 32.6), yaw -123.06.
##  * The castle GLB is instanced in its own local space; its COL_* hulls are dropped because the same colliders
##    come in with the world (assets/town/town_colliders_v6.glb, GH_COL_V5_Bureau_*). v6: if a later delivery
##    drops them from the world set instead, the castle's own hulls are kept (one per name).
##  * Five clerk crabs sit at their desks (bureau_of_sand.json) playing their work loops.
##  * Lunch break: every 90-180 s Nipper and Pinchley both play their *_LunchBreak clip (v6.1: one 56 s loop,
##    root-bone motion, single file - out of the door, down the ramp to BUREAU_LunchSpot and back, baked at least
##    0.235 m apart by Ops), both starting at delay 0; then both go back to work. (v5/v6 had Pinchley start 3.5 s
##    later and pause whenever it closed within YIELD_DIST of Nipper - not needed with the v6.1 bake, removed.)
##  * v6.1 clips have no duplicate end key: Godot's import sets the length to the last key, so each clip's length
##    is set to the json "seconds" (last key + 1/24 s) and work loops loop linearly over the full length.
##  * Peek inside: walk up close (PEEK_DIST) and the roof, front wall and sign lift away so the office shows; they
##    come back when you leave. F7 forces the peek on / off. The colliders stay (the player still can't get in).

const ROOT_POS := Vector3(46.8, -0.2306, 32.6)
const ROOT_YAW := -123.06
const DIR := "res://assets/bureau/"
const PEEK_NODES := ["BUREAU_Roof", "BUREAU_FrontWall", "BUREAU_Sign"]
const PEEK_DIST := 2.4
const SAND_TINT := Color(0.97, 0.88, 0.7)
## v6.3 (CEC 10-16): real sand + shading on the castle outside, orange/red shells on the clerks. Materials only -
## no geometry, layout, clip or peek change. Textures: ambientCG CC0 (assets/textures/ambientcg/LICENSE.md).
const TEX := "res://assets/textures/ambientcg/"
const SAND_SKIP := ["BUREAU_Interior", "BUREAU_LunchSpot"]     # the crab office inside keeps its look
const CRAB_SHELL := Color(0.60, 0.26, 0.12)      # weathered rust orange (muted for the grey harbour)
const CRAB_SHELL_DARK := Color(0.40, 0.11, 0.07) # deep brick red
var sand_surfaces := 0          # tests
var crab_shells := 0            # tests
const LUNCH_CRABS := ["BureauCrab_Nipper", "BureauCrab_Pinchley"]
const LUNCH_DELAY := {"BureauCrab_Nipper": 0.0, "BureauCrab_Pinchley": 0.0}   # v6.1: single file, same start

var player: Node3D
var crabs := {}                 # name -> {node, anim, default, skel, root_bone}
var peek := false
var peek_forced := 0            # 0 auto, 1 on, -1 off
var lunch_in := 0.0             # seconds to the next lunch break
var lunch_count := 0
var _castle: Node3D
var _peek_nodes: Array[Node3D] = []
var _rng := RandomNumberGenerator.new()
var _lunch_t := -1.0            # time since the current lunch break began (-1: none)
var _started := {}
var yields := 0                 # v6.1: always 0 (the yield hold was removed); kept for the tests' report
var min_gap := INF              # closest the two lunch crabs came (tests)
var castle_hulls_kept := 0      # >0 only if the world had no GH_COL_V5_Bureau_* (see build)
var _pin_states := []           # Pinchley's baked LunchBreak states at 4 Hz (crab_lunch_route.json)


func _pin_state(t: float) -> String:
	if _pin_states.is_empty():
		return "walk"
	return String(_pin_states[clampi(int(t * 4.0), 0, _pin_states.size() - 1)])


func build(p: Node3D, first_lunch := -1.0) -> void:
	player = p
	_rng.seed = 1840
	global_position = ROOT_POS
	rotation_degrees = Vector3(0, ROOT_YAW, 0)
	var ps := load(DIR + "bureau_of_sand.glb") as PackedScene
	if ps == null:
		push_warning("bureau: missing castle GLB")
		return
	_castle = ps.instantiate() as Node3D
	_castle.name = "Castle"
	add_child(_castle)
	# v6: Ops' v6 castle GLB still carries its own COL_V5_Bureau_* hulls on top of the world's GH_COL_V5_Bureau_*
	# (duplicate colliders; v6.1 removed them from the castle GLB, so with v6.1 nothing is dropped). Keep exactly one set: the world's when it has them
	# (as in v5), else the castle's own hulls, one body per name. Meshes and the peek are not touched by this.
	var world_hulls := 0
	var cols: Node = get_parent().get_node_or_null("TownColliders") if get_parent() else null
	if cols:
		world_hulls = cols.find_children("GH_COL_V5_Bureau_*", "StaticBody3D", true, false).size()
	var kept := {}
	var dropped := 0
	for b in _castle.find_children("*", "StaticBody3D", true, false):
		var key := String(b.name).trim_prefix("GH_").get_slice("-", 0)
		if world_hulls > 0 or kept.has(key):
			b.get_parent().remove_child(b)
			b.queue_free()
			dropped += 1
		else:
			kept[key] = true
	castle_hulls_kept = kept.size()
	print("[bureau] colliders: world %d, castle GLB hulls dropped %d, kept %d" % [world_hulls, dropped, kept.size()])
	if world_hulls == 0 and kept.is_empty() and get_parent() and get_parent().has_node("Player"):
		push_warning("bureau: no castle colliders (world set has no GH_COL_V5_Bureau_* and the castle GLB has none)")
	for n in _castle.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 40.0
		mi.visibility_range_end_margin = 5.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		for i in mi.mesh.get_surface_count():      # the castle palette lives in COLOR_0, as in the harbour set
			var m := mi.get_active_material(i)
			if m is StandardMaterial3D:
				var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.vertex_color_use_as_albedo = true
				sm.vertex_color_is_srgb = false
				sm.albedo_color = SAND_TINT          # Ops' grey palette, warmed a little so the castle reads as sand at twilight
				if not SAND_SKIP.has(String(mi.name).get_slice(".", 0)):
					_sand(sm)
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON   # self-shading turrets/walls
					sand_surfaces += 1
				mi.set_surface_override_material(i, sm)
		if PEEK_NODES.has(String(mi.name)):
			_peek_nodes.append(mi)
	var meta = JSON.parse_string(FileAccess.get_file_as_string(DIR + "bureau_of_sand.json"))
	for c in meta.get("crabs", []):
		var cps := load(DIR + "crabs/%s.glb" % c["name"]) as PackedScene
		if cps == null:
			push_warning("bureau: missing crab " + c["name"])
			continue
		var node := cps.instantiate() as Node3D
		node.name = c["name"]
		add_child(node)
		var pg: Array = c["position_godot"]
		node.global_position = Vector3(pg[0], pg[1], pg[2])
		node.global_rotation_degrees = Vector3(0, float(c["yaw_deg_godot"]), 0)
		node.scale = Vector3.ONE * float(c.get("scale", 1.0))
		var anim := node.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var clips: Dictionary = c.get("clips", {})
		for an in anim.get_animation_list():
			var a := anim.get_animation(an)
			# v6.1: no duplicate end key; the import's length is the last key, so add the final frame back (1/24 s)
			var info: Dictionary = clips.get(String(an), {})
			a.length = float(info["seconds"]) if info.has("seconds") else a.length + 1.0 / 24.0
			a.loop_mode = Animation.LOOP_NONE if String(an).ends_with("LunchBreak") else Animation.LOOP_LINEAR
		var skel := node.find_children("*", "Skeleton3D", true, false)
		var sk: Skeleton3D = skel[0] if skel.size() > 0 else null
		# v6.2: Nipper's 0.85 is baked into BureauCrab_Nipper.glb (json scale 1.0, scale_baked 0.85), so its root-bone
		# lunch walk is in world metres as drawn; the v6.1 runtime unscale of the LunchBreak root keys is gone.
		anim.play(c["default_clip"])
		anim.seek(_rng.randf_range(0.0, anim.current_animation_length), true)
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(mi as MeshInstance3D).visibility_range_end = 30.0
			_crab_colour(mi as MeshInstance3D)
		crabs[c["name"]] = {"node": node, "anim": anim, "default": c["default_clip"], "skel": sk, "root_bone": 0 if sk else -1}
	var route = JSON.parse_string(FileAccess.get_file_as_string(DIR + "crab_lunch_route.json"))
	if route is Dictionary:
		for smp in route.get("crabs", {}).get("BureauCrab_Pinchley", {}).get("samples", []):
			_pin_states.append(smp.get("state", "walk"))
	lunch_in = first_lunch if first_lunch >= 0.0 else _rng.randf_range(20.0, 45.0)   # the first break comes soon after you arrive
	print("[bureau] castle + %d crabs, first lunch break in %.0f s" % [crabs.size(), lunch_in])


func _sand(sm: StandardMaterial3D) -> void:
	# vertex colours stay as the shading/AO layer; the sand map multiplies over them, world triplanar (no UVs needed)
	sm.albedo_texture = load(TEX + "Ground055S_1K-JPG_Color.jpg")
	sm.albedo_color = Color(1.55, 1.4, 1.15)   # lifts the dark vertex palette so the sand reads
	sm.normal_enabled = true
	sm.normal_texture = load(TEX + "Ground055S_1K-JPG_NormalGL.jpg")
	sm.normal_scale = 1.6
	sm.roughness_texture = load(TEX + "Ground055S_1K-JPG_Roughness.jpg")
	sm.roughness = 1.0
	sm.metallic = 0.0
	sm.ao_enabled = true
	sm.ao_texture = load(TEX + "Ground055S_1K-JPG_AmbientOcclusion.jpg")
	sm.ao_light_affect = 0.6
	sm.uv1_triplanar = true
	sm.uv1_world_triplanar = true
	sm.uv1_scale = Vector3.ONE * 3.0
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


func _crab_colour(mi: MeshInstance3D) -> void:
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i)
		if not (m is StandardMaterial3D):
			continue
		var nm := String(m.resource_name)
		if nm != "V5_CrabShell" and nm != "V5_CrabShellDark":
			continue                              # visor, eyes, notes keep their colours
		var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
		sm.albedo_color = CRAB_SHELL if nm == "V5_CrabShell" else CRAB_SHELL_DARK
		sm.roughness = 0.55
		sm.normal_enabled = true
		sm.normal_texture = load(TEX + "Rock030_1K-JPG_NormalGL.jpg")   # pitted shell
		sm.normal_scale = 0.5
		sm.uv1_triplanar = true
		sm.uv1_scale = Vector3.ONE * 12.0
		mi.set_surface_override_material(i, sm)
		crab_shells += 1


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F7:
		peek_forced = 1 if not peek else -1
		print("[bureau] peek forced ", "on" if peek_forced == 1 else "off")


func set_peek(on: bool) -> void:
	if on == peek:
		return
	peek = on
	for n in _peek_nodes:
		n.visible = not on


func crab_pos(name_: String) -> Vector3:
	var c: Dictionary = crabs.get(name_, {})
	if c.is_empty():
		return Vector3.INF
	var sk: Skeleton3D = c["skel"]
	if sk == null:
		return (c["node"] as Node3D).global_position
	return sk.global_transform * sk.get_bone_global_pose(c["root_bone"]).origin


func start_lunch() -> void:
	_lunch_t = 0.0
	_started.clear()
	lunch_count += 1
	print("[bureau] lunch break %d" % lunch_count)


func _process(delta: float) -> void:
	if player and peek_forced == 0:
		var d := Vector2(player.global_position.x - ROOT_POS.x, player.global_position.z - ROOT_POS.z).length()
		set_peek(d < PEEK_DIST if not peek else d < PEEK_DIST + 0.6)
	elif peek_forced != 0:
		set_peek(peek_forced > 0)
	# lunch timer
	if _lunch_t < 0.0:
		lunch_in -= delta
		if lunch_in <= 0.0:
			start_lunch()
		return
	_lunch_t += delta
	var busy := false
	for n in LUNCH_CRABS:
		var c: Dictionary = crabs.get(n, {})
		if c.is_empty():
			continue
		var anim: AnimationPlayer = c["anim"]
		var clip := "%s_LunchBreak" % n
		if not _started.has(n):
			if _lunch_t >= LUNCH_DELAY[n] and anim.has_animation(clip):
				anim.play(clip, 0.25)
				_started[n] = true
			busy = true
			continue
		if anim.current_animation == clip and anim.is_playing():
			busy = true
		elif anim.current_animation != c["default"]:
			anim.play(c["default"], 0.3)
	# closest approach of the two lunch crabs (tests; v6.1 bakes them >= 0.235 m apart)
	if _started.has("BureauCrab_Pinchley") and _started.has("BureauCrab_Nipper") and crabs.has("BureauCrab_Pinchley") \
			and crabs.has("BureauCrab_Nipper"):
		var ap := crabs["BureauCrab_Pinchley"]["anim"] as AnimationPlayer
		var an := crabs["BureauCrab_Nipper"]["anim"] as AnimationPlayer
		if ap.current_animation.ends_with("LunchBreak") and an.current_animation.ends_with("LunchBreak"):
			min_gap = minf(min_gap, crab_pos("BureauCrab_Pinchley").distance_to(crab_pos("BureauCrab_Nipper")))
	if not busy:
		_lunch_t = -1.0
		lunch_in = _rng.randf_range(90.0, 180.0)

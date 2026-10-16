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
##  * CEC 16 Oct (layout v4.1): the Bureau is seen from above. No more fading walls: the roof is left OFF for good
##    (open roof - the clerks show from the top) and the walls / sign always stay. The front-wall doorway Ops baked
##    (crab_lunch_route.json "doorway") gets a visible archway, and the lunch pair already walks out through it.

const ROOT_POS := Vector3(46.8, -0.2306, 32.6)
const ROOT_YAW := -123.06
const DIR := "res://assets/bureau/"
const PEEK_NODES := ["BUREAU_Roof", "BUREAU_FrontWall", "BUREAU_Sign"]
const PEEK_DIST := 2.4
const OPEN_ROOF := ["BUREAU_Roof"]   # hidden for good (CEC 16 Oct: seen from above)
const DOOR_LOCAL := Vector3(0.0, 0.1, 0.2775)   # doorway centre, castle-local Godot (route json local_centre)
const DOOR_SIZE := Vector2(0.14, 0.2)
const ARCH_SCALE := 2.5   # CEC 16 Oct: the archway must read from above and from a distance (crabs are ~0.1 m)
## CEC 16 Oct: hand-painted "Out To Lunch" board on a stake beside the lunch spot (BUREAU_LunchSpot, castle-local
## ~(0.8, 0, 0.87)). Weathered plank box + Label3D lettering (bone, dark outline) on both faces; phone-light.
const LUNCH_SIGN_TEXT := "Out To\nLunch"
const LUNCH_SIGN_LOOK := "An \"Out To Lunch\" sign, hand-painted in bone-white letters on a weathered plank, stuck in the sand by the crabs' picnic bench."
const LUNCH_SIGN_LOCAL := Vector3(0.45, 0.0, 1.05)   # castle-local, just west of / in front of the lunch spot
const LUNCH_SIGN_BOARD := Vector2(0.6, 0.36)   # big enough to read from standing height, not just crab scale
var lunch_sign: Node3D
const SAND_TINT := Color(0.97, 0.88, 0.7)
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
				mi.set_surface_override_material(i, sm)
		if OPEN_ROOF.has(String(mi.name)):
			mi.visible = false
	_build_archway()
	_build_lunch_sign()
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
		crabs[c["name"]] = {"node": node, "anim": anim, "default": c["default_clip"], "skel": sk, "root_bone": 0 if sk else -1}
	var route = JSON.parse_string(FileAccess.get_file_as_string(DIR + "crab_lunch_route.json"))
	if route is Dictionary:
		for smp in route.get("crabs", {}).get("BureauCrab_Pinchley", {}).get("samples", []):
			_pin_states.append(smp.get("state", "walk"))
	lunch_in = first_lunch if first_lunch >= 0.0 else _rng.randf_range(20.0, 45.0)   # the first break comes soon after you arrive
	print("[bureau] castle + %d crabs, first lunch break in %.0f s" % [crabs.size(), lunch_in])


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F7:
		peek_forced = 1 if not peek else -1
		print("[bureau] peek forced ", "on" if peek_forced == 1 else "off")


func set_peek(on: bool) -> void:
	peek = on   # CEC 16 Oct: walls no longer fade; the roof is always open (OPEN_ROOF). Kept for callers / F7.


## Visible archway round Ops' doorway: a dark recess plus two jambs and a lintel in darker wet sand.
var archway: Node3D
func _build_lunch_sign() -> void:
	lunch_sign = Node3D.new(); lunch_sign.name = "OutToLunchSign"; add_child(lunch_sign)
	lunch_sign.position = LUNCH_SIGN_LOCAL
	lunch_sign.rotation_degrees = Vector3(-12, 0, 0)   # leans back a touch: reads from the top-down view too
	var bw := LUNCH_SIGN_BOARD.x; var bh := LUNCH_SIGN_BOARD.y
	var post_h := 0.24
	var wood := StandardMaterial3D.new(); wood.albedo_color = Color("#5a4330"); wood.roughness = 1.0
	var seam := StandardMaterial3D.new(); seam.albedo_color = Color("#3a3029"); seam.roughness = 1.0
	var parts := [[Vector3(0, post_h * 0.5, 0), Vector3(0.025, post_h + 0.04, 0.025), seam],
		[Vector3(0, post_h + bh * 0.5, 0), Vector3(bw, bh, 0.018), wood]]
	for i in 2:   # plank seams across the board
		parts.append([Vector3(0, post_h + bh * (0.34 + 0.33 * i), 0), Vector3(bw + 0.004, 0.006, 0.02), seam])
	for d in parts:
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = d[1]; mi.mesh = bm
		mi.material_override = d[2]; mi.position = d[0]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lunch_sign.add_child(mi)
	for side in [1.0, -1.0]:
		var l := Label3D.new(); l.name = "Text" if side > 0 else "TextBack"
		l.text = LUNCH_SIGN_TEXT; l.font_size = 64; l.pixel_size = 0.002; l.line_spacing = -12
		l.modulate = Color("#e8dcc0"); l.outline_modulate = Color("#16120f"); l.outline_size = 18
		l.font = load("res://assets/fonts/CrimsonText-Bold.ttf"); l.double_sided = false; l.shaded = false; l.no_depth_test = false
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector3(0, post_h + bh * 0.5, 0.0105 * side)
		if side < 0: l.rotation_degrees = Vector3(0, 180, 0)
		lunch_sign.add_child(l)
	var hs := GHHotspot.new()
	hs.setup("Out To Lunch sign", Vector3(0, post_h + bh * 0.5, 0), Vector3(bw + 0.1, bh + 0.15, 0.12), LUNCH_SIGN_LOOK, "", true)
	hs.name = "Hook_OutToLunchSign"; hs.reachable = false; hs.collision_mask = 0; hs.monitoring = false
	lunch_sign.add_child(hs)

func _build_archway() -> void:
	archway = Node3D.new(); archway.name = "Archway"; add_child(archway)
	archway.scale = Vector3.ONE * ARCH_SCALE
	archway.position = DOOR_LOCAL + Vector3(0, DOOR_SIZE.y * 0.5 * (ARCH_SCALE - 1.0), 0)   # sill stays on the floor
	var dark := StandardMaterial3D.new(); dark.albedo_color = Color(0.08, 0.06, 0.05)
	var rim := StandardMaterial3D.new(); rim.albedo_color = Color(0.55, 0.44, 0.3); rim.roughness = 1.0
	var w := DOOR_SIZE.x; var h := DOOR_SIZE.y
	for d in [[Vector3(0, 0, 0.004), Vector3(w, h, 0.004), dark], [Vector3(-w * 0.5 - 0.015, 0, 0.012), Vector3(0.03, h + 0.02, 0.025), rim],
			[Vector3(w * 0.5 + 0.015, 0, 0.012), Vector3(0.03, h + 0.02, 0.025), rim], [Vector3(0, h * 0.5 + 0.02, 0.012), Vector3(w + 0.07, 0.04, 0.03), rim]]:
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = d[1]; mi.mesh = bm
		mi.material_override = d[2]; mi.position = d[0]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		archway.add_child(mi)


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

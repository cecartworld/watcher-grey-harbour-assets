extends "res://scripts/interior_room.gd"
## INT_TAVERN, the plaza Tavern's interior (Ops' assets/interiors/INT_TAVERN.glb v4 + .json), scenes/int_tavern.tscn.
## Shared set-up in interior_room.gd. Here: three low omni lights at INT_TAVERN_Light_* (they only light what is not
## baked - the player and the patrons); the hearth flickers; the five lanterns sway on their hooks.
## v6.2: Ops' bright ink bake is readable as is: bake_gain 1.0.
## v4 (8 Oct): the 12 chairs, the settle and the piano stool are their own nodes facing their tables (fixed in the
## GLB; tests/test_interior_tavern.gd measures it from the geometry).
## MEAT Clown event (CEC): by default this is a plain 1840s-1920s tavern; the MEAT Clown Convention is a rare event.
## Everything convention-only is found by name and hidden unless set_meat_clown_event(true): every node whose name
## contains MeatClown / Convention / Banner (Ops' EVENT_MeatClown group with its banner, bunting, sign-in table,
## attendee seats and colliders; INT_TAVERN_NPC_MeatClown at the room root), except the everyday MEAT Clown pieces
## the Watcher's lines rely on (menu chalkboard, sandwich board, notice-board flyer) and camera / light empties.
## While the event is on, INT_TAVERN_Sign_Default and the five regulars the attendees replace are hidden.
## Patrons (Ops' assets/interiors/patrons.json + chars/*.glb): each character GLB sits on its seat empty
## (INT_TAVERN_Seat_* / EVENT_MeatClown_Seat_*) with identity, so the seat's +Z (towards the table) is the model's
## front; Peg (behind the bar) and Mortadella (sign-in table) face FACE_OVERRIDE = Ops' forward_godot (0, 0, -1),
## into the room. One shared vertex-colour material for all of them; each keeps its own AnimationPlayer (Ops' clips,
## made looping), started at a random phase and speed, with an occasional other clip; a patron's AnimationPlayer
## is paused while it is outside the camera frustum (and the whole room pauses while you are outside).
## main.gd drives the event from the dialogue flag store (meat_clown_event_active).
## Open stairs (CEC 8 Oct: a mysterious person walks up and down the stairs and can be talked to; nothing may block
## them). Ops' v4 room had the flight closed on purpose ("roped off with a PRIVATE - ROOMS sign"): what blocked it,
## and what _open_stairs() does at runtime (Ops' GLB untouched):
##  * COL_INT_TAVERN_Stairs was a SOLID BOX over the whole flight (x 3.88..4.9, y 0..3.3, z 38.2..41.9): a wall.
##    -> replaced by a ramp under the treads (STAIRS_SLOPE 0.917 = 42.5 deg, under the player's 50 deg floor_max_angle),
##       x 3.97..4.9 (inside the balusters), so feet and the player glide up the flight.
##  * the red rope + its wall hook across the foot (part of INT_TAVERN_Stairs) and the hanging PRIVATE - ROOMS sign
##    (INT_TAVERN_Signs quad) -> those triangles are stripped from the meshes at load (_strip_box).
##  * COL_INT_TAVERN_Hearth was a full-height box x 3.95..4.9 to z 38.0, i.e. over the open hearthstone too, leaving
##    a 0.23 m slot in front of the first step -> replaced by the chimney breast (x 4.35..4.9 to z 37.9, full height)
##    + a low fender/hearthstone box (x 3.95..4.35 to z 37.85, 0.6 m, covers the fire irons), so the foot of the
##    stairs opens onto the floor between the settle and the bar.
##  * the beam at z 40 (y 3.0) and the ceiling (3.3) close over the upper flight: anyone walking up passes out of
##    sight into the dark stairwell from about the 6th tread. STAIRS_STOP (an invisible box from the 6th tread up)
##    keeps the player's camera out of the ceiling; NPCs follow STAIRS_PATH (no physics), so it never stops them.
##  * INT_TAVERN_NPC_StairStranger: the spot (NPCSpots/StairStranger, 3rd tread, facing the room) for the future
##    mysterious NPC; stairs_path_global() gives its walk (room floor -> foot -> up into the dark).

## albedo multiplier on the baked COLOR_0 (1.0 = Ops' bake; 0.8-0.9 only if it reads blown out in game)
@export var tavern_gain := 1.0

const PATRONS_JSON := "res://assets/interiors/patrons.json"
const CHAR_DIR := "res://assets/interiors/chars/"
const FACE_OVERRIDE := {"Peg": Vector3(0, 0, -1), "Mortadella": Vector3(0, 0, -1)}
const EVENT_WORDS := ["MeatClown", "Convention", "Banner"]
const EVENT_KEEP := ["Menu", "Chalkboard", "Sandwich", "AFrame", "Flyer", "NoticeBoard", "Cam_", "Light_"]
const HIDE_DURING_EVENT := ["OldJory", "Silas", "Ned", "Barnaby", "DozyDan"]   # Ops' json; Hook + Peg stay
const VARY_EVERY := Vector2(9.0, 20.0)     # s between a patron's other clips (one cycle each)
const CULL_EVERY := 0.2                    # s between frustum checks

var _hearth: OmniLight3D
var _lanterns: Array[Node3D] = []
var _lantern_rest: Array[Vector3] = []
var _t := 0.0
var event_nodes: Array[Node] = []
var event_active := false
var default_sign: Node3D
## name -> {"node": Node3D, "anim": AnimationPlayer, "main": String, "clips": Array, "event": bool,
##          "next": float (time of the next other clip), "back": float (time to go back to main, or -1)}
var patrons := {}
var patron_mat: StandardMaterial3D
var patron_meta := {}
var _rng := RandomNumberGenerator.new()
var _cull_t := 0.0
var cull_offscreen := true                 # tests switch it off to sample every patron

# ------------------------------------------------------------------ open stairs (room coordinates; see the header)
const STAIRS_X := Vector2(3.97, 4.9)
const STAIRS_Z0 := 38.15                   # ramp meets the floor here (first riser z 38.27, tread tops 0.22 m apart)
const STAIRS_TOP := Vector2(41.84, 3.38)   # (z, y) of the top landing
const STAIRS_SLOPE := 0.917
const STAIRS_STOP_Z := 39.45               # player stop from here up (6th tread, feet ~1.2 m; head would hit the beam)
## the stranger's walk: open floor by the bar end -> the foot (past the newel) -> up the middle of the treads -> dark
const STAIRS_PATH := [Vector3(3.35, 0.0, 38.75), Vector3(3.75, 0.0, 38.12), Vector3(4.3, 0.0, 38.1),
	Vector3(4.45, 0.22, 38.4), Vector3(4.45, 0.88, 39.1), Vector3(4.45, 1.32, 39.55), Vector3(4.45, 2.2, 40.5),
	Vector3(4.45, 3.38, 41.6)]
const STRANGER_SPOT := {"godot": [4.45, 0.66, 38.85], "yaw_deg_godot": 0.0}   # 3rd tread; Marker -Z = room-ward
const ROPE_BOXES := [[Vector3(3.94, 0.70, 38.215), Vector3(4.91, 0.87, 38.26)],    # the rope
	[Vector3(4.84, 0.69, 38.25), Vector3(4.91, 1.01, 38.35)]]                          # its wall hook
const PRIVATE_SIGN_BOX := [Vector3(4.2, 0.5, 38.2), Vector3(4.65, 0.72, 38.24)]
var stairs_open := false
var stripped_tris := 0


func _init_room() -> void:
	prefix = "INT_TAVERN"
	json_path = "res://assets/interiors/INT_TAVERN.json"
	bake_gain = tavern_gain


func _lights() -> void:
	_hearth = add_omni("INT_TAVERN_Light_Hearth", Color(1.0, 0.45, 0.15), 0.6, 4.0)
	add_omni("INT_TAVERN_Light_Bar", Color(1.0, 0.64, 0.34), 0.45, 5.0)
	add_omni("INT_TAVERN_Light_Room", Color(1.0, 0.64, 0.34), 0.45, 6.0)


func _room_ready() -> void:
	_open_stairs()
	_rng.randomize()
	default_sign = find_child("INT_TAVERN_Sign_Default", true, false) as Node3D
	_spawn_patrons()
	_collect_event_nodes()
	set_meat_clown_event(false)
	for n in ["INT_TAVERN_Lantern_0", "INT_TAVERN_Lantern_1", "INT_TAVERN_Lantern_2", "INT_TAVERN_Lantern_3", "INT_TAVERN_Lantern_4"]:
		var l := find_child(n, true, false) as Node3D
		if l:
			_lanterns.append(l)
			_lantern_rest.append(l.rotation)


func _process(delta: float) -> void:
	_t += delta
	if _hearth:
		_hearth.light_energy = 0.6 * (1.0 + 0.12 * sin(_t * 11.0) + 0.08 * sin(_t * 23.0 + 1.3))
	for i in _lanterns.size():   # the lanterns hang from hooks (their own pivots): a slow draught sway
		_lanterns[i].rotation = _lantern_rest[i] + Vector3(0.025 * sin(_t * 0.9 + i * 1.7), 0, 0.02 * sin(_t * 0.7 + i * 2.3))
	_vary_patrons()
	_cull_t -= delta
	if _cull_t <= 0.0:
		_cull_t = CULL_EVERY
		_cull_patrons()


# ------------------------------------------------------------------ open stairs

func _open_stairs() -> void:
	for b in ROPE_BOXES:
		stripped_tris += _strip_box("INT_TAVERN_Stairs", b[0], b[1])
	stripped_tris += _strip_box("INT_TAVERN_Signs", PRIVATE_SIGN_BOX[0], PRIVATE_SIGN_BOX[1])
	var y_at := func(z: float) -> float: return clampf(0.11 + (z - 38.27) * STAIRS_SLOPE, 0.0, STAIRS_TOP.y)
	var ramp := PackedVector3Array()
	for x in [STAIRS_X.x, STAIRS_X.y]:
		ramp.append_array([Vector3(x, 0, STAIRS_Z0), Vector3(x, STAIRS_TOP.y, STAIRS_TOP.x), Vector3(x, 0, STAIRS_TOP.x)])
	var hearth_breast := _box_pts(Vector3(4.35, 0, 36.0), Vector3(4.9, 3.3, 37.9))
	var hearth_low := _box_pts(Vector3(3.95, 0, 36.0), Vector3(4.35, 0.6, 37.85))
	var y_stop: float = y_at.call(STAIRS_STOP_Z)
	var stop := _box_pts(Vector3(3.88, y_stop, STAIRS_STOP_Z), Vector3(4.9, 3.3, 41.9))
	var ok_s := _reshape_collider("COL_INT_TAVERN_Stairs", [ramp, stop])
	var ok_h := _reshape_collider("COL_INT_TAVERN_Hearth", [hearth_breast, hearth_low])
	stairs_open = ok_s and ok_h
	var spots := find_child("NPCSpots", false, false)
	if spots:
		var m := Marker3D.new()
		m.name = "StairStranger"
		spots.add_child(m)
		var g: Array = STRANGER_SPOT["godot"]
		m.position = Vector3(g[0], g[1], g[2])
		m.rotation_degrees.y = STRANGER_SPOT["yaw_deg_godot"]
	print("[tavern] stairs open %s (stairs collider %s, hearth %s, %d rope/sign tris stripped)" % [stairs_open, ok_s, ok_h, stripped_tris])


func _box_pts(lo: Vector3, hi: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	for x in [lo.x, hi.x]:
		for y in [lo.y, hi.y]:
			for z in [lo.z, hi.z]:
				out.append(Vector3(x, y, z))
	return out


## swap the shapes of Ops' COL_* body `body_name` for convex hulls of `hulls` (room coordinates)
func _reshape_collider(body_name: String, hulls: Array) -> bool:
	var b := find_child(body_name + "*", true, false)
	if b == null:
		for n in find_children("*", "StaticBody3D", true, false):
			if String(n.name).begins_with(body_name):
				b = n
				break
	if b == null:
		push_warning("[tavern] %s not found" % body_name)
		return false
	var css := b.find_children("*", "CollisionShape3D", true, false)
	var room_xf := global_transform.affine_inverse()
	for i in hulls.size():
		var cs: CollisionShape3D
		if i < css.size():
			cs = css[i]
		else:
			cs = CollisionShape3D.new()
			cs.name = "Shape%d" % i
			b.add_child(cs)
		var to_local: Transform3D = (room_xf * cs.global_transform).affine_inverse()   # room -> shape local
		var pts := PackedVector3Array()
		for q in hulls[i]:
			pts.append(to_local * q)
		var sh := ConvexPolygonShape3D.new()
		sh.points = pts
		cs.shape = sh
	for i in range(hulls.size(), css.size()):
		css[i].disabled = true
	return true


## drop the triangles of mesh `node_name` whose three corners all lie in the room box lo..hi; returns the count
func _strip_box(node_name: String, lo: Vector3, hi: Vector3) -> int:
	return _strip_box_node(find_child(node_name, true, false) as MeshInstance3D, lo, hi)


## the same for any MeshInstance3D (lo..hi in this room's coordinates)
func _strip_box_node(mi: MeshInstance3D, lo: Vector3, hi: Vector3) -> int:
	if mi == null or not (mi.mesh is ArrayMesh):
		return 0
	var box := AABB(lo, hi - lo)
	var xf := global_transform.affine_inverse() * mi.global_transform
	var src := mi.mesh as ArrayMesh
	var dst := ArrayMesh.new()
	var overrides := []
	var dropped := 0
	for i in src.get_surface_count():
		var arr := src.surface_get_arrays(i)
		var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			for k in pos.size():
				idx.append(k)
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			if box.has_point(xf * pos[idx[t]]) and box.has_point(xf * pos[idx[t + 1]]) and box.has_point(xf * pos[idx[t + 2]]):
				dropped += 1
				continue
			keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		arr[Mesh.ARRAY_INDEX] = keep
		dst.add_surface_from_arrays(src.surface_get_primitive_type(i), arr)
		dst.surface_set_material(i, src.surface_get_material(i))
		overrides.append(mi.get_surface_override_material(i))
	mi.mesh = dst
	for i in overrides.size():
		mi.set_surface_override_material(i, overrides[i])
	return dropped


## the stranger's walk in world coordinates (floor by the bar end -> up into the dark stairwell)
func stairs_path_global() -> PackedVector3Array:
	var out := PackedVector3Array()
	for q in STAIRS_PATH:
		out.append(global_transform * q)
	return out


# ------------------------------------------------------------------ MEAT Clown event

func _is_event_name(nm: String) -> bool:
	return EVENT_WORDS.any(func(w): return nm.contains(w)) and not EVENT_KEEP.any(func(k): return nm.contains(k))


func _collect_event_nodes() -> void:
	event_nodes.clear()
	for n in find_children("*", "Node", true, false):
		if not (n is Node3D) or not _is_event_name(String(n.name)):
			continue
		if event_nodes.any(func(e): return e.is_ancestor_of(n)):
			continue
		event_nodes = event_nodes.filter(func(e): return not n.is_ancestor_of(e))
		event_nodes.append(n)
	print("[tavern] MEAT Clown event nodes: %s" % [event_nodes.map(func(e): return "%s(%d)" % [e.name, e.get_child_count()])])


## the MEAT Clown Convention on or off: EVENT_MeatClown (+ attendees on its seats) and the other name-rule nodes;
## the default hanging sign and the five replaced regulars swap the other way. Hidden nodes are also
## process-disabled, which takes their colliders out of physics.
func set_meat_clown_event(on: bool) -> void:
	event_active = on
	for n in event_nodes:
		if is_instance_valid(n):
			_set_shown(n, on)
	if default_sign:
		default_sign.visible = not on
	for k in patrons:
		if not patrons[k]["event"]:
			_set_shown(patrons[k]["node"], not (on and k in HIDE_DURING_EVENT))


func _set_shown(n: Node, on: bool) -> void:
	if n is Node3D:
		(n as Node3D).visible = on
	n.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


## patrons that should be on screen in the current state (names)
func patrons_present() -> Array:
	return patrons.keys().filter(func(k): return patrons[k]["node"].is_visible_in_tree())


# ------------------------------------------------------------------ patrons

func _spawn_patrons() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATRONS_JSON)) if FileAccess.file_exists(PATRONS_JSON) else null
	patron_meta = parsed if parsed is Dictionary else {}
	patron_mat = StandardMaterial3D.new()   # one material for every patron (Ops' *_VC: white albedo x COLOR_0)
	patron_mat.resource_name = "TavernPatrons_VC"
	patron_mat.vertex_color_use_as_albedo = true
	patron_mat.vertex_color_is_srgb = false
	patron_mat.roughness = 0.9
	for k in patron_meta:
		var e: Dictionary = patron_meta[k]
		var path: String = CHAR_DIR + String(e.get("node", "")) + ".glb"
		var seat: Dictionary = e.get("seat", {})
		var mount := find_child(String(seat.get("empty", "")), true, false) as Node3D
		if not ResourceLoader.exists(path) or mount == null:
			push_warning("[tavern] patron %s: missing %s" % [k, path if mount else seat.get("empty", "seat")])
			continue
		var ch := (load(path) as PackedScene).instantiate() as Node3D
		ch.name = "Patron_" + String(k)
		mount.add_child(ch)
		ch.transform = Transform3D.IDENTITY
		if FACE_OVERRIDE.has(k):   # model +Z = the given world direction
			var f: Vector3 = FACE_OVERRIDE[k]
			var want := Basis(Vector3.UP.cross(f).normalized(), Vector3.UP, f)
			ch.basis = mount.global_basis.orthonormalized().inverse() * want
		for mi in ch.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for i in (mi as MeshInstance3D).mesh.get_surface_count():
				(mi as MeshInstance3D).set_surface_override_material(i, patron_mat)
		var aps := ch.find_children("*", "AnimationPlayer", true, false)
		var ap: AnimationPlayer = aps[0] if aps.size() > 0 else null
		var main_clip := String(e.get("clip", ""))
		var clips: Array = []
		if ap:
			for c in ap.get_animation_list():
				if String(c) in ["StandUp", "SitDown"]:
					ap.get_animation(c).loop_mode = Animation.LOOP_NONE   # one-shot transitions
					continue
				ap.get_animation(c).loop_mode = Animation.LOOP_LINEAR
				if String(c) in ["Idle", "Walk"]:
					continue   # standing/locomotion clips (harbour-finish-npc): never picked while seated
				clips.append(String(c))
			if not ap.has_animation(main_clip) and clips.size() > 0:
				main_clip = clips[0]
			ap.play(main_clip)
			ap.seek(_rng.randf() * ap.get_animation(main_clip).length, true)   # out of lockstep
			ap.speed_scale = _rng.randf_range(0.9, 1.1)
		patrons[k] = {"node": ch, "anim": ap, "main": main_clip, "clips": clips, "event": bool(e.get("event", false)),
			"next": _rng.randf_range(VARY_EVERY.x, VARY_EVERY.y), "back": -1.0, "mount": mount}
	print("[tavern] patrons: %d (%s)" % [patrons.size(), ", ".join(patrons.keys())])


## now and then a patron plays one cycle of another of its clips, then goes back to its main one
func _vary_patrons() -> void:
	for k in patrons:
		var p: Dictionary = patrons[k]
		var ap: AnimationPlayer = p["anim"]
		if ap == null or not ap.active or not p["node"].is_visible_in_tree():
			continue
		if p["back"] >= 0.0 and _t >= p["back"]:
			ap.play(p["main"], 0.4)
			p["back"] = -1.0
			p["next"] = _t + _rng.randf_range(VARY_EVERY.x, VARY_EVERY.y)
		elif p["back"] < 0.0 and _t >= p["next"] and p["clips"].size() > 1:
			var others: Array = p["clips"].filter(func(c): return c != p["main"])
			var c: String = others[_rng.randi() % others.size()]
			ap.play(c, 0.4)
			p["back"] = _t + ap.get_animation(c).length / maxf(ap.speed_scale, 0.1)


## pause the AnimationPlayer of a patron outside the camera frustum (sphere 0.9 m round its chest)
func _cull_patrons() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	var planes: Array[Plane] = []
	if cam and cull_offscreen:
		planes = cam.get_frustum()
	for k in patrons:
		var p: Dictionary = patrons[k]
		var ap: AnimationPlayer = p["anim"]
		if ap == null:
			continue
		var c: Vector3 = (p["node"] as Node3D).global_position + Vector3(0, 0.8, 0)
		var seen := true
		for pl in planes:
			if pl.distance_to(c) > 0.9:
				seen = false
				break
		ap.active = seen

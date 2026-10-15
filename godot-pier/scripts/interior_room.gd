extends Node3D
## Base for Ops' interiors (INT_TAVERN, INT_TIMES, INT_ARCADE): each is its own scene (scenes/int_*.tscn) whose
## root carries a subclass of this script and a child "Room" = the world-aligned GLB. The scene root is placed at
## its door's POCKET (scripts/interior_door.gd), so everything here is in room coordinates and
## global = POCKET + room. Shared set-up, from the jsons' godot_setup notes:
##  * *_VC / *_Signs: vertex colour on (sRGB off) and UNSHADED - the light is baked into COLOR_0 - times bake_gain.
##    Signs keep the GLB's cull mode (INT_TIMES_Signs is single-sided: CULL_BACK, no mirrored page backs).
##  * *_Glow / emissive materials: emissive, no fog. *_Glass: alpha, cull disabled, no depth write.
##  * *_WindowCard: unshaded, no fog, coloured from the day/night clock (set_period).
##  * Colliders come from the GLB's -convcolonly hulls.
##  * Music zones (Cornelius's audio/music_zone.gd) from the json: list form {"int_x": [cx,cy,cz,sx,sy,sz,prio]}
##    or dict form {"int_x": {"centre": [..], "size": [..], "priority": p}}; `zone` = the room zone.
##  * The exit trigger sits at DoorOut, 0.8 m deep into the room.
##  * NPCs: the jsons only have spots (no models yet): kept as Marker3D nodes under NPCSpots, nothing drawn.

signal exit_requested

var prefix := "INT_TAVERN"
var json_path := "res://assets/interiors/INT_TAVERN.json"
var bake_gain := 1.0
var window_colors := {"morning": Color(0.62, 0.66, 0.72), "noon": Color(0.6, 0.66, 0.74),
	"twilight": Color(0.3, 0.34, 0.48), "dark": Color(0.05, 0.07, 0.15)}

var meta: Dictionary = {}
var empties: Dictionary = {}
var zone: Area3D                 # the room's own int_* zone
var zones: Array[Area3D] = []    # all of this interior's zones
var exit_area: Area3D
var window_mat: StandardMaterial3D
var glow_mats: Array[StandardMaterial3D] = []
var glass_mats: Array[StandardMaterial3D] = []
var draw_surfaces := 0
var tris := 0
var period := "twilight"
var player: Node3D               # set by the door on entry (on_entered)


func _init_room() -> void:      # subclasses set prefix / json_path / bake_gain here
	pass


func _ready() -> void:
	_init_room()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	meta = parsed if parsed is Dictionary else {}
	empties = meta.get("empties", {})
	_before_materials()
	_materials(self)
	_lights()
	_exit_trigger()
	_music_zones()
	_npc_spots()
	_room_ready()
	set_period(period)


func _before_materials() -> void:   # e.g. the Arcade mounts its cabinet + figure first
	pass


func _room_ready() -> void:
	pass


func on_entered(p: Node3D) -> void:
	player = p


func on_left() -> void:
	show_hint("")
	_on_left()


func _on_left() -> void:
	pass


## room-coordinate position of one of the json empties (e.g. "INT_TAVERN_SpawnIn")
func empty_pos(name_: String) -> Vector3:
	var e: Dictionary = empties.get(name_, {})
	var g: Array = e.get("godot", [0, 0, 0])
	return Vector3(g[0], g[1], g[2])


func empty_global(name_: String) -> Vector3:
	return global_transform * empty_pos(name_)


## [{name, centre, size, priority}] from either json form, room coordinates
func zone_specs() -> Array:
	var out := []
	var mz: Dictionary = meta.get("music_zone", meta.get("music_zones", {}))
	for k in mz:
		var v = mz[k]
		if v is Array and v.size() >= 6:
			out.append({"name": k, "centre": Vector3(v[0], v[1], v[2]), "size": Vector3(v[3], v[4], v[5]),
				"priority": int(v[6]) if v.size() > 6 else 3})
		elif v is Dictionary and v.has("centre"):
			var c: Array = v["centre"]
			var s: Array = v["size"]
			out.append({"name": k, "centre": Vector3(c[0], c[1], c[2]), "size": Vector3(s[0], s[1], s[2]),
				"priority": int(v.get("priority", 3))})
	return out


## each zone in final (world) coordinates: {"int_x": [cx, cy, cz, sx, sy, sz, priority]}
func zones_world() -> Dictionary:
	var out := {}
	for z in zone_specs():
		var c: Vector3 = global_transform * z["centre"]
		out[z["name"]] = [snappedf(c.x, 0.001), snappedf(c.y, 0.001), snappedf(c.z, 0.001), z["size"].x, z["size"].y, z["size"].z, z["priority"]]
	return out


## the room zone's box in world coordinates: [cx, cy, cz, sx, sy, sz]
func zone_bounds_world(name_ := "") -> Array:
	var zw := zones_world()
	var k: String = name_
	if k == "" and zone:
		k = String(zone.get("zone_name"))
	var b: Array = zw.get(k, [0, 0, 0, 0, 0, 0, 0])
	return b.slice(0, 6)


func _materials(root_: Node) -> void:
	var done := {}
	for n in root_.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tris += mi.mesh.get_faces().size() / 3
		for i in mi.mesh.get_surface_count():
			draw_surfaces += 1
			var m := mi.get_active_material(i) as StandardMaterial3D
			if m == null:
				continue
			if not done.has(m):
				done[m] = _convert(m, mi)
			mi.set_surface_override_material(i, done[m])


func _convert(m: StandardMaterial3D, _mi: MeshInstance3D) -> StandardMaterial3D:
	var sm := m.duplicate() as StandardMaterial3D
	var rn := m.resource_name
	if rn.contains("WindowCard"):
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.vertex_color_use_as_albedo = false
		sm.albedo_texture = null
		sm.emission_enabled = false
		sm.disable_fog = true
		window_mat = sm
	elif rn.contains("Glass"):
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED
		sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.disable_fog = true
		if sm.albedo_color.a > 0.3:
			sm.albedo_color.a = 0.16
		glass_mats.append(sm)
	elif sm.emission_enabled or rn.contains("Glow"):
		sm.disable_fog = true
		glow_mats.append(sm)
	else:   # *_VC, *_Signs: baked light in COLOR_0
		sm.vertex_color_use_as_albedo = true
		sm.vertex_color_is_srgb = false
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.disable_fog = true
		sm.albedo_color = Color(sm.albedo_color.r * bake_gain, sm.albedo_color.g * bake_gain, sm.albedo_color.b * bake_gain, sm.albedo_color.a)
	return sm


## a small local lift of the baked light: vertex colours of `node_names` inside the room-coordinate box lo..hi
## are multiplied by `gain`, feathered to 1.0 over `feather` metres outside it (the meshes are rebuilt once at load).
## Returns the number of vertices touched.
func local_gain(node_names: Array, lo: Vector3, hi: Vector3, gain: float, feather: float) -> int:
	var touched := 0
	for nn in node_names:
		var mi := find_child(nn, true, false) as MeshInstance3D
		if mi == null or not (mi.mesh is ArrayMesh):
			continue
		var xf := global_transform.affine_inverse() * mi.global_transform   # mesh space -> room coordinates
		var src := mi.mesh as ArrayMesh
		var dst := ArrayMesh.new()
		var overrides := []
		for i in src.get_surface_count():
			var arr := src.surface_get_arrays(i)
			var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var col = arr[Mesh.ARRAY_COLOR]
			if col is PackedColorArray and col.size() == pos.size():
				var c2: PackedColorArray = col
				for k in pos.size():
					var q := xf * pos[k]
					var dx := maxf(maxf(lo.x - q.x, q.x - hi.x), 0.0)
					var dy := maxf(maxf(lo.y - q.y, q.y - hi.y), 0.0)
					var dz := maxf(maxf(lo.z - q.z, q.z - hi.z), 0.0)
					var d := Vector3(dx, dy, dz).length()
					if d < feather:
						var g := lerpf(gain, 1.0, smoothstep(0.0, feather, d))
						var c := c2[k]
						c2[k] = Color(c.r * g, c.g * g, c.b * g, c.a)
						touched += 1
				arr[Mesh.ARRAY_COLOR] = c2
			dst.add_surface_from_arrays(src.surface_get_primitive_type(i), arr)
			dst.surface_set_material(i, src.surface_get_material(i))
			overrides.append(mi.get_surface_override_material(i))
		mi.mesh = dst
		for i in overrides.size():
			mi.set_surface_override_material(i, overrides[i])
	return touched


func set_period(p: String) -> void:
	period = p
	if window_mat:
		window_mat.albedo_color = window_colors.get(p, window_colors["twilight"])
	_on_period(p)


func _on_period(_p: String) -> void:
	pass


func _lights() -> void:
	pass


func add_omni(empty: String, col: Color, energy: float, rng: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.name = empty.trim_prefix(prefix + "_")
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	add_child(l)
	l.position = empty_pos(empty)
	return l


func _exit_trigger() -> void:
	exit_area = Area3D.new()
	exit_area.name = "ExitTrigger"
	exit_area.monitorable = false
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.2, 2.0, 0.8)    # >= 0.6 m deep (jsons): from the wall face 0.8 m into the room
	cs.shape = box
	exit_area.add_child(cs)
	add_child(exit_area)
	exit_area.position = empty_pos(prefix + "_DoorOut") + Vector3(0, 1.0, 0.4)
	exit_area.body_entered.connect(func(b: Node) -> void:
		if b.is_in_group("player"):
			exit_requested.emit())


func _music_zones() -> void:
	if not ResourceLoader.exists("res://audio/music_zone.gd"):
		return
	for z in zone_specs():
		var a := Area3D.new()
		a.set_script(load("res://audio/music_zone.gd"))
		a.set("zone_name", z["name"])
		a.set("music_priority", z["priority"])
		a.name = "MusicZone_" + String(z["name"])
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = z["size"]
		cs.shape = box
		a.add_child(cs)
		add_child(a)
		a.position = z["centre"]
		zones.append(a)
		if zone == null or String(z["name"]) == prefix.to_lower():
			zone = a


func _npc_spots() -> void:
	var root_ := Node3D.new()
	root_.name = "NPCSpots"
	add_child(root_)
	for k in empties:
		if String(k).begins_with(prefix + "_NPC_"):
			var m := Marker3D.new()
			m.name = String(k).trim_prefix(prefix + "_NPC_")
			root_.add_child(m)
			m.position = empty_pos(k)
			m.rotation_degrees.y = float(empties[k].get("yaw_deg_godot", 0.0))


func flat_dist_to(empty: String) -> float:
	if player == null:
		return INF
	var e := empty_global(empty)
	return Vector2(player.global_position.x - e.x, player.global_position.z - e.z).length()


## a short tap / click (not an orbit drag) whose screen point is near world point `wp`
var _press_pos := Vector2.ZERO
var _press_ms := 0
func tap_near(event: InputEvent, wp: Vector3, frac := 0.3) -> bool:
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	else:
		return false
	if pressed:
		_press_pos = pos
		_press_ms = Time.get_ticks_msec()
		return false
	if not released or pos.distance_to(_press_pos) > 14.0 or Time.get_ticks_msec() - _press_ms > 450:
		return false
	var cam := get_viewport().get_camera_3d()
	var vs := get_viewport().get_visible_rect().size
	return cam != null and not cam.is_position_behind(wp) and cam.unproject_position(wp).distance_to(pos) < vs.y * frac


## the hint label shared by the room's interactions (bottom centre, above the door hint)
var _hint: Label
func show_hint(text: String) -> void:
	if _hint == null:
		var layer := CanvasLayer.new()
		layer.layer = 104
		add_child(layer)
		_hint = Label.new()
		_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		_hint.offset_left = -260
		_hint.offset_right = 260
		_hint.offset_top = -124
		_hint.offset_bottom = -94
		_hint.add_theme_font_size_override("font_size", 22)
		_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		_hint.add_theme_constant_override("outline_size", 6)
		_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_hint)
	_hint.text = text
	_hint.visible = text != ""

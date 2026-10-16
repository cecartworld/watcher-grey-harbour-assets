class_name GHPierLibrary
extends Node3D
## CEC 16 Oct: the Pier Library, tucked in on the sand bank among the Market pier's stilts (GHLayoutV4.LIBRARY).
## Crab scale (the Bureau is 0.76 m): rocky backdrop, book shelves, the Octopus Librarian's desk (placeholder
## octopus), little crab desks with three seated Bureau-crab models, a craft table with chairs, one lantern.
## Hidden in dark shadow + fog until the player comes within REVEAL_FAR; fully revealed (dim lantern-warm fill)
## inside REVEAL_NEAR. Look-only hotspot, pickable only once revealed. Boxes / low spheres, shared materials.
## Music (Cornelius): when the reveal kicks in within ~6 m, HarbourAudio enters int_pier_library (interior rules:
## outdoor ambience ducked, previous zone faded out, one track). Near the Octopus, int_pier_library_octopus wins.

const REVEAL_FAR := 8.0
const REVEAL_NEAR := 5.0
const FLOOR_Y := -1.2
var floor_y := FLOOR_Y              # GHLayoutV4 sets the sand height under the raised Market deck before build()
const LOOK := "Down among the stilts, on the sand: the Pier Library. Tiny shelves of tiny books, little desks with little crabs bent over them, and an octopus at the big desk turning three pages at once."
const HOTSPOT_LAYER := 2
const LIBRARIAN_LOOK := "The Octopus Librarian: three arms turning pages, two stamping cards, one pointing a little crab back to its seat."
const LIBRARIAN_LINE := "Shh. Quiet voices under the pier, please. Returns go in the shell by the door."   # placeholder until written
var librarian_hotspot: Area3D

var player: Node3D
var reveal := -1.0                  # 0 hidden .. 1 revealed
var hotspot: Area3D
var _mats: Array[StandardMaterial3D] = []
var _base: Array[Color] = []
var _lamp: OmniLight3D
var _fog: StandardMaterial3D
var _crabs: Array[Node3D] = []
var _music_zone: Area3D             # int_pier_library, ~6 m sphere, reveal-gated
var _octopus_zone: Area3D           # int_pier_library_octopus, small desk sphere
var _music_on := false
var _octopus_on := false
const MUSIC_RADIUS := 6.0
const OCTOPUS_RADIUS := 1.5
const MUSIC_REVEAL := 0.25          # start zone once the library is visibly fading in

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 1.0
	_mats.append(m); _base.append(c)
	return m

func _box(size: Vector3, pos: Vector3, m: Material, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm
	mi.material_override = m; mi.position = pos; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); return mi

func build(p: Node3D) -> void:
	player = p
	var wood := _mat(Color("#4a3b2e")); var wood2 := _mat(Color("#5c4a38")); var rock := _mat(Color(0.25, 0.25, 0.27))
	var sand := _mat(Color(0.55, 0.5, 0.41)); var octo := _mat(Color("#6b4f5e")); var paper := _mat(Color("#c9b994"))
	var books := [_mat(Color("#5e3a32")), _mat(Color("#3f4a52")), _mat(Color("#6b5d45")), _mat(Color("#4b3f38"))]
	var y := floor_y
	_box(Vector3(2.4, 0.08, 1.7), Vector3(0, y - 0.04, 0), sand)                      # flat sand pad
	# rocky backdrop (north / sea side) - faceted, one shared mesh
	var rm := SphereMesh.new(); rm.radius = 1.0; rm.height = 2.0; rm.radial_segments = 6; rm.rings = 3
	var rr := RandomNumberGenerator.new(); rr.seed = 77
	for k in 6:
		var mi := MeshInstance3D.new(); mi.mesh = rm; mi.material_override = rock
		mi.position = Vector3(-1.1 + k * 0.45, y + 0.2, -0.8 + rr.randf_range(-0.08, 0.08))
		mi.scale = Vector3(rr.randf_range(0.25, 0.35), rr.randf_range(0.35, 0.6), 0.2)
		mi.rotation = Vector3(0, rr.randf() * TAU, rr.randf() * 0.3)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	# shelves of books against the rocks
	for sx in [-0.75, -0.2]:
		var sh := Node3D.new(); sh.position = Vector3(sx, y, -0.55); add_child(sh)
		_box(Vector3(0.46, 0.44, 0.1), Vector3(0, 0.22, -0.02), wood, sh)
		for row in 3:
			for b in 7:
				_box(Vector3(0.045, 0.1, 0.07), Vector3(-0.17 + b * 0.057, 0.06 + row * 0.14, 0.04), books[(b + row) % 4], sh)
	# the Octopus Librarian at the big desk
	var desk := Node3D.new(); desk.position = Vector3(0.55, y, -0.35); add_child(desk)
	_box(Vector3(0.36, 0.14, 0.18), Vector3(0, 0.07, 0), wood2, desk)
	_box(Vector3(0.08, 0.01, 0.06), Vector3(-0.08, 0.145, 0.02), paper, desk)
	var head := MeshInstance3D.new(); var hm := SphereMesh.new(); hm.radius = 0.08; hm.height = 0.18; hm.radial_segments = 10; hm.rings = 6
	head.mesh = hm; head.material_override = octo; head.position = Vector3(0, 0.25, -0.13); desk.add_child(head)
	head.name = "OctopusLibrarian"
	var lh := GHHotspot.new()
	lh.setup("Octopus Librarian", Vector3.ZERO, Vector3(0.4, 0.4, 0.35), LIBRARIAN_LOOK, "", false)
	lh.name = "Hook_OctopusLibrarian"; lh.reachable = false; lh.collision_mask = 0; lh.monitoring = false
	desk.add_child(lh); lh.position = Vector3(0, 0.2, -0.1)
	lh.set_meta("npc_id", "OctopusLibrarian"); lh.set_meta("npc_kind", "librarian"); lh.set_meta("talkable", true)
	lh.set_meta("placeholder_line", LIBRARIAN_LINE)
	librarian_hotspot = lh
	for k in 6:
		var t := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.018; cm.bottom_radius = 0.006; cm.height = 0.16
		cm.radial_segments = 5; t.mesh = cm; t.material_override = octo
		var a := -1.2 + k * 0.48
		t.position = Vector3(sin(a) * 0.08, 0.13, -0.13 + cos(a) * 0.05); t.rotation = Vector3(cos(a) * 0.5, 0, -sin(a) * 0.6)
		desk.add_child(t)
	# little crab desks, three crabs seated
	var crab_names := ["BureauCrab_Scuttle", "BureauCrab_Carapace", "BureauCrab_Hermitage"]
	for k in 4:
		var px := -0.7 + k * 0.32
		_box(Vector3(0.12, 0.05, 0.08), Vector3(px, y + 0.025, 0.1), wood2)
		_box(Vector3(0.05, 0.003, 0.035), Vector3(px, y + 0.052, 0.1), paper)
		if k < 3:
			var ps := load("res://assets/bureau/crabs/%s.glb" % crab_names[k]) as PackedScene
			if ps:
				var c := ps.instantiate() as Node3D; add_child(c)
				c.position = Vector3(px, y, 0.2); c.rotation.y = PI; c.scale = Vector3.ONE * 0.6
				for mi in c.find_children("*", "MeshInstance3D", true, false):
					(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_crabs.append(c)
	# craft table + chairs for the bigger activities
	var tbl := MeshInstance3D.new(); var tm := CylinderMesh.new(); tm.top_radius = 0.16; tm.bottom_radius = 0.16; tm.height = 0.02
	tm.radial_segments = 10; tbl.mesh = tm; tbl.material_override = wood; tbl.position = Vector3(0.65, y + 0.09, 0.35); add_child(tbl)
	_box(Vector3(0.04, 0.08, 0.04), Vector3(0.65, y + 0.04, 0.35), wood)
	for k in 4:
		var a := k * PI * 0.5 + 0.4
		_box(Vector3(0.06, 0.05, 0.06), Vector3(0.65 + cos(a) * 0.24, y + 0.025, 0.35 + sin(a) * 0.24), wood2)
	_box(Vector3(0.06, 0.004, 0.05), Vector3(0.6, y + 0.102, 0.33), books[0])        # craft paper / shells
	_box(Vector3(0.03, 0.02, 0.03), Vector3(0.71, y + 0.11, 0.38), paper)
	# lantern: dim warm local fill (Arthur owns the global lighting)
	var lan := MeshInstance3D.new(); var lm := SphereMesh.new(); lm.radius = 0.03; lm.height = 0.06; lm.radial_segments = 6; lm.rings = 3
	lan.mesh = lm; var lmat := StandardMaterial3D.new(); lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lmat.albedo_color = Color(1.0, 0.75, 0.42); lan.material_override = lmat; lan.position = Vector3(0.2, y + 0.55, -0.2); add_child(lan)
	lan.name = "Lantern"
	_lamp = OmniLight3D.new(); _lamp.light_color = Color(0.95, 0.68, 0.38); _lamp.omni_range = 2.2; _lamp.shadow_enabled = false
	_lamp.light_specular = 0.0; _lamp.position = lan.position + Vector3(0, -0.05, 0.25); add_child(_lamp)
	# shadow + fog veil on the open (landward) side
	var veil := MeshInstance3D.new(); veil.name = "Veil"; var q := QuadMesh.new(); q.size = Vector2(3.0, 1.4); veil.mesh = q
	_fog = StandardMaterial3D.new(); _fog.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fog.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _fog.cull_mode = BaseMaterial3D.CULL_DISABLED
	veil.material_override = _fog; veil.position = Vector3(0, y + 0.6, 0.95); veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(veil)
	# look-only hotspot (pickable once revealed)
	hotspot = GHHotspot.new()
	hotspot.setup("Pier Library", Vector3.ZERO, Vector3(2.2, 0.9, 1.6), LOOK, "", true)
	hotspot.name = "Hook_PierLibrary"; hotspot.reachable = false
	hotspot.collision_mask = 0; hotspot.monitoring = false
	add_child(hotspot); hotspot.position = Vector3(0, y + 0.4, 0)
	_build_music_zones()
	set_reveal(0.0)

func set_reveal(k: float) -> void:
	k = clampf(k, 0.0, 1.0)
	if absf(k - reveal) < 0.01:
		_sync_music_zones()
		return
	reveal = k
	var lit := lerpf(0.06, 1.0, k)
	for i in _mats.size():
		_mats[i].albedo_color = Color(_base[i].r * lit, _base[i].g * lit, _base[i].b * lit)
	_lamp.light_energy = 1.4 * k
	_fog.albedo_color = Color(0.05, 0.06, 0.08, 0.88 * (1.0 - k))
	for c in _crabs: c.visible = k > 0.25
	(get_node("Lantern") as Node3D).visible = k > 0.05
	hotspot.collision_layer = (1 << (HOTSPOT_LAYER - 1)) if k > 0.6 else 0
	if librarian_hotspot: librarian_hotspot.collision_layer = hotspot.collision_layer
	_sync_music_zones()


func _build_music_zones() -> void:
	# Driven by reveal + distance (not body_entered): player is often already inside the sphere when the veil lifts.
	_music_zone = _make_zone("int_pier_library", 3, MUSIC_RADIUS, Vector3(0, floor_y + 0.5, 0))
	# Octopus desk sits at local (~0.55, FLOOR_Y, -0.35); a tight sphere swaps in the octopus track.
	_octopus_zone = _make_zone("int_pier_library_octopus", 4, OCTOPUS_RADIUS, Vector3(0.55, FLOOR_Y + 0.3, -0.35))


func _make_zone(zname: String, priority: int, radius: float, pos: Vector3) -> Area3D:
	var a := Area3D.new()
	a.set_script(load("res://audio/music_zone.gd"))
	a.set("zone_name", zname)
	a.set("music_priority", priority)
	a.name = "MusicZone_" + zname
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = radius
	cs.shape = sph
	a.add_child(cs)
	add_child(a)
	a.position = pos
	a.monitoring = false          # we call HarbourAudio.zone_entered / zone_exited ourselves
	a.monitorable = false
	return a


func _sync_music_zones() -> void:
	var dist := distance_to_player()
	var want := reveal >= MUSIC_REVEAL and dist <= MUSIC_RADIUS
	var want_octo := want and dist <= OCTOPUS_RADIUS + 0.35   # desk offset; player standing at the pad
	# Prefer a real desk-distance check when we have a player
	if player != null and _octopus_zone != null:
		var op := _octopus_zone.global_position
		want_octo = want and Vector2(player.global_position.x - op.x, player.global_position.z - op.z).length() <= OCTOPUS_RADIUS
	_set_zone_active(_music_zone, want, "_music_on")
	_set_zone_active(_octopus_zone, want_octo, "_octopus_on")


func _set_zone_active(zone: Area3D, want: bool, flag: String) -> void:
	if zone == null:
		return
	var on: bool = get(flag)
	if want == on:
		return
	set(flag, want)
	var ha := get_tree().root.get_node_or_null("HarbourAudio") if is_inside_tree() else null
	if ha == null:
		return
	if want:
		ha.zone_entered(zone)
	else:
		ha.zone_exited(zone)


func distance_to_player() -> float:
	if player == null: return INF
	return Vector2(player.global_position.x - global_position.x, player.global_position.z - global_position.z).length()

func _process(_d: float) -> void:
	set_reveal(inverse_lerp(REVEAL_FAR, REVEAL_NEAR, distance_to_player()))
	# set_reveal early-outs on tiny deltas; still keep the music zone in step with distance
	_sync_music_zones()

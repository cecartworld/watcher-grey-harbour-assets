class_name GHCaveFoliage
extends Node3D
## Selkie's cave entrance (PUZZLES R2.11 / P2.36-P2.38 / P2.94; CEC 22 Oct, yellow area on CEC_cave_area_yellow.jpg):
## a row of bushes, shrubs and small trees along the foot of the rock wall at and under the cliff stairs.
## New nodes only (no build geometry touched); no colliders, so the stairs and their colliders stay clear.
## Phone-light: procedural low-poly spheres/cones with 3 shared murky materials (no external assets, so license-safe).
## GATING [CEC 22 Oct]: before the unlock the ground shows ONLY bushes (no mouth, no gap, no path, nothing clickable).
##   Vane's coin telescope "selkie_cave" view (GHLens.view_telescope) shows the cave + path, which sets
##   REQ telescope_saw_selkie_cave -> UNLOCK selkie_cave_path (GHLiefStand flag store = Globals.watcher_flags).
##   Once unlocked: the plug bush parts, the trodden path + cave mouth appear and the "Gap in the bushes" hotspot is live.
## TODO(art): swap the sphere bushes for painted billboard cards / a low-poly kit when CEC picks one (CC0 only).

const CAVE_POS := Vector3(-11.0, 0.0, 47.25)    # cave mouth at the wall foot, under the switchback stairs
const FACE_Z := 47.3                             # GH_COL_Land wall face for x -14.5 .. -4.5
const X_RANGE := Vector2(-19.5, -4.6)
const STAIR_X := Vector2(-14.2, -5.8)            # GHLookout.STAIR_ZONE footprint (x)
const FLAG_SAW := "telescope_saw_selkie_cave"
const FLAG_PATH := "selkie_cave_path"
const LOOK_GAP := "A gap in the bushes, low down. Crumbs on the path. Someone comes this way with his arms full."
const COLS := [Color("#2f3528"), Color("#3a3b2c"), Color("#2a302c"), Color("#41402f")]

var world: Node3D
var bushes: Node3D
var plug: Node3D
var mouth: Node3D
var path: Node3D
var hook: GHHotspot
var lens_reveal := false
var _shown := -1
var _mats: Array = []
## Band track 03 (Selkie cave): a reveal-gated music zone (pattern: GHPierLibrary's int_pier_library). Driven by
## unlocked() + distance, not body_entered, and deliberately not an Area3D (the cave adds no colliders). Never
## active before selkie_cave_path is set, not even during the telescope lens preview.
const MUSIC_ZONE := "selkie_cave"
const MUSIC_RADIUS := 7.0
const MUSIC_PRIORITY := 3
class CaveMusicZone extends Node:
	var zone_name := "selkie_cave"
	var music_priority := 3
	var tracks: PackedStringArray = []
var music_zone: CaveMusicZone
var music_on := false
var player: Node3D

static func attach(w: Node3D) -> GHCaveFoliage:
	var m: Node3D = w.main
	if m.has_node("CaveFoliage"): return m.get_node("CaveFoliage")
	var f := GHCaveFoliage.new(); f.name = "CaveFoliage"; f.world = w
	m.add_child(f)
	f._build()
	return f

static func unlocked() -> bool: return GHLiefStand.flag(FLAG_PATH)

## The telescope saw the cave: REQ telescope_saw_selkie_cave -> UNLOCK selkie_cave_path.
static func telescope_saw() -> void:
	GHLiefStand.set_flag(FLAG_SAW)
	check_unlock()

static func check_unlock() -> bool:
	if GHLiefStand.flag(FLAG_SAW): GHLiefStand.set_flag(FLAG_PATH)
	return unlocked()

static func face_z(x: float) -> float:
	return FACE_Z if x > -14.6 else lerpf(44.75, 46.65, clampf((x + 20.0) / 2.5, 0.0, 1.0))

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.95
	return m

## The cave dark: unshaded + unfogged so the harbour haze doesn't lift it to mid-grey (a value step, not a colour).
func _deep() -> StandardMaterial3D:
	var m := _mat(Color("#141210")); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.disable_fog = true
	return m

func _bush(parent: Node3D, at: Vector3, r: float, h: float, ci: int) -> MeshInstance3D:
	var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 7; sm.rings = 3
	var mi := MeshInstance3D.new(); mi.mesh = sm; mi.material_override = _mats[ci % _mats.size()]
	mi.scale = Vector3(r, h, r * 0.85); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); mi.position = at + Vector3(0, h * 0.8, 0)
	return mi

func _tree(at: Vector3, s: float) -> void:
	var t := Node3D.new(); t.name = "Tree"; bushes.add_child(t); t.position = at
	var tr := CylinderMesh.new(); tr.top_radius = 0.07 * s; tr.bottom_radius = 0.11 * s; tr.height = 1.6 * s; tr.radial_segments = 5
	var tm := MeshInstance3D.new(); tm.mesh = tr; tm.material_override = _mat(Color("#2b241e")); tm.position.y = 0.8 * s; t.add_child(tm)
	for k in 2:
		var c := CylinderMesh.new(); c.top_radius = 0.0; c.bottom_radius = (0.9 - k * 0.3) * s; c.height = 1.3 * s; c.radial_segments = 6
		var cm := MeshInstance3D.new(); cm.mesh = c; cm.material_override = _mats[k]; cm.position.y = (1.6 + k * 0.7) * s; t.add_child(cm)

func _ground_ok(sp: PhysicsDirectSpaceState3D, x: float, z: float) -> bool:
	# skip anywhere a stair collider sits low over the ground
	var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 3.0, z), Vector3(x, -2.0, z)))
	return h.is_empty() or h.position.y < 0.3

func _build() -> void:
	for c in COLS: _mats.append(_mat(c))
	bushes = Node3D.new(); bushes.name = "Bushes"; add_child(bushes)
	var sp := world.get_world_3d().direct_space_state if world.is_inside_tree() else null
	var rng := RandomNumberGenerator.new(); rng.seed = 2210
	var x := X_RANGE.x
	var i := 0
	while x <= X_RANGE.y:
		var fz := face_z(x)
		var under := x > STAIR_X.x and x < STAIR_X.y
		for row in 2:
			var z := fz - 0.55 - row * 0.9 - rng.randf() * 0.25
			if under and z < 46.0: continue                       # keep the stair foot / climb line clear
			if absf(x - CAVE_POS.x) < 1.1 and row == 0: continue  # the plug bush covers this slot
			if sp and not _ground_ok(sp, x, z): continue
			var r := rng.randf_range(0.55, 0.9)
			var h := rng.randf_range(0.55, 0.85) if under else rng.randf_range(0.6, 1.05)
			_bush(bushes, Vector3(x, 0.0, z), r, h, i); i += 1
		x += rng.randf_range(0.7, 1.0)
	for tp in [Vector3(-18.6, 0, 44.6), Vector3(-16.4, 0, 45.6), Vector3(-5.2, 0, 46.3), Vector3(-15.1, 0, 46.5)]:
		_tree(tp, 1.0 + rng.randf() * 0.25)
	# plug: before the unlock, solid bushes right over the mouth (no gap, nothing to read)
	plug = Node3D.new(); plug.name = "CavePlug"; add_child(plug)
	_bush(plug, CAVE_POS + Vector3(-0.45, 0, -0.55), 0.85, 0.8, 1)
	_bush(plug, CAVE_POS + Vector3(0.5, 0, -0.6), 0.8, 0.75, 2)
	_bush(plug, CAVE_POS + Vector3(0.0, 0, -1.25), 0.75, 0.6, 0)
	# the cave mouth: dark recess at the wall foot + a shadowed hollow in front (readable from above)
	mouth = Node3D.new(); mouth.name = "CaveMouth"; add_child(mouth); mouth.position = CAVE_POS
	var dark := _mat(Color("#0c0b0a"))
	var hole := BoxMesh.new(); hole.size = Vector3(1.3, 1.15, 0.12)
	var hm := MeshInstance3D.new(); hm.name = "Hole"; hm.mesh = hole; hm.material_override = _deep(); hm.position = Vector3(0, 0.575, -0.02); mouth.add_child(hm)
	var hol := BoxMesh.new(); hol.size = Vector3(1.5, 0.02, 0.9)
	var hl := MeshInstance3D.new(); hl.mesh = hol; hl.material_override = _mat(Color("#191612")); hl.position = Vector3(0, 0.02, -0.45); mouth.add_child(hl)
	var lip := BoxMesh.new(); lip.size = Vector3(1.6, 0.18, 0.2)
	var lm := MeshInstance3D.new(); lm.mesh = lip; lm.material_override = _mat(Color("#3d3a36")); lm.position = Vector3(0, 1.2, -0.08); mouth.add_child(lm)
	# readability (CEC 22 Oct): a weathered pale-stone surround + worn sill frame the dark opening, so the mouth
	# reads by gentle value contrast through the telescope (murky greys, no colour accents, no light)
	var stone := _mat(Color("#77716a")); var stone2 := _mat(Color("#5a564e"))
	for sx in [-1.0, 1.0]:
		var jb := BoxMesh.new(); jb.size = Vector3(0.24, 1.25, 0.26)
		var jm := MeshInstance3D.new(); jm.name = "Jamb"; jm.mesh = jb; jm.material_override = stone if sx < 0 else stone2
		jm.position = Vector3(sx * 0.78, 0.62, 0.0); jm.rotation_degrees.z = -sx * 4.0; mouth.add_child(jm)
	var ab := BoxMesh.new(); ab.size = Vector3(1.85, 0.22, 0.28)
	var am := MeshInstance3D.new(); am.name = "Arch"; am.mesh = ab; am.material_override = stone; am.position = Vector3(0, 1.32, 0.0); mouth.add_child(am)
	# from the rail above the mouth's face can't be seen, so it reads on the ground: a deep shadow pool under the
	# overhang ringed by a half-circle of pale weathered stones (gentle value step, no colour accent)
	var pool := CylinderMesh.new(); pool.top_radius = 0.95; pool.bottom_radius = 0.95; pool.height = 0.02; pool.radial_segments = 14
	var pmm := MeshInstance3D.new(); pmm.name = "ShadowPool"; pmm.mesh = pool; pmm.material_override = _deep()
	pmm.scale = Vector3(1.0, 1.0, 0.7); pmm.position = Vector3(0, 0.035, -0.35); mouth.add_child(pmm)
	var rock := SphereMesh.new(); rock.radius = 0.2; rock.height = 0.26; rock.radial_segments = 6; rock.rings = 2
	for k in 9:
		var ang := PI * (0.06 + 0.88 * k / 8.0)
		var rm := MeshInstance3D.new(); rm.name = "RingStone"; rm.mesh = rock; rm.material_override = stone if k % 2 else stone2
		rm.position = Vector3(cos(ang) * 1.15, 0.07, -sin(ang) * 0.95 - 0.05); rm.scale = Vector3.ONE * (0.85 + 0.3 * float(k % 3) / 2.0)
		mouth.add_child(rm)
	# the path: trodden earth through the parted bushes, with flanking low shrubs
	path = Node3D.new(); path.name = "CavePath"; add_child(path); path.position = CAVE_POS
	var pm := BoxMesh.new(); pm.size = Vector3(0.75, 0.02, 2.6)
	var pmi := MeshInstance3D.new(); pmi.mesh = pm; pmi.material_override = _mat(Color("#5a4e40")); pmi.position = Vector3(0.15, 0.015, -1.9); path.add_child(pmi)
	_bush(path, Vector3(-1.55, 0, -1.45), 0.6, 0.65, 3)
	_bush(path, Vector3(1.65, 0, -1.5), 0.6, 0.6, 1)
	# CEC 2026-11-05 yellow marks on selkie_cave telescope still: denser bushes
	# along path flanks (left post, right of path by stairs, top gap by mouth).
	# Keep center path open so the parted-bushes beat still reads.
	for b in [
		# left flank / post
		[Vector3(-1.35, 0, -0.85), 0.55, 0.7, 0],
		[Vector3(-1.85, 0, -1.9), 0.65, 0.75, 2],
		[Vector3(-1.5, 0, -2.55), 0.5, 0.55, 1],
		# right flank / stair foot (largest yellow mark)
		[Vector3(1.45, 0, -0.7), 0.7, 0.85, 3],
		[Vector3(1.95, 0, -1.35), 0.75, 0.9, 0],
		[Vector3(1.7, 0, -2.15), 0.65, 0.8, 2],
		[Vector3(2.15, 0, -2.7), 0.55, 0.7, 1],
		[Vector3(1.25, 0, -3.1), 0.5, 0.6, 3],
		# top-center strip above the path toward the mouth
		[Vector3(-0.85, 0, -0.35), 0.55, 0.65, 2],
		[Vector3(0.95, 0, -0.4), 0.55, 0.7, 1],
		[Vector3(-0.35, 0, -0.15), 0.45, 0.5, 0],
	]:
		_bush(path, b[0], b[1], b[2], b[3])
	# ground hotspot (live only once unlocked)
	hook = GHHotspot.new()
	hook.setup("Gap in the bushes", Vector3.ZERO, Vector3(1.4, 1.3, 1.6), LOOK_GAP, "", true)
	hook.name = "Hook_selkie_cave"
	hook.collision_mask = 0; hook.monitoring = false
	add_child(hook); hook.global_position = CAVE_POS + Vector3(0, 0.65, -0.8)
	hook.walk_to = CAVE_POS + Vector3(0, 0, -2.6)
	hook.set_meta("npc_id", "selkie_cave"); hook.set_meta("npc_kind", "selkie_cave"); hook.set_meta("talkable", false)
	music_zone = CaveMusicZone.new(); music_zone.name = "MusicZone_selkie_cave"
	music_zone.zone_name = MUSIC_ZONE; music_zone.music_priority = MUSIC_PRIORITY
	add_child(music_zone)
	refresh()

func clickable() -> bool: return hook.visible and hook.collision_layer != 0 and hook.monitorable

## Visible state: cave + path for the telescope view or once unlocked; the ground hotspot only once unlocked.
func refresh() -> void:
	var u := unlocked()
	var show := u or lens_reveal
	mouth.visible = show; path.visible = show; plug.visible = not show
	hook.visible = u; hook.monitorable = u; hook.input_ray_pickable = u
	hook.collision_layer = (1 << (world.HOTSPOT_LAYER - 1)) if u else 0
	_shown = 1 if show else 0

func set_lens_reveal(on: bool) -> void:
	lens_reveal = on; refresh()

func _process(_dt: float) -> void:
	var want := 1 if (unlocked() or lens_reveal) else 0
	if want != _shown or hook.visible != unlocked(): refresh()
	sync_music()

func _player() -> Node3D:
	if player != null and is_instance_valid(player): return player
	var t := get_tree() if is_inside_tree() else null
	return t.get_first_node_in_group("player") as Node3D if t else null

## Pure gate: the Selkie cave band track may play only once the path is unlocked and the player is near the mouth.
static func music_wanted(is_unlocked: bool, pos: Vector3) -> bool:
	return is_unlocked and Vector2(pos.x - CAVE_POS.x, pos.z - CAVE_POS.z).length() <= MUSIC_RADIUS

func sync_music() -> void:
	var p := _player()
	var want := p != null and music_wanted(unlocked(), p.global_position)
	if want == music_on: return
	music_on = want
	var ha := get_tree().root.get_node_or_null("HarbourAudio") if is_inside_tree() else null
	if ha == null: return
	if want: ha.zone_entered(music_zone)
	else: ha.zone_exited(music_zone)

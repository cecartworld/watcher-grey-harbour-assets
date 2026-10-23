class_name GHTroupeCamp
extends Node3D
## CEC 22 Oct ("I love it! Build more forest behind the stage coach ... a spot for a fire pit, a small stage so their
## band can play on it"): static dressing around Doctor Fennimore's Travelling Tin-Pan Troupe coach (GHPropDressing
## troupe_stagecoach at (51, 25)). NON-DESTRUCTIVE, made in-house from primitives (no external assets):
##  - Forest: pines + undergrowth on the cliff-top shelf behind (landward of) the coach, plus a wall-foot thicket that
##    carries GHCliffFoliage's bush line on past x 49 along the rest of the wall. One MultiMesh per shape, NO shadows,
##    NO colliders (the cliff collider already stops walking).
##  - Fire pit: stone ring, crossed logs, embers + one soft flickering OmniLight (no shadow) - the warm focal accent.
##    Three log seats round it. One low collider on the ring only.
##  - Band stage: low plank platform with a back rail, facing the fire. One box collider. No NPCs, hotspots, flags.
## Every spot is validated at build: dry GH_COL_Land floor, clear of other colliders, the coach, porch/pier, booths.
const COACH := Vector3(51.0, 0.0, 25.0)
const FIRE := Vector2(45.8, 28.0)
const STAGE := Vector2(43.6, 32.2)
const STAGE_SIZE := Vector3(3.2, 0.32, 2.0)
const STAGE_ROT := 12.0                       # deg about Y: front faces the fire pit (seaward-ish)
const SEATS := [[1.65, 200.0], [1.7, 300.0], [1.6, 30.0]]   # [radius, angle deg from +x] (stage side left open)
const FOREST_X := Vector2(46.0, 66.0)
const FOREST_DEPTH := 13.0                    # metres back from the cliff edge
const KEEP := [[Vector2(49.6, 17.0), 2.2], [Vector2(51.0, 22.6), 2.6], [Vector2(39.5, 25.5), 2.0], [Vector2(38.4, 30.9), 1.6]]
# murky grey / brown / blue (COLOR_THEORY_GUIDE); fire is the only warm, saturated note
const PINE := [Color("#26302b"), Color("#2b332e"), Color("#232b2a"), Color("#2e3430"), Color("#28302f")]
const UNDER := [Color("#2c3226"), Color("#33362a"), Color("#282e29"), Color("#38382c")]
const BARK := Color("#2b241e")
const STONE := [Color("#4a4d50"), Color("#3f4347"), Color("#55575a")]
const WOOD := Color("#4a3b2e")
const WOOD_DARK := Color("#3a2f26")
const EMBER := Color("#d8742c")

var world: Node3D
var trees: Array = []        # Vector3 bases
var bushes: Array = []
var fire_pos := Vector3.ZERO
var stage_pos := Vector3.ZERO
var seats: Array = []
var light: OmniLight3D
var colliders := 0
var _t := 0.0
var _rng := RandomNumberGenerator.new()

static func attach(w: Node3D) -> GHTroupeCamp:
	var m: Node3D = w.main
	if m.has_node("TroupeCamp"): return m.get_node("TroupeCamp")
	var c := GHTroupeCamp.new(); c.name = "TroupeCamp"; c.world = w
	m.add_child(c)
	c._build()
	return c

func _sp() -> PhysicsDirectSpaceState3D: return world.get_world_3d().direct_space_state

func _ground(x: float, z: float) -> Dictionary:
	return _sp().intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -8, z)))

## open land: floor is GH_COL_Land and a sphere of radius r above it touches nothing else
func clear_at(p: Vector3, r: float) -> bool:
	for k in KEEP:
		if Vector2(p.x, p.z).distance_to(k[0]) < k[1] + r: return false
	var sh := SphereShape3D.new(); sh.radius = r
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh; q.collide_with_areas = true
	q.transform = Transform3D(Basis(), p + Vector3(0, r + 0.3, 0))
	for c in _sp().intersect_shape(q, 16):
		if c.collider and String(c.collider.name) != "GH_COL_Land": return false
	return true

func _build() -> void:
	_rng.seed = 5125
	_forest()
	_fire()
	_stage()
	set_process(true)

func _forest() -> void:
	var noise := FastNoiseLite.new(); noise.seed = 31; noise.frequency = 0.15
	var x := FOREST_X.x
	while x <= FOREST_X.y:
		# cliff edge: first z (landward) where the floor jumps to the shelf (~y 13)
		var edge := NAN
		var z := 14.0
		while z < 52.0:
			var g := _ground(x, z)
			if g and String(g.collider.name) == "GH_COL_Land" and g.position.y > 11.0: edge = z; break
			z += 0.5
		if not is_nan(edge):
			# cliff-top pines, denser toward the back
			var d := 1.2
			while d < FOREST_DEPTH:
				var px := x + _rng.randf_range(-0.9, 0.9); var pz := edge + d + _rng.randf_range(-0.5, 0.5)
				var g2 := _ground(px, pz)
				if g2 and String(g2.collider.name) == "GH_COL_Land" and g2.position.y > 11.0:
					var p: Vector3 = g2.position
					if noise.get_noise_2d(px, pz) > -0.35 and clear_at(p, 0.5): trees.append(p)
					elif clear_at(p, 0.4): bushes.append(p)
				d += _rng.randf_range(1.6, 2.6)
			# wall-foot thicket (beach side) where GHCliffFoliage's line ends (x > 49)
			if x > 49.0:
				for off in [1.2, 2.2, 3.2]:
					var fz: float = edge - off - _rng.randf_range(0.0, 0.4)
					var g3 := _ground(x, fz)
					if g3 and String(g3.collider.name) == "GH_COL_Land" and g3.position.y > -1.2 and g3.position.y < 2.5:
						var fp: Vector3 = g3.position
						if clear_at(fp, 0.45):
							if off > 2.0 or _rng.randf() < 0.6: bushes.append(fp)
							else: trees.append(fp)
		x += _rng.randf_range(1.3, 1.9)
	var cone := CylinderMesh.new(); cone.top_radius = 0.0; cone.bottom_radius = 1.0; cone.height = 1.6; cone.radial_segments = 6; cone.rings = 1
	var trunk := CylinderMesh.new(); trunk.top_radius = 0.07; trunk.bottom_radius = 0.13; trunk.height = 1.0; trunk.radial_segments = 5; trunk.rings = 1
	var sph := SphereMesh.new(); sph.radius = 1.0; sph.height = 2.0; sph.radial_segments = 7; sph.rings = 3
	var crowns := _mm("PinesMM", cone, trees.size() * 3)
	var trunks := _mm("TrunksMM", trunk, trees.size())
	for i in trees.size():
		var p: Vector3 = trees[i]; var s := _rng.randf_range(1.1, 1.9)
		trunks.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s * 1.6, s)), p + Vector3(0, 0.8 * s, 0)))
		trunks.multimesh.set_instance_color(i, BARK)
		for k in 3:
			var ks := s * (0.9 - k * 0.24)
			crowns.multimesh.set_instance_transform(i * 3 + k, Transform3D(Basis().scaled(Vector3(ks, ks, ks)).rotated(Vector3.UP, i * 0.9 + k), p + Vector3(0, (1.9 + k * 0.95) * s, 0)))
			crowns.multimesh.set_instance_color(i * 3 + k, PINE[(i + k) % PINE.size()])
	var under := _mm("UndergrowthMM", sph, bushes.size())
	for i in bushes.size():
		var r := _rng.randf_range(0.5, 0.9); var h := _rng.randf_range(0.45, 0.8)
		under.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(r, h, r * 0.85)).rotated(Vector3.UP, i * 1.3), bushes[i] + Vector3(0, h * 0.7, 0)))
		under.multimesh.set_instance_color(i, UNDER[i % UNDER.size()])

func _fire() -> void:
	var g := _ground(FIRE.x, FIRE.y)
	fire_pos = g.position if g else Vector3(FIRE.x, -0.8, FIRE.y)
	var stone := SphereMesh.new(); stone.radius = 1.0; stone.height = 2.0; stone.radial_segments = 6; stone.rings = 3
	var ring := _mm("FireStonesMM", stone, 10)
	for i in 10:
		var a := TAU * i / 10.0 + _rng.randf_range(-0.1, 0.1)
		var s := _rng.randf_range(0.16, 0.22)
		ring.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s * 1.2, s * 0.8, s)).rotated(Vector3.UP, a), fire_pos + Vector3(cos(a) * 0.62, s * 0.5, sin(a) * 0.62)))
		ring.multimesh.set_instance_color(i, STONE[i % STONE.size()])
	var log := CylinderMesh.new(); log.top_radius = 0.07; log.bottom_radius = 0.08; log.height = 0.8; log.radial_segments = 6; log.rings = 1
	var logs := _mm("FireLogsMM", log, 4)
	for i in 4:
		var b := Basis().rotated(Vector3.FORWARD, deg_to_rad(68.0)).rotated(Vector3.UP, i * PI / 2.0 + 0.3)
		logs.multimesh.set_instance_transform(i, Transform3D(b, fire_pos + Vector3(0, 0.18, 0)))
		logs.multimesh.set_instance_color(i, WOOD_DARK)
	var ember := SphereMesh.new(); ember.radius = 0.28; ember.height = 0.2; ember.radial_segments = 8; ember.rings = 2
	var em := MeshInstance3D.new(); em.name = "Embers"; em.mesh = ember; em.position = fire_pos + Vector3(0, 0.06, 0)
	var emat := StandardMaterial3D.new(); emat.albedo_color = EMBER; emat.emission_enabled = true; emat.emission = EMBER; emat.emission_energy_multiplier = 1.6
	em.material_override = emat; em.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	em.add_to_group(GHPropDressing.NO_HATCH_GROUP)   # light source: keep it un-inked
	add_child(em)
	light = OmniLight3D.new(); light.name = "FireLight"; light.light_color = Color("#e08a45")
	light.light_energy = 1.4; light.omni_range = 6.0; light.omni_attenuation = 1.6; light.shadow_enabled = false
	light.position = fire_pos + Vector3(0, 0.55, 0)
	add_child(light)
	_box_col("FirePitCol", fire_pos + Vector3(0, 0.15, 0), Vector3(1.4, 0.3, 1.4), 0.0)
	# log seats
	var seat := CylinderMesh.new(); seat.top_radius = 0.17; seat.bottom_radius = 0.19; seat.height = 1.2; seat.radial_segments = 7; seat.rings = 1
	var pos := []
	for sd in SEATS:
		var a := deg_to_rad(sd[1]); var p := fire_pos + Vector3(cos(a) * sd[0], 0, sin(a) * sd[0])
		var gs := _ground(p.x, p.z)
		if gs and clear_at(gs.position, 0.3): pos.append([gs.position, a])
	var sm := _mm("LogSeatsMM", seat, pos.size())
	for i in pos.size():
		var b := Basis().rotated(Vector3.FORWARD, PI / 2.0).rotated(Vector3.UP, -pos[i][1] + PI / 2.0)
		sm.multimesh.set_instance_transform(i, Transform3D(b, pos[i][0] + Vector3(0, 0.17, 0)))
		sm.multimesh.set_instance_color(i, WOOD)
		seats.append(pos[i][0])

func _stage() -> void:
	var g := _ground(STAGE.x, STAGE.y)
	stage_pos = g.position if g else Vector3(STAGE.x, -0.3, STAGE.y)
	var rot := deg_to_rad(STAGE_ROT)
	var bas := Basis().rotated(Vector3.UP, rot)
	var plank := BoxMesh.new(); plank.size = Vector3(STAGE_SIZE.x, 0.06, STAGE_SIZE.z / 8.0 - 0.02)
	var planks := _mm("StagePlanksMM", plank, 8)
	for i in 8:
		var lz := -STAGE_SIZE.z / 2.0 + (i + 0.5) * STAGE_SIZE.z / 8.0
		planks.multimesh.set_instance_transform(i, Transform3D(bas, stage_pos + bas * Vector3(_rng.randf_range(-0.04, 0.04), STAGE_SIZE.y, lz)))
		planks.multimesh.set_instance_color(i, WOOD if i % 3 else WOOD_DARK)
	var post := BoxMesh.new(); post.size = Vector3(0.14, 1.0, 0.14)
	var posts := _mm("StagePostsMM", post, 9)
	var corners := [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1), Vector3(0, 0, -1), Vector3(0, 0, 1)]
	for i in corners.size():   # short legs under the deck
		var c: Vector3 = corners[i] * Vector3(STAGE_SIZE.x / 2.0 - 0.1, 0, STAGE_SIZE.z / 2.0 - 0.1)
		posts.multimesh.set_instance_transform(i, Transform3D(bas.scaled(Vector3(1, STAGE_SIZE.y, 1)), stage_pos + bas * (c + Vector3(0, STAGE_SIZE.y / 2.0, 0))))
		posts.multimesh.set_instance_color(i, WOOD_DARK)
	for i in 3:   # back-rail posts on the landward edge
		var c := Vector3((i - 1) * (STAGE_SIZE.x / 2.0 - 0.1), STAGE_SIZE.y + 0.5, STAGE_SIZE.z / 2.0 - 0.08)
		posts.multimesh.set_instance_transform(6 + i, Transform3D(bas, stage_pos + bas * c))
		posts.multimesh.set_instance_color(6 + i, WOOD_DARK)
	var rail := BoxMesh.new(); rail.size = Vector3(STAGE_SIZE.x, 0.08, 0.08)
	var rails := _mm("StageRailMM", rail, 2)
	for i in 2:
		rails.multimesh.set_instance_transform(i, Transform3D(bas, stage_pos + bas * Vector3(0, STAGE_SIZE.y + 0.55 + i * 0.4, STAGE_SIZE.z / 2.0 - 0.08)))
		rails.multimesh.set_instance_color(i, WOOD)
	_box_col("StageCol", stage_pos + Vector3(0, STAGE_SIZE.y / 2.0, 0), STAGE_SIZE + Vector3(0, 0.06, 0), rot)

func _box_col(nm: String, at: Vector3, size: Vector3, rot: float) -> void:
	var body := StaticBody3D.new(); body.name = nm
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = size; cs.shape = sh
	body.transform = Transform3D(Basis().rotated(Vector3.UP, rot), at)
	body.add_child(cs); add_child(body); colliders += 1

func _mm(nm: String, mesh: Mesh, count: int) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new(); mmi.name = nm
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = mesh
	mm.instance_count = count; mmi.multimesh = mm
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 1.0; mat.metallic_specular = 0.1
	mmi.material_override = mat; mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 80.0
	add_child(mmi)
	return mmi

## soft, cheap flicker: two slow sines + a little noise on energy only
func _process(dt: float) -> void:
	if light == null: return
	_t += dt
	light.light_energy = 1.4 + 0.18 * sin(_t * 7.1) + 0.12 * sin(_t * 12.7 + 1.3) + _rng.randf_range(-0.05, 0.05)

func instance_count() -> int:
	var n := 0
	for m in find_children("*", "MultiMeshInstance3D", true, false): n += m.multimesh.instance_count
	return n

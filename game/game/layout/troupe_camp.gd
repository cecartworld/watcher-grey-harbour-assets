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
## CEC 2 Nov (t288u "switch out the new stage for the one we used to have by the stagecoach"): the in-house plank
## stage is OFF; the Polyfork band stage (GHPolyforkDressing "band_stage") now stands on STAGE / STAGE_ROT. Set true to restore.
const OLD_STAGE_ENABLED := false
const STAGE_ROT := 12.0                       # deg about Y: front faces the fire pit (seaward-ish)
const SEATS := [[1.65, 200.0], [1.7, 300.0], [1.6, 30.0]]   # [radius, angle deg from +x] (stage side left open)
## CEC 2 Nov t196u: "Please erase this" (the 200 deg log seat: its ground ray lands on the beach boulder, so it floated at y ~0.86
## behind the stage's right end in the walk-up view). Skipped by this flag; SEATS and the other two seats unchanged.
const HIDDEN_SEAT_ANGLES_ENABLED := true
const HIDDEN_SEAT_ANGLES := [200.0]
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
## CEC 23 Oct: "put more forest between the stagecoach and Vane's shack. We don't want them realizing they're neighbours
## until that moment the magic happens." A dense pine + undergrowth screen across the beach between the camp (x > 43)
## and Vane's red stilt shack (x ~15). It runs from the dry sand (z SCREEN_Z.x) up to the cliff foot, leaving the wet
## shoreline strip below SCREEN_Z.x open as the walkable beach route, and the cliff-path foot (SCREEN_KEEP) clear.
## CEC 23 Oct ("I like that idea"): the screen is now SOLID (one StaticBody of merged box strips over the band, leaving
## the cliff-path foot, the telephone booth pocket and a lane in from Vane's side to the Bureau of Sand open), and the
## shoreline route is a DOGLEG: two staggered scrub wings run seaward from the screen - wing A (shack side) from the
## screen down to z WING_A.z, wing B (camp side) from the water's edge up to z WING_B.w - so the walk goes round A at
## the tide line, north up a short corridor, then east through the gap past the booth. No straight sightline survives.
const WING_A := Vector4(34.4, 36.4, 15.0, 25.8)     # x0, x1, z0, z1 (the beach boulder at x 38-40.5, z 17 narrows the corridor)
const WING_B := Vector4(39.6, 41.6, 5.5, 20.6)
const BUREAU_LANE := Vector4(35.0, 40.3, 29.6, 32.2) # walk-in lane to the Bureau of Sand from the shack side
const COL_Y := Vector2(-2.5, 3.6)
const FOLIAGE_COL_GROUP := "gh_foliage_col"   # solid-foliage blockers: dressing clearance checks treat them as planting, not props
const SCREEN_X := Vector2(36.0, 41.6)
const SCREEN_Z := Vector2(25.8, 44.5)
const SCREEN_KEEP := [[Vector2(35.5, 46.5), 2.6]]   # foot of the cliff path ramp (x 34-38, z 44-48)
const SCREEN_STEP := 0.8
## CEC 2 Nov t290u: "Please take out the tree I highlighted in yellow so the stage fits better." One screen pine (crown + its low
## skirt bush) is skipped at these ground spots; every other screen tree, the ScreenCol boxes and the code are unchanged.
const REMOVED_SCREEN_TREES_ENABLED := true
## CEC 2 Nov t292u: "Yes hide that other tree that is currently encroaching on the stage." -> second entry (v2 index 59, s 1.82).
## CEC 2 Nov t293s1360: "yes hide tree 60 too" -> third entry (v2 index 60, s 1.92, overhung the stage's right end).
const REMOVED_SCREEN_TREES := [Vector2(41.45, 29.67), Vector2(41.10, 30.58), Vector2(41.03, 32.37)]   # [0] v2 #58 (t290u yellow tree); [1] #59 t292u; [2] #60 t293s1360
var screen_trees: Array = []    # [Vector3 base, scale]
var screen_bushes: Array = []   # [Vector3 base, radius, height]

var world: Node3D
var trees: Array = []        # Vector3 bases
var bushes: Array = []
var fire_pos := Vector3.ZERO
var stage_pos := Vector3.ZERO
var seats: Array = []
var light: OmniLight3D
var colliders := 0
var screen_col: StaticBody3D
var screen_col_boxes := 0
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
	_screen()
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

func _screen() -> void:
	var srng := RandomNumberGenerator.new(); srng.seed = 2310
	var x := SCREEN_X.x
	var row := 0
	while x <= SCREEN_X.y:
		var z := SCREEN_Z.x + (0.45 if row % 2 else 0.0)
		while z <= SCREEN_Z.y:
			var px := x + srng.randf_range(-0.3, 0.3); var pz := z + srng.randf_range(-0.25, 0.25)
			var skip := false
			for k in SCREEN_KEEP:
				if Vector2(px, pz).distance_to(k[0]) < k[1]: skip = true
			var g := _ground(px, pz)
			if not skip and g and String(g.collider.name) == "GH_COL_Land" and g.position.y > -1.2 and g.position.y < 1.5:
				var p: Vector3 = g.position
				var removed := REMOVED_SCREEN_TREES_ENABLED and REMOVED_SCREEN_TREES.any(func(r): return Vector2(p.x, p.z).distance_to(r) < 0.15)
				if removed and (row + int(z * 2.0)) % 3 != 0 and clear_at(p, 0.45):   # CEC t290u: yellow-highlighted tree taken out
					for rr in [[1.5, 2.1], [-0.4, 0.4], [0.7, 0.95], [0.75, 1.05]]: srng.randf_range(rr[0], rr[1])   # same RNG draws, so no other tree moves
				elif (row + int(z * 2.0)) % 3 != 0 and clear_at(p, 0.45):
					screen_trees.append([p, srng.randf_range(1.5, 2.1)])
					screen_bushes.append([p + Vector3(srng.randf_range(-0.4, 0.4), 0, 0.4), srng.randf_range(0.7, 0.95), srng.randf_range(0.75, 1.05)])   # low skirt
				elif clear_at(p, 0.35): screen_bushes.append([p, srng.randf_range(0.8, 1.15), srng.randf_range(0.9, 1.35)])
			z += SCREEN_STEP
		x += SCREEN_STEP * 1.1; row += 1
	for wing in [WING_A, WING_B]:   # seaward scrub wings (wet sand allowed; skip solid props)
		var wx: float = wing.x; var r2 := 0
		while wx <= wing.y:
			var wz: float = wing.z + (0.4 if r2 % 2 else 0.0)
			while wz <= wing.w:
				var g := _ground(wx + srng.randf_range(-0.2, 0.2), wz + srng.randf_range(-0.2, 0.2))
				if g and String(g.collider.name) == "GH_COL_Land":
					var p: Vector3 = g.position
					if (r2 + int(wz * 1.25)) % 3 != 0:
						screen_trees.append([p, srng.randf_range(1.4, 1.9)])
					screen_bushes.append([p + Vector3(srng.randf_range(-0.3, 0.3), 0, srng.randf_range(-0.3, 0.3)), srng.randf_range(0.75, 1.0), srng.randf_range(0.9, 1.3)])
				wz += SCREEN_STEP
			wx += 0.9; r2 += 1
	_screen_colliders()
	var cone := CylinderMesh.new(); cone.top_radius = 0.0; cone.bottom_radius = 1.0; cone.height = 1.6; cone.radial_segments = 6; cone.rings = 1
	var trunk := CylinderMesh.new(); trunk.top_radius = 0.07; trunk.bottom_radius = 0.13; trunk.height = 1.0; trunk.radial_segments = 5; trunk.rings = 1
	var sph := SphereMesh.new(); sph.radius = 1.0; sph.height = 2.0; sph.radial_segments = 7; sph.rings = 3
	var crowns := _mm("ScreenPinesMM", cone, screen_trees.size() * 4)
	var trunks := _mm("ScreenTrunksMM", trunk, screen_trees.size())
	for i in screen_trees.size():
		var p: Vector3 = screen_trees[i][0]; var s: float = screen_trees[i][1]
		trunks.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s * 1.2, s)), p + Vector3(0, 0.6 * s, 0)))
		trunks.multimesh.set_instance_color(i, BARK)
		for k in 4:   # skirt starts low (~0.5 m) so the screen is solid at eye height
			var ks := s * (0.95 - k * 0.2)
			crowns.multimesh.set_instance_transform(i * 4 + k, Transform3D(Basis().scaled(Vector3(ks, ks, ks)).rotated(Vector3.UP, i * 0.7 + k), p + Vector3(0, (1.05 + k * 0.85) * s, 0)))
			crowns.multimesh.set_instance_color(i * 4 + k, PINE[(i + k * 2) % PINE.size()])
	var under := _mm("ScreenUndergrowthMM", sph, screen_bushes.size())
	for i in screen_bushes.size():
		var b: Array = screen_bushes[i]
		under.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(b[1], b[2], b[1] * 0.9)).rotated(Vector3.UP, i * 1.1), b[0] + Vector3(0, b[2] * 0.6, 0)))
		under.multimesh.set_instance_color(i, UNDER[i % UNDER.size()])

## solid screen: merged box strips per 0.8 m column over the band + both wings, one StaticBody (cheap on phones)
func _cell_open(x: float, z: float) -> bool:
	var q := Vector2(x, z)
	if q.distance_to(SCREEN_KEEP[0][0]) < SCREEN_KEEP[0][1] + 0.5: return true          # cliff-path foot
	if q.distance_to(Vector2(39.5, 25.5)) < 2.0 and z < 27.6: return true                # telephone booth pocket
	if q.distance_to(Vector2(38.9, 30.8)) < 1.5: return true                             # Bureau of Sand
	if x >= BUREAU_LANE.x and x < BUREAU_LANE.y and z >= BUREAU_LANE.z and z < BUREAU_LANE.w: return true
	return false

func _cell_solid(x: float, z: float) -> bool:
	if x >= SCREEN_X.x and x < SCREEN_X.y + 0.01 and z >= SCREEN_Z.x and z < SCREEN_Z.y: return not _cell_open(x, z)
	for wg in [WING_A, WING_B]:
		if x >= wg.x and x < wg.y and z >= wg.z and z < wg.w: return true
	return false

func _screen_colliders() -> void:
	screen_col = StaticBody3D.new(); screen_col.name = "ScreenCol"; screen_col.add_to_group(FOLIAGE_COL_GROUP)
	add_child(screen_col); colliders += 1
	const C := 0.4
	var x := WING_A.x
	while x < SCREEN_X.y:
		var z := WING_B.z; var run0 := INF
		while z <= SCREEN_Z.y + C:
			var solid := z < SCREEN_Z.y and _cell_solid(x + C / 2.0, z + C / 2.0)
			if solid and run0 == INF: run0 = z
			elif not solid and run0 != INF:
				var cs := CollisionShape3D.new(); var sh := BoxShape3D.new()
				sh.size = Vector3(C, COL_Y.y - COL_Y.x, z - run0); cs.shape = sh
				cs.position = Vector3(x + C / 2.0, (COL_Y.x + COL_Y.y) / 2.0, (run0 + z) / 2.0)
				screen_col.add_child(cs); screen_col_boxes += 1; run0 = INF
			z += C
		x += C

## approximate foliage volumes of the screen (for sightline checks): is world point q inside any screen crown/bush?
func screen_occludes(q: Vector3) -> bool:
	for t in screen_trees:
		var p: Vector3 = t[0]; var s: float = t[1]
		var h := q.y - p.y
		var bot := (1.05 - 0.8 * 0.95 * 0.5) * s
		var top := (1.05 + 3 * 0.85 + 0.8 * 0.35) * s
		if h < bot or h > top: continue
		var rr := 0.95 * s * clampf(1.0 - (h - bot) / (top - bot), 0.15, 1.0) * 0.85
		if Vector2(q.x - p.x, q.z - p.z).length() < rr: return true
	for b in screen_bushes:
		var c: Vector3 = b[0] + Vector3(0, b[2] * 0.6, 0)
		var d := Vector3((q.x - c.x) / b[1], (q.y - c.y) / b[2], (q.z - c.z) / (b[1] * 0.9))
		if d.length() < 0.9: return true
	return false

## metres of screen foliage a straight sightline from a to b passes through
func screen_depth(a: Vector3, b: Vector3, step := 0.1) -> float:
	var n := int(a.distance_to(b) / step); var d := 0.0
	for i in n:
		if screen_occludes(a.lerp(b, float(i) / n)): d += step
	return d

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
		if HIDDEN_SEAT_ANGLES_ENABLED and sd[1] in HIDDEN_SEAT_ANGLES: continue   # CEC t196u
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
	if not OLD_STAGE_ENABLED: return   # spot kept (stage_pos) for the Polyfork stage + camp tests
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

class_name GHLookoutForest
extends Node3D
## Cliff Lookout forest belt (CEC 2026-11-05 pt348u): dense pines on the landward horizon
## behind Vane (blue arc on wide shot). Player can reach the Lookout but cannot walk into the trees.
## Reuses phone-light MultiMesh pine pattern from GHTroupeCamp / GHCliffFoliage. Does NOT touch
## Eighth Channel stage. Archives foggy/grey palette.

const BELT_X := Vector2(-22.0, 16.0)
const BELT_Z := Vector2(53.8, 64.5)   # landward of Lookout apron; starts just behind Vane (CEC blue arc)
const STEP := 1.35
const KEEP := [  # leave Lookout usable: rail, telescope, stairs approach, shack path
	[Vector2(-9.0, 48.75), 4.5],   # coin telescope + rail
	[Vector2(-2.4, 52.7), 3.5],    # Lookout apron / Vane pitch
	[Vector2(-6.7, 51.8), 3.0],    # stair top
	[Vector2(-13.0, 45.0), 5.0],   # stairs approach
	[Vector2(15.0, 36.0), 8.0],    # red stilt shack cluster (R2.10a area — don't smother)
]
const COL_Y := Vector2(11.5, 16.5)
const FOLIAGE_COL_GROUP := "gh_foliage_col"

var world: Node3D
var trees: Array = []   # [Vector3 base, scale]
var bushes: Array = []
var barrier: StaticBody3D
var barrier_boxes := 0

static func attach(w: Node3D) -> GHLookoutForest:
	var m: Node3D = w.main
	if m.has_node("LookoutForest"): return m.get_node("LookoutForest")
	var f := GHLookoutForest.new()
	f.name = "LookoutForest"
	f.world = w
	m.add_child(f)
	f._build()
	return f

func _sp() -> PhysicsDirectSpaceState3D:
	return world.get_world_3d().direct_space_state

func _ground(x: float, z: float) -> Dictionary:
	return _sp().intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -8, z)))

func _kept(p: Vector3, r: float) -> bool:
	for k in KEEP:
		if Vector2(p.x, p.z).distance_to(k[0]) < float(k[1]) + r:
			return true
	return false

func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 34805  # stable layout
	var x := BELT_X.x
	while x <= BELT_X.y:
		var z := BELT_Z.x
		while z <= BELT_Z.y:
			var jitter := Vector2(rng.randf_range(-0.35, 0.35), rng.randf_range(-0.35, 0.35))
			var px := x + jitter.x
			var pz := z + jitter.y
			var hit := _ground(px, pz)
			if hit.is_empty():
				z += STEP
				continue
			var base: Vector3 = hit.position
			if String(hit.collider.name) != "GH_COL_Land":
				z += STEP
				continue
			if base.y < 11.0 or base.y > 14.8:
				z += STEP
				continue
			if _kept(base, 0.9):
				z += STEP
				continue
			# denser toward back of belt
			var depth := (z - BELT_Z.x) / maxf(0.1, BELT_Z.y - BELT_Z.x)
			var chance := 0.75 + 0.25 * depth
			if rng.randf() < chance:
				trees.append([base, rng.randf_range(2.1, 3.2)])  # taller so the belt reads on the horizon
			if rng.randf() < 0.7:
				bushes.append([base + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)),
					rng.randf_range(0.45, 0.85), rng.randf_range(0.5, 0.95)])
			z += STEP
		x += STEP
	_meshes()
	_barrier()
	print("[lookout_forest] trees=%d bushes=%d barrier_boxes=%d" % [trees.size(), bushes.size(), barrier_boxes])

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	m.vertex_color_use_as_albedo = true
	return m

func _mm(nm: String, mesh: Mesh, count: int) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = maxi(count, 1)
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi

func _meshes() -> void:
	# Foggy grey-green Archives pines (match cliff/troupe palette, muted)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.02
	cone.bottom_radius = 0.55
	cone.height = 2.2
	cone.radial_segments = 7
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.06
	trunk.bottom_radius = 0.1
	trunk.height = 1.1
	trunk.radial_segments = 6
	var bush := SphereMesh.new()
	bush.radius = 0.55
	bush.height = 0.9
	bush.radial_segments = 7
	bush.rings = 4
	var crowns := _mm("LookoutPinesMM", cone, maxi(trees.size(), 1))
	crowns.material_override = _mat(Color("#3d4a40"))
	var trunks := _mm("LookoutTrunksMM", trunk, maxi(trees.size(), 1))
	trunks.material_override = _mat(Color("#2a2218"))
	var bush_mm := _mm("LookoutBushMM", bush, maxi(bushes.size(), 1))
	bush_mm.material_override = _mat(Color("#334038"))
	var i := 0
	for t in trees:
		var base: Vector3 = t[0]
		var s: float = t[1]
		var xf := Transform3D(Basis.from_scale(Vector3(s * 0.85, s, s * 0.85)), base + Vector3(0, s * 1.05, 0))
		crowns.multimesh.set_instance_transform(i, xf)
		crowns.multimesh.set_instance_color(i, Color(0.85 + (i % 5) * 0.03, 0.9, 0.82, 1))
		var txf := Transform3D(Basis.from_scale(Vector3(s * 0.7, s * 0.7, s * 0.7)), base + Vector3(0, s * 0.35, 0))
		trunks.multimesh.set_instance_transform(i, txf)
		trunks.multimesh.set_instance_color(i, Color(1, 1, 1, 1))
		i += 1
	if trees.is_empty():
		crowns.multimesh.instance_count = 0
		trunks.multimesh.instance_count = 0
	i = 0
	for b in bushes:
		var base: Vector3 = b[0]
		var r: float = b[1]
		var h: float = b[2]
		var xf := Transform3D(Basis.from_scale(Vector3(r, h, r)), base + Vector3(0, h * 0.35, 0))
		bush_mm.multimesh.set_instance_transform(i, xf)
		bush_mm.multimesh.set_instance_color(i, Color(0.8, 0.88, 0.8, 1))
		i += 1
	if bushes.is_empty():
		bush_mm.multimesh.instance_count = 0

## Invisible continuous wall along the near edge of the belt — Lookout reachable, forest not enterable.
## Keep-outs apply to TREE planting only; the wall itself stays continuous so the player cannot slip through.
func _barrier() -> void:
	barrier = StaticBody3D.new()
	barrier.name = "LookoutForestBarrier"
	barrier.collision_layer = 1
	barrier.collision_mask = 0
	barrier.add_to_group(FOLIAGE_COL_GROUP)
	add_child(barrier)
	var z0 := BELT_Z.x - 0.15
	var x := BELT_X.x
	while x < BELT_X.y:
		var x1 := minf(x + 4.0, BELT_X.y)
		# Leave a walk gap only at the far east toward the stilt-shack shelf (not the Lookout apron).
		if x1 > 14.0 and x < 16.5:
			x = x1
			continue
		var mid := Vector3((x + x1) * 0.5, (COL_Y.x + COL_Y.y) * 0.5, z0)
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(maxf(1.0, x1 - x), COL_Y.y - COL_Y.x, 1.6)
		cs.shape = box
		barrier.add_child(cs)
		cs.global_position = mid
		barrier_boxes += 1
		x = x1

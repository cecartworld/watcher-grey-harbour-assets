class_name GHShoreRescue
extends Node3D
## P1.09 shoreline rescue spot on the east beach: layered driftwood, kelp, a rope coil,
## tidal stones, and the Beach Gull looping a sand-peck. Dressing only. The landscape
## mesh and its colliders are not moved.
## Sits just seaward of Amos Crane's tide-line walk (routes_v6 beach_bench, ~z 23.5).

const HINT := Vector3(42.6, -1.0, 22.0)
const GULL_SCENE := "res://assets/gulls/seagull_v6.glb"
const PECK_S := 1.5

var gull: Node3D
var _puffs: Array[MeshInstance3D] = []
var _t := 0.0

static func attach(main: Node3D) -> GHShoreRescue:
	var existing := main.get_node_or_null("ShoreRescue") as GHShoreRescue
	if existing: return existing
	var n := GHShoreRescue.new()
	n.name = "ShoreRescue"
	main.add_child(n)
	n.global_position = HINT
	n._build()
	n.call_deferred("_settle")
	return n

func _mat(c: Color, rough := 0.95) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = 0.0
	return m

func _mi(parent: Node3D, mesh: Mesh, pos: Vector3, rot: Vector3, c: Color, rough := 0.95) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c, rough)
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _box(parent: Node3D, size: Vector3, pos: Vector3, rot: Vector3, c: Color) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = size
	return _mi(parent, b, pos, rot, c)

func _log(parent: Node3D, length: float, radius: float, pos: Vector3, rot: Vector3, c: Color) -> MeshInstance3D:
	var cy := CylinderMesh.new()
	cy.top_radius = radius
	cy.bottom_radius = radius * 0.92
	cy.height = length
	cy.radial_segments = 6
	return _mi(parent, cy, pos, rot, c, 0.96)

func _build() -> void:
	var wood := Node3D.new(); wood.name = "Driftwood"; add_child(wood)
	# Three salt-grey logs, stacked so the pile reads as a layer, not a single stick.
	# Pile sits west of the gull so the bird can stand on open sand and peck beside it.
	_log(wood, 1.05, 0.06, Vector3(-0.55, 0.06, -0.05), Vector3(6, 24, 88), Color(0.40, 0.34, 0.28))
	_log(wood, 0.78, 0.045, Vector3(-0.28, 0.12, 0.08), Vector3(-8, 60, 86), Color(0.30, 0.26, 0.22))
	_log(wood, 0.55, 0.035, Vector3(-0.72, 0.14, 0.16), Vector3(14, -20, 80), Color(0.36, 0.31, 0.25))
	var kelp := Node3D.new(); kelp.name = "Kelp"; add_child(kelp)
	_box(kelp, Vector3(0.02, 0.008, 0.36), Vector3(-0.4, 0.14, 0.02), Vector3(28, 36, 64), Color(0.16, 0.26, 0.16))
	_box(kelp, Vector3(0.016, 0.006, 0.28), Vector3(-0.62, 0.16, 0.1), Vector3(-16, -28, 52), Color(0.12, 0.20, 0.14))
	_box(kelp, Vector3(0.018, 0.006, 0.22), Vector3(-0.22, 0.1, 0.14), Vector3(40, 10, -36), Color(0.18, 0.28, 0.16))
	var rope := TorusMesh.new()
	rope.inner_radius = 0.1
	rope.outer_radius = 0.145
	var coil := _mi(self, rope, Vector3(-0.15, 0.035, 0.42), Vector3(90, 20, 0), Color(0.34, 0.27, 0.18), 0.92)
	coil.name = "RopeCoil"
	var rope2 := TorusMesh.new()
	rope2.inner_radius = 0.06
	rope2.outer_radius = 0.09
	var coil2 := _mi(self, rope2, Vector3(-0.15, 0.06, 0.42), Vector3(88, 50, 6), Color(0.38, 0.32, 0.24), 0.9)
	coil2.name = "RopeCoilInner"
	var stones := Node3D.new(); stones.name = "TidalStones"; add_child(stones)
	var rng := RandomNumberGenerator.new(); rng.seed = 109
	for i in 6:
		var sp := SphereMesh.new()
		var r := 0.08 + float(i % 3) * 0.035
		sp.radius = r
		sp.height = r * 1.25
		sp.radial_segments = 5
		sp.rings = 3
		_mi(stones, sp, Vector3(-0.2 + float(i) * 0.22, r * 0.35, -0.55), Vector3(rng.randf_range(-12, 12), float(i) * 40.0, 0), Color(0.32, 0.31, 0.29).lerp(Color(0.24, 0.23, 0.22), float(i) / 6.0), 0.78)
	_build_gull()

func _build_gull() -> void:
	var ps := load(GULL_SCENE) as PackedScene
	if ps == null:
		push_error("GHShoreRescue: missing %s" % GULL_SCENE)
		return
	gull = ps.instantiate()
	gull.name = "BeachGull"
	add_child(gull)
	# Open sand just east of the driftwood, beak toward the pile.
	gull.position = Vector3(0.55, 0.0, 0.05)
	gull.rotation_degrees = Vector3(0, 70, 0)
	gull.scale = Vector3.ONE * 0.82
	var anim := gull.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim and anim.has_animation("PeckEat"):
		var clip := anim.get_animation("PeckEat")
		clip.loop_mode = Animation.LOOP_LINEAR
		anim.play("PeckEat", -1, 1.15)
	else:
		push_warning("GHShoreRescue: Beach Gull has no PeckEat clip")
	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 0.035
	puff_mesh.height = 0.05
	puff_mesh.radial_segments = 6
	puff_mesh.rings = 2
	for i in 4:
		var p := MeshInstance3D.new()
		p.mesh = puff_mesh
		var m := _mat(Color(0.55, 0.48, 0.36, 0.85), 1.0)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		p.material_override = m
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.name = "SandPuff%d" % i
		gull.add_child(p)
		_puffs.append(p)

func _settle() -> void:
	var y := _ground_y(global_position)
	if y < -1.35:
		global_position = Vector3(HINT.x, y, HINT.z + 1.1)
		y = _ground_y(global_position)
	global_position.y = y
	print("[shore_rescue] dressing + Beach Gull at %s" % global_position)

func _ground_y(at: Vector3) -> float:
	var space := get_world_3d().direct_space_state
	if space == null:
		return at.y
	var q := PhysicsRayQueryParameters3D.create(Vector3(at.x, 4.0, at.z), Vector3(at.x, -4.0, at.z))
	q.collision_mask = 1
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return at.y
	return hit.position.y

func _process(dt: float) -> void:
	if gull == null:
		return
	_t += dt
	var u := fmod(_t, PECK_S) / PECK_S
	var dip := pow(sin(u * PI), 1.4)
	for i in _puffs.size():
		var p := _puffs[i]
		var k := fmod(_t * 0.9 + float(i) * 0.23, 1.0)
		var kick := k * 0.12
		p.position = Vector3(float(i - 1) * 0.04, 0.02 + kick, -0.28 - kick * 0.35)
		p.scale = Vector3.ONE * (0.45 + k)
		p.visible = dip > 0.55 and k < 0.85

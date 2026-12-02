class_name GHSeaScorpionsFisherman
extends Node3D
## CEC 2 Dec 2026: the canoe replaces the MiddlePier barrel ship. The fisherman sits in it,
## covered in forty separate lobsters. Visual only: no hotspot, flag, or puzzle.
##
## Anchor is the old small_ship mooring (x -21.39, z -10, yaw 60). The keel sits 0.14 m
## under the live water plane. Pose is Brautigan's mesh bend (preview_scratch): hips and
## knees rotate, torso, head, hat and arms stay rigid, soles on the floor, hips on the
## middle thwart. The canoe has no UVs, so a generated driftwood tile is triplanar.

const FISHERMAN := "res://assets/characters/sea_scorpions_fisherman/fisherman_v4_game.glb"
const LOBSTER := "res://assets/characters/sea_scorpions_fisherman/lobster_game.glb"
const SPOTS := "res://assets/characters/sea_scorpions_fisherman/lobsters40_on_v4.json"
const CANOE := "res://assets/characters/sea_scorpions_fisherman/wooden-canoe-1d00c5.glb"
const WOOD := "res://assets/characters/sea_scorpions_fisherman/canoe_wood_albedo.png"
const WOOD_ROUGH := "res://assets/characters/sea_scorpions_fisherman/canoe_wood_roughness.png"
const ANCHOR := Vector2(-21.39, -10.0)
const YAW_DEG := 60.0
const KEEL_DRAFT := 0.14
const SOLE_LIFT := 0.012
const VIS_RANGE := 70.0
const HIP := Vector3(0, 0.78, -0.02)
const KNEE := Vector3(0, 0.45, -0.03)
const TH_HIP := -115.0
const TH_KNEE := 105.0
## Index 7 is JSON slot SS_Lobster_08 (the boot that went through the keel).
const BOOT_LOBSTER := 7
const PADDLE_STERN := 1.05
const PIER_X := -12.0

var world: Node3D
var canoe: Node3D
var fisherman: MeshInstance3D
var swarm: Node3D
var feet := Vector3.ZERO
var keel := Vector3.ZERO
var water_y := -1.85
var yaw_deg := YAW_DEG
var clip_count := 0
var _pose_offset := Vector3.ZERO

static func attach(w: Node3D) -> GHSeaScorpionsFisherman:
	var m: Node3D = w.main
	if m.has_node("SeaScorpionsFisherman"):
		return m.get_node("SeaScorpionsFisherman")
	var n := GHSeaScorpionsFisherman.new()
	n.name = "SeaScorpionsFisherman"
	n.world = w
	m.add_child(n)
	n._build()
	return n


func _build() -> void:
	water_y = _live_water_y()
	_add_canoe()
	if canoe == null:
		return
	var keel_local := _min_y(canoe, true)
	canoe.position.y -= keel_local
	global_position = Vector3(ANCHOR.x, water_y - KEEL_DRAFT, ANCHOR.y)
	rotation_degrees = Vector3(0, YAW_DEG, 0)
	scale = Vector3.ONE
	keel = global_position
	_slide_paddle()
	_seat_fisherman()
	_add_lobsters()
	clip_count = _clear_clipping()
	print("[sea_scorpions] canoe %s keel %s water %.3f yaw %.1f feet %s clips %d" % [
		global_position, keel, water_y, yaw_deg, feet, clip_count])


func _live_water_y() -> float:
	var main := (world.main as Node) if world else null
	var n := main.get_node_or_null("Water") as Node3D if main else null
	if n:
		return n.global_position.y
	return -1.85


func _add_canoe() -> void:
	var ps := load(CANOE) as PackedScene
	if ps == null:
		push_error("GHSeaScorpionsFisherman: missing %s" % CANOE)
		return
	canoe = ps.instantiate()
	canoe.name = "Canoe"
	add_child(canoe)
	var wood := _wood_material(Color(1, 1, 1))
	var paddle_wood := _wood_material(Color(0.78, 0.76, 0.74))
	for mi in _mesh_instances(canoe):
		var mesh := mi.mesh as ArrayMesh
		if mesh == null:
			continue
		var wet := not _under_paddle(mi)
		mi.mesh = _shade_hull(mesh, wet)
		mi.material_override = paddle_wood if not wet else wood
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = VIS_RANGE


func _wood_material(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(WOOD)
	m.roughness_texture = load(WOOD_ROUGH)
	m.albedo_color = tint
	m.roughness = 0.94
	m.metallic = 0.0
	m.metallic_specular = 0.15
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3(1.6, 1.6, 1.6)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Darker and slightly blue toward the keel, a pale salt lift on the gunwale.
func _shade_hull(src: ArrayMesh, wet: bool) -> ArrayMesh:
	var arr: Array = src.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cols := PackedColorArray()
	cols.resize(verts.size())
	for i in verts.size():
		var y: float = verts[i].y
		var damp := 1.0 - smoothstep(0.02, 0.24, y) if wet else 0.15
		var salt := smoothstep(0.42, 0.62, y) if wet else 0.0
		var c := Color(0.70, 0.67, 0.63).lerp(Color(0.34, 0.36, 0.38), damp)
		c = c.lerp(Color(0.82, 0.80, 0.76), salt * 0.55)
		cols[i] = c
	arr[Mesh.ARRAY_COLOR] = cols
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _slide_paddle() -> void:
	for n in canoe.find_children("*", "Node3D", true, false):
		if String(n.name).to_lower().contains("paddle-mesh"):
			(n as Node3D).position += Vector3(0, 0, -PADDLE_STERN)
			return


func _seat_fisherman() -> void:
	var ps := load(FISHERMAN) as PackedScene
	if ps == null:
		push_error("GHSeaScorpionsFisherman: missing %s" % FISHERMAN)
		return
	var inst := ps.instantiate()
	var src_mi := _first_mesh(inst)
	var src := src_mi.mesh as ArrayMesh
	_pose_offset = Vector3.ZERO
	var probe := _bend_mesh(src)
	var sole := 9.0
	for p in probe.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		sole = minf(sole, p.y)
	var floor_y := _floor_y(0.12, 0.0)
	_pose_offset = Vector3(0, floor_y + SOLE_LIFT - sole, 0)
	fisherman = MeshInstance3D.new()
	fisherman.name = "Fisherman"
	fisherman.mesh = _bend_mesh(src)
	if src_mi.get_surface_override_material_count() > 0 and src_mi.get_surface_override_material(0):
		fisherman.material_override = src_mi.get_surface_override_material(0)
	else:
		fisherman.material_override = src_mi.get_active_material(0)
	fisherman.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fisherman.visibility_range_end = VIS_RANGE
	add_child(fisherman)
	var mn := 9.0
	for p in fisherman.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		mn = minf(mn, p.y)
	feet = to_global(Vector3(0, mn, 0))
	inst.free()


func _add_lobsters() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SPOTS))
	if data == null or not (data is Dictionary):
		push_error("GHSeaScorpionsFisherman: bad spots")
		return
	var ps := load(LOBSTER) as PackedScene
	if ps == null:
		return
	swarm = Node3D.new()
	swarm.name = "SeaScorpions"
	add_child(swarm)
	var spots: Array = (data as Dictionary).lobsters
	for i in spots.size():
		var spot: Dictionary = spots[i]
		var inst := ps.instantiate() as Node3D
		inst.name = "SS_Lobster_%02d" % i
		inst.set_meta("source_name", String(spot.get("name", "")))
		var t0 := _gltf_matrix(spot.get("matrix", []))
		var xf := _pose_xf(t0.origin)
		var sq := _squeeze(t0.origin)
		if i == BOOT_LOBSTER:
			sq += Vector3(-0.07, 0.09, 0.0)
		elif i in [21, 25, 26, 30, 31]:
			sq.x *= 0.86
			sq.y += 0.03
		swarm.add_child(inst)
		inst.transform = xf * Transform3D(t0.basis, sq)
		for mi in _mesh_instances(inst):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = VIS_RANGE


func _clear_clipping() -> int:
	var parts := _hull_tris(canoe)
	var left := 0
	for step in 6:
		left = 0
		for lob in swarm.get_children():
			if not (lob is Node3D):
				continue
			var hits := _sample_hits(lob as Node3D, parts)
			if hits <= 0:
				continue
			left += 1
			var p := (lob as Node3D).position
			p.x = move_toward(p.x, 0.0, 0.018)
			p.y += 0.016
			(lob as Node3D).position = p
		if left == 0:
			break
	return left


func _sample_hits(lob: Node3D, parts: Array) -> int:
	var mi := _first_mesh(lob)
	if mi == null or mi.mesh == null:
		return 0
	var verts: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var xform := global_transform.affine_inverse() * lob.global_transform * mi.transform
	var hits := 0
	var stride := maxi(1, verts.size() / 28)
	var i := 0
	while i < verts.size():
		var lp: Vector3 = xform * verts[i]
		if _buried(parts, lp):
			hits += 1
		i += stride
	return hits


func _buried(parts: Array, lp: Vector3) -> bool:
	if lp.y > 0.52:
		return false
	var axis := Vector3(0.0, lp.y, lp.z)
	if axis.distance_to(lp) > 0.03 and _seg_hits(parts, axis, lp):
		return true
	return _seg_hits(parts, lp + Vector3(0, 0.55, 0), lp)


func _seg_hits(parts: Array, a: Vector3, b: Vector3) -> bool:
	var dir := b - a
	var span := dir.length()
	if span < 1e-5:
		return false
	dir /= span
	for tri in parts:
		var hit: Variant = _ray_tri(a, dir, tri[0], tri[1], tri[2])
		if hit is Vector3 and a.distance_to(hit as Vector3) < span - 0.006:
			return true
	return false


func _hull_tris(root: Node) -> Array:
	var tris: Array = []
	for mi in _mesh_instances(root):
		if _under_paddle(mi):
			continue
		var rel := _rel(self, mi)
		var mesh := (mi as MeshInstance3D).mesh
		var arr: Array = mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		if idx.is_empty():
			continue
		var i := 0
		while i + 2 < idx.size():
			tris.append([rel * verts[idx[i]], rel * verts[idx[i + 1]], rel * verts[idx[i + 2]]])
			i += 3
	return tris


func _floor_y(x: float, z: float) -> float:
	var best := 0.085
	var from := Vector3(x, 1.4, z)
	for tri in _hull_tris(canoe):
		var hit: Variant = _ray_tri(from, Vector3.DOWN, tri[0], tri[1], tri[2])
		if hit is Vector3:
			var y: float = (hit as Vector3).y
			if y > 0.04 and y < 0.22 and y > best:
				best = y
	return best


func _min_y(root: Node, skip_paddle: bool) -> float:
	var mn := 9.0
	var got := false
	for mi in _mesh_instances(root):
		if skip_paddle and _under_paddle(mi):
			continue
		var rel := _rel(self, mi)
		var verts: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in verts:
			mn = minf(mn, (rel * v).y)
			got = true
	return mn if got else 0.0


func _w_hip(p: Vector3) -> float:
	# Wider blend than the preview so the coat crease at the hip is less sharp.
	var wy := 1.0 - smoothstep(0.58, 0.98, p.y)
	var wx := 1.0 - smoothstep(0.24, 0.34, absf(p.x))
	return wy * (wx if p.y > 0.60 else 1.0)


func _w_knee(p: Vector3) -> float:
	return 1.0 - smoothstep(0.40, 0.52, p.y)


func _pose_xf(p: Vector3) -> Transform3D:
	var wk := _w_knee(p)
	var wh := _w_hip(p)
	var rk := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(TH_KNEE * wk)), Vector3.ZERO)
	var rh := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(TH_HIP * wh)), Vector3.ZERO)
	var tk := Transform3D(Basis.IDENTITY, KNEE) * rk * Transform3D(Basis.IDENTITY, -KNEE)
	var th := Transform3D(Basis.IDENTITY, HIP) * rh * Transform3D(Basis.IDENTITY, -HIP)
	return Transform3D(Basis.IDENTITY, _pose_offset) * th * tk


func _squeeze(p: Vector3) -> Vector3:
	var sw := smoothstep(0.24, 0.30, absf(p.x)) * smoothstep(0.55, 0.68, p.y) * (1.0 - smoothstep(1.10, 1.25, p.y))
	var wl := (1.0 - smoothstep(0.60, 0.78, p.y)) * (1.0 - smoothstep(0.26, 0.34, absf(p.x)))
	var nx := p.x - signf(p.x) * maxf(absf(p.x) - 0.24, 0.0) * 0.70 * sw
	return Vector3(nx * (1.0 - 0.28 * wl), p.y, p.z)


func _bend_mesh(src: ArrayMesh) -> ArrayMesh:
	var arr: Array = src.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var t: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
	var nv := PackedVector3Array()
	nv.resize(v.size())
	var nn := PackedVector3Array()
	nn.resize(n.size())
	var hastan := t != null and t.size() == v.size() * 4
	for i in v.size():
		var x := _pose_xf(v[i])
		nv[i] = x * _squeeze(v[i])
		if i < n.size():
			nn[i] = (x.basis * n[i]).normalized()
		if hastan:
			var tv := (x.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])).normalized()
			t[i * 4] = tv.x
			t[i * 4 + 1] = tv.y
			t[i * 4 + 2] = tv.z
	arr[Mesh.ARRAY_VERTEX] = nv
	arr[Mesh.ARRAY_NORMAL] = nn
	if hastan:
		arr[Mesh.ARRAY_TANGENT] = t
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := src.surface_get_material(0)
	if mat:
		m.surface_set_material(0, mat)
	return m


static func _ray_tri(from: Vector3, dir: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Variant:
	var ab := b - a
	var ac := c - a
	var n := ab.cross(ac)
	var denom := n.dot(dir)
	if absf(denom) < 1e-8:
		return null
	var t := n.dot(a - from) / denom
	if t < 0.0:
		return null
	var p := from + dir * t
	var bp := p - a
	var d00 := ab.dot(ab)
	var d01 := ab.dot(ac)
	var d11 := ac.dot(ac)
	var d20 := bp.dot(ab)
	var d21 := bp.dot(ac)
	var den := d00 * d11 - d01 * d01
	if absf(den) < 1e-12:
		return null
	var v := (d11 * d20 - d01 * d21) / den
	var w := (d00 * d21 - d01 * d20) / den
	var u := 1.0 - v - w
	if u < -0.002 or v < -0.002 or w < -0.002:
		return null
	return p


static func _gltf_matrix(m: Array) -> Transform3D:
	if m.size() < 16:
		return Transform3D.IDENTITY
	return Transform3D(
		Basis(
			Vector3(float(m[0]), float(m[1]), float(m[2])),
			Vector3(float(m[4]), float(m[5]), float(m[6])),
			Vector3(float(m[8]), float(m[9]), float(m[10]))
		),
		Vector3(float(m[12]), float(m[13]), float(m[14]))
	)


static func _mesh_instances(root: Node) -> Array:
	var out: Array = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh:
		out.append(root)
	out.append_array(root.find_children("*", "MeshInstance3D", true, false))
	return out


static func _first_mesh(root: Node) -> MeshInstance3D:
	var all := _mesh_instances(root)
	return all[0] if not all.is_empty() else null


static func _under_paddle(n: Node) -> bool:
	var c: Node = n
	while c:
		if "paddle" in String(c.name).to_lower():
			return true
		c = c.get_parent()
	return false


static func _rel(root: Node, n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var c: Node = n
	while c and c != root:
		t = (c as Node3D).transform * t
		c = c.get_parent()
	return t

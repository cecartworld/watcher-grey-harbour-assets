class_name GHLighthouseInterior
extends Node3D
## CEC t361u. The lighthouse is bigger on the inside, the way the shop doors already work.
## A door on the +Z face of GH_LHTower (the interior model's door gap faces Godot +Z) opens
## scenes/int_lighthouse.tscn in its own pocket and puts the player back at the same outside spot.
## The tower, lamp room, cap, peninsula and SaucerSpot are not moved or restyled. The original
## tower mesh stays in the tree, hidden; the opening is a copy with the door triangles left out.
## Off: GH_LIGHTHOUSE_INTERIOR=0.

const POCKET := Vector3(900.0, 0.0, 0.0)
const APPROACH := Vector3(0, 0, 1)
const DOOR_SCRIPT := preload("res://scripts/lighthouse_door.gd")

var door: Node3D


static func enabled() -> bool:
	return OS.get_environment("GH_LIGHTHOUSE_INTERIOR") != "0"


static func apply(main: Node3D) -> Node3D:
	if main == null or not enabled():
		return null
	var existing := main.get_node_or_null("LighthouseInterior") as GHLighthouseInterior
	if existing:
		return existing
	var tower := main.get_node_or_null("Harbour/GH_LHTower") as MeshInstance3D
	if tower == null or tower.mesh == null:
		return null
	var layer := GHLighthouseInterior.new()
	layer.name = "LighthouseInterior"
	main.add_child(layer)
	layer._build(main, tower)
	main.set_meta("lighthouse_interior", true)
	return layer


static func attach(world: Node3D) -> Node3D:
	if world == null or world.get("main") == null:
		return null
	return apply(world.main as Node3D)


func _build(main: Node3D, tower: MeshInstance3D) -> void:
	var box := _door_box(tower)
	var removed := _add_cut(tower, box)
	set_meta("door_tris_removed", removed)
	var face := _face_point(box)
	var feet := _ground_y(main, face.x, face.z, box.position.y)
	var reach := _clear_of_cylinder(main, Vector3(face.x, feet, face.z) + APPROACH * 0.2)
	reach.y = _ground_y(main, reach.x, reach.z, feet)
	var stand := _clear_of_cylinder(main, reach + APPROACH * 1.45)
	stand.y = _ground_y(main, stand.x, stand.z, reach.y) + 0.2
	_frame(box, feet)
	_mouth(box, feet)
	_add_door(main, reach, stand)


func _face_point(box: AABB) -> Vector3:
	return Vector3(box.position.x + box.size.x * 0.5, box.position.y, box.position.z + box.size.z)


func _door_box(tower: MeshInstance3D) -> AABB:
	# The shaft is a few tall faces (4 m across, foot at the mesh bottom). A door-sized
	# box through the +Z skin; triangles are clipped against it, not tested by centroid.
	var ab: AABB = tower.global_transform * tower.get_aabb()
	var foot := ab.position.y
	var z_face := ab.position.z + ab.size.z
	var xmid := ab.get_center().x
	return AABB(Vector3(xmid - 0.58, foot, z_face - 0.25), Vector3(1.16, 2.2, 0.5))


func _add_cut(tower: MeshInstance3D, box: AABB) -> int:
	var src := tower.mesh
	var dst := ArrayMesh.new()
	var xf := tower.global_transform
	var inv := xf.affine_inverse()
	var removed := 0
	for i in src.get_surface_count():
		var prim: int = src.surface_get_primitive_type(i)
		var arrays: Array = src.surface_get_arrays(i)
		if prim != Mesh.PRIMITIVE_TRIANGLES:
			dst.add_surface_from_arrays(prim, arrays)
		else:
			var built: Dictionary = _clip_surface(arrays, xf, inv, box)
			removed += int(built["removed"])
			var before := dst.get_surface_count()
			dst.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, built["arrays"])
			if dst.get_surface_count() == before:
				removed = 0
		var mat: Material = src.surface_get_material(i)
		if mat and dst.get_surface_count() > 0:
			dst.surface_set_material(dst.get_surface_count() - 1, mat)
	var mi := MeshInstance3D.new()
	mi.name = "LighthouseDoorCut"
	mi.mesh = dst
	mi.cast_shadow = tower.cast_shadow
	add_child(mi)
	mi.global_transform = tower.global_transform
	if dst.get_surface_count() > 0:
		tower.visible = false
	for s in mini(src.get_surface_count(), dst.get_surface_count()):
		var ov := tower.get_surface_override_material(s)
		if ov:
			mi.set_surface_override_material(s, ov)
	return removed


func _clip_surface(arrays: Array, xf: Transform3D, inv: Transform3D, box: AABB) -> Dictionary:
	var src_v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var src_i: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var ntri := int(src_i.size() / 3) if src_i.size() else int(src_v.size() / 3)
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_i := PackedInt32Array()
	var has_n := arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array and (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == src_v.size()
	var src_n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if has_n else PackedVector3Array()
	var removed := 0
	for t in ntri:
		var i0: int = src_i[t * 3] if src_i.size() else t * 3
		var i1: int = src_i[t * 3 + 1] if src_i.size() else t * 3 + 1
		var i2: int = src_i[t * 3 + 2] if src_i.size() else t * 3 + 2
		var world := PackedVector3Array([xf * src_v[i0], xf * src_v[i1], xf * src_v[i2]])
		var parts: Array = _minus_box(world, box)
		if parts.size() == 1 and (parts[0] as PackedVector3Array).size() == 3 and _same_tri(parts[0], world):
			_push_tri(out_v, out_n, out_i, src_v[i0], src_v[i1], src_v[i2], src_n, has_n, i0, i1, i2)
			continue
		removed += 1
		for poly in parts:
			var pw: PackedVector3Array = poly
			if pw.size() < 3:
				continue
			for k in pw.size() - 2:
				var bary := [_bary(pw[0], world), _bary(pw[k + 1], world), _bary(pw[k + 2], world)]
				var ids := [0, k + 1, k + 2]
				for b in 3:
					var w: Vector3 = bary[b]
					var local: Vector3 = inv * pw[ids[b]]
					out_v.append(local)
					if has_n:
						var n: Vector3 = src_n[i0] * w.x + src_n[i1] * w.y + src_n[i2] * w.z
						out_n.append(n.normalized() if n.length() > 0.001 else n)
					out_i.append(out_v.size() - 1)
	# Fresh slots only. Carrying the source tangents/UVs fails the surface check once the
	# vertex count changes (they are 4 floats per vertex on this shaft).
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = out_v
	out[Mesh.ARRAY_INDEX] = out_i
	if has_n and out_n.size() == out_v.size():
		out[Mesh.ARRAY_NORMAL] = out_n
	return {"removed": removed, "arrays": out}


func _push_tri(out_v: PackedVector3Array, out_n: PackedVector3Array, out_i: PackedInt32Array, a: Vector3, b: Vector3, c: Vector3, src_n: PackedVector3Array, has_n: bool, i0: int, i1: int, i2: int) -> void:
	out_v.append(a)
	out_v.append(b)
	out_v.append(c)
	if has_n:
		out_n.append(src_n[i0])
		out_n.append(src_n[i1])
		out_n.append(src_n[i2])
	out_i.append(out_v.size() - 3)
	out_i.append(out_v.size() - 2)
	out_i.append(out_v.size() - 1)


func _same_tri(a: PackedVector3Array, b: PackedVector3Array) -> bool:
	for i in 3:
		if (a[i] as Vector3).distance_to(b[i]) > 0.002:
			return false
	return true


func _bary(p: Vector3, tri: PackedVector3Array) -> Vector3:
	var a: Vector3 = tri[0]
	var b: Vector3 = tri[1]
	var c: Vector3 = tri[2]
	var v0 := b - a
	var v1 := c - a
	var v2 := p - a
	var d00 := v0.dot(v0)
	var d01 := v0.dot(v1)
	var d11 := v1.dot(v1)
	var d20 := v2.dot(v0)
	var d21 := v2.dot(v1)
	var den := d00 * d11 - d01 * d01
	if absf(den) < 1e-8:
		return Vector3(1, 0, 0)
	var vv := (d11 * d20 - d01 * d21) / den
	var w := (d00 * d21 - d01 * d20) / den
	return Vector3(1.0 - vv - w, vv, w)


## Triangle minus the door box. Outside fragments are kept; the piece inside the box is the opening.
func _minus_box(tri: PackedVector3Array, box: AABB) -> Array:
	var pending: Array = [tri]
	var kept: Array = []
	var hi := box.position + box.size
	var planes: Array = [
		[Vector3(1, 0, 0), box.position.x],
		[Vector3(-1, 0, 0), -hi.x],
		[Vector3(0, 1, 0), box.position.y],
		[Vector3(0, -1, 0), -hi.y],
		[Vector3(0, 0, 1), box.position.z],
		[Vector3(0, 0, -1), -hi.z],
	]
	for pl in planes:
		var nxt: Array = []
		var n: Vector3 = pl[0]
		var d: float = pl[1]
		for poly in pending:
			var outside := _clip_half(poly, n, d, false)
			var inside := _clip_half(poly, n, d, true)
			if outside.size() >= 3:
				kept.append(outside)
			if inside.size() >= 3:
				nxt.append(inside)
		pending = nxt
	return kept


func _clip_half(poly: PackedVector3Array, n: Vector3, d: float, keep_inside: bool) -> PackedVector3Array:
	var out := PackedVector3Array()
	var m := poly.size()
	if m == 0:
		return out
	for i in m:
		var curr: Vector3 = poly[i]
		var prev: Vector3 = poly[(i + m - 1) % m]
		var dc := n.dot(curr) - d
		var dp := n.dot(prev) - d
		var curr_in := dc >= -0.0001
		var prev_in := dp >= -0.0001
		if curr_in != prev_in and absf(dp - dc) > 0.0000001:
			out.append(prev.lerp(curr, dp / (dp - dc)))
		if curr_in == keep_inside:
			out.append(curr)
	return out


func _frame(box: AABB, ground_y: float) -> void:
	var root := Node3D.new()
	root.name = "LighthouseDoorFrame"
	add_child(root)
	var cx := box.position.x + box.size.x * 0.5
	var z := box.position.z + box.size.z + 0.04
	var y0 := minf(ground_y, box.position.y)
	var y1 := box.position.y + box.size.y
	var h := maxf(y1 - y0, 0.4)
	var wood := GHCel.toon(Color("#3e3833"))
	_bar(root, "JambL", Vector3(0.12, h + 0.12, 0.14), Vector3(box.position.x - 0.06, y0 + h * 0.5, z), wood)
	_bar(root, "JambR", Vector3(0.12, h + 0.12, 0.14), Vector3(box.position.x + box.size.x + 0.06, y0 + h * 0.5, z), wood)
	_bar(root, "Lintel", Vector3(box.size.x + 0.28, 0.14, 0.14), Vector3(cx, y1 + 0.04, z), wood)
	_bar(root, "Sill", Vector3(box.size.x + 0.28, 0.08, 0.16), Vector3(cx, y0 + 0.04, z), wood)


func _bar(root: Node3D, nm: String, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	mi.global_position = pos


func _mouth(box: AABB, ground_y: float) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "LighthouseDoorMouth"
	var y0 := minf(ground_y, box.position.y)
	var y1 := box.position.y + box.size.y
	var slab := BoxMesh.new()
	slab.size = Vector3(box.size.x * 0.9, maxf(y1 - y0, 0.4) * 0.96, 0.06)
	mi.mesh = slab
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.012, 0.013, 0.016)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_fog = true
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = Vector3(box.position.x + box.size.x * 0.5, (y0 + y1) * 0.5, box.position.z + 0.08)


func _ground_y(main: Node3D, x: float, z: float, fallback: float) -> float:
	var cols := main.get_node_or_null("LighthouseColliders") as Node3D
	var best := fallback
	if cols == null:
		return best
	for c in cols.get_children():
		var cs := c as CollisionShape3D
		if cs == null or not (cs.shape is SphereShape3D):
			continue
		var sph := cs.shape as SphereShape3D
		var cpos := cs.global_position
		var dx := x - cpos.x
		var dz := z - cpos.z
		var d2 := dx * dx + dz * dz
		var r2 := sph.radius * sph.radius
		if d2 < r2:
			best = maxf(best, cpos.y + sqrt(r2 - d2))
	return best


func _clear_of_cylinder(main: Node3D, p: Vector3) -> Vector3:
	var cols := main.get_node_or_null("LighthouseColliders") as Node3D
	if cols == null:
		return p
	for c in cols.get_children():
		var cs := c as CollisionShape3D
		if cs == null or not (cs.shape is CylinderShape3D):
			continue
		var cy := cs.shape as CylinderShape3D
		var axis := Vector2(cs.global_position.x, cs.global_position.z)
		var at := Vector2(p.x, p.z)
		var need := cy.radius + 0.62
		if at.distance_to(axis) >= need:
			continue
		var dir := Vector2(APPROACH.x, APPROACH.z)
		if dir.length() < 0.01:
			dir = Vector2(0, 1)
		dir = dir.normalized()
		var pushed := axis + dir * need
		p.x = pushed.x
		p.z = pushed.y
	return p


func _add_door(main: Node3D, reach: Vector3, stand: Vector3) -> void:
	var player := main.get_node_or_null("Player") as CharacterBody3D
	var view := main.get_node_or_null("View") as Node3D
	if player == null or view == null:
		return
	var d = DOOR_SCRIPT.new()
	d.name = "InteriorDoorLighthouse"
	d.configure("INT_LIGHTHOUSE", "res://scenes/int_lighthouse.tscn", Vector3(reach.x, stand.y, reach.z), POCKET, "the lighthouse", "IntLighthouse")
	d.approach = APPROACH
	d.exterior_spawn = stand
	main.add_child(d)
	d.setup(main, player, view)
	if main.get("interior_doors") is Array:
		main.interior_doors.append(d)
	door = d

class_name GHLighthouseInterior
extends Node3D
## CEC t361u. The lighthouse is bigger on the inside, the way the shop doors already work.
## A door on the +Z face of GH_LHTower (the interior model's door gap faces Godot +Z) opens
## scenes/int_lighthouse.tscn in its own pocket and puts the player back at the same outside spot.
## The tower, lamp room, cap, peninsula and SaucerSpot are not moved or restyled. The original
## GH_LHTower mesh stays in the tree. A copy keeps its vertex colours, UVs, tangents and the
## same GH_Set_VertexColour material, with a person-sized opening cut in the +Z skin. A timber
## door sits in that opening. Off: GH_LIGHTHOUSE_INTERIOR=0.

const OPEN_W := 0.92
const OPEN_H := 2.06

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
	var ab: AABB = tower.global_transform * tower.get_aabb()
	var z_face := ab.position.z + ab.size.z
	var xmid := ab.get_center().x
	# Sill on the mound in front of the +Z skin, so the door is where a person stands.
	var sill := _visual_ground(main, xmid, z_face + 0.35, ab.position.y)
	var box := AABB(Vector3(xmid - OPEN_W * 0.5, sill, z_face - 0.4), Vector3(OPEN_W, OPEN_H, 0.62))
	set_meta("door_opening_m", Vector2(OPEN_W, OPEN_H))
	var removed := _add_cut(tower, box)
	set_meta("door_tris_removed", removed)
	var face := _face_point(box)
	var reach := _clear_of_cylinder(main, Vector3(face.x, sill, face.z) + APPROACH * 0.2)
	reach.y = _visual_ground(main, reach.x, reach.z, sill)
	var stand := _clear_of_cylinder(main, reach + APPROACH * 1.45)
	stand.y = _visual_ground(main, stand.x, stand.z, reach.y) + 0.2
	_wood_door(box)
	_add_door(main, reach, stand)


func _face_point(box: AABB) -> Vector3:
	return Vector3(box.position.x + box.size.x * 0.5, box.position.y, box.position.z + box.size.z)


func _visual_ground(main: Node3D, x: float, z: float, fallback: float) -> float:
	var space := main.get_world_3d().direct_space_state
	if space == null:
		return _ground_y(main, x, z, fallback)
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40.0, z), Vector3(x, -4.0, z))
	q.collide_with_areas = false
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return _ground_y(main, x, z, fallback)
	return hit.position.y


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
	# Hide the source only when the copy still carries the stone vertex colour. Otherwise the
	# original GH_LHTower stays visible and the copy is not shown.
	var keeps := false
	if dst.get_surface_count() > 0:
		var chk: Array = dst.surface_get_arrays(0)
		var cv: PackedVector3Array = chk[Mesh.ARRAY_VERTEX]
		var cc: PackedColorArray = chk[Mesh.ARRAY_COLOR]
		keeps = cv.size() > 0 and cc.size() == cv.size()
	set_meta("cut_keeps_color", keeps)
	if keeps:
		tower.visible = false
	else:
		mi.visible = false
	for s in mini(src.get_surface_count(), dst.get_surface_count()):
		var ov := tower.get_surface_override_material(s)
		if ov:
			mi.set_surface_override_material(s, ov)
	return removed


func _clip_surface(arrays: Array, xf: Transform3D, inv: Transform3D, box: AABB) -> Dictionary:
	var src_v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var src_i: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var ntri := int(src_i.size() / 3) if src_i.size() else int(src_v.size() / 3)
	var src_n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var src_c: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var src_uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
	var src_uv2: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2] if arrays[Mesh.ARRAY_TEX_UV2] is PackedVector2Array else PackedVector2Array()
	var src_tan: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] if arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array else PackedFloat32Array()
	var has_n := src_n.size() == src_v.size()
	var has_c := src_c.size() == src_v.size()
	var has_uv := src_uv.size() == src_v.size()
	var has_uv2 := src_uv2.size() == src_v.size()
	var has_tan := src_tan.size() == src_v.size() * 4
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_c := PackedColorArray()
	var out_uv := PackedVector2Array()
	var out_uv2 := PackedVector2Array()
	var out_tan := PackedFloat32Array()
	var out_i := PackedInt32Array()
	var removed := 0
	for t in ntri:
		var i0: int = src_i[t * 3] if src_i.size() else t * 3
		var i1: int = src_i[t * 3 + 1] if src_i.size() else t * 3 + 1
		var i2: int = src_i[t * 3 + 2] if src_i.size() else t * 3 + 2
		var world := PackedVector3Array([xf * src_v[i0], xf * src_v[i1], xf * src_v[i2]])
		var parts: Array = _minus_box(world, box)
		var whole := parts.size() == 1 and (parts[0] as PackedVector3Array).size() == 3 and _same_tri(parts[0], world)
		if not whole:
			removed += 1
		var polys: Array = [PackedVector3Array([world[0], world[1], world[2]])] if whole else parts
		for poly in polys:
			var pw: PackedVector3Array = poly
			if pw.size() < 3:
				continue
			for k in pw.size() - 2:
				var corners := [0, k + 1, k + 2] if not whole else [0, 1, 2]
				if whole:
					corners = [0, 1, 2]
				for b in 3:
					var pi: int = corners[b] if not whole else b
					var w: Vector3 = Vector3(1, 0, 0) if whole and b == 0 else (Vector3(0, 1, 0) if whole and b == 1 else (Vector3(0, 0, 1) if whole else _bary(pw[pi], world)))
					_push_attrs(out_v, out_n, out_c, out_uv, out_uv2, out_tan, out_i, inv * (world[b] if whole else pw[pi]), src_n, src_c, src_uv, src_uv2, src_tan, has_n, has_c, has_uv, has_uv2, has_tan, i0, i1, i2, w)
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = out_v
	out[Mesh.ARRAY_INDEX] = out_i
	if has_n and out_n.size() == out_v.size():
		out[Mesh.ARRAY_NORMAL] = out_n
	if has_c and out_c.size() == out_v.size():
		out[Mesh.ARRAY_COLOR] = out_c
	if has_uv and out_uv.size() == out_v.size():
		out[Mesh.ARRAY_TEX_UV] = out_uv
	if has_uv2 and out_uv2.size() == out_v.size():
		out[Mesh.ARRAY_TEX_UV2] = out_uv2
	if has_tan and out_tan.size() == out_v.size() * 4:
		out[Mesh.ARRAY_TANGENT] = out_tan
	return {"removed": removed, "arrays": out}


func _push_attrs(out_v: PackedVector3Array, out_n: PackedVector3Array, out_c: PackedColorArray, out_uv: PackedVector2Array, out_uv2: PackedVector2Array, out_tan: PackedFloat32Array, out_i: PackedInt32Array, local: Vector3, src_n: PackedVector3Array, src_c: PackedColorArray, src_uv: PackedVector2Array, src_uv2: PackedVector2Array, src_tan: PackedFloat32Array, has_n: bool, has_c: bool, has_uv: bool, has_uv2: bool, has_tan: bool, i0: int, i1: int, i2: int, w: Vector3) -> void:
	out_v.append(local)
	if has_n:
		var nrm: Vector3 = src_n[i0] * w.x + src_n[i1] * w.y + src_n[i2] * w.z
		out_n.append(nrm.normalized() if nrm.length() > 0.001 else src_n[i0])
	if has_c:
		var c0: Color = src_c[i0]
		var c1: Color = src_c[i1]
		var c2: Color = src_c[i2]
		out_c.append(Color(c0.r * w.x + c1.r * w.y + c2.r * w.z, c0.g * w.x + c1.g * w.y + c2.g * w.z, c0.b * w.x + c1.b * w.y + c2.b * w.z, c0.a * w.x + c1.a * w.y + c2.a * w.z))
	if has_uv:
		out_uv.append(src_uv[i0] * w.x + src_uv[i1] * w.y + src_uv[i2] * w.z)
	if has_uv2:
		out_uv2.append(src_uv2[i0] * w.x + src_uv2[i1] * w.y + src_uv2[i2] * w.z)
	if has_tan:
		var t0 := _tan4(src_tan, i0)
		var t1 := _tan4(src_tan, i1)
		var t2 := _tan4(src_tan, i2)
		var xyz := Vector3(t0.x, t0.y, t0.z) * w.x + Vector3(t1.x, t1.y, t1.z) * w.y + Vector3(t2.x, t2.y, t2.z) * w.z
		if xyz.length() > 0.001:
			xyz = xyz.normalized()
		var sign := t0.w
		if w.y >= w.x and w.y >= w.z:
			sign = t1.w
		elif w.z >= w.x and w.z >= w.y:
			sign = t2.w
		out_tan.append(xyz.x)
		out_tan.append(xyz.y)
		out_tan.append(xyz.z)
		out_tan.append(sign)
	out_i.append(out_v.size() - 1)


func _tan4(tan: PackedFloat32Array, i: int) -> Vector4:
	var o := i * 4
	return Vector4(tan[o], tan[o + 1], tan[o + 2], tan[o + 3])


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


## Vertical-board door in the harbour's timber range (vertex-colour StandardMaterial, same family as
## GH_Set_VertexColour). The leaf is ajar. A shallow recess behind it stops the cut reading as a hole
## through to the sea. Nothing is stretched down the rock.
func _wood_door(box: AABB) -> void:
	var root := Node3D.new()
	root.name = "LighthouseDoorFrame"
	add_child(root)
	var z_face := box.position.z + box.size.z - 0.22
	var x0 := box.position.x
	var y0 := box.position.y
	var w := box.size.x
	var h := box.size.y
	var casing := _timber(Color(0.30, 0.19, 0.10))
	_board(root, "JambL", Vector3(0.055, h + 0.08, 0.045), Vector3(x0 - 0.02, y0 + h * 0.5, z_face + 0.02), casing)
	_board(root, "JambR", Vector3(0.055, h + 0.08, 0.045), Vector3(x0 + w + 0.02, y0 + h * 0.5, z_face + 0.02), casing)
	_board(root, "Lintel", Vector3(w + 0.12, 0.07, 0.05), Vector3(x0 + w * 0.5, y0 + h + 0.03, z_face + 0.02), casing)
	_board(root, "Threshold", Vector3(w + 0.08, 0.045, 0.08), Vector3(x0 + w * 0.5, y0 + 0.02, z_face + 0.03), casing)
	var recess := _timber(Color(0.08, 0.06, 0.045))
	recess.roughness = 1.0
	_board(root, "Recess", Vector3(w * 0.92, h * 0.94, 0.04), Vector3(x0 + w * 0.5, y0 + h * 0.5, z_face - 0.16), recess)
	var leaf := Node3D.new()
	leaf.name = "LighthouseDoorLeaf"
	root.add_child(leaf)
	leaf.global_position = Vector3(x0 + 0.04, y0, z_face + 0.03)
	leaf.rotation.y = deg_to_rad(-32.0)
	var boards := [Color(0.48, 0.32, 0.18), Color(0.40, 0.26, 0.14), Color(0.52, 0.35, 0.20)]
	for i in 5:
		_board(leaf, "Plank%d" % i, Vector3(0.145, h - 0.08, 0.038), Vector3(0.09 + i * 0.15, (h - 0.08) * 0.5, 0.02), _timber(boards[i % 3]))
	_board(leaf, "RailTop", Vector3(0.74, 0.07, 0.02), Vector3(0.40, h - 0.16, 0.045), casing)
	_board(leaf, "RailMid", Vector3(0.74, 0.06, 0.02), Vector3(0.40, h * 0.48, 0.045), casing)
	_board(leaf, "Latch", Vector3(0.04, 0.08, 0.03), Vector3(0.70, h * 0.52, 0.05), _timber(Color(0.16, 0.15, 0.14)))


func _timber(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.84
	m.metallic_specular = 0.04
	return m


func _board(root: Node3D, nm: String, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	if root == self:
		mi.global_position = pos
	else:
		mi.position = pos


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

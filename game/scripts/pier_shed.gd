extends Node3D
## Connects the Polyfork storehouse (GH_PF_Storehouse, the gabled shed on posts off the pier's west side,
## walls x -6.6..-2.03, z -29.26..-24.6, floor ~ deck height) to the pier deck (top y = 0, edge x = -1.39):
##  - a short plank landing over the 0.64 m gap, with the rope rail cut away between the posts at z -24 and -27
##  - a period ledged-and-braced plank door with a timber frame, strap hinges, an iron ring handle and a latch,
##    on the shed wall that faces the pier (closed)
##  - a little lean-to door hood on brackets and a lit iron lantern beside the door, so the entrance reads
##    from down the pier through the fog (the door itself is side-on from there)
##  - colliders: landing floor, side guards, the shed body, and the rail split around the gap
## Everything is a handful of boxes (~400 tris), so it costs nothing on mobile. main.gd calls build().

const WALL_X := -2.03          # shed east wall (faces the pier, +X)
const DOOR_Z := -25.6          # door centre (between the rail posts at z -24 and -27)
const DECK_EDGE := -1.39
const GAP_Z0 := -26.95         # rope removed between these z (the posts stand at -27 and -24)
const GAP_Z1 := -24.05

var _wood := _mat(Color(0.46, 0.17, 0.12))          # oxblood-painted boards, worn
var _wood_dark := _mat(Color(0.2, 0.15, 0.11))
var _frame := _mat(Color(0.62, 0.58, 0.5))          # limewashed timber frame
var _plank := _mat(Color(0.4, 0.33, 0.25))
var _iron := _mat(Color(0.07, 0.07, 0.075), 0.45, 0.6)


static func _mat(c: Color, rough := 0.9, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _piece(mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	add_child(mi)
	return mi


func _bx(size: Vector3, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _piece(b, mat, pos, rot)


func _col(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	add_child(body)
	body.position = center


func build(harbour: Node3D) -> void:
	_cut_rope(harbour)
	_landing()
	_door()
	_hood_and_lantern()
	# colliders: the landing deck (flush with the pier deck), guards on its open sides, and the shed itself
	var lz0 := -26.9
	var lz1 := -24.62
	_col(Vector3((WALL_X + DECK_EDGE) * 0.5, -0.15, (lz0 + lz1) * 0.5), Vector3(DECK_EDGE - WALL_X + 0.1, 0.3, lz1 - lz0))
	_col(Vector3((WALL_X + DECK_EDGE) * 0.5 - 0.05, 0.7, lz0 - 0.06), Vector3(0.75, 1.4, 0.1))
	_col(Vector3((WALL_X + DECK_EDGE) * 0.5 - 0.05, 0.7, lz1 + 0.06), Vector3(0.75, 1.4, 0.1))
	_col(Vector3(-1.42, 0.7, (lz1 + GAP_Z1) * 0.5), Vector3(0.12, 1.4, GAP_Z1 - lz1 + 0.05))   # bit of open edge past the shed corner
	_col(Vector3(-4.3, 1.6, -26.93), Vector3(4.55, 3.2, 4.6))                                   # the shed body


## Remove the left rope between the two posts so the landing opens onto the deck.
func _cut_rope(harbour: Node3D) -> void:
	var rope := harbour.find_child("GH_RopeRail", true, false) as MeshInstance3D
	if rope == null:
		push_warning("pier_shed: GH_RopeRail not found")
		return
	var src := rope.mesh
	var out := ArrayMesh.new()
	var xf := rope.global_transform
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array()
		var cut := 0
		for t in range(0, idx.size(), 3):
			var drop := true
			for k in 3:
				var w: Vector3 = xf * verts[idx[t + k]]
				if not (w.x < 0.0 and w.z > GAP_Z0 and w.z < GAP_Z1):
					drop = false
			if drop:
				cut += 1
			else:
				keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		out.surface_set_material(s, rope.get_active_material(s))
		print("[pier_shed] rope triangles cut: ", cut)
	rope.mesh = out


func _landing() -> void:
	# three cross planks on two bearers, from the deck edge onto the shed's threshold
	var x0 := WALL_X - 0.02
	var x1 := DECK_EDGE + 0.12
	var len_x := x1 - x0
	var cx := (x0 + x1) * 0.5
	var z := -26.88
	var widths := [0.24, 0.22, 0.25, 0.23, 0.24, 0.22, 0.24, 0.23, 0.22]
	var i := 0
	while z < -24.66 and i < widths.size():
		var w: float = widths[i]
		var tone := 0.92 + 0.12 * float((i * 7) % 5) / 4.0
		var m := _plank.duplicate() as StandardMaterial3D
		m.albedo_color = _plank.albedo_color * tone
		_bx(Vector3(len_x, 0.05, w - 0.012), m, Vector3(cx, -0.025, z + w * 0.5), Vector3(0, 0, 0.004 * (i % 3 - 1)))
		z += w
		i += 1
	for bz in [-26.75, -24.78]:
		_bx(Vector3(len_x, 0.12, 0.1), _wood_dark, Vector3(cx, -0.11, bz))
	# a post under the outer corners, down to the water, so the landing visibly stands on something
	for pz in [-26.8, -24.7]:
		_bx(Vector3(0.14, 2.4, 0.14), _wood_dark, Vector3(x0 + 0.1, -1.3, pz))


func _door() -> void:
	var x := WALL_X + 0.035          # proud of the slatted wall
	var w := 0.86
	var h := 1.86
	var y0 := 0.02
	# frame: jambs + head + a sill board
	for s in [-1.0, 1.0]:
		_bx(Vector3(0.08, h + 0.1, 0.09), _frame, Vector3(x, y0 + (h + 0.1) * 0.5, DOOR_Z + s * (w * 0.5 + 0.045)))
	_bx(Vector3(0.1, 0.1, w + 0.3), _frame, Vector3(x + 0.01, y0 + h + 0.08, DOOR_Z))
	_bx(Vector3(0.12, 0.04, w + 0.18), _wood_dark, Vector3(x + 0.02, y0 + 0.02, DOOR_Z))
	# leaf: five vertical boards with small gaps and varied weathering
	var bw := w / 5.0
	for b in 5:
		var m := _wood.duplicate() as StandardMaterial3D
		m.albedo_color = _wood.albedo_color * (0.88 + 0.08 * float((b * 3) % 4))
		_bx(Vector3(0.035, h - 0.02, bw - 0.012), m, Vector3(x + 0.005, y0 + h * 0.5, DOOR_Z - w * 0.5 + bw * (b + 0.5)))
	# ledges and the diagonal brace on the face (a ledged-and-braced door)
	var ledge := _wood.duplicate() as StandardMaterial3D
	ledge.albedo_color = _wood.albedo_color * 0.7
	for ly in [0.32, 1.52]:
		_bx(Vector3(0.03, 0.12, w - 0.06), ledge, Vector3(x + 0.035, y0 + ly, DOOR_Z))
	var dy := 1.52 - 0.32 - 0.12
	var dz := w - 0.2
	var brace := _bx(Vector3(0.028, 0.1, sqrt(dy * dy + dz * dz)), ledge, Vector3(x + 0.033, y0 + 0.92, DOOR_Z))
	brace.rotation = Vector3(atan2(dy, dz), 0, 0)
	# iron: two strap hinges on the hinge side (-Z), a ring handle and a thumb latch on the other side
	for hy in [0.32, 1.52]:
		_bx(Vector3(0.012, 0.045, 0.42), _iron, Vector3(x + 0.056, y0 + hy, DOOR_Z - w * 0.5 + 0.2))
		_bx(Vector3(0.02, 0.07, 0.07), _iron, Vector3(x + 0.05, y0 + hy, DOOR_Z - w * 0.5 - 0.02))
	var hz := DOOR_Z + w * 0.5 - 0.14
	_bx(Vector3(0.012, 0.12, 0.08), _iron, Vector3(x + 0.03, y0 + 1.0, hz))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.042
	ring.outer_radius = 0.056
	ring.rings = 12
	ring.ring_segments = 6
	_piece(ring, _iron, Vector3(x + 0.05, y0 + 0.95, hz), Vector3(0, 0, PI * 0.5))
	_bx(Vector3(0.02, 0.025, 0.2), _iron, Vector3(x + 0.045, y0 + 1.12, hz - 0.02))    # latch bar
	_bx(Vector3(0.03, 0.06, 0.03), _iron, Vector3(x + 0.04, y0 + 1.12, hz + 0.1))      # keeper


## A lean-to hood over the door on two brackets, and a small lit iron lantern on an arm beside it.
## Seen from up the pier the door is nearly edge-on; the hood's silhouette and the lantern glow mark the way in.
func _hood_and_lantern() -> void:
	var x := WALL_X
	var top := 2.06
	var depth := 0.52
	var span := 1.34
	var slope := 0.32                                   # radians, falls towards the pier
	var hood := _bx(Vector3(depth, 0.04, span), _wood_dark, Vector3(x + depth * 0.5 * cos(slope), top - depth * 0.5 * sin(slope), DOOR_Z), Vector3(0, 0, -slope))
	hood.name = "DoorHood"
	_bx(Vector3(0.05, 0.08, span + 0.04), _frame, Vector3(x + depth * cos(slope) + 0.01, top - depth * sin(slope) - 0.01, DOOR_Z))  # limewashed fascia
	for s in [-1.0, 1.0]:
		var bz: float = DOOR_Z + s * (span * 0.5 - 0.08)
		_bx(Vector3(0.06, 0.06, 0.06), _wood_dark, Vector3(x + 0.03, top - 0.42, bz))                              # bracket foot
		_bx(Vector3(0.05, 0.05, 0.5), _wood_dark, Vector3(x + 0.19, top - 0.24, bz), Vector3(0, PI * 0.5, 0.72))  # diagonal strut
	_lantern(x, 1.78, DOOR_Z + 0.86 * 0.5 + 0.34)


## v6.1: Ops bakes the shack's gangway, door, hood, rope split and colliders (V61_PierShack_*, DOOR_PierShack), so
## main.gd keeps theirs and only adds our lantern beside it. The baked door's wall frame is our build frame turned
## by yaw +10.78 deg (DOOR_PierShack yaw -79.22, -Z forward = out of the door); its door sits on a 0.17 m step.
const V61_DOOR := Vector3(-2.201, 0.34, -26.059)
const V61_DOOR_YAW := -79.22
const V61_STEP := 0.17
func build_lantern_only(door := V61_DOOR, door_yaw_deg := V61_DOOR_YAW) -> void:
	rotation.y = deg_to_rad(door_yaw_deg + 90.0)       # local +X = out of the wall
	position = Vector3(door.x, 0.0, door.z)
	_lantern(0.0, 1.78 + V61_STEP, 0.86 * 0.5 + 0.34)


## iron arm off the wall right of the door (x = wall face, +X out), a square cage with warm glass, cap and ring
func _lantern(x: float, ly: float, lz: float) -> void:
	_bx(Vector3(0.36, 0.025, 0.025), _iron, Vector3(x + 0.18, ly + 0.36, lz))
	_bx(Vector3(0.025, 0.2, 0.025), _iron, Vector3(x + 0.015, ly + 0.28, lz))
	_bx(Vector3(0.012, 0.08, 0.012), _iron, Vector3(x + 0.34, ly + 0.31, lz))
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.62, 0.3)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.5, 0.16)
	glow.emission_energy_multiplier = 3.2
	_bx(Vector3(0.13, 0.17, 0.13), glow, Vector3(x + 0.34, ly + 0.14, lz))
	for cx in [-1.0, 1.0]:
		for cz in [-1.0, 1.0]:
			_bx(Vector3(0.018, 0.2, 0.018), _iron, Vector3(x + 0.34 + cx * 0.07, ly + 0.14, lz + cz * 0.07))
	_bx(Vector3(0.17, 0.03, 0.17), _iron, Vector3(x + 0.34, ly + 0.25, lz))
	_bx(Vector3(0.1, 0.04, 0.1), _iron, Vector3(x + 0.34, ly + 0.28, lz))
	_bx(Vector3(0.16, 0.03, 0.16), _iron, Vector3(x + 0.34, ly + 0.035, lz))
	var light := OmniLight3D.new()
	light.name = "DoorLantern"
	light.light_color = Color(1.0, 0.6, 0.28)
	light.light_energy = 1.4
	light.omni_range = 4.0
	light.omni_attenuation = 1.3
	light.shadow_enabled = false
	add_child(light)
	light.position = Vector3(x + 0.42, ly + 0.14, lz)

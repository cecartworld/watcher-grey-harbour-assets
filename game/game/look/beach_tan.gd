class_name GHBeachTan
extends RefCounted
## CEC 23 Oct: the whole Grey Harbour beach in the same light tan as the Bureau of Sand area (d257994).
## Layer only (Godot, no Blender / GLB edit): the TownGround meshes are rebuilt at runtime with the beach-sand
## vertex colours (light sand #3c2f23 + the near-black wet band #1f1b17 family, vertex alpha 1 = "plain") moved to
## one tan. Same shared town_period material, so GHCrosshatch still layers its soft sand hatch over it, and the
## Bureau's scattered shells / apron are untouched (the apron keeps its d257994 albedo; it reads tan from the Bureau's warm fill, the open beach gets a warmer albedo to match).
## Piers (plank kind), cliffs / hills (y > MAX_Y) and grass are left alone. Off: env GH_BEACH_TAN=0.
const TAN := Color(0.30, 0.23, 0.15)     # raw vertex-colour space; renders as the Bureau's light tan (#8a7660-ish)
const MAX_Y := 3.0                       # beach is at sea level; the 1d1a16 hills sit at y ~ 12
const SAND_KEYS := ["3c2f23", "1f1b17", "1f1c18", "1f1c17", "201c18", "1e1b17"]

static func enabled() -> bool:
	return OS.get_environment("GH_BEACH_TAN") != "0"

static func is_sand(c: Color, y: float) -> bool:
	return y <= MAX_Y and c.a > 0.95 and SAND_KEYS.has(c.to_html(false))

static func apply(main: Node3D) -> int:
	if not enabled() or main.has_meta("beach_tan"): return 0
	var town := main.get_node_or_null("Town")
	if town == null: return 0
	var n_changed := 0
	for n in town.get_children():
		if not (n is MeshInstance3D and String(n.name).begins_with("TownGround")): continue
		var mi := n as MeshInstance3D
		var src := mi.mesh as ArrayMesh
		if src == null: continue
		var dst := ArrayMesh.new(); var hit := 0
		var mats := []
		for si in src.get_surface_count():
			var a := src.surface_get_arrays(si)
			var col = a[Mesh.ARRAY_COLOR]
			if col != null and not col.is_empty():
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var pc: PackedColorArray = col
				for i in v.size():
					if is_sand(pc[i], (mi.global_transform * v[i]).y):
						pc[i] = Color(TAN.r, TAN.g, TAN.b, pc[i].a); hit += 1
				a[Mesh.ARRAY_COLOR] = pc
			dst.add_surface_from_arrays(src.surface_get_primitive_type(si), a)
			dst.surface_set_material(si, src.surface_get_material(si))
			mats.append(mi.get_surface_override_material(si))
		if hit == 0: continue
		mi.mesh = dst
		for si in mats.size(): mi.set_surface_override_material(si, mats[si])
		n_changed += hit
	main.set_meta("beach_tan", n_changed)
	return n_changed

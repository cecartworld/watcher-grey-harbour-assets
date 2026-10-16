class_name GHStorefronts
extends Node
## Storefront see-through (CEC 16 Oct, Cornelius's split fc6a02f, docs/v6/NOTES-2026-10-16-storefront-split.md).
##  * Times/Arcade WindowBacking + DoorBacking hidden; SF_Glass panes keep their alpha (main.gd skips "_Glass").
##  * Boards and shutters stay as designed (they only cover the boarded/shuttered windows).
##  * Near a door (NEAR m, one building at a time) a view-only copy of its interior stands world-aligned in its
##    shell (Ops' Room GLBs are world-aligned; the playable copy stays at its POCKET): no colliders, no music
##    zones, front wall faces and WindowCards stripped, so the people inside show through door and windows.
##    The door leaf is hidden (stands open) while you are close.
##  * Tavern (Cornelius b002007, inside the Chandlery shell): Tavern_Glass panes, Tavern_WindowBacking +
##    Tavern_DoorBacking hidden, Tavern_Door (hinged west, x -0.67) opens; its view also gets GHTavernDressing
##    (5 patrons + bartender Peg, Victrola + records) so it matches the playable Tavern.
## Disable with env GH_STOREFRONTS=0.
const NEAR := 14.0
const LEAF_OPEN := 4.5
const STRIP := 0.6          # front-wall band: faces within this of the door plane (room side) facing +/-z
var main: Node3D
var player: Node3D
var views := {}             # door -> view node
var active: Node = null

static func enabled() -> bool:
	return OS.get_environment("GH_STOREFRONTS") != "0"

static func attach(m: Node3D, p: Node3D) -> GHStorefronts:
	if not enabled(): return null
	var town := m.get_node_or_null("Town")
	if town:
		for b in ["Times", "Arcade", "Tavern"]:
			for part in ["_WindowBacking", "_DoorBacking"]:
				var nd := town.get_node_or_null(b + part) as Node3D
				if nd: nd.visible = false
	var s := GHStorefronts.new(); s.name = "Storefronts"; s.main = m; s.player = p
	m.add_child(s)
	return s

func _leaf(door: Node) -> Node3D:
	var town := main.get_node_or_null("Town")
	var pf := String(door.prefix)
	var b := "Times" if pf.contains("TIMES") else ("Arcade" if pf.contains("ARCADE") else ("Tavern" if pf.contains("TAVERN") else ""))
	return town.get_node_or_null(b + "_Door") as Node3D if town and b != "" else null

func _process(_dt: float) -> void:
	if main.get("indoors_lock"):
		return
	var best: Node = null; var bd := NEAR
	for d in main.get("interior_doors"):
		var dd := Vector2(player.global_position.x - d.DOOR.x, player.global_position.z - d.DOOR.z).length()
		if dd < bd: bd = dd; best = d
	if best != active:
		if active and views.has(active): views[active].visible = false
		active = best
		if active: show_view(active)
	for d in main.get("interior_doors"):
		var lf := _leaf(d)
		if lf: lf.visible = not (d == active and bd < LEAF_OPEN)

func show_view(door: Node) -> Node3D:
	if views.has(door):
		views[door].visible = true; return views[door]
	var ps := load(door.SCENE) as PackedScene
	if ps == null: return null
	var v := ps.instantiate() as Node3D
	v.name = "View_" + String(door.node_name)
	main.add_child(v)
	v.global_position = Vector3.ZERO
	await get_tree().process_frame               # let the room convert its materials / spawn its people
	for n in v.find_children("*", "CollisionObject3D", true, false): n.queue_free()   # bodies + music zones
	if String(door.prefix).contains("TAVERN") and v.get("patrons") != null:
		GHTavernDressing.apply(v)                # same 5 patrons + Peg + Victrola as the playable room
	var z: float = door.DOOR.z
	for mi in v.find_children("*", "MeshInstance3D", true, false): _strip(mi, z)
	views[door] = v
	print("[storefront] view of %s world-aligned (front stripped)" % door.title)
	return v

func _strip(mi: MeshInstance3D, door_z: float) -> void:
	var src := mi.mesh as ArrayMesh
	if src == null or mi.skin != null or String(mi.get_path()).contains("Patron"): return
	var xf := mi.global_transform
	var out := ArrayMesh.new(); var changed := false
	for i in src.get_surface_count():
		var mat := mi.get_active_material(i)
		if mat and String(mat.resource_name).contains("WindowCard"): changed = true; continue
		var a := src.surface_get_arrays(i)
		var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			for k in verts.size(): idx.append(k)
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var p0 := xf * verts[idx[t]]; var p1 := xf * verts[idx[t + 1]]; var p2 := xf * verts[idx[t + 2]]
			var nz := absf((p1 - p0).cross(p2 - p0).normalized().z)
			var front := maxf(p0.z, maxf(p1.z, p2.z)) < door_z + STRIP and minf(p0.z, minf(p1.z, p2.z)) > door_z - 1.5
			if front and nz > 0.6: changed = true; continue
			keep.append(idx[t]); keep.append(idx[t + 1]); keep.append(idx[t + 2])
		if keep.is_empty(): continue
		a[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(src.surface_get_primitive_type(i), a)
		out.surface_set_material(out.get_surface_count() - 1, mat)
	if changed:
		for k in mi.get_surface_override_material_count(): mi.set_surface_override_material(k, null)
		mi.mesh = out

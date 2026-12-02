extends "res://scripts/interior_room.gd"
## Keeper's quarters inside the lighthouse (CEC t361u). The GLB is the existing concept model
## (godot-pier/assets/lighthouse/lighthouse_interior.glb): door gap on Godot +Z, 64-tread spiral,
## glazed lamp room. This script only adds walk collision, a light, and a stair look spot.
## Known concept gaps left as built: no hatch in the lamp-room floor, the bed stays tucked
## behind the stair foot. CEC t362u places the desk chair and the logbook at runtime
## (the GLB is not edited): the chair's back faces the +Z door and its seat faces the desk,
## and the logbook sits on the desktop.
## The spiral is not a walk. Each tread is a 0.36 m board on a turning run; the shop step-up
## (0.42 m, straight probes) cannot climb that without a new stair rig. StairLook is the spot.


func _init_room() -> void:
	prefix = "INT_LIGHTHOUSE"
	json_path = "res://assets/lighthouse/INT_LIGHTHOUSE.json"
	bake_gain = 1.0


## The GLB has albedo materials, not a baked vertex-colour pass. Keep those colours and light them.
func _convert(m: StandardMaterial3D, _mi: MeshInstance3D) -> StandardMaterial3D:
	var sm := m.duplicate() as StandardMaterial3D
	var rn := m.resource_name
	if rn.contains("Glass"):
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED
		sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.disable_fog = true
		if sm.albedo_color.a > 0.3:
			sm.albedo_color.a = 0.35
		glass_mats.append(sm)
	elif sm.emission_enabled or rn.contains("Glow") or rn.contains("Ember"):
		sm.disable_fog = true
		sm.emission_energy_multiplier = maxf(sm.emission_energy_multiplier, 2.0)
		glow_mats.append(sm)
	else:
		sm.disable_fog = true
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		sm.albedo_color = Color(sm.albedo_color.r * bake_gain, sm.albedo_color.g * bake_gain, sm.albedo_color.b * bake_gain, sm.albedo_color.a)
	return sm


func _room_ready() -> void:
	_collision()
	_light()
	_stair_look()
	_place_keeper_furniture()


## Runtime only. The imported GLB keeps the build-script transforms.
func _place_keeper_furniture() -> void:
	var room := get_node_or_null("Room") as Node3D
	if room == null:
		return
	var desks: Array[MeshInstance3D] = []
	for n in room.find_children("*", "MeshInstance3D", true, false):
		var low := String(n.name).to_lower()
		if low.contains("desk") and not low.contains("chair"):
			desks.append(n)
	var back_mi := room.find_child("LH_Int_chairDesk", true, false) as MeshInstance3D
	if back_mi != null:
		var chair_root := back_mi.get_parent() as Node3D
		if chair_root == null:
			chair_root = back_mi
		var facing := _back_dir(back_mi)
		var yaw := atan2(facing.x, facing.z)
		chair_root.rotate_y(-yaw)
		var desk_ab := _union_aabb(desks)
		var chair_parts: Array[MeshInstance3D] = []
		if chair_root is MeshInstance3D:
			chair_parts.append(chair_root)
		for c in chair_root.find_children("*", "MeshInstance3D", true, false):
			chair_parts.append(c)
		var chair_ab := _union_aabb(chair_parts)
		if desk_ab.size.length() > 0.01 and chair_ab.size.length() > 0.01:
			var dx := desk_ab.get_center().x - chair_ab.get_center().x
			var dz := (desk_ab.position.z + desk_ab.size.z + 0.05) - chair_ab.position.z
			chair_root.global_position += Vector3(dx, 0.0, dz)
	var top := _desktop(desks)
	var log := room.find_child("LH_Int_Logbook", true, false) as MeshInstance3D
	var pages := room.find_child("LH_Int_LogbookPages", true, false) as MeshInstance3D
	if log != null and top.y > 0.05:
		var log_ab := log.global_transform * log.get_aabb()
		var delta := Vector3(top.x - log_ab.get_center().x, (top.y + 0.006) - log_ab.position.y, top.z - log_ab.get_center().z)
		log.global_position += delta
		if pages != null:
			pages.global_position += delta


func _back_dir(mi: MeshInstance3D) -> Vector3:
	var xf := mi.global_transform
	var verts: PackedVector3Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var ymin := INF
	var ymax := -INF
	for v in verts:
		var p: Vector3 = xf * v
		ymin = minf(ymin, p.y)
		ymax = maxf(ymax, p.y)
	var mid := (ymin + ymax) * 0.5
	var seat := Vector3.ZERO
	var back := Vector3.ZERO
	var ns := 0
	var nb := 0
	for v in verts:
		var p: Vector3 = xf * v
		if p.y >= mid:
			back += p
			nb += 1
		else:
			seat += p
			ns += 1
	if ns == 0 or nb == 0:
		return Vector3(0, 0, -1)
	var d := back / float(nb) - seat / float(ns)
	d.y = 0.0
	if d.length() < 0.001:
		return Vector3(0, 0, -1)
	return d.normalized()


func _union_aabb(nodes: Array) -> AABB:
	var u := AABB()
	var any := false
	for n in nodes:
		if not (n is MeshInstance3D):
			continue
		var mi := n as MeshInstance3D
		var ab: AABB = mi.global_transform * mi.get_aabb()
		if not any:
			u = ab
			any = true
		else:
			u = u.merge(ab)
	return u


## y is the desk's highest surface. xz stays on that top, toward the door side so the
## entered camera can see it past the chair.
func _desktop(desks: Array[MeshInstance3D]) -> Vector3:
	var foot := _union_aabb(desks)
	if foot.size.y < 0.05:
		return Vector3.ZERO
	var top_y := foot.position.y + foot.size.y
	return Vector3(lerpf(foot.position.x, foot.position.x + foot.size.x, 0.62), top_y, lerpf(foot.position.z, foot.position.z + foot.size.z, 0.62))


func set_exterior_spawn(p: Vector3) -> void:
	## leave() reads SpawnOut through empty_pos (room numbers used as world coordinates),
	## the same way the shop jsons store the quay-side spawn.
	empties[prefix + "_SpawnOut"] = {"godot": [p.x, p.y, p.z]}


func _collision() -> void:
	var body := StaticBody3D.new()
	body.name = "LighthouseInteriorCollision"
	add_child(body)
	var floor_cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 2.85
	cyl.height = 0.24
	floor_cs.shape = cyl
	floor_cs.position = Vector3(0, -0.12, 0)
	body.add_child(floor_cs)
	# Door gap faces +Z (model). Skip the wall segment that covers it. A lip past the
	# exit trigger stops a missed exit from dropping into the pocket.
	var door_a := atan2(0.8, 2.9)
	for i in 10:
		var a := TAU * float(i) / 10.0
		if absf(wrapf(a - door_a, -PI, PI)) < 0.5:
			continue
		var dir := Vector3(sin(a), 0, cos(a))
		var box := BoxShape3D.new()
		box.size = Vector3(1.4, 2.8, 0.4)
		var cs := CollisionShape3D.new()
		cs.shape = box
		cs.position = dir * 3.05 + Vector3(0, 1.4, 0)
		cs.rotation.y = a
		body.add_child(cs)
	var lip := CollisionShape3D.new()
	var lip_box := BoxShape3D.new()
	lip_box.size = Vector3(2.4, 2.8, 0.18)
	lip.shape = lip_box
	lip.position = Vector3(0.8, 1.4, 3.6)
	body.add_child(lip)


func _light() -> void:
	var l := OmniLight3D.new()
	l.name = "KeeperLight"
	l.light_color = Color(1.0, 0.78, 0.5)
	l.light_energy = 1.6
	l.omni_range = 9.0
	l.shadow_enabled = false
	l.position = Vector3(0.2, 2.4, 0.2)
	add_child(l)


func _stair_look() -> void:
	## First tread from build_lighthouse_interior.py, Godot axes (export Y-up): about (2.36, 0.22, -1.20).
	var hs := GHHotspot.new()
	hs.setup("Spiral stair", Vector3(2.15, 0.9, -1.05), Vector3(1.1, 1.8, 1.0),
		"A spiral stair climbs the wall. The treads are too narrow to walk.", "", true)
	add_child(hs)
	hs.name = "StairLook"

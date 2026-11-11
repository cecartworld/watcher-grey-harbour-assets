extends Node3D
## Ingrid v2: skirt and apron follow-through, same idea as Finkman v8's cape.
## Five skirt chains and three apron chains (name_01..03) on extra bones. The waist
## stays on the pelvis; the hem is no longer weighted to the thighs, so a stride
## cannot scissor the cloth. SpringBoneSimulator3D supplies the swing.
const SKIRT := ["skirt_r2", "skirt_r1", "skirt_c", "skirt_l1", "skirt_l2"]
const APRON := ["apron_r", "apron_c", "apron_l"]
var sim: SpringBoneSimulator3D

func _ready() -> void:
	var skel := _find_skel(self)
	if skel == null:
		push_warning("ingrid v2: no Skeleton3D")
		return
	sim = SpringBoneSimulator3D.new()
	sim.name = "ClothSpring"
	skel.add_child(sim)
	var chains: PackedStringArray = PackedStringArray(SKIRT + APRON)
	sim.set_setting_count(chains.size())
	for i in chains.size():
		var apron := i >= SKIRT.size()
		sim.set_root_bone_name(i, chains[i] + "_01")
		sim.set_end_bone_name(i, chains[i] + "_03")
		sim.set_extend_end_bone(i, true)
		sim.set_end_bone_length(i, 0.05)
		# Light swing. The skirt is a coarse single shell, so a hard spring
		# pulls neighbouring chains apart and the hem spikes.
		# Hem-only weights. A soft spring so the panel lags without leaving the body.
		sim.set_stiffness(i, 4.0 if apron else 7.0)
		sim.set_drag(i, 0.62 if apron else 0.78)
		sim.set_gravity(i, 0.22 if apron else 0.1)
		sim.set_radius(i, 0.01)
	# Small thigh spheres nudge the hem off a kicking boot. Radii stay under the
	# cloth's distance from the bone so the shell is not blown outward.
	for b in ["pelvis", "thigh_l", "thigh_r", "calf_l", "calf_r"]:
		if skel.find_bone(b) < 0:
			continue
		var col := SpringBoneCollisionSphere3D.new()
		col.name = "Col_" + b
		col.bone_name = b
		if b == "pelvis":
			col.set_radius(0.06)
		elif b.begins_with("thigh"):
			col.set_radius(0.04)
		else:
			col.set_radius(0.032)
		sim.add_child(col)
	for i in chains.size():
		sim.set_enable_all_child_collisions(i, true)

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var s := _find_skel(c)
		if s:
			return s
	return null

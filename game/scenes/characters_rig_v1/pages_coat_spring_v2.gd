extends Node3D
## Pages v2: lab-coat follow-through, copied from Finkman v8's five-chain cape.
## coat_{r2,r1,c,l1,l2}_01..03 hang from the pelvis. The chest stays on the spine;
## the hem is no longer weighted to the thighs. Sleeves stay on the arms.
const CHAINS := ["coat_r2", "coat_r1", "coat_c", "coat_l1", "coat_l2"]
var sim: SpringBoneSimulator3D

func _ready() -> void:
	var skel := _find_skel(self)
	if skel == null:
		push_warning("pages v2: no Skeleton3D")
		return
	sim = SpringBoneSimulator3D.new()
	sim.name = "CoatSpring"
	skel.add_child(sim)
	sim.set_setting_count(CHAINS.size())
	for i in CHAINS.size():
		sim.set_root_bone_name(i, CHAINS[i] + "_01")
		sim.set_end_bone_name(i, CHAINS[i] + "_03")
		sim.set_extend_end_bone(i, true)
		sim.set_end_bone_length(i, 0.07)
		sim.set_stiffness(i, 6.5)
		sim.set_drag(i, 0.75)
		sim.set_gravity(i, 0.12)
		sim.set_radius(i, 0.01)
	for b in ["pelvis"]:
		if skel.find_bone(b) < 0:
			continue
		var col := SpringBoneCollisionSphere3D.new()
		col.name = "Col_" + b
		col.bone_name = b
		col.set_radius(0.07)
		sim.add_child(col)
	for i in CHAINS.size():
		sim.set_enable_all_child_collisions(i, true)

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var s := _find_skel(c)
		if s:
			return s
	return null

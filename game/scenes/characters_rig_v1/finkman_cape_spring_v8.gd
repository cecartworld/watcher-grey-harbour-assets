extends Node3D
## Finkman v8: cheap cape follow-through using Godot's built-in SpringBoneSimulator3D.
## Five 3-bone cape chains (cape_{r2,r1,c,l1,l2}_01..03); the gull stays a separate mesh on the head bone.
const CHAINS := ["r2", "r1", "c", "l1", "l2"]
@export var stiffness := 2.5
@export var drag := 0.6
@export var gravity := 0.8
var sim: SpringBoneSimulator3D

func _ready() -> void:
	var skel := _find_skel(self)
	if skel == null:
		push_warning("finkman v8: no Skeleton3D"); return
	sim = SpringBoneSimulator3D.new()
	sim.name = "CapeSpring"
	skel.add_child(sim)
	sim.set_setting_count(CHAINS.size())
	for i in CHAINS.size():
		var c: String = CHAINS[i]
		sim.set_root_bone_name(i, "cape_%s_01" % c)
		sim.set_end_bone_name(i, "cape_%s_03" % c)
		sim.set_extend_end_bone(i, true)
		sim.set_end_bone_length(i, 0.08)
		sim.set_stiffness(i, stiffness)
		sim.set_drag(i, drag)
		sim.set_gravity(i, gravity)
		sim.set_radius(i, 0.02)
	for b in ["pelvis", "thigh_l", "thigh_r"]:
		if skel.find_bone(b) < 0: continue
		var col := SpringBoneCollisionSphere3D.new()
		col.name = "Col_" + b
		col.bone_name = b
		col.set_radius(0.09 if b == "pelvis" else 0.07)
		sim.add_child(col)
	for i in CHAINS.size():
		sim.set_enable_all_child_collisions(i, true)

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var s := _find_skel(c)
		if s: return s
	return null

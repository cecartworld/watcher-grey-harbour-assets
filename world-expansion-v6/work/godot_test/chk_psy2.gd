extends SceneTree
var n: Node3D
var f := 0
func _init() -> void:
	var cam := Camera3D.new(); root.add_child(cam); cam.position = Vector3(46, 1.75, 24)
	n = Node3D.new(); n.set_script(load("res://psycorp_rig.gd")); root.add_child(n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			print("RIG ", mi.name, " at ", mi.global_position, " ovr0 vcol=", (mi.get_surface_override_material(0) as StandardMaterial3D).vertex_color_use_as_albedo, " albedo=", (mi.get_surface_override_material(0) as StandardMaterial3D).albedo_color)
		var aabb := AABB()
		for mi in n.find_children("*", "MeshInstance3D", true, false): aabb = aabb.merge(mi.global_transform * mi.get_aabb()) if aabb.size != Vector3.ZERO else mi.global_transform * mi.get_aabb()
		print("AABB ", aabb)
		return true
	return false

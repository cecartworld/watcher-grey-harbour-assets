extends SceneTree
func _init() -> void:
	var s: Node = (load("res://assets/psycorp_rig_v6.glb") as PackedScene).instantiate()
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = mi.mesh
		for i in m.get_surface_count():
			var mat := m.surface_get_material(i) as BaseMaterial3D
			print("SURF ", mi.name, " ", i, " ", mat.resource_name, " vcol_albedo=", mat.vertex_color_use_as_albedo, " emis=", mat.emission_enabled, " ", mat.emission, " tris=", m.surface_get_array_len(i) / 3 if m.surface_get_array_index_len(i) == 0 else m.surface_get_array_index_len(i) / 3)
	quit()

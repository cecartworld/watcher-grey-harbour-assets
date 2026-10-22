extends SceneTree
## SHADING_SPEC toon test overlay: converts only Main pier deck/posts surfaces, never touches meshes, remove() restores.
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var ok := true
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 20: await process_frame
	var m: Node3D = world.main
	var lib: Node3D = m
	var deck: MeshInstance3D = m.get_node("Harbour/GH_PierDeck")
	var main_deck: MeshInstance3D = m.get_node("LibraryPier/Lib_PierDeck")   # shares the mesh + material: must stay as is
	var mesh_before := deck.mesh; var faces_before := deck.mesh.get_faces().size()
	var prev0 := deck.get_surface_override_material(0); var main_mat := main_deck.get_active_material(0)
	var r := GHToonPierTest.apply(m)
	print("[toon test] ", r)
	ok = ok and r.converted > 0
	ok = ok and deck.mesh == mesh_before and deck.mesh.get_faces().size() == faces_before
	ok = ok and main_deck.get_active_material(0) == main_mat           # other pier using the same material untouched
	ok = ok and (lib.get_node_or_null("ToonTestFog") is FogVolume) == (RenderingServer.get_current_rendering_method() == "forward_plus")
	GHToonPierTest.remove(m)
	ok = ok and deck.get_surface_override_material(0) == prev0 and lib.get_node_or_null("ToonTestFog") == null
	print("PASS" if ok else "FAIL", " test_toon_pier")
	quit(0 if ok else 1)

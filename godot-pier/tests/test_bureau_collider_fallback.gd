extends SceneTree
## Bureau colliders. v6: if a later Ops delivery drops GH_COL_V5_Bureau_* from the world colliders, bureau_of_sand.gd
## keeps the castle GLB's own hulls (one per name). v6.1 (Ops fix 5): the castle GLB has no hulls at all, so the
## Bureau relies on the world set: check the 14 GH_COL_V5_Bureau_* are in town_colliders_v6.glb, and (if the GLB
## still has hulls, as in v6) that the fallback keeps all 14 when there is no TownColliders.
##   godot --headless --path . -s res://tests/test_bureau_collider_fallback.gd
func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var cols := (load("res://assets/town/town_colliders_v6.glb") as PackedScene).instantiate()
	var world := cols.find_children("*V5_Bureau_*", "StaticBody3D", true, false).size()
	cols.free()
	var castle := (load("res://assets/bureau/bureau_of_sand.glb") as PackedScene).instantiate()
	var glb := castle.find_children("*", "StaticBody3D", true, false).size()
	castle.free()
	var host := Node3D.new()
	host.name = "Host"
	root.add_child(host)
	var b := Node3D.new()
	b.set_script(load("res://scripts/bureau_of_sand.gd"))
	host.add_child(b)
	b.build(null, 9999.0)
	var n := (b.get_node("Castle") as Node).find_children("*", "StaticBody3D", true, false).size()
	print("world GH_COL_V5_Bureau_* %d (want 14); castle GLB hulls %d (v6: 14, v6.1: 0)" % [world, glb])
	print("fallback (no TownColliders): kept %d castle hulls, %d bodies in the castle" % [b.castle_hulls_kept, n])
	var ok: bool = world == 14 and ((glb == 0 and n == 0) or (glb > 0 and b.castle_hulls_kept == 14 and n == 14))
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit()

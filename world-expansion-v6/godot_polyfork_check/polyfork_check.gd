extends SceneTree

func _init() -> void:
	var root := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	var glb := root.path_join("polyfork/harbour-polyfork-props.glb")
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(glb, state)
	if err != OK:
		print("GLB_FAIL ", err)
		quit(1)
		return
	var scene := doc.generate_scene(state)
	var names: PackedStringArray = []
	_collect(scene, names)
	var need := [
		"PF_HarbourProps", "PF_Barrel", "PF_Anchor", "PF_Buoy",
		"PF_NavBeacon", "PF_HarbourFish", "PF_NetRack",
	]
	var missing := false
	for n in need:
		if names.find(n) < 0:
			print("MISSING ", n)
			missing = true
	print("NODES ", names.size())
	var out := root.path_join("polyfork/harbour-polyfork-godot.json")
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"glb": "polyfork/harbour-polyfork-props.glb",
		"nodes": names.size(),
		"missing": missing,
		"has_barrel": names.find("PF_Barrel") >= 0,
		"has_fish": names.find("PF_HarbourFish") >= 0,
		"has_buoy": names.find("PF_Buoy") >= 0,
	}, "  "))
	f.close()
	scene.free()
	quit(1 if missing else 0)

func _collect(n: Node, names: PackedStringArray) -> void:
	names.append(n.name)
	for c in n.get_children():
		_collect(c, names)

extends SceneTree
## Headless: godot --path game -s res://tests/test_small_ship.gd
## CEC t232u: the under-keel cable is level with the bow, and two side-on sails sit on the mast.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	var ps := load("res://assets/props/dressing/q_small_ship_sailed.glb") as PackedScene
	ok(ps != null, "sailed hull loads")
	if ps == null:
		quit(1); return
	var scn := ps.instantiate()
	root.add_child(scn)
	var hull: PackedVector3Array = PackedVector3Array()
	var sails := 0
	var sail_y := Vector2(INF, -INF)
	for mi in scn.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		if mesh == null or mesh.get_surface_count() == 0: continue
		var verts: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var xf := (mi as Node3D).global_transform
		var nm := String(mi.name).to_lower()
		if nm.contains("sail"):
			sails += 1
			var mat := mesh.surface_get_material(0) as StandardMaterial3D
			# glTF baseColorFactor is linear; Godot's albedo_color is the sRGB view of it (about 0.91 for 0.80).
			ok(mat != null and mat.albedo_color.r > 0.85 and mat.albedo_color.r < 0.96 and mat.albedo_color.b < mat.albedo_color.r, "%s canvas albedo %s" % [mi.name, mat.albedo_color if mat else "none"])
			for v in verts:
				var y: float = (xf * v).y
				sail_y.x = minf(sail_y.x, y); sail_y.y = maxf(sail_y.y, y)
		else:
			for v in verts:
				hull.append(xf * v)
	ok(sails == 2, "two sail meshes (%d)" % sails)
	ok(hull.size() > 1000, "hull vertices present (%d)" % hull.size())
	var min_y := INF; var max_y := -INF; var min_x := INF; var max_x := -INF
	for v in hull:
		min_y = minf(min_y, v.y); max_y = maxf(max_y, v.y)
		min_x = minf(min_x, v.x); max_x = maxf(max_x, v.x)
	# The old cable bottomed near y 0. The leveled keel sits with the barrel bottoms (~0.43).
	ok(min_y > 0.35, "keel no longer hangs below the hull (min y %.3f)" % min_y)
	var span := max_x - min_x
	var bow_y := INF; var stern_y := INF
	for v in hull:
		if v.x < min_x + span * 0.18: bow_y = minf(bow_y, v.y)
		if v.x > max_x - span * 0.18: stern_y = minf(stern_y, v.y)
	ok(absf(bow_y - stern_y) < 0.04, "bow and stern keel match (bow %.3f stern %.3f)" % [bow_y, stern_y])
	ok(sail_y.x > min_y and sail_y.y < max_y + 0.02, "sails sit inside the mast height (%.2f..%.2f)" % [sail_y.x, sail_y.y])
	# CEC 2 Dec: this hull is no longer dressed. The Sea Scorpions canoe uses the old anchor.
	ok(not GHPropDressing.PROPS.has("small_ship"), "barrel ship is not spawned")
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)

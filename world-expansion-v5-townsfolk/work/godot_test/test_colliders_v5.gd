extends SceneTree
## TEMPORARY collider check for the v5 pier fix, beach-boardwalk ramps and the Bureau of Sand (NOT godot-pier).
## godot --headless --path . --fixed-fps 60 -s test_colliders_v5.gd -- <colliders.glb> <out.json>
var args: PackedStringArray
var frame := 0
var res := {}
var cols: Node
var walkers := []
var t := 0.0

func _initialize() -> void:
	args = OS.get_cmdline_user_args()

func _bxy(x: float, y: float, h := 0.0) -> Vector3:   # Blender XY -> Godot
	return Vector3(x, h, -y)

func _ray(x: float, y: float, top := 6.0) -> float:
	var q := PhysicsRayQueryParameters3D.create(_bxy(x, y, top), _bxy(x, y, -8.0))
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if hit else -99.0

func _ray_name(x: float, y: float) -> String:
	var q := PhysicsRayQueryParameters3D.create(_bxy(x, y, 6.0), _bxy(x, y, -8.0))
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	return String(hit.collider.get_parent().name if hit.collider.get_parent() else hit.collider.name) if hit else "-"

func _profile(a: Vector2, b: Vector2, n: int) -> Dictionary:
	var hs := []; var maxstep := 0.0; var prev := -99.0
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		var h := _ray(p.x, p.y)
		hs.append(snappedf(h, 0.001))
		if prev > -90 and h > -90: maxstep = max(maxstep, abs(h - prev))
		prev = h
	return {"max_step_per_5cm": snappedf(maxstep, 0.001), "heights": hs}

func _walker(name: String, a: Vector2, b: Vector2, h: float) -> void:
	var body := CharacterBody3D.new(); body.name = name
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.3; cap.height = 1.75; cs.shape = cap
	cs.position.y = 0.875; body.add_child(cs); root.add_child(body)
	body.global_position = _bxy(a.x, a.y, h + 0.05); body.floor_snap_length = 0.3; body.floor_max_angle = deg_to_rad(46)
	walkers.append({"b": body, "to": _bxy(b.x, b.y), "from": body.global_position, "min_y": 99.0, "max_y": -99.0, "done": -1.0, "name": name})

func _process(delta: float) -> bool:
	frame += 1
	if frame == 1:
		var path := args[0] if args.size() > 0 else "res://assets/harbour-world-v5-colliders.glb"
		cols = (load(path) as PackedScene).instantiate(); root.add_child(cols)
		var b := (load("res://assets/bureau_of_sand.glb") as PackedScene).instantiate() if path.find("v4") >= 0 else null
		var bodies := cols.find_children("*", "StaticBody3D", true, false)
		var shapes := cols.find_children("*", "CollisionShape3D", true, false)
		var meshes := cols.find_children("*", "MeshInstance3D", true, false)
		var v5 := []
		for s in bodies:
			if String(s.name).find("V5") >= 0 or String(s.get_parent().name).find("V5") >= 0: v5.append(String(s.get_parent().name if String(s.name).begins_with("StaticBody") else s.name))
		var kinds := {}
		for s in shapes: kinds[s.shape.get_class()] = kinds.get(s.shape.get_class(), 0) + 1
		res["glb"] = path; res["static_bodies"] = bodies.size(); res["shapes"] = kinds; res["leftover_meshes"] = meshes.size(); res["v5_bodies"] = v5
		return false
	if frame == 3:
		# pier root: joint, deck, the seam between them, cheeks, the water beside the deck
		var pr := {}
		for p in [[0.0, -17.2], [1.9, -16.8], [-1.9, -16.8], [0.0, -16.02], [0.0, -15.98], [0.0, -15.0], [0.0, -10.0], [1.8, -16.2], [-1.8, -16.2], [1.8, -15.5], [0.0, 45.5]]:
			pr["%s,%s" % [p[0], p[1]]] = [snappedf(_ray(p[0], p[1]), 0.001), _ray_name(p[0], p[1])]
		res["pier_rays_blender_xy"] = pr
		res["pier_seam_profile"] = _profile(Vector2(0, -19.0), Vector2(0, -13.0), 120)
		# boardwalk edges where the v4 boy / woman got stuck, crossed perpendicular (5 cm samples)
		res["boardwalk_profiles"] = {
			"boy_29.75,-26.75": _profile(Vector2(30.6, -25.6), Vector2(29.2, -28.6), 70),
			"boy_26.4,-28.5": _profile(Vector2(25.6, -27.4), Vector2(27.4, -30.4), 70),
			"woman_25.5,-31.55": _profile(Vector2(24.6, -32.8), Vector2(26.0, -30.0), 70),
			"bw2_cross": _profile(Vector2(25.0, -28.6), Vector2(27.6, -31.0), 70)}
		res["bureau_rays"] = {"centre": [snappedf(_ray(46.8, -32.6), 0.001), _ray_name(46.8, -32.6)], "beside_2m": [snappedf(_ray(44.8, -32.0), 0.001), _ray_name(44.8, -32.0)]}
		# walkers: quay -> pier, beach -> across the boardwalk at the stuck points, beach -> into the Bureau
		_walker("quay_to_pier", Vector2(0, -20.0), Vector2(0, -8.0), 0.0)
		_walker("pier_to_quay", Vector2(0.4, -10.0), Vector2(0.4, -21.0), 0.0)
		_walker("cross_bw_boy1", Vector2(30.9, -25.3), Vector2(29.0, -29.0), _ray(30.9, -25.3))
		_walker("cross_bw_boy2", Vector2(25.4, -27.0), Vector2(27.6, -30.8), _ray(25.4, -27.0))
		_walker("cross_bw_woman", Vector2(24.4, -33.2), Vector2(26.2, -29.6), _ray(24.4, -33.2))
		_walker("into_bureau", Vector2(44.6, -31.2), Vector2(46.8, -32.6), _ray(44.6, -31.2))
		return false
	if frame > 3:
		t += delta
		for w in walkers:
			var b: CharacterBody3D = w.b
			var to: Vector3 = w.to; var d := Vector3(to.x - b.global_position.x, 0, to.z - b.global_position.z)
			var v := Vector3.ZERO
			if d.length() > 0.15 and w.done < 0: v = d.normalized() * 1.6
			elif w.done < 0: w.done = t
			b.velocity = Vector3(v.x, b.velocity.y - 9.8 * delta if not b.is_on_floor() else -0.1, v.z)
			b.move_and_slide()
			w.min_y = min(w.min_y, b.global_position.y); w.max_y = max(w.max_y, b.global_position.y)
		if t > 12.0:
			var wr := {}
			for w in walkers:
				var b: CharacterBody3D = w.b
				var to: Vector3 = w.to
				wr[w.name] = {"reached_s": snappedf(w.done, 0.01), "end_dist_m": snappedf(Vector2(b.global_position.x - to.x, b.global_position.z - to.z).length(), 0.01),
					"min_y": snappedf(w.min_y, 0.01), "max_y": snappedf(w.max_y, 0.01), "end_blender_xy": [snappedf(b.global_position.x, 0.01), snappedf(-b.global_position.z, 0.01)]}
			res["walkers"] = wr
			var out := args[1] if args.size() > 1 else "res://colliders_v5.json"
			var f := FileAccess.open(out, FileAccess.WRITE); f.store_string(JSON.stringify(res, " ")); f.close()
			print("COLCHECK ", JSON.stringify(res))
			return true
	return false

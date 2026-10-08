extends SceneTree
## TEMPORARY check of the Bureau of Sand doorway colliders (v5.1) - NOT godot-pier.
## godot --headless --path . --fixed-fps 60 -s test_bureau_door.gd -- <colliders.glb> <crab_lunch_route.json> <out.json>
var args: PackedStringArray
var frame := 0
var res := {}
var walkers := []
var t := 0.0
var X: Transform3D            # castle-local (Blender xyz) -> Godot world, built from crab_lunch_route.json castle_root

func _initialize() -> void:
	args = OS.get_cmdline_user_args()

func L(lx: float, ly: float, lz: float) -> Vector3:
	return X * Vector3(lx, lz, -ly)

func _hray(a: Vector3, b: Vector3) -> Array:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit: return ["clear", -1.0]
	var n: String = String(hit.collider.get_parent().name if String(hit.collider.name).begins_with("StaticBody") else hit.collider.name)
	return [n, snappedf(a.distance_to(hit.position), 0.001)]

func _walker(name: String, pts: Array, radius: float, height: float, speed: float) -> void:
	var body := CharacterBody3D.new(); body.name = name
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = radius; cap.height = height; cs.shape = cap
	cs.position.y = height / 2.0; body.add_child(cs); root.add_child(body)
	body.safe_margin = 0.001
	body.collision_layer = 2; body.collision_mask = 1        # walkers ignore each other (only the static world)
	body.floor_snap_length = 0.05 if radius < 0.1 else 0.3; body.floor_max_angle = deg_to_rad(46)
	body.global_position = pts[0] + Vector3(0, 0.01, 0)
	walkers.append({"b": body, "pts": pts, "i": 1, "speed": speed, "done": -1.0, "name": name, "min_y": 99.0, "max_y": -99.0, "best": 99.0, "last_move": 0.0, "lastp": body.global_position})

func _process(delta: float) -> bool:
	frame += 1
	if frame == 1:
		var cols: Node = (load(args[0]) as PackedScene).instantiate(); root.add_child(cols)
		var R: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
		var cr: Dictionary = R["castle_root"]; var p: Array = cr["position_godot"]
		X = Transform3D(Basis(Vector3.UP, deg_to_rad(float(cr["yaw_deg_godot"]))), Vector3(p[0], p[1], p[2]))
		var dg: Array = R["doorway"]["godot"]; var dl: Array = R["doorway"]["local_centre"]
		res["transform_check_m"] = snappedf(L(dl[0], dl[1], dl[2]).distance_to(Vector3(dg[0], dg[1], dg[2])), 0.0001)
		var bodies := cols.find_children("*", "StaticBody3D", true, false)
		var names := []
		for s in bodies:
			var n := String(s.get_parent().name if String(s.name).begins_with("StaticBody") else s.name)
			if n.find("Bureau") >= 0: names.append(n)
		res["bureau_bodies"] = names
		res["lunch"] = R
		return false
	if frame == 3:
		var R: Dictionary = res["lunch"]; res.erase("lunch")
		# horizontal rays at crab height (local z 0.16 = 6 cm above the threshold) from 0.5 m outside toward the back of the office
		res["rays"] = {
			"door_centre_z0.16": _hray(L(0, -0.8, 0.16), L(0, 0.0, 0.16)),
			"door_edge_x0.05_z0.16": _hray(L(0.05, -0.8, 0.16), L(0.05, 0.0, 0.16)),
			"door_top_z0.28(lintel)": _hray(L(0, -0.8, 0.28), L(0, 0.0, 0.28)),
			"wall_x0.20_z0.16": _hray(L(0.20, -0.8, 0.16), L(0.20, 0.0, 0.16)),
			"wall_x-0.30_z0.30": _hray(L(-0.30, -0.8, 0.30), L(-0.30, 0.0, 0.30)),
			"side_wall_x-0.9_z0.2": _hray(L(-0.9, 0.0, 0.2), L(-0.1, 0.0, 0.2)),
			"back_wall_y0.9_z0.2": _hray(L(0.0, 0.9, 0.2), L(0.0, 0.1, 0.2)),
			"roof_down_z1.2": _hray(L(-0.2, 0.0, 1.2), L(-0.2, 0.0, 0.0))}
		var prof := {}
		for xx in [0.0, 0.08, 0.12]:
			var hs := []
			for i in 71:
				var yy := -0.25 - 0.01 * i
				var q := PhysicsRayQueryParameters3D.create(L(xx, yy, 1.5), L(xx, yy, -1.0))
				var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
				hs.append(snappedf((X.affine_inverse() * hit.position).y, 0.001) if hit else -9.0)
			prof["x%s" % xx] = hs
		res["top_profile_local_z_y-0.25_to_-0.95"] = prof
		var mg := {}
		for s in root.find_children("*", "CollisionShape3D", true, false):
			if String(s.get_parent().get_parent().name).find("Bureau_Ramp") >= 0 or String(s.get_parent().name).find("Bureau_Ramp") >= 0: mg["ramp_shape"] = [s.shape.get_class(), s.shape.margin]
		res["shape_margin"] = mg
		var hr := {}
		for zz in [0.105, 0.11, 0.12, 0.135]:
			hr["z%s" % zz] = _hray(L(0.0, -0.36, zz), L(0.0, -0.75, zz))
		res["hrays_out_from_door"] = hr
		var ss := PhysicsShapeQueryParameters3D.new(); var sp := SphereShape3D.new(); sp.radius = 0.03; ss.shape = sp
		var sc := {}
		for yy in [-0.40, -0.44, -0.46, -0.48, -0.50]:
			ss.transform = Transform3D(Basis(), L(0.0, yy, 0.135))
			var hits := root.get_world_3d().direct_space_state.intersect_shape(ss, 8)
			var nn := []
			for h in hits: nn.append(String(h.collider.get_parent().name if String(h.collider.name).begins_with("StaticBody") else h.collider.name))
			sc["y%s" % yy] = nn
		res["sphere_r0.03_at_z0.135"] = sc
		res["physics_engine"] = ProjectSettings.get_setting("physics/3d/physics_engine")
		for nm in R["crabs"]:
			var wp := []
			for q in R["crabs"][nm]["waypoints_godot"]: wp.append(Vector3(q[0], q[1], q[2]))
			var back := wp.duplicate(); back.reverse()
			var sh: String = nm.replace("BureauCrab_", "")
			_walker("crab_out_" + sh, wp, 0.035, 0.085, 0.15)          # crab-sized capsule (Carapace ~0.08 m tall)
			_walker("crab_back_" + sh, back, 0.035, 0.085, 0.15)
		# player-sized capsule tries to walk in through the door: must be stopped outside
		_walker("player_into_door", [L(0, -1.4, 0.05), L(0, -0.1, 0.11)], 0.3, 1.75, 1.6)
		# crab-sized walker aimed at the solid front wall beside the door: must be stopped
		_walker("crab_into_wall_from_plinth_top", [L(0.25, -0.45, 0.11), L(0.25, -0.1, 0.11)], 0.035, 0.085, 0.15)
		return false
	if frame > 3:
		t += delta
		for w in walkers:
			var b: CharacterBody3D = w.b
			var pts: Array = w.pts
			var to: Vector3 = pts[w.i]; var d := Vector3(to.x - b.global_position.x, 0, to.z - b.global_position.z)
			var v := Vector3.ZERO
			if w.done < 0:
				if d.length() < 0.02:
					if w.i == pts.size() - 1: w.done = t
					else: w.i += 1
				else: v = d.normalized() * w.speed
			b.velocity = Vector3(v.x, b.velocity.y - 9.8 * delta if not b.is_on_floor() else -0.05, v.z)
			b.move_and_slide()
			w.min_y = min(w.min_y, b.global_position.y); w.max_y = max(w.max_y, b.global_position.y)
			var fin: Vector3 = pts[pts.size() - 1]
			w.best = min(w.best, Vector2(b.global_position.x - fin.x, b.global_position.z - fin.z).length())
		if t > 30.0:
			var wr := {}
			for w in walkers:
				var b: CharacterBody3D = w.b
				var pts: Array = w.pts; var fin: Vector3 = pts[pts.size() - 1]
				var lp: Vector3 = X.affine_inverse() * b.global_position
				wr[w.name] = {"reached_s": snappedf(w.done, 0.01), "waypoint_reached": w.i, "of": pts.size() - 1,
					"end_dist_m": snappedf(Vector2(b.global_position.x - fin.x, b.global_position.z - fin.z).length(), 0.003),
					"min_y": snappedf(w.min_y, 0.003), "max_y": snappedf(w.max_y, 0.003),
					"end_local_xy": [snappedf(lp.x, 0.003), snappedf(-lp.z, 0.003)]}
			res["walkers"] = wr
			var f := FileAccess.open(args[2], FileAccess.WRITE); f.store_string(JSON.stringify(res, " ")); f.close()
			print("DOORCHECK ", JSON.stringify(res))
			return true
	return false

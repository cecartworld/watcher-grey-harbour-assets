extends SceneTree
## v6.2 Nipper scale check (headless): both lunch crabs at their bureau_of_sand.json desk transforms, *_LunchBreak sampled
## at 24 fps over the 56 s loop (seek), root-bone world positions -> min Nipper-Pinchley distance and Nipper's seat error.
## cases: v61 GLB at node scale 0.85 (no fix), v61 + the runtime unscale godot-pier does, v62 GLB at scale 1.0 (baked).
var B: Dictionary
var L: Dictionary
func crab(glb: String, nm: String, sc: float, unscale: bool) -> Array:
	var c: Dictionary = {}
	for cc in B["crabs"]:
		if cc["name"] == nm: c = cc
	var node := (load(glb) as PackedScene).instantiate() as Node3D
	root.add_child(node)
	var pg: Array = c["position_godot"]
	print("node in tree ", node.is_inside_tree())
	node.global_position = Vector3(pg[0], pg[1], pg[2]); node.global_rotation_degrees = Vector3(0, float(c["yaw_deg_godot"]), 0)
	node.scale = Vector3.ONE * sc
	var anim := node.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var sk := node.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var an := nm + "_LunchBreak"
	var a := anim.get_animation(an); a.length = 56.0; a.loop_mode = Animation.LOOP_NONE
	if unscale:
		for tr in a.get_track_count():
			if a.track_get_type(tr) == Animation.TYPE_POSITION_3D and a.track_get_path(tr).get_concatenated_subnames() == sk.get_bone_name(0):
				for k in a.track_get_key_count(tr): a.track_set_key_value(tr, k, (a.track_get_key_value(tr, k) as Vector3) / sc)
	anim.play(an)
	var pts: Array = []
	for f in 1344:
		anim.seek(f / 24.0, true)
		pts.append(sk.global_transform * sk.get_bone_global_pose(0).origin)
	var aabb := AABB()
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		aabb = (mi as MeshInstance3D).get_aabb()
	node.queue_free()
	return [pts, aabb.size * sc]
func _initialize() -> void:
	print("in_tree ", root.is_inside_tree())
	call_deferred("run")
func run() -> void:
	B = JSON.parse_string(FileAccess.get_file_as_string("res://bureau_of_sand.json"))
	L = JSON.parse_string(FileAccess.get_file_as_string("res://crab_lunch_route.json"))
	var res := {}
	var P: Array = crab("res://crabs/BureauCrab_Pinchley.glb", "BureauCrab_Pinchley", 1.0, false)
	var seat: Array = L["lunch_spot"]["seats"]["BureauCrab_Nipper"]["godot"]
	var seat_v := Vector3(seat[0], seat[1], seat[2])
	for case_ in [["v61_scale085_nofix", "res://crabs/BureauCrab_Nipper_v61.glb", 0.85, false], ["v61_scale085_runtime_unscale", "res://crabs/BureauCrab_Nipper_v61.glb", 0.85, true],
			["v62_baked_scale1", "res://crabs/BureauCrab_Nipper.glb", 1.0, false]]:
		var N: Array = crab(case_[1], "BureauCrab_Nipper", case_[2], case_[3])
		var md := 99.0; var mt := 0.0
		for i in 1344:
			var d: float = Vector2((N[0][i] as Vector3).x - (P[0][i] as Vector3).x, (N[0][i] as Vector3).z - (P[0][i] as Vector3).z).length()
			if d < md: md = d; mt = i / 24.0
		var at_seat: Vector3 = N[0][int(28.0 * 24)]
		res[case_[0]] = {"min_gap_m": snappedf(md, 0.001), "at_s": snappedf(mt, 0.01), "seat_error_m_at_28s": snappedf(Vector2(at_seat.x - seat_v.x, at_seat.z - seat_v.z).length(), 0.001),
			"mesh_size_world": [snappedf(N[1].x, 0.001), snappedf(N[1].y, 0.001), snappedf(N[1].z, 0.001)]}
	print("NIPPER62 ", JSON.stringify(res))
	var f := FileAccess.open("res://nipper62_report.json", FileAccess.WRITE); f.store_string(JSON.stringify(res, " "))
	quit(0)

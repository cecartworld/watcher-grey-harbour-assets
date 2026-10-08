extends SceneTree
# Headless import check for Grey Harbour v4 assets (temp project, NOT godot-pier).
var frames := 0
var world: Node3D
var results := {}
func _initialize() -> void:
	world = Node3D.new(); root.add_child(world)
	var col: Node = (load("res://assets/harbour-world-v4-colliders.glb") as PackedScene).instantiate()
	world.add_child(col)
	var bodies := col.find_children("*", "StaticBody3D", true, false)
	var shapes := col.find_children("*", "CollisionShape3D", true, false)
	var meshes := col.find_children("*", "MeshInstance3D", true, false)
	var conv := 0; var tri := 0
	for s in shapes:
		var sh = (s as CollisionShape3D).shape
		if sh is ConvexPolygonShape3D: conv += 1
		elif sh is ConcavePolygonShape3D: tri += 1
	results["colliders"] = {"static_bodies": bodies.size(), "shapes": shapes.size(), "convex": conv, "trimesh": tri, "leftover_meshes": meshes.size()}
	var npcs := {}
	for f in DirAccess.get_files_at("res://assets"):
		if not f.ends_with(".glb") or f.begins_with("harbour"): continue
		var n: Node = (load("res://assets/" + f) as PackedScene).instantiate()
		var ap := n.find_children("*", "AnimationPlayer", true, false)
		var sk := n.find_children("*", "Skeleton3D", true, false)
		npcs[f] = {"anims": (ap[0] as AnimationPlayer).get_animation_list() if ap.size() else [], "bones": (sk[0] as Skeleton3D).get_bone_count() if sk.size() else 0,
			"walk_len": (ap[0] as AnimationPlayer).get_animation((ap[0] as AnimationPlayer).get_animation_list()[1]).length if ap.size() else 0}
		n.free()
	results["townsfolk"] = npcs
func _physics_process(_delta: float) -> bool:
	frames += 1
	if frames < 3: return false
	var wp = JSON.parse_string(FileAccess.get_file_as_string("res://assets/waypoints.json"))
	var space := world.get_world_3d().direct_space_state
	var rep := {}
	for r in wp["routes"]:
		var hit := 0; var miss := []; var worst := 0.0
		for p in r["points"]:
			var v := Vector3(p[0], p[1], p[2])
			var q := PhysicsRayQueryParameters3D.create(v + Vector3(0, 2.0, 0), v + Vector3(0, -3.0, 0))
			var h := space.intersect_ray(q)
			if h.is_empty():
				miss.append(p)
			else:
				hit += 1; worst = max(worst, abs(h["position"].y - v.y))
		rep[r["id"]] = {"points": r["points"].size(), "ground_hits": hit, "misses": miss.slice(0, 4), "max_dy": snappedf(worst, 0.01)}
	results["waypoint_ground_rays"] = rep
	print("GODOT_TEST ", JSON.stringify(results))
	quit(0)
	return true

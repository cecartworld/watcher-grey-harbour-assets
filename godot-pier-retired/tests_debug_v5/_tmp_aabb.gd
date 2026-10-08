extends SceneTree
func _initialize():
	var s = (load("res://assets/town/town_colliders_v5.glb") as PackedScene).instantiate()
	root.add_child(s)
	var pat := OS.get_environment("PAT")
	for b in s.find_children("*", "StaticBody3D", true, false):
		var n := String(b.name)
		if not n.match(pat): continue
		for c in b.find_children("*", "CollisionShape3D", true, false):
			var sh = c.shape
			var pts = []
			if sh is ConvexPolygonShape3D: pts = sh.points
			var bb := AABB(); var first := true
			var ws := []
			for p in pts:
				var w: Vector3 = c.global_transform * p
				ws.append("(%.2f,%.2f,%.2f)" % [w.x, w.y, w.z])
				if first: bb = AABB(w, Vector3.ZERO); first = false
				else: bb = bb.expand(w)
			print("%-28s x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f  pts %d %s" % [n, bb.position.x, bb.end.x, bb.position.y, bb.end.y, bb.position.z, bb.end.z, pts.size(), " ".join(ws) if pts.size() <= 16 else ""])
	quit()

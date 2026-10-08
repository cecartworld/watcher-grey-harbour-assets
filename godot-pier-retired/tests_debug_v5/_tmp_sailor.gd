extends SceneTree
var main: Node
var s
var t := 0.0
var last := {}
func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
func _physics_process(delta: float) -> bool:
	t += delta
	if s == null:
		if t > 0.3:
			s = main.get_node("Townsfolk").npcs["SailorStriped"]
			main.get_node("Player").global_position = Vector3(0, 0.05, -38)
		return false
	for k in ["climb_assists", "steps", "stuck_events"]:
		if s.stats[k] != last.get(k, 0):
			var cs := []
			for i in s.get_slide_collision_count():
				var c: KinematicCollision3D = s.get_slide_collision(i)
				var o = c.get_collider()
				cs.append("%s n=(%.2f,%.2f,%.2f)" % [o.name if o else "?", c.get_normal().x, c.get_normal().y, c.get_normal().z])
			print("t=%.1f %s pos=(%.2f,%.2f,%.2f) idx=%d dir=%d tgt=%s %s" % [t, k, s.global_position.x, s.global_position.y, s.global_position.z, s.idx, s.dir, s.points[s.idx], str(cs)])
			last[k] = s.stats[k]
	return t > 460.0

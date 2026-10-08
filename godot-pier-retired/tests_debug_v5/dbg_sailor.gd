extends SceneTree
var main: Node
var s
var t := 0.0
func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
func _physics_process(delta: float) -> bool:
	t += delta
	if s == null and t > 0.5:
		s = main.get_node("Townsfolk").npcs["SailorStriped"]
		s.global_position = s.points[int(OS.get_environment("P0"))] + Vector3(0, 0.05, 0)
		s.idx = int(OS.get_environment("P1"))
		s.dir = int(OS.get_environment("PD"))
		s.state = s.State.WALK
	if s and int(t * 60) % 15 == 0:
		var cs := []
		for i in s.get_slide_collision_count():
			var c: KinematicCollision3D = s.get_slide_collision(i)
			var o = c.get_collider()
			var nm: String = (o.name if o else "?")
			if o and o.get_parent(): nm = o.get_parent().name + "/" + nm
			cs.append("%s n=(%.2f,%.2f,%.2f) p=(%.2f,%.2f,%.2f)" % [nm, c.get_normal().x, c.get_normal().y, c.get_normal().z, c.get_position().x, c.get_position().y, c.get_position().z])
		print("t=%.2f pos=(%.2f,%.2f,%.2f) idx=%d floor=%s wall=%s v=(%.2f,%.2f,%.2f) %s" % [t, s.global_position.x, s.global_position.y, s.global_position.z, s.idx, s.is_on_floor(), s.is_on_wall(), s.velocity.x, s.velocity.y, s.velocity.z, str(cs)])
	return t > 14.0

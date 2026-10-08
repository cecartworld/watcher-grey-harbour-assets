extends SceneTree
var main: Node
var s
var t := 0.0
var worst := {}
func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
func _physics_process(delta: float) -> bool:
	t += delta
	if s == null:
		if t > 0.3:
			s = main.get_node("Townsfolk").npcs["SailorStriped"]
		return false
	if s.is_on_floor() and s.global_position.distance_to(s.points[s.idx]) < 0.6:
		var e: float = s.global_position.y - s.points[s.idx].y
		var k: int = s.idx
		if absf(e) > absf(worst.get(k, 0.0)):
			worst[k] = e
	if t > 240.0:
		for k in worst:
			if absf(worst[k]) > 0.12:
				print("idx %d pt %s err %.2f" % [k, s.points[k], worst[k]])
		return true
	return false

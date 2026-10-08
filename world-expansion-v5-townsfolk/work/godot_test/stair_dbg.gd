extends SceneTree
## TEMP: Sailor alone on the cliff stairs, logs collisions while climbing
var w: Node3D
var n
var t := 0.0
var started := false
func _physics_process(delta: float) -> bool:
	if not started:
		started = true
		w = Node3D.new(); root.add_child(w)
		var cols: Node = (load("res://assets/harbour-world-v4-colliders.glb") as PackedScene).instantiate()
		w.add_child(cols)
		var ts = load("res://test_sim.gd")
		var mgr := Node3D.new()
		mgr.set_script(load("res://townsfolk_v5/godot/townsfolk_manager.gd"))
		mgr.only = PackedStringArray(["SailorStriped"])
		w.add_child(mgr)
		n = mgr.npcs["SailorStriped"]
		n.idx = 22; n.dir = 1
		n.global_position = n.points[21] + Vector3(0, 0.1, 0)
		n.meet_index = -1
		return false
	t += delta
	if int(t * 60) % 30 == 0:
		var c := []
		for i in n.get_slide_collision_count():
			var k = n.get_slide_collision(i)
			c.append([str(k.get_collider().get_parent().name if k.get_collider() else "?"), k.get_normal().snapped(Vector3(0.01,0.01,0.01))])
		print("%.1f pos(bl) %.2f %.2f z %.2f idx %d floor %s wall %s %s" % [t, n.global_position.x, -n.global_position.z, n.global_position.y, n.idx, n.is_on_floor(), n.is_on_wall(), str(c)])
	if t > 60: quit(0); return true
	return false

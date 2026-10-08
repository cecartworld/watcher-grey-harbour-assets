extends SceneTree
var main: Node
var t := 0
func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
func _physics_process(_d: float) -> bool:
	t += 1
	if t < 10: return false
	var ss := (main as Node3D).get_world_3d().direct_space_state
	var x0 := float(OS.get_environment("X0")); var x1 := float(OS.get_environment("X1"))
	var z0 := float(OS.get_environment("Z0")); var z1 := float(OS.get_environment("Z1"))
	var st := float(OS.get_environment("ST"))
	var hdr := "z\\x  "
	var x := x0
	while x <= x1 + 0.001:
		hdr += "%7.2f" % x; x += st
	print(hdr)
	var z := z0
	while z <= z1 + 0.001:
		var line := "%6.2f" % z
		x = x0
		while x <= x1 + 0.001:
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, 30, z), Vector3(x, -10, z), 1)
			var r := ss.intersect_ray(q)
			line += "%7.2f" % (r.position.y if r else -99.0)
			x += st
		print(line)
		z += st
	var names := {}
	z = z0
	while z <= z1 + 0.001:
		x = x0
		while x <= x1 + 0.001:
			var r := ss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 30, z), Vector3(x, -10, z), 1))
			if r: names[String(r.collider.name)] = true
			x += st
		z += st
	print(names.keys())
	return true

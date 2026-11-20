extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_emporium_dressing.gd
## Placeholder Emporium + candy-lab dressing. No colliders. Lane, counter squeeze,
## lab door and GordoSpot stay clear. Shell anchors are not given children.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _hits(a: AABB, b: AABB) -> bool:
	return a.intersects(b)

func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 12: await process_frame
	var d := GHEmporiumDressing.attach(w)
	ok(d != null, "dressing attaches on the shell")
	ok(GHEmporiumDressing.attach(w) == d, "attach is idempotent")
	if d == null:
		print("RESULT: FAIL (%d)" % fails)
		quit(fails)
		return
	var origin := d.get_parent() as Node3D
	ok(origin != null and origin.name == "Emporium_RoomOrigin", "dressing is parented under Emporium_RoomOrigin")
	ok(d.find_children("*", "CollisionShape3D", true, false).is_empty(), "dressing adds no colliders")
	ok(d.get_node_or_null("Jars") is MultiMeshInstance3D, "jars are one MultiMesh")
	var jars := d.get_node("Jars") as MultiMeshInstance3D
	ok(jars.multimesh.instance_count >= 40, "jar row is stocked (%d)" % jars.multimesh.instance_count)
	for nm in ["Register", "Cart", "Chalkboard", "SideCounter", "JarCabinet", "HangingLantern", "WallLanternL", "WallLanternR", "BackShelf", "CopperCauldrons", "MarbleTable", "TaffyPuller", "Bricks", "Sacks", "LabLantern"]:
		ok(d.get_node_or_null(nm) != null, "piece %s" % nm)
	ok(d.find_children("*", "OmniLight3D", true, false).size() >= 4, "warm lantern lights are present")
	for nm in ["CounterBell", "GordoSlate", "BackWallDoor"]:
		var mk := origin.get_node_or_null("Gordo_Anchors/%s" % nm) as Marker3D
		ok(mk != null and mk.get_child_count() == 0, "%s marker stays empty" % nm)

	var blocks: Array = d.room_blocks()
	var lane := AABB(Vector3(1.00, 0.05, 0.02), Vector3(0.48, 1.85, 3.33))
	var squeeze := AABB(Vector3(1.42, 0.05, 3.15), Vector3(0.60, 1.85, 0.93))
	var door := AABB(Vector3(1.15, 0.05, 4.80), Vector3(0.80, 1.85, 0.28))
	var gordo := AABB(Vector3(0.30 - 0.32, 0.05, 2.85 - 0.32), Vector3(0.64, 1.6, 0.64))
	var names := ["walk lane x 1.00-1.48", "counter squeeze", "lab doorway", "GordoSpot"]
	var boxes := [lane, squeeze, door, gordo]
	for bi in boxes.size():
		var hit := 0
		for ab in blocks:
			var box: AABB = ab
			if box.position.y + box.size.y < 0.05:
				continue
			if _hits(box, boxes[bi]):
				hit += 1
		ok(hit == 0, "%s is clear of dressing (%d overlaps)" % [names[bi], hit])
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)

extends SceneTree
## Headless: townsfolk never overlap each other or the player. Runs the demo world ~90 s of game time with the
## player walking straight through the busiest townsfolk, logging the closest centre-to-centre distances.
## Capsules are 0.28 m, so < 0.50 m means two bodies are inside each other.
const MIN_OK := 0.50
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m); if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 5: await process_frame
	var tm = world.main.get_node("Townsfolk")
	var npcs: Array = tm.npcs.values()
	ok(npcs.size() >= 4, "%d townsfolk" % npcs.size())
	var pl: CharacterBody3D = world.player
	ok(pl.collision_mask & (1 << 5) != 0, "player collides with the townsfolk layer (6)")
	var min_nn := 99.0; var min_np := 99.0; var who := ""
	Engine.physics_ticks_per_second = 60
	for f in 90 * 60:
		if f % 240 == 0:   # every 4 s: aim the player at the nearest walking townsperson, then past them
			var best = null; var bd := 1e9
			for n in npcs:
				var d: float = n.global_position.distance_to(pl.global_position)
				if d < bd: bd = d; best = n
			if best:
				var through: Vector3 = best.global_position + (best.global_position - pl.global_position).normalized() * 3.0
				world.walk_to(through)
		await physics_frame
		for i in npcs.size():
			var a: Vector3 = npcs[i].global_position
			var dp := Vector2(a.x - pl.global_position.x, a.z - pl.global_position.z).length()
			if dp < min_np and absf(a.y - pl.global_position.y) < 1.0: min_np = dp
			for j in range(i + 1, npcs.size()):
				var b: Vector3 = npcs[j].global_position
				var d := Vector2(a.x - b.x, a.z - b.z).length()
				if d < min_nn and absf(a.y - b.y) < 1.0: min_nn = d; who = "%s/%s" % [npcs[i].npc_id, npcs[j].npc_id]
	ok(min_nn >= MIN_OK, "townsfolk never inside each other (closest %.2f m, %s)" % [min_nn, who])
	ok(min_np >= MIN_OK, "townsfolk never inside the player (closest %.2f m)" % min_np)
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)

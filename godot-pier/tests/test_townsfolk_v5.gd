extends SceneTree
## v5 townsfolk + Bureau of Sand in the real game scene (scenes/main.tscn, all godot-pier colliders, props, market
## pier, telephone poles, awning). Runs SIM_S of game time with the player parked at the pier head, then reports
## per-NPC stuck events / skipped points / climb assists / falls, meetings per pair, the closest non-partner and
## partner distances, and the Bureau's lunch breaks.
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_townsfolk_v5.gd -- --audio_headless=true [--sim=600]

var main: Node
var folk: Node
var t := 0.0
var sim_s := 600.0
var min_non := INF
var min_non_pair := ""
var min_player := INF
var falls := {}
var last_pos := {}
var last_stuck := {}
var stuck_log := []
var sample_t := 0.0
var close_log := []
var y_err := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sim="):
			sim_s = float(a.get_slice("=", 1))
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	folk = main.get_node("Townsfolk")


func _physics_process(delta: float) -> bool:
	t += delta
	if t < 1.0:
		var p: CharacterBody3D = main.get_node("Player")
		p.global_position = Vector3(0, 0.05, -38.0)
		return false
	sample_t += delta
	if sample_t >= 0.25:
		sample_t = 0.0
		_sample()
	if t >= sim_s:
		_report()
		return true
	return false


func _sample() -> void:
	var ids: Array = folk.npcs.keys()
	for i in ids.size():
		var a = folk.npcs[ids[i]]
		var pa: Vector3 = a.global_position
		if last_pos.has(ids[i]) and pa.distance_to(last_pos[ids[i]]) > 3.0:
			falls[ids[i]] = falls.get(ids[i], 0) + 1
			stuck_log.append("%s teleport/fall near %s at t=%.0f" % [ids[i], _v(last_pos[ids[i]]), t])
		last_pos[ids[i]] = pa
		var se: int = a.stats["stuck_events"]
		if se > last_stuck.get(ids[i], 0):
			stuck_log.append("%s stuck at %s (target %d %s) t=%.0f" % [ids[i], _v(pa), a.idx, _v(a.points[a.idx]), t])
		last_stuck[ids[i]] = se
		for j in range(i + 1, ids.size()):
			var b = folk.npcs[ids[j]]
			var d := Vector2(pa.x - b.global_position.x, pa.z - b.global_position.z).length()
			var partners: bool = folk.partner_of.get(ids[i], "a") == folk.partner_of.get(ids[j], "b")
			if not partners and d < min_non:
				min_non = d
				min_non_pair = "%s-%s at %s t=%.0f" % [ids[i], ids[j], _v(pa), t]
			if not partners and d < 0.9:
				close_log.append("%s-%s %.2f m at %s t=%.0f" % [ids[i], ids[j], d, _v(pa), t])
		# is the body on the ground where the route says? (floating / sunk)
		if a.is_on_floor():
			y_err[ids[i]] = maxf(y_err.get(ids[i], 0.0), absf(pa.y - a.points[a.idx].y) if pa.distance_to(a.points[a.idx]) < 0.6 else 0.0)


func _v(p: Vector3) -> String:
	return "(%.1f, %.2f, %.1f)" % [p.x, p.y, p.z]


func _report() -> void:
	print("=== v5 townsfolk in the game, %.0f s ===" % sim_s)
	var bad := 0
	for id in folk.npcs:
		var n = folk.npcs[id]
		print("%-18s stuck %d  skipped %d  steps %d  climb_assists %d  falls %d  y_err %.2f  pos %s" % [id, n.stats["stuck_events"], n.stats["skipped_points"], n.stats["steps"], n.stats["climb_assists"], falls.get(id, 0), y_err.get(id, 0.0), _v(n.global_position)])
		bad += n.stats["skipped_points"] + falls.get(id, 0)
	for pid in folk.pairs:
		print("pair %-12s meets %s" % [pid, str(folk.pairs[pid]["meets"])])
	var to := 0
	for e in folk.log_events:
		if e[1] == "wait_timeout":
			to += 1
			print("wait timeout: ", e)
	print("min non-partner distance %.2f m (%s)" % [min_non, min_non_pair])
	for l in close_log.slice(0, 12):
		print("  close: ", l)
	for l in stuck_log.slice(0, 40):
		print("  ", l)
	var b = main.get_node_or_null("BureauOfSand")
	if b:
		print("bureau: %d crabs, lunch breaks %d, Pinchley yields %d, closest lunch crabs %.3f m" % [b.crabs.size(), b.lunch_count, b.yields, b.min_gap])
	var meets_ok := true
	for pid in folk.pairs:
		if folk.pairs[pid]["meets"].size() == 0:
			meets_ok = false
	print("RESULT %s" % ("PASS" if bad == 0 and meets_ok and min_non > 0.6 else "CHECK"))

extends SceneTree
## TEMPORARY headless gull test (v6, NOT godot-pier). v6 colliders + GullManager (8 gulls, fixed seed) + a scripted
## player who walks the pier and the beach through the landing spots. Logs state coverage / time, clips played,
## food eaten, flee events (player distance when the gull reacted), the closest the player got to a grounded gull,
## flight-segment collisions with the colliders, and ground contact error for grounded gulls.
## godot --headless --path . --fixed-fps 60 -s test_gulls_v6.gd -- <sim_seconds> <out.json> [standalone|takeover]
## takeover: a copy of godot-pier's scripts/gulls.gd (unmodified, copied into this TEMP project) flies flocks past the
## player every 8-25 s and the GullManager lifts birds out of those flocks to land.

var sim_t := 600.0
var out_path := "res://gull_report.json"
var t := 0.0
var mgr: Node3D
var sig := {"gull_landed": 0, "gull_ate": 0, "gull_fled": 0, "food_eaten": 0, "landed_kinds": {}}
var player: Node3D
var route: Array = []
var ri := 0
var wait_left := 0.0
var prev := {}
var rep := {"air_hits": [], "ground_err_max": 0.0, "ground_err_samples": 0, "min_player_grounded": 1e9, "min_player_grounded_ctx": [],
	"eaten": [], "fled": [], "state_entries": {}, "out_of_bounds": 0, "below_water": 0}
var ready_done := false
var mode := "standalone"
var flocks: Node3D
var flock_passes := 0
var was_flying := false
var taken := 0


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: sim_t = float(a[0])
	if a.size() > 1: out_path = "res://" + a[1]
	if a.size() > 2: mode = a[2]
	var root := Node3D.new()
	get_root().add_child(root)
	var cols: PackedScene = load("res://assets/harbour-world-v6-colliders.glb")
	root.add_child(cols.instantiate())
	player = Node3D.new()
	player.name = "Player"
	root.add_child(player)
	# pier walk out and back, quay, beach loop (Godot coords), with pauses
	route = [[0, 0, 14, 0], [0, 0, -2, 4], [0.4, 0, -20, 0], [-0.4, 0, -43, 8], [0, 0, -20, 0], [0, 0, 12, 3], [12, 0, 15, 0],
		[24, 0, 24, 0], [30, 0, 30, 6], [38, 0, 34, 0], [42, 0, 24, 5], [32, 0, 21, 0], [24, 0, 24, 0], [12, 0, 15, 0], [0, 0, 14, 20]]
	player.position = Vector3(0, 0, 14)
	mgr = GullManager.new()
	mgr.name = "Gulls"
	mgr.spots_path = "res://gulls/gull_spots.json"
	mgr.gull_scene = load("res://gulls/seagull_v6.glb")
	mgr.food_scene = load("res://gulls/gull_food_v6.glb")
	mgr.gull_landed.connect(func(g, sid, sk): sig.gull_landed += 1; sig.landed_kinds[sk] = int(sig.landed_kinds.get(sk, 0)) + 1)
	mgr.gull_ate.connect(func(g, fid): sig.gull_ate += 1)
	mgr.gull_fled.connect(func(g, d): sig.gull_fled += 1)
	mgr.food_eaten.connect(func(fid, g): sig.food_eaten += 1)
	if mode == "takeover":
		flocks = (load("res://scripts/gulls.gd") as GDScript).new()
		flocks.name = "Gulls"
		flocks.target = player
		flocks.interval_min = 8.0
		flocks.interval_max = 25.0
		root.add_child(flocks)
		mgr.flock_source = NodePath("../Gulls")
		mgr.standalone_count = 0

	else:
		mgr.standalone_count = 8
	mgr.rng_seed = 6006
	mgr.player_path = NodePath("../Player")
	root.add_child(mgr)


func _hook() -> void:
	print("[gulls] food ", mgr.food.size(), " spots ", mgr.spots.size(), " gulls ", mgr.gulls.size())
	mgr.food_eaten.connect(func(id, g): rep.eaten.append([snappedf(t, 0.1), id, String(g.name)]))
	for g in mgr.gulls:
		_hook_gull(g)
	mgr.gull_added.connect(_hook_gull)
	mgr.taken_over.connect(func(g): taken += 1)


var all_gulls: Array = []
func _hook_gull(g) -> void:
	if g in all_gulls:
		return
	all_gulls.append(g)
	g.fled.connect(func(gg, d): rep.fled.append([snappedf(t, 0.1), String(gg.name), snappedf(d, 0.01)]))
	g.state_changed.connect(func(gg, o, n): rep.state_entries[n] = int(rep.state_entries.get(n, 0)) + 1)
	g.tree_exiting.connect(func(): _bank(g))


var banked := {"time_in": {}, "anims": {}, "eaten": 0, "landed": 0, "fled": 0, "avoid": 0, "per": {}}
func _bank(g) -> void:
	if g.has_meta("banked"):
		return
	g.set_meta("banked", true)
	for k in g.stats.time_in: banked.time_in[k] = float(banked.time_in.get(k, 0.0)) + g.stats.time_in[k]
	for k in g.stats.anims: banked.anims[k] = int(banked.anims.get(k, 0)) + g.stats.anims[k]
	banked.eaten += g.stats.eaten
	banked.landed += g.stats.landed
	banked.fled += g.stats.fled
	banked.avoid += int(g.stats.get("avoid", 0))
	banked.per[String(g.name)] = {"landed": g.stats.landed, "eaten": g.stats.eaten, "fled": g.stats.fled, "transitions": g.stats.transitions}


func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var space := (mgr as Node3D).get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(a, b)
	return space.intersect_ray(q)


func _move_player(dt: float) -> void:
	if wait_left > 0.0:
		wait_left -= dt
		return
	var w: Array = route[ri]
	var tgt := Vector3(w[0], 0, w[2])
	var p := player.position
	var to := Vector3(tgt.x - p.x, 0, tgt.z - p.z)
	if to.length() < 0.1:
		wait_left = float(w[3])
		ri = (ri + 1) % route.size()
		return
	var np := p + to.normalized() * minf(1.4 * dt, to.length())
	var h := _ray(np + Vector3.UP * 3.0, np + Vector3.DOWN * 6.0)
	np.y = (h.position.y if h else 0.0)
	player.position = np


func _physics_process(dt: float) -> bool:
	if not ready_done:
		ready_done = true
		_hook()
	t += dt
	_move_player(dt)
	if flocks:
		var fl: bool = flocks.is_flying()
		if fl and not was_flying: flock_passes += 1
		was_flying = fl
	for g in mgr.gulls:
		_hook_gull(g)
	for g in mgr.gulls:
		var p: Vector3 = g.global_position
		var st: String = g.state_name()
		if st != "GONE":
			if absf(p.x) > 200 or absf(p.z) > 200 or p.y > 60: rep.out_of_bounds += 1
			if p.y < -1.7: rep.below_water += 1
			var near_spot: bool = st == "APPROACH" and not g.spot.is_empty() and p.distance_to(Vector3(g.spot.pos[0], g.spot.pos[1], g.spot.pos[2])) < 1.5
			if prev.has(g) and st in ["FLY_THROUGH", "CIRCLE", "APPROACH"] and not near_spot:
				var h := _ray(prev[g], p)
				if h:
					rep.air_hit_count = int(rep.get("air_hit_count", 0)) + 1
				if h and rep.air_hits.size() < 40:
					rep.air_hits.append([snappedf(t, 0.1), String(g.name), st, [snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1)], String(h.collider.name)])
			if g.is_grounded() and st != "LAND":
				var h2 := _ray(p + Vector3.UP * 0.5, p + Vector3.DOWN * 1.0)
				if h2:
					var e := absf(p.y - h2.position.y)
					if not bool(g.spot.get("snap_ground", true)):
						# v6.1 sea-wall spots sit on the VISUAL stone (measured in Blender, footprint-flat); the collider top is 0.85
						e = absf(p.y - float(g.spot.pos[1]))
					rep.ground_err_samples += 1
					rep.ground_err_max = maxf(rep.ground_err_max, e)
					var kd: String = String(g.spot.get("kind", "?"))
					if not rep.has("gerr_kind"): rep.gerr_kind = {}
					rep.gerr_kind[kd] = maxf(float(rep.gerr_kind.get(kd, 0.0)), snappedf(e, 0.001))
				var pp: Vector3 = player.global_position
				var d := Vector2(pp.x - p.x, pp.z - p.z).length()
				if d < rep.min_player_grounded and absf(pp.y - p.y) < 2.5:
					rep.min_player_grounded = d
					rep.min_player_grounded_ctx = [snappedf(t, 0.1), String(g.name), st]
		prev[g] = p
	if t >= sim_t:
		_finish()
		return true
	return false


func _finish() -> void:
	var per := {}
	var time_in := {}
	var anims := {}
	var tot_eaten := 0
	for g in mgr.gulls:
		_bank(g)
	per = banked.per
	tot_eaten = banked.eaten
	for k in banked.time_in: time_in[k] = snappedf(banked.time_in[k], 0.1)
	anims = banked.anims
	var flee_d: Array = []
	for f in rep.fled: flee_d.append(f[2])
	var all_states := ["FLY_THROUGH", "CIRCLE", "APPROACH", "LAND", "IDLE_LOOK", "WALK", "WALK_TO_FOOD", "PECK", "TAKEOFF", "FLEE", "GONE"]
	if mode == "takeover": all_states.erase("CIRCLE")
	var missing_states := []
	for s in all_states:
		if not rep.state_entries.has(s): missing_states.append(s)
	var missing_anims := []
	for n in ["Flap", "Glide", "Land", "IdleLook", "Hop", "PeckEat", "TakeOff"]:
		if not anims.has(n): missing_anims.append(n)
	var food_eaten := {}
	for id in mgr.food: food_eaten[id] = mgr.food[id].eaten
	var out := {"mode": mode, "sim_seconds": sim_t, "gulls_created": all_gulls.size(), "flock_passes": flock_passes, "taken_over": taken,
		"landed_total": banked.landed, "signals_v61": sig, "avoid_frames": banked.avoid, "air_collision_frames": int(rep.get("air_hit_count", 0)),
		"ground_err_by_kind": rep.get("gerr_kind", {}), "time_in_state_s": time_in, "state_entries": rep.state_entries,
		"missing_states": missing_states, "anim_starts": anims, "missing_anims": missing_anims, "food_eaten_total": tot_eaten,
		"food_eaten_by_id": food_eaten, "eaten_log": rep.eaten.slice(0, 30), "flee_events": rep.fled.size(), "flee_player_dist": flee_d,
		"flee_dist_max": (flee_d.max() if flee_d.size() else -1), "min_player_to_grounded_gull_m": snappedf(rep.min_player_grounded, 0.01),
		"min_player_ctx": rep.min_player_grounded_ctx, "air_collisions": rep.air_hits.size(), "air_hits": rep.air_hits,
		"ground_contact_err_max_m": snappedf(rep.ground_err_max, 0.001), "ground_samples": rep.ground_err_samples,
		"out_of_bounds_frames": rep.out_of_bounds, "below_water_frames": rep.below_water, "per_gull": per}
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	print("[gulls] ", JSON.stringify({"eaten": tot_eaten, "fled": rep.fled.size(), "missing_states": missing_states, "missing_anims": missing_anims,
		"air": rep.air_hits.size(), "min_player": rep.min_player_grounded, "gerr": rep.ground_err_max}))

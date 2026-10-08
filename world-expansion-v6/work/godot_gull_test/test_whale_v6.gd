extends SceneTree
## TEMPORARY headless whale timing test (v6, NOT godot-pier). WhaleController (optional suggestion) + whale_v6.glb,
## camera on the pier end. Checks: appearance intervals vs interval_min/max, sequences / clips played, every sampled
## whale root-bone position (incl. root motion, +-8 m body) stays inside the band and >= 30 m from every pier,
## berth and lane in piers_berths.json, breach share, and the manual fog fade range.
## godot --headless --path . --fixed-fps 60 -s test_whale_v6.gd -- <sim_seconds> <out.json>

var sim_t := 3600.0
var out_path := "res://whale_report.json"
var t := 0.0
var wc: Node3D
var cam: Camera3D
var skel: Skeleton3D
var root_bone := -1
var samples := 0
var outside := 0
var min_clear := 1e9
var min_clear_at := []
var clips := {}
var alpha_rng := [1.0, 0.0]
var dist_rng := [1e9, 0.0]
var y_rng := [1e9, -1e9]
var starts := []
var ends := []
var lanes := []
var pts := []
var sample_acc := 0.0


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: sim_t = float(a[0])
	if a.size() > 1: out_path = "res://" + a[1]
	var root := Node3D.new()
	get_root().add_child(root)
	cam = Camera3D.new()
	root.add_child(cam)
	cam.position = Vector3(0, 3.2, -44.0)
	cam.current = true
	wc = WhaleController.new()
	wc.whale_scene = load("res://gulls/whale_v6.glb")
	wc.band_path = "res://gulls/whale_band.json"
	wc.rng_seed = 777
	wc.first_delay = 20.0
	wc.manual_fog_density = 0.0065
	wc.camera_path = NodePath("../Camera3D")
	cam.name = "Camera3D"
	root.add_child(wc)
	var pb: Dictionary = JSON.parse_string(FileAccess.open("res://gulls/piers_berths.json", FileAccess.READ).get_as_text())
	for l in pb.lanes:
		var q := []
		for p in l.points_godot: q.append(Vector2(p[0], p[2]))
		lanes.append([q, float(l.width_m)])
	for p in pb.piers: pts += [Vector2(p.root_godot[0], p.root_godot[2]), Vector2(p.end_godot[0], p.end_godot[2])]
	for p in pb.pier_slots: pts += [Vector2(p.root_godot[0], p.root_godot[2]), Vector2(p.end_godot[0], p.end_godot[2])]
	for b in pb.berths:
		for c in b.corners_godot: pts.append(Vector2(c[0], c[2]))


var hooked := false
func _hook() -> void:
	wc.appeared.connect(func(w, seq, at): starts.append(t))
	wc.finished.connect(func(w): ends.append(t))
	wc.clip_started.connect(func(w, c): clips[c] = int(clips.get(c, 0)) + 1)
	skel = wc.whale.find_child("*", true, false).get_parent().find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		for n in wc.whale.find_children("*", "Skeleton3D", true, false): skel = n
	root_bone = skel.find_bone("root") if skel else -1
	print("[whale] skeleton ", skel != null, " root bone ", root_bone, " anims ", wc.anim.get_animation_list() if wc.anim else [])


func _clear(p: Vector2) -> float:
	var d := 1e9
	for l in lanes:
		var q: Array = l[0]
		for i in q.size() - 1:
			var a: Vector2 = q[i]
			var b: Vector2 = q[i + 1]
			var cp := Geometry2D.get_closest_point_to_segment(p, a, b)
			d = minf(d, p.distance_to(cp) - float(l[1]) * 0.5)
	for x in pts: d = minf(d, p.distance_to(x))
	return d


func _process(dt: float) -> bool:
	if not hooked:
		hooked = true
		_hook()
	t += dt
	sample_acc += dt
	if wc.is_active() and sample_acc >= 0.25:
		sample_acc = 0.0
		var gp: Vector3 = wc.whale.global_position
		if skel and root_bone >= 0:
			gp = skel.global_transform * skel.get_bone_global_pose(root_bone).origin
		samples += 1
		y_rng = [minf(y_rng[0], gp.y), maxf(y_rng[1], gp.y)]
		var fwd: Vector3 = -wc.whale.global_basis.z
		for off in [-8.0, 0.0, 8.0]:
			var p: Vector3 = gp + fwd * float(off)
			var inside := false
			for s in wc.band.segments:
				if p.x >= float(s.x[0]) - 0.01 and p.x <= float(s.x[1]) + 0.01 and p.z >= float(s.z[0]) - 0.01 and p.z <= float(s.z[1]) + 0.01: inside = true
			if not inside: outside += 1
			var c := _clear(Vector2(p.x, p.z))
			if c < min_clear:
				min_clear = c
				min_clear_at = [snappedf(p.x, 0.1), snappedf(p.z, 0.1)]
		var d := cam.global_position.distance_to(gp)
		dist_rng = [minf(dist_rng[0], d), maxf(dist_rng[1], d)]
		var mi: GeometryInstance3D = wc._meshes[0]
		alpha_rng = [minf(alpha_rng[0], 1.0 - mi.transparency), maxf(alpha_rng[1], 1.0 - mi.transparency)]
	if t >= sim_t:
		var gaps := []
		for i in range(1, starts.size()):
			if i - 1 < ends.size(): gaps.append(snappedf(starts[i] - ends[i - 1], 0.1))
		var seqs := []
		var breach := 0
		for e in wc.appear_log:
			seqs.append(e.seq)
			if "Breach" in e.seq: breach += 1
		var out := {"sim_seconds": sim_t, "interval_min": wc.interval_min, "interval_max": wc.interval_max, "first_at": (starts[0] if starts.size() else -1),
			"appearances": starts.size(), "gaps_end_to_next_start_s": gaps, "gap_min": (gaps.min() if gaps.size() else -1), "gap_max": (gaps.max() if gaps.size() else -1),
			"clips_started": clips, "with_breach": breach, "samples": samples, "samples_outside_band": outside,
			"min_clearance_to_piers_berths_lanes_m": snappedf(min_clear, 0.1), "at": min_clear_at, "root_y_range": y_rng,
			"camera_distance_range_m": dist_rng, "manual_fog_alpha_range": alpha_rng, "appear_log": wc.appear_log}
		FileAccess.open(out_path, FileAccess.WRITE).store_string(JSON.stringify(out, " "))
		print("[whale] ", JSON.stringify({"n": starts.size(), "gap": [out.gap_min, out.gap_max], "outside": outside, "clear": out.min_clearance_to_piers_berths_lanes_m, "clips": clips, "alpha": alpha_rng, "dist": dist_rng}))
		return true
	return false

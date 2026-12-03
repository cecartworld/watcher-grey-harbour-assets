extends SceneTree
## REPORT ONLY (A1-TH16). godot --headless --path game -s res://tests/measure_saucer_glints_round1.gd [-- out.json]
## Same method as the 1 Dec 2026 lock pass (saucer_visibility_LOCKED_20261201.md):
##  * realistic hull+dome envelope, n = 146 (hull 0.05H/0.38H rings, rim at 0.19H, ellipsoid dome above 0.38H),
##    at 10x3.0 / 10x3.5 / 12x3.0 / 12x3.5 m, centred on SaucerSpot;
##  * physics rays on mask 1, stopping 0.6 m short of the sample (slack);
##  * analytical pine-crown cones from LookoutPinesMM + PeninsulaPinesMM (same test as GHPeninsulaExtension).
## Builds nothing. Prints "GLINT" lines and optionally writes JSON.
const ENVS := [[10.0, 3.0], [10.0, 3.5], [12.0, 3.0], [12.0, 3.5]]
const SLACK := 0.6
## Sampler shape (the 1 Dec script was lost; rebuilt from its notes, see the calibration rows).
static var DOME_A := float(OS.get_environment("GLINT_DOME_A")) if OS.get_environment("GLINT_DOME_A") != "" else 0.62   # best fit to the 1 Dec calibration (see CAL_ rows)
static var HULL_TOP := float(OS.get_environment("GLINT_HULL_TOP")) if OS.get_environment("GLINT_HULL_TOP") != "" else 0.38
static var CAL_ONLY := OS.get_environment("GLINT_CAL_ONLY") == "1"
var w: Node3D
var sp: PhysicsDirectSpaceState3D
var crowns: Array = []   # [Transform3D inverse, centre, bound radius]
var spot := Vector3(-176.0, 1.55, -210.4)
var out := {}

func _init() -> void: _run.call_deferred()

static func samples(R: float, H: float) -> Array:
	var s: Array = []   # [Vector3 offset, kind]
	for ring in [[0.6, 0.05, 12, "hull"], [1.0, 0.19, 24, "rim"], [0.85, HULL_TOP, 20, "hull"]]:
		for i in int(ring[2]):
			var a := TAU * float(i) / float(ring[2])
			s.append([Vector3(cos(a) * R * float(ring[0]), H * float(ring[1]), sin(a) * R * float(ring[0])), ring[3]])
	var a_r := DOME_A * R
	var c_h := (1.0 - HULL_TOP) * H
	for ring in [[10.0, 30], [30.0, 26], [50.0, 20], [70.0, 13]]:
		var el := deg_to_rad(float(ring[0]))
		for i in int(ring[1]):
			var a := TAU * float(i) / float(ring[1])
			s.append([Vector3(cos(a) * a_r * cos(el), HULL_TOP * H + c_h * sin(el), sin(a) * a_r * cos(el)), "dome"])
	s.append([Vector3(0, H, 0), "dome"])
	return s

func crown_hit(a: Vector3, b: Vector3) -> bool:
	var ab := b - a
	var l2 := ab.length_squared()
	for c in crowns:
		var t := clampf((c[1] - a).dot(ab) / l2, 0.0, 1.0)
		if (a + ab * t).distance_to(c[1]) > c[2]: continue
		var n := clampi(int(ceil(sqrt(l2) / 0.5)), 2, 1200)
		for k in range(1, n):
			var lp: Vector3 = c[0] * a.lerp(b, float(k) / float(n))
			if lp.y < -1.1 or lp.y > 1.1: continue
			if Vector2(lp.x, lp.z).length() <= lerpf(0.55, 0.02, (lp.y + 1.1) / 2.2): return true
	return false

## -> {pct, vis:{hull,rim,dome}, land, trees}
func measure(eye: Vector3, R: float, H: float, frame: Dictionary = {}) -> Dictionary:
	var vis := {"hull": 0, "rim": 0, "dome": 0}
	var land := 0
	var trees := 0
	var outside := 0
	var all := samples(R, H)
	for s in all:
		var p: Vector3 = spot + s[0]
		if not frame.is_empty() and not in_frame(frame, p):
			outside += 1
			continue
		var d := p - eye
		var stop := eye + d * maxf(0.0, (d.length() - SLACK) / d.length())
		var q := PhysicsRayQueryParameters3D.create(eye, stop, 1)
		if not sp.intersect_ray(q).is_empty():
			land += 1
			continue
		if crown_hit(eye, p):
			trees += 1
			continue
		vis[s[1]] += 1
	var n := float(all.size())
	return {"pct": 100.0 * float(vis.hull + vis.rim + vis.dome) / n, "vis": vis, "land": land, "trees": trees, "out_of_frame": outside, "n": all.size()}

func in_frame(f: Dictionary, p: Vector3) -> bool:
	var basis := Basis.looking_at(f.at - f.eye, Vector3.UP)
	var l: Vector3 = basis.inverse() * (p - f.eye)
	if l.z >= 0.0: return false
	var ty := tan(deg_to_rad(f.fov * 0.5))
	return absf(l.y / -l.z) <= ty and absf(l.x / -l.z) <= ty * float(f.aspect)

func ground(x: float, z: float, top := 30.0) -> float:
	var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, top, z), Vector3(x, -30, z), 1))
	return h.position.y if not h.is_empty() else NAN

func row(label: String, eye: Vector3, frame: Dictionary = {}) -> Dictionary:
	var r := {"eye": [snappedf(eye.x, 0.01), snappedf(eye.y, 0.01), snappedf(eye.z, 0.01)]}
	var txt := ""
	for e in ENVS:
		var m := measure(eye, e[0] * 0.5, e[1], frame)
		r["%dx%.1f" % [int(e[0]), e[1]]] = m
		txt += "  %dx%.1f %5.1f%% (h%d r%d d%d | land %d trees %d%s)" % [int(e[0]), e[1], m.pct, m.vis.hull, m.vis.rim, m.vis.dome, m.land, m.trees, (" off-frame %d" % m.out_of_frame) if not frame.is_empty() else ""]
	print("GLINT %-34s %s%s" % [label, str(r.eye), txt])
	out[label] = r
	return r

func _run() -> void:
	OS.set_environment("GH_SHIP_DEPART", "0")
	w = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 40: await process_frame
	GHNpcHooks.attach(w)
	for i in 30: await physics_frame
	sp = w.get_world_3d().direct_space_state
	var ss := w.main.find_child("SaucerSpot", true, false) as Node3D
	if ss: spot = ss.global_position
	print("GLINT SaucerSpot ", spot, " (node %s)" % (ss != null))
	for nm in ["LookoutPinesMM", "PeninsulaPinesMM"]:
		for mmi in w.main.find_children(nm, "MultiMeshInstance3D", true, false):
			var mm := (mmi as MultiMeshInstance3D).multimesh
			for i in mm.instance_count:
				var xf: Transform3D = (mmi as Node3D).global_transform * mm.get_instance_transform(i)
				var s := xf.basis.get_scale().y
				crowns.append([xf.affine_inverse(), xf.origin, 1.25 * s + 0.1])
	print("GLINT crowns ", crowns.size())
	var crown := spot + Vector3(0, GHCarnivalPlay.DOME_CROWN_DY, 0)
	var ferris := w.main.find_child("Pier4_FerrisTop_Camera", true, false) as Node3D
	var hub := GHPier4Ferris.HUB
	print("GLINT hub ", hub, " marker ", ferris.global_position if ferris else "none")
	# --- Ferris (new hub, PR #27)
	var marker: Vector3 = ferris.global_position if ferris else hub + Vector3(0, 9, 0)
	row("ferris_top_marker", marker)
	row("ferris_top_live_eye(+3m)", marker + (crown - marker).normalized() * 3.0)
	for a in [60, 120, 0, 180, 210, 330, 270]:
		var seat := hub + Vector3(cos(deg_to_rad(a)) * 9.0, sin(deg_to_rad(a)) * 9.0, 0.0)
		row("ferris_seat_%03d(+3m)" % a, seat + (crown - seat).normalized() * 3.0)
	# --- calibration: the old hub as measured on 1 Dec (43.8/50.0/37.7/45.2 marker; 44.5/50.7/37.7/45.2 live)
	var old_m := Vector3(15.5, 20.0, -16.0)
	row("CAL_old_marker", old_m)
	row("CAL_old_live_eye", old_m + (crown - old_m).normalized() * 3.0)
	row("CAL_boardwalk(0,1.7,0.8)", Vector3(0, 1.7, 0.8))
	row("CAL_pier3_mid(-6,1.7,-13)", Vector3(-6, 1.7, -13))
	row("CAL_lh_apron", GHPeninsulaExtension.lighthouse_apron_eye())
	if CAL_ONLY:
		quit()
		return
	# --- Act 1 ground (1.7 m eyes over current collision) inside the Act 1 boundary
	var ground_max := {}
	var groups := {"beach": [], "quay_lane": [], "pier3": [], "pier3_end": [], "library_sand": [], "lunch_table": []}
	for x in range(24, 62, 4):
		for z in range(6, 60, 4):
			groups.beach.append(Vector2(x, z))
	for x in range(0, 22, 2): groups.quay_lane.append(Vector2(x, 21.5))
	for z in range(16, -36, -2): groups.pier3.append(Vector2(0.0, z))
	for z in range(16, -36, -8): for x in [-1.0, 1.0]: groups.pier3.append(Vector2(x, z))
	for p in [Vector2(0, -38), Vector2(-0.8, -40), Vector2(0.8, -41), Vector2(0, -42), Vector2(-0.3, -44.5), Vector2(0.5, -45.5), Vector2(-1.0, -46)]:
		groups.pier3_end.append(p)
	for p in [Vector2(4, 12), Vector2(8, 12), Vector2(12, 8), Vector2(16, 6), Vector2(20, 10), Vector2(10.8, 8.2)]:
		groups.library_sand.append(p)
	var lt: Node = w.main.find_child("LunchTable", true, false)
	if lt:
		var tw: Vector3 = lt.table_world()
		for d in [Vector2(0, 0), Vector2(1, 1), Vector2(-1, 1), Vector2(1.5, -1), Vector2(-1.5, -1)]:
			groups.lunch_table.append(Vector2(tw.x + d.x, tw.z + d.y))
	for g in groups:
		var best := {}
		var cnt := 0
		var nonzero := 0
		for p2 in groups[g]:
			var gy := ground(p2.x, p2.y, 6.0 if g != "beach" else 30.0)
			if is_nan(gy) or gy < -3.0 or gy > 1.0: continue   # roofs / dune crests: not Act 1 floor
			var eye := Vector3(p2.x, gy + 1.7, p2.y)
			if not GHAct1Boundary.allowed(Vector3(eye.x, gy, eye.z)): continue
			cnt += 1
			var r := {}
			var mx := 0.0
			for e in ENVS:
				var m := measure(eye, e[0] * 0.5, e[1])
				r["%dx%.1f" % [int(e[0]), e[1]]] = m
				mx = maxf(mx, m.pct)
			if mx > 0.0:
				nonzero += 1
				var sbits := ""
				for k in r: sbits += "  %s %4.1f%% (h%d r%d d%d)" % [k, r[k].pct, r[k].vis.hull, r[k].vis.rim, r[k].vis.dome]
				print("GLINT   ground %-12s %s%s" % [g, str(eye), sbits])
			if best.is_empty() or mx > best.max:
				best = {"max": mx, "eye": [eye.x, snappedf(eye.y, 0.01), eye.z], "by_env": r}
		print("GLINT ground %-12s eyes=%d leaking=%d max=%.1f%% at %s" % [g, cnt, nonzero, best.get("max", 0.0), str(best.get("eye", []))])
		ground_max[g] = {"eyes": cnt, "leaking": nonzero, "max_pct": best.get("max", 0.0), "worst_eye": best.get("eye", [])}
	out["act1_ground"] = ground_max
	# --- Watcher lens, lighthouse view (P2.10): eye = Watcher + 1.8 up + 0.9 toward the lamp, at lamp -9 y, fov 13
	var lamp_pos := Vector3(-150.0, 23.0, -170.0)
	for n in w.main.find_children("*", "Node", true, false):
		if n is GHLens and (n as GHLens).lamp: lamp_pos = (n as GHLens).lamp.global_position
	var wt := w.main.find_child("Watcher", true, false) as Node3D
	var wpos: Vector3 = wt.global_position if wt else Vector3(-0.35, 0, -43.6)
	var base := wpos + Vector3(0, 1.8, 0)
	var dl := lamp_pos - base
	var leye := base + dl.normalized() * 0.9
	var at := lamp_pos + Vector3(0, -9.0, 0)
	print("GLINT lens lamp ", lamp_pos, " watcher ", wpos)
	for asp in [4.0 / 3.0, 16.0 / 9.0]:
		row("lens_lighthouse_view(%s)" % ("4:3" if asp < 1.5 else "16:9"), leye, {"eye": leye, "at": at, "fov": 13.0, "aspect": asp})
	row("lens_eye_unframed", leye)
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		var f := FileAccess.open(args[0], FileAccess.WRITE)
		f.store_string(JSON.stringify(out, "  "))
	quit()

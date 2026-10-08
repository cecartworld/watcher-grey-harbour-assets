extends Node3D
## Grey Harbour v4 townsfolk: 8 background extras (assets/townsfolk/<Name>.glb, MPFB + 53-bone game rig, clips
## <Name>_Walk (1.333 s in-place loop) and <Name>_Idle, model front +Z) walking the routes in
## assets/townsfolk/waypoints.json (Godot coords, from Ops' world-expansion-v4). No dialogue, no physics bodies:
## the revenant is a ghost and drifts through them.
## Each extra gets its own pace (+-8 %, seeded by name, the walk clip scaled with it so the feet don't skate),
## a random point in the walk cycle, and its start phase along the lap. The two children share one loop, so they
## walk it at the same pace half a lap apart and can never overlap.
## Round 3: wider pace spread (+-14 %), a slow per-person ebb and flow in pace (+-7 %, 25-60 s period), and adults
## now and then stop for a few seconds at a waypoint (idle clip) as if looking at something. The children share one
## pace curve and never stop on their own, so their half-lap spacing holds (tests/test_townsfolk.gd checks it).
## Mobile budget: no shadows, meshes fade out past 48 m, and an extra more than 60 m from the camera stops animating.

const DIR := "res://assets/townsfolk/"
const FADE_END := 48.0
const ANIM_RANGE := 60.0

var _folk: Array[Dictionary] = []
var _check_t := 0.0
var _clock := 0.0


func _ready() -> void:
	var txt := FileAccess.get_file_as_string(DIR + "waypoints.json")
	if txt == "":
		return
	var wp = JSON.parse_string(txt)
	var routes := {}
	for r in wp["routes"]:
		routes[r["id"]] = r
	# children on the same loop: one shared pace, phases half a lap apart
	var shared := {}
	for n in wp["npcs"]:
		shared[n["route"]] = shared.get(n["route"], []) + [n]
	for n in wp["npcs"]:
		var r: Dictionary = routes.get(n["route"], {})
		if r.is_empty():
			continue
		var scene := load(DIR + "%s.glb" % n["name"]) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate() as Node3D
		node.name = n["name"]
		add_child(node)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(n["name"])
		var speed := float(n["move_speed_mps"]) * rng.randf_range(0.86, 1.14)
		var phase := float(n["start_phase"])
		var group: Array = shared[n["route"]]
		if group.size() > 1 and r["mode"] == "loop":
			var avg := 0.0
			for g in group: avg += float(g["move_speed_mps"])
			speed = avg / group.size()
			phase = float(group.find(n)) / group.size() + 0.05
		var kid: bool = group.size() > 1 and r["mode"] == "loop"
		var anim_scale := float(n["anim_speed_scale"]) * speed / float(n["move_speed_mps"])
		# pace curve: shared by everyone on a shared loop (same seed), personal otherwise
		var prng := RandomNumberGenerator.new()
		prng.seed = hash(n["route"]) if kid else hash(n["name"] + "pace")
		var ebb_f := TAU / prng.randf_range(25.0, 60.0)
		var ebb_p := prng.randf() * TAU
		var ap := node.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var walk: String = n["anims"]["walk"]
		var idle: String = n["anims"]["idle"]
		for a in [walk, idle]:
			if ap.has_animation(a):
				ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
		ap.play(walk)
		ap.speed_scale = anim_scale
		ap.seek(rng.randf() * ap.get_animation(walk).length, true)
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.visibility_range_end = FADE_END
			m.visibility_range_end_margin = 6.0
			m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		# polyline with cumulative distances (a loop closes back to its first point)
		var pts: Array[Vector3] = []
		for p in r["points"]:
			pts.append(Vector3(p[0], p[1], p[2]))
		if r["mode"] == "loop" and pts[0].distance_to(pts[-1]) > 0.01:
			pts.append(pts[0])
		var cum: Array[float] = [0.0]
		for i in range(1, pts.size()):
			cum.append(cum[-1] + pts[i].distance_to(pts[i - 1]))
		var length: float = cum[-1]
		var lap := length if r["mode"] == "loop" else length * 2.0
		var pauses := {}
		for pz in r.get("pauses", []):
			pauses[int(pz["index"])] = float(pz["seconds"])
		_folk.append({"node": node, "ap": ap, "walk": walk, "idle": idle, "anim_scale": anim_scale, "speed": speed,
			"pts": pts, "cum": cum, "len": length, "lap": lap, "loop": r["mode"] == "loop", "pauses": pauses,
			"s": fmod(phase, 1.0) * lap, "wait": 0.0, "yaw": 0.0, "last_idx": -1,
			"kid": kid, "ebb_f": ebb_f, "ebb_p": ebb_p, "rng": rng})
		_place(_folk[-1], 0.0, true)
	print("[townsfolk] %d extras on %d routes" % [_folk.size(), routes.size()])


func _process(delta: float) -> void:
	step(delta)


## One tick for everyone (also driven directly by tests/test_townsfolk.gd).
func step(delta: float) -> void:
	_clock += delta
	_check_t -= delta
	var cam := get_viewport().get_camera_3d()
	for f in _folk:
		if _check_t <= 0.0 and cam:
			var near := cam.global_position.distance_to((f["node"] as Node3D).global_position) < ANIM_RANGE
			(f["ap"] as AnimationPlayer).active = near
		if f["wait"] > 0.0:
			f["wait"] -= delta
			if f["wait"] <= 0.0:
				(f["ap"] as AnimationPlayer).play(f["walk"], 0.5)
				(f["ap"] as AnimationPlayer).speed_scale = f["anim_scale"]
			continue
		_place(f, delta, false)
	if _check_t <= 0.0:
		_check_t = 0.5


## Advance one extra along its lap and pose it; pauses at the route's pause indices (idle clip).
func _place(f: Dictionary, delta: float, snap: bool) -> void:
	var lap: float = f["lap"]
	var length: float = f["len"]
	var ebb := 1.0 + 0.07 * sin(_clock * float(f["ebb_f"]) + float(f["ebb_p"]))
	f["s"] = fmod(f["s"] + f["speed"] * ebb * delta, lap)
	if not snap and f["wait"] <= 0.0 and Engine.get_process_frames() % 15 == 0:
		(f["ap"] as AnimationPlayer).speed_scale = float(f["anim_scale"]) * ebb
	var s: float = f["s"]
	var back := false
	if not f["loop"] and s > length:
		s = lap - s
		back = true
	var cum: Array = f["cum"]
	var pts: Array = f["pts"]
	var i := 0
	while i < cum.size() - 2 and cum[i + 1] < s:
		i += 1
	var seg: float = max(cum[i + 1] - cum[i], 0.0001)
	var t := clampf((s - cum[i]) / seg, 0.0, 1.0)
	var pos: Vector3 = (pts[i] as Vector3).lerp(pts[i + 1], t)
	var dir: Vector3 = (pts[i + 1] - pts[i]) * (-1.0 if back else 1.0)
	var node: Node3D = f["node"]
	node.global_position = pos
	if Vector2(dir.x, dir.z).length() > 0.001:
		var yaw := atan2(dir.x, dir.z)       # model front is +Z
		f["yaw"] = yaw if snap else lerp_angle(f["yaw"], yaw, clampf(delta * 4.0, 0.0, 1.0))
		node.rotation = Vector3(0, f["yaw"], 0)
	# arriving at a pause point (the point nearest ahead in the travel direction)
	var arrive := (i + 1) if not back else i
	if t > 0.97 and not back or t < 0.03 and back:
		if arrive != f["last_idx"]:
			f["last_idx"] = arrive
			var rng: RandomNumberGenerator = f["rng"]
			var w := 0.0
			if f["pauses"].has(arrive) and not snap:
				w = f["pauses"][arrive] * rng.randf_range(0.7, 1.4)
			elif not snap and not f["kid"] and rng.randf() < 0.12:
				w = rng.randf_range(1.5, 4.0)          # a short stop to look at something
			if w > 0.0:
				f["wait"] = w
				(f["ap"] as AnimationPlayer).play(f["idle"], 0.5)
				(f["ap"] as AnimationPlayer).speed_scale = 1.0

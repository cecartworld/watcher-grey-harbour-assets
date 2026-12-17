extends SceneTree
## Headless: 47-bone Watcher, 24 coat bones, runtime hem physics, height and soles.
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/test_watcher_coat_physics.gd
const LOD0 := "res://assets/watcher/watcher-tripo.glb"
const LOD1 := "res://assets/watcher/watcher-tripo-lod1.glb"
const DT := 1.0 / 60.0
var fails := 0

func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _coat_angle(skel: Skeleton3D, bone: String) -> float:
	var i := skel.find_bone(bone)
	if i < 0:
		return 0.0
	var pose_q := skel.get_bone_pose_rotation(i)
	var rest_q := skel.get_bone_rest(i).basis.get_rotation_quaternion()
	var d := absf(pose_q.x * rest_q.x + pose_q.y * rest_q.y + pose_q.z * rest_q.z + pose_q.w * rest_q.w)
	return 2.0 * acos(clampf(d, 0.0, 1.0))

func _max_angle(skel: Skeleton3D) -> float:
	var m := 0.0
	for i in 8:
		for k in 3:
			m = maxf(m, _coat_angle(skel, "coat_%d_%d" % [i, k]))
	return m

func _all_finite(skel: Skeleton3D) -> bool:
	for i in 8:
		for k in 3:
			var q := skel.get_bone_pose_rotation(skel.find_bone("coat_%d_%d" % [i, k]))
			if not (is_finite(q.x) and is_finite(q.y) and is_finite(q.z) and is_finite(q.w)):
				return false
	return true

func _hem_lag(host: Node3D, skel: Skeleton3D, bone: String) -> Vector3:
	var i := skel.find_bone(bone)
	var rest := skel.global_transform * skel.get_bone_global_rest(i).origin
	var pose := skel.global_transform * skel.get_bone_global_pose(i).origin
	return pose - rest

func _leg_clearance(skel: Skeleton3D) -> float:
	var best := 10.0
	for spec in GHWatcherCoatPhysics.LEGS:
		var a := skel.get_bone_global_pose(skel.find_bone(spec[0])).origin
		var b := skel.get_bone_global_pose(skel.find_bone(spec[1])).origin
		var ab := b - a
		var ab2 := ab.length_squared()
		for i in 8:
			for k in [1, 2]:
				var p := skel.get_bone_global_pose(skel.find_bone("coat_%d_%d" % [i, k])).origin
				var t := 0.0 if ab2 < 1e-8 else clampf((p - a).dot(ab) / ab2, 0.0, 1.0)
				best = minf(best, p.distance_to(a + ab * t))
	return best

func _step_move(host: Node3D, phys: GHWatcherCoatPhysics, dz: float, dyaw: float) -> void:
	if absf(dyaw) > 0.0:
		host.rotate_y(dyaw)
	if absf(dz) > 0.0:
		host.position.z += dz
	phys.step(DT)

func _run() -> void:
	var host := Node3D.new()
	host.name = "Watcher"
	root.add_child(host)
	var model: Node3D = load(LOD0).instantiate()
	model.name = "Model"
	host.add_child(model)
	GHWatcherLook.apply(host)
	await process_frame
	var skel: Skeleton3D = host.find_child("Skeleton3D", true, false)
	ok(skel != null and skel.get_bone_count() == 47, "LOD0 skeleton has 47 bones (got %s)" % (skel.get_bone_count() if skel else -1))
	var coat := 0
	for i in 8:
		for k in 3:
			if skel and skel.find_bone("coat_%d_%d" % [i, k]) >= 0:
				coat += 1
	ok(coat == 24, "24 coat chain bones present (%d)" % coat)
	ok(absf(GHWatcherLook.height_of(host) - GHWatcherLook.HEIGHT_M) < 0.0005, "height %.4f m" % GHWatcherLook.height_of(host))
	var scale_y := GHWatcherLook.HEIGHT_M / GHWatcherLook.NATIVE_SPAN
	ok(absf(model.position.y - (-GHWatcherLook.NATIVE_SOLE * scale_y)) < 0.0005, "soles on the boards (y %.4f)" % model.position.y)
	var mi := host.find_child("WatcherTripo_LOD0", true, false) as MeshInstance3D
	ok(mi != null and mi.get_surface_override_material(0) is ShaderMaterial and mi.get_surface_override_material(0).render_priority > 0, "WatcherTripoMat still uses the over-ink look")
	ok(host.find_child("WatcherTripo_LOD1", true, false) == null, "LOD0 file does not also instance LOD1")
	var phys := skel.get_node_or_null("CoatPhysics") as GHWatcherCoatPhysics
	ok(phys != null, "GHWatcherLook.apply attaches coat physics")
	if phys == null:
		print("RESULT: FAIL (%d failures)" % fails)
		quit(fails)
		return
	phys.set_process(false)
	phys.reset()

	var lod1: Node3D = load(LOD1).instantiate()
	root.add_child(lod1)
	await process_frame
	var sk1: Skeleton3D = lod1.find_child("Skeleton3D", true, false)
	var coat1 := 0
	if sk1:
		for i in 8:
			for k in 3:
				if sk1.find_bone("coat_%d_%d" % [i, k]) >= 0:
					coat1 += 1
	ok(sk1 != null and sk1.get_bone_count() == 47 and coat1 == 24, "LOD1 skeleton matches (bones %s, coat %d)" % [sk1.get_bone_count() if sk1 else -1, coat1])
	ok(lod1.find_child("WatcherTripo_LOD1", true, false) != null and lod1.find_child("WatcherTripo_LOD0", true, false) == null, "LOD1 file instances only WatcherTripo_LOD1")
	lod1.queue_free()

	var idle_max := 0.0
	for _i in 150:
		phys.step(DT)
		idle_max = maxf(idle_max, _max_angle(skel))
	ok(_all_finite(skel), "idle coat quaternions finite")
	ok(idle_max > deg_to_rad(0.4) and idle_max < deg_to_rad(28.0), "harbour breeze moves the hem (max %.2f deg)" % rad_to_deg(idle_max))

	phys.reset()
	var walk_max := 0.0
	var trail := Vector3.ZERO
	for _i in 100:
		_step_move(host, phys, 1.2 * DT, 0.0)
		walk_max = maxf(walk_max, _max_angle(skel))
		trail = _hem_lag(host, skel, "coat_4_2")
	ok(_all_finite(skel) and walk_max < deg_to_rad(60.0), "walk deflection bounded (max %.2f deg)" % rad_to_deg(walk_max))
	ok(walk_max > idle_max + deg_to_rad(0.6), "walking deflects the coat more than the breeze (%.2f > %.2f deg)" % [rad_to_deg(walk_max), rad_to_deg(idle_max)])
	ok(trail.z < -0.012, "back hem trails the walk (lag %s)" % trail)

	var walked := trail.z
	var swing := walked
	for _i in 25:
		_step_move(host, phys, 0.0, 0.0)
		var lag := _hem_lag(host, skel, "coat_4_2")
		swing = maxf(swing, lag.z)
	ok(swing > walked + 0.008, "stop swings the hem forward (walk lag %.3f, after %.3f)" % [walked, swing])
	for _i in 130:
		phys.step(DT)
	var settled := _max_angle(skel)
	ok(settled < walk_max * 0.9 and settled < deg_to_rad(22.0), "hem settles after the stop (%.2f deg)" % rad_to_deg(settled))
	ok(_all_finite(skel), "settled coat quaternions finite")

	phys.reset()
	host.rotation = Vector3.ZERO
	var pel := skel.find_bone("pelvis")
	var side := skel.find_bone("coat_2_2")
	var pr: Vector3 = skel.get_bone_global_rest(pel).origin
	var sr: Vector3 = skel.get_bone_global_rest(side).origin
	var rest_r := Vector2(sr.x - pr.x, sr.z - pr.z).length()
	var flare := rest_r
	var turn_max := 0.0
	for _i in 50:
		_step_move(host, phys, 0.35 * DT, deg_to_rad(160.0) / 50.0)
		turn_max = maxf(turn_max, _max_angle(skel))
		var pp: Vector3 = skel.get_bone_global_pose(pel).origin
		var sp: Vector3 = skel.get_bone_global_pose(side).origin
		flare = maxf(flare, Vector2(sp.x - pp.x, sp.z - pp.z).length())
	ok(turn_max > deg_to_rad(2.0) and turn_max < deg_to_rad(60.0), "turn deflects the hem without spiking (%.2f deg)" % rad_to_deg(turn_max))
	ok(flare < rest_r + 0.20 and flare > rest_r * 0.55, "turn flare stays cloth-like (rest %.3f max %.3f m)" % [rest_r, flare])

	# Legs actually swing: play the authored in-place walk and keep the coat outside the bones.
	var ap := host.find_child("AnimationPlayer", true, false) as AnimationPlayer
	ok(ap != null and ap.has_animation("Watcher_Walk"), "authored Watcher_Walk is on the rig")
	if ap and ap.has_animation("Watcher_Walk"):
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		ap.play("Watcher_Walk")
		var clear := 10.0
		for i in 80:
			ap.seek(fmod(float(i) * DT, ap.current_animation_length), true)
			_step_move(host, phys, 1.1 * DT, 0.0)
			clear = minf(clear, _leg_clearance(skel))
		ok(clear > 0.045, "coat bones stay outside the legs (min clearance %.3f m)" % clear)
		ok(_max_angle(skel) < deg_to_rad(60.0), "walk-cycle coat stays bounded")

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)

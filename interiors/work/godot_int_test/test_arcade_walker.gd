extends SceneTree
## TEMPORARY headless walker test for INT_ARCADE (NOT godot-pier): loads glb/INT_ARCADE.glb (its -convcolonly colliders),
## a CharacterBody3D capsule (r 0.3, h 1.75, 1.4 m/s) walks scripted legs between the empties; also checks the cabinet + figure GLBs.
var body: CharacterBody3D
const DX := -15.215
const SI := Vector3(DX, 0.05, 28.3)
var legs := [
	["spawn_to_salvoltar_ia", SI, [Vector3(DX, 0, 33.05)], "reach"],
	["salvoltar_push", Vector3(DX, 0.05, 33.05), [Vector3(DX, 0, 34.3)], "blocked"],
	["spawn_to_exchange_ia", SI, [Vector3(-14.55, 0, 27.92)], "reach"],
	["booth_push", Vector3(-14.55, 0.05, 27.92), [Vector3(-13.4, 0, 27.92)], "blocked"],
	["spawn_to_skeeball_A_ia", SI, [Vector3(-15.6, 0, 27.75), Vector3(-17.75, 0, 27.75)], "reach"],
	["spawn_to_skeeball_B_ia", SI, [Vector3(-15.6, 0, 27.75), Vector3(-16.9, 0, 27.75)], "reach"],
	["skeeball_push", Vector3(-16.9, 0.05, 27.75), [Vector3(-16.9, 0, 29.0)], "blocked"],
	["rope_push", Vector3(DX, 0.05, 30.5), [Vector3(-17.0, 0, 30.5)], "blocked"],
	["spawn_to_crane_ia", SI, [Vector3(-15.6, 0, 32.5), Vector3(-16.72, 0, 32.7)], "reach"],
	["crane_push", Vector3(-16.72, 0.05, 32.7), [Vector3(-17.6, 0, 32.7)], "blocked"],
	["crane_to_shellslot_ia", Vector3(-16.72, 0.05, 32.7), [Vector3(-16.9, 0, 33.6), Vector3(-17.25, 0, 33.825)], "reach"],
	["spawn_to_pinball_A_ia", SI, [Vector3(-14.4, 0, 29.15), Vector3(-13.45, 0, 29.3)], "reach"],
	["pinball_A_to_B_ia", Vector3(-13.45, 0.05, 29.3), [Vector3(-12.65, 0, 29.3)], "reach"],
	["pinball_B_to_bagatelle_ia", Vector3(-12.65, 0.05, 29.3), [Vector3(-11.7, 0, 29.2)], "reach"],
	["pinball_push", Vector3(-13.45, 0.05, 29.3), [Vector3(-13.45, 0, 30.4)], "blocked"],
	["bagatelle_to_mutoscope_0_ia", Vector3(-11.7, 0.05, 29.2), [Vector3(-10.62, 0, 28.75)], "reach"],
	["mutoscope_0_to_2_ia", Vector3(-10.62, 0.05, 28.75), [Vector3(-10.62, 0, 30.15)], "reach"],
	["mutoscope_push", Vector3(-10.62, 0.05, 29.45), [Vector3(-9.7, 0, 29.45)], "blocked"],
	["mutoscope_2_to_lantern_0_ia", Vector3(-10.62, 0.05, 30.15), [Vector3(-10.65, 0, 31.0)], "reach"],
	["lantern_0_to_2_ia", Vector3(-10.65, 0.05, 31.0), [Vector3(-10.65, 0, 32.5)], "reach"],
	["lantern_2_to_grip_ia", Vector3(-10.65, 0.05, 32.5), [Vector3(-10.62, 0, 33.4)], "reach"],
	["grip_to_prizecounter_ia", Vector3(-10.62, 0.05, 33.4), [Vector3(-12.4, 0, 33.4)], "reach"],
	["prizecounter_push", Vector3(-12.4, 0.05, 33.4), [Vector3(-12.4, 0, 34.3)], "blocked"],
	["prizecounter_to_salvoltar_ia", Vector3(-12.4, 0.05, 33.4), [Vector3(-13.9, 0, 33.0), Vector3(DX, 0, 33.05)], "reach"],
	["front_wall_push", SI, [Vector3(DX, 0, 26.0)], "blocked"],
	["salvoltar_back_to_spawn", Vector3(DX, 0.05, 33.05), [SI], "reach"],
]
var res := {}
func _initialize() -> void:
	var sc: PackedScene = load("res://assets/INT_ARCADE.glb")
	var inst := sc.instantiate(); root.add_child(inst)
	var n := 0
	for c in inst.find_children("*", "CollisionShape3D", true, false): n += 1
	res["collision_shapes"] = n
	var mount := inst.find_child("INT_ARCADE_Salvoltar_CabinetMount", true, false) as Node3D
	var cab: Node3D = (load("res://assets/INT_ARCADE_Salvoltar_Cabinet.glb") as PackedScene).instantiate()
	mount.add_child(cab)
	var fmount := cab.find_child("INT_ARCADE_Salvoltar_FigureMount", true, false) as Node3D
	var orb := cab.find_child("INT_ARCADE_Salvoltar_Orb_Glow", true, false) as Node3D
	var fig: Node3D = (load("res://assets/Salvoltar_Figure_PLACEHOLDER.glb") as PackedScene).instantiate()
	fmount.add_child(fig)
	var ap := fig.find_children("*", "AnimationPlayer", true, false)
	var sk := fig.find_children("*", "Skeleton3D", true, false)
	res["_cabinet"] = {"figure_mount_found": fmount != null, "orb_glow_found": orb != null, "mount_found": mount != null}
	res["_figure"] = {"animation_players": ap.size(), "animations": (ap[0] as AnimationPlayer).get_animation_list() if ap.size() > 0 else [],
		"skeletons": sk.size(), "bones": (sk[0] as Skeleton3D).get_bone_count() if sk.size() > 0 else 0}
	if ap.size() > 0:
		var a := ap[0] as AnimationPlayer
		for nm in a.get_animation_list(): res["_figure"]["len_" + nm] = snappedf(a.get_animation(nm).length, 0.001)
	_run.call_deferred(fmount, orb, fig)
	body = CharacterBody3D.new()
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.3; cap.height = 1.75
	cs.shape = cap; cs.position.y = 0.875; body.add_child(cs)
	body.floor_snap_length = 0.3; body.floor_max_angle = deg_to_rad(46.0); body.safe_margin = 0.01
	root.add_child(body)
func _run(fmount: Node3D, orb: Node3D, fig: Node3D) -> void:
	await physics_frame
	var fp := fmount.global_position; var op := orb.global_position
	res["_cabinet"]["figure_mount_world"] = [snappedf(fp.x, 0.001), snappedf(fp.y, 0.001), snappedf(fp.z, 0.001)]
	res["_cabinet"]["orb_world"] = [snappedf(op.x, 0.001), snappedf(op.y, 0.001), snappedf(op.z, 0.001)]
	var fwd := -fmount.global_transform.basis.z
	res["_cabinet"]["figure_front_dir_world"] = [snappedf(-fwd.x, 0.001), snappedf(-fwd.y, 0.001), snappedf(-fwd.z, 0.001)]
	var ap := fig.find_children("*", "AnimationPlayer", true, false)
	if ap.size() > 0:
		var a := ap[0] as AnimationPlayer
		var sk := fig.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var jaw := sk.find_bone("jaw")
		a.play("Salvoltar_Fortune"); a.seek(5.0, true)
		res["_figure"]["jaw_rot_deg_at_fortune_5s"] = snappedf(rad_to_deg(sk.get_bone_pose_rotation(jaw).get_angle()), 0.1)
		a.play("Salvoltar_Idle"); a.seek(0.0, true)
		res["_figure"]["jaw_rot_deg_at_idle_0s"] = snappedf(rad_to_deg(sk.get_bone_pose_rotation(jaw).get_angle()), 0.1)
	for L in legs:
		body.global_position = L[1]; body.velocity = Vector3.ZERO
		for i in 20: await physics_frame
		var ymin := 99.0; var ymax := -99.0; var t := 0.0; var stuck := 0.0
		for wp in L[2]:
			var tgt: Vector3 = wp
			var lastp := body.global_position
			while t < 30.0:
				var p := body.global_position
				var d := Vector3(tgt.x - p.x, 0, tgt.z - p.z)
				if d.length() < 0.06: break
				var v := d.normalized() * 1.4
				body.velocity.x = v.x; body.velocity.z = v.z
				body.velocity.y = 0.0 if body.is_on_floor() else body.velocity.y - 9.8 / 60.0
				body.move_and_slide()
				await physics_frame
				t += 1.0 / 60.0
				ymin = minf(ymin, body.global_position.y); ymax = maxf(ymax, body.global_position.y)
				if body.global_position.distance_to(lastp) < 0.002: stuck += 1.0 / 60.0
				else: stuck = 0.0
				lastp = body.global_position
				if stuck > 1.5: break
			if stuck > 1.5: break
		var p2 := body.global_position
		var last_t: Vector3 = L[2][-1]
		var dist := Vector2(p2.x - last_t.x, p2.z - last_t.z).length()
		var ok := (dist < 0.1) if L[3] == "reach" else (dist > 0.25 and ymin > -0.1)
		ok = ok and ymin > -0.1 and ymax < 0.2
		res[L[0]] = {"expect": L[3], "end": [snappedf(p2.x, 0.001), snappedf(p2.y, 0.001), snappedf(p2.z, 0.001)], "dist_to_target": snappedf(dist, 0.001),
			"y_min": snappedf(ymin, 0.001), "y_max": snappedf(ymax, 0.001), "time_s": snappedf(t, 0.01), "pass": ok}
	var f := FileAccess.open("res://arcade_walker_report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	print("ARCADEWALK ", JSON.stringify(res))
	quit(0)

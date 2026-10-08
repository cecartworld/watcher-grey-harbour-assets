extends SceneTree
## TEMPORARY (NOT godot-pier): v6.1 crab clips after Godot import - first/last key, imported length, and the loop seam
## (last key -> first key change vs the median per-key change; a duplicate closing key would show seam ~0 and a hitch).
func _initialize() -> void:
	var out := {}
	for f in DirAccess.get_files_at("res://assets/crabs61"):
		if not f.ends_with(".glb"): continue
		var n: Node = (load("res://assets/crabs61/" + f) as PackedScene).instantiate()
		var ap: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
		var d := {}
		for a in ap.get_animation_list():
			var an: Animation = ap.get_animation(a)
			var first := 99.0; var last := 0.0; var nk := 0; var seam := 0.0; var steps: Array[float] = []; var dup := 0
			for ti in an.get_track_count():
				var kc := an.track_get_key_count(ti)
				if kc < 2: continue
				nk = maxi(nk, kc); first = minf(first, an.track_get_key_time(ti, 0)); last = maxf(last, an.track_get_key_time(ti, kc - 1))
				if an.track_get_type(ti) == Animation.TYPE_ROTATION_3D:
					var q0: Quaternion = an.track_get_key_value(ti, 0); var ql: Quaternion = an.track_get_key_value(ti, kc - 1)
					var s := q0.angle_to(ql); seam = maxf(seam, s)
					for k in kc - 1: steps.append((an.track_get_key_value(ti, k) as Quaternion).angle_to(an.track_get_key_value(ti, k + 1)))
					if s < 1e-5 and (an.track_get_key_value(ti, kc - 2) as Quaternion).angle_to(ql) > 1e-4: dup += 1
			steps.sort()
			var med: float = steps[steps.size() / 2] if steps.size() > 0 else 0.0
			var mx: float = steps[-1] if steps.size() > 0 else 0.0
			d[a] = {"keys": nk, "first_key_s": snappedf(first, 0.0001), "last_key_s": snappedf(last, 0.0001), "imported_length_s": snappedf(an.length, 0.0001),
				"seam_max_rad": snappedf(seam, 0.0001), "step_max_rad": snappedf(mx, 0.0001), "tracks_with_dup_closing_key": dup}
		out[f] = d
	var fa := FileAccess.open("res://crab_clips_v61.json", FileAccess.WRITE); fa.store_string(JSON.stringify(out, " "))
	print("CRAB61 done")
	quit()

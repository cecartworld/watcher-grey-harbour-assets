extends SceneTree
## TEMPORARY: list Bureau-crab clips after Godot import and measure the LunchBreak root-bone travel (NOT godot-pier)
func _initialize() -> void:
	var out := {}
	for f in DirAccess.get_files_at("res://assets/crabs"):
		if not f.ends_with(".glb"): continue
		var n: Node = (load("res://assets/crabs/" + f) as PackedScene).instantiate()
		var ap: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
		var d := {}
		for a in ap.get_animation_list():
			var an: Animation = ap.get_animation(a)
			var info := {"len_s": snappedf(an.length, 0.001), "tracks": an.get_track_count()}
			for ti in an.get_track_count():
				if String(an.track_get_path(ti)).ends_with(":root") and an.track_get_type(ti) == Animation.TYPE_POSITION_3D:
					var mx := 0.0; var p0: Vector3 = an.position_track_interpolate(ti, 0.0)
					for k in 200:
						var p: Vector3 = an.position_track_interpolate(ti, an.length * k / 199.0); mx = max(mx, p.distance_to(p0))
					info["root_max_travel_m"] = snappedf(mx, 0.001)
					info["root_loop_gap_m"] = snappedf(an.position_track_interpolate(ti, an.length).distance_to(p0), 0.0001)
			d[a] = info
		out[f] = d
	print("CRABCLIPS ", JSON.stringify(out))
	quit()

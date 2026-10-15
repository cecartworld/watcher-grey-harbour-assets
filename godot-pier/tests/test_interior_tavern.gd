extends "res://tests/interior_test_base.gd"
## INT_TAVERN v4 in the real game (scripts/interior_door.gd, interior_tavern.gd, meat_clown_flyer.gd, main.gd).
##  1. walk in from the plaza (background load, SpawnIn at the POCKET, town hidden + paused, audio indoors)
##  2. default state: no MeatClown / Convention / Banner node shown, INT_TAVERN_Sign_Default up, the 7 regulars
##     seated + animating, the 5 MEAT Clown attendees hidden; every patron on the one shared material
##  3. CEC's chairs: Chair_01..12 face their tables, the settle faces the hearth, the piano stool sits at the piano
##     (measured from the geometry: back-rest centroid -> seat centroid, dot with the direction to the table)
##  4. per patron (all clips sampled): animates, not a T-pose, hips on the seat, facing its table (Peg + Mortadella
##     (0,0,-1)), skinned vertices inside the chair's back-rest / seat or a room collider (reported per character)
##  5. walk round, walk out, tap in and leave (the v6.1 checks)
##  6. MEAT Clown flow (flags in a temporary save file): flyer at FLYER_Spot_C picked up by a tap (or interact),
##     inspect view full screen, meat_clown_flyer_found saved; flyer at Spot_B picked up by walking onto it;
##     not dark -> no event yet; next Tavern visit -> meat_clown_event_active + _seen, convention dressed (banner,
##     attendees, no default sign, 5 regulars + their colliders out); the period changes while inside -> still on;
##     leave -> over, never again; "after dark" path; flags reload from the file.
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_interior_tavern.gd -- --audio_headless=true --whale_in=9999

const TEST_STATE := "user://test_meat_clown_state.json"
const REGULARS := ["Hook", "OldJory", "Silas", "Ned", "DozyDan", "Barnaby", "Peg"]
const ATTENDEES := ["Brisket", "Saveloy", "Chuckles", "Gristle", "Mortadella"]
const REPLACED := ["OldJory", "Silas", "Ned", "Barnaby", "DozyDan"]
const SEAT_TABLE := {"Hook": "Table_T3", "OldJory": "Table_T3", "Silas": "Table_T2", "Ned": "Table_T2", "DozyDan": "Table_T1",
	"Barnaby": "Barrel_B1", "Brisket": "Table_T1", "Saveloy": "Table_T2", "Chuckles": "Table_T2", "Gristle": "Table_T3"}
const FACE_FIXED := {"Peg": Vector3(0, 0, -1), "Mortadella": Vector3(0, 0, -1)}

var findings := {}     # patron -> Array of notes


func _run() -> void:
	await _boot("InteriorDoor")
	var dlg = main.dialogue
	var real_state: String = dlg.state_path
	dlg.state_path = TEST_STATE           # keep the player's save out of this
	for f in main.MEAT_CLOWN_FLAGS:
		dlg.flags.erase(f)
	main.meat_clown_forced = false
	main.day_night.set_period("noon", true)
	print("=== INT_TAVERN v4 interior ===")
	await _walk_in(Vector3(-0.065, 0.3, 26.0), "INT_TAVERN")
	if it == null:
		_finish(real_state)
		return
	_check_default_state()
	_check_chairs()
	await _check_patrons(REGULARS)
	await _check_culling()
	await _walk_room([[Vector2(0, 1), 1.6], [Vector2(1, 0), 1.2], [Vector2(-1, 0), 2.4], [Vector2(1, 0), 1.2], [Vector2(0, -1), 0.6]],
		Vector3(-4.9, 0.0, 34.5), Vector3(4.9, 3.3, 41.9))
	await _walk_out()
	await _tap_in_and_leave()
	await _meat_clown_flow()
	_finish(real_state)


func _finish(real_state: String) -> void:
	var dlg = main.dialogue
	for f in main.MEAT_CLOWN_FLAGS:       # nothing left behind, then back to the real save path
		dlg.set_flag(f, false)
	dlg.state_path = real_state
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_STATE))
	print("--- patron findings ---")
	for k in findings:
		print("  %-10s %s" % [k, "; ".join(findings[k]) if findings[k].size() else "ok"])
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)


# ------------------------------------------------------------------ helpers

func _event_name_nodes() -> Array:
	return it.find_children("*", "Node3D", true, false).filter(func(n): return it._is_event_name(String(n.name)))


func _patron(k: String) -> Node3D:
	return it.patrons[k]["node"] if it.patrons.has(k) else null


func _col_centre(nm: String) -> Vector3:
	var b := it.find_child("COL_INT_TAVERN_" + nm, true, false)
	if b == null:
		b = it.find_child("COL_" + nm, true, false)
	if b == null:
		return Vector3.INF
	var pts := PackedVector3Array()
	for cs in b.find_children("*", "CollisionShape3D", true, false):
		var sh = cs.shape
		if sh is ConvexPolygonShape3D:
			for q in sh.points:
				pts.append(cs.global_transform * q)
		elif sh is BoxShape3D:
			pts.append(cs.global_position)
	var c := Vector3.ZERO
	for q in pts:
		c += q
	return c / maxf(pts.size(), 1)


var _tops := {}
func _col_top(b: Node) -> float:
	if not _tops.has(b):
		var t := -INF
		for cs in b.find_children("*", "CollisionShape3D", true, false):
			if cs.shape is ConvexPolygonShape3D:
				for q in cs.shape.points:
					t = maxf(t, (cs.global_transform * q).y)
		_tops[b] = t
	return _tops[b]


func _verts(mi: MeshInstance3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	var xf := mi.global_transform
	for s in mi.mesh.get_surface_count():
		for v in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			out.append(xf * v)
	return out


func _centroid(pts: Array) -> Vector3:
	var c := Vector3.ZERO
	for q in pts:
		c += q
	return c / maxf(pts.size(), 1)


## a seat's front from its geometry: back-rest centroid (above y0 + back_h) -> seat centroid (y0 + lo..hi)
func _front(pts: PackedVector3Array, y0: float, lo: float, hi: float, back_h: float) -> Vector3:
	var back := []
	var seat := []
	for q in pts:
		var h := q.y - y0
		if h > back_h:
			back.append(q)
		elif h > lo and h < hi:
			seat.append(q)
	var d := _centroid(seat) - _centroid(back)
	d.y = 0
	return d.normalized()


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z).normalized()


func _note(k: String, s: String) -> void:
	if not findings.has(k):
		findings[k] = []
	if s != "":
		findings[k].append(s)


# ------------------------------------------------------------------ 2. default state

func _check_default_state() -> void:
	var evn := _event_name_nodes()
	var shown := evn.filter(func(n): return n.is_visible_in_tree())
	var grp: Node3D = it.find_child("EVENT_MeatClown", true, false)
	var npc: Node3D = it.find_child("INT_TAVERN_NPC_MeatClown", true, false)
	_check("default: no MeatClown/Convention/Banner node shown", not main.meat_clown_event_active() and evn.size() > 10 and shown.is_empty(),
		"(%d named nodes, shown %s)" % [evn.size(), shown.map(func(n): return n.name)])
	_check("default: EVENT_MeatClown + INT_TAVERN_NPC_MeatClown hidden, disabled", grp != null and npc != null and not grp.visible
		and grp.process_mode == Node.PROCESS_MODE_DISABLED and not npc.visible)
	_check("no position-based banner cut left (v3 BANNER box gone)", not ("BANNER_V3" in it) and not it.has_method("_split_box"))
	var sign: Node3D = it.find_child("INT_TAVERN_Sign_Default", true, false)
	_check("default: INT_TAVERN_Sign_Default shown", sign != null and sign.is_visible_in_tree())
	var regs := REGULARS.filter(func(k): return _patron(k) != null and _patron(k).is_visible_in_tree())
	var att := ATTENDEES.filter(func(k): return _patron(k) != null and _patron(k).is_visible_in_tree())
	_check("default: the 7 regulars visible, no attendee", regs.size() == 7 and att.is_empty() and it.patrons.size() == 12,
		"(%d patrons; visible %s %s)" % [it.patrons.size(), regs, att])
	var mats := {}
	var shadows := 0
	for k in it.patrons:
		for mi in _patron(k).find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				mats[mi.get_active_material(i)] = true
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadows += 1
	_check("patrons share one material (vertex colour), no shadow casting", mats.size() == 1 and mats.keys()[0] == it.patron_mat
		and it.patron_mat.vertex_color_use_as_albedo and shadows == 0, "(%d materials)" % mats.size())


# ------------------------------------------------------------------ 3. chairs

func _check_chairs() -> void:
	var y0: float = it.global_position.y
	var tables := {"T1": _col_centre("Table_T1"), "T2": _col_centre("Table_T2"), "T3": _col_centre("Table_T3")}
	var worst := 1.0
	var lines := []
	for i in range(1, 13):
		var nm := "INT_TAVERN_Chair_%02d" % i
		var mi := it.find_child(nm, true, false) as MeshInstance3D
		if mi == null:
			worst = -1.0
			lines.append("%s missing" % nm)
			continue
		var f := _front(_verts(mi), y0, 0.30, 0.50, 0.60)
		var best := ""
		var bd := INF
		for t in tables:
			var d: float = Vector2(tables[t].x - mi.global_position.x, tables[t].z - mi.global_position.z).length()
			if d < bd:
				bd = d
				best = t
		var dot := f.dot(_flat(tables[best] - mi.global_position))
		worst = minf(worst, dot)
		lines.append("%02d>%s %.2f" % [i, best, dot])
	_check("12 chairs face their tables (dot seat front . to-table)", worst > 0.95, "(min %.3f) %s" % [worst, " ".join(lines)])
	# the settle (part of INT_TAVERN_Furniture, inside COL_INT_TAVERN_Settle's footprint) faces the hearth
	var furn := it.find_child("INT_TAVERN_Furniture", true, false) as MeshInstance3D
	var lo := it.global_position + Vector3(3.13, 0, 36.03)
	var hi := it.global_position + Vector3(3.79, 2.0, 37.97)
	var pts := PackedVector3Array()
	for q in _verts(furn):
		if q.x > lo.x and q.x < hi.x and q.z > lo.z and q.z < hi.z:
			pts.append(q)
	var sf := _front(pts, y0, 0.30, 0.50, 0.75)
	var hearth := _col_centre("Hearth")
	var sd := sf.dot(_flat(hearth - _centroid(Array(pts))))
	_check("the settle faces the hearth", pts.size() > 50 and sd > 0.9, "(front %s, dot %.3f, %d verts)" % [sf, sd, pts.size()])
	# the piano stool is round (no front): it must stand at the piano keys
	var st := it.find_child("INT_TAVERN_Stool_11", true, false) as MeshInstance3D
	var piano := _col_centre("Piano")
	var gap := Vector2(st.global_position.x - piano.x, st.global_position.z - piano.z)
	var sv := _verts(st)
	var xs := Array(sv).map(func(q): return q.x)
	var zs := Array(sv).map(func(q): return q.z)
	var round_ := absf((xs.max() - xs.min()) - (zs.max() - zs.min())) < 0.05
	_check("the piano stool sits at the piano (round: no facing)", gap.length() < 0.9 and round_,
		"(%.2f m from the piano centre, %.2f x %.2f m)" % [gap.length(), xs.max() - xs.min(), zs.max() - zs.min()])


# ------------------------------------------------------------------ 4. patrons

func _skin_xf(mi: MeshInstance3D, sk: Skeleton3D) -> Array:
	var xfs := []
	var skin := mi.skin
	for i in skin.get_bind_count():
		var b := skin.get_bind_bone(i)
		if b < 0:
			b = sk.find_bone(skin.get_bind_name(i))
		xfs.append(sk.global_transform * sk.get_bone_global_pose(b) * skin.get_bind_pose(i))
	return xfs


func _skinned(mi: MeshInstance3D, sk: Skeleton3D, arr: Array) -> PackedVector3Array:
	var xfs := _skin_xf(mi, sk)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var n := W.size() / V.size()
	var out := PackedVector3Array()
	out.resize(V.size())
	for i in V.size():
		var p := Vector3.ZERO
		for j in n:
			var w := W[i * n + j]
			if w > 0.0:
				p += (xfs[B[i * n + j]] as Transform3D) * V[i] * w
		out[i] = p
	return out


## the chair under a seat (Chair_* / Stool_* within 0.25 m) -> its frame (r, f), seat top and two boxes in that frame
func _chair_boxes(seat: Vector3) -> Dictionary:
	var y0: float = it.global_position.y
	for n in it.find_children("INT_TAVERN_*", "MeshInstance3D", true, false):
		var nm := String(n.name)
		if not (nm.begins_with("INT_TAVERN_Chair_") or nm.begins_with("INT_TAVERN_Stool_")):
			continue
		if Vector2(n.global_position.x - seat.x, n.global_position.z - seat.z).length() > 0.25:
			continue
		var pts := _verts(n)
		var has_back := nm.begins_with("INT_TAVERN_Chair_")
		var f := _front(pts, y0, 0.30, 0.50, 0.60) if has_back else Vector3(0, 0, 1)
		var r := Vector3.UP.cross(f)
		var c: Vector3 = n.global_position
		var top := -INF     # seat top: highest point of the front half (a stool: its highest point)
		for q in pts:
			if not has_back or ((q - c).dot(f) > 0.02 and q.y - y0 < 0.75):
				top = maxf(top, q.y - y0)
		var back := AABB()
		var slab := AABB()
		var nb := 0
		var ns := 0
		for q in pts:
			var l := Vector3((q - c).dot(r), q.y - y0, (q - c).dot(f))
			if has_back and l.y > top + 0.04:
				back = AABB(l, Vector3.ZERO) if nb == 0 else back.expand(l)
				nb += 1
			elif l.y > top - 0.05 and l.y <= top + 0.005:
				slab = AABB(l, Vector3.ZERO) if ns == 0 else slab.expand(l)
				ns += 1
		if has_back:   # the slab must not reach into the back-rest's depth
			var cut := back.end.z if back.position.z < 0 else back.position.z
			if slab.position.z < cut and back.position.z < 0:
				slab = AABB(Vector3(slab.position.x, slab.position.y, cut), Vector3(slab.size.x, slab.size.y, slab.end.z - cut))
		return {"name": nm.trim_prefix("INT_TAVERN_"), "c": c, "r": r, "f": f, "top": top, "back": back if nb else AABB(),
			"slab": slab, "has_back": has_back}
	return {}


func _depth_in(b: AABB, l: Vector3) -> float:
	if b.size.x <= 0.0 or b.size.y <= 0.0 or b.size.z <= 0.0 or not b.has_point(l):
		return -1.0
	var d := minf(l.x - b.position.x, b.end.x - l.x)
	d = minf(d, minf(l.y - b.position.y, b.end.y - l.y))
	d = minf(d, minf(l.z - b.position.z, b.end.z - l.z))
	return d if d > 0.01 else -1.0     # 1 cm tolerance


func _check_patrons(names: Array) -> void:
	it.cull_offscreen = false
	await _frames(2)
	var y0: float = it.global_position.y
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var all_ok := {"anim": true, "tpose": true, "seat": true, "face": true}
	for k in names:
		var ch := _patron(k)
		_note(k, "")
		if ch == null:
			_note(k, "MISSING")
			all_ok["anim"] = false
			continue
		var sk := ch.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var mi := sk.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		var ap: AnimationPlayer = it.patrons[k]["anim"]
		var arr := mi.mesh.surface_get_arrays(0)
		var own: Array = ch.find_children("COL_*", "StaticBody3D", true, false).map(func(b): return b.get_rid())
		for o in it.patrons:   # other patrons' own boxes don't count
			own.append_array(_patron(o).find_children("COL_*", "StaticBody3D", true, false).map(func(b): return b.get_rid()))
		var hips := sk.find_bone("hips")
		var seat: Vector3 = (it.patrons[k]["mount"] as Node3D).global_position
		# animates: bone rotations move over 40 frames on its main clip
		var r0 := []
		for b in sk.get_bone_count():
			r0.append(sk.get_bone_pose_rotation(b))
		await _frames(40)
		var moved := 0.0
		for b in sk.get_bone_count():
			moved = maxf(moved, sk.get_bone_pose_rotation(b).angle_to(r0[b]))
		var playing := ap != null and ap.is_playing() and ap.active
		var loops: bool = ap != null and Array(ap.get_animation_list()).all(func(c): return ap.get_animation(c).loop_mode == Animation.LOOP_LINEAR)
		var still := []
		var tpose := 0
		var chair := _chair_boxes(seat)
		var back_thick := 0.0
		if chair.size() and chair.has_back:
			back_thick = chair.back.size.z
		var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var nw := W.size() / (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var back_hits := 0
		var back_deep := 0.0
		var back_through := 0
		var col_bones := {}
		var seat_hits := 0
		var seat_deep := 0.0
		var col_hits := {}
		var hips_h := []
		var samples := 0
		var clip_list: Array = []
		var clip_mv := {}
		if ap:
			clip_list = Array(ap.get_animation_list())
		for clip in clip_list:
			var a := ap.get_animation(clip)
			var poses := []
			for frac in [0.05, 0.3, 0.55, 0.8]:
				ap.play(clip)
				ap.seek(a.length * frac, true)
				var gp := []
				for b in sk.get_bone_count():
					gp.append(sk.get_bone_pose_rotation(b))
				poses.append(gp)
				samples += 1
				var g := func(bn: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bn)).origin
				hips_h.append(g.call("hips").y - y0)
				var la: Vector3 = (g.call("forearm_L") - g.call("upperarm_L")).normalized()
				var ra: Vector3 = (g.call("forearm_R") - g.call("upperarm_R")).normalized()
				if absf(la.y) < 0.35 and absf(ra.y) < 0.35:
					tpose += 1
				var pts := _skinned(mi, sk, arr)
				for i in range(0, pts.size(), 2):
					var q := pts[i]
					if chair.size():
						var l := Vector3((q - chair.c).dot(chair.r), q.y - y0, (q - chair.c).dot(chair.f))
						var bk: AABB = chair.back
						if bk.size.z > 0.0 and l.x > bk.position.x and l.x < bk.end.x and l.y > bk.position.y and l.y < bk.end.y:
							var pen := bk.end.z - l.z     # how far behind the back-rest's front face
							if pen > 0.01 and pen < bk.size.z + 0.15:
								back_hits += 1
								back_deep = maxf(back_deep, pen)
								if pen > bk.size.z:
									back_through += 1
						var ds := _depth_in(chair.slab, l)
						if ds > 0.0:
							seat_hits += 1
							seat_deep = maxf(seat_deep, ds)
					var pq := PhysicsPointQueryParameters3D.new()
					pq.position = q
					pq.exclude = own
					for hit in space.intersect_point(pq, 4):
						var cn := String(hit.collider.name).replace("-convcolonly", "").trim_prefix("COL_INT_TAVERN_")
						if cn.contains("Floor"):
							continue
						if cn.contains("Table") and q.y < _col_top(hit.collider) - 0.06:
							continue    # table colliders are solid to the floor; only the top counts (knees go under)
						col_hits[cn] = col_hits.get(cn, 0) + 1
						var bi := 0
						for j in nw:
							if W[i * nw + j] > W[i * nw + bi]:
								bi = j
						var bn: String = mi.skin.get_bind_name(B[i * nw + bi]) if mi.skin.get_bind_name(B[i * nw + bi]) != "" else sk.get_bone_name(mi.skin.get_bind_bone(B[i * nw + bi]))
						col_bones[cn + ":" + bn] = col_bones.get(cn + ":" + bn, 0) + 1
			var mv := 0.0
			for b in sk.get_bone_count():
				for s in range(1, poses.size()):
					mv = maxf(mv, (poses[s][b] as Quaternion).angle_to(poses[0][b]))
			clip_mv[clip] = mv
			if mv < 0.02:
				still.append(clip)
		var main_mv: float = clip_mv.get(it.patrons[k]["main"], 0.0)
		if not (playing and (moved > 0.02 or main_mv > 0.05)):
			all_ok["anim"] = false
			_note(k, "NOT ANIMATING (40 frames: %.3f rad, main clip range %.3f rad)" % [moved, main_mv])
		if still.size():
			_note(k, "clip(s) %s barely move" % [still])
		if tpose > 0:
			all_ok["tpose"] = false
			_note(k, "T-POSE-like arms in %d/%d samples" % [tpose, samples])
		# seated: hips over the seat, at seat height
		var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(hips).origin
		var hmin: float = hips_h.min() if hips_h.size() else 0.0
		var hmax: float = hips_h.max() if hips_h.size() else 0.0
		var top: float = chair.top if chair.size() else -1.0
		var seat_desc := "%s top %.2f, back %.1f cm" % [chair.name, top, back_thick * 100.0] if chair.size() else "no chair/stool mesh (seat empty at y %.2f)" % (seat.y - y0)
		var on_seat := chair.size() == 0 or (hmin > top - 0.02 and hmax < top + 0.25)
		if not on_seat:
			all_ok["seat"] = false
			_note(k, "hips %.2f..%.2f m vs %s" % [hmin, hmax, seat_desc])
		# facing: knees (thigh -> shin) and the model's +Z vs the table (or Ops' fixed forward)
		ap.play(it.patrons[k]["main"])
		ap.seek(0.0, true)
		var g2 := func(bn: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bn)).origin
		var knees: Vector3 = _flat((g2.call("shin_L") + g2.call("shin_R")) * 0.5 - (g2.call("thigh_L") + g2.call("thigh_R")) * 0.5)
		var front := _flat(ch.global_basis.z)
		var want: Vector3
		var want_s := ""
		if FACE_FIXED.has(k):
			want = FACE_FIXED[k]
			want_s = "Ops' (0,0,-1)"
		elif SEAT_TABLE.has(k):
			want = _flat(_col_centre(SEAT_TABLE[k]) - seat)
			want_s = SEAT_TABLE[k]
		var fd := front.dot(want)
		var kd := knees.dot(want) if knees != Vector3.ZERO else 1.0
		if fd < 0.8 or kd < 0.5:
			all_ok["face"] = false
			_note(k, "faces %s (knees %s) vs %s: dot %.2f / knees %.2f" % [front, knees, want_s, fd, kd])
		if chair.size() and back_hits:
			_note(k, "%d vertex samples behind %s's back-rest front face (max %.1f cm; back-rest %.1f cm thick; %d come out behind it)" % [
				back_hits, chair.name, back_deep * 100.0, back_thick * 100.0, back_through])
		if chair.size() and seat_deep > 0.02:
			_note(k, "%d verts sink into %s's seat (max %.1f cm)" % [seat_hits, chair.name, seat_deep * 100.0])
		if col_hits.size():
			_note(k, "vertex samples inside room colliders %s by bone %s" % [col_hits, col_bones])
		print("  %-10s %-10s clips %s loop %s moved %.2f rad, range %s | hips %.2f..%.2f (%s) | front.dot %.2f knees.dot %.2f (%s) | back %d (%.1f cm) seat %d (%.1f cm) | cols %s" % [
			k, it.patrons[k]["main"], clip_list, loops, moved, clip_mv.keys().map(func(c): return "%s %.2f" % [c, clip_mv[c]]), hmin, hmax, seat_desc, fd, kd, want_s, back_hits, back_deep * 100.0,
			seat_hits, seat_deep * 100.0, col_hits])
		ap.play(it.patrons[k]["main"])
		ap.seek(randf() * ap.get_animation(it.patrons[k]["main"]).length, true)
	var tag := "regulars" if names == REGULARS else "convention"
	_check("%s: every patron animates (looping clips, own phase)" % tag, all_ok["anim"])
	_check("%s: no T-pose in any clip sample" % tag, all_ok["tpose"])
	_check("%s: hips on the seat (chair top .. +0.25 m)" % tag, all_ok["seat"])
	_check("%s: facing their table / Ops' (0,0,-1) for Peg + Mortadella" % tag, all_ok["face"])
	it.cull_offscreen = true


func _check_culling() -> void:
	# random phases: the regulars on the same main clip are not in lockstep
	var phases := {}
	for k in REGULARS:
		var ap: AnimationPlayer = it.patrons[k]["anim"]
		phases[k] = "%s@%.2f" % [ap.current_animation, ap.current_animation_position]
	var cam := main.get_viewport().get_camera_3d()
	var keep := cam.global_transform
	cam.global_transform = Transform3D(Basis.looking_at(Vector3(0, 0, -1)), it.global_position + Vector3(0, 1.6, 34.6))   # at the door, facing out
	it._cull_patrons()
	var paused := REGULARS.filter(func(k): return not it.patrons[k]["anim"].active)
	cam.global_transform = keep
	cam.global_transform = Transform3D(Basis.looking_at(Vector3(0, -0.2, 1)), it.global_position + Vector3(0, 1.6, 34.6))   # into the room
	it._cull_patrons()
	var running := REGULARS.filter(func(k): return it.patrons[k]["anim"].active)
	cam.global_transform = keep
	_check("offscreen patrons pause their AnimationPlayer", paused.size() >= 5 and running.size() >= 5,
		"(facing out: %d paused; into the room: %d running)" % [paused.size(), running.size()])
	print("  phases %s" % phases)
	await _frames(2)


# ------------------------------------------------------------------ 6. MEAT Clown flow

func _saved() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(TEST_STATE)) if FileAccess.file_exists(TEST_STATE) else null
	if d is Dictionary and d.has("flags"):
		return d["flags"]
	return d if d is Dictionary else {}


func _go_to_flyer(fl: Node3D, dist: float) -> void:
	var t: Vector3 = fl.pick_point()
	p.global_position = t + Vector3(-dist, 0.4, 0)
	p.velocity = Vector3.ZERO
	main.set("_safe_pos", p.global_position)
	var view: Node3D = main.get_node("View")
	view.camera_rotation.y = -90.0      # look +X, at the flyer
	view.rotation_degrees = view.camera_rotation
	await _frames(30)


func _meat_clown_flow() -> void:
	var dlg = main.dialogue
	print("--- MEAT Clown flyer + event flow ---")
	for f in main.MEAT_CLOWN_FLAGS:
		dlg.set_flag(f, false)
	# (a) Spot C, picked up with a tap on it (interact if the camera doesn't show it)
	var fl: Node3D = main.spawn_meat_clown_flyer("C")
	await _frames(5)
	var spot: Node3D = fl.spot_node
	_check("flyer spawned at FLYER_Spot_C", fl.spot == "FLYER_Spot_C" and fl.item.is_visible_in_tree()
		and Vector2(fl.item.global_position.x - 46.0, fl.item.global_position.z - 19.0).length() < 0.05,
		"(at %s, spot y %.2f)" % [fl.item.global_position, spot.global_position.y])
	await _go_to_flyer(fl, 2.4)
	_check("hint shows within 3 m", fl._hint.visible)
	var cam := main.get_viewport().get_camera_3d()
	var how := "tap"
	if not cam.is_position_behind(fl.pick_point()) and main.get_viewport().get_visible_rect().has_point(cam.unproject_position(fl.pick_point())):
		await _tap(cam.unproject_position(fl.pick_point()))
	else:
		how = "interact (flyer off screen)"
		await _press_interact()
	await _frames(3)
	var tr: TextureRect = fl.inspect_layer.find_child("Flyer", true, false) if fl.inspect_layer else null
	_check("picked up by %s -> inspect view full screen" % how, fl.picked and fl.inspect_open and tr != null and tr.texture != null
		and tr.get_global_rect().size.y > main.get_viewport().get_visible_rect().size.y * 0.7, "(%s)" % (tr.get_global_rect() if tr else "none"))
	_check("meat_clown_flyer_found set and saved", dlg.flags.get("meat_clown_flyer_found", false) and _saved().get("meat_clown_flyer_found", false))
	_check("player held while the flyer is open", not p.controls_enabled)
	await _tap(Vector2(40, 40))
	await _frames(3)
	_check("tap closes it; player free; flyer gone", (not is_instance_valid(fl) or not fl.inspect_open) and p.controls_enabled)
	await _frames(3)
	_check("noon: no event from the flyer alone", not main.meat_clown_event_active())
	# (b) Spot B, walk onto it
	dlg.set_flag("meat_clown_flyer_found", false)
	fl = main.spawn_meat_clown_flyer("B")
	await _frames(5)
	await _go_to_flyer(fl, 2.0)
	var flr := fl
	var steer := func() -> Vector2:
		var d: Vector3 = flr.pick_point() - p.global_position
		return Vector2(d.x, d.z).normalized()
	var got: bool = await _walk_until(Vector2(1, 0), 5.0, func() -> bool: return flr.picked, steer)
	_check("walk-up pickup at FLYER_Spot_B", got and fl.inspect_open and dlg.flags.get("meat_clown_flyer_found", false))
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	root.push_input(ev)
	await _frames(3)
	_check("a key closes the inspect view", (not is_instance_valid(fl) or not fl.inspect_open) and p.controls_enabled)
	# (c) the next Tavern visit starts the convention and counts as seen
	_check("not active before the Tavern visit", not main.meat_clown_event_active() and not dlg.flags.get("meat_clown_event_seen", false))
	p.global_position = Vector3(-0.065, 0.3, 30.0)
	main.set("_safe_pos", p.global_position)
	await _frames(80)
	var got_in: bool = await _walk_until(Vector2(0, 1), 10.0, func() -> bool: return door.inside)
	await _frames(40)
	_check("Tavern visit -> meat_clown_event_active + meat_clown_event_seen (saved)", got_in and main.meat_clown_event_active()
		and dlg.flags.get("meat_clown_event_seen", false) and _saved().get("meat_clown_event_active", false) and _saved().get("meat_clown_event_seen", false))
	var grp: Node3D = it.find_child("EVENT_MeatClown", true, false)
	var banner: Node3D = it.find_child("EVENT_MeatClown_Banner", true, false)
	var sign: Node3D = it.find_child("INT_TAVERN_Sign_Default", true, false)
	var vis: Array = it.patrons.keys().filter(func(k): return _patron(k).is_visible_in_tree())
	vis.sort()
	var want := ATTENDEES + ["Hook", "Peg"]
	want.sort()
	_check("convention: banner + EVENT_MeatClown shown, default sign hidden", banner.is_visible_in_tree() and grp.can_process() and not sign.visible)
	_check("convention: 5 attendees + Hook + Peg, replaced regulars out", vis == want, "(%s)" % [vis])
	var col_off: bool = REPLACED.all(func(k): return _patron(k).find_children("COL_*", "StaticBody3D", true, false).all(func(b): return not b.can_process()))
	var col_on: bool = grp.find_children("COL_*", "StaticBody3D", true, false).all(func(b): return b.can_process())
	_check("replaced regulars' colliders off, event colliders on", col_off and col_on)
	await _check_patrons(ATTENDEES)
	main.day_night.set_period("twilight", true)   # clock moves on while you are at the party: it stays on
	await _frames(5)
	_check("period change inside: convention still on (ends when you leave)", main.meat_clown_event_active())
	door.leave()
	await _frames(80)
	_check("leave -> convention over (flag cleared, saved)", not main.meat_clown_event_active() and not _saved().get("meat_clown_event_active", false)
		and _saved().get("meat_clown_event_seen", false))
	main.day_night.set_period("dark", true)
	await _frames(3)
	_check("seen once: never comes back (dark, flyer found)", not main.meat_clown_event_active())
	# (d) after dark path: flyer found, not seen, dark -> on without a Tavern visit
	main.day_night.set_period("noon", true)
	dlg.set_flag("meat_clown_event_seen", false)
	await _frames(2)
	main.day_night.set_period("dark", true)
	await _frames(3)
	_check("after dark (flyer found, not seen) -> event active", main.meat_clown_event_active())
	# (e) the flags reload from the save file
	var before := {}
	for f in main.MEAT_CLOWN_FLAGS:
		before[f] = bool(dlg.flags.get(f, false))
	for f in main.MEAT_CLOWN_FLAGS:
		dlg.flags.erase(f)
	dlg._load_state()
	var after := {}
	for f in main.MEAT_CLOWN_FLAGS:
		after[f] = bool(dlg.flags.get(f, false))
	_check("MEAT Clown flags persist (reloaded from the save)", before == after and after["meat_clown_flyer_found"], "(%s)" % after)
	# (f) debug force: on/off without touching seen
	main.set_meat_clown_event(false)
	main.set_meat_clown_event(true, true)
	_check("--meat_clown / F9 force on (forced, no auto end)", main.meat_clown_event_active() and main.meat_clown_forced)
	main.set_meat_clown_event(false)
	main.day_night.set_period("noon", true)

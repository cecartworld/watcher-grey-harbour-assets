class_name GHPolyforkExtras
extends Node3D
## Background layer only (CEC: implement on a branch; merge still waits). New node "PolyforkExtras_v1".
## Does not move, reparent, or re-dress the locked Eighth Channel stage, and does not edit landscape meshes.
## Eight free Polyfork LP characters (characters-v2) walk fringe loops via one shared script. They are props,
## not Popochiu NPCs: no colliders, no dialogue tree. One Walk clip (fisherman-in-waders) is retargeted by
## bone name onto the shared Mixamo skeleton. Slot-tourist's loud clothes are pulled toward the murky palette.
## Newspaper boxes are one MultiMesh. Bandstand Polyfork is intentionally not used.
const DIR := "res://assets/props/polyfork_extras/"
const SPEED := 0.62
const STAGE_MIN := Vector2(39.0, 26.5)
const STAGE_MAX := Vector2(51.0, 37.0)
## id, file, xz polyline, meet index, partner, start index, dir, backwards source line, area
const WALKERS := [
	{"id": "fisherman_waders", "file": "fisherman-in-waders-6dc25e.glb", "meet": 2, "partner": "hanga_roa", "start": 0, "dir": 1, "say": "the tide", "area": "boardwalk",
		"xz": [[-30.0, 1.28], [-27.6, 1.28], [-25.2, 1.28], [-22.8, 1.28], [-20.4, 1.28]]},
	{"id": "hanga_roa", "file": "hanga-roa-fisherman-e56812.glb", "meet": 2, "partner": "fisherman_waders", "start": 4, "dir": -1, "say": "the nets", "area": "boardwalk",
		"xz": [[-30.0, 0.22], [-27.6, 0.22], [-25.2, 0.22], [-22.8, 0.22], [-20.4, 0.22]]},
	{"id": "lake_angler", "file": "lake-angler-1c4740.glb", "meet": -1, "partner": "", "start": 0, "dir": 1, "say": "", "area": "pier",
		"xz": [[1.05, -4.4], [1.05, -6.8], [1.05, -9.2], [1.05, -11.6], [1.05, -14.0]]},
	{"id": "holidaymaker", "file": "holidaymaker-in-a-sun-2ba5e5.glb", "meet": 2, "partner": "slot_tourist", "start": 0, "dir": 1, "say": "one penny", "area": "boardwalk",
		"xz": [[6.6, 1.28], [8.4, 1.28], [10.2, 1.28], [12.0, 1.28], [13.8, 1.28]]},
	{"id": "slot_tourist", "file": "slot-tourist-08b37d.glb", "meet": 2, "partner": "holidaymaker", "start": 4, "dir": -1, "say": "the reels", "area": "boardwalk", "remix": true,
		"xz": [[6.6, 0.22], [8.4, 0.22], [10.2, 0.22], [12.0, 0.22], [13.8, 0.22]]},
	{"id": "cove_trader", "file": "cove-trader-0f94a6.glb", "meet": 2, "partner": "townswoman", "start": 0, "dir": 1, "say": "fresh cove", "area": "quay",
		"xz": [[-23.2, 23.15], [-21.4, 23.15], [-19.6, 23.15], [-17.8, 23.15], [-16.0, 23.15]]},
	{"id": "townswoman", "file": "townswoman-5aa87f.glb", "meet": 2, "partner": "cove_trader", "start": 4, "dir": -1, "say": "grey fog", "area": "quay",
		"xz": [[-23.2, 22.15], [-21.4, 22.15], [-19.6, 22.15], [-17.8, 22.15], [-16.0, 22.15]]},
	{"id": "saloon_keeper", "file": "saloon-keeper-5eed40.glb", "meet": -1, "partner": "", "start": 0, "dir": 1, "say": "", "area": "tavern",
		"xz": [[2.4, 32.05], [3.45, 32.05], [4.5, 32.05], [5.55, 32.05], [6.6, 32.05]]},
]
## CEC t224u: these are Times machines. One at the tavern's beach-side door, one at each playable pier's
## landward rail (main, middle, building), one on the Market deck's south edge. Not the pier walk line.
## [x, z, rot_deg, tag]. Rot faces the paper toward the approach.
const NEWSPAPERS := [
	[-42.4, 1.72, 0.0, "boardwalk_west"],
	[14.7, 1.72, 180.0, "boardwalk_east"],
	[1.55, 32.45, 180.0, "tavern_beach"],
	[1.25, -1.7, -90.0, "pier_main"],
	[-10.85, -2.05, -90.0, "pier_middle"],
	[-37.1, -2.4, 115.0, "pier_building"],
	[13.2, 3.4, 180.0, "market_day"],
	[-18.5, 24.5, 15.0, "arcade"],
	[14.2, 23.6, 0.0, "times_front"],
]
## Crates and the bench stay on the boardwalk fringe. Bollards and lamps are already in GHPolyforkDressing.
const PROPS := [
	["crate", "cargo-crate-9afc44.glb", 0.80, [[-43.1, -0.18, 18.0], [-37.9, -0.12, -12.0]]],
	["bench", "back-to-back-promenade-8c153b.glb", 0.95, [[-16.5, 1.42, 0.0]]],
]

var world: Node3D
var placed: Array = []
var skipped: Array = []
var walkers: Array[GHPolyforkPathFollow] = []
var newspaper_count := 0
var remixed := false
var _donor: Animation

static func attach(w: Node3D) -> GHPolyforkExtras:
	var m: Node3D = w.main
	if m.has_node("PolyforkExtras_v1"):
		return m.get_node("PolyforkExtras_v1")
	var n := GHPolyforkExtras.new()
	n.name = "PolyforkExtras_v1"
	n.world = w
	m.add_child(n)
	n._build()
	return n

func scrub(seconds: float, dt := 1.0 / 30.0) -> void:
	var n := int(round(seconds / dt))
	for _i in n:
		for w in walkers:
			w.advance(dt)

func floor_y(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40.0, z), Vector3(x, -8.0, z))
	var h := world.get_world_3d().direct_space_state.intersect_ray(q)
	return h.position.y if h else NAN

func _blocked(x: float, z: float) -> String:
	if x > STAGE_MIN.x and x < STAGE_MAX.x and z > STAGE_MIN.y and z < STAGE_MAX.y:
		return "stage lock"
	return GHPropDressing.in_keep_out(x, z)

func _floor_ok(y: float) -> bool:
	return not is_nan(y) and y < 1.5 and y > -1.6

func _overlaps(center: Vector3, size: Vector3) -> String:
	var sh := BoxShape3D.new()
	sh.size = size.max(Vector3(0.2, 0.2, 0.2))
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = Transform3D(Basis(), center)
	for h in world.get_world_3d().direct_space_state.intersect_shape(q, 8):
		if not (h.collider is Node3D):
			continue
		var n := String(h.collider.name)
		if n in ["GH_COL_Land", "GH_COL_Plaza", "GH_COL_QuayStreet", "GH_COL_V5_PierMain_Deck"]:
			continue
		if n.contains("Walk") or n.contains("Ramp") or n.contains("Deck") or n.contains("Boardwalk"):
			continue
		var bb := GHCliffWindows.body_aabb(h.collider)
		if bb.size.x > 15.0 or bb.size.z > 15.0 or bb.end.y < center.y - size.y * 0.5 + 0.2:
			continue
		return n
	return ""

func _build() -> void:
	_donor = _donor_walk()
	for spec in WALKERS:
		_add_walker(spec)
	if _donor == null:
		skipped.append({"name": "walk_clip", "pos": Vector3.ZERO, "why": "no Walk on fisherman-in-waders"})
	_place_static("newspaper", "newspaper-box-3f2c0e.glb", 1.10, NEWSPAPERS)
	for e in PROPS:
		_place_static(e[0], e[1], e[2], e[3])
	_donor = null
	print("EXTRAS placed=", placed)
	print("EXTRAS skipped=", skipped)

func _donor_walk() -> Animation:
	var ps := load(DIR + "fisherman-in-waders-6dc25e.glb") as PackedScene
	if ps == null:
		return null
	var n := ps.instantiate()
	var anim: Animation = null
	var aps := n.find_children("*", "AnimationPlayer", true, false)
	if aps.size():
		var ap := aps[0] as AnimationPlayer
		for nm in ap.get_animation_list():
			if String(nm).to_lower().contains("walk"):
				anim = (ap.get_animation(nm) as Animation).duplicate(true)
				print("EXTRAS donor ", nm, " tracks ", anim.get_track_count(), " path0 ", anim.track_get_path(0))
				break
	n.free()
	return anim

func _add_walker(spec: Dictionary) -> void:
	spec = GHAmbientLife.walker_spec(spec)
	var id := String(spec.id)
	var pts := PackedVector3Array()
	for xz in spec.xz:
		var x := float(xz[0]); var z := float(xz[1])
		var why := _blocked(x, z)
		var y := floor_y(x, z)
		if why == "" and not _floor_ok(y):
			why = "floor %s" % y
		if why != "":
			skipped.append({"name": id, "pos": Vector3(x, y, z), "why": why})
			return
		pts.append(Vector3(x, y, z))
	var ps := load(DIR + String(spec.file)) as PackedScene
	if ps == null:
		skipped.append({"name": id, "pos": pts[0] if pts.size() else Vector3.ZERO, "why": "missing glb"})
		return
	var model := ps.instantiate() as Node3D
	var ab := _aabb(model)
	var did_remix := false
	if spec.get("remix", false):
		did_remix = _remix(model)
		remixed = did_remix or remixed
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh:
			GHPropDressing._vc_albedo(mi.mesh)
		(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fit := 1.0
	if ab.size.y < 1.35 or ab.size.y > 2.15:
		fit = 1.72 / maxf(ab.size.y, 0.001)
	model.scale = Vector3.ONE * fit
	model.position = Vector3(-ab.get_center().x, -ab.position.y, -ab.get_center().z) * fit
	var walker := GHPolyforkPathFollow.new()
	walker.name = id
	add_child(walker)
	walker.add_child(model)
	walker.model = model
	walker._foot_y = model.position.y
	walker.anim = _bind_walk(model)
	walker.walk_tracks = _enabled_tracks(walker.anim)
	walker.label = _murmur_label()
	walker.add_child(walker.label)
	walker.setup(pts, int(spec.meet), String(spec.partner), int(spec.start), int(spec.dir), GHAmbientLife.line(id, 0), SPEED)
	walker.set_meta("area", spec.area)
	if did_remix:
		walker.set_meta("palette_remix", true)
	if walker.walk_tracks < 10:
		var sk := _body_skeleton(model)
		print("EXTRAS low tracks ", id, " bones ", sk.get_bone_count() if sk else -1, " ap ", walker.anim.get_animation_list() if walker.anim else [])
	walkers.append(walker)
	placed.append({"name": id, "area": spec.area, "pos": pts[int(spec.start)], "kind": "walker", "tracks": walker.walk_tracks})

func _bind_walk(model: Node3D) -> AnimationPlayer:
	var found := model.find_children("*", "AnimationPlayer", true, false)
	var ap: AnimationPlayer = found[0] if found.size() else null
	if ap == null:
		ap = AnimationPlayer.new()
		ap.name = "AnimationPlayer"
		model.add_child(ap)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if _donor == null:
		return ap
	var anim := _retarget(_donor, model, ap)
	var lib := _library(ap)
	if lib.has_animation("GHWalk"):
		lib.remove_animation("GHWalk")
	lib.add_animation("GHWalk", anim)
	ap.play("GHWalk")
	ap.advance(0.0)
	return ap

func _library(ap: AnimationPlayer) -> AnimationLibrary:
	if ap.has_animation_library(""):
		return ap.get_animation_library("")
	var libs := ap.get_animation_library_list()
	if libs.size():
		return ap.get_animation_library(libs[0])
	var lib := AnimationLibrary.new()
	ap.add_animation_library("", lib)
	return lib

func _retarget(master: Animation, model: Node3D, ap: AnimationPlayer) -> Animation:
	var dup := master.duplicate(true) as Animation
	var base := ap.get_parent()
	var skel := _body_skeleton(model)
	var skel_rel := str(base.get_path_to(skel)) if skel else ""
	for i in dup.get_track_count():
		var p := str(dup.track_get_path(i))
		var colon := p.rfind(":")
		if colon < 0:
			dup.track_set_enabled(i, false)
			continue
		var head := p.substr(0, colon)
		var tail := p.substr(colon + 1)
		if tail in ["position", "rotation", "scale", "quaternion"]:
			var np := NodePath(head)
			var node_name := String(np.get_name(np.get_name_count() - 1)) if np.get_name_count() else ""
			var hits := model.find_children(node_name, "Node", true, false)
			if hits.is_empty():
				dup.track_set_enabled(i, false)
			else:
				dup.track_set_path(i, NodePath(str(base.get_path_to(hits[0])) + ":" + tail))
		elif skel and skel.find_bone(tail) >= 0:
			dup.track_set_path(i, NodePath(skel_rel + ":" + tail))
		else:
			dup.track_set_enabled(i, false)
	dup.loop_mode = Animation.LOOP_LINEAR
	return dup

func _body_skeleton(model: Node) -> Skeleton3D:
	for s in model.find_children("*", "Skeleton3D", true, false):
		var sk := s as Skeleton3D
		if sk.find_bone("Hips") >= 0 and sk.find_bone("LeftUpLeg") >= 0:
			return sk
	return null

func _enabled_tracks(ap: AnimationPlayer) -> int:
	if ap == null or not ap.has_animation("GHWalk"):
		return 0
	var a := ap.get_animation("GHWalk")
	var n := 0
	for i in a.get_track_count():
		if a.track_is_enabled(i):
			n += 1
	return n

func _murmur_label() -> Label3D:
	var label := Label3D.new()
	label.name = "Murmur"
	label.font_size = 24
	label.pixel_size = 0.0042
	label.position = Vector3(0.0, 2.05, 0.0)
	label.modulate = Color(0.78, 0.74, 0.66)
	label.outline_size = 8
	label.outline_modulate = Color(0.06, 0.05, 0.05, 0.92)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.visible = false
	return label

func _place_static(id: String, file: String, height: float, spots: Array) -> void:
	var ps := load(DIR + file) as PackedScene
	if ps == null:
		skipped.append({"name": id, "pos": Vector3.ZERO, "why": "missing " + file})
		return
	var scn := ps.instantiate()
	var parts: Array = []
	var ab := AABB(); var got := false
	for mi in scn.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var rel := GHPropDressing._rel(scn, mi)
		var a: AABB = rel * (mi as MeshInstance3D).mesh.get_aabb()
		ab = a if not got else ab.merge(a); got = true
		parts.append([mi.mesh, rel])
	scn.free()
	if not got:
		skipped.append({"name": id, "pos": Vector3.ZERO, "why": "no mesh"})
		return
	var s: float = height / maxf(ab.size.y, 0.001)
	var xfs: Array = []
	for at in spots:
		var x := float(at[0]); var z := float(at[1])
		var tag := String(at[3]) if at.size() > 3 else id
		var why := _blocked(x, z)
		var y := floor_y(x, z)
		if why == "" and not _floor_ok(y):
			why = "floor %s" % y
		var b := Basis.from_euler(Vector3(0.0, deg_to_rad(float(at[2])), 0.0)).scaled(Vector3.ONE * s)
		var origin := Vector3(x, y, z) - b * Vector3(ab.get_center().x, ab.position.y, ab.get_center().z)
		var xf := Transform3D(b, origin)
		if why == "":
			var center := Vector3(x, y + ab.size.y * s * 0.5, z)
			var hit := _overlaps(center, ab.size * s * 0.72)
			if hit != "":
				why = "overlaps " + hit
		if why != "":
			skipped.append({"name": id, "tag": tag, "pos": Vector3(x, y, z), "why": why})
			continue
		xfs.append(xf)
		placed.append({"name": id, "tag": tag, "area": id, "pos": Vector3(x, y, z), "kind": "prop"})
	if xfs.is_empty():
		return
	var holder := Node3D.new(); holder.name = "Prop_" + id; add_child(holder)
	for p in parts:
		GHPropDressing._vc_albedo(p[0])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = p[0]
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i] * p[1])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 64.0
		holder.add_child(mmi)
	if id == "newspaper":
		newspaper_count = xfs.size()

static func _aabb(root: Node) -> AABB:
	var ab := AABB(); var got := false
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh == null:
			continue
		var a: AABB = GHPropDressing._rel(root, mi) * (mi as MeshInstance3D).mesh.get_aabb()
		ab = a if not got else ab.merge(a); got = true
	return ab

## Loud garment colours (slot-tourist shorts and the like) toward the archive grey/brown/blue. Skin stays warm.
static func _murk(c: Color) -> Color:
	var mx := maxf(c.r, maxf(c.g, c.b))
	var mn := minf(c.r, minf(c.g, c.b))
	if mx < 0.04:
		return c
	var sat := (mx - mn) / mx
	if c.r > 0.45 and c.r > c.g and c.g > c.b and c.b < 0.40 and sat < 0.75:
		return c.lerp(Color(0.52, 0.42, 0.34), 0.22)
	if sat > 0.28 and mx > 0.25:
		var toward := Color(0.36, 0.34, 0.32)
		if c.b > c.r + 0.15 and c.b > c.g:
			toward = Color(0.30, 0.34, 0.38)
		elif c.g > c.r + 0.12 and c.g >= c.b:
			toward = Color(0.34, 0.36, 0.28)
		elif c.r > c.b + 0.15:
			toward = Color(0.42, 0.33, 0.26)
		return c.lerp(toward, 0.78)
	return c.lerp(Color(0.40, 0.38, 0.36), 0.28)

static func _remix(root: Node) -> bool:
	var changed := false
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		if mesh == null:
			continue
		var baked := ArrayMesh.new()
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			if cols.size() > 0:
				var out := PackedColorArray()
				out.resize(cols.size())
				for i in cols.size():
					out[i] = _murk(cols[i])
				arrays[Mesh.ARRAY_COLOR] = out
				changed = true
			baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mesh.surface_get_format(s))
			baked.surface_set_material(s, mesh.surface_get_material(s))
		(mi as MeshInstance3D).mesh = baked
	return changed

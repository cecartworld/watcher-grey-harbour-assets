class_name GHBenchCorner
extends Node3D
## CEC 23 Oct ("build what suits your fancy"; refs harbour-finish/tripo-refs/watcher-bench/): ROUGH-DRAFT bench corner
## round the EXISTING beach bench (GH_PF_BeachBench, GHLayoutV3.BENCH) where GHOldManCover already seats the reading
## Watcher (GHReadingWatcher + his procedural book, title + author only) and the existing beach telephone booth
## (GHBoothHelpline.BEACH_BOOTH). Nothing of theirs is moved or edited; no second bench or Watcher is made.
## Placeholders, to be redone with Tripo.
##  - The beach booth gets bare branches growing up out of it and gulls on its roof (idle bob, occasional flutter).
##    The booth is baked grey into Arthur's TownSolid chunk; this layer swaps that chunk's mesh at runtime for a
##    copy whose booth vertices are recoloured a murky classic red (no file of his is edited; off = original mesh).
##  - Event "crab" (only while he is reading there, GHOldManCover.reading()): now and then a Bureau-Crab scuttles from the Bureau of Sand, hands over a RETURN DUE late-fine
##    slip, and scuttles back.
##  - Event "stork": now and then the mailman Stork (navy coat, red cap, satchel) lands, sits on the bench and hands
##    letters to a gull, a pigeon and a turtle while the Watcher opens his own.
## Events are random-timed (CRAB_GAP / STORK_GAP), never at once. No colliders, no hotspots. MultiMesh, no shadows.
## Off: GH_BENCH_CORNER=0.
const BENCH := GHLayoutV3.BENCH                # existing GH_PF_BeachBench centre (2 m along x)
const FRONT := Vector3(0, 0, -1)               # the bench faces the sea
const CRAB_GAP := Vector2(70.0, 150.0)
const STORK_GAP := Vector2(120.0, 240.0)
const CRAB_T := [6.0, 2.5, 6.0]                # walk in, hand slip, walk back
const STORK_T := [4.0, 9.0, 4.0]               # fly in, post round, fly off
const FINE_TEXT := "RETURN DUE\nLate fine: 1 Groten\n- Bureau of Sand"
const WOOD := Color("#5a4b3c"); const WOOD_DARK := Color("#3e342b"); const IRON := Color("#2c2e30")
const COAT := Color("#1d1f22"); const SKIN := Color("#b9ad9e"); const BARK := Color("#3a322b")
const NAVY := Color("#24304a"); const CAP_RED := Color("#8e2a24"); const LEATHER := Color("#5a3a22")
const PAPER := Color("#d9ceb6"); const STORK_W := Color("#cfcac0"); const BEAK := Color("#b8763a")
const BOOTH_RED := Color("#8a2b24"); const BOOTH_TRIM := Color("#6e221d"); const GULL_SCALE := 0.4  # 1.43x the old 0.28
const PIGEON := Color("#5b6068"); const SHELL := Color("#4b5540")

var world: Node3D
var booth_pos := Vector3.ZERO
var roof_y := 2.5
var bench: Node3D
var ret: GHBenchReturn          # after CS.18 he walks back here and reads (GHBenchReturn)
var cover: Node                 # GHOldManCover (owns the reading Watcher + book); may be null
var hands: Node3D               # follows the reading Watcher's hands: slip / letter props
var letter: Node3D
var slip: Node3D
var crab: Node3D
var stork: Node3D
var gulls: Array = []          # [node, base_pos, phase]
var guests: Array = []         # gull / pigeon / turtle waiting for post
var guest_letters: Array = []
var branches_mm: MultiMeshInstance3D
var booth_chunks: Array = []     # [town chunk MeshInstance3D, its original Mesh] swapped for red-booth copies
var booth_red_verts := 0
var bureau_pos := Vector3.ZERO
var active := ""
var phase_t := 0.0
var crab_wait := 0.0
var stork_wait := 0.0
var counts := {"crab": 0, "stork": 0}
var rng := RandomNumberGenerator.new()

static func enabled() -> bool: return OS.get_environment("GH_BENCH_CORNER") != "0"

static func attach(w: Node3D) -> GHBenchCorner:
	var m: Node3D = w.main
	if m.has_node("BenchCorner"): return m.get_node("BenchCorner")
	var n := GHBenchCorner.new(); n.name = "BenchCorner"; n.world = w; m.add_child(n)
	n._build()
	n.ret = GHBenchReturn.attach(w, n)
	return n

static func remove(w: Node3D) -> void:
	var m: Node3D = w.main
	if m.has_node("BenchCorner"):
		var n := m.get_node("BenchCorner") as GHBenchCorner; n._unpaint_booth()
		if n.ret and is_instance_valid(n.ret):
			n.ret.remove(); m.remove_child(n.ret); n.ret.free()
		m.remove_child(n); n.free()

func _ray(p: Vector3, land_only: bool) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 30.0, p.z), Vector3(p.x, -10.0, p.z))
	var ex: Array[RID] = []
	for i in 12:
		q.exclude = ex
		var h := world.get_world_3d().direct_space_state.intersect_ray(q)
		if h.is_empty(): return 0.0
		if not land_only or String(h.collider.name) in ["GH_COL_Land", "GH_COL_QuayStreet", "GH_COL_Plaza"]: return h.position.y
		ex.append(h.rid)
	return 0.0

func ground(p: Vector3) -> Vector3: return Vector3(p.x, _ray(p, true), p.z)

func _m(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.95; return m

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = _m(c); mi.position = pos; mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi); return mi

func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = size; return _mesh(parent, b, pos, c, rot)

func _sphere(parent: Node3D, r: float, pos: Vector3, c: Color, sy := 1.0) -> MeshInstance3D:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0 * sy; s.radial_segments = 10; s.rings = 6
	return _mesh(parent, s, pos, c)

func _cyl(parent: Node3D, r: float, h: float, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var s := CylinderMesh.new(); s.top_radius = r; s.bottom_radius = r; s.height = h; s.radial_segments = 8
	return _mesh(parent, s, pos, c, rot)

func _label(parent: Node3D, text: String, pos: Vector3, size: int, c: Color, rot := Vector3.ZERO) -> Label3D:
	var l := Label3D.new(); l.text = text; l.font_size = size; l.pixel_size = 0.0016; l.modulate = c; l.outline_size = 0
	l.position = pos; l.rotation_degrees = rot; l.double_sided = true; l.add_to_group("gh_no_hatch"); parent.add_child(l); return l

func _build() -> void:
	rng.randomize()
	crab_wait = rng.randf_range(CRAB_GAP.x, CRAB_GAP.y) * 0.5
	stork_wait = rng.randf_range(STORK_GAP.x, STORK_GAP.y) * 0.6
	booth_pos = ground(GHBoothHelpline.BEACH_BOOTH)
	roof_y = _ray(GHBoothHelpline.BEACH_BOOTH, false)
	if roof_y < booth_pos.y + 1.6: roof_y = booth_pos.y + 2.5
	_paint_booth()
	var b = world.main.get("bureau")
	bureau_pos = ground((b as Node3D).global_position) if b is Node3D else ground(Vector3(38.0, 0, 31.0))
	cover = world.main.get_node_or_null("OldManCover")
	_build_bench(); _build_hands(); _build_branches(); _build_gulls(); _build_crab(); _build_stork(); _build_guests()

func _build_bench() -> void:
	bench = Node3D.new(); bench.name = "BenchAnchor"; add_child(bench)   # marker only: the bench itself is GH_PF_BeachBench
	bench.global_position = ground(BENCH)

func reading() -> bool:
	if ret and is_instance_valid(ret) and ret.seated(): return true
	return cover != null and cover.has_method("reading") and bool(cover.reading())

## Whichever reader is on the bench now: GHBenchReturn's (after CS.18) or GHOldManCover's (sighting 1).
func active_reader() -> Node3D:
	if ret and is_instance_valid(ret) and ret.seated(): return ret.reader
	if cover and cover.get("reader") is Node3D: return cover.reader
	return null

func reader_pos() -> Vector3:
	if active_reader(): return active_reader().global_position
	return bench.global_position + Vector3(-0.45, 0, 0)

func _build_hands() -> void:
	hands = Node3D.new(); hands.name = "WatcherHands"; add_child(hands)
	letter = Node3D.new(); letter.name = "OpenLetter"; hands.add_child(letter); letter.visible = false
	_box(letter, Vector3(0.22, 0.28, 0.005), Vector3.ZERO, PAPER, Vector3(-60, 0, 0))
	slip = Node3D.new(); slip.name = "LateFineSlip"; hands.add_child(slip); slip.position = Vector3(0.2, -0.02, 0); slip.visible = false
	_box(slip, Vector3(0.2, 0.13, 0.004), Vector3.ZERO, Color("#e8d9a8"), Vector3(-60, -20, 0))
	_label(slip, FINE_TEXT, Vector3(0, 0.003, -0.004), 9, Color("#5a1e18"), Vector3(-60, 160, 0))
	_place_hands()

func _place_hands() -> void:
	var r := reader_pos()
	var rd := active_reader()
	if rd and rd.has_method("head_world"):
		hands.global_position = rd.head_world() + Vector3(0, -0.4, 0) + FRONT * 0.32
	else: hands.global_position = r + Vector3(0, 0.9, 0) + FRONT * 0.3

## Classic red booth: find the town chunk(s) holding the beach booth, copy its mesh, and recolour only the vertices
## inside the booth's own collider (GH_COL_BeachBooth) - cool-grey panels and roof go murky red; glazing and the baked tree are left as they are.
func _paint_booth() -> void:
	var body: CollisionObject3D = world.main.get_node_or_null("TownColliders/GH_COL_BeachBooth") as CollisionObject3D
	var town: Node = world.main.get_node_or_null("Town")
	if body == null or town == null: return
	var ss := world.get_world_3d().direct_space_state
	var q := PhysicsPointQueryParameters3D.new(); q.collide_with_areas = false
	var c := Vector2(GHBoothHelpline.BEACH_BOOTH.x, GHBoothHelpline.BEACH_BOOTH.z)
	for n in town.find_children("Town*", "MeshInstance3D", true, false):
		if String(n.name).begins_with("TownGround"): continue
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.global_transform * mi.get_aabb()).grow(0.1).has_point(Vector3(c.x, 0.0, c.y)): continue
		var nm := ArrayMesh.new(); var hits := 0
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if arr[Mesh.ARRAY_COLOR] == null:
				var w := PackedColorArray(); w.resize(v.size()); w.fill(Color.WHITE); arr[Mesh.ARRAY_COLOR] = w
			var col: PackedColorArray = arr[Mesh.ARRAY_COLOR]
			for i in v.size():
				var p := mi.global_transform * v[i]
				if Vector2(p.x, p.z).distance_to(c) > 1.6: continue
				if p.y < booth_pos.y + 0.25: continue                     # sand / puddle disc at the foot stays as is
				q.position = p
				var roof := p.y > roof_y - 0.75 and p.y < roof_y + 0.6 and Vector2(p.x, p.z).distance_to(c) < 1.0
				if not roof and not ss.intersect_point(q, 8).any(func(r): return r.collider == body): continue
				var l := col[i].get_luminance()
				# only the booth's cool-grey paint: glazing / bars stay near-black, the baked tree (warm bark, pale birch) is left alone
				if l < (0.12 if roof else 0.2) or col[i].b < col[i].r - 0.01: continue
				var t := clampf(l / 0.3, 0.8, 1.15)
				col[i] = (BOOTH_TRIM if roof else BOOTH_RED) * t          # roof cap: slightly darker red trim
				col[i].a = 1.0; hits += 1
			arr[Mesh.ARRAY_COLOR] = col
			nm.add_surface_from_arrays(mi.mesh.surface_get_primitive_type(s), arr)
			nm.surface_set_material(s, mi.mesh.surface_get_material(s))
		if hits > 0:
			booth_chunks.append([mi, mi.mesh]); booth_red_verts += hits
			mi.mesh = nm

func _unpaint_booth() -> void:
	for bc in booth_chunks:
		if is_instance_valid(bc[0]): (bc[0] as MeshInstance3D).mesh = bc[1]
	booth_chunks.clear()

## Bare branches up through the booth (one MultiMesh of twigs, no shadows): a trunk out of the roof, forked limbs.
func _build_branches() -> void:
	var segs: Array = []
	var top := Vector3(booth_pos.x, roof_y, booth_pos.z)
	segs.append([top + Vector3(0, -0.6, 0), top + Vector3(0.05, 0.9, 0.02), 0.07])
	var r := RandomNumberGenerator.new(); r.seed = 23
	var tips: Array = [top + Vector3(0.05, 0.9, 0.02)]
	for gen in 3:
		var nt: Array = []
		for t in tips:
			for k in 2:
				var d := Vector3(r.randf_range(-0.6, 0.6), r.randf_range(0.35, 0.7), r.randf_range(-0.5, 0.5)) * (1.0 - gen * 0.25)
				segs.append([t, t + d, 0.05 - gen * 0.013]); nt.append(t + d)
		tips = nt
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm := CylinderMesh.new(); cm.top_radius = 0.6; cm.bottom_radius = 1.0; cm.height = 1.0; cm.radial_segments = 5
	cm.material = _m(BARK); mm.mesh = cm; mm.instance_count = segs.size()
	for i in segs.size():
		var a: Vector3 = segs[i][0]; var e: Vector3 = segs[i][1]; var w: float = segs[i][2]
		var dir := (e - a); var up := dir.normalized()
		var x := up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
		var bs := Basis(x * w, up * dir.length(), up.cross(x).normalized() * w)
		mm.set_instance_transform(i, Transform3D(bs, (a + e) * 0.5))
	branches_mm = MultiMeshInstance3D.new(); branches_mm.name = "BoothBranchesMM"; branches_mm.multimesh = mm
	branches_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(branches_mm)

func _gull_node() -> Node3D:
	var ps := load("res://assets/gulls/seagull_v6.glb") as PackedScene
	var g: Node3D
	if ps:
		g = ps.instantiate(); g.scale = Vector3.ONE * 0.28
	else:
		g = Node3D.new(); _sphere(g, 0.12, Vector3(0, 0.12, 0), Color("#c9c6bf"), 0.8)
	for mi in g.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return g

func _build_gulls() -> void:
	for k in 3:
		var g := _gull_node(); g.name = "RoofGull%d" % k; add_child(g); g.scale = Vector3.ONE * GULL_SCALE
		var p := Vector3(booth_pos.x - 0.4 + k * 0.4, roof_y, booth_pos.z + [0.15, -0.2, 0.1][k])
		g.global_position = p; g.rotation.y = [0.6, 2.4, -1.2][k]
		gulls.append([g, p, rng.randf() * TAU, 0.0])

func _build_crab() -> void:
	var ps := load("res://assets/bureau/crabs/BureauCrab_Nipper.glb") as PackedScene
	if ps: crab = ps.instantiate(); crab.scale = Vector3.ONE * 2.2
	else:
		crab = Node3D.new(); _sphere(crab, 0.15, Vector3(0, 0.1, 0), Color("#7a4a36"), 0.5)
	crab.name = "FineCrab"; add_child(crab)
	for mi in crab.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crab.global_position = bureau_pos; crab.visible = false

func _build_stork() -> void:
	stork = Node3D.new(); stork.name = "MailStork"; add_child(stork); stork.visible = false; stork.scale = Vector3.ONE * 1.25
	_sphere(stork, 0.2, Vector3(0, 0.75, 0), NAVY, 1.4)                                        # coated body
	_cyl(stork, 0.035, 0.45, Vector3(0, 1.1, -0.04), STORK_W, Vector3(-15, 0, 0))             # neck
	_sphere(stork, 0.09, Vector3(0, 1.34, -0.1), STORK_W)
	_cyl(stork, 0.025, 0.32, Vector3(0, 1.32, -0.3), BEAK, Vector3(-80, 0, 0))
	_cyl(stork, 0.08, 0.06, Vector3(0, 1.43, -0.1), CAP_RED)                                  # cap
	_box(stork, Vector3(0.14, 0.012, 0.08), Vector3(0, 1.41, -0.18), Color("#1a1a1a"))        # peak
	for sx in [-0.06, 0.06]: _cyl(stork, 0.015, 0.6, Vector3(sx, 0.3, 0), BEAK)
	for sx in [-0.21, 0.21]: _box(stork, Vector3(0.04, 0.34, 0.3), Vector3(sx, 0.78, 0.04), NAVY, Vector3(0, 0, sx * 40))
	var sat := _box(stork, Vector3(0.26, 0.2, 0.1), Vector3(0.24, 0.6, -0.04), LEATHER); sat.name = "Satchel"
	_box(stork, Vector3(0.03, 0.5, 0.02), Vector3(0.08, 0.86, -0.12), LEATHER, Vector3(0, 0, -35))
	_label(stork, "POST", Vector3(0.24, 0.62, -0.1), 14, Color("#d7c9a0"), Vector3(0, 180, 0))

func _build_guests() -> void:
	var spots := [Vector3(-1.5, 0, -0.9), Vector3(-0.7, 0, -1.35), Vector3(0.3, 0, -1.4)]
	var g := _gull_node(); g.name = "PostGull"; guests.append(g)
	var p := Node3D.new(); p.name = "PostPigeon"
	_sphere(p, 0.09, Vector3(0, 0.1, 0), PIGEON, 1.1); _sphere(p, 0.05, Vector3(0, 0.22, -0.05), PIGEON); guests.append(p)
	var t := Node3D.new(); t.name = "PostTurtle"
	_sphere(t, 0.2, Vector3(0, 0.08, 0), SHELL, 0.45); _sphere(t, 0.06, Vector3(0, 0.07, -0.24), Color("#6c7257")); guests.append(t)
	for i in guests.size():
		var n: Node3D = guests[i]; add_child(n)
		n.global_position = ground(bench.global_position + bench.global_transform.basis * spots[i]); n.visible = false
		var l := Node3D.new(); n.add_child(l); l.position = Vector3(0, 0.35, -0.12); l.visible = false
		_box(l, Vector3(0.12, 0.08, 0.004), Vector3.ZERO, PAPER); guest_letters.append(l)

## Stork sits on the free half of the bench (the side away from the reading Watcher).
func seat_pos() -> Vector3:
	var c := bench.global_position; var side := signf(c.x - reader_pos().x); if side == 0.0: side = 1.0
	return c + Vector3(side * 0.5, 0.5, 0)
func hand_pos() -> Vector3: return reader_pos() + FRONT * 0.75

## Start an event now (tests / previews / the random timer). Returns false if one is already running.
func start_event(kind: String) -> bool:
	if active != "" or not kind in ["crab", "stork"]: return false
	active = kind; phase_t = 0.0; counts[kind] += 1
	if kind == "crab":
		crab.visible = true; crab.global_position = bureau_pos; slip.visible = false
	else:
		stork.visible = true; letter.visible = false
		for i in guests.size(): guests[i].visible = true; guest_letters[i].visible = false
	return true

func _process(dt: float) -> void: step(dt)

## Advance animations + cadence by dt seconds (pure-ish; tests call it directly).
func step(dt: float) -> void:
	var now := Time.get_ticks_msec() * 0.001
	for g in gulls:
		g[3] = maxf(0.0, g[3] - dt)
		if g[3] <= 0.0 and rng.randf() < dt * 0.04: g[3] = 1.2            # occasional flutter
		var hop := sin(g[3] / 1.2 * PI) * 0.45 if g[3] > 0.0 else 0.0
		(g[0] as Node3D).global_position = g[1] + Vector3(0, absf(sin(now * 2.2 + g[2])) * 0.03 + hop, 0)
	if active == "":
		if crab_wait <= 0.0 and not reading(): crab_wait = 15.0   # wait until he is on the bench
		crab_wait -= dt; stork_wait -= dt
		if crab_wait <= 0.0:
			crab_wait = rng.randf_range(CRAB_GAP.x, CRAB_GAP.y); start_event("crab")
		elif stork_wait <= 0.0:
			stork_wait = rng.randf_range(STORK_GAP.x, STORK_GAP.y); start_event("stork")
		return
	phase_t += dt
	_place_hands()
	if active == "crab": _crab_step()
	else: _stork_step()

func _crab_step() -> void:
	var a := bureau_pos; var b := ground(hand_pos())
	var t0: float = CRAB_T[0]; var t1: float = t0 + CRAB_T[1]; var t2: float = t1 + CRAB_T[2]
	var p: Vector3
	if phase_t < t0: p = a.lerp(b, phase_t / t0)
	elif phase_t < t1:
		p = b; slip.visible = true
	elif phase_t < t2: p = b.lerp(a, (phase_t - t1) / CRAB_T[2])
	else:
		crab.visible = false; slip.visible = false; active = ""; return
	p.y = ground(p).y + absf(sin(phase_t * 18.0)) * 0.02
	crab.global_position = p
	var tgt := b if phase_t < t0 else (reader_pos() if phase_t < t1 else a)
	var d := Vector3(tgt.x - p.x, 0, tgt.z - p.z)
	if d.length() > 0.05: crab.rotation.y = atan2(d.x, d.z) + PI * 0.5   # crabs walk sideways

func _stork_step() -> void:
	var seat := seat_pos(); var sky := seat + Vector3(-6.0, 6.0, -8.0); var off := seat + Vector3(7.0, 6.0, -6.0)
	var t0: float = STORK_T[0]; var t1: float = t0 + STORK_T[1]; var t2: float = t1 + STORK_T[2]
	var base_seat := seat - Vector3(0, 0.45, 0)
	if phase_t < t0:
		stork.global_position = sky.lerp(base_seat, smoothstep(0.0, 1.0, phase_t / t0))
	elif phase_t < t1:
		stork.global_position = base_seat; stork.rotation.y = 0.0
		var k := int((phase_t - t0) / (STORK_T[1] / 4.0))   # 0..3: gull, pigeon, turtle, then the Watcher's own
		for i in mini(k + 1, guests.size()): guest_letters[i].visible = true
		if k >= 3 and reading(): _book(false); letter.visible = true
	elif phase_t < t2:
		stork.global_position = base_seat.lerp(off, smoothstep(0.0, 1.0, (phase_t - t1) / STORK_T[2]))
	else:
		stork.visible = false; active = ""; letter.visible = false; _book(true)
		for i in guests.size(): guests[i].visible = false

## The reading book belongs to GHOldManCover; only its visibility is toggled while he reads a letter.
func _book(on: bool) -> void:
	if ret and is_instance_valid(ret) and ret.seated(): ret.book.visible = on
	elif cover and cover.get("book") is Node3D: (cover.book as Node3D).visible = on

func instance_count() -> int:
	var n := branches_mm.multimesh.instance_count
	for c in find_children("*", "MeshInstance3D", true, false): n += 1
	return n

class_name GHBenchReturn
extends Node3D
## CEC 24 Oct (t248u): "let's have him go back to the bench to read".
## After CS.18 (GHOldManCover) has played, GHOldManCover hides its bench reader and restores the pier post. This layer
## (Watcher's, attached by GHBenchCorner, off with GH_BENCH_CORNER=0) instead has the Watcher get up with his book,
## stroll over to look at the gulls on the red booth, walk back to GH_PF_BeachBench (steering round townsfolk and the
## player) and sit reading The Old Man and the Sea again (title + author on the cover only, no text quoted), with an
## occasional page turn. GHBenchCorner's crab late-fine and stork post events treat him as the reader while seated.
## Cornelius's GHOldManCover and Arthur's files are not edited: this uses its own GHReadingWatcher copy + walker and
## only hides the pier post (GHReadingWatcher.hide_post) while he is at the bench. Reach his post (POST_NEAR_M) and he
## is simply back there, as in CS.18's own rule; once you are far off and the bench is out of view he returns.

enum S { WAIT, WALK_OUT, LOOK, WALK_BACK, SIT, READ, AT_POST }
const SEAT := GHOldManCover.BENCH_SEAT
const YAW := GHOldManCover.BENCH_YAW
const STROLL_TO := Vector2(38.2, 27.6)           # sand in front of the red booth, gulls in view
const SPEED := 1.1
const LOOK_S := 4.0
const SIT_S := 0.8
const TURN_GAP := Vector2(8.0, 16.0)
const TURN_S := 0.9
const AVOID_R := 1.1
const POST_NEAR_M := GHOldManCover.POST_NEAR_M
const WALK_GLB := "res://assets/watcher/watcher-tripo-lod1.glb"   # CEC rule: Tripo Watcher only (its own in-place walk cycle)
const WALK_NAME := "Watcher_Walk"                 # rerig v1 in-place cycle (Watcher_WalkCycle_InPlace was the 53-bone clip)
const WALK_NAME_LEGACY := "Watcher_WalkCycle_InPlace"
const CYCLE_S := 0.0   # 0 = use the whole Tripo cycle

var world: Node3D
var corner: Node                 # GHBenchCorner
var cover: Node                  # GHOldManCover (read only)
var state := S.WAIT
var t := 0.0
var walker: Node3D
var reader: GHReadingWatcher
var book: Node3D
var leaf: Node3D
var turn_wait := 10.0
var turn_t := -1.0
var turns := 0
var _anim: AnimationPlayer
var _walk_clip := WALK_NAME
var _walk_native := 0.7
var rng := RandomNumberGenerator.new()

static func attach(w: Node3D, c: Node) -> GHBenchReturn:
	var m: Node3D = w.main
	if m.has_node("BenchReturn"): return m.get_node("BenchReturn")
	var n := GHBenchReturn.new(); n.name = "BenchReturn"; n.world = w; n.corner = c
	n.cover = m.get_node_or_null("OldManCover")
	m.add_child(n); n._build()
	return n

func remove() -> void:
	if reader:
		reader.restore_post(world.main); reader.get_parent().remove_child(reader); reader.free(); reader = null

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9; return m

func _box(p: Node3D, size: Vector3, pos: Vector3, c: Color, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm
	mi.material_override = _mat(c); mi.position = pos; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if nm != "": mi.name = nm
	p.add_child(mi); return mi

func _label(p: Node3D, text: String, px: float, pos: Vector3, c: Color, size: int) -> Label3D:
	var l := Label3D.new(); l.text = text; l.pixel_size = px; l.font_size = size; l.modulate = c; l.outline_size = 0
	l.shaded = false; l.double_sided = false; l.position = pos; l.add_to_group("gh_no_hatch"); p.add_child(l); return l

func _ground(x: float, z: float, fb: float) -> float:
	if corner and corner.has_method("ground"): return float(corner.ground(Vector3(x, 0, z)).y)
	return fb

func _build() -> void:
	rng.randomize()
	reader = GHReadingWatcher.make(world.main, SEAT, YAW, true, "ReadingWatcher_BenchReturn")
	reader.visible = false
	use_model(TRIPO_LOD1)
	_build_book()
	walker = Node3D.new(); walker.name = "WalkingReader"; add_child(walker)
	var m: Node3D = load(TRIPO_LOD1).instantiate(); m.name = "Model"; walker.add_child(m)
	GHWatcherLook.apply(walker)
	for mi in walker.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anim = walker.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_setup_walk()
	# closed book tucked under his arm while he walks
	var tuck := Node3D.new(); tuck.name = "TuckedBook"; walker.add_child(tuck)
	tuck.position = Vector3(0.24, 1.05, 0.02); tuck.rotation_degrees = Vector3(0, 0, 8)
	_box(tuck, Vector3(0.03, 0.21, 0.15), Vector3.ZERO, GHOldManCover.COVER_COL)
	walker.visible = false

## CEC 24 Oct (t249u) black splotches on his coat when seated: the old multi-mesh rig (watcher-game.glb, used by
## GHReadingWatcher.MODEL) has separate dark trousers that poke through the coat skirt once the thighs swing forward.
## CEC's call: the bench-return Watcher is the current Tripo Watcher (single-mesh wool coat, 47-bone coat rig),
## so the seated reader's Model is swapped on this copy only and re-posed with GHReadingWatcher.pose(); the walker uses
## the same Tripo LOD1 body and its own Watcher_WalkCycle_InPlace clip. watcher-tripo.glb (LOD0, 15k) is for
## close-up stills (use_model(TRIPO_LOD0)). GHReadingWatcher, watcher-game.glb and the pier Watcher are untouched.
const TRIPO_LOD1 := "res://assets/watcher/watcher-tripo-lod1.glb"
const TRIPO_LOD0 := "res://assets/watcher/watcher-tripo.glb"
var model_path := ""

## Look: both copies go through GHWatcherLook.apply() exactly as GHReadingWatcher.make() does (Arthur's Tripo v4
## entry: welded mesh, soft wrap light, speck floor), so the bench Watcher always matches the pier Watcher.
## CEC t255u: solid, ink-free Watcher comes from GHWatcherLook itself (OVER_INK, hatch 0 for WatcherTripoMat, main 937d700).

func use_model(path: String) -> void:
	var old := reader.get_node_or_null("Model")
	if old: reader.remove_child(old); old.free()
	var m: Node3D = load(path).instantiate(); m.name = "Model"; reader.add_child(m)
	GHWatcherLook.apply(reader)
	for ap in m.find_children("*", "AnimationPlayer", true, false): (ap as AnimationPlayer).stop()
	reader.skel = m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	reader.pose()
	model_path = path
	if book: book.position = reader.hands_mid_local()

func _build_book() -> void:
	book = Node3D.new(); book.name = "OMATS_Book_Return"; reader.add_child(book)
	book.position = reader.hands_mid_local()
	var open := Node3D.new(); open.name = "Open"; book.add_child(open); open.rotation_degrees = Vector3(-50, 0, 0)
	for s in [-1, 1]:
		var pg := Node3D.new(); pg.name = "Board_%s" % ("L" if s < 0 else "R"); open.add_child(pg)
		pg.rotation_degrees = Vector3(0, 0, -s * 8.0)
		_box(pg, Vector3(0.15, 0.012, 0.21), Vector3(s * 0.076, -0.008, 0), GHOldManCover.COVER_COL)
		_box(pg, Vector3(0.14, 0.006, 0.2), Vector3(s * 0.074, 0.002, 0), GHOldManCover.PAPER)
		for i in 12:
			_box(pg, Vector3(0.088 if i % 5 != 4 else 0.05, 0.001, 0.0035), Vector3(s * 0.066, 0.0056, -0.082 + i * 0.0135), Color("#5d5750"))
		if s > 0:   # the front cover, on the outside of the board his left hand holds: faces whoever sits opposite
			var cov := Node3D.new(); cov.name = "FrontCover"; pg.add_child(cov)
			cov.position = Vector3(s * 0.076, -0.0145, 0); cov.rotation_degrees = Vector3(90, 0, 0)
			var tl := _label(cov, GHOldManCover.COVER_TITLE, 0.00034, Vector3(0, 0.04, 0), GHOldManCover.PAPER, 40); tl.name = "CoverTitle"
			var au := _label(cov, GHOldManCover.COVER_AUTHOR, 0.00024, Vector3(0, -0.07, 0), Color("#a99f8a"), 28); au.name = "CoverAuthor"
	_box(open, Vector3(0.012, 0.016, 0.212), Vector3(0, -0.012, 0), GHOldManCover.SPINE_COL, "Spine")
	leaf = Node3D.new(); leaf.name = "TurningLeaf"; open.add_child(leaf); leaf.visible = false
	_box(leaf, Vector3(0.138, 0.002, 0.198), Vector3(0.071, 0.006, 0), GHOldManCover.PAPER)

func _setup_walk() -> void:
	if _anim == null or not ResourceLoader.exists(WALK_GLB): return
	var src: Node = load(WALK_GLB).instantiate()
	var sap := src.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var clip := WALK_NAME if sap != null and sap.has_animation(WALK_NAME) else WALK_NAME_LEGACY
	if sap == null or not sap.has_animation(clip):
		src.free(); return
	var a: Animation = sap.get_animation(clip).duplicate(true); src.free()
	var measured_drift := false
	var t0 := a.length - CYCLE_S if CYCLE_S > 0.0 else 0.0
	for tr in a.get_track_count():
		for k in range(a.track_get_key_count(tr) - 1, -1, -1):
			if a.track_get_key_time(tr, k) < t0 - 0.001: a.track_remove_key(tr, k)
		for k in a.track_get_key_count(tr): a.track_set_key_time(tr, k, a.track_get_key_time(tr, k) - t0)
	if CYCLE_S > 0.0: a.length = CYCLE_S
	var skel_path := ""
	for nm in _anim.get_animation_list():
		var ref := _anim.get_animation(nm)
		if ref.get_track_count() > 0: skel_path = str(ref.track_get_path(0)).split(":")[0]; break
	for tr in a.get_track_count():
		var parts := str(a.track_get_path(tr)).split(":")
		if skel_path != "" and parts.size() > 1: a.track_set_path(tr, NodePath(skel_path + ":" + parts[1]))
		if a.track_get_type(tr) == Animation.TYPE_POSITION_3D and parts.size() > 1 and parts[1] in ["pelvis", "Root"]:
			var n := a.track_get_key_count(tr)
			if n > 1:
				var drift: Vector3 = a.track_get_key_value(tr, n - 1) - a.track_get_key_value(tr, 0); drift.z = 0.0
				if parts[1] == "pelvis" and drift.length() > 0.05:
					_walk_native = drift.length() / maxf(a.length, 0.1)
					measured_drift = true
				for k in n:
					var v: Vector3 = a.track_get_key_value(tr, k); var f := float(k) / float(n - 1)
					a.track_set_key_value(tr, k, Vector3(v.x - drift.x * f, v.y - drift.y * f, v.z))
	a.loop_mode = Animation.LOOP_LINEAR
	var lib: AnimationLibrary = _anim.get_animation_library("")
	if lib == null: lib = AnimationLibrary.new(); _anim.add_animation_library("", lib)
	if not measured_drift:
		_walk_native = SPEED   # in-place cycle: play it at the authored rate while the node walks at SPEED
	lib.add_animation(clip, a)
	_walk_clip = clip

func _anim_walk(on: bool) -> void:
	if _anim == null: return
	if on and _anim.has_animation(_walk_clip):
		if _anim.current_animation != _walk_clip: _anim.play(_walk_clip, 0.3)
		_anim.speed_scale = clampf(SPEED / _walk_native, 0.6, 2.2)
	elif not on:
		var idle := ""
		for nm in _anim.get_animation_list(): if "idle" in nm.to_lower(): idle = nm; break
		if idle != "" and _anim.current_animation != idle: _anim.play(idle, 0.3)
		elif idle == "": _anim.stop()
		_anim.speed_scale = 1.0

# ------------------------------------------------------------ state
func cs18_done() -> bool:
	return GHOldManCover.flag(GHOldManCover.ID) and not (cover != null and bool(cover.get("playing")))

func act3() -> bool: return bool(world.get("act3"))
func seated() -> bool: return state == S.READ and reader != null and reader.visible
func front_of_bench() -> Vector3:
	var f := Basis.from_euler(Vector3(0, deg_to_rad(YAW), 0)).z   # model faces local +Z
	var p := SEAT + f * 0.55; p.y = _ground(p.x, p.z, SEAT.y - 0.5); return p

func _post_dist() -> float:
	var p: Node3D = world.get("player"); var post := world.main.get_node_or_null("Watcher") as Node3D
	if p == null or post == null: return INF
	return Vector2(p.global_position.x - post.global_position.x, p.global_position.z - post.global_position.z).length()

func _bench_on_screen() -> bool:
	var cam: Camera3D = world.get("cam")
	return cam != null and cam.is_position_in_frustum(SEAT + Vector3(0, 0.8, 0))

func _go(s: int) -> void:
	state = s; t = 0.0

func _process(dt: float) -> void: step(dt)

## Advance by dt (tests call this directly).
func step(dt: float) -> void:
	t += dt
	if act3():
		if state != S.WAIT and state != S.AT_POST: _to_post()
		return
	if state != S.WAIT and state != S.AT_POST: _hold_post()
	match state:
		S.WAIT:
			if cs18_done():
				walker.global_position = front_of_bench(); walker.rotation_degrees.y = YAW
				walker.visible = true; reader.hide_post(world.main); _go(S.WALK_OUT)
		S.WALK_OUT:
			var g := Vector3(STROLL_TO.x, 0, STROLL_TO.y); g.y = _ground(g.x, g.z, walker.global_position.y)
			if _walk_toward(g, dt): _anim_walk(false); _go(S.LOOK)
		S.LOOK:
			_face(Vector3(39.5, walker.global_position.y, 25.5), dt)
			if t >= LOOK_S: _go(S.WALK_BACK)
		S.WALK_BACK:
			if _walk_toward(front_of_bench(), dt): _anim_walk(false); _go(S.SIT)
		S.SIT:
			_face(walker.global_position + Basis.from_euler(Vector3(0, deg_to_rad(YAW), 0)).z, dt * 3.0)
			if t >= SIT_S:
				walker.visible = false; reader.visible = true; reader.hide_post(world.main)
				turn_wait = rng.randf_range(TURN_GAP.x, TURN_GAP.y); _go(S.READ)
		S.READ:
			_page_turn(dt)
			if _post_dist() < POST_NEAR_M: _to_post()
		S.AT_POST:
			if _post_dist() > POST_NEAR_M + 8.0 and not _bench_on_screen() and cs18_done() and not act3():
				reader.visible = true; reader.hide_post(world.main); _go(S.READ)
	if state == S.READ and _post_dist() < POST_NEAR_M: _to_post()

## GHOldManCover restores the post once when CS.18 ends; if that lands after our hide, hide it again.
func _hold_post() -> void:
	var post := world.main.get_node_or_null("Watcher") as Node3D
	if post and post.visible:
		reader.post_hidden = false; reader.hide_post(world.main)

func _to_post() -> void:
	walker.visible = false; reader.visible = false; reader.restore_post(world.main); _anim_walk(false); _go(S.AT_POST)

func _face(at: Vector3, dt: float) -> void:
	var d := Vector3(at.x - walker.global_position.x, 0, at.z - walker.global_position.z)
	if d.length() < 0.01: return
	var want := atan2(d.x, d.z)
	walker.rotation.y = lerp_angle(walker.rotation.y, want, clampf(dt * 6.0, 0.0, 1.0))

## Steer to g, sidestepping townsfolk and the player. True when arrived.
func _walk_toward(g: Vector3, dt: float) -> bool:
	var p := walker.global_position
	var to := Vector3(g.x - p.x, 0, g.z - p.z)
	if to.length() < 0.12: return true
	var dir := to.normalized()
	for o in neighbours():
		var away := Vector3(p.x - o.x, 0, p.z - o.z); var d := away.length()
		if d < AVOID_R and d > 0.001: dir += away.normalized() * (AVOID_R - d) / AVOID_R * 1.6
	dir.y = 0.0; dir = dir.normalized()
	var np := p + dir * minf(SPEED * dt, to.length())
	np.y = _ground(np.x, np.z, p.y)
	walker.global_position = np
	_face(np + dir, dt)
	_anim_walk(true)
	return false

func neighbours() -> Array:
	var out := []
	var folk = world.main.get_node_or_null("Townsfolk")
	if folk and folk.get("npcs") is Dictionary:
		for id in folk.npcs:
			var n = folk.npcs[id]
			if n is Node3D and (n as Node3D).is_visible_in_tree(): out.append((n as Node3D).global_position)
	var pl: Node3D = world.get("player")
	if pl: out.append(pl.global_position)
	return out

func _page_turn(dt: float) -> void:
	if not book.visible: return
	if turn_t < 0.0:
		turn_wait -= dt
		if turn_wait <= 0.0: turn_t = 0.0; leaf.visible = true
		return
	turn_t += dt
	var f := clampf(turn_t / TURN_S, 0.0, 1.0)
	leaf.rotation_degrees = Vector3(0, 0, lerpf(8.0, 172.0, smoothstep(0.0, 1.0, f)))
	if f >= 1.0:
		leaf.visible = false; turn_t = -1.0; turns += 1
		turn_wait = rng.randf_range(TURN_GAP.x, TURN_GAP.y)

extends Node3D
## A barnacled harbour buoy (~100 ft off the Library pier), wide enough to sit on, and Sirena: the Siren of Grey
## Harbour (light sea-foam-green skin, shoulder-length hair, shell bikini top, light green tail). Primitive
## placeholder, posed sitting on the rim propped up on her arms while she sings, gulls perched beside her.
## She is there only sometimes (roll every 90-200 s, 45 %, stays 60-150 s). Env GH_SIRENA=1 / 0 forces.
## Hooks: set_clue(id, text) puts a corked bottle beside her; take_clue() hands it over (signal clue_taken);
## sing(stream) plays her song: by default HarbourAudio.make_sirena_song(self) (Cornelius, 360d94d: his CC0 loop on
## the Ambience bus, interior ducking); if HarbourAudio lacks it, res://game/layout/sirena_song.ogg if present.

signal sirena_arrived
signal sirena_left
signal clue_taken(id: String, text: String)
signal ballad_started(index: int)
signal ballad_stopped(index: int)

## ---- Clue ballads (Cornelius 4cab2d6, game/docs/sirena/index.md): HarbourAudio.play_sirena_ballad(1|2|3, node)
##  * Songs 1/2 at the buoy: when Sirena is present and the player comes within BALLAD_NEAR m, or on
##    on_talk_or_look(). Choice: story flags (sirena_next_ballad_1/_2, booth_rang -> 2) if set, else rotate 1/2 with
##    no repeat in the session. Walking past BALLAD_FAR stops it; leaving the scene stops it (_exit_tree).
##  * Song 3 "Moonbath for Two": only at night ("dark"), under the last lantern pole at the pier end, with a silent
##    Pale Child silhouette; one-time (flag sirena_moonbath_done).
##  * Hearing a song sets flags sirena_ballad_<n>_heard + journal_sirena_song_<n> (DialogueRunner flag store).
const BALLAD_NEAR := 15.0
const BALLAD_FAR := 22.0
const MOON_NEAR := 6.0
const MOON_FAR := 15.0
static var session_played: Array = []   # ballads 1/2 played this session (no repeats)
var ballad := 0                         # index playing (0 = none)
var _ballad_at: Node3D                  # buoy or the pier-end lamp spot
var _approach_used := false
var moon_spot: Node3D
var pale_child: Node3D

const TOP := 1.9          # platform height above the waterline
const SONG_PATH := "res://game/layout/sirena_song.ogg"

var sirena: Node3D
var song: AudioStreamPlayer3D
var _ha_song: AudioStreamPlayer3D      # HarbourAudio-made player (Cornelius owns its stream/bus/volume)
var clue_id := ""
var clue_text := ""
var _clue_prop: Node3D
var _birds: Array[Node3D] = []
var _t := 0.0
var _next := 0.0
var _rng := RandomNumberGenerator.new()
var _base_y := 0.0

static func _m(c: String) -> Material:
	return GHCel.toon(Color(c))

func _part(parent: Node3D, mesh: Mesh, col: String, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = _m(col)
	mi.position = pos; mi.rotation_degrees = rot; mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); return mi

static func _cap(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new(); c.radius = r; c.height = h; c.radial_segments = 10; c.rings = 3; return c

static func _sph(r: float) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 12; s.rings = 6; return s

static func _cyl(rt: float, rb: float, h: float, seg := 16) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = rt; c.bottom_radius = rb; c.height = h; c.radial_segments = seg; return c

func build() -> void:
	_rng.randomize()
	_base_y = position.y
	# ---- buoy: oxblood/grey can buoy, flat seat on top, short bell mast at one side
	_part(self, _cyl(1.15, 1.25, 1.4), "#4f5257", Vector3(0, -0.2, 0))
	_part(self, _cyl(1.05, 1.15, 0.7), "#5e3a32", Vector3(0, 0.85, 0))
	_part(self, _cyl(1.1, 1.05, 0.35), "#4f5257", Vector3(0, TOP - 0.18, 0))
	_part(self, _cyl(0.05, 0.05, 1.3, 6), "#2f2f31", Vector3(-0.75, TOP + 0.65, -0.5))
	_part(self, _cyl(0.06, 0.18, 0.22, 10), "#6b5d45", Vector3(-0.75, TOP + 1.2, -0.5))
	# barnacles: one MultiMesh round the waterline band and up the side (phone-light)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _cyl(0.015, 0.045, 0.05, 6); mm.instance_count = 140
	for i in mm.instance_count:
		var a := _rng.randf() * TAU; var y := _rng.randf_range(-0.25, 0.9) if i < 110 else _rng.randf_range(0.9, 1.6)
		var r := 1.2 - y * 0.04 + 0.02
		var n := Vector3(cos(a), 0, sin(a))
		var b := Basis(Quaternion(Vector3.UP, n)).scaled(Vector3.ONE * _rng.randf_range(0.7, 1.6))
		mm.set_instance_transform(i, Transform3D(b, n * r + Vector3(0, y, 0)))
	var bar := MultiMeshInstance3D.new(); bar.name = "Barnacles"; bar.multimesh = mm; bar.material_override = _m("#a8a296")
	add_child(bar)
	var col := StaticBody3D.new(); var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new()
	cy.radius = 1.2; cy.height = 3.0; cs.shape = cy; cs.position = Vector3(0, 0.4, 0); col.add_child(cs); add_child(col)
	_build_sirena()
	song = AudioStreamPlayer3D.new(); song.name = "Song"; song.unit_size = 12.0; song.position = Vector3(0, TOP + 1.0, 0)
	add_child(song)
	var f := OS.get_environment("GH_SIRENA")
	set_present(f == "1" or (f != "0" and _rng.randf() < 0.45))
	_next = _rng.randf_range(90.0, 200.0)
	_build_moon_spot()

func _build_sirena() -> void:
	sirena = Node3D.new(); sirena.name = "Sirena"
	sirena.position = Vector3(0.25, TOP, 0.55)           # sitting on the shore-facing (+z) rim
	add_child(sirena)
	var skin := "#bfd9cb"; var tail := "#93bd9c"; var fin := "#aad2b2"; var shell := "#d8c6a8"; var hair := "#2f4a3c"   # CEC 16 Oct: deep sea-kelp green, darker than her sea-foam skin
	# tail: from the hips over the rim and down the side, fin flicked up at the waterline
	_part(sirena, _cap(0.16, 0.6), tail, Vector3(0, 0.1, 0.12), Vector3(80, 0, 0))
	_part(sirena, _cap(0.13, 0.55), tail, Vector3(0, -0.15, 0.48), Vector3(25, 0, 0))
	_part(sirena, _cap(0.09, 0.5), tail, Vector3(0, -0.6, 0.6), Vector3(-5, 0, 0))
	_part(sirena, _sph(0.22), fin, Vector3(0, -0.92, 0.66), Vector3(-30, 0, 0), Vector3(1.3, 0.35, 0.8))
	# torso, leaning back a little, propped up on both arms behind her
	var torso := _part(sirena, _cap(0.13, 0.55), skin, Vector3(0, 0.42, -0.05), Vector3(-14, 0, 0))
	_part(sirena, _sph(0.075), shell, Vector3(-0.065, 0.52, 0.06), Vector3(70, 0, 0), Vector3(1, 0.55, 1))
	_part(sirena, _sph(0.075), shell, Vector3(0.065, 0.52, 0.06), Vector3(70, 0, 0), Vector3(1, 0.55, 1))
	_part(sirena, _cap(0.045, 0.52), skin, Vector3(-0.19, 0.3, -0.22), Vector3(-35, 0, -12))
	_part(sirena, _cap(0.045, 0.52), skin, Vector3(0.19, 0.3, -0.22), Vector3(-35, 0, 12))
	# head + shoulder-length hair, chin up (singing)
	_part(sirena, _sph(0.1), skin, Vector3(0, 0.82, -0.1), Vector3(-20, 0, 0), Vector3(0.9, 1.05, 0.95))
	_part(sirena, _sph(0.12), hair, Vector3(0, 0.8, -0.15), Vector3(-10, 0, 0), Vector3(1.05, 1.3, 1.0))
	torso.set_meta("pose", "sitting, propped on arms, singing")
	# two gulls perched beside her, singing along
	var gm := get_parent().get_node_or_null("GullManager") if get_parent() else null
	var gs: PackedScene = gm.get("gull_scene") if gm else null
	for k in 2:
		var g: Node3D
		if gs: g = gs.instantiate() as Node3D
		else:
			g = Node3D.new(); _part(g, _sph(0.12), "#c9c6bd", Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(0.8, 0.8, 1.4))
		g.name = "SingingGull%d" % k
		g.position = Vector3(-0.55 + k * 1.25, TOP, 0.35 - k * 0.7)
		g.rotation.y = PI * (0.1 + k * 0.6)
		sirena.add_child(g)
		_birds.append(g)
		var ap := g.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap:
			for an in ap.get_animation_list():
				if String(an).to_lower().contains("idle") or String(an).to_lower().contains("call"):
					ap.play(an); break
	_clue_prop = Node3D.new(); _clue_prop.name = "Clue"; _clue_prop.visible = false
	_clue_prop.position = Vector3(0.45, 0.06, -0.05); _clue_prop.rotation_degrees = Vector3(0, 0, 80)
	_part(_clue_prop, _cyl(0.04, 0.05, 0.22, 8), "#5d7468", Vector3.ZERO)
	_part(_clue_prop, _cyl(0.02, 0.02, 0.05, 6), "#6b5d45", Vector3(0, 0.13, 0))
	sirena.add_child(_clue_prop)

# ------------------------------------------------------------ ballads
func _main() -> Node:
	return get_parent()

func _ha() -> Node:
	return get_tree().root.find_child("HarbourAudio", true, false) if is_inside_tree() else null

func _runner() -> Node:
	var m := _main()
	return m.get("dialogue") if m and "dialogue" in m else null

func has_flag(f: String) -> bool:
	var r := _runner()
	return r != null and r.get("flags") is Dictionary and r.flags.has(f)

func _set_flag(f: String) -> void:
	var r := _runner()
	if r and r.has_method("set_flag"): r.set_flag(f)
	elif r and r.get("flags") is Dictionary: r.flags[f] = true
	set_meta(f, true)

func _player() -> Node3D:
	var m := _main()
	return m.get_node_or_null("Player") as Node3D if m else null

func _period() -> String:
	var m := _main()
	var dn = m.get("day_night") if m and "day_night" in m else null
	return String(dn.get("period")) if dn else ""

## Which buoy ballad (1 or 2) to sing next.
func choose_ballad() -> int:
	if has_flag("sirena_next_ballad_2") or (has_flag("booth_rang") and not has_flag("sirena_ballad_2_heard")): return 2
	if has_flag("sirena_next_ballad_1"): return 1
	for i in [1, 2]:
		if not session_played.has(i): return i
	return 0                                # both sung this session: no repeat

func start_ballad(index: int, at: Node3D = null) -> bool:
	if index <= 0 or ballad != 0: return false
	var ha := _ha()
	var where := at if at else self
	var p = ha.call("play_sirena_ballad", index, where) if ha and ha.has_method("play_sirena_ballad") else null
	ballad = index; _ballad_at = where
	if index in [1, 2] and not session_played.has(index): session_played.append(index)
	_set_flag("sirena_ballad_%d_heard" % index)
	_set_flag("journal_sirena_song_%d" % index)
	GHJournal.trigger("sirena:%d" % index)
	if p and p.has_signal("finished"): p.finished.connect(_on_ballad_finished.bind(index), CONNECT_ONE_SHOT)
	ballad_started.emit(index)
	return true

func _on_ballad_finished(index: int) -> void:
	if ballad == index: _ballad_ended()

func stop_ballad() -> void:
	if ballad == 0: return
	var ha := _ha()
	if ha and ha.has_method("stop_sirena_ballad"): ha.call("stop_sirena_ballad")
	_ballad_ended()

func _ballad_ended() -> void:
	var i := ballad
	ballad = 0; _ballad_at = null
	if i == 3:
		_set_flag("sirena_moonbath_done")
		if pale_child: pale_child.visible = false
	ballad_stopped.emit(i)

## Talk to / look at Sirena (room verb hook): sing if she is here.
func on_talk_or_look() -> bool:
	if not is_present() or ballad != 0: return false
	_approach_used = true
	return start_ballad(choose_ballad())

## Song 3: one-time, night only, under the last lantern pole at the pier end (lowest-z PierHeadLamp), Pale Child.
func _build_moon_spot() -> void:
	var m := _main()
	var best: Node3D = null
	if m:
		for n in m.find_children("GH_PF_PierHeadLamp*", "Node3D", true, false):
			if best == null or (n as Node3D).global_position.z < best.global_position.z: best = n
	moon_spot = Node3D.new(); moon_spot.name = "MoonbathSpot"
	if m: m.add_child.call_deferred(moon_spot)
	else: add_child(moon_spot)
	var pos := best.global_position if best else Vector3(0.0, 0.0, -44.0)
	pos.y = 0.0
	moon_spot.set_meta("pos", pos)
	moon_spot.position = pos
	pale_child = Node3D.new(); pale_child.name = "PaleChild"   # PLACEHOLDER silhouette; never speaks
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#d9dde0"); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.albedo_color.a = 0.75
	var body := MeshInstance3D.new(); body.mesh = _cap(0.17, 1.05); body.material_override = mat; body.position = Vector3(0, 0.55, 0)
	var head := MeshInstance3D.new(); head.mesh = _sph(0.12); head.material_override = mat; head.position = Vector3(0, 1.18, 0)
	pale_child.add_child(body); pale_child.add_child(head)
	pale_child.position = Vector3(0.6, 0, 0.4); pale_child.visible = false
	moon_spot.add_child(pale_child)

func moonbath_ready() -> bool:
	return _period() == "dark" and not has_flag("sirena_moonbath_done") and not has_meta("sirena_moonbath_done")

func _ballads(_delta: float) -> void:
	var pl := _player()
	if pl == null: return
	var d_buoy := Vector2(pl.global_position.x - global_position.x, pl.global_position.z - global_position.z).length()
	var mp: Vector3 = moon_spot.get_meta("pos") if moon_spot else Vector3.INF
	var d_moon := Vector2(pl.global_position.x - mp.x, pl.global_position.z - mp.z).length() if moon_spot else INF
	if ballad == 0:
		if moonbath_ready() and d_moon < MOON_NEAR:
			if pale_child: pale_child.visible = true
			start_ballad(3, moon_spot)
		elif is_present() and d_buoy < BALLAD_NEAR and not _approach_used:
			_approach_used = true
			start_ballad(choose_ballad())
		elif d_buoy > BALLAD_FAR:
			_approach_used = false
	elif ballad == 3:
		if d_moon > MOON_FAR: stop_ballad()
	elif d_buoy > BALLAD_FAR or not is_present():
		stop_ballad(); _approach_used = false

func _exit_tree() -> void:
	stop_ballad()        # scene change

func is_present() -> bool:
	return sirena != null and sirena.visible

func set_present(on: bool) -> void:
	if sirena == null: return
	var was := sirena.visible
	sirena.visible = on
	if on and not was: sirena_arrived.emit(); sing()
	elif not on and was:
		sirena_left.emit()
		if song: song.stop()
		if is_instance_valid(_ha_song): _ha_song.queue_free()
		_ha_song = null

func set_clue(id: String, text := "") -> void:
	clue_id = id; clue_text = text
	if _clue_prop: _clue_prop.visible = id != ""

func take_clue() -> String:
	var id := clue_id
	if id != "" and is_present():
		clue_taken.emit(id, clue_text)
		set_clue("")
		return id
	return ""

func sing(stream: AudioStream = null) -> void:
	if song == null: return
	if stream == null:
		var ha := get_tree().root.find_child("HarbourAudio", true, false) if is_inside_tree() else null
		if ha and ha.has_method("make_sirena_song"):
			if not is_instance_valid(_ha_song):
				_ha_song = ha.call("make_sirena_song", self)
				if _ha_song: _ha_song.position = Vector3(0, TOP + 1.0, 0)
			if _ha_song: return
	if stream == null and ResourceLoader.exists(SONG_PATH):
		stream = load(SONG_PATH)
	if stream:
		song.stream = stream; song.play()

func _process(delta: float) -> void:
	_t += delta
	_ballads(delta)
	position.y = _base_y + sin(_t * 0.9) * 0.06
	rotation.z = sin(_t * 0.7) * 0.025
	rotation.x = sin(_t * 0.55 + 1.0) * 0.02
	if OS.get_environment("GH_SIRENA") in ["0", "1"]: return
	_next -= delta
	if _next <= 0.0:
		if is_present(): set_present(false); _next = _rng.randf_range(90.0, 200.0)
		elif _rng.randf() < 0.45: set_present(true); _next = _rng.randf_range(60.0, 150.0)
		else: _next = _rng.randf_range(90.0, 200.0)

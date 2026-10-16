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
	position.y = _base_y + sin(_t * 0.9) * 0.06
	rotation.z = sin(_t * 0.7) * 0.025
	rotation.x = sin(_t * 0.55 + 1.0) * 0.02
	if OS.get_environment("GH_SIRENA") in ["0", "1"]: return
	_next -= delta
	if _next <= 0.0:
		if is_present(): set_present(false); _next = _rng.randf_range(90.0, 200.0)
		elif _rng.randf() < 0.45: set_present(true); _next = _rng.randf_range(60.0, 150.0)
		else: _next = _rng.randf_range(90.0, 200.0)

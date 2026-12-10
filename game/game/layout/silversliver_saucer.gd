class_name GHSilverSliverSaucer
extends Node3D
## Art-only sky billboard of the SilverSliver: a 1950s silver disc, high in the
## cloud, far out over the sea. Hidden until show_in_sky(). No collider, no
## Area3D, no hotspot, no input. Inspira wires when it appears — this does not
## add a telescope view, a flag, a journal entry, or a puzzle gate, and it does
## not move the coin telescope's cameras.
##
## It sits in the frustum of the coin telescope's existing empty-sky look
## (GHLens._view_scope_blimp, when the airship is not passing):
##   eye  GHLens.TELESCOPE_EYE = (-9, 14.8, 48.2)   lookout rail
##   aim  (eye.x, GHLens.BLIMP_Y, GHLens.BLIMP_Z) = (-9, 46, -230)
##   fov  9°   (the whole frame is ~1.9° above the horizon: cloud, not town)
## The ray climbs 6.4°. DIST_M metres along it is past the piers, over the far
## sea, up in that cloud band; LIFT_M raises it a little further into the same
## frame (about 1.6°, inside the 4.5° half-angle, and inside the binocular overlap).
## anchor() is the only position. Evaluated: (-9.0, 44.205, -160.492).

const TEX := "res://assets/sky/silversliver_saucer.png"
const GLINT_TEX := "res://assets/sky/silversliver_glint.png"
const SHADER := preload("res://game/layout/silversliver_saucer.gdshader")
const DIST_M := 210.0
const LIFT_M := 6.0
const SPAN_M := 8.2
## Harbour fog at the pier would swallow a craft this far out. Fade toward the
## fog colour instead, lightly, so the disc stays a pearl smudge in the murk.
const FOG_DENSITY := 0.0031
const GLINT := true

var _home := Vector3.ZERO
var _disc: MeshInstance3D
var _glint: MeshInstance3D
var _disc_mat: ShaderMaterial
var _glint_mat: ShaderMaterial
var _motion: Tween
var _glint_tw: Tween

static func anchor() -> Vector3:
	var eye := GHLens.TELESCOPE_EYE
	var aim := Vector3(eye.x, GHLens.BLIMP_Y, GHLens.BLIMP_Z)
	return eye + (aim - eye).normalized() * DIST_M + Vector3.UP * LIFT_M

static func attach(world: Node3D) -> GHSilverSliverSaucer:
	var m: Node3D = world.main
	if m.has_node("SilverSliverSaucer"): return m.get_node("SilverSliverSaucer")
	var n := GHSilverSliverSaucer.new()
	n.name = "SilverSliverSaucer"
	n.visible = false
	m.add_child(n)
	n._build()
	return n

func show_in_sky() -> void:
	visible = true
	set_process(true)
	_sync_fog()
	_start_motion()

func hide_from_sky() -> void:
	_stop_motion()
	visible = false
	set_process(false)
	position = _home
	if _glint_mat: _glint_mat.set_shader_parameter("alpha_scale", 0.0)

func _build() -> void:
	_home = anchor()
	position = _home
	visible = false
	set_process(false)
	_disc = _quad("Disc", TEX, 1.0)
	_disc_mat = _disc.material_override as ShaderMaterial
	if GLINT:
		_glint = _quad("Glint", GLINT_TEX, 0.0)
		_glint_mat = _glint.material_override as ShaderMaterial

func _quad(nm: String, path: String, alpha: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var q := QuadMesh.new()
	q.size = Vector2(SPAN_M, SPAN_M)
	mi.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("albedo_tex", load(path))
	mat.set_shader_parameter("alpha_scale", alpha)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.extra_cull_margin = SPAN_M
	add_child(mi)
	return mi

func _process(_dt: float) -> void:
	if visible: _sync_fog()

func _sync_fog() -> void:
	var col := Color(0.58, 0.59, 0.61)
	var energy := 1.0
	var env: Environment = null
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam and cam.environment: env = cam.environment
	elif is_inside_tree() and get_world_3d() and get_world_3d().environment: env = get_world_3d().environment
	if env and env.fog_enabled:
		col = env.fog_light_color
		energy = env.fog_light_energy
	var d := cam.global_position.distance_to(global_position) if cam else DIST_M
	var fade := 1.0 - exp(-FOG_DENSITY * d)
	for mat in [_disc_mat, _glint_mat]:
		if mat == null: continue
		mat.set_shader_parameter("fog_color", col)
		mat.set_shader_parameter("fog_energy", energy)
		mat.set_shader_parameter("fade", fade)

func _start_motion() -> void:
	_stop_motion()
	position = _home
	_motion = create_tween()
	_motion.set_loops()
	_motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_motion.tween_property(self, "position", _home + Vector3(1.6, 0.85, -0.5), 7.6)
	_motion.tween_property(self, "position", _home + Vector3(-1.3, -0.3, 0.7), 8.4)
	_motion.tween_property(self, "position", _home, 6.8)
	if _glint_mat:
		_glint_tw = create_tween()
		_glint_tw.set_loops()
		_glint_tw.tween_method(_set_glint, 0.0, 0.42, 5.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_glint_tw.tween_method(_set_glint, 0.42, 0.0, 6.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _set_glint(v: float) -> void:
	if _glint_mat: _glint_mat.set_shader_parameter("alpha_scale", v)

func _stop_motion() -> void:
	if _motion and _motion.is_valid(): _motion.kill()
	if _glint_tw and _glint_tw.is_valid(): _glint_tw.kill()
	_motion = null
	_glint_tw = null

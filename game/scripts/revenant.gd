extends Node3D
## Ported from the retired godot-pier prototype (scripts/revenant.gd, round 5 / v5, 2 Oct 2026).
## Ghost shaders write depth, so the beach ink post-pass outlines the Revenant like everything else.
## The player's ghostly revenant (assets/revenant/revenant.glb, built by tools/blender/build_revenant.py).
## Swaps the GLB's placeholder materials for the ghost shader, hovers and bobs, crossfades between the
## glide (float-walk: carried, not stepping) and the float idle, and trails a little cold mist.
## Round 3: hooded burial robe with bell sleeves; the face is a dark hollow in the cowl with two faintly glowing sockets.
## The CMU 91_14 walk loop is still in the GLB; set move_clip = "Revenant_Walk" to use it instead.

const GHOST := preload("res://shaders/revenant_ghost.gdshader")
const GHOST_DEPTH := preload("res://shaders/revenant_ghost_depth.gdshader")

@export var hover_height := 0.13
@export var bob_amp := 0.035
@export var walk_stride_speed := 1.05   # m/s at which the walk clip plays at 1x
@export var move_clip := "Revenant_Glide"
@export var glide_speed := 2.2          # m/s at which the glide clip plays at 1x

var _anim: AnimationPlayer
var _t := 0.0
var _mats: Array[ShaderMaterial] = []
var _moving := false
var _mist: CPUParticles3D
var _hem_mist: CPUParticles3D
var _lift := 0.0
var _bob_ph := 0.0
var _skel: Skeleton3D
var _head_bone := -1
var _skin_mi: MeshInstance3D
var _face_mats: Array[ShaderMaterial] = []


func _ready() -> void:
	_anim = find_child("AnimationPlayer", true, false) as AnimationPlayer
	for n in find_children("*", "MeshInstance3D", true, false):
		_restyle(n as MeshInstance3D)
	if _anim:
		for a in ["Revenant_Walk", "Revenant_Float", "Revenant_Glide"]:
			if _anim.has_animation(a):
				_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
		if not _anim.has_animation(move_clip): move_clip = "Revenant_Walk"
		_anim.play("Revenant_Float")
	for n in find_children("*", "Skeleton3D", true, false):
		_skel = n as Skeleton3D
		break
	if _skel:
		_head_bone = _skel.find_bone("head")
		if _head_bone < 0:
			for b in _skel.get_bone_count():
				var bn := _skel.get_bone_name(b).to_lower()
				if bn.contains("head") and not bn.contains("end"):
					_head_bone = b
					break
	if not OS.get_cmdline_user_args().has("--nomist"): _make_mist()


func _restyle(mi: MeshInstance3D) -> void:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i)
		var nm := String(m.resource_name) if m else ""
		var params := {}
		if nm.contains("Eyes"):
			# hollow sockets: near-black with a faint cold pinpoint deep inside
			params = {"fray": 0.0, "base_alpha": 0.9, "hollow": 1.0, "pinpoint": 0.3, "glow_energy": 0.0,
				"rim_energy": 0.0, "glow_color": Color(0.55, 0.82, 1.0), "fade_bottom": -10.0, "fade_top": -9.0}
		elif nm.contains("Skin"):
			# spectral face / hands: thin, soft, rim-lit vapour rather than a porcelain mask
			# round 3: the head is a hollow of shadow inside the cowl (dark smoke, faint cold breath of light)
			params = {"fray": 0.0, "base_alpha": 0.6, "rim_alpha": 0.2, "rim_power": 2.0, "glow_energy": 0.2,
				"rim_energy": 0.6, "mist": 0.3, "body_color": Color(0.74, 0.82, 0.9),
				"glow_color": Color(0.6, 0.78, 1.0), "fade_bottom": -10.0, "fade_top": -9.0,
				"face_shadow": 1.0, "face_radius": 0.32}   # v5 (2 Oct): the whole head is shadow, so no rim lights a chin or jaw edge
			_skin_mi = mi
		else:   # robe, sleeves, hood
			params = {"fray": 1.0, "inner_dark": 0.0 if String(mi.name).contains("Sleeve") else 1.0}
		# two passes: depth first (all ghost parts), then colour, so only the front-most layer shows
		var depth := ShaderMaterial.new()
		depth.shader = GHOST_DEPTH
		depth.render_priority = 0
		depth.set_shader_parameter("depth_push", 0.015)
		var col := ShaderMaterial.new()
		col.shader = GHOST
		col.render_priority = 2 if nm.contains("Eyes") else 1
		for k in params:
			depth.set_shader_parameter(k, params[k])
			col.set_shader_parameter(k, params[k])
		if nm.contains("Skin"):
			_face_mats.append(depth)
			_face_mats.append(col)
		depth.next_pass = col
		mi.set_surface_override_material(i, depth)
		_mats.append(depth)
		_mats.append(col)


func _make_mist() -> void:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var r := Vector2(x - 31.5, y - 31.5).length() / 32.0
			var a := clampf(1.0 - r, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = tex
	mat.albedo_color = Color(0.78, 0.86, 0.96)
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.render_priority = 3
	var quad := QuadMesh.new()
	quad.size = Vector2(0.5, 0.5)
	quad.material = mat
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.8, 0.88, 1.0, 0.0))
	ramp.add_point(0.2, Color(0.85, 0.92, 1.0, 0.8))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.7, 0.8, 0.95, 0.0))
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.5))
	curve.add_point(Vector2(1, 1.6))
	# trail: left behind in world space as the revenant moves
	_mist = CPUParticles3D.new()
	_mist.amount = 48
	_mist.lifetime = 2.6
	_mist.local_coords = false
	_mist.mesh = quad
	_mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_mist.emission_sphere_radius = 0.28
	_mist.direction = Vector3(0, 1, 0)
	_mist.spread = 60.0
	_mist.initial_velocity_min = 0.03
	_mist.initial_velocity_max = 0.12
	_mist.gravity = Vector3(0, 0.04, 0)
	_mist.damping_min = 0.2
	_mist.damping_max = 0.4
	_mist.scale_amount_curve = curve
	_mist.color_ramp = ramp
	_mist.angle_min = -180.0
	_mist.angle_max = 180.0
	add_child(_mist)
	_mist.position = Vector3(0, 0.3, 0)
	# hem: a low skirt of mist that stays with the figure
	_hem_mist = _mist.duplicate() as CPUParticles3D
	_hem_mist.local_coords = true
	_hem_mist.amount = 14
	_hem_mist.lifetime = 1.8
	_hem_mist.emission_sphere_radius = 0.22
	add_child(_hem_mist)
	_hem_mist.position = Vector3(0, 0.12, 0)


## Called every physics frame by player.gd with the horizontal speed.
func set_motion(speed: float, delta: float) -> void:
	_t += delta
	var moving := speed > 0.35
	if _anim:
		if moving and not _moving:
			_anim.play(move_clip, 0.5)
		elif not moving and _moving:
			_anim.play("Revenant_Float", 0.7)
		var ref := glide_speed if move_clip == "Revenant_Glide" else walk_stride_speed
		_anim.speed_scale = clamp(speed / ref, 0.6, 1.6) if moving else 1.0
	_moving = moving
	# glide: higher, slower, softer bob and a lateral drift while moving; heavier settle when idle
	var k := clampf(speed / 3.0, 0.0, 1.0)
	_bob_ph += delta * (1.7 - 0.5 * k)
	_lift = lerpf(_lift, 0.06 * k, clampf(delta * 2.0, 0.0, 1.0))
	position.y = hover_height + _lift + sin(_bob_ph) * bob_amp * (1.0 - 0.3 * k) + (0.0 if moving else sin(_t * 0.6) * 0.015)
	position.x = sin(_t * 0.9) * 0.035 * k
	rotation.z = sin(_t * 1.1) * 0.02 + sin(_t * 0.9 + 0.6) * 0.03 * k
	rotation.x = 0.07 * k   # leans into the glide
	var p := 0.9 + 0.1 * sin(_t * 2.1) + 0.05 * sin(_t * 5.3)
	for m in _mats:
		m.set_shader_parameter("pulse", p)
	if _mist: _mist.speed_scale = 1.0 if moving else 0.6
	_update_face_center()


## The face veil follows the head bone (in the skin mesh's model space, which is what the shader's VERTEX is in).
func _update_face_center() -> void:
	if _skel == null or _head_bone < 0 or _skin_mi == null: return
	var head_w := _skel.global_transform * _skel.get_bone_global_pose(_head_bone)
	# the head bone sits at the base of the skull: centre the veil ~5 cm up the bone
	var c := _skin_mi.global_transform.affine_inverse() * (head_w * Vector3(0.0, 0.05, 0.0))
	for m in _face_mats:
		m.set_shader_parameter("face_center", c)

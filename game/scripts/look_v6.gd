extends Node
## Grey Harbour v6 look in game (Ops' compositor look only exists in Blender; see world-expansion-v6/NOTES.md §1):
##  * a full-screen ink pass (shaders/ink_v6.gdshader): depth outlines with a depth fade, hatching in the darks,
##    cross-hatching in the deepest darks, paper grain. Compatibility renderer, phone-friendly (see the shader),
##  * a visible sky (shaders/sky_v6.gdshader) with cumulus banks; the fog barely touches it (fog_sky_affect 0.2),
##  * thinner fog (main.gd reads fog_pier / fog_town), the fog colour leaning lavender-grey.
## The v5 canvas ink (Ink/Post) stays for the colour grade / vignette with lighter luminance lines.
## Toggle: F8 (or `-- --look=v5` to start with the v5 look). `quality` 0 = cheaper ink (3 taps, no cross-hatch).

const INK_V6 := preload("res://shaders/ink_v6.gdshader")
const SKY_V6 := preload("res://shaders/sky_v6.gdshader")
const V5 := {"fog_pier": 0.042, "fog_town": 0.02, "line_strength": 0.45, "grain": 0.045, "sky_affect": 1.0}
const V6 := {"fog_pier": 0.024, "fog_town": 0.013, "line_strength": 0.22, "grain": 0.02, "sky_affect": 0.2}
const FOG_LEAN := Color(0.30, 0.31, 0.36)   # Ops' compositor fog colour; the period fog colour leans toward it

signal look_changed(v6: bool)

var enabled := true
var fog_pier := 0.042
var fog_town := 0.02
var quad: MeshInstance3D
var ink_mat: ShaderMaterial
var _env: Environment
var _canvas_ink: ShaderMaterial
var _sky_mat: ShaderMaterial
var _sky: Sky
var _bg_last := Color(-1, 0, 0)


func setup(env: Environment, cam: Camera3D, canvas_ink: ShaderMaterial, start_v6 := true, quality := 1) -> void:
	_env = env
	_canvas_ink = canvas_ink
	ink_mat = ShaderMaterial.new()
	ink_mat.shader = INK_V6
	ink_mat.render_priority = -128          # first transparent draw: sees only the opaque frame + its depth
	ink_mat.set_shader_parameter("quality", quality)
	for a in OS.get_cmdline_user_args():   # look-dev: --ink=edge_lo:0.04,hatch_lum:0.15,screen_srgb:0
		if a.begins_with("--ink="):
			for kv in a.trim_prefix("--ink=").split(","):
				var nv := kv.split(":")
				if nv.size() == 2:
					ink_mat.set_shader_parameter(nv[0], float(nv[1]) if nv[0] != "screen_srgb" else nv[1] != "0")
	var qm := QuadMesh.new()
	qm.size = Vector2(2, 2)
	quad = MeshInstance3D.new()
	quad.name = "InkV6"
	quad.mesh = qm
	quad.material_override = ink_mat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quad.extra_cull_margin = 16384.0
	quad.position = Vector3(0, 0, -1)
	cam.add_child(quad)
	_sky_mat = ShaderMaterial.new()
	_sky_mat.shader = SKY_V6
	_sky = Sky.new()
	_sky.sky_material = _sky_mat
	_sky.radiance_size = Sky.RADIANCE_SIZE_32
	_sky.process_mode = Sky.PROCESS_MODE_QUALITY
	set_v6(start_v6)


func set_v6(on: bool) -> void:
	enabled = on
	var l: Dictionary = V6 if on else V5
	fog_pier = l["fog_pier"]
	fog_town = l["fog_town"]
	quad.visible = on and not OS.get_cmdline_user_args().has("--ink_v6=off")   # look-dev: grade without the ink pass
	_canvas_ink.set_shader_parameter("line_strength", l["line_strength"])
	_canvas_ink.set_shader_parameter("grain", l["grain"])
	_env.fog_sky_affect = l["sky_affect"]
	if on:
		_env.sky = _sky
		_env.background_mode = Environment.BG_SKY
		_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	else:
		_env.background_mode = Environment.BG_COLOR
	_bg_last = Color(-1, 0, 0)
	print("[look] %s look" % ("v6" if on else "v5"))
	look_changed.emit(on)


func _process(_d: float) -> void:
	if not enabled or _env == null:
		return
	# the sky follows the period's background colour (scripts/day_night.gd); fog leans toward Ops' lavender-grey
	var bg := _env.background_color
	if not bg.is_equal_approx(_bg_last):
		_bg_last = bg
		_sky_mat.set_shader_parameter("base_col", Vector3(bg.r, bg.g, bg.b))
		_env.fog_light_color = _env.fog_light_color.lerp(FOG_LEAN * (bg.get_luminance() / 0.47), 0.25)
	# same face mask as the canvas ink (main.gd projects the Watcher's head each frame)
	ink_mat.set_shader_parameter("face_uv", _canvas_ink.get_shader_parameter("face_uv"))
	ink_mat.set_shader_parameter("face_radius", _canvas_ink.get_shader_parameter("face_radius"))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8:
		var fo := get_viewport().gui_get_focus_owner()
		if fo is LineEdit or fo is TextEdit:
			return
		set_v6(not enabled)
		get_viewport().set_input_as_handled()

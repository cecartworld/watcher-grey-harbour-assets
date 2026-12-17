extends Node
## Round 3: a simple game clock. Four periods (morning, noon, twilight, dark) each hold for `period_seconds`
## of play, then the sky colour, ambient light, sun/moon, fog and the ink grade blend over `blend_seconds`
## to the next. Twilight is the start (the look the game was built around). On every change it calls
## HarbourAudio.set_time_of_day(period) so Cornelius's music follows.
## Debug: F6 (or T) jumps to the next period; `-- --tod=noon` starts in a given period (captures).
## main.gd reads fog_mul / amb_mul when it thins the fog among the buildings.

signal period_changed(period: String)

const ORDER := ["morning", "noon", "twilight", "dark"]
const LOOKS := {
	"morning": {"bg": Color(0.63, 0.66, 0.69), "amb": Color(0.7, 0.71, 0.73), "amb_mul": 1.3, "fog": Color(0.66, 0.67, 0.69),
		"fog_mul": 0.62, "sun": Color(1.0, 0.86, 0.68), "sun_e": 1.05, "sun_from": Vector3(40, 9, -10),
		"tint": Vector3(1.0, 0.985, 0.96), "lamps": 0.0, "water_deep": Color(0.05, 0.065, 0.075), "water_shallow": Color(0.12, 0.14, 0.15),
		"desat": 0.3},
	"noon": {"bg": Color(0.71, 0.75, 0.79), "amb": Color(0.78, 0.8, 0.82), "amb_mul": 1.55, "fog": Color(0.73, 0.76, 0.79),
		"fog_mul": 0.4, "sun": Color(1.0, 0.95, 0.86), "sun_e": 1.5, "sun_from": Vector3(8, 30, 14),
		"tint": Vector3(1.0, 1.0, 0.98), "lamps": 0.0, "water_deep": Color(0.06, 0.08, 0.09), "water_shallow": Color(0.14, 0.17, 0.18),
		"desat": 0.22},
	"twilight": {"bg": Color(0.43, 0.47, 0.52), "amb": Color(0.5, 0.56, 0.64), "amb_mul": 1.0, "fog": Color(0.47, 0.51, 0.56),
		"fog_mul": 1.0, "sun": Color(0.72, 0.8, 0.93), "sun_e": 0.55, "sun_from": Vector3(-6, 14, -70),
		"tint": Vector3(0.93, 0.97, 1.04), "lamps": 1.0, "water_deep": Color(0.025, 0.034, 0.042), "water_shallow": Color(0.075, 0.09, 0.10),
		"desat": 0.35},
	# harbour-finish (CEC 16 Oct) lifted night off near-black. Act 1 art pass: a stronger
	# grey-blue moon on top of that, so the beach reads instead of crushing under the ink hatch.
	"dark": {"bg": Color(0.24, 0.27, 0.34), "amb": Color(0.50, 0.56, 0.66), "amb_mul": 1.38, "fog": Color(0.30, 0.34, 0.40),
		"fog_mul": 0.72, "sun": Color(0.74, 0.82, 0.96), "sun_e": 0.92, "sun_from": Vector3(-16, 32, -42),
		"tint": Vector3(0.92, 0.96, 1.06), "lamps": 1.25, "water_deep": Color(0.035, 0.048, 0.064), "water_shallow": Color(0.09, 0.11, 0.13),
		"desat": 0.32},
}

@export var period_seconds := 240.0
@export var blend_seconds := 6.0

var period := "twilight"
var fog_mul := 1.0
var amb_mul := 1.0
var lamp_mul := 1.0

var _env: Environment
var _sun: DirectionalLight3D
var _ink: ShaderMaterial
var _water: ShaderMaterial
var _from := {}
var _to := {}
var _blend := 1.0
var _clock := 0.0


func setup(env: Environment, sun: DirectionalLight3D, ink: ShaderMaterial, water: ShaderMaterial, start := "twilight") -> void:
	_env = env
	_sun = sun
	_ink = ink
	_water = water
	if not ORDER.has(start):
		start = "twilight"
	period = start
	_to = LOOKS[start]
	_from = _to
	_blend = 1.0
	_apply(_to)
	_tell_audio()


func set_period(p: String, instant := false) -> void:
	if not ORDER.has(p) or (p == period and _blend >= 1.0):
		return
	_from = _current()
	_to = LOOKS[p]
	_blend = 1.0 if instant else 0.0
	period = p
	_clock = 0.0
	if instant:
		_apply(_to)
	print("[daynight] period -> ", p)
	_tell_audio()
	period_changed.emit(p)


func next_period(instant := false) -> void:
	set_period(ORDER[(ORDER.find(period) + 1) % ORDER.size()], instant)


func _tell_audio() -> void:
	var ha := get_node_or_null("/root/HarbourAudio")
	if ha and ha.has_method("set_time_of_day"):
		ha.set_time_of_day(period)


func _process(delta: float) -> void:
	if _env == null:
		return
	if not _oil_hooked:
		_sync_night_pass()
	if period_seconds > 0.0:
		_clock += delta
		if _clock >= period_seconds:
			next_period()
	if _blend < 1.0:
		_blend = minf(1.0, _blend + delta / maxf(blend_seconds, 0.01))
		_apply(_mix(_from, _to, smoothstep(0.0, 1.0, _blend)))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_F6 or event.keycode == KEY_T):
		var fo := get_viewport().gui_get_focus_owner()
		if fo is LineEdit or fo is TextEdit:
			return                                   # typing to the Watcher
		next_period()
		get_viewport().set_input_as_handled()


var _last := {}
var _beach_fill: OmniLight3D
var _oil_hooked := false
var _oil_dark := false

## Extra moon fill over the east beach, on top of the dark-period lift. Off outside "dark".
func _sync_beach_fill() -> void:
	var main := get_parent() as Node3D
	if main == null:
		return
	if _beach_fill == null or not is_instance_valid(_beach_fill):
		_beach_fill = main.get_node_or_null("NightBeachFill") as OmniLight3D
	if _beach_fill == null:
		_beach_fill = OmniLight3D.new()
		_beach_fill.name = "NightBeachFill"
		_beach_fill.light_color = Color(0.64, 0.72, 0.86)
		_beach_fill.shadow_enabled = false
		_beach_fill.light_specular = 0.08
		_beach_fill.omni_range = 14.0
		_beach_fill.omni_attenuation = 1.4
		_beach_fill.position = Vector3(42.5, 3.4, 26.0)
		main.add_child(_beach_fill)
	_beach_fill.light_energy = 1.5 if period == "dark" else 0.0

## FishermanOilskin reads pale/ghostly under the night grade. Shade his surfaces while the
## period is "dark"; put the daytime materials back otherwise. Nothing is deleted.
func _shade_oilskin(dark: bool) -> bool:
	if dark == _oil_dark and _oil_hooked:
		return true
	var main := get_parent()
	if main == null:
		return false
	var folk := main.get_node_or_null("Townsfolk")
	if folk == null or not (folk.get("npcs") is Dictionary):
		return false
	var npcs: Dictionary = folk.get("npcs")
	var body: Node = npcs.get("FishermanOilskin")
	if body == null:
		return false
	for n in body.find_children("*", "MeshInstance3D", true, false):
		var mesh := n as MeshInstance3D
		if mesh.mesh == null:
			continue
		var prev: Array = mesh.get_meta("oilskin_prev", [])
		if not mesh.has_meta("oilskin_prev"):
			for i in mesh.mesh.get_surface_count():
				prev.append(mesh.get_surface_override_material(i))
			mesh.set_meta("oilskin_prev", prev)
		if dark:
			for i in mesh.mesh.get_surface_count():
				var base: Material = mesh.get_active_material(i)
				var c := StandardMaterial3D.new()
				if base is StandardMaterial3D:
					c = (base as StandardMaterial3D).duplicate() as StandardMaterial3D
				var col := c.albedo_color
				var night_col := col.lerp(Color(0.04, 0.045, 0.05), 0.74)
				night_col.a = col.a
				c.albedo_color = night_col
				c.emission_enabled = false
				c.emission_energy_multiplier = 0.0
				c.roughness = maxf(c.roughness, 0.95)
				c.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
				mesh.set_surface_override_material(i, c)
		else:
			for i in mini(mesh.mesh.get_surface_count(), prev.size()):
				mesh.set_surface_override_material(i, prev[i])
	_oil_dark = dark
	_oil_hooked = true
	return true

func _sync_night_pass() -> void:
	_sync_beach_fill()
	_shade_oilskin(period == "dark")

func _current() -> Dictionary:
	return _last if not _last.is_empty() else LOOKS[period]


func _mix(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var o := {}
	for k in b:
		o[k] = lerp(a[k], b[k], t)
	return o


func _apply(l: Dictionary) -> void:
	_last = l
	_env.background_color = l["bg"]
	_env.ambient_light_color = l["amb"]
	_env.fog_light_color = l["fog"]
	fog_mul = l["fog_mul"]
	amb_mul = l["amb_mul"]
	lamp_mul = l["lamps"]
	if _sun:
		_sun.light_color = l["sun"]
		_sun.light_energy = l["sun_e"]
		var from: Vector3 = l["sun_from"]
		_sun.look_at_from_position(from, Vector3(0, 0, -20) if from.distance_to(Vector3(0, 0, -20)) > 1.0 else Vector3(0, 0, -21), Vector3.UP)
	if _ink:
		_ink.set_shader_parameter("tint", l["tint"])
		_ink.set_shader_parameter("desaturate", l["desat"])
	if _water:
		_water.set_shader_parameter("deep", l["water_deep"])
		_water.set_shader_parameter("shallow", l["water_shallow"])
	_sync_night_pass()

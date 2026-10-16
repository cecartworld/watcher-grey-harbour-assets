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
	# harbour-finish (CEC 16 Oct): night was near-black; lift moon ambient + moonlight, keep the murky grey-blue.
	"dark": {"bg": Color(0.16, 0.18, 0.23), "amb": Color(0.36, 0.41, 0.5), "amb_mul": 1.05, "fog": Color(0.2, 0.23, 0.28),
		"fog_mul": 1.12, "sun": Color(0.62, 0.7, 0.88), "sun_e": 0.55, "sun_from": Vector3(-20, 24, -60),
		"tint": Vector3(0.88, 0.94, 1.08), "lamps": 1.35, "water_deep": Color(0.012, 0.018, 0.026), "water_shallow": Color(0.04, 0.05, 0.065),
		"desat": 0.42},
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

extends Node3D
## v6.2 PSY-CORP rig loader (optional helper - Watcher can do the same in main.gd).
## Adds psycorp_rig_v6.glb at its horizon placement and - like the whale - takes the meshes out of the Environment fog
## and fades them by distance itself, because at ~250 m the scene fog would hide the rig completely.
## v6.2: the fade now goes TOWARD THE FOG COLOUR (v6.1 multiplied the vertex colour by a grey, so it only ever darkened
## and the rig read as a near-black silhouette at noon and twilight):
##  * body surfaces get a ShaderMaterial (psycorp_fade.gdshader): ALBEDO = vertex colour * (1 - fade),
##    EMISSION = fog colour * fade  ->  on screen = mix(lit rig, fog colour, fade), the same blend Godot's depth fog does.
##  * glow surfaces (windows / sign / flare / beacon) stay StandardMaterial3D (main.gd boosts their
##    emission_energy_multiplier after dark): emission = glow * k + fog * (1 - k) / multiplier, so they fade into the fog too.
##  * fog colour: read from the camera's / world's Environment every frame (fog_light_color x fog_light_energy) when
##    use_environment_fog is on; otherwise (or with fog off) the exported fog_color, which main.gd also sets each frame.
## No lights: the windows / sign / flare / beacon are emissive surfaces only.

@export var glb_path := "res://psycorp/psycorp_rig_v6.glb"
@export var place := Vector3(2.0, -1.7, -236.0)   ## Godot position (root = waterline centre of the rig)
@export var yaw_deg := 0.0                         ## sign / accommodation front faces +Z (the shore)
@export var manual_fog_density := 0.0045           ## 0.0062 = the whale value (fainter)
@export var fog_color := Color(0.62, 0.63, 0.66)   ## fallback fade colour (main.gd sets it to env.fog_light_color)
@export var fog_energy := 1.0
@export var use_environment_fog := true            ## read fog_light_color / energy from the Environment each frame
@export var glow_hold := 2.0                       ## glows survive the fog longer: k = clamp(a * glow_hold)

const FADE_SHADER := preload("psycorp_fade.gdshader")   

var _mats: Array[StandardMaterial3D] = []          ## glow materials only (main.gd scales their emission at night)
var _base: Array[Color] = []
var _body: Array[ShaderMaterial] = []
var _rig: Node3D
var fade := 0.0                                    ## current 1 - exp(-density * distance), for tests / debugging
var fog_used := Color()

func _ready() -> void:
	var ps := load(glb_path) as PackedScene
	if ps == null:
		push_warning("psycorp_rig: missing " + glb_path)
		return
	_rig = ps.instantiate() as Node3D
	add_child(_rig)
	_rig.position = place
	_rig.rotation.y = deg_to_rad(yaw_deg)
	for n in _rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var m := mi.get_active_material(i)
			if not (m is StandardMaterial3D):
				continue
			var src := m as StandardMaterial3D
			if src.emission_enabled:
				var sm := src.duplicate() as StandardMaterial3D
				sm.disable_fog = true
				sm.albedo_color = Color.BLACK
				mi.set_surface_override_material(i, sm)
				_mats.append(sm)
				_base.append(sm.emission)
			else:
				var sh := ShaderMaterial.new()
				sh.shader = FADE_SHADER
				sh.set_shader_parameter("roughness", src.roughness)
				sh.set_shader_parameter("metallic", src.metallic)
				sh.set_shader_parameter("specular", src.metallic_specular)
				mi.set_surface_override_material(i, sh)
				_body.append(sh)

func _fog() -> Array:
	var c := fog_color
	var e := fog_energy
	if use_environment_fog:
		var env: Environment = null
		var cam := get_viewport().get_camera_3d()
		if cam and cam.environment:
			env = cam.environment
		elif get_world_3d() and get_world_3d().environment:
			env = get_world_3d().environment
		if env and env.fog_enabled:
			c = env.fog_light_color
			e = env.fog_light_energy
	return [c, e]

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _rig == null:
		return
	var a := clampf(exp(-manual_fog_density * cam.global_position.distance_to(_rig.global_position)), 0.0, 1.0)
	fade = 1.0 - a
	var f := _fog()
	fog_used = f[0]
	for sh in _body:
		sh.set_shader_parameter("fog_color", f[0])
		sh.set_shader_parameter("fog_energy", f[1])
		sh.set_shader_parameter("fade", fade)
	var k := clampf(a * glow_hold, 0.0, 1.0)
	var fog_lin: Color = (f[0] as Color).srgb_to_linear() * float(f[1])
	for i in _mats.size():
		var sm := _mats[i]
		var mul := maxf(sm.emission_energy_multiplier, 0.001)
		# emission is a source_color (sRGB) property: build the mix in linear, hand it back as sRGB
		var lin := _base[i].srgb_to_linear() * k + fog_lin * ((1.0 - k) / mul)
		sm.emission = Color(lin.r, lin.g, lin.b).linear_to_srgb()

extends Node3D
## v6.1 PSY-CORP rig loader (optional helper - Watcher can do the same in main.gd).
## Adds psycorp_rig_v6.glb at its horizon placement, switches the vertex colours on (glTF has no flag for COLOR_0,
## same fix main.gd applies to the harbour), and - like the whale - takes the meshes out of the Environment fog and
## fades them by distance itself, because at ~250 m the scene fog would hide the rig completely.
## No lights: the windows / sign / flare / beacon are emissive surfaces only.

@export var glb_path := "res://psycorp/psycorp_rig_v6.glb"
@export var place := Vector3(2.0, -1.7, -236.0)   ## Godot position (root = waterline centre of the rig)
@export var yaw_deg := 0.0                         ## sign / accommodation front faces +Z (the shore)
@export var manual_fog_density := 0.0045           ## 0.0062 = the whale value (fainter)
@export var fog_color := Color(0.62, 0.63, 0.66)   ## what the rig fades toward (match the horizon)

var _mats: Array[StandardMaterial3D] = []
var _base: Array[Color] = []
var _rig: Node3D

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
			var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
			if not sm.emission_enabled:
				sm.vertex_color_use_as_albedo = true
				sm.vertex_color_is_srgb = false
			sm.disable_fog = true
			mi.set_surface_override_material(i, sm)
			_mats.append(sm)
			_base.append(sm.emission if sm.emission_enabled else Color.WHITE)

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _rig == null:
		return
	var a := clampf(exp(-manual_fog_density * cam.global_position.distance_to(_rig.global_position)), 0.0, 1.0)
	for i in _mats.size():
		var sm := _mats[i]
		if sm.emission_enabled:
			sm.emission = _base[i] * clampf(a * 2.0, 0.0, 1.0)      # glows survive the fog a little longer
			sm.albedo_color = Color.BLACK
		else:
			sm.albedo_color = fog_color.lerp(Color.WHITE, a)       # multiplies the vertex colour: fades toward the fog grey

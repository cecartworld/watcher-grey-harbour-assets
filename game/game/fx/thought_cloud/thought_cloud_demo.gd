extends Node3D
## Demo: placeholder head (sphere on a capsule) wearing a GHThoughtCloud.
## Keys: 1 walk, 2 point, 3 boat, C clear, E halftone-eye push-in (Esc/Enter/click skips).

var cloud: GHThoughtCloud
var eye: GHThoughtEyePushIn
var cam: Camera3D

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.36, 0.40, 0.45)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.58, 0.62)
	e.fog_enabled = true; e.fog_light_color = Color(0.42, 0.46, 0.51); e.fog_density = 0.03
	env.environment = e; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 30, 0); sun.light_energy = 0.7; add_child(sun)
	var ink := StandardMaterial3D.new(); ink.albedo_color = Color(0.05, 0.05, 0.06); ink.roughness = 0.9
	var body := MeshInstance3D.new(); body.name = "PlaceholderBody"
	var cap := CapsuleMesh.new(); cap.radius = 0.28; cap.height = 1.6; body.mesh = cap
	body.position = Vector3(0, 0.8, 0); body.material_override = ink; add_child(body)
	var head_bone := Node3D.new(); head_bone.name = "HeadBone"; head_bone.position = Vector3(0, 1.62, 0); add_child(head_bone)
	var neck := MeshInstance3D.new(); var nm := SphereMesh.new(); nm.radius = 0.12; nm.height = 0.24; neck.mesh = nm
	neck.material_override = ink; head_bone.add_child(neck)
	cloud = GHThoughtCloud.new(); cloud.radius = 0.5; cloud.position = Vector3(0, 0.42, 0)
	head_bone.add_child(cloud)
	var floor_m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(8, 8); floor_m.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.30, 0.31, 0.32); floor_m.material_override = fm; add_child(floor_m)
	cam = Camera3D.new(); cam.position = Vector3(0.3, 1.85, 1.9); add_child(cam); cam.look_at(Vector3(0, 1.75, 0))
	eye = GHThoughtEyePushIn.new(); add_child(eye)

func _unhandled_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey and ev.pressed) or eye.playing: return
	match (ev as InputEventKey).keycode:
		KEY_1: cloud.show_thought(&"placeholder_walk")
		KEY_2: cloud.show_thought(&"placeholder_point")
		KEY_3: cloud.show_thought(&"placeholder_boat")
		KEY_C: cloud.clear()
		KEY_E: eye.play(cam, cloud)

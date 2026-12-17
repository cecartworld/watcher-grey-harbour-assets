extends Node3D
## The Watcher as an NPC: restyles the imported MPFB materials for real-time use, loops the baked
## 8 s 'Watcher_Idle' clip (breathing, shoulder rise, weight shift, gaze drift; built by
## tools/blender/build_watcher_game.py) and layers a head turn toward the visitor on top.
## An Area3D marks "close enough to talk".

signal player_near(is_near: bool)

@export var idle_clip := "Watcher_Idle"
@export var walk_clip := "Watcher_WalkCycle_InPlace"   ## fallback source for a frozen pose if the idle clip is missing
@export var skin_texture: Texture2D   ## optional override; the v2 GLB already embeds the ashen-grey skin
@export var look_target: Node3D

var talking := false
var _skel: Skeleton3D
var _anim: AnimationPlayer
var _base := {}            # bone idx -> Quaternion
var _head := -1
var _neck := -1
var _spine3 := -1
var _spine2 := -1
var _t := 0.0
var _look := Vector2.ZERO  # current yaw, pitch offset (radians)
var _idle_anim := false     # true when the baked idle clip drives the skeleton

const LEG_BONES := ["pelvis", "thigh_l", "calf_l", "foot_l", "ball_l", "thigh_r", "calf_r", "foot_r", "ball_r"]


func _ready() -> void:
	_skel = find_child("Skeleton3D", true, false) as Skeleton3D
	_anim = find_child("AnimationPlayer", true, false) as AnimationPlayer
	_restyle(self)
	_make_idle_pose()
	$TalkZone.body_entered.connect(func(b): if b.is_in_group("player"): player_near.emit(true))
	$TalkZone.body_exited.connect(func(b): if b.is_in_group("player"): player_near.emit(false))


func _restyle(n: Node) -> void:
	for c in n.get_children():
		_restyle(c)
	if not (n is MeshInstance3D):
		return
	var mi := n as MeshInstance3D
	if mi.name.to_lower().contains("icosphere") or mi.mesh == null:
		mi.visible = false
		return
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i)
		if not (m is StandardMaterial3D):
			continue
		var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
		var nm := String(m.resource_name)
		if nm == "":
			nm = String(mi.mesh.surface_get_name(i))
		if nm.contains("body"):
			if skin_texture:
				sm.albedo_texture = skin_texture
			sm.albedo_color = Color(1, 1, 1)
			sm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			sm.roughness = 0.75
			sm.metallic_specular = 0.3
		elif nm.contains("EyesWhite"):
			# completely white eyes: no pupils, no iris, faintly self-lit so they read in fog
			sm.albedo_texture = null
			sm.albedo_color = Color(0.93, 0.94, 0.95)
			sm.emission_enabled = true
			sm.emission = Color(0.85, 0.88, 0.92)
			sm.emission_energy_multiplier = 1.6
			sm.roughness = 0.15
		elif nm.contains("eyebrow") or nm.contains("eyelash"):
			sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			sm.alpha_scissor_threshold = 0.4
			sm.albedo_color = Color(0.55, 0.56, 0.58)
		elif nm.contains("Coat") or nm.contains("Beanie") or nm.contains("InnerKnit"):
			# a touch lighter than the near-black film material so the silhouette reads as charcoal
			var c := sm.albedo_color
			var lift := 1.7 if nm.contains("Coat") else 2.0
			sm.albedo_color = Color(c.r * lift, c.g * lift * 1.03, c.b * lift * 1.15)
			sm.roughness = 0.92
		else:
			if sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
				sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				sm.alpha_scissor_threshold = 0.5
		mi.set_surface_override_material(i, sm)


func _make_idle_pose() -> void:
	if _skel == null:
		push_warning("Watcher: no Skeleton3D found")
		return
	_head = _skel.find_bone("head")
	_neck = _skel.find_bone("neck_01")
	_spine3 = _skel.find_bone("spine_03")
	_spine2 = _skel.find_bone("spine_02")
	if _anim and not _anim.has_animation(idle_clip) and _anim.has_animation("Watcher_IdlePockets"):
		idle_clip = "Watcher_IdlePockets"   # rerig v1 idle (hands in the coat). Watcher_Idle was the 53-bone clip.
	if _anim and _anim.has_animation(idle_clip):
		# real idle loop; advanced by hand in _process so the head turn can be layered after it
		_anim.get_animation(idle_clip).loop_mode = Animation.LOOP_LINEAR
		_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		_anim.play(idle_clip)
		_anim.seek(randf() * _anim.current_animation_length, true)
		_idle_anim = true
		print("[watcher] idle clip %s (%.1f s loop)" % [idle_clip, _anim.current_animation_length])
		return
	# fallback (old GLB): freeze the walk's passing frame, legs at rest, breathing added in _process
	if _anim and _anim.has_animation(walk_clip):
		var anim := _anim.get_animation(walk_clip)
		var fl := _skel.find_bone("foot_l")
		var fr := _skel.find_bone("foot_r")
		var best_t := 0.0
		var best := 1e9
		_anim.play(walk_clip)
		for k in 36:
			var t := anim.length * float(k) / 36
			_anim.seek(t, true)
			var d: float = abs(_skel.get_bone_global_pose(fl).origin.z - _skel.get_bone_global_pose(fr).origin.z)
			if d < best:
				best = d
				best_t = t
		_anim.seek(best_t, true)
		_anim.pause()
		_anim.active = false
		print("[watcher] no idle clip; frozen pose from %s t=%.2fs" % [walk_clip, best_t])
	for bn in LEG_BONES:
		var i := _skel.find_bone(bn)
		if i >= 0:
			_skel.reset_bone_pose(i)
	for i in [_head, _neck, _spine3, _spine2]:
		if i >= 0:
			_base[i] = _skel.get_bone_pose_rotation(i)


func _process(delta: float) -> void:
	if _skel == null or _head < 0:
		return
	_t += delta
	if _idle_anim:
		_anim.advance(delta)
		for i in [_head, _neck]:
			if i >= 0:
				_base[i] = _skel.get_bone_pose_rotation(i)   # this frame's idle pose; the look goes on top
	else:
		# breathing for the frozen fallback pose
		var breath := sin(_t * TAU / 4.6)
		if _spine3 >= 0:
			_skel.set_bone_pose_rotation(_spine3, _base[_spine3] * Quaternion(Vector3.RIGHT, -0.012 * breath))
		if _spine2 >= 0:
			_skel.set_bone_pose_rotation(_spine2, _base[_spine2] * Quaternion(Vector3.RIGHT, -0.006 * breath))
	# head: watches the visitor when near, otherwise lets the idle clip drift it toward the sea
	var want := Vector2.ZERO if _idle_anim else Vector2(sin(_t * 0.23) * 0.35, 0.18)
	if look_target:
		var to := look_target.global_position + Vector3.UP * 1.6 - (global_position + Vector3.UP * 1.72)
		var local := global_transform.basis.inverse() * to
		if local.length() < 12.0 and local.z > 0.0:
			var yaw := atan2(local.x, local.z)
			var pitch := atan2(local.y, Vector2(local.x, local.z).length())
			want = Vector2(clamp(yaw, -0.9, 0.9), clamp(pitch, -0.35, 0.3) + (0.05 if _idle_anim else 0.25))
	var rate := 2.0 if talking else 1.2
	_look = _look.lerp(want, clamp(delta * rate, 0.0, 1.0))
	var yawq := Quaternion(Vector3.UP, _look.x * 0.6)
	var pitchq := Quaternion(Vector3.RIGHT, -_look.y * 0.6)
	_skel.set_bone_pose_rotation(_head, _base[_head] * yawq * pitchq)
	if _neck >= 0:
		_skel.set_bone_pose_rotation(_neck, _base[_neck] * Quaternion(Vector3.UP, _look.x * 0.4) * Quaternion(Vector3.RIGHT, -_look.y * 0.4))


## World position of the middle of his face (used by main.gd for the ink-pass face mask).
func get_head_position() -> Vector3:
	if _skel and _head >= 0:
		return _skel.global_transform * _skel.get_bone_global_pose(_head).origin + Vector3.UP * 0.08
	return global_position + Vector3.UP * 1.72


func set_talking(on: bool) -> void:
	talking = on

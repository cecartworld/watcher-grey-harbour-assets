extends Node3D
## The Pier Thing (from harbour-set-v2.blend): a silent figure wading in the fog beyond the pier's end.
## Blender exported one clip per body part; they are merged into one clip here and played
## back and forth (ping-pong), so the 6.25 s bake never pops at the loop point.

@export var face_yaw_deg := -14.0   # turn slightly toward the pier

func _ready() -> void:
	rotation.y = deg_to_rad(face_yaw_deg)
	for n in find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ap := find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		return
	var merged := Animation.new()
	for clip in ap.get_animation_list():
		var a := ap.get_animation(clip)
		merged.length = max(merged.length, a.length)
		for t in a.get_track_count():
			a.copy_track(t, merged)
	merged.loop_mode = Animation.LOOP_PINGPONG
	var lib := AnimationLibrary.new()
	lib.add_animation("idle", merged)
	ap.add_animation_library("pier_thing", lib)
	ap.play("pier_thing/idle")
	ap.speed_scale = 0.8

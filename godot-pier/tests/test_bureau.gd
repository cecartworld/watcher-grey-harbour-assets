extends SceneTree
## v5 Bureau of Sand in the real game: castle + 5 crabs load, the player walking at the door is stopped outside the
## keep (it is 0.93 m tall), the roof / front wall / sign hide when the player is close and come back after, the lunch
## break plays for Nipper and Pinchley and both return to their work clips, and they keep apart.
##   godot --headless --fixed-fps 60 --path . -s res://tests/test_bureau.gd -- --audio_headless=true --lunch_in=2

var main: Node
var b
var p: CharacterBody3D
var t := 0.0
var phase := 0
var ok := true
var deepest := INF
var peeked := false
var restored := false


func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _physics_process(delta: float) -> bool:
	t += delta
	if b == null:
		b = main.get_node_or_null("BureauOfSand")
		p = main.get_node("Player")
		return false
	var c: Vector3 = b.ROOT_POS
	var yaw: float = deg_to_rad(b.ROOT_YAW)
	var front := Vector3(sin(yaw), 0, cos(yaw))
	if phase == 0 and t > 1.0:
		p.global_position = c + front * 3.2 + Vector3(0, 0.4, 0)
		phase = 1
	elif phase == 1 and t > 1.5:
		var d := c - p.global_position
		d.y = 0
		var vr: float = (main.get_node("View") as Node3D).rotation.y
		var loc := d.normalized().rotated(Vector3.UP, -vr)
		p.autopilot_input = Vector2(loc.x, loc.z)
		var flat := Vector2(p.global_position.x - c.x, p.global_position.z - c.z).length()
		deepest = minf(deepest, flat)
		if b.peek:
			peeked = true
		if t > 7.0:
			p.autopilot_input = Vector2.ZERO
			p.global_position = c + front * 6.0 + Vector3(0, 0.5, 0)
			phase = 2
	elif phase == 2 and t > 8.5:
		restored = not b.peek
		phase = 3
	elif phase == 3 and t > 75.0:
		_report()
		return true
	return false


func _report() -> void:
	print("=== Bureau of Sand ===")
	print("crabs %d (want 5)" % b.crabs.size())
	print("player closest to the castle centre %.2f m (walls ~0.6 m out: must stay > 0.55)" % deepest)
	print("peek while close: %s, restored after leaving: %s" % [peeked, restored])
	print("lunch breaks %d, Pinchley yields %d (v6.1: none), closest the lunch crabs came %.3f m (Ops: >= 0.235)" % [b.lunch_count, b.yields, b.min_gap])
	# v6.1 clips: length = last key + 1/24 (json "seconds"), LunchBreak 56 s for both
	var lens_ok := true
	for n in b.crabs:
		var ap0: AnimationPlayer = b.crabs[n]["anim"]
		for an in ap0.get_animation_list():
			var a := ap0.get_animation(an)
			var last := 0.0
			for tr in a.get_track_count():
				if a.track_get_key_count(tr) > 0:
					last = maxf(last, a.track_get_key_time(tr, a.track_get_key_count(tr) - 1))
			if absf(a.length - (last + 1.0 / 24.0)) > 0.002:
				lens_ok = false
				print("  clip %s length %.4f, last key %.4f" % [an, a.length, last])
	var lunch_len: float = (b.crabs["BureauCrab_Nipper"]["anim"] as AnimationPlayer).get_animation("BureauCrab_Nipper_LunchBreak").length
	var lunch_len2: float = (b.crabs["BureauCrab_Pinchley"]["anim"] as AnimationPlayer).get_animation("BureauCrab_Pinchley_LunchBreak").length
	print("clip lengths = last key + 1/24: %s; LunchBreak %.3f s / %.3f s (want 56)" % [lens_ok, lunch_len, lunch_len2])
	lens_ok = lens_ok and absf(lunch_len - 56.0) < 0.01 and absf(lunch_len2 - 56.0) < 0.01
	var back := true
	for n in ["BureauCrab_Nipper", "BureauCrab_Pinchley"]:
		var ap: AnimationPlayer = b.crabs[n]["anim"]
		print("%s now playing %s" % [n, ap.current_animation])
		back = back and ap.current_animation == b.crabs[n]["default"]
	# v6.2: Nipper's 0.85 is baked into its GLB; the node sits at scale 1.0 and no runtime unscale runs
	var nip: Node3D = b.crabs["BureauCrab_Nipper"]["node"]
	var nipper_ok := nip.scale.is_equal_approx(Vector3.ONE)
	print("v6.2 Nipper node scale %s (want 1.0; 0.85 baked in the GLB): %s" % [nip.scale, "ok" if nipper_ok else "FAIL"])
	var pass_: bool = nipper_ok and b.crabs.size() == 5 and deepest > 0.55 and peeked and restored and b.lunch_count >= 1 and back and b.min_gap > 0.23 and b.yields == 0 and lens_ok
	print("RESULT: %s" % ("PASS" if pass_ else "FAIL"))

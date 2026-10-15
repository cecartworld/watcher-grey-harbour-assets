extends SceneTree
## Look-dev stills for the interiors v4 round (Ops' INT_TAVERN v4 + patrons, MEAT Clown flyer, arcade, Times).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --resolution 1280x720 \
##     -s res://tests/media_interiors4.gd -- --audio_headless=true --whale_in=9999 --dialogue_persist=0 --flyer=0 \
##     --out=DIR [--only=name1,name2] [--times_counter_gain=1.8]
## Stills: tavern_wide, tavern_topdown (orthographic, chair / settle fronts drawn as red arrows, patron fronts green),
## tavern_convention, flyer_beach, flyer_inspect, arcade_salvoltar, times_headline, times_counter, close-ups
## (close_barnaby, close_brisket, close_hook, close_peg, close_mortadella).

var main: Node
var out := "/workspace/scratch-v6/interiors4/shots"
var only: PackedStringArray = []
var cam: Camera3D
var args := {}
var near0 := 0.05


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	out = args.get("out", out)
	if args.has("only"):
		only = String(args["only"]).split(",")
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _want(n: String) -> bool:
	return only.is_empty() or n in only


func _shot(n: String) -> void:
	await _frames(4)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out.path_join(n + ".png"))
	print("[shot] %s %s" % [n, img.get_size()])


func _look(from: Vector3, at: Vector3, fov := 60.0) -> void:
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = fov
	cam.global_position = from
	cam.look_at(at, Vector3.UP)


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(40)
	cam = main.get_node("View/Camera")    # the game camera (the v6 look composites what it sees)
	main.get_node("View").set_physics_process(false)
	main.get_node("View").set_process(false)
	near0 = cam.near
	var p: Node3D = main.get_node("Player")
	main.day_night.set_period(String(args.get("tod", "twilight")), true)
	# ---------------------------------------------------------------- tavern
	if ["tavern_wide", "tavern_topdown", "tavern_convention", "close_barnaby", "close_brisket", "close_hook", "close_peg", "close_mortadella", "close_dozydan", "close_chuckles"].any(_want):
		var d = main.interior_door
		p.global_position = d.DOOR + Vector3(0, 0.05, -1.4)
		await d.enter()
		await _frames(30)
		var it: Node3D = d.interior
		d.hint_enabled = false
		it.cull_offscreen = false
		var P: Vector3 = it.global_position
		p.visible = false
		if _want("tavern_wide"):
			_look(P + Vector3(4.3, 2.55, 34.75), P + Vector3(-1.2, 0.55, 38.4), 70.0)
			await _frames(30)
			await _shot("tavern_wide")
		if _want("tavern_topdown"):
			var lan := it.find_children("INT_TAVERN_Lantern_*", "Node3D", true, false)
			for l in lan:
				l.visible = false
			var arrows := _arrows(it)
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = 7.9
			cam.global_transform = Transform3D(Basis.looking_at(Vector3.DOWN, Vector3(0, 0, -1)), P + Vector3(0, 2.2, 38.2))
			cam.near = 0.02
			await _frames(10)
			await _shot("tavern_topdown")
			arrows.queue_free()
			for l in lan:
				l.visible = true
			cam.near = near0
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		for c in [["close_barnaby", "Barnaby", Vector3(-1.2, 0.7, 35.12)], ["close_hook", "Hook", Vector3(-2.3, 1.3, 37.6)],
				["close_peg", "Peg", Vector3(1.4, 1.6, 39.2)], ["close_dozydan", "DozyDan", Vector3(0.2, 1.3, 38.9)]]:
			if _want(c[0]):
				var ch: Node3D = it.patrons[c[1]]["node"]
				var tgt: Vector3 = ch.global_position + Vector3(0, 0.6, 0)
				if c[1] == "Barnaby":
					tgt = P + Vector3(-1.2, 0.45, 36.1)
				_look(P + c[2], tgt, 50.0)
				await _frames(20)
				await _shot(c[0])
		if ["tavern_convention", "close_brisket", "close_mortadella", "close_chuckles"].any(_want):
			main.set_meat_clown_event(true)
			await _frames(20)
			if _want("tavern_convention"):
				_look(P + Vector3(4.3, 2.55, 34.75), P + Vector3(-1.2, 0.55, 38.4), 70.0)
				await _frames(30)
				await _shot("tavern_convention")
				_look(P + Vector3(1.0, 2.3, 35.0), P + Vector3(-3.1, 1.2, 40.6), 62.0)
				await _frames(20)
				await _shot("tavern_convention_signin")
			for c in [["close_brisket", "Brisket", Vector3(0.2, 1.3, 38.9)], ["close_mortadella", "Mortadella", Vector3(-2.2, 1.5, 38.9)],
					["close_chuckles", "Chuckles", Vector3(0.6, 1.3, 35.7)]]:
				if _want(c[0]):
					var ch: Node3D = it.patrons[c[1]]["node"]
					_look(P + c[2], ch.global_position + Vector3(0, 0.6, 0), 50.0)
					await _frames(20)
					await _shot(c[0])
			main.set_meat_clown_event(false)
		await d.leave()
		await _frames(30)
	# ---------------------------------------------------------------- flyer
	if _want("flyer_beach") or _want("flyer_inspect"):
		main.day_night.set_period(String(args.get("flyer_tod", "noon")), true)
		var fl: Node3D = main.spawn_meat_clown_flyer(String(args.get("flyer_spot_shot", "B")))
		await _frames(10)
		var t: Vector3 = fl.pick_point()
		p.visible = true
		p.global_position = t + Vector3(-1.3, 0.3, 0.6)
		p.set("controls_enabled", false)
		await _frames(30)
		fl._hint.visible = true
		fl.set_process(false)
		_look(t + Vector3(-0.9, 1.05, -1.3), t, 55.0)
		await _frames(20)
		if _want("flyer_beach"):
			await _shot("flyer_beach")
			_look(t + Vector3(-0.35, 0.45, -0.45), t, 45.0)
			await _frames(10)
			await _shot("flyer_beach_close")
		if _want("flyer_inspect"):
			fl.pick_up()
			await _frames(20)
			await _shot("flyer_inspect")
			fl.close_inspect()
		main.day_night.set_period(String(args.get("tod", "twilight")), true)
	# ---------------------------------------------------------------- arcade
	if _want("arcade_salvoltar"):
		var d = main.arcade_door
		p.global_position = d.DOOR + Vector3(0, 0.05, -1.4)
		await d.enter()
		await _frames(30)
		var it: Node3D = d.interior
		d.hint_enabled = false
		p.visible = false
		var e: Dictionary = it.empties.get("INT_ARCADE_Cam_Salvoltar", {})
		var f: Array = e.get("forward_godot", [0, 0, 1])
		var c0: Vector3 = it.empty_global("INT_ARCADE_Cam_Salvoltar")
		_look(c0, c0 + Vector3(f[0], -0.12, f[2]) * 4.0, 60.0)
		await _frames(30)
		await _shot("arcade_salvoltar")
		if it.has_method("interact"):
			it.interact()
			await create_timer(5.6).timeout
			await _shot("arcade_salvoltar_fortune")
		var mount: Vector3 = it.empty_global("INT_ARCADE_Salvoltar_CabinetMount")
		_look(mount + Vector3(0, 1.45, 0) + Vector3(f[0], 0, f[2]) * -1.5, mount + Vector3(0, 1.2, 0), 50.0)
		await _frames(10)
		await _shot("arcade_salvoltar_close")
		await d.leave()
		await _frames(30)
	# ---------------------------------------------------------------- times
	if _want("times_headline") or _want("times_counter"):
		var d = main.times_door
		p.global_position = d.DOOR + Vector3(0, 0.05, -1.4)
		await d.enter()
		await _frames(30)
		var it: Node3D = d.interior
		d.hint_enabled = false
		p.visible = false
		var P: Vector3 = it.global_position
		if _want("times_headline"):
			_look(P + Vector3(15.95, 1.75, 28.17), P + Vector3(17.3, 1.88, 28.17), 50.0)
			await _frames(20)
			await _shot("times_headline")
			_look(P + Vector3(16.65, 1.85, 28.17), P + Vector3(17.3, 1.9, 28.17), 40.0)
			await _frames(10)
			await _shot("times_headline_close")
		if _want("times_counter"):
			var e: Dictionary = it.empties.get("INT_TIMES_Cam_Entrance", {})
			var f: Array = e.get("forward_godot", [0, 0, 1])
			var c0: Vector3 = it.empty_global("INT_TIMES_Cam_Entrance")
			_look(c0, c0 + Vector3(f[0], -0.12, f[2]) * 4.0, 60.0)
			await _frames(20)
			await _shot("times_counter_gain%s" % String(args.get("times_counter_gain", "default")))
	print("[shots] done")
	quit(0)


## top-down markers: red = chair / settle front from the geometry (back-rest -> seat), green = patron model front
func _arrows(it: Node3D) -> MeshInstance3D:
	var im := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	var mi := MeshInstance3D.new()
	mi.mesh = im
	mi.material_override = mat
	it.add_child(mi)
	mi.global_transform = Transform3D.IDENTITY
	var y0: float = it.global_position.y
	var fronts := []
	for n in it.find_children("INT_TAVERN_Chair_*", "MeshInstance3D", true, false):
		fronts.append([n.global_position, _front(n, y0), Color(1, 0.1, 0.1)])
	var furn := it.find_child("INT_TAVERN_Furniture", true, false) as MeshInstance3D
	var pts := PackedVector3Array()
	var lo: Vector3 = it.global_position + Vector3(3.13, 0, 36.03)
	var hi: Vector3 = it.global_position + Vector3(3.79, 2.0, 37.97)
	for q in _verts(furn):
		if q.x > lo.x and q.x < hi.x and q.z > lo.z and q.z < hi.z:
			pts.append(q)
	var c := Vector3.ZERO
	for q in pts:
		c += q
	fronts.append([c / maxf(pts.size(), 1), _front_pts(pts, y0, 0.75), Color(1, 0.1, 0.1)])
	for k in it.patrons:
		var ch: Node3D = it.patrons[k]["node"]
		if ch.is_visible_in_tree():
			var z := ch.global_basis.z
			fronts.append([ch.global_position, Vector3(z.x, 0, z.z).normalized(), Color(0.1, 1, 0.2)])
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for fr in fronts:
		var a: Vector3 = fr[0] + Vector3(0, 1.05, 0)
		var dv: Vector3 = fr[1]
		var b: Vector3 = a + dv * 0.42
		var side := Vector3.UP.cross(dv) * 0.09
		for seg in [[a, b], [b, b - dv * 0.13 + side], [b, b - dv * 0.13 - side]]:
			for off in [Vector3.ZERO, Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), Vector3(-0.012, 0, 0), Vector3(0, 0, -0.012)]:
				im.surface_set_color(fr[2])
				im.surface_add_vertex(seg[0] + off)
				im.surface_set_color(fr[2])
				im.surface_add_vertex(seg[1] + off)
	im.surface_end()
	return mi


func _verts(mi: MeshInstance3D) -> PackedVector3Array:
	var o := PackedVector3Array()
	for s in mi.mesh.get_surface_count():
		for v in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
			o.append(mi.global_transform * v)
	return o


func _front(mi: MeshInstance3D, y0: float) -> Vector3:
	return _front_pts(_verts(mi), y0, 0.6)


func _front_pts(pts: PackedVector3Array, y0: float, back_h: float) -> Vector3:
	var b := Vector3.ZERO
	var nb := 0
	var s := Vector3.ZERO
	var ns := 0
	for q in pts:
		var h := q.y - y0
		if h > back_h:
			b += q
			nb += 1
		elif h > 0.3 and h < 0.5:
			s += q
			ns += 1
	var d := s / maxf(ns, 1) - b / maxf(nb, 1)
	return Vector3(d.x, 0, d.z).normalized()

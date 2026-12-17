class_name GHWorldV2
extends RefCounted
## CEC 16 Oct world pass, runtime only (Ops' GLBs and the demo scripts untouched; every godot-pier design kept):
##  5. Bureau of Sand: real sand grain + inked toon shading (game/look/sand_ink.gdshader). Peek (roof/front wall
##     lift when close), windows/front door view and visibility fades are unchanged: only materials change.
##  6. Bureau-Crabs: orange/red shells.
##  7. Lighthouse: the stone "icicle" headland is replaced by a small natural north peninsula (rock, grass cap,
##     bushes) under the tower, plus a slow mysterious beam (reference/maps/grey-harbour-rudimentary.jpg).
## Checked against world-expansion-v6/AESTHETIC_REFERENCE.md: murky grey/brown/blue, inked bands + hatching.
## Disable with env GH_WORLD_V2=0 (before/after previews).

const LH_BASE := Vector3(-12.5, 7.84, -47.0)     # GH_LHTower foot (AABB centre x/z, bottom y)
const LAMP := Vector3(-13.6, 22.9, -48.1)        # GH_LHLampRoom centre
const CRAB_SHELL := Color(0.64, 0.32, 0.18)       # muted brick, above the baked near-black
const CRAB_SHELL_DARK := Color(0.44, 0.20, 0.11)

static func enabled() -> bool:
	return OS.get_environment("GH_WORLD_V2") != "0"

static func _noise_tex(freq := 0.035, size := 256) -> NoiseTexture2D:
	var fn := FastNoiseLite.new(); fn.frequency = freq; fn.fractal_octaves = 4; fn.seed = 7
	var t := NoiseTexture2D.new(); t.width = size; t.height = size; t.seamless = true; t.noise = fn
	return t

static func apply(main: Node3D) -> void:
	if not enabled(): return
	var b = main.get("bureau")
	if b: apply_bureau(b); apply_crabs(b); add_bureau_fill(main, b)
	build_peninsula(main)
	main.set_meta("world_v2", true)

static func apply_bureau(bureau: Node3D) -> void:
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://game/look/sand_ink.gdshader")
	sm.resource_name = "BureauSand_v2"
	sm.set_shader_parameter("grain", _noise_tex(0.09, 256))
	sm.set_shader_parameter("tint", Color(bureau.SAND_TINT.r * 1.22, bureau.SAND_TINT.g * 1.22, bureau.SAND_TINT.b * 1.2))   # one pass lighter (CEC 16 Oct)
	var castle: Node3D = bureau.get("_castle")
	if castle == null: return
	for mi in castle.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m = mi.get_surface_override_material(i)
			if m is StandardMaterial3D and (m as StandardMaterial3D).vertex_color_use_as_albedo and not (m as StandardMaterial3D).emission_enabled:
				mi.set_surface_override_material(i, sm)

## harbour-finish (CEC 16 Oct): warm fill so the sand castle + orange/red crabs read day and night.
## Layered only: one shadowless OmniLight3D on main that follows the Bureau (tracks layout_v3's move/scale); no geometry change.
const FILL_COLOR := Color(1.0, 0.78, 0.55)
const FILL_ENERGY := {"morning": 1.1, "noon": 0.75, "twilight": 3.8, "dark": 5.6}   # toon light() divides by PI
const EAST_COLOR := Color(0.78, 0.82, 0.88)   # archive grey-blue, so the east wall is not a second lamp
const EAST_ENERGY := {"morning": 1.0, "noon": 0.65, "twilight": 2.8, "dark": 4.6}
static func add_bureau_fill(main: Node3D, bureau: Node3D) -> void:
	if main.has_node("BureauFill") and main.has_node("BureauEastFill"): return
	var dn = main.get("day_night")
	# Light lives on main (unscaled) and follows the Bureau's position each frame, so layout_v3's move/scale of
	# the Bureau is followed without shrinking the light's range. Offset sits toward the east wall.
	if not main.has_node("BureauFill"):
		var l := OmniLight3D.new(); l.name = "BureauFill"
		l.light_color = FILL_COLOR; l.shadow_enabled = false; l.light_specular = 0.0
		l.omni_range = 3.8; l.omni_attenuation = 1.15
		main.add_child(l)
		var follow := func() -> void:
			if is_instance_valid(bureau) and is_instance_valid(l):
				l.global_position = bureau.global_position + Vector3(0.85, 0.72, 0.35)
		follow.call()
		main.get_tree().process_frame.connect(follow)
		var setp := func(per: String) -> void: l.light_energy = FILL_ENERGY.get(per, 0.7)
		setp.call(String(dn.period) if dn else "twilight")
		if dn and dn.has_signal("period_changed"): dn.period_changed.connect(setp)
	if not main.has_node("BureauEastFill"):
		var e := OmniLight3D.new(); e.name = "BureauEastFill"
		e.light_color = EAST_COLOR; e.shadow_enabled = false; e.light_specular = 0.05
		e.omni_range = 2.8; e.omni_attenuation = 1.1
		main.add_child(e)
		var follow_e := func() -> void:
			if is_instance_valid(bureau) and is_instance_valid(e):
				e.global_position = bureau.global_position + Vector3(1.25, 0.5, 0.02)
		follow_e.call()
		main.get_tree().process_frame.connect(follow_e)
		var set_e := func(per: String) -> void: e.light_energy = EAST_ENERGY.get(per, 0.8)
		set_e.call(String(dn.period) if dn else "twilight")
		if dn and dn.has_signal("period_changed"): dn.period_changed.connect(set_e)

static func apply_crabs(bureau: Node3D) -> void:
	for k in bureau.crabs:
		var node: Node3D = bureau.crabs[k]["node"]
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var m: Material = mi.get_active_material(i)
				if not (m is StandardMaterial3D): continue
				var nm := String(m.resource_name)
				var shell := nm == "V5_CrabShell" or (nm.contains("CrabShell") and not nm.contains("Dark"))
				var dark := nm == "V5_CrabShellDark" or nm.contains("ShellDark")
				if shell or dark:
					var c := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					c.albedo_color = CRAB_SHELL if shell else CRAB_SHELL_DARK
					c.vertex_color_use_as_albedo = false
					c.roughness = 0.78
					c.metallic = 0.0
					c.emission_enabled = false
					mi.set_surface_override_material(i, c)

static func build_peninsula(main: Node3D) -> void:
	var harbour := main.get_node_or_null("Harbour")
	var icicle := harbour.get_node_or_null("GH_PF_Headland") if harbour else null
	if icicle: icicle.visible = false          # the stone "icicle" tip
	var root := Node3D.new(); root.name = "NorthPeninsula"
	main.add_child(root)
	# one peninsula only: with the CEC 16 Oct layout (GHLayoutV3) it is built straight at the lighthouse's west spot
	# (the lobes/rocks/bushes below stay in old-site coordinates; the root carries the offset)
	if GHLayoutV3.enabled():
		root.position = GHLayoutV3.LH_NEW - GHLayoutV3.LH_OLD
		root.set_meta("layout_v3_placed", true)
	var noise := _noise_tex(0.03, 256)
	var mat := ShaderMaterial.new(); mat.shader = preload("res://game/look/peninsula.gdshader")
	mat.set_shader_parameter("noise", noise)
	# main mound under the tower, and a lower spit running north-west (the sketch's rounded headland)
	for d in [[Vector3(-12.5, -1.8, -47.0), Vector3(10.5, 10.1, 11.5)], [Vector3(-21.0, -1.4, -54.0), Vector3(8.0, 4.2, 7.5)],
			[Vector3(-6.0, -1.2, -53.5), Vector3(6.5, 3.4, 6.0)], [Vector3(-17.5, -1.0, -41.5), Vector3(5.0, 3.0, 4.2)],
			[Vector3(-4.5, -1.0, -44.0), Vector3(4.0, 2.4, 5.0)], [Vector3(-14.0, -1.0, -60.0), Vector3(6.0, 2.2, 3.5)]]:   # lobes: uneven edge
		var sp := SphereMesh.new(); sp.radius = 1.0; sp.height = 2.0; sp.radial_segments = 40; sp.rings = 20
		var mi := MeshInstance3D.new(); mi.mesh = sp; mi.material_override = mat
		mi.position = d[0]; mi.scale = d[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	# craggy rocks: faceted low-poly boulders round the shoreline and breaking the cap (one shared mesh, phone-light)
	var rock_mesh := SphereMesh.new(); rock_mesh.radius = 1.0; rock_mesh.height = 2.0; rock_mesh.radial_segments = 6; rock_mesh.rings = 3
	var rock_m := StandardMaterial3D.new(); rock_m.albedo_color = Color(0.27, 0.27, 0.30); rock_m.roughness = 1.0
	var rr := RandomNumberGenerator.new(); rr.seed = 91
	for k in 34:
		var a2 := rr.randf() * TAU
		var edge := k < 26
		var r2 := rr.randf_range(10.2, 13.0) if edge else rr.randf_range(4.0, 7.0)
		var rp := Vector3(-12.5 + cos(a2) * r2 * 1.05, 0, -47.0 + sin(a2) * r2 * 1.1)
		var q2 := Vector2((rp.x + 12.5) / 10.5, (rp.z + 47.0) / 11.5)
		rp.y = -1.8 + 10.1 * sqrt(maxf(0.0, 1.0 - q2.length_squared())) if not edge else rr.randf_range(-0.8, 0.6)
		var rk := MeshInstance3D.new(); rk.mesh = rock_mesh; rk.material_override = rock_m
		var sz := rr.randf_range(1.2, 2.6) if edge else rr.randf_range(0.5, 1.1)
		rk.scale = Vector3(sz * rr.randf_range(0.8, 1.5), sz * rr.randf_range(0.6, 1.3), sz * rr.randf_range(0.8, 1.4))
		rk.rotation = Vector3(rr.randf() * 0.6, rr.randf() * TAU, rr.randf() * 0.6)
		rk.position = rp
		rk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(rk)
	# bushes: low clumps on the grass cap, kept off the tower foot (radius 2.6)
	var bush_m := StandardMaterial3D.new(); bush_m.albedo_color = Color(0.20, 0.24, 0.21); bush_m.roughness = 1.0
	var bush_m2 := StandardMaterial3D.new(); bush_m2.albedo_color = Color(0.26, 0.27, 0.23); bush_m2.roughness = 1.0
	var rng := RandomNumberGenerator.new(); rng.seed = 42
	var placed := 0
	while placed < 16:
		var a := rng.randf() * TAU; var r := rng.randf_range(3.0, 7.5)
		var p := Vector3(-13.0 + cos(a) * r, 0, -48.5 + sin(a) * r)
		var q := Vector2((p.x + 13.0) / 9.5, (p.z + 48.5) / 10.5)
		if q.length() > 0.85: continue
		var y := -1.8 + 9.8 * sqrt(1.0 - q.length_squared())
		var bs := SphereMesh.new(); bs.radius = rng.randf_range(0.45, 0.9); bs.height = bs.radius * 1.3
		bs.radial_segments = 10; bs.rings = 5
		var bm := MeshInstance3D.new(); bm.mesh = bs; bm.material_override = bush_m if placed % 2 == 0 else bush_m2
		bm.position = Vector3(p.x, y - 0.15, p.z)
		bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(bm)
		placed += 1
	if OS.get_environment("GH_BEAM") != "1": return   # beam off by default until it reads right
	# the beam: two opposed cones from the lamp room, slowly sweeping
	var pivot := Node3D.new(); pivot.name = "LighthouseBeam"; pivot.position = LAMP
	pivot.set_script(preload("res://game/look/beam_sweep.gd"))
	root.add_child(pivot)
	var bmat := ShaderMaterial.new(); bmat.shader = preload("res://game/look/beam.gdshader")
	for s in [1.0, -1.0]:
		var cone := CylinderMesh.new(); cone.top_radius = 0.35; cone.bottom_radius = 2.6; cone.height = 60.0
		cone.radial_segments = 16; cone.cap_top = false; cone.cap_bottom = false
		var c := MeshInstance3D.new(); c.mesh = cone; c.material_override = bmat
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.rotation_degrees = Vector3(0, 0, -90.0 * s)    # lay along +/-X
		c.position = Vector3(30.0 * s, -1.5, 0)
		pivot.add_child(c)
	var lamp := OmniLight3D.new(); lamp.light_color = Color(0.78, 0.84, 0.92); lamp.light_energy = 2.0; lamp.omni_range = 7.0
	pivot.add_child(lamp)

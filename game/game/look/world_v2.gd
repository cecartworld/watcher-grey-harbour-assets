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
const CRAB_SHELL := Color(0.72, 0.27, 0.13)
const CRAB_SHELL_DARK := Color(0.50, 0.16, 0.08)

static func enabled() -> bool:
	return OS.get_environment("GH_WORLD_V2") != "0"

static func _noise_tex(freq := 0.035, size := 256) -> NoiseTexture2D:
	var fn := FastNoiseLite.new(); fn.frequency = freq; fn.fractal_octaves = 4; fn.seed = 7
	var t := NoiseTexture2D.new(); t.width = size; t.height = size; t.seamless = true; t.noise = fn
	return t

static func apply(main: Node3D) -> void:
	if not enabled(): return
	var b = main.get("bureau")
	if b: apply_bureau(b); apply_crabs(b)
	build_peninsula(main)
	main.set_meta("world_v2", true)

static func apply_bureau(bureau: Node3D) -> void:
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://game/look/sand_ink.gdshader")
	sm.resource_name = "BureauSand_v2"
	sm.set_shader_parameter("grain", _noise_tex(0.09, 256))
	sm.set_shader_parameter("tint", bureau.SAND_TINT)
	var castle: Node3D = bureau.get("_castle")
	if castle == null: return
	for mi in castle.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m = mi.get_surface_override_material(i)
			if m is StandardMaterial3D and (m as StandardMaterial3D).vertex_color_use_as_albedo and not (m as StandardMaterial3D).emission_enabled:
				mi.set_surface_override_material(i, sm)

static func apply_crabs(bureau: Node3D) -> void:
	for k in bureau.crabs:
		var node: Node3D = bureau.crabs[k]["node"]
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var m: Material = mi.get_active_material(i)
				if not (m is StandardMaterial3D): continue
				var nm := String(m.resource_name)
				if nm == "V5_CrabShell" or nm == "V5_CrabShellDark":
					var c := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					c.albedo_color = CRAB_SHELL if nm == "V5_CrabShell" else CRAB_SHELL_DARK
					c.roughness = 0.7
					mi.set_surface_override_material(i, c)

static func build_peninsula(main: Node3D) -> void:
	var harbour := main.get_node_or_null("Harbour")
	var icicle := harbour.get_node_or_null("GH_PF_Headland") if harbour else null
	if icicle: icicle.visible = false          # the stone "icicle" tip
	var root := Node3D.new(); root.name = "NorthPeninsula"
	main.add_child(root)
	var noise := _noise_tex(0.03, 256)
	var mat := ShaderMaterial.new(); mat.shader = preload("res://game/look/peninsula.gdshader")
	mat.set_shader_parameter("noise", noise)
	# main mound under the tower, and a lower spit running north-west (the sketch's rounded headland)
	for d in [[Vector3(-12.5, -1.8, -47.0), Vector3(10.5, 10.1, 11.5)], [Vector3(-21.0, -1.4, -54.0), Vector3(8.0, 4.2, 7.5)],
			[Vector3(-6.0, -1.2, -53.5), Vector3(6.5, 3.4, 6.0)]]:
		var sp := SphereMesh.new(); sp.radius = 1.0; sp.height = 2.0; sp.radial_segments = 40; sp.rings = 20
		var mi := MeshInstance3D.new(); mi.mesh = sp; mi.material_override = mat
		mi.position = d[0]; mi.scale = d[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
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
	if OS.get_environment("GH_BEAM") == "0": return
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

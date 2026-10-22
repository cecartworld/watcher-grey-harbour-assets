class_name GHToonPierTest
## CEC 22 Oct SHADING_SPEC test: toon light + inverted-hull outline + FogVolume #252C30 on the Main pier ONLY
## (deck + posts; the Library pier is folded/hidden by layout v4.1).
## Non-destructive: runtime surface_override_material on the pier's MeshInstance3Ds (no mesh / UV / file edits),
## plus one FogVolume node. Off by default; enable with `-- --toon-test` or GHToonPierTest.apply(main).
## remove(main) restores the exact previous overrides. ShaderMaterial surfaces are skipped (existing look wins).
const TOON := preload("res://game/look/toon_test/toon_light.gdshader")
const HULL := preload("res://game/look/toon_test/hull_outline.gdshader")
const TARGETS := ["Harbour/GH_PierDeck", "Harbour/GH_PierPosts"]
const FOG_COLOR := Color("#252C30")
const SETTINGS := {"shadow_threshold": 0.45, "shadow_softness": 0.05, "shadow_color": Color(0.10, 0.11, 0.12),
	"outline_thickness": 0.03, "ambient_fill": Vector3(0.12, 0.14, 0.2), "fog_density": 0.04, "fog_fallback": "shader FOG #252C30, 12-70 m, max 0.55", "fog_size": Vector3(14, 8, 70)}
const META := "_toon_test_prev"

static func enabled_by_flag() -> bool:
	return OS.get_cmdline_user_args().has("--toon-test")

static func apply(main: Node3D) -> Dictionary:
	var out := {"converted": 0, "skipped": []}
	var root := main
	for mi in _targets(main):
		if mi.has_meta(META) or mi.mesh == null: continue
		var prev := []
		for s in mi.mesh.get_surface_count():
			prev.append(mi.get_surface_override_material(s))
			var m: Material = mi.get_active_material(s)
			if m is BaseMaterial3D and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
				mi.set_surface_override_material(s, _toon_from(m))
				out.converted += 1
			else:
				out.skipped.append("%s/%d:%s" % [mi.name, s, (m.get_class() if m else "none")])
		mi.set_meta(META, prev)
	# FogVolume needs Forward+ (this project runs gl_compatibility); the toon shader's FOG output is the fallback.
	if root.get_node_or_null("ToonTestFog") == null and _forward_plus():
		var fv := FogVolume.new(); fv.name = "ToonTestFog"
		fv.size = SETTINGS.fog_size
		var aabb := _aabb(root)
		fv.position = aabb.get_center() if aabb.size != Vector3.ZERO else Vector3.ZERO
		var fm := FogMaterial.new(); fm.density = SETTINGS.fog_density; fm.albedo = FOG_COLOR; fm.edge_fade = 0.6
		fv.material = fm
		root.add_child(fv)
	# FogVolumes only render with env volumetric fog on; global density 0 so ONLY the pier volume adds fog.
	var we := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if _forward_plus() and we and we.environment and not we.environment.volumetric_fog_enabled:
		var e := we.environment
		root.set_meta("_toon_env_prev", [e.volumetric_fog_density])
		e.volumetric_fog_density = 0.0
		e.volumetric_fog_enabled = true
	return out

static func _forward_plus() -> bool:
	return RenderingServer.get_current_rendering_method() == "forward_plus"

static func remove(main: Node3D) -> void:
	var root := main
	for mi in _targets(main):
		if not mi.has_meta(META): continue
		var prev: Array = mi.get_meta(META)
		for s in prev.size(): mi.set_surface_override_material(s, prev[s])
		mi.remove_meta(META)
	var fv := root.get_node_or_null("ToonTestFog")
	if fv: fv.free()
	var we := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we and root.has_meta("_toon_env_prev"):
		we.environment.volumetric_fog_enabled = false
		we.environment.volumetric_fog_density = root.get_meta("_toon_env_prev")[0]
		root.remove_meta("_toon_env_prev")

static func _toon_from(src: BaseMaterial3D) -> ShaderMaterial:
	var sm := ShaderMaterial.new(); sm.shader = TOON
	sm.set_shader_parameter("base_color", src.albedo_color)
	if src.albedo_texture:
		sm.set_shader_parameter("albedo_texture", src.albedo_texture); sm.set_shader_parameter("use_texture", true)
	sm.set_shader_parameter("shadow_color", SETTINGS.shadow_color)
	sm.set_shader_parameter("shadow_threshold", SETTINGS.shadow_threshold)
	sm.set_shader_parameter("shadow_softness", SETTINGS.shadow_softness)
	sm.set_shader_parameter("use_vertex_color", src.vertex_color_use_as_albedo)
	sm.set_shader_parameter("vertex_color_srgb", src.vertex_color_is_srgb)
	sm.set_shader_parameter("roughness_value", src.roughness)   # custom light() has no specular term, so roughness is inert
	sm.set_shader_parameter("ambient_fill", SETTINGS.ambient_fill)
	var hull := ShaderMaterial.new(); hull.shader = HULL
	hull.set_shader_parameter("thickness", SETTINGS.outline_thickness)
	sm.next_pass = hull
	return sm

static func _targets(main: Node3D) -> Array:
	var a := []
	for p in TARGETS:
		var mi := main.get_node_or_null(p) as MeshInstance3D
		if mi: a.append(mi)
	return a

static func _aabb(root: Node3D) -> AABB:
	var a := AABB(); var first := true
	for mi in _targets(root):
		var b: AABB = mi.global_transform * mi.get_aabb()
		a = b if first else a.merge(b); first = false
	return a

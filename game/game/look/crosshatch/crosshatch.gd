class_name GHCrosshatch
extends RefCounted
## harbour-finish (CEC 22 Oct): crosshatched-ink texture layer over the landscape, buildings and beach.
## Layer only: sets material_overlay on world MeshInstance3Ds (no mesh, UV, material or file edits).
## Canon kept by skipping: the Bureau of Sand + its beach/table/shells, Bureau-Crabs, Watcher/player/NPCs
## (skinned), character/water ShaderMaterials, emissive / transparent (lamp, Lief glow,
## windows, beam, water). Strength follows day_night so night never gets darker. Off: env GH_CROSSHATCH=0.
const SHADER := preload("res://game/look/crosshatch/crosshatch.gdshader")
const TEX := preload("res://game/look/crosshatch/hatch_tile.png")
const STRENGTH := {"morning": 0.5, "noon": 0.52, "twilight": 0.4, "dark": 0.18}
const SAND_STRENGTH := 0.35     # light-tan beach sand: softer hatch so it stays light tan
## world ShaderMaterials that take the layer (town ground/walls, Kenney props, north peninsula); every other
## ShaderMaterial (Bureau sand, beach apron, Watcher ink, toon NPCs, water, ghost) keeps its own look.
const HATCH_SHADERS := ["town_period.gdshader", "kenney_muted.gdshader", "peninsula.gdshader"]
const SKIP_NAMES := ["Bureau", "Crab", "Watcher", "Player", "Lief", "Lamp", "Beam", "Water", "Sea", "Ocean", "Sky", "Glow", "Window", "Shell"]

static func enabled() -> bool:
	return OS.get_environment("GH_CROSSHATCH") != "0"

static func apply(main: Node3D) -> Dictionary:
	var out := {"layered": 0, "sand": 0, "skipped": 0}
	if not enabled() or main.has_meta("crosshatch"): return out
	var mat := _mat(1.0); var sand := _mat(SAND_STRENGTH)
	var mats := [mat, sand]
	for mi in main.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var kind := _kind(m, main)
		if kind == 0: out.skipped += 1; continue
		m.material_overlay = sand if kind == 2 else mat
		out["sand" if kind == 2 else "layered"] += 1
	main.set_meta("crosshatch", mats)
	_follow(main, mats)
	return out

static func remove(main: Node3D) -> void:
	if not main.has_meta("crosshatch"): return
	var mats: Array = main.get_meta("crosshatch")
	for mi in main.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).material_overlay in mats: mi.material_overlay = null
	main.remove_meta("crosshatch")

static func _mat(mult: float) -> ShaderMaterial:
	var sm := ShaderMaterial.new(); sm.shader = SHADER; sm.resource_name = "GH_Crosshatch"
	sm.set_shader_parameter("hatch_tex", TEX)
	sm.set_meta("mult", mult)
	return sm

## 0 skip, 1 hatch, 2 sand (soft)
static func _kind(m: MeshInstance3D, main: Node3D) -> int:
	if m.mesh == null or not m.visible or m.material_overlay != null or m.skeleton != NodePath("") and m.get_node_or_null(m.skeleton) is Skeleton3D: return 0
	var n: Node = m
	var path := ""
	while n and n != main:
		path += String(n.name) + "/"
		if n is Skeleton3D: return 0
		n = n.get_parent()
	for s in SKIP_NAMES:
		if path.containsn(s): return 0
	var b = main.get("bureau")
	if b is Node and (b == m or (b as Node).is_ancestor_of(m)): return 0
	var any := false
	for i in m.mesh.get_surface_count():
		var mat := m.get_active_material(i)
		if mat is ShaderMaterial:
			if not String((mat as ShaderMaterial).shader.resource_path).get_file() in HATCH_SHADERS: return 0
			any = true; continue
		if mat is BaseMaterial3D:
			var bm := mat as BaseMaterial3D
			if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or bm.emission_enabled or bm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED: return 0
			any = true
	if not any: return 0
	return 2 if path.containsn("sand") or path.containsn("beach") else 1

static func _follow(main: Node3D, mats: Array) -> void:
	var sun: DirectionalLight3D = null
	for l in main.find_children("*", "DirectionalLight3D", true, false):
		if (l as DirectionalLight3D).visible: sun = l; break
	var dn = main.get("day_night")
	var upd := func(_p = null) -> void:
		var per := String(dn.period) if dn else "noon"
		var s: float = STRENGTH.get(per, 0.4)
		var d := Vector3(0.3, 0.8, 0.5)
		if is_instance_valid(sun): d = sun.global_transform.basis.z.normalized()
		for sm in mats:
			if not is_instance_valid(sm): continue
			sm.set_shader_parameter("strength", s * float(sm.get_meta("mult")))
			sm.set_shader_parameter("sun_dir", d)
	upd.call()
	if dn and dn.has_signal("period_changed"): dn.period_changed.connect(upd)
	if is_instance_valid(sun): main.get_tree().process_frame.connect(func() -> void:
		if is_instance_valid(sun):
			var d2 := sun.global_transform.basis.z.normalized()
			for sm in mats: if is_instance_valid(sm): sm.set_shader_parameter("sun_dir", d2))

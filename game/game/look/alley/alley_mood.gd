class_name GHAlleyMood
extends Node3D
## CEC 22 Oct: Grey Harbour Alley ("The Alley") + the Grey Harbour Woods mood layer. Art only, layered onto the build:
## no colliders, no hotspots, no landscape edits. Strip = cliff-wall foot (GHCliffFoliage faces) behind the town backs.
##  * tall dark conifers on the wood side (MultiMesh, no shadows), cool shade pools under them
##  * low drifting ground fog (shader quads; FogVolume needs Forward+)
##  * one faint cold light deep in the Woods (the only focal point here)
##  * weathered Times scraps H35/H36 + the search-party bill on the town backs (gh_no_hatch: stay readable)
## Off: GH_ALLEY_MOOD=0.  Palette: COLOR_THEORY_GUIDE murky grey/brown/blue.
const DIR := "res://game/look/alley/"
const TREE_COLS := [Color("#1f2622"), Color("#232a27"), Color("#262b24"), Color("#1d2324")]
const SCRAPS := ["scrap_frog.png", "scrap_h35.png", "scrap_h36.png", "scrap_bill.png"]
const GLOW := Color("#a9c7bd")
const WIN_CLEAR := 2.6                  # no pine this close (xz) to any of Watcher's cliff windows
const GLOW_CLEAR := Vector2(-45.0, -30.0)   # open clearing so the Woods glow reads from the path
var built := false
var world: Node3D
var fol: GHCliffFoliage
var strip: Array = []    # [{x, face: Vector3, n: Vector3, back: Vector3 or null}]
var light: OmniLight3D
var _t := 0.0

static func enabled() -> bool: return OS.get_environment("GH_ALLEY_MOOD") != "0"

static func attach(w: Node3D) -> GHAlleyMood:
	var m: Node3D = w.main
	if m.has_node("AlleyMood"): return m.get_node("AlleyMood")
	if not m.has_node("CliffFoliage"): return null
	var a := GHAlleyMood.new(); a.name = "AlleyMood"; a.world = w; a.fol = m.get_node("CliffFoliage")
	m.add_child(a)
	a._build.call_deferred()   # after GHCliffWindows / GHPropDressing attach, so pines can keep clear of their windows
	return a

static func remove(w: Node3D) -> void:
	var m: Node3D = w.main
	if m.has_node("AlleyMood"):
		var n := m.get_node("AlleyMood"); m.remove_child(n); n.free()

## First non-land collider toward the town (-n) from the wall foot: the back of a building. null if open ground.
func _back(face: Vector3, n: Vector3) -> Variant:
	var sp := world.get_world_3d().direct_space_state
	var from := face + n * 0.4 + Vector3(0, 1.5, 0)
	var q := PhysicsRayQueryParameters3D.create(from, from + n * 16.0)
	var h := sp.intersect_ray(q)
	if h.is_empty() or String(h.collider.name) == "GH_COL_Land": return null
	return h

func _build() -> void:
	var x: float = GHCliffFoliage.SPAN.x
	while x <= GHCliffFoliage.SPAN.y:
		var h := fol.face_at(x)
		if not h.is_empty():
			var n: Vector3 = h.normal; n.y = 0
			n = n.normalized() if n.length() > 0.1 else Vector3(0, 0, -1)
			strip.append({"x": x, "face": h.position, "n": n, "back": _back(h.position, n)})
		x += 3.0
	_trees(); _fog(); _glow(); _scraps(); built = true

## Watcher's GHCliffWindows (if attached): keep every window + its lamplight clear of pines.
func _blocks_window(p: Vector3) -> bool:
	var cw = world.main.get_node_or_null("CliffWindows")
	if cw == null or cw.get("windows") == null: return false
	for w in cw.windows:
		var wp: Vector3 = w.pos
		if Vector2(p.x - wp.x, p.z - wp.z).length() < WIN_CLEAR: return true
		# also off the window's line of sight out across the alley (3 m in front of it)
		var f: Vector3 = wp + (w.normal as Vector3) * 3.0
		if Vector2(p.x - f.x, p.z - f.z).length() < WIN_CLEAR: return true
	return false

func _trees() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 1840
	var hp := fol._hotspot_points()
	var pts := []
	for s in strip:
		if rng.randf() > 0.55: continue
		var p: Vector3 = s.face + s.n * rng.randf_range(1.6, 2.4) + Vector3(rng.randf_range(-1.0, 1.0), 0, 0); p.y = 0.0
		if _blocks_window(p) or (p.x > GLOW_CLEAR.x and p.x < GLOW_CLEAR.y): continue
		if fol.spot_ok(p, 0.6, hp): pts.append([p, rng.randf_range(1.8, 2.6)])
	var cone := CylinderMesh.new(); cone.top_radius = 0.0; cone.bottom_radius = 0.9; cone.height = 2.2; cone.radial_segments = 7; cone.rings = 1
	var tr := CylinderMesh.new(); tr.top_radius = 0.08; tr.bottom_radius = 0.14; tr.height = 1.0; tr.radial_segments = 5; tr.rings = 1
	var cm := _mm("AlleyPinesMM", cone, pts.size() * 3)
	var tm := _mm("AlleyTrunksMM", tr, pts.size())
	for i in pts.size():
		var p: Vector3 = pts[i][0]; var s: float = pts[i][1]
		tm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(1, 2.0 * s, 1)), p + Vector3(0, s, 0)))
		tm.multimesh.set_instance_color(i, Color("#211c18"))
		for k in 3:
			var ks := s * (1.0 - k * 0.24)
			cm.multimesh.set_instance_transform(i * 3 + k, Transform3D(Basis().scaled(Vector3(ks, ks, ks)).rotated(Vector3.UP, i + k), p + Vector3(0, s * (1.4 + k * 1.05), 0)))
			cm.multimesh.set_instance_color(i * 3 + k, TREE_COLS[(i + k) % TREE_COLS.size()])
	# cool shade pools under the wood edge (transparent, shaded, so night stays night not black)
	var shade := StandardMaterial3D.new(); shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_color = Color(0.13, 0.16, 0.2, 0.38); shade.roughness = 1.0; shade.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var tex := GradientTexture2D.new(); tex.fill = GradientTexture2D.FILL_RADIAL; tex.fill_from = Vector2(0.5, 0.5); tex.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); tex.gradient = g
	shade.albedo_texture = tex
	for i in pts.size():
		var q := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(3.6, 3.6); q.mesh = pm
		q.material_override = shade; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.position = pts[i][0] + Vector3(0, 0.03, 0); q.name = "Shade%d" % i
		add_child(q)

func _fog() -> void:
	var mat := ShaderMaterial.new(); mat.shader = load(DIR + "alley_fog.gdshader")
	var i := 0
	for s in strip:
		var depth := 5.0
		if s.back != null: depth = clampf(s.face.distance_to(Vector3(s.back.position.x, s.face.y, s.back.position.z)), 2.0, 7.0)
		for layer in 2:
			var q := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(4.2, depth); q.mesh = pm
			q.material_override = mat; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var c: Vector3 = s.face + s.n * depth * 0.5; c.y = 0.18 + layer * 0.32
			q.position = c; q.rotation.y = atan2(s.n.x, s.n.z); q.name = "Fog%d" % i; i += 1
			add_child(q)

func _glow() -> void:
	# deepest wood spot: open ground right at the wall foot, farthest from any building back
	var best: Dictionary = {}; var hp := fol._hotspot_points()
	for s in strip:
		var p: Vector3 = s.face + s.n * 0.9; p.y = 0.0
		if absf(s.x) > 45.0 or not fol.spot_ok(p, 0.3, hp): continue
		if s.back != null and (best.is_empty() or s.x < best.x): best = {"x": s.x, "p": p}
	if best.is_empty(): return
	var orb := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.11; sm.height = 0.22; orb.mesh = sm
	var om := StandardMaterial3D.new(); om.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; om.albedo_color = GLOW
	om.emission_enabled = true; om.emission = GLOW; orb.material_override = om
	orb.position = best.p + Vector3(0, 1.1, 0); orb.name = "WoodsGlow"
	orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(orb)
	light = OmniLight3D.new(); light.light_color = GLOW; light.light_energy = 1.0; light.omni_range = 4.5
	light.shadow_enabled = false; light.position = orb.position; light.name = "WoodsGlowLight"; add_child(light)

func _process(d: float) -> void:
	if light == null: return
	_t += d
	light.light_energy = 0.85 + 0.25 * sin(_t * 0.7) + 0.1 * sin(_t * 2.9)

func _scraps() -> void:
	var walls := []
	for s in strip:
		if s.back != null and absf(s.back.normal.y) < 0.3: walls.append(s)
	if walls.is_empty(): return
	for k in SCRAPS.size():
		var s: Dictionary = walls[int(float(k + 1) / (SCRAPS.size() + 1) * walls.size())]
		var hit: Dictionary = s.back
		var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(0.62, 0.48) * (1.35 if k == 0 else 1.0); q.mesh = qm
		var m := StandardMaterial3D.new(); m.albedo_texture = load(DIR + SCRAPS[k]); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.roughness = 1.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material_override = m
		var nrm: Vector3 = hit.normal
		q.position = hit.position + nrm * 0.03 + Vector3(0, -0.1 + 0.12 * k, 0)
		q.look_at_from_position(q.position, q.position - nrm, Vector3.UP)
		q.rotate_object_local(Vector3.FORWARD, deg_to_rad([0.0, -4.0, 3.0, -1.5][k]))
		q.name = "AlleyScrap_" + SCRAPS[k].get_basename(); q.add_to_group("gh_no_hatch")
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q)

func _mm(nm: String, mesh: Mesh, count: int) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new(); mmi.name = nm
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = mesh
	mm.instance_count = count; mmi.multimesh = mm
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 1.0; mat.metallic_specular = 0.05
	mmi.material_override = mat; mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi); return mmi

func report() -> Dictionary:
	var backs := 0
	for s in strip: if s.back != null: backs += 1
	return {"strip": strip.size(), "with_backs": backs, "children": get_child_count(), "glow": light != null}

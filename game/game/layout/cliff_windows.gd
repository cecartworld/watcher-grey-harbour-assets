class_name GHCliffWindows
extends Node3D
## CEC 22 Oct: buildings whose back or sides face the cliff wall get windows there, not blank walls (starting with
## the red stilt house by the thicket, GH_COL_CoalShed). NON-DESTRUCTIVE: thin window decals (frame + glass + sash
## bars) layered a hair proud of the existing walls; no building geometry touched. Placement is probed against each
## building's own collider (ray + all four corners must land flat on the same wall), so roofs, eaves and props
## are skipped. Period 1840-1920 sash windows, murky brown frames, blue-grey glass. At night SOME panes glow a dim
## warm lamplight, driven by the day/night clock's lamp_mul (0 by day). Phone-light: 3 MultiMeshes total,
## no shadows, no colliders.
## The red stilt house is Vane's home and gets an enterable interior later: exterior panes only here, no door,
## no interaction. Swap-friendly: `exclude` a building (e.g. when its interior lands) and call rebuild().
const BUILDINGS := {   # collider -> storey height / window size (w, h)
	"GH_COL_CoalShed": {"storey": 3.0, "win": Vector2(0.62, 0.82), "first": 1.55, "back_cols": 1},   # Vane's home
	"GH_COL_Cottage_Back": {"storey": 2.6, "win": Vector2(0.7, 1.0), "first": 1.45},
	"GH_COL_Chandlery": {"storey": 2.8, "win": Vector2(0.75, 1.1), "first": 1.5},
	"GH_COL_BackWarehouse": {"storey": 3.0, "win": Vector2(0.8, 1.05), "first": 1.7},
	"GH_COL_GreyHarbourTimes": {"storey": 2.7, "win": Vector2(0.72, 1.05), "first": 1.5},
	"GH_COL_Tavern": {"storey": 2.6, "win": Vector2(0.72, 1.0), "first": 1.45},
	"GH_COL_WarehouseNo3": {"storey": 3.0, "win": Vector2(0.8, 1.05), "first": 1.7},
}
const MAX_WALL_GAP := 15.0          # back face this close to the cliff counts as cliff-facing
const SPACING := 1.9
const EDGE := 0.55
const PROUD := 0.035
const FRAME_COL := Color("#3a3129")
const GLASS_DAY := Color("#2b323b")
const GLASS_LIT := Color("#8c6c42")   # dim, desaturated lamplight (unshaded, fogged)
const LIT_SHARE := 0.3

var world: Node3D
var frame_mm: MultiMeshInstance3D
var glass_mm: MultiMeshInstance3D
var bar_mm: MultiMeshInstance3D
var windows: Array = []     # [{pos, normal, building, face, lit, size}]
var buildings_done: Array = []
var glow := -1.0
var exclude: Array = []     # collider names to leave bare (swap-out hook)

static func attach(w: Node3D) -> GHCliffWindows:
	var m: Node3D = w.main
	if m.has_node("CliffWindows"): return m.get_node("CliffWindows")
	var f := GHCliffWindows.new(); f.name = "CliffWindows"; f.world = w
	m.add_child(f)
	f._build()
	return f

func _sp() -> PhysicsDirectSpaceState3D: return world.get_world_3d().direct_space_state

static func body_aabb(b: Node3D) -> AABB:
	var ab := AABB(); var got := false
	for cs in b.find_children("*", "CollisionShape3D", true, false):
		if cs.shape == null: continue
		var a: AABB = cs.global_transform * cs.shape.get_debug_mesh().get_aabb()
		ab = a if not got else ab.merge(a); got = true
	return ab

## Visual extent of a building: merged AABB of the (small) meshes centred inside its collider. Panes must sit
## inside it and in front of its outer face, so nothing floats past an eave or hides behind a brick skin.
func visual_aabb(ab: AABB) -> AABB:
	var out := AABB(); var got := false
	var g := ab.grow(0.3)
	for mi in world.main.find_children("*", "MeshInstance3D", true, false):
		if not (mi as MeshInstance3D).visible or is_ancestor_of(mi): continue
		var a: AABB = mi.global_transform * mi.get_aabb()
		if a.size.length() > 30.0 or a.size.length() < 0.8 or not g.has_point(a.get_center()): continue
		if not g.encloses(a.grow(-0.05).abs()) and a.intersection(ab).get_volume() < a.get_volume() * 0.5: continue
		out = a if not got else out.merge(a); got = true
	if not got: return ab
	var v := out.intersection(ab.grow(0.4))
	return v if v.get_volume() > ab.get_volume() * 0.5 else ab

func _wall_z(x: float) -> float:
	var t = world.main.get_node_or_null("ThicketIvy")
	if t: return t.wall_z(x)
	return INF

## Hit on the building's own collider from outside along -dir; {} if blocked / off-wall.
func _probe(body: Object, p: Vector3, dir: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(p + dir * 4.0, p - dir * 6.0)
	var h := _sp().intersect_ray(q)
	if h.is_empty() or h.collider != body: return {}
	if absf(h.normal.y) > 0.2 or h.normal.dot(dir) < 0.8: return {}
	return h

func faces_for(ab: AABB) -> Array:
	var out := []
	var c := ab.get_center()
	if _wall_z(c.x) - ab.end.z < MAX_WALL_GAP: out.append(["back", Vector3(0, 0, 1)])
	# sides face the wall when the building's back half is open ground: always offer both, probe decides
	out.append(["east", Vector3(1, 0, 0)]); out.append(["west", Vector3(-1, 0, 0)])
	return out

func _build() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 18400922
	for bn in BUILDINGS:
		if exclude.has(bn): continue
		var body := world.main.find_child(bn, true, false) as Node3D
		if body == null: body = world.find_child(bn, true, false) as Node3D
		if body == null: continue
		var cfg: Dictionary = BUILDINGS[bn]
		var ab := body_aabb(body)
		var vis := visual_aabb(ab)
		var fs := faces_for(ab)
		if not fs.any(func(f): return f[0] == "back"): continue
		var n0 := windows.size()
		for f in fs:
			var d: Vector3 = f[1]
			var along := Vector3(d.z, 0, -d.x).abs()       # horizontal axis on that face
			var span := ab.size.dot(along)
			var lo := ab.position.dot(along)
			var cols := maxi(1, int(floor((span - 2.0 * EDGE) / SPACING)) + 1)
			if span < 2.0 * EDGE + cfg.win.x: continue
			var step := 0.0 if cols == 1 else (span - 2.0 * EDGE) / float(cols - 1)
			if f[0] == "back" and cfg.has("back_cols"): cols = cfg.back_cols; step = 0.0
			var base := lo + (span * 0.5 if cols == 1 else EDGE)
			# side faces: only the back (cliff) half, so the street fronts stay as built
			if f[0] != "back":
				lo = ab.position.z + ab.size.z * 0.5; span = ab.size.z * 0.5
				cols = maxi(1, int(floor((span - EDGE) / SPACING)) + 1)
				step = 0.0 if cols == 1 else (span - EDGE * 1.4) / float(cols - 1)
				base = lo + (span * 0.5 if cols == 1 else EDGE * 0.4)
			var y: float = ab.position.y + cfg.first
			while y + cfg.win.y * 0.5 < ab.end.y - 0.35:
				for i in cols:
					var a := base + step * i
					var p := ab.get_center()
					if along.x > 0.5: p.x = a
					else: p.z = a
					p.y = y
					var out := p + d * (ab.size.dot(d.abs()) * 0.5)
					var h := _probe(body, out, d)
					if h.is_empty(): continue
					var n: Vector3 = h.normal
					var right := Vector3.UP.cross(n).normalized()
					var okc := true
					for cx in [-1.0, 1.0]:
						for cy in [-1.0, 1.0]:
							var cp: Vector3 = h.position + right * cx * (cfg.win.x * 0.5 + 0.08) + Vector3.UP * cy * (cfg.win.y * 0.5 + 0.08)
							var hc := _probe(body, cp, n)
							if hc.is_empty() or absf((hc.position - h.position).dot(n)) > 0.12: okc = false
					if not okc: continue
					var hw: float = cfg.win.x * 0.5 + 0.2
					var hp: Vector3 = h.position
					if hp.x - hw * absf(right.x) < vis.position.x or hp.x + hw * absf(right.x) > vis.end.x: continue
					if hp.z - hw * absf(right.z) < vis.position.z or hp.z + hw * absf(right.z) > vis.end.z: continue
					if hp.y + cfg.win.y * 0.5 > vis.end.y - 0.2: continue
					# sit just proud of whichever is further out: collider face or the visual skin
					var depth := 0.0
					if n.z > 0.5: depth = vis.end.z - hp.z
					elif n.x > 0.5: depth = vis.end.x - hp.x
					elif n.x < -0.5: depth = hp.x - vis.position.x
					depth = maxf(depth, 0.0)
					if depth > 0.4: continue
					windows.append({"pos": hp + n * (PROUD + depth), "normal": n, "building": bn, "face": f[0], "size": cfg.win, "lit": rng.randf() < LIT_SHARE})
				y += cfg.storey
		if windows.size() > n0: buildings_done.append(bn)
	# at least one lit pane per building so every cliff-facing house shows a lamp at night
	for bn in buildings_done:
		var ws := windows.filter(func(w): return w.building == bn)
		if not ws.any(func(w): return w.lit): ws[0].lit = true
	frame_mm = _mm("WindowFrames", false); glass_mm = _mm("WindowGlass", true); bar_mm = _mm("WindowBars", false)
	var bar_box := BoxMesh.new(); bar_box.size = Vector3(1, 1, 0.02)
	(bar_mm.multimesh as MultiMesh).mesh = bar_box
	var fm: MultiMesh = frame_mm.multimesh; var gm: MultiMesh = glass_mm.multimesh; var bm: MultiMesh = bar_mm.multimesh
	fm.instance_count = windows.size(); gm.instance_count = windows.size(); bm.instance_count = windows.size() * 3
	for i in windows.size():
		var w: Dictionary = windows[i]
		var n: Vector3 = w.normal
		var basis := Basis.looking_at(-n, Vector3.UP)
		var sz: Vector2 = w.size
		fm.set_instance_transform(i, Transform3D(basis.scaled_local(Vector3(sz.x + 0.16, sz.y + 0.16, 1)), w.pos))
		fm.set_instance_color(i, FRAME_COL)
		gm.set_instance_transform(i, Transform3D(basis.scaled_local(Vector3(sz.x, sz.y, 1)), w.pos + n * 0.006))
		# sash bars: meeting rail, centre muntin, sill
		bm.set_instance_transform(i * 3, Transform3D(basis.scaled_local(Vector3(sz.x, 0.045, 1)), w.pos + n * 0.012))
		bm.set_instance_transform(i * 3 + 1, Transform3D(basis.scaled_local(Vector3(0.04, sz.y, 1)), w.pos + n * 0.012))
		bm.set_instance_transform(i * 3 + 2, Transform3D(basis.scaled_local(Vector3(sz.x + 0.3, 0.07, 6.0)), w.pos + n * 0.05 - Vector3.UP * (sz.y * 0.5 + 0.1)))
		for k in 3: bm.set_instance_color(i * 3 + k, FRAME_COL.darkened(0.1))
	_update_glow(true)

## Swap-out: drop every pane and rebuild from BUILDINGS minus `exclude`.
func rebuild() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	windows.clear(); buildings_done.clear(); glow = -1.0
	_build()

func _mm(nm: String, unshaded: bool) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new(); mmi.name = nm
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true
	mm.mesh = QuadMesh.new()
	mmi.multimesh = mm
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	if unshaded: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmi.material_override = mat; mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi

## 0 by day, ~0.55 at twilight, 1 at night (follows the clock's blended lamp_mul).
func lamp_glow() -> float:
	var dn = world.main.get("day_night")
	var lm: float = float(dn.get("lamp_mul")) if dn and dn.get("lamp_mul") != null else 1.0
	return pow(clampf(lm / 1.35, 0.0, 1.0), 2.0)

func glass_color(i: int) -> Color:
	return GLASS_DAY.lerp(GLASS_LIT, glow) if windows[i].lit else GLASS_DAY

func _update_glow(force := false) -> void:
	var g := lamp_glow()
	if not force and absf(g - glow) < 0.01: return
	glow = g
	var gm: MultiMesh = glass_mm.multimesh
	for i in windows.size(): gm.set_instance_color(i, glass_color(i))

var _t := 0.0
func _process(delta: float) -> void:
	_t += delta
	if _t < 0.25: return
	_t = 0.0
	_update_glow()

func lit_count() -> int: return windows.filter(func(w): return w.lit).size()

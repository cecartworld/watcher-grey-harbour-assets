class_name GHPolyforkDressing
extends Node3D
## CEC 2 Nov (t283u "Yes let's put them in"): Polyfork placeholder pieces, ORIGINAL colours (vertex colours shown as
## albedo, no regrade). NON-DESTRUCTIVE: one new node "PolyforkDressing_v1"; nothing built is moved or hidden.
## No colliders (pure dressing, so walk paths, the 3 piers and the lighthouse are untouched); no shadows.
## Ground pieces: floor ray + GHPropDressing keep-outs + no overlap with existing colliders, else listed in `skipped`.
## The cave facade follows the gated Selkie cave (GHCaveFoliage.mouth): hidden until the cave is shown/unlocked.
## Licence: game/assets/props/polyfork/LICENSES.md (commercial OK, no attribution, no reselling raw assets).
const DIR := "res://assets/props/polyfork/"
const WATER := -1.85
## name: [file, [[x, z, rot_y_deg], ...], height_m (uniform scale to this), area, opts {y, dy, free}]
const PIECES := {
	"sloop": ["pirate-sloop-d8ead0.glb", [[-27.0, -44.0, 65.0]], 9.0, "harbour", {"y": WATER - 0.35, "free": true}],
	"cave_mouth": ["smuggler-cave-mouth-69a07e.glb", [[-11.0, 47.1, 180.0]], 2.3, "selkie_cave", {"free": true}],
	# CEC 2 Nov t288u: moved from the west yard (-42, 30) onto the old troupe-camp stage spot (GHTroupeCamp.STAGE 43.6,32.2 rot 12), nudged +1.4 x so its 5.9 m deck clears the built GH_COL_BeachDeadTree (41.3,31.3); same facing (front to the fire/sea)
	# CEC 2 Nov t290u: "The stage is faced backwards right now, towards the trees. Please flip it the other way ... I drew the stage
	# to fit in that area so it isn't cramped." v3: flipped (model front = local +Z now faces SSE to the fire/beach/sea, was NNE to the
	# trees at rot 12), angled along his sketch outline (rot 166.4), centre on the outline (44.8, 31.7), 1.05x (height 4.2 m; 4.4 m or further south hits the built GH_COL_BeachDeadTree). v2 was [45.0, 32.4, 12.0], 4.0.
	"band_stage": ["band-stage-bf9117.glb", [[44.8, 31.7, 166.4]], 4.2, "troupe", {}],
	"railing": ["boardwalk-railing-run-4851f1.glb", [[-41.5, -0.45, 0.0]], 0.37, "boardwalk", {"free": true}],
	"lifebuoy": ["lifebuoy-on-a-post-57421b.glb", [[-24.0, -0.4, 0.0], [5.5, -0.4, 0.0]], 1.55, "boardwalk", {"free": true}],
	"lobster_pots": ["lobster-pot-stack-d870f0.glb", [[-15.2, -0.2, 20.0], [-8.4, 2.0, 200.0]], 0.87, "boardwalk", {"free": true}],
	"bollard": ["mooring-bollard-2d4bc9.glb", [[-39.0, -0.45, 0.0], [-19.0, -0.45, 0.0], [-3.2, -0.45, 0.0]], 0.64, "boardwalk", {"free": true}],
	"net_pile": ["net-pile-0bd489.glb", [[-28.5, 1.95, 0.0]], 0.63, "boardwalk", {"free": true}],
	"lamp_post": ["seafront-lamp-post-28bada.glb", [[-30.5, 2.05, 0.0], [-17.0, 2.05, 0.0], [-5.5, 2.05, 0.0], [8.0, 2.05, 0.0]], 4.0, "boardwalk", {"free": true}],
}
## CEC 2 Nov t292u: "please write 'Eighth Channel' on this stage banner." Painted showbill lettering (Alfa Slab One, OFL) as a
## separate alpha decal quad just in front of the model's tan banner (model-local x -3..3, y 4.0..5.2, front face z -1.835);
## the stage's own colours are untouched.
const BANNER_TEXT_V4 := true
const BANNER_TEX := "res://assets/props/polyfork/band-stage-banner-eighth-channel_v4.png"
var world: Node3D
var placed: Array = []      # [{name, area, pos}]
var skipped: Array = []     # [{name, pos, why}]
var cave_holder: Node3D

static func attach(w: Node3D) -> GHPolyforkDressing:
	var m: Node3D = w.main
	if m.has_node("PolyforkDressing_v1"): return m.get_node("PolyforkDressing_v1")
	var p := GHPolyforkDressing.new(); p.name = "PolyforkDressing_v1"; p.world = w
	m.add_child(p)
	p._build()
	return p

func floor_y(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -8, z))
	var h := world.get_world_3d().direct_space_state.intersect_ray(q)
	return h.position.y if h else NAN

func _overlaps(xf: Transform3D, ab: AABB) -> String:
	var sh := BoxShape3D.new(); sh.size = (ab.size * xf.basis.get_scale() * 0.8).max(Vector3.ONE * 0.05)
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh
	q.transform = Transform3D(xf.basis.orthonormalized(), xf * ab.get_center() + Vector3(0, 0.15, 0))
	for h in world.get_world_3d().direct_space_state.intersect_shape(q, 8):
		if h.collider is Node3D:
			var bb := GHCliffWindows.body_aabb(h.collider)
			if bb.size.x > 15.0 or bb.size.z > 15.0 or bb.end.y < xf.origin.y + 0.35: continue
			return String(h.collider.name)
	return ""

func _build() -> void:
	for nm in PIECES:
		var e: Array = PIECES[nm]
		var ps := load(DIR + e[0]) as PackedScene
		if ps == null:
			skipped.append({"name": nm, "pos": Vector3.ZERO, "why": "missing " + e[0]}); continue
		var probe := ps.instantiate() as Node3D
		var ab := AABB(); var got := false
		for mi in probe.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = GHPropDressing._rel(probe, mi) * (mi as MeshInstance3D).mesh.get_aabb()
			ab = a if not got else ab.merge(a); got = true
			GHPropDressing._vc_albedo(mi.mesh)
		probe.free()
		var opts: Dictionary = e[4]
		var s: float = float(e[2]) / maxf(ab.size.y, 0.001)
		var holder := Node3D.new(); holder.name = "Polyfork_" + nm; add_child(holder)
		for at in e[1]:
			var x: float = at[0]; var z: float = at[1]
			var why := "" if opts.get("free", false) else GHPropDressing.in_keep_out(x, z)
			var y: float = opts.get("y", NAN)
			if is_nan(y):
				y = floor_y(x, z)
				if is_nan(y): why = "no floor"
				else: y += float(opts.get("dy", 0.0))
			var b := Basis.from_euler(Vector3(0, deg_to_rad(at[2]), 0)).scaled(Vector3.ONE * s)
			var xf := Transform3D(b, Vector3(x, y, z) - b * Vector3(ab.get_center().x, ab.position.y, ab.get_center().z))
			if why == "" and not opts.get("free", false):
				var hit := _overlaps(xf, ab)
				if hit != "": why = "overlaps " + hit
			if why != "":
				skipped.append({"name": nm, "pos": Vector3(x, y, z), "why": why}); continue
			var inst := ps.instantiate() as Node3D
			inst.transform = xf
			for gi in inst.find_children("*", "GeometryInstance3D", true, false):
				(gi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(inst)
			if nm == "band_stage" and BANNER_TEXT_V4: _add_banner(inst)
			placed.append({"name": nm, "area": e[3], "pos": Vector3(x, y, z)})
		if nm == "cave_mouth": cave_holder = holder
	_sync_cave()

## the facade only shows when the gated Selkie cave mouth does (telescope view or unlocked)
func _sync_cave() -> void:
	if cave_holder == null: return
	var cf: Node = world.main.get_node_or_null("CaveFoliage")
	var m = cf.get("mouth") if cf else null
	var want: bool = m.visible if m is Node3D else false
	if cave_holder.visible != want: cave_holder.visible = want

func _process(_dt: float) -> void: _sync_cave()

func _add_banner(inst: Node3D) -> void:
	var q := QuadMesh.new(); q.size = Vector2(5.8, 1.16)
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(BANNER_TEX); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.95; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var mi := MeshInstance3D.new(); mi.name = "BannerText_v4"; mi.mesh = q; mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0, 4.6, -1.835 + 0.012)   # faces +Z = stage front
	inst.add_child(mi)

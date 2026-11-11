class_name GHPropDressing
extends Node3D
## CEC 22 Oct: all 39 picks from reference/PROP_SHORTLIST.md dressed into the harbour. NON-DESTRUCTIVE: new nodes
## only, nothing in the world GLB moved. Sources: Polyfork free tier (raw GLBs private, repo is private), Kenney /
## Quaternius / Poly Haven / Pixor / OpenGameArt CC0, Poly Pizza CC-BY (credited in CREDITS.md). Every model was
## decimated (<=1.8k tris), textures cut to 512 px and graded to the murky grey/brown/blue slice in Blender
## (tools/props/proc.py). Phone-light: each prop's meshes go into MultiMeshes (repeats share one), NO shadows,
## colliders only on the few walk-height props (boats, wreck, cannon, bench, broken dock).
## Placement is validated at build: floor found by a ray, the prop's footprint must not overlap an existing collider,
## and keep-out zones (cliff stairs, Selkie cave mouth + its telescope sightline, doors, the gated Liefe stand slot,
## the pier walk line) reject it. Rejected props are listed in `skipped`.
## Typewriters: Inspira's v26 story is NOT approved -> both are hidden, no interaction, no flags.
const DIR := "res://assets/props/dressing/"
const WATER := -1.8
## name: [file, [[x, z, rot_y_deg], ...], height_m, area, opts]
## opts: y = fixed y (else floor ray; the lighthouse mound mesh sits ~2.5 m above its collider, so its props use y), dy = lift above floor, col = walk collider, hidden, tilt = Vector3 deg
const PROPS := {
	# ---- pier
	"lifebuoy": ["ph_lifebuoy.glb", [[1.42, -6.0, 90.0]], 0.75, "pier", {"dy": 0.35, "tilt": Vector3(0, 0, 90)}],
	"coiled_rope": ["coiled_rope.glb", [[-1.05, -11.0, 0.0], [1.0, -33.0, 40.0]], 0.2, "pier", {}],
	"lobster_pot": ["lobster_pot.glb", [[1.05, -15.0, 90.0], [1.0, -16.0, 80.0], [-1.0, -35.0, 95.0]], 0.42, "pier", {}],
	"wooden_bucket": ["ph_wooden_bucket_01.glb", [[-1.1, 3.5, 0.0], [-8.6, 27.4, 0.0]], 0.38, "pier", {}],
	"haul_rope": ["polyfork/haul-rope-span-6ad505.glb", [[-16.4, 18.4, 0.0]], 0.12, "pier", {"free": true}],
	"ladder": ["ph_wooden_ladder_02.glb", [[1.5, -28.0, 90.0]], 2.6, "pier", {"y": -2.2, "tilt": Vector3(-8, 0, 0)}],
	"paddle": ["k_tool-paddle.glb", [[1.0, -19.5, 0.0]], 1.6, "pier", {"tilt": Vector3(0, 0, 70)}],
	"barrel_pf": ["polyfork/wooden-barrel-ab50ca.glb", [[5.4, 19.0, 0.0], [-11.4, 24.9, 30.0]], 0.95, "pier", {}],
	"rowboat_small": ["k_boat-row-small.glb", [[3.6, -9.0, 0.0], [36.2, 21.4, 120.0]], 0.8, "pier", {"y": WATER - 0.15}],
	"rowboat_large": ["k_boat-row-large.glb", [[-3.8, -18.0, 180.0]], 1.0, "pier", {"y": WATER - 0.2}],
	"mast_ropes": ["k_mast-ropes.glb", [[-3.8, -18.0, 180.0]], 4.0, "pier", {"y": WATER + 0.1}],
	# CEC t226u slid it off MiddlePier (the hull at (-16, -6) cut the deck). CEC t232u pulls it back
	# toward that pier: nearest point stays ~0.7 m west of the rail (outer face x -13.5) and the north
	# end stays seaward of the boardwalk (z -0.6). q_small_ship_sailed.glb is the same Quaternius hull
	# with the under-keel cable lifted level (that low point was the mesh bottom, so the bow sat in the
	# water) and two Kenney sails hung side-on on the mast. Height keeps the old horizontal scale.
	"small_ship": ["q_small_ship_sailed.glb", [[-21.39, -10.0, 60.0]], 3.95, "pier", {"y": WATER - 0.15}],
	"ocean_buoy": ["ph_ocean_buoy.glb", [[9.0, -22.0, 0.0], [-12.0, -36.0, 0.0]], 1.6, "pier", {"y": WATER - 0.5}],
	"nav_beacon": ["polyfork/nav-beacon-1211c9.glb", [[7.0, -46.0, 0.0]], 3.2, "pier", {"y": WATER - 0.6}],
	# ---- market / plaza / Bureau / Times
	"street_oil_lamp": ["polyfork/street-oil-lamp-d246ea.glb", [[6.6, 34.0, 0.0], [-27.0, 19.0, 0.0], [-2.4, 20.8, 0.0]], 3.0, "market", {}],
	"wooden_lantern": ["ph_wooden_lantern_01.glb", [[-6.7, 27.6, 0.0]], 0.45, "market", {}],
	"stall_bench": ["k_stall-bench.glb", [[-7.9, 26.5, 90.0]], 0.5, "market", {}],
	"stall_stool": ["k_stall-stool.glb", [[-7.0, 25.3, 0.0]], 0.45, "market", {}],
	"bucket_of_fish": ["q_bucket_of_fish.glb", [[-8.6, 27.2, 20.0]], 0.45, "market", {}],
	"mackerel": ["q_fish_mackerel.glb", [[-7.95, 26.0, 170.0], [-7.85, 26.3, 190.0], [-7.95, 26.6, 175.0]], 0.09, "market", {"dy": 0.5, "tilt": Vector3(0, 0, 90)}],
	"tuna": ["q_fish_tuna.glb", [[-7.85, 26.95, 185.0]], 0.12, "market", {"dy": 0.5, "tilt": Vector3(0, 0, 90)}],
	"lobster": ["pp_lobster.glb", [[-7.9, 27.3, 200.0]], 0.1, "market", {"dy": 0.5}],
	"quench_barrel": ["polyfork/quench-barrel-0c78fd.glb", [[6.0, 27.3, 0.0]], 0.8, "market", {}],
	"hand_bell": ["polyfork/hand-bell-cc0a37.glb", [[6.0, 27.3, 0.0]], 0.16, "market", {"dy": 0.8}],
	"projecting_sign": ["polyfork/projecting-shop-sign-aa1867.glb", [[9.6, 26.15, 0.0]], 0.9, "market", {"y": 2.6, "free": true}],
	"wooden_crate": ["ph_wooden_crate_02.glb", [[-23.2, 22.6, 15.0], [18.9, 36.1, 0.0]], 0.6, "market", {}],
	"typewriter_alt_naam": ["pp_typewriter_naam.glb", [[11.4, 25.6, 180.0]], 0.22, "market", {"hidden": true, "free": true}],
	"typewriter_alt_siefring": ["pp_typewriter_siefring.glb", [[12.6, 25.2, 180.0]], 0.22, "market", {"hidden": true, "free": true}],
	# ---- tavern front / yard
	"wall_clock": ["polyfork/wall-clock-0c555c.glb", [[-15.6, 26.3, 180.0]], 0.5, "tavern", {"y": 2.5, "free": true}],
	"sandwich_board": ["polyfork/sandwich-board-sign-cb5e7c.glb", [[-15.6, 25.2, 160.0]], 0.9, "tavern", {}],
	"hitching_rail": ["polyfork/hitching-rail-run-fc2f66.glb", [[-19.6, 26.9, 0.0]], 1.0, "tavern", {}],
	"barrel_03": ["ph_barrel_03.glb", [[-20.4, 27.6, 0.0], [-19.0, 27.3, 40.0]], 0.9, "tavern", {}],
	"ship_wheel": ["ship_wheel.glb", [[-12.2, 26.3, 180.0], [16.9, 36.6, 180.0]], 0.8, "tavern", {"y": 2.0, "free": true, "tilt": Vector3(90, 0, 0)}],
	"bench_painted": ["ph_painted_wooden_bench.glb", [[-22.0, 22.0, 180.0], [13.0, 53.0, 180.0]], 0.85, "tavern", {"col": true}],
	"cart_wheel": ["k_wheel.glb", [[-19.6, 36.4, 0.0]], 0.9, "tavern", {"tilt": Vector3(0, 0, 75)}],
	"fence_broken": ["k_fence-broken.glb", [[-18.2, 35.6, 10.0]], 0.9, "tavern", {}],
	# ---- beach / wash-up
	"typewriter_washed": ["bs_broken_typewriter.glb", [[26.4, 15.8, 25.0]], 0.24, "beach", {"hidden": true, "free": true}],
	"suitcase": ["ph_vintage_suitcase.glb", [[26.0, 17.9, 60.0]], 0.42, "beach", {"tilt": Vector3(0, 0, 12)}],
	"rusted_rim": ["ph_rusted_wheel_rim_01.glb", [[33.8, 17.6, 0.0]], 0.6, "beach", {"tilt": Vector3(80, 0, 0)}],
	"shell_scatter": ["polyfork/shell-scatter-6d36b7.glb", [[24.0, 19.5, 0.0], [35.8, 20.2, 70.0], [42.4, 23.5, 140.0]], 0.12, "beach", {}],
	"starfish": ["polyfork/blue-linckia-starfish-e07dd3.glb", [[25.2, 18.4, 0.0], [32.6, 16.6, 50.0], [41.2, 20.0, 110.0], [37.4, 19.2, 200.0]], 0.05, "beach", {}],
	"bottle": ["q_prop_bottle.glb", [[29.8, 16.4, 0.0], [39.6, 19.2, 0.0]], 0.3, "beach", {"tilt": Vector3(0, 0, 80)}],
	"barrel_q": ["q_barrel.glb", [[22.6, 20.2, 0.0]], 0.8, "beach", {"dy": -0.25, "tilt": Vector3(14, 0, 0)}],
	"anchor_q": ["q_anchor.glb", [[44.6, 22.0, 40.0]], 1.4, "beach", {"tilt": Vector3(0, 0, 60)}],
	"dock_broken": ["q_dock_broken.glb", [[42.8, 18.6, 30.0]], 1.0, "beach", {"col": true}],
	"ship_wreck": ["k_ship-wreck.glb", [[46.0, 13.0, 200.0]], 3.2, "beach", {"col": true, "dy": -0.6}],
	# ---- Doctor Fennimore's Travelling Tin-Pan Troupe: stagecoach home at the beach's far end (CEC 22 Oct answer 1, build now;
	# v31 story still draft -> placement only). Coach built in Blender; porch, awning, rocker, pier from Polyfork; rowboat Kenney.
	"troupe_stagecoach": ["troupe_stagecoach.glb", [[51.0, 25.0, 0.0]], 3.0, "troupe", {"col": true}],
	"troupe_porch": ["polyfork/boardwalk-run-461f03.glb", [[50.0, 22.6, 0.0], [52.0, 22.6, 0.0]], 0.3, "troupe", {"y": -1.45, "free": true}],
	"troupe_awning": ["polyfork/porch-awning-run-4c0d13.glb", [[51.0, 22.4, 0.0]], 2.4, "troupe", {"y": -1.15, "free": true}],
	"troupe_rocker": ["polyfork/porch-rocking-chair-89b2d7.glb", [[52.3, 22.7, 160.0]], 0.95, "troupe", {"y": -1.15, "free": true}],
	"troupe_lantern": ["polyfork/hooded-lantern-b60021.glb", [[49.4, 22.4, 0.0]], 0.4, "troupe", {"y": -1.15, "free": true}],
	"troupe_starfish": ["polyfork/blue-linckia-starfish-e07dd3.glb", [[50.6, 22.2, 30.0]], 0.05, "troupe", {"y": -1.1, "free": true}],
	"troupe_pier": ["polyfork/dock-platform-section-b36e7c.glb", [[49.6, 21.0, 0.0], [49.6, 19.4, 0.0], [49.6, 17.8, 0.0], [49.6, 16.2, 0.0], [49.6, 14.6, 0.0]], 0.62, "troupe", {"y": -1.75, "free": true}],
	"troupe_boat": ["k_boat-row-small.glb", [[51.2, 13.6, 80.0]], 0.8, "troupe", {"y": WATER - 0.15}],
	# ---- cliff lookout, Vane's stilt house (exterior only, no interior)
	"typewriter_clean": ["typewriter_clean.glb", [[18.9, 36.1, 180.0]], 0.22, "shack", {"hidden": true, "free": true, "dy": 0.6}],
	"telescope_vane": ["pp_telescope_cc0.glb", [[15.0, 36.2, 200.0]], 1.3, "shack", {}],
	"hooded_lantern": ["polyfork/hooded-lantern-b60021.glb", [[15.6, 36.55, 0.0]], 0.4, "shack", {"y": 2.3, "free": true}],
	"oil_lamp": ["ph_vintage_oil_lamp.glb", [[18.9, 36.1, 0.0]], 0.35, "shack", {"dy": 0.6}],
	"ships_bell": ["ships_bell.glb", [[14.2, 36.6, 180.0]], 0.45, "shack", {"y": 2.1, "free": true}],
	# CEC 22 Oct (answer 1, build now): Vane's steampunk shortwave radio (built in Blender, tools/props/build_radio_stagecoach.py)
	# on a crate outside the shack front + a Polyfork aerial mast on the roof. Static only: no interior, no use, no flags.
	"radio_crate": ["ph_wooden_crate_02.glb", [[17.4, 36.0, 10.0]], 0.6, "shack", {}],
	# 23 Oct: own vane_radio mesh dropped; Arthur's Aetherphone (billboard_radio.gd RADIO_POS) sits on this crate instead.
	"vane_aerial": ["polyfork/rooftop-antenna-mast-6e4944.glb", [[17.9, 39.2, 30.0]], 2.6, "shack", {"y": 3.25, "free": true}],
	"telescope_lookout": ["pp_telescope_carson.glb", [[7.0, 53.6, 160.0]], 1.4, "cliff", {}],
	"signpost": ["polyfork/signpost-0bf523.glb", [[-3.9, 52.7, 200.0]], 2.0, "cliff", {}],
	"flag": ["k_flag.glb", [[4.1, 52.2, 0.0]], 1.2, "cliff", {"y": 16.6, "free": true}],
	"chest": ["k_chest.glb", [[-15.6, 39.3, 30.0]], 0.5, "cliff", {}],
	# ---- lighthouse spit + road
	"cannon": ["k_cannon.glb", [[-153.0, -166.5, 200.0]], 0.9, "lighthouse", {"col": true, "y": 7.3}],
	"lifebuoy_lh": ["ph_lifebuoy.glb", [[-148.0, -165.0, 30.0]], 0.75, "lighthouse", {"tilt": Vector3(80, 0, 0), "y": 7.0}],
	"telegraph_pole": ["polyfork/telegraph-pole-line-95e382.glb", [[-66.0, 22.0, 0.0], [-71.0, 27.0, 20.0]], 6.0, "lighthouse", {}],
	"anchor_lh": ["q_anchor.glb", [[-146.0, -166.0, 0.0]], 1.2, "lighthouse", {"tilt": Vector3(0, 0, 70), "y": 6.75}],
}
## props that carry text (sign lettering, clock numerals, typewriter plates/keys): kept ink-free by GHCrosshatch
## (group on the holder and every MultiMeshInstance3D; crosshatch only layers MeshInstance3D today, so this is belt + braces)
const NO_HATCH_GROUP := "gh_no_hatch"
const READABLE_PROPS := ["projecting_sign", "sandwich_board", "signpost", "wall_clock",
	"typewriter_alt_naam", "typewriter_alt_siefring", "typewriter_washed", "typewriter_clean"]
## keep-out zones: [centre (x, z), radius]
const KEEP_OUT := [
	[Vector2(-11.0, 47.25), 7.5],    # Selkie cave mouth + gating bush row
	[Vector2(-9.0, 46.0), 4.0],      # telescope -> cave sightline foot
	[Vector2(-10.0, 44.5), 3.8],     # switchback stairs
	[Vector2(-6.7, 51.8), 2.4],      # stair top apron
	[Vector2(-9.0, 48.75), 1.6],     # coin telescope
	[Vector2(3.0, 6.0), 3.5],        # Liefe stand slot (gated on the pier)
	[Vector2(-0.1, 34.2), 1.6],      # tavern door
	[Vector2(-0.9, -1.6), 1.6],      # pier booth
	[Vector2(-2.2, -26.1), 1.5],     # pier shack door
	[Vector2(10.8, 6.4), 2.0],       # pier library hook
	[Vector2(38.4, 30.9), 1.2],      # seashell hook
	[Vector2(39.5, 25.5), 1.6],      # beach booth
]
const PIER_WALK := 0.75             # |x| < this on the main pier deck stays clear (z < 16)

var world: Node3D
var placed: Array = []      # [{name, area, pos, hidden}]
var skipped: Array = []     # [{name, pos, why}]
var mm_count := 0
var colliders := 0
var last_hit := ""
var _ex: Array = []         # RIDs to exclude from overlap tests (my own bodies)

static func attach(w: Node3D) -> GHPropDressing:
	var m: Node3D = w.main
	if m.has_node("PropDressing"): return m.get_node("PropDressing")
	var p := GHPropDressing.new(); p.name = "PropDressing"; p.world = w
	m.add_child(p)
	p._build()
	return p

func _sp() -> PhysicsDirectSpaceState3D: return world.get_world_3d().direct_space_state

func floor_y(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -8, z)); q.exclude = _ex
	var h := _sp().intersect_ray(q)
	return h.position.y if h else NAN

static func in_keep_out(x: float, z: float) -> String:
	for k in KEEP_OUT:
		if Vector2(x, z).distance_to(k[0]) < k[1]: return "keep-out %s" % [k[0]]
	if z < 16.0 and z > -46.0 and absf(x) < PIER_WALK: return "pier walk line"
	return ""

func _overlaps(xf: Transform3D, ab: AABB) -> bool:
	var sh := BoxShape3D.new(); sh.size = (ab.size * 0.8).max(Vector3.ONE * 0.05)
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh; q.exclude = _ex
	q.transform = Transform3D(xf.basis.orthonormalized(), xf * ab.get_center() + Vector3(0, 0.08, 0))
	for h in _sp().intersect_shape(q, 8):
		var n := String(h.collider.name) if h.collider else ""
		if n in ["GH_COL_Land", "GH_COL_Plaza", "GH_COL_QuayStreet", "GH_COL_V5_PierMain_Deck"] or n.contains("Walk") or n.contains("Ramp") or n.contains("Deck"): continue
		if h.collider is Node3D:   # ground-scale bodies (terrain, shore, decks) are floor, not obstacles
			var bb := GHCliffWindows.body_aabb(h.collider)
			if bb.size.x > 15.0 or bb.size.z > 15.0 or bb.end.y < xf.origin.y + 0.35: continue
		last_hit = n
		return true
	return false

func _meshes(scn: Node) -> Array:
	var out := []
	for mi in scn.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh: out.append([mi.mesh, (scn as Node3D).global_transform.affine_inverse() * mi.global_transform if mi.is_inside_tree() else _rel(scn, mi)])
	return out

static func _rel(root: Node, n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY; var c: Node = n
	while c and c != root:
		t = (c as Node3D).transform * t; c = c.get_parent()
	return t

func _build() -> void:
	for nm in PROPS:
		var e: Array = PROPS[nm]
		var ps := load(DIR + e[0]) as PackedScene
		if ps == null:
			skipped.append({"name": nm, "pos": Vector3.ZERO, "why": "missing " + e[0]}); continue
		var scn := ps.instantiate()
		var parts := _meshes(scn)
		var ab := AABB(); var got := false
		for p in parts:
			var a: AABB = p[1] * (p[0] as Mesh).get_aabb()
			ab = a if not got else ab.merge(a); got = true
		scn.free()
		var opts: Dictionary = e[4]
		var s: float = float(e[2]) / maxf(ab.size.y if not opts.has("tilt") else maxf(ab.size.y, maxf(ab.size.x, ab.size.z)), 0.001)
		var xfs: Array = []
		for at in e[1]:
			var x: float = at[0]; var z: float = at[1]
			var why := in_keep_out(x, z)
			var y: float = opts.get("y", NAN)
			if is_nan(y):
				y = floor_y(x, z)
				if is_nan(y): why = "no floor"
				else: y += float(opts.get("dy", 0.0))
			var b := Basis.from_euler(Vector3(0, deg_to_rad(at[2]), 0))
			if opts.has("tilt"): b = b * Basis.from_euler((opts.tilt as Vector3) * PI / 180.0)
			b = b.scaled(Vector3.ONE * s)
			var xf := Transform3D(b, Vector3(x, y, z) - b * Vector3(ab.get_center().x, ab.position.y, ab.get_center().z))
			if why == "" and not opts.get("free", false) and not opts.has("dy") and not opts.has("y") and _overlaps(xf, ab): why = "overlaps " + last_hit
			if why != "":
				skipped.append({"name": nm, "pos": Vector3(x, y, z), "why": why}); continue
			xfs.append(xf)
			placed.append({"name": nm, "area": e[3], "pos": Vector3(x, y, z), "hidden": opts.get("hidden", false)})
			if opts.get("col", false): _collider(nm, xf, ab)
		if xfs.is_empty(): continue
		var holder := Node3D.new(); holder.name = "Prop_" + nm
		holder.visible = not opts.get("hidden", false)
		add_child(holder)
		var readable: bool = nm in READABLE_PROPS
		if readable: holder.add_to_group(NO_HATCH_GROUP)
		for p in parts: _vc_albedo(p[0])
		for p in parts:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = p[0]
			mm.instance_count = xfs.size()
			for i in xfs.size(): mm.set_instance_transform(i, xfs[i] * p[1])
			var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 70.0 if e[3] != "lighthouse" else 0.0
			if readable: mmi.add_to_group(NO_HATCH_GROUP)
			holder.add_child(mmi); mm_count += 1

func _collider(nm: String, xf: Transform3D, ab: AABB) -> void:
	var body := StaticBody3D.new(); body.name = "PropCol_" + nm
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new()
	var sc := xf.basis.get_scale()
	sh.size = ab.size * sc * 0.85; cs.shape = sh
	body.transform = Transform3D(xf.basis.orthonormalized(), xf * ab.get_center())
	body.add_child(cs); add_child(body); colliders += 1
	_ex.append(body.get_rid())

func hidden_names() -> Array: return placed.filter(func(p): return p.hidden).map(func(p): return p.name)

## Polyfork / Quaternius colour lives in vertex colours (graded in Blender): let the material use them as albedo.
static func _vc_albedo(m: Mesh) -> void:
	for i in m.get_surface_count():
		if not (m.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR): continue
		var mat := m.surface_get_material(i) as StandardMaterial3D
		if mat == null: mat = StandardMaterial3D.new()
		if mat.vertex_color_use_as_albedo: continue
		mat = mat.duplicate(); mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true
		m.surface_set_material(i, mat)

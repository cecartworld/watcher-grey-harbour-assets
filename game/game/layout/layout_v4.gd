class_name GHLayoutV4
extends RefCounted
## CEC 16 Oct (t124u) five-pier layout, runtime only, layered on GHLayoutV3 (called at the end of GHLayoutV3.apply).
## References: reference/maps/cec-pier-map-2026-10-16.jpg (hand-drawn map), cec-view-sketch-2026-10-16.jpg (her
## lines over our wide sea view). Ops' GLBs, the audio and Arthur's lighting are untouched; we only move / add.
## The five piers of the map (west -> east, as seen from the beach):
##   P1 Building pier  - from the cliff-side building (Town walls -2/-1) out north past it to the pirate ship, which
##                       now leaves from it (slow departure). PLAYABLE (walk colliders).
##   P2 Cave pier      - runs west through a cave opening in the rocky cliff wall. Visible only.
##   P3 Far-side pier  - comes out on the other side of the cliff, behind a fog card (placeholder). Visible only.
##   P4 Middle pier    - the new extra pier between the Building pier and the Main/Market pier. Visible only.
##   P5 Main/Market pier - the existing main pier with the Market branch and the telephone booth. PLAYABLE.
## The Library pier (v3, Octopus Librarian, ~20 ft from the Bureau) is kept and stays PLAYABLE; it is a sixth pier
## that the map does not show (reported to CEC).
## Also: lighthouse on a long spit jutting from the north-west shore, farther away (collider, bushes, boulders kept);
## PSY-CORP sea lab pushed out to the horizon with a blinking antenna light + lit PSY-CORP sign that ignore the fog.
## Disable with env GH_LAYOUT4=0 (before shots). Ship departure off with GH_SHIP_DEPART=0.

const LH4 := Vector3(-150.0, 0.0, -170.0)            # v4.1: lighthouse even farther NW, well away from the ship
const SPIT := [Vector3(-108.0, -1.6, -30.0), Vector3(-113.0, -1.5, -48.0), Vector3(-118.0, -1.5, -66.0),
		Vector3(-123.0, -1.5, -84.0), Vector3(-128.0, -1.6, -102.0), Vector3(-133.0, -1.6, -120.0),
		Vector3(-138.0, -1.7, -137.0), Vector3(-144.0, -1.7, -153.0)]   # spit lobes from the NW shore out to the tower
const RIG4 := Vector3(-10.0, -1.85, -470.0)          # PSY-CORP sea lab, on the horizon
const CAM_FAR := 760.0
const DECK := 0.0                                   # offset from the main pier's deck height
# piers: [name, a (landward end), b (seaward end), walkable]
const PIERS := [
	["BuildingPier", Vector3(-35.0, 0, -0.6), Vector3(-50.0, 0, -33.0), true],   # v4.1: from the building's boardwalk door NW to the ship
	["MiddlePier", Vector3(-12.0, 0, -0.6), Vector3(-12.0, 0, -26.0), true],
	["CavePier", Vector3(-44.0, 0, 0.8), Vector3(-76.0, 0, 0.8), false],
	["FarSidePier", Vector3(-88.0, 0, 0.0), Vector3(-108.0, 0, -10.0), false],
]
const CAVE := Vector3(-72.0, 0.0, 0.8)             # cave mouth in the cliff wall
const FOG_CARD_X := -83.0
# v4.1 boardwalk: one continuous horizontal pier along the waterfront joining every perpendicular pier
const BW_Z := 0.8
const BW_X := Vector2(-44.0, 16.0)
const BW_HALF := 1.4
const BW_GAPS := [[-37.2, -32.8], [-13.5, -10.5], [-1.5, 1.5]]   # seaward rail gaps: Building, Middle, Main piers
const SHIP_HOME := Vector3(-62.0, 10.7, -48.0)      # v4.1: ship pushed farther out, moored off the Building pier end
# v4.1 Pier Library folded into the Main/Market pier: on a sand bank under the Market branch's east end
const LIBRARY := Vector3(10.8, 0.0, 6.4)            # properly under the raised Market branch deck (x 1.4..13.7, z 2.7..9.3)
const SANDBANK := Vector3(11.0, -3.0, 6.6)
# CEC 16 Oct (pier raise): Market branch up MARKET_RAISE (runtime offset of Ops' MarketPier node + a ramp at the main
# pier junction), the sea down WATER_DROP everywhere -> sand under the deck at SAND_UNDER has >= 5 ft clear.
const MARKET_RAISE := 0.35
const WATER_DROP := 0.15
const WATER_Y := -1.7 - WATER_DROP
const SAND_UNDER := -1.78
# CEC 16 Oct: the sand bank joins the main beach - a walkable sand spit from the beach (x ~22, z ~19, where the
# shore already stands above the water) to the Market pier's east end beside the library. Water is y -1.7 and the
# Market deck underside ~ -0.3, so nobody can stand UNDER the deck (1.4 m); the spit ends in the open, beside the
# end stilts, 2-3 m from the library, which sits under the deck edge. Points: [x, top y, z, half width].
const SHORE := [[28.5, -1.0, 25.9, 2.6], [26.0, -1.12, 22.6, 2.8], [23.0, -1.2, 18.6, 2.8], [20.0, -1.25, 14.5, 2.6],
		[17.4, -1.35, 11.0, 2.4], [15.2, -1.6, 8.6, 2.3], [13.4, -1.78, 7.2, 2.1], [12.2, -1.78, 6.6, 1.8]]   # beach spawn line, then in under the deck
const SHORE_END := Vector3(12.9, -1.78, 6.9)        # under the deck, at the library
const SHORE_FEATHER := 2.2                          # sloping shoulder into the water
const SAND_COLOR := Color(0.44, 0.4, 0.33)   # darkened to sit with the beach
const BUOY4 := Vector3(18.0, -1.85, -70.0)           # ~30 m off the Main pier's seaward end (0, -46)
const SHIP_PATH := "TownProps/ship-large2"
const SHIP_DIR := Vector3(-0.35, 0, -1.0)           # out to sea, north-north-west
const SHIP_SPEED := 0.7                             # m/s, slow
const SHIP_WAIT := 25.0                             # s moored before casting off
const SHIP_RUN := 260.0                             # m sailed before it is gone; back at the pier after a while

static func enabled() -> bool:
	return OS.get_environment("GH_LAYOUT4") != "0"

static func apply(main: Node3D) -> void:
	if not enabled(): return
	raise_market(main)
	lower_water(main)
	move_lighthouse(main)
	for p in PIERS:
		build_pier(main, p[0], p[1], p[2], p[3])
	build_boardwalk(main)
	cut_main_rails(main)
	build_cave(main)
	fold_library(main)
	far_rig(main)
	ship_departure(main)
	GHCrouch.attach(main.get_node_or_null("Watcher") as Node3D, main)
	main.set_meta("layout_v4", true)
	main.set_meta("layout_v4_playable", ["Main pier (Market + booth + Pier Library)", "Building pier", "Middle pier", "Boardwalk"])

# ------------------------------------------------------------ lighthouse on the NW spit
static func move_lighthouse(main: Node3D) -> void:
	var d := LH4 - GHLayoutV3.LH_NEW
	var harbour := main.get_node_or_null("Harbour")
	if harbour:
		for n in harbour.get_children():
			if n is Node3D and String(n.name).begins_with("GH_LH"):
				(n as Node3D).global_position += d
	var pen := main.get_node_or_null("NorthPeninsula") as Node3D
	if pen:
		pen.position = LH4 - GHLayoutV3.LH_OLD      # bushes, boulders and the mound ride along
		pen.set_meta("layout_v4_placed", true)
		var mat: Material = null
		for c in pen.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).material_override is ShaderMaterial:
				mat = (c as MeshInstance3D).material_override; break
		var spit := Node3D.new(); spit.name = "Spit"; main.add_child(spit)
		for k in SPIT.size():
			var sp := SphereMesh.new(); sp.radius = 1.0; sp.height = 2.0; sp.radial_segments = 24; sp.rings = 12
			var mi := MeshInstance3D.new(); mi.mesh = sp; mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = SPIT[k]; mi.scale = Vector3(9.0 - k * 0.6, 3.6, 13.0)
			mi.rotation.y = 0.42
			spit.add_child(mi)
	var cols := main.get_node_or_null("LighthouseColliders") as Node3D
	if cols: cols.global_position += d
	main.set_meta("lighthouse_pos", LH4)
	face_lighthouse(main.get_node_or_null("Watcher") as Node3D)

## The Watcher (pier NPC, model faces +Z) turns to the moved lighthouse. Act 3 reparents him onto the player
## with an identity transform, so this only affects Acts 1-2.
static func face_lighthouse(w: Node3D) -> void:
	if w == null: return
	var p := w.global_position
	var to := (LH4 - p) * Vector3(1, 0, 1)
	if to.length() < 0.1: return
	w.look_at(p - to, Vector3.UP)   # look_at points -Z at the target; the model's front is +Z

# ------------------------------------------------------------ piers (main pier deck + posts reused)
static func build_pier(main: Node3D, nm: String, a: Vector3, b: Vector3, walk: bool) -> Node3D:
	var root := Node3D.new(); root.name = nm; main.add_child(root)
	var harbour := main.get_node_or_null("Harbour")
	var v := b - a; var plen := v.length()
	var s := plen / 62.0
	var yaw := atan2(-v.x, -v.z)                     # main pier runs along -Z (seaward)
	var mid := (a + b) * 0.5
	for src_nm in ["GH_PierDeck", "GH_PierPosts"]:
		var src := harbour.get_node_or_null(src_nm) as MeshInstance3D if harbour else null
		if src == null: continue
		var mi := MeshInstance3D.new(); mi.name = nm + "_" + src_nm.trim_prefix("GH_"); mi.mesh = src.mesh
		for i in src.get_surface_override_material_count():
			mi.set_surface_override_material(i, src.get_surface_override_material(i))
		mi.material_override = src.material_override
		root.add_child(mi)
		# main pier centre z -15: recentre, squash along z, turn, move
		var t := Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(1, 1, s)), Vector3(mid.x, DECK, mid.z)) \
				* Transform3D(Basis.IDENTITY, Vector3(0, 0, 15.0))
		mi.global_transform = t * src.global_transform
	root.set_meta("playable", walk)
	if walk:
		var body := StaticBody3D.new(); body.name = nm + "Colliders"; root.add_child(body)
		var bs := Basis(Vector3.UP, yaw)
		for d in [[Vector3(0, -0.15, 0), Vector3(2.8, 0.3, plen)], [Vector3(-1.45, 0.6, 0), Vector3(0.1, 1.2, plen)],
				[Vector3(1.45, 0.6, 0), Vector3(0.1, 1.2, plen)], [Vector3(0, 0.6, -plen * 0.5), Vector3(2.8, 1.2, 0.1)]]:
			var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = d[1]
			cs.shape = bx; cs.position = Vector3(mid.x, DECK, mid.z) + bs * d[0]; cs.rotation.y = yaw
			body.add_child(cs)
	return root

# ------------------------------------------------------------ cave mouth + far-side fog card
static func build_cave(main: Node3D) -> void:
	var root := Node3D.new(); root.name = "CliffCave"; main.add_child(root)
	var rock := StandardMaterial3D.new(); rock.albedo_color = Color(0.25, 0.25, 0.27); rock.roughness = 1.0
	var dark := StandardMaterial3D.new(); dark.albedo_color = Color(0.04, 0.04, 0.05); dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var rm := SphereMesh.new(); rm.radius = 1.0; rm.height = 2.0; rm.radial_segments = 6; rm.rings = 3
	# cliff wall chunk the pier tunnels through: two shoulders + a lintel, faceted like the peninsula boulders
	var rr := RandomNumberGenerator.new(); rr.seed = 124
	for k in 14:
		var side := -1.0 if k % 2 == 0 else 1.0
		var up := k >= 10
		var p := Vector3(rr.randf_range(-3.0, 3.0), rr.randf_range(1.5, 7.5), side * rr.randf_range(3.6, 7.5))
		if up: p = Vector3(rr.randf_range(-3.0, 3.0), rr.randf_range(7.0, 9.0), rr.randf_range(-3.0, 3.0))
		var mi := MeshInstance3D.new(); mi.mesh = rm; mi.material_override = rock
		mi.position = CAVE + p; mi.scale = Vector3(rr.randf_range(2.5, 4.0), rr.randf_range(2.5, 4.5), rr.randf_range(2.0, 3.2))
		mi.rotation = Vector3(rr.randf() * 0.5, rr.randf() * TAU, rr.randf() * 0.5)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var mouth := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(10, 5.5, 4.2)
	mouth.mesh = bm; mouth.material_override = dark; mouth.position = CAVE + Vector3(-1.5, 2.5, 0)
	root.add_child(mouth)
	var lamp := OmniLight3D.new(); lamp.light_color = Color(0.95, 0.72, 0.42); lamp.light_energy = 1.2; lamp.omni_range = 5.0
	lamp.shadow_enabled = false; lamp.position = CAVE + Vector3(5.5, 2.2, 1.8); root.add_child(lamp)
	# fog card hiding the far-side pier (placeholder until that side is built)
	var card := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(40, 16); card.mesh = q
	var fm := StandardMaterial3D.new(); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fm.albedo_color = Color(0.62, 0.64, 0.68, 0.42)
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	card.material_override = fm; card.position = Vector3(FOG_CARD_X, 6, -2); card.rotation_degrees = Vector3(0, 70, 0)
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(card)

# ------------------------------------------------------------ PSY-CORP on the horizon
static func far_rig(main: Node3D) -> void:
	var cam := main.get_node_or_null("View/Camera") as Camera3D
	if cam and cam.far < CAM_FAR: cam.far = CAM_FAR
	var psy := main.get_node_or_null("PsyCorpRig") as Node3D
	var top := RIG4 + Vector3(0, 40.0, 0)
	if psy:
		psy.set("place", RIG4)
		var rig = psy.get("_rig")
		if rig: (rig as Node3D).position = RIG4
		var ab := AABB(); var first := true
		for mi in psy.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			ab = a if first else ab.merge(a); first = false
		if not first: top = Vector3(ab.get_center().x, ab.end.y, ab.get_center().z)
	var root := Node3D.new(); root.name = "PsyCorpBeacon"; main.add_child(root)
	root.global_position = top
	# lit sign: text drawn once into a small viewport, shown on an unshaded, fog-free quad
	var vp := SubViewport.new(); vp.size = Vector2i(512, 128); vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.disable_3d = true
	var lbl := Label.new(); lbl.text = "PSY-CORP"; lbl.size = Vector2(512, 128)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 92); lbl.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	vp.add_child(lbl); root.add_child(vp)
	var sign := MeshInstance3D.new(); sign.name = "Sign"; var q := QuadMesh.new(); q.size = Vector2(36, 9); sign.mesh = q
	var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.disable_fog = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.albedo_texture = vp.get_texture(); sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	sm.albedo_color = Color(1.3, 1.3, 1.3)
	sign.material_override = sm; sign.position = Vector3(0, 6, 0); sign.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(sign)
	# antenna + blinking red light
	var mast := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.3; cm.bottom_radius = 0.6; cm.height = 16
	mast.mesh = cm; var mm := StandardMaterial3D.new(); mm.albedo_color = Color(0.2, 0.2, 0.22); mast.material_override = mm
	mast.position = Vector3(0, 8, -3); root.add_child(mast)
	var bulb := MeshInstance3D.new(); bulb.name = "AntennaLight"; var bs := SphereMesh.new(); bs.radius = 1.4; bs.height = 2.8
	bs.radial_segments = 8; bs.rings = 4; bulb.mesh = bs
	var bmat := StandardMaterial3D.new(); bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bmat.disable_fog = true
	bmat.albedo_color = Color(1.0, 0.18, 0.12)
	bulb.material_override = bmat; bulb.position = Vector3(0, 16.5, -3); root.add_child(bulb)
	var tw := root.create_tween().set_loops()
	tw.tween_callback(func() -> void: bulb.visible = true)
	tw.tween_interval(0.35)
	tw.tween_callback(func() -> void: bulb.visible = false)
	tw.tween_interval(1.4)

# ------------------------------------------------------------ pirate ship leaves from the Building pier
static func ship_departure(main: Node3D) -> void:
	var ship := main.get_node_or_null(SHIP_PATH) as Node3D
	if ship == null: return
	ship.global_position += SHIP_HOME - _ship_centre(ship)
	ship.set_meta("moored_at", "BuildingPier")
	if OS.get_environment("GH_SHIP_DEPART") == "0": return
	var home := ship.global_position
	var dir := SHIP_DIR.normalized()
	var run_s := SHIP_RUN / SHIP_SPEED
	var tw := ship.create_tween().set_loops()
	tw.tween_interval(SHIP_WAIT)
	tw.tween_property(ship, "global_position", home + dir * SHIP_RUN, run_s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: ship.visible = false)
	tw.tween_interval(90.0)
	tw.tween_callback(func() -> void: ship.global_position = home; ship.visible = true)

static func _ship_centre(ship: Node3D) -> Vector3:
	var ab := AABB(); var first := true
	for mi in ship.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		ab = a if first else ab.merge(a); first = false
	return ab.get_center() if not first else ship.global_position

# ------------------------------------------------------------ v4.1 boardwalk (main pier deck + posts, turned 90 deg)
static func build_boardwalk(main: Node3D) -> void:
	var root := build_pier(main, "Boardwalk", Vector3(BW_X.y, 0, BW_Z), Vector3(BW_X.x, 0, BW_Z), false)
	root.set_meta("playable", true)
	var body := StaticBody3D.new(); body.name = "BoardwalkColliders"; root.add_child(body)
	var len := BW_X.y - BW_X.x
	var cx := (BW_X.x + BW_X.y) * 0.5
	var boxes := [[Vector3(cx, DECK - 0.15, BW_Z), Vector3(len, 0.3, BW_HALF * 2)],
		[Vector3(BW_X.x - 0.05, DECK + 0.6, BW_Z), Vector3(0.1, 1.2, BW_HALF * 2)],      # west end: the cave pier is visible only
		[Vector3(BW_X.y + 0.05, DECK + 0.6, BW_Z), Vector3(0.1, 1.2, BW_HALF * 2)],
		[Vector3(15.0, DECK + 0.6, BW_Z + BW_HALF + 0.05), Vector3(2.0, 1.2, 0.1)]]      # landward, past the Market branch
	var x0 := BW_X.x
	for g in BW_GAPS + [[BW_X.y, BW_X.y]]:
		if g[0] > x0: boxes.append([Vector3((x0 + g[0]) * 0.5, DECK + 0.6, BW_Z - BW_HALF - 0.05), Vector3(g[0] - x0, 1.2, 0.1)])
		x0 = g[1]
	for d in boxes:
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = d[1]
		cs.shape = bx; cs.position = d[0]; body.add_child(cs)

## The main pier's runtime rail colliders (main.gd _box) would wall off the boardwalk crossing: shorten each thin
## rail box that spans the crossing into two pieces, leaving a gap the width of the boardwalk.
static func cut_main_rails(main: Node3D) -> void:
	var z0 := BW_Z - BW_HALF; var z1 := BW_Z + BW_HALF
	for b in main.get_children():
		if not (b is StaticBody3D) or b.get_child_count() != 1: continue
		var cs := b.get_child(0) as CollisionShape3D
		if cs == null or not (cs.shape is BoxShape3D): continue
		var bs := (cs.shape as BoxShape3D).size
		var c := (b as Node3D).global_position + cs.position
		if bs.x > 0.3 or bs.z < 4.0 or absf(absf(c.x) - 1.42) > 0.1: continue
		var lo := c.z - bs.z * 0.5; var hi := c.z + bs.z * 0.5
		if hi <= z0 or lo >= z1: continue
		cs.disabled = true
		for seg in [[lo, z0], [z1, hi]]:
			if seg[1] - seg[0] < 0.05: continue
			var n := CollisionShape3D.new(); var nb := BoxShape3D.new(); nb.size = Vector3(bs.x, bs.y, seg[1] - seg[0])
			n.shape = nb; b.add_child(n)
			n.global_position = Vector3(c.x, c.y, (seg[0] + seg[1]) * 0.5)
		b.set_meta("boardwalk_cut", true)

# ------------------------------------------------------------ v4.1 Pier Library folded into the Main/Market pier
static func fold_library(main: Node3D) -> void:
	var lp := main.get_node_or_null("LibraryPier") as Node3D
	if lp == null: return
	var lib := lp.get_node_or_null("PierLibrary") as Node3D
	# the separate Library pier is dropped (five piers, not six): its deck, posts and colliders go
	for c in lp.get_children():
		if c == lib: continue
		if c is CollisionObject3D:
			(c as CollisionObject3D).collision_layer = 0; (c as CollisionObject3D).process_mode = Node.PROCESS_MODE_DISABLED
		if c is Node3D: (c as Node3D).visible = false
	lp.set_meta("folded_into", "Main/Market pier")
	# sand bank under the Market branch's east end, the stilts running down into it
	var sand := MeshInstance3D.new(); sand.name = "LibrarySand"
	var sp := SphereMesh.new(); sp.radius = 1.0; sp.height = 2.0; sp.radial_segments = 20; sp.rings = 8; sand.mesh = sp
	var sm := StandardMaterial3D.new(); sm.albedo_color = SAND_COLOR; sm.roughness = 1.0
	sand.material_override = sm; sand.scale = Vector3(7.0, 1.2, 5.0); sand.position = SANDBANK
	sand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.add_child(sand)
	build_shore(main, sm)
	if lib:   # v3's placeholder shelf is replaced by the crab-scale library (GHPierLibrary, reveal on approach)
		lib.name = "PierLibrary_v3"; lib.queue_free()
	var pl := GHPierLibrary.new(); pl.name = "PierLibrary"; main.add_child(pl)
	pl.global_position = Vector3(LIBRARY.x, 0.0, LIBRARY.z)
	pl.floor_y = SAND_UNDER
	pl.build(main.get_node_or_null("Player") as Node3D)
	pl.set_meta("on", "sand under the Market pier")
	# Sirena's buoy ~30 m off the Main pier's seaward end; the gulls' Library-deck spots move to the Market branch
	var buoy := main.get_meta("layout_buoy", null) as Node3D
	if buoy:
		var d := BUOY4 - buoy.global_position
		buoy.global_position = BUOY4
		var gm := main.get_node_or_null("GullManager")
		if gm:
			for s in gm.get("spots"):
				var sid := String(s.id)
				if sid.begins_with("buoy_"): s.pos = [s.pos[0] + d.x, s.pos[1], s.pos[2] + d.z]
				elif sid.begins_with("lib_deck_"): s.pos = [3.0 + float(sid.right(1)) * 2.8, 0.0, 6.0]
	main.set_meta("library_pos", LIBRARY)

## Sand spit (one strip mesh: flat walking top + sloping shoulders down under the water, which gives the natural
## shoreline) and the same triangles as a trimesh collider on the world layer (layer 1, like the town ground).
static func build_shore(main: Node3D, mat: Material) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := []
	for i in SHORE.size():
		var p: Array = SHORE[i]
		var c := Vector3(p[0], p[1], p[2])
		var a: Array = SHORE[maxi(i - 1, 0)]; var b: Array = SHORE[mini(i + 1, SHORE.size() - 1)]
		var dir := Vector3(b[0] - a[0], 0, b[2] - a[2]).normalized()
		var side := Vector3(-dir.z, 0, dir.x)
		var hw: float = p[3]
		var deep := -2.3
		rows.append([c - side * (hw + SHORE_FEATHER) + Vector3(0, deep - c.y, 0), c - side * hw, c - side * hw * 0.4 + Vector3(0, 0.02, 0),
			c + side * hw * 0.4 + Vector3(0, 0.02, 0), c + side * hw, c + side * (hw + SHORE_FEATHER) + Vector3(0, deep - c.y, 0)])
	var faces := PackedVector3Array()
	for i in rows.size() - 1:
		var r0: Array = rows[i]; var r1: Array = rows[i + 1]
		for k in 5:
			for v in [r0[k], r1[k], r0[k + 1], r0[k + 1], r1[k], r1[k + 1]]:
				faces.append(v)
	# rounded cap at the beach end is buried in the existing shore; cap the pier end with a slope
	var last: Array = rows[rows.size() - 1]
	var tip := Vector3(SHORE[SHORE.size() - 1][0] - 2.0, -2.3, SHORE[SHORE.size() - 1][2] - 0.6)
	for k in 5:
		for v in [last[k], tip, last[k + 1]]: faces.append(v)
	for v in faces: st.add_vertex(v)
	st.generate_normals()
	var mi := MeshInstance3D.new(); mi.name = "LibraryShore"; mi.mesh = st.commit(); mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.add_child(mi)
	var body := StaticBody3D.new(); body.name = "LibraryShoreCollider"
	var cs := CollisionShape3D.new(); var sh := ConcavePolygonShape3D.new()
	var both := PackedVector3Array()
	for i in range(0, faces.size(), 3):   # double-sided so winding never matters
		both.append(faces[i]); both.append(faces[i + 1]); both.append(faces[i + 2])
		both.append(faces[i]); both.append(faces[i + 2]); both.append(faces[i + 1])
	sh.set_faces(both); cs.shape = sh; body.add_child(cs); main.add_child(body)

# ------------------------------------------------------------ pier raise + lower sea (CEC 16 Oct)
## Ops' Market branch (MarketPier: deck, piles, booths, colliders all children) is offset up at runtime, and a short
## plank ramp joins it to the main pier deck (y 0) at the junction (x 1.39). The main pier stays: its booth, the
## Watcher, the boardwalk crossing and the town join keep their heights.
static func raise_market(main: Node3D) -> void:
	var mp := main.get_node_or_null("MarketPier") as Node3D
	if mp == null or mp.has_meta("raised"): return
	mp.position.y += MARKET_RAISE
	mp.set_meta("raised", MARKET_RAISE)
	var harbour := main.get_node_or_null("Harbour")
	var deck := harbour.get_node_or_null("GH_PierDeck") as MeshInstance3D if harbour else null
	var mat: Material = null
	if deck: mat = deck.material_override if deck.material_override else deck.get_active_material(0)
	var x0 := 1.42; var x1 := 3.0; var run := x1 - x0
	var ang := atan2(MARKET_RAISE, run)
	var ramp := MeshInstance3D.new(); ramp.name = "MarketRamp"; var bm := BoxMesh.new()
	bm.size = Vector3(sqrt(run * run + MARKET_RAISE * MARKET_RAISE), 0.06, 6.4); ramp.mesh = bm; ramp.material_override = mat
	ramp.position = Vector3((x0 + x1) * 0.5, MARKET_RAISE * 0.5 + 0.03, 6.0); ramp.rotation.z = ang
	main.add_child(ramp)
	var body := StaticBody3D.new(); body.name = "MarketRampCollider"; main.add_child(body)
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(bm.size.x, 0.1, 6.4); cs.shape = bx
	cs.position = ramp.position - Vector3(0, 0.02, 0); cs.rotation.z = ang; body.add_child(cs)

## The sea a little lower everywhere; things that float ride down with it.
static func lower_water(main: Node3D) -> void:
	if main.has_meta("water_dropped"): return
	main.set_meta("water_dropped", WATER_DROP)
	for nm in ["Water", "SeaRing"]:
		var n := main.get_node_or_null(nm) as Node3D
		if n: n.position.y -= WATER_DROP
	var harbour := main.get_node_or_null("Harbour")
	if harbour:
		for n in harbour.get_children():
			var s := String(n.name)
			if n is Node3D and (s.begins_with("GH_Galleon") or s == "GH_SerpentEmblem" or s.begins_with("GH_PF_Sloop") or s == "GH_PF_Buoy"):
				(n as Node3D).position.y -= WATER_DROP
	var ship := main.get_node_or_null(SHIP_PATH) as Node3D
	if ship: ship.position.y -= WATER_DROP
	var wc = main.get("whale")
	if wc:
		var band = wc.get("band")
		if band is Dictionary and band.has("water_y"): band["water_y"] = float(band["water_y"]) - WATER_DROP
	var buoy := main.get_meta("layout_buoy", null) as Node3D
	if buoy: buoy.position.y -= WATER_DROP

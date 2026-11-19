class_name GHCarnivalPier
extends Node3D
## CEC 23 Oct (t218u): "a Ferris Wheel on one of the piers ... it goes up on the pier in the 3rd Act, after more
## tourists come through. More carnival type little buildings ... for some newly unlocked locations".
## Pier: the MIDDLE pier (GHLayoutV4 P4, x -12, z -0.6..-26), the one pier with no canon job: not the Main/Market
## pier (booth, Watcher, Market stalls, Pier Library underneath), not the Building pier (pirate ship, Train Depot
## planks), not the visible-only Cave / Far-side piers; Sirena's buoy is off the Main pier's end.
## ACT 3 ONLY: hidden + colliders on layer 0 until the story act is 3 (Globals.act >= 3 or demo world.act3; there is
## no separate tourist flag yet, so "after the tourists" = Act 3). Layer only, runtime, no world GLB / layer edits.
##  * Ferris wheel (c. 1893 style): iron A-frame, 12 iron spokes, double rim, 8 wooden gondolas kept upright, warm
##    bulbs on the rim; slow turn (ROT_SPEED). Stands on its own stilt platform past the pier's seaward end.
##  * ticket booth, 2 game stalls, 2 tents on stilt platforms OUTSIDE the pier rails (deck walk untouched), fronts to
##    the deck. Each carries a LOCKED placeholder door + an entry Marker3D "carnival_slot_N" on the deck (no area, no
##    verb, no dialogue). Slots: reference/CARNIVAL_SLOTS.md (Inspira fills them).
## Phone-light: primitives, no shadows, bulbs in 2 MultiMeshes, one OmniLight (dark only). Inked by GHCrosshatch's overlay.
## Off: GH_CARNIVAL=0.
const PIER_X := -12.0
const PIER_Z := Vector2(-0.6, -26.0)     # landward, seaward end
const RAIL := 1.45                       # rail colliders at PIER_X +- RAIL (GHLayoutV4.build_pier)
const DECK_Y := 0.0
const WHEEL_C := Vector3(-12.0, 6.6, -30.6)
const WHEEL_R := 5.4
const SPOKES := 12
const GONDOLAS := 8
const ROT_SPEED := 0.06                  # rad/s: one turn in ~105 s
const MESH_CAP := 160
const VIS_RANGE := 140.0
## [slot id, kind, side (-1 west / +1 east), z centre, size along z]
const BUILDINGS := [
	["carnival_slot_1", "ticket_booth", 1.0, -4.2, 1.6],
	["carnival_slot_2", "game_stall", -1.0, -8.6, 3.0],
	["carnival_slot_3", "game_stall", 1.0, -12.4, 3.0],
	["carnival_slot_4", "tent", -1.0, -17.6, 3.6],
	["carnival_slot_5", "tent", 1.0, -21.6, 3.6],
]
const IRON := Color("#2e3236"); const WOOD := Color("#4a3b2e"); const WOOD_DARK := Color("#3a2f26")
const CANVAS_A := Color("#6b3f3a"); const CANVAS_B := Color("#8a8272"); const PAINT := Color("#3f4f52")
const BRASS := Color("#7a6538"); const BULB := Color("#ffcf7a")

var world: Node3D
var wheel: Node3D
var gondolas: Array = []
var slots: Array = []           # [{id, kind, marker(Marker3D), door(Vector3), locked}]
var body: StaticBody3D
var light: OmniLight3D
var bulb_mat: StandardMaterial3D
var meshes := 0
var angle := 0.0
var active := false
var footprints: Array = []      # AABBs of everything solid (for tests: none on the deck walk)
var _mats := {}
var _bulbs_wheel: Array = []
var _bulbs_stall: Array = []
var _posts: Array = []         # stilt posts: one MultiMesh

static func enabled() -> bool: return OS.get_environment("GH_CARNIVAL") != "0"

## CEC 19 Nov: the ride is the Pier 4 wheel. This MiddlePier node stays attached.
## It stays hidden unless GH_MIDDLE_FERRIS=1. The file and the node are not removed.
static func middle_wheel_on() -> bool:
	return OS.get_environment("GH_MIDDLE_FERRIS") == "1"

static func attach(w: Node3D) -> GHCarnivalPier:
	var m: Node3D = w.main
	if m.has_node("CarnivalPier"): return m.get_node("CarnivalPier")
	var c := GHCarnivalPier.new(); c.name = "CarnivalPier"; c.world = w
	m.add_child(c)
	c._build()
	c._refresh(true)
	return c

func act_now() -> int:
	if world and bool(world.get("act3")): return 3
	var g: Node = get_tree().root.get_node_or_null("Globals") if is_inside_tree() else null
	return int(g.get("act")) if g and g.get("act") != null else 1

func _process(dt: float) -> void:
	_refresh()
	if not active: return
	angle = fposmod(angle + ROT_SPEED * dt, TAU)
	_pose()

func _refresh(force := false) -> void:
	var on := act_now() >= 3 and middle_wheel_on()
	if on == active and not force: return
	active = on
	visible = on
	body.collision_layer = 1 if on else 0
	var dark := _period() == "dark"
	light.visible = on and dark
	bulb_mat.emission_energy_multiplier = 4.0 if dark else 0.7

func _period() -> String:
	var dn = world.main.get("day_night") if world else null
	return String(dn.period) if dn and dn.get("period") != null else "noon"

func set_period(p: String) -> void:
	light.visible = active and p == "dark"
	bulb_mat.emission_energy_multiplier = 4.0 if p == "dark" else 0.7

# ---------------------------------------------------------------- helpers
func _mat(c: Color) -> StandardMaterial3D:
	if _mats.has(c): return _mats[c]
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.9
	_mats[c] = m
	return m

func _mi(parent: Node3D, mesh: Mesh, c: Color, xf: Transform3D, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = _mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = VIS_RANGE
	if world and world.main.has_meta("crosshatch"): mi.material_overlay = world.main.get_meta("crosshatch")[0]
	if nm != "": mi.name = nm
	parent.add_child(mi); mi.transform = xf
	meshes += 1
	return mi

func _box(parent: Node3D, s: Vector3, c: Color, p: Vector3, yaw := 0.0, nm := "") -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = s
	return _mi(parent, b, c, Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), p), nm)

func _cyl(parent: Node3D, rt: float, rb: float, h: float, c: Color, xf: Transform3D, seg := 8) -> MeshInstance3D:
	var m := CylinderMesh.new(); m.top_radius = rt; m.bottom_radius = rb; m.height = h; m.radial_segments = seg; m.rings = 1
	return _mi(parent, m, c, xf)

## thin beam from a to b (box along its length)
func _beam(parent: Node3D, a: Vector3, b: Vector3, t: float, c: Color) -> MeshInstance3D:
	var d := b - a
	var up := d.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var fwd := side.cross(up)
	var bs := Basis(side * t, up * d.length(), fwd * t)
	var bm := BoxMesh.new(); bm.size = Vector3.ONE
	return _mi(parent, bm, c, Transform3D(bs, (a + b) * 0.5))

func _solid(p: Vector3, s: Vector3) -> void:
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = s
	cs.shape = bx; cs.position = p; body.add_child(cs)
	footprints.append(AABB(p - s * 0.5, s))

## stilt platform beside / beyond the pier (not walkable: no floor collider; buildings sit on it)
func _platform(x0: float, x1: float, z0: float, z1: float) -> void:
	var c := Vector3((x0 + x1) * 0.5, DECK_Y - 0.12, (z0 + z1) * 0.5)
	_box(self, Vector3(absf(x1 - x0), 0.24, absf(z1 - z0)), WOOD_DARK, c)
	var xs := [minf(x0, x1) + 0.25, maxf(x0, x1) - 0.25]
	var z := minf(z0, z1) + 0.25
	while z <= maxf(z0, z1) - 0.2:
		for x: float in xs: _posts.append(Transform3D(Basis(), Vector3(x, DECK_Y - 1.4, z)))
		z += 3.0

# ---------------------------------------------------------------- build
func _build() -> void:
	visible = false
	body = StaticBody3D.new(); body.name = "CarnivalColliders"; body.collision_layer = 0; body.collision_mask = 0
	add_child(body)
	bulb_mat = StandardMaterial3D.new(); bulb_mat.albedo_color = BULB; bulb_mat.emission_enabled = true
	bulb_mat.emission = BULB; bulb_mat.emission_energy_multiplier = 0.7; bulb_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side: float in [-1.0, 1.0]:
		var xa := PIER_X + side * (RAIL + 0.15); var xb := PIER_X + side * (RAIL + 3.9)
		_platform(xa, xb, -2.8, -23.6)
	_platform(WHEEL_C.x - 3.6, WHEEL_C.x + 3.6, -27.0, -34.2)
	for b in BUILDINGS: _building(b)
	_wheel()
	_bulb_mm(self, _bulbs_stall, "StallBulbs")
	var pm := CylinderMesh.new(); pm.top_radius = 0.14; pm.bottom_radius = 0.16; pm.height = 2.6; pm.radial_segments = 6; pm.rings = 1
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = pm; mm.instance_count = _posts.size()
	for i in _posts.size(): mm.set_instance_transform(i, _posts[i])
	var pmi := MultiMeshInstance3D.new(); pmi.name = "StiltPosts"; pmi.multimesh = mm; pmi.material_override = _mat(WOOD_DARK)
	pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pmi.visibility_range_end = VIS_RANGE
	if world.main.has_meta("crosshatch"): pmi.material_overlay = world.main.get_meta("crosshatch")[0]
	add_child(pmi); meshes += 1
	light = OmniLight3D.new(); light.name = "WheelGlow"; light.light_color = BULB; light.light_energy = 3.0
	light.omni_range = 14.0; light.shadow_enabled = false; light.visible = false
	add_child(light); light.position = WHEEL_C + Vector3(0, -1.5, 2.0)
	var dn = world.main.get("day_night")
	if dn and dn.has_signal("period_changed"): dn.period_changed.connect(set_period)

func _bulb_mm(parent: Node3D, pts: Array, nm: String) -> MultiMeshInstance3D:
	var sm := SphereMesh.new(); sm.radius = 0.13; sm.height = 0.26; sm.radial_segments = 6; sm.rings = 3
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = sm; mm.instance_count = pts.size()
	for i in pts.size(): mm.set_instance_transform(i, Transform3D(Basis(), pts[i]))
	var mmi := MultiMeshInstance3D.new(); mmi.name = nm; mmi.multimesh = mm; mmi.material_override = bulb_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mmi.visibility_range_end = VIS_RANGE
	mmi.add_to_group("gh_no_hatch")
	parent.add_child(mmi); meshes += 1
	return mmi

func _building(b: Array) -> void:
	var id: String = b[0]; var kind: String = b[1]; var side: float = b[2]; var zc: float = b[3]; var len: float = b[4]
	var front_x := PIER_X + side * (RAIL + 0.35)     # face toward the deck, just outside the rail
	var depth := 2.6 if kind != "ticket_booth" else 1.5
	var cx := front_x + side * depth * 0.5
	var root := Node3D.new(); root.name = id.capitalize().replace(" ", "") + "_" + kind; add_child(root)
	var door_y := DECK_Y + 1.0
	match kind:
		"ticket_booth":
			_box(root, Vector3(depth, 2.2, len), PAINT, Vector3(cx, DECK_Y + 1.1, zc))
			_box(root, Vector3(depth + 0.3, 0.12, len + 0.3), WOOD_DARK, Vector3(cx, DECK_Y + 2.26, zc))
			var roof := PrismMesh.new(); roof.size = Vector3(len + 0.2, 0.7, depth + 0.2)
			_mi(root, roof, CANVAS_A, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(cx, DECK_Y + 2.67, zc)))
			_box(root, Vector3(0.05, 0.5, 0.7), Color("#2a2a26"), Vector3(front_x - side * 0.01, DECK_Y + 1.45, zc + 0.3))   # grille window
			_box(root, Vector3(0.3, 0.06, 0.8), WOOD, Vector3(front_x - side * 0.12, DECK_Y + 1.15, zc + 0.3))            # coin shelf
			_cyl(root, 0.03, 0.03, 1.2, IRON, Transform3D(Basis(), Vector3(cx, DECK_Y + 3.6, zc)), 5)
			_box(root, Vector3(0.02, 0.3, 0.5), CANVAS_A, Vector3(cx, DECK_Y + 4.0, zc + 0.26))                           # pennant
			for i in 5: _bulbs_stall.append(Vector3(front_x - side * 0.1, DECK_Y + 2.15, zc - len * 0.45 + i * len * 0.225))
			_solid(Vector3(cx, DECK_Y + 1.1, zc), Vector3(depth, 2.2, len))
		"game_stall":
			_box(root, Vector3(depth, 2.4, 0.12), WOOD, Vector3(cx, DECK_Y + 1.2, zc - len * 0.5))
			_box(root, Vector3(depth, 2.4, 0.12), WOOD, Vector3(cx, DECK_Y + 1.2, zc + len * 0.5))
			_box(root, Vector3(0.12, 2.4, len), WOOD_DARK, Vector3(cx + side * depth * 0.5, DECK_Y + 1.2, zc))
			_box(root, Vector3(0.5, 1.0, len), PAINT, Vector3(front_x + side * 0.25, DECK_Y + 0.5, zc))                     # counter
			_box(root, Vector3(depth + 0.2, 0.1, len + 0.2), WOOD_DARK, Vector3(cx, DECK_Y + 2.45, zc))
			var n := 6
			for i in n:   # striped awning, tilted down toward the deck
				var zz := zc - len * 0.5 + (i + 0.5) * len / n
				var aw := _box(root, Vector3(1.1, 0.05, len / n), CANVAS_A if i % 2 == 0 else CANVAS_B, Vector3(front_x - side * 0.25, DECK_Y + 2.35, zz))
				aw.rotate_z(side * deg_to_rad(-20))
			for i in 3:   # prize shelves at the back
				_box(root, Vector3(0.4, 0.05, len - 0.4), WOOD, Vector3(cx + side * (depth * 0.5 - 0.25), DECK_Y + 1.0 + i * 0.45, zc))
			for i in 7: _bulbs_stall.append(Vector3(front_x - side * 0.75, DECK_Y + 2.12, zc - len * 0.45 + i * len * 0.15))
			_solid(Vector3(cx + side * 0.25, DECK_Y + 1.2, zc), Vector3(depth - 0.5, 2.4, len))
		"tent":
			var r := minf(len, 3.4) * 0.5
			var tc := Vector3(PIER_X + side * (RAIL + 0.35 + r), DECK_Y, zc)
			cx = tc.x
			_cyl(root, r, r, 2.0, CANVAS_B, Transform3D(Basis(), tc + Vector3(0, 1.0, 0)), 10)
			for i in 10:   # vertical stripes
				if i % 2: continue
				var a := i * TAU / 10.0
				var bm := _box(root, Vector3(0.05, 2.0, r * 0.6), CANVAS_A, tc + Vector3(cos(a) * (r + 0.01), 1.0, sin(a) * (r + 0.01)))
				bm.rotation.y = -a
			_cyl(root, 0.0, r + 0.25, 1.7, CANVAS_A, Transform3D(Basis(), tc + Vector3(0, 2.85, 0)), 10)
			_cyl(root, 0.03, 0.03, 1.0, IRON, Transform3D(Basis(), tc + Vector3(0, 4.2, 0)), 5)
			_box(root, Vector3(0.02, 0.3, 0.55), CANVAS_B, tc + Vector3(0, 4.55, 0.28))
			for i in 8:
				var a := i * TAU / 8.0
				_bulbs_stall.append(tc + Vector3(cos(a) * (r + 0.2), 2.05, sin(a) * (r + 0.2)))
			front_x = tc.x - side * r
			_solid(tc + Vector3(0, 1.0, 0), Vector3(r * 1.6, 2.0, r * 1.6))
	# locked placeholder door on the deck-facing front + entry marker on the deck side of the rail
	var door := _box(root, Vector3(0.08, 1.9, 0.9), WOOD_DARK, Vector3(front_x - side * 0.05, DECK_Y + 0.95, zc + (0.0 if kind != "ticket_booth" else -0.35)), 0.0, "Door_" + id)
	_box(root, Vector3(0.06, 0.12, 0.1), BRASS, door.position + Vector3(-side * 0.05, 0.0, 0.3), 0.0, "Lock_" + id)
	var mk := Marker3D.new(); mk.name = id
	mk.set_meta("slot_id", id); mk.set_meta("kind", kind); mk.set_meta("locked", true)
	mk.set_meta("door", door.position)
	add_child(mk); mk.position = Vector3(PIER_X + side * 1.1, DECK_Y, door.position.z)
	slots.append({"id": id, "kind": kind, "marker": mk, "door": door.position, "locked": true})

func _wheel() -> void:
	var c := WHEEL_C
	# A-frame: two splayed leg pairs either side of the wheel plane, hub axle across
	for dz: float in [-1.0, 1.0]:
		for dx: float in [-1.0, 1.0]:
			_beam(self, Vector3(c.x + dx * 3.2, DECK_Y, c.z + dz * 1.3), Vector3(c.x, c.y, c.z + dz * 0.55), 0.16, IRON)
		_beam(self, Vector3(c.x - 1.6, c.y * 0.5, c.z + dz * 0.92), Vector3(c.x + 1.6, c.y * 0.5, c.z + dz * 0.92), 0.08, IRON)
		_solid(Vector3(c.x - 3.0, DECK_Y + 0.6, c.z + dz * 1.25), Vector3(0.6, 1.2, 0.6))
		_solid(Vector3(c.x + 3.0, DECK_Y + 0.6, c.z + dz * 1.25), Vector3(0.6, 1.2, 0.6))
	_cyl(self, 0.18, 0.18, 1.3, IRON, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c), 8)
	# loading step at the bottom (not walkable, art only)
	_box(self, Vector3(2.0, 0.3, 1.2), WOOD, Vector3(c.x, DECK_Y + 0.15, c.z + 1.9))
	wheel = Node3D.new(); wheel.name = "FerrisWheel"; add_child(wheel); wheel.position = c
	for dz: float in [-0.42, 0.42]:
		for rr: float in [WHEEL_R, WHEEL_R * 0.86]:
			var t := TorusMesh.new(); t.inner_radius = rr - 0.06; t.outer_radius = rr + 0.06; t.rings = 32; t.ring_segments = 4
			_mi(wheel, t, IRON, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, dz)))
		for i in SPOKES:
			var a := i * TAU / SPOKES
			_beam(wheel, Vector3(0, 0, dz * 0.6), Vector3(cos(a), sin(a), 0) * WHEEL_R + Vector3(0, 0, dz), 0.05, IRON)
	for i in SPOKES * 2:   # rim bulbs between the two rims (front face)
		var a := i * TAU / (SPOKES * 2)
		_bulbs_wheel.append(Vector3(cos(a), sin(a), 0) * WHEEL_R * 1.01 + Vector3(0, 0, 0.5))
	_bulb_mm(wheel, _bulbs_wheel, "RimBulbs")
	var gs := Node3D.new(); gs.name = "Gondolas"; add_child(gs); gs.position = c
	for i in GONDOLAS:
		var g := Node3D.new(); g.name = "Gondola_%d" % i; gs.add_child(g)
		_box(g, Vector3(0.9, 0.55, 0.75), WOOD, Vector3(0, -0.95, 0))
		_box(g, Vector3(0.95, 0.08, 0.8), WOOD_DARK, Vector3(0, -0.66, 0))
		var roof := PrismMesh.new(); roof.size = Vector3(1.0, 0.3, 0.85)
		_mi(g, roof, CANVAS_A if i % 2 else PAINT, Transform3D(Basis(), Vector3(0, -0.05, 0)))
		_beam(g, Vector3(-0.4, -0.7, 0), Vector3(-0.05, -0.2, 0), 0.03, IRON)
		_beam(g, Vector3(0.4, -0.7, 0), Vector3(0.05, -0.2, 0), 0.03, IRON)
		gondolas.append(g)
	_pose()

func _pose() -> void:
	wheel.rotation = Vector3(0, 0, angle)
	for i in gondolas.size():
		var a := angle + i * TAU / gondolas.size()
		(gondolas[i] as Node3D).position = Vector3(cos(a), sin(a), 0) * WHEEL_R * 0.93   # hangs from the rim pin, stays upright

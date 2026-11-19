class_name GHGordoEmporium
extends Node3D
## Great Gordo's Sweet Emporium + Flabberghast's back-room lab.
## West yard C1 (x -54..-40, z 26..36), north of Pier 5, west of Warehouse No. 3.
## Primitives-only walkable shell. Arthur dresses the interior; do not import shop_v2_assembled.glb.
## Layout metres and anchor names follow Arthur's interior_v2 STANDS / assemble_shop.py (Godot axes).
## Lab is the back room through the back wall (CEC t375u / t410u): same floor, no stair.
## Inspira: BackWallDoor stays locked as a Marker3D with no unlock code; GordoSpot is required;
## keep the yard clear of Pier 5's TideLineBottle and its walk path.
## Off: GH_GORDO_EMPORIUM=0.

const ORIGIN_WORLD := Vector3(-47.0, 0.0, 26.80)
const YAW_DEG := 0.0
const ROOM_W := 4.2
const ROOM_D := 4.9
const LAB_D := 4.0
const WALL_H := 2.2
const WALL_T := 0.12
const FLOOR_T := 0.12
const DOOR_W := 1.8
const LAB_DOOR_X0 := 1.10
const LAB_DOOR_X1 := 1.90
## East jamb is opened to the inner wall face so a 0.28 m player capsule clears the counter's east end (Arthur's 1.10-1.90 span stays on the LabDoor / BackWallDoor markers).
const LAB_OPEN_X1 := 2.04
const STOOP_D := 0.80
const COUNTER_SIZE := Vector3(3.0, 0.95, 0.45)
const COUNTER_POS := Vector3(-0.1, 0.475, 3.575)  # front z 3.35, back z 3.80, top y 0.95
const COUNTER_FRONT_Z := 3.35
const COUNTER_BACK_Z := 3.80
## CEC 2026-11-19 t380u (Arthur relayed): Gordo stands IN FRONT of the counter, Flabberghast BEHIND it.
## Local uses Arthur's Blender x/y: world = (-47 + x, 0, 26.80 + y); our local +Z = his +Y.
const GORDO_SPOT := Vector3(0.30, 0.0, 2.85)       # world (-46.70, 0, 29.65)
const FLABBERGHAST_SPOT := Vector3(-0.40, 0.0, 4.10)  # world (-47.40, 0, 30.90)
## rotation_degrees.y = 0: Godot -Z faces the shop entrance / south.
const FACE_SOUTH_YAW := 0.0
const CHAR_RADIUS := 0.4
## Player walk lane to the counter, east of Gordo (local x).
const LANE_X0 := 0.75
const LANE_X1 := 1.48

const C1_X := Vector2(-54.0, -40.0)
const C1_Z := Vector2(26.0, 36.0)
## Planned Pier 5 leisure anchor (draft PR #16). Not present on origin/main; keep this shell off it anyway.
const TIDE_LINE_BOTTLE := Vector3(-43.60, 0.0, 5.20)
const TIDE_CLEAR_M := 8.0

const C_SHOP_FLOOR := Color("#6a4a32")
const C_SHOP_WALL := Color("#c4b089")
const C_SHOP_TRIM := Color("#7a6538")
const C_COUNTER := Color("#4a3b2e")
const C_STOOP := Color("#5a4532")
const C_LAB_FLOOR := Color("#3a3530")
const C_LAB_WALL := Color("#6a4038")
const C_LAB_DADO := Color("#4a2e2a")
const C_SIGN := Color("#f3e6c4")
const C_AWNING := Color("#7a3f3a")

var body: StaticBody3D
var room_origin: Node3D
var _mats := {}


static func enabled() -> bool:
	return OS.get_environment("GH_GORDO_EMPORIUM") != "0"


static func apply(main: Node3D) -> Node3D:
	if main == null:
		return null
	var existing := main.get_node_or_null("GordoEmporium") as GHGordoEmporium
	if existing:
		return existing
	if not enabled():
		main.set_meta("gordo_emporium", false)
		return null
	var layer := GHGordoEmporium.new()
	layer.name = "GordoEmporium"
	main.add_child(layer)
	layer._build()
	main.set_meta("gordo_emporium", true)
	return layer


static func attach(world: Node3D) -> Node3D:
	if world == null or world.get("main") == null:
		return null
	return apply(world.main as Node3D)


static func local_to_world(local: Vector3) -> Vector3:
	var b := Basis.from_euler(Vector3(0, deg_to_rad(YAW_DEG), 0))
	return ORIGIN_WORLD + b * local


static func footprint_aabb() -> AABB:
	## Shop + lab + front stoop, including wall thickness, in world space (yaw 0).
	var x0 := ORIGIN_WORLD.x - ROOM_W * 0.5 - WALL_T * 0.5
	var x1 := ORIGIN_WORLD.x + ROOM_W * 0.5 + WALL_T * 0.5
	var z0 := ORIGIN_WORLD.z - STOOP_D
	var z1 := ORIGIN_WORLD.z + ROOM_D + LAB_D + WALL_T * 0.5
	var pos := Vector3(x0, -0.12, z0)
	var size := Vector3(x1 - x0, WALL_H + 0.24, z1 - z0)
	return AABB(pos, size)


static func xz_in_aabb(p: Vector3, aabb: AABB, pad := 0.0) -> bool:
	var g := aabb.grow(pad)
	return p.x >= g.position.x and p.x <= g.position.x + g.size.x \
		and p.z >= g.position.z and p.z <= g.position.z + g.size.z


static func tide_line_bottle_path() -> Array[Vector3]:
	## Walk path to the planned Pier 5 TideLineBottle: east approach, south to the boardwalk, and a 3 m ring.
	var pts: Array[Vector3] = []
	pts.append(TIDE_LINE_BOTTLE)
	pts.append(Vector3(-36.0, 0.0, 5.20))
	pts.append(Vector3(-40.0, 0.0, 5.20))
	pts.append(Vector3(-43.60, 0.0, 0.0))
	pts.append(Vector3(-43.60, 0.0, 8.0))
	pts.append(Vector3(-43.60, 0.0, 12.0))
	for i in 8:
		var a := TAU * float(i) / 8.0
		pts.append(TIDE_LINE_BOTTLE + Vector3(cos(a) * 3.0, 0.0, sin(a) * 3.0))
	return pts


func _build() -> void:
	room_origin = Node3D.new()
	room_origin.name = "Emporium_RoomOrigin"
	add_child(room_origin)
	room_origin.global_position = ORIGIN_WORLD
	room_origin.rotation_degrees = Vector3(0, YAW_DEG, 0)
	body = StaticBody3D.new()
	body.name = "EmporiumBody"
	room_origin.add_child(body)
	_shop()
	_lab()
	_counter()
	_stoop()
	_facade()
	_anchors()
	_lights()


func _shop() -> void:
	var hx := ROOM_W * 0.5
	_solid(Vector3(ROOM_W, FLOOR_T, ROOM_D), Vector3(0, -FLOOR_T * 0.5, ROOM_D * 0.5), C_SHOP_FLOOR, "ShopFloor")
	_solid(Vector3(WALL_T, WALL_H, ROOM_D), Vector3(-hx, WALL_H * 0.5, ROOM_D * 0.5), C_SHOP_WALL, "ShopWestWall")
	_solid(Vector3(WALL_T, WALL_H, ROOM_D), Vector3(hx, WALL_H * 0.5, ROOM_D * 0.5), C_SHOP_WALL, "ShopEastWall")
	# Front wall, door opening x -0.9 .. 0.9 (1.8 m), full wall height, no door mesh.
	var left_w := hx - DOOR_W * 0.5
	_solid(Vector3(left_w, WALL_H, WALL_T), Vector3(-hx + left_w * 0.5, WALL_H * 0.5, 0.0), C_SHOP_WALL, "ShopFrontWest")
	_solid(Vector3(left_w, WALL_H, WALL_T), Vector3(hx - left_w * 0.5, WALL_H * 0.5, 0.0), C_SHOP_WALL, "ShopFrontEast")
	# Back wall, LabDoor opening 1.10-1.90 (eased east to LAB_OPEN_X1).
	var back_left_w := LAB_DOOR_X0 - (-hx)
	_solid(Vector3(back_left_w, WALL_H, WALL_T), Vector3(-hx + back_left_w * 0.5, WALL_H * 0.5, ROOM_D), C_SHOP_WALL, "ShopBackWest")
	var back_right_w := hx - LAB_OPEN_X1
	if back_right_w > 0.04:
		_solid(Vector3(back_right_w, WALL_H, WALL_T), Vector3(LAB_OPEN_X1 + back_right_w * 0.5, WALL_H * 0.5, ROOM_D), C_SHOP_WALL, "ShopBackEast")
	# Gold trim around the front door.
	_mesh_only(Vector3(0.08, WALL_H, 0.08), Vector3(-DOOR_W * 0.5, WALL_H * 0.5, 0.0), C_SHOP_TRIM)
	_mesh_only(Vector3(0.08, WALL_H, 0.08), Vector3(DOOR_W * 0.5, WALL_H * 0.5, 0.0), C_SHOP_TRIM)
	_mesh_only(Vector3(DOOR_W + 0.16, 0.08, 0.08), Vector3(0.0, WALL_H, 0.0), C_SHOP_TRIM)


func _lab() -> void:
	var hx := ROOM_W * 0.5
	var z0 := ROOM_D
	var zc := ROOM_D + LAB_D * 0.5
	_solid(Vector3(ROOM_W, FLOOR_T, LAB_D), Vector3(0, -FLOOR_T * 0.5, zc), C_LAB_FLOOR, "LabFloor")
	_solid(Vector3(WALL_T, WALL_H, LAB_D), Vector3(-hx, WALL_H * 0.5, zc), C_LAB_WALL, "LabWestWall")
	_solid(Vector3(WALL_T, WALL_H, LAB_D), Vector3(hx, WALL_H * 0.5, zc), C_LAB_WALL, "LabEastWall")
	_solid(Vector3(ROOM_W + WALL_T, WALL_H, WALL_T), Vector3(0, WALL_H * 0.5, z0 + LAB_D), C_LAB_WALL, "LabBackWall")
	_mesh_only(Vector3(ROOM_W, 0.9, 0.04), Vector3(0, 0.45, z0 + LAB_D - 0.08), C_LAB_DADO)
	_mesh_only(Vector3(0.04, 0.9, LAB_D), Vector3(-hx + 0.08, 0.45, zc), C_LAB_DADO)
	_mesh_only(Vector3(0.04, 0.9, LAB_D), Vector3(hx - 0.08, 0.45, zc), C_LAB_DADO)


func _counter() -> void:
	_solid(COUNTER_SIZE, COUNTER_POS, C_COUNTER, "Counter")


func _stoop() -> void:
	_solid(Vector3(2.4, FLOOR_T, STOOP_D), Vector3(0, -FLOOR_T * 0.5, -STOOP_D * 0.5), C_STOOP, "Stoop")


func _facade() -> void:
	_mesh_only(Vector3(2.4, 0.06, 0.9), Vector3(0.0, WALL_H + 0.08, -0.35), C_AWNING)
	var sign := Label3D.new()
	sign.name = "EmporiumSign"
	sign.text = "Great Gordo's\nSweet Emporium"
	sign.font_size = 48
	sign.pixel_size = 0.012
	sign.modulate = C_SIGN
	sign.outline_size = 8
	sign.outline_modulate = Color("#2a1c10")
	sign.shaded = false
	room_origin.add_child(sign)
	sign.position = Vector3(0.0, WALL_H + 0.45, -0.08)
	sign.rotation_degrees = Vector3(0, 180, 0)  # faces the boardwalk / south / -Z


func _anchors() -> void:
	var shop := Node3D.new()
	shop.name = "Gordo_Anchors"
	room_origin.add_child(shop)
	var gordo: Marker3D = _marker(shop, "GordoSpot", GORDO_SPOT, {"required": true})
	gordo.rotation_degrees.y = FACE_SOUTH_YAW  # faces the shop entrance / south / -Z
	var flab: Marker3D = _marker(shop, "FlabberghastSpot", FLABBERGHAST_SPOT)
	flab.rotation_degrees.y = FACE_SOUTH_YAW
	_marker(shop, "Counter", Vector3(-0.1, 0.95, 3.575))
	# Inspira lab-door puzzle: only these two get markers (no code). CounterBell sits on the
	# front-east counter strip, clear of Gordo's reach (x -0.5..0.4) and the register at x -1.32.
	# GordoSlate sits on the back wall, west of Posters, at eye height.
	_marker(shop, "CounterBell", Vector3(0.85, 0.95, 3.42))
	_marker(shop, "GordoSlate", Vector3(-1.40, 1.55, 4.85))
	_marker(shop, "JarCabinet", Vector3(1.91, 0.0, 3.95))
	_marker(shop, "LabDoor", Vector3((LAB_DOOR_X0 + LAB_DOOR_X1) * 0.5, 0.0, ROOM_D))
	var back := _marker(shop, "BackWallDoor", Vector3((LAB_DOOR_X0 + LAB_DOOR_X1) * 0.5, 0.0, ROOM_D), {"locked": true})
	back.set_meta("unlock_code", false)
	_marker(shop, "Cart", Vector3(-1.6, 0.0, 2.5))
	_marker(shop, "Chalkboard", Vector3(-0.8, 0.0, 1.95))
	_marker(shop, "SideCounter", Vector3(1.78, 0.0, 1.75))
	_marker(shop, "HangingLantern", Vector3(0.0, 2.05, 0.20))
	_marker(shop, "Posters", Vector3(-0.5, 1.50, 4.85))
	var lab := Node3D.new()
	lab.name = "Lab_Anchors"
	room_origin.add_child(lab)
	_marker(lab, "CopperCauldrons", Vector3(-1.20, 0.0, 6.40))
	_marker(lab, "MarbleTable", Vector3(0.30, 0.0, 7.40))
	_marker(lab, "TaffyPuller", Vector3(1.20, 0.0, 6.20))
	_marker(lab, "BrickWalls", Vector3(0.0, 1.10, ROOM_D + LAB_D))
	_marker(lab, "FlabberghastLab", Vector3(-0.40, 0.0, 6.40))
	_marker(lab, "HangingLantern", Vector3(0.0, 2.00, 6.90), {"lab": true})
	_marker(lab, "Posters", Vector3(-1.40, 1.50, ROOM_D + LAB_D - 0.06), {"lab": true})


func _lights() -> void:
	var shop_l := OmniLight3D.new()
	shop_l.name = "ShopLight"
	shop_l.light_color = Color("#ffd9a0")
	shop_l.light_energy = 1.4
	shop_l.omni_range = 8.0
	shop_l.shadow_enabled = false
	room_origin.add_child(shop_l)
	shop_l.position = Vector3(0.0, 2.0, 2.2)
	var lab_l := OmniLight3D.new()
	lab_l.name = "LabLight"
	lab_l.light_color = Color("#e8c080")
	lab_l.light_energy = 1.1
	lab_l.omni_range = 7.0
	lab_l.shadow_enabled = false
	room_origin.add_child(lab_l)
	lab_l.position = Vector3(0.0, 2.0, 6.9)


func _marker(parent: Node3D, nm: String, local: Vector3, extra: Dictionary = {}) -> Marker3D:
	var m := Marker3D.new()
	m.name = nm
	parent.add_child(m)
	m.position = local
	for k in extra:
		m.set_meta(str(k), extra[k])
	return m


func _mat(c: Color) -> StandardMaterial3D:
	if _mats.has(c):
		return _mats[c]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.92
	m.disable_fog = true
	_mats[c] = m
	return m


func _mesh_only(size: Vector3, pos: Vector3, c: Color) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room_origin.add_child(mi)
	mi.position = pos
	return mi


func _solid(size: Vector3, pos: Vector3, c: Color, nm: String) -> void:
	var mi := _mesh_only(size, pos, c)
	mi.name = nm
	var cs := CollisionShape3D.new()
	cs.name = nm + "Col"
	var bx := BoxShape3D.new()
	bx.size = size
	cs.shape = bx
	body.add_child(cs)
	cs.position = pos

class_name GHPierBooth
extends Node3D
## Pier 1 telephone booth, walk-in (CEC 16 Oct). Replaces the solid GH_TelephoneBooth mesh (hidden, kept in the
## scene) with a primitive booth on the same footprint: 1.2 x 1.2 m floor, 2.6 m clear headroom (the Watcher is
## 1.905 m and fits upright; a 1.8 m person has 0.7 m to spare). Door on the pier side (+x), hinged on its -z edge,
## swings out 100 deg in DOOR_S. Walls + door collide; the door collider rides the hinge.
## Signals for Cornelius: door_opened / door_closed (start of the swing; play the creak + latch).

signal door_opened
signal door_closed

const W := 1.2                # inner footprint (x and z)
const H := 2.6                # clear headroom
const DOOR_W := 1.0
const DOOR_H := 2.15
const DOOR_S := 0.55
const OPEN_DEG := 100.0     # outward, toward the pier
const RED := Color("#6e2a22")      # period palette: oxblood paint, bone glazing bars, brass
const BONE := Color("#e8dcc0")
const DARK := Color("#16120f")
const BRASS := Color("#b08a4a")
const GLASS := Color("#9fb3a8")

var shaker: Node3D            # ring shake target (whole booth)
var hinge: Node3D
var door_body: StaticBody3D
var is_open := false
var _tw: Tween

static func build(main: Node3D, original: MeshInstance3D) -> GHPierBooth:
	var b := GHPierBooth.new(); b.name = "PierBooth"
	var ab := original.global_transform * original.get_aabb()
	main.add_child(b)
	b.global_position = Vector3(ab.get_center().x, ab.position.y, ab.get_center().z)
	original.visible = false
	for n in main.get_children():   # the solid booth's auto box collider would wall up the doorway
		if n is StaticBody3D and (n as Node3D).global_position.distance_to(ab.get_center()) < 0.1:
			for c in n.get_children():
				if c is CollisionShape3D: (c as CollisionShape3D).disabled = true
	b._make()
	return b

## World points: just outside the door, and the standing spot inside.
func front_point() -> Vector3: return to_global(Vector3(W * 0.5 + 0.75, 0, 0))
func inside_point() -> Vector3: return to_global(Vector3(-0.08, 0, 0))
func headroom() -> float: return H

func _mat(c: Color, glass := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.8
	if glass:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color.a = 0.28; m.roughness = 0.1
	return m

func _box(parent: Node3D, nm: String, size: Vector3, pos: Vector3, c: Color, collide := false, glass := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.name = nm
	var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm
	mi.material_override = _mat(c, glass); mi.position = pos
	parent.add_child(mi)
	if collide:
		var sb := StaticBody3D.new(); sb.name = nm + "_Col"
		var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = size; cs.shape = sh
		sb.add_child(cs); sb.position = pos; parent.add_child(sb)
	return mi

## A panel with a solid kick plate, glazing and a header (walls + door share it).
func _panel(parent: Node3D, nm: String, w: float, h: float, along_z: bool, at: Vector3) -> void:
	var t := 0.05
	var sz := func(a: float, y: float) -> Vector3: return Vector3(t, y, a) if along_z else Vector3(a, y, t)
	_box(parent, nm + "_Kick", sz.call(w, 0.9), at + Vector3(0, 0.45, 0), RED)
	_box(parent, nm + "_Glass", sz.call(w - 0.1, h - 1.25), at + Vector3(0, 0.9 + (h - 1.25) * 0.5, 0), GLASS, false, true)
	_box(parent, nm + "_Head", sz.call(w, 0.35), at + Vector3(0, h - 0.175, 0), RED)
	for i in 3:   # bone glazing bars
		var y := 0.9 + (h - 1.25) * (i + 1) / 4.0
		_box(parent, nm + "_Bar%d" % i, (Vector3(0.07, 0.03, w - 0.1) if along_z else Vector3(w - 0.1, 0.03, 0.07)), at + Vector3(0, y, 0), BONE)
	for s in [-1.0, 1.0]:
		var o := Vector3(0, 0, s * (w * 0.5 - 0.03)) if along_z else Vector3(s * (w * 0.5 - 0.03), 0, 0)
		_box(parent, nm + "_Stile%d" % int(s + 1), sz.call(0.06, h), at + o + Vector3(0, h * 0.5, 0), RED)
	var col := StaticBody3D.new(); col.name = nm + "_Col"
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = sz.call(w, h); cs.shape = sh
	col.add_child(cs); col.position = at + Vector3(0, h * 0.5, 0); parent.add_child(col)
	if nm == "Door": door_body = col

func _make() -> void:
	shaker = Node3D.new(); shaker.name = "Shake"; add_child(shaker)
	var hw := W * 0.5
	_box(shaker, "Floor", Vector3(W + 0.1, 0.06, W + 0.1), Vector3(0, 0.03, 0), DARK)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_box(shaker, "Post", Vector3(0.1, H + 0.1, 0.1), Vector3(x * hw, (H + 0.1) * 0.5, z * hw), RED)
	_box(shaker, "Roof", Vector3(W + 0.25, 0.12, W + 0.25), Vector3(0, H + 0.16, 0), RED)
	_box(shaker, "RoofCap", Vector3(W * 0.6, 0.1, W * 0.6), Vector3(0, H + 0.27, 0), RED)
	_panel(shaker, "Back", W - 0.1, H, true, Vector3(-hw, 0, 0))
	_panel(shaker, "SideL", W - 0.1, H, false, Vector3(0, 0, -hw))
	_panel(shaker, "SideR", W - 0.1, H, false, Vector3(0, 0, hw))
	_box(shaker, "Lintel", Vector3(0.06, H - DOOR_H, W - 0.1), Vector3(hw, DOOR_H + (H - DOOR_H) * 0.5, 0), RED)
	for f in [1.0, -1.0]:   # TELEPHONE sign on the front + back headers
		var l := Label3D.new(); l.text = "TELEPHONE"; l.font_size = 40; l.pixel_size = 0.004
		l.modulate = BONE; l.outline_modulate = DARK; l.outline_size = 6
		l.position = Vector3(f * (hw + 0.07), DOOR_H + 0.22, 0); l.rotation_degrees = Vector3(0, 90.0 * f, 0)
		shaker.add_child(l)
	# the instrument: black box, brass bell cups, receiver in its cradle, on the back wall at shoulder height
	_box(shaker, "Phone", Vector3(0.12, 0.3, 0.22), Vector3(-hw + 0.1, 1.45, 0), DARK)
	_box(shaker, "Receiver", Vector3(0.06, 0.06, 0.24), Vector3(-hw + 0.18, 1.62, 0), DARK)
	_box(shaker, "BellCup", Vector3(0.05, 0.07, 0.16), Vector3(-hw + 0.17, 1.4, 0), BRASS)
	_box(shaker, "Shelf", Vector3(0.25, 0.03, 0.4), Vector3(-hw + 0.15, 1.15, 0), RED)
	var lamp := OmniLight3D.new(); lamp.name = "BoothLamp"; lamp.light_color = Color("#ffd99a")
	lamp.light_energy = 0.6; lamp.omni_range = 1.8; lamp.shadow_enabled = false
	lamp.position = Vector3(0, H - 0.15, 0); shaker.add_child(lamp)
	hinge = Node3D.new(); hinge.name = "DoorHinge"; hinge.position = Vector3(hw + 0.02, 0, -DOOR_W * 0.5)
	shaker.add_child(hinge)
	_panel(hinge, "Door", DOOR_W, DOOR_H, true, Vector3(0, 0, DOOR_W * 0.5))
	_box(hinge, "Handle", Vector3(0.05, 0.12, 0.04), Vector3(0.05, 1.05, DOOR_W - 0.1), BRASS)

func set_open(on: bool, instant := false) -> void:
	if on == is_open and not instant: return
	is_open = on
	if _tw: _tw.kill()
	var target := OPEN_DEG if on else 0.0
	if instant or not is_inside_tree():
		hinge.rotation_degrees.y = target
	else:
		_tw = create_tween().set_trans(Tween.TRANS_BACK if on else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tw.tween_property(hinge, "rotation_degrees:y", target, DOOR_S)
	(door_opened if on else door_closed).emit()

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _walk(world: Node, p: Vector3, limit := 6.0) -> void:
	world.walk_to(p)
	var t := 0.0
	while world.get("target") != Vector3.INF and t < limit:
		await get_tree().process_frame; t += get_process_delta_time()
	world.target = Vector3.INF

## Step in: door swings open, walk in, door shuts behind.
func enter(world: Node) -> void:
	await _walk(world, front_point())
	set_open(true); await _wait(DOOR_S)
	await _walk(world, inside_point(), 4.0)
	var p: Node3D = world.get("player")
	if p and p.global_position.distance_to(inside_point()) > 0.5: p.global_position = inside_point()   # never stuck in the jamb
	set_open(false); await _wait(DOOR_S)

func leave(world: Node) -> void:
	set_open(true); await _wait(DOOR_S)
	await _walk(world, front_point(), 4.0)
	set_open(false)

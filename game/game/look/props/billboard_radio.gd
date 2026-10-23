class_name GHBillboardRadio
extends Node3D
## CEC 22 Oct: two art-only props, layered onto the build (no colliders, no hotspots, no landscape edits).
##  * MEAT Clown Products billboard at the west edge of town (weathered 1840-1920 bill; small print "0451" =
##    the MEAT Clown Radio Hour; an "8" chalked on the clown's eye). Face is gh_no_hatch so it stays readable.
##  * Vane's "Marconi-Vane Aetherphone, Mk. III" shortwave set: brass cabinet, valves, 4-digit frequency drum,
##    A/B band lever, aerial, brass maker's plate (readable parts gh_no_hatch). It rests on Watcher's
##    prop_dressing "radio_crate" (0.6 m, at (17.4, 36.0) by the red stilt shack, typewriter/oil lamp at x18.9),
##    so it carries no crate of its own; turned to face the town with the dial angled toward the typewriter side.
## Interaction / channels belong to Inspira (P2.163-168); nothing here is clickable. Off: GH_BILLBOARD_RADIO=0.
const DIR := "res://game/look/props/"
const BILLBOARD_POS := Vector3(-50.0, 0.0, 31.0)   # west of the bait sheds / quay net racks, off the Quay Street path
const BILLBOARD_YAW := deg_to_rad(18.0)            # turned a little toward the town / harbour view
const BOARD := Vector2(6.0, 3.0)
const RADIO_POS := Vector3(17.4, 0.0, 36.0)        # on Watcher's radio_crate (GHPropDressing PROPS.radio_crate)
const RADIO_YAW := deg_to_rad(-30.0)              # front toward town (-z), angled toward the typewriter/lamp (+x)
const CRATE_H := 0.6                              # radio_crate target height in GHPropDressing
const BRASS := Color("#8a7048")
const WOOD := Color("#4a3a2c")
var billboard: Node3D
var radio: Node3D

static func enabled() -> bool: return OS.get_environment("GH_BILLBOARD_RADIO") != "0"

static func attach(w: Node3D) -> GHBillboardRadio:
	var m: Node3D = w.main
	if m.has_node("BillboardRadio"): return m.get_node("BillboardRadio")
	var n := GHBillboardRadio.new(); n.name = "BillboardRadio"; m.add_child(n)
	n._build(w)
	return n

static func remove(w: Node3D) -> void:
	var m: Node3D = w.main
	if m.has_node("BillboardRadio"):
		var n := m.get_node("BillboardRadio"); m.remove_child(n); n.free()

func _ground(w: Node3D, p: Vector3) -> float:
	# the built land only (skip roofs / ledges / other props above it)
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 30.0, p.z), Vector3(p.x, -10.0, p.z))
	var ex: Array[RID] = []
	for i in 12:
		q.exclude = ex
		var h := w.get_world_3d().direct_space_state.intersect_ray(q)
		if h.is_empty(): return 0.0
		if String(h.collider.name) in ["GH_COL_Land", "GH_COL_QuayStreet", "GH_COL_Plaza"]: return h.position.y
		ex.append(h.rid)
	return 0.0

## Murk material (prop_murk.gdshader): scene-fog colour fade + slight desaturation; all props share the list so
## _process can follow day_night's fog colour. strength 0 = the pre-fix look (previews only).
var murk_mats: Array[ShaderMaterial] = []
var murk_strength := 1.0
func _mat(c: Color, metal := 0.0, rough := 0.9, tex: String = "") -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(DIR + "prop_murk.gdshader")
	m.set_shader_parameter("tint", c); m.set_shader_parameter("metal", metal); m.set_shader_parameter("rough", rough)
	m.set_shader_parameter("use_tex", tex != "")
	if tex != "": m.set_shader_parameter("albedo_tex", load(DIR + tex)); m.set_shader_parameter("triplanar", tex == "wood_weathered.png")
	murk_mats.append(m); return m

func _fog_color() -> Color:
	var env: Environment = null
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam and cam.environment: env = cam.environment
	elif is_inside_tree() and get_world_3d() and get_world_3d().environment: env = get_world_3d().environment
	if env and env.fog_enabled: return env.fog_light_color
	return Color(0.62, 0.63, 0.66)

var haze_mats: Array[ShaderMaterial] = []
var face_mats: Array[ShaderMaterial] = []
var murk_v1 := false   # previews only: the 23 Oct v1 settings, for the v1-vs-v2 sheet
const V1 := {"desat": 0.25, "density": 0.05, "near_clear": 4.0, "max_murk": 0.7, "rim": 0.22}
func set_murk(k: float, v1 := false) -> void:
	murk_strength = k; murk_v1 = v1
	for m in murk_mats:
		m.set_shader_parameter("strength", k)
		for key in V1:
			if key == "rim" and m in face_mats: continue
			if v1: m.set_shader_parameter(key, V1[key])
			elif m.has_meta("v2_" + key): m.set_shader_parameter(key, m.get_meta("v2_" + key))
			else: m.set_shader_parameter(key, RenderingServer.shader_get_parameter_default(m.shader.get_rid(), key))
	for m in haze_mats: m.set_shader_parameter("strength", 0.0 if v1 else k)

func _process(_d: float) -> void:
	var c := _fog_color()
	var night := 1.0 - smoothstep(0.22, 0.45, c.get_luminance())
	# night: murk toward a lifted fog tone (moonlit haze) so the pale bill tones down without darkening the frame
	var mc := c if murk_v1 else c.lerp(Color(c.r * 2.4, c.g * 2.4, c.b * 2.4), night)
	for m in murk_mats: m.set_shader_parameter("murk_color", mc)
	for m in face_mats: m.set_shader_parameter("night_dim", 0.0 if murk_v1 else night)
	for m in haze_mats: m.set_shader_parameter("murk_color", mc)

func _box(par: Node3D, nm: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = size; mi.mesh = bm
	mi.material_override = mat; mi.position = pos; mi.name = nm; par.add_child(mi); return mi

func _cyl(par: Node3D, nm: String, r: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = h
	cm.radial_segments = 12; cm.rings = 1; mi.mesh = cm; mi.material_override = mat; mi.position = pos; mi.rotation = rot
	mi.name = nm; par.add_child(mi); return mi

## Readable face: unshaded-ish textured quad, no hatch, sits just proud of its backing.
func _face(par: Node3D, nm: String, tex: String, size: Vector2, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = size; mi.mesh = qm
	var m := _mat(Color(1, 1, 1), 0.0, 1.0, tex)
	m.set_shader_parameter("rim", 0.0)   # flat card: no fringe term, distance murk only
	m.set_meta("v2_rim", 0.0)
	mi.material_override = m; mi.position = pos; mi.name = nm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.add_to_group("gh_no_hatch")
	par.add_child(mi); return mi

func _build(w: Node3D) -> void:
	_billboard(w); _radio(w)

func _billboard(w: Node3D) -> void:
	billboard = Node3D.new(); billboard.name = "MeatClownBillboard"; add_child(billboard)
	billboard.position = BILLBOARD_POS + Vector3(0, _ground(w, BILLBOARD_POS), 0); billboard.rotation.y = BILLBOARD_YAW
	var wood := _mat(Color(1, 1, 1), 0.0, 1.0, "wood_weathered.png")
	var lift := 1.6
	for x in [-2.3, 2.3]:
		_box(billboard, "Post", Vector3(0.22, lift + BOARD.y + 0.2, 0.22), Vector3(x, (lift + BOARD.y + 0.2) * 0.5, 0.12), wood)
		var brace := _box(billboard, "Brace", Vector3(0.12, 2.0, 0.12), Vector3(x, 0.8, 0.75), wood); brace.rotation.x = deg_to_rad(-38)
	_box(billboard, "Backing", Vector3(BOARD.x + 0.3, BOARD.y + 0.3, 0.1), Vector3(0, lift + BOARD.y * 0.5, 0), wood)
	_box(billboard, "Cap", Vector3(BOARD.x + 0.6, 0.12, 0.35), Vector3(0, lift + BOARD.y + 0.2, -0.05), wood)
	var f := _face(billboard, "BillboardFace", "billboard_meat_clown.png", BOARD, Vector3(0, lift + BOARD.y * 0.5, -0.06))
	f.rotation.y = PI   # quad front faces +z; turn it to face the town (-z side of the board)
	face_mats.append(f.material_override)
	# v2: soft murk halo over the board silhouette (softens the ink_v6 outline against the sky)
	var card := BOARD + Vector2(1.2, 1.0)
	var hz := MeshInstance3D.new(); var hq := QuadMesh.new(); hq.size = card; hz.mesh = hq; hz.name = "EdgeHaze"
	var hm := ShaderMaterial.new(); hm.shader = load(DIR + "edge_haze.gdshader")
	hm.set_shader_parameter("inner", Vector2((BOARD.x + 0.6) / card.x, (BOARD.y + 0.45) / card.y))
	hz.material_override = hm; haze_mats.append(hm); hz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hz.position = Vector3(0, lift + BOARD.y * 0.5 + 0.08, -0.3); hz.rotation.y = PI; hz.add_to_group("gh_no_hatch")
	billboard.add_child(hz)

func _radio(w: Node3D) -> void:
	var first := murk_mats.size()
	radio = Node3D.new(); radio.name = "Aetherphone"; add_child(radio)
	radio.position = RADIO_POS + Vector3(0, _ground(w, RADIO_POS) + CRATE_H, 0); radio.rotation.y = RADIO_YAW + PI
	var brass := _mat(BRASS, 0.75, 0.45)
	var dark := _mat(WOOD, 0.0, 0.8)
	var top := 0.0   # sits on Watcher's crate (no crate of its own)
	_box(radio, "Cabinet", Vector3(0.62, 0.42, 0.34), Vector3(0, top + 0.21, 0), dark)
	_box(radio, "BrassPanel", Vector3(0.58, 0.36, 0.02), Vector3(0, top + 0.21, 0.175), brass)
	# readable parts (front is +z, the whole set is turned to face the town)
	_face(radio, "MakerPlate", "plate_aetherphone.png", Vector2(0.4, 0.1), Vector3(0, top + 0.33, 0.187))
	_face(radio, "FrequencyDial", "dial_frequency.png", Vector2(0.24, 0.12), Vector3(-0.1, top + 0.19, 0.187))
	_face(radio, "BandSwitch", "band_switch.png", Vector2(0.1, 0.1), Vector3(0.17, top + 0.19, 0.187))
	var lever := _box(radio, "BandLever", Vector3(0.014, 0.06, 0.014), Vector3(0.155, top + 0.21, 0.2), brass)
	lever.rotation.z = deg_to_rad(28)   # thrown to A
	_cyl(radio, "TuningKnob", 0.035, 0.03, Vector3(-0.1, top + 0.08, 0.195), brass, Vector3(PI / 2, 0, 0))
	_cyl(radio, "VolumeKnob", 0.025, 0.03, Vector3(0.17, top + 0.08, 0.195), brass, Vector3(PI / 2, 0, 0))
	# valves on top: smoky glass, faint warm filaments (low chroma; the lighthouse lamp stays the warm focal point)
	var glass := StandardMaterial3D.new(); glass.albedo_color = Color(0.55, 0.55, 0.5, 0.45)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; glass.emission_enabled = true
	glass.emission = Color("#6b5a3e"); glass.emission_energy_multiplier = 0.35; glass.roughness = 0.2
	for i in 3:
		var x := -0.18 + i * 0.12
		_cyl(radio, "ValveBase%d" % i, 0.03, 0.03, Vector3(x, top + 0.435, -0.04), brass)
		_cyl(radio, "Valve%d" % i, 0.024, 0.11, Vector3(x, top + 0.505, -0.04), glass)
	# aerial: brass mast + cross spreader + coil
	_cyl(radio, "AerialMast", 0.008, 1.1, Vector3(0.22, top + 0.97, -0.08), brass)
	_cyl(radio, "AerialSpreader", 0.006, 0.42, Vector3(0.22, top + 1.45, -0.08), brass, Vector3(0, 0, PI / 2))
	_cyl(radio, "AerialCoil", 0.03, 0.08, Vector3(0.22, top + 0.48, -0.08), _mat(Color("#6e4a2c"), 0.6, 0.5))
	for i in range(first, murk_mats.size()):   # alley set, seen close: same murk, a touch less desaturation
		murk_mats[i].set_shader_parameter("desat", 0.12); murk_mats[i].set_shader_parameter("near_clear", 2.5)
		murk_mats[i].set_meta("v2_desat", 0.12); murk_mats[i].set_meta("v2_near_clear", 2.5)

func report() -> Dictionary:
	return {"billboard": billboard.global_position if billboard else null, "radio": radio.global_position if radio else null,
		"no_hatch": get_tree().get_nodes_in_group("gh_no_hatch").filter(func(n): return is_ancestor_of(n)).size()}

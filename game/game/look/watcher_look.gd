class_name GHWatcherLook
extends RefCounted
## Watcher v2 look (CEC, 16 Oct 2026): grey knit beanie, white pupil-less eyes, gaunt grey face, grey temples,
## ribbed turtleneck, long grey overcoat (flap pockets are in the coat mesh), dark trousers, dark boots,
## inked grey comic shading. The Tripo body is the 47-bone coat rig (root, 22 body bones, 24 hem bones).
## Height: scaled so crown (beanie top) to soles = exactly 1.905 m (6'3"). Tint/desat stay as they are
## (coat A colour is a separate change). apply() also hangs the runtime coat simulation on the hem.

const SHADER := preload("res://game/look/watcher_ink.gdshader")
const COAT := preload("res://game/look/watcher_coat_physics.gd")
const HEIGHT_M := 1.905
# material name keyword -> [tint, desat, contrast, rib, rib_vertical, use original texture]
const LOOK := {
	"BeanieKnit": [Color(0.50, 0.50, 0.50), 1.0, 1.0, 0.22, true, false],
	"CoatWool": [Color(0.56, 0.56, 0.55), 1.0, 1.0, 0.0, false, false],
	"CoatButton": [Color(0.42, 0.42, 0.41), 1.0, 1.0, 0.0, false, false],
	"InnerKnit": [Color(0.40, 0.40, 0.41), 1.0, 1.0, 0.30, false, false],
	"male_casualsuit01": [Color(0.30, 0.30, 0.32), 1.0, 1.1, 0.0, false, true],
	"shoes03": [Color(0.20, 0.20, 0.20), 1.0, 1.0, 0.0, false, true],
	"short02": [Color(0.92, 0.92, 0.92), 1.0, 0.8, 0.0, false, true],
	"WatcherTripoMat": [Color(0.66, 0.67, 0.69), 1.0, 0.9, 0.0, false, true],   # Tripo single-atlas body (v3 mesh, coat A; v4 weld re-fit)
	"Human.body": [Color(0.95, 0.95, 0.95), 1.0, 0.5, 0.0, false, true]   # CEC 16 Oct: paler grey skin, no stubble (blurred mip + lifted darks), creases kept
}

## Native crown-to-sole span of watcher-game.glb; watcher-tripo.glb is fitted to the same span (mesh AABB: y -0.0281 .. 1.9255).
const NATIVE_SPAN := 1.9255 + 0.0281
const NATIVE_SOLE := -0.0281

## Tripo mesh variant of the ink shader, drawn in the transparent pass AFTER the full-screen ink_v6 quad
## (render_priority -128 reads the opaque depth): ink_v6's depth-crease lines fire all over the dense ~15k-tri
## Tripo cloth and turn the coat into black scribble. His own toon bands + hatch and the canvas ink's luminance
## lines (outline) still ink him. Built once from the same shader source, so the two never drift.
const OVER_INK := true    # CEC 24 Oct: clean solid Tripo look (matches *_grey_clean previews); drawn after the ink pass
static var _over: Shader
static func _over_shader() -> Shader:
	if _over == null:
		_over = Shader.new()
		_over.code = SHADER.code.replace("render_mode ", "render_mode depth_draw_always, ").replace("\tROUGHNESS = 1.0;", "\tROUGHNESS = 1.0;\n\tALPHA = 1.0;")
	return _over

static func apply(watcher: Node3D) -> void:
	var model := watcher.get_node_or_null("Model") as Node3D
	if model == null: return
	var s := HEIGHT_M / NATIVE_SPAN
	model.scale = Vector3.ONE * s
	model.position.y = -NATIVE_SOLE * s          # soles exactly on the boards
	_restyle(model)
	_attach_coat(model)
	watcher.set_meta("look_v2", true)

static func _attach_coat(model: Node3D) -> void:
	var skel := model.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null or skel.find_bone("coat_0_0") < 0 or skel.get_node_or_null("CoatPhysics") != null:
		return
	var p := COAT.new()
	p.name = "CoatPhysics"
	p.process_priority = 100
	skel.add_child(p)

static func _restyle(n: Node) -> void:
	for c in n.get_children(): _restyle(c)
	var mi := n as MeshInstance3D
	if mi == null or mi.mesh == null or not mi.visible: return
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i)
		var nm := String(m.resource_name) if m else ""
		for k in LOOK:
			if nm.contains(k):
				var d: Array = LOOK[k]
				var sm := ShaderMaterial.new()
				sm.shader = SHADER
				sm.resource_name = "v2_" + nm
				sm.set_shader_parameter("tint", d[0])
				sm.set_shader_parameter("desat", d[1])
				sm.set_shader_parameter("contrast", d[2])
				sm.set_shader_parameter("rib", d[3])
				sm.set_shader_parameter("rib_vertical", d[4])
				if k == "WatcherTripoMat":
					if OVER_INK: sm.shader = _over_shader(); sm.render_priority = 1
					# v4 look (mesh re-fit welded, no open seams): fog-bone coat keeps a little colour (desat 0.3), no blurred
					# mip, local-average speck floor clears baked crease flecks, smooth wrap light + camera-facing normals
					# (Tripo winding/normals are mixed), softened self-shadow and hatch so folds stay grey, not black.
					sm.set_shader_parameter("floor_l", 0.14)
					sm.set_shader_parameter("hatch", 0.0)   # CEC 24 Oct clean look: no hatching
					sm.set_shader_parameter("band_mid", 0.74)
					sm.set_shader_parameter("band_dark", 0.5)
					sm.set_shader_parameter("soft", 1.0)
					sm.set_shader_parameter("two_sided_normal", true)
					sm.set_shader_parameter("self_shadow", 0.6)
					sm.set_shader_parameter("speck_floor", 0.8)
				if k == "Human.body":
					sm.set_shader_parameter("floor_l", 0.72)
					sm.set_shader_parameter("skin_lod", 3.0)
				if d[5] and m is BaseMaterial3D and (m as BaseMaterial3D).albedo_texture:
					sm.set_shader_parameter("tex", (m as BaseMaterial3D).albedo_texture)
					sm.set_shader_parameter("use_tex", true)
				mi.set_surface_override_material(i, sm)
				break
		if nm.contains("eyelash"):
			var lm := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
			lm.albedo_color = Color(0.4, 0.4, 0.4); mi.set_surface_override_material(i, lm)
		if nm.contains("eyebrow"):   # grey brows
			var bm := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
			bm.albedo_color = Color(0.62, 0.62, 0.62); mi.set_surface_override_material(i, bm)

static func height_of(watcher: Node3D) -> float:
	var model := watcher.get_node_or_null("Model") as Node3D
	return NATIVE_SPAN * model.scale.y if model else 0.0

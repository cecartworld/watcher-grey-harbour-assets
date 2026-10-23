class_name GHWatcherLook
extends RefCounted
## Watcher v2 look (CEC, 16 Oct 2026): grey knit beanie, white pupil-less eyes, gaunt grey face, grey temples,
## ribbed turtleneck, long grey overcoat (flap pockets are in the coat mesh), dark trousers, dark boots,
## inked grey comic shading. Runtime only: the 53-bone rig, Kimodo walk and GLB are untouched.
## Height: scaled so crown (beanie top) to soles = exactly 1.905 m (6'3").

const SHADER := preload("res://game/look/watcher_ink.gdshader")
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
	"WatcherTripoMat": [Color(0.74, 0.74, 0.76), 0.6, 1.0, 0.0, false, true],   # Tripo v3 single-atlas body (harbour-finish-watcher-tripo)
	"Human.body": [Color(0.95, 0.95, 0.95), 1.0, 0.5, 0.0, false, true]   # CEC 16 Oct: paler grey skin, no stubble (blurred mip + lifted darks), creases kept
}

## Native crown-to-sole span of watcher-game.glb (mesh AABB: y -0.0281 .. 1.9255).
const NATIVE_SPAN := 1.9255 + 0.0281
const NATIVE_SOLE := -0.0281

static func apply(watcher: Node3D) -> void:
	var model := watcher.get_node_or_null("Model") as Node3D
	if model == null: return
	var s := HEIGHT_M / NATIVE_SPAN
	model.scale = Vector3.ONE * s
	model.position.y = -NATIVE_SOLE * s          # soles exactly on the boards
	_restyle(model)
	watcher.set_meta("look_v2", true)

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
				if k == "WatcherTripoMat":   # Tripo atlas has baked dark creases: lift + soften so ink_v6 dark-hatching doesn't speckle the coat
					sm.set_shader_parameter("floor_l", 0.42)
					sm.set_shader_parameter("skin_lod", 1.5)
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

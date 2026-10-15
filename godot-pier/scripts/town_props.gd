extends Node3D
## (1 Oct 2026: stalls and a lantern moved off the v4 townsfolk routes; v5: stalls, barrels, crates and a cart moved off
## the v5 routes and meeting spots, assets/townsfolk_v5/routes_v5.json, onto the parapet side of the quay)
## Period dressing for the v3 town from Kenney's CC0 kits (assets/kenney/, see SOURCES.md): market stalls with
## canvas awnings, barrels and crates on the quay, hand carts, two extra lantern posts and a tall ship moored out
## in the fog. Every prop gets the muted Kenney shader (shaders/kenney_muted.gdshader) and, if it is something
## you could walk into, a simple box collider from its bounds. ~6k triangles in total, no shadows from the small
## stuff, so it stays cheap on mobile.

const FT := "res://assets/kenney/fantasy-town/"
const PI_ := "res://assets/kenney/pirate/"
const MUTED := preload("res://shaders/kenney_muted.gdshader")

# [scene, position (Godot), yaw degrees, scale (Vector3), collide]
var PROPS := [
	# market stalls on the plaza and the quay
	[FT + "stall-red.glb", Vector3(3.4, 0, 27.9), -90.0, Vector3(2.1, 2.0, 2.1), true],
	[FT + "stall-green.glb", Vector3(3.4, 0, 30.9), -90.0, Vector3(2.1, 2.0, 2.1), true],
	[FT + "stall-red.glb", Vector3(10.7, 0, 20.3), 0.0, Vector3(2.1, 2.0, 2.1), true],
	# barrels and crates along the quay edge and by the tavern
	[PI_ + "barrel.glb", Vector3(-11.0, 0, 18.15), 0.0, Vector3(0.46, 0.7, 0.46), true],
	[PI_ + "barrel.glb", Vector3(-10.4, 0, 18.25), 40.0, Vector3(0.46, 0.7, 0.46), true],
	[PI_ + "barrel.glb", Vector3(-10.75, 0, 18.75), 75.0, Vector3(0.46, 0.7, 0.46), true],
	[PI_ + "crate.glb", Vector3(-15.9, 0, 18.15), 12.0, Vector3(0.62, 0.62, 0.62), true],
	[PI_ + "crate.glb", Vector3(-15.8, 0.48, 18.15), 30.0, Vector3(0.55, 0.55, 0.55), false],
	[PI_ + "crate-bottles.glb", Vector3(-15.0, 0, 18.2), -15.0, Vector3(0.6, 0.6, 0.6), true],
	[PI_ + "barrel.glb", Vector3(8.3, 0, 18.2), 10.0, Vector3(0.46, 0.7, 0.46), true],
	[PI_ + "barrel.glb", Vector3(8.8, 0, 18.5), 60.0, Vector3(0.46, 0.7, 0.46), true],
	[PI_ + "crate.glb", Vector3(13.4, 0, 20.3), -8.0, Vector3(0.62, 0.62, 0.62), true],
	[PI_ + "crate-bottles.glb", Vector3(7.6, 0, 19.7), 20.0, Vector3(0.6, 0.6, 0.6), true],
	[PI_ + "barrel.glb", Vector3(-20.0, 0, 24.3), 0.0, Vector3(0.46, 0.7, 0.46), true],
	[PI_ + "crate.glb", Vector3(-21.0, 0, 24.0), 25.0, Vector3(0.62, 0.62, 0.62), true],
	[PI_ + "crate.glb", Vector3(5.8, 0, 32.4), 5.0, Vector3(0.6, 0.6, 0.6), true],
	# hand carts
	[FT + "cart.glb", Vector3(-9.0, 0, 18.5), 85.0, Vector3(1.5, 1.5, 1.5), true],
	[FT + "cart-high.glb", Vector3(12.6, 0, 23.2), -20.0, Vector3(1.5, 1.5, 1.5), true],
	# two more lantern posts (glow only, no extra light: the street lamps carry the lighting)
	[FT + "lantern.glb", Vector3(-4.4, 0, 33.4), 0.0, Vector3(1.9, 1.9, 1.9), true],
	[FT + "lantern.glb", Vector3(-26.0, 0, 18.6), 0.0, Vector3(1.9, 1.9, 1.9), true],
	# a tall ship riding at anchor out in the fog, west of the pier
	[PI_ + "ship-large.glb", Vector3(-44.0, -2.3, -14.0), 65.0, Vector3(2.6, 2.6, 2.6), false],
]

var _tris := 0


func _ready() -> void:
	for p in PROPS:
		_place(p[0], p[1], p[2], p[3], p[4])
	print("[town_props] %d props, %d tris" % [PROPS.size(), _tris])


func _place(path: String, pos: Vector3, yaw: float, scl: Vector3, collide: bool) -> void:
	var ps := load(path) as PackedScene
	if ps == null:
		push_warning("town_props: missing " + path)
		return
	var inst := ps.instantiate() as Node3D
	add_child(inst)
	inst.position = pos
	inst.rotation.y = deg_to_rad(yaw)
	inst.scale = scl
	var is_lantern := path.ends_with("lantern.glb")
	var is_ship := path.ends_with("ship-large.glb")
	var aabb := AABB()
	var first := true
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if not is_ship else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if not is_ship:
			mi.visibility_range_end = 60.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var m := ShaderMaterial.new()
			m.shader = MUTED
			if src and src.albedo_texture:
				m.set_shader_parameter("albedo_tex", src.albedo_texture)
			if is_ship:
				m.set_shader_parameter("desat", 0.55)
				m.set_shader_parameter("darken", 0.6)
			mi.set_surface_override_material(i, m)
			_tris += mi.mesh.surface_get_array_len(i) / 3 if mi.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_INDEX == 0 else mi.mesh.surface_get_array_index_len(i) / 3
		var ab: AABB = mi.global_transform * mi.get_aabb()
		aabb = ab if first else aabb.merge(ab)
		first = false
	if is_lantern:
		var glow := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.16, 0.22, 0.16)
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(1.0, 0.6, 0.25)
		gm.emission_enabled = true
		gm.emission = Color(1.0, 0.5, 0.15)
		gm.emission_energy_multiplier = 3.0
		bm.material = gm
		glow.mesh = bm
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(glow)
		glow.global_position = Vector3(pos.x, aabb.end.y - 0.32, pos.z)
	if collide and not first:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(maxf(aabb.size.x * 0.85, 0.2), aabb.size.y, maxf(aabb.size.z * 0.85, 0.2))
		cs.shape = box
		body.add_child(cs)
		add_child(body)
		body.global_position = aabb.get_center()

## Applies the Grey Harbour cel look at runtime via surface material overrides.
## Source GLBs are never modified. Palette from world-expansion-v6/AESTHETIC_REFERENCE.md.
class_name GHCel
extends RefCounted

const TOON := preload("res://shaders/toon.gdshader")
const HULL := preload("res://shaders/outline_hull.gdshader")

# First keyword match wins.
const PALETTE := [
	[["signtext", "_text", "emblem"], Color("#1b1a1f"), 0.0],
	[["glow", "bulb", "lamproom", "lanternpost"], Color("#e9b46a"), 0.6],
	[["sail"], Color("#c3c0b8"), 0.0],
	[["lhband"], Color("#7e3b36"), 0.0],
	[["lhtower", "lhgallery", "lhcap"], Color("#b9b6b0"), 0.0],
	[["roof", "turret"], Color("#3d3843"), 0.0],
	[["grass", "moss", "leaves", "vine"], Color("#5b6152"), 0.0],
	[["land", "shingle", "seabed", "berm", "sand", "lunchspot"], Color("#7d7486"), 0.0],
	[["seawall", "retainingwall", "cliff", "boulder", "stack", "spire", "headland", "stone", "plinth", "flag", "sett", "stair", "waterstep", "trough", "anchor"], Color("#6c6e77"), 0.0],
	[["bureau", "booth_box", "telephonebooth"], Color("#6f6a5e"), 0.0],
	[["rope", "rigging", "net", "wire", "strap", "sack"], Color("#77706a"), 0.0],
	[["buoy"], Color("#8a4a3e"), 0.0],
]
const WOOD := Color("#4d4349")
const DEFAULT := Color("#77777e")

static func color_for(n: String) -> Array:
	n = n.to_lower()
	for e in PALETTE:
		for k in e[0]:
			if n.contains(k): return [e[1], e[2]]
	return [WOOD if _woody(n) else DEFAULT, 0.0]

static func _woody(n: String) -> bool:
	for k in ["deck", "pier", "board", "walk", "post", "pile", "plank", "bent", "bench", "crate", "barrel", "drift", "tree", "limb", "twig", "root", "hull", "mast", "yard", "boat", "sloop", "shed", "front", "side", "body", "wall", "door", "rail", "porch", "stall", "frame", "gangway", "sign", "pole", "fallen", "bowsprit", "stern", "canopy", "bollard", "fire"]:
		if n.contains(k): return true
	return false

static var _cache := {}

static func toon(c: Color, emission := 0.0, tex: Texture2D = null) -> ShaderMaterial:
	var key := "%s|%s|%s" % [c.to_html(), emission, tex]
	if _cache.has(key): return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = TOON
	m.set_shader_parameter("albedo", c)
	m.set_shader_parameter("emission", emission)
	if tex: m.set_shader_parameter("albedo_tex", tex)
	_cache[key] = m
	return m

static func hull(width := 0.012) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = HULL
	m.set_shader_parameter("width", width)
	return m

## Landscape: palette by mesh name, no hull (the post pass inks it). Shared materials = few batches.
static func apply_world(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var p := color_for(String(mi.name))
		var mat := toon(p[0], p[1])
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, mat)

## Hero objects: keep their own albedo (if any) + inverted-hull ink.
static func apply_hero(root: Node, fallback: Color, outline := 0.012) -> void:
	var meshes: Array = root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D: meshes.append(root)
	for mi: MeshInstance3D in meshes:
		for i in mi.mesh.get_surface_count():
			var src := mi.get_active_material(i)
			var c := fallback
			var tex: Texture2D = null
			if src is BaseMaterial3D:
				tex = src.albedo_texture
				if src.albedo_color != Color.WHITE or tex: c = src.albedo_color
			var m := toon(c, 0.0, tex).duplicate()
			m.next_pass = hull(outline)
			mi.set_surface_override_material(i, m)

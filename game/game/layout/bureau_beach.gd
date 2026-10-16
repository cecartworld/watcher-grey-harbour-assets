class_name GHBureauBeach
extends RefCounted
## CEC 16 Oct, Bureau of Sand dressing (runtime only; Ops' castle GLB untouched):
##  1. Light sand apron under / around the Bureau (game/look/bureau_beach.gdshader), snapped to the ground by ray.
##     Why it was black: the town ground there sits in the low moon's long shadows (dead tree + sea stack) and the
##     toon ground bands it to its darkest step; the castle's own plinth is fine. The apron ignores shadows.
##  2. The lunch table (BUREAU_LunchSpot) as light brown wood (game/look/bureau_lunch.gdshader, override by script).
##  3. Eight small pale seashells (primitives) scattered by the Bureau and the table, varied size / yaw.
##  4. One shell hides a crab's rolled note: Look / Pick up / Use / Open -> note + Journal "bureau_shell_note".

const SHELL_NOTE_ID := "bureau_shell_note"
## PLACEHOLDER - CEC to approve.
const NOTE_TEXT := "PLACEHOLDER (CEC to approve)\n\"To whoever lifts this shell: the Bureau of Sand does not count sand. It counts the people the sand forgets. Form 9-T is not a receipt, it is a lien. Ask the Head Clerk where the Tuesday grains go, and who signs for the tide.\nEat this after reading.\n- N.\n(P.S. I did not eat it. Paper is not lunch.)\""
const NOTE_LOOK := "A tiny paper scroll, rolled tight and tied with a thread of kelp. Crab handwriting: very small, very sideways."
const SHELL_LOOK := "A pale scallop shell, a little too neatly placed. Something white peeks out from under its lip."
const SHELL_PLAIN_LOOK := "Seashells, pale as old bone, scattered round the Bureau like dropped office supplies."
## castle-local (x, z, size, yaw deg, kind); the lunch spot is at ~(0.8, 0.87), the castle half-width is 1.12
const SHELLS := [
	[0.55, 0.95, 0.045, 20.0, 0], [0.98, 0.78, 0.035, 110.0, 1], [1.05, 1.08, 0.05, 250.0, 0],
	[0.30, 1.20, 0.03, 75.0, 1], [-0.55, 1.15, 0.04, 330.0, 0], [-1.25, 0.40, 0.055, 160.0, 1],
	[1.30, -0.35, 0.04, 200.0, 0], [0.70, 1.30, 0.06, 40.0, 0],   # last one: the note shell
]
const NOTE_SHELL := 7
const SAND := Color(0.66, 0.61, 0.52)      # light warm beach sand (Watcher palette, a pass lighter than the castle)
const WOOD := Color(0.66, 0.49, 0.32)      # light brown table wood
const PALE := [Color("#e8dcc8"), Color("#d9c7b4"), Color("#efe4d6"), Color("#cdbfae")]

static func apply(bureau: Node3D) -> void:
	if bureau == null or bureau.has_node("BureauBeach"): return
	var root := Node3D.new(); root.name = "BureauBeach"; bureau.add_child(root)
	_apron(bureau, root)
	table_wood(bureau)
	_shells(bureau, root)

static func _ground_y(bureau: Node3D, p: Vector3, fallback: float) -> float:
	var space := bureau.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 3.0)
	q.collision_mask = 1
	var ex := []
	var main := bureau.get_parent()
	for n in ["Player", "BureauCollider"]:
		var c = main.get_node_or_null(n) if main else null
		if c is CollisionObject3D: ex.append(c.get_rid())
	q.exclude = ex
	var h := space.intersect_ray(q)
	return h.position.y if not h.is_empty() else fallback

static func _apron(bureau: Node3D, root: Node3D) -> void:
	var c := bureau.global_position
	var R := 2.6; var N := 18
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base_y := c.y - 0.06
	var ys := []
	for j in N + 1:
		var row := []
		for i in N + 1:
			var p := c + Vector3(lerpf(-R, R, float(i) / N), 0, lerpf(-R, R, float(j) / N))
			row.append(_ground_y(bureau, p, base_y) + 0.015)
		ys.append(row)
	for j in N:
		for i in N:
			var q := []
			for d in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				q.append(Vector3(lerpf(-R, R, float(i + d[0]) / N), ys[j + d[1]][i + d[0]], lerpf(-R, R, float(j + d[1]) / N)) + Vector3(c.x, 0, c.z))
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_normal(Vector3.UP); st.add_vertex(q[k])
	var mi := MeshInstance3D.new(); mi.name = "SandApron"; mi.mesh = st.commit()
	var sm := ShaderMaterial.new(); sm.shader = preload("res://game/look/bureau_beach.gdshader")
	sm.set_shader_parameter("grain", GHWorldV2._noise_tex(0.08, 256))
	sm.set_shader_parameter("sand", SAND); sm.set_shader_parameter("centre", c); sm.set_shader_parameter("radius", R)
	mi.material_override = sm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	mi.global_transform = Transform3D.IDENTITY   # vertices are world-space

static func table_wood(bureau: Node3D) -> ShaderMaterial:
	var castle: Node3D = bureau.get("_castle")
	var spot := castle.find_child("BUREAU_LunchSpot", true, false) as MeshInstance3D if castle else null
	if spot == null: return null
	var cur := spot.get_surface_override_material(0)
	if cur is ShaderMaterial and cur.resource_name == "BureauLunchWood": return cur
	var sm := ShaderMaterial.new(); sm.resource_name = "BureauLunchWood"
	sm.shader = preload("res://game/look/bureau_lunch.gdshader")
	sm.set_shader_parameter("grain", GHWorldV2._noise_tex(0.2, 128)); sm.set_shader_parameter("wood", WOOD)
	spot.set_surface_override_material(0, sm)
	return sm

static func _shell_mesh(kind: int, s: float) -> Mesh:
	if kind == 0:   # scallop: flattened half sphere
		var m := SphereMesh.new(); m.radius = s * 0.5; m.height = s * 0.35; m.radial_segments = 10; m.rings = 4; m.is_hemisphere = true
		return m
	var c := CylinderMesh.new(); c.top_radius = 0.0; c.bottom_radius = s * 0.28; c.height = s; c.radial_segments = 8; c.rings = 1   # whelk
	return c

static func _shells(bureau: Node3D, root: Node3D) -> void:
	var sc := bureau.global_transform.basis.get_scale().x
	for i in SHELLS.size():
		var d: Array = SHELLS[i]
		var lp := Vector3(d[0], 0, d[1])
		var wp := bureau.global_transform * lp
		var s: float = float(d[2]) * sc / 0.754 * 1.5
		var n := Node3D.new(); n.name = "Shell_%d" % i if i != NOTE_SHELL else "Shell_Note"
		root.add_child(n)
		n.global_position = Vector3(wp.x, _ground_y(bureau, wp, bureau.global_position.y) + 0.02, wp.z)   # sits on the apron
		n.global_rotation_degrees = Vector3(0 if d[4] == 0 else 80, float(d[3]), 0)
		var mi := MeshInstance3D.new(); mi.mesh = _shell_mesh(int(d[4]), s)
		var m := StandardMaterial3D.new(); m.albedo_color = PALE[i % PALE.size()]; m.roughness = 0.9
		m.emission_enabled = true; m.emission = PALE[i % PALE.size()] * 0.18
		mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if d[4] == 1: mi.position = Vector3(0, s * 0.5, 0)
		n.add_child(mi)
		if i == NOTE_SHELL:
			var note := MeshInstance3D.new(); note.name = "Note"
			var cy := CylinderMesh.new(); cy.top_radius = s * 0.07; cy.bottom_radius = s * 0.07; cy.height = s * 0.6; cy.radial_segments = 6
			note.mesh = cy
			var nm := StandardMaterial3D.new(); nm.albedo_color = Color("#f2ead8"); nm.emission_enabled = true; nm.emission = Color("#f2ead8") * 0.3
			note.material_override = nm; note.rotation_degrees = Vector3(0, 0, 90); note.position = Vector3(s * 0.35, s * 0.05, 0)
			n.add_child(note)
			var hs := GHHotspot.new()
			hs.setup("Seashell", Vector3(0, 0.05, 0), Vector3(0.18, 0.12, 0.18), SHELL_LOOK, "", false)
			hs.name = "Hook_ShellNote"; hs.reachable = true
			hs.collision_mask = 0; hs.monitoring = false
			hs.set_meta("npc_id", SHELL_NOTE_ID); hs.set_meta("npc_kind", "shell_note"); hs.set_meta("talkable", false)
			n.add_child(hs)
			hs.walk_to = n.global_position + Vector3(0, 0, 0.6)
	var plain := GHHotspot.new()
	plain.setup("Seashells", Vector3.ZERO, Vector3(0.5, 0.15, 0.5), SHELL_PLAIN_LOOK, "", true)
	plain.name = "Hook_Seashells"; plain.collision_mask = 0; plain.monitoring = false
	root.get_node("Shell_1").add_child(plain)

## Pick up / Use / Open the note shell: lift it, show the note, ink the Journal. Pure-ish (tests call it).
static func reveal(shell: Node3D) -> Dictionary:
	var note := shell.get_node_or_null("Note") as Node3D
	if note:
		note.rotation_degrees = Vector3(0, 0, 90); note.position = Vector3(0.05, 0.01, 0.0); note.scale = Vector3.ONE * 1.6
	shell.set_meta("found", true)
	var added := GHJournal.trigger("find:" + SHELL_NOTE_ID)
	return {"text": NOTE_TEXT, "journal": added}

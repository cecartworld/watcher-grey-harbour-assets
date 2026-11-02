class_name GHDorcasCounter
extends Node3D
## P2.240 (CEC approved v38) + P2.51: Miss Dorcas Pica's ticket counter and prize shelf, built in the MIDDLE of the
## Arcade (CEC 1 Nov: "Build it in the middle of the arcade"), east of the queue ropes, clear of the aisle, Salvoltar,
## Mordecai's spot (-13.6, 33.4), the pinballs (z 29.3) and the east-wall machines. Room coordinates (local to the
## INT_ARCADE interior). Simple period geometry: wood counter, glass case, a two-board shelf behind Dorcas.
## Economy (P2.51): Groten -> exchange booth -> 4 GHA tokens; each game costs 1 token and pays tickets;
## tickets (a counter, no slot) redeem at Dorcas. Only I.prize_mask (22) is stocked in code so far.
## Payouts are fixed glue values inside the canon ranges until the minigames exist (skee ball 0-10, pinball 0-15).

const LS := preload("res://game/library/library_state.gd")
const MASK_GLB := "res://assets/props/prize_shelf/prop_PrizeMask_Salvoltar_v4.glb"   # Arthur interim v4 (v3 kept)
const CENTER := Vector3(-13.0, 0.0, 31.85)    # counter centre; long side runs along z, front faces the aisle (-x)
const SIZE := Vector3(0.55, 1.0, 1.1)
const DORCAS_AT := Vector3(-12.35, 0.0, 31.85)
const SHELF_AT := Vector3(-11.95, 0.0, 31.85)
const TOKENS_PER_GROTEN := 4
const PAYOUT := {"skee_ball": 6, "pinball": 8}  # glue, inside P2.51's 0-10 / 0-15
## P2.240 shelf (prices canon). "item" = Popochiu item that exists in code; others are shown but not stocked yet.
const SHELF := [
	{"id": "birdseed", "name": "birdseed", "price": 8, "item": ""},
	{"id": "prize_gullwhistle", "name": "tin gull whistle", "price": 12, "item": ""},
	{"id": "prize_magnifier", "name": "celluloid magnifier", "price": 18, "item": ""},
	{"id": "prize_mask", "name": "paper Salvoltar mask", "price": 22, "item": "PrizeMask"},
	{"id": "locket", "name": "silver locket", "price": 120, "item": ""},
	# CEC approved 2026-11-01 (DORCAS_PRIZES_PROPOSED.md): six more
	{"id": "rubber_squid", "name": "rubber squid", "price": 5, "item": "RubberSquid", "color": "#f08caa",
		"line": "Rubber squid. Squeaks. Fair warning, the MEAT Clown gets ideas when he sees one."},
	{"id": "jelly_joy_bag", "name": "bag of Jelly Joys", "price": 6, "item": "JellyJoy", "color": "#e65a96",
		"line": "Jelly Joys, three to a bag. I don't eat 'em meself. Too calm-making for counting."},
	{"id": "souvenir_shell", "name": "souvenir shell", "price": 9, "item": "SouvenirShell", "color": "#ebd7b4",
		"line": "Hold it to your ear and you hear the sea. Hold it to mine and you hear the till."},
	{"id": "clown_whistle", "name": "MEAT Clown whistle", "price": 10, "item": "ClownWhistle", "color": "#c82828",
		"line": "Blow it on Market Day and he comes running. Blow it any other day and I come running, to take it off you."},
	{"id": "kazoo", "name": "Wonder Kazoo", "price": 15, "item": "Kazoo", "color": "#c8aa3c",
		"line": "Wonder Kazoo. The wonder is how it ended up here. Fifteen."},
	{"id": "tide_pouch", "name": "tide-proof pouch", "price": 30, "item": "TidePouch", "color": "#6e5a32",
		"line": "Tide-proof. Says so on the label, and labels don't lie. Mostly."},
]
const JELLY_PER_BAG := 3
const LOOK_DORCAS := "Miss Dorcas Pica behind the ticket counter, counting tickets aloud, one eye on anything that glints."
const LOOK_SHELF := "The prize shelf: birdseed 8, a tin gull whistle 12, a celluloid magnifier 18, a paper Salvoltar mask 22, a silver locket 120 under the glass, and new stock: rubber squid 5, Jelly Joys 6, souvenir shell 9, MEAT Clown whistle 10, Wonder Kazoo 15, tide-proof pouch 30."
const HELLO := "Tickets, love? Count 'em out. One, two, three. Prizes on the shelf, prices on the cards."
const SHORT := "That's %d tickets, and the mask is twenty-two. Back to the machines with you."
const SOLD := "Twenty-two, on the nose. One paper Salvoltar, mind the ribbons. Shiny little thing, ain't he?"
const SOLD_OUT := "Only had the one mask, love. Rest of the shelf's still on order."
const NO_TOKEN := "No tokens. The exchange booth swaps a Groten for four."
const NO_GROTEN := "The exchange booth wants a Groten. My pockets are only sand."

# ------------------------------------------------------------ economy (Globals.watcher_flags via LS, persisted)
static func S() -> Dictionary:
	var s: Dictionary = LS.S()
	if not s.has("arcade"): s["arcade"] = {"tokens": 0, "tickets": 0, "mask_sold": false}
	return s["arcade"]
static func tokens() -> int: return int(S().tokens)
static func tickets() -> int: return int(S().tickets)

## 1 Groten -> 4 tokens at the exchange booth. {ok, line}
static func exchange() -> Dictionary:
	if LS.groten() < 1: return {"ok": false, "line": NO_GROTEN}
	LS.add_groten(-1); S().tokens = tokens() + TOKENS_PER_GROTEN
	return {"ok": true, "line": "One Groten through the grille, four brass tokens back. I have %d." % tokens()}

## 1 token -> tickets. {ok, tickets_won, line}
static func play(game: String) -> Dictionary:
	if tokens() < 1: return {"ok": false, "tickets_won": 0, "line": NO_TOKEN}
	var won := int(PAYOUT.get(game, 0))
	S().tokens = tokens() - 1; S().tickets = tickets() + won
	return {"ok": true, "tickets_won": won, "line": "Clatter, clunk. %d tickets curl out of the slot. I have %d." % [won, tickets()]}

## Redeem the mask (22). inv = Popochiu I (or null in headless tests). {ok, line}
static func redeem_mask(inv: Node = null) -> Dictionary:
	if bool(S().mask_sold) or GHMordecaiMask.given(): return {"ok": false, "line": SOLD_OUT}
	if tickets() < 22: return {"ok": false, "line": SHORT % tickets()}
	S().tickets = tickets() - 22; S().mask_sold = true
	if inv and inv.has_method("get_item_instance"):
		var it = inv.get_item_instance("PrizeMask")
		if it: await it.add()
	return {"ok": true, "line": SOLD}

static func prize(id: String) -> Dictionary:
	for p in SHELF: if p.id == id: return p
	return {}
static func sold(id: String) -> bool: return S().get("sold", {}).has(id)
static func jelly_joys() -> int: return int(S().get("jelly_joy", 0))
static func has_tide_pouch() -> bool: return sold("tide_pouch")   # TODO: +1 slot once the grid has a capacity cap
## Prizes she can actually hand over (an item exists in code and it isn't sold yet). Jelly Joys restock.
static func stocked() -> Array:
	return SHELF.filter(func(p): return String(p.item) != "" and (p.id == "jelly_joy_bag" or not sold(p.id)) and not (p.id == "prize_mask" and (bool(S().mask_sold) or GHMordecaiMask.given())))

## Redeem any stocked prize. {ok, line}
static func redeem(id: String, inv: Node = null) -> Dictionary:
	if id == "prize_mask": return await redeem_mask(inv)
	var p := prize(id)
	if p.is_empty() or String(p.item) == "": return {"ok": false, "line": "That one's still on order, love."}
	if id != "jelly_joy_bag" and sold(id): return {"ok": false, "line": "Only had the one, love."}
	if tickets() < int(p.price): return {"ok": false, "line": "That's %d tickets, and the %s is %d. Back to the machines with you." % [tickets(), p.name, p.price]}
	S().tickets = tickets() - int(p.price)
	if not S().has("sold"): S()["sold"] = {}
	S().sold[id] = true
	if id == "jelly_joy_bag": S()["jelly_joy"] = jelly_joys() + JELLY_PER_BAG
	if inv and inv.has_method("get_item_instance") and not (id == "jelly_joy_bag" and inv.is_item_in_inventory("JellyJoy")):
		var it = inv.get_item_instance(String(p.item))
		if it: await it.add()
	return {"ok": true, "line": String(p.line)}

## Button menu of stocked prizes (like GHLens.choose). Returns a prize id or "".
static func choose(tree: SceneTree) -> String:
	var cl := CanvasLayer.new(); cl.layer = 60; tree.root.add_child(cl)
	var box := VBoxContainer.new(); box.add_theme_constant_override("separation", 8); cl.add_child(box)
	var picked := [""]; var done := [false]
	var opts: Array = stocked().map(func(p): return [p.id, "%s, %d tickets" % [String(p.name).capitalize(), p.price]])
	opts.append(["", "Nothing, thanks (%d tickets)" % tickets()])
	for o in opts:
		var b := Button.new(); b.text = o[1]; b.custom_minimum_size = Vector2(380, 40); b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(func(): picked[0] = o[0]; done[0] = true)
		box.add_child(b)
	box.position = Vector2(tree.root.get_visible_rect().size) * 0.5 - box.get_combined_minimum_size() * 0.5
	while not done[0] and is_instance_valid(cl): await tree.process_frame
	if is_instance_valid(cl): cl.queue_free()
	return picked[0]

static func has_mask(inv: Node = null) -> bool:
	if inv and inv.has_method("is_item_in_inventory"): return inv.is_item_in_inventory("PrizeMask")
	return bool(S().mask_sold) and not GHMordecaiMask.given()

# ------------------------------------------------------------ geometry
static func attach(interior: Node3D) -> GHDorcasCounter:
	var c := GHDorcasCounter.new(); c.name = "DorcasCounter"
	interior.add_child(c); c._build()
	return c

func _mat(col: Color, alpha := 1.0, rough := 0.7) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(col, alpha); m.roughness = rough
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _box(n: String, size: Vector3, at: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.name = n
	var b := BoxMesh.new(); b.size = size; mi.mesh = b; mi.material_override = m
	mi.position = at; add_child(mi); return mi

func _build() -> void:
	var wood := _mat(Color("#5a3720")); var dark := _mat(Color("#3a2414")); var brass := _mat(Color("#b08a3c"), 1.0, 0.35)
	var glass := _mat(Color(0.75, 0.88, 0.9), 0.22, 0.05); var felt := _mat(Color("#4b2a5e"))
	var c := CENTER
	_box("Counter_Body", Vector3(SIZE.x, 0.95, SIZE.z), c + Vector3(0, 0.475, 0), wood)
	_box("Counter_Plinth", Vector3(SIZE.x + 0.04, 0.08, SIZE.z + 0.04), c + Vector3(0, 0.04, 0), dark)
	_box("Counter_Top", Vector3(SIZE.x + 0.08, 0.04, SIZE.z + 0.08), c + Vector3(0, 0.97, 0), dark)
	for i in 3: _box("Counter_Panel_%d" % i, Vector3(0.02, 0.6, 0.28), c + Vector3(-SIZE.x / 2 - 0.005, 0.5, -0.36 + i * 0.36), dark)
	_box("Case_Felt", Vector3(0.42, 0.02, 0.85), c + Vector3(0, 1.0, 0), felt)
	_box("Case_Glass", Vector3(0.44, 0.26, 0.87), c + Vector3(0, 1.14, 0), glass)
	_box("Case_Rail", Vector3(0.46, 0.02, 0.89), c + Vector3(0, 1.28, 0), brass)
	_box("Sign_Board", Vector3(0.03, 0.22, 0.8), c + Vector3(0.05, 1.55, 0), dark)
	_box("Sign_Post_N", Vector3(0.03, 0.3, 0.03), c + Vector3(0.05, 1.32, 0.38), brass)
	_box("Sign_Post_S", Vector3(0.03, 0.3, 0.03), c + Vector3(0.05, 1.32, -0.38), brass)
	var lbl := Label3D.new(); lbl.name = "Sign_Text"; lbl.text = "TICKET  PRIZES"; lbl.font_size = 64; lbl.pixel_size = 0.0022
	lbl.modulate = Color("#e8cf8a"); lbl.position = c + Vector3(0.03, 1.55, 0); lbl.rotation_degrees.y = -90.0; add_child(lbl)
	# shelf behind Dorcas
	var s := SHELF_AT
	_box("Shelf_SideN", Vector3(0.3, 1.7, 0.04), s + Vector3(0, 0.85, 0.5), wood)
	_box("Shelf_SideS", Vector3(0.3, 1.7, 0.04), s + Vector3(0, 0.85, -0.5), wood)
	_box("Shelf_Back", Vector3(0.03, 1.7, 1.04), s + Vector3(0.14, 0.85, 0), dark)
	for i in 3: _box("Shelf_Board_%d" % i, Vector3(0.3, 0.03, 1.0), s + Vector3(0, 0.55 + i * 0.5, 0), wood)
	var tag := [Color("#c8b27a"), Color("#9aa3a8"), Color("#c9a24a"), Color("#e9e0c8")]   # birdseed, whistle, magnifier, spare
	for i in 4: _box("Prize_%d" % i, Vector3(0.12, 0.1, 0.12), s + Vector3(-0.02, 1.62, -0.36 + i * 0.24), _mat(tag[i]))
	# CEC 2026-11-01: six new prizes, simple placeholders on the bottom board (y 0.55) and beside the mask (y 1.05)
	var at := {"rubber_squid": Vector3(-0.02, 0.62, -0.36), "jelly_joy_bag": Vector3(-0.02, 0.64, -0.12),
		"souvenir_shell": Vector3(-0.02, 0.6, 0.12), "tide_pouch": Vector3(-0.02, 0.65, 0.36),
		"clown_whistle": Vector3(-0.02, 1.1, -0.34), "kazoo": Vector3(-0.02, 1.09, 0.34)}
	var dims := {"rubber_squid": Vector3(0.1, 0.12, 0.1), "jelly_joy_bag": Vector3(0.1, 0.16, 0.12), "souvenir_shell": Vector3(0.12, 0.07, 0.12),
		"tide_pouch": Vector3(0.12, 0.18, 0.16), "clown_whistle": Vector3(0.05, 0.05, 0.16), "kazoo": Vector3(0.04, 0.04, 0.17)}
	for p in SHELF:
		if not at.has(p.id): continue
		var ps := load("res://assets/props/prize_shelf/prop_%s.glb" % ("JellyJoyBag" if p.id == "jelly_joy_bag" else String(p.item))) as PackedScene
		if ps:   # CEC 2026-11-01: low-poly prize props (built procedurally, /workspace/prizebuild/build.py)
			var g: Node3D = ps.instantiate(); g.name = "Prize_" + String(p.id); g.position = s + at[p.id]; add_child(g)
		else: _box("Prize_" + String(p.id), dims[p.id], s + at[p.id], _mat(Color(String(p.color))))
		var t := Label3D.new(); t.name = "Price_" + String(p.id); t.text = str(p.price); t.font_size = 40; t.pixel_size = 0.0018
		t.modulate = Color("#f2e6c4"); t.outline_size = 8; t.rotation_degrees.y = -90.0
		t.position = s + at[p.id] + Vector3(-0.09, dims[p.id].y / 2 + 0.04, 0); add_child(t)
	_box("Prize_Locket", Vector3(0.06, 0.02, 0.05), c + Vector3(0, 1.02, -0.3), brass)
	_place_mask(s + Vector3(-0.02, 1.24, 0))   # lifted 2 cm so the shelf lip clears the chin
	# pinballs end ~z 30.6, Mordecai stands at z 33.4: the counter sits between them (z 31.3..32.4)
	# one static box for counter + Dorcas's standing room + shelf, so the walker routes around it
	var body := StaticBody3D.new(); body.name = "DorcasCounter_Col"; add_child(body)
	var col := CollisionShape3D.new(); var bs := BoxShape3D.new()
	bs.size = Vector3(SHELF_AT.x + 0.15 - (CENTER.x - SIZE.x / 2), 1.8, SIZE.z + 0.1); col.shape = bs
	col.position = Vector3((SHELF_AT.x + 0.15 + CENTER.x - SIZE.x / 2) / 2, 0.9, CENTER.z); body.add_child(col)

func _place_mask(at: Vector3) -> void:
	var ps := load(MASK_GLB) as PackedScene
	if ps == null: return
	var m: Node3D = ps.instantiate(); m.name = "Prize_SalvoltarMask"; add_child(m)
	var ab := AABB(); var first := true
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (mi as MeshInstance3D).get_aabb()
		a = (m.global_transform.affine_inverse() * (mi as MeshInstance3D).global_transform) * a
		ab = a if first else ab.merge(a); first = false
	var k := 0.3 / maxf(0.001, ab.get_longest_axis_size())
	m.scale = Vector3.ONE * k
	m.rotation_degrees.y = -90.0   # face the aisle (-x)
	m.position = at - (m.basis * ab.get_center()) + Vector3(0, 0, 0)

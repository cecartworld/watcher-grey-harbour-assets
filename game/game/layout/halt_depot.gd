class_name GHHaltDepot
extends Node3D
## v36 (CEC approved; docs commit 2603226): R2.16 Grey Harbour Halt, the buried depot waiting room under Pier 3.
## Beats, exactly as written in PUZZLES.md:
##  P2.224  Pier 3 planks: rumours (old man / woman), sweep with Rummage's detector (P2.27) -> sand-choked iron hatch +
##          brass plate GREY HARBOUR HALT · WAITING ROOM · KEEP SHUT. Sets I.halt_plate + depot_hatch_found.
##          P2.255 second route: Thorne's I.pier_plan (1840s survey) finds the hatch with no detector.
##  P2.225  Rummage trades the canon brass key (I.depot_key) for the plate (dialogue :rummage_plate, DIALOGUE 1.55).
##  P2.226  The Watcher lifts the hatch (body, Act 3); the key opens the door. Optional. -> W_HALT + journal page.
## R2.16 contents (PUZZLES R2.16): DRY, sealed; benches, ticket window, cold stove, one fan of sand under the door;
## station clock stopped at 9:15; departure board, last destination rubbed out, platform chalked "Later"; depot
## telegraph sounder (no key) answers once in Morse with F_TELEGRAPH; lost-property shelf, 3 cases [CEC SLOT];
## drawer of unpunched third-class singles, no year.
## Detector (P2.27) and Popochiu inventory items are not built yet: find_hatch(route) / give_depot_key() are the hooks
## they call. Flags live on main meta + dialogue flags (same pattern as GHLookout / GHStairRepair).
## Phone-light: ~60 boxes, one omni light, no shadows, no colliders but the floor and hotspots. Scenery only; no
## character is built here (the player walker comes down as itself).

signal hatch_found(route: String)
signal entered
signal left_halt
signal sounder_answered

const HATCH_POS := Vector3(0.2, 0.0, -4.6)       # Pier 3 deck. Built position stands (CEC t301u).
const ORIGIN := Vector3(0.0, -30.0, -4.6)        # the waiting room, buried straight below the hatch
const ROOM := Vector3(9.0, 3.6, 6.0)             # inner size
const NEAR_M := 3.0
const INSIDE_SPAWN := Vector3(0.0, 0.05, 1.6)    # local to ORIGIN, at the foot of the ladder
const DECK_SPAWN := Vector3(1.0, 0.05, -4.0)     # back up on Pier 3, beside the hatch

# murky palette
const C_WALL := Color("#3b3a33"); const C_FLOOR := Color("#4a4236"); const C_WOOD := Color("#5a4a38")
const C_DARK := Color("#221d18"); const C_IRON := Color("#3f4042"); const C_BRASS := Color("#8c7442")
const C_SAND := Color("#8a7c5e"); const C_BONE := Color("#c9bea0"); const C_SLATE := Color("#2b2f2c")

# lines (neutral placeholders where the docs give none; canon lines quoted from PUZZLES/DIALOGUE only)
const LOOK_PLANKS := "Pier planks. Under them the sand sounds... hollow, here."
const LOOK_HATCH := "A sand-choked iron hatch under the planks. The brass plate: GREY HARBOUR HALT · WAITING ROOM · KEEP SHUT."
const POINT_LINE := "I hover over the spot where it beeped loudest. Here. Under here."   # Revenant points (pre F_DUAL)
const TOO_HEAVY := "Iron, and sand on top of it. I can point at it all night; I can't lift it. Not like this."
const LOCKED := "The hatch is up. A door below, locked. Keep shut, it says. Somebody meant it."
const DOWN := "The ladder rungs are cold and dry. Dry. Under the sea. Somebody sealed this well."
const UP := "Back up into the noise of the pier."
const WATCHER_HALT := "...A waiting room. ...Everyone here was waiting for something. ...I know the feeling."   # DIALOGUE 1.55 :watcher_halt
const LOOKS := {
	"halt_clock": "The station clock. Stopped at 9:15.",
	"halt_board": "Departures. The last train's destination is rubbed out. Platform, in chalk: \"Later\".",
	"halt_window": "The ticket window. A telegraph sounder on the sill. No key to send with.",
	"halt_stove": "A cold stove. Nobody's lit it in a long while.",
	"halt_benches": "Benches, worn pale where people sat and waited.",
	"halt_shelf": "Lost property. Three cases nobody came back for.",
	"halt_drawer": "A drawer of third-class singles. Unpunched. No year on any of them.",
	"halt_sand": "One fan of sand under the door. The only thing that got in.",
	"halt_ladder": "The ladder back up to Pier 3.",
}
const SOUNDER_IDLE := "The sounder sits quiet."
const SOUNDER_ANSWER := "The sounder clicks. Once. Short, long, short... then nothing."   # PLACEHOLDER: Morse content is a story gap
const SOUNDER_DONE := "Quiet again. It said its piece."

var main: Node3D
var _world: Node3D
var _player: Node3D
var hatch: Node3D
var hatch_lid: Node3D
var room: Node3D
var inside := false
var sounder_used := false

static func attach(world: Node3D) -> GHHaltDepot:
	var m: Node3D = world.main
	if m.has_node("HaltDepot"): return m.get_node("HaltDepot")
	var h := GHHaltDepot.new(); h.name = "HaltDepot"; h.main = m
	m.add_child(h)
	h._world = world; h._player = world.get("player")
	h._build(world)
	return h

# ---------------------------------------------------------------- flags
func _runner() -> Node: return main.get("dialogue") if main and "dialogue" in main else null
func has(f: String) -> bool:
	var r := _runner()
	return main.has_meta(f) or GHJournal.has_entry(f) or (r != null and r.get("flags") is Dictionary and r.flags.has(f))
func set_flag(f: String) -> void:
	main.set_meta(f, true)
	var r := _runner()
	if r and r.has_method("set_flag"): r.set_flag(f)

func is_watcher() -> bool:
	if _world != null and is_instance_valid(_world) and _world.get("act3") != null: return bool(_world.get("act3"))
	return false

## P2.224 (route "detector", needs P2.27) / P2.255 (route "pier_plan"). Both give the plate.
func find_hatch(route := "detector") -> void:
	if has("depot_hatch_found"): return
	set_flag("depot_hatch_found"); set_flag("I.halt_plate")
	_sync(); hatch_found.emit(route)

## P2.225: Rummage takes the plate, gives the brass key (dialogue :rummage_plate sets halt_plate_shown).
func give_depot_key() -> void:
	set_flag("halt_plate_shown"); set_flag("I.depot_key")

func can_open() -> bool: return has("depot_hatch_found") and has("I.depot_key") and is_watcher()

# ---------------------------------------------------------------- build
func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.95; m.disable_fog = true
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new(); bm.size = size
	var mi := MeshInstance3D.new(); mi.mesh = bm; mi.material_override = _mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi); mi.position = pos; mi.rotation_degrees = rot
	return mi

func _label(parent: Node3D, t: String, pos: Vector3, px := 0.006, c := C_BONE) -> void:
	var l := Label3D.new(); l.text = t; l.pixel_size = px; l.modulate = c; l.outline_size = 0
	l.shaded = true; parent.add_child(l); l.position = pos

func _hook(world: Node3D, nm: String, kind: String, at: Vector3, size: Vector3, look: String) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(nm, Vector3.ZERO, size, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hs.collision_mask = 0; hs.monitoring = false
	hs.look_only = false
	add_child(hs); hs.global_position = at
	hs.set_meta("npc_id", kind); hs.set_meta("npc_kind", kind); hs.set_meta("talkable", false); hs.set_meta("handler", self)
	return hs

func _build(world: Node3D) -> void:
	# --- Pier 3: the built hatch under the planks (hidden until found; position stands)
	hatch = Node3D.new(); hatch.name = "HaltHatch"; add_child(hatch); hatch.global_position = HATCH_POS
	_box(hatch, Vector3(1.0, 0.04, 1.0), Vector3(0, 0.01, 0), C_IRON)
	hatch_lid = _box(hatch, Vector3(0.92, 0.05, 0.92), Vector3(0, 0.04, 0), C_IRON)
	_box(hatch_lid, Vector3(0.36, 0.01, 0.12), Vector3(0, 0.03, 0.2), C_BRASS)   # the plate
	_box(hatch, Vector3(0.7, 0.03, 0.3), Vector3(0.45, 0.03, -0.35), C_SAND, Vector3(0, 20, 0))   # sand choke
	_hook(world, "Planks", "halt_hatch", HATCH_POS + Vector3(0, 0.3, 0), Vector3(1.2, 0.6, 1.2), LOOK_PLANKS)
	# --- R2.16 waiting room, buried below
	room = Node3D.new(); room.name = "GreyHarbourHalt"; add_child(room); room.global_position = ORIGIN
	var hx := ROOM.x * 0.5; var hz := ROOM.z * 0.5
	var floor_sb := StaticBody3D.new(); floor_sb.name = "Floor"; room.add_child(floor_sb)
	var fs := CollisionShape3D.new(); var fb := BoxShape3D.new(); fb.size = Vector3(ROOM.x, 0.2, ROOM.z); fs.shape = fb
	floor_sb.add_child(fs); fs.position = Vector3(0, -0.1, 0)
	_box(room, Vector3(ROOM.x, 0.1, ROOM.z), Vector3(0, -0.05, 0), C_FLOOR)
	_box(room, Vector3(ROOM.x, 0.1, ROOM.z), Vector3(0, ROOM.y, 0), C_DARK)                   # ceiling (pier underside)
	_box(room, Vector3(ROOM.x, ROOM.y, 0.12), Vector3(0, ROOM.y * 0.5, -hz), C_WALL)          # platform-side wall
	_box(room, Vector3(ROOM.x, ROOM.y, 0.12), Vector3(0, ROOM.y * 0.5, hz), C_WALL)
	_box(room, Vector3(0.12, ROOM.y, ROOM.z), Vector3(-hx, ROOM.y * 0.5, 0), C_WALL)
	_box(room, Vector3(0.12, ROOM.y, ROOM.z), Vector3(hx, ROOM.y * 0.5, 0), C_WALL)
	_box(room, Vector3(ROOM.x, 1.0, 0.06), Vector3(0, 0.5, -hz + 0.08), C_WOOD)                # dado panelling
	# platform door (sealed) + the one fan of sand
	_box(room, Vector3(1.1, 2.2, 0.08), Vector3(2.6, 1.1, -hz + 0.1), C_DARK)
	_box(room, Vector3(1.0, 0.03, 0.7), Vector3(2.6, 0.02, -hz + 0.5), C_SAND, Vector3(0, 0, 0))
	# benches (two, back to back, mid-room)
	for z in [-0.3, 0.6]:
		_box(room, Vector3(3.2, 0.08, 0.42), Vector3(-1.2, 0.45, z), C_WOOD)
		_box(room, Vector3(3.2, 0.5, 0.06), Vector3(-1.2, 0.75, z + (0.2 if z > 0 else -0.2)), C_WOOD)
		for x in [-2.6, 0.2]: _box(room, Vector3(0.08, 0.45, 0.4), Vector3(x, 0.22, z), C_IRON)
	# ticket window, sounder on the sill, drawer below
	_box(room, Vector3(2.0, 1.1, 0.5), Vector3(-hx + 1.4, 0.55, -hz + 0.4), C_WOOD)
	_box(room, Vector3(2.0, 1.2, 0.06), Vector3(-hx + 1.4, 1.8, -hz + 0.2), C_DARK)
	_box(room, Vector3(0.9, 0.7, 0.04), Vector3(-hx + 1.4, 1.75, -hz + 0.24), C_SLATE)        # grille opening
	_label(room, "TICKETS", Vector3(-hx + 1.4, 2.55, -hz + 0.25), 0.005)
	_box(room, Vector3(0.24, 0.14, 0.14), Vector3(-hx + 1.0, 1.17, -hz + 0.45), C_BRASS)       # sounder
	_box(room, Vector3(0.6, 0.16, 0.04), Vector3(-hx + 1.8, 0.8, -hz + 0.66), C_DARK)          # drawer front
	# station clock, 9:15
	var clock := Node3D.new(); clock.name = "Clock"; room.add_child(clock); clock.position = Vector3(0.0, 2.9, -hz + 0.1)
	_box(clock, Vector3(0.6, 0.6, 0.06), Vector3.ZERO, C_BONE)
	_box(clock, Vector3(0.03, 0.16, 0.01), Vector3(0.04, -0.06, 0.04), C_DARK, Vector3(0, 0, 210))   # hour hand ~9:15
	_box(clock, Vector3(0.025, 0.24, 0.01), Vector3(0.12, 0, 0.045), C_DARK, Vector3(0, 0, -90))    # minute hand on 3
	# departure board
	var board := Node3D.new(); board.name = "DepartureBoard"; room.add_child(board); board.position = Vector3(hx - 0.1, 2.0, -0.4)
	board.rotation_degrees.y = -90
	_box(board, Vector3(2.2, 1.3, 0.05), Vector3.ZERO, C_SLATE)
	_label(board, "DEPARTURES", Vector3(0, 0.5, 0.04), 0.005)
	_label(board, "TO  ~~~~~~~~      PLATFORM  Later", Vector3(0, 0.1, 0.04), 0.004)
	_label(board, "--   --   --", Vector3(0, -0.25, 0.04), 0.004)   # PLACEHOLDER rows (timetable content: story gap)
	# cold stove
	_box(room, Vector3(0.6, 0.9, 0.6), Vector3(hx - 0.8, 0.45, hz - 0.8), C_IRON)
	_box(room, Vector3(0.14, ROOM.y - 0.9, 0.14), Vector3(hx - 0.8, 0.9 + (ROOM.y - 0.9) * 0.5, hz - 0.8), C_IRON)
	# lost-property shelf, 3 cases [CEC SLOT]
	_box(room, Vector3(1.8, 0.05, 0.4), Vector3(1.0, 1.4, hz - 0.25), C_WOOD)
	for i in 3: _box(room, Vector3(0.45, 0.3, 0.2), Vector3(0.4 + 0.6 * i, 1.58, hz - 0.25), [Color("#4b3a2a"), Color("#3c3a30"), Color("#55402e")][i])
	# ladder up
	for i in 8: _box(room, Vector3(0.5, 0.04, 0.04), Vector3(0, 0.4 + 0.4 * i, 2.4), C_IRON)
	for x in [-0.25, 0.25]: _box(room, Vector3(0.04, ROOM.y, 0.04), Vector3(x, ROOM.y * 0.5, 2.4), C_IRON)
	# one dim lamp (murky)
	var lamp := OmniLight3D.new(); lamp.light_color = Color("#c9a86a"); lamp.light_energy = 1.4; lamp.omni_range = 9.0
	lamp.shadow_enabled = false; room.add_child(lamp); lamp.position = Vector3(0, 3.0, 0.5)
	# hotspots
	var o := ORIGIN
	_hook(world, "Station clock", "halt_clock", o + Vector3(0, 2.9, -hz + 0.3), Vector3(0.7, 0.7, 0.4), LOOKS.halt_clock)
	_hook(world, "Departure board", "halt_board", o + Vector3(hx - 0.3, 2.0, -0.4), Vector3(0.4, 1.4, 2.2), LOOKS.halt_board)
	_hook(world, "Ticket window", "halt_window", o + Vector3(-hx + 1.4, 1.4, -hz + 0.6), Vector3(2.0, 1.6, 0.6), LOOKS.halt_window)
	_hook(world, "Stove", "halt_stove", o + Vector3(hx - 0.8, 0.6, hz - 0.8), Vector3(0.8, 1.2, 0.8), LOOKS.halt_stove)
	_hook(world, "Benches", "halt_benches", o + Vector3(-1.2, 0.6, 0.15), Vector3(3.2, 0.8, 1.4), LOOKS.halt_benches)
	_hook(world, "Lost property", "halt_shelf", o + Vector3(1.0, 1.6, hz - 0.3), Vector3(1.9, 0.6, 0.5), LOOKS.halt_shelf)
	_hook(world, "Ticket drawer", "halt_drawer", o + Vector3(-hx + 1.8, 0.8, -hz + 0.75), Vector3(0.7, 0.3, 0.3), LOOKS.halt_drawer)
	_hook(world, "Sand", "halt_sand", o + Vector3(2.6, 0.1, -hz + 0.5), Vector3(1.0, 0.2, 0.8), LOOKS.halt_sand)
	_hook(world, "Ladder", "halt_ladder", o + Vector3(0, 1.2, 2.4), Vector3(0.7, 2.4, 0.4), LOOKS.halt_ladder)
	room.visible = false
	_sync()

func _sync() -> void:
	hatch.visible = has("depot_hatch_found")
	(get_node("Hook_halt_hatch") as GHHotspot).set("look_text", LOOK_HATCH if hatch.visible else LOOK_PLANKS)

func near_hatch() -> bool:
	if _player == null or not is_instance_valid(_player): return true
	var d := _player.global_position - HATCH_POS
	return Vector2(d.x, d.z).length() <= NEAR_M and absf(d.y) < 2.5

# ---------------------------------------------------------------- travel
func enter() -> void:
	inside = true; room.visible = true
	set_flag("W_HALT")
	GHJournal.trigger("halt:waiting_room", false)   # journal page (content: story gap)
	if _world and _world.has_method("place_player"): _world.place_player(ORIGIN + INSIDE_SPAWN)
	entered.emit()

func leave() -> void:
	inside = false
	if _world and _world.has_method("place_player"): _world.place_player(DECK_SPAWN)
	room.visible = false
	left_halt.emit()

# ---------------------------------------------------------------- verbs (generic npc_hooks handler path)
func interact(kind: String, verb: String) -> Array:
	_sync()
	if kind == "halt_hatch":
		if verb == "look": return [LOOK_HATCH if has("depot_hatch_found") else LOOK_PLANKS]
		if not has("depot_hatch_found"): return ["Just planks. Something under them, maybe. I'd need to know where to look."]
		if not near_hatch(): return ["The hatch is on Pier 3, under the planks."]
		if not is_watcher(): return [POINT_LINE, TOO_HEAVY]
		if not has("I.depot_key"): return [LOCKED]
		enter()
		return [DOWN, WATCHER_HALT]
	if not inside: return []
	if kind == "halt_ladder":
		if verb == "look": return [LOOKS.halt_ladder]
		leave(); return [UP]
	if kind == "halt_window" and verb == "use":
		if not has("F_TELEGRAPH"): return [SOUNDER_IDLE]
		if sounder_used: return [SOUNDER_DONE]
		sounder_used = true; set_flag("halt_sounder_answered"); sounder_answered.emit()
		return [SOUNDER_ANSWER]
	if LOOKS.has(kind): return [LOOKS[kind]]
	return []

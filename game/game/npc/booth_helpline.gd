class_name GHBoothHelpline
extends Node
## CEC 16 Oct: the telephone booths ring, and whoever answers gets a hint (STRUCTURE.md idea 8, the proposed
## "Harbour Advice Line", which reads the same journal state as the H1 hints, free, can be turned off).
##  * Two booths: Pier 1 (GH_TelephoneBooth, the dial-out booth) and the drowned beach booth (the Midnight Caller's).
##  * Rings one at random on a cooldown (150-240 s), sooner the longer the journal has had no new entry; never
##    indoors (HarbourAudio.indoors) or in dialogue (main.dialogue.active). Unanswered, it stops after RING_S.
##  * While ringing: the booth shakes a little and its bell lamp flashes. Signals for Cornelius's audio:
##      ring_started(booth_id: String)            booth_id "pier" | "beach"
##      ring_stopped(booth_id: String, answered: bool)
##  * The voice: a gritty old pirate down a crackly analogue line (CEC 16 Oct), not the Midnight Caller.
##  * Canon: at night the beach booth is the Midnight Caller's (PUZZLES P2.11/P2.13; it shakes harder). If it rings
##    after dark, the line opens on his whisper ("...shhh... it's listening...") before the pirate barges in. Once the beach
##    wire is cut (flag "beach_line_cut", P2.13), only the Pier 1 booth rings.
##  * Answer (left-click / Use on the ringing booth): hint(), the first unsolved row of helpline_lines.json "hints" by GHJournal.has_entry.
##    Sets the dialogue flag "booth_rang" (Sirena's ballad 2 already listens for it).
## Off switch: project setting "grey_harbour/booth_helpline" = false.

signal ring_started(booth_id: String)
signal ring_stopped(booth_id: String, answered: bool)
## Voice cue per spoken line of a call (Cornelius): line_id = clip id in helpline_lines.json, speaker "pirate" |
## "caller" | "salesman" | "player". call_type "hint" | "wrong_number_lookout".
signal call_line(line_id: String, speaker: String)
signal call_started(booth_id: String, call_type: String)
signal call_ended(booth_id: String, call_type: String)

const RING_S := 20.0
const COOLDOWN := Vector2(150.0, 240.0)
const STALL_S := 240.0          # this long without a new journal entry -> the next ring comes twice as fast
const BEACH_BOOTH := Vector3(39.5, 0.0, 25.5)
## Lines live in helpline_lines.json (one id per voice clip, for Cornelius's batch voicing). The caller is a
## gritty old pirate on a crackly line. Pirate lines approved by CEC 16 Oct.
const LINES_PATH := "res://game/npc/helpline_lines.json"
static var _lines: Dictionary = {}

static func lines() -> Dictionary:
	if _lines.is_empty():
		var f := FileAccess.open(LINES_PATH, FileAccess.READ)
		_lines = JSON.parse_string(f.get_as_text()) if f else {}
	return _lines

static func hints() -> Array:
	return lines().get("hints", [])

static func line(key: String) -> Dictionary:
	return lines().get(key, {"id": key, "text": ""})

var main: Node3D
var booths := {}                 # id -> {pos: Vector3, node: Node3D (shaker), lamp: OmniLight3D, base: Vector3}
var ringing := ""                # booth id or ""
var ring_t := 0.0
var cooldown := 0.0
var since_progress := 0.0
var _journal_n := -1
var _rng := RandomNumberGenerator.new()
var forced_period := ""          # tests / previews
var booth: GHPierBooth            # the walk-in Pier 1 booth with its hinged door

static func enabled() -> bool:
	return bool(ProjectSettings.get_setting("grey_harbour/booth_helpline", true))

static func attach(world: Node3D) -> GHBoothHelpline:
	var m: Node3D = world.main
	if m.has_node("BoothHelpline"): return m.get_node("BoothHelpline")
	var h := GHBoothHelpline.new(); h.name = "BoothHelpline"; h.main = m
	m.add_child(h)
	h._build(world)
	return h

func _build(world: Node3D) -> void:
	_rng.seed = 2318
	cooldown = _rng.randf_range(COOLDOWN.x, COOLDOWN.y)
	var pb := main.get_node_or_null("Harbour/GH_TelephoneBooth") as MeshInstance3D
	if pb:
		var c := (pb.global_transform * pb.get_aabb()).get_center()
		booth = GHPierBooth.build(main, pb)
		_add_booth("pier", c, booth.shaker, world)
	_add_booth("beach", BEACH_BOOTH + Vector3(0, 1.2, 0), null, world)

func _add_booth(id: String, centre: Vector3, shaker: Node3D, world: Node3D) -> void:
	var bell := MeshInstance3D.new(); bell.name = "Bell_" + id
	var sm := SphereMesh.new(); sm.radius = 0.09; sm.height = 0.18; sm.radial_segments = 8; sm.rings = 4; bell.mesh = sm
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#6b5a3a"); mat.emission_enabled = true
	mat.emission = Color("#ffcf7a"); mat.emission_energy_multiplier = 0.0
	bell.material_override = mat
	main.add_child(bell); bell.global_position = centre + Vector3(0, 1.45, 0)
	var lamp := OmniLight3D.new(); lamp.name = "BellLamp_" + id; lamp.light_color = Color("#ffcf7a")
	lamp.omni_range = 3.0; lamp.light_energy = 0.0; lamp.shadow_enabled = false
	main.add_child(lamp); lamp.global_position = centre + Vector3(0, 1.3, 0.4)
	var hs: GHHotspot = null
	for n in main.find_children("*", "Area3D", true, false):
		if n is GHHotspot and String(n.name).to_lower().contains("telephone_booth") and (n as Node3D).global_position.distance_to(centre) < 4.0:
			hs = n; break
	if hs == null:
		hs = GHHotspot.new()
		hs.setup("Telephone booth", Vector3.ZERO, Vector3(1.4, 2.6, 1.4),
			"An old telephone booth. The receiver hangs very still, as if it's waiting." if id == "pier" else
			"A telephone booth on the sand, tangled in dead tree limbs. It rings only at night.", "", false)
		hs.name = "Hook_Booth_" + id
		hs.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hs.collision_mask = 0; hs.monitoring = false
		main.add_child(hs); hs.global_position = centre
	hs.look_only = false
	hs.set_meta("npc_id", "booth_" + id); hs.set_meta("npc_kind", "phone_booth"); hs.set_meta("talkable", false)
	hs.set_meta("booth_id", id); hs.set_meta("helpline", self)
	booths[id] = {"pos": centre, "node": shaker, "lamp": lamp, "bell": bell, "base": shaker.position if shaker else Vector3.ZERO, "hook": hs}

# ------------------------------------------------------------ state
func _period() -> String:
	if forced_period != "": return forced_period
	var dn = main.get("day_night")
	return String(dn.get("period")) if dn and dn.get("period") != null else "twilight"

func _ha() -> Node:
	return get_tree().root.find_child("HarbourAudio", true, false) if is_inside_tree() else null

func _runner() -> Node:
	return main.get("dialogue") if main and "dialogue" in main else null

func flag(f: String) -> bool:
	var r := _runner()
	return (r != null and r.get("flags") is Dictionary and r.flags.has(f)) or main.has_meta(f)

func _set_flag(f: String) -> void:
	var r := _runner()
	if r and r.has_method("set_flag"): r.set_flag(f)
	main.set_meta(f, true)

func blocked() -> bool:
	var ha := _ha()
	if ha and bool(ha.get("indoors")): return true
	var r := _runner()
	return r != null and bool(r.get("active"))

func available_booths() -> Array:
	var out := []
	for id in booths:
		if id == "beach" and flag("beach_line_cut"): continue
		out.append(id)
	return out

func _process(dt: float) -> void:
	if not enabled(): return
	var n := GHJournal.entries().size()
	if n != _journal_n: _journal_n = n; since_progress = 0.0
	else: since_progress += dt
	if ringing != "":
		ring_t += dt
		_animate(dt)
		if ring_t >= RING_S or blocked(): stop_ring(false)
		return
	if blocked(): return
	cooldown -= dt * (2.0 if since_progress > STALL_S else 1.0)
	if cooldown <= 0.0: ring()

func ring(id := "") -> String:
	var av := available_booths()
	if av.is_empty() or ringing != "": return ""
	ringing = id if id != "" and av.has(id) else av[_rng.randi() % av.size()]
	ring_t = 0.0
	ring_started.emit(ringing)
	return ringing

func stop_ring(answered: bool) -> void:
	if ringing == "": return
	var b: Dictionary = booths[ringing]
	if b.node: (b.node as Node3D).position = b.base
	(b.lamp as OmniLight3D).light_energy = 0.0
	((b.bell as MeshInstance3D).material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
	(b.bell as Node3D).rotation = Vector3.ZERO
	var id := ringing
	ringing = ""
	cooldown = _rng.randf_range(COOLDOWN.x, COOLDOWN.y)
	ring_stopped.emit(id, answered)

func _animate(_dt: float) -> void:
	var b: Dictionary = booths[ringing]
	var burst := fmod(ring_t, 3.0) < 1.6                 # ring-ring ... pause, like the old exchanges
	var k := (sin(ring_t * 70.0) if burst else 0.0)
	var amp := 0.02 if (ringing == "beach" and _period() == "dark") else 0.008   # the Caller's booth shakes harder
	if b.node: (b.node as Node3D).position = b.base + Vector3(k * amp, 0, -k * amp * 0.6)
	(b.bell as Node3D).rotation = Vector3(0, 0, k * 0.35)
	var on := 1.0 if burst and fmod(ring_t, 0.3) < 0.15 else 0.15
	(b.lamp as OmniLight3D).light_energy = 1.4 * on
	((b.bell as MeshInstance3D).material_override as StandardMaterial3D).emission_energy_multiplier = 2.5 * on

# ------------------------------------------------------------ hints
## {id, text} of the first unsolved hint (or all_done).
static func hint_for_progress(has: Callable) -> Dictionary:
	for row in hints():
		if row.has("after") and not has.call(String(row.after)): continue
		if not has.call(String(row.until)): return row
	return line("all_done")

func hint() -> Dictionary:
	var row := hint_for_progress(func(id): return GHJournal.has_entry(id))
	# The crab-lunch row is the high-tide gate. T1/T2 name whichever of lenses, the lunch look, or a Jelly Joy is still missing.
	if String(row.get("id", "")) == "helpline_crab_lunch" and GHAct1Chain.enabled():
		var h := GHAct1Chain.tide_hint()
		if String(h.get("text", "")) != "":
			row = row.duplicate()
			row.text = h.text
			row.tier = h.tier
	return row

## Answer the ringing booth. {answered, lines: Array[String], ids: Array[String]} - the voice on the line, in order
## (ids name the voice clips).
## Story call (CEC 16 Oct): a wrong number on the Pier 1 booth, once, Acts 1-2, after at least one pirate call, while
## the lookout is still shut. Hanging up writes journal wrong_number_lookout (Faces).
func _act() -> int:
	var g := get_tree().root.get_node_or_null("Globals") if is_inside_tree() else null
	return int(g.get("act")) if g and g.get("act") != null else 1

func story_call_due(id: String) -> String:
	if id != "pier" or not flag("booth_rang") or _act() > 2: return ""
	if flag("lookout_unlocked") or GHJournal.has_entry("wrong_number_lookout") or GHJournal.has_entry("lookout_open"): return ""
	return "wrong_number_lookout"

func answer(id: String) -> Dictionary:
	if ringing == "" or ringing != id:
		return {"answered": false, "lines": [], "ids": []}
	var story := story_call_due(id)
	if story != "":
		var c: Dictionary = lines().get("calls", {}).get(story, {})
		stop_ring(true)
		call_started.emit(id, story)
		var o := {"answered": true, "lines": [], "ids": [], "speakers": [], "call": story}
		for d in c.get("lines", []):
			o.lines.append(String(d.text)); o.ids.append(String(d.id)); o.speakers.append(String(d.speaker))
		return o
	var seq := []
	if id == "beach" and _period() == "dark":
		seq.append(line("caller_whisper")); seq.append(line("caller_cut_in"))
	else:
		seq.append(line("pickup"))
	seq.append(hint())
	_set_flag("booth_rang")
	stop_ring(true)
	call_started.emit(id, "hint")
	var out := {"answered": true, "lines": [], "ids": [], "speakers": [], "call": "hint"}
	for d in seq:
		out.lines.append(String(d.text)); out.ids.append(String(d.id))
		out.speakers.append("caller" if String(d.id) == "helpline_caller_whisper" else "pirate")
	return out

## Hang up: emits call_ended; a story call inks its journal entry.
func hang_up(id: String, call: String) -> void:
	if call == "wrong_number_lookout": GHJournal.trigger("call:wrong_number_lookout")
	call_ended.emit(id, call)

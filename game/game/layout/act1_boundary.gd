class_name GHAct1Boundary
extends Node3D
## A1-PL6: the contained Act 1 opening (Brautigan sets Round 1, 3 Dec 2026; Inspira's packet; STRUCTURE §2 "A1").
## While the story is in Act 1 and the Revenant has no harbour pass (GHHarbourPass, P1.06), walking is held to:
##   * the beach (R1.01) - the east bowl, Bureau of Sand + its lunch table, Finkman's booth spot, the beach booth;
##   * the Library sand under the Market deck (R1.03, P1.01 ladder foot / P1.05) - below the deck only;
##   * the waterfront quay lane from the beach to the Pier 3 root (the only walkable link on current geometry);
##   * the Pier 3 deck out to the end (R1.02: the Watcher's post, the bench spot, the lantern).
## Shut until the pass: Piers 1, 2, 4 and 5, the Market deck and its ramp, the boardwalk off Pier 3, the plaza / town,
## the cliff stairs, and the Tavern / Times / Arcade doors (their InteriorDoor.enabled is held false, then restored).
## How: no new walls or colliders (nothing for the saucer rays to hit, no landscape change). After the player moves
## each physics frame, a step that would leave the allowed area is undone (back to the last allowed spot), the
## autopilot target is cleared, and the Revenant says the P1.06 H1 line now and then. Scripted moves (> TELEPORT_M in
## one frame: interiors, cutscenes) are not fought; the next in-area spot re-anchors it. Not armed until the player
## has stood inside once, so a spawn outside the area can never trap anyone.
## Off: GH_ACT1_BOUNDARY=0. Gating which NPCs / hotspots exist per act stays S4 (Watcher).

const LINE := "Nobody leaves the beach without a form. The sand insists."   # P1.06 H1 (PUZZLES.md), reused as the bump line
const SAY_EVERY_S := 6.0
const TELEPORT_M := 3.0
## Allowed area: union of xz boxes, each with an optional floor-height band (y of the player origin).
## name, x0, x1, z0, z1, ymin, ymax
const AREAS := [
	["beach", 22.5, 70.0, 3.0, 60.0, -9.0, 9.0],             # the east bowl, north shore to the south cliffs
	["beach_south", 20.5, 22.5, 34.5, 60.0, -9.0, 9.0],      # east of the Coal Shed / Times block
	["beach_link", 16.6, 22.5, 18.6, 34.5, -9.0, 9.0],       # beach ramps + step bridge up to the quay, east of the Times door
	["quay_lane", -1.45, 22.5, 15.8, 23.4, -0.6, 1.2],       # waterfront quay to the Pier 3 root (south of the plaza)
	["pier3", -1.45, 1.45, -47.0, 16.6, -0.5, 1.6],          # Pier 3 deck, Market side deck excluded (x > 1.45)
	["library_sand", 1.45, 22.5, 3.0, 16.0, -9.0, -0.35],    # sand under the Market deck down to the Pier Library
]
const DOORS := ["InteriorDoor", "InteriorDoorTimes", "InteriorDoorArcade"]

var world: Node3D
var main: Node3D
var armed := false
var last_ok := Vector3.INF
var blocks := 0                  # steps undone (tests)
var _say_cd := 0.0
var _doors_held := {}            # door node name -> its enabled value before we held it

static func enabled() -> bool:
	return OS.get_environment("GH_ACT1_BOUNDARY") != "0"

static func attach(w: Node3D) -> GHAct1Boundary:
	if w == null or w.get("main") == null or not enabled(): return null
	var m: Node3D = w.main
	if m.has_node("Act1Boundary"): return m.get_node("Act1Boundary")
	var n := GHAct1Boundary.new()
	n.name = "Act1Boundary"
	n.world = w
	n.main = m
	n.process_physics_priority = 100   # after the player's move_and_slide
	m.add_child(n)
	return n

static func area_of(p: Vector3) -> String:
	for a in AREAS:
		if p.x >= a[1] and p.x <= a[2] and p.z >= a[3] and p.z <= a[4] and p.y >= a[5] and p.y <= a[6]:
			return String(a[0])
	return ""

static func allowed(p: Vector3) -> bool:
	return area_of(p) != ""

const STALL_FRAMES := 20
var _stall := 0

func active() -> bool:
	return GHHarbourPass.story_act(world) == 1 and not GHHarbourPass.granted(world)

func _player() -> Node3D:
	var p = world.get("player") if world else null
	return p as Node3D if p is Node3D and is_instance_valid(p) else null

func _physics_process(dt: float) -> void:
	_say_cd = maxf(0.0, _say_cd - dt)
	var on := active()
	_hold_doors(on)
	var pl := _player()
	if pl == null: return
	var p := pl.global_position
	if not on:
		last_ok = p
		return
	if allowed(p):
		_stall = 0
		armed = true
		last_ok = p
		return
	if not armed or last_ok == Vector3.INF: return
	if p.distance_to(last_ok) > TELEPORT_M:   # scripted move (interior, cutscene): do not fight it
		last_ok = p
		armed = false
		return
	pl.global_position = last_ok
	if "velocity" in pl: pl.set("velocity", Vector3.ZERO)
	blocks += 1
	_stall += 1
	# Drop the walk if it points out of bounds, or if an in-bounds walk keeps grazing the edge
	# (straight-line autopilot): the player just clicks again, never stuck (no dead end).
	var tg = world.get("target")
	if tg is Vector3 and tg != Vector3.INF and (not allowed(tg) or _stall > STALL_FRAMES):
		world.set("target", Vector3.INF)
		_stall = 0
	if _say_cd <= 0.0 and (not (tg is Vector3) or tg == Vector3.INF or not allowed(tg)):
		_say_cd = SAY_EVERY_S
		var c := get_tree().root.get_node_or_null("C") if is_inside_tree() else null
		if DisplayServer.get_name() == "headless":
			print("[act1_boundary] ", LINE)
		elif c and c.get("player") and c.player.has_method("say"):
			c.player.say(LINE)

func _hold_doors(on: bool) -> void:
	for nm in DOORS:
		var d := main.get_node_or_null(nm)
		if d == null or d.get("enabled") == null: continue
		if on and not _doors_held.has(nm):
			_doors_held[nm] = bool(d.get("enabled"))
			d.set("enabled", false)
		elif not on and _doors_held.has(nm):
			d.set("enabled", _doors_held[nm])
			_doors_held.erase(nm)

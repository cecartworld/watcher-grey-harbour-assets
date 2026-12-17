class_name GHBureauLunchTable
extends Node3D
## A1-PL2 + the A1-PE4 walk (Brautigan sets Round 1, 3 Dec 2026; CEC t357u / t359u via Inspira).
##  * The lunch table outside the Bureau of Sand (BUREAU_LunchSpot, already built with its wood shader) becomes the
##    Form 8 / Form 12 hotspot. Nobody goes inside the sandcastle: no interior room, no counter, no queue, no new
##    window. The clerks stay visible as built (open roof, arched doorway, BUREAU_Interior).
##  * Thomasina Pâris, the receptionist (canon name; no own mesh), is a second instance of Pinchley's typist crab
##    GLB, stationed just inside the front door, beside the door lane. deliver(form) walks her out of the door, down the
##    ramp and round to the table along the already-baked lunch route (crab_lunch_route.json, Pinchley's door ->
##    ramp keys, then two table-side keys of ours), using Walk in place. She never plays a *_LunchBreak clip, so Nipper
##    and Pinchley's lunch loop is untouched; she only sets out when no lunch break is running, and holds the next one
##    off while she is outside.
##  * At the table she leaves the notecard (signal card_placed). collect() = she takes it back and stamps it
##    (card_stamped), then walks back in (returned). The form close-up / signing UI is A1-TH15 (Arthur) and the items
##    are A1-TH9 (Watcher): this layer only exposes the hotspot, the walk and the signals. No puzzle code here.
##  * No dead end: if nobody signs, she goes back in after WAIT_S and the card stays on the table; collect() later
##    walks her out again.
## Watcher's flow (PR #28, GHAct1Chain) owns every puzzle decision. When that class exists we plug into the two hooks he
## published: GHAct1Chain.receptionist_play (a static Callable he calls with "8" / "12") is pointed at receptionist_play()
## here, and GHAct1Chain.card_delivered() is called when she has put the card down. When it does not exist (main today)
## the same two names are a stub for him to connect: the method receptionist_play(code), the signals card_placed /
## summoned, and the static hook GHHarbourPass.chain() resolving to his class once it lands. No flags, items or puzzle
## state are touched here.
## Clicking the lunch table or the Bureau door always brings her out: summon() (see there).
## Off: GH_BUREAU_LUNCH_TABLE=0.

signal card_placed(form: String)
signal card_stamped(form: String)
signal returned
signal summoned(source: String)   # a click on the table / Bureau door ("table" | "door"); a connection point for Watcher
signal card_used(form: String)   # left-click on the card on the table (A1-TH15 hooks its close-up here)

const ROUTE := "res://assets/bureau/crab_lunch_route.json"
const RIG := "res://assets/bureau/crabs/BureauCrab_Pinchley.glb"
const CLIP_WALK := "BureauCrab_Pinchley_Walk"
const CLIP_IDLE := "BureauCrab_Pinchley_Idle"
const CLIP_STAMP := "BureauCrab_Pinchley_Type"
## Castle-local Godot metres (the Bureau node's own space; the castle GLB sits at identity under it).
const STATION := Vector3(0.14, 0.108, 0.16)       # just inside the front door, east of the x = 0 door lane
const DOOR_IN := Vector3(0.0, 0.108, 0.20)
const TABLE_TOP := Vector3(0.80, 0.102, 0.90)     # BUREAU_LunchSpot top, south of the OUT TO LUNCH card (z 0.82)
const TABLE_SIDE := [Vector3(0.58, 0.050, 1.00), Vector3(0.80, 0.048, 1.04)]   # round the south side, off both lunch seats
const ROUTE_KEYS := [2, 3, 4, 5, 6]               # Pinchley waypoints_local: door, threshold, ramp top, ramp foot, sand
const SPEED := 0.15                               # local m/s (crab_lunch_route walk_speed_m_s)
const WAIT_S := 120.0
const STAMP_S := 1.6
const FORMS := {"form8": "Form 8, Leave to Wander", "form12": "Form 12"}

const LOOK_TABLE := "The clerks' lunch table on the sand outside the Bureau of Sand: light wooden planks, an Out To Lunch card propped at one end."
const LOOK_CARD := "A notecard on the lunch table: %s. A line at the bottom is marked X."
const LOOK_STAMPED := "The notecard on the lunch table, stamped by the Bureau."
const USE_EMPTY := "Nothing on the table but the Out To Lunch card."
const LOOK_DOOR := "The Bureau of Sand's front door: a low arch in the sandcastle. Nobody goes in; the clerks come out."
const LOOK_DOOR_OUT := "Thomasina Pâris is out at the table."
const USE_DOOR := "I knock on the sand. Thomasina Pâris looks up from her permits."
const USE_TABLE := "Thomasina Pâris looks up from her permits and sets out for the table."
const USE_DOOR_BUSY := "Thomasina Pâris is already on her way."
const LOOK_THOMASINA := "Thomasina Pâris, the Bureau's receptionist: a low-level bureaucrat buried under damp maritime permits."
const TALK_THOMASINA := "(Thomasina Pâris does not look up from her permits.)"

var world: Node3D
var bureau: Node3D
var crab: Node3D
var anim: AnimationPlayer
var hook: GHHotspot
var crab_hook: GHHotspot
var door_hook: GHHotspot
var card: Node3D
var path: Array[Vector3] = []     # station -> table side, castle-local
var state := "inside"             # inside | out | at_table | stamping | back
var form := ""
var stamped := false
var trip_form := ""               # the form this trip carries ("" = bare walk)
var last_form := ""               # the form code Watcher's flow (or a deliver()) last asked for: what a re-summon replays
var queued := ""                  # "deliver" / "collect" waiting for the lunch pair to finish
var _i := 0
var _t := 0.0

static func enabled() -> bool:
	return OS.get_environment("GH_BUREAU_LUNCH_TABLE") != "0"

static func attach(w: Node3D) -> GHBureauLunchTable:
	if w == null or w.get("main") == null or not enabled(): return null
	var m: Node3D = w.main
	var b = m.get("bureau")
	if not (b is Node3D): return null
	if (b as Node3D).has_node("LunchTable"): return (b as Node3D).get_node("LunchTable")
	var n := GHBureauLunchTable.new()
	n.name = "LunchTable"
	n.world = w
	n.bureau = b
	(b as Node3D).add_child(n)   # castle-local space, scaled with the 2.5 ft Bureau
	n._build()
	n._wire_watcher()
	return n

## Pinchley's baked door -> ramp keys (Blender local (x, y, z) -> Godot local (x, z, -y)), then our table side.
static func route_points() -> Array[Vector3]:
	var out: Array[Vector3] = [STATION, DOOR_IN]
	var r = JSON.parse_string(FileAccess.get_file_as_string(ROUTE))
	var wl: Array = r.get("crabs", {}).get("BureauCrab_Pinchley", {}).get("waypoints_local", []) if r is Dictionary else []
	for k in ROUTE_KEYS:
		if k < wl.size():
			var b: Array = wl[k]
			out.append(Vector3(float(b[0]), float(b[2]), -float(b[1])))
	for p in TABLE_SIDE: out.append(p)
	return out

func _build() -> void:
	path = route_points()
	_build_crab()
	_build_hooks()

func _build_crab() -> void:
	var ps := load(RIG) as PackedScene
	if ps == null:
		push_warning("GHBureauLunchTable: missing %s" % RIG)
		return
	crab = ps.instantiate() as Node3D
	crab.name = "BureauCrab_Thomasina"
	add_child(crab)
	crab.position = STATION
	crab.rotation.y = _face_yaw(STATION, DOOR_IN + Vector3(0, 0, 0.3))
	var aps := crab.find_children("*", "AnimationPlayer", true, false)
	anim = aps[0] as AnimationPlayer if aps.size() > 0 else null
	if anim:
		for an in anim.get_animation_list():
			anim.get_animation(an).loop_mode = Animation.LOOP_NONE if String(an).ends_with("LunchBreak") else Animation.LOOP_LINEAR
		_play(CLIP_IDLE)
	for mi in crab.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(mi as MeshInstance3D).visibility_range_end = 30.0

func _hotspot(label: String, size_world: Vector3, look: String, kind: String, parent: Node3D, local: Vector3) -> GHHotspot:
	var hs := GHHotspot.new()
	hs.setup(label, Vector3.ZERO, size_world, look, "", false)
	hs.name = "Hook_" + kind
	hs.collision_layer = 1 << (int(world.HOTSPOT_LAYER) - 1) if world and world.get("HOTSPOT_LAYER") != null else 2
	hs.collision_mask = 0
	hs.monitoring = false
	var s := parent.global_transform.basis.get_scale()
	hs.scale = Vector3(1.0 / s.x, 1.0 / s.y, 1.0 / s.z)   # world-sized box under the scaled Bureau
	parent.add_child(hs)
	hs.position = local
	hs.set_meta("npc_id", kind)
	hs.set_meta("npc_kind", kind)
	hs.set_meta("handler", self)
	hs.set_meta("talkable", false)
	return hs

func _build_hooks() -> void:
	hook = _hotspot("Lunch table", Vector3(0.34, 0.26, 0.34), LOOK_TABLE, "lunch_table", self, TABLE_TOP + Vector3(0, 0.02, 0))
	hook.walk_to = bureau.global_transform * (TABLE_TOP + Vector3(0.0, 0.0, 1.6))
	door_hook = _hotspot("Bureau door", Vector3(0.40, 0.36, 0.30), LOOK_DOOR, "bureau_door", self, Vector3(0.0, 0.13, 0.30))
	door_hook.walk_to = bureau.global_transform * (Vector3(0.0, 0.0, 0.2775) + Vector3(0.0, 0.0, 1.9))
	if crab:
		crab_hook = _hotspot("Thomasina Pâris", Vector3(0.2, 0.18, 0.2), LOOK_THOMASINA, "receptionist", crab, Vector3(0, 0.08, 0))
		crab_hook.set_meta("talkable", true)
		crab_hook.set_meta("npc_id", "BureauCrab_Thomasina")

## A click on the lunch table or the Bureau door (the hands-free ask). Always brings her out, again and again:
## inside -> she sets out with the last form asked for (a bare walk, no card, if none yet); on her way back -> she turns
## round; already out -> a line. Watcher's flow can listen to `summoned` or call receptionist_play() itself.
func summon(source: String) -> Array:
	summoned.emit(source)
	if crab == null: return []
	match state:
		"inside", "back":
			deliver(last_form)   # last_form is "" until a form was asked for: a bare walk, never an invented card
			return [USE_DOOR if source == "door" else USE_TABLE]
		_:
			return [USE_DOOR_BUSY] if state == "out" else [LOOK_DOOR_OUT]

func table_world() -> Vector3:
	return bureau.global_transform * TABLE_TOP

func crab_world() -> Vector3:
	return crab.global_position if crab else Vector3.INF

# ------------------------------------------------------------ the walk
func _lunch_busy() -> bool:
	return bureau != null and float(bureau.get("_lunch_t")) >= 0.0

func _hold_lunch() -> void:
	if bureau != null and bureau.get("lunch_in") != null:
		bureau.set("lunch_in", maxf(float(bureau.get("lunch_in")), 8.0))

## Bring a notecard out to the table. "" = a bare walk (she comes out and waits, no card, nothing announced: what a
## click does before Watcher's flow has asked for a form). false if the form is unknown or she is already out.
## Re-summon: on her way back in she turns round and comes out again once she is home.
func deliver(form_id := "form8") -> bool:
	if crab == null or (form_id != "" and not FORMS.has(form_id)): return false
	if form_id != "": last_form = form_id
	if state == "back":
		trip_form = form_id
		queued = "deliver"
		return true
	if state != "inside": return false
	trip_form = form_id
	if form_id != "":
		form = form_id
		stamped = false
	if _lunch_busy():
		queued = "deliver"
		return true
	_start_out()
	return true

## Take the (signed) card back and stamp it. Walks out first if she had gone back in.
func collect() -> bool:
	if form == "" or card == null or stamped: return false
	if state == "at_table":
		_start_stamp()
		return true
	if state == "inside":
		if _lunch_busy():
			queued = "collect"
		else:
			queued = "collect_now"
			_start_out()
		return true
	queued = "collect"
	return true

func _start_out() -> void:
	state = "out"
	_i = 1
	_play(CLIP_WALK)

func _start_back() -> void:
	state = "back"
	_i = path.size() - 2
	_play(CLIP_WALK)

func _start_stamp() -> void:
	state = "stamping"
	_t = 0.0
	if crab: crab.rotation.y = _face_yaw(crab.position, TABLE_TOP)
	_play(CLIP_STAMP)

func _process(dt: float) -> void:
	if crab == null: return
	match state:
		"inside":
			if queued != "" and not _lunch_busy():
				var q := queued
				queued = ""
				if q == "deliver": _start_out()
				elif q.begins_with("collect"):
					queued = "collect_now"
					_start_out()
		"out":
			_hold_lunch()
			if _walk(dt, 1):
				state = "at_table"
				_t = 0.0
				crab.rotation.y = _face_yaw(crab.position, TABLE_TOP)
				_play(CLIP_IDLE)
				if trip_form != "":
					if card == null: _place_card()
					else: card_placed.emit(form)   # re-summoned with the card still on the table: say so again
					_card_delivered()
				if queued == "collect_now" or queued == "collect":
					queued = ""
					_start_stamp()
		"at_table":
			_hold_lunch()
			_t += dt
			if queued == "collect":
				queued = ""
				_start_stamp()
			elif card != null and not stamped and form != "" and GHHarbourPass.chain() != null and GHHarbourPass.spine_pass_given():
				_start_stamp()   # Watcher's flow gave the pass (I.harbour_pass): the stamp is only the visual
			elif _t >= WAIT_S:
				_start_back()   # no dead end: the card stays on the table
		"stamping":
			_hold_lunch()
			_t += dt
			if _t >= STAMP_S:
				stamped = true
				_mark_stamped()
				card_stamped.emit(form)
				_start_back()
		"back":
			_hold_lunch()
			if _walk(dt, -1):
				state = "inside"
				crab.rotation.y = _face_yaw(STATION, DOOR_IN + Vector3(0, 0, 0.3))
				_play(CLIP_IDLE)
				returned.emit()

## Move toward path[_i]; dir +1 out, -1 back. true when the end is reached.
func _walk(dt: float, dir: int) -> bool:
	var step := SPEED * dt
	while step > 0.0:
		if _i < 0 or _i >= path.size(): return true
		var tgt: Vector3 = path[_i]
		var d := tgt - crab.position
		var l := d.length()
		if l > 0.0005:
			crab.rotation.y = _side_yaw(crab.rotation.y, d)
		if l <= step:
			crab.position = tgt
			step -= l
			_i += dir
			if (dir > 0 and _i >= path.size()) or (dir < 0 and _i < 0): return true
		else:
			crab.position += d / l * step
			step = 0.0
	return false

## Crabs walk sideways (crab_lunch_route heading_note): local +X (or -X, whichever turns less) along the path.
static func _side_yaw(cur: float, d: Vector3) -> float:
	var a := atan2(-d.z, d.x)
	var b := a + PI
	return a if absf(wrapf(a - cur, -PI, PI)) <= absf(wrapf(b - cur, -PI, PI)) else wrapf(b, -PI, PI)

## Front = local +Z: face the point t.
static func _face_yaw(from: Vector3, t: Vector3) -> float:
	var d := t - from
	return atan2(d.x, d.z)

func _play(clip: String) -> void:
	if anim and anim.has_animation(clip) and anim.current_animation != clip:
		anim.play(clip, 0.25)

# ------------------------------------------------------------ the notecard
## Watcher's hooks (see the header). receptionist_play("8" / "12") is his call; we map the code to our form id.
func receptionist_play(code: Variant = "8") -> bool:
	var c := String(code)
	var id := "form" + c if not c.begins_with("form") else c
	if not FORMS.has(id) or crab == null: return false
	if state == "at_table" or state == "stamping":   # she is already out (re-summon / bare walk): hand it over now
		last_form = id
		trip_form = id
		form = id
		stamped = false
		if card == null: _place_card()
		else: card_placed.emit(form)
		_card_delivered()
		if state == "at_table": _t = 0.0   # a fresh 120 s
		return true
	if state == "out":   # on her way (bare walk): the card goes down on arrival
		last_form = id
		trip_form = id
		form = id
		stamped = false
		return true
	return deliver(id)

func _wire_watcher() -> void:
	var ch := GHHarbourPass.chain()
	if ch != null:
		ch.set("receptionist_play", Callable(self, "receptionist_play"))

func _card_delivered() -> void:
	var ch := GHHarbourPass.chain()
	if ch != null: ch.call("card_delivered")

func _place_card() -> void:
	card = Node3D.new()
	card.name = "FormCard_" + form
	add_child(card)
	card.position = TABLE_TOP
	card.rotation.y = deg_to_rad(8.0)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.075, 0.004, 0.052)
	mi.mesh = bm
	var m := StandardMaterial3D.new(); m.albedo_color = Color("#efe4cc"); m.roughness = 0.95
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(mi)
	var line := MeshInstance3D.new()   # the signature line marked X
	var lm := BoxMesh.new(); lm.size = Vector3(0.05, 0.001, 0.003)
	line.mesh = lm
	var lmat := StandardMaterial3D.new(); lmat.albedo_color = Color("#2a2219")
	line.material_override = lmat
	line.position = Vector3(0.004, 0.0025, 0.016)
	card.add_child(line)
	hook.look_text = LOOK_CARD % FORMS[form]
	card_placed.emit(form)

func _mark_stamped() -> void:
	if card == null: return
	var st := MeshInstance3D.new()
	st.name = "Stamp"
	var cm := CylinderMesh.new(); cm.top_radius = 0.011; cm.bottom_radius = 0.011; cm.height = 0.001
	st.mesh = cm
	var sm := StandardMaterial3D.new(); sm.albedo_color = Color("#7a2a22"); sm.roughness = 0.9
	st.material_override = sm
	st.position = Vector3(-0.02, 0.0026, -0.008)
	card.add_child(st)
	hook.look_text = LOOK_STAMPED

## For the item flow (A1-TH9) once the pass / permit has been handed over.
func clear_card() -> void:
	if card: card.queue_free()
	card = null
	form = ""
	stamped = false
	hook.look_text = LOOK_TABLE

func card_on_table() -> bool:
	return card != null

# ------------------------------------------------------------ verbs (GHNpcHooks.handle -> handler.interact)
func interact(kind: String, verb: String) -> Array:
	if kind == "lunch_table":
		if verb == "look": return [String(hook.look_text)]
		if verb == "use":
			if state == "inside" or state == "back":
				return summon("table")
			if card != null:
				card_used.emit(form)
				if GHAct1Chain.enabled():
					return GHAct1Chain.use_card(form)
				return [String(hook.look_text)]
			return [USE_EMPTY]
		return []
	if kind == "bureau_door":
		if verb == "look": return [LOOK_DOOR]
		if verb == "use": return summon("door")
		return []
	if kind == "receptionist":
		if verb == "look": return [LOOK_THOMASINA]
		if verb == "talk": return [TALK_THOMASINA]
		return []
	return []

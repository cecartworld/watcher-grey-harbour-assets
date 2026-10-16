extends Node3D
## Grey Harbour pier: wires the set, the Watcher, the dialogue box and the LLM together.
## Optional: run with `-- --autopilot --shots=/some/dir` for a scripted walk + conversation
## (used for screenshots, the gameplay video and the in-engine LLM test).

## Fires once per Watcher reply with the final, cleaned display text (1-4 lines joined by "\n"), after the
## dialogue box has started showing it. Preset lines (scripts/dialogue_runner.gd, the default), their barks, and in
## the llm_debug mode real LLM replies and canned fallbacks all fire it.
## This is the hook for voice/TTS (res://voice/watcher_voice.gd connects to it).
signal reply_ready(text: String)

## Grey Harbour v3 town (assets/town/town.glb, built from ../world-expansion/ by tools/blender/build_town.py).
## Its 12 lamps are unlit in the GLB; these few get a warm light and a glowing pane.
const TOWN_LAMPS_JSON := "res://assets/town/town_lamps.json"
const TOWN_LIT := ["GH_PF_PierHeadLamp_Dead_0", "GH_PF_PierHeadLamp_Dead_1", "GH_PF_StreetLamp_0", "GH_PF_StreetLamp_1",
	"GH_PF_StreetLamp_2", "GH_PF_StreetLamp_3", "GH_PF_StreetLamp_4", "GH_PF_LanternPost_Dead_0"]
const TOWN_SHADER := preload("res://shaders/town_period.gdshader")

const PIER_SHED := preload("res://scripts/pier_shed.gd")
const INTERIOR_DOOR := preload("res://scripts/interior_door.gd")
const DAY_NIGHT := preload("res://scripts/day_night.gd")
const MARKET_PIER := preload("res://scripts/market_pier.gd")
const PERIOD_DRESSING := preload("res://scripts/period_dressing.gd")
const BUREAU := preload("res://scripts/bureau_of_sand.gd")
const DIALOGUE_RUNNER := preload("res://scripts/dialogue_runner.gd")
const LOOK_V6 := preload("res://scripts/look_v6.gd")
const WHALE_CTRL := preload("res://scripts/whale_controller.gd")   # Ops' optional WhaleController (unmodified copy)
const MEAT_FLYER := preload("res://scripts/meat_clown_flyer.gd")
const WHALE_GLB := "res://assets/whale/whale_v6.glb"
const WHALE_BAND := "res://assets/whale/whale_band.json"
## v6: the sea plane is 260 m (Water node); the whale band (z -215..-170) lies beyond it, so a flat outer ring of the
## same water material runs out to here (water.gdshader fades the swell to flat at the plane's edge, no seam)
const SEA_OUTER := 380.0
const LANTERN_SHIFT := Vector3(0, 0, -42.0)   # move the lit lantern post to the far end, beside the Watcher
const COLLIDE_SKIP := ["Sloop", "Buoy", "Storehouse", "Headland", "MessageBottle", "Strap", "Stencil", "Gull"]

@onready var player: CharacterBody3D = $Player
@onready var view: Node3D = $View
@onready var watcher: Node3D = $Watcher
@onready var ui: CanvasLayer = $DialogueUI
@onready var llm: Node = $LLM
@onready var lantern: OmniLight3D = $Lantern
@onready var harbour: Node3D = $Harbour
@onready var ink_mat: ShaderMaterial = $Ink/Post.material

var near_watcher := false
var _lantern_base := 3.0
var _t := 0.0
var _ask_ms := 0
var _last_reply := ""
var _last_from_llm := false
var _user_args := {}
var _town_lights: Array[OmniLight3D] = []
var _town_v4 := false
var _ramps: Array[StaticBody3D] = []
var _safe_pos := Vector3.ZERO
var _safe_t := 0.0
var day_night: Node
var market: Node3D
var bureau: Node3D
var dialogue: Node   # scripts/dialogue_runner.gd: the Watcher's preset branching dialogue
var look: Node       # scripts/look_v6.gd: v6 ink / hatch / grain post pass, sky, thinner fog (F8 toggles v5 <-> v6)
var whale: Node3D    # Ops' WhaleController (scripts/whale_controller.gd) + the spout (_setup_whale)
## v6 cliff stairs: "v6" = Ops' COL_V6_FlightRamp_* / StairTopApron_* only (the runtime ramps and apron are not built),
## "both" = v5 runtime ramps + apron on top of Ops' v6 bodies (they overlap at almost the same slope). `-- --stairs=both`
var stair_mode := "v6"
var _town_glow_mat: StandardMaterial3D   # v6.1 TownGlow_* chunks (bulbs)
var _town_glow_tris := 0
var interior_door: Node3D  # scripts/interior_door.gd: plaza Tavern door -> INT_TAVERN (own scene, pocket offset)
var times_door: Node3D     # v6.2: quay Times door (x 15.18) -> INT_TIMES, pocket (700, 0, 0)
var arcade_door: Node3D    # v6.2: quay Arcade door (x -15.215) -> INT_ARCADE + Salvoltar, pocket (800, 0, 0)
var interior_doors: Array = []
var indoors_lock := false  # true while an interior is shown: the street fog / sea systems leave the environment alone


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		_user_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	stair_mode = String(_user_args.get("stairs", stair_mode))
	_setup_harbour()
	_setup_town()
	_setup_pier_shed()
	_setup_psycorp()
	# v5: THE BUREAU OF SAND on the shingle beach (crab clerks, lunch breaks, peek inside)
	bureau = Node3D.new()
	bureau.name = "BureauOfSand"
	bureau.set_script(BUREAU)
	add_child(bureau)
	bureau.build(player, float(_user_args.get("lunch_in", "-1")))
	_lighthouse_peninsula()
	_safe_pos = player.global_position
	# game clock: morning / noon / twilight / dark (twilight first); drives sky, light, fog and HarbourAudio
	day_night = DAY_NIGHT.new()
	day_night.name = "DayNight"
	add_child(day_night)
	var wm := (($Water as MeshInstance3D).mesh as PrimitiveMesh).material as ShaderMaterial
	day_night.setup($WorldEnvironment.environment, $Moon, ink_mat, wm, String(_user_args.get("tod", "twilight")))
	if _user_args.has("period_seconds"):
		day_night.period_seconds = float(_user_args["period_seconds"])
	day_night.period_changed.connect(market.set_period)
	market.set_period(day_night.period)
	# v6 look (Ops' Blender compositor look approximated in game); `-- --look=v5` starts with the v5 look, F8 toggles
	look = LOOK_V6.new()
	look.name = "LookV6"
	add_child(look)
	look.setup($WorldEnvironment.environment, $View/Camera, ink_mat, String(_user_args.get("look", "v6")) != "v5",
		int(_user_args.get("ink_quality", "1")))
	_setup_sea_ring()
	_setup_whale()
	_hook_gull_cries()
	# the Watcher's preset dialogue (res://dialogue/watcher.json); [dialogue] llm_debug=true brings back the LLM box
	dialogue = DIALOGUE_RUNNER.new()
	dialogue.name = "DialogueRunner"
	add_child(dialogue)
	dialogue.setup(self, ui, watcher, player, day_night)
	ui.choice_picked.connect(dialogue.pick)
	ui.speak_requested.connect(func() -> void:   # touch / mouse: tap the "speak" prompt instead of E
		if near_watcher and not ui.is_open:
			_open_dialogue.call_deferred())
	watcher.look_target = player
	watcher.player_near.connect(_on_player_near)
	ui.submitted.connect(_on_submitted)
	ui.closed.connect(_on_dialogue_closed)
	llm.reply_ready.connect(_on_reply)
	# v6.1: the plaza Tavern door opens into Ops' INT_TAVERN interior (its own scene, loaded in the background)
	# v6.2: the quay Times and Arcade doors too, each room in its own pocket 100 m apart (one interior at a time)
	interior_door = _add_interior_door("InteriorDoor", "INT_TAVERN", "res://scenes/int_tavern.tscn",
		Vector3(-0.065, 0.0, 34.1), Vector3(600, 0, 0), "the Tavern", "IntTavern")
	# door faces = the exterior colliders in front of Ops' measured leaves (GH_COL_GreyHarbourTimes z 26.31,
	# GH_COL_Tavern z 26.40); x = Ops' measured door centres 15.18 / -15.215 (not the briefs' 15.4 / -15.5)
	times_door = _add_interior_door("InteriorDoorTimes", "INT_TIMES", "res://scenes/int_times.tscn",
		Vector3(15.18, 0.0, 26.31), Vector3(700, 0, 0), "the Grey Harbour Times", "IntTimes")
	arcade_door = _add_interior_door("InteriorDoorArcade", "INT_ARCADE", "res://scenes/int_arcade.tscn",
		Vector3(-15.215, 0.0, 26.40), Vector3(800, 0, 0), "the Grey Harbour Arcade", "IntArcade")
	# CEC: the MEAT Clown Convention is a rare Tavern event, off by default (flags in the dialogue runner's store)
	dialogue.flag_set.connect(func(f: String) -> void:
		if f.begins_with("meat_clown"):
			_apply_meat_clown())
	interior_door.entered_interior.connect(_on_tavern_entered)
	interior_door.left_interior.connect(_on_tavern_left)
	if _user_args.has("meat_clown"):   # debug: -- --meat_clown=1 / =0 (F9 toggles in game)
		set_meat_clown_event(String(_user_args["meat_clown"]) != "0", true)
	day_night.period_changed.connect(func(per: String) -> void:
		for d in interior_doors:
			if d.interior:
				d.interior.set_period(per))
	day_night.period_changed.connect(_on_period_meat_clown)
	_start_meat_clown()
	if _user_args.has("v6tour"):
		_v6_tour.call_deferred()
	elif _user_args.has("v5tour"):
		_v5_tour.call_deferred()
	elif _user_args.has("autopilot"):
		_autopilot.call_deferred()
	elif _user_args.has("still_z"):
		_still.call_deferred()


func _setup_harbour() -> void:
	var lantern_post: MeshInstance3D = null
	for n in harbour.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name == "GH_PF_LanternPost":
			lantern_post = mi
			mi.global_position += LANTERN_SHIFT
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# the restyled Polyfork colours live in COLOR_0; glTF has no flag for that, so switch it on
		for i in mi.mesh.get_surface_count():
			var m := mi.get_active_material(i)
			if m is StandardMaterial3D:
				var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.vertex_color_use_as_albedo = true
				sm.vertex_color_is_srgb = false
				mi.set_surface_override_material(i, sm)
	# The set GLB bakes the lantern into vertex colour only (no emissive glass), so add a glowing
	# pane inside the hanging lantern (measured from the mesh: x 0.73-1.3, y 1.44-2.46 at z -0.6)
	# and put the one warm light there.
	if lantern_post:
		var p: Vector3 = lantern_post.global_transform * Vector3(1.0, 1.93, -0.6)
		lantern.global_position = p
		var glass := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.3, 0.44, 0.3)
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(1.0, 0.5, 0.16)
		gm.emission_enabled = true
		gm.emission = Color(1.0, 0.42, 0.1)
		gm.emission_energy_multiplier = 3.2
		bm.material = gm
		glass.mesh = bm
		glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(glass)
		glass.global_position = p
		print("[main] lantern light at ", p)
	_lantern_base = lantern.light_energy
	# the rope rails and the seaward end of the pier (deck top is y = 0, x within +-1.39, z -46..16). v5: the deck
	# itself collides through Ops' COL_V5_PierMain_Deck (assets/town/town_colliders_v5.glb), so the old box is gone.
	# west rail: split at the shed landing (z -24.6..-26.9, see scripts/pier_shed.gd)
	_box(Vector3(-1.42, 0.7, -36.5), Vector3(0.12, 1.4, 19.0))
	_box(Vector3(-1.42, 0.7, -4.0), Vector3(0.12, 1.4, 40.0))
	# east rail: split at the Market pier junction (z 2.75..9.25, see scripts/market_pier.gd)
	_box(Vector3(1.42, 0.7, -21.6), Vector3(0.12, 1.4, 48.8))
	_box(Vector3(1.42, 0.7, 12.6), Vector3(0.12, 1.4, 6.8))
	_box(Vector3(0, 0.7, -46.1), Vector3(2.9, 1.4, 0.2))
	# (no wall at the landward end, z = 16: the pier runs on into the v3 town; see _setup_town)
	# simple box colliders for the props standing on the deck
	var count := 0
	for n in harbour.find_children("GH_*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var skip := not (mi.name.begins_with("GH_PF_") or mi.name == "GH_TelephoneBooth")
		for s in COLLIDE_SKIP:
			if mi.name.contains(s):
				skip = true
		if skip:
			continue
		var bb: AABB = mi.global_transform * mi.get_aabb()
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = bb.size * Vector3(0.9, 1.0, 0.9)
		cs.shape = box
		body.add_child(cs)
		add_child(body)
		body.global_position = bb.get_center()
		count += 1
	print("[main] prop colliders: ", count)
	# the Market pier: a booth-lined branch off the east side (round 3)
	market = Node3D.new()
	market.name = "MarketPier"
	market.set_script(MARKET_PIER)
	add_child(market)
	market.build(harbour)


## The storehouse beside the pier. v6.1 bakes Ops' shack (V61_PierShack_*: gangway, oxblood door, hood, rope
## split, 7 colliders, DOOR_PierShack) on the same spot as our runtime PierShed, so only one is kept: with the
## baked shack present we keep Ops' (its colliders are walker-tested; build_town.py paints its door our red
## #752b1f) and add only our lit lantern beside its door. Older deliveries (no COL_V61_PierShack_*) get the full
## runtime PierShed: plank landing, rope cut, door, hood and lantern. `-- --pier_shed=runtime` forces ours.
var pier_shed_mode := ""
func _setup_pier_shed() -> void:
	var cols := get_node_or_null("TownColliders")
	var baked := cols != null and cols.find_children("*V61_PierShack*", "StaticBody3D", true, false).size() > 0
	if String(_user_args.get("pier_shed", "")) == "runtime":
		baked = false
		if cols:
			for b in cols.find_children("*V61_PierShack*", "StaticBody3D", true, false):
				b.get_parent().remove_child(b)
				b.queue_free()
	var shed := Node3D.new()
	shed.name = "PierShed"
	shed.set_script(PIER_SHED)
	add_child(shed)
	if baked:
		shed.build_lantern_only()
		pier_shed_mode = "v61_baked+lantern"
	else:
		shed.build(harbour)
		pier_shed_mode = "runtime"
	print("[main] pier shed: ", pier_shed_mode)


## v6.1 PSY-CORP rig on the horizon (Ops' scripts/psycorp_rig.gd: vertex colour on, out of the scene fog, faded by
## distance itself). We keep its fade colour on the current fog colour (so at night it fades into the dark, not to
## a grey ghost) and push the lit windows / sign / beacon up after dark so they read from the beach and the piers.
var psycorp: Node3D
# ------------------------------------------------------------------ MEAT Clown event (saveable flags)
## Flags live in the dialogue runner's store (user://watcher_dialogue_state.json, saved on every change):
##   meat_clown_flyer_found   the player has picked up the MEAT Clown flyer washed up on the beach
##   meat_clown_event_active  the Tavern is dressed for the MEAT Clown Convention (EVENT_MeatClown shown)
##   meat_clown_event_seen    the player has been inside the Tavern while the event was on
## Flow (Ops' interiors/NOTES.md): the flyer lies at one of FLYER_Spot_A/B/C on the beach until it is picked up
## (scripts/meat_clown_flyer.gd: walk onto it or tap it; the flyer is shown full screen) -> meat_clown_flyer_found.
## The Convention then starts on the next Tavern visit or after dark (picked up after dark: at once)
## -> meat_clown_event_active. Entering the Tavern while it is on -> meat_clown_event_seen. The Convention is over
## at the next change of period after it was seen (or on the next start), once you are out of the Tavern; with
## meat_clown_event_seen set it never comes back (CEC: rare; the 3rd Annual Company Party is another event, not
## built). Debug: `-- --meat_clown=1|0` and F9 force it on / off; a forced Convention neither ends by itself nor
## marks meat_clown_event_seen. `-- --flyer_spot=A|B|C` picks the spot, `-- --flyer=0` leaves the flyer out.
const MEAT_CLOWN_FLAGS := ["meat_clown_flyer_found", "meat_clown_event_active", "meat_clown_event_seen"]
var meat_clown_forced := false
var meat_clown_flyer: Node3D      # scripts/meat_clown_flyer.gd while the flyer is on the beach
var _meat_end_pending := false


func meat_clown_event_active() -> bool:
	return dialogue != null and dialogue.flags.get("meat_clown_event_active", false)


func _meat_flag(f: String) -> bool:
	return dialogue != null and bool(dialogue.flags.get(f, false))


func set_meat_clown_event(on: bool, forced := false) -> void:
	meat_clown_forced = forced and on
	if dialogue:
		dialogue.set_flag("meat_clown_event_active", on)
	_apply_meat_clown()


func _start_meat_clown() -> void:
	# a Convention that was seen before the last quit is over
	if _meat_flag("meat_clown_event_active") and _meat_flag("meat_clown_event_seen") and not meat_clown_forced:
		set_meat_clown_event(false)
	if not _meat_flag("meat_clown_flyer_found") and String(_user_args.get("flyer", "1")) != "0":
		spawn_meat_clown_flyer(String(_user_args.get("flyer_spot", "")))


func spawn_meat_clown_flyer(spot := "") -> Node3D:
	if meat_clown_flyer and is_instance_valid(meat_clown_flyer):
		meat_clown_flyer.queue_free()
	meat_clown_flyer = Node3D.new()
	meat_clown_flyer.name = "MeatClownFlyer"
	meat_clown_flyer.set_script(MEAT_FLYER)
	add_child(meat_clown_flyer)
	meat_clown_flyer.setup(self, player, spot)
	return meat_clown_flyer


## called by the flyer when it is picked up (after the inspect view opens)
func found_meat_clown_flyer() -> void:
	if dialogue:
		dialogue.set_flag("meat_clown_flyer_found")
	_check_meat_clown_trigger("flyer")


## reason: "flyer" (just picked up), "tavern" (entering the Tavern) or "period" (the game clock moved on)
func _check_meat_clown_trigger(reason := "") -> void:
	if dialogue == null or not _meat_flag("meat_clown_flyer_found") or _meat_flag("meat_clown_event_seen"):
		return
	if _meat_flag("meat_clown_event_active"):
		return
	var dark := day_night != null and String(day_night.period) == "dark"
	if reason == "tavern" or (dark and reason in ["flyer", "period"]):
		print("[meat_clown] the MEAT Clown Convention is on (%s)" % reason)
		set_meat_clown_event(true)


func _apply_meat_clown() -> void:
	var it: Node = interior_door.interior if interior_door else null
	if it and it.has_method("set_meat_clown_event"):
		it.set_meat_clown_event(meat_clown_event_active())


func _on_tavern_entered() -> void:
	_check_meat_clown_trigger("tavern")
	_apply_meat_clown()
	if meat_clown_event_active() and dialogue and not meat_clown_forced:
		dialogue.set_flag("meat_clown_event_seen")


func _on_tavern_left() -> void:
	if _meat_end_pending:
		_end_meat_clown()


func _on_period_meat_clown(_per: String) -> void:
	if meat_clown_event_active() and _meat_flag("meat_clown_event_seen") and not meat_clown_forced:
		if interior_door and interior_door.inside:
			_meat_end_pending = true   # not while you are at the party: when you leave
		else:
			_end_meat_clown()
	else:
		_check_meat_clown_trigger("period")


func _end_meat_clown() -> void:
	_meat_end_pending = false
	print("[meat_clown] the MEAT Clown Convention is over")
	set_meat_clown_event(false)


func _add_interior_door(nm: String, prefix: String, scene: String, door: Vector3, pocket: Vector3, title: String, node_nm: String) -> Node3D:
	var d: Node3D = INTERIOR_DOOR.new()
	d.name = nm
	d.configure(prefix, scene, door, pocket, title, node_nm)
	add_child(d)
	d.setup(self, player, view)
	interior_doors.append(d)
	return d


func _setup_psycorp() -> void:
	const PSY := "res://scripts/psycorp_rig.gd"
	if not ResourceLoader.exists(PSY) or not ResourceLoader.exists("res://assets/psycorp/psycorp_rig_v6.glb"):
		return
	psycorp = Node3D.new()
	psycorp.name = "PsyCorpRig"
	psycorp.set_script(load(PSY))
	psycorp.set("glb_path", "res://assets/psycorp/psycorp_rig_v6.glb")
	add_child(psycorp)
	print("[main] PSY-CORP rig at ", psycorp.get("place"))


func _update_psycorp() -> void:
	if psycorp == null or not psycorp.is_inside_tree():
		return
	var env: Environment = $WorldEnvironment.environment
	psycorp.set("fog_color", env.fog_light_color)
	var lm: float = day_night.lamp_mul if day_night else 1.0
	var mats: Array = psycorp.get("_mats")
	for m in mats:
		var sm := m as StandardMaterial3D
		if sm and sm.emission_enabled:
			sm.emission_energy_multiplier = lerpf(1.0, 3.0, clampf(lm, 0.0, 1.0))


func _setup_town() -> void:
	var town := get_node_or_null("Town")
	if town == null:
		return
	# one shared period material for the whole town (vertex-colour palette + procedural detail by vertex alpha)
	var town_mat := ShaderMaterial.new()
	town_mat.shader = TOWN_SHADER
	for n in town.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, town_mat)
		# small stuff (props, nets, signs) fades out in the fog; ground and walls stay
		var nm := String(mi.name)
		if nm.begins_with("TownDressing"):
			mi.visibility_range_end = 55.0
			mi.visibility_range_end_margin = 8.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif nm.begins_with("TownSolid"):
			mi.visibility_range_end = 75.0
			mi.visibility_range_end_margin = 10.0
		elif nm.begins_with("TownGlow"):
			# v6.1: the Arcade marquee / canopy bulbs and the fortune board's lamps (Ops' *_Glow objects), lit warm;
			# _process scales them with the lamp clock (dim by day, bright after dark)
			if _town_glow_mat == null:
				_town_glow_mat = StandardMaterial3D.new()
				_town_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_town_glow_mat.albedo_color = Color(1.0, 0.78, 0.45)
				_town_glow_mat.emission_enabled = true
				_town_glow_mat.emission = Color(1.0, 0.62, 0.26)
			for i in mi.mesh.get_surface_count():
				mi.set_surface_override_material(i, _town_glow_mat)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 90.0
			mi.visibility_range_end_margin = 10.0
			_town_glow_tris += mi.mesh.get_faces().size() / 3
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	# (v5: the gaps between the pier deck and the sea-wall opening are now filled by Ops' stone wall joint and its
	# parapet cheeks, COL_V5_PierMain_WallJoint / _Cheek_W / _Cheek_E, so the stand-in boxes are gone)
	# warm lamps
	var f := FileAccess.open(TOWN_LAMPS_JSON, FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	_town_v4 = data.get("version", "") == "v4"
	if _town_v4:
		# Grey Harbour v4: Ops' colliders (143 convex boxes / 37.5 deg stair ramps / stair-top ramp + the land
		# trimesh), instanced at identity like the town. They replace the v3 trimesh chunks and the stand-ins below.
		var cpath: String = data.get("colliders", "")
		var cscene := load(cpath) as PackedScene if cpath != "" else null
		if cscene:
			var cols := cscene.instantiate()
			cols.name = "TownColliders"
			add_child(cols)
			var v6cols := cols.find_children("*V6_FlightRamp*", "StaticBody3D", true, false).size()
			print("[main] town colliders (%s): %d bodies, %d v6 flight ramps, stairs=%s" % [data.get("world", "v5"),
				cols.find_children("*", "StaticBody3D", true, false).size(), v6cols, stair_mode])
			if v6cols == 0:
				stair_mode = "both"   # pre-v6 colliders: the runtime ramps are the only stair fix
			_flatten_landings(cols)
			# Ops' colliders still carry the retired telephone pole's hull (its mesh is gone; period_dressing.gd
			# builds the period line with its own colliders): drop it so nobody walks into an invisible post
			for b in cols.find_children("*TelephonePole*", "StaticBody3D", true, false):
				b.get_parent().remove_child(b)
				b.queue_free()
			if stair_mode != "v6":
				_stair_top_apron(cols)   # v6: Ops' COL_V6_StairTopApron_S / _E cover the lip's south and east sides
		else:
			push_warning("v4 town colliders missing: " + cpath)
	# cliff stairs (v3 only): the stepped flights don't collide; one invisible ramp per flight, floor to landing
	for st in ([] if _town_v4 else data.get("stairs", [])):
		var lo := Vector3(st["low"][0], st["low"][1], st["low"][2])
		var hi := Vector3(st["high"][0], st["high"][1], st["high"][2])
		var dirx := signf(hi.x - lo.x)
		lo.x -= dirx * 0.5           # start half a metre out on the lower floor: eases the slope to ~40 deg
		# end a hair above the landing, just past its edge, so the capsule never meets the landing's lip
		_ramp(lo, hi + Vector3(dirx * 0.06, 0.09, 0), float(st["width"]))
	for ld in ([] if _town_v4 else data.get("landings", [])):   # flat stand-ins for the (non-colliding) landing decks, top at deck height
		_box(Vector3(ld["center"][0], float(ld["center"][1]) - 0.1, ld["center"][2]), Vector3(ld["size"][0], 0.2, ld["size"][1]))
	if not _town_v4 and data.get("stairs", []).size() == 3:
		# guard walls on the cliff side of the landings + behind the top flight (the terrain there doesn't collide)
		_box(Vector3(-7.1, 4.7, 45.3), Vector3(2.0, 2.0, 0.12))
		_box(Vector3(-12.9, 8.7, 46.55), Vector3(2.0, 2.0, 0.12))
		_box(Vector3(-11.2, 6.0, 48.9), Vector3(6.4, 12.0, 4.8))
	for l in data.get("lamps", []):
		if not TOWN_LIT.has(l["name"]):
			continue
		var p := Vector3(l["pos"][0], l["pos"][1], l["pos"][2])
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.6, 0.28)
		light.light_energy = 2.2
		light.omni_range = 9.0
		light.omni_attenuation = 1.4
		light.shadow_enabled = false
		add_child(light)
		light.global_position = p
		_town_lights.append(light)
		var pane := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.22, 0.3, 0.22)
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(1.0, 0.55, 0.2)
		gm.emission_enabled = true
		gm.emission = Color(1.0, 0.45, 0.12)
		gm.emission_energy_multiplier = 4.0
		bm.material = gm
		pane.mesh = bm
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pane)
		pane.global_position = p
	print("[main] town: %d lamps lit, glow chunks %d tris" % [_town_lights.size(), _town_glow_tris])
	_build_dressing.call_deferred()


## Telephone line (+ the retired Arcade awning, off: v6's timber canopy replaces it) (scripts/period_dressing.gd): built once the colliders can be raycast.
func _build_dressing() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var d := Node3D.new()
	d.name = "PeriodDressing"
	d.set_script(PERIOD_DRESSING)
	add_child(d)
	d.build()


# ---------------------------------------------------------------- v6: outer sea, whale, landing-gull cries

## Flat ring of sea from the 260 m Water plane out to SEA_OUTER (one draw, ~1.2k tris, same material as the Water,
## so day/night colours follow). water.gdshader fades the swell out toward the plane's edge, so both meet flat.
func _setup_sea_ring() -> void:
	var w := $Water as MeshInstance3D
	var pm := w.mesh as PlaneMesh
	var c := w.global_position
	var hx := pm.size.x * 0.5
	var hz := pm.size.y * 0.5
	var R := SEA_OUTER
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	# four rectangles around the inner plane: south, north (full width), west, east (inner depth only)
	var rects := [[-R, R, -R, -hz], [-R, R, hz, R], [-R, -hx, -hz, hz], [hx, R, -hz, hz]]
	for rc in rects:
		var nx := maxi(1, int(ceil((rc[1] - rc[0]) / 24.0)))
		var nz := maxi(1, int(ceil((rc[3] - rc[2]) / 24.0)))
		for i in nx:
			for j in nz:
				var x0: float = lerpf(rc[0], rc[1], float(i) / nx)
				var x1: float = lerpf(rc[0], rc[1], float(i + 1) / nx)
				var z0: float = lerpf(rc[2], rc[3], float(j) / nz)
				var z1: float = lerpf(rc[2], rc[3], float(j + 1) / nz)
				for v in [Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1)]:
					st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.name = "SeaRing"
	mi.mesh = st.commit()
	mi.material_override = pm.material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = c


## Ops' humpback (whale/whale_v6.glb) on the open-sea band (whale_band.json, z -215..-170, clear of piers, berths and
## lanes), driven by Ops' optional WhaleController: an appearance every 150-360 s (first after `-- --whale_in=S`,
## default 40 s), Blow -> FlukeDive / Surface / the odd Breach. The env fog would hide it completely at 124-169 m, so
## its materials skip the fog and the controller fades it by distance instead (manual_fog_density, a fogged
## silhouette). The spout: Ops' alpha cards get an unshaded, alpha-blended, shadowless material, plus a cheap
## CPUParticles3D puff on the `spout` bone each time the cards open (Blow).
var _spout_bone := -1
var _spout_skel: Skeleton3D
var _spout_puff: CPUParticles3D
var _spout_open := false
var _spout_mat: StandardMaterial3D


func _setup_whale() -> void:
	if not ResourceLoader.exists(WHALE_GLB):
		push_warning("whale missing: " + WHALE_GLB)
		return
	whale = WHALE_CTRL.new()
	whale.name = "Whale"
	whale.set("whale_scene", load(WHALE_GLB))
	whale.set("band_path", WHALE_BAND)
	whale.set("manual_fog_density", float(_user_args.get("whale_fog", "0.0062")))
	whale.set("first_delay", float(_user_args.get("whale_in", "40")))
	whale.set("max_visible_distance", 340.0)
	add_child(whale)
	var w: Node3D = whale.get("whale")
	if w == null:
		return
	_spout_mat = StandardMaterial3D.new()
	_spout_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spout_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spout_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_spout_mat.disable_fog = true
	_spout_mat.albedo_color = Color(0.86, 0.87, 0.89, 0.45)
	_spout_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	for m in w.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if mat and String(mat.resource_name).contains("Spout"):
				mi.set_surface_override_material(i, _spout_mat)
			elif mat is StandardMaterial3D:
				var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.disable_fog = true
				sm.roughness = maxf(sm.roughness, 0.7)
				mi.set_surface_override_material(i, sm)
	for sk in w.find_children("*", "Skeleton3D", true, false):
		_spout_skel = sk
	if _spout_skel:
		_spout_bone = _spout_skel.find_bone("spout")
	if _spout_bone >= 0:
		var att := BoneAttachment3D.new()
		att.bone_idx = _spout_bone
		_spout_skel.add_child(att)
		_spout_puff = CPUParticles3D.new()
		_spout_puff.emitting = false
		_spout_puff.one_shot = true
		_spout_puff.amount = 18
		_spout_puff.lifetime = 2.4
		_spout_puff.explosiveness = 0.55
		_spout_puff.direction = Vector3(0, 1, 0)
		_spout_puff.spread = 14.0
		_spout_puff.initial_velocity_min = 4.5
		_spout_puff.initial_velocity_max = 7.0
		_spout_puff.gravity = Vector3(0, -2.2, 0)
		_spout_puff.damping_min = 1.2
		_spout_puff.damping_max = 2.0
		_spout_puff.scale_amount_min = 0.8
		_spout_puff.scale_amount_max = 1.6
		var sc := Curve.new()
		sc.add_point(Vector2(0, 0.4))
		sc.add_point(Vector2(1, 2.2))
		_spout_puff.scale_amount_curve = sc
		var grad := Gradient.new()
		grad.set_color(0, Color(1, 1, 1, 0.75))
		grad.set_color(1, Color(1, 1, 1, 0.0))
		_spout_puff.color_ramp = grad
		var q := QuadMesh.new()
		q.size = Vector2(1.1, 1.1)
		var pm := StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		pm.vertex_color_use_as_albedo = true
		pm.disable_fog = true
		pm.albedo_color = Color(0.88, 0.89, 0.91, 0.5)
		var gt := GradientTexture2D.new()
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		var g2 := Gradient.new()
		g2.set_color(0, Color(1, 1, 1, 1))
		g2.set_color(1, Color(1, 1, 1, 0))
		gt.gradient = g2
		gt.width = 32
		gt.height = 32
		pm.albedo_texture = gt
		q.material = pm
		_spout_puff.mesh = q
		_spout_puff.local_coords = false
		att.add_child(_spout_puff)
	whale.connect("appeared", func(_w, seq, at): print("[whale] appears at (%.1f, %.1f): %s" % [at.x, at.z, ", ".join(seq)]))


## the cards are scaled to 0 outside Blow: puff once each time they open; fade spout and puff with the whale
func _update_spout() -> void:
	if _spout_bone < 0 or whale == null:
		return
	var w: Node3D = whale.get("whale")
	if w == null or not w.visible:
		_spout_open = false
		return
	var open := _spout_skel.get_bone_global_pose(_spout_bone).basis.get_scale().y > 0.15
	if open and not _spout_open:
		_spout_puff.restart()
		print("[whale] blow")
	_spout_open = open
	var cam := get_viewport().get_camera_3d()
	if cam:
		var a := clampf(exp(-float(whale.get("manual_fog_density")) * cam.global_position.distance_to(w.global_position)), 0.0, 1.0)
		_spout_mat.albedo_color.a = 0.6 * clampf(a * 1.6, 0.0, 1.0)
		((_spout_puff.mesh as QuadMesh).material as StandardMaterial3D).albedo_color.a = 0.5 * clampf(a * 1.6, 0.0, 1.0)


## Landing-gull cries. Ops' GullManager (node "GullManager", sibling of "Gulls" in main.tscn) emits gull_added /
## taken_over / food_eaten, and each SeagullController emits state_changed / fled / food_eaten. The existing gull
## audio is gulls.gd's positional CC0 cries (Gulls._cry_from); HarbourAudio only has its ambient bed. So a cry
## goes out through gulls.gd on TAKEOFF, FLEE and the start of LAND (throttled), without editing gulls.gd.
## Fallback only: HarbourAudio (audio/harbour_audio.gd _hook_gulls) does the cries when present (see below).
var gull_cries_enabled := true
var _gull_cry_t := -10.0
var gull_cry_count := 0


func _hook_gull_cries() -> void:
	var gm := get_node_or_null("GullManager")
	if gm == null:
		return
	# Cornelius's HarbourAudio cries on GullManager's taken_over / gull_ate / gull_fled (scripts/gull_manager_v6.gd
	# relays the last two): when it is there, this fallback stays quiet so a bird never cries twice
	var ha := get_node_or_null("/root/HarbourAudio")
	if ha and ha.has_method("_hook_gulls"):
		gull_cries_enabled = false
	gm.gull_added.connect(func(g): g.state_changed.connect(_on_gull_state))
	for g in gm.get("gulls"):
		g.state_changed.connect(_on_gull_state)


func _on_gull_state(g: Node3D, _old: String, new_state: String) -> void:
	if not gull_cries_enabled or not new_state in ["TAKEOFF", "FLEE", "LAND"]:
		return
	if _t - _gull_cry_t < 2.5 or (new_state == "LAND" and randf() > 0.5):
		return
	_gull_cry_t = _t
	gull_cry_count += 1
	var gulls := get_node_or_null("Gulls")
	if gulls and gulls.has_method("_cry_from"):
		gulls._cry_from(g, -2.0 if new_state != "LAND" else -6.0)
	else:
		print("[gulls] cry stub: %s %s" % [g.name, new_state])   # no gull audio in the scene: signal only


func _physics_process(delta: float) -> void:
	# fell off the quay or the water steps: drift back to the last solid ground
	_safe_t += delta
	if player.is_on_floor() and _safe_t > 0.5:
		_safe_t = 0.0
		_safe_pos = player.global_position
	if player.global_position.y < -3.0:
		player.global_position = _safe_pos + Vector3(0, 0.3, 0)
		player.velocity = Vector3.ZERO


## v4's stair-landing colliders are convex hulls of the plank decks (cleats, chamfered edges): the capsule
## catches on the hull's sloped rim where a flight meets a landing. Swap each for a plain box with the same
## footprint and top height (the 37.5 deg flight ramps end flush with that top).
var _landing_tops: Array[float] = []


func _flatten_landings(cols: Node) -> void:
	for b in cols.find_children("*StairLanding*", "StaticBody3D", true, false):
		var body := b as StaticBody3D
		var bb := AABB()
		var first := true
		for c in body.find_children("*", "CollisionShape3D", true, false):
			var cs := c as CollisionShape3D
			if cs.shape is ConvexPolygonShape3D:
				for p in (cs.shape as ConvexPolygonShape3D).points:
					var w: Vector3 = cs.global_transform * p
					if first:
						bb = AABB(w, Vector3.ZERO)
						first = false
					else:
						bb = bb.expand(w)
		if first:
			continue
		body.get_parent().remove_child(body)
		body.queue_free()
		var top := bb.end.y
		_box(Vector3(bb.get_center().x, top - 0.15, bb.get_center().z), Vector3(bb.size.x, 0.3, bb.size.z))
		print("[main] landing collider flattened: %s top %.2f" % [body.name, top])
		_landing_tops.append(top)
	# the v4 flight hulls meet the flat landings with a small lip the capsule's round foot reads as a wall:
	# swap each for an invisible ramp from its low end to just over the landing it serves (as in v3).
	# v6: Ops' COL_V6_FlightRamp_0/1/2 are those ramps (one smooth ~37.8 deg ramp per flight, flush with the landing
	# tops), so in stair_mode "v6" the stepped hulls are simply dropped and no runtime ramp is built.
	for b in cols.find_children("*CliffStair*", "StaticBody3D", true, false):
		if stair_mode == "v6":
			b.get_parent().remove_child(b)
			b.queue_free()
			print("[main] stair flight %s -> dropped (Ops' v6 flight ramp covers it)" % b.name)
			continue
		var body := b as StaticBody3D
		var pts: Array[Vector3] = []
		for c in body.find_children("*", "CollisionShape3D", true, false):
			var cs := c as CollisionShape3D
			if cs.shape is ConvexPolygonShape3D:
				for p in (cs.shape as ConvexPolygonShape3D).points:
					pts.append(cs.global_transform * p)
		if pts.size() < 4:
			continue
		var bb := AABB(pts[0], Vector3.ZERO)
		for p in pts:
			bb = bb.expand(p)
		var hix := 0.0
		var n := 0
		for p in pts:
			if p.y > bb.end.y - 0.05:
				hix += p.x
				n += 1
		hix /= n
		var dirx := 1.0 if hix > bb.get_center().x else -1.0
		var lox := bb.position.x if dirx > 0.0 else bb.end.x
		var hx := bb.end.x if dirx > 0.0 else bb.position.x
		var loy := -INF
		for p in pts:
			if absf(p.x - lox) < 0.05:
				loy = maxf(loy, p.y)
		var hy := bb.end.y
		for t in _landing_tops:
			if absf(t - hy) < 0.35:
				hy = t
		var zc := bb.get_center().z
		body.get_parent().remove_child(body)
		body.queue_free()
		# v5: the ramp starts at the flight's own foot (it used to run 0.5 m further out, which left a 0.2-0.3 m
		# side wall right where the Sailor's route turns onto the bottom flight); ~37.5 deg, still floor for everyone
		_ramp(Vector3(lox - dirx * 0.05, loy - 0.03, zc), Vector3(hx + dirx * 0.06, hy + 0.09, zc), bb.size.z)
		print("[main] stair flight %s -> ramp x %.2f..%.2f y %.2f..%.2f" % [body.name, lox, hx, loy, hy])


## v5 (2 Oct 2026): the lookout's stair-top lip (GH_COL_StairTopLip, top 13.16) stands 0.2-0.36 m proud of the
## cliff-top land on its south and east sides, where the Sailor's route (and the player) come back from the lookout
## bench; the NPC hung there on climb assists. A sloped convex apron (top = the lip's top, foot 0.9 m out and buried
## below the land) turns those two edges into a ~30 deg slope. The north (stair ramp) and west sides are unchanged.
func _stair_top_apron(cols: Node) -> void:
	for b in cols.find_children("*StairTopLip*", "StaticBody3D", true, false):
		var bb := AABB()
		var first := true
		for c in (b as Node).find_children("*", "CollisionShape3D", true, false):
			var cs := c as CollisionShape3D
			if cs.shape is ConvexPolygonShape3D:
				for p in (cs.shape as ConvexPolygonShape3D).points:
					var w: Vector3 = cs.global_transform * p
					bb = AABB(w, Vector3.ZERO) if first else bb.expand(w)
					first = false
		if first:
			continue
		var top := bb.end.y
		var out := 0.9
		var foot := top - 0.5
		var x0 := bb.position.x
		var x1 := bb.end.x
		var z0 := bb.position.z
		var z1 := bb.end.z
		var pts := PackedVector3Array([
			Vector3(x0, top, z0), Vector3(x1, top, z0), Vector3(x1, top, z1), Vector3(x0, top, z1),
			Vector3(x0, foot, z0), Vector3(x1 + out, foot, z0), Vector3(x1 + out, foot, z1 + out), Vector3(x0, foot, z1 + out)])
		var shape := ConvexPolygonShape3D.new()
		shape.points = pts
		var body := StaticBody3D.new()
		body.name = "StairTopApron"
		var cs2 := CollisionShape3D.new()
		cs2.shape = shape
		body.add_child(cs2)
		add_child(body)
		print("[main] stair-top apron: lip top %.2f, x %.2f..%.2f z %.2f..%.2f, foot %.2f m out" % [top, x0, x1, z0, z1, out])


## Invisible ramp collider whose top surface runs from `a` to `b` (both on the walking surface).
func _ramp(a: Vector3, b: Vector3, width: float) -> void:
	var body := StaticBody3D.new()
	body.name = "StairRamp"
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	var d := b - a
	var th := 0.2
	box.size = Vector3(d.length(), th, width)
	cs.shape = box
	body.add_child(cs)
	add_child(body)
	var xa := d.normalized()
	var za := Vector3(0, 0, 1)
	var ya := za.cross(xa).normalized()
	if ya.y < 0.0:
		ya = -ya
		za = -za
	body.global_transform = Transform3D(Basis(xa, ya, za), (a + b) * 0.5 - ya * th * 0.5)
	_ramps.append(body)


func _box(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	add_child(body)
	body.global_position = center


func _process(delta: float) -> void:
	_t += delta
	var f := sin(_t * 7.3) * 0.5 + sin(_t * 13.1 + 1.7) * 0.3 + sin(_t * 2.1) * 0.2
	var lm: float = day_night.lamp_mul if day_night else 1.0
	lantern.light_energy = _lantern_base * (1.0 + 0.07 * f) * lerpf(0.45, 1.0, minf(lm, 1.0))   # the Watcher keeps his lantern lit
	for i in _town_lights.size():
		_town_lights[i].light_energy = 2.2 * lm * (1.0 + 0.06 * sin(_t * (6.1 + i * 1.3) + i * 2.0))
	if _town_glow_mat:
		var g := clampf(lm, 0.0, 1.0)
		_town_glow_mat.albedo_color = Color(0.62, 0.5, 0.36).lerp(Color(1.0, 0.8, 0.5), g)
		_town_glow_mat.emission_energy_multiplier = lerpf(0.4, 2.6, g) * (1.0 + 0.04 * sin(_t * 9.0))
	_update_psycorp()
	_update_face_mask()
	_update_fog_zone(delta)
	_update_spout()
	if _user_args.has("fps") and Engine.get_process_frames() % 10 == 0:
		print("[fps] frame %d  fps %.1f  t=%.1f" % [Engine.get_process_frames(), Engine.get_frames_per_second(), _t])


## The pier keeps its thick sea fog; in among the buildings it thins so the period colour reads.
var _fog_k := -1.0
func _update_fog_zone(delta: float) -> void:
	if indoors_lock:
		return
	var env: Environment = $WorldEnvironment.environment
	var target := clampf((player.global_position.z - 12.0) / 8.0, 0.0, 1.0)
	_fog_k = target if _fog_k < 0.0 else move_toward(_fog_k, target, delta * 0.35)
	var fm: float = day_night.fog_mul if day_night else 1.0
	var am: float = day_night.amb_mul if day_night else 1.0
	var fp: float = look.fog_pier if look else 0.042
	var ft: float = look.fog_town if look else 0.02
	env.fog_density = lerpf(fp, ft, _fog_k) * fm
	env.ambient_light_energy = lerpf(0.55, 0.7, _fog_k) * am


## Keeps the ink pass light on the Watcher's face: project his head to the screen and hand the
## position and size to shaders/ink_post.gdshader.
func _update_face_mask() -> void:
	var cam := get_viewport().get_camera_3d()
	var head: Vector3 = watcher.get_head_position() if watcher.has_method("get_head_position") else watcher.global_position + Vector3.UP * 1.7
	if cam: _update_ghost_mask(cam, get_viewport().get_visible_rect().size)
	if cam == null or cam.is_position_behind(head):
		ink_mat.set_shader_parameter("face_radius", 0.0)
		return
	var vs := get_viewport().get_visible_rect().size
	var p := cam.unproject_position(head)
	var p2 := cam.unproject_position(head + cam.global_basis.y * 0.17)
	ink_mat.set_shader_parameter("face_uv", p / vs)
	ink_mat.set_shader_parameter("face_radius", clamp(p.distance_to(p2) / vs.y, 0.0, 0.6))


## Same idea for the revenant: an upright ellipse from the hood to the waist (chest centre at ~1.15 m).
func _update_ghost_mask(cam: Camera3D, vs: Vector2) -> void:
	var c := player.global_position + Vector3.UP * 1.18
	if cam.is_position_behind(c):
		ink_mat.set_shader_parameter("ghost_radius", Vector2.ZERO)
		return
	var p := cam.unproject_position(c)
	var py := cam.unproject_position(c + cam.global_basis.y * 0.62)
	var px := cam.unproject_position(c + cam.global_basis.x * 0.26)
	ink_mat.set_shader_parameter("ghost_uv", p / vs)
	ink_mat.set_shader_parameter("ghost_radius", Vector2(clampf(p.distance_to(px) / vs.y, 0.001, 0.8), clampf(p.distance_to(py) / vs.y, 0.001, 1.2)))


func _on_player_near(is_near: bool) -> void:
	near_watcher = is_near
	ui.show_prompt(is_near)
	if dialogue:
		dialogue.on_player_near(is_near)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F9:
		set_meat_clown_event(not meat_clown_event_active(), true)   # debug toggle
		return
	if event.is_action_pressed("interact") and near_watcher and not ui.is_open:
		get_viewport().set_input_as_handled()
		_open_dialogue.call_deferred()


func _open_dialogue() -> void:
	player.controls_enabled = false
	var d: Vector3 = watcher.global_position - player.global_position
	player.rotation_direction = Vector2(d.z, d.x).angle()
	view.start_focus(player, watcher)
	watcher.set_talking(true)
	if dialogue:
		dialogue.stop_voice()   # a bark in progress never runs under the conversation (or the LLM's live TTS)
	if dialogue and dialogue.preset_mode():
		ui.open("", true)
		dialogue.start()
	else:
		ui.open(llm.greeting)


func _on_dialogue_closed() -> void:
	player.controls_enabled = true
	view.end_focus()
	watcher.set_talking(false)
	ui.show_prompt(near_watcher)
	if dialogue:
		dialogue.stop()


func _on_submitted(text: String) -> void:
	if llm.is_busy() or (dialogue and dialogue.preset_mode()):
		return
	ui.set_thinking(true)
	_ask_ms = Time.get_ticks_msec()
	llm.ask(text)


func _on_reply(text: String, from_llm: bool) -> void:
	var ms := Time.get_ticks_msec() - _ask_ms
	print("[npc] reply (%s, %d ms): %s" % ["llm" if from_llm else "canned fallback", ms, text])
	_last_reply = text
	_last_from_llm = from_llm
	ui.set_thinking(false)
	ui.add_watcher_line(text)
	reply_ready.emit(text)


# ---------------------------------------------------------------- autopilot (testing / capture)

func _shot(name: String) -> void:
	if not _user_args.has("shots"):
		return
	await RenderingServer.frame_post_draw
	var dir: String = _user_args["shots"]
	DirAccess.make_dir_recursive_absolute(dir)
	var img := get_viewport().get_texture().get_image()
	img.save_png(dir.path_join(name + ".png"))
	print("[autopilot] screenshot ", dir.path_join(name + ".png"))


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _walk_until_z(z: float) -> void:
	player.autopilot_input = Vector2(0, -1)
	while player.global_position.z > z and not near_watcher:
		await get_tree().physics_frame
	player.autopilot_input = Vector2.ZERO


## Front view of the player's revenant (look-dev / screenshots). Leaves the camera there until _restore_view().
var _cam_rest := Transform3D.IDENTITY

func _revenant_closeup(dist := 2.1, side := 0.35, h := 1.15) -> void:
	var cam: Camera3D = view.get_node("Camera")
	if view.is_physics_processing():   # only remember the gameplay pose, not another look-dev pose
		_cam_rest = cam.transform
	view.set_physics_process(false)
	var c: Vector3 = player.global_position + Vector3(0, h, 0)
	var fwd: Vector3 = player.get_node("Figure").global_basis.z if player.has_node("Figure") else Vector3(0, 0, -1)   # the GLB faces +Z
	cam.global_position = c + fwd.normalized() * dist + Vector3(side, 0.25, 0)
	cam.look_at(c, Vector3.UP)
	await _wait(0.6)


## Fixed look-dev camera for an establishing shot; leaves the camera there until _restore_view().
func _cam_shot(shot_name: String, pos: Vector3, at: Vector3, hold: float) -> void:
	var cam: Camera3D = view.get_node("Camera")
	if view.is_physics_processing():
		_cam_rest = cam.transform
	view.set_physics_process(false)
	cam.global_position = pos
	cam.look_at(at, Vector3.UP)
	await _wait(hold)
	await _shot(shot_name)


## Camera beside a townsperson (v5 look-dev / screenshots): `side` 1 = their right, -1 = left, 0 = in front.
func _npc_cam(n: Node3D, dist := 2.2, side := 1.0) -> void:
	var cam: Camera3D = view.get_node("Camera")
	if view.is_physics_processing():
		_cam_rest = cam.transform
	view.set_physics_process(false)
	var h: float = 1.05 if String(n.name).contains("Boy") or String(n.name).contains("Girl") else 1.3
	var fwd := n.global_basis.z.normalized()
	var right := n.global_basis.x.normalized()
	var dir := (fwd * (1.0 - absf(side)) + right * side).normalized()
	cam.global_position = n.global_position + dir * dist + Vector3(0, h + 0.15, 0)
	cam.look_at(n.global_position + Vector3(0, h * 0.8, 0), Vector3.UP)
	await get_tree().process_frame


func _restore_view() -> void:
	var cam: Camera3D = view.get_node("Camera")
	cam.transform = _cam_rest
	view.set_physics_process(true)


## After a reply: wait for the voice (if res://voice/ is speaking it) so the screenshot shows the line, not the wait.
func _await_spoken(max_sec := 90.0) -> void:
	var v := get_node_or_null("/root/WatcherVoice")
	if v == null or not v.has_signal("line_finished"):
		return
	var t0 := Time.get_ticks_msec()
	var done := [false]
	var cb := func(_t, _voiced): done[0] = true
	v.line_finished.connect(cb, CONNECT_ONE_SHOT)
	while not done[0] and (Time.get_ticks_msec() - t0) < max_sec * 1000.0 and (v.get("speaking") or v.get("_waiting")):
		await get_tree().process_frame
	if v.line_finished.is_connected(cb):
		v.line_finished.disconnect(cb)


func _say(t: String) -> void:
	ui.input.text = t
	await _wait(0.6)
	ui._on_submit(t)
	await _wait(0.5)


func _autopilot() -> void:
	print("[autopilot] start")
	var speed := float(_user_args.get("speed", "3.2"))
	player.movement_speed = speed
	await _wait(1.0)
	if _user_args.has("v5only"):   # look-dev: just the v5 shots (townsfolk, Bureau, pier joint, revenant profile)
		await _v5_shots()
		get_tree().quit()
		return
	# the revenant hovers (float idle) in the town plaza while the camera looks at it, the town behind
	await _revenant_closeup(2.4, 0.6)
	await _wait(2.6)
	await _shot("00_revenant_town")
	# face close-up: hollow, misty, no doll mask
	await _revenant_closeup(0.95, 0.15, 1.62)
	await _wait(1.2)
	await _shot("00a_revenant_face")
	await _revenant_closeup(3.0, 1.3, 1.0)
	await _wait(0.8)
	await _shot("00g_revenant_full")
	_restore_view()
	# the period town (1840s-1920s look): two establishing views
	await _cam_shot("00c_town_plaza", Vector3(3, 2.0, 22), Vector3(-3, 1.8, 31), 1.0)
	await _cam_shot("00d_town_quay", Vector3(-2, 2.2, 19), Vector3(-16, 2.5, 28), 1.2)
	# round 3 (v6): the Grey Harbour Arcade's timber canopy (Ops' v6), the restored telephone line, the Market pier by day, a day/night set
	await _cam_shot("00e_arcade_canopy", Vector3(-11, 1.9, 21.5), Vector3(-14.5, 2.4, 26.3), 0.8)
	await _cam_shot("00f_telephone_line", Vector3(6, 3, 8), Vector3(-2, 6, 30), 0.8)
	day_night.set_period("noon", true)
	await _cam_shot("07_market_pier_noon", Vector3(0.6, 1.8, 6.0), Vector3(8, 1.2, 6), 1.2)
	await _cam_shot("07b_market_pier_wide", Vector3(15.5, 3.6, 0.5), Vector3(6, 0.8, 7), 0.8)
	await _cam_shot("07c_market_booths", Vector3(5.6, 1.6, 6.9), Vector3(9.4, 1.1, 4.2), 0.8)
	for per in ["morning", "noon", "twilight", "dark"]:
		day_night.set_period(per, true)
		await _cam_shot("08_tod_%s" % per, Vector3(-3, 3.2, -9), Vector3(5, 1.6, 12), 1.0)
	day_night.set_period("twilight", true)
	# v5 (2 Oct 2026): the revenant's draped cowl in profile, townsfolk in conversation, the Bureau of Sand and its
	# crab clerks out to lunch, and the pier's new wall joint / bracing / silt bank
	await _v5_shots()
	_restore_view()
	await _wait(0.8)
	await _walk_until_z(18.0)
	player.autopilot_input = Vector2(0, -1)
	await _shot("00b_leaving_town")
	await _walk_until_z(7.0)
	player.autopilot_input = Vector2(0, -1)
	await _shot("01_pier_props")
	# a small flock crosses low over the pier ahead (the random schedule is still running too)
	var gulls := get_node_or_null("Gulls")
	if gulls:
		# they meet the pier ~12 m ahead of where the walking revenant will be when the shot is taken
		gulls.spawn_flock(player.global_position + Vector3(0, 0, -7.0 - player.movement_speed * 8.6), 4, PI * 0.08, 2.6, 2.0, 70.0 / 8.6)
	await _wait(8.6)
	await _shot("01b_gulls")
	# the sea: slow swell + inked crest streaks, looking out east past the galleon
	var pp: Vector3 = player.global_position
	player.autopilot_input = Vector2.ZERO
	print("[autopilot] sea / shed shots from player z %.1f" % pp.z)
	await _cam_shot("02b_sea", pp + Vector3(1.3, 2.3, -0.5), pp + Vector3(9.0, -1.7, -8.0), 2.5)
	# the storehouse: plank landing from the deck, gap in the rope rail, period door (scripts/pier_shed.gd)
	await _cam_shot("02c_pier_shed", Vector3(0.5, 1.65, -22.6), Vector3(-2.1, 1.0, -25.6), 1.5)
	# the same storehouse from up the pier (the round-1 02b angle CEC flagged): lit door, hood and landing read from here
	await _cam_shot("02d_pier_shed_wide", Vector3(1.2, 2.0, -19.5), Vector3(-2.6, 0.9, -26.5), 1.5)
	_restore_view()
	player.autopilot_input = Vector2(0, -1)
	await _walk_until_z(-31.0)
	player.autopilot_input = Vector2(0, -1)
	await _shot("02_approach_fog")
	await _walk_until_z(-60.0)   # stops at the talk zone
	await _wait(1.2)
	await _shot("03_talk_prompt")
	_open_dialogue()
	if dialogue and dialogue.preset_mode():
		await _autopilot_preset()
		return
	await _wait(3.2)
	var qs: Array = [_user_args.get("q1", "Who are you, out here in the fog?"),
		_user_args.get("q2", "What is that tall thing standing in the water?")]
	if _user_args.has("q3"):
		qs.append(_user_args["q3"])
	for i in qs.size():
		await _say(qs[i])
		if i == 0:
			await _shot("04_considers")
		await reply_ready
		await _await_spoken()
		await _wait(3.0)
		await _shot("05_reply" if i == 0 else "%02d_reply%d" % [5 + i, i + 1])
	print("[autopilot] RESULT from_llm=%s last_reply=%s" % [_last_from_llm, _last_reply])
	ui.close()
	await _wait(1.5)
	print("[autopilot] done")
	if not _user_args.has("stay"):
		get_tree().quit()


## Preset dialogue under the autopilot: take the first offered choice a few times, a screenshot after each line.
func _autopilot_preset() -> void:
	for i in int(_user_args.get("preset_steps", "4")):
		var t0 := Time.get_ticks_msec()
		while not dialogue.awaiting_choice() and dialogue.active and Time.get_ticks_msec() - t0 < 30000:
			await get_tree().process_frame
		await _wait(1.5)
		await _shot("05_reply" if i == 0 else "%02d_reply%d" % [5 + i, i + 1])
		if not dialogue.active:
			break
		dialogue.pick(0)
	_last_reply = dialogue.last_text
	print("[autopilot] RESULT preset lines=%s last_reply=%s" % [",".join(dialogue.history), _last_reply])
	ui.close()
	await _wait(1.5)
	print("[autopilot] done")
	if not _user_args.has("stay"):
		get_tree().quit()


# ---------------------------------------------------------------- v5 tour (screenshots + short video)

## Camera circling `c` at radius r, height h above it, from angle a0 to a1 (radians) over `sec`; screenshot at `shot_at` (0..1).
func _orbit(c: Vector3, r: float, h: float, a0: float, a1: float, sec: float, shot_name := "", shot_at := 0.5) -> void:
	var cam: Camera3D = view.get_node("Camera")
	if view.is_physics_processing():
		_cam_rest = cam.transform
	view.set_physics_process(false)
	var t := 0.0
	var shot_done := shot_name == ""
	while t < sec:
		var a := lerpf(a0, a1, t / sec)
		cam.global_position = c + Vector3(sin(a) * r, h, cos(a) * r)
		cam.look_at(c, Vector3.UP)
		if not shot_done and t >= sec * shot_at:
			shot_done = true
			await _shot(shot_name)
		await get_tree().process_frame
		t += get_process_delta_time()


func _await_chat(pid: String, max_sec: float) -> bool:
	var folk := get_node_or_null("Townsfolk")
	if folk == null or not folk.pairs.has(pid):
		return false
	var t := 0.0
	while t < max_sec and folk.pairs[pid]["state"] != "chat":
		await get_tree().process_frame
		t += get_process_delta_time()
	return folk.pairs[pid]["state"] == "chat"


func _pair_mid(pid: String) -> Vector3:
	var folk := get_node("Townsfolk")
	var m: Array = folk.pairs[pid]["members"]
	return (folk.npcs[m[0]].global_position + folk.npcs[m[1]].global_position) * 0.5


## `-- --v5tour --shots=DIR`: the v5 work only (pier wall fix, townsfolk meeting and talking, the Bureau of Sand with
## its clerks' lunch break and the peek inside, the revenant's looser hood), then quits. tools/capture.sh records it.
func _v5_tour() -> void:
	print("[v5tour] start")
	bureau.lunch_in = 9999.0                 # the tour starts the lunch break itself
	await _wait(0.5)
	# the pier fix: stone wall joint filling the gap, retrofit bents with X-braces, the silt bank at the wall foot
	await _orbit(Vector3(-0.5, -0.9, 16.0), 7.5, 1.4, deg_to_rad(-145), deg_to_rad(-125), 4.0, "10_pier_wall", 0.45)
	await _cam_shot("10b_pier_wall_close", Vector3(-4.5, -0.6, 12.5), Vector3(0, -0.9, 15.5), 0.6)
	# Mr Thorne buys his fish from Tobias at the east quay corner (meets at ~7.6 s)
	if await _await_chat("east_quay", 20.0):
		var m := _pair_mid("east_quay")
		await _orbit(m + Vector3(0, 1.2, 0), 3.4, 0.7, deg_to_rad(142), deg_to_rad(112), 5.0, "09b_townsfolk_east_quay", 0.6)
	# Jack and Ned opposite the Grey Harbour Arcade (~15.3 s; the pair id stays tavern_quay)
	if await _await_chat("tavern_quay", 20.0):
		var m := _pair_mid("tavern_quay")
		await _orbit(m + Vector3(0, 1.2, 0), 3.4, 0.6, deg_to_rad(145), deg_to_rad(115), 6.0, "09_townsfolk_tavern_chat", 0.5)
	# Abel and Martha beside the beach bench (~23.8 s)
	if await _await_chat("bench", 20.0):
		var m := _pair_mid("bench")
		await _orbit(m + Vector3(0, 0.9, 0), 3.2, 0.5, deg_to_rad(140), deg_to_rad(115), 5.0, "09c_townsfolk_bench", 0.5)
	# THE BUREAU OF SAND: outside, then the roof and front wall lifted away, then the lunch break
	var bc: Vector3 = bureau.ROOT_POS + Vector3(0, 0.3, 0)
	var yaw: float = deg_to_rad(bureau.ROOT_YAW)
	var front := atan2(sin(yaw), cos(yaw))   # the door faces the root's +Z
	day_night.set_period("noon", true)     # the castle is pale sand on pale shingle: show it in daylight
	bureau.start_lunch()
	await _orbit(bc, 1.15, 0.3, front - 0.3, front + 0.05, 4.0, "11_bureau_exterior", 0.6)
	bureau.peek_forced = 1
	await _orbit(bc, 0.95, 0.75, front + 0.05, front + 0.25, 5.0, "11b_bureau_peek_inside", 0.4)
	bureau.peek_forced = -1
	var ls := Vector3(45.8, -0.05, 32.75)
	await _orbit(ls, 0.75, 0.38, front + 0.45, front + 0.05, 10.0, "11c_bureau_lunch_break", 0.75)
	bureau.peek_forced = 0
	day_night.set_period("twilight", true)
	# the revenant in the plaza: the looser draped hood, no chin line
	await _revenant_closeup(0.95, 0.15, 1.62)
	await _wait(1.0)
	await _shot("00a_revenant_face")
	await _revenant_closeup(1.6, 1.4, 1.5)
	await _wait(0.8)
	await _shot("00h_revenant_hood_side")
	await _revenant_closeup(3.0, 1.3, 1.0)
	await _wait(0.8)
	await _shot("00g_revenant_full")
	_restore_view()
	await _wait(0.5)
	print("[v5tour] done, bureau lunch breaks %d, min crab gap %.3f" % [bureau.lunch_count, bureau.min_gap])
	get_tree().quit()


## `-- --v6tour --shots=DIR` (tools/capture.sh, MODE=--v6tour): ~40 s of the v6 work. The v6 look (ink, hatching,
## sky, thinner fog), the Grey Harbour Arcade's timber canopy, townsfolk, the v6 gulls landing on the pier, the whale
## out in its band, the Bureau of Sand closed and then its peek opening because the player walks up (not forced), night.
func _v6_tour() -> void:
	print("[v6tour] start")
	bureau.lunch_in = 9999.0
	whale.set("enabled", false)               # the tour calls the whale itself
	var home := Vector3(-6, 0.2, 27)          # plaza: off the pier so the gulls land undisturbed
	player.global_position = home
	_safe_pos = home
	var gm := get_node_or_null("GullManager")
	if gm:
		gm.set("takeover_chance", 1.0)
	get_node("Gulls").spawn_flock(Vector3(0, 0, -10), 3, PI * 0.1, 6.0)
	await _wait(0.3)
	# the street in the v6 look
	await _orbit(Vector3(-4, 1.6, 24), 6.5, 0.6, deg_to_rad(170), deg_to_rad(205), 5.0, "v6_01_street", 0.5)
	# the Arcade (was the quay Tavern) under Ops' v6 timber canopy
	await _orbit(Vector3(-15.0, 2.0, 26.0), 5.8, 0.2, deg_to_rad(165), deg_to_rad(140), 4.0, "v6_02_arcade_canopy", 0.6)
	get_node("Gulls").spawn_flock(Vector3(0, 0, -5), 4, PI * 0.08, 5.0)   # a second flock for GullManager to take over
	# Mr Thorne and Tobias at the east quay
	if await _await_chat("east_quay", 12.0):
		var m := _pair_mid("east_quay")
		await _orbit(m + Vector3(0, 1.2, 0), 3.4, 0.7, deg_to_rad(142), deg_to_rad(118), 4.5, "v6_03_townsfolk", 0.6)
	# the whale, out in its band beyond the pier head
	whale.call("appear", ["Blow", "FlukeDive"])
	var cam: Camera3D = view.get_node("Camera")
	var fov0 := cam.fov
	cam.fov = 30.0
	var t := 0.0
	var shot_done := false
	while t < 8.0:
		var wp: Vector3 = (whale.get("whale") as Node3D).global_position
		cam.global_position = Vector3(0.6, 2.4, -44.5)
		cam.look_at(Vector3(wp.x, -0.5, wp.z), Vector3.UP)
		if not shot_done and t > 2.2:
			shot_done = true
			await _shot("v6_05_whale")
		await get_tree().process_frame
		t += get_process_delta_time()
	cam.fov = fov0
	# gulls (GullManager): by now the takeover / standalone gulls have had ~30 s to come down; noon so they read
	day_night.set_period("noon", true)
	var tgt: Node3D = null
	var tw := 0.0
	var gcam: Camera3D = view.get_node("Camera")
	while tgt == null and tw < 8.0:           # meanwhile a slow look down the pier
		for g in (gm.get("gulls") if gm else []):
			if g.is_grounded() and g.state_name() != "LAND":
				tgt = g
				break
		gcam.global_position = Vector3(-0.8, 1.7, 14.0 - tw * 0.6)
		gcam.look_at(Vector3(0.8, 0.6, -6.0 - tw * 0.6), Vector3.UP)
		await get_tree().process_frame
		tw += get_process_delta_time()
	var gp := tgt.global_position if tgt else Vector3(1.4, 1.0, 3.0)
	var ga := deg_to_rad(-60.0) if gp.x > 0.0 else deg_to_rad(60.0)
	await _orbit(gp + Vector3(0, 0.2, 0), 2.6, 0.8, ga, ga + deg_to_rad(25), 5.0, "v6_04_pier_gulls", 0.4)
	day_night.set_period("twilight", true)
	# THE BUREAU OF SAND: walls keep the clerks hidden (windows and door only) ... then walk up and the top lifts away
	var bc: Vector3 = bureau.ROOT_POS + Vector3(0, 0.3, 0)
	var yaw: float = deg_to_rad(bureau.ROOT_YAW)
	var fdir := Vector3(sin(yaw), 0, cos(yaw))
	player.global_position = bureau.ROOT_POS + fdir * 6.0 + Vector3(0, 0.4, 0)
	_safe_pos = player.global_position
	await _orbit(bc, 3.0, 0.7, yaw - 0.5, yaw - 0.15, 3.5, "v6_06_bureau_closed", 0.6)
	player.global_position = bureau.ROOT_POS + fdir * 2.0 + Vector3(0, 0.4, 0)   # within PEEK_DIST: the peek opens
	_safe_pos = player.global_position
	await _orbit(bc, 1.3, 0.75, yaw - 0.15, yaw + 0.2, 5.0, "v6_07_bureau_peek_close", 0.6)
	player.global_position = home
	_safe_pos = home
	# night on the quay
	day_night.set_period("dark", true)
	await _orbit(Vector3(-2, 1.4, 22), 7.0, 0.4, deg_to_rad(185), deg_to_rad(165), 4.5, "v6_08_night", 0.6)
	# v6.1: the Arcade marquee bulbs, PSY-CORP's lit windows on the horizon, the pier shack's red door + our lantern
	await _cam_shot("v6_09_arcade_marquee_night", Vector3(-10.2, 2.0, 20.0), Vector3(-15, 2.8, 26.5), 1.6)
	await _cam_shot("v6_10_psycorp_night_from_pier", Vector3(0.6, 2.4, -44.5), Vector3(2, 8, -236), 1.8)
	day_night.set_period("twilight", true)
	await _cam_shot("v6_11_pier_shack_lantern", Vector3(0.7, 1.75, -21.6), Vector3(-2.2, 1.3, -26.0), 1.6)
	# v6.1: into the plaza Tavern (INT_TAVERN) through the door and back out
	await _tour_walk_in(interior_door, Vector3(-0.065, 0.05, 30.4), "v6_12_tavern_door_transition", "v6_13_tavern_inside",
		"v6_14_tavern_back_on_the_plaza", Callable())
	# v6.2: the quay Times (press hall, the press run) and the Arcade (Salvoltar tells a fortune)
	day_night.set_period("noon", true)
	await _tour_walk_in(times_door, Vector3(15.18, 0.05, 22.4), "v6_15_times_door", "v6_16_times_inside",
		"v6_18_times_back_on_the_quay", func(it: Node3D) -> void:
			it.pull_press()
			await _tour_room_cam(it, "Cam_Hall", "v6_17_times_press_hall", 0.9))
	await _tour_walk_in(arcade_door, Vector3(-15.215, 0.05, 22.4), "v6_19_arcade_door", "v6_20_arcade_inside",
		"v6_22_arcade_back_on_the_quay", func(it: Node3D) -> void:
			var tt2 := 0.0
			while (player.global_position - it.global_position).z < 32.7 and tt2 < 6.0:   # up the aisle to Salvoltar
				player.autopilot_input = Vector2(0, -1)
				await get_tree().physics_frame
				tt2 += get_physics_process_delta_time()
			player.autopilot_input = Vector2.ZERO
			await _wait(1.5)
			it.interact()
			await _wait(5.6)
			await _tour_room_cam(it, "Cam_Salvoltar", "v6_21_salvoltar_fortune", 2.5))
	_restore_view()
	await _wait(0.3)
	print("[v6tour] done; gull cries (fallback) %d, bureau peek now %s" % [gull_cry_count, bureau.peek])
	get_tree().quit()


## v6tour: walk from `start` (facing +Z) into `d`'s doorway, shots at the transition, inside, then `inside_fn` (may
## be empty), then walk back out through DoorOut and a shot outside.
func _tour_walk_in(d: Node3D, start: Vector3, s_door: String, s_in: String, s_out: String, inside_fn: Callable) -> void:
	_restore_view()
	player.global_position = start
	player.rotation_direction = 0.0
	player.rotation.y = 0.0
	_safe_pos = player.global_position
	view.camera_rotation = Vector3(-12, 180, 0)
	view.rotation_degrees = view.camera_rotation
	view.position = player.position + Vector3(0, 1.45, 0)
	await _wait(1.2)
	var tt := 0.0
	while not d.busy and tt < 8.0:   # walk up to the door (view yaw 180: forward = +Z)
		player.autopilot_input = Vector2(0, -1)
		await get_tree().physics_frame
		tt += get_physics_process_delta_time()
	player.autopilot_input = Vector2.ZERO
	# the doorway's walk-in trigger is 1.4 m wide: a small sideways miss walks straight past it
	var missed: bool = not d.busy and not d.inside
	if missed:
		player.global_position = d.DOOR + Vector3(0, 0.05, -0.9)
		player.autopilot_input = Vector2(0, -1)
		await _wait(0.8)
		player.autopilot_input = Vector2.ZERO
		missed = not d.busy and not d.inside
	if missed:   # last resort: the door's own enter (the same fade, from code)
		d.enter()
	await _wait(d.FADE * 0.55)
	await _shot(s_door)
	while d.busy or not d.inside:
		await get_tree().process_frame
	await _wait(1.0)
	await _shot(s_in)
	if inside_fn.is_valid():
		await inside_fn.call(d.interior)
		_restore_view()
	else:
		tt = 0.0
		while tt < 1.6:                               # a few steps into the room
			player.autopilot_input = Vector2(0.25, -1)
			await get_tree().physics_frame
			tt += get_physics_process_delta_time()
		player.autopilot_input = Vector2.ZERO
	await _wait(1.2)
	view.camera_rotation = Vector3(-12, 180, 0)
	view.rotation_degrees = view.camera_rotation
	tt = 0.0
	while d.inside and tt < 12.0:      # and back out through DoorOut
		var dx: float = (d.interior.empty_global(d.prefix + "_DoorOut") - player.global_position).x
		player.autopilot_input = Vector2(clampf(-dx * 1.5, -0.6, 0.6), 1)
		await get_tree().physics_frame
		tt += get_physics_process_delta_time()
	player.autopilot_input = Vector2.ZERO
	while d.busy:
		await get_tree().process_frame
	await _wait(1.0)
	await _shot(s_out)


## v6tour: a held shot from one of Ops' camera empties in a room (player hidden: it stands where the empties are)
func _tour_room_cam(it: Node3D, cam_empty: String, shot: String, hold: float) -> void:
	var e: Dictionary = it.empties.get(it.prefix + "_" + cam_empty, {})
	var f: Array = e.get("forward_godot", [0, 0, 1])
	var cp: Vector3 = it.empty_global(it.prefix + "_" + cam_empty)
	player.visible = false
	for d in interior_doors:
		d.hint_enabled = false
	await _cam_shot(shot, cp, cp + Vector3(f[0], -0.12, f[2]) * 4.0, hold)
	player.visible = true
	for d in interior_doors:
		d.hint_enabled = true


## Side-on camera on the revenant (its right side), for the cowl profile.
func _revenant_profile(dist := 1.9, h := 1.45, look_h := 1.3) -> void:
	var cam: Camera3D = view.get_node("Camera")
	if view.is_physics_processing():
		_cam_rest = cam.transform
	view.set_physics_process(false)
	var fig: Node3D = player.get_node("Figure")
	var right := -fig.global_basis.x.normalized()
	var fwd := fig.global_basis.z.normalized()
	cam.global_position = player.global_position + right * dist + fwd * 0.15 + Vector3(0, h, 0)
	cam.look_at(player.global_position + Vector3(0, look_h, 0), Vector3.UP)
	await _wait(0.6)


func _v5_shots() -> void:
	var home := player.global_position
	# 1. the revenant in profile: the cowl hangs as cloth now (round 5), no helmet
	await _revenant_profile()
	await _wait(1.0)
	await _shot("00h_revenant_side")
	await _revenant_profile(1.15, 1.62, 1.5)
	await _wait(0.6)
	await _shot("00i_revenant_side_close")
	# 2. townsfolk: wait for a pair to be talking (Talk / Listen clips + subtitles), then stand beside them
	var folk := get_node_or_null("Townsfolk")
	if folk:
		var pair := []
		var t0 := Time.get_ticks_msec()
		while pair.is_empty() and Time.get_ticks_msec() - t0 < 120000:
			for pid in folk.pairs:
				var pr: Dictionary = folk.pairs[pid]
				if pr["state"] == "chat" and pr["chat_t"] > 6.0 and pid != "net_sheds":
					pair = [folk.npcs[pr["members"][0]], folk.npcs[pr["members"][1]]]
					break
			await get_tree().process_frame
		if not pair.is_empty():
			var a: Node3D = pair[0]
			var b: Node3D = pair[1]
			var m := (a.global_position + b.global_position) * 0.5
			var ab := (b.global_position - a.global_position)
			ab.y = 0.0
			var perp := Vector3(-ab.z, 0, ab.x).normalized()
			if perp.dot(Vector3(0, 0, -1)) > 0.0:     # look from the sea side, the street behind them
				perp = -perp
			print("[autopilot] townsfolk talking: %s + %s at %s" % [a.name, b.name, m])
			await _cam_shot("09_townsfolk_talk", m + perp * 2.9 + ab.normalized() * 0.6 + Vector3(0, 1.55, 0), m + Vector3(0, 1.2, 0), 1.5)
			await _wait(2.5)
			await _shot("09b_townsfolk_talk")
	# 3. THE BUREAU OF SAND: the revenant goes down to the beach, the clerks come out to lunch
	if bureau:
		var c: Vector3 = bureau.ROOT_POS
		var yaw := deg_to_rad(bureau.ROOT_YAW)
		var front := Vector3(sin(yaw), 0, cos(yaw))
		var side := Vector3(front.z, 0, -front.x)
		player.global_position = c + front * 3.2 - side * 1.2 + Vector3(0, 0.5, 0)
		_safe_pos = player.global_position
		if bureau._lunch_t < 0.0:
			bureau.start_lunch()
		var lunch_t0 := Time.get_ticks_msec()
		await _cam_shot("10_bureau_exterior", c + front * 1.9 + side * 0.7 + Vector3(0, 0.55, 0), c + Vector3(0, 0.12, 0), 1.0)
		# watch them scuttle out (at the table from ~23 s into the break), from a little further back
		# (BUREAU_LunchSpot is at c + front * 0.9 + side * 0.8)
		await _cam_shot("10b_bureau_crabs_out", c + front * 2.0 - side * 0.45 + Vector3(0, 0.5, 0), c + front * 0.6 + side * 0.45 + Vector3(0, -0.08, 0), 0.5)
		while bureau._lunch_t < 24.0 and Time.get_ticks_msec() - lunch_t0 < 240000:
			await get_tree().process_frame
		await _shot("10c_bureau_lunch")
		bureau.peek_forced = 1
		await _cam_shot("10d_bureau_peek", c + front * 1.25 - side * 0.3 + Vector3(0, 1.0, 0), c + Vector3(0, -0.05, 0), 0.8)
		bureau.peek_forced = 0
	# 4. the pier fix: stone wall joint in the old sea-wall gap, retrofit bents with X-braces, the silt bank (noon)
	day_night.set_period("noon", true)
	player.global_position = Vector3(0.0, 0.1, 14.5)
	_safe_pos = player.global_position
	await _cam_shot("11_pier_wall_fix", Vector3(5.5, 0.2, 9.5), Vector3(0, -1.1, 16.3), 1.5)
	await _cam_shot("11b_pier_wall_quay", Vector3(4.2, 1.7, 19.6), Vector3(0.2, -0.6, 15.6), 0.8)
	day_night.set_period("twilight", true)
	player.global_position = home
	_safe_pos = home
	await _wait(0.5)


func _still() -> void:
	# quick look-dev frame: `-- --still_z=-30 --shots=DIR [--talk]`
	player.global_position = Vector3(0, 0.05, float(_user_args["still_z"]))
	if _user_args.has("player"):   # --player=x,y,z: stand somewhere else (the fog thins with the player's z)
		var pv: PackedFloat64Array = _user_args["player"].split_floats(",")
		player.global_position = Vector3(pv[0], pv[1], pv[2])
	view.position = player.position + Vector3(0, 1.45, 0)
	if _user_args.has("peek"):
		bureau.peek_forced = 1
	if _user_args.has("time_scale"):   # look-dev: fast-forward the wait (e.g. gulls landing) with --fixed-fps
		Engine.max_physics_steps_per_frame = 16
		Engine.time_scale = float(_user_args["time_scale"])
	await _wait(float(_user_args.get("wait_s", "1.5")))
	Engine.time_scale = 1.0
	if _user_args.has("talk"):
		_open_dialogue()
		await _wait(float(_user_args.get("talk_wait", "2.5")))
	if _user_args.has("gulls"):
		get_node("Gulls").spawn_flock(player.global_position + Vector3(0, 0, -12), 4, PI * 0.08, 4.5, 2.0)
		await _wait(float(_user_args.get("gull_wait", "6.5")))
	if _user_args.has("revclose"):   # [--revdist=2.1] [--revside=0.35]
		await _revenant_closeup(float(_user_args.get("revdist", "2.1")), float(_user_args.get("revside", "0.35")), float(_user_args.get("revh", "1.15")))
	if _user_args.has("interior"):   # look-dev: --interior[=Cam_Entrance|Cam_Hearth|...] [--int_door=tavern|times|arcade]
		var idoor: Node3D = {"times": times_door, "arcade": arcade_door}.get(String(_user_args.get("int_door", "tavern")), interior_door)
		player.global_position = idoor.DOOR + Vector3(0, 0.05, -1.4)
		await idoor.enter()
		await _wait(float(_user_args.get("int_wait", "1.2")))
		var icam := String(_user_args["interior"])
		var it: Node3D = idoor.interior
		if it and _user_args.has("int_walk"):   # --int_walk=x,z: put the player there (room coordinates)
			var wv: PackedFloat64Array = String(_user_args["int_walk"]).split_floats(",")
			player.global_position = it.global_transform * Vector3(wv[0], 0.05, wv[1])
			_safe_pos = player.global_position
			await _wait(0.4)
		if it and _user_args.has("int_hide"):   # look-dev: --int_hide=NodeA,NodeB hide nodes in the room
			for nn in String(_user_args["int_hide"]).split(","):
				var hn := it.find_child(nn, true, false) as Node3D
				if hn:
					hn.visible = false
		if it and _user_args.has("salvoltar") and it.has_method("interact"):   # --salvoltar[=card index]: ask for a fortune
			it.next_fortune = int(_user_args["salvoltar"]) if String(_user_args["salvoltar"]).is_valid_int() else -1
			it.interact()
			await _wait(float(_user_args.get("salv_wait", "5.6")))
			print("[still] Salvoltar %s, card %s \"%s\" rect %s mod %s vis_tree %s layer_vis %s" % [it.state, it.card_visible(), it.card_text(), it._card.get_global_rect(), it._card.modulate, it._card.is_visible_in_tree(), it._card_layer.visible])
		if it and _user_args.has("press") and it.has_method("pull_press"):
			it.pull_press()
			await _wait(float(_user_args.get("press_wait", "0.9")))
		if it and icam.begins_with("Cam_"):
			idoor.hint_enabled = false
			player.visible = _user_args.has("show_player")   # Ops' camera empties stand where the player spawns
			view.set_physics_process(false)
			var c0: Camera3D = view.get_node("Camera")
			var e: Dictionary = it.empties.get(it.prefix + "_" + icam, {})
			var f: Array = e.get("forward_godot", [0, 0, 1])
			c0.global_position = it.empty_global(it.prefix + "_" + icam)
			c0.look_at(c0.global_position + Vector3(f[0], float(_user_args.get("cam_tilt", "-0.12")), f[2]) * 4.0, Vector3.UP)
			await _wait(0.3)
	if _user_args.has("cam") and _user_args.has("at"):   # free look-dev camera: --cam=x,y,z --at=x,y,z
		view.set_physics_process(false)
		var c: Camera3D = view.get_node("Camera")
		var cv: PackedFloat64Array = _user_args["cam"].split_floats(",")
		var av: PackedFloat64Array = _user_args["at"].split_floats(",")
		c.global_position = Vector3(cv[0], cv[1], cv[2])
		c.look_at(Vector3(av[0], av[1], av[2]), Vector3.UP)
		await _wait(0.6)
	if _user_args.has("gull_cam"):   # look-dev: frame a landed v6 gull (GullManager) from a couple of metres
		var gm := get_node_or_null("GullManager")
		var tgt: Node3D = null
		for k in 600:
			for g in (gm.get("gulls") if gm else []):
				if g.is_grounded() and g.state_name() in ["IDLE_LOOK", "WALK", "PECK", "WALK_TO_FOOD"]:
					tgt = g
					break
			if tgt:
				break
			await get_tree().physics_frame
		if tgt:
			view.set_physics_process(false)
			var gc: Camera3D = view.get_node("Camera")
			var gp := tgt.global_position
			var side := Vector3(-1.0 if gp.x > 0.0 else 1.0, 0, 0.6).normalized()
			gc.global_position = gp + side * float(_user_args.get("gull_dist", "2.6")) + Vector3(0, 0.9, 0)
			gc.look_at(gp + Vector3(0, 0.15, 0), Vector3.UP)
			print("[look] gull cam on %s (%s) at %s" % [tgt.name, tgt.state_name(), gp])
			await _wait(0.1)
	if _user_args.has("whale_cam") and whale:   # look-dev: --whale_cam [--whale_t=2.0] [--whale_fov=60] from the pier head
		whale.call("appear", ["Blow", "FlukeDive"])
		await _wait(float(_user_args.get("whale_t", "2.0")))
		view.set_physics_process(false)
		var wcam: Camera3D = view.get_node("Camera")
		wcam.fov = float(_user_args.get("whale_fov", "60"))
		var wp: Vector3 = (whale.get("whale") as Node3D).global_position
		wcam.global_position = Vector3(0.6, 2.4, -44.5)
		wcam.look_at(Vector3(wp.x, -0.5, wp.z), Vector3.UP)
		await _wait(0.1)
	if _user_args.has("npc"):   # look-dev: --npc=WomanBonnet [--npc_dist=2.2] [--npc_side=1]
		var n = get_node("Townsfolk").npcs.get(_user_args["npc"])
		if n:
			await _npc_cam(n, float(_user_args.get("npc_dist", "2.2")), float(_user_args.get("npc_side", "1.0")))
	if _user_args.has("closeup"):
		view.set_physics_process(false)
		var cam: Camera3D = view.get_node("Camera")
		var h: Vector3 = watcher.global_position + Vector3(0, 1.68, 0)
		cam.global_position = h + Vector3(0.15, 0.05, 1.3)
		cam.look_at(h, Vector3.UP)
		await _wait(0.5)
	if _user_args.has("door_fade"):   # look-dev: the door transition, --door_fade=0.55 = that far into the fade-out
		interior_door.enter()
		await _wait(interior_door.FADE * float(_user_args["door_fade"]))
	await _shot(_user_args.get("name", "still_%s%s" % [_user_args["still_z"], "_talk" if _user_args.has("talk") else ""]))
	get_tree().quit()


## CEC 10-16: the lighthouse no longer balances on the GH_PF_Headland "stone icicle"; a natural rocky peninsula with
## bushes (assets/lighthouse/lighthouse_peninsula.glb, tools/blender/build_lighthouse_peninsula.py;
## shrub/rocks) sits under the tower. The ground gets ambientCG Rock030 (CC0), triplanar, archive grey-brown.
const PENINSULA_GLB := "res://assets/lighthouse/lighthouse_peninsula.glb"
func _lighthouse_peninsula() -> void:
	if not ResourceLoader.exists(PENINSULA_GLB):
		return
	var old := harbour.get_node_or_null("GH_PF_Headland") as Node3D
	if old:
		old.visible = false
	var pen := (load(PENINSULA_GLB) as PackedScene).instantiate() as Node3D
	pen.name = "LighthousePeninsula"
	pen.position = Vector3(-12.5, -1.7, -47.0)
	add_child(pen)
	for g in pen.find_children("GH_LH_*", "MeshInstance3D", true, false):
		if String(g.name).begins_with("GH_LH_Bush"):
			continue
		var t := "res://assets/textures/ambientcg/Rock030_1K-JPG_"
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(t + "Color.jpg")
		m.albedo_color = Color(0.34, 0.31, 0.28)   # archive grey-brown, not chalk under the fog
		m.normal_enabled = true
		m.normal_texture = load(t + "NormalGL.jpg")
		m.roughness_texture = load(t + "Roughness.jpg")
		m.ao_enabled = true
		m.ao_texture = load(t + "AmbientOcclusion.jpg")
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.25
		(g as MeshInstance3D).material_override = m
class_name GHNpcHooks
extends RefCounted
## Talk / look hooks for every NPC (CEC via Ops, 16 Oct; /workspace/coordinator/ops/NPC_AUDIT.md).
##  * 8 townsfolk (assets/townsfolk_v6) and 5 Bureau-Crabs: a GHHotspot that rides on the NPC, talkable.
##  * Tavern patrons + MEAT Clowns: same hook data, talkable=false (look-only; flip the flag later).
## Canon: only the Watcher sees the Revenant. In Acts 1-2 TALK_TO is overheard chatter (they talk past you, the NPC
## plays its Talk clip with a subtitle); in Act 3, with the Watcher as the player, they address him.
## Dialogue data: game/npc/npc_lines.json (+ personalities.json for townsfolk). respond() is pure data, so real
## dialogue can be dropped in later without touching the rooms.

const V := NineVerbCommands.Commands
const LINES_PATH := "res://game/npc/npc_lines.json"
const PERSONAS_PATH := "res://assets/townsfolk_v6/personalities.json"
static var _data: Dictionary = {}
## Pier Library (CEC 16 Oct): placeholder until real dialogue is written. Speaks to the player in every act.
const LIBRARIAN_LINE := "Shh. Quiet voices under the pier, please. Returns go in the shell by the door."
const EXTRA := {"OctopusLibrarian": {"display": "Octopus Librarian", "kind": "librarian", "talkable": true,
	"overheard": [LIBRARIAN_LINE], "act3": [LIBRARIAN_LINE]}}

## Soft hints (CEC 16 Oct): townsfolk sometimes nudge, gently and indirectly, toward the same next goal the
## booth pirate would name (GHBoothHelpline.hint_for_progress). Lines: soft_hints.json, goal (the row's "until") ->
## kind -> [{id, text}]. Kinds: crab, librarian, townsfolk, patron (overheard on Look), market (no market NPCs yet).
const SOFT_PATH := "res://game/npc/soft_hints.json"
const SOFT_KINDS := ["crab", "librarian", "townsfolk"]
static var soft_chance := 0.34
static var _soft: Dictionary = {}

static func soft_lines() -> Dictionary:
	if _soft.is_empty():
		var f := FileAccess.open(SOFT_PATH, FileAccess.READ)
		_soft = JSON.parse_string(f.get_as_text()) if f else {}
	return _soft

## Pure: {goal, id, text} for this NPC kind; text "" when nothing fits (all done / no line for the kind).
static func soft_hint(kind: String, has: Callable, pick := 0) -> Dictionary:
	var row := GHBoothHelpline.hint_for_progress(has)
	var goal := String(row.get("until", ""))
	var arr: Array = soft_lines().get("goals", {}).get(goal, {}).get(kind, [])
	if arr.is_empty(): return {"goal": goal, "id": "", "text": ""}
	var d: Dictionary = arr[pick % arr.size()]
	return {"goal": goal, "id": String(d.id), "text": String(d.text)}

static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(LINES_PATH, FileAccess.READ)
		_data = JSON.parse_string(f.get_as_text()) if f else {}
		var p := FileAccess.open(PERSONAS_PATH, FileAccess.READ)
		if p:
			for c in JSON.parse_string(p.get_as_text()).get("characters", []):
				if _data.has(c.id): continue
				var dl: Dictionary = c.get("dialogue", {})
				_data[c.id] = {"display": c.name, "kind": "townsfolk", "talkable": true,
					"look": "%s, %s. %s" % [c.name, c.role, String(c.get("temperament", "")).capitalize()],
					"overheard": dl.get("talk", []) + dl.get("idle", []), "act3": dl.get("greeting", [])}
		for k in EXTRA:
			if not _data.has(k): _data[k] = EXTRA[k].duplicate(true)
	return _data

static func entry(id: String, kind := "") -> Dictionary:
	var d := data()
	if d.has(id): return d[id]
	var dflt: Dictionary = d.get("_%s_default" % kind, {"kind": kind, "talkable": false, "overheard": [], "act3": []})
	var e := dflt.duplicate(true); e["display"] = id
	return e

## Pure: what happens on TALK_TO. {speaker, text, to_player(bool), player_text, clip, talkable}
static func respond(id: String, kind := "", act3 := false, pick := 0) -> Dictionary:
	var e := entry(id, kind)
	var talkable := bool(e.get("talkable", false))
	if not talkable:
		return {"speaker": e.display, "text": "", "to_player": false, "talkable": false,
			"player_text": "They can't see me. Nobody here can." if not act3 else "%s isn't one for talking just now." % e.display, "clip": ""}
	var text := ""
	if String(e.get("kind", "")) == "townsfolk":
		text = GHAmbientLife.line(id, pick)   # ambient eight: gibberish, not personalities.json
	else:
		var arr: Array = e.get("act3" if act3 else "overheard", [])
		text = "" if arr.is_empty() else String(arr[pick % arr.size()])
	if not act3 and text != "": GHJournal.trigger("overheard:" + id)   # Revenant overhears -> journal clue
	return {"speaker": e.display, "text": text, "to_player": act3, "talkable": true, "clip": "Talk",
		"player_text": "" if act3 else "They talk past me, as if I weren't here."}

static func tag(hs: Node, id: String, kind: String) -> void:
	var e := entry(id, kind)
	hs.set_meta("npc_id", id); hs.set_meta("npc_kind", kind); hs.set_meta("talkable", bool(e.get("talkable", false)))
	if hs.get("look_text") != null and e.has("look") and kind in ["townsfolk", "crab"]: hs.set("look_text", e.look)

static func _rider(world: Node3D, parent: Node3D, id: String, kind: String, size: Vector3, lift: float) -> Node:
	var hs := GHHotspot.new()
	var e := entry(id, kind)
	hs.setup(String(e.display), Vector3.ZERO, size, String(e.get("look", "")), "", false)
	hs.name = "Hook_" + id
	hs.collision_layer = 1 << (world.HOTSPOT_LAYER - 1); hs.collision_mask = 0; hs.monitoring = false
	var s := parent.global_transform.basis.get_scale()
	hs.scale = Vector3(1.0 / s.x, 1.0 / s.y, 1.0 / s.z)   # world-sized box under scaled parents (crabs)
	parent.add_child(hs)
	hs.global_position = parent.global_position + Vector3(0, lift, 0)
	tag(hs, id, kind)
	return hs

## Townsfolk + crabs riders (Beach / outdoor rooms). Returns the hooks made.
static func attach(world: Node3D) -> Array:
	var made := []
	var main: Node3D = world.main
	var tf := main.get_node_or_null("Townsfolk")
	var npcs = tf.get("npcs") if tf else null
	if npcs is Dictionary:
		for id in npcs:
			made.append(_rider(world, npcs[id], String(id), "townsfolk", Vector3(0.8, 1.8, 0.8), 0.9))
	var b = main.get("bureau")
	if b:
		for k in b.crabs:
			made.append(_rider(world, b.crabs[k]["node"], String(k), "crab", Vector3(0.25, 0.2, 0.25), 0.08))
	if GHBoothHelpline.enabled(): GHBoothHelpline.attach(world)   # CEC 16 Oct: ringing booths, hint line
	GHLookout.attach(world)   # CEC 16 Oct: cliff stairs gate + Vane Brackett
	GHLookoutForest.attach(world)  # CEC 2026-11-05 pt348u: forest belt behind Lookout (no enter)
	GHStairRepair.attach(world)   # CEC 23 Oct: second solution, crafty merchant repairs the stairs
	GHHaltDepot.attach(world)     # v36 R2.16 Grey Harbour Halt: Pier 3 hatch + buried waiting room (P2.224-226)
	GHCaveFoliage.attach(world)   # CEC 22 Oct: bush row + gated Selkie cave mouth under the cliff stairs
	GHLens.attach(world)      # CEC 17 Oct: the Watcher's binoculars (airship window, lighthouse at night)
	GHCoinTelescope.attach(world)   # CEC 22 Oct: Vane's coin telescope (1 Groten a look, first free)
	GHCrate.attach(world)     # CEC 17 Oct: the PSY-CORP crate (Act 2+)
	GHLiefStand.attach(world)     # CEC 22 Oct: CS.19 Pages' Liquid Lief stand (slot 1: Market pier deck)
	GHLibraryLoop.attach(world)   # CEC 22 Oct: Octopus Librarian book loop, reading sightings 2-3, MISSING signs
	GHOldManCover.attach(world)   # CEC 22 Oct: old_man_cover_cutscene (CS.18), first sighting of the Watcher reading
	GHCliffFoliage.attach(world)  # CEC 22 Oct: phone-light bushes along the whole cliff wall foot (MultiMesh); last, so it sees every hotspot
	GHThicketIvy.attach(world)    # CEC 22 Oct: dense wood behind the stilt house + ivy up the cliff face (MultiMesh)
	GHCliffWindows.attach(world)  # CEC 22 Oct: windows on cliff-facing backs/sides, dim lamplight at night (MultiMesh decals)
	GHPropDressing.attach(world)  # CEC 22 Oct: the 39 free shortlist props (MultiMesh, no shadows, keep-out zones; typewriters hidden)
	GHSeaScorpionsFisherman.attach(world)  # CEC 2 Dec: Sea Scorpions fisherman seated in the canoe (visual only, no puzzle)
	GHPolyforkDressing.attach(world)   # CEC 2 Nov t283u: Polyfork placeholders (sloop, Selkie cave facade, band stage, boardwalk extras), original colours
	GHPolyforkExtras.attach(world)     # background walkers + Times boxes; new layer only, stage and landscape untouched
	GHWildlifeDressing.attach(world)   # CEC 2026-11-10: Polyfork wildlife batch 1, props only, own layer
	GHPierShells.attach(world)  # Brautigan: Pier 1-5 shells + Marker3D anchors (idempotent if layout already applied)
	GHTroupeCamp.attach(world)    # CEC 22 Oct: forest behind the Troupe coach, fire pit + log seats, band stage (static, MultiMesh)
	GHFinkmanBeach.attach(world)  # CEC 2026-11-05: Finkman Beach R1.01; after dressing so clearance sees ScreenCol etc.
	GHOldTobiasBench.attach(world)  # CEC 2026-11-05 2:49 PM: Old Tobias Pier 3 end bench R1.02 (not Tobias Wren)
	GHIngridPlaza.attach(world)   # CEC 2026-11-05 2:49 PM: Ingrid Plaza R2.04 + light pier/business wander
	if GHWorldDetail.enabled(): GHWorldDetail.attach(world)   # CEC 23 Oct: detail pass 1 (rooftops, pier, sheds/fences, Woods edge; MultiMesh)
	GHCarnivalPlay.attach(world)   # PROPOSED 19 Nov: Act 3 look from Pier4_FerrisTop_Camera; no stall prizes
	GHAct3Tideline.attach(world)   # PROPOSED 19 Nov: P3.02 captions + Act 3 Return When Ready crate
	GHBureauTax.attach(world)      # PROPOSED 19 Nov: Bureau apron loiter tax (warning, then 1 Groten)
	GHGordoEmporium.attach(world)  # Brautigan: Great Gordo's Sweet Emporium + back-room lab (idempotent; GH_GORDO_EMPORIUM=0 off)
	GHEmporiumDoor.attach(world)   # Brautigan sets R1, A1-PL5: Emporium front door locked until P1.06 (GH_EMPORIUM_DOOR=0 off)
	GHBureauLunchTable.attach(world)   # Brautigan sets R1, A1-PL2: lunch-table form hotspot + Thomasina door-to-table walk (GH_BUREAU_LUNCH_TABLE=0 off)
	GHAct1Boundary.attach(world)   # Brautigan sets R1, A1-PL6: Act 1 walk area until the harbour pass (GH_ACT1_BOUNDARY=0 off)
	GHPeninsulaExtension.attach(world)  # Brautigan: lighthouse peninsula extension + saucer clearing (idempotent; GH_PENINSULA_EXT=0 off)
	if GHAlleyMood.enabled(): GHAlleyMood.attach(world)   # CEC 22 Oct: Grey Harbour Alley + Woods mood (art only: pines, fog, glow, Times scraps)
	if GHBillboardRadio.enabled(): GHBillboardRadio.attach(world)   # CEC 22 Oct: MEAT Clown billboard + Vane's Aetherphone (art only)
	if GHBenchCorner.enabled(): GHBenchCorner.attach(world)   # CEC 23 Oct: rough bench corner by the beach booth (reading bench, branch booth + gulls, late-fine crab, mail stork)
	GHAct1Chain.attach(world)   # Act 1 spine: rest spot, lunch table, card drawer (GH_ACT1_SPINE=0 off)
	GHAct2Chain.attach(world)   # Act 2 spine: night rest at the hearth (GH_ACT2_SPINE=0 off)
	var buoy = main.get_meta("layout_buoy") if main.has_meta("layout_buoy") else null
	if buoy and buoy.get("sirena"):
		made.append(sirena_hook(world, buoy))
	return made

const SIRENA_LOOK := "Sirena, on the buoy: sea-foam-green skin, kelp-dark hair to her shoulders, a top of shells and a pale green tail curled over the barnacles. She leans back on her arms and sings to the gulls."

## Sirena (layout_v3 buoy): Look/Talk hotspot riding on her, pickable only while she is present; both verbs call
## the buoy's on_talk_or_look() (Cornelius's clue ballads). Not a townsperson: kind "siren".
static func sirena_hook(world: Node3D, buoy: Node3D) -> Node:
	var hs := GHHotspot.new()
	hs.setup("Sirena", Vector3.ZERO, Vector3(1.0, 1.4, 1.2), SIRENA_LOOK, "", false)
	hs.name = "Hook_Sirena"; hs.reachable = false
	hs.collision_mask = 0; hs.monitoring = false
	var sir: Node3D = buoy.sirena
	sir.add_child(hs)
	hs.position = Vector3(0, 0.45, 0.1)
	hs.set_meta("npc_id", "Sirena"); hs.set_meta("npc_kind", "siren"); hs.set_meta("talkable", true); hs.set_meta("buoy", buoy)
	hs.set_meta("layer", 1 << (world.HOTSPOT_LAYER - 1))
	_sync_sirena(hs, buoy)
	buoy.sirena_arrived.connect(_sync_sirena.bind(hs, buoy))
	buoy.sirena_left.connect(_sync_sirena.bind(hs, buoy))
	return hs

static func _sync_sirena(hs: Node, buoy: Node) -> void:
	if is_instance_valid(hs) and is_instance_valid(buoy):
		hs.collision_layer = int(hs.get_meta("layer")) if buoy.is_present() else 0

static func _psay(room: Node, t: String) -> void:
	var c := room.get_node_or_null("/root/C")
	if c and c.player: await c.player.say(t)

## Wait (bounded) while HarbourAudio's helpline voice clip is still playing.
static func _await_voice(room: Node, limit := 20.0) -> void:
	var ha := room.get_tree().root.get_node_or_null("HarbourAudio") if room.is_inside_tree() else null
	var t := 0.0
	while ha and ha.get("_call_voice") is AudioStreamPlayer and (ha.get("_call_voice") as AudioStreamPlayer).playing and t < limit:
		await room.get_tree().process_frame
		t += room.get_process_delta_time()

## Room verb fallback (GHDemoRoom). true = handled.
static func handle(room: Node, hs: Node, cmd: int) -> bool:
	if not hs.has_meta("npc_id"): return false
	var id := String(hs.get_meta("npc_id")); var kind := String(hs.get_meta("npc_kind"))
	if hs.has_meta("handler"):   # generic: CS.19 Liquid Lief stand (and later stands) answer interact(kind, verb)
		var verb: String = {V.LOOK_AT: "look", V.TALK_TO: "talk", V.PICK_UP: "take", V.USE: "use", V.OPEN: "use", V.PULL: "use"}.get(cmd, "")
		if verb == "": return false
		var lines: Array = hs.get_meta("handler").interact(kind, verb)
		if lines.is_empty(): return false
		for l in lines: await _psay(room, String(l))
		await GHAct1Chain.flush_pockets()
		return true
	if kind == "phone_booth":   # CEC 16 Oct: GHBoothHelpline
		var hl = hs.get_meta("helpline")
		var bid := String(hs.get_meta("booth_id"))
		if cmd == V.LOOK_AT:
			await _psay(room, "It's ringing. For me? Nobody here can see me." if hl and hl.ringing == bid else String(hs.get("look_text")))
			return true
		if not cmd in [V.USE, V.PICK_UP, V.OPEN, V.TALK_TO]: return false
		var world = room.get("world")
		var walk_in: bool = hl != null and hl.booth != null and bid == "pier" and world != null and hl.ringing == bid
		if walk_in: await hl.booth.enter(world)   # CEC 16 Oct: step in, door shuts, call inside
		var r: Dictionary = hl.answer(bid) if hl else {"answered": false, "lines": []}
		if not r.answered:
			await _psay(room, "I lift the receiver. Only the sea, breathing down the wire.")
			return true
		var story: bool = String(r.get("call", "")) != "hint"
		await _psay(room, "I lift the receiver. A voice is already talking." if story else "I lift the receiver. Someone on the other end can hear me.")
		var sp: Array = r.get("speakers", [])
		for i in r.lines.size():
			var who := String(sp[i]) if i < sp.size() else "pirate"
			hl.call_line.emit(String(r.ids[i]), who)
			await _psay(room, String(r.lines[i]) if who == "player" else "\"%s\"" % r.lines[i])
			await _await_voice(room)   # QA 17 Oct: don't cut the voiced clip off with the next line / the hang-up
		hl.hang_up(bid, String(r.get("call", "hint")))
		if walk_in: await hl.booth.leave(world)
		return true
	if kind == "binoculars":   # CEC 17 Oct: GHLens, the Watcher raises his binoculars
		var lens = hs.get_meta("lens")
		if cmd == V.LOOK_AT:
			await _psay(room, String(hs.get("look_text")))
			return true
		if not cmd in [V.USE, V.PICK_UP, V.TALK_TO, V.OPEN]: return false
		var world = room.get("world")
		if world and not lens.near():   # walk out to him first (bounded), like the beach room does
			world.walk_to(hs.get("walk_to"))
			var t := 0.0
			while world.get("target") != Vector3.INF and t < 20.0:
				await room.get_tree().process_frame; t += room.get_process_delta_time()
			world.set("target", Vector3.INF)
		if GHAct1Chain.enabled():
			var blocked := GHAct1Chain.binoculars_blocked()
			if blocked != "":
				await _psay(room, blocked)
				return true
		var no: String = lens.refuse()
		if no != "":
			await _psay(room, no)
			return true
		var v: String = await lens.choose()
		if v == "": return true
		var r: Dictionary = await lens.view(v)
		await _psay(room, String(r.line))
		return true
	if kind == "coin_telescope":   # CEC 22 Oct: GHCoinTelescope
		var sc = hs.get_meta("scope")
		if cmd == V.LOOK_AT:
			await _psay(room, String(hs.get("look_text")))
			return true
		if not cmd in [V.USE, V.PICK_UP, V.OPEN, V.PULL]: return false
		if not sc.reachable():
			await _psay(room, GHCoinTelescope.CLOSED_LINE)
			return true
		var r: Dictionary = await sc.use()
		for l in r.lines:
			if String(l) != "": await _psay(room, String(l))
		return true
	if kind == "psycorp_crate":   # CEC 17 Oct: GHCrate + GHCrateLock (P2.16)
		var crate = hs.get_meta("crate")
		if cmd == V.LOOK_AT:
			await _psay(room, crate.look_line())
			return true
		if not cmd in [V.USE, V.OPEN, V.PICK_UP, V.PULL]: return false
		for l in crate.use(): await _psay(room, String(l))
		return true
	if kind in ["crafty_merchant", "repair_planks"]:   # CEC 23 Oct: GHStairRepair (second stairs solution)
		var sr = hs.get_meta("stair_repair")
		if cmd == V.LOOK_AT:
			await _psay(room, sr.look_line(kind))
			return true
		if not cmd in [V.USE, V.TALK_TO, V.OPEN, V.PICK_UP, V.WALK_TO]: return false
		for l in sr.interact(kind): await _psay(room, String(l))
		return true
	if kind in ["lookout_gate", "lookout_keeper", "lantern_merchant"]:   # CEC 16 Oct: GHLookout errand
		var lk = hs.get_meta("lookout")
		if cmd == V.LOOK_AT:
			await _psay(room, lk.look_line(kind))
			return true
		if not cmd in [V.USE, V.TALK_TO, V.OPEN, V.PICK_UP, V.WALK_TO]: return false
		for l in lk.interact(kind): await _psay(room, String(l))
		return true
	if kind == "shell_note":   # CEC 16 Oct: the Bureau shell hiding a crab's note (GHBureauBeach)
		if cmd == V.LOOK_AT:
			await _psay(room, GHBureauBeach.NOTE_LOOK if hs.get_parent().get_meta("found", false) else String(hs.get("look_text")))
			return true
		if not cmd in [V.PICK_UP, V.USE, V.OPEN]: return false
		var r := GHBureauBeach.reveal(hs.get_parent())
		await _psay(room, "Under the shell: a rolled note, crab-sized. I unroll it with one finger.")
		await _psay(room, r.text)
		return true
	if kind == "siren":
		var buoy = hs.get_meta("buoy")
		if cmd == V.LOOK_AT: await _psay(room, String(hs.get("look_text")))
		elif cmd != V.TALK_TO: return false
		var sang: bool = buoy.on_talk_or_look() if buoy else false
		if cmd == V.TALK_TO and not sang: await _psay(room, "She is mid-song. I listen.")
		return true
	if cmd == V.LOOK_AT:
		await _psay(room, String(hs.get("look_text")))
		if kind == "patron" and randf() < soft_chance:   # overheard at the next table: a soft nudge
			var sh := soft_hint("patron", func(e): return GHJournal.has_entry(e), randi())
			if sh.text != "": await _psay(room, "(overheard) \"%s\"" % sh.text)
		return true
	if cmd != V.TALK_TO: return false
	var world = room.get("world")
	var r := respond(id, kind, world != null and bool(world.get("act3")), randi())
	if r.talkable and kind in SOFT_KINDS and randf() < soft_chance:
		var sh := soft_hint(kind, func(e): return GHJournal.has_entry(e), randi())
		if sh.text != "": r.text = sh.text
	var tf = world.main.get_node_or_null("Townsfolk") if world else null
	var body = tf.get("npcs").get(id) if tf and tf.get("npcs") is Dictionary else null
	if r.text != "":
		if body and body.has_method("set_talking"): body.set_talking(true)
		if tf and body and tf.has_method("_say"): tf._say(body, r.text)
		elif r.to_player:
			await _psay(room, "%s: \"%s\"" % [r.speaker, r.text])
		else:
			await _psay(room, "(%s, to no one in particular) \"%s\"" % [r.speaker, r.text])
	if r.player_text != "": await _psay(room, r.player_text)
	if body and body.has_method("set_talking"):
		await room.get_tree().create_timer(2.5).timeout
		body.set_talking(false)
		if tf and tf.has_method("_say"): tf._say(body, "")
	return true

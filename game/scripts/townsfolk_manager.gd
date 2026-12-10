extends Node3D
## Grey Harbour v5 townsfolk: spawns the 8 townspeople from routes_v5.json + personalities.json, runs the
## meeting pairings (wait for the partner, face each other, alternate Talk / Listen, subtitles), paces the
## partners so they arrive together, and feeds every NPC its neighbours (other townsfolk + the player) for
## steering.  Drop the whole folder into a project (e.g. res://townsfolk_v5/) and add townsfolk_example.tscn
## or this script on a Node3D.  No lights, no godot-pier dependencies; hooks are signals (see NOTES.md).

signal npc_line(npc_id: String, display_name: String, text: String, partner_id: String)
signal meeting_started(pair_id: String, a: String, b: String)
signal meeting_ended(pair_id: String)

const NPC_SCRIPT := preload("npc_controller.gd")

@export var data_dir := "res://townsfolk_v5"          # holds routes_v5.json, personalities.json and townsfolk/*.glb
@export var routes_file := "routes_v5.json"            # v6 (godot-pier): Ops ships the same routes as routes_v6.json
@export var player_path: NodePath                      # the player body (godot-pier: ../Player)
@export var show_subtitles := true
@export var subtitle_color := Color(0.80, 0.85, 0.90, 1.0)   # pale grey-blue, unshaded (adds no light)
@export var use_navigation_avoidance := false          # RVO via NavigationAgent3D instead of the built-in steering
@export var only: PackedStringArray = PackedStringArray()   # spawn a subset (empty = all 8)
@export var rng_seed := 1840
@export var fade_end := 48.0            # godot-pier mobile budget: meshes fade out past this (0 = off)
@export var anim_range := 60.0          # stop animating extras further than this from the camera (0 = off)

var rules := {}
var npcs := {}             # id -> controller
var pairs := {}            # pair id -> {members, first_speaker, chat_s, cool_until, state, speaker, turn_t, lines_said, meets}
var partner_of := {}       # npc id -> pair id
var stands := {}           # npc id -> Vector3 meeting point
var personas := {}
var player: Node3D = null
var time := 0.0
var _rng := RandomNumberGenerator.new()
var _subs := {}            # npc id -> Label3D
var log_events: Array = []


func _ready() -> void:
	_rng.seed = rng_seed
	var data: Dictionary = _json(data_dir.path_join(routes_file))
	var pj: Dictionary = _json(data_dir.path_join("personalities.json"))
	for c in pj.get("characters", []):
		personas[c["id"]] = c
	rules = data.get("rules", {})
	if player_path != NodePath(""):
		player = get_node_or_null(player_path) as Node3D
	var routes := {}
	for r in data["routes"]:
		routes[r["npc"]] = r
	for sp in data.get("meeting_spots", []):
		for m in sp["stands"]:
			var p: Array = sp["stands"][m]["point"]
			stands[m] = Vector3(p[0], p[1], p[2])
	for pr in data.get("pairings", []):
		pairs[pr["id"]] = {"members": pr["members"], "first_speaker": pr.get("first_speaker", pr["members"][0]), "chat_s": float(pr.get("chat_s", 18.0)),
			"cool_until": 0.0, "state": "idle", "speaker": "", "turn_t": 0.0, "chat_t": 0.0, "meets": []}
		for m in pr["members"]:
			partner_of[m] = pr["id"]
	var k := 0
	for cfg in data["npcs"]:
		var id: String = cfg["name"]
		if only.size() > 0 and not only.has(id):
			continue
		var route: Dictionary = routes[id]
		var adj := GHAmbientLife.route_for_act(id, route, cfg.get("start", {}))
		route = adj.route
		cfg = cfg.duplicate(true)
		cfg["start"] = adj.start
		if GHAmbientLife.in_act1():
			var meet_i := int(route.get("meet_index", -1))
			var rpts: Array = route.get("points", [])
			if meet_i >= 0 and meet_i < rpts.size():
				var mp: Array = rpts[meet_i]
				stands[id] = Vector3(float(mp[0]), float(mp[1]), float(mp[2]))
		var ps := load(data_dir.path_join(cfg["glb"])) as PackedScene
		if ps == null:
			push_warning("townsfolk: missing " + cfg["glb"])
			continue
		var body := CharacterBody3D.new()
		body.set_script(NPC_SCRIPT)
		body.use_nav_avoidance = use_navigation_avoidance
		add_child(body)
		body.setup(cfg, route, ps.instantiate() as Node3D, rules, self, rng_seed + k)
		body.arrived.connect(_on_arrived)
		npcs[id] = body
		reduce_clipping(body)
		for mi in body.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if fade_end > 0.0:
				m.visibility_range_end = fade_end
				m.visibility_range_end_margin = 6.0
				m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		k += 1
		if show_subtitles:
			var lb := Label3D.new()
			lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lb.shaded = false
			lb.fixed_size = false
			lb.pixel_size = 0.0028
			lb.font_size = 40
			lb.outline_size = 8
			lb.modulate = subtitle_color
			lb.outline_modulate = Color(0.08, 0.1, 0.13, 0.9)
			lb.width = 900.0
			lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lb.position = Vector3(0, float(cfg.get("height_m", 1.6)) + 0.35, 0)
			lb.visible = false
			body.add_child(lb)
			_subs[id] = lb


## godot-pier (1 Oct 2026): the outer clothing layers are pushed out a little along their normals (material
## grow), so legs and trousers swinging back don't poke through coat tails and skirts, and the girl's pinafore stays
## in front of her skirt. Per mesh-name suffix, metres; checked on walk-cycle contact sheets.
const CLOTH_GROW := {"_CoatTails": 0.03, "_CoatSkirt": 0.01, "WomanBonnet_Skirt": 0.016, "GirlPinafore_Skirt": 0.006,
	"GirlPinafore_Apron": 0.018, "DockWorker_Apron": 0.01, "_Shawl": 0.006}


## godot-pier (2 Oct 2026): Martha's boots never show below her floor-length skirt, but the heel poked out through
## the back of the hem on every back-swing (walk contact sheets, side and 3/4 back). They are simply not drawn.
const HIDE_UNDER_SKIRT := ["WomanBonnet_Boots"]


static func reduce_clipping(root_node: Node) -> void:
	for mi in root_node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if HIDE_UNDER_SKIRT.has(String(m.name)):
			m.visible = false
			continue
		var g := 0.0
		for k in CLOTH_GROW:
			if String(m.name).ends_with(k) or String(m.name) == k:
				g = CLOTH_GROW[k]
		if g <= 0.0 or m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var mat := m.get_active_material(i)
			if mat is StandardMaterial3D:
				var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.grow = true
				sm.grow_amount = g
				m.set_surface_override_material(i, sm)


func _json(path: String) -> Dictionary:
	var txt := FileAccess.get_file_as_string(path)
	var d = JSON.parse_string(txt)
	if typeof(d) != TYPE_DICTIONARY:
		push_error("townsfolk: cannot read " + path)
		return {}
	return d


## Everyone the NPC should steer around.  The partner counts with a small radius near the meeting spot so the
## two can stand ~1 m apart to talk.
func neighbours_of(npc) -> Array:
	var out := []
	var pid: String = partner_of.get(npc.npc_id, "")
	for id in npcs:
		var o = npcs[id]
		if o == npc:
			continue
		var e := {"pos": o.global_position, "vel": o.flat_velocity(), "player": false}
		if pid != "" and partner_of.get(id, "") == pid:
			var near_spot: bool = npc.global_position.distance_to(stands.get(npc.npc_id, Vector3.INF)) < 3.0
			if near_spot or o.state != o.State.WALK or npc.state != npc.State.WALK:
				e["r"] = 0.7
		out.append(e)
	if player:
		var pv := Vector3.ZERO
		if player is CharacterBody3D:
			pv = (player as CharacterBody3D).velocity
			pv.y = 0.0
		out.append({"pos": player.global_position, "vel": pv, "player": true})
	return out


func _eta(n) -> float:
	## seconds until npc `n` next stands on its meeting point (walking at move speed, pauses included)
	if n.state == n.State.WAIT:
		return 0.0
	var cnt: int = n.points.size()
	var d: int = n.dir
	var t := 0.0
	var i: int = n.idx
	var pos: Vector3 = n.global_position
	if n.state != n.State.WALK:            # standing on point idx; the next leg starts there
		t = maxf(n.state_timer, 0.0)
		pos = n.points[n.idx]
		i = _step(n, n.idx, d)
		d = _step_dir(n, n.idx, d)
	for _k in range(cnt * 4):
		t += Vector2(pos.x - n.points[i].x, pos.z - n.points[i].z).length() / maxf(n.move_speed, 0.05)
		if i == n.meet_index:
			return t
		t += float(n.pauses.get(i, {}).get("seconds", 0.0))
		pos = n.points[i]
		var j := _step(n, i, d)
		d = _step_dir(n, i, d)
		i = j
	return 1e9


func _step(n, i: int, d: int) -> int:
	var cnt: int = n.points.size()
	if n.loop:
		return posmod(i + d, cnt)
	if i + d < 0 or i + d >= cnt:
		return i - d
	return i + d


func _step_dir(n, i: int, d: int) -> int:
	if n.loop:
		return d
	return -d if (i + d < 0 or i + d >= n.points.size()) else d


func _on_arrived(n, index: int) -> void:
	var pid: String = partner_of.get(n.npc_id, "")
	var pr: Dictionary = pairs.get(pid, {})
	var partner = null
	if pid != "":
		for m in pr["members"]:
			if m != n.npc_id and npcs.has(m):
				partner = npcs[m]
	if index == n.meet_index and partner != null and time >= pr["cool_until"] and pr["state"] == "idle":
		# godot-pier (2 Oct 2026): only stop and wait if the partner can actually get here within max_wait_s.
		# A ping-pong route passes a mid-route meeting point twice per cycle (Mr Thorne at east_quay), and the
		# second pass used to cost a 22 s idle and a wait timeout every cycle for nobody.
		var max_wait := float(rules.get("max_wait_s", 22.0))
		var eta := _eta(partner)
		if eta <= max_wait:
			n.start_wait(max_wait, stands.get(partner.npc_id, partner.global_position))
			log_events.append([snappedf(time, 0.1), "wait", n.npc_id])
			return
		log_events.append([snappedf(time, 0.1), "no_wait", n.npc_id, snappedf(eta, 0.1)])
	if n.pauses.has(index):
		var pz: Dictionary = n.pauses[index]
		var extra := 0.0
		if partner != null and index != n.meet_index:
			# pacing: stretch this pause so both partners reach the meeting spot together
			var mine := float(pz["seconds"]) + _eta_from_point(n, index)
			var target := maxf(_eta(partner), float(pr["cool_until"]) - time)
			extra = clampf(target - mine, 0.0, float(rules.get("align_max_extra_pause_s", 45.0)))
		n.start_pause(float(pz["seconds"]) + extra, pz["clip"])


func _eta_from_point(n, index: int) -> float:
	var save_idx: int = n.idx
	var save_state: int = n.state
	n.idx = index
	n.state = n.State.PAUSE
	n.state_timer = 0.0
	var t := _eta(n)
	n.idx = save_idx
	n.state = save_state
	return t	# (state_timer is set by start_pause right after)


func on_wait_timeout(n) -> void:
	log_events.append([snappedf(time, 0.1), "wait_timeout", n.npc_id])


var _cull_t := 0.0


func _process(delta: float) -> void:
	_cull_t -= delta
	if _cull_t > 0.0 or anim_range <= 0.0:
		return
	_cull_t = 0.5
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for id in npcs:
		var n = npcs[id]
		if n.anim:
			n.anim.active = cam.global_position.distance_to(n.global_position) < anim_range


func _physics_process(delta: float) -> void:
	time += delta
	for pid in pairs:
		var pr: Dictionary = pairs[pid]
		var a = npcs.get(pr["members"][0])
		var b = npcs.get(pr["members"][1])
		if a == null or b == null:
			continue
		if pr["state"] == "idle" and a.is_waiting() and b.is_waiting():
			pr["state"] = "chat"
			pr["chat_t"] = pr["chat_s"]
			pr["speaker"] = pr["first_speaker"]
			pr["turn_t"] = 0.0
			pr["meets"].append(snappedf(time, 0.1))
			a.start_chat(b.global_position)
			b.start_chat(a.global_position)
			meeting_started.emit(pid, a.npc_id, b.npc_id)
			log_events.append([snappedf(time, 0.1), "chat", pid])
		elif pr["state"] == "chat":
			pr["chat_t"] -= delta
			pr["turn_t"] -= delta
			a.face_point = b.global_position
			b.face_point = a.global_position
			if pr["chat_t"] <= 0.0:
				pr["state"] = "idle"
				pr["cool_until"] = time + float(rules.get("cooldown_s", 30.0))
				_say(a, "")
				_say(b, "")
				a.resume()
				b.resume()
				meeting_ended.emit(pid)
				log_events.append([snappedf(time, 0.1), "chat_end", pid])
			elif pr["turn_t"] <= 0.0:
				var tr: Array = rules.get("turn_s", [3.5, 6.0])
				pr["turn_t"] = _rng.randf_range(float(tr[0]), float(tr[1]))
				var sp = a if pr["speaker"] == a.npc_id else b
				var li = b if sp == a else a
				sp.set_talking(true)
				li.set_talking(false)
				var first: bool = pr["chat_t"] > pr["chat_s"] - 0.5
				_say(sp, _line(sp.npc_id, "greeting" if first else "talk"), li.npc_id)
				_say(li, "")
				pr["speaker"] = li.npc_id        # swap for the next turn


func _line(id: String, kind: String) -> String:
	# Generic extras only. personalities.json stays on disk; these eight no longer speak it.
	return GHAmbientLife.line(id, int(time * 2.0) + (0 if kind == "talk" else 3))


func _say(n, text: String, partner_id := "") -> void:
	# These eight murmur. The syllable line is not shown over their heads.
	var murmured := text != "" and GHAmbientLife.is_gibberish(text)
	if text != "" and not murmured:
		npc_line.emit(n.npc_id, n.display_name, text, partner_id)
	if murmured:
		GHAmbientLife.play(n, n.npc_id)
	var lb: Label3D = _subs.get(n.npc_id)
	if lb:
		lb.text = "" if murmured else text
		lb.visible = text != "" and not murmured

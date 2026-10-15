extends Node
## The Watcher's preset branching dialogue (shipping path for Steam / iOS / Android).
##
## Loads res://dialogue/watcher.json (format: dialogue/README.md), shows each Watcher line in the existing
## DialogueUI box, offers the player's choices as buttons (mouse, touch, keys 1-9, gamepad), sets flags, picks the
## greeting from the day/night clock (scripts/day_night.gd) and plays the line's pre-rendered voice file
## (res://audio/voice/watcher/<id>.ogg, Cornelius' recordings) from the Watcher's head when it exists, else the line
## is text only (logged once per id).
##
## Voice playback (CEC, 7 Oct 2026):
##  - one AudioStreamPlayer3D at the Watcher's head on HarbourAudio's dry "Voice" bus (HarbourAudio makes and owns
##    it: 80 Hz low cut, -1 dB limiter; the runner never adds a second bus or effects of its own). Close and clear: 0 dB up to ~7 m, then a gentle roll-off
##    (inverse distance, unit_size 5, capped at 0 dB, light distance filter).
##  - the text types out in step with the voice: DialogueUI follows the clip's playback position and its speech
##    spans (res://dialogue/voice_timing.json, tools/dialogue/voice_timing.py; phrases paired with spans by
##    DialogueUI.align_phrases()), so it holds through his pauses and each phrase appears as he says it (one average speed drifted up to 1.4 s off the speech).
##  - a cut line (skip, choice, closing the box) fades out over CUT_FADE_S on its own player while the next line
##    starts at once on the other one (A/B pair; the next clip opens with ~0.15 s of room tone, so they never overlap
##    audibly) instead of being chopped mid-word.
##  - random branches (the hub's "What else, little ghost?" family) never pick the same line twice running.
##  - advance (tap / click the text, Space, Enter, gamepad A): 1st completes the text, 2nd stops the audio,
##    3rd takes "Continue." when that is the only way on. Picking any choice stops the line before the next starts.
##  - barks use the same files and player, and wait for quiet: never during a conversation or the open box, never
##    over another line (his own or the live TTS), at least bark_gap_sec after any line and bark_min_interval_sec
##    after the last bark.
##  - per-line trims: VOICE_GAIN_DB (empty: w_market_010 is re-mastered, its -1.5 dB trim is gone) or a node's
##    "voice_gain_db".
##
## Hooks kept for Cornelius: every Watcher line (conversation and barks) still fires Main.reply_ready(text).
## For a line that has its own voice file (or no file and live_tts_for_missing=false) WatcherVoice is told not
## to send that one line to the TTS server (its voice_enabled is switched off around the emit and restored at
## once), and the runner ducks the music and ambience through HarbourAudio.duck_for_dialogue() while the file plays
## (Cornelius' public API, depths from [audio] music_duck_db / ambience_duck_db). That is the only duck: the runner
## no longer raises WatcherVoice.speaking_changed itself. Nothing in voice/, audio/ or tools/watcher_tts/ is changed.
##
## The old free-text LLM path stays as a debug toggle: [dialogue] llm_debug=true in npc_config.cfg
## (or `-- --llm_debug=1`). Default is off: preset chains.
## Flags persist in user://watcher_dialogue_state.json. Debug: `-- --dialogue_reset`, `-- --dialogue_flags=a,b`,
## `-- --dialogue_persist=0` (no save file), `-- --dialogue_barks=0`.

signal line_shown(id: String, text: String)
signal choices_offered(texts: Array)
signal flag_set(flag: String)
signal dialogue_started(entry: String)
signal dialogue_ended

const DIALOGUE_PATH := "res://dialogue/watcher.json"
const STATE_PATH := "user://watcher_dialogue_state.json"
const Cfg := preload("res://voice/voice_config.gd")
const PERIODS := ["morning", "noon", "twilight", "dark"]
const VOICE_BUS := "Voice"         # dry dialogue bus, made and owned by HarbourAudio (ensure_voice_bus())
const VOICE_GAIN_DB := {}   # per-line in-game trims (w_market_010's -1.5 dB dropped: re-mastered to -1.78 dBTP)
const VOICE_LEAD_S := 0.15         # qa.json: ~0.15 s of room tone before and after the speech in every file
const VOICE_TAIL_S := 0.15
const TIMING_PATH := "res://dialogue/voice_timing.json"
const CUT_FADE_S := 0.09           # fade of a line that is cut short (skip / choice / close)
const HEAD_FALLBACK := Vector3(0, 1.72, 0)

# ---- settings ([dialogue] in npc_config.cfg)
var llm_debug := false             # true: the old LineEdit + LLM path instead of preset chains
var barks_enabled := true
var live_tts_for_missing := false  # true: lines without a voice file go to WatcherVoice's live TTS (dev preview only)
var voice_volume_db := 3.0
var bark_idle_sec := Vector2(28.0, 45.0)      # player lingers in the talk zone without talking
var bark_ambient_sec := Vector2(60.0, 100.0)  # player is within ambient_radius but not in the talk zone
var ambient_radius := 22.0
var bark_gap_sec := 8.0            # quiet after any Watcher line (conversation or bark) before a bark may start
var bark_min_interval_sec := 20.0  # between two barks
var persist := true
var state_path := STATE_PATH
var period_override := ""          # tests: force a period without a DayNight node

# ---- data / state
var doc := {}
var nodes := {}                    # id -> node Dictionary
var flags := {}                    # flag -> true
var active := false
var current_id := ""
var last_text := ""
var history: Array[String] = []    # line ids shown since start() (tests, autopilot)
var load_error := ""

# ---- scene refs (setup())
var main: Node
var ui: Node
var watcher: Node3D
var player: Node3D
var day_night: Node

var _pending_kind := ""            # "" | "choices" | "continue" | "end"
var _pending: Array = []           # choices (Dictionaries) waiting for the line to finish typing
var _continue_to := ""
var _offered := false
var _voice3d: AudioStreamPlayer3D   # the current line's player (A/B pair, swapped on a cut so the old one can fade)
var _voice3d_alt: AudioStreamPlayer3D
var _fade_tweens := {}             # player -> Tween
var timing := {}                   # id -> {length, speech: [[start, end], ...]} (voice_timing.json)
var _last_pick := {}               # random branch id -> the target it picked last time
var _voice2d: AudioStreamPlayer
var _ducking := false
var _rng := RandomNumberGenerator.new()
var _visit_areas: Array = []       # [{flag, boxes: [AABB], points: [[Vector3, r]], nodes: [[Node3D, r]]}]
var _visit_t := 0.0
var _near := false
var _idle_t := 0.0
var _idle_next := 30.0
var _amb_t := 0.0
var _amb_next := 70.0
var _appr_t := -1.0
var _last_bark := ""
var _last_bark_ms := -1000000
var _voice_end_ms := -1000000      # when the last voiced line stopped or finished
var _voice_id := ""                # id of the line playing now
var _missing_logged := {}          # id -> true: a missing voice file is logged once


func _ready() -> void:
	_rng.randomize()
	_load_config()
	if load_data(DIALOGUE_PATH) != OK:
		push_error("[dialogue] " + load_error)
	persist = Cfg.user_arg("dialogue_persist", persist)   # `-- --dialogue_persist=0`: captures / tests leave no save
	_load_state()
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		if kv[0] == "dialogue_reset":
			flags.clear()
			_save_state()
		elif kv[0] == "dialogue_flags" and kv.size() > 1:
			for f in kv[1].split(",", false):
				flags[f.strip_edges()] = true
	_idle_next = _rng.randf_range(bark_idle_sec.x, bark_idle_sec.y)
	_amb_next = _rng.randf_range(bark_ambient_sec.x, bark_ambient_sec.y)
	print("[dialogue] %s: %d nodes, %d Watcher lines, mode=%s, flags=%s" % [DIALOGUE_PATH, nodes.size(), line_ids().size(),
		"llm_debug" if llm_debug else "preset", ",".join(PackedStringArray(flags.keys()))])


func _load_config() -> void:
	var cf: ConfigFile = Cfg.load_cfg()
	llm_debug = bool(cf.get_value("dialogue", "llm_debug", llm_debug))
	barks_enabled = bool(cf.get_value("dialogue", "barks", barks_enabled))
	live_tts_for_missing = bool(cf.get_value("dialogue", "live_tts_for_missing", live_tts_for_missing))
	voice_volume_db = float(cf.get_value("dialogue", "voice_volume_db", voice_volume_db))
	ambient_radius = float(cf.get_value("dialogue", "ambient_radius", ambient_radius))
	llm_debug = Cfg.user_arg("llm_debug", llm_debug)
	barks_enabled = Cfg.user_arg("dialogue_barks", barks_enabled)


## Scene wiring (main.gd calls this once after add_child).
func setup(main_: Node, ui_: Node, watcher_: Node3D, player_: Node3D, day_night_: Node) -> void:
	main = main_
	ui = ui_
	watcher = watcher_
	player = player_
	day_night = day_night_
	ensure_voice_bus()
	_voice3d = _make_player3d("WatcherPresetVoice")
	_voice3d_alt = _make_player3d("WatcherPresetVoiceB")
	_voice2d = AudioStreamPlayer.new()
	_voice2d.finished.connect(_on_voice_finished.bind(_voice2d))
	add_child(_voice2d)
	_load_timing()
	if ui and "voice_clock" in ui:
		ui.voice_clock = voice_position
	if ui and ui.has_signal("advance_requested"):
		ui.advance_requested.connect(advance)
	_build_visit_areas.call_deferred()


func _make_player3d(pname: String) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.name = pname
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.unit_size = 5.0           # with voice_volume_db (+3) and max_db 0: full level to ~7 m, -6 dB at ~14 m
	p.max_db = 0.0              # never louder than the file (peaks ~-1.5 dBTP)
	p.max_distance = 40.0
	p.panning_strength = 0.6    # keep him near the middle: close, not hard-panned when the camera turns
	p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	p.attenuation_filter_cutoff_hz = 9000.0
	p.attenuation_filter_db = -12.0   # a gentle dulling with distance only
	p.finished.connect(_on_voice_finished.bind(p))
	if watcher:
		watcher.add_child(p)
	else:
		add_child(p)
	return p


func _load_timing() -> void:
	var f := FileAccess.open(TIMING_PATH, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f else null
	if typeof(d) == TYPE_DICTIONARY and typeof(d.get("lines")) == TYPE_DICTIONARY:
		timing = d["lines"]
	else:
		print("[dialogue] no %s: voiced lines type at an even pace" % TIMING_PATH)


## Speech spans (s, from the clip start) for a voiced line; [] when unknown or stale (clip length changed).
func speech_spans(id: String, stream: AudioStream) -> Array:
	var t: Dictionary = timing.get(id, {})
	if t.is_empty() or stream == null or absf(float(t.get("length", 0.0)) - stream.get_length()) > 0.06:
		return []
	return t.get("speech", [])


## Seconds into the clip the listener is hearing now (-1 when no line is playing). DialogueUI's reveal clock.
func voice_position() -> float:
	var p: Node = _voice3d if (_voice3d and _voice3d.playing) else (_voice2d if (_voice2d and _voice2d.playing) else null)
	if p == null:
		return -1.0
	return maxf(0.0, p.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency())


## The dialogue voice bus. HarbourAudio makes and owns it at startup; an existing "Voice" bus is used as it is (no
## effects added). Only with no HarbourAudio at all (a bare test scene) is one made here, the same way.
static func ensure_voice_bus() -> int:
	var idx := AudioServer.get_bus_index(VOICE_BUS)
	if idx >= 0:
		return idx
	var ml := Engine.get_main_loop() as SceneTree
	var ha: Node = ml.root.get_node_or_null("HarbourAudio") if ml else null
	if ha and ha.has_method("ensure_voice_bus"):
		return ha.ensure_voice_bus()
	idx = Cfg.ensure_bus(VOICE_BUS)
	var hp := AudioEffectHighPassFilter.new()
	hp.cutoff_hz = 80.0
	AudioServer.add_bus_effect(idx, hp)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(idx, lim)
	print("[dialogue] made the '%s' bus (low cut 80 Hz, limiter -1 dB) -> Master" % VOICE_BUS)
	return idx


func preset_mode() -> bool:
	return not llm_debug and not nodes.is_empty()


# ================================================================== data

func load_data(path: String) -> int:
	load_error = ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		load_error = "cannot open %s" % path
		return ERR_FILE_NOT_FOUND
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("nodes"):
		load_error = "%s is not a dialogue file (no 'nodes')" % path
		return ERR_PARSE_ERROR
	doc = parsed
	nodes.clear()
	for n in doc["nodes"]:
		nodes[str(n["id"])] = n
	return OK


func line_ids() -> Array[String]:
	var out: Array[String] = []
	for n in doc.get("nodes", []):
		if str(n.get("speaker", "")) == "watcher":
			out.append(str(n["id"]))
	return out


func node_type(n: Dictionary) -> String:
	return str(n.get("type", "line"))


func period() -> String:
	if period_override != "":
		return period_override
	if day_night and "period" in day_night:
		return str(day_night.period)
	var ha := get_node_or_null("/root/HarbourAudio")
	if ha and ha.has_method("get_time_of_day"):
		return str(ha.get_time_of_day())
	return "twilight"


## A condition is "flag", "!flag" or an Array of those (all must hold).
func check_flags(cond) -> bool:
	if cond == null:
		return true
	if typeof(cond) == TYPE_ARRAY:
		for c in cond:
			if not check_flags(c):
				return false
		return true
	var s := str(cond).strip_edges()
	if s == "":
		return true
	if s.begins_with("!"):
		return not flags.get(s.substr(1), false)
	return flags.get(s, false)


func check_time(t) -> bool:
	if t == null:
		return true
	var p := period()
	if typeof(t) == TYPE_ARRAY:
		return t.is_empty() or p in t
	return str(t) == p


## Does a node / choice / branch entry pass its require_flag and time conditions right now?
func eligible(d: Dictionary) -> bool:
	return check_flags(d.get("require_flag")) and check_time(d.get("time"))


## The targets a branch node could go to right now: the first match, or every match when "random".
func candidates(id: String) -> Array[String]:
	var out: Array[String] = []
	var n: Dictionary = nodes.get(id, {})
	if node_type(n) != "branch":
		out.append(id)
		return out
	for b in n.get("branches", []):
		if eligible(b):
			out.append(str(b["next"]))
			if not n.get("random", false):
				break
	if out.is_empty():
		out.append(str(n.get("next", "")))
	return out


## Follow branch nodes to the line or menu they lead to now ("" if broken).
func resolve(id: String) -> String:
	for i in 32:
		var n: Dictionary = nodes.get(id, {})
		if n.is_empty():
			push_warning("[dialogue] missing node '%s'" % id)
			return ""
		if node_type(n) != "branch":
			return id
		var c := candidates(id)
		if n.get("random", false):
			var pool := c.duplicate()
			if pool.size() > 1:
				pool.erase(_last_pick.get(id, ""))   # never the same line twice running
			var pick: String = pool[_rng.randi() % pool.size()]
			_last_pick[id] = pick
			id = pick
		else:
			id = c[0]
	push_warning("[dialogue] branch loop at '%s'" % id)
	return ""


func visible_choices(n: Dictionary) -> Array:
	var out := []
	for ch in n.get("choices", []):
		if eligible(ch):
			out.append(ch)
	return out


func set_flag(f, on := true) -> void:
	if f == null:
		return
	if typeof(f) == TYPE_ARRAY:
		for x in f:
			set_flag(x, on)
		return
	var s := str(f).strip_edges()
	if s == "" or flags.get(s, false) == on:
		return
	if on:
		flags[s] = true
	else:
		flags.erase(s)
	print("[dialogue] flag %s %s" % [s, "set" if on else "cleared"])
	flag_set.emit(s)
	_save_state()


# ================================================================== conversation

func start(entry := "") -> void:
	if nodes.is_empty():
		return
	stop_voice()
	active = true
	history.clear()
	if entry == "":
		var e: Dictionary = doc.get("entry", {})
		entry = str(e.get("return", "")) if flags.get("met_watcher", false) else str(e.get("first_meeting", ""))
	dialogue_started.emit(entry)
	_goto(entry)


func stop() -> void:
	if not active:
		return
	active = false
	_pending_kind = ""
	_pending = []
	stop_voice()
	if ui and ui.has_method("clear_choices"):
		ui.clear_choices()
	dialogue_ended.emit()


## The player picked button `index` (from DialogueUI.choice_picked, keys 1-9, or a test).
func pick(index: int) -> void:
	if not active or not _offered:
		return
	match _pending_kind:
		"choices":
			if index < 0 or index >= _pending.size():
				return
			var ch: Dictionary = _pending[index]
			_offered = false
			if ui and ui.has_method("add_player_line"):
				ui.add_player_line(str(ch["text"]))
			set_flag(ch.get("set_flag"))
			_stop_players()                     # a choice cuts the line; the next one starts clean
			_goto(str(ch["next"]))
		"continue":
			_offered = false
			_stop_players()
			_show(_continue_to)
		"end":
			_offered = false
			if ui and ui.has_method("close") and ui.get("is_open"):
				ui.close()          # -> main._on_dialogue_closed -> stop()
			else:
				stop()


## True once the current line has finished typing and its buttons are up.
func awaiting_choice() -> bool:
	return active and _offered


func offered_texts() -> Array:
	var t := []
	match _pending_kind:
		"choices":
			for ch in _pending:
				t.append(str(ch["text"]))
		"continue":
			t.append("Continue.")
		"end":
			t.append("Step back.")
	return t


func _goto(id: String) -> void:
	var rid := resolve(id)
	if rid == "":
		stop()
		return
	_show(rid)


func _show(rid: String) -> void:
	var n: Dictionary = nodes[rid]
	if node_type(n) == "menu":
		_offer(n, "choices")
		return
	current_id = rid
	history.append(rid)
	set_flag(n.get("set_flag"))
	if ui and ui.has_method("clear_choices"):
		ui.clear_choices()
	var text := str(n.get("text", ""))
	last_text = text
	var stream := voice_for(n)
	if ui and ui.has_method("add_watcher_line"):
		if stream:   # type in step with the speech: phrase by phrase on the clip's own clock
			ui.add_watcher_line(text, maxf(0.5, stream.get_length() - VOICE_LEAD_S - VOICE_TAIL_S), VOICE_LEAD_S,
				speech_spans(rid, stream))
		else:
			ui.add_watcher_line(text)
	_speak(n, stream)
	line_shown.emit(rid, text)
	print("[dialogue] %s: %s" % [rid, text.replace("\n", " / ")])
	if n.has("choices"):
		_offer(n, "choices")
	elif n.has("next"):
		var nx := resolve(str(n["next"]))
		if nx != "" and node_type(nodes[nx]) == "menu":
			_offer(nodes[nx], "choices")          # a line leading into a menu shows the menu's choices at once
		elif nx != "":
			_continue_to = nx
			_offer(n, "continue")
		else:
			_offer(n, "end")
	else:
		_offer(n, "end")


func _offer(n: Dictionary, kind: String) -> void:
	_pending_kind = kind
	_pending = visible_choices(n) if kind == "choices" else []
	if kind == "choices" and _pending.is_empty():
		_pending_kind = "end"                    # never strand the player without a button
	_offered = false                             # shown from _process once the line has finished typing


func _process(delta: float) -> void:
	if active and _pending_kind != "" and not _offered:
		var busy: bool = ui != null and ui.has_method("is_busy") and ui.is_busy()
		if not busy:
			_offered = true
			var texts := offered_texts()
			if ui and ui.has_method("show_choices"):
				ui.show_choices(texts)
			choices_offered.emit(texts)
	if watcher:
		for p in [_voice3d, _voice3d_alt]:
			if p and p.playing:
				p.global_position = _head_pos()
	_visit_t += delta
	if _visit_t >= 0.5:
		_visit_t = 0.0
		_check_visits()
	_update_barks(delta)


# ================================================================== voice

func voice_path(n: Dictionary) -> String:
	var p := str(n.get("voice", ""))
	if p == "" and doc.has("voice_path"):
		p = str(doc["voice_path"]).replace("{id}", str(n["id"]))
	return p


func load_voice(path: String) -> AudioStream:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		return load(path) as AudioStream
	if path.get_extension().to_lower() == "ogg" and FileAccess.file_exists(path):
		return AudioStreamOggVorbis.load_from_file(path)   # a loose, not yet imported file (editor / dev only)
	return null


## The line's voice clip, or null (missing file: text only, logged once per id).
func voice_for(n: Dictionary) -> AudioStream:
	var path := voice_path(n)
	var stream := load_voice(path)
	var id := str(n.get("id", ""))
	if stream == null and path != "" and not _missing_logged.has(id):
		_missing_logged[id] = true
		print("[dialogue] no voice file for %s (%s): text only" % [id, path])
	return stream


func voice_gain_db(n: Dictionary) -> float:
	return float(VOICE_GAIN_DB.get(str(n.get("id", "")), 0.0)) + float(n.get("voice_gain_db", 0.0))


func _speak(n: Dictionary, stream: AudioStream = null) -> void:
	var text := str(n.get("text", ""))
	var wv := get_node_or_null("/root/WatcherVoice")
	var mute_tts: bool = wv != null and "voice_enabled" in wv and (stream != null or not live_tts_for_missing)
	var was: bool = wv.get("voice_enabled") if mute_tts else false
	if mute_tts:
		wv.set("voice_enabled", false)
	if main and main.has_signal("reply_ready"):
		main.emit_signal("reply_ready", text)      # Cornelius' hook: one emit per Watcher line
	if mute_tts:
		wv.set("voice_enabled", was)
	if stream:
		_play(stream, str(n.get("id", "")), voice_gain_db(n))
	else:
		stop_voice()                               # a text-only line never runs under the last line's audio


func _play(stream: AudioStream, id := "", gain_db := 0.0) -> void:
	_stop_players()
	var bus := VOICE_BUS if AudioServer.get_bus_index(VOICE_BUS) >= 0 else "Master"
	if watcher and _voice3d.is_inside_tree():
		_kill_fade(_voice3d)
		_voice3d.bus = bus
		_voice3d.volume_db = voice_volume_db + gain_db
		_voice3d.stream = stream
		_voice3d.global_position = _head_pos()
		_voice3d.play()
	else:
		_voice2d.bus = bus
		_voice2d.volume_db = minf(voice_volume_db, 0.0) - 2.0 + gain_db
		_voice2d.stream = stream
		_voice2d.play()
	_voice_id = id
	_set_ui_voice(true)
	_duck(true)


func is_speaking() -> bool:
	return (_voice3d != null and _voice3d.playing) or (_voice2d != null and _voice2d.playing)


## Stop the line and release the duck.
func stop_voice() -> void:
	_stop_players()
	_duck(false)


## Stop the line (the duck stays up when the next line follows at once). A 3D line still playing fades out over
## CUT_FADE_S on its own player, and the next line gets the other player of the pair.
func _stop_players() -> void:
	if is_speaking():
		_voice_end_ms = Time.get_ticks_msec()
	if _voice3d and _voice3d.playing and _voice3d.is_inside_tree():
		_fade_out(_voice3d)
		var t := _voice3d
		_voice3d = _voice3d_alt
		_voice3d_alt = t
		_kill_fade(_voice3d)                       # an older cut still fading on it: done now, it is the next line's
	elif _voice3d:
		_voice3d.stop()
	if _voice2d:
		_voice2d.stop()
	_voice_id = ""
	_set_ui_voice(false)


func _fade_out(p: AudioStreamPlayer3D) -> void:
	_kill_fade(p)
	var tw := create_tween()
	tw.tween_property(p, "volume_db", p.volume_db - 40.0, CUT_FADE_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(p.stop)
	_fade_tweens[p] = tw


func _kill_fade(p: Node) -> void:
	var tw: Tween = _fade_tweens.get(p)
	if tw and tw.is_valid():
		tw.kill()
		(p as AudioStreamPlayer3D).stop()
	_fade_tweens.erase(p)


## Is a cut line still fading out (tests)?
func fading() -> bool:
	return _voice3d_alt != null and _voice3d_alt.playing


func _on_voice_finished(p: Node = null) -> void:
	if p != null and p != _voice3d and p != _voice2d:
		return                                     # the old player of a cut line, finishing inside its fade
	_voice_end_ms = Time.get_ticks_msec()
	_voice_id = ""
	_set_ui_voice(false)
	_duck(false)


func _set_ui_voice(on: bool) -> void:
	if ui and "voice_active" in ui:
		ui.voice_active = on


## The id of the voiced line playing now ("" when quiet).
func speaking_id() -> String:
	return _voice_id if is_speaking() else ""


## Advance (DialogueUI.advance_requested, after the UI has finished the text): stop the audio first; once he is
## quiet, take "Continue." when that is the only way on. Returns what it did: "audio", "continue" or "".
func advance() -> String:
	if not active:
		return ""
	if is_speaking():
		stop_voice()
		print("[dialogue] skipped the audio of %s" % current_id)
		return "audio"
	if _offered and _pending_kind == "continue":
		pick(0)
		return "continue"
	return ""


## Dip the music and ambience while a line plays: HarbourAudio.duck_for_dialogue() (public API, depths from its
## config). The only duck path; the live TTS ducks through the same API on its own speaking_changed.
func _duck(on: bool) -> void:
	if _ducking == on:
		return
	_ducking = on
	var wv := get_node_or_null("/root/WatcherVoice")
	var tts_busy: bool = wv != null and bool(wv.get("speaking"))   # the live TTS holds its own duck
	var ha := get_node_or_null("/root/HarbourAudio")
	if ha and ha.has_method("duck_for_dialogue"):
		if not tts_busy:
			if on:
				ha.duck_for_dialogue(true, float(ha.get("music_duck_db")), float(ha.get("ambience_duck_db")))
			else:
				ha.duck_for_dialogue(false)


func _head_pos() -> Vector3:
	if watcher.has_method("get_head_position"):
		return watcher.get_head_position()
	return watcher.global_transform * HEAD_FALLBACK


# ================================================================== barks

func on_player_near(is_near: bool) -> void:
	_near = is_near
	_idle_t = 0.0
	if is_near and not active:
		_appr_t = 0.8                            # say hello a moment after the player arrives


func _update_barks(delta: float) -> void:
	if not barks_enabled or active or player == null or watcher == null or (ui != null and ui.get("is_open")):
		_appr_t = -1.0
		return
	if _appr_t >= 0.0:
		_appr_t -= delta
		if _appr_t < 0.0 and Time.get_ticks_msec() - _last_bark_ms > 30000:
			bark("approach")
		return
	if _near:
		_idle_t += delta
		if _idle_t >= _idle_next:
			_idle_t = 0.0
			_idle_next = _rng.randf_range(bark_idle_sec.x, bark_idle_sec.y)
			bark("idle")
	elif player.global_position.distance_to(watcher.global_position) < ambient_radius:
		_amb_t += delta
		if _amb_t >= _amb_next:
			_amb_t = 0.0
			_amb_next = _rng.randf_range(bark_ambient_sec.x, bark_ambient_sec.y)
			bark("ambient")


func pick_bark(kind: String) -> String:
	var pool: Array[String] = []
	for id in doc.get("barks", {}).get(kind, []):
		var n: Dictionary = nodes.get(str(id), {})
		if not n.is_empty() and eligible(n):
			pool.append(str(id))
	if pool.size() > 1:
		pool.erase(_last_bark)
	return "" if pool.is_empty() else pool[_rng.randi() % pool.size()]


## May he bark now? Not in a conversation or with the box open, not over any line (his file, the live TTS),
## not within bark_gap_sec of the last line nor bark_min_interval_sec of the last bark.
func bark_allowed() -> bool:
	if active or is_speaking() or (ui != null and ui.get("is_open")):
		return false
	var wv := get_node_or_null("/root/WatcherVoice")
	if wv and bool(wv.get("speaking")):
		return false
	var now := Time.get_ticks_msec()
	return now - _voice_end_ms >= bark_gap_sec * 1000.0 and now - _last_bark_ms >= bark_min_interval_sec * 1000.0


## Say one bark of `kind` (approach / idle / ambient): its voice file from his head plus a subtitle for as long as
## the clip; returns its id ("" if none fits or he should stay quiet, see bark_allowed()).
func bark(kind: String) -> String:
	if not bark_allowed():
		return ""
	var id := pick_bark(kind)
	if id == "":
		return ""
	_last_bark = id
	_last_bark_ms = Time.get_ticks_msec()
	var n: Dictionary = nodes[id]
	var text := str(n["text"])
	last_text = text
	var stream := voice_for(n)
	if ui and ui.has_method("show_bark"):
		ui.show_bark(text, maxf(3.5, stream.get_length() + 0.6) if stream else maxf(3.5, text.length() / 14.0))
	_speak(n, stream)
	line_shown.emit(id, text)
	return id


# ================================================================== visits (flags like visited_market)

func _build_visit_areas() -> void:
	_visit_areas.clear()
	for v in doc.get("visit_flags", []):
		var a := {"flag": str(v["flag"]), "boxes": [], "points": [], "nodes": []}
		for b in v.get("boxes", []):
			var size := Vector3(b[3], b[4], b[5])
			a["boxes"].append(AABB(Vector3(b[0], b[1], b[2]) - size * 0.5, size))
		for p in v.get("points", []):
			a["points"].append([Vector3(p[0], p[1], p[2]), float(p[3])])
		for nd in v.get("nodes", []):
			var found: Node = main.find_child(str(nd["name"]), true, false) if main else null
			if found is Node3D:
				a["nodes"].append([found, float(nd.get("radius", 2.0))])
		_visit_areas.append(a)


func _check_visits() -> void:
	if player == null or not player.is_inside_tree():
		return
	var p := player.global_position
	for a in _visit_areas:
		if flags.get(a["flag"], false):
			continue
		var hit := false
		for bx in a["boxes"]:
			hit = hit or (bx as AABB).has_point(p)
		for pt in a["points"]:
			hit = hit or Vector2(p.x - pt[0].x, p.z - pt[0].z).length() < pt[1]
		for nd in a["nodes"]:
			if is_instance_valid(nd[0]):
				var q: Vector3 = (nd[0] as Node3D).global_position
				hit = hit or Vector2(p.x - q.x, p.z - q.z).length() < nd[1]
		if hit:
			set_flag(a["flag"])


# ================================================================== save

func _load_state() -> void:
	if not persist or not FileAccess.file_exists(state_path):
		return
	var f := FileAccess.open(state_path, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text()) if f else null
	if typeof(d) == TYPE_DICTIONARY and typeof(d.get("flags")) == TYPE_DICTIONARY:
		for k in d["flags"]:
			if d["flags"][k]:
				flags[str(k)] = true


func _save_state() -> void:
	if not persist:
		return
	var f := FileAccess.open(state_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"version": 1, "flags": flags}, " "))


func _exit_tree() -> void:
	for p in [_voice3d, _voice3d_alt, _voice2d]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null

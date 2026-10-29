extends Node
## WatcherVoice (autoload): gives the Watcher a spoken voice.
##
## When a final reply is ready, it holds the line back and keeps the dialogue in a "the Watcher draws breath..."
## state while the local TTS server (tools/watcher_tts/, CEC's OmniVoice Watcher clone) renders it. Then
## it plays the audio from the Watcher's head (AudioStreamPlayer3D on a light-reverb "WatcherVoice" bus)
## and reveals the text as he speaks. If the server is off, errors or takes longer than `timeout`
## seconds, the text appears on its own, silently.
##
## It lives entirely in res://voice/ and attaches itself to the running scene: no edits to the NPC or
## dialogue scripts. It looks for the scene's reply hook in this order:
##   1. a `reply_ready(text)` signal on the main scene root, the DialogueUI or the Watcher (Watcher Bot's hook)
##   2. the LLM client's `reply_ready(text, from_llm)` signal (scripts/llm_client.gd)
## Config: [voice] in npc_config.cfg -> voice_enabled, tts_url, timeout (+ optional num_step, chunk_sentences,
## positional, reverb, volume_db). Other autoloads can listen to `speaking_changed(bool)` (the music ducks on it).

signal speaking_changed(on: bool)
signal line_started(text: String)
signal line_finished(text: String, voiced: bool)

const Cfg := preload("res://voice/voice_config.gd")
const BUS := "WatcherVoice"
const HEAD_FALLBACK := Vector3(0, 1.72, 0)

var voice_enabled := true
var tts_url := "http://127.0.0.1:8765/tts"
var timeout := 20.0
var num_step := 0              # 0 = server default (16)
var chunk_sentences := false   # see NOTES.md "Voice": on this CPU chunking is slower overall
var positional := true
var reverb := true
var volume_db := 0.0

var speaking := false
var last_latency_ms := -1

var _scene: Node
var _ui: Node
var _watcher: Node3D
var _http: HTTPRequest
var _player3d: AudioStreamPlayer3D
var _player2d: AudioStreamPlayer
var _pending_text := ""
var _req_start_ms := 0
var _waiting := false
var _queue: Array[AudioStreamWAV] = []
var _job := ""
var _chunks := 1
var _next_chunk := 1
var _breath_t := 0.0
var _text_shown := false


func _ready() -> void:
	process_priority = 100   # run after DialogueUI._process so the "draws breath" label wins
	_load_config()
	_setup_bus()
	_http = HTTPRequest.new()
	_http.use_threads = false   # same reason as llm_client.gd: keep the CPU for the local models
	_http.timeout = timeout + 2.0
	add_child(_http)
	_http.request_completed.connect(_on_http_done)
	_player3d = AudioStreamPlayer3D.new()
	_player3d.bus = BUS
	_player3d.unit_size = 5.0
	_player3d.max_distance = 45.0
	_player3d.volume_db = volume_db
	_player3d.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	_player3d.attenuation_filter_cutoff_hz = 9000.0
	add_child(_player3d)
	_player3d.finished.connect(_on_audio_finished)
	_player2d = AudioStreamPlayer.new()
	_player2d.bus = BUS
	_player2d.volume_db = volume_db - 4.0
	add_child(_player2d)
	_player2d.finished.connect(_on_audio_finished)
	_attach.call_deferred()
	if "--voice_demo" in OS.get_cmdline_user_args():
		add_child(preload("res://voice/voice_demo.gd").new())


func _load_config() -> void:
	var cf: ConfigFile = Cfg.load_cfg()
	voice_enabled = bool(cf.get_value("voice", "voice_enabled", voice_enabled))
	tts_url = str(cf.get_value("voice", "tts_url", tts_url)).strip_edges()
	timeout = float(cf.get_value("voice", "timeout", timeout))
	num_step = int(cf.get_value("voice", "num_step", num_step))
	chunk_sentences = bool(cf.get_value("voice", "chunk_sentences", chunk_sentences))
	positional = bool(cf.get_value("voice", "positional", positional))
	reverb = bool(cf.get_value("voice", "reverb", reverb))
	volume_db = float(cf.get_value("voice", "volume_db", volume_db))
	if OS.get_environment("WATCHER_TTS_URL") != "":
		tts_url = OS.get_environment("WATCHER_TTS_URL")
	voice_enabled = Cfg.user_arg("voice_enabled", voice_enabled)
	timeout = Cfg.user_arg("voice_timeout", timeout)
	chunk_sentences = Cfg.user_arg("voice_chunk", chunk_sentences)
	print("[voice] config=%s enabled=%s tts_url=%s timeout=%.0fs chunk=%s" % [cf.get_meta("path"), voice_enabled, tts_url, timeout, chunk_sentences])


func _setup_bus() -> void:
	var idx: int = Cfg.ensure_bus(BUS)
	if reverb and AudioServer.get_bus_effect_count(idx) == 0:
		# a little pier/fog air: short damp room, mostly dry
		var rv := AudioEffectReverb.new()
		rv.room_size = 0.42
		rv.damping = 0.72
		rv.spread = 0.6
		rv.hipass = 0.25
		rv.dry = 1.0
		rv.wet = 0.11
		rv.predelay_msec = 28.0
		AudioServer.add_bus_effect(idx, rv)


func _attach() -> void:
	while get_tree().current_scene == null:
		await get_tree().process_frame
	_scene = get_tree().current_scene
	_ui = _scene.get_node_or_null("DialogueUI")
	_watcher = _scene.get_node_or_null("Watcher") as Node3D
	var llm := _scene.get_node_or_null("LLM")
	if _watcher:
		_player3d.reparent(_watcher, false)   # parented under the Watcher so it follows him; placed at his head each frame
	var hooked := false
	for src in [_scene, _ui, _watcher]:
		if src and src.has_signal("reply_ready") and src != llm:
			src.connect("reply_ready", _on_reply_hook)
			print("[voice] connected to %s.reply_ready (Watcher Bot hook)" % src.name)
			hooked = true
			break
	if not hooked and llm and llm.has_signal("reply_ready"):
		llm.connect("reply_ready", _on_llm_reply)
		print("[voice] connected to LLM.reply_ready (llm_client.gd)")
		hooked = true
	if not hooked:
		push_warning("[voice] no reply_ready hook found in the scene; the Watcher stays silent")


# The hook may carry (text) or (text, from_llm); accept both.
func _on_reply_hook(text: String, _a = null, _b = null) -> void:
	speak_reply(text)


func _on_llm_reply(text: String, _from_llm: bool = true) -> void:
	speak_reply(text)


## Voice one reply. Holds the text back (keeps the "considers" state) until the audio starts.
func speak_reply(text: String) -> void:
	text = text.strip_edges()
	if text == "":
		return
	if not voice_enabled or tts_url == "":
		line_finished.emit(text, false)
		return
	_stop_audio()
	_hold_text()
	_pending_text = text
	_text_shown = false
	_queue.clear()
	_job = ""
	_chunks = 1
	_next_chunk = 1
	_breath_t = 0.0
	var body := {"text": text}
	if num_step > 0:
		body["num_step"] = num_step
	if chunk_sentences:
		body["chunk"] = true
	_http.cancel_request()
	var err := _http.request(tts_url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		print("[voice] TTS request failed to start (%s); text only" % error_string(err))
		_give_up()
		return
	_req_start_ms = Time.get_ticks_msec()
	_waiting = true


## The dialogue UI has already started typing the reply; take it back and show the waiting state.
func _hold_text() -> void:
	if _ui == null:
		return
	if "_typing" in _ui:
		_ui.set("_typing", "")
		if "_log_bbcode" in _ui and "log_label" in _ui:
			_ui.get("log_label").text = _ui.get("_log_bbcode")
	if _ui.has_method("set_thinking"):
		_ui.set_thinking(true)


func _show_text() -> void:
	if _text_shown:
		return
	_text_shown = true
	if _ui == null:
		return
	if _ui.has_method("set_thinking"):
		_ui.set_thinking(false)
	if _ui.has_method("add_watcher_line"):
		_ui.add_watcher_line(_pending_text)


func _process(delta: float) -> void:
	if _waiting:
		_breath_t += delta
		if Time.get_ticks_msec() - _req_start_ms > int(timeout * 1000.0):
			print("[voice] TTS timed out after %.0f s; text only" % timeout)
			_http.cancel_request()
			_give_up()
		elif _ui and "thinking_label" in _ui and not _text_shown:
			var lbl: Label = _ui.get("thinking_label")
			if lbl and lbl.visible:
				lbl.text = "(the Watcher draws breath" + ".".repeat(int(_breath_t * 2.0) % 4) + ")"
	if speaking and positional and _watcher and _player3d.is_inside_tree():
		_player3d.global_position = _head_pos()


func _head_pos() -> Vector3:
	if _watcher.has_method("get_head_position"):
		return _watcher.get_head_position()
	return _watcher.global_transform * HEAD_FALLBACK


func _on_http_done(result: int, code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if not _waiting and _job == "":
		return
	var first := _waiting
	_waiting = false
	if result != HTTPRequest.RESULT_SUCCESS or code != 200 or body.size() < 64:
		if first:
			print("[voice] TTS unavailable (result=%d, http=%d); text only" % [result, code])
			_give_up()
		else:
			_job = ""   # a later sentence failed: the text is already up, just stop
			if not _is_playing():
				_set_speaking(false)
				line_finished.emit(_pending_text, true)
		return
	var stream := AudioStreamWAV.load_from_buffer(body)
	if stream == null:
		if first:
			_give_up()
		return
	if first:
		last_latency_ms = Time.get_ticks_msec() - _req_start_ms
		for h in headers:
			var hl := h.to_lower()
			if hl.begins_with("x-job-id:"):
				_job = h.substr(9).strip_edges()
			elif hl.begins_with("x-chunks:"):
				_chunks = int(h.substr(9).strip_edges())
		print("[voice] first audio after %d ms (%.1f s of speech, %d chunk(s)): %s" % [last_latency_ms, stream.get_length(), _chunks, _pending_text])
	_queue.append(stream)
	if not _is_playing():
		_play_next()
	_fetch_next_chunk()


func _fetch_next_chunk() -> void:
	if _job == "" or _next_chunk >= _chunks:
		_job = "" if _next_chunk >= _chunks else _job
		return
	var base := tts_url.get_slice("/tts", 0)
	var url := "%s/chunk?job=%s&i=%d" % [base, _job, _next_chunk]
	_next_chunk += 1
	_http.request.call_deferred(url)


func _play_next() -> void:
	if _queue.is_empty():
		return
	var s: AudioStreamWAV = _queue.pop_front()
	if positional and _watcher and _player3d.is_inside_tree():
		_player3d.stream = s
		_player3d.global_position = _head_pos()
		_player3d.play()
	else:
		_player2d.stream = s
		_player2d.play()
	if not speaking:
		_set_speaking(true)
		_show_text()
		line_started.emit(_pending_text)


func _on_audio_finished() -> void:
	if not _queue.is_empty():
		_play_next()
		return
	if _job != "" and _next_chunk <= _chunks:
		return   # the next sentence is still rendering; stay "speaking"
	_set_speaking(false)
	line_finished.emit(_pending_text, true)


func _give_up() -> void:
	_waiting = false
	_job = ""
	_show_text()
	line_finished.emit(_pending_text, false)


func _is_playing() -> bool:
	return _player3d.playing or _player2d.playing


func _stop_audio() -> void:
	_player3d.stop()
	_player2d.stop()
	_queue.clear()
	if speaking:
		_set_speaking(false)


func _set_speaking(on: bool) -> void:
	if speaking == on:
		return
	speaking = on
	speaking_changed.emit(on)


func _exit_tree() -> void:
	_http.cancel_request()
	for p in [_player3d, _player2d]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null

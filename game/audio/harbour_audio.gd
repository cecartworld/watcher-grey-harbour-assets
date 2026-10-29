extends Node
## HarbourAudio (autoload): the Watcher soundtrack, by zone, plus a quiet sea/gull bed.
##
## Music: each zone has a playlist ([music_zones] in npc_config.cfg). Inside a zone the tracks play in order and
##   loop, crossfading (`music_crossfade_sec`). Entering another zone crossfades to its playlist (if the track
##   already playing is in the new list, it just carries on). Zones are MusicZone Area3D nodes
##   (res://audio/music_zone.gd) placed in a scene, or boxes from [music_zone_bounds] made at runtime. Outside
##   every zone the `music_default_zone` plays. Everything sits on a "Music" bus, low under the ambience.
## Ambience: a seamless ocean-wash loop and an occasional distant gull on an "Ambience" bus.
## Dialogue duck: duck_for_dialogue(on, music_db, ambience_db) dips the Music and Ambience buses by an offset
##   on top of their base levels (0.25 s down, 0.6 s up). It works on bus volume only, so it stacks with the
##   per-player crossfades and the set_indoors() ocean fade without touching them. WatcherVoice.speaking_changed
##   goes through it with `music_duck_db` / `ambience_duck_db`.
## Voice: HarbourAudio owns the dry "Voice" dialogue bus (80 Hz low cut, -1 dB hard limiter), made at startup if missing.
## Config: [audio] music_enabled, music_volume_db, music_duck_db, ambience_duck_db, music_crossfade_sec,
##   music_default_zone, ambience_enabled, ambience_volume_db.
##   Command-line overrides: `-- --music_enabled=0 --ambience_enabled=0`.

signal track_changed(zone: String, path: String)

const Cfg := preload("res://voice/voice_config.gd")
const MUSIC_DIRS := ["res://audio/music/", "res://audio/music/album/"]
# Safe fallback when [music_zones] has no pier entry: use the actual title theme,
# rather than the three legacy files (which are the same audio).
const DEFAULT_PIER := ["the-watcher-of-grey-harbour.ogg"]
const OCEAN := "res://audio/ambience/ocean-loop.ogg"
const GULLS := "res://audio/ambience/seagulls.ogg"
const SIRENA_SONG := "res://audio/ambience/sirena_song.ogg"   # 30 s seamless loop (synth, CC0) for Watcher's sirena_song hook
## Three clue-bearing Sirena ballads (ElevenMusic, CEC-approved). Index 1..3.
## 3 = Moonbath for Two (moonlit / night, pier-end lantern with the Pale Child).
const SIRENA_BALLADS := [
	"res://audio/music/sirena/01-receipt-of-the-tide.ogg",
	"res://audio/music/sirena/02-booth-that-calls-collect.ogg",
	"res://audio/music/sirena/03-moonbath-for-two.ogg",
]
const SIRENA_BALLAD_TITLES := [
	"The Receipt of the Tide",
	"The Booth That Calls Collect",
	"Moonbath for Two",
]
const WHALES := ["res://audio/ambience/whale_call_01.ogg", "res://audio/ambience/whale_call_02.ogg", "res://audio/ambience/whale_spout_01.ogg"]
## Bureau of Sand miniature office (synth CC0): quiet loop + sparse one-shots. Audible ~3–4 m.
const BUREAU_OFFICE_LOOP := "res://audio/ambience/bureau_office_loop.ogg"
const BUREAU_OFFICE_SHOTS := [
	"res://audio/ambience/bureau_typewriter.ogg",
	"res://audio/ambience/bureau_paper.ogg",
	"res://audio/ambience/bureau_stamp.ogg",
	"res://audio/ambience/bureau_phone.ogg",
]
# day faint → night clearer (dB on the loop player; one-shots sit a little above)
const BUREAU_DB := {"morning": -20.0, "noon": -18.0, "twilight": -12.0, "dark": -6.0}
const BUREAU_MAX_DIST := 4.0
const BUREAU_UNIT := 1.1
var _whale: AudioStreamPlayer
var _sirenas: Array[AudioStreamPlayer3D] = []
var _bureaus: Array = []          # {loop, shot, timer, base_db}
var _helpline_hooked := false
var _ring_players := {}            # booth_id -> AudioStreamPlayer3D on BellLamp
var _call_voice: AudioStreamPlayer
var _line_hum: AudioStreamPlayer
var _sfx_cache := {}
const HELPLINE_VOICE_DIR := "res://audio/voice/helpline/"
const HELPLINE_SFX_DIR := "res://audio/ambience/helpline/"
var _ballad: AudioStreamPlayer3D
var _ballad_index := 0
var _ballad_muted: Array = []   # loop players we paused while a ballad plays
var _music_tween: Tween
const INDOOR_OUTDOOR_DB := -30.0   # outdoor sea/whale/Sirena level while inside an int_* zone
var _whale_timer: Timer
var _whale_base_db := -12.0
const FADE_IN := 5.0

var music_enabled := true
var music_volume_db := -17.0
var music_duck_db := -5.0       # dialogue duck depth for the Music bus (dB, on top of music_volume_db)
var ambience_duck_db := -2.5    # dialogue duck depth for the Ambience bus
const DUCK_DOWN_SEC := 0.25
const DUCK_UP_SEC := 0.6
const VOICE_BUS := "Voice"
var crossfade := 4.0
var default_zone := "pier"
## Four simple periods until the world clock drives this autoload. External systems can call set_time_of_day().
const TIME_PERIODS := ["morning", "noon", "twilight", "dark"]
var time_of_day := "twilight"
var time_zone_tracks := {}       # zone name -> period -> PackedStringArray
var ambience_enabled := true
var ambience_volume_db := -9.0

var zone_tracks := {}          # zone name -> PackedStringArray of track refs
var current_zone := ""
var current_track := ""        # resolved path of what is playing
var _zone_stack: Array = []    # MusicZone nodes the player is inside
var _music: Array[AudioStreamPlayer] = []
var _cur := 0
var _idx := 0                  # index in the current zone's playlist
var _xfading := false
var _duck_tween: Tween
var _music_bus := -1
var _ambience_bus := -1
var _voice_bus := -1
var ducked := false             # true while a dialogue duck is held
var _music_duck_offset := 0.0   # current duck offset (dB) added to the base bus volumes
var _ambience_duck_offset := 0.0
var _cache := {}
var _ocean: AudioStreamPlayer
var _gull: AudioStreamPlayer
var _gull_timer: Timer
var indoors := false
var _cry_stream: AudioStream
var _cry_pool: Array = []
var _last_cry_ms := 0
var _ocean_tween: Tween
var _bounds := {}



## True when headless audio should stay on: --audio_headless=true, or a -s/--script under res://tests/.
func _headless_wants_audio() -> bool:
	if Cfg.user_arg("audio_headless", false):
		return true
	var args := OS.get_cmdline_args()
	for i in args.size():
		if args[i] in ["-s", "--script"] and i + 1 < args.size():
			var s := String(args[i + 1]).replace("\\", "/")
			if s.contains("/tests/") or s.begins_with("res://tests/"):
				return true
	return false


func _ready() -> void:
	var cf: ConfigFile = Cfg.load_cfg()
	music_enabled = bool(cf.get_value("audio", "music_enabled", music_enabled))
	music_volume_db = float(cf.get_value("audio", "music_volume_db", music_volume_db))
	music_duck_db = float(cf.get_value("audio", "music_duck_db", music_duck_db))
	ambience_duck_db = float(cf.get_value("audio", "ambience_duck_db", ambience_duck_db))
	crossfade = float(cf.get_value("audio", "music_crossfade_sec", crossfade))
	default_zone = str(cf.get_value("audio", "music_default_zone", default_zone))
	time_of_day = str(cf.get_value("audio", "time_of_day", time_of_day)).to_lower()
	if not TIME_PERIODS.has(time_of_day):
		time_of_day = "twilight"
	ambience_enabled = bool(cf.get_value("audio", "ambience_enabled", ambience_enabled))
	ambience_volume_db = float(cf.get_value("audio", "ambience_volume_db", ambience_volume_db))
	music_enabled = Cfg.user_arg("music_enabled", music_enabled)
	ambience_enabled = Cfg.user_arg("ambience_enabled", ambience_enabled)
	music_volume_db = Cfg.user_arg("music_volume_db", music_volume_db)
	if DisplayServer.get_name() == "headless" and not _headless_wants_audio():
		# Plain headless (--quit-after smoke loads) has no one listening; skip OGG playback to avoid
		# "resources still in use" noise. Audio tests under res://tests/ keep music/ambience on
		# automatically (same as --audio_headless=true), so they do not depend on remembering the flag.
		music_enabled = false
		ambience_enabled = false
	if cf.has_section("music_zones"):
		for z in cf.get_section_keys("music_zones"):
			zone_tracks[z] = PackedStringArray(cf.get_value("music_zones", z, []))
	if cf.has_section("music_zones_time"):
		for key in cf.get_section_keys("music_zones_time"):
			var bits := key.split(".", false)
			if bits.size() != 2 or not TIME_PERIODS.has(bits[1]):
				continue
			var periods: Dictionary = time_zone_tracks.get(bits[0], {})
			periods[bits[1]] = PackedStringArray(cf.get_value("music_zones_time", key, []))
			time_zone_tracks[bits[0]] = periods
	if not zone_tracks.has(default_zone):
		zone_tracks[default_zone] = PackedStringArray(DEFAULT_PIER)
	if cf.has_section("music_zone_bounds"):
		for z in cf.get_section_keys("music_zone_bounds"):
			_bounds[z] = cf.get_value("music_zone_bounds", z, [])
	print("[audio] music=%s (%.1f dB, duck %.1f dB, xfade %.0fs, default zone %s, zones %s) ambience=%s (%.1f dB, duck %.1f dB)" % [
		music_enabled, music_volume_db, music_duck_db, crossfade, default_zone, zone_tracks.keys(), ambience_enabled,
		ambience_volume_db, ambience_duck_db])
	print("[audio] time of day -> %s (period overrides: %d)" % [time_of_day, time_zone_tracks.size()])
	var unassigned := available_tracks().filter(func(p): return not _is_assigned(p))
	if not unassigned.is_empty():
		print("[audio] tracks available but in no zone: ", unassigned)
	_music_bus = Cfg.ensure_bus("Music")
	_ambience_bus = Cfg.ensure_bus("Ambience")
	_apply_bus_volumes()
	_voice_bus = ensure_voice_bus()
	if music_enabled:
		for i in 2:
			var p := AudioStreamPlayer.new()
			p.bus = "Music"
			p.volume_linear = 0.0
			add_child(p)
			_music.append(p)
		_switch_zone(default_zone, FADE_IN)
	if ambience_enabled:
		_start_ambience()
	_late_setup.call_deferred()


func _late_setup() -> void:
	var v := get_node_or_null("/root/WatcherVoice")
	if v and v.has_signal("speaking_changed"):
		v.speaking_changed.connect(_on_speaking_changed)
	while get_tree().current_scene == null:
		await get_tree().process_frame
	_hook_gulls()
	_hook_helpline_audio()
	# BoothHelpline / Lookout may attach a frame later via GHNpcHooks — retry briefly.
	for _i in 30:
		if _helpline_hooked:
			break
		await get_tree().process_frame
		_hook_helpline_audio()
	# config-defined box zones (skipped when the scene already has a MusicZone with that name)
	var have := {}
	for n in get_tree().get_nodes_in_group("music_zone"):
		have[n.zone_name] = true
	for z in _bounds:
		var b: Array = _bounds[z]
		if have.has(z) or b.size() < 6:
			continue
		var area := Area3D.new()
		area.set_script(preload("res://audio/music_zone.gd"))
		area.zone_name = z
		if b.size() >= 7:
			area.music_priority = int(b[6])   # optional 7th value: higher wins where boxes overlap
		area.name = "MusicZone_" + z
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(b[3], b[4], b[5])
		cs.shape = box
		area.add_child(cs)
		get_tree().current_scene.add_child(area)
		area.global_position = Vector3(b[0], b[1], b[2])


## Set the active period from a future HarbourClock/world system.
## Accepted values: morning, noon, twilight, dark. Invalid values are ignored.
func set_time_of_day(period: String) -> void:
	period = period.to_lower()
	if not TIME_PERIODS.has(period) or period == time_of_day:
		return
	time_of_day = period
	if not _music.is_empty() and current_zone != "":
		_switch_zone(current_zone, crossfade)
	_apply_bureau_time_volumes()

func get_time_of_day() -> String:
	return time_of_day

# ------------------------------------------------------------------ zones

func zone_entered(z: Node) -> void:
	if not _zone_stack.has(z):
		_zone_stack.append(z)
	_update_zone()


func zone_exited(z: Node) -> void:
	_zone_stack.erase(z)
	_update_zone()


func _update_zone() -> void:
	var best: Node = null
	for z in _zone_stack:
		if is_instance_valid(z) and (best == null or z.music_priority >= best.music_priority):
			best = z
	var zname := default_zone
	if best:
		zname = best.zone_name
		if not zone_tracks.has(zname) and best.tracks.size() > 0:
			zone_tracks[zname] = best.tracks
	# interiors: any zone named int_* muffles the sea and stops the gulls
	set_indoors(zname.begins_with("int_"))
	if zname != current_zone:
		_switch_zone(zname, crossfade)


func _playlist(zone: String) -> Array:
	var refs: PackedStringArray = zone_tracks.get(zone, PackedStringArray())
	if time_zone_tracks.has(zone):
		var periods: Dictionary = time_zone_tracks[zone]
		if periods.has(time_of_day):
			refs = periods[time_of_day]
	var out := []
	for t in refs:
		var p := resolve_track(t)
		if p != "":
			out.append(p)
	return out


func _switch_zone(zone: String, fade: float) -> void:
	if _music.is_empty():
		return
	var list := _playlist(zone)
	if list.is_empty():
		push_warning("[audio] zone '%s' has no playable tracks" % zone)
		return
	print("[audio] zone -> %s (%d tracks)" % [zone, list.size()])
	current_zone = zone
	if current_track in list and _music[_cur].playing:
		_idx = list.find(current_track)   # already playing something from this zone: carry on
		return
	_idx = 0
	_crossfade_to(list[0], fade)


func _crossfade_to(path: String, fade: float) -> void:
	var s := _stream(path)
	if s == null:
		return
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()   # a fade still running from the zone before: cut it, nothing bleeds
	var old := _music[_cur]
	_cur = 1 - _cur
	var p := _music[_cur]
	p.stop()
	p.stream = s
	p.volume_linear = 0.0
	p.play()
	current_track = path
	_xfading = true
	var tw := create_tween().set_parallel(true)
	_music_tween = tw
	tw.tween_property(p, "volume_linear", 1.0, fade).set_trans(Tween.TRANS_SINE)
	if old.playing:
		tw.tween_property(old, "volume_linear", 0.0, fade).set_trans(Tween.TRANS_SINE)
	tw.chain().tween_callback(_xfade_done.bind(old))
	print("[audio] music: %s (zone %s)" % [path.get_file(), current_zone])
	track_changed.emit(current_zone, path)


func _xfade_done(old: AudioStreamPlayer) -> void:
	if old != _music[_cur]:
		old.stop()
		old.volume_linear = 0.0
	_xfading = false


func _process(_delta: float) -> void:
	if _music.is_empty() or _xfading:
		return
	var p := _music[_cur]
	if p.stream == null:
		return
	if not p.playing or p.stream.get_length() - p.get_playback_position() <= crossfade:
		var list := _playlist(current_zone)
		if list.is_empty():
			return
		_idx = (_idx + 1) % list.size()
		_crossfade_to(list[_idx], crossfade)


# ------------------------------------------------------------------ tracks

## A track ref is a res:// path, an absolute path, or a file name looked up in <game folder>/music/(album/),
## res://audio/music/ and res://audio/music/album/. Returns "" if nothing is found.
func resolve_track(t: String) -> String:
	if t.begins_with("res://") or t.is_absolute_path():
		return t if (ResourceLoader.exists(t) or FileAccess.file_exists(t)) else ""
	var dirs: Array = []
	if not OS.has_feature("editor") and OS.get_name() != "Web":
		var exe := OS.get_executable_path().get_base_dir()
		dirs.append(exe.path_join("music/"))
		dirs.append(exe.path_join("music/album/"))
	dirs.append_array(MUSIC_DIRS)
	for d in dirs:
		var p: String = d + t
		if ResourceLoader.exists(p) or FileAccess.file_exists(p):
			return p
	return ""


## Every music file the game can see (for unassigned album tracks).
func available_tracks() -> Array:
	var out := []
	var dirs: Array = MUSIC_DIRS.duplicate()
	if not OS.has_feature("editor") and OS.get_name() != "Web":
		var exe := OS.get_executable_path().get_base_dir()
		dirs.append(exe.path_join("music/"))
		dirs.append(exe.path_join("music/album/"))
	for d in dirs:
		if not DirAccess.dir_exists_absolute(d):
			continue
		for f in DirAccess.get_files_at(d):
			f = f.trim_suffix(".import").trim_suffix(".remap")
			if f.get_extension().to_lower() in ["ogg", "mp3", "wav"] and not out.has(d + f):
				out.append(d + f)
	return out


func _is_assigned(path: String) -> bool:
	for z in zone_tracks:
		for t in zone_tracks[z]:
			if resolve_track(t) == path or t == path.get_file():
				return true
	return false


func _stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	var s: AudioStream = null
	if path.begins_with("res://"):
		s = load(path) as AudioStream
	else:   # loose files next to the game (not imported): load them raw
		match path.get_extension().to_lower():
			"ogg":
				s = AudioStreamOggVorbis.load_from_file(path)
			"mp3":
				s = AudioStreamMP3.load_from_file(path)
			"wav":
				s = AudioStreamWAV.load_from_file(path)
	if s == null:
		push_warning("[audio] cannot load " + path)
		return null
	if "loop" in s:
		s.set("loop", false)   # the playlist handles repeats, with a crossfade
	_cache[path] = s
	return s


# ------------------------------------------------------------------ ducking + ambience

## Dip the Music and Ambience buses under dialogue (on = true) or bring them back (on = false).
## music_db / ambience_db are offsets (dB, negative = quieter) applied on top of the base bus levels, so the duck
## never overwrites music_volume_db / ambience_volume_db and stacks with crossfades and set_indoors().
## Calling it again while ducked re-targets smoothly from wherever the tween is. 0.25 s down, 0.6 s up.
func duck_for_dialogue(on: bool, music_db := -5.0, ambience_db := -2.5) -> void:
	ducked = on
	if _duck_tween:
		_duck_tween.kill()
	var m_target := music_db if on else 0.0
	var a_target := ambience_db if on else 0.0
	var dur := DUCK_DOWN_SEC if on else DUCK_UP_SEC
	if not is_inside_tree():
		_music_duck_offset = m_target
		_ambience_duck_offset = a_target
		_apply_bus_volumes()
		return
	# keep running while the game is paused (dialogue can pause the tree)
	_duck_tween = create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_duck_tween.tween_method(_set_music_duck, _music_duck_offset, m_target, dur).set_trans(Tween.TRANS_SINE)
	_duck_tween.tween_method(_set_ambience_duck, _ambience_duck_offset, a_target, dur).set_trans(Tween.TRANS_SINE)
	print("[audio] dialogue duck %s (music %+.1f dB, ambience %+.1f dB)" % ["on" if on else "off", m_target, a_target])


## Change the base levels at runtime (an options menu, say) without losing an active duck.
func set_music_volume_db(db: float) -> void:
	music_volume_db = db
	_apply_bus_volumes()


func set_ambience_volume_db(db: float) -> void:
	ambience_volume_db = db
	_apply_bus_volumes()


func _set_music_duck(db: float) -> void:
	_music_duck_offset = db
	_apply_bus_volumes()


func _set_ambience_duck(db: float) -> void:
	_ambience_duck_offset = db
	_apply_bus_volumes()


func _apply_bus_volumes() -> void:
	if _music_bus >= 0:
		AudioServer.set_bus_volume_db(_music_bus, music_volume_db + _music_duck_offset)
	if _ambience_bus >= 0:
		AudioServer.set_bus_volume_db(_ambience_bus, ambience_volume_db + _ambience_duck_offset)


## The dry dialogue bus, owned here: 80 Hz low cut and a -1 dB hard limiter, sending to Master.
## An existing "Voice" bus is left as it is. DialogueRunner uses this bus (it only makes one if it is missing).
static func ensure_voice_bus() -> int:
	var idx := AudioServer.get_bus_index(VOICE_BUS)
	if idx >= 0:
		return idx
	idx = Cfg.ensure_bus(VOICE_BUS)
	var hp := AudioEffectHighPassFilter.new()
	hp.cutoff_hz = 80.0
	AudioServer.add_bus_effect(idx, hp)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(idx, lim)
	print("[audio] made the '%s' bus (low cut 80 Hz, limiter -1 dB) -> Master" % VOICE_BUS)
	return idx


## WatcherVoice (live TTS and DialogueRunner's file lines) raises speaking_changed; duck through the public API.
func _on_speaking_changed(on: bool) -> void:
	duck_for_dialogue(on, music_duck_db, ambience_duck_db)


func _start_ambience() -> void:
	var o := load(OCEAN) as AudioStream
	if o:
		if "loop" in o:
			o.set("loop", true)
		_ocean = AudioStreamPlayer.new()
		_ocean.bus = "Ambience"
		_ocean.stream = o
		_ocean.volume_linear = 0.0
		add_child(_ocean)
		_ocean.play()
		_ocean_tween = create_tween()
		_ocean_tween.tween_property(_ocean, "volume_linear", 1.0, 3.0)
	var g := load(GULLS) as AudioStream
	if g:
		_gull = AudioStreamPlayer.new()
		_gull.bus = "Ambience"
		_gull.stream = g
		add_child(_gull)
		_gull_timer = Timer.new()
		_gull_timer.one_shot = true
		add_child(_gull_timer)
		_gull_timer.timeout.connect(_on_gull)
		_gull_timer.start(randf_range(6.0, 14.0))
	# distant whale calls / spouts far out at sea: sparse random one-shots
	_whale = AudioStreamPlayer.new()
	_whale.bus = "Ambience"
	add_child(_whale)
	_whale_timer = Timer.new()
	_whale_timer.one_shot = true
	add_child(_whale_timer)
	_whale_timer.timeout.connect(_on_whale)
	_whale_timer.start(randf_range(40.0, 90.0))


func _on_whale() -> void:
	if not indoors and not _whale.playing:
		_whale.stream = _stream(WHALES[randi() % WHALES.size()])
		_whale_base_db = randf_range(-16.0, -10.0)
		_whale.volume_db = _whale_base_db
		_whale.pitch_scale = randf_range(0.9, 1.05)
		_whale.play()
	_whale_timer.start(randf_range(60.0, 150.0))


## Sirena's buoy song as a positional looping player; Watcher's sirena_song hook can call this with the buoy node.
func make_sirena_song(parent: Node3D) -> AudioStreamPlayer3D:
	var st := load(SIRENA_SONG) as AudioStream
	if st == null:
		return null
	if "loop" in st:
		st.set("loop", true)
	var p := AudioStreamPlayer3D.new()
	p.bus = "Ambience"
	p.stream = st
	p.unit_size = 12.0
	p.max_distance = 90.0
	p.volume_db = -4.0 + (INDOOR_OUTDOOR_DB if indoors else 0.0)
	p.autoplay = true
	parent.add_child(p)
	_sirenas.append(p)
	return p


## Tiny crab-office ambience on the Bureau of Sand: positional loop + sparse one-shots.
## Audible only within ~4 m (fast falloff). Louder at night / faint by day via time_of_day.
## Follows set_indoors() like Sirena/whale (ducks when the player is in an int_* zone).
func make_bureau_office(parent: Node3D) -> AudioStreamPlayer3D:
	if not ambience_enabled or parent == null:
		return null
	var st := load(BUREAU_OFFICE_LOOP) as AudioStream
	if st == null:
		return null
	if "loop" in st:
		st.set("loop", true)
	var base := float(BUREAU_DB.get(time_of_day, -12.0))
	var loop := AudioStreamPlayer3D.new()
	loop.name = "BureauOfficeLoop"
	loop.bus = "Ambience"
	loop.stream = st
	loop.unit_size = BUREAU_UNIT
	loop.max_distance = BUREAU_MAX_DIST
	loop.volume_db = base + (INDOOR_OUTDOOR_DB if indoors else 0.0)
	loop.autoplay = true
	parent.add_child(loop)
	var shot := AudioStreamPlayer3D.new()
	shot.name = "BureauOfficeShot"
	shot.bus = "Ambience"
	shot.unit_size = BUREAU_UNIT
	shot.max_distance = BUREAU_MAX_DIST
	shot.volume_db = base + 3.0 + (INDOOR_OUTDOOR_DB if indoors else 0.0)
	parent.add_child(shot)
	var timer := Timer.new()
	timer.name = "BureauOfficeTimer"
	timer.one_shot = true
	parent.add_child(timer)
	var entry := {"loop": loop, "shot": shot, "timer": timer, "base_db": base}
	_bureaus.append(entry)
	timer.timeout.connect(_on_bureau_shot.bind(entry))
	timer.start(randf_range(1.5, 4.0))
	print("[audio] bureau office ambience on %s (%.0f dB, max %.0f m, period %s)" % [
		parent.name, base, BUREAU_MAX_DIST, time_of_day])
	return loop


func _bureau_base_db() -> float:
	return float(BUREAU_DB.get(time_of_day, -12.0))


func _apply_bureau_time_volumes() -> void:
	var base := _bureau_base_db()
	var indoor := INDOOR_OUTDOOR_DB if indoors else 0.0
	for e in _bureaus:
		e["base_db"] = base
		var lp: AudioStreamPlayer3D = e.get("loop")
		var sh: AudioStreamPlayer3D = e.get("shot")
		if is_instance_valid(lp):
			lp.volume_db = base + indoor
		if is_instance_valid(sh):
			sh.volume_db = base + 3.0 + indoor


func _on_bureau_shot(entry: Dictionary) -> void:
	var timer: Timer = entry.get("timer")
	var shot: AudioStreamPlayer3D = entry.get("shot")
	if not is_instance_valid(timer):
		return
	if indoors or not is_instance_valid(shot) or shot.playing:
		timer.start(randf_range(3.0, 8.0))
		return
	# weights: typewriter common, paper common, stamp less, phone rare
	var pick := randf()
	var path: String
	if pick < 0.45:
		path = BUREAU_OFFICE_SHOTS[0]       # typewriter
	elif pick < 0.75:
		path = BUREAU_OFFICE_SHOTS[1]       # paper
	elif pick < 0.92:
		path = BUREAU_OFFICE_SHOTS[2]       # stamp
	else:
		path = BUREAU_OFFICE_SHOTS[3]       # phone
	var st := _stream(path)
	if st:
		if "loop" in st:
			st.set("loop", false)
		shot.stream = st
		shot.pitch_scale = randf_range(0.96, 1.08)
		var base: float = float(entry.get("base_db", _bureau_base_db()))
		shot.volume_db = base + randf_range(1.0, 4.0) + (INDOOR_OUTDOOR_DB if indoors else 0.0)
		shot.play()
	# phones are rarer and leave a longer gap after
	var gap := randf_range(8.0, 18.0) if path.ends_with("bureau_phone.ogg") else randf_range(1.8, 5.5)
	timer.start(gap)



## Booth helpline + Pier booth door + Lookout stairs/gate SFX and pirate voice clips.
func _scene_root() -> Node:
	var s := get_tree().current_scene
	if s:
		return s
	return get_tree().root


func _find_in_world(name: String) -> Node:
	var root := _scene_root()
	if root == null:
		return null
	var n := root.find_child(name, true, false)
	if n:
		return n
	# SceneTree -s tests parent demo_world under /root without setting current_scene.
	return get_tree().root.find_child(name, true, false)


func _hook_helpline_audio() -> void:
	if _helpline_hooked or not ambience_enabled:
		return
	var hl := _find_in_world("BoothHelpline")
	if hl == null:
		return
	_helpline_hooked = true
	if hl.has_signal("ring_started") and not hl.ring_started.is_connected(_on_helpline_ring_started):
		hl.ring_started.connect(_on_helpline_ring_started)
		hl.ring_stopped.connect(_on_helpline_ring_stopped)
		hl.call_line.connect(_on_helpline_call_line)
		hl.call_started.connect(_on_helpline_call_started)
		hl.call_ended.connect(_on_helpline_call_ended)
	var booth := _find_in_world("PierBooth")
	if booth and booth.has_signal("door_opened"):
		if not booth.door_opened.is_connected(_on_booth_door_opened):
			booth.door_opened.connect(_on_booth_door_opened)
			booth.door_closed.connect(_on_booth_door_closed)
	var lookout := _find_in_world("Lookout")
	if lookout and lookout.has_signal("stair_creak"):
		if not lookout.stair_creak.is_connected(_on_stair_creak):
			lookout.stair_creak.connect(_on_stair_creak)
			lookout.gate_opened.connect(_on_gate_opened)
	print("[audio] helpline / booth / lookout SFX hooked")


func _sfx(name: String) -> AudioStream:
	var path := HELPLINE_SFX_DIR + name + ".ogg"
	if _sfx_cache.has(path):
		return _sfx_cache[path]
	var s: AudioStream = load(path) as AudioStream
	if s and "loop" in s:
		s.set("loop", name.ends_with("_loop") or name == "line_hum")
	_sfx_cache[path] = s
	return s


func _play_sfx_at(node: Node3D, stream: AudioStream, vol_db := -6.0, pitch := 1.0) -> AudioStreamPlayer3D:
	if stream == null or node == null:
		return null
	var p := AudioStreamPlayer3D.new()
	p.bus = "Ambience"
	p.stream = stream
	p.unit_size = 4.0
	p.max_distance = 28.0
	p.volume_db = vol_db + (INDOOR_OUTDOOR_DB if indoors else 0.0)
	p.pitch_scale = pitch
	node.add_child(p)
	p.play()
	p.finished.connect(func(): p.queue_free())
	return p


func _bell_lamp(booth_id: String) -> Node3D:
	var hl := _find_in_world("BoothHelpline")
	if hl and hl.get("main"):
		var lamp: Node3D = hl.main.get_node_or_null("BellLamp_" + booth_id) as Node3D
		if lamp:
			return lamp
	return _find_in_world("BellLamp_" + booth_id) as Node3D


func _on_helpline_ring_started(booth_id: String) -> void:
	_on_helpline_ring_stopped(booth_id, false)
	var lamp := _bell_lamp(booth_id)
	if lamp == null:
		return
	var st := _sfx("phone_bell_loop")
	if st == null:
		return
	if "loop" in st:
		st.set("loop", true)
	var p := AudioStreamPlayer3D.new()
	p.name = "PhoneBell"
	p.bus = "Ambience"
	p.stream = st
	p.unit_size = 5.0
	p.max_distance = 40.0
	p.volume_db = -4.0 + (INDOOR_OUTDOOR_DB if indoors else 0.0)
	p.autoplay = true
	lamp.add_child(p)
	_ring_players[booth_id] = p


func _on_helpline_ring_stopped(booth_id: String, _answered: bool) -> void:
	if _ring_players.has(booth_id):
		var p: AudioStreamPlayer3D = _ring_players[booth_id]
		_ring_players.erase(booth_id)
		if is_instance_valid(p):
			p.stop(); p.queue_free()


func _on_helpline_call_started(booth_id: String, _call_type: String) -> void:
	# handset pickup + line hum
	var host := _bell_lamp(booth_id)
	if host:
		_play_sfx_at(host, _sfx("handset_pickup"), -8.0)
	if _line_hum == null:
		_line_hum = AudioStreamPlayer.new()
		_line_hum.bus = "Ambience"
		add_child(_line_hum)
	var hum := _sfx("line_hum")
	if hum:
		if "loop" in hum:
			hum.set("loop", true)
		_line_hum.stream = hum
		_line_hum.volume_db = -18.0
		_line_hum.play()


func _on_helpline_call_ended(_booth_id: String, _call_type: String) -> void:
	if _line_hum:
		_line_hum.stop()
	if _call_voice:
		_call_voice.stop()


func _on_helpline_call_line(line_id: String, speaker: String) -> void:
	if speaker != "pirate":
		return
	var path := HELPLINE_VOICE_DIR + line_id + ".ogg"
	if not (ResourceLoader.exists(path) or FileAccess.file_exists(path)):
		push_warning("[audio] missing helpline voice " + path)
		return
	if _call_voice == null:
		_call_voice = AudioStreamPlayer.new()
		_call_voice.bus = "Voice"
		add_child(_call_voice)
	var st: AudioStream = load(path) as AudioStream
	if st == null:
		return
	if "loop" in st:
		st.set("loop", false)
	_call_voice.stop()
	_call_voice.stream = st
	_call_voice.volume_db = 0.0   # voice files are level-matched (-16 LUFS); files decide the level
	_call_voice.play()
	print("[audio] helpline pirate: ", line_id)


func _on_booth_door_opened() -> void:
	var booth := _find_in_world("PierBooth") as Node3D
	if booth:
		_play_sfx_at(booth, _sfx("booth_door_open"), -6.0, randf_range(0.96, 1.04))


func _on_booth_door_closed() -> void:
	var booth := _find_in_world("PierBooth") as Node3D
	if booth:
		_play_sfx_at(booth, _sfx("booth_door_close"), -6.0, randf_range(0.96, 1.04))


func _on_stair_creak(step: int, pos: Vector3) -> void:
	var host := _find_in_world("Lookout") as Node3D
	if host == null:
		return
	var idx := (absi(step) % 4) + 1
	var st := _sfx("stair_creak_%02d" % idx)
	var p := _play_sfx_at(host, st, -10.0, randf_range(0.94, 1.06))
	if p:
		p.global_position = pos


func _on_gate_opened() -> void:
	var lookout := _find_in_world("Lookout") as Node3D
	if lookout:
		_play_sfx_at(lookout, _sfx("gate_chain_drop"), -5.0)


## Play Sirena ballad `index` (1..3) positionally from `buoy_or_node`.
## Replaces the 30 s buoy loop while it plays, and ducks area music via duck_for_dialogue
## (Music only; Ambience stays so the ballad itself is not ducked). Song 3 is the moonlit/night one.
## Returns the AudioStreamPlayer3D, or null on a bad index / missing file. Calling again stops the previous ballad.
func play_sirena_ballad(index: int, buoy_or_node: Node3D) -> AudioStreamPlayer3D:
	if index < 1 or index > SIRENA_BALLADS.size() or buoy_or_node == null:
		push_warning("[audio] play_sirena_ballad: need index 1..%d and a buoy node" % SIRENA_BALLADS.size())
		return null
	var path: String = SIRENA_BALLADS[index - 1]
	var st := _stream(path)
	if st == null:
		return null
	if "loop" in st:
		st.set("loop", false)
	_stop_sirena_ballad(false)   # clear a previous ballad without unducking yet
	# mute the 30 s loops for the duration
	_ballad_muted.clear()
	for sp in _sirenas:
		if is_instance_valid(sp) and sp.playing and not sp.stream_paused:
			sp.stream_paused = true
			_ballad_muted.append(sp)
	var p := AudioStreamPlayer3D.new()
	p.name = "SirenaBallad_%d" % index
	p.bus = "Ambience"
	p.stream = st
	p.unit_size = 14.0
	p.max_distance = 100.0
	p.volume_db = -2.0 + (INDOOR_OUTDOOR_DB if indoors else 0.0)
	p.finished.connect(_on_ballad_finished)
	buoy_or_node.add_child(p)
	# sit roughly where the loop player sits (buoy top)
	p.position = Vector3(0, 2.9, 0)
	p.play()
	_ballad = p
	_ballad_index = index
	# duck area music (Music bus only) so the ballad carries the scene
	duck_for_dialogue(true, music_duck_db, 0.0)
	print("[audio] Sirena ballad %d: %s (from %s)" % [index, SIRENA_BALLAD_TITLES[index - 1], buoy_or_node.name])
	return p


func get_sirena_ballad_index() -> int:
	return _ballad_index if is_instance_valid(_ballad) and _ballad.playing else 0


func stop_sirena_ballad() -> void:
	_stop_sirena_ballad(true)


func _on_ballad_finished() -> void:
	_stop_sirena_ballad(true)


func _stop_sirena_ballad(unduck: bool) -> void:
	if is_instance_valid(_ballad):
		if _ballad.finished.is_connected(_on_ballad_finished):
			_ballad.finished.disconnect(_on_ballad_finished)
		_ballad.stop()
		_ballad.stream = null
		_ballad.queue_free()
	_ballad = null
	_ballad_index = 0
	for sp in _ballad_muted:
		if is_instance_valid(sp):
			sp.stream_paused = false
	_ballad_muted.clear()
	if unduck:
		var v := get_node_or_null("/root/WatcherVoice")
		var speaking := bool(v.get("speaking")) if v else false
		if speaking:
			duck_for_dialogue(true, music_duck_db, ambience_duck_db)
		else:
			duck_for_dialogue(false)


## Gull cries from Ops' GullManager (v6): a cry at the bird when it peels off to land, eats, or flees the player.
func _hook_gulls() -> void:
	var gm := get_tree().current_scene.find_child("GullManager", true, false)
	if gm == null:
		return
	_cry_stream = load(GULLS) as AudioStream
	if _cry_stream == null:
		return
	for sig in ["taken_over", "gull_ate", "gull_fled"]:
		if gm.has_signal(sig):
			gm.connect(sig, _on_gull_event)
	print("[audio] gull cries hooked to ", gm.get_path())


func _on_gull_event(gull: Node3D, _extra = null) -> void:
	var now := Time.get_ticks_msec()
	if indoors or not is_instance_valid(gull) or now - _last_cry_ms < 600:
		return
	_last_cry_ms = now
	var p: AudioStreamPlayer3D = null
	for q in _cry_pool:
		if not q.playing:
			p = q
			break
	if p == null:
		if _cry_pool.size() >= 4:
			return
		p = AudioStreamPlayer3D.new()
		p.bus = "Ambience"
		p.stream = _cry_stream
		p.unit_size = 6.0
		p.max_distance = 60.0
		get_tree().current_scene.add_child(p)
		_cry_pool.append(p)
	p.global_position = gull.global_position
	p.volume_db = randf_range(-6.0, -1.0)
	p.pitch_scale = randf_range(0.92, 1.12)
	p.play()


## Indoors: the sea drops to a faint murmur through the walls and the gulls go quiet. Called automatically
## for zones named int_*; an interior scene can also call it directly.
func set_indoors(on: bool, fade := 1.5) -> void:
	if on == indoors:
		return
	indoors = on
	if _ocean:
		if _ocean_tween:
			_ocean_tween.kill()
		_ocean_tween = create_tween()
		_ocean_tween.tween_property(_ocean, "volume_linear", db_to_linear(INDOOR_OUTDOOR_DB) if on else 1.0, fade).set_trans(Tween.TRANS_SINE)
	var t := create_tween().set_parallel(true)
	var g := db_to_linear(INDOOR_OUTDOOR_DB) if on else 1.0
	if _whale:
		t.tween_property(_whale, "volume_linear", g * db_to_linear(_whale_base_db), fade)
	for sp in _sirenas:
		if is_instance_valid(sp):
			t.tween_property(sp, "volume_linear", g * db_to_linear(-4.0), fade)
	if is_instance_valid(_ballad):
		t.tween_property(_ballad, "volume_linear", g * db_to_linear(-2.0), fade)
	var any_bureau := false
	for e in _bureaus:
		var lp: AudioStreamPlayer3D = e.get("loop")
		var sh: AudioStreamPlayer3D = e.get("shot")
		var base: float = float(e.get("base_db", _bureau_base_db()))
		if is_instance_valid(lp):
			t.tween_property(lp, "volume_linear", g * db_to_linear(base), fade)
			any_bureau = true
		if is_instance_valid(sh):
			t.tween_property(sh, "volume_linear", g * db_to_linear(base + 3.0), fade)
			any_bureau = true
	if not (_whale or not _sirenas.is_empty() or is_instance_valid(_ballad) or any_bureau):
		t.kill()


func _on_gull() -> void:
	# a distant gull now and then, at a slightly different level and pitch each time
	if indoors:
		_gull_timer.start(randf_range(18.0, 40.0))
		return
	_gull.volume_db = randf_range(-14.0, -7.0)
	_gull.pitch_scale = randf_range(0.9, 1.08)
	_gull.play()
	_gull_timer.start(randf_range(18.0, 40.0))


func _exit_tree() -> void:
	# release the streams so quitting doesn't report leaked OGG playbacks
	_stop_sirena_ballad(false)
	for k in _ring_players.keys():
		var rp = _ring_players[k]
		if is_instance_valid(rp):
			rp.stop(); rp.stream = null
	_ring_players.clear()
	if _call_voice:
		_call_voice.stop(); _call_voice.stream = null
	if _line_hum:
		_line_hum.stop(); _line_hum.stream = null
	for e in _bureaus:
		for k in ["loop", "shot"]:
			var p = e.get(k)
			if p:
				p.stop()
				p.stream = null
	_bureaus.clear()
	for p in _music + [_ocean, _gull, _whale] + _cry_pool + _sirenas:
		if p:
			p.stop()
			p.stream = null
	_cache.clear()

class_name GHThoughtCloudAudio
extends Node3D
## Mr. Nimbus sound for the Thought Cloud effect (Watcher, CEC yes 29 Oct 2026). Sibling add-on: the effect
## scripts are untouched. Add it as a child of a GHThoughtCloud (or set `cloud`), optionally call hook_eye(eye).
##  * cloud_boil_loop + flipbook_riffle_loop loop (3D, "Ambience" bus like HarbourAudio SFX) while the cloud is
##    in the tree and visible, and stop when it is hidden or leaves.
##  * eye_pushin_whoosh plays when GHThoughtEyePushIn.started fires; the single "I am" (take A) plays with it.
##  * "I AM. I AM. I AM." (x3, take A) plays the first time a thought forms (thought_formed), once per appearance.
## Voice: "Voice" bus, volume_db 0 (files leveled to -16 LUFS). SFX files are pre-mixed under voice, so 0 dB too.

const V := "res://audio/voice/nimbus/"
const S := "res://audio/sfx/nimbus/"
const VOICE_I_AM := V + "nimbus_i_am_A.ogg"
const VOICE_I_AM_X3 := V + "nimbus_i_am_x3_A.ogg"
const SFX_BOIL := S + "nimbus_cloud_boil_loop.ogg"
const SFX_RIFFLE := S + "nimbus_flipbook_riffle_loop.ogg"
const SFX_WHOOSH := S + "nimbus_eye_pushin_whoosh.ogg"

var cloud: GHThoughtCloud
var boil: AudioStreamPlayer3D
var riffle: AudioStreamPlayer3D
var whoosh: AudioStreamPlayer
var voice: AudioStreamPlayer3D
var voice_i_am: AudioStream
var voice_i_am_x3: AudioStream
var _said_x3 := false

func _init() -> void:
	name = "NimbusAudio"
	boil = _p3(_looped(SFX_BOIL), "Ambience", "CloudBoil")
	riffle = _p3(_looped(SFX_RIFFLE), "Ambience", "FlipbookRiffle")
	whoosh = AudioStreamPlayer.new(); whoosh.name = "EyeWhoosh"; whoosh.stream = load(SFX_WHOOSH)
	whoosh.bus = "Ambience"; whoosh.volume_db = 0.0; add_child(whoosh)
	voice_i_am = load(VOICE_I_AM); voice_i_am_x3 = load(VOICE_I_AM_X3)
	voice = _p3(voice_i_am_x3, "Voice", "NimbusVoice")

func _ready() -> void:
	if cloud == null: cloud = get_parent() as GHThoughtCloud
	if cloud:
		cloud.thought_formed.connect(_on_formed)
		cloud.visibility_changed.connect(_sync)
	_sync()

func _exit_tree() -> void:
	boil.stop(); riffle.stop()

func hook_eye(eye: GHThoughtEyePushIn) -> void:
	if not eye.started.is_connected(_on_eye): eye.started.connect(_on_eye)

func on_screen() -> bool:
	return is_inside_tree() and (cloud == null or cloud.is_visible_in_tree())

func _sync() -> void:
	if on_screen():
		if not boil.playing: boil.play()
		if not riffle.playing: riffle.play()
	else:
		boil.stop(); riffle.stop(); _said_x3 = false

func _on_formed(_id: StringName) -> void:
	if _said_x3: return
	_said_x3 = true; say(voice_i_am_x3)

func _on_eye() -> void:
	whoosh.play(); say(voice_i_am)

func say(s: AudioStream) -> void:
	voice.stream = s; voice.play()

func _p3(s: AudioStream, bus: String, n: String) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new(); p.name = n; p.stream = s; p.bus = bus; p.volume_db = 0.0
	add_child(p); return p

static func _looped(path: String) -> AudioStream:
	var s: AudioStream = load(path)
	if s == null: return null
	s = s.duplicate()
	if "loop" in s: s.set("loop", true)
	return s

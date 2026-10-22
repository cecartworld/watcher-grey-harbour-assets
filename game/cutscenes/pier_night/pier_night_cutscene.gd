class_name GHPierNightCutscene
extends CanvasLayer
## Pier-night OpenFilm cutscene (8 s, no characters). Additive overlay: plays on top of
## whatever is running, pauses nothing else's state, and returns control in place.
## Click, Esc, Space or Enter skips. Emits `finished` (skipped = true/false) then frees itself.
## Trigger hook (one line from any room/script):
##     GHPierNightCutscene.play(self)                      # or
##     await GHPierNightCutscene.play(self).finished
## Plays at most once per session unless `force` is true.
## Source film: Watcher's OpenFilm export (grey-harbour-films/pier-night); polished copy here.
signal finished(skipped: bool)
const ID := "pier_night_cutscene"
const VIDEO := "res://cutscenes/pier_night/pier_night.ogv"
const FADE := 0.4
static var played := false
var player: VideoStreamPlayer
var _skipped := false
var _done := false
var _prev_mouse := Input.MOUSE_MODE_VISIBLE

static func play(host: Node, force := false) -> GHPierNightCutscene:
	var c := GHPierNightCutscene.new()
	if played and not force:
		c._done = true
		c.finished.emit.call_deferred(false)
		c.queue_free.call_deferred()
		return c
	played = true
	host.get_tree().root.add_child(c)
	return c

func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.035, 0.05)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)
	player = VideoStreamPlayer.new()
	player.set_anchors_preset(Control.PRESET_FULL_RECT)
	player.expand = true
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.stream = load(VIDEO)
	player.finished.connect(_end)
	bg.add_child(player)
	bg.modulate.a = 0.0
	create_tween().tween_property(bg, "modulate:a", 1.0, FADE)
	_prev_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.play()

func _input(e: InputEvent) -> void:
	if _done: return
	var skip: bool = (e is InputEventMouseButton and e.pressed) \
		or e.is_action_pressed("ui_cancel") or e.is_action_pressed("ui_accept")
	if skip:
		get_viewport().set_input_as_handled()
		skip_now()

func skip_now() -> void:
	_skipped = true
	_end()

func _end() -> void:
	if _done: return
	_done = true
	if player: player.stop()
	Input.mouse_mode = _prev_mouse
	finished.emit(_skipped)
	queue_free()

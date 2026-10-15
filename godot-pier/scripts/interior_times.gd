extends "res://scripts/interior_room.gd"
## INT_TIMES, the Grey Harbour Times newspaper office on the quay (Ops' assets/interiors/INT_TIMES.glb v2 + .json),
## scenes/int_times.tscn. Shared set-up in interior_room.gd (v2 "bright ink" bake: bake_gain 1.0). Here:
##  * Lights at the INT_TIMES_Light_* empties: Window (cold, day only), TypistLamp + EditorLamp (warm 2700 K,
##    range 2.5), Pendant (warm, range 6). At dark only EditorLamp + Pendant stay lit and the typist's lamp glow
##    (INT_TIMES_TypistLamp_Glow, its own node) is hidden; EditorLamp_Glow + PressPendant_Glow stay.
##  * The press: step up to IA_Press and tap the press / press interact -> pull_press(): the lever
##    (INT_TIMES_Press_Lever, own pivot) swings about Z, the cylinder spins and the bed runs out and back (3 s),
##    and today's headline comes off. Only animates the nodes the GLB has.
##  * The candlestick telephone (INT_TIMES_CandlestickPhone) rings now and then (every 35-70 s while you are inside):
##    it shakes on the roll-top and a generated two-tone bell plays from it (AudioStreamWAV built once, no file).
##  * The press pendant sways a little.
##  * Today's front page (CEC 8 Oct: the headline follows what we are investigating): Ops' east-wall framed page
##    (INT_TIMES_Signs quad x 17.32, z 27.92..28.42, y 1.56..2.23, baked "MEAT Clown Convention Comes to Town") is
##    covered by a runtime "LATEST EDITION" sheet (FrontPage: paper quad + Label3D, Crimson Text Bold) whose headline
##    comes from current_headline(): story override (set_story_headline) > MEAT Clown event on > flyer found, event
##    not seen yet > default WHALE SEEN OFF THE PIER. Refreshed on entry, on every press run and when flags change
##    (refresh_headline()); the press hint prints the same headline, so board and caption never disagree.
##  * v6.2 local lift: the front-office side of the counter and partition (below the glazing) was baked very dark
##    (~0.03-0.07 linear) and read as a black band from the door, so its vertex colours got 1.8 x, feathered out over
##    0.5 m (local_gain in interior_room.gd). Interiors v4 (8 Oct): Ops' regenerated GLB bakes that band at median
##    0.185 linear (was 0.080; the room below 2 m is 0.108), so the lift is off (counter_gain 1.0). Look-dev:
##    `-- --times_counter_gain=1.8` brings it back.

const PRESS_S := 3.0
const RING_EVERY := Vector2(35.0, 70.0)
const IA_DIST := 1.3
const COUNTER_GAIN := 1.0                       # v4 bake: no lift needed (see above)
var counter_gain := COUNTER_GAIN
const COUNTER_LO := Vector3(12.0, 0.0, 29.3)    # room coordinates: office face of the partition + counter front
const COUNTER_HI := Vector3(16.6, 1.15, 30.16)
var counter_verts := 0
const HEADLINE := "GREY HARBOUR TIMES - WHALE SEEN OFF THE PIER"   # the default edition (kept for older callers)
const FONT_PATH := "res://assets/fonts/CrimsonText-Bold.ttf"
## id -> [headline, sub-line]; canon headlines from INT_TIMES.json text_spelling (Ep refs) + the MEAT Clown beat
const HEADLINES := {
	"whale": ["WHALE SEEN OFF THE PIER", "Bureau of Sand raises fees"],
	"meat_clown_flyer": ["MEAT Clown FLYERS WASH UP ON THE BEACH", "Convention rumoured after dark"],
	"meat_clown_event": ["MEAT Clown Convention Comes to Town", "Angel Wings 10 Groten"],
	"salvoltar": ["\"IT IS ALL GONNA CHANGE\" SAYS SALVOLTAR", "Salvoltar says so!"],
	"psycorp_frogs": ["PSY-CORP SPONSORS FROG RAIN FORECAST", ""],
	"selkie": ["ATLANTEANS SEARCH MARKET FOR SELKIE", "\"They won't find you.\""],
}
## the east framed page (room coordinates): the sheet sits 1 cm in front of it, facing -X into the office
const FRONT_PAGE_C := Vector3(17.305, 1.895, 28.17)
const FRONT_PAGE_SIZE := Vector2(0.52, 0.69)
var story_headline := ""          # set_story_headline(id): the investigation beat of the moment (wins over flags)
var headline_id := "whale"
var _fp_label: Label3D
var _fp_sub: Label3D

var press_cycles := 0
var phone_rings := 0
var pressing := false
var ringing := false
var _lever: Node3D
var _cyl: Node3D
var _bed: Node3D
var _phone: Node3D
var _pendant: Node3D
var _typist_glow: Node3D
var _rest := {}                  # node -> Transform3D at rest
var _press_t := -1.0
var _ring_t := -1.0
var _next_ring := 0.0
var _bell: AudioStreamPlayer3D
var _l_window: OmniLight3D
var _l_typist: OmniLight3D
var _l_editor: OmniLight3D
var _l_pendant: OmniLight3D
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func _init_room() -> void:
	prefix = "INT_TIMES"
	json_path = "res://assets/interiors/INT_TIMES.json"
	bake_gain = 1.0


func _lights() -> void:
	var warm := Color(1.0, 0.66, 0.38)   # ~2700 K
	_l_window = add_omni("INT_TIMES_Light_Window", Color(0.75, 0.8, 0.9), 0.35, 5.0)
	_l_typist = add_omni("INT_TIMES_Light_TypistLamp", warm, 0.4, 2.5)
	_l_editor = add_omni("INT_TIMES_Light_EditorLamp", warm, 0.4, 2.5)
	_l_pendant = add_omni("INT_TIMES_Light_Pendant", warm, 0.45, 6.0)


func _room_ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--times_counter_gain="):
			counter_gain = float(a.get_slice("=", 1))
	if not is_equal_approx(counter_gain, 1.0):
		counter_verts = local_gain(["INT_TIMES_Partition", "INT_TIMES_Shell", "INT_TIMES_CounterFlap"], COUNTER_LO, COUNTER_HI, counter_gain, 0.5)
	_lever = find_child("INT_TIMES_Press_Lever", true, false) as Node3D
	_cyl = find_child("INT_TIMES_Press_Cylinder", true, false) as Node3D
	_bed = find_child("INT_TIMES_Press_Bed", true, false) as Node3D
	_phone = find_child("INT_TIMES_CandlestickPhone", true, false) as Node3D
	_pendant = find_child("INT_TIMES_PressPendant", true, false) as Node3D
	_typist_glow = find_child("INT_TIMES_TypistLamp_Glow", true, false) as Node3D
	for n in [_lever, _cyl, _bed, _phone, _pendant]:
		if n:
			_rest[n] = n.transform
	_front_page()
	_rng.randomize()
	_next_ring = _rng.randf_range(RING_EVERY.x, RING_EVERY.y)
	if _phone:
		_bell = AudioStreamPlayer3D.new()
		_bell.name = "PhoneBell"
		_bell.stream = _make_bell()
		_bell.unit_size = 4.0
		_bell.volume_db = -6.0
		if AudioServer.get_bus_index("Ambience") >= 0:
			_bell.bus = "Ambience"
		add_child(_bell)
		_bell.global_position = _phone.global_position + Vector3(0, 0.25, 0)


# ------------------------------------------------------------------ today's front page

func _flag(f: String) -> bool:
	var dlg = get_parent().get("dialogue") if get_parent() else null
	return dlg != null and bool(dlg.flags.get(f, false))


## the headline id for this moment (see the header): story override > MEAT Clown event > flyer > whale
func current_headline() -> String:
	if story_headline != "" and HEADLINES.has(story_headline):
		return story_headline
	if _flag("meat_clown_event_active"):
		return "meat_clown_event"
	if _flag("meat_clown_flyer_found") and not _flag("meat_clown_event_seen"):
		return "meat_clown_flyer"
	return "whale"


func headline_text(id := "") -> String:
	return HEADLINES.get(headline_id if id == "" else id, HEADLINES["whale"])[0]


## a quest / dialogue beat sets what the Times is chasing ("" = back to the flags); the board updates at once
func set_story_headline(id: String) -> void:
	story_headline = id if HEADLINES.has(id) else ""
	refresh_headline()


func refresh_headline() -> void:
	headline_id = current_headline()
	if _fp_label:
		var h: Array = HEADLINES[headline_id]
		_fp_label.text = h[0]
		_fp_sub.text = h[1]


func _fp_text(parent: Node3D, nm: String, size: int, y: float, width: float) -> Label3D:
	var lb := Label3D.new()
	lb.name = nm
	var font := load(FONT_PATH) as Font
	if font:
		lb.font = font
	lb.font_size = size
	lb.outline_size = 0
	lb.modulate = Color(0.1, 0.09, 0.08)
	lb.shaded = false
	lb.double_sided = false
	lb.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.width = width
	lb.pixel_size = 0.0005
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	parent.add_child(lb)
	lb.position = Vector3(0, y, 0.004)
	return lb


func _fp_bar(parent: Node3D, mat: Material, size: Vector2, pos: Vector2, nm := "") -> void:
	var mi := MeshInstance3D.new()
	if nm != "":
		mi.name = nm
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.position = Vector3(pos.x, pos.y, 0.003 if nm == "" else 0.0)


## a sheet laid out like Ops' framed pages: masthead, rule, LATEST EDITION, headline, sub-line, ruled columns
func _front_page() -> void:
	var root_ := Node3D.new()
	root_.name = "FrontPage"
	add_child(root_)
	root_.position = FRONT_PAGE_C
	root_.rotation = Vector3(0, -PI * 0.5, 0)          # +Z (the quad's face) -> -X, into the room
	var paper_m := StandardMaterial3D.new()
	paper_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paper_m.albedo_color = Color(0.86, 0.84, 0.79)      # newsprint, as the neighbouring framed pages
	paper_m.disable_fog = true
	var ink_m := paper_m.duplicate() as StandardMaterial3D
	ink_m.albedo_color = Color(0.12, 0.11, 0.1)
	var grey_m := paper_m.duplicate() as StandardMaterial3D
	grey_m.albedo_color = Color(0.45, 0.44, 0.42)
	var w := FRONT_PAGE_SIZE.x
	var hh := FRONT_PAGE_SIZE.y * 0.5
	_fp_bar(root_, paper_m, FRONT_PAGE_SIZE, Vector2.ZERO, "Sheet")
	_fp_text(root_, "Masthead", 76, hh - 0.02, 900.0).text = "GREY HARBOUR TIMES"
	_fp_bar(root_, ink_m, Vector2(w - 0.05, 0.004), Vector2(0, hh - 0.064))
	_fp_text(root_, "Edition", 34, hh - 0.069, 900.0).text = "LATEST EDITION  -  Price 1 Groten"
	_fp_bar(root_, ink_m, Vector2(w - 0.05, 0.002), Vector2(0, hh - 0.094))
	_fp_label = _fp_text(root_, "Headline", 100, hh - 0.104, 860.0)
	_fp_sub = _fp_text(root_, "Sub", 44, -0.03, 860.0)
	for c in 3:                                          # three ruled columns of "type"
		var cx := -w * 0.5 + 0.035 + c * (w - 0.07) / 3.0 + (w - 0.07) / 6.0
		for r in 9:
			_fp_bar(root_, grey_m, Vector2((w - 0.07) / 3.0 - 0.025 - (0.03 if r % 4 == 3 else 0.0), 0.006), Vector2(cx, -0.085 - r * 0.026))
	refresh_headline()


func on_entered(p: Node3D) -> void:
	super(p)
	refresh_headline()


func has_lever() -> bool:
	return _lever != null


func _on_period(p: String) -> void:
	if _l_window == null:
		return
	var dark := p == "dark"
	_l_window.light_energy = {"morning": 0.35, "noon": 0.4, "twilight": 0.12, "dark": 0.0}.get(p, 0.2)
	_l_window.visible = _l_window.light_energy > 0.0
	_l_typist.visible = not dark
	if _typist_glow:
		_typist_glow.visible = not dark
	_l_editor.visible = true
	_l_pendant.visible = true


## the printer's lever: one 3 s print run (no-op while one is running)
func pull_press() -> bool:
	if pressing:
		return false
	pressing = true
	_press_t = 0.0
	press_cycles += 1
	refresh_headline()
	show_hint("The press thumps out today's issue: %s" % headline_text())
	print("[times] press run %d (lever %s)" % [press_cycles, "yes" if _lever else "missing"])
	return true


func ring_phone() -> void:
	if ringing:
		return
	ringing = true
	_ring_t = 0.0
	phone_rings += 1
	if _bell:
		_bell.play()


func _unhandled_input(event: InputEvent) -> void:
	if player == null or not is_visible_in_tree():
		return
	if flat_dist_to("INT_TIMES_IA_Press") > IA_DIST:
		return
	var lp := (_lever.global_position if _lever else empty_global("INT_TIMES_IA_Press")) + Vector3(0, 0.4, 0)
	if event.is_action_pressed("interact") or tap_near(event, lp, 0.35):
		get_viewport().set_input_as_handled()
		pull_press()


func _process(delta: float) -> void:
	_t += delta
	if _pendant:
		_pendant.transform = _rest[_pendant] * Transform3D(Basis(Vector3(1, 0, 0), 0.012 * sin(_t * 0.8)).rotated(Vector3(0, 0, 1), 0.01 * sin(_t * 0.63 + 1.1)), Vector3.ZERO)
	if player and not pressing:
		show_hint("Tap the press (or interact) to pull the lever" if flat_dist_to("INT_TIMES_IA_Press") < IA_DIST else "")
	if pressing:
		_press_t += delta
		var u := clampf(_press_t / PRESS_S, 0.0, 1.0)
		# lever: pulled over in the first 0.4 s, held, eased back in the last 0.5 s
		var pull := smoothstep(0.0, 0.4 / PRESS_S, u) * (1.0 - smoothstep(1.0 - 0.5 / PRESS_S, 1.0, u))
		if _lever:
			_lever.transform = _rest[_lever] * Transform3D(Basis(Vector3(0, 0, 1), -0.6 * pull), Vector3.ZERO)
		if _cyl:
			_cyl.transform = _rest[_cyl] * Transform3D(Basis(Vector3(0, 0, 1), -TAU * 2.0 * smoothstep(0.1, 0.9, u)), Vector3.ZERO)
		if _bed:   # out 0.6 m along X and back
			var t3: Transform3D = _rest[_bed]
			t3.origin.x += 0.6 * sin(PI * smoothstep(0.1, 0.9, u))
			_bed.transform = t3
		if u >= 1.0:
			pressing = false
			for n in [_lever, _cyl, _bed]:
				if n:
					n.transform = _rest[n]
	if player:
		_next_ring -= delta
		if _next_ring <= 0.0:
			_next_ring = _rng.randf_range(RING_EVERY.x, RING_EVERY.y)
			ring_phone()
	if ringing:
		_ring_t += delta
		var on := fmod(_ring_t, 1.4) < 1.0 and _ring_t < 2.4   # two rings of 1 s
		if _phone:
			var j := 0.035 * sin(_t * 95.0) if on else 0.0
			_phone.transform = _rest[_phone] * Transform3D(Basis(Vector3(0, 0, 1), j).rotated(Vector3(1, 0, 0), j * 0.6), Vector3(0, absf(j) * 0.08, 0))
		if _ring_t >= 2.4:
			ringing = false
			if _phone:
				_phone.transform = _rest[_phone]


## a two-tone electric bell (1 s ring, 0.4 s gap, 1 s ring) as 16-bit mono PCM, built once
func _make_bell() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 2.4)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var ph := fmod(t, 1.4)
		var v := 0.0
		if ph < 1.0:
			var env := minf(1.0, ph / 0.01) * minf(1.0, (1.0 - ph) / 0.05)
			var trill: float = 0.6 + 0.4 * signf(sin(TAU * 18.0 * t))
			v = env * trill * (0.5 * sin(TAU * 1180.0 * t) + 0.32 * sin(TAU * 1490.0 * t) + 0.12 * sin(TAU * 2950.0 * t))
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 20000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w


func _on_left() -> void:
	ringing = false
	if _phone:
		_phone.transform = _rest[_phone]

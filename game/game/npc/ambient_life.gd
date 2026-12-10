class_name GHAmbientLife
extends RefCounted
## Act 1 ambient life for the 8 townsfolk and the 8 Polyfork walkers.
## Routes that leave the Beach / Pier 3 are rebuilt from waypoints that already exist on those
## areas (GHAct1Boundary beach, beach_south, beach_link, pier3, and the quay lane that joins them).
## No landscape mesh moves. Act 2 and Act 3 keep the file routes (Globals.act / story_act).
## Chatter is a gibberish subtitle plus a short muffled clip. The four clips were synthesized
## offline (numpy: glottal partials, a formant, breath noise, one-pole lowpass) and loudnorm'd
## with ffmpeg to about -21 LUFS, under the Watcher VO at -15.9 LUFS. pitch_scale per speaker
## spreads the four timbres. personalities.json is left in place and no longer spoken.

const AREAS := ["beach", "beach_south", "beach_link", "quay_lane", "pier3"]
const LINES := [
	"Mrrb nohla fen?",
	"Wubba tessik.",
	"Hnn kora vess.",
	"Plim sorra dek?",
	"Thol mibbin ah.",
	"Grekka sunn wuh.",
	"Nohla fen mrr.",
	"Tessik wubba lo.",
]
const CLIP_PATHS := [
	"res://audio/ambience/murmur/murmur_low.ogg",
	"res://audio/ambience/murmur/murmur_mid.ogg",
	"res://audio/ambience/murmur/murmur_high.ogg",
	"res://audio/ambience/murmur/murmur_thin.ogg",
]
## clip index, pitch_scale. Clips are already different pitches; this pushes them apart.
const VOICE := {
	"FishermanOilskin": [0, 0.84],
	"FishermanKnit": [1, 1.04],
	"SailorStriped": [1, 0.90],
	"DockWorker": [0, 0.97],
	"GentlemanTopHat": [2, 0.88],
	"WomanBonnet": [2, 1.12],
	"GirlPinafore": [3, 1.24],
	"BoyCap": [3, 1.06],
	"fisherman_waders": [0, 0.80],
	"hanga_roa": [1, 0.86],
	"lake_angler": [0, 1.02],
	"holidaymaker": [2, 1.16],
	"slot_tourist": [3, 1.14],
	"cove_trader": [1, 0.94],
	"townswoman": [2, 1.20],
	"saloon_keeper": [0, 0.89],
}
static var act_override := -1
static var _clips: Array = []

static func in_act1(world: Node = null) -> bool:
	if act_override >= 0:
		return act_override == 1
	return GHHarbourPass.story_act(world) == 1

static func contains(p: Vector3) -> bool:
	for a in GHAct1Boundary.AREAS:
		if not AREAS.has(String(a[0])):
			continue
		if p.x >= float(a[1]) and p.x <= float(a[2]) and p.z >= float(a[3]) and p.z <= float(a[4]) and p.y >= float(a[5]) and p.y <= float(a[6]):
			return true
	return false

static func is_gibberish(s: String) -> bool:
	return LINES.has(s)

static func line(id: String, salt := 0) -> String:
	var i := absi(hash(id) + int(salt)) % LINES.size()
	return String(LINES[i])

static func route_for_act(id: String, route: Dictionary, start: Dictionary) -> Dictionary:
	if not in_act1():
		return {"route": route, "start": start}
	var out := route.duplicate(true)
	var st := start.duplicate(true)
	var pts: Array = out.get("points", [])
	var kept: Array = []
	var map := {}
	for i in pts.size():
		var p: Array = pts[i]
		if contains(Vector3(float(p[0]), float(p[1]), float(p[2]))):
			map[i] = kept.size()
			kept.append(p)
	if kept.size() >= 2:
		out["points"] = kept
		var mi := int(out.get("meet_index", -1))
		if mi >= 0:
			out["meet_index"] = int(map[mi]) if map.has(mi) else _nearest(pts, mi, map)
		var pauses: Array = []
		for pz in out.get("pauses", []):
			var oi := int(pz.get("index", -1))
			if map.has(oi):
				var c: Dictionary = pz.duplicate(true)
				c["index"] = int(map[oi])
				pauses.append(c)
		out["pauses"] = pauses
		var si := int(st.get("index", 0))
		if map.has(si):
			st["index"] = int(map[si])
		else:
			st["index"] = 0
			st["offset_m"] = 0.0
		return {"route": out, "start": st}
	var b := _borrow(id)
	if b.is_empty():
		return {"route": out, "start": st}
	out["points"] = b.points
	out["meet_index"] = int(b.meet)
	out["pauses"] = []
	st["index"] = 0
	st["dir"] = int(st.get("dir", 1))
	if int(st["dir"]) == 0:
		st["dir"] = 1
	st["offset_m"] = 0.0
	return {"route": out, "start": st}

## Sailor and Dock's file routes never touch the beach. These points are copied from
## quay_beach_bench (33-37) and beach_errand (5, 4, 3, 2, 1): existing Beach waypoints.
static func _borrow(id: String) -> Dictionary:
	if id == "SailorStriped":
		return {"meet": 2, "points": [
			[23.0, -0.12, 33.0], [24.0, -0.1, 31.5], [26.2, -0.35, 31.7], [28.4, -0.2, 31.9], [30.6, -0.27, 32.1]]}
	if id == "DockWorker":
		return {"meet": 1, "points": [
			[25.5, -0.23, 30.25], [27.38, -0.48, 30.25], [29.25, -0.44, 30.25], [29.75, -0.46, 28.5], [29.92, -0.46, 27.26]]}
	return {}

static func _nearest(pts: Array, mi: int, map: Dictionary) -> int:
	var origin: Array = pts[clampi(mi, 0, pts.size() - 1)]
	var best := 0
	var bd := INF
	for old in map:
		var p: Array = pts[int(old)]
		var d := Vector2(float(p[0]) - float(origin[0]), float(p[2]) - float(origin[2])).length()
		if d < bd:
			bd = d
			best = int(map[old])
	return best

static func walker_spec(spec: Dictionary) -> Dictionary:
	var s := spec.duplicate(true)
	if not in_act1():
		return s
	var leaves := false
	for xz in s.get("xz", []):
		if not contains(Vector3(float(xz[0]), 0.0, float(xz[1]))):
			leaves = true
			break
	if not leaves:
		return s
	var o := _walker_act1(String(s.get("id", "")))
	if o.is_empty():
		return s
	s["xz"] = o.xz
	s["meet"] = int(o.meet)
	s["start"] = int(o.start)
	s["dir"] = int(o.dir)
	return s

## xz copied from beach_children, beach_bench, beach_errand, quay_beach_bench. Not new ground.
static func _walker_act1(id: String) -> Dictionary:
	match id:
		"fisherman_waders":
			return {"meet": 1, "start": 0, "dir": 1, "xz": [[35.25, 24.75], [33.5, 24.75], [31.75, 24.75]]}
		"hanga_roa":
			return {"meet": 1, "start": 0, "dir": 1, "xz": [[34.5, 22.0], [32.83, 22.17], [31.17, 22.33]]}
		"holidaymaker":
			return {"meet": 2, "start": 0, "dir": 1, "xz": [[37.5, 22.75], [40.25, 23.25], [44.25, 23.75]]}
		"slot_tourist":
			return {"meet": 2, "start": 0, "dir": 1, "xz": [[45.25, 25.75], [45.25, 25.25], [45.25, 24.75]]}
		"cove_trader":
			return {"meet": 1, "start": 0, "dir": 1, "xz": [[25.5, 30.25], [27.38, 30.25], [29.25, 30.25]]}
		"townswoman":
			return {"meet": 1, "start": 0, "dir": 1, "xz": [[24.0, 31.5], [26.2, 31.7], [28.4, 31.9]]}
		"saloon_keeper":
			return {"meet": -1, "start": 0, "dir": 1, "xz": [[14.5, 20.5], [15.58, 22.0], [16.67, 23.5], [17.75, 25.0], [18.0, 26.0]]}
	return {}

static func clip_bytes() -> int:
	var n := 0
	for path in CLIP_PATHS:
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			n += f.get_length()
			f.close()
	return n

static func clips() -> Array:
	if _clips.is_empty():
		for path in CLIP_PATHS:
			var s = load(path)
			if s is AudioStream:
				_clips.append(s)
	return _clips

static func _voice(id: String) -> Vector2:
	if VOICE.has(id):
		var v: Array = VOICE[id]
		return Vector2(float(v[0]), float(v[1]))
	var h := absi(hash(id))
	return Vector2(float(h % 4), 0.86 + float(h % 13) * 0.03)

static func play(at: Node3D, id: String) -> void:
	if at == null:
		return
	var list := clips()
	if list.is_empty():
		return
	var p := at.get_node_or_null("MurmurVoice") as AudioStreamPlayer3D
	if p == null:
		p = AudioStreamPlayer3D.new()
		p.name = "MurmurVoice"
		p.unit_size = 3.0
		p.max_distance = 12.0
		at.add_child(p)
	var v := _voice(id)
	p.stream = list[int(v.x) % list.size()]
	p.pitch_scale = v.y
	p.volume_db = 0.0
	p.play()

class_name GHWatcherTree
extends RefCounted
## Engine-free port of the demo's Watcher dialogue tree logic (res://scripts/dialogue_runner.gd):
## branch/menu/line nodes, require_flag / set_flag / time gating, random branches.
## Data: res://dialogue/watcher.json (canon, 160 voiced lines). Flags live in a Dictionary owned by
## Globals.watcher_flags so topics persist in Popochiu saves.

const PATH := "res://dialogue/watcher.json"

var doc: Dictionary = {}
var nodes: Dictionary = {}
var flags: Dictionary = {}          # shared reference (Globals.watcher_flags)
var period_override := ""
var _last_pick: Dictionary = {}
var _rng := RandomNumberGenerator.new()

func _init(flag_store: Dictionary = {}) -> void:
	flags = flag_store
	_rng.randomize()
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		push_error("[watcher_tree] cannot open " + PATH); return
	doc = JSON.parse_string(f.get_as_text())
	for n in doc.get("nodes", []):
		nodes[str(n["id"])] = n

## Canon (CEC, 2 Oct 2026): only the Watcher can see the Revenant for now
## (Pier Market witches, the Selkie and spiritual people may be added later).
const SEES_REVENANT := ["watcher", "the watcher"]
static func can_see_revenant(npc: String) -> bool:
	return npc.to_lower() in SEES_REVENANT

func node_type(n: Dictionary) -> String: return str(n.get("type", "line"))

func entry() -> String:
	var e: Dictionary = doc.get("entry", {})
	return str(e.get("return" if flags.get("met_watcher", false) else "first_meeting", ""))

func period() -> String:
	if period_override != "": return period_override
	var ha = Engine.get_main_loop().root.get_node_or_null("HarbourAudio") if Engine.get_main_loop() else null
	if ha and ha.has_method("get_time_of_day"): return str(ha.get_time_of_day())
	return "twilight"

func check_flags(cond) -> bool:
	if cond == null: return true
	if typeof(cond) == TYPE_ARRAY:
		for c in cond:
			if not check_flags(c): return false
		return true
	var s := str(cond).strip_edges()
	if s == "": return true
	if s.begins_with("!"): return not flags.get(s.substr(1), false)
	return flags.get(s, false)

func check_time(t) -> bool:
	if t == null: return true
	if typeof(t) == TYPE_ARRAY: return t.is_empty() or period() in t
	return str(t) == period()

func eligible(d: Dictionary) -> bool:
	return check_flags(d.get("require_flag")) and check_time(d.get("time"))

func set_flag(f, on := true) -> void:
	if f == null: return
	if typeof(f) == TYPE_ARRAY:
		for x in f: set_flag(x, on)
		return
	var s := str(f).strip_edges()
	if s == "": return
	if on: flags[s] = true
	else: flags.erase(s)

## Follow branch nodes to the line/menu they lead to now ("" if broken).
func resolve(id: String) -> String:
	for i in 32:
		var n: Dictionary = nodes.get(id, {})
		if n.is_empty(): return ""
		if node_type(n) != "branch": return id
		var c: Array[String] = []
		for b in n.get("branches", []):
			if eligible(b):
				c.append(str(b["next"]))
				if not n.get("random", false): break
		if c.is_empty(): c.append(str(n.get("next", "")))
		if n.get("random", false) and c.size() > 1:
			c.erase(_last_pick.get(id, ""))
			var pick: String = c[_rng.randi() % c.size()]
			_last_pick[id] = pick
			id = pick
		else:
			id = c[0]
	return ""

func visible_choices(n: Dictionary) -> Array:
	return n.get("choices", []).filter(func(ch): return eligible(ch))

## What follows line node n: {"kind": "choices", "choices": [...]} | {"kind":"continue","next":id} | {"kind":"end"}
func follow(n: Dictionary) -> Dictionary:
	if node_type(n) == "menu" or n.has("choices"):
		var ch := visible_choices(n)
		return {"kind": "choices", "choices": ch} if not ch.is_empty() else {"kind": "end"}
	if n.has("next") and not n.get("end", false):
		var nx := resolve(str(n["next"]))
		if nx != "" and node_type(nodes[nx]) == "menu": return follow(nodes[nx])
		if nx != "": return {"kind": "continue", "next": nx}
	return {"kind": "end"}

func voice_path(n: Dictionary) -> String:
	return str(n.get("voice", str(doc.get("voice_path", "")).replace("{id}", str(n.get("id", "")))))

class_name GHJournal
extends RefCounted
## Watcher's Journal clue board (PUZZLES.md 1.1). Data: journal_entries.json.
## The Revenant hears/sees a clue -> GHJournal.trigger("lens:blimp_window") -> entry inked in + write-in toast.
## Entries persist in Globals.watcher_flags["journal"] (saved by Popochiu). Locks gate on has_entry().
## Same store as the planned Globals.journal_add(puzzle_id, hint_level): hints live under "hints".

const DATA := "res://game/journal/journal_entries.json"
static var _defs: Array = []
static var _fallback := {}          # used when no Globals autoload (headless tests)
static var store_override = null    # tests can inject a Dictionary

static func defs() -> Array:
	if _defs.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		_defs = j.entries if j is Dictionary else []
	return _defs

static func def(id: String) -> Dictionary:
	for d in defs():
		if d.id == id: return d
	return {}

static func _globals() -> Node:
	var ml := Engine.get_main_loop()
	return ml.root.get_node_or_null("Globals") if ml is SceneTree else null

static func _store() -> Dictionary:
	if store_override is Dictionary: return store_override
	var g := _globals()
	var flags: Dictionary = g.watcher_flags if g and g.get("watcher_flags") is Dictionary else _fallback
	if not flags.has("journal"): flags["journal"] = {"entries": [], "hints": {}}
	return flags["journal"]

static func has_entry(id: String) -> bool:
	return _store().entries.has(id)

static func entries() -> Array:
	var out := []
	for id in _store().entries: out.append(def(id))
	return out

## Adds the entry once. Returns true only on the first write; shows the write-in toast.
static func add_entry(id: String, feedback := true) -> bool:
	var d := def(id)
	if d.is_empty() or has_entry(id): return false
	_store().entries.append(id)
	if feedback: write_in(d)
	return true

## Clue event -> every entry with that trigger. "overheard:BureauCrab_Nipper" matches "overheard:BureauCrab".
static func trigger(event: String, feedback := true) -> Array:
	var added := []
	for d in defs():
		var t: String = d.trigger
		if (event == t or event.begins_with(t)) and add_entry(d.id, feedback): added.append(d.id)
	return added

static func journal_add(puzzle_id: String, hint_level: int) -> void:
	var h: Dictionary = _store().hints
	h[puzzle_id] = max(int(h.get(puzzle_id, 0)), hint_level)

static func reset() -> void:
	_store().entries.clear(); _store().hints.clear()

## Short write-in feedback: a quill line that fades in/out over ~2.4 s (CanvasLayer, no assets).
static func write_in(d: Dictionary) -> CanvasLayer:
	var ml := Engine.get_main_loop()
	if not (ml is SceneTree): return null
	var cl := CanvasLayer.new(); cl.layer = 90; cl.name = "JournalWriteIn"
	var lb := Label.new()
	lb.text = "~ Written in the Journal: %s ~" % d.title
	lb.add_theme_font_size_override("font_size", 30)
	lb.add_theme_color_override("font_color", Color("e8dcc0"))
	lb.add_theme_color_override("font_outline_color", Color("2a2620")); lb.add_theme_constant_override("outline_size", 8)
	lb.set_anchors_preset(Control.PRESET_CENTER_TOP); lb.position.y = 70
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lb.modulate.a = 0.0
	cl.add_child(lb); ml.root.add_child(cl)
	var tw := lb.create_tween()
	tw.tween_property(lb, "modulate:a", 1.0, 0.35); tw.tween_interval(1.7)
	tw.tween_property(lb, "modulate:a", 0.0, 0.35); tw.tween_callback(cl.queue_free)
	return cl

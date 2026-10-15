extends SceneTree
## The Watcher's preset dialogue data (res://dialogue/watcher.json + res://dialogue/lines.json), no scene needed:
##  - ids unique and well formed; every `next` target (node, choice, branch, entry, bark list) exists
##  - no orphan nodes (everything reachable from the entries and the bark lists)
##  - every line: speaker watcher, 1-4 display lines, voice = res://audio/voice/watcher/<id>.ogg, a way on
##    (choices / next / end, or a bark); choice lists never empty; flags used are flags that get set somewhere
##  - a walk with the runtime's own branch logic (scripts/dialogue_runner.gd) over all four periods and several flag
##    states reaches every line and menu, and every bark kind has a line for every period
##  - every Watcher line id has res://audio/voice/watcher/<id>.ogg (imported, loads, not looping) and no file in
##    that folder is orphaned; w_market_010 has no in-game trim any more (re-mastered)
##  - dialogue/voice_timing.json covers every clip at its current length, and DialogueUI.reveal_count() types each
##    line with the speech (silent before he starts, never backwards, complete at the last word, resting on a phrase
##    end in every pause); random branches never repeat a line twice running
##  - lines.json: same ids in the same order, speakable text (no markup / digits / stage directions / line breaks)
##    with the same words as the display text
##   godot --headless --path . -s res://tests/test_dialogue.gd

const Runner := preload("res://scripts/dialogue_runner.gd")
const PERIODS := ["morning", "noon", "twilight", "dark"]

var ok := true


func _initialize() -> void:
	_run.call_deferred()


func _check(label: String, cond: bool, detail := "") -> void:
	print("%-62s %s%s" % [label, "ok" if cond else "FAIL", "" if cond or detail == "" else "  (" + detail + ")"])
	ok = ok and cond


func _targets(n: Dictionary) -> Array:
	var t := []
	if n.has("next"):
		t.append(str(n["next"]))
	for ch in n.get("choices", []):
		t.append(str(ch["next"]))
	for b in n.get("branches", []):
		t.append(str(b["next"]))
	return t


func _flag_names(cond) -> Array:
	var out := []
	if cond == null:
		return out
	if typeof(cond) == TYPE_ARRAY:
		for c in cond:
			out.append_array(_flag_names(c))
	elif str(cond) != "":
		out.append(str(cond).trim_prefix("!"))
	return out


static func _letters(s: String) -> String:
	var o := ""
	for ch in s.to_lower():
		if ch >= "a" and ch <= "z":
			o += ch
	return o


func _run() -> void:
	var r: Node = Runner.new()
	r.persist = false
	var src := "res://dialogue/watcher.json"
	for a in OS.get_cmdline_user_args():          # `-- --dialogue_file=/abs/or/res/path.json` to test another tree
		if a.begins_with("--dialogue_file="):
			src = a.trim_prefix("--dialogue_file=")
	_check("watcher.json loads (%s)" % src, r.load_data(src) == OK, r.load_error)
	var doc: Dictionary = r.doc
	var arr: Array = doc.get("nodes", [])
	var ids := {}
	var dup := []
	var bad_id := []
	var re := RegEx.new()
	re.compile("^w_[a-z0-9]+(_[a-z0-9]+)*$")
	for n in arr:
		var id := str(n.get("id", ""))
		if ids.has(id):
			dup.append(id)
		ids[id] = true
		if re.search(id) == null:
			bad_id.append(id)
	_check("node ids unique (%d nodes)" % arr.size(), dup.is_empty(), ",".join(dup))
	_check("node ids look like w_topic_001", bad_id.is_empty(), ",".join(bad_id))

	# ---- every next target exists
	var missing := []
	var roots: Array = []
	var entry: Dictionary = doc.get("entry", {})
	for k in entry:
		roots.append(str(entry[k]))
	for kind in doc.get("barks", {}):
		for id in doc["barks"][kind]:
			roots.append(str(id))
	for id in roots:
		if not ids.has(id):
			missing.append("root:" + id)
	for n in arr:
		for t in _targets(n):
			if not ids.has(t):
				missing.append("%s->%s" % [n["id"], t])
	_check("every next / choice / branch / entry / bark target exists", missing.is_empty(), ",".join(missing))

	# ---- orphans: static reachability from the roots
	var seen := {}
	var q: Array = roots.duplicate()
	while not q.is_empty():
		var id: String = q.pop_back()
		if seen.has(id) or not r.nodes.has(id):
			continue
		seen[id] = true
		q.append_array(_targets(r.nodes[id]))
	var orphans := []
	for id in ids:
		if not seen.has(id):
			orphans.append(id)
	_check("no orphan nodes", orphans.is_empty(), ",".join(orphans))

	# ---- per-node rules
	var set_flags := {}
	for v in doc.get("visit_flags", []):
		set_flags[str(v["flag"])] = true
	for n in arr:
		for f in _flag_names(n.get("set_flag")):
			set_flags[f] = true
		for ch in n.get("choices", []):
			for f in _flag_names(ch.get("set_flag")):
				set_flags[f] = true
	var problems := []
	var unknown_flags := []
	var bark_ids := {}
	for kind in doc.get("barks", {}):
		for id in doc["barks"][kind]:
			bark_ids[str(id)] = kind
	var voice_tmpl := "res://audio/voice/watcher/%s.ogg"
	for n in arr:
		var id := str(n["id"])
		var typ := str(n.get("type", "line"))
		var conds := [n.get("require_flag")]
		for ch in n.get("choices", []):
			conds.append(ch.get("require_flag"))
		for b in n.get("branches", []):
			conds.append(b.get("require_flag"))
			for t in (b.get("time", []) if typeof(b.get("time")) == TYPE_ARRAY else [b.get("time")]):
				if t != null and not str(t) in PERIODS:
					problems.append("%s: bad time %s" % [id, t])
		for cnd in conds:
			for f in _flag_names(cnd):
				if not set_flags.has(f):
					unknown_flags.append("%s:%s" % [id, f])
		for t in (n.get("time", []) if typeof(n.get("time")) == TYPE_ARRAY else [n.get("time")]):
			if t != null and not str(t) in PERIODS:
				problems.append("%s: bad time %s" % [id, t])
		match typ:
			"line":
				var text := str(n.get("text", ""))
				var k := text.split("\n").size()
				if str(n.get("speaker", "")) != "watcher":
					problems.append(id + ": speaker")
				if text.strip_edges() == "" or k < 1 or k > 4:
					problems.append("%s: %d display lines" % [id, k])
				if str(n.get("voice", "")) != voice_tmpl % id:
					problems.append(id + ": voice path")
				var ways := int(n.has("choices")) + int(n.has("next")) + int(n.get("end", false))
				if bark_ids.has(id):
					if ways != 0:
						problems.append(id + ": bark with a way on")
				elif ways != 1:
					problems.append("%s: needs exactly one of choices / next / end (has %d)" % [id, ways])
			"menu":
				if not n.has("choices"):
					problems.append(id + ": menu without choices")
			"branch":
				if not n.has("next") or n.get("branches", []).is_empty():
					problems.append(id + ": branch needs branches + a default next")
			_:
				problems.append(id + ": unknown type " + typ)
		if n.has("choices"):
			var free := 0
			for ch in n["choices"]:
				if ch.get("require_flag") == null:
					free += 1
				if str(ch.get("text", "")).strip_edges() == "":
					problems.append(id + ": empty choice text")
			if free < 1:
				problems.append(id + ": every choice is conditional (could be empty)")
			if n["choices"].size() > 9:
				problems.append(id + ": more than 9 choices")
	_check("lines / menus / branches well formed", problems.is_empty(), "; ".join(problems))
	_check("every required flag is set somewhere (node, choice or visit)", unknown_flags.is_empty(), ",".join(unknown_flags))

	# ---- dynamic walk with the runtime's own branch logic
	var profiles := [
		{},
		{"met_watcher": true},
		{"met_watcher": true, "visited_market": true, "met_salvoltar": true, "visited_shed": true, "visited_telephone": true,
			"visited_bureau": true, "visited_tavern": true, "visited_times": true},
		{"met_watcher": true, "visited_market": true, "met_salvoltar": true, "visited_shed": true, "visited_telephone": true,
			"visited_bureau": true, "visited_tavern": true, "visited_times": true, "greeted_salvoltar": true, "greeted_market": true,
			"greeted_shed": true, "greeted_telephone": true, "greeted_bureau": true, "greeted_tavern": true, "greeted_times": true},
	]
	for v in doc.get("visit_flags", []):              # one place visited at a time (how the greetings are met in play)
		var one := {"met_watcher": true}
		one[str(v["flag"])] = true
		if str(v["flag"]) == "met_salvoltar":
			one["visited_market"] = true
		profiles.append(one)
	var reached := {}
	var stuck := []
	var steps := 0
	for per in PERIODS:
		for prof in profiles:
			r.flags = prof.duplicate()
			r.period_override = per
			var todo: Array = [str(entry["first_meeting"]), str(entry["return"])]
			var done := {}
			while not todo.is_empty():
				var id: String = todo.pop_back()
				if done.has(id):
					continue
				done[id] = true
				steps += 1
				var n: Dictionary = r.nodes.get(id, {})
				if n.is_empty():
					stuck.append(id)
					continue
				if str(n.get("type", "line")) == "branch":
					var c: Array = r.candidates(id)
					if c.is_empty() or str(c[0]) == "":
						stuck.append(id)
					todo.append_array(c)
					continue
				reached[id] = true
				var vis: Array = r.visible_choices(n)
				if n.has("choices") and vis.is_empty():
					stuck.append(id + "(no visible choice)")
				for ch in vis:
					todo.append(str(ch["next"]))
				if n.has("next"):
					todo.append(str(n["next"]))
	var unreached := []
	for n in arr:
		var id := str(n["id"])
		if str(n.get("type", "line")) != "branch" and not bark_ids.has(id) and not reached.has(id):
			unreached.append(id)
	_check("walk (4 periods x %d flag states, %d steps) never gets stuck" % [profiles.size(), steps], stuck.is_empty(), ",".join(stuck))
	_check("walk reaches every line and menu (%d)" % reached.size(), unreached.is_empty(), ",".join(unreached))
	# barks: every kind has a line in every period, for a newcomer and a regular
	var bark_gaps := []
	for per in PERIODS:
		for prof in [profiles[0], profiles[3]]:
			r.flags = prof.duplicate()
			r.period_override = per
			for kind in doc.get("barks", {}):
				if r.pick_bark(kind) == "":
					bark_gaps.append("%s/%s/%s" % [kind, per, "new" if prof.is_empty() else "regular"])
	_check("bark kinds %s always have a line" % str(doc.get("barks", {}).keys()), bark_gaps.is_empty(), ",".join(bark_gaps))

	# ---- counts
	var topics := {}
	var total := 0
	for n in arr:
		if str(n.get("speaker", "")) == "watcher":
			total += 1
			var t := str(n.get("topic", "?"))
			topics[t] = topics.get(t, 0) + 1
	print("  Watcher lines by topic: %s" % str(topics))
	_check("Watcher lines in 120..200 (%d)" % total, total >= 120 and total <= 200)
	# ---- voice files (Cornelius' recordings, res://audio/voice/watcher/<id>.ogg): one per line, none orphaned
	var voice_dir := "res://audio/voice/watcher/"
	var no_file := []
	var no_import := []
	var unplayable := []
	var line_set := {}
	for n in arr:
		if str(n.get("speaker", "")) != "watcher":
			continue
		var id := str(n["id"])
		line_set[id] = true
		var p := voice_dir + id + ".ogg"
		if not FileAccess.file_exists(p):
			no_file.append(id)
			continue
		if not FileAccess.file_exists(p + ".import"):
			no_import.append(id)
		var st: AudioStream = r.load_voice(p)
		if st == null or not (st is AudioStreamOggVorbis) or st.get_length() < 0.8 or st.get_length() > 25.0 \
				or (st is AudioStreamOggVorbis and (st as AudioStreamOggVorbis).loop):
			unplayable.append("%s (%s)" % [id, "%.2fs" % st.get_length() if st else "null"])
	var orphans_v := []
	for fn in DirAccess.get_files_at(voice_dir):
		if fn.get_extension() == "ogg" and not line_set.has(fn.get_basename()):
			orphans_v.append(fn)
		elif fn.get_extension() == "import" and not FileAccess.file_exists(voice_dir + fn.get_basename()):
			orphans_v.append(fn)
		elif fn.get_extension() not in ["ogg", "import", "uid"]:
			orphans_v.append(fn)
	_check("every Watcher line has its .ogg (%d / %d)" % [total - no_file.size(), total], no_file.is_empty(), ",".join(no_file))
	_check("every .ogg is imported (.import beside it)", no_import.is_empty(), ",".join(no_import))
	_check("every .ogg loads as a non-looping Ogg Vorbis 0.8-25 s", unplayable.is_empty(), ",".join(unplayable))
	_check("no orphaned files in %s" % voice_dir, orphans_v.is_empty(), ",".join(orphans_v))
	# ---- speech timing (dialogue/voice_timing.json): text in step with the voice, phrase by phrase
	var UI := preload("res://scripts/dialogue_ui.gd")
	var tf := FileAccess.open("res://dialogue/voice_timing.json", FileAccess.READ)
	var tdoc = JSON.parse_string(tf.get_as_text()) if tf else null
	var tl: Dictionary = tdoc.get("lines", {}) if typeof(tdoc) == TYPE_DICTIONARY else {}
	var t_bad := []
	var r_bad := []
	var matched := 0
	for id in line_set:
		var e: Dictionary = tl.get(id, {})
		var st2: AudioStream = r.load_voice(voice_dir + id + ".ogg")
		if e.is_empty() or st2 == null or absf(float(e.get("length", 0)) - st2.get_length()) > 0.06:
			t_bad.append(id)
			continue
		var sp: Array = e["speech"]
		var prev := 0.0
		for p in sp:
			if float(p[0]) < prev or float(p[1]) <= float(p[0]) or float(p[1]) > st2.get_length():
				t_bad.append(id + " (spans)")
				break
			prev = float(p[1])
		var text: String = str(r.nodes[id]["text"])
		var al: Array = UI.align_phrases(sp, UI.phrase_ends(text))
		var ends: Array = []
		if not al.is_empty():
			sp = al[0]
			ends = al[1]
			matched += 1
			if ends.back() != text.length() or sp.size() != ends.size():
				r_bad.append(id + " (alignment)")
		# the reveal: nothing before he speaks, never goes backwards, complete when he stops, and in every pause it
		# rests on a phrase end when the phrases match the spans
		var last := 0
		var tt := 0.0
		while tt <= st2.get_length():
			var n: int = UI.reveal_count(text.length(), sp, ends, tt)
			if n < last or (tt < float(sp[0][0]) and n != 0):
				r_bad.append("%s@%.2f" % [id, tt])
				break
			last = n
			tt += 0.05
		if UI.reveal_count(text.length(), sp, ends, float(sp.back()[1])) != text.length():
			r_bad.append(id + " incomplete at the last word")
		if ends.size() == sp.size():
			for k in range(sp.size() - 1):
				var mid := (float(sp[k][1]) + float(sp[k + 1][0])) * 0.5
				if UI.reveal_count(text.length(), sp, ends, mid) != int(ends[k]):
					r_bad.append("%s pause %d" % [id, k])
	_check("voice_timing.json: every clip, lengths match the .ogg, spans in order", t_bad.is_empty(), ",".join(t_bad))
	_check("text reveal follows the speech (%d / %d lines phrase-aligned, the rest by spoken time)" % [matched, line_set.size()], r_bad.is_empty(), ",".join(r_bad))
	_check("every voiced line pairs its phrases with the speech (%d / %d)" % [matched, line_set.size()], matched == line_set.size())
	# the PSY-CORP line (9 spans: a breath before "candy"; 8 phrases) pairs phrase by phrase: in the pause after
	# "PSY-CORP." the box shows exactly "PSY-CORP." (the demo showed "PSY-CORP. Pills that" there)
	var psy: String = str(r.nodes["w_psy_001"]["text"])
	var psp: Array = tl.get("w_psy_001", {}).get("speech", [])
	var pal: Array = UI.align_phrases(psp, UI.phrase_ends(psy))
	var shown := "-"
	if not pal.is_empty():
		shown = psy.substr(0, UI.reveal_count(psy.length(), pal[0], pal[1], (float(pal[0][0][1]) + float(pal[0][1][0])) * 0.5))
	_check("w_psy_001: in the first pause the box shows exactly 'PSY-CORP.'", shown == "PSY-CORP.", shown)
	# fewer spans than phrases (he runs through a comma): phrases group so no span types absurdly fast or slow
	var grp: Array = UI.align_phrases([[0.2, 1.2], [1.6, 2.6]], UI.phrase_ends("One, two, three. Four, five, six."))
	_check("phrases group onto fewer spans (3 + 3 phrases over 2 spans)", not grp.is_empty() and grp[1] == [16, 33], str(grp))
	# random branches (the hub) never pick the same line twice running
	var seq := []
	for i in 60:
		seq.append(r.resolve("w_hub"))
	var reps := 0
	var kinds := {}
	for i in seq.size():
		kinds[seq[i]] = true
		if i > 0 and seq[i] == seq[i - 1]:
			reps += 1
	_check("random branch w_hub: no line twice running (60 picks, %d kinds)" % kinds.size(), reps == 0 and kinds.size() == 5, str(seq))
	_check("w_market_010 has no in-game trim (re-mastered to -1.78 dBTP)", is_equal_approx(r.voice_gain_db(r.nodes.get("w_market_010", {"id": "w_market_010"})), 0.0))

	# ---- lines.json
	var f := FileAccess.open("res://dialogue/lines.json", FileAccess.READ)
	var lines = JSON.parse_string(f.get_as_text()) if f else null
	_check("lines.json is a JSON array", typeof(lines) == TYPE_ARRAY)
	if typeof(lines) == TYPE_ARRAY:
		var want: Array = r.line_ids()
		var got := []
		var shape_bad := []
		var text_bad := []
		var bad := RegEx.new()
		bad.compile("[\\[\\]{}<>*_#|~\"()0-9\\\\\\n\\r\\t]|\\.\\.\\.|…|—|–")
		for e in lines:
			if typeof(e) != TYPE_DICTIONARY or e.keys().size() != 2 or not e.has("id") or not e.has("text"):
				shape_bad.append(str(e))
				continue
			got.append(str(e["id"]))
			var t := str(e["text"])
			var n: Dictionary = r.nodes.get(str(e["id"]), {})
			if bad.search(t) != null or t != t.strip_edges() or t.contains("  "):
				text_bad.append(str(e["id"]) + ": not speakable")
			elif not n.is_empty() and _letters(t) != _letters(str(n.get("text", ""))):
				text_bad.append(str(e["id"]) + ": words differ from watcher.json")
			elif not (t.ends_with(".") or t.ends_with("?") or t.ends_with("!")):
				text_bad.append(str(e["id"]) + ": no closing full stop")
		_check("lines.json entries are exactly {id, text}", shape_bad.is_empty(), ",".join(shape_bad))
		_check("lines.json ids = Watcher line ids, same order (%d)" % got.size(), got == want)
		_check("lines.json text speakable and matches the display text", text_bad.is_empty(), "; ".join(text_bad))
	r.free()
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

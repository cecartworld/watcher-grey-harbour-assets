extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_watcher_dialog.gd
## Checks the Popochiu port of the Watcher tree: every link resolves, every voiced line has its file,
## all 160 lines reachable, first meeting -> return greeting, topic flags persist, canon visibility.
const WTree := preload("res://game/dialogs/watcher/watcher_tree.gd")
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _init() -> void:
	var flags := {}
	var t = WTree.new(flags)
	t.period_override = "twilight"
	var lines: Array = t.nodes.values().filter(func(n): return str(n.get("speaker", "")) == "watcher")
	ok(lines.size() == 160, "160 Watcher lines (got %d)" % lines.size())
	var missing: Array = lines.filter(func(n): return not FileAccess.file_exists(t.voice_path(n)))
	ok(missing.is_empty(), "voice file for every line (missing %d)" % missing.size())
	var bad := []
	for n in t.nodes.values():
		var targets := []
		if n.has("next"): targets.append(n.next)
		for c in n.get("choices", []): targets.append(c.next)
		for b in n.get("branches", []): targets.append(b.next)
		for x in targets: if not t.nodes.has(str(x)): bad.append("%s->%s" % [n.id, x])
	ok(bad.is_empty(), "all links resolve %s" % [bad])
	# reachability over the graph (ignoring gates) from both entries + barks
	var seen := {}; var stack := [t.doc.entry.first_meeting, t.doc.entry["return"]]
	for k in t.doc.barks: stack.append_array(t.doc.barks[k])
	while stack: 
		var id = str(stack.pop_back())
		if seen.has(id) or not t.nodes.has(id): continue
		seen[id] = true; var n = t.nodes[id]
		if n.has("next"): stack.append(n.next)
		for c in n.get("choices", []): stack.append(c.next)
		for b in n.get("branches", []): stack.append(b.next)
	var unreached: Array = lines.filter(func(n): return not seen.has(n.id))
	ok(unreached.size() == 0, "all lines reachable (unreached %s)" % [unreached.map(func(n): return n.id)])
	ok(t.entry() == "w_intro_001", "first meeting entry")
	# walk the first meeting taking choice 0 each time, like the Popochiu loop
	var id: String = t.resolve(t.entry()); var steps := 0; var path := []
	while id != "" and steps < 60:
		steps += 1; var n = t.nodes[id]
		if t.node_type(n) != "menu": path.append(id); t.set_flag(n.get("set_flag")); t.set_flag("met_watcher")
		var f = t.follow(n)
		if f.kind == "choices":
			var pickc = f.choices[-1]   # unvisited topic first, else the last (leave) option
			for c in f.choices:
				if not str(t.resolve(c.next)) in path: pickc = c; break
			t.set_flag(pickc.get("set_flag")); id = t.resolve(pickc.next)
		elif f.kind == "continue": id = f.next
		else: id = ""
	ok(id == "" and path.size() > 2, "first-meeting conversation ends cleanly (%d lines)" % path.size())
	ok(flags.get("met_watcher", false), "met_watcher flag persisted in shared store")
	var t2 = WTree.new(flags)   # a fresh dialog (e.g. after load) sees the same topics
	ok(t2.entry() == "w_greet" and t2.resolve("w_greet") != "", "return greeting after meeting")
	# gated topics: a choice with require_flag hidden until set
	var gated := []
	for n in t.nodes.values():
		for c in n.get("choices", []): if c.has("require_flag"): gated.append(c)
	if gated:
		var c = gated[0]; var tf := {}
		var t3 = WTree.new(tf)
		var before: bool = t3.eligible(c); t3.set_flag(c.require_flag)
		ok(t3.eligible(c) != before or typeof(c.require_flag) == TYPE_STRING and c.require_flag.begins_with("!"), "gated topic toggles with its flag (%s)" % [c.require_flag])
	ok(WTree.can_see_revenant("watcher") and not WTree.can_see_revenant("townsfolk"), "only the Watcher sees the Revenant")
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)

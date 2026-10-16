extends SceneTree
## Lore-grounded dialogue run: asks the Watcher 12 sample questions (each a fresh conversation), prints the
## replies with latency and the lore snippets retrieved, runs simple checks, and writes a Markdown transcript.
##   godot --headless --path . -s res://tests/test_lore_dialogue.gd -- [--model=qwen2.5:3b] [--out=docs/dialogue/x.md]
## Exit code 0 when every reply came from the LLM and passed the hard checks (1-4 lines, no "AI" break).

var LLM := preload("res://scripts/llm_client.gd")

const QUESTIONS := [
	"Who are you?",
	"What are you watching for out here?",
	"Am I dead? Why can't I remember anything?",
	"What is that tall thing standing in the water?",
	"Where can I spend Groten in this town?",
	"Can Salvoltar tell me my future?",
	"Have you seen Selkie lately?",
	"Is it true a mermaid sings out past the buoy?",
	"What does PSY-CORP do to people here?",
	"Why do the gulls keep staring at me?",
	"Will the fog ever lift?",
	"Who do you work for?",
]
const BAD_SPELLINGS := ["salvator", "salvatar", "groosten", "groton", "psycorp", "psi-corp", "psicorp", "cycorp", "grenlo"]
const ADDRESS := ["revenant", "ghost", "pale one", "spirit", "shade"]   # the words CEC asked not to repeat in every reply


func _initialize() -> void:
	Engine.max_fps = 20
	_run.call_deferred()


func _arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.split("=", true, 1)[1]
	return d


func _run() -> void:
	var c: Node = LLM.new()
	root.add_child(c)
	await process_frame
	c.model = _arg("model", c.model)
	var out_path := _arg("out", "")
	print("endpoint: %s  model: %s  lore=%s" % [c.base_url, c.model, c.lore_enabled])
	# warm-up (model load), not recorded
	c.ask("Good evening.")
	await c.reply_ready
	c._history.clear()
	var md := PackedStringArray()
	md.append("# Watcher dialogue transcript: %s" % c.model)
	md.append("")
	md.append("Endpoint `%s`, temperature %.2f, max_tokens %d, lore snippets %d. Each question is a fresh conversation. Generated %s (box clock, EDT)." % [c.base_url, c.temperature, c.max_tokens, c.lore_snippets, Time.get_datetime_string_from_system(false, true)])
	md.append("")
	var ok := true
	var total_ms := 0
	var addressed := 0
	var soft := 0
	for q in QUESTIONS:
		c._history.clear()
		var t0 := Time.get_ticks_msec()
		c.ask(q)
		var r: Array = await c.reply_ready
		var ms := Time.get_ticks_msec() - t0
		total_ms += ms
		var text: String = r[0]
		var lines := text.split("\n", false).size()
		var words := text.split(" ", false).size()
		var low := text.to_lower()
		var notes := PackedStringArray()
		if not r[1]:
			notes.append("FALLBACK")
			ok = false
		if lines < 1 or lines > 4:
			notes.append("LINES=%d" % lines)
			ok = false
		if low.contains(" ai ") or low.contains("language model") or low.contains("as an ai"):
			notes.append("BROKE CHARACTER")
			ok = false
		for b in BAD_SPELLINGS:
			if low.contains(b):
				notes.append("misspelt " + b)
				soft += 1
		var addr := false
		for a in ADDRESS:
			if low.contains(a):
				addr = true
		if addr:
			addressed += 1
		if words > 55:
			notes.append("long (%d words)" % words)
			soft += 1
		print("Q: %s\n   lore: %s\nA (%s, %d ms, %d lines, %d words): %s\n   %s\n" % [q, ",".join(c.last_lore_ids), "llm" if r[1] else "FALLBACK", ms, lines, words, text.replace("\n", " / "), ", ".join(notes)])
		md.append("**Visitor:** %s  " % q)
		md.append("*lore fed: %s*  " % (", ".join(c.last_lore_ids) if c.last_lore_ids.size() else "(fallback image)"))
		md.append("**The Watcher** (%.1f s%s):" % [ms / 1000.0, (", " + ", ".join(notes)) if notes.size() else ""])
		for l in text.split("\n", false):
			md.append("> " + l + "  ")
		md.append("")
	if addressed == QUESTIONS.size():
		soft += 1
		print("SOFT: every reply says revenant/ghost (vary the Watcher's address)")
	var summary := "avg latency %.2f s, addressed as revenant/ghost %d/%d, soft issues %d, hard checks %s" % [total_ms / 1000.0 / QUESTIONS.size(), addressed, QUESTIONS.size(), soft, "PASS" if ok else "FAIL"]
	md.append("**Summary:** " + summary)
	print("SUMMARY model=%s %s" % [c.model, summary])
	if out_path != "":
		DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string("\n".join(md) + "\n")
		f.close()
		print("wrote ", out_path)
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

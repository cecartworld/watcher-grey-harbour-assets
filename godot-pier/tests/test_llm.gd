extends SceneTree
## Headless LLM round-trip test:
##   godot --headless --path . -s res://tests/test_llm.gd
## 1) asks the configured endpoint two questions and prints the replies + latency
## 2) points the client at a dead port and checks the canned fallback kicks in
## 3) checks the reply cleaner, the ghost-address rule and the lore retrieval

var LLM := preload("res://scripts/llm_client.gd")
var _ok := true


func _initialize() -> void:
	Engine.max_fps = 20   # headless loops otherwise spin a core and slow a CPU-bound LLM
	_run.call_deferred()


func _ask(c: Node, q: String) -> Array:
	var t0 := Time.get_ticks_msec()
	c.ask(q)
	var r: Array = await c.reply_ready
	var ms := Time.get_ticks_msec() - t0
	print("Q: %s\nA (%s, %d ms): %s\n" % [q, "llm" if r[1] else "FALLBACK", ms, r[0]])
	return [r[0], r[1], ms]


func _check(label: String, got: String, want: String) -> void:
	print("%s -> %s" % [label, got.replace("\n", " / ")])
	if got != want:
		_ok = false
		print("FAIL: %s (wanted %s)" % [label, want.replace("\n", " / ")])


func _run() -> void:
	var c: Node = LLM.new()
	root.add_child(c)
	await process_frame
	print("endpoint: %s  model: %s" % [c.base_url, c.model])
	var a := await _ask(c, "Who are you waiting for out here?")
	var b := await _ask(c, "Is the fog going to lift tonight?")
	if not a[1] or not b[1]:
		print("FAIL: LLM path did not answer")
		_ok = false
	# fallback test
	var d: Node = LLM.new()
	root.add_child(d)
	await process_frame
	d.base_url = "http://127.0.0.1:9/v1"
	d._http.timeout = 3.0
	var f := await _ask(d, "Hello?")
	if f[1]:
		print("FAIL: fallback expected")
		_ok = false
	else:
		print("fallback OK")
	# reply cleaner: <think> blocks, speaker labels and quotes go; one sentence per line, at most max_lines (4)
	_check("clean_reply", LLM.clean_reply("<think>hmm</think>The Watcher: \"One. Two! Three? Four. Five.\""), "One.\nTwo!\nThree?\nFour.")
	_check("clean_reply max_lines=2", LLM.clean_reply("- One.\n- Two!\n- Three?", 2), "One.\nTwo!")
	# address: a reply that never calls the player a ghost gets one tucked into its first line
	_check("address added", d._address_ghost("The tide keeps the receipts.\nEven yours."), "The tide keeps the receipts, revenant.\nEven yours.")
	_check("address kept", d._address_ghost("Hush, little ghost. The fog listens."), "Hush, little ghost. The fog listens.")
	# lore retrieval: canon names pull their snippet
	var lore = preload("res://scripts/lore_retriever.gd").new()
	var ids: PackedStringArray = lore.last_ids("Can Salvoltar tell my fortune?")
	print("lore ids for Salvoltar question -> ", ids)
	if not "salvoltar" in " ".join(ids):
		_ok = false
		print("FAIL: lore retrieval")
	print("RESULT: %s" % ("PASS" if _ok else "FAIL"))
	quit(0 if _ok else 1)

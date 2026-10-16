extends Node
## Tiny OpenAI-compatible chat client (POST {base_url}/chat/completions).
## Works with Ollama, llama.cpp's llama-server, LM Studio, vLLM, xAI Grok, OpenAI, ...
## Settings come from npc_config.cfg (see that file for the lookup order).
## Each question is grounded with a few canon lore snippets picked by scripts/lore_retriever.gd.
##
## HOOK FOR VOICE / TTS: `reply_ready(text, from_llm)` fires exactly once per ask(), after the reply has been
## cleaned (final display text, 1-4 short lines joined by "\n"), for real LLM replies and canned fallbacks alike.
## Connect to it (main.gd already does, for the dialogue box) and send `text` to the TTS server.

signal reply_ready(text: String, from_llm: bool)

const LoreRetriever := preload("res://scripts/lore_retriever.gd")

const CANNED := [
	"The tide keeps the receipts, little ghost.\nYours is not due yet.",
	"Fog came in at four.\nIt took your question with it, drifter.",
	"I count hulls, not answers.\nAsk the gulls; they gossip, even about the dead.",
	"Return when ready.\nThe crate says so, and the crate has never lied.",
	"Some nights the sea calls collect.\nI never accept the charges. Neither should you.",
	"Stand still too long and the Bureau of Sand will bill you for it.\nEven the drowned pay in Groten here.",
]

var base_url := "http://127.0.0.1:11434/v1"
var model := "qwen2.5:1.5b"
var api_key := ""
var timeout_sec := 30.0
var max_tokens := 60
var temperature := 0.8
var history_turns := 4
var system_prompt := "You are the Watcher of Grey Harbour. Answer in one or two cryptic sentences."
var npc_name := "The Watcher"
var greeting := "..."
var config_path_used := ""
var max_lines := 4          # reply cleaner keeps at most this many lines / sentences
var lore_enabled := true
var examples: Array = []   # few-shot [visitor, watcher, visitor, watcher, ...] from [npc] examples
var ensure_address := true
const ADDRESS_WORDS := ["revenant", "ghost", "pale one", "spirit", "shade", "drifter", "fog-walker", "little one", "salt-walker"]
const ADDRESS_ADD := ["drifter", "little ghost", "fog-walker", "revenant", "little one", "salt-walker"]   # varied (CEC canon: only he sees you; not every line says revenant/ghost)
var address_every := 2      # add an address to at most every Nth reply that lacks one ([npc] address_every)
var _addr_i := 0
var lore_snippets := 3
var last_lore_ids := PackedStringArray()   # what the retriever fed the last question (for logs / tests)
var lore: RefCounted

var _history: Array = []   # [{role, content}, ...]
var _http: HTTPRequest
var _busy := false
var _pending_user := ""
var _canned_i := 0


func _ready() -> void:
	load_config()
	lore = LoreRetriever.new()
	_http = HTTPRequest.new()
	_http.timeout = timeout_sec
	_http.use_threads = false   # a busy HTTP thread steals a core from a CPU-bound local LLM
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)
	_canned_i = randi() % CANNED.size()


func load_config() -> void:
	var candidates: Array[String] = []
	if not OS.has_feature("editor") and OS.get_name() != "Web":
		candidates.append(OS.get_executable_path().get_base_dir().path_join("npc_config.cfg"))
	candidates.append("user://npc_config.cfg")
	candidates.append("res://npc_config.cfg")
	for p in candidates:
		var cf := ConfigFile.new()
		if cf.load(p) == OK:
			base_url = str(cf.get_value("llm", "base_url", base_url)).strip_edges().trim_suffix("/")
			model = str(cf.get_value("llm", "model", model))
			api_key = str(cf.get_value("llm", "api_key", api_key))
			timeout_sec = float(cf.get_value("llm", "timeout_sec", timeout_sec))
			max_tokens = int(cf.get_value("llm", "max_tokens", max_tokens))
			temperature = float(cf.get_value("llm", "temperature", temperature))
			history_turns = int(cf.get_value("llm", "history_turns", history_turns))
			max_lines = int(cf.get_value("llm", "max_lines", max_lines))
			ensure_address = bool(cf.get_value("llm", "ensure_address", ensure_address))
			address_every = int(cf.get_value("llm", "address_every", address_every))
			lore_enabled = bool(cf.get_value("lore", "enabled", lore_enabled))
			lore_snippets = int(cf.get_value("lore", "snippets", lore_snippets))
			npc_name = str(cf.get_value("npc", "name", npc_name))
			system_prompt = str(cf.get_value("npc", "system_prompt", system_prompt))
			greeting = str(cf.get_value("npc", "greeting", greeting))
			examples = cf.get_value("npc", "examples", [])
			config_path_used = p
			break
	# Optional environment overrides (handy for testing without editing files).
	if OS.get_environment("WATCHER_LLM_BASE_URL") != "":
		base_url = OS.get_environment("WATCHER_LLM_BASE_URL").trim_suffix("/")
	if OS.get_environment("WATCHER_LLM_MODEL") != "":
		model = OS.get_environment("WATCHER_LLM_MODEL")
	if OS.get_environment("WATCHER_LLM_API_KEY") != "":
		api_key = OS.get_environment("WATCHER_LLM_API_KEY")
	print("[llm] config=%s base_url=%s model=%s key=%s" % [config_path_used, base_url, model, "set" if api_key != "" else "blank"])


func is_busy() -> bool:
	return _busy


func ask(user_text: String) -> void:
	if _busy:
		return
	_busy = true
	_pending_user = user_text
	# The system prompt and few-shot examples never change, so the server can reuse its prompt cache for them;
	# the retrieved lore rides on the newest user turn instead (history keeps the plain question).
	var turn := user_text
	last_lore_ids = PackedStringArray()
	if lore_enabled and lore:
		var ctx: String = lore.context_for(user_text, lore_snippets)
		if ctx != "":
			turn = ctx + "\n\nThe revenant says: " + user_text
		last_lore_ids = lore.last_ids(user_text, lore_snippets)
	var messages: Array = [{"role": "system", "content": system_prompt}]
	for i in range(0, examples.size() - 1, 2):
		messages.append({"role": "user", "content": str(examples[i])})
		messages.append({"role": "assistant", "content": str(examples[i + 1])})
	var keep := _history.slice(max(0, _history.size() - history_turns * 2))
	messages.append_array(keep)
	messages.append({"role": "user", "content": turn})
	var body := {
		"model": model,
		"messages": messages,
		"max_tokens": max_tokens,
		"temperature": temperature,
		"stream": false,
	}
	var headers := PackedStringArray(["Content-Type: application/json"])
	if api_key != "":
		headers.append("Authorization: Bearer " + api_key)
	var err := _http.request(base_url + "/chat/completions", headers, HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		push_warning("[llm] request() failed to start: %s" % error_string(err))
		_finish(_canned(), false)


func _on_request_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
		push_warning("[llm] unreachable or error (result=%d, http=%d): %s" % [result, code, body.get_string_from_utf8().left(200)])
		_finish(_canned(), false)
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	var text := ""
	var finished := false   # true when the model stopped by itself (not cut off by max_tokens)
	if typeof(data) == TYPE_DICTIONARY and data.has("choices") and data["choices"].size() > 0:
		var msg = data["choices"][0].get("message", {})
		text = str(msg.get("content", ""))
		finished = str(data["choices"][0].get("finish_reason", "")) == "stop"
	text = clean_reply(text, max_lines, finished)
	if ensure_address and text != "":
		text = _address_ghost(text)
	if text == "":
		_finish(_canned(), false)
	else:
		_finish(text, true)


## The Watcher always speaks to the player as a ghost: if the model forgot, tuck an address into the first line.
func _address_ghost(text: String) -> String:
	var low := text.to_lower()
	for w in ADDRESS_WORDS:
		if low.contains(w):
			return text
	_addr_i += 1
	if address_every > 1 and _addr_i % address_every != 1:
		return text
	var lines := text.split("\n")
	var first: String = lines[0]
	var word: String = ADDRESS_ADD[(_addr_i / maxi(1, address_every)) % ADDRESS_ADD.size()]
	var re := RegEx.new()
	re.compile("([.!?…]+[\"'”’)]*)$")
	var m := re.search(first)
	if m:
		first = first.substr(0, m.get_start()).strip_edges().trim_suffix(",") + ", " + word + m.get_string()
	else:
		first = first.trim_suffix(",") + ", " + word
	lines[0] = first
	return "\n".join(lines)


func _finish(text: String, from_llm: bool) -> void:
	_history.append({"role": "user", "content": _pending_user})
	_history.append({"role": "assistant", "content": text})
	_busy = false
	reply_ready.emit(text, from_llm)


func _canned() -> String:
	_canned_i = (_canned_i + 1) % CANNED.size()
	return CANNED[_canned_i]


## Strip reasoning tags, speaker labels, quotes and list marks; keep at most `max_lines` whole lines/sentences
## (a fragment cut off by max_tokens is dropped). Lines are joined with "\n" so the verse keeps its shape.
static func clean_reply(t: String, max_lines := 4, keep_tail := false) -> String:
	var re := RegEx.new()
	re.compile("(?s)<think>.*?</think>")
	t = re.sub(t, "", true)
	t = t.replace("*", "").replace("\r", "").strip_edges()
	for prefix in ["The Watcher:", "Watcher:", "The Watcher of Grey Harbour:"]:
		if t.begins_with(prefix):
			t = t.substr(prefix.length()).strip_edges()
	var sent := RegEx.new()
	sent.compile("[^.!?…]+[.!?…]+[\"'”’)]*")
	var mark := RegEx.new()
	mark.compile("^(\\d+[.)]\\s*|[-•]\\s*)")
	var out := PackedStringArray()
	var raw_lines := t.split("\n", false)
	for li in raw_lines.size():
		var line := mark.sub(String(raw_lines[li]).strip_edges(), "")
		line = line.strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("“").trim_suffix("”").strip_edges()
		line = line.replace("\"", "").replace("“", "").replace("”", "").strip_edges()
		if line == "" or line.trim_prefix("-").trim_prefix("—").strip_edges() == "":
			continue
		var parts := sent.search_all(line)
		var used := 0
		for p in parts:
			out.append(p.get_string().strip_edges())
			used = p.get_end()
		var rest := line.substr(used).strip_edges()
		if rest != "":
			# unpunctuated verse line: keep it if more text follows (it is a whole line), drop it if it is the cut-off tail
			if li < raw_lines.size() - 1 or keep_tail:
				out.append(rest)
			else:
				if out.is_empty():
					out.append(rest + "…")
		if out.size() >= max_lines:
			break
	if out.size() > max_lines:
		out = out.slice(0, max_lines)
	return "\n".join(out).strip_edges()

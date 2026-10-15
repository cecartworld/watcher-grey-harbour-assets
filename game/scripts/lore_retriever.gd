extends RefCounted
## Tiny keyword retrieval over res://lore/lore_snippets.json (canon distilled from ../lore-of-grey-harbour/).
## Scores each snippet by how many of its tags appear in the visitor's line (whole words, simple plural/stem
## match, multi-word tags as phrases) and returns the best few as a short "HARBOUR LORE" block for the
## system prompt. No embeddings, no extra model: it runs in microseconds, on desktop and web alike.

const PATH := "res://lore/lore_snippets.json"
const STOP := ["the", "a", "an", "is", "are", "of", "to", "and", "or", "in", "on", "at", "do", "does", "what", "who",
	"how", "why", "your", "you", "i", "me", "my", "it", "this", "that", "be", "for", "with", "can", "will", "there"]

var snippets: Array = []
var fallback_ids: Array = []
var _by_id := {}
var _fallback_i := 0


func _init() -> void:
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		push_warning("[lore] %s not found" % PATH)
		return
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("[lore] could not parse %s" % PATH)
		return
	snippets = data.get("snippets", [])
	fallback_ids = data.get("fallback_ids", [])
	for s in snippets:
		_by_id[s["id"]] = s
	_fallback_i = randi() % max(1, fallback_ids.size())


static func _words(text: String) -> PackedStringArray:
	var re := RegEx.new()
	re.compile("[a-z0-9'\\-]+")
	var out := PackedStringArray()
	for m in re.search_all(text.to_lower()):
		out.append(m.get_string().trim_suffix("'s"))
	return out


static func _stem(w: String) -> String:
	for suf in ["ing", "ed", "es", "s"]:
		if w.length() > suf.length() + 3 and w.ends_with(suf):
			return w.substr(0, w.length() - suf.length())
	return w


## Returns [{id, text, score}, ...] best first (at most k, only score > 0).
func retrieve(question: String, k := 3) -> Array:
	var words := _words(question)
	var stems := {}
	for w in words:
		stems[_stem(w)] = true
		stems[w] = true
	var low := " " + " ".join(words) + " "
	var scored: Array = []
	for s in snippets:
		var score := 0.0
		for tag in s.get("tags", []):
			var t := String(tag).to_lower()
			if t.contains(" "):
				if low.contains(" " + t + " "):
					score += 2.0
			elif stems.has(t) or stems.has(_stem(t)):
				score += 0.4 if STOP.has(t) else 1.0
		if score >= 1.0:
			scored.append({"id": s["id"], "text": s["text"], "score": score})
	scored.sort_custom(func(a, b): return a["score"] > b["score"])
	return scored.slice(0, k)


## The block appended to the system prompt. Falls back to one rotating core image so he always has something canon to lean on.
func context_for(question: String, k := 3) -> String:
	var hits := retrieve(question, k)
	if hits.is_empty() and not fallback_ids.is_empty():
		_fallback_i = (_fallback_i + 1) % fallback_ids.size()
		var s = _by_id.get(fallback_ids[_fallback_i])
		if s:
			hits = [{"id": s["id"], "text": s["text"], "score": 0.0}]
	if hits.is_empty():
		return ""
	var lines := PackedStringArray()
	for h in hits:
		lines.append("- " + String(h["text"]))
	return "HARBOUR LORE (true facts you know; use at most one or two, only if they fit, and keep names exactly as written):\n" + "\n".join(lines)


func last_ids(question: String, k := 3) -> PackedStringArray:
	var out := PackedStringArray()
	for h in retrieve(question, k):
		out.append(h["id"])
	return out

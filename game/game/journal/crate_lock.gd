class_name GHCrateLock
extends RefCounted
## P2.16 PSY-CORP crate combination lock. Accepts the code ONLY once the "crate_code" journal entry exists
## (the Revenant read it through the Watcher's lenses, P1.07). Pure logic; the hotspot calls try_code().
const ENTRY := "crate_code"
var opened := false

func try_code(code: String) -> Dictionary:
	if opened: return {"ok": true, "line": "It's already open. The jars glow at me reproachfully."}
	if not GHJournal.has_entry(ENTRY):
		return {"ok": false, "line": "Four dials. I'd only be guessing - and PSY-CORP doesn't reward guessing."}
	var want := String(GHJournal.def(ENTRY).code).replace("-", "")
	if code.replace("-", "").strip_edges() != want:
		return {"ok": false, "line": "Not that. The journal says otherwise, and the journal is rarely wrong."}
	opened = true
	return {"ok": true, "line": "Click. Click. Click... click. Three jars, glowing a green nobody should drink.", "gives": ["neon_jar", "neon_jar", "neon_jar"]}

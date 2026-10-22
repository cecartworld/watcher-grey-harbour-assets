extends Node
## Autoload LibraryState (CEC 22 Oct, P2.80-P2.82): the Octopus Librarian's lending + the late chain.
## Fields asked for: borrowed_book, days_late, stamp_library, stamp_bureau, Groten. All live in
## Globals.watcher_flags["library"] (saved by Popochiu); this node is the API. Static helpers work without the autoload
## (headless harness) through a fallback dictionary.
## Rules: one book at a time; due LOAN_DAYS after borrowing; 1 Groten per day late, capped at FINE_CAP; a Bureau-Crab
## collects the fine and hands over the late notice; the Librarian takes the book and stamps it (Library); Bureau
## reception charges BUREAU_FEE and stamps it (Bureau) -> case closed, next borrow. Never unpayable / no soft-lock:
## the most a case can cost is FINE_CAP + BUREAU_FEE (7), and the Librarian pays 1 Groten a day for shelving returns
## (repeatable daily), so any shortfall clears with time. A book is never destroyed and the Library never closes.

const LOAN_DAYS := 2
const FINE_PER_DAY := 1
const FINE_CAP := 5
const BUREAU_FEE := 2
const SHELVING_PAY := 1
const BOOKS := "res://game/library/books.json"

static var _fallback := {}
static var store_override = null

static func S() -> Dictionary:
	var root: Dictionary
	if store_override is Dictionary: root = store_override
	else:
		var ml := Engine.get_main_loop()
		var g: Node = ml.root.get_node_or_null("Globals") if ml is SceneTree else null
		root = g.watcher_flags if g and g.get("watcher_flags") is Dictionary else _fallback
	if not root.has("library"):
		root["library"] = {"day": 1, "borrowed_book": "", "borrowed_day": 0, "due_day": 0, "stamp_library": false,
			"stamp_bureau": false, "groten": 0, "fine_paid": 0, "notice_held": false, "case_open": false, "returned": [],
			"shelved_day": 0, "late_chain_complete": false}
	return root["library"]
static func flags() -> Dictionary:
	if store_override is Dictionary: return store_override
	var ml := Engine.get_main_loop()
	var g: Node = ml.root.get_node_or_null("Globals") if ml is SceneTree else null
	return g.watcher_flags if g and g.get("watcher_flags") is Dictionary else _fallback

# the requested fields, as properties
var borrowed_book: String: get = _bb
var days_late: int: get = _dl
var stamp_library: bool: get = _sl
var stamp_bureau: bool: get = _sb
var Groten: int: get = _gr, set = _set_gr
func _bb() -> String: return String(S().borrowed_book)
func _dl() -> int: return late_days()
func _sl() -> bool: return bool(S().stamp_library)
func _sb() -> bool: return bool(S().stamp_bureau)
func _gr() -> int: return int(S().groten)
func _set_gr(v: int) -> void: S().groten = maxi(0, v)

static func books() -> Array: return (JSON.parse_string(FileAccess.get_file_as_string(BOOKS)) as Dictionary).books
static func sightings() -> Array: return (JSON.parse_string(FileAccess.get_file_as_string(BOOKS)) as Dictionary).sightings
static func book(id: String) -> Dictionary:
	for b in books(): if b.id == id: return b
	return {}

static func day() -> int: return int(S().day)
static func advance_day(n := 1) -> void: S().day = day() + n
static func groten() -> int: return int(S().groten)
static func add_groten(n: int) -> void: S().groten = groten() + n
static func late_days() -> int:
	var s := S()
	if String(s.borrowed_book) == "": return 0
	return maxi(0, day() - int(s.due_day))
static func fine_due() -> int: return mini(late_days() * FINE_PER_DAY, FINE_CAP)
static func days_kept() -> int:
	return 0 if String(S().borrowed_book) == "" else day() - int(S().borrowed_day)

## Can a new book be lent? One at a time, and any late case closed.
static func can_borrow() -> bool: return String(S().borrowed_book) == "" and not bool(S().case_open)
static func next_book() -> String:
	for b in books(): if not (b.id in S().returned): return b.id
	return ""

static func borrow(id := "") -> String:
	if not can_borrow(): return ""
	if id == "": id = next_book()
	if id == "": return ""
	var s := S()
	s.borrowed_book = id; s.borrowed_day = day(); s.due_day = day() + LOAN_DAYS
	s.stamp_library = false; s.stamp_bureau = false; s.notice_held = false; s.fine_paid = 0
	flags()["library_borrowing"] = true
	return id

## The Bureau-Crab collector: when late, takes the (capped) fine and hands over the late notice. {ok, line}
static func collect_fine() -> Dictionary:
	var s := S()
	if late_days() <= 0 or bool(s.notice_held): return {"ok": false, "line": ""}
	var f := fine_due()
	if groten() < f: return {"ok": false, "short": f - groten(), "line": "Fee is fee. %d Groten, sir; you have %d. The Librarian pays for shelving, they say." % [f, groten()]}
	s.groten = groten() - f; s.fine_paid = f; s.notice_held = true; s.case_open = true
	if late_days() >= 3: flags()["very_late_" + String(s.borrowed_book)] = true
	return {"ok": true, "line": "%d day%s late: %d Groten. Here is your notice. Two stamps, mind." % [late_days(), "" if late_days() == 1 else "s", f]}

## Return to the Librarian. On time: case closed. Late: needs the notice (fine paid); she takes the book + stamps it.
static func return_book() -> Dictionary:
	var s := S()
	var id := String(s.borrowed_book)
	if id == "": return {"ok": false, "line": "You've nothing of mine out, dear."}
	if late_days() > 0 and not bool(s.notice_held): return {"ok": false, "late": true, "line": "This is late, dear. The Bureau will want its word first. They always do."}
	var late := late_days() > 0
	s.returned.append(id); s.borrowed_book = ""
	if late:
		s.stamp_library = true
		return {"ok": true, "stamped": true, "line": "Thump. That's mine stamped. Now the Bureau's, at reception. Two stamps and you're free."}
	return {"ok": true, "line": "On time! How rare. How lovely. Pick another, one at a time."}

## Bureau reception: second stamp for BUREAU_FEE; closes the case.
static func bureau_stamp() -> Dictionary:
	var s := S()
	if not bool(s.stamp_library) or bool(s.stamp_bureau): return {"ok": false, "line": "No notice for us to stamp. Next."}
	if groten() < BUREAU_FEE: return {"ok": false, "short": BUREAU_FEE - groten(), "line": "Processing fee, %d Groten. Fee is fee. Come back when your pockets have opinions." % BUREAU_FEE}
	s.groten = groten() - BUREAU_FEE; s.stamp_bureau = true; s.case_open = false; s.notice_held = false; s.late_chain_complete = true
	flags()["late_chain_complete"] = true
	return {"ok": true, "line": "Thump. Two stamps. The case is closed, and so is my window, for lunch."}

## Guaranteed Groten: the Librarian pays for shelving returns, once a day.
static func shelve() -> Dictionary:
	var s := S()
	if int(s.shelved_day) == day(): return {"ok": false, "line": "\"That's today's shelving done, dear. Come back tomorrow.\""}
	s.shelved_day = day(); add_groten(SHELVING_PAY)
	return {"ok": true, "line": "I shelve the returns, dripping, spine-out. The Librarian slides over 1 Groten."}

## Worst case cost of one late book: always within reach of the daily shelving pay.
static func max_case_cost() -> int: return FINE_CAP + BUREAU_FEE

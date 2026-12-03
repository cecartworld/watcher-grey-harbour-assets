class_name GHRestSpot
extends RefCounted
## S2. Rest-spot "Sit and wait", the old Anchor verb. Offered only when a milestone is actually waiting.
## P1.04's beach bench is wired. The other spots are hooks: register_waiter(id, pending, on_use).

const HOVER := "Sit and wait"
const NOTHING := "The tide went out and came back. It forgot why, too."
const SIT_HIGH := "I sit. The tide climbs the under-pier steps, and they become a door."
const SPOTS := {
	"beach_bench": "P1.04",
	"tavern_hearth": "P2.12",
	"pier3_end": "P2.20",
	"pier4_end": "P2.20",
	"lookout_bench": "P2.36",
	"lief_rail": "P2.77",
	"lighthouse_beach": "P3.08",
	"p3_15": "P3.15",
}
static var _pending := {}
static var _on_use := {}

static func puzzle_for(id: String) -> String:
	return String(SPOTS.get(id, ""))

static func register_waiter(id: String, pending: Callable, on_use: Callable) -> void:
	_pending[id] = pending
	_on_use[id] = on_use

static func offered(id: String) -> bool:
	if id in ["beach_bench", "lighthouse_beach", "act3_wait", "p3_15"] and _act3_wait():
		return true
	if id == "tavern_hearth":
		return GHAct2Chain.enabled() and GHAct2Chain.night_pending()
	if not GHAct1Chain.enabled():
		return false
	if id == "beach_bench":
		return GHTideClock.reached("F_LENSES") and not GHTideClock.reached("T_DAY1_HIGH")
	if _pending.has(id) and _pending[id] is Callable and (_pending[id] as Callable).is_valid():
		return bool((_pending[id] as Callable).call())
	return false

static func use(id: String) -> Array:
	if not offered(id):
		return [NOTHING]
	if id in ["beach_bench", "lighthouse_beach", "act3_wait", "p3_15"] and _act3_wait():
		load("res://game/act1/act3_chain.gd").sit_and_wait()
		return [HOVER]
	if id == "tavern_hearth":
		return GHAct2Chain.sit_night()
	if id == "beach_bench":
		GHTideClock.fire("T_DAY1_HIGH")
		return [SIT_HIGH]
	if _on_use.has(id) and _on_use[id] is Callable and (_on_use[id] as Callable).is_valid():
		var lines = (_on_use[id] as Callable).call()
		return lines if lines is Array else [String(lines)]
	return [NOTHING]

static func _act3_wait() -> bool:
	if GHAreaGate.story_act() < 3:
		return false
	return bool(load("res://game/act1/act3_chain.gd").call("wait_ready"))

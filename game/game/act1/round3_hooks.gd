class_name GHRound3Hooks
extends RefCounted
## Round 3 cast hooks. Flags only. No meshes, no placements, no proposed names.
## Off: GH_ROUND3_HOOKS=0.

const SURFERS := ["surfer_1", "surfer_2", "surfer_3", "surfer_4"]
## The one-band-or-two question is open. This id is a placeholder, not a name.
const BAND_ID := "band_placeholder"
const PAIL_ID := "pier3_bench_pail"
const KIN_CAP := 5

static func enabled() -> bool:
	return OS.get_environment("GH_ROUND3_HOOKS") != "0"

static func _off() -> Dictionary:
	return {"ok": false, "disabled": true, "lines": []}

# --- surfers ---
static func meet_surfers() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("met_surfers")
	GHTideClock.set_flag("surfers_see_revenant")
	return {"ok": true, "ids": SURFERS, "lines": ["Four of them see me. No names are offered."]}

static func wanderer_nears() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("surfers_swimming")
	return {"ok": true, "lines": ["A wanderer comes near. The four bolt for the dark water."]}

static func wanderer_leaves() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.S().flags.erase("surfers_swimming")
	return {"ok": true, "lines": ["The water is empty of strangers. They can come back."]}

static func lend_pan() -> Dictionary:
	if not enabled():
		return _off()
	if GHTideClock.reached("surfers_swimming"):
		return {"ok": false, "lines": ["They're in the water. The pan can wait, and it stays here."]}
	if not GHTideClock.reached("met_surfers"):
		return {"ok": false, "lines": ["Nobody is here to lend a pan."]}
	GHTideClock.set_flag("I.frying_pan")
	return {"ok": true, "lines": ["They lend the frying pan. It comes back when I'm done."]}

static func return_pan() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.has_item("I.frying_pan"):
		return {"ok": true, "already": true, "lines": ["The pan isn't with me."]}
	GHTideClock.S().flags.erase("I.frying_pan")
	return {"ok": true, "lines": ["The pan goes back. Nothing is lost."]}

static func cook_nuggets() -> Dictionary:
	if not enabled():
		return _off()
	if GHTideClock.reached("surfers_swimming"):
		return {"ok": false, "lines": ["The fire is empty. They're swimming. The tin stays."]}
	if not GHTideClock.reached("met_surfers") or not GHTideClock.has_item("I.frying_pan"):
		return {"ok": false, "lines": ["I need them, and the pan they lend. The tin stays."]}
	if not GHTideClock.has_item("I.meat_nuggets"):
		return {"ok": false, "lines": ["Nothing to cook. The pan is still borrowed."]}
	GHTideClock.set_flag("I.cooked_nuggets")
	return {"ok": true, "lines": ["The nuggets cook. The tin is still in the pocket for anything else that wants it."]}

static func feed_walrus() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.has_item("I.cooked_nuggets"):
		return {"ok": false, "lines": ["He won't take a raw tin. Cook first. Nothing is spent."]}
	GHTideClock.set_flag("walrus_fed")
	GHTideClock.set_flag("I.walrus_whistle")
	return {"ok": true, "lines": ["He eats, and a brass whistle stays caught on a tusk. The cooked box can still be shared."]}

static func share_leftovers() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("walrus_fed") or not GHTideClock.has_item("I.cooked_nuggets"):
		return {"ok": false, "lines": ["Nothing spare to share yet."]}
	GHTideClock.set_flag("surfers_owe")
	return {"ok": true, "lines": ["They take the spare. They owe one help a night."]}

static func surfers_help() -> Dictionary:
	if not enabled():
		return _off()
	if GHTideClock.reached("surfers_swimming"):
		return {"ok": false, "lines": ["They're offshore. The favour waits."]}
	if not GHTideClock.reached("surfers_owe"):
		return {"ok": false, "lines": ["They don't owe me yet."]}
	var night := int(GHTideClock.S().night_n)
	if int(GHTideClock.S().get("surfers_help_night", -1)) == night:
		return {"ok": false, "already": true, "lines": ["They already helped tonight. Tomorrow is another help."]}
	GHTideClock.S()["surfers_help_night"] = night
	return {"ok": true, "lines": ["One help, for this night only."]}

# --- the coach players; no troupe name ---
static func band_id() -> String:
	return BAND_ID

static func see_coach() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("coach_seen")
	return {"ok": true, "band_id": BAND_ID, "lines": ["A coach in the dunes. The players inside are not named here."]}

static func hear_tune() -> Dictionary:
	if not enabled():
		return _off()
	var id := "tune_%d" % GHTideClock.day()
	GHTideClock.set_flag("tune_" + id)
	GHTideClock.S()["tune_today"] = id
	return {"ok": true, "tune": id, "lines": ["A new tune for this day."]}

static func reveal_soundtrack() -> Dictionary:
	if not enabled():
		return _off()
	if String(GHTideClock.S().get("tune_today", "")) == "":
		return {"ok": false, "lines": ["I haven't heard them play yet."]}
	GHTideClock.set_flag("troupe_soundtrack_reveal")
	return {"ok": true, "band_id": BAND_ID, "lines": ["The tune was theirs all along. The credit stays a placeholder."]}

const VORTICES := {
	"juniper_hollow": "vortex_1_found",
	"weeping_cleft": "vortex_2_found",
	"keepers_ledge": "vortex_3_found",
}

## P2.145–147. Any one grants P2.148. There is no vortex under Pier 2.
static func vortex_found(id: String) -> Dictionary:
	if not enabled():
		return _off()
	if not VORTICES.has(id):
		return {"ok": false, "lines": ["That place has no vortex."]}
	var first := not GHTideClock.reached("F_SPIRIT_SIGHT")
	GHTideClock.set_flag(String(VORTICES[id]))
	if first:
		grant_spirit_sight()
	return {"ok": true, "first": first, "id": id, "lines": ["A vortex. The sight comes with the first one."]}

static func grant_spirit_sight() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("F_SPIRIT_SIGHT")
	return {"ok": true, "lines": ["The edges of things go grey."]}

## P2.177. Enricher. The tour and the keys do not call this.
static func talk_bones() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("F_SPIRIT_SIGHT"):
		return {"ok": false, "lines": ["The saw is quiet. He isn't there for me to see."]}
	GHTideClock.set_flag("bones_seen")
	return {"ok": true, "enricher": true, "lines": ["He keeps the beat. The rest of that story is not told here."]}

## P3.09. Enricher. Not a vortex, and not under Pier 2. Nothing required waits on it.
static func hold_p309() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("F_SPIRIT_SIGHT"):
		return {"ok": false, "enricher": true, "lines": ["The hold waits for the sight. The way through does not."]}
	GHTideClock.set_flag("p309_held")
	return {"ok": true, "enricher": true, "lines": ["The sight holds it. The main path does not wait here."]}

# --- crows ---
static func grant_birdseed() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("I.birdseed")
	return {"ok": true, "lines": ["A sack of seed. It isn't used up by one feeding."]}

static func feed_crow(place: String) -> Dictionary:
	if not enabled():
		return _off()
	if place == "":
		return {"ok": false, "lines": ["No crow in sight."]}
	if not GHTideClock.has_item("I.birdseed"):
		return {"ok": false, "lines": ["Nothing to feed them. The seed hook is still open."]}
	var n := int(GHTideClock.S().get("crow_feeds", 0)) + 1
	GHTideClock.S()["crow_feeds"] = n
	GHTideClock.set_flag("crow_fed_" + place)
	GHTideClock.set_flag("crows_taught")
	_lift_kin()
	return {"ok": true, "place": place, "feeds": n, "density": density_at(place), "lines": ["The crow takes the seed. Others may follow."]}

static func _lift_kin() -> void:
	var d := GHTideClock.day()
	if int(GHTideClock.S().get("kin_day", -1)) == d:
		return
	GHTideClock.S()["kin_day"] = d
	var k := mini(int(GHTideClock.S().get("corvid_kin", 0)) + 1, KIN_CAP)
	GHTideClock.S()["corvid_kin"] = k

## Spawn-count hook. A placed crow uses this. No mesh is spawned here.
static func density_at(_place: String) -> int:
	return int(GHTideClock.S().get("corvid_kin", 0))

# --- humanfish, the existing pail, no geometry ---
static func humanfish_pail() -> String:
	return PAIL_ID

static func prepare_feeding() -> Dictionary:
	if not enabled():
		return _off()
	GHTideClock.set_flag("humanfish_food_ready")
	return {"ok": true, "lines": ["A prepared plate. The pail is the one beside the Pier 3 bench."]}

static func feed_humanfish() -> Dictionary:
	if not enabled():
		return _off()
	if not GHTideClock.reached("humanfish_food_ready"):
		return {"ok": false, "lines": ["They won't take a raw offering. Prepare one. Nothing is lost."]}
	GHTideClock.S().flags.erase("humanfish_food_ready")
	var step := int(GHTideClock.S().get("humanfish_feedings", 0)) + 1
	GHTideClock.S()["humanfish_feedings"] = step
	GHTideClock.set_flag("p2_140_at_pier3_pail")
	GHTideClock.set_flag("humanfish_fed_%d" % step)
	return {"ok": true, "step": step, "pail": PAIL_ID, "lines": ["Feeding %d, at the Pier 3 pail." % step]}

# --- voices, no bodies ---
static func kitchen_voice() -> Dictionary:
	if not enabled():
		return _off()
	return {"ok": true, "body": false, "id": "andria", "lines": ["Andria, from behind the kitchen door. Nobody steps out."]}

static func voice_only(id: String) -> Dictionary:
	if not enabled():
		return _off()
	if id != "moon" and id != "woods":
		return {"ok": false, "body": false, "lines": ["That voice isn't hooked."]}
	return {"ok": true, "body": false, "id": id, "lines": ["A voice, and no one standing there."]}

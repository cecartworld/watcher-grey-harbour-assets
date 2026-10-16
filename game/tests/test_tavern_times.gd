extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_tavern_times.gd
## Loads the canon interiors the Tavern/Times rooms view, checks stairs open, stranger spot on the 3rd tread,
## patrons, LATEST EDITION headline following flags, Popochiu room registration and scripts.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m); if not c: fails += 1

func _init() -> void: _run.call_deferred()

func _run() -> void:
	var cfg := ConfigFile.new(); cfg.load("res://game/popochiu_data.cfg")
	for r in ["Tavern", "Times"]:
		ok(cfg.has_section_key("rooms", r) and ResourceLoader.exists(cfg.get_value("rooms", r)), "room %s registered" % r)
		ok(load("res://game/rooms/%s/room_%s.tscn" % [r.to_lower(), r.to_lower()]) != null, "room %s scene loads" % r)
	ok("Tavern" in str(load("res://rooms/demo/fast_travel.gd").DESTINATIONS) and "Times" in str(load("res://rooms/demo/fast_travel.gd").DESTINATIONS), "Map lists Tavern + Times")
	var tav: Node3D = load("res://scenes/int_tavern.tscn").instantiate()
	root.add_child(tav)
	for i in 10: await process_frame
	ok(tav.stairs_open, "tavern stairs open")
	var s: Array = tav.STRANGER_SPOT["godot"]
	ok(s[1] > 0.4 and s[1] < 0.9 and s[0] > 3.97 and s[0] < 4.9, "stranger spot on the 3rd tread inside the stair run %s" % [s])
	ok(tav.patrons_present().size() >= 5, "patrons present %s" % [tav.patrons_present()])
	var vic: Node3D = GHTavernDressing.apply(tav)
	var pres: Array = tav.patrons_present()
	ok(pres.size() == 6 and pres.has("Peg") and not pres.has("DozyDan"), "exactly 5 patrons + bartender Peg: %s" % [pres])
	var vp: Vector3 = vic.position
	ok(vic.get_parent() == tav and tav.has_node("RecordStack"), "Victrola + record stack in the room")
	ok(vp.x < 3.0 and vp.x > -4.9 and vp.z < 41.9, "Victrola inside the room, clear of the stairs (x %.2f)" % vp.x)
	var sp: Array = tav.STRANGER_SPOT["godot"]
	ok(Vector2(vp.x - sp[0], vp.z - sp[2]).length() > 3.0, "stranger spot clear")
	tav.queue_free()
	var tim: Node3D = load("res://scenes/int_times.tscn").instantiate()
	var holder := Holder.new(); root.add_child(holder)
	var store := FlagStore.new(); holder.add_child(store)
	holder.dialogue = store
	holder.add_child(tim)
	for i in 10: await process_frame
	tim.refresh_headline(); ok(tim.headline_id == "whale", "default headline whale: %s" % tim.headline_text())
	store.flags["meat_clown_flyer_found"] = true; tim.refresh_headline()
	ok(tim.headline_id == "meat_clown_flyer", "flyer flag -> %s" % tim.headline_text())
	store.flags["meat_clown_event_active"] = true; tim.refresh_headline()
	ok(tim.headline_id == "meat_clown_event", "MEAT Clown event -> %s" % tim.headline_text())
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)

class FlagStore extends Node:
	var flags := {}

class Holder extends Node3D:
	var dialogue: Node

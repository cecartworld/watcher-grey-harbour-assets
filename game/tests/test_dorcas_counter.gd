extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_dorcas_counter.gd
## P2.240 + P2.51 + P2.274 full flow: Groten -> tokens -> play -> tickets -> Dorcas redeems the mask (22) ->
## give it to Mordecai -> journal rummage_ship. Plus the counter's placement in the middle of the Arcade.
const LS := preload("res://game/library/library_state.gd")
const D := preload("res://game/layout/dorcas_counter.gd")
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func cfg_has(n: String) -> bool:
	var c := ConfigFile.new(); c.load("res://game/popochiu_data.cfg")
	return c.has_section_key("inventory_items", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	LS.store_override = {}; GHJournal.store_override = {"entries": [], "hints": {}}
	LS.S()
	ok(D.SHELF.any(func(p): return p.id == "prize_mask" and p.price == 22 and p.item == "PrizeMask"), "shelf: paper Salvoltar mask 22 (P2.240)")
	ok(not D.play("pinball").ok, "no tokens: can't play")
	ok(not D.exchange().ok, "no Groten: exchange refuses")
	LS.add_groten(2)
	ok(D.exchange().ok and D.tokens() == 4 and LS.groten() == 1, "1 Groten -> 4 tokens (P2.51)")
	var r: Dictionary = await D.redeem_mask(null)
	ok(not r.ok and not D.has_mask(), "0 tickets: Dorcas won't sell the mask")
	D.play("skee_ball"); D.play("pinball"); D.play("pinball")
	ok(D.tickets() == 22 and D.tokens() == 1, "3 plays -> 22 tickets, 1 token left (%d)" % D.tickets())
	ok(D.PAYOUT.skee_ball <= 10 and D.PAYOUT.pinball <= 15, "payouts inside P2.51 ranges")
	r = await D.redeem_mask(null)
	ok(r.ok and D.tickets() == 0 and D.has_mask(), "redeem 22 tickets -> I.prize_mask")
	r = await D.redeem_mask(null)
	ok(not r.ok, "only one mask")
	var m := GHMordecaiMask.respond(D.has_mask())
	ok(m.gives, "Mordecai takes the mask")
	ok(await GHMordecaiMask.give(null, false) and GHJournal.has_entry("rummage_ship"), "journal rummage_ship (P2.52 early)")
	ok(not D.has_mask(), "mask gone after the give")
	# placement: middle of the room, clear of aisle/queue, Salvoltar, Mordecai, pinballs, east wall
	var c := D.CENTER; var x0 := c.x - D.SIZE.x / 2; var x1 := D.SHELF_AT.x + 0.15
	ok(abs(c.z - 30.8) < 7.4 / 6.0 and x0 > -14.6 and x1 < -11.0, "counter in the middle third of the room, east of the queue ropes (x %.2f..%.2f)" % [x0, x1])
	ok(c.z + D.SIZE.z / 2 < 33.4 - 0.6 and c.z - D.SIZE.z / 2 > 29.3 + 0.4, "clear of Mordecai (z 33.4) and the pinballs (z 29.3)")
	var room := Node3D.new(); root.add_child(room)
	var built := D.attach(room)
	ok(built.get_node_or_null("Counter_Body") != null and built.get_node_or_null("DorcasCounter_Col") != null, "geometry + collider built")
	ok(built.get_node_or_null("Prize_SalvoltarMask") != null, "Arthur's mask GLB on the shelf")
	var src := FileAccess.get_file_as_string("res://game/rooms/arcade/room_arcade.gd")
	ok(src.contains("GHDorcasCounter.attach(interior)") and src.contains("\"Dorcas Pica\"") and src.contains("D.redeem(id, I)") and src.contains("D.choose("), "Arcade room wires the counter")
	for id in ["rubber_squid", "jelly_joy_bag", "souvenir_shell", "clown_whistle", "kazoo", "tide_pouch"]:
		ok(built.get_node_or_null("Prize_" + id) != null and built.get_node_or_null("Price_" + id) != null, "shelf shows " + id)
	room.queue_free()
	# CEC 2026-11-01: six more prizes, redeemable
	var want := {"kazoo": 15, "jelly_joy_bag": 6, "rubber_squid": 5, "clown_whistle": 10, "tide_pouch": 30, "souvenir_shell": 9}
	for id in want:
		var p := D.prize(id)
		ok(p.get("price", -1) == want[id] and String(p.get("item", "")) != "" and cfg_has(String(p.item)), "%s %d tickets, item %s registered" % [id, want[id], p.get("item", "?")])
	ok(not (await D.redeem("kazoo", null)).ok, "kazoo refused at 0 tickets")
	D.S().tickets = 81   # 15+6+5+10+30+9 = 75, +6 for a second Jelly Joy bag
	for id in want: ok((await D.redeem(id, null)).ok, "redeemed " + id)
	ok(D.jelly_joys() == 3, "Jelly Joy bag gives 3 I.jelly_joy")
	ok(D.has_tide_pouch(), "tide-proof pouch flag set")
	ok(not (await D.redeem("kazoo", null)).ok, "only one kazoo")
	ok((await D.redeem("jelly_joy_bag", null)).ok and D.jelly_joys() == 6 and D.tickets() == 0, "Jelly Joys restock (second bag)")
	ok(not D.stocked().any(func(p): return p.id == "kazoo"), "sold prizes leave the menu")
	ok(not (await D.redeem("locket", null)).ok, "locket still on order")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)

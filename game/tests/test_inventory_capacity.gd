extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_inventory_capacity.gd
## 22 Oct: every inventory item a player can hold at once fits the 9-verb inventory grid (the stock grid only ever
## found one free slot; the late notice "had no empty slot"). Books are one at a time, but all 8 item types are
## pushed at once here (more than can really be held) and each must land in its own slot.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var cfg := ConfigFile.new(); cfg.load("res://game/popochiu_data.cfg")
	var names := cfg.get_section_keys("inventory_items")
	ok(names.size() >= 8 and "LateNotice" in names and "LiquidLief" in names and "BookB1" in names, "%d item types registered (%s)" % [names.size(), ", ".join(names)])
	var held_at_once := 0
	for n in names: if not (n in ["BookB2", "BookB3"]): held_at_once += 1   # one library book at a time
	var grid = load("res://game/gui/components/9_verb_inventory_grid_high_res/9_verb_inventory_grid_high_res.tscn").instantiate()
	root.add_child(grid)
	for i in 3: await process_frame
	ok(grid.number_of_slots >= held_at_once and grid.number_of_slots >= grid.MIN_SLOTS, "%d slots >= %d items held at once" % [grid.number_of_slots, held_at_once])
	var placed := 0
	for n in names:
		var res: Resource = load(String(cfg.get_value("inventory_items", n)))
		var item = (load(String(res.get("scene"))) as PackedScene).instantiate()
		await grid.show_item(item)
		if item.get_parent() and item.get_parent().get_parent() == grid.box: placed += 1
		else: print("  not placed: ", n)
	ok(placed == names.size(), "all %d item types placed in their own slot (%d)" % [names.size(), placed])
	var free := 0
	for s in grid.box.get_children():
		var used := false
		for c in s.get_children(): if c is PopochiuInventoryItem: used = true
		if not used: free += 1
	ok(free == grid.number_of_slots - names.size(), "%d slots still free" % free)
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)

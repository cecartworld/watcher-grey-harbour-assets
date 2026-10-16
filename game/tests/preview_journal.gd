extends SceneTree
## xvfb: godot --path game -s res://tests/preview_journal.gd -- OUT.png
func _init() -> void: _run.call_deferred()
func _run() -> void:
	root.size = Vector2i(1280, 720)
	GHJournal.store_override = {"entries": [], "hints": {}}
	for e in ["lens:blimp_window", "lens:lighthouse_night", "sirena:1", "sirena:2", "sirena:3", "overheard:BureauCrab", "overheard:OctopusLibrarian"]:
		GHJournal.trigger(e, false)
	var cl := CanvasLayer.new(); cl.layer = 80; root.add_child(cl); cl.add_child(GHJournalPage.new())
	GHJournal.write_in(GHJournal.def("crate_code"))
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	quit()

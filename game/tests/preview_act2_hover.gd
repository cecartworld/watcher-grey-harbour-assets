extends SceneTree
## xvfb: godot --path game -s res://tests/preview_act2_hover.gd -- /opt/cursor/artifacts/act2_hover_labels.png
func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(1280, 720)
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.15, 0.13)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	var revenant = load("res://game/gui/components/hover_text/hover_text.tscn").instantiate()
	var watcher = load("res://game/gui/components/hover_text/hover_text.tscn").instantiate()
	root.add_child(revenant)
	root.add_child(watcher)
	for i in 3:
		await process_frame
	_place(revenant, GHAct2Chain.action_label("talk", "the clerk", false), Vector2(80, 80))
	_place(watcher, GHAct2Chain.action_label("talk", "the clerk", true), Vector2(80, 180))
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var out := "/opt/cursor/artifacts/act2_hover_labels.png"
	if OS.get_cmdline_user_args().size() > 0:
		out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	root.get_texture().get_image().save_png(out)
	print("saved ", out)
	quit()

func _place(hover: Control, text: String, at: Vector2) -> void:
	hover._show_text(text)
	var label: Control = hover.get_node("RichTextLabel")
	label.position = at
	label.size = Vector2(640, 64)

extends SceneTree
## xvfb: godot --path game -s res://tests/preview_act1_hover.gd -- /opt/cursor/artifacts/sit_and_wait_hover.png
## The real hover widget plus the Form 8 stub card.
func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(1280, 720)
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.15, 0.13)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	var hover = load("res://game/gui/components/hover_text/hover_text.tscn").instantiate()
	root.add_child(hover)
	for i in 3:
		await process_frame
	hover._show_text("Sit and wait")
	var label: Control = hover.get_node("RichTextLabel")
	label.position = Vector2(80, 48)
	label.size = Vector2(520, 64)
	var card := GHAct1Chain.make_card()
	card.position = Vector2(80, 220)
	root.add_child(card)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var out := "/opt/cursor/artifacts/sit_and_wait_hover.png"
	if OS.get_cmdline_user_args().size() > 0:
		out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	root.get_texture().get_image().save_png(out)
	print("saved ", out)
	quit()

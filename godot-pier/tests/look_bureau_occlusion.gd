extends SceneTree
## v6 look-dev check (needs a real renderer, not --headless): with the peek CLOSED, are the crab clerks hidden by the
## castle walls except through the windows and the front door? Two SubViewports share the game world and render the
## same frame from the same camera, one with the crabs (render layer 20) and one without; the differing pixels are
## exactly where a crab is visible. Views: 16 azimuths x 3 heights x 3 distances around the castle, the player parked
## far away so the peek stays shut. Writes OUT/occ_<az>_<h>_<r>.png (crab pixels in magenta) and a summary.
##   xvfb-run -a godot --path . --rendering-driver opengl3 -s res://tests/look_bureau_occlusion.gd -- --out=DIR [--peek]

const CRAB_LAYER := 1 << 19
var out := "/tmp/bureau_occ"
var main: Node


func _initialize() -> void:
	_run.call_deferred()


func _sv(mask: int) -> Array:
	var sv := SubViewport.new()
	sv.size = Vector2i(480, 270)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.msaa_3d = Viewport.MSAA_DISABLED
	root.add_child(sv)
	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.near = 0.05
	cam.far = 200.0
	cam.cull_mask = mask
	sv.add_child(cam)
	cam.current = true
	return [sv, cam]


func _run() -> void:
	var peek := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		if a == "--peek":
			peek = true
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	var b: Node3D = main.get_node("BureauOfSand")
	b.lunch_in = 1e9
	var p: Node3D = main.get_node("Player")
	p.global_position = b.ROOT_POS + Vector3(-9, 0.6, -2)
	b.peek_forced = 1 if peek else -1
	for id in b.crabs:
		for mi in (b.crabs[id]["node"] as Node).find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).layers = CRAB_LAYER
	var with_ := _sv(0xFFFFF)
	var without := _sv(0xFFFFF & ~CRAB_LAYER)
	var c: Vector3 = b.ROOT_POS + Vector3(0, 0.3, 0)
	var yaw0: float = deg_to_rad(b.ROOT_YAW)
	var lines := []
	var total_views := 0
	var seen_views := 0
	for r in [1.8, 3.2, 6.0]:
		for h in [0.45, 1.2, 2.2]:
			for k in 16:
				var az := yaw0 + TAU * k / 16.0          # k 0 = straight in front of the door
				var pos := c + Vector3(sin(az) * r, h, cos(az) * r)
				for pair in [with_, without]:
					var cam: Camera3D = pair[1]
					cam.global_position = pos
					cam.look_at(c + Vector3(0, -0.1, 0), Vector3.UP)
				await process_frame
				await RenderingServer.frame_post_draw
				await process_frame
				await RenderingServer.frame_post_draw
				var ia: Image = (with_[0] as SubViewport).get_texture().get_image()
				var ib: Image = (without[0] as SubViewport).get_texture().get_image()
				var n := 0
				for y in ia.get_height():
					for x in ia.get_width():
						var ca := ia.get_pixel(x, y)
						var cb := ib.get_pixel(x, y)
						if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.04:
							n += 1
							ia.set_pixel(x, y, Color(1, 0, 1))
				total_views += 1
				var deg := int(round(360.0 * k / 16.0))
				var tag := "occ_%03d_h%.2f_r%.1f" % [deg, h, r]
				if n > 0:
					seen_views += 1
				if n > 0 or (k % 4 == 0 and h == 1.2):      # plus a few reference views either way
					ia.save_png(out.path_join(tag + ".png"))
				lines.append("%s crab_px %d" % [tag, n])
	var f := FileAccess.open(out.path_join("summary.txt"), FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	print("\n".join(lines))
	print("views %d, crabs visible in %d (peek %s); images of those in %s" % [total_views, seen_views, peek, out])
	quit(0)

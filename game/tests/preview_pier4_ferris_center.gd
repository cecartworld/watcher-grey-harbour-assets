extends SceneTree
## Daytime stills of the Pier 4 Ferris wheel centred on the T-head.
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 \
##   --path game -s res://tests/preview_pier4_ferris_center.gd -- OUTDIR
## Optional: -- OUTDIR  (default: user://pier4_ferris_center)

const DEFAULT_OUT := "user://pier4_ferris_center"

# Same four angles as preview_pier4_ferris_day.gd, aimed at the centred hub
# (15.5, 11, -10.03). Shore and water cameras stay clear of the quay buildings
# and the deck underside; deck-side and aerial move with the wheel.
const SHOTS := {
	"01_shore_three_quarter": [Vector3(34.0, 4.2, 22.0), Vector3(15.5, 6.0, -10.03), 58.0],
	"02_deck_side": [Vector3(23.2, 1.55, -1.03), Vector3(16.5, 1.35, -9.83), 58.0],
	"03_from_water": [Vector3(24.0, 0.6, -28.0), Vector3(15.5, 6.0, -10.03), 58.0],
	"04_aerial_thead": [Vector3(26.0, 22.0, 7.97), Vector3(15.5, 0.0, -10.03), 55.0],
}

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var outdir: String = args[0] if args.size() > 0 else DEFAULT_OUT
	if outdir.begins_with("user://"):
		outdir = ProjectSettings.globalize_path(outdir)
	DirAccess.make_dir_recursive_absolute(outdir)
	root.size = Vector2i(1280, 720)
	# Wheel is on by default (off only if GH_PIER4_FERRIS=0). Leave it on.
	# Not act-gated. Do not apply_act(3).
	OS.set_environment("GH_SHIP_DEPART", "0")
	if OS.get_environment("GH_PIER4_FERRIS") == "0":
		OS.set_environment("GH_PIER4_FERRIS", "")
	if OS.get_environment("GH_PIER_SHELLS") == "0":
		OS.set_environment("GH_PIER_SHELLS", "")

	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60:
		await process_frame

	# Game's own noon, then thin the fog a little so the joint still reads.
	if world.main and world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	var we := world.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if we and we.environment:
		we.environment.fog_density = 0.001
		if we.environment.volumetric_fog_enabled:
			we.environment.volumetric_fog_density = 0.0
	if world.main and world.main.get("bureau"):
		world.main.bureau.lunch_in = 9999.0
	# Keep the player off these frames.
	if world.has_method("place_player"):
		world.place_player(Vector3(-80.0, 0.2, 40.0))

	for i in 24:
		await process_frame

	_diag(world)

	for k in ["01_shore_three_quarter", "02_deck_side", "03_from_water", "04_aerial_thead"]:
		var s: Array = SHOTS[k]
		world.set_camera(s[0], s[1], s[2])
		for i in 16:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s.png" % [outdir, k]
		root.get_texture().get_image().save_png(path)
		print("WROTE ", path)

	print("DONE ", outdir)
	quit()


func _diag(world: Node3D) -> void:
	var main: Node = world.get("main")
	print("[diag] GH_PIER4_FERRIS='", OS.get_environment("GH_PIER4_FERRIS"), "' GH_PIER_SHELLS='", OS.get_environment("GH_PIER_SHELLS"), "'")
	if main == null:
		print("[diag] no main")
		return
	var ferris: Node = main.find_child("Pier4Ferris", true, false)
	var deck: Node = main.find_child("Pier4FerrisDeck", true, false)
	var slot: Node = main.find_child("FerrisSlot", true, false)
	var booth: Node = main.find_child("TicketBooth", true, false)
	print("[diag] Pier4Ferris=", ferris, " pos=", (ferris as Node3D).global_position if ferris is Node3D else "?")
	print("[diag] hub=", GHPier4Ferris.HUB, " feet=", GHPier4Ferris.feet())
	print("[diag] Pier4FerrisDeck=", deck, " pos=", (deck as Node3D).global_position if deck is Node3D else "?")
	print("[diag] FerrisSlot=", slot, " pos=", (slot as Node3D).global_position if slot is Node3D else "?")
	print("[diag] TicketBooth=", booth, " pos=", (booth as Node3D).global_position if booth is Node3D else "?", " type=", booth.get_class() if booth else "?")
	if ferris and ferris.has_meta("hidden_posts"):
		for line in ferris.get_meta("hidden_posts"):
			print("[diag] hidden post ", line)
	if ferris:
		for ch in ferris.get_children():
			print("[diag] ferris child ", ch.name, " ", ch.get_class())
	for nm in ["Water", "GH_Water", "Sea", "Ocean", "HarbourWater"]:
		var w: Node = main.find_child(nm, true, false)
		if w is Node3D:
			print("[diag] water node ", nm, " pos=", (w as Node3D).global_position)

class_name GHThoughtFlipbooks
extends RefCounted
## PLACEHOLDER flipbooks for GHThoughtCloud. Generic line art only, no story content.
## Each is drawn procedurally into one sprite sheet (COLS x ROWS cells of CELL px): black ink on transparent.
## Real flipbooks: register(id, texture, cols, rows, frames, fps) with a hand-drawn sheet.

const CELL := 128
const COLS := 4
const ROWS := 2
const FRAMES := 8
static var _registry := {}

static func ids() -> Array:
	_ensure()
	return _registry.keys()

static func has(id: StringName) -> bool:
	_ensure()
	return _registry.has(id)

static func get_book(id: StringName) -> Dictionary:
	_ensure()
	return _registry.get(id, {})

static func register(id: StringName, tex: Texture2D, cols: int, rows: int, frames: int, fps: float = 8.0, loop: bool = true) -> void:
	_ensure()
	_registry[id] = {"texture": tex, "cols": cols, "rows": rows, "frames": frames, "fps": fps, "loop": loop, "placeholder": false}

static func _ensure() -> void:
	if not _registry.is_empty(): return
	for id in [&"placeholder_walk", &"placeholder_point", &"placeholder_boat"]:
		var img := build_sheet(id)
		_registry[id] = {"texture": ImageTexture.create_from_image(img), "image": img, "cols": COLS, "rows": ROWS,
			"frames": FRAMES, "fps": 8.0, "loop": true, "placeholder": true}

static func build_sheet(id: StringName) -> Image:
	var img := Image.create(CELL * COLS, CELL * ROWS, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for f in FRAMES:
		var o := Vector2((f % COLS) * CELL, (f / COLS) * CELL)
		var t := float(f) / FRAMES
		match id:
			&"placeholder_walk": _walk(img, o, t)
			&"placeholder_point": _point(img, o, t)
			&"placeholder_boat": _boat(img, o, t)
		_mark(img, o)
	return img

# ---------- tiny ink rasteriser (round pen, slight per-frame wobble = hand-drawn) ----------
static func _dot(img: Image, c: Vector2, r: float) -> void:
	for y in range(int(c.y - r - 1), int(c.y + r + 2)):
		for x in range(int(c.x - r - 1), int(c.x + r + 2)):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var a := clampf(r + 0.5 - Vector2(x, y).distance_to(c), 0.0, 1.0)
			if a > img.get_pixel(x, y).a: img.set_pixel(x, y, Color(0, 0, 0, a))

static func _line(img: Image, o: Vector2, a: Vector2, b: Vector2, w := 3.0) -> void:
	var n := maxi(2, int(a.distance_to(b) / 1.5))
	for i in n + 1: _dot(img, o + a.lerp(b, float(i) / n), w * 0.5)

static func _circle(img: Image, o: Vector2, c: Vector2, r: float, w := 3.0) -> void:
	for i in 40:
		_dot(img, o + c + Vector2.from_angle(TAU * i / 40.0) * r, w * 0.5)

static func _figure(img: Image, o: Vector2, hip: Vector2, legs: Array, arms: Array) -> void:
	var neck := hip + Vector2(0, -30)
	_circle(img, o, neck + Vector2(0, -10), 9)
	_line(img, o, hip, neck)
	for a in arms: _line(img, o, neck + Vector2(0, 4), neck + Vector2(0, 4) + Vector2.from_angle(a) * 24)
	for l in legs: _line(img, o, hip, hip + Vector2.from_angle(l) * 30)

static func _ground(img: Image, o: Vector2, y := 112.0) -> void:
	_line(img, o, Vector2(10, y), Vector2(118, y), 2.0)

static func _walk(img: Image, o: Vector2, t: float) -> void:
	var s := sin(t * TAU) * 0.45
	_figure(img, o, Vector2(34 + t * 60, 84), [PI / 2 + s, PI / 2 - s], [PI / 2 - s, PI / 2 + s])
	_ground(img, o)

static func _point(img: Image, o: Vector2, t: float) -> void:
	var up := clampf(t * 1.6, 0.0, 1.0)
	_figure(img, o, Vector2(48, 84), [PI / 2 + 0.25, PI / 2 - 0.25], [PI / 2 + 0.3, lerpf(PI / 2 - 0.2, -0.25, up)])
	if up >= 1.0: # little burst where it points
		var tip := Vector2(48, 58) + Vector2.from_angle(-0.25) * 24
		for k in 3: _line(img, o, tip + Vector2.from_angle(-0.25 + (k - 1) * 0.5) * 10, tip + Vector2.from_angle(-0.25 + (k - 1) * 0.5) * (16 + 3 * sin(t * 20)), 2.0)
	_ground(img, o)

static func _boat(img: Image, o: Vector2, t: float) -> void:
	var x := 22 + t * 60
	var bob := sin(t * TAU * 2) * 3
	var y := 86 + bob
	_line(img, o, Vector2(x - 20, y), Vector2(x + 20, y))
	_line(img, o, Vector2(x - 20, y), Vector2(x - 13, y + 10))
	_line(img, o, Vector2(x + 20, y), Vector2(x + 13, y + 10))
	_line(img, o, Vector2(x - 13, y + 10), Vector2(x + 13, y + 10))
	_line(img, o, Vector2(x, y), Vector2(x, y - 34))
	_line(img, o, Vector2(x, y - 32), Vector2(x + 16, y - 6), 2.0)
	_line(img, o, Vector2(x + 16, y - 6), Vector2(x, y - 6), 2.0)
	for k in 5: # choppy waves
		var wx := 8 + k * 24 + (int(t * 8) % 2) * 6
		_line(img, o, Vector2(wx, 104), Vector2(wx + 8, 99), 2.0)
		_line(img, o, Vector2(wx + 8, 99), Vector2(wx + 16, 104), 2.0)

static func _mark(img: Image, o: Vector2) -> void: # "PH" corner tag = placeholder art
	_line(img, o, Vector2(6, 6), Vector2(6, 16), 1.5); _line(img, o, Vector2(6, 6), Vector2(10, 8), 1.5); _line(img, o, Vector2(10, 8), Vector2(6, 11), 1.5)
	_line(img, o, Vector2(14, 6), Vector2(14, 16), 1.5); _line(img, o, Vector2(19, 6), Vector2(19, 16), 1.5); _line(img, o, Vector2(14, 11), Vector2(19, 11), 1.5)

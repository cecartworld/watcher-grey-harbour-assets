class_name GHBookView
extends CanvasLayer
## Readable book / late-notice / pamphlet card (P2.83). A book shows three pages, click to turn: the cover, the inside
## cover (local borrowers), the margin notes. Margin notes get more legible the longer the book is kept (days_kept):
## a share of the letters stays washed out until then; the very-late extra note shows only at 3+ days late.

signal closed

var pages: Array = []
var i := 0
var label: Label
var title: Label
var panel: PanelContainer

## 0..1 legibility from days kept: 1 day ~ half the letters, 3 days all of them.
static func legibility(days_kept: int) -> float: return clampf(0.35 + 0.22 * days_kept, 0.35, 1.0)

## Wash out letters deterministically so a fraction k of them reads.
static func smear(t: String, k: float) -> String:
	if k >= 0.999: return t
	var out := ""
	for n in t.length():
		var ch := t[n]
		var keep := ((n * 37 + 11) % 100) / 100.0 < k
		out += ch if keep or ch == " " or ch == "\n" else "~"
	return out

static func book_pages(b: Dictionary, days_kept: int, very_late: bool) -> Array:
	var k := legibility(days_kept)
	var margins := "Margin notes:\n\n" + smear(String(b.margin), k)
	if very_late: margins += "\n\nAnd, in a later hand, clearer for the soaking:\n" + String(b.very_late)
	return [
		{"head": "Cover", "text": "%s\n\n%s\n\n(soggy; a Pier Library stamp)" % [String(b.title).to_upper(), b.author]},
		{"head": "Inside cover: borrowed by", "text": "\n".join(PackedStringArray(b.borrowers))},
		{"head": "Margins", "text": margins},
	]

static func notice_pages(stamp_library: bool, stamp_bureau: bool, fine: int) -> Array:
	return [{"head": "LATE NOTICE", "text": "BUREAU OF SAND - LENDING ARREARS\n1 GROTEN PER DAY. TWO STAMPS REQUIRED.\nFine collected: %d Groten\n\n[ PIER LIBRARY ]  %s\n[ BUREAU OF SAND ]  %s" % [fine, "STAMPED" if stamp_library else "...........", "STAMPED" if stamp_bureau else "..........."]}]

static func open(tree: SceneTree, pgs: Array) -> GHBookView:
	var v := GHBookView.new(); v.name = "BookView"; v.layer = 75; v.pages = pgs
	tree.root.add_child(v)
	v._build(); v._show()
	return v

func _build() -> void:
	var catcher := Control.new(); catcher.set_anchors_preset(Control.PRESET_FULL_RECT); catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new(); dim.color = Color(0.05, 0.06, 0.08, 0.55); dim.set_anchors_preset(Control.PRESET_FULL_RECT); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	catcher.add_child(dim)
	catcher.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: turn())
	add_child(catcher)
	panel = PanelContainer.new()
	var sb := StyleBoxFlat.new(); sb.bg_color = Color("#b9b1a0"); sb.border_color = Color("#4b3f38"); sb.set_border_width_all(8); sb.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(560, 400); panel.set_anchors_preset(Control.PRESET_CENTER); panel.position = Vector2(-280, -200)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 16); panel.add_child(v)
	title = Label.new(); title.add_theme_font_size_override("font_size", 22); title.add_theme_color_override("font_color", Color("#3d4a55")); v.add_child(title)
	label = Label.new(); label.autowrap_mode = TextServer.AUTOWRAP_WORD; label.custom_minimum_size = Vector2(500, 0)
	label.add_theme_font_size_override("font_size", 20); label.add_theme_color_override("font_color", Color("#2b2723")); v.add_child(label)
	var hint := Label.new(); hint.text = "click to turn"; hint.add_theme_font_size_override("font_size", 12); hint.add_theme_color_override("font_color", Color("#6b6255")); v.add_child(hint)
	catcher.add_child(panel)

func _show() -> void:
	title.text = String(pages[i].head); label.text = String(pages[i].text)

func turn() -> void:
	i += 1
	if i >= pages.size():
		closed.emit(); queue_free(); return
	_show()

class_name GHJournalPage
extends Control
## Placeholder Watcher's Journal spread (script-drawn, no textures) listing inked entries by page.
## Swap the parchment rects for Arthur's hand-drawn page art when it exists.
func _ready() -> void:
	var vs := get_viewport_rect().size
	position = Vector2.ZERO; size = vs
	var ox := (vs.x - 1000.0) / 2.0; var oy := (vs.y - 600.0) / 2.0
	var bg := ColorRect.new(); bg.color = Color(0.06, 0.07, 0.09, 0.85); bg.size = vs; add_child(bg)
	var pages := ["Debts", "Light", "Tides", "Faces"]
	for side in 2:
		var p := ColorRect.new(); p.color = Color("d9ccab") if side == 0 else Color("d4c6a3")
		p.position = Vector2(ox + side * 500, oy); p.size = Vector2(500, 600); add_child(p)
		var v := VBoxContainer.new(); v.position = Vector2(30, 24); v.size = Vector2(440, 560)
		v.add_theme_constant_override("separation", 6); p.add_child(v)
		for pg in pages.slice(side * 2, side * 2 + 2):
			var h := Label.new(); h.text = pg.to_upper(); h.add_theme_font_size_override("font_size", 22)
			h.add_theme_color_override("font_color", Color("5a2e1e")); v.add_child(h)
			for d in GHJournal.entries():
				if d.page != pg: continue
				var l := Label.new(); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 440
				l.text = "* %s%s\n   %s" % [d.title, ("   [ %s ]" % d.code) if d.code != "" else "", d.text]
				l.add_theme_font_size_override("font_size", 15); l.add_theme_color_override("font_color", Color("2b2620"))
				v.add_child(l)
	var t := Label.new(); t.text = "The Watcher's Journal"; t.position = Vector2(ox, oy - 42)
	t.add_theme_font_size_override("font_size", 26); t.add_theme_color_override("font_color", Color("e8dcc0")); add_child(t)

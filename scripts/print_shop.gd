extends RefCounted

# Printed enamel and paper stock shared by map pins, desk tabs and dialogue.
const INK := Color("10252a")
const BRASS := Color("ffc456")
const PAPER := Color("fff2d3")
const SEA := Color("15535a")
const ATLAS := preload("res://art/ui/goods.png")

static func stock(fill: Color, edge: Color, stripe := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.border_width_left = stripe
	s.set_corner_radius_all(4)
	s.shadow_color = Color("090e12ad")
	s.shadow_size = 3
	s.shadow_offset = Vector2(2, 4)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

static func button(b: Button, pt := 24) -> void:
	b.flat = false
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", pt)
	b.add_theme_constant_override("outline_size", 0)
	for state in ["normal","hover","pressed","hover_pressed","disabled"]:
		var active: bool = state in ["hover","pressed","hover_pressed"]
		b.add_theme_stylebox_override(state, stock(BRASS if active else INK, SEA if active else BRASS))
		b.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", INK if active else PAPER)
	b.add_theme_color_override("font_focus_color", PAPER)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(2)
	focus.border_color = PAPER
	b.add_theme_stylebox_override("focus", focus)

static func label(parent: Control, title: String, pos: Vector2, pt: int, tint := PAPER) -> Label:
	var l := Label.new()
	l.text = title
	l.position = pos
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", pt)
	l.add_theme_color_override("font_color", tint)
	parent.add_child(l)
	return l

static func art(i: int) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = ATLAS
	var cell := ATLAS.get_size() / Vector2(4, 2)
	tex.region = Rect2(Vector2(i % 4, floori(i / 4.0)) * cell, cell)
	tex.filter_clip = true
	return tex

static func sample(b: Button, i: int) -> void:
	b.icon = art(i)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 74)
	b.add_theme_constant_override("h_separation", 16)
	b.custom_minimum_size = Vector2(488, 86)
	b.add_theme_font_size_override("font_size", 22)

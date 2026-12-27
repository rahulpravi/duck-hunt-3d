extends RefCounted
class_name UIThemeHelper

## Shared tactical neon-glass styles and vector icon drawing utilities.

const GLASS_BG := Color(0.039, 0.082, 0.141, 0.88)
const GLASS_SUB_BG := Color(0.055, 0.115, 0.195, 0.86)
const SIDEBAR_BG := Color(0.027, 0.063, 0.110, 0.98)
const ACTIVE_TAB_BG := Color(0.067, 0.165, 0.275, 1.0)
const SECTION_CARD_BG := Color(0.051, 0.106, 0.180, 0.94)
const SECTION_CARD_BORDER := Color(0.118, 0.227, 0.373, 0.96)
const CAPSULE_BG := Color(0.027, 0.063, 0.110, 0.96)
const CYAN_GLOW := Color(0.22, 0.74, 0.97, 1.0)
const CYAN_SOFT := Color(0.22, 0.74, 0.97, 0.52)
const CRIMSON_BG := Color(0.80, 0.11, 0.13, 0.94)
const CRIMSON_GLOW := Color(1.0, 0.18, 0.18, 1.0)
const GOLD_ACCENT := Color(1.0, 0.86, 0.34, 1.0)
const TEXT_WHITE := Color(0.96, 0.985, 1.0, 1.0)
const TEXT_MUTED := Color(0.58, 0.68, 0.80, 0.92)

static var _grabber_tex_norm: ImageTexture
static var _grabber_tex_hover: ImageTexture


static func make_glass_panel_style(corner: int = 16, alpha: float = 0.88, border_col: Color = CYAN_GLOW) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(GLASS_BG.r, GLASS_BG.g, GLASS_BG.b, alpha)
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = border_col
	s.corner_radius_top_left = corner
	s.corner_radius_top_right = corner
	s.corner_radius_bottom_right = corner
	s.corner_radius_bottom_left = corner
	s.shadow_color = Color(border_col.r, border_col.g, border_col.b, 0.24)
	s.shadow_size = 10
	return s


static func make_button_style(bg: Color, border: Color, corner: int = 12, shadow_alpha: float = 0.25) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_width_left = 2
	s.border_width_top = 2
	s.border_width_right = 2
	s.border_width_bottom = 2
	s.border_color = border
	s.corner_radius_top_left = corner
	s.corner_radius_top_right = corner
	s.corner_radius_bottom_right = corner
	s.corner_radius_bottom_left = corner
	s.shadow_color = Color(border.r, border.g, border.b, shadow_alpha)
	s.shadow_size = 8
	return s


static func apply_cyan_button(btn: Button, selected: bool = false, corner: int = 12) -> void:
	var norm_bg := Color(0.10, 0.26, 0.44, 0.96) if selected else Color(0.055, 0.13, 0.23, 0.86)
	var norm_border := CYAN_GLOW if selected else Color(0.22, 0.74, 0.97, 0.78)
	var hover_bg := Color(0.12, 0.30, 0.50, 0.98) if selected else Color(0.09, 0.21, 0.36, 0.94)
	btn.add_theme_stylebox_override(&"normal", make_button_style(norm_bg, norm_border, corner, 0.38 if selected else 0.18))
	btn.add_theme_stylebox_override(&"hover", make_button_style(hover_bg, Color(0.45, 0.88, 1.0, 1.0), corner, 0.34))
	btn.add_theme_stylebox_override(&"pressed", make_button_style(hover_bg, Color(0.55, 0.92, 1.0, 1.0), corner, 0.42))
	btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	btn.add_theme_color_override(&"font_color", TEXT_WHITE)
	btn.focus_mode = Control.FOCUS_NONE


static func apply_crimson_button(btn: Button, corner: int = 14) -> void:
	btn.add_theme_stylebox_override(&"normal", make_button_style(CRIMSON_BG, CRIMSON_GLOW, corner, 0.38))
	btn.add_theme_stylebox_override(&"hover", make_button_style(Color(0.92, 0.16, 0.16, 0.98), Color(1.0, 0.45, 0.42, 1.0), corner, 0.48))
	btn.add_theme_stylebox_override(&"pressed", make_button_style(Color(0.68, 0.08, 0.10, 0.98), Color(1.0, 0.55, 0.48, 1.0), corner, 0.52))
	btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	btn.add_theme_color_override(&"font_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.focus_mode = Control.FOCUS_NONE


static func apply_amber_pill_button(btn: Button, corner: int = 24) -> void:
	var bg_norm := Color(0.82, 0.48, 0.06, 0.96)
	var bg_hover := Color(0.92, 0.58, 0.10, 1.0)
	var bg_press := Color(0.70, 0.38, 0.04, 1.0)
	var border_col := Color(1.0, 0.85, 0.32, 1.0)
	btn.add_theme_stylebox_override(&"normal", make_button_style(bg_norm, border_col, corner, 0.42))
	btn.add_theme_stylebox_override(&"hover", make_button_style(bg_hover, Color(1.0, 0.92, 0.52, 1.0), corner, 0.54))
	btn.add_theme_stylebox_override(&"pressed", make_button_style(bg_press, border_col, corner, 0.48))
	btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	btn.add_theme_color_override(&"font_color", Color(1.0, 0.99, 0.95, 1.0))
	btn.focus_mode = Control.FOCUS_NONE


static func style_hslider(slider: HSlider) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = CAPSULE_BG
	bg.border_width_left = 1
	bg.border_width_top = 1
	bg.border_width_right = 1
	bg.border_width_bottom = 1
	bg.border_color = SECTION_CARD_BORDER
	bg.corner_radius_top_left = 4
	bg.corner_radius_top_right = 4
	bg.corner_radius_bottom_right = 4
	bg.corner_radius_bottom_left = 4
	bg.content_margin_top = 4
	bg.content_margin_bottom = 4

	var fill := StyleBoxFlat.new()
	fill.bg_color = CYAN_GLOW
	fill.corner_radius_top_left = 4
	fill.corner_radius_top_right = 4
	fill.corner_radius_bottom_right = 4
	fill.corner_radius_bottom_left = 4
	fill.content_margin_top = 4
	fill.content_margin_bottom = 4

	slider.focus_mode = Control.FOCUS_NONE
	slider.add_theme_stylebox_override(&"slider", bg)
	slider.add_theme_stylebox_override(&"grabber_area", fill)
	slider.add_theme_stylebox_override(&"grabber_area_highlight", fill)
	slider.add_theme_icon_override(&"grabber", _get_slider_grabber_tex(false))
	slider.add_theme_icon_override(&"grabber_highlight", _get_slider_grabber_tex(true))


static func _get_slider_grabber_tex(hovered: bool) -> ImageTexture:
	if not hovered and _grabber_tex_norm != null:
		return _grabber_tex_norm
	if hovered and _grabber_tex_hover != null:
		return _grabber_tex_hover

	var sz := 26 if hovered else 22
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var center := Vector2(float(sz) * 0.5, float(sz) * 0.5)
	var outer_r := float(sz) * 0.5 - 0.5
	var inner_r := outer_r - 2.6
	for y in range(sz):
		for x in range(sz):
			var d := center.distance_to(Vector2(float(x) + 0.5, float(y) + 0.5))
			var col := Color(0.0, 0.0, 0.0, 0.0)
			if d <= inner_r:
				var aa := clampf(inner_r - d + 0.6, 0.0, 1.0)
				col = Color(0.98, 0.99, 1.0, aa)
			elif d <= outer_r:
				var ring_aa := clampf(outer_r - d + 0.5, 0.0, 1.0)
				col = Color(CYAN_GLOW.r, CYAN_GLOW.g, CYAN_GLOW.b, ring_aa)
			img.set_pixel(x, y, col)

	var tex := ImageTexture.create_from_image(img)
	if hovered:
		_grabber_tex_hover = tex
	else:
		_grabber_tex_norm = tex
	return tex


static func make_section_card_style(corner: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = SECTION_CARD_BG
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.border_color = SECTION_CARD_BORDER
	s.corner_radius_top_left = corner
	s.corner_radius_top_right = corner
	s.corner_radius_bottom_right = corner
	s.corner_radius_bottom_left = corner
	s.shadow_color = Color(0.0, 0.02, 0.05, 0.28)
	s.shadow_size = 6
	return s


static func make_capsule_style(corner: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = CAPSULE_BG
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.border_color = SECTION_CARD_BORDER
	s.corner_radius_top_left = corner
	s.corner_radius_top_right = corner
	s.corner_radius_bottom_right = corner
	s.corner_radius_bottom_left = corner
	return s


static func apply_segmented_option(btn: Button, selected: bool, corner: int = 8) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	if selected:
		var sel_sb := StyleBoxFlat.new()
		sel_sb.bg_color = Color(0.08, 0.34, 0.56, 0.98)
		sel_sb.border_width_left = 1
		sel_sb.border_width_top = 1
		sel_sb.border_width_right = 1
		sel_sb.border_width_bottom = 1
		sel_sb.border_color = CYAN_GLOW
		sel_sb.corner_radius_top_left = corner
		sel_sb.corner_radius_top_right = corner
		sel_sb.corner_radius_bottom_right = corner
		sel_sb.corner_radius_bottom_left = corner
		sel_sb.shadow_color = Color(0.22, 0.74, 0.97, 0.30)
		sel_sb.shadow_size = 5
		btn.add_theme_stylebox_override(&"normal", sel_sb)
		btn.add_theme_stylebox_override(&"hover", sel_sb)
		btn.add_theme_stylebox_override(&"pressed", sel_sb)
		btn.add_theme_color_override(&"font_color", TEXT_WHITE)
	else:
		var idle_sb := StyleBoxEmpty.new()
		var hover_sb := StyleBoxFlat.new()
		hover_sb.bg_color = Color(0.09, 0.19, 0.32, 0.55)
		hover_sb.corner_radius_top_left = corner
		hover_sb.corner_radius_top_right = corner
		hover_sb.corner_radius_bottom_right = corner
		hover_sb.corner_radius_bottom_left = corner
		btn.add_theme_stylebox_override(&"normal", idle_sb)
		btn.add_theme_stylebox_override(&"hover", hover_sb)
		btn.add_theme_stylebox_override(&"pressed", hover_sb)
		btn.add_theme_color_override(&"font_color", TEXT_MUTED)
	btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())


static func apply_muted_reset_button(btn: Button, corner: int = 10) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	var norm := make_button_style(Color(0.045, 0.095, 0.165, 0.90), SECTION_CARD_BORDER, corner, 0.0)
	norm.border_width_left = 1
	norm.border_width_top = 1
	norm.border_width_right = 1
	norm.border_width_bottom = 1
	var hov := make_button_style(Color(0.08, 0.18, 0.30, 0.96), CYAN_SOFT, corner, 0.18)
	hov.border_width_left = 1
	hov.border_width_top = 1
	hov.border_width_right = 1
	hov.border_width_bottom = 1
	btn.add_theme_stylebox_override(&"normal", norm)
	btn.add_theme_stylebox_override(&"hover", hov)
	btn.add_theme_stylebox_override(&"pressed", hov)
	btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	btn.add_theme_color_override(&"font_color", TEXT_MUTED)
	btn.add_theme_color_override(&"font_hover_color", TEXT_WHITE)


static func style_vscrollbar(sb: VScrollBar) -> void:
	if sb == null:
		return
	sb.custom_minimum_size = Vector2(6.0, 0.0)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	track.content_margin_left = 3.0
	track.content_margin_right = 3.0

	var grab := StyleBoxFlat.new()
	grab.bg_color = Color(0.22, 0.74, 0.97, 0.42)
	grab.corner_radius_top_left = 3
	grab.corner_radius_top_right = 3
	grab.corner_radius_bottom_right = 3
	grab.corner_radius_bottom_left = 3

	var grab_hot := StyleBoxFlat.new()
	grab_hot.bg_color = Color(0.36, 0.84, 1.0, 0.82)
	grab_hot.corner_radius_top_left = 3
	grab_hot.corner_radius_top_right = 3
	grab_hot.corner_radius_bottom_right = 3
	grab_hot.corner_radius_bottom_left = 3

	sb.add_theme_stylebox_override(&"scroll", track)
	sb.add_theme_stylebox_override(&"scroll_focus", track)
	sb.add_theme_stylebox_override(&"grabber", grab)
	sb.add_theme_stylebox_override(&"grabber_highlight", grab_hot)
	sb.add_theme_stylebox_override(&"grabber_pressed", grab_hot)


## Draws 3 aligned vector stars centered inside `canvas` (`earned` 0..3).
static func draw_star_row(canvas: Control, earned: int, radius: float = 10.0, spacing: float = 26.0) -> void:
	var center := canvas.size * 0.5
	for i in range(3):
		var sc := center + Vector2(float(i - 1) * spacing, 0.0)
		var lit := i < earned
		var fill := GOLD_ACCENT if lit else Color(0.26, 0.34, 0.44, 0.45)
		var edge := Color(1.0, 0.96, 0.72, 1.0) if lit else Color(0.42, 0.55, 0.68, 0.65)
		if lit:
			canvas.draw_circle(sc, radius * 1.35, Color(1.0, 0.78, 0.22, 0.16))
		_draw_single_star(canvas, sc, radius, fill, edge)


static func _draw_single_star(canvas: Control, center: Vector2, outer_r: float, fill: Color, border: Color) -> void:
	var inner_r := outer_r * 0.46
	var pts := PackedVector2Array()
	for i in range(10):
		var ang := -PI * 0.5 + float(i) * (PI / 5.0)
		var rad := outer_r if (i % 2 == 0) else inner_r
		pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
	canvas.draw_colored_polygon(pts, fill)
	var closed := PackedVector2Array()
	closed.append_array(pts)
	closed.append(pts[0])
	canvas.draw_polyline(closed, border, 1.6, true)

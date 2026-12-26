extends RefCounted
class_name UIThemeHelper

## Shared tactical neon-glass styles and vector icon drawing utilities.

const GLASS_BG := Color(0.039, 0.082, 0.141, 0.88)
const GLASS_SUB_BG := Color(0.055, 0.115, 0.195, 0.86)
const CYAN_GLOW := Color(0.22, 0.74, 0.97, 1.0)
const CYAN_SOFT := Color(0.22, 0.74, 0.97, 0.52)
const CRIMSON_BG := Color(0.80, 0.11, 0.13, 0.94)
const CRIMSON_GLOW := Color(1.0, 0.18, 0.18, 1.0)
const GOLD_ACCENT := Color(1.0, 0.86, 0.34, 1.0)
const TEXT_WHITE := Color(0.96, 0.985, 1.0, 1.0)
const TEXT_MUTED := Color(0.76, 0.87, 0.96, 0.85)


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
	bg.bg_color = Color(0.08, 0.16, 0.27, 0.95)
	bg.border_width_left = 1
	bg.border_width_top = 1
	bg.border_width_right = 1
	bg.border_width_bottom = 1
	bg.border_color = Color(0.22, 0.74, 0.97, 0.45)
	bg.corner_radius_top_left = 5
	bg.corner_radius_top_right = 5
	bg.corner_radius_bottom_right = 5
	bg.corner_radius_bottom_left = 5
	bg.content_margin_top = 5
	bg.content_margin_bottom = 5

	var fill := StyleBoxFlat.new()
	fill.bg_color = CYAN_GLOW
	fill.corner_radius_top_left = 5
	fill.corner_radius_top_right = 5
	fill.corner_radius_bottom_right = 5
	fill.corner_radius_bottom_left = 5

	slider.add_theme_stylebox_override(&"slider", bg)
	slider.add_theme_stylebox_override(&"grabber_area", fill)
	slider.add_theme_stylebox_override(&"grabber_area_highlight", fill)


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

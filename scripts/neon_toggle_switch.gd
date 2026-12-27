extends BaseButton
class_name NeonToggleSwitch

## High-visibility mobile shooter ON/OFF pill toggle switch (68x32).
## Inherits BaseButton (`toggle_mode = true`) so `.button_pressed` and `.toggled` match CheckButton.

const TRACK_SIZE := Vector2(68.0, 32.0)
const TRACK_OFF := Color(0.118, 0.161, 0.231, 1.0)
const BORDER_OFF := Color(0.24, 0.34, 0.46, 0.95)
const TRACK_ON := Color(0.08, 0.46, 0.72, 0.98)
const BORDER_ON := Color(0.22, 0.74, 0.97, 1.0)
const KNOB_OFF := Color(0.64, 0.74, 0.85, 1.0)
const KNOB_ON := Color(0.98, 0.99, 1.0, 1.0)

var _anim_t: float = 0.0
var _hover_boost: float = 0.0


func _init() -> void:
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = TRACK_SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _ready() -> void:
	_anim_t = 1.0 if button_pressed else 0.0
	toggled.connect(_on_self_toggled)
	mouse_entered.connect(func() -> void:
		_hover_boost = 0.12
		queue_redraw()
	)
	mouse_exited.connect(func() -> void:
		_hover_boost = 0.0
		queue_redraw()
	)
	queue_redraw()


func _get_minimum_size() -> Vector2:
	return TRACK_SIZE


func _on_self_toggled(toggled_on: bool) -> void:
	_anim_t = 1.0 if toggled_on else 0.0
	queue_redraw()


func _draw() -> void:
	var t := clampf(_anim_t, 0.0, 1.0)
	var center_y := size.y * 0.5
	var pill_w := TRACK_SIZE.x
	var pill_h := TRACK_SIZE.y
	var top_left := Vector2(maxf(0.0, (size.x - pill_w) * 0.5), center_y - pill_h * 0.5)
	var radius := pill_h * 0.5

	var fill_col := TRACK_OFF.lerp(TRACK_ON, t)
	if _hover_boost > 0.0:
		fill_col = fill_col.lightened(_hover_boost)
	var border_col := BORDER_OFF.lerp(BORDER_ON, t)

	if t > 0.05:
		_draw_capsule(Rect2(top_left - Vector2(2.0, 2.0), Vector2(pill_w + 4.0, pill_h + 4.0)), radius + 2.0, Color(0.22, 0.74, 0.97, 0.22 * t), Color(0, 0, 0, 0), 0.0)

	_draw_capsule(Rect2(top_left, Vector2(pill_w, pill_h)), radius, fill_col, border_col, 1.6)

	var font := ThemeDB.fallback_font
	if font != null:
		if t >= 0.5:
			var on_alpha := clampf((t - 0.35) / 0.65, 0.0, 1.0)
			font.draw_string(get_canvas_item(), top_left + Vector2(11.0, pill_h * 0.5 + 4.2), "ON", HORIZONTAL_ALIGNMENT_LEFT, 26.0, 11, Color(0.98, 0.99, 1.0, on_alpha))
		else:
			var off_alpha := clampf((0.65 - t) / 0.65, 0.0, 1.0)
			font.draw_string(get_canvas_item(), top_left + Vector2(pill_w - 35.0, pill_h * 0.5 + 4.2), "OFF", HORIZONTAL_ALIGNMENT_RIGHT, 25.0, 11, Color(0.62, 0.73, 0.85, off_alpha))

	var knob_x := lerpf(top_left.x + radius, top_left.x + pill_w - radius, t)
	var knob_c := Vector2(knob_x, center_y)
	draw_circle(knob_c + Vector2(0.0, 1.5), 11.5, Color(0.0, 0.0, 0.0, 0.35))
	draw_circle(knob_c, 11.2, KNOB_OFF.lerp(KNOB_ON, t))
	draw_arc(knob_c, 11.2, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.35 * t), 1.2, true)


func _draw_capsule(rect: Rect2, r: float, fill: Color, border: Color, border_w: float) -> void:
	var pts := PackedVector2Array()
	var segs := 10
	var cy := rect.position.y + rect.size.y * 0.5
	var left_cx := rect.position.x + r
	var right_cx := rect.position.x + rect.size.x - r
	for i in range(segs + 1):
		var a := PI * 0.5 + PI * (float(i) / float(segs))
		pts.append(Vector2(left_cx + cos(a) * r, cy + sin(a) * r))
	for i in range(segs + 1):
		var a := -PI * 0.5 + PI * (float(i) / float(segs))
		pts.append(Vector2(right_cx + cos(a) * r, cy + sin(a) * r))
	draw_colored_polygon(pts, fill)
	if border_w > 0.0 and border.a > 0.01:
		var closed := PackedVector2Array()
		closed.append_array(pts)
		closed.append(pts[0])
		draw_polyline(closed, border, border_w, true)

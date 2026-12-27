extends Control
class_name HudLayoutEditor

## Interactive HUD Layout Editor overlay supporting click/touch selection,
## drag-to-reposition within safe margins, per-button Size/Opacity sliders,
## Reset Layout, Cancel, and Save to GameConfig (`[hud_layout]`).

signal editor_closed(saved: bool)

const SAFE_MARGIN_PX: float = 18.0
const BUTTON_BASE_SIZES: Dictionary = {
	"fire": Vector2(122.0, 122.0),
	"aim": Vector2(122.0, 122.0),
	"reload": Vector2(88.0, 88.0),
	"gyro": Vector2(126.0, 48.0),
}
const BUTTON_TITLES: Dictionary = {
	"fire": "FIRE",
	"aim": "AIM",
	"reload": "RELOAD",
	"gyro": "GYRO",
}

var _working_layout: Dictionary = {}
var _selected_key: String = "fire"
var _dragging_key: String = ""
var _dragging_touch_idx: int = -2 # -1 = mouse, >=0 = touch finger
var _drag_offset: Vector2 = Vector2.ZERO
var _syncing_ui: bool = false

var _drag_canvas: Control
var _safe_guide: Control
var _toolbar: PanelContainer
var _selected_label: Label
var size_slider: HSlider
var _size_val_label: Label
var opacity_slider: HSlider
var _opacity_val_label: Label
var reset_button: Button
var cancel_button: Button
var save_button: Button

var _proxies: Dictionary = {}

@onready var _game_config: GameConfigManager = get_node_or_null("/root/GameConfig") as GameConfigManager


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	visible = false


func open_editor() -> void:
	if _game_config != null:
		_working_layout = _game_config.get_hud_layout_copy()
	else:
		_working_layout = GameConfigManager._clone_default_hud_layout()
	_dragging_key = ""
	_dragging_touch_idx = -2
	_selected_key = "fire"
	visible = true
	_refresh_all_proxies()
	_sync_toolbar_from_selected()


func _build_ui() -> void:
	var backdrop := Panel.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.02, 0.05, 0.09, 0.78)
	backdrop.add_theme_stylebox_override(&"panel", bg_sb)
	add_child(backdrop)

	_safe_guide = Control.new()
	_safe_guide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_safe_guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_guide.draw.connect(_on_draw_safe_guide)
	add_child(_safe_guide)

	_drag_canvas = Control.new()
	_drag_canvas.name = "DragCanvas"
	_drag_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_drag_canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_drag_canvas)

	for key in GameConfigManager.HUD_LAYOUT_KEYS:
		var base_sz: Vector2 = BUTTON_BASE_SIZES[key]
		var proxy := Control.new()
		proxy.name = "%sProxy" % str(BUTTON_TITLES[key]).capitalize()
		proxy.custom_minimum_size = base_sz
		proxy.size = base_sz
		proxy.pivot_offset = base_sz * 0.5
		proxy.mouse_filter = Control.MOUSE_FILTER_STOP
		var captured_key: String = key
		proxy.draw.connect(func() -> void: _on_draw_proxy(captured_key))
		proxy.gui_input.connect(func(ev: InputEvent) -> void: _on_proxy_gui_input(captured_key, ev))
		_drag_canvas.add_child(proxy)
		_proxies[key] = proxy

	# Top-center floating compact neon-glass toolbar
	_toolbar = PanelContainer.new()
	_toolbar.name = "LayoutToolbar"
	_toolbar.anchor_left = 0.5
	_toolbar.anchor_right = 0.5
	_toolbar.anchor_top = 0.0
	_toolbar.anchor_bottom = 0.0
	_toolbar.offset_left = -295.0
	_toolbar.offset_right = 295.0
	_toolbar.offset_top = 14.0
	_toolbar.offset_bottom = 176.0
	_toolbar.add_theme_stylebox_override(&"panel", UIThemeHelper.make_glass_panel_style(16, 0.92, UIThemeHelper.CYAN_GLOW))
	add_child(_toolbar)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 18)
	margin.add_theme_constant_override(&"margin_top", 12)
	margin.add_theme_constant_override(&"margin_right", 18)
	margin.add_theme_constant_override(&"margin_bottom", 12)
	_toolbar.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 8)
	margin.add_child(vbox)

	var hdr := HBoxContainer.new()
	vbox.add_child(hdr)
	var title := Label.new()
	title.text = "HUD LAYOUT EDITOR  •  DRAG BUTTONS TO REPOSITION"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override(&"font_size", 14)
	title.add_theme_color_override(&"font_color", UIThemeHelper.CYAN_GLOW)
	hdr.add_child(title)

	_selected_label = Label.new()
	_selected_label.text = "SELECTED: FIRE"
	_selected_label.add_theme_font_size_override(&"font_size", 14)
	_selected_label.add_theme_color_override(&"font_color", UIThemeHelper.GOLD_ACCENT)
	hdr.add_child(_selected_label)

	# Size & Opacity sliders side-by-side
	var sliders_row := HBoxContainer.new()
	sliders_row.add_theme_constant_override(&"separation", 18)
	vbox.add_child(sliders_row)

	var sz_col := _make_compact_slider(sliders_row, "Size", 0.70, 1.40, 0.05, 1.0)
	size_slider = sz_col["slider"]
	_size_val_label = sz_col["value"]

	var op_col := _make_compact_slider(sliders_row, "Opacity", 0.40, 1.00, 0.05, 1.0)
	opacity_slider = op_col["slider"]
	_opacity_val_label = op_col["value"]

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override(&"separation", 12)
	vbox.add_child(btn_row)

	reset_button = Button.new()
	reset_button.name = "ResetLayoutButton"
	reset_button.text = "RESET LAYOUT"
	reset_button.custom_minimum_size = Vector2(158, 38)
	reset_button.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_cyan_button(reset_button, false, 10)
	btn_row.add_child(reset_button)

	cancel_button = Button.new()
	cancel_button.name = "CancelLayoutButton"
	cancel_button.text = "CANCEL"
	cancel_button.custom_minimum_size = Vector2(138, 38)
	cancel_button.add_theme_font_size_override(&"font_size", 14)
	UIThemeHelper.apply_cyan_button(cancel_button, false, 10)
	btn_row.add_child(cancel_button)

	save_button = Button.new()
	save_button.name = "SaveLayoutButton"
	save_button.text = "SAVE"
	save_button.custom_minimum_size = Vector2(150, 38)
	save_button.add_theme_font_size_override(&"font_size", 15)
	UIThemeHelper.apply_crimson_button(save_button, 10)
	btn_row.add_child(save_button)

	size_slider.value_changed.connect(_on_size_changed)
	opacity_slider.value_changed.connect(_on_opacity_changed)
	reset_button.pressed.connect(_on_reset_layout)
	cancel_button.pressed.connect(_on_cancel)
	save_button.pressed.connect(_on_save)


func _make_compact_slider(parent: HBoxContainer, label_txt: String, min_v: float, max_v: float, step_v: float, val: float) -> Dictionary:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override(&"separation", 2)
	parent.add_child(col)

	var hdr := HBoxContainer.new()
	col.add_child(hdr)
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override(&"font_size", 13)
	lbl.add_theme_color_override(&"font_color", UIThemeHelper.TEXT_WHITE)
	hdr.add_child(lbl)

	var v_lbl := Label.new()
	v_lbl.add_theme_font_size_override(&"font_size", 13)
	v_lbl.add_theme_color_override(&"font_color", UIThemeHelper.GOLD_ACCENT)
	hdr.add_child(v_lbl)

	var sl := HSlider.new()
	sl.custom_minimum_size = Vector2(0, 24)
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value = val
	UIThemeHelper.style_hslider(sl)
	col.add_child(sl)

	return {"slider": sl, "value": v_lbl}


func select_button(key: String) -> void:
	if not _working_layout.has(key):
		return
	_selected_key = key
	_sync_toolbar_from_selected()
	for p in _proxies.values():
		(p as Control).queue_redraw()


func get_proxy_control(key: String) -> Control:
	return _proxies.get(key) as Control


func move_button_to_normalized(key: String, ax: float, ay: float) -> void:
	if not _working_layout.has(key):
		return
	var entry: Dictionary = _working_layout[key]
	var sc := float(entry["scale"])
	var rect_sz := _drag_canvas.size if _drag_canvas != null and _drag_canvas.size.x > 10.0 else Vector2(1280.0, 720.0)
	var half: Vector2 = (BUTTON_BASE_SIZES[key] as Vector2) * 0.5 * sc
	var px := clampf(ax * rect_sz.x, SAFE_MARGIN_PX + half.x, maxf(SAFE_MARGIN_PX + half.x, rect_sz.x - SAFE_MARGIN_PX - half.x))
	var py := clampf(ay * rect_sz.y, SAFE_MARGIN_PX + half.y, maxf(SAFE_MARGIN_PX + half.y, rect_sz.y - SAFE_MARGIN_PX - half.y))
	entry["anchor_x"] = px / maxf(rect_sz.x, 1.0)
	entry["anchor_y"] = py / maxf(rect_sz.y, 1.0)
	_apply_proxy_transform(key)


func _sync_toolbar_from_selected() -> void:
	if not _working_layout.has(_selected_key):
		return
	var entry: Dictionary = _working_layout[_selected_key]
	_syncing_ui = true
	_selected_label.text = "SELECTED: %s" % str(BUTTON_TITLES.get(_selected_key, _selected_key.to_upper()))
	var sc := float(entry["scale"])
	var op := float(entry["opacity"])
	size_slider.value = sc
	_size_val_label.text = "%.2fx" % sc
	opacity_slider.value = op
	_opacity_val_label.text = "%d%%" % int(roundf(op * 100.0))
	_syncing_ui = false


func _on_size_changed(val: float) -> void:
	if _syncing_ui or not _working_layout.has(_selected_key):
		return
	(_working_layout[_selected_key] as Dictionary)["scale"] = val
	_size_val_label.text = "%.2fx" % val
	# Re-clamp center inside margins if enlarged near border
	var entry: Dictionary = _working_layout[_selected_key]
	move_button_to_normalized(_selected_key, float(entry["anchor_x"]), float(entry["anchor_y"]))


func _on_opacity_changed(val: float) -> void:
	if _syncing_ui or not _working_layout.has(_selected_key):
		return
	(_working_layout[_selected_key] as Dictionary)["opacity"] = val
	_opacity_val_label.text = "%d%%" % int(roundf(val * 100.0))
	_apply_proxy_transform(_selected_key)


func _on_reset_layout() -> void:
	_working_layout = GameConfigManager._clone_default_hud_layout()
	_refresh_all_proxies()
	_sync_toolbar_from_selected()


func _on_cancel() -> void:
	_dragging_key = ""
	_dragging_touch_idx = -2
	_toolbar.modulate.a = 1.0
	visible = false
	editor_closed.emit(false)


func _on_save() -> void:
	_dragging_key = ""
	_dragging_touch_idx = -2
	_toolbar.modulate.a = 1.0
	if _game_config != null:
		_game_config.set_hud_layout(_working_layout)
	visible = false
	editor_closed.emit(true)


func _refresh_all_proxies() -> void:
	for key in GameConfigManager.HUD_LAYOUT_KEYS:
		_apply_proxy_transform(key)


func _apply_proxy_transform(key: String) -> void:
	var proxy := _proxies.get(key) as Control
	if proxy == null or not _working_layout.has(key):
		return
	var entry: Dictionary = _working_layout[key]
	var base_sz: Vector2 = BUTTON_BASE_SIZES[key]
	var ax := float(entry["anchor_x"])
	var ay := float(entry["anchor_y"])
	proxy.anchor_left = ax
	proxy.anchor_right = ax
	proxy.anchor_top = ay
	proxy.anchor_bottom = ay
	proxy.offset_left = -base_sz.x * 0.5
	proxy.offset_right = base_sz.x * 0.5
	proxy.offset_top = -base_sz.y * 0.5
	proxy.offset_bottom = base_sz.y * 0.5
	proxy.pivot_offset = base_sz * 0.5
	proxy.scale = Vector2.ONE * float(entry["scale"])
	proxy.modulate.a = float(entry["opacity"])
	proxy.queue_redraw()


func _input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventScreenTouch:
		var st := ev as InputEventScreenTouch
		if st.pressed and _dragging_touch_idx == -2:
			if _toolbar != null and _toolbar.visible and _toolbar.get_global_rect().has_point(st.position):
				return
			var keys := GameConfigManager.HUD_LAYOUT_KEYS
			for i in range(keys.size() - 1, -1, -1):
				var key: String = keys[i]
				var proxy := _proxies.get(key) as Control
				if proxy != null and proxy.visible and proxy.get_global_rect().has_point(st.position):
					select_button(key)
					_dragging_key = key
					_dragging_touch_idx = st.index
					_drag_offset = _proxy_center(key) - st.position
					_toolbar.modulate.a = 0.42
					get_viewport().set_input_as_handled()
					return
		elif not st.pressed and st.index == _dragging_touch_idx and not _dragging_key.is_empty():
			_dragging_key = ""
			_dragging_touch_idx = -2
			_toolbar.modulate.a = 1.0
			get_viewport().set_input_as_handled()
	elif ev is InputEventScreenDrag:
		var sd := ev as InputEventScreenDrag
		if not _dragging_key.is_empty() and sd.index == _dragging_touch_idx:
			_move_center_clamped(_dragging_key, sd.position + _drag_offset)
			get_viewport().set_input_as_handled()
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed and _dragging_touch_idx == -1 and not _dragging_key.is_empty():
			_dragging_key = ""
			_dragging_touch_idx = -2
			_toolbar.modulate.a = 1.0
			get_viewport().set_input_as_handled()
	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _dragging_touch_idx == -1 and not _dragging_key.is_empty():
			_move_center_clamped(_dragging_key, mm.position + _drag_offset)
			get_viewport().set_input_as_handled()


func _on_proxy_gui_input(key: String, ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and _dragging_touch_idx == -2:
			select_button(key)
			_dragging_key = key
			_dragging_touch_idx = -1
			var global_pt := (_proxies[key] as Control).get_global_transform_with_canvas() * mb.position
			_drag_offset = _proxy_center(key) - global_pt
			_toolbar.modulate.a = 0.42
			(_proxies[key] as Control).accept_event()


func _proxy_center(key: String) -> Vector2:
	var entry: Dictionary = _working_layout[key]
	var canvas_sz := _drag_canvas.size if _drag_canvas.size.x > 10.0 else Vector2(1280.0, 720.0)
	return Vector2(float(entry["anchor_x"]) * canvas_sz.x, float(entry["anchor_y"]) * canvas_sz.y)


func _move_center_clamped(key: String, center_px: Vector2) -> void:
	var canvas_sz := _drag_canvas.size if _drag_canvas.size.x > 10.0 else Vector2(1280.0, 720.0)
	move_button_to_normalized(key, center_px.x / maxf(canvas_sz.x, 1.0), center_px.y / maxf(canvas_sz.y, 1.0))


func _on_draw_safe_guide() -> void:
	var s := _safe_guide.size
	var r := Rect2(SAFE_MARGIN_PX, SAFE_MARGIN_PX, maxf(10.0, s.x - SAFE_MARGIN_PX * 2.0), maxf(10.0, s.y - SAFE_MARGIN_PX * 2.0))
	_safe_guide.draw_rect(r, Color(0.22, 0.74, 0.97, 0.28), false, 1.5)


func _on_draw_proxy(key: String) -> void:
	var proxy := _proxies[key] as Control
	var s := proxy.size
	var c := s * 0.5
	var selected := key == _selected_key

	if key == "gyro":
		var h := s.y
		var rad := minf(h * 0.48, s.x * 0.35)
		var pts := PackedVector2Array()
		for i in range(11):
			var a := PI * 0.5 + (PI * float(i) / 10.0)
			pts.append(Vector2(rad + cos(a) * (rad - 2.0), h * 0.5 + sin(a) * (rad - 2.0)))
		for i in range(11):
			var a := -PI * 0.5 + (PI * float(i) / 10.0)
			pts.append(Vector2(s.x - rad + cos(a) * (rad - 2.0), h * 0.5 + sin(a) * (rad - 2.0)))
		proxy.draw_colored_polygon(pts, Color(0.039, 0.082, 0.141, 0.86))
		var closed := PackedVector2Array()
		closed.append_array(pts)
		closed.append(pts[0])
		var ring_col := UIThemeHelper.GOLD_ACCENT if selected else UIThemeHelper.CYAN_GLOW
		if selected:
			proxy.draw_polyline(closed, Color(1.0, 0.86, 0.34, 0.38), 7.0, true)
		proxy.draw_polyline(closed, ring_col, 2.5, true)
	else:
		var radius := minf(s.x, s.y) * 0.45
		var fill := Color(0.55, 0.08, 0.08, 0.88) if key == "fire" else (Color(0.18, 0.14, 0.05, 0.86) if key == "reload" else Color(0.04, 0.14, 0.28, 0.86))
		var base_ring := UIThemeHelper.CRIMSON_GLOW if key == "fire" else (UIThemeHelper.GOLD_ACCENT if key == "reload" else UIThemeHelper.CYAN_GLOW)
		var ring := UIThemeHelper.GOLD_ACCENT if selected else base_ring
		proxy.draw_circle(c, radius, fill)
		if selected:
			proxy.draw_arc(c, radius + 5.0, 0.0, TAU, 40, Color(1.0, 0.86, 0.34, 0.42), 5.0, true)
		proxy.draw_arc(c, radius, 0.0, TAU, 40, ring, 3.0, true)

	var font := ThemeDB.fallback_font
	var font_sz := 14 if key in ["reload", "gyro"] else 16
	var label_txt: String = str(BUTTON_TITLES[key])
	var text_w := font.get_string_size(label_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, font_sz).x
	proxy.draw_string(font, c + Vector2(-text_w * 0.5, float(font_sz) * 0.35), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, UIThemeHelper.TEXT_WHITE)

# Uno Dos Tres Fight — экран события
class_name EventScreen extends Control

var _panel: PanelContainer


func _ready() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 10)
	root.add_child(margin)
	margin.add_child(TopBar.new())

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)

	_panel = UITheme.panel_box()
	_panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(_panel)

	GameState.state_changed.connect(_fill)
	_fill()


func _fill() -> void:
	var ev := Content.get_event_by_id(GameState.event_id)
	if ev.is_empty():
		return
	for c in _panel.get_children():
		c.queue_free()

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_panel.add_child(v)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(GlyphIcon.new(String(ev.icon), 34, UITheme.GOLD))
	head.add_child(UITheme.label(String(ev.name), 28, UITheme.GOLD, false, true))
	v.add_child(head)

	var text := UITheme.label(String(ev.text), 15)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(590, 0)
	v.add_child(text)

	if not bool(GameState.event_choice_made):
		var choices := VBoxContainer.new()
		choices.add_theme_constant_override("separation", 8)
		v.add_child(choices)
		var idx := 0
		for ch in ev.choices:
			choices.add_child(_choice_button(String(ch.label), String(ch.hint), idx))
			idx += 1
	else:
		var outcome_wrap := VBoxContainer.new()
		outcome_wrap.add_theme_constant_override("separation", 10)
		v.add_child(outcome_wrap)
		var oc := UITheme.label(GameState.event_outcome, 15, UITheme.BONE)
		oc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		oc.custom_minimum_size = Vector2(590, 0)
		outcome_wrap.add_child(oc)
		var btn := UITheme.gothic_button("Идти дальше", true)
		btn.custom_minimum_size = Vector2(200, 44)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.pressed.connect(func(): GameState.continue_event())
		outcome_wrap.add_child(btn)


func _choice_button(label_text: String, hint: String, idx: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(590, 62)
	b.add_theme_stylebox_override("normal", UITheme.sb(Color("1d150d"), UITheme.BORDER_COL, 10, 1, 10))
	b.add_theme_stylebox_override("hover", UITheme.sb(Color("2c2115"), Color(UITheme.GOLD.r, UITheme.GOLD.g, UITheme.GOLD.b, 0.5), 10, 1, 10))
	b.add_theme_stylebox_override("pressed", UITheme.sb(Color("17110b"), UITheme.BORDER_COL, 10, 1, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 12
	v.offset_right = -12
	v.offset_top = 8
	v.offset_bottom = -8
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_child(v)
	var l := UITheme.label(label_text, 16, UITheme.BONE, true)
	v.add_child(l)
	var h := UITheme.label(hint, 13, UITheme.MUTED)
	v.add_child(h)

	b.pressed.connect(func(): GameState.resolve_event(idx))
	return b

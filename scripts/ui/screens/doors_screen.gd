# Uno Dos Tres Fight — экран выбора двери после комнаты
class_name DoorsScreen extends Control

const DOOR_META := {
	"battle": {"label": "Бой", "sub": "Враг ждёт за столом", "icon": "swords", "col": Color("6d2a22")},
	"treasure": {"label": "Сокровище", "sub": "Чей-то забытый куш", "icon": "gem", "col": Color("6b5220")},
	"event": {"label": "Событие", "sub": "Тьма шепчет выбор", "icon": "scroll", "col": Color("2c4256")},
	"shop": {"label": "Торговец", "sub": "Лавка между этажами", "icon": "store", "col": Color("37532c")},
	"boss": {"label": "БОСС", "sub": "Хозяин этажа", "icon": "skull", "col": Color("401513")},
}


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

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	# --- шапка этажа ---
	var floor_name := UITheme.label("Этаж %d — %s" % [GameState.floor + 1, Content.FLOOR_NAMES[GameState.floor]], 26, UITheme.BONE, false, true)
	floor_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(floor_name)

	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 8)
	pips.alignment = BoxContainer.ALIGNMENT_CENTER
	var is_boss_room := GameState.room >= 4
	for i in 5:
		pips.add_child(_pip(i))
	v.add_child(pips)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 10)
	v.add_child(sp)

	# --- двери ---
	if is_boss_room:
		var whisper := UITheme.label("Дверь в конце коридора гудит. За ней — хозяин этого этажа.", 15, UITheme.MUTED)
		whisper.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(whisper)
		var boss_wrap := CenterContainer.new()
		boss_wrap.add_child(_door_button("boss"))
		v.add_child(boss_wrap)
	else:
		var question := UITheme.label("Три двери. Куда свернёт твоя ставка?", 16, UITheme.MUTED)
		question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(question)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 18)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		for d in GameState.doors:
			row.add_child(_door_button(String(d)))
		v.add_child(row)

	var sp2 := Control.new()
	sp2.custom_minimum_size = Vector2(0, 10)
	v.add_child(sp2)

	# --- статы ---
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_child(_chip("heart", Color("c96a55"), "%d/%d HP" % [GameState.hp, GameState.max_hp]))
	stats.add_child(_chip("coin", UITheme.GOLD, "%d монет" % GameState.coins))
	v.add_child(stats)


func _pip(i: int) -> Control:
	var is_boss := i == 4
	var done := i < GameState.room
	var current := i == GameState.room and not is_boss
	var box := PanelContainer.new()
	var sbf := UITheme.sb(Color("17110b"), UITheme.BORDER_COL, 8, 1, 0)
	if done:
		sbf.bg_color = Color("3a2d18")
		sbf.border_color = UITheme.GOLD
	elif current:
		sbf.bg_color = UITheme.GOLD
		sbf.border_color = UITheme.GOLD
	elif is_boss:
		sbf.border_color = UITheme.DANGER
	box.add_theme_stylebox_override("panel", sbf)
	box.custom_minimum_size = Vector2(28, 28)
	var inner := CenterContainer.new()
	if is_boss:
		inner.add_child(GlyphIcon.new("skull", 16, UITheme.DANGER if not done else UITheme.BONE))
	else:
		var col := Color("1a120a") if current else UITheme.MUTED
		inner.add_child(UITheme.label(str(i + 1), 13, col, true))
	box.add_child(inner)
	return box


func _door_button(kind: String) -> Button:
	var meta: Dictionary = DOOR_META[kind]
	var b := Button.new()
	b.custom_minimum_size = Vector2(180, 220)
	b.focus_mode = Control.FOCUS_NONE
	var hover_col := Color(meta.col.r + 0.09, meta.col.g + 0.09, meta.col.b + 0.09)
	b.add_theme_stylebox_override("normal", UITheme.sb(Color("17110b"), meta.col, 12, 2, 0))
	b.add_theme_stylebox_override("hover", UITheme.sb(hover_col, UITheme.GOLD, 12, 2, 0))
	b.add_theme_stylebox_override("pressed", UITheme.sb(Color("17110b"), meta.col, 12, 2, 0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10
	v.offset_right = -10
	v.offset_top = 18
	v.offset_bottom = -12
	v.add_theme_constant_override("separation", 8)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_child(v)

	var arch := CenterContainer.new()
	var arch_icon := GlyphIcon.new(String(meta.icon), 64, UITheme.BONE)
	arch.add_child(arch_icon)
	v.add_child(arch)

	var lbl := UITheme.label(String(meta.label), 20, UITheme.BONE, true, kind == "boss")
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if kind == "boss":
		lbl.add_theme_color_override("font_color", Color("e0a08e"))
	v.add_child(lbl)

	var sub := UITheme.label(String(meta.sub), 13, UITheme.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)

	b.pressed.connect(func(): GameState.choose_door(kind))
	return b


func _chip(icon: String, col: Color, text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.sb(Color("1a130c"), UITheme.BORDER_COL, 12, 1, 6))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	h.add_child(GlyphIcon.new(icon, 15, col))
	h.add_child(UITheme.label(text, 14, UITheme.BONE))
	return p

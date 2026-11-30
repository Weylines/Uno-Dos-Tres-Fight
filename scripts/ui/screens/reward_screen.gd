# Uno Dos Tres Fight — награда за бой
class_name RewardScreen extends Control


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
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	var title_text := "Босс павержен!" if GameState.reward_is_boss else "Враг повержен"
	var title := UITheme.label(title_text, 34, UITheme.GOLD, false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var enemy_def := Content.get_enemy_by_id(GameState.last_enemy_id)
	if not enemy_def.is_empty():
		var pc := CenterContainer.new()
		var pframe := PanelContainer.new()
		pframe.add_theme_stylebox_override("panel", UITheme.sb(Color("12100a"), UITheme.BORDER_COL, 10, 2, 3))
		var tex := load(Content.portrait_path(String(enemy_def.id)))
		if tex:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.custom_minimum_size = Vector2(90, 90)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			pframe.add_child(tr)
		pc.add_child(pframe)
		v.add_child(pc)

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(_chip("coin", UITheme.GOLD, "+%d монет" % GameState.reward_coins))
	line.add_child(_chip("heart", Color("8fd18f"), "+%d HP" % GameState.reward_heal))
	v.add_child(line)

	var q := UITheme.label("Выбери карту, чтобы добавить её в колоду:", 16, UITheme.BONE)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(q)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for c in GameState.reward_options:
		var cv := CardView.new(c, "xl")
		var card: Dictionary = c
		cv.pressed.connect(func(): GameState.pick_reward_card(card))
		var slot := PanelContainer.new()
		slot.add_theme_stylebox_override("panel", UITheme.sb(Color("12100a"), UITheme.BORDER_COL, 12, 1, 8))
		slot.add_child(cv)
		row.add_child(slot)


func _chip(icon: String, col: Color, text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.sb(Color("1a130c"), UITheme.BORDER_COL, 12, 1, 6))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	h.add_child(GlyphIcon.new(icon, 15, col))
	h.add_child(UITheme.label(text, 14, UITheme.BONE))
	return p

# Uno Dos Tres Fight — модальное окно колоды (и режим «срезать карту»)
class_name DeckModal extends Control


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var remove_mode := GameState.deck_remove_mode

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			GameState.close_deck())
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := UITheme.panel_box()
	panel.custom_minimum_size = Vector2(780, 0)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)

	var head := HBoxContainer.new()
	var title := "Выбери карту, которую срезать (14 монет)" if remove_mode else "Твоя колода — %d карт" % GameState.deck.size()
	head.add_child(UITheme.label(title, 20, UITheme.GOLD, false, true))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var close := UITheme.gothic_button("Закрыть", false, true)
	close.pressed.connect(func(): GameState.close_deck())
	head.add_child(close)
	v.add_child(head)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 340)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	for c in GameState.deck:
		var cv := CardView.new(c, "sm")
		if remove_mode:
			cv.tooltip_text = "Срезать карту"
			var card_id := String(c.id)
			cv.pressed.connect(func(): GameState.remove_card(card_id))
		grid.add_child(cv)

	v.add_child(UITheme.label("Реликвии", 17, UITheme.GOLD, true))
	var art_box := VBoxContainer.new()
	art_box.add_theme_constant_override("separation", 4)
	v.add_child(art_box)

	if GameState.artifacts.is_empty():
		art_box.add_child(UITheme.label("Пока ничего не найдено", 14, UITheme.MUTED))
	for id in GameState.artifacts:
		var a := Content.artifact_by_id(String(id))
		if a.is_empty():
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(GlyphIcon.new(String(a.icon), 18, UITheme.GOLD))
		var l := UITheme.label("", 14)
		l.text = "%s — %s" % [a.name, a.desc]
		row.add_child(l)
		art_box.add_child(row)

# Uno Dos Tres Fight — модальное окно правил
class_name RulesModal extends Control


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			GameState.toggle_rules(false))
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := UITheme.panel_box()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)

	var head := HBoxContainer.new()
	head.add_child(UITheme.label("Правила игры", 22, UITheme.GOLD, false, true))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var close := UITheme.gothic_button("Закрыть", false, true)
	close.pressed.connect(func(): GameState.toggle_rules(false))
	head.add_child(close)
	v.add_child(head)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 470)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	scroll.add_child(body)

	_para(body, "Ты спустился в подземелье-казино, где монстры играют в древние карты УНО за жизни. Каждый сыгранный сброс наносит урон противнику. Кто первым сбросит всю руку — выигрывает раунд, а проигравший платит «ставку»: урон, равный сумме очков оставшихся у него карт.")
	_head(body, "Ход")
	_para(body, "Играй карту того же цвета или того же типа/числа, что и верхняя карта сброса. Дикие карты можно играть всегда, и они задают новый цвет. Нечем играть — возьми карту из колоды; если она играбельная, можно сразу сыграть или оставить.")
	_head(body, "Карты")
	_li(body, "Числа 1–9 — урон равен числу.")
	_li(body, "Пропуск — 5 урона, враг пропускает ход.")
	_li(body, "Реверс — 4 урона, ты делаешь ещё один ход.")
	_li(body, "Возмездие +2 — 4 урона, враг берёт 2 карты.")
	_li(body, "Дикая — 2 урона, выбираешь цвет.")
	_li(body, "Дикая +4 — 8 урона, враг берёт 4 карты, выбираешь цвет.")
	_head(body, "УНО!")
	_para(body, "Когда в руке остаётся одна карта — крикни «УНО!» (большая кнопка). Тогда последняя карта нанесёт +3 урона. Забыл — штраф: берёшь 2 карты.")
	_head(body, "Подземелье")
	_para(body, "3 этажа по 4 комнаты и боссу. После каждой комнаты открываются 3 двери: бой, сокровище, событие или торговец. В боях ты получаешь карту в колоду и монеты. Монеты тратятся в лавке на карты, реликвии, лечение и удаление карт. Реликвии меняют правила в твою пользу. Умри — и ставка проиграна.")


func _head(parent: Control, text: String) -> void:
	parent.add_child(UITheme.label(text, 17, UITheme.GOLD, true))


func _para(parent: Control, text: String) -> void:
	var l := UITheme.label(text, 14)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(590, 0)
	parent.add_child(l)


func _li(parent: Control, text: String) -> void:
	var l := UITheme.label("• " + text, 14, UITheme.BONE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(570, 0)
	parent.add_child(l)

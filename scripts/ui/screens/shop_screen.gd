# Uno Dos Tres Fight — лавка торговца без лица
class_name ShopScreen extends Control

var _content: VBoxContainer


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

	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 10)
	center.add_child(_content)

	GameState.state_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if _content == null or GameState.shop.is_empty() or GameState.screen != "shop":
		return
	for c in _content.get_children():
		c.queue_free()
	var shop: Dictionary = GameState.shop

	_content.add_child(UITheme.label("Лавка торговца без лица", 30, UITheme.GOLD, false, true))

	var coins_row := HBoxContainer.new()
	coins_row.alignment = BoxContainer.ALIGNMENT_CENTER
	coins_row.add_theme_constant_override("separation", 6)
	coins_row.add_child(GlyphIcon.new("coin", 17, UITheme.GOLD))
	coins_row.add_child(UITheme.label("%d монет" % GameState.coins, 16, UITheme.BONE, true))
	_content.add_child(coins_row)

	# --- карты ---
	_content.add_child(_section_title("Карты в колоду"))
	var cards_row := HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 14)
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_child(cards_row)
	var idx := 0
	for offer in shop.cards:
		cards_row.add_child(_card_offer(offer, idx))
		idx += 1

	# --- реликвия ---
	var art_id := String(shop.artifact_id)
	if art_id != "":
		var artifact := Content.artifact_by_id(art_id)
		if not artifact.is_empty():
			_content.add_child(_section_title("Реликвия"))
			var panel := UITheme.panel_box()
			panel.custom_minimum_size = Vector2(460, 0)
			_content.add_child(panel)
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 12)
			panel.add_child(h)
			h.add_child(GlyphIcon.new(String(artifact.icon), 30, UITheme.GOLD))
			var tv := VBoxContainer.new()
			tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(tv)
			tv.add_child(UITheme.label(String(artifact.name), 17, UITheme.BONE, true))
			var dl := UITheme.label(String(artifact.desc), 13)
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tv.add_child(dl)
			var sold := bool(shop.artifact_sold)
			var price_btn := UITheme.gothic_button("Продано" if sold else "%d монет" % int(shop.artifact_price), false, true)
			price_btn.disabled = sold or GameState.coins < int(shop.artifact_price)
			price_btn.pressed.connect(func(): GameState.buy_artifact())
			h.add_child(price_btn)

	# --- услуги ---
	_content.add_child(_section_title("Услуги"))
	var services := HBoxContainer.new()
	services.add_theme_constant_override("separation", 10)
	services.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_child(services)

	var heal_btn := UITheme.gothic_button("Лечение +14 HP — 12 монет", false, true)
	heal_btn.disabled = bool(shop.heal_used) or GameState.hp >= GameState.max_hp or GameState.coins < 12
	heal_btn.pressed.connect(func(): GameState.buy_heal())
	services.add_child(heal_btn)

	var remove_btn := UITheme.gothic_button("Срезать карту — 14 монет", false, true)
	remove_btn.disabled = bool(shop.remove_used) or GameState.coins < 14
	remove_btn.pressed.connect(func(): GameState.open_deck_remove())
	services.add_child(remove_btn)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 6)
	_content.add_child(sp)

	var leave := UITheme.gothic_button("Уйти дальше")
	leave.custom_minimum_size = Vector2(200, 42)
	leave.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	leave.pressed.connect(func(): GameState.leave_shop())
	_content.add_child(leave)


func _section_title(text: String) -> Label:
	var l := UITheme.label(text, 18, UITheme.BONE, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _card_offer(offer: Dictionary, idx: int) -> PanelContainer:
	var sold := bool(offer.sold)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.sb(Color("12100a"), UITheme.BORDER_COL, 10, 1, 8))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	var cv := CardView.new(offer.card, "md")
	cv.dimmed = sold
	v.add_child(cv)
	var btn := UITheme.gothic_button("Продано" if sold else "%d монет" % int(offer.price), false, true)
	btn.disabled = sold or GameState.coins < int(offer.price)
	var i := idx
	btn.pressed.connect(func(): GameState.buy_card(i))
	v.add_child(btn)
	return p

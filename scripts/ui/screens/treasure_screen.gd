# Uno Dos Tres Fight — экран сокровища
class_name TreasureScreen extends Control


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

	var gemc := CenterContainer.new()
	gemc.add_child(GlyphIcon.new("gem", 64, UITheme.GOLD))
	v.add_child(gemc)

	var title := UITheme.label("Сокровище", 34, UITheme.GOLD, false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var artifact := Content.artifact_by_id(GameState.treasure_artifact)
	if not artifact.is_empty():
		var panel := UITheme.panel_box()
		panel.custom_minimum_size = Vector2(460, 0)
		v.add_child(panel)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		panel.add_child(h)
		h.add_child(GlyphIcon.new(String(artifact.icon), 30, UITheme.GOLD))
		var tv := VBoxContainer.new()
		h.add_child(tv)
		tv.add_child(UITheme.label(String(artifact.name), 18, UITheme.BONE, true))
		var dl := UITheme.label(String(artifact.desc), 14)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(dl)
	else:
		var empty := UITheme.label("Ключевые реликвии уже собраны — остались только монеты.", 15, UITheme.MUTED)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(empty)

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.sb(Color("1a130c"), UITheme.BORDER_COL, 12, 1, 6))
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 6)
	p.add_child(h2)
	h2.add_child(GlyphIcon.new("coin", 15, UITheme.GOLD))
	h2.add_child(UITheme.label("+%d монет" % GameState.treasure_coins, 14, UITheme.BONE))
	line.add_child(p)
	v.add_child(line)

	var btn := UITheme.gothic_button("Забрать", true)
	btn.custom_minimum_size = Vector2(200, 44)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func(): GameState.claim_treasure())
	v.add_child(btn)

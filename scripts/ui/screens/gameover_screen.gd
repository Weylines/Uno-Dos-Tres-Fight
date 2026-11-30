# Uno Dos Tres Fight — экран поражения
class_name GameOverScreen extends Control


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("0c0906")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	var iconc := CenterContainer.new()
	iconc.add_child(GlyphIcon.new("skull", 64, Color("c96a55")))
	v.add_child(iconc)

	var title := UITheme.label("СТАВКА ПРОИГРАНА", 44, Color("c96a55"), false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var flavor := UITheme.label("Твои карты ложатся на чужой стол. Крипта не помнит имён должников.", 15, UITheme.MUTED)
	flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(flavor)

	v.add_child(_stats_grid())
	v.add_child(_buttons("Новая игра"))


static func _stats_grid() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var floors_done := GameState.floor + (1 if GameState.floor < 3 else 0)
	var stats := [
		[str(GameState.enemies_slain), "врагов повержено"],
		[str(GameState.rounds_won_total), "раундов выиграно"],
		[str(GameState.damage_dealt_total), "урона нанесено"],
		[str(floors_done), "этажей пройдено"],
	]
	for s in stats:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UITheme.sb(Color("17110b"), UITheme.BORDER_COL, 10, 1, 10))
		p.custom_minimum_size = Vector2(150, 0)
		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 2)
		p.add_child(sv)
		var val := UITheme.label(s[0], 26, UITheme.GOLD, true)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(val)
		var lbl := UITheme.label(s[1], 12, UITheme.MUTED)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(lbl)
		row.add_child(p)
	return row


static func _buttons(main_text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var again := UITheme.gothic_button(main_text, true)
	again.custom_minimum_size = Vector2(190, 44)
	again.pressed.connect(func(): GameState.start_run())
	row.add_child(again)
	var menu := UITheme.gothic_button("В меню")
	menu.custom_minimum_size = Vector2(150, 44)
	menu.pressed.connect(func(): GameState.back_to_title())
	row.add_child(menu)
	return row

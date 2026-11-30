# Uno Dos Tres Fight — экран победы
class_name VictoryScreen extends Control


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
	iconc.add_child(GlyphIcon.new("gem", 64, UITheme.GOLD))
	v.add_child(iconc)

	var title := UITheme.label("ДОЛГ ВЫПЛАТЕН", 44, UITheme.GOLD, false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var flavor := UITheme.label("Джокер, Владыка Костей, склоняет голову. Ставка разыграна — и ты жив.\nПогасшие свечи крипты вздрагивают от последнего «УНО!».", 15, UITheme.MUTED)
	flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(flavor)

	v.add_child(GameOverScreen._stats_grid())
	v.add_child(GameOverScreen._buttons("Играть снова"))

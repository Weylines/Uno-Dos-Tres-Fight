# Uno Dos Tres Fight — титульный экран
class_name TitleScreen extends Control


func _ready() -> void:
        var bg := TextureRect.new()
        bg.texture = load("res://assets/title-bg.jpg")
        bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(bg)

        var grad := Gradient.new()
        grad.colors = PackedColorArray([Color(0, 0, 0, 0.84), Color(0, 0, 0, 0.42)])
        var gt := GradientTexture2D.new()
        gt.gradient = grad
        gt.fill_from = Vector2(0, 0)
        gt.fill_to = Vector2(0, 1)
        var shade := TextureRect.new()
        shade.texture = gt
        shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        shade.stretch_mode = TextureRect.STRETCH_SCALE
        shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(shade)

        var center := CenterContainer.new()
        center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        add_child(center)

        var v := VBoxContainer.new()
        v.add_theme_constant_override("separation", 8)
        v.alignment = BoxContainer.ALIGNMENT_CENTER
        center.add_child(v)

        var emc := CenterContainer.new()
        emc.add_child(GlyphIcon.new("bone", 76, UITheme.GOLD))
        v.add_child(emc)

        var title := UITheme.label("UNO DOS TRES FIGHT", 64, UITheme.GOLD, false, true)
        title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(title)

        var sub := UITheme.label("Карточный рогалик-дуэль на правилах УНО", 18, UITheme.MUTED)
        sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(sub)

        var sp := Control.new()
        sp.custom_minimum_size = Vector2(0, 20)
        v.add_child(sp)

        var start_btn := UITheme.gothic_button("Новый спуск", true)
        start_btn.custom_minimum_size = Vector2(280, 48)
        start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        start_btn.pressed.connect(func(): GameState.start_run())
        v.add_child(start_btn)

        if GameState.has_save:
                var cont_btn := UITheme.gothic_button("Продолжить спуск")
                cont_btn.custom_minimum_size = Vector2(280, 44)
                cont_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
                cont_btn.pressed.connect(func(): GameState.continue_run())
                v.add_child(cont_btn)

        var rules_btn := UITheme.gothic_button("Правила")
        rules_btn.custom_minimum_size = Vector2(280, 40)
        rules_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        rules_btn.pressed.connect(func(): GameState.toggle_rules(true))
        v.add_child(rules_btn)

        var sp2 := Control.new()
        sp2.custom_minimum_size = Vector2(0, 16)
        v.add_child(sp2)

        var footer := UITheme.label("3 этажа · 15 врагов · 11 реликвий · Godot-версия", 13, UITheme.MUTED)
        footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(footer)

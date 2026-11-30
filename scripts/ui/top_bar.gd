# Uno Dos Tres Fight — верхняя панель (HP, монеты, этаж, колода, реликвии)
class_name TopBar extends PanelContainer

var _hp_label: Label
var _coin_label: Label
var _floor_label: Label
var _deck_btn: Button
var _artifact_box: HBoxContainer


func _init() -> void:
        add_theme_stylebox_override("panel", UITheme.sb(Color("12100a"), UITheme.BORDER_COL, 8, 1, 8))


func _ready() -> void:
        var h := HBoxContainer.new()
        h.add_theme_constant_override("separation", 10)
        add_child(h)

        h.add_child(UITheme.label("UNO DOS TRES FIGHT", 15, UITheme.GOLD, false, true))
        _floor_label = UITheme.label("", 13, UITheme.MUTED)
        _floor_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        h.add_child(_floor_label)

        var sp := Control.new()
        sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        h.add_child(sp)

        var hp_pill := _pill()
        _pill_add(hp_pill, GlyphIcon.new("heart", 18, Color("c96a55")))
        _hp_label = UITheme.label("", 14, UITheme.BONE, true)
        _pill_add(hp_pill, _hp_label)
        h.add_child(hp_pill)

        var coin_pill := _pill()
        _pill_add(coin_pill, GlyphIcon.new("coin", 18, UITheme.GOLD))
        _coin_label = UITheme.label("", 14, UITheme.BONE, true)
        _pill_add(coin_pill, _coin_label)
        h.add_child(coin_pill)

        _deck_btn = UITheme.gothic_button("Колода", false, true)
        _deck_btn.tooltip_text = "Посмотреть колоду и реликвии"
        _deck_btn.pressed.connect(func(): GameState.apply({"show_deck": true}))
        h.add_child(_deck_btn)

        _artifact_box = HBoxContainer.new()
        _artifact_box.add_theme_constant_override("separation", 4)
        _artifact_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
        h.add_child(_artifact_box)

        var rules_btn := UITheme.gothic_button("?", false, true)
        rules_btn.custom_minimum_size = Vector2(34, 0)
        rules_btn.tooltip_text = "Правила игры"
        rules_btn.pressed.connect(func(): GameState.toggle_rules(not GameState.show_rules))
        h.add_child(rules_btn)

        GameState.state_changed.connect(_update)
        _update()


func _pill() -> PanelContainer:
        var p := PanelContainer.new()
        p.add_theme_stylebox_override("panel", UITheme.sb(Color("1a130c"), UITheme.BORDER_COL, 10, 1, 4))
        var hb := HBoxContainer.new()
        hb.add_theme_constant_override("separation", 6)
        p.add_child(hb)
        return p


func _pill_add(pill: PanelContainer, node: Node) -> void:
        pill.get_child(0).add_child(node)


func _update() -> void:
        var is_boss := GameState.room >= 4
        var sub := " · Логово босса" if is_boss else " · Комната %d/4" % (GameState.room + 1)
        _floor_label.text = "Этаж %d · %s%s" % [GameState.floor + 1, Content.FLOOR_NAMES[GameState.floor], sub]
        _hp_label.text = "%d/%d" % [GameState.hp, GameState.max_hp]
        _coin_label.text = str(GameState.coins)
        _deck_btn.text = "Колода (%d)" % GameState.deck.size()
        for c in _artifact_box.get_children():
                c.queue_free()
        for id in GameState.artifacts:
                var a := Content.artifact_by_id(String(id))
                if a.is_empty():
                        continue
                var g := GlyphIcon.new(String(a.icon), 18, UITheme.GOLD)
                g.tooltip_text = "%s — %s" % [a.name, a.desc]
                _artifact_box.add_child(g)

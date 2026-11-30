# Uno Dos Tres Fight — боевой экран: дуэль на картах УНО
class_name BattleScreen extends Control

var pending_wild: Dictionary = {}
var _gen := 0
var _enemy_busy := false

var _enemy_name: Label
var _enemy_title: Label
var _enemy_quote: Label
var _enemy_portrait: TextureRect
var _enemy_hp_bar: ProgressBar
var _enemy_hp_text: Label
var _stun_label: Label
var _enemy_hand_box: HBoxContainer
var _draw_pile_back: CardBack
var _discard_slot: Control
var _discard_caption: Label
var _round_label: Label
var _banner: Label
var _player_hp_bar: ProgressBar
var _player_hp_text: Label
var _artifact_box: HBoxContainer
var _hand_box: HBoxContainer
var _uno_btn: Button
var _draw_btn: Button
var _keep_btn: Button
var _turn_hint: Label
var _log_list: VBoxContainer
var _overlay_host: Control


func _ready() -> void:
        _build()
        GameState.state_changed.connect(_refresh)
        _refresh()
        if not GameState.smoke:
                _maybe_enemy_loop()


func _exit_tree() -> void:
        _gen += 1


func _duel() -> Dictionary:
        return GameState.duel


func _is_player_turn() -> bool:
        var d := _duel()
        return not d.is_empty() and String(d.turn) == "player" and String(d.phase) == "playing"


# ==================== ПОСТРОЕНИЕ ====================

func _build() -> void:
        var margin := MarginContainer.new()
        margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        margin.add_theme_constant_override("margin_left", 10)
        margin.add_theme_constant_override("margin_right", 10)
        margin.add_theme_constant_override("margin_top", 10)
        margin.add_theme_constant_override("margin_bottom", 10)
        add_child(margin)

        var hbox := HBoxContainer.new()
        hbox.add_theme_constant_override("separation", 10)
        margin.add_child(hbox)

        var main := VBoxContainer.new()
        main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        main.size_flags_vertical = Control.SIZE_EXPAND_FILL
        main.add_theme_constant_override("separation", 8)
        hbox.add_child(main)

        # --- враг ---
        var enemy_panel := UITheme.panel_box()
        main.add_child(enemy_panel)
        var erow := HBoxContainer.new()
        erow.add_theme_constant_override("separation", 14)
        enemy_panel.add_child(erow)

        var pframe := PanelContainer.new()
        pframe.add_theme_stylebox_override("panel", UITheme.sb(Color("12100a"), UITheme.BORDER_COL, 10, 2, 3))
        _enemy_portrait = TextureRect.new()
        _enemy_portrait.custom_minimum_size = Vector2(100, 100)
        _enemy_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        _enemy_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        _enemy_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
        pframe.add_child(_enemy_portrait)
        erow.add_child(pframe)

        var etext := VBoxContainer.new()
        etext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        etext.add_theme_constant_override("separation", 2)
        erow.add_child(etext)
        _enemy_name = UITheme.label("", 20, UITheme.BONE, true)
        _enemy_title = UITheme.label("", 13, UITheme.MUTED)
        _enemy_quote = UITheme.label("", 13, Color("b39867"))
        etext.add_child(_enemy_name)
        etext.add_child(_enemy_title)
        etext.add_child(_enemy_quote)
        var hpb := HBoxContainer.new()
        hpb.add_theme_constant_override("separation", 8)
        _enemy_hp_bar = UITheme.hp_bar(UITheme.DANGER, 210)
        _enemy_hp_text = UITheme.label("", 13, UITheme.BONE, true)
        _stun_label = UITheme.label("", 12, Color("b39ddb"), true)
        hpb.add_child(_enemy_hp_bar)
        hpb.add_child(_enemy_hp_text)
        hpb.add_child(_stun_label)
        etext.add_child(hpb)

        var esp := Control.new()
        esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        erow.add_child(esp)

        var ehand := VBoxContainer.new()
        ehand.add_theme_constant_override("separation", 4)
        erow.add_child(ehand)
        var ehand_label := UITheme.label("Рука врага", 12, UITheme.MUTED)
        ehand_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        ehand.add_child(ehand_label)
        _enemy_hand_box = HBoxContainer.new()
        _enemy_hand_box.add_theme_constant_override("separation", -10)
        ehand.add_child(_enemy_hand_box)

        # --- стол ---
        var table := UITheme.panel_box()
        main.add_child(table)
        var tc := CenterContainer.new()
        tc.size_flags_vertical = Control.SIZE_EXPAND_FILL
        table.add_child(tc)
        var trow := HBoxContainer.new()
        trow.add_theme_constant_override("separation", 28)
        trow.alignment = BoxContainer.ALIGNMENT_CENTER
        tc.add_child(trow)

        var pile_v := VBoxContainer.new()
        pile_v.add_theme_constant_override("separation", 4)
        pile_v.alignment = BoxContainer.ALIGNMENT_CENTER
        _draw_pile_back = CardBack.new("md")
        pile_v.add_child(_draw_pile_back)
        var pile_cap := UITheme.label("Колода", 12, UITheme.MUTED)
        pile_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        pile_v.add_child(pile_cap)
        trow.add_child(pile_v)

        var disc_v := VBoxContainer.new()
        disc_v.add_theme_constant_override("separation", 4)
        disc_v.alignment = BoxContainer.ALIGNMENT_CENTER
        _discard_slot = CenterContainer.new()
        _discard_slot.custom_minimum_size = Vector2(112, 168)
        disc_v.add_child(_discard_slot)
        _discard_caption = UITheme.label("Сброс", 12, UITheme.MUTED)
        _discard_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        disc_v.add_child(_discard_caption)
        trow.add_child(disc_v)

        var mid_v := VBoxContainer.new()
        mid_v.add_theme_constant_override("separation", 6)
        mid_v.alignment = BoxContainer.ALIGNMENT_CENTER
        mid_v.custom_minimum_size = Vector2(210, 0)
        _round_label = UITheme.label("", 17, UITheme.GOLD, true)
        _round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _banner = UITheme.label("", 14, UITheme.BONE)
        _banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        _banner.custom_minimum_size = Vector2(210, 0)
        mid_v.add_child(_round_label)
        mid_v.add_child(_banner)
        trow.add_child(mid_v)

        # --- игрок ---
        var player_panel := UITheme.panel_box()
        main.add_child(player_panel)
        var pv := VBoxContainer.new()
        pv.add_theme_constant_override("separation", 6)
        player_panel.add_child(pv)

        var prow := HBoxContainer.new()
        prow.add_theme_constant_override("separation", 10)
        pv.add_child(prow)
        _player_hp_bar = UITheme.hp_bar(Color("5e8a4e"), 220)
        _player_hp_text = UITheme.label("", 13, UITheme.BONE, true)
        prow.add_child(_player_hp_bar)
        prow.add_child(_player_hp_text)
        var psp := Control.new()
        psp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        prow.add_child(psp)
        _artifact_box = HBoxContainer.new()
        _artifact_box.add_theme_constant_override("separation", 4)
        prow.add_child(_artifact_box)

        var hand_scroll := ScrollContainer.new()
        hand_scroll.custom_minimum_size = Vector2(0, 178)
        hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
        hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
        pv.add_child(hand_scroll)
        _hand_box = HBoxContainer.new()
        _hand_box.add_theme_constant_override("separation", -34)
        hand_scroll.add_child(_hand_box)

        var controls := HBoxContainer.new()
        controls.add_theme_constant_override("separation", 10)
        controls.alignment = BoxContainer.ALIGNMENT_CENTER
        pv.add_child(controls)
        _uno_btn = UITheme.gothic_button("УНО!", true)
        _uno_btn.custom_minimum_size = Vector2(120, 42)
        _uno_btn.visible = false
        _uno_btn.pressed.connect(func(): GameState.call_uno())
        controls.add_child(_uno_btn)
        _draw_btn = UITheme.gothic_button("Взять карту")
        _draw_btn.custom_minimum_size = Vector2(150, 40)
        _draw_btn.pressed.connect(func():
                if not GameState.smoke and _is_player_turn():
                        GameState.player_draw_card())
        controls.add_child(_draw_btn)
        _keep_btn = UITheme.gothic_button("Оставить и завершить ход")
        _keep_btn.custom_minimum_size = Vector2(210, 40)
        _keep_btn.visible = false
        _keep_btn.pressed.connect(func(): GameState.player_keep_drawn())
        controls.add_child(_keep_btn)
        _turn_hint = UITheme.label("", 14, UITheme.MUTED, true)
        controls.add_child(_turn_hint)

        # --- журнал ---
        var log_panel := UITheme.panel_box()
        log_panel.custom_minimum_size = Vector2(278, 0)
        hbox.add_child(log_panel)
        var lv := VBoxContainer.new()
        lv.add_theme_constant_override("separation", 6)
        log_panel.add_child(lv)
        lv.add_child(UITheme.label("Журнал", 16, UITheme.GOLD, true))
        var log_scroll := ScrollContainer.new()
        log_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
        log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
        lv.add_child(log_scroll)
        _log_list = VBoxContainer.new()
        _log_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        _log_list.add_theme_constant_override("separation", 3)
        log_scroll.add_child(_log_list)

        # --- оверлеи ---
        _overlay_host = Control.new()
        _overlay_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        _overlay_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(_overlay_host)


# ==================== ОБНОВЛЕНИЕ ====================

func _refresh() -> void:
        var d := _duel()
        if d.is_empty():
                return
        var edef := Content.get_enemy_by_id(String(d.enemy_id))

        if not edef.is_empty():
                _enemy_name.text = String(edef.name)
                _enemy_title.text = String(edef.title)
                _enemy_quote.text = String(edef.quote)
                var tex := load(Content.portrait_path(String(edef.id)))
                if tex:
                        _enemy_portrait.texture = tex

        _enemy_hp_bar.max_value = int(d.enemy_max_hp)
        _enemy_hp_bar.value = int(d.enemy_hp)
        _enemy_hp_text.text = "%d/%d" % [int(d.enemy_hp), int(d.enemy_max_hp)]
        var stun := int(d.enemy_stun)
        _stun_label.text = "оглушён: %d" % stun if stun > 0 else ""
        _stun_label.visible = stun > 0

        for c in _enemy_hand_box.get_children():
                c.queue_free()
        var n: int = d.enemy_hand.size()
        for i in n:
                var back := CardBack.new("xs")
                back.rotation_degrees = (i - (n - 1) / 2.0) * 5.0
                back.pivot_offset = Vector2(17, 25)
                _enemy_hand_box.add_child(back)

        _draw_pile_back.set_count(d.player_draw_pile.size())

        var disc: Array = d.discard
        for c in _discard_slot.get_children():
                c.queue_free()
        if not disc.is_empty():
                var top: Dictionary = disc[disc.size() - 1]
                var cv := CardView.new(top, "lg")
                if String(top.color) == "wild":
                        cv.active_color = String(d.active_color)
                cv.tooltip_text = "Активный цвет: %s" % Cards.COLOR_NAMES[String(d.active_color)] if String(top.color) == "wild" else ""
                _discard_slot.add_child(cv)
                _discard_caption.text = "Сброс · цвет: %s" % Cards.COLOR_NAMES[String(d.active_color)]
        else:
                _discard_caption.text = "Сброс пуст"

        _round_label.text = "Раунд %d" % int(d.round)
        var banner_text := ""
        for entry in d.log:
                if String(entry.kind) == "round":
                        banner_text = String(entry.text)
        _banner.text = banner_text

        _player_hp_bar.max_value = int(d.player_max_hp)
        _player_hp_bar.value = int(d.player_hp)
        _player_hp_text.text = "%d/%d" % [int(d.player_hp), int(d.player_max_hp)]

        for c in _artifact_box.get_children():
                c.queue_free()
        for id in GameState.artifacts:
                var a := Content.artifact_by_id(String(id))
                if a.is_empty():
                        continue
                var g := GlyphIcon.new(String(a.icon), 17, UITheme.GOLD)
                g.tooltip_text = "%s — %s" % [a.name, a.desc]
                _artifact_box.add_child(g)

        # --- рука ---
        for c in _hand_box.get_children():
                c.queue_free()
        var hand: Array = d.player_hand
        var playable: Array = []
        if _is_player_turn():
                playable = DuelEngine.playable_cards(d)
        var play_ids := {}
        for p in playable:
                play_ids[String(p.id)] = true
        var cnt := hand.size()
        for i in cnt:
                var c2: Dictionary = hand[i]
                var wrapper := MarginContainer.new()
                wrapper.add_theme_constant_override("margin_top", int(absf(i - (cnt - 1) / 2.0) * 5.0))
                var cv2 := CardView.new(c2, "lg")
                cv2.playable = _is_player_turn() and play_ids.has(String(c2.id))
                cv2.dimmed = _is_player_turn() and not play_ids.has(String(c2.id))
                cv2.rotation_degrees = (i - (cnt - 1) / 2.0) * 2.4
                cv2.pivot_offset = Vector2(54, 162)
                var card_id := String(c2.id)
                cv2.pressed.connect(func(): _on_card_pressed(card_id))
                if card_id == String(d.drawn_card_id):
                        cv2.tooltip_text = "Только что взятая карта"
                wrapper.add_child(cv2)
                _hand_box.add_child(wrapper)

        # --- кнопки ---
        var pt := _is_player_turn()
        _uno_btn.visible = bool(d.uno_pending) and pt
        _keep_btn.visible = pt and String(d.drawn_card_id) != "" and not bool(d.uno_pending)
        _draw_btn.disabled = not pt or not pending_wild.is_empty()
        _draw_btn.visible = pt
        _turn_hint.text = "Ход врага..." if (String(d.phase) == "playing" and String(d.turn) == "enemy") else ""

        # --- журнал ---
        for c in _log_list.get_children():
                c.queue_free()
        var entries: Array = d.log.slice(maxi(0, d.log.size() - 14))
        entries.reverse()
        var colors := {"player": UITheme.GOLD, "enemy": Color("c96a55"), "system": UITheme.MUTED, "round": UITheme.BONE}
        for entry in entries:
                var l := UITheme.label(String(entry.text), 12, colors[String(entry.kind)])
                l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
                _log_list.add_child(l)

        _refresh_overlays()
        if not GameState.smoke:
                _spawn_floaters()


func _refresh_overlays() -> void:
        for c in _overlay_host.get_children():
                c.queue_free()
        var d := _duel()
        if d.is_empty():
                return
        if String(d.phase) == "win":
                _overlay_host.add_child(_end_overlay("Враг повержен!", "%s отдаёт долг и добычу." % _enemy_name.text, "Забрать добычу", func(): GameState.claim_battle_rewards()))
        elif String(d.phase) == "lose":
                _overlay_host.add_child(_end_overlay("Ставка проиграна...", "%s забирает всё, что у тебя было." % _enemy_name.text, "Принять судьбу", func(): GameState.accept_defeat()))
        elif not pending_wild.is_empty():
                _overlay_host.add_child(_wild_picker())


func _end_overlay(title: String, sub: String, btn_text: String, action: Callable) -> Control:
        var layer := _dim_layer()
        var center := CenterContainer.new()
        center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        center.mouse_filter = Control.MOUSE_FILTER_IGNORE
        layer.add_child(center)
        var v := VBoxContainer.new()
        v.add_theme_constant_override("separation", 12)
        v.alignment = BoxContainer.ALIGNMENT_CENTER
        center.add_child(v)
        var t := UITheme.label(title, 42, UITheme.GOLD if title == "Враг повержен!" else Color("c96a55"), false, true)
        t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(t)
        var s := UITheme.label(sub, 16, UITheme.MUTED)
        s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(s)
        var sp := Control.new()
        sp.custom_minimum_size = Vector2(0, 8)
        v.add_child(sp)
        var b := UITheme.gothic_button(btn_text, true)
        b.custom_minimum_size = Vector2(220, 46)
        b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        b.pressed.connect(action)
        v.add_child(b)
        return layer


func _wild_picker() -> Control:
        var layer := _dim_layer()
        layer.gui_input.connect(func(ev: InputEvent):
                if ev is InputEventMouseButton and ev.pressed:
                        pending_wild = {}
                        _refresh_overlays())
        var center := CenterContainer.new()
        center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        center.mouse_filter = Control.MOUSE_FILTER_IGNORE
        layer.add_child(center)
        var panel := UITheme.panel_box()
        panel.custom_minimum_size = Vector2(420, 0)
        center.add_child(panel)
        var v := VBoxContainer.new()
        v.add_theme_constant_override("separation", 12)
        panel.add_child(v)
        var t := UITheme.label("Выбери цвет", 22, UITheme.GOLD, false, true)
        t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        v.add_child(t)
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 10)
        row.alignment = BoxContainer.ALIGNMENT_CENTER
        v.add_child(row)
        for col in Cards.COLORS:
                var b := UITheme.gothic_button(Cards.COLOR_NAMES[col])
                var face: Dictionary = CardView.FACE[col]
                for st in ["normal", "hover", "pressed"]:
                        var sbf := UITheme.sb(face.base if st == "normal" else face.dark, face.ink, 8, 2, 10)
                        b.add_theme_stylebox_override(st, sbf)
                var c := String(col)
                b.pressed.connect(func(): _choose_color(c))
                row.add_child(b)
        return layer


func _dim_layer() -> Control:
        var layer := Control.new()
        layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        layer.mouse_filter = Control.MOUSE_FILTER_STOP
        var dim := ColorRect.new()
        dim.color = Color(0, 0, 0, 0.62)
        dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        layer.add_child(dim)
        return layer


func _choose_color(col: String) -> void:
        if pending_wild.is_empty():
                return
        var cid := String(pending_wild.id)
        pending_wild = {}
        GameState.player_play_card(cid, col)


func _on_card_pressed(card_id: String) -> void:
        if not _is_player_turn() or not pending_wild.is_empty():
                return
        var d := _duel()
        var card := {}
        for c in d.player_hand:
                if String(c.id) == card_id:
                        card = c
                        break
        if card.is_empty():
                return
        var playable := DuelEngine.playable_cards(d)
        var ok := false
        for p in playable:
                if String(p.id) == card_id:
                        ok = true
                        break
        if not ok:
                return
        if String(card.color) == "wild":
                pending_wild = card
                _refresh_overlays()
                return
        GameState.player_play_card(card_id, "")


# ==================== ХОД ВРАГА ====================

func _maybe_enemy_loop() -> void:
        var d := _duel()
        if d.is_empty() or String(d.phase) != "playing" or String(d.turn) != "enemy":
                return
        if _enemy_busy:
                return
        _enemy_busy = true
        _run_enemy_loop()


func _run_enemy_loop() -> void:
        var gen := _gen
        while gen == _gen:
                await get_tree().create_timer(1.05).timeout
                if gen != _gen or not is_inside_tree():
                        _enemy_busy = false
                        return
                var d := _duel()
                if d.is_empty() or String(d.phase) != "playing" or String(d.turn) != "enemy":
                        break
                GameState.enemy_step()
        _enemy_busy = false


# ==================== ВСПЛЫВАШКИ ====================

const TONE_COLORS := {
        "damage": Color("ff9b8b"),
        "heal": Color("8fd18f"),
        "draw": Color("d8b25a"),
        "stun": Color("b39ddb"),
        "info": Color("efe4c8"),
}


func _spawn_floaters() -> void:
        var d := _duel()
        if d.is_empty():
                return
        for f in d.floaters:
                var l := UITheme.label(String(f.text), 22, TONE_COLORS[String(f.tone)], true)
                l.z_index = 50
                var base_y := 130.0 if String(f.target) == "enemy" else 430.0
                var base_x := 150.0 + randf() * 70.0
                l.position = Vector2(base_x, base_y)
                add_child(l)
                var tw := create_tween()
                tw.set_parallel(true)
                tw.tween_property(l, "position:y", base_y - 54.0, 1.15).set_ease(Tween.EASE_OUT)
                tw.tween_property(l, "modulate:a", 0.0, 1.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
                tw.chain().tween_callback(l.queue_free)

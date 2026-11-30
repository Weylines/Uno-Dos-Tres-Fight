# Uno Dos Tres Fight — корневой контроллер: смена экранов и оверлеи
extends Control

const SCREENS := {
        "title": preload("res://scripts/ui/screens/title_screen.gd"),
        "doors": preload("res://scripts/ui/screens/doors_screen.gd"),
        "battle": preload("res://scripts/ui/screens/battle_screen.gd"),
        "reward": preload("res://scripts/ui/screens/reward_screen.gd"),
        "treasure": preload("res://scripts/ui/screens/treasure_screen.gd"),
        "event": preload("res://scripts/ui/screens/event_screen.gd"),
        "shop": preload("res://scripts/ui/screens/shop_screen.gd"),
        "gameover": preload("res://scripts/ui/screens/gameover_screen.gd"),
        "victory": preload("res://scripts/ui/screens/victory_screen.gd"),
}

var _screen: Control = null
var _screen_name := ""
var _overlay_host: Control


func _ready() -> void:
        theme = UITheme.build_theme()
        GameState.smoke = "--smoke" in OS.get_cmdline_user_args()
        GameState.screen_changed.connect(_on_screen_changed)
        GameState.state_changed.connect(_refresh_overlay)
        _overlay_host = Control.new()
        _overlay_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        _overlay_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(_overlay_host)
        _goto(GameState.screen)
        _refresh_overlay()
        if GameState.smoke:
                Smoke.run(self)
        if "--shots" in OS.get_cmdline_user_args():
                Shots.run(self)


func _on_screen_changed(sname: String) -> void:
        if sname == _screen_name:
                return
        _goto(sname)


func _goto(sname: String) -> void:
        _screen_name = sname
        if _screen != null:
                _screen.queue_free()
                _screen = null
        if not SCREENS.has(sname):
                return
        var inst: Control = SCREENS[sname].new()
        inst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        add_child(inst)
        _screen = inst


func _refresh_overlay() -> void:
        for c in _overlay_host.get_children():
                c.queue_free()
        if GameState.show_rules:
                _overlay_host.add_child(_mk_overlay(RulesModal))
        elif GameState.show_deck:
                _overlay_host.add_child(_mk_overlay(DeckModal))


func _mk_overlay(script_obj) -> Control:
        var inst: Control = script_obj.new()
        inst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        return inst

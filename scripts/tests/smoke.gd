# Uno Dos Tres Fight — headless-проверка логики и экранов (запуск: godot --headless --path . -- --smoke)
class_name Smoke


static func run(main: Control) -> void:
        seed(12345)
        var ok := true
        print("SMOKE: проверка правил УНО...")
        ok = _test_rules() and ok
        print("SMOKE: 45 симуляций дуэлей...")
        ok = await _test_duels(main) and ok
        print("SMOKE: полный прогон забега...")
        ok = await _test_full_run(main) and ok
        print("SMOKE: экраны-финалы и модалки...")
        ok = await _test_gameover_and_modals(main) and ok
        print("SMOKE_RESULT: %s" % ("OK" if ok else "FAIL"))
        main.get_tree().quit(0 if ok else 1)


static func _fail(msg: String) -> void:
        push_error("SMOKE FAIL: " + msg)
        print("SMOKE FAIL: ", msg)


static func _c(color: String, value: int) -> Dictionary:
        return {"id": "t%d" % value, "color": color, "kind": "number", "value": value}


static func _cs(color: String, kind: String) -> Dictionary:
        return {"id": "t", "color": color, "kind": kind, "value": 0}


static func _test_rules() -> bool:
        var ok := true
        # числовые карты
        if not DuelEngine.can_play(_c("red", 5), _c("red", 5), "red"):
                ok = false; _fail("красная 5 на красной 5 должна быть играбельна")
        if not DuelEngine.can_play(_c("red", 5), _c("blue", 5), "blue"):
                ok = false; _fail("красная 5 на синей 5 — играбельна по числу")
        if DuelEngine.can_play(_c("red", 5), _c("blue", 7), "blue"):
                ok = false; _fail("красная 5 на синей 7 не должна быть играбельна")
        if not DuelEngine.can_play(_c("red", 7), _cs("wild", "wild"), "red"):
                ok = false; _fail("карта активного цвета на дикой — играбельна")
        if DuelEngine.can_play(_c("blue", 7), _cs("wild", "wild"), "red"):
                ok = false; _fail("синяя 7 на дикой с активным красным не должна быть играбельна")
        # типы
        if not DuelEngine.can_play(_cs("blue", "skip"), _cs("red", "skip"), "red"):
                ok = false; _fail("пропуск на пропуске — играбелен по типу")
        if DuelEngine.can_play(_cs("blue", "draw2"), _cs("red", "skip"), "red"):
                ok = false; _fail("разные типы не играбельны")
        if not DuelEngine.can_play(_cs("red", "skip"), _c("red", 3), "red"):
                ok = false; _fail("пропуск по цвету — играбелен")
        # дикие
        if not DuelEngine.can_play(_cs("wild", "wild"), _c("green", 1), "green"):
                ok = false; _fail("дикая всегда играбельна")
        if not DuelEngine.can_play(_cs("wild", "wild4"), _c("green", 1), "green"):
                ok = false; _fail("дикая +4 всегда играбельна")
        # урон и очки
        if Cards.card_base_damage(make_zero()) != 1:
                ok = false; _fail("число 0 наносит 1 урона")
        if Cards.card_base_damage(_cs("wild", "wild4")) != 8:
                ok = false; _fail("дикая +4 наносит 8 урона")
        if Cards.card_score_value(_cs("wild", "wild")) != 3:
                ok = false; _fail("дикая стоит 3 очка")
        if Cards.starting_deck().size() != 29:
                ok = false; _fail("стартовая колода должна содержать 29 карт")
        return ok


static func make_zero() -> Dictionary:
        return {"id": "z", "color": "red", "kind": "number", "value": 0}


static func _test_duels(main: Control) -> bool:
        var ok := true
        var all_artifacts := ["rat_fang", "amber_decoy", "dead_wallet", "torn_deck", "blacklist",
                "dealer_cloak", "blood_stake", "joker_eye", "copper_bell", "bone_trump", "joker_heart"]
        for i in 45:
                var enemy: Dictionary = Content.FLOOR_ENEMIES[i % 3][i % 4]
                var artifacts := all_artifacts if i >= 30 else []
                var d := DuelEngine.start_duel(Cards.starting_deck(), enemy, 75, 75, artifacts)
                var guard := 0
                while String(d.phase) == "playing" and guard < 3000:
                        guard += 1
                        if String(d.turn) == "player":
                                if bool(d.uno_pending) and randf() < 0.6:
                                        d = DuelEngine.call_uno(d)
                                        continue
                                var play := DuelEngine.playable_cards(d)
                                if play.size() > 0 and randf() < 0.85:
                                        var c: Dictionary = play[randi() % play.size()]
                                        var col := String(d.active_color)
                                        if String(c.color) == "wild":
                                                col = DuelEngine.common_color(d.player_hand)
                                        d = DuelEngine.player_play_card(d, String(c.id), col, artifacts)
                                elif String(d.drawn_card_id) != "":
                                        d = DuelEngine.player_keep_drawn(d, artifacts)
                                else:
                                        d = DuelEngine.player_draw_card(d, artifacts)
                        else:
                                d = DuelEngine.enemy_step(d, artifacts)
                if String(d.phase) != "win" and String(d.phase) != "lose":
                        ok = false
                        _fail("дуэль %d (%s) не завершилась за 3000 шагов" % [i, String(enemy.id)])
                elif int(d.player_hp) < 0 or int(d.enemy_hp) < 0:
                        ok = false
                        _fail("дуэль %d: отрицательное HP" % i)
        await main.get_tree().process_frame
        return ok


static func _test_full_run(main: Control) -> bool:
        var ok := true
        GameState.start_run()
        GameState.max_hp = 400
        GameState.hp = 400
        var door_cycle := ["battle", "treasure", "event", "shop"]
        var steps := 0
        var save_checked := false
        while steps < 400:
                steps += 1
                await main.get_tree().process_frame
                match GameState.screen:
                        "victory":
                                break
                        "gameover":
                                ok = false
                                _fail("забег завершился поражением — с повышенным HP этого быть не должно")
                                break
                        "doors":
                                # проверка сохранения на 2-м этаже
                                if not save_checked and GameState.floor == 1:
                                        save_checked = true
                                        GameState._persist()
                                        var fa := FileAccess.open(GameState.SAVE_PATH, FileAccess.READ)
                                        if fa == null:
                                                ok = false
                                                _fail("файл сохранения не найден")
                                        else:
                                                var parsed = JSON.parse_string(fa.get_as_text())
                                                if not (parsed is Dictionary) or parsed.get("deck", []).size() != GameState.deck.size():
                                                        ok = false
                                                        _fail("сохранение не совпадает с состоянием")
                                var kind := ""
                                if GameState.doors.size() == 1 and String(GameState.doors[0]) == "boss":
                                        kind = "boss"
                                else:
                                        var pref: String = door_cycle[steps % door_cycle.size()]
                                        for dd in GameState.doors:
                                                if String(dd) == pref:
                                                        kind = pref
                                                        break
                                        if kind == "":
                                                kind = String(GameState.doors[0])
                                GameState.choose_door(kind)
                        "battle":
                                await _sim_battle_in_state(main)
                        "reward":
                                if GameState.reward_options.is_empty():
                                        ok = false
                                        _fail("награда без вариантов карт")
                                        break
                                GameState.pick_reward_card(GameState.reward_options[0])
                        "treasure":
                                GameState.claim_treasure()
                        "event":
                                if not bool(GameState.event_choice_made):
                                        GameState.resolve_event(steps % 2)
                                else:
                                        GameState.continue_event()
                        "shop":
                                var shop: Dictionary = GameState.shop
                                if not shop.cards.is_empty() and not bool(shop.cards[0].sold) and GameState.coins >= int(shop.cards[0].price):
                                        GameState.buy_card(0)
                                GameState.leave_shop()
                        _:
                                ok = false
                                _fail("неожиданный экран: %s" % GameState.screen)
                                break
        if GameState.screen != "victory":
                ok = false
                _fail("забег не дошёл до победы (экран: %s, шагов: %d)" % [GameState.screen, steps])
        else:
                print("SMOKE: победа достигнута за %d шагов; врагов: %d, раундов: %d, урона: %d" % [
                        steps, GameState.enemies_slain, GameState.rounds_won_total, GameState.damage_dealt_total])
        return ok


static func _sim_battle_in_state(main: Control) -> void:
        var guard := 0
        while GameState.screen == "battle" and guard < 4000:
                guard += 1
                var d: Dictionary = GameState.duel
                if d.is_empty():
                        return
                match String(d.phase):
                        "win":
                                GameState.claim_battle_rewards()
                                return
                        "lose":
                                return  # не должно случиться с HP 400
                if String(d.turn) == "player":
                        if bool(d.uno_pending):
                                GameState.call_uno()
                                continue
                        var play := DuelEngine.playable_cards(d)
                        if play.size() > 0:
                                # играем самую сильную играбельную карту
                                var best: Dictionary = play[0]
                                for p in play:
                                        if Cards.card_base_damage(p) > Cards.card_base_damage(best):
                                                best = p
                                var col := String(d.active_color)
                                if String(best.color) == "wild":
                                        col = DuelEngine.common_color(d.player_hand)
                                GameState.player_play_card(String(best.id), col)
                        elif String(d.drawn_card_id) != "":
                                GameState.player_keep_drawn()
                        else:
                                GameState.player_draw_card()
                else:
                        GameState.enemy_step()
                await main.get_tree().process_frame
        if GameState.screen == "battle":
                _fail("бой не завершился за 4000 шагов")


static func _test_gameover_and_modals(main: Control) -> bool:
        var ok := true
        # --- поражение: HP 8, играем пассивно ---
        GameState.start_run()
        GameState.hp = 8
        GameState.choose_door("battle")
        var guard := 0
        while GameState.screen == "battle" and guard < 3000:
                guard += 1
                var d: Dictionary = GameState.duel
                if d.is_empty():
                        break
                if String(d.phase) == "lose":
                        GameState.accept_defeat()
                        break
                if String(d.phase) == "win":
                        GameState.claim_battle_rewards()
                        break
                if String(d.turn) == "player":
                        if bool(d.uno_pending):
                                GameState.call_uno()
                        elif String(d.drawn_card_id) != "":
                                GameState.player_keep_drawn()
                        else:
                                GameState.player_draw_card()
                else:
                        GameState.enemy_step()
                await main.get_tree().process_frame
        if GameState.screen != "gameover":
                ok = false
                _fail("пассивная игра с HP 8 не привела к поражению (экран: %s)" % GameState.screen)
        else:
                await main.get_tree().process_frame

        # --- модалки поверх живого забега ---
        GameState.start_run()
        await main.get_tree().process_frame
        GameState.apply({"show_deck": true})
        await main.get_tree().process_frame
        await main.get_tree().process_frame
        var overlay_host: Control = main._overlay_host
        if overlay_host.get_child_count() == 0:
                ok = false
                _fail("модалка колоды не открылась")
        GameState.close_deck()
        GameState.toggle_rules(true)
        await main.get_tree().process_frame
        await main.get_tree().process_frame
        if overlay_host.get_child_count() == 0:
                ok = false
                _fail("модалка правил не открылась")
        GameState.toggle_rules(false)
        await main.get_tree().process_frame
        return ok

# Uno Dos Tres Fight — снятие скриншотов всех экранов (--shots, требует оконный драйвер)
class_name Shots


static func run(main: Control) -> void:
        var dir := "/tmp/shots"
        DirAccess.make_dir_recursive_absolute(dir)
        await _wait(0.7)
        await _shot(main, dir + "/01-title.png")

        GameState.start_run()
        await _wait(0.4)
        await _shot(main, dir + "/02-doors.png")

        GameState.choose_door("battle")
        await _wait(0.6)
        await _shot(main, dir + "/03-battle.png")

        # окно выбора цвета дикой карты
        var wild := {}
        for c in GameState.duel.player_hand:
                if String(c.color) == "wild":
                        wild = c
                        break
        if not wild.is_empty():
                var bs := main._screen as BattleScreen
                bs.pending_wild = wild
                bs._refresh_overlays()
                await _wait(0.3)
                await _shot(main, dir + "/04-wild.png")

        await _sim_to_end(main)

        # награда за бой (до модалок)
        if GameState.screen == "reward":
                await _shot(main, dir + "/05-reward.png")
                GameState.pick_reward_card(GameState.reward_options[0])
                await _wait(0.3)

        # событие
        if GameState.screen == "doors":
                GameState.apply({"doors": ["event"]})
                GameState.choose_door("event")
                await _wait(0.4)
                await _shot(main, dir + "/06-event.png")
                GameState.resolve_event(0)
                await _wait(0.3)
                await _shot(main, dir + "/07-event-outcome.png")
                GameState.continue_event()
                await _wait(0.3)

        # лавка
        if GameState.screen == "doors":
                GameState.apply({"doors": ["shop"]})
                GameState.choose_door("shop")
        await _wait(0.4)
        if GameState.screen == "shop":
                await _shot(main, dir + "/08-shop.png")

        # модалка колоды
        GameState.apply({"show_deck": true})
        await _wait(0.4)
        await _shot(main, dir + "/08-deck.png")
        GameState.close_deck()

        # правила
        GameState.toggle_rules(true)
        await _wait(0.4)
        await _shot(main, dir + "/09-rules.png")
        GameState.toggle_rules(false)

        # финалы
        GameState.apply({"screen": "gameover"})
        await _wait(0.3)
        await _shot(main, dir + "/10-gameover.png")
        GameState.apply({"screen": "victory"})
        await _wait(0.3)
        await _shot(main, dir + "/11-victory.png")

        print("SHOTS DONE")
        main.get_tree().quit(0)


static func _sim_to_end(main: Control) -> void:
        var guard := 0
        while GameState.screen == "battle" and guard < 2000:
                guard += 1
                var d: Dictionary = GameState.duel
                if d.is_empty():
                        return
                if String(d.phase) == "win":
                        GameState.claim_battle_rewards()
                        return
                if String(d.phase) == "lose":
                        GameState.accept_defeat()
                        return
                if String(d.turn) == "player":
                        if bool(d.uno_pending):
                                GameState.call_uno()
                                continue
                        var play := DuelEngine.playable_cards(d)
                        if play.size() > 0:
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
                await _wait(0.05)


static func _wait(sec: float) -> void:
        await Engine.get_main_loop().create_timer(sec).timeout


static func _shot(main: Control, path: String) -> void:
        await RenderingServer.frame_post_draw
        var img := main.get_viewport().get_texture().get_image()
        img.save_png(path)
        print("shot: ", path)

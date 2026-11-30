# Uno Dos Tres Fight — движок дуэли на правилах УНО (перенос engine.ts)
# Каждый сыгранный сброс наносит урон противнику.
# Кто первым сбросит руку — выигрывает раунд и наносит бонусный урон
# (сумма очков карт, оставшихся у проигравшего, как в классическом УНО).
#
# Состояние дуэли — обычный Dictionary (удобно для сохранения в JSON).
class_name DuelEngine

static var _log_id := 0
static var _floater_id := 0


static func can_play(card: Dictionary, top: Dictionary, active_color: String) -> bool:
        if String(card.color) == "wild":
                return true
        if String(card.color) == active_color:
                return true
        if String(card.kind) == String(top.kind) and String(card.kind) == "number":
                return int(card.value) == int(top.value)
        if String(card.kind) == String(top.kind) and String(card.kind) != "number":
                return true
        return false


static func top_card(d: Dictionary) -> Dictionary:
        var disc: Array = d.discard
        if disc.is_empty():
                return {}
        return disc[disc.size() - 1]


static func playable_cards(d: Dictionary) -> Array:
        var top := top_card(d)
        if top.is_empty():
                return []
        return d.player_hand.filter(func(c): return can_play(c, top, d.active_color))


static func _log_add(d: Dictionary, kind: String, text: String) -> void:
        _log_id += 1
        d.log.append({"id": _log_id, "kind": kind, "text": text})
        if d.log.size() > 44:
                d.log = d.log.slice(d.log.size() - 44)


static func _float(d: Dictionary, target: String, tone: String, text: String) -> void:
        _floater_id += 1
        d.floaters.append({"id": _floater_id, "target": target, "tone": tone, "text": text})


static func _clear_floaters(d: Dictionary) -> void:
        d.floaters = []


# Взять n карт из своей колоды (с пересдачей из общего сброса при нехватке)
static func _draw_cards(d: Dictionary, side: String, n: int) -> Array:
        var drawn: Array = []
        for i in n:
                var pile: Array = d.player_draw_pile if side == "player" else d.enemy_draw_pile
                if pile.is_empty() and d.discard.size() > 1:
                        var top := top_card(d)
                        var recycled := Cards.shuffle_arr(d.discard.slice(0, d.discard.size() - 1))
                        d.discard = [top]
                        if side == "player":
                                d.player_draw_pile = recycled
                        else:
                                d.enemy_draw_pile = recycled
                pile = d.player_draw_pile if side == "player" else d.enemy_draw_pile
                var card = pile.pop_back()
                if card == null:
                        break
                drawn.append(card)
                if side == "player":
                        d.player_hand.append(card)
                else:
                        d.enemy_hand.append(card)
        return drawn


static func _player_card_damage(card: Dictionary, artifacts: Array, first_this_round: bool, uno_bonus: bool) -> int:
        var dmg := Cards.card_base_damage(card)
        var has := func(id: String): return artifacts.has(id)
        if String(card.kind) == "number" and String(card.color) == "red" and has.call("rat_fang"):
                dmg += 2
        if (String(card.kind) == "draw2" or String(card.kind) == "wild4") and has.call("blacklist"):
                dmg += 3
        if String(card.kind) == "reverse" and has.call("copper_bell"):
                dmg += 3
        if (String(card.kind) == "wild" or String(card.kind) == "wild4") and has.call("joker_heart"):
                dmg += 2
        if first_this_round and has.call("bone_trump"):
                dmg += 3
        if uno_bonus:
                dmg += 3
        return dmg


static func _enemy_card_damage(card: Dictionary, artifacts: Array) -> int:
        var dmg := Cards.card_base_damage(card)
        if String(card.kind) == "number" and artifacts.has("dealer_cloak"):
                dmg = max(1, dmg - 1)
        return dmg


static func common_color(hand: Array) -> String:
        var counts := {"red": 0, "yellow": 0, "green": 0, "blue": 0}
        for c in hand:
                if String(c.color) != "wild":
                        counts[String(c.color)] += 1
        var best := "red"
        var best_n := -1
        for col in Cards.COLORS:
                if int(counts[col]) > best_n:
                        best = col
                        best_n = int(counts[col])
        return best


static func _deal_count(artifacts: Array) -> int:
        return 8 if artifacts.has("joker_eye") else 7


static func _start_round(d: Dictionary, artifacts: Array, starter: String) -> void:
        d.round = int(d.round) + 1
        # руки уходят в общий сброс — верхняя карта задаёт активный цвет
        d.discard.append_array(d.player_hand)
        d.discard.append_array(d.enemy_hand)
        d.player_hand = []
        d.enemy_hand = []
        var top := top_card(d)
        if top.is_empty() or String(top.color) == "wild":
                _draw_cards(d, "player", _deal_count(artifacts))
                _draw_cards(d, "enemy", 7)
                d.active_color = common_color(d.player_hand)
        else:
                d.active_color = String(top.color)
                _draw_cards(d, "player", _deal_count(artifacts))
                _draw_cards(d, "enemy", 7)
        if artifacts.has("torn_deck") and d.enemy_hand.size() > 0:
                var idx: int = randi() % d.enemy_hand.size()
                var removed: Dictionary = d.enemy_hand[idx]
                d.enemy_hand.remove_at(idx)
                d.enemy_draw_pile.push_front(removed)
                _log_add(d, "system", "Порванная колода: враг теряет одну карту из руки.")
        d.player_played_this_round = false
        d.uno_pending = false
        d.uno_bonus = false
        d.drawn_card_id = ""
        d.played_this_turn = false
        d.pass_streak = 0
        d.turn = "enemy" if starter == "enemy" else "player"
        _log_add(d, "round", "Раунд %d. Ход: %s." % [int(d.round), "враг" if starter == "enemy" else "ты"])


static func _end_round(d: Dictionary, artifacts: Array, winner: String) -> void:
        var loser := "enemy" if winner == "player" else "player"
        var loser_hand: Array = d.player_hand if loser == "player" else d.enemy_hand
        var bonus := 0 if winner == "tie" else Cards.hand_score(loser_hand)
        if winner == "player":
                d.rounds_won = int(d.rounds_won) + 1
                _log_add(d, "round", "Ты сбросил всю руку! Враг платит ставку: %d урона (карты у него в руке)." % bonus)
                if artifacts.has("blood_stake") and int(d.player_hp) < int(d.player_max_hp):
                        var heal: int = min(4, int(d.player_max_hp) - int(d.player_hp))
                        d.player_hp = int(d.player_hp) + heal
                        _float(d, "player", "heal", "+%d HP" % heal)
                        _log_add(d, "system", "Кровавая ставка: ты восстанавливаешь 4 HP.")
        elif winner == "enemy":
                d.rounds_lost = int(d.rounds_lost) + 1
                _log_add(d, "round", "Враг сбросил всю руку! Ты платишь ставку: %d урона." % bonus)
        else:
                _log_add(d, "round", "Оба молчат — раунд сходит на нет без ставки.")
        if bonus > 0:
                if loser == "enemy":
                        d.enemy_hp = int(d.enemy_hp) - bonus
                        _float(d, "enemy", "damage", "-%d" % bonus)
                else:
                        d.player_hp = int(d.player_hp) - bonus
                        _float(d, "player", "damage", "-%d" % bonus)
        if int(d.enemy_hp) <= 0:
                d.enemy_hp = 0
                d.phase = "win"
                _log_add(d, "round", "Враг повержен!")
                return
        if int(d.player_hp) <= 0:
                d.player_hp = 0
                d.phase = "lose"
                _log_add(d, "round", "Твоя ставка проиграна...")
                return
        _start_round(d, artifacts, "enemy" if winner == "enemy" else "player")


# Главный обработчик розыгрыша карты любой стороной (мутирует d).
static func _apply_play(d: Dictionary, side: String, card: Dictionary, chosen_color: String, artifacts: Array, opts: Dictionary = {}) -> void:
        # убрать карту из руки
        if side == "player":
                d.player_hand = d.player_hand.filter(func(c): return c.id != card.id)
                d.drawn_card_id = ""
        else:
                d.enemy_hand = d.enemy_hand.filter(func(c): return c.id != card.id)
        d.discard.append(card)
        d.active_color = String(card.color) if String(card.color) != "wild" else (chosen_color if chosen_color != "" else String(d.active_color))

        var dmg: int
        if side == "player":
                dmg = _player_card_damage(card, artifacts, bool(opts.get("is_first_this_round", false)), bool(opts.get("uno_bonus", false)))
        else:
                dmg = _enemy_card_damage(card, artifacts)

        if side == "player":
                d.enemy_hp = int(d.enemy_hp) - dmg
                d.player_damage_dealt = int(d.player_damage_dealt) + dmg
                _float(d, "enemy", "damage", "-%d" % dmg)
                _log_add(d, "player", "Ты играешь: %s — %d урона." % [Cards.card_name(card), dmg])
        else:
                d.player_hp = int(d.player_hp) - dmg
                d.enemy_damage_dealt = int(d.enemy_damage_dealt) + dmg
                _float(d, "player", "damage", "-%d" % dmg)
                _log_add(d, "enemy", "Враг играет: %s — %d урона." % [Cards.card_name(card), dmg])

        # эффекты
        if String(card.kind) == "skip":
                var stun := 2 if (artifacts.has("amber_decoy") and side == "player") else 1
                d.enemy_stun = int(d.enemy_stun) + stun
                _float(d, "enemy", "stun", "Оглушён")
                _log_add(d, "system", "Враг оглушён и пропустит %s." % ("2 хода" if stun == 2 else "ход"))
        if String(card.kind) == "reverse" and side == "player" and artifacts.has("copper_bell"):
                d.enemy_stun = int(d.enemy_stun) + 1
                _float(d, "enemy", "stun", "Оглушён")
                _log_add(d, "system", "Медный колокол: враг оглушён.")
        if String(card.kind) == "draw2":
                var target := "enemy" if side == "player" else "player"
                var taken := _draw_cards(d, target, 2)
                if side == "player":
                        _log_add(d, "system", "Враг берёт 2 карты.")
                        if taken.size() > 0:
                                _float(d, "enemy", "draw", "+%d" % taken.size())
                else:
                        _log_add(d, "system", "Ты берёшь 2 карты.")
                        if taken.size() > 0:
                                _float(d, "player", "draw", "+%d" % taken.size())
        if String(card.kind) == "wild4":
                var target4 := "enemy" if side == "player" else "player"
                var taken4 := _draw_cards(d, target4, 4)
                if side == "player":
                        _log_add(d, "system", "Враг берёт 4 карты.")
                        if taken4.size() > 0:
                                _float(d, "enemy", "draw", "+%d" % taken4.size())
                else:
                        _log_add(d, "system", "Ты берёшь 4 карты.")
                        if taken4.size() > 0:
                                _float(d, "player", "draw", "+%d" % taken4.size())

        d.played_this_turn = true
        d.pass_streak = 0

        # смерть от урона карты
        if int(d.enemy_hp) <= 0:
                d.enemy_hp = 0
                d.phase = "win"
                _log_add(d, "round", "Враг повержен!")
                return
        if int(d.player_hp) <= 0:
                d.player_hp = 0
                d.phase = "lose"
                _log_add(d, "round", "Твоя ставка проиграна...")
                return

        # рука пуста — конец раунда
        if side == "player" and d.player_hand.is_empty():
                _end_round(d, artifacts, "player")
                return
        if side == "enemy" and d.enemy_hand.is_empty():
                _end_round(d, artifacts, "enemy")
                return

        # крик «УНО!»
        if side == "player" and d.player_hand.size() == 1:
                d.uno_pending = true
                _log_add(d, "system", "У тебя одна карта! Крикни «УНО!», иначе штраф.")
        if side == "enemy" and d.enemy_hand.size() == 1:
                _log_add(d, "enemy", "Враг кричит: «УНО!»")

        # передача хода: реверс оставляет ход у того, кто сыграл
        if String(card.kind) == "reverse":
                if side == "player":
                        _log_add(d, "system", "Реверс: ты сохраняешь ход.")
                return
        d.turn = "enemy" if side == "player" else "player"


static func _check_stall(d: Dictionary, artifacts: Array) -> void:
        if int(d.pass_streak) < 2:
                return
        var pn: int = d.player_hand.size()
        var en: int = d.enemy_hand.size()
        var winner := "player" if pn < en else ("enemy" if en < pn else "tie")
        _log_add(d, "system", "Стол замер: ни одна сторона не может сыграть.")
        _end_round(d, artifacts, winner)


# ================== ПУБЛИЧНЫЕ ДЕЙСТВИЯ ==================

static func start_duel(player_deck: Array, enemy_def: Dictionary, player_hp: int, player_max_hp: int, artifacts: Array) -> Dictionary:
        var player_draw_pile := Cards.shuffle_arr(Cards.instantiate_deck(player_deck))
        var enemy_draw_pile := Cards.shuffle_arr(Cards.instantiate_deck(Cards.build_enemy_deck(enemy_def.deck_spec)))

        var d := {
                "enemy_id": enemy_def.id, "is_boss": bool(enemy_def.boss),
                "enemy_hp": int(enemy_def.hp), "enemy_max_hp": int(enemy_def.hp),
                "player_hp": player_hp, "player_max_hp": player_max_hp,
                "enemy_draw_pile": enemy_draw_pile, "enemy_hand": [], "enemy_stun": 0,
                "player_draw_pile": player_draw_pile, "player_hand": [],
                "discard": [], "active_color": "red", "turn": "player", "round": 1,
                "player_played_this_round": false, "uno_pending": false, "uno_bonus": false,
                "drawn_card_id": "", "phase": "playing", "pass_streak": 0,
                "played_this_turn": false, "seq": 0, "log": [], "floaters": [],
                "rounds_won": 0, "rounds_lost": 0, "player_damage_dealt": 0, "enemy_damage_dealt": 0,
        }

        _draw_cards(d, "player", _deal_count(artifacts))
        _draw_cards(d, "enemy", 7)

        # перевернуть стартовую числовую карту из колоды игрока
        var flipped := {}
        var skipped: Array = []
        while not d.player_draw_pile.is_empty():
                var c: Dictionary = d.player_draw_pile.pop_back()
                if String(c.kind) == "number":
                        flipped = c
                        break
                skipped.append(c)
        if not flipped.is_empty():
                d.discard = [flipped]
                d.active_color = "red" if String(flipped.color) == "wild" else String(flipped.color)
        if not skipped.is_empty():
                d.player_draw_pile = skipped + d.player_draw_pile

        if artifacts.has("torn_deck") and d.enemy_hand.size() > 0:
                var idx: int = randi() % d.enemy_hand.size()
                var removed: Dictionary = d.enemy_hand[idx]
                d.enemy_hand.remove_at(idx)
                d.enemy_draw_pile.push_front(removed)
                _log_add(d, "system", "Порванная колода: враг теряет одну карту из руки.")

        _log_add(d, "round", "Раунд 1. %s: «%s»" % [enemy_def.name, enemy_def.quote])
        _log_add(d, "system", "Открыта карта: %s." % Cards.card_name(flipped) if not flipped.is_empty() else "Стол открыт.")
        return d


static func _uno_penalty_check(d: Dictionary) -> void:
        if bool(d.uno_pending):
                d.uno_pending = false
                var taken := _draw_cards(d, "player", 2)
                _float(d, "player", "draw", "+%d" % taken.size())
                _log_add(d, "system", "Ты забыл крикнуть «УНО!» — штраф: 2 карты.")


static func player_play_card(state: Dictionary, card_id: String, chosen_color: String, artifacts: Array) -> Dictionary:
        var d: Dictionary = state.duplicate(true)
        _clear_floaters(d)
        if String(d.phase) != "playing" or String(d.turn) != "player":
                return d
        var card := {}
        for c in d.player_hand:
                if String(c.id) == card_id:
                        card = c
                        break
        if card.is_empty():
                return d
        if not can_play(card, top_card(d), String(d.active_color)):
                return d
        if String(card.color) == "wild" and chosen_color == "":
                return d
        _uno_penalty_check(d)
        var is_first: bool = not bool(d.player_played_this_round)
        var uno_bonus: bool = bool(d.uno_bonus)
        d.uno_bonus = false
        _apply_play(d, "player", card, chosen_color, artifacts, {"is_first_this_round": is_first, "uno_bonus": uno_bonus})
        d.player_played_this_round = true
        d.seq = int(d.seq) + 1
        return d


static func player_draw_card(state: Dictionary, artifacts: Array) -> Dictionary:
        var d: Dictionary = state.duplicate(true)
        _clear_floaters(d)
        if String(d.phase) != "playing" or String(d.turn) != "player":
                return d
        _uno_penalty_check(d)
        var taken := _draw_cards(d, "player", 1)
        if taken.is_empty():
                _log_add(d, "system", "Твоя колода пуста — ты пропускаешь ход.")
                d.pass_streak = int(d.pass_streak) + 1
                d.played_this_turn = false
                d.turn = "enemy"
                _check_stall(d, artifacts)
                d.seq = int(d.seq) + 1
                return d
        var card: Dictionary = taken[0]
        if can_play(card, top_card(d), String(d.active_color)):
                d.drawn_card_id = String(card.id)
                _log_add(d, "player", "Ты взял: %s. Можно сыграть или оставить." % Cards.card_name(card))
        else:
                _log_add(d, "player", "Ты взял: %s — не годится." % Cards.card_name(card))
                d.pass_streak = int(d.pass_streak) + 1
                d.played_this_turn = false
                d.turn = "enemy"
                _check_stall(d, artifacts)
        d.seq = int(d.seq) + 1
        return d


static func player_keep_drawn(state: Dictionary, artifacts: Array) -> Dictionary:
        var d: Dictionary = state.duplicate(true)
        _clear_floaters(d)
        if String(d.phase) != "playing" or String(d.turn) != "player" or String(d.drawn_card_id) == "":
                return d
        _log_add(d, "player", "Ты оставляешь карту в руке.")
        d.drawn_card_id = ""
        d.pass_streak = int(d.pass_streak) + 1
        d.played_this_turn = false
        d.turn = "enemy"
        _check_stall(d, artifacts)
        d.seq = int(d.seq) + 1
        return d


static func call_uno(state: Dictionary) -> Dictionary:
        var d: Dictionary = state.duplicate(true)
        _clear_floaters(d)
        if not bool(d.uno_pending):
                return d
        d.uno_pending = false
        d.uno_bonus = true
        _log_add(d, "player", "«УНО!» — эхо проносится под сводами.")
        _float(d, "player", "info", "УНО!")
        d.seq = int(d.seq) + 1
        return d


# ИИ врага: один шаг (сыграть карту / взять карту / пропустить)
static func enemy_step(state: Dictionary, artifacts: Array) -> Dictionary:
        var d: Dictionary = state.duplicate(true)
        _clear_floaters(d)
        if String(d.phase) != "playing" or String(d.turn) != "enemy":
                return d

        var enemy_def := Content.get_enemy_by_id(String(d.enemy_id))
        var smart: bool = not enemy_def.is_empty() and String(enemy_def.cunning) == "smart"

        if int(d.enemy_stun) > 0:
                d.enemy_stun = int(d.enemy_stun) - 1
                _log_add(d, "enemy", "Враг оглушён и пропускает ход.")
                _float(d, "enemy", "stun", "Пропуск")
                d.pass_streak = int(d.pass_streak) + 1
                d.played_this_turn = false
                d.turn = "player"
                _check_stall(d, artifacts)
                d.seq = int(d.seq) + 1
                return d

        var top := top_card(d)
        var playable: Array = d.enemy_hand.filter(func(c): return can_play(c, top, String(d.active_color)))

        if playable.is_empty():
                var taken := _draw_cards(d, "enemy", 1)
                if taken.is_empty():
                        _log_add(d, "enemy", "Врагу нечем ходить — он пропускает.")
                        d.pass_streak = int(d.pass_streak) + 1
                        d.played_this_turn = false
                        d.turn = "player"
                        _check_stall(d, artifacts)
                        d.seq = int(d.seq) + 1
                        return d
                var drawn_card: Dictionary = taken[0]
                if can_play(drawn_card, top, String(d.active_color)):
                        _log_add(d, "enemy", "Враг берёт карту — и сразу играет её.")
                        playable = [drawn_card]
                else:
                        _log_add(d, "enemy", "Враг берёт карту.")
                        d.pass_streak = int(d.pass_streak) + 1
                        d.played_this_turn = false
                        d.turn = "player"
                        _check_stall(d, artifacts)
                        d.seq = int(d.seq) + 1
                        return d

        var card := _enemy_choose(playable, d.player_hand.size(), smart)
        var chosen_color := common_color(d.enemy_hand) if String(card.color) == "wild" else ""
        _apply_play(d, "enemy", card, chosen_color, artifacts, {})
        d.seq = int(d.seq) + 1
        return d


static func _punish(c: Dictionary) -> int:
        match String(c.kind):
                "wild4":
                        return 3
                "draw2":
                        return 2
                "skip":
                        return 1
        return 0


static func _enemy_choose(playable: Array, player_hand_count: int, smart: bool) -> Dictionary:
        if smart and player_hand_count <= 2:
                var arr: Array = playable.duplicate()
                arr.sort_custom(func(a, b):
                        var pa := _punish(a)
                        var pb := _punish(b)
                        if pa != pb:
                                return pa > pb
                        return Cards.card_base_damage(a) > Cards.card_base_damage(b))
                return arr[0]
        if smart:
                var non_wild: Array = playable.filter(func(c): return String(c.color) != "wild")
                if not non_wild.is_empty():
                        non_wild.sort_custom(func(a, b): return Cards.card_base_damage(a) > Cards.card_base_damage(b))
                        return non_wild[0]
        if not smart and playable.size() > 1 and randf() < 0.2:
                return playable[randi() % playable.size()]
        var arr2: Array = playable.duplicate()
        arr2.sort_custom(func(a, b): return Cards.card_base_damage(a) > Cards.card_base_damage(b))
        return arr2[0]

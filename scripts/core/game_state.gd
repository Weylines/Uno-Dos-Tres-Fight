# Uno Dos Tres Fight — состояние игры (автолоад, перенос store.ts)
extends Node

signal state_changed
signal screen_changed(screen: String)

const SAVE_PATH := "user://uno-dos-tres-fight-save.json"

const PERSIST_FIELDS := [
        "screen", "floor", "room", "hp", "max_hp", "coins", "deck", "artifacts",
        "doors", "used_events", "last_enemy_id", "enemies_slain", "rounds_won_total",
        "damage_dealt_total", "duel", "current_enemy_id", "reward_options",
        "reward_coins", "reward_heal", "reward_is_boss", "treasure_artifact",
        "treasure_coins", "event_id", "event_outcome", "event_choice_made", "shop",
]

var smoke := false

# --- состояние забега ---
var screen := "title"
var floor := 0
var room := 0
var hp := 75
var max_hp := 75
var coins := 25
var deck: Array = []
var artifacts: Array = []
var doors: Array = []
var used_events: Array = []
var last_enemy_id := ""
var enemies_slain := 0
var rounds_won_total := 0
var damage_dealt_total := 0
var duel := {}
var current_enemy_id := ""
var reward_options: Array = []
var reward_coins := 0
var reward_heal := 0
var reward_is_boss := false
var treasure_artifact := ""
var treasure_coins := 0
var event_id := ""
var event_outcome := ""
var event_choice_made := false
var shop := {}

# --- интерфейс ---
var has_save := false
var show_rules := false
var show_deck := false
var deck_remove_mode := false


func _ready() -> void:
        randomize()
        init()


func init() -> void:
        has_save = false
        if FileAccess.file_exists(SAVE_PATH):
                var fa := FileAccess.open(SAVE_PATH, FileAccess.READ)
                if fa:
                        var parsed = JSON.parse_string(fa.get_as_text())
                        if parsed is Dictionary and parsed.has("screen"):
                                if not (String(parsed.screen) in ["title", "gameover", "victory"]):
                                        has_save = true


func apply(partial: Dictionary) -> void:
        for k in partial:
                set(k, partial[k])
        _persist()
        state_changed.emit()
        if partial.has("screen"):
                screen_changed.emit(String(screen))


func _persist() -> void:
        if screen in ["gameover", "victory"]:
                if FileAccess.file_exists(SAVE_PATH):
                        DirAccess.remove_absolute(SAVE_PATH)
                return
        var data := {}
        for f in PERSIST_FIELDS:
                data[f] = get(f)
        var fa := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
        if fa:
                fa.store_string(JSON.stringify(data))


func _clamp(v: int, mn: int, mx: int) -> int:
        return clampi(v, mn, mx)


func start_run() -> void:
        var partial := {
                "screen": "doors", "floor": 0, "room": 0, "hp": 75, "max_hp": 75, "coins": 25,
                "deck": Cards.starting_deck(), "artifacts": [], "doors": roll_doors(),
                "used_events": [], "last_enemy_id": "", "enemies_slain": 0,
                "rounds_won_total": 0, "damage_dealt_total": 0, "duel": {}, "current_enemy_id": "",
                "reward_options": [], "reward_coins": 0, "reward_heal": 0, "reward_is_boss": false,
                "treasure_artifact": "", "treasure_coins": 0, "event_id": "", "event_outcome": "",
                "event_choice_made": false, "shop": {},
                "has_save": false, "show_rules": false, "show_deck": false, "deck_remove_mode": false,
        }
        apply(partial)


func continue_run() -> void:
        if not FileAccess.file_exists(SAVE_PATH):
                start_run()
                return
        var fa := FileAccess.open(SAVE_PATH, FileAccess.READ)
        var parsed = JSON.parse_string(fa.get_as_text()) if fa else null
        if parsed is Dictionary and parsed.has("screen"):
                for f in PERSIST_FIELDS:
                        if parsed.has(f):
                                set(f, parsed[f])
                has_save = false
                show_rules = false
                show_deck = false
                deck_remove_mode = false
                _persist()
                state_changed.emit()
                screen_changed.emit(String(screen))
        else:
                start_run()


func back_to_title() -> void:
        apply({"screen": "title", "has_save": false, "duel": {}, "show_rules": false, "show_deck": false, "deck_remove_mode": false})


func roll_doors() -> Array:
        var extras := Cards.shuffle_arr(["treasure", "event", "shop", "battle"]).slice(0, 2)
        return Cards.shuffle_arr(["battle"] + extras)


func pick_enemy(floor_idx: int, last_id: String) -> Dictionary:
        var list: Array = Content.FLOOR_ENEMIES[floor_idx]
        var pool: Array = list.filter(func(e): return String(e.id) != last_id)
        if pool.is_empty():
                pool = list
        return pool[randi() % pool.size()]


func choose_door(kind: String) -> void:
        if kind == "battle" or kind == "boss":
                var is_boss := kind == "boss"
                var enemy_def: Dictionary = Content.BOSSES[floor] if is_boss else pick_enemy(floor, last_enemy_id)
                var duel_state := DuelEngine.start_duel(deck, enemy_def, hp, max_hp, artifacts)
                apply({"duel": duel_state, "current_enemy_id": String(enemy_def.id), "screen": "battle"})
                return
        if kind == "treasure":
                var artifact := Content.random_unowned_artifact(artifacts)
                var coins_gain := 8 + randi() % 8
                apply({
                        "treasure_artifact": String(artifact.id) if not artifact.is_empty() else "",
                        "treasure_coins": coins_gain,
                        "coins": coins + coins_gain,
                        "artifacts": artifacts + ([String(artifact.id)] if not artifact.is_empty() else []),
                        "screen": "treasure",
                })
                return
        if kind == "event":
                var unused: Array = Content.EVENTS.filter(func(e): return not used_events.has(String(e.id)))
                var pool: Array = unused if unused.size() > 0 else Content.EVENTS
                var ev: Dictionary = pool[randi() % pool.size()]
                var used := used_events
                if not used.has(String(ev.id)):
                        used = used_events + [String(ev.id)]
                apply({
                        "event_id": String(ev.id), "event_outcome": "", "event_choice_made": false,
                        "used_events": used, "screen": "event",
                })
                return
        if kind == "shop":
                var artifact2 := Content.random_unowned_artifact(artifacts)
                apply({
                        "shop": {
                                "cards": _gen_shop_cards(),
                                "artifact_id": String(artifact2.id) if not artifact2.is_empty() else "",
                                "artifact_price": int(artifact2.price) + randi() % 7 if not artifact2.is_empty() else 0,
                                "artifact_sold": false, "heal_used": false, "remove_used": false,
                        },
                        "screen": "shop",
                })


func _gen_shop_cards() -> Array:
        var offers: Array = []
        var seen := {}
        var guard := 0
        while offers.size() < 3 and guard < 60:
                guard += 1
                var card := Cards.random_reward_card(false)
                var key := "%s:%s:%s" % [card.kind, card.color, card.value]
                if seen.has(key):
                        continue
                seen[key] = true
                offers.append({"card": card, "price": Cards.card_price(card), "sold": false})
        while offers.size() < 3:
                var card2 := Cards.random_number_card()
                offers.append({"card": card2, "price": Cards.card_price(card2), "sold": false})
        return offers


# ================== БОЙ ==================

func player_play_card(card_id: String, color: String = "") -> void:
        if duel.is_empty():
                return
        var d := DuelEngine.player_play_card(duel, card_id, color, artifacts)
        apply({"duel": d, "hp": int(d.player_hp)})


func player_draw_card() -> void:
        if duel.is_empty():
                return
        var d := DuelEngine.player_draw_card(duel, artifacts)
        apply({"duel": d, "hp": int(d.player_hp)})


func player_keep_drawn() -> void:
        if duel.is_empty():
                return
        var d := DuelEngine.player_keep_drawn(duel, artifacts)
        apply({"duel": d, "hp": int(d.player_hp)})


func call_uno() -> void:
        if duel.is_empty():
                return
        var d := DuelEngine.call_uno(duel)
        apply({"duel": d, "hp": int(d.player_hp)})


func enemy_step() -> void:
        if duel.is_empty():
                return
        var d := DuelEngine.enemy_step(duel, artifacts)
        apply({"duel": d, "hp": int(d.player_hp)})


func claim_battle_rewards() -> void:
        if duel.is_empty() or String(duel.phase) != "win":
                return
        var enemy_def := Content.get_enemy_by_id(String(duel.enemy_id))
        if enemy_def.is_empty():
                return
        var wallet := 1.3 if artifacts.has("dead_wallet") else 1.0
        var coins_gain := roundi(int(enemy_def.coins) * wallet)
        var heal := 20 if bool(enemy_def.boss) else 6
        var new_hp := _clamp(hp + heal, 1, max_hp)
        var is_boss: bool = bool(enemy_def.boss)
        apply({
                "coins": coins + coins_gain,
                "hp": new_hp,
                "enemies_slain": enemies_slain + 1,
                "rounds_won_total": rounds_won_total + int(duel.rounds_won),
                "damage_dealt_total": damage_dealt_total + int(duel.player_damage_dealt),
                "last_enemy_id": String(enemy_def.id),
                "reward_options": [Cards.random_reward_card(is_boss), Cards.random_reward_card(is_boss), Cards.random_reward_card(is_boss)],
                "reward_coins": coins_gain,
                "reward_heal": new_hp - hp,
                "reward_is_boss": is_boss,
                "duel": {},
                "current_enemy_id": "",
                "screen": "reward",
        })


func accept_defeat() -> void:
        var rounds: int = int(duel.rounds_won) if not duel.is_empty() else 0
        var dmg: int = int(duel.player_damage_dealt) if not duel.is_empty() else 0
        apply({
                "rounds_won_total": rounds_won_total + rounds,
                "damage_dealt_total": damage_dealt_total + dmg,
                "duel": {}, "current_enemy_id": "",
                "screen": "gameover", "has_save": false,
        })


func pick_reward_card(card: Dictionary) -> void:
        if screen != "reward":
                return
        var new_deck := deck + [card]
        if reward_is_boss:
                var next_floor := floor + 1
                if next_floor >= 3:
                        apply({"deck": new_deck, "screen": "victory", "has_save": false, "duel": {}})
                        return
                apply({"deck": new_deck, "floor": next_floor, "room": 0, "doors": roll_doors(), "screen": "doors"})
                return
        var next_room := room + 1
        if next_room >= 4:
                apply({"deck": new_deck, "room": next_room, "doors": ["boss"], "screen": "doors"})
        else:
                apply({"deck": new_deck, "room": next_room, "doors": roll_doors(), "screen": "doors"})


func claim_treasure() -> void:
        if screen != "treasure":
                return
        var next_room := room + 1
        if next_room >= 4:
                apply({"room": next_room, "doors": ["boss"], "screen": "doors"})
        else:
                apply({"room": next_room, "doors": roll_doors(), "screen": "doors"})


# ================== СОБЫТИЯ ==================

func resolve_event(choice_idx: int) -> void:
        if screen != "event" or event_id == "" or event_choice_made:
                return
        var ev := Content.get_event_by_id(event_id)
        if ev.is_empty():
                return
        var outcome := ""
        var mut := {}
        var lose_hp := func(n: int):
                mut["hp"] = _clamp(int(mut.get("hp", hp)) - n, 1, max_hp)
        match String(ev.id):
                "bone_altar":
                        if choice_idx == 0:
                                lose_hp.call(8)
                                var artifact := Content.random_unowned_artifact(artifacts)
                                if not artifact.is_empty():
                                        mut["artifacts"] = artifacts + [String(artifact.id)]
                                        outcome = "Алтарь пьёт твою кровь. Из костей поднимается реликвия: «%s» — %s" % [artifact.name, artifact.desc]
                                else:
                                        mut["coins"] = coins + 25
                                        outcome = "Алтарь пьёт твою кровь, но реликвий у него больше нет. Вместо них — горсть костяных монет (+25)."
                        else:
                                outcome = "Алтарь остаётся ждать следующего должника."
                "ghost_table":
                        if choice_idx == 0:
                                if coins < 15:
                                        outcome = "Призрачный крупье презрительно моргает: у тебя недостаточно монет."
                                else:
                                        mut["coins"] = coins - 15
                                        if randf() < 0.5:
                                                mut["coins"] = int(mut.get("coins", coins)) + 40
                                                outcome = "Ты играешь вслепую против невидимых рук... и выигрываешь! Призраки недовольно рассеиваются (+40 монет)."
                                        else:
                                                outcome = "Карты играют сами против тебя. Ставка уходит в никуда (−15 монет)."
                        else:
                                outcome = "Ты отходишь от стола. Тени разочарованно шелестят."
                "rat_cage":
                        if choice_idx == 0:
                                if randf() < 0.6:
                                        mut["coins"] = coins + 18
                                        outcome = "Крыса ведёт тебя к щели в стене, где спрятан чей-то заначенный кошель (+18 монет)."
                                else:
                                        lose_hp.call(6)
                                        outcome = "Крыса вцепляется тебе в руку и исчезает в темноте (−6 HP). Благодарность шулеров."
                        else:
                                outcome = "Крыса разочарованно пискнет вслед."
                "swamp_deck":
                        if choice_idx == 0:
                                mut["deck"] = deck + [Cards.random_number_card(), Cards.random_number_card()]
                                lose_hp.call(4)
                                outcome = "Карты сухие, руки — нет. Две числовые карты в колоде, но кожа чешется (−4 HP)."
                        else:
                                outcome = "Ты оставляешь колоду мёртвой луже."
                "merchant_shade":
                        if choice_idx == 0:
                                if artifacts.is_empty():
                                        outcome = "«У тебя нечего продать», — шепчет тень и гасит фонарь."
                                else:
                                        var idx := randi() % artifacts.size()
                                        var sold: String = artifacts[idx]
                                        var kept: Array = artifacts.duplicate()
                                        kept.remove_at(idx)
                                        mut["artifacts"] = kept
                                        mut["coins"] = coins + 45
                                        var sold_name: String = Content.artifact_by_id(sold).get("name", sold)
                                        outcome = "Тень платит 45 монет за «%s». Фонарь вспыхивает на миг довольным зелёным." % sold_name
                        else:
                                outcome = "Фонарь гаснет с шипением."
                "tar_fountain":
                        if choice_idx == 0:
                                mut["hp"] = _clamp(hp + 12, 1, max_hp)
                                outcome = "Тёплая смола затягивает раны (+12 HP). Пахнет почему-то воском."
                        else:
                                mut["max_hp"] = max_hp + 8
                                mut["hp"] = _clamp(hp - 5, 1, max_hp + 8)
                                outcome = "На вкус — как забытые клятвы. Что-то внутри крепнет (+8 к макс. HP), но глоток обжигает (−5 HP)."
                "axe_scar":
                        if choice_idx == 0:
                                var numbers: Array = deck.filter(func(c): return String(c.kind) == "number")
                                if numbers.is_empty():
                                        outcome = "«В твоей колоде нечего срезать», — удивляется мясник."
                                else:
                                        var victim: Dictionary = numbers[randi() % numbers.size()]
                                        mut["deck"] = deck.filter(func(c): return c.id != victim.id)
                                        mut["hp"] = _clamp(hp + 10, 1, max_hp)
                                        outcome = "Топор падает — одна карта рассыпается прахом. Становишься крепче (+10 HP)."
                        else:
                                outcome = "Мясник продолжает точить топор."
                "joker_mask":
                        if choice_idx == 0:
                                mut["deck"] = deck + [Cards.make_card("wild", "wild4")]
                                lose_hp.call(7)
                                outcome = "Маска прилипает к лицу холодными пальцами, затем падает в твою руку картой «Дикая +4» (−7 HP)."
                        else:
                                mut["coins"] = coins + 10
                                outcome = "Из трещин маски высыпаются монеты (+10). Смолк и смех."
        var final := mut.duplicate()
        final["event_outcome"] = outcome
        final["event_choice_made"] = true
        apply(final)


func continue_event() -> void:
        if screen != "event":
                return
        var next_room := room + 1
        if next_room >= 4:
                apply({"room": next_room, "doors": ["boss"], "screen": "doors"})
        else:
                apply({"room": next_room, "doors": roll_doors(), "screen": "doors"})


# ================== ЛАВКА ==================

func buy_card(idx: int) -> void:
        if shop.is_empty() or screen != "shop":
                return
        var offers: Array = shop.cards
        if idx < 0 or idx >= offers.size():
                return
        var offer: Dictionary = offers[idx]
        if bool(offer.sold) or coins < int(offer.price):
                return
        var cards: Array = offers.duplicate(true)
        cards[idx]["sold"] = true
        var new_shop := shop.duplicate()
        new_shop["cards"] = cards
        apply({"coins": coins - int(offer.price), "deck": deck + [offer.card], "shop": new_shop})


func buy_artifact() -> void:
        if shop.is_empty() or screen != "shop":
                return
        var art_id := String(shop.artifact_id)
        if art_id == "" or bool(shop.artifact_sold) or coins < int(shop.artifact_price):
                return
        var new_shop := shop.duplicate()
        new_shop["artifact_sold"] = true
        apply({"coins": coins - int(shop.artifact_price), "artifacts": artifacts + [art_id], "shop": new_shop, "show_deck": false})


func buy_heal() -> void:
        if shop.is_empty() or screen != "shop":
                return
        if bool(shop.heal_used) or hp >= max_hp or coins < 12:
                return
        var new_shop := shop.duplicate()
        new_shop["heal_used"] = true
        apply({"coins": coins - 12, "hp": _clamp(hp + 14, 1, max_hp), "shop": new_shop})


func open_deck_remove() -> void:
        if shop.is_empty() or bool(shop.remove_used) or coins < 14:
                return
        apply({"show_deck": true, "deck_remove_mode": true})


func remove_card(card_id: String) -> void:
        if shop.is_empty() or bool(shop.remove_used) or coins < 14 or deck.size() <= 8:
                return
        var new_shop := shop.duplicate()
        new_shop["remove_used"] = true
        apply({
                "coins": coins - 14,
                "deck": deck.filter(func(c): return String(c.id) != card_id),
                "shop": new_shop, "show_deck": false, "deck_remove_mode": false,
        })


func leave_shop() -> void:
        if screen != "shop":
                return
        var next_room := room + 1
        if next_room >= 4:
                apply({"room": next_room, "doors": ["boss"], "screen": "doors", "show_deck": false, "deck_remove_mode": false})
        else:
                apply({"room": next_room, "doors": roll_doors(), "screen": "doors", "show_deck": false, "deck_remove_mode": false})


# ================== МОДАЛКИ ==================

func toggle_rules(v := true) -> void:
        show_rules = v
        state_changed.emit()


func close_deck() -> void:
        apply({"show_deck": false, "deck_remove_mode": false})

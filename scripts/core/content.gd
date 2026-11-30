# Uno Dos Tres Fight — враги, артефакты, события (перенос content.ts)
class_name Content

const FLOOR_NAMES := ["Крипта Ставок", "Зал Ставок", "Чертог Джокера"]

# ===================== АРТЕФАКТЫ =====================
const ARTIFACTS := [
        {"id": "rat_fang", "name": "Клык крысы", "desc": "Числовые красные карты наносят +2 урона.", "icon": "rat", "price": 30},
        {"id": "amber_decoy", "name": "Янтарная обманка", "desc": "«Пропуск» оглушает врага на 2 его хода вместо одного.", "icon": "hourglass", "price": 28},
        {"id": "dead_wallet", "name": "Кошель мертвеца", "desc": "+30% монет за победы в боях.", "icon": "wallet", "price": 26},
        {"id": "torn_deck", "name": "Порванная колода", "desc": "В начале каждого раунда враг теряет 1 карту из руки.", "icon": "scissors", "price": 34},
        {"id": "blacklist", "name": "Чёрный список", "desc": "«Возмездие +2» и «Дикая +4» наносят +3 урона.", "icon": "ban", "price": 32},
        {"id": "dealer_cloak", "name": "Плащ фосорщика", "desc": "Числовые карты врага наносят тебе на 1 меньше урона.", "icon": "shield", "price": 30},
        {"id": "blood_stake", "name": "Кровавая ставка", "desc": "Победа в раунде лечит тебя на 4 HP.", "icon": "droplets", "price": 28},
        {"id": "joker_eye", "name": "Око Джокера", "desc": "Каждый бой ты начинаешь с 8 карт вместо 7.", "icon": "eye", "price": 32},
        {"id": "copper_bell", "name": "Медный колокол", "desc": "«Реверс» наносит +3 урона и оглушает врага.", "icon": "bell", "price": 30},
        {"id": "bone_trump", "name": "Костяной козырь", "desc": "Первая карта, сыгранная тобой в раунде, наносит +3 урона.", "icon": "crown", "price": 26},
        {"id": "joker_heart", "name": "Сердце джокера", "desc": "Дикие карты наносят +2 урона.", "icon": "heart", "price": 30},
]


static func artifact_by_id(id: String) -> Dictionary:
        for a in ARTIFACTS:
                if a.id == id:
                        return a
        return {}


static func random_unowned_artifact(owned: Array) -> Dictionary:
        var pool: Array = ARTIFACTS.filter(func(a): return not owned.has(a.id))
        if pool.is_empty():
                return {}
        return pool[randi() % pool.size()]


# ===================== ВРАГИ =====================
# deck_spec — спецификация колоды для Cards.build_enemy_deck()
const FLOOR1 := [
        {"id": "rat", "name": "Крыса-шулер", "title": "сторож нижних ставок", "hp": 24, "cunning": "basic", "coins": 9, "boss": false,
                "quote": "«Пи-и-и... твоя шкура — ставка, мясо.»",
                "deck_spec": {"colors": {"green": [1, 2, 3, 4, 5, 6], "red": [1, 3, 5]}, "wilds": 1}},
        {"id": "skeleton_dealer", "name": "Скелет-раздающий", "title": "мёртвый служащий крипты", "hp": 26, "cunning": "basic", "coins": 10, "boss": false,
                "quote": "«Карты раздаю честно. Честно мертвенно.»",
                "deck_spec": {"colors": {"red": [2, 3, 4, 5, 6, 7], "blue": [3, 5, 6]},
                        "extra": [{"kind": "skip", "color": "red", "count": 1}, {"kind": "skip", "color": "blue", "count": 1}], "wilds": 1}},
        {"id": "goblin_usurer", "name": "Гоблин-ростовщик", "title": "золотой зуб крипты", "hp": 28, "cunning": "basic", "coins": 11, "boss": false,
                "quote": "«Проценты растут быстрее тебя, свежак.»",
                "deck_spec": {"colors": {"yellow": [3, 4, 5, 6, 7], "green": [2, 4, 6]},
                        "extra": [{"kind": "draw2", "color": "yellow", "count": 1}, {"kind": "draw2", "color": "green", "count": 1}], "wilds": 1}},
        {"id": "zombie_gambler", "name": "Зомби-игрок", "title": "игрок, забывший уйти", "hp": 30, "cunning": "basic", "coins": 12, "boss": false,
                "quote": "«Ещё... одну... партию... ххх...»",
                "deck_spec": {"colors": {"blue": [1, 2, 3, 4, 5, 6, 7, 8], "red": [2, 4, 6]},
                        "extra": [{"kind": "reverse", "color": "blue", "count": 1}], "wilds": 2}},
]

const FLOOR2 := [
        {"id": "ghost_lady", "name": "Призрачная дама", "title": "вдова Зала Ставок", "hp": 38, "cunning": "basic", "coins": 13, "boss": false,
                "quote": "«Ты играешь, как живёшь — слишком громко.»",
                "deck_spec": {"colors": {"blue": [4, 5, 6, 7, 8, 9], "yellow": [5, 7, 8]},
                        "extra": [{"kind": "reverse", "color": "blue", "count": 2}, {"kind": "reverse", "color": "yellow", "count": 1}], "wilds": 2}},
        {"id": "chain_collector", "name": "Цепной сборщик", "title": "залогодержатель долгов", "hp": 40, "cunning": "basic", "coins": 14, "boss": false,
                "quote": "«Каждая твоя карта — звено на твоей шее.»",
                "deck_spec": {"colors": {"red": [5, 6, 7, 8], "blue": [5, 6, 7, 8], "green": [5, 7], "yellow": [6, 8]},
                        "extra": [{"kind": "draw2", "color": "red", "count": 1}, {"kind": "draw2", "color": "blue", "count": 1}, {"kind": "skip", "color": "green", "count": 1}], "wilds": 2}},
        {"id": "poltergeist", "name": "Полтергейст-шулер", "title": "руками не служит", "hp": 42, "cunning": "basic", "coins": 15, "boss": false,
                "quote": "«Смотри — карты тасуются сами. Как и счёт.»",
                "deck_spec": {"colors": {"green": [3, 5, 7, 8, 9], "red": [4, 6, 8]},
                        "extra": [{"kind": "skip", "color": "green", "count": 2}, {"kind": "skip", "color": "red", "count": 1}], "wilds": 3}},
        {"id": "mummy_banker", "name": "Мумия-банкир", "title": "хранитель ancient вкладов", "hp": 44, "cunning": "basic", "coins": 16, "boss": false,
                "quote": "«Ваши кости — актив. Ваши карты — пассив.»",
                "deck_spec": {"colors": {"yellow": [4, 6, 7, 8, 9], "blue": [5, 7, 9]},
                        "extra": [{"kind": "draw2", "color": "yellow", "count": 2}, {"kind": "draw2", "color": "blue", "count": 1}], "wilds": 2, "wild4s": 1}},
]

const FLOOR3 := [
        {"id": "demon_gambler", "name": "Демон-азартчик", "title": "горячая рука Чертога", "hp": 52, "cunning": "basic", "coins": 17, "boss": false,
                "quote": "«Гори со мной. Ставка — душа.»",
                "deck_spec": {"colors": {"red": [7, 8, 9, 9], "yellow": [7, 8], "green": [7, 8], "blue": [7, 9]},
                        "extra": [{"kind": "skip", "color": "red", "count": 2}, {"kind": "skip", "color": "yellow", "count": 1}], "wilds": 2, "wild4s": 2}},
        {"id": "renegade_joker", "name": "Джокер-отступник", "title": "беглый шут Владыки", "hp": 55, "cunning": "basic", "coins": 18, "boss": false,
                "quote": "«Я сбежал от Владыки, но не от игры.»",
                "deck_spec": {"colors": {"red": [6, 7, 8, 9], "green": [6, 7, 8], "blue": [7, 8], "yellow": [6, 8]},
                        "extra": [{"kind": "reverse", "color": "red", "count": 1}, {"kind": "reverse", "color": "green", "count": 1}], "wilds": 4, "wild4s": 1}},
        {"id": "stake_devourer", "name": "Пожиратель ставок", "title": "голод древнего стола", "hp": 58, "cunning": "basic", "coins": 19, "boss": false,
                "quote": "«ЧАВК. Ещё. ЧАВК.»",
                "deck_spec": {"colors": {"red": [7, 8, 9], "yellow": [8, 9], "green": [7, 9], "blue": [8, 9]},
                        "extra": [{"kind": "draw2", "color": "red", "count": 1}, {"kind": "draw2", "color": "blue", "count": 1}, {"kind": "skip", "color": "green", "count": 1}], "wilds": 1, "wild4s": 2}},
        {"id": "dealer_shadow", "name": "Тень крупье", "title": "то, что осталось от рук", "hp": 60, "cunning": "smart", "coins": 20, "boss": false,
                "quote": "«...»",
                "deck_spec": {"colors": {"red": [5, 7, 8, 9], "blue": [5, 7, 8, 9], "green": [7, 8], "yellow": [7, 9]},
                        "extra": [{"kind": "skip", "color": "red", "count": 1}, {"kind": "skip", "color": "blue", "count": 1}, {"kind": "skip", "color": "green", "count": 1},
                                {"kind": "reverse", "color": "yellow", "count": 1}, {"kind": "reverse", "color": "red", "count": 1}], "wilds": 2, "wild4s": 1}},
]

const BOSSES := [
        {"id": "bone_dealer", "name": "Скелетный Крупье", "title": "хозяин Крипты Ставок", "hp": 70, "cunning": "smart", "coins": 24, "boss": true,
                "quote": "«Добро пожаловать в мою крипту. Уход отсюда один — через стол.»",
                "deck_spec": {"colors": {"red": [3, 5, 7, 8, 9, 9], "blue": [3, 5, 7, 8, 9], "green": [5, 7, 9]},
                        "extra": [{"kind": "skip", "color": "red", "count": 1}, {"kind": "skip", "color": "blue", "count": 1}, {"kind": "skip", "color": "green", "count": 1},
                                {"kind": "draw2", "color": "red", "count": 1}, {"kind": "draw2", "color": "blue", "count": 1}], "wilds": 3, "wild4s": 1}},
        {"id": "lich_banker", "name": "Лич-Банкир", "title": "владелец всех долгов Зала", "hp": 90, "cunning": "smart", "coins": 32, "boss": true,
                "quote": "«Я скупил души половины этажа. Твоя — последняя строка баланса.»",
                "deck_spec": {"colors": {"red": [6, 7, 8, 9], "blue": [6, 7, 8, 9], "green": [7, 8, 9], "yellow": [6, 8, 9]},
                        "extra": [{"kind": "draw2", "color": "red", "count": 1}, {"kind": "draw2", "color": "yellow", "count": 1}, {"kind": "draw2", "color": "green", "count": 1},
                                {"kind": "skip", "color": "blue", "count": 1}, {"kind": "reverse", "color": "red", "count": 1}], "wilds": 4, "wild4s": 2}},
        {"id": "bone_joker", "name": "Джокер, Владыка Костей", "title": "хозяин Чертога и этой ставки", "hp": 110, "cunning": "smart", "coins": 45, "boss": true,
                "quote": "«ВСЯ МОЯ ЖИЗНЬ — ОДНА БЕСКОНЕЧНАЯ РАЗДАЧА. СЫГРАЕМ ФИНАЛ?»",
                "deck_spec": {"colors": {"red": [7, 8, 9, 9], "green": [7, 8, 9], "blue": [7, 8, 9], "yellow": [7, 8, 9]},
                        "extra": [{"kind": "skip", "color": "red", "count": 1}, {"kind": "skip", "color": "green", "count": 1}, {"kind": "draw2", "color": "blue", "count": 1},
                                {"kind": "draw2", "color": "yellow", "count": 1}, {"kind": "reverse", "color": "red", "count": 1}, {"kind": "reverse", "color": "blue", "count": 1}], "wilds": 5, "wild4s": 3}},
]

const FLOOR_ENEMIES := [FLOOR1, FLOOR2, FLOOR3]


static func get_enemy_by_id(id: String) -> Dictionary:
        for list in FLOOR_ENEMIES:
                for e in list:
                        if e.id == id:
                                return e
        for b in BOSSES:
                if b.id == id:
                        return b
        return {}


static func portrait_path(id: String) -> String:
        return "res://assets/portraits/%s.jpg" % id


# ===================== СОБЫТИЯ =====================
const EVENTS := [
        {"id": "bone_altar", "name": "Костяной алтарь",
                "text": "Из груды позвонков сложен алтарь. В центре — вырез, по форме напоминающий кусок живой плоти. Алтарь ждёт крови.",
                "icon": "skull",
                "choices": [
                        {"label": "Пожертвовать 8 HP", "hint": "алтарь подарит артефакт"},
                        {"label": "Уйти, не оглядываясь", "hint": "без последствий"},
                ]},
        {"id": "ghost_table", "name": "Стол призраков",
                "text": "За полупрозрачным столом сидят бесплотные игроки. Они не видят тебя, но крупье-тень жестом приглашает к игре. Ставка — 15 монет.",
                "icon": "moon",
                "choices": [
                        {"label": "Сыграть партию (15 монет)", "hint": "шанс 50%: выигрыш 40 монет"},
                        {"label": "Отказаться", "hint": "призраки не гонятся за трусами"},
                ]},
        {"id": "rat_cage", "name": "Клетка с крысой",
                "text": "В ржавой клетке мечется крыса с янтарными глазами. В её глазах — хитрость и обещание. Возможно, она чей-то шулер.",
                "icon": "rat",
                "choices": [
                        {"label": "Выпустить крысу", "hint": "60%: приведёт к кладу, 40%: укусит (−6 HP)"},
                        {"label": "Пройти мимо", "hint": "крыса разочарованно пискнет"},
                ]},
        {"id": "swamp_deck", "name": "Колода в луже",
                "text": "В чёрной луже плавает чья-то колода. Карты на удивление сухие — лужа мертва, как и всё здесь. Но руки после такой воды чешутся неделями.",
                "icon": "droplets",
                "choices": [
                        {"label": "Подобрать колоду", "hint": "+2 числовые карты, но −4 HP"},
                        {"label": "Не марать руки", "hint": "без последствий"},
                ]},
        {"id": "merchant_shade", "name": "Тень с фонарём",
                "text": "Фигура в плаще держит фонарь вверх ногами. «Я коллекционирую реликвии этого места, — шепчет она. — Предложу за твою хорошую цену».",
                "icon": "lamp",
                "choices": [
                        {"label": "Отдать случайный артефакт", "hint": "+45 монет"},
                        {"label": "Отказаться", "hint": "фонарь погаснет с шипением"},
                ]},
        {"id": "tar_fountain", "name": "Фонтан чёрной смолы",
                "text": "Из каменной пасти сочится тёплая смола. На её поверхности плавают отблески свечей. Одни моются — другие пьют.",
                "icon": "flame",
                "choices": [
                        {"label": "Омыть раны", "hint": "+12 HP"},
                        {"label": "Отпить глоток", "hint": "+8 к макс. HP, но −5 HP"},
                ]},
        {"id": "axe_scar", "name": "Мясник с топором",
                "text": "Мясник в фартуке точит топор. «Колода — как туша: лишнее надо срезать, — говорит он. — Срежу с тебя одну слабую карту. Станешь крепче».",
                "icon": "axe",
                "choices": [
                        {"label": "Позволить срезать", "hint": "случайная числовая карта уйдёт из колоды, +10 HP"},
                        {"label": "Отказаться", "hint": "топор продолжает точиться"},
                ]},
        {"id": "joker_mask", "name": "Разбитая маска",
                "text": "На полу — фарфоровая маска шута с трещиной через всю щёку. Что-то внутри неё тихо смеётся.",
                "icon": "smile",
                "choices": [
                        {"label": "Надеть маску", "hint": "Дикая +4 в колоду, но −7 HP"},
                        {"label": "Растоптать", "hint": "+10 монет из трещин высыпаются монеты"},
                ]},
]


static func get_event_by_id(id: String) -> Dictionary:
        for e in EVENTS:
                if e.id == id:
                        return e
        return {}

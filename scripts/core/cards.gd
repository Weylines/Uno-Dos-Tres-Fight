# Uno Dos Tres Fight — карты УНО (перенос cards.ts)
class_name Cards

const COLORS := ["red", "yellow", "green", "blue"]

const COLOR_NAMES := {
	"red": "красный",
	"yellow": "жёлтый",
	"green": "зелёный",
	"blue": "синий",
}

static var _uid := 0


static func next_card_id() -> String:
	_uid += 1
	return "c%d" % _uid


static func make_card(color: String, kind: String, value: int = 0) -> Dictionary:
	return {"id": next_card_id(), "color": color, "kind": kind, "value": value}


static func shuffle_arr(arr: Array) -> Array:
	var a: Array = arr.duplicate()
	a.shuffle()
	return a


static func card_name(card: Dictionary) -> String:
	match String(card.kind):
		"number":
			return "%s %d" % [COLOR_NAMES[card.color], int(card.value)]
		"skip":
			return "Пропуск (%s)" % COLOR_NAMES[card.color]
		"reverse":
			return "Реверс (%s)" % COLOR_NAMES[card.color]
		"draw2":
			return "Возмездие +2 (%s)" % COLOR_NAMES[card.color]
		"wild":
			return "Дикая карта"
		"wild4":
			return "Дикая +4"
	return "?"


# Урон карты при розыгрыше
static func card_base_damage(card: Dictionary) -> int:
	match String(card.kind):
		"number":
			return 1 if int(card.value) == 0 else int(card.value)
		"skip":
			return 5
		"reverse":
			return 4
		"draw2":
			return 4
		"wild":
			return 2
		"wild4":
			return 8
	return 0


# Цена карты при подсчёте бонуса за проигранный раунд (как в классическом УНО)
static func card_score_value(card: Dictionary) -> int:
	match String(card.kind):
		"number":
			return 1 if int(card.value) == 0 else int(card.value)
		"skip":
			return 5
		"reverse":
			return 4
		"draw2":
			return 4
		"wild":
			return 3
		"wild4":
			return 8
	return 0


static func hand_score(cards: Array) -> int:
	var s := 0
	for c in cards:
		s += card_score_value(c)
	return s


static func instantiate_deck(cards: Array) -> Array:
	var out: Array = []
	for c in cards:
		out.append({"id": next_card_id(), "color": c.color, "kind": c.kind, "value": int(c.value)})
	return out


# Стартовая колода игрока: 4 цвета x (2,4,5,7,9 + Пропуск) + Реверс + 2 Диких + 2 Диких +4
static func starting_deck() -> Array:
	var deck: Array = []
	for color in COLORS:
		for v in [2, 4, 5, 7, 9]:
			deck.append(make_card(color, "number", v))
		deck.append(make_card(color, "skip"))
	deck.append(make_card("green", "reverse"))
	deck.append(make_card("wild", "wild"))
	deck.append(make_card("wild", "wild"))
	deck.append(make_card("wild", "wild4"))
	deck.append(make_card("wild", "wild4"))
	return deck


# --- Генератор колод врагов ---
# spec = {"colors": {"red": [2,3], ...}, "extra": [{"kind": "skip", "color": "red", "count": 1}], "wilds": 1, "wild4s": 0}
static func build_enemy_deck(spec: Dictionary) -> Array:
	var deck: Array = []
	var colors: Dictionary = spec.get("colors", {})
	for color in colors.keys():
		for v in colors[color]:
			deck.append(make_card(String(color), "number", int(v)))
	for e in spec.get("extra", []):
		var col: String = e.get("color", "wild")
		for i in int(e.get("count", 1)):
			deck.append(make_card(col, String(e.kind)))
	for i in int(spec.get("wilds", 0)):
		deck.append(make_card("wild", "wild"))
	for i in int(spec.get("wild4s", 0)):
		deck.append(make_card("wild", "wild4"))
	return deck


# Случайная числовая карта (для наград/событий)
static func random_number_card() -> Dictionary:
	var color: String = COLORS[randi() % COLORS.size()]
	var value := 1 + randi() % 9
	return make_card(color, "number", value)


# Генерация варианта награды по весам редкости
static func random_reward_card(boss := false) -> Dictionary:
	var roll := randf() * 100.0
	var kind: String
	if boss:
		if roll < 18.0:
			kind = "number"
		elif roll < 36.0:
			kind = "skip"
		elif roll < 52.0:
			kind = "reverse"
		elif roll < 68.0:
			kind = "draw2"
		elif roll < 87.0:
			kind = "wild"
		else:
			kind = "wild4"
	else:
		if roll < 42.0:
			kind = "number"
		elif roll < 57.0:
			kind = "skip"
		elif roll < 69.0:
			kind = "reverse"
		elif roll < 81.0:
			kind = "draw2"
		elif roll < 93.0:
			kind = "wild"
		else:
			kind = "wild4"
	if kind == "number":
		return random_number_card()
	if kind == "wild" or kind == "wild4":
		return make_card("wild", kind)
	var color: String = COLORS[randi() % COLORS.size()]
	return make_card(color, kind)


static func card_price(card: Dictionary) -> int:
	match String(card.kind):
		"number":
			return 6
		"skip":
			return 11
		"reverse":
			return 11
		"draw2":
			return 12
		"wild":
			return 16
		"wild4":
			return 22
	return 0

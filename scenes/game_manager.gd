extends Control

@onready var hand_area = $HandArea
var card_ui_scene = preload("res://scenes/card_ui.tscn")

# Загружаем наши карты
var strike_data = preload("res://cards/strike.tres")
var guard_data = preload("res://cards/guard.tres")

func _ready():
	# Создаем 3 карты в руке для теста
	spawn_card_in_hand(strike_data, 0)
	spawn_card_in_hand(strike_data, 1)
	spawn_card_in_hand(strike_data, 2)

func spawn_card_in_hand(data: CardData, index: int):
	var new_card = card_ui_scene.instantiate()
	new_card.card_data = data
	
	# Добавляем карту в наш HandArea
	hand_area.add_child(new_card)
	
	# Расставляем карты в ряд
	new_card.position = Vector2(index * 120, 0) 

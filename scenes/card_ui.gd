extends Control
class_name CardUI

var card_data: CardData
var start_position: Vector2
var is_dragging: bool = false

func _ready():
	start_position = global_position

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			start_drag()
		else:
			end_drag()

func _process(delta):
	if is_dragging:
		global_position = get_global_mouse_position() - size / 2

func start_drag():
	is_dragging = true
	z_index = 100 

func end_drag():
	is_dragging = false
	z_index = 0
	global_position = start_position

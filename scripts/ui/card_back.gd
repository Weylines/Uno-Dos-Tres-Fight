# Uno Dos Tres Fight — рубашка карты с костяным символом
class_name CardBack extends Button

const SIZES := {"xs": 34.0, "sm": 66.0, "md": 96.0, "lg": 108.0, "xl": 138.0}

var card_size := "xs"
var count := -1
var _count_label: Label


func _init(size_name := "xs") -> void:
	card_size = size_name
	var w: float = SIZES[size_name]
	custom_minimum_size = Vector2(w, w * 1.5)
	focus_mode = Control.FOCUS_NONE
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(st, empty)


func set_count(n: int) -> void:
	count = n
	if is_instance_valid(_count_label):
		_count_label.text = str(n)
		_count_label.visible = n >= 0


func _ready() -> void:
	_count_label = UITheme.label("0" if count >= 0 else "", 11, UITheme.BONE, true)
	_count_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_count_label.offset_left = -22
	_count_label.offset_top = -20
	_count_label.offset_right = -6
	_count_label.offset_bottom = -2
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_count_label)
	_count_label.text = str(count) if count >= 0 else ""
	_count_label.visible = count >= 0


func _draw() -> void:
	var cw := size.x
	var ch := size.y
	var face := StyleBoxFlat.new()
	face.bg_color = Color("1d150e")
	face.set_corner_radius_all(int(cw * 0.09))
	face.set_border_width_all(2)
	face.border_color = Color("3a2d1e")
	draw_style_box(face, Rect2(Vector2.ZERO, size))

	var bone := Color(0.878, 0.835, 0.7, 0.85)
	var c := Vector2(cw / 2.0, ch / 2.0)
	var r := cw * 0.26
	draw_arc(c, r, 0, TAU, 32, bone, maxf(1.5, cw * 0.035), true)
	var thick := maxf(2.0, cw * 0.075)
	draw_line(c + Vector2(-r * 0.7, -r * 0.42), c + Vector2(r * 0.7, r * 0.42), bone, thick)
	draw_line(c + Vector2(-r * 0.7, r * 0.42), c + Vector2(r * 0.7, -r * 0.42), bone, thick)
	draw_circle(c, cw * 0.07, bone)

# Uno Dos Tres Fight — карта УНО (рисование кодом)
class_name CardView extends Button

const SIZES := {"xs": 34.0, "sm": 66.0, "md": 96.0, "lg": 108.0, "xl": 138.0}

const FACE := {
	"red": {"base": Color("a03c31"), "dark": Color("5d1c19"), "ink": Color("4a1512")},
	"yellow": {"base": Color("c2913a"), "dark": Color("77551a"), "ink": Color("4f3810")},
	"green": {"base": Color("557a44"), "dark": Color("2c4524"), "ink": Color("22351b")},
	"blue": {"base": Color("476f92"), "dark": Color("27405a"), "ink": Color("1c3247")},
	"wild": {"base": Color("2e2317"), "dark": Color("130e08"), "ink": Color("e9dfc4")},
}

const OVAL_COL := Color(0.955, 0.925, 0.84)
const QUAD_COLORS := [Color("9c3a30"), Color("3c5a78"), Color("b98a2e"), Color("4a6d3f")]
const CORNER_COL := Color("f2e8d0")

var card: Dictionary
var card_size := "md"
var active_color := ""
var playable := false
var dimmed := false


func _init(card_d: Dictionary, size_name := "md") -> void:
	card = card_d
	card_size = size_name
	var w: float = SIZES[size_name]
	custom_minimum_size = Vector2(w, w * 1.5)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(st, empty)


func _draw() -> void:
	var cw := size.x
	var ch := size.y
	var base: Dictionary = FACE[String(card.color)]
	var radius := int(cw * 0.09)

	# фон карты
	var face := StyleBoxFlat.new()
	face.bg_color = base.base
	face.set_corner_radius_all(radius)
	face.set_border_width_all(1)
	face.border_color = base.dark
	draw_style_box(face, Rect2(Vector2.ZERO, size))

	# лёгкая тень снизу
	var shade := StyleBoxFlat.new()
	shade.bg_color = Color(0, 0, 0, 0.22)
	shade.set_corner_radius_all(radius)
	draw_style_box(shade, Rect2(Vector2(0, ch * 0.52), Vector2(cw, ch * 0.48)))

	var kind := String(card.kind)
	var c := Vector2(cw / 2.0, ch / 2.0)
	var rx := cw * 0.36
	var ry := ch * 0.27

	# центр
	if kind != "wild" and kind != "wild4":
		var oval := _ellipse_pts(c, rx, ry, -0.10, 44)
		draw_colored_polygon(oval, OVAL_COL)
		draw_polyline(oval + PackedVector2Array([oval[0]]), Color(base.ink.r, base.ink.g, base.ink.b, 0.5), maxf(1.0, cw * 0.012), true)

	match kind:
		"number":
			_text_at(c, str(int(card.value)), int(cw * 0.44), base.ink)
		"skip":
			var r := minf(rx, ry) * 0.62
			draw_arc(c, r, 0, TAU, 40, base.ink, cw * 0.075, true)
			var a := Vector2(cos(-0.9), sin(-0.9)) * r
			draw_line(c - a, c + a, base.ink, cw * 0.075, true)
		"reverse":
			var s := cw * 0.3
			draw_line(Vector2(c.x - s * 0.85, c.y - s * 0.42), Vector2(c.x + s * 0.45, c.y - s * 0.42), base.ink, cw * 0.055)
			draw_colored_polygon(PackedVector2Array([
				Vector2(c.x + s * 0.38, c.y - s * 0.62), Vector2(c.x + s * 0.88, c.y - s * 0.42), Vector2(c.x + s * 0.38, c.y - s * 0.22),
			]), base.ink)
			draw_line(Vector2(c.x + s * 0.85, c.y + s * 0.42), Vector2(c.x - s * 0.45, c.y + s * 0.42), base.ink, cw * 0.055)
			draw_colored_polygon(PackedVector2Array([
				Vector2(c.x - s * 0.38, c.y + s * 0.62), Vector2(c.x - s * 0.88, c.y + s * 0.42), Vector2(c.x - s * 0.38, c.y + s * 0.22),
			]), base.ink)
		"draw2":
			_text_at(c, "+2", int(cw * 0.34), base.ink)
		"wild":
			_quad_ellipse(c, rx * 1.02, ry * 1.18, -0.18)
		"wild4":
			_quad_ellipse(c, rx * 1.02, ry * 1.18, -0.18)
			var bw := cw * 0.34
			var bh := cw * 0.17
			var badge := StyleBoxFlat.new()
			badge.bg_color = Color("17110b")
			badge.set_corner_radius_all(int(bh / 2.0))
			draw_style_box(badge, Rect2(Vector2(c.x - bw / 2.0, c.y + ch * 0.13), Vector2(bw, bh)))
			_text_at(Vector2(c.x, c.y + ch * 0.13 + bh / 2.0), "+4", int(cw * 0.13), OVAL_COL)

	# угловые метки
	_corner(Vector2(cw * 0.17, ch * 0.115), 0.0, cw, base)
	_corner(Vector2(cw * 0.83, ch * 0.885), PI, cw, base)

	# затемнение неиграбельных
	if dimmed:
		var d := StyleBoxFlat.new()
		d.bg_color = Color(0, 0, 0, 0.45)
		d.set_corner_radius_all(radius)
		draw_style_box(d, Rect2(Vector2.ZERO, size))

	# подсветка играбельных
	if playable:
		var glow := StyleBoxFlat.new()
		glow.draw_center = false
		glow.set_border_width_all(3)
		glow.border_color = UITheme.GOLD if not is_hovered() else Color("ffe9a8")
		glow.set_corner_radius_all(radius)
		draw_style_box(glow, Rect2(Vector2.ZERO, size))

	# кольцо активного цвета дикой карты
	if active_color != "":
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.set_border_width_all(4)
		ring.border_color = FACE[active_color].base
		ring.set_corner_radius_all(radius)
		draw_style_box(ring, Rect2(Vector2.ZERO, size))


func _corner(center: Vector2, rot: float, cw: float, base: Dictionary) -> void:
	draw_set_transform(center, rot, Vector2.ONE)
	var kind := String(card.kind)
	match kind:
		"number":
			_text_at(Vector2.ZERO, str(int(card.value)), int(cw * 0.2), CORNER_COL)
		"skip":
			var r := cw * 0.07
			draw_arc(Vector2.ZERO, r, 0, TAU, 24, CORNER_COL, cw * 0.022, true)
			var a := Vector2(cos(-0.9), sin(-0.9)) * r
			draw_line(-a, a, CORNER_COL, cw * 0.022, true)
		"reverse":
			draw_colored_polygon(PackedVector2Array([
				Vector2(-cw * 0.05, -cw * 0.045), Vector2(cw * 0.075, 0), Vector2(-cw * 0.05, cw * 0.045),
			]), CORNER_COL)
		"draw2":
			_text_at(Vector2.ZERO, "+2", int(cw * 0.17), CORNER_COL)
		"wild":
			_quad_circle(Vector2.ZERO, cw * 0.07, -0.4)
		"wild4":
			_text_at(Vector2.ZERO, "+4", int(cw * 0.17), CORNER_COL)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _text_at(center: Vector2, txt: String, fs: int, col: Color) -> void:
	var f := UITheme.font(true)
	var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(center.x - w / 2.0 + fs * 0.035, center.y + fs * 0.36 + fs * 0.035), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.35))
	draw_string(f, Vector2(center.x - w / 2.0, center.y + fs * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _ellipse_pts(c: Vector2, rx: float, ry: float, rot: float, seg: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in seg + 1:
		var a := TAU * i / seg
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return pts


func _quad_ellipse(c: Vector2, rx: float, ry: float, rot: float) -> void:
	for q in 4:
		var pts := PackedVector2Array([c])
		for i in 17:
			var a := q * PI / 2.0 + (PI / 2.0) * i / 16.0
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
		draw_colored_polygon(pts, QUAD_COLORS[q])


func _quad_circle(c: Vector2, r: float, rot: float) -> void:
	for q in 4:
		var pts := PackedVector2Array([c])
		for i in 13:
			var a := rot + q * PI / 2.0 + (PI / 2.0) * i / 12.0
			pts.append(c + Vector2(cos(a) * r, sin(a) * r))
		draw_colored_polygon(pts, QUAD_COLORS[q])

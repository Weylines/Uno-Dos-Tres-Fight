# Uno Dos Tres Fight — векторные глифы-иконки (замена lucide-иконок)
class_name GlyphIcon extends Control

var glyph := "skull"
var glyph_color := Color("e6dcc3")


func _init(g := "skull", px := 20.0, col := Color("e6dcc3")) -> void:
        glyph = g
        glyph_color = col
        custom_minimum_size = Vector2(px, px)
        mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
        var s := minf(size.x, size.y)
        match glyph:
                "heart":
                        var c := glyph_color
                        draw_circle(_p(0.35, 0.38, s), s * 0.16, c)
                        draw_circle(_p(0.65, 0.38, s), s * 0.16, c)
                        draw_colored_polygon(_pts([[0.22, 0.44], [0.78, 0.44], [0.5, 0.86]], s), c)
                "coin":
                        draw_circle(_p(0.5, 0.5, s), s * 0.3, glyph_color)
                        draw_circle(_p(0.5, 0.5, s), s * 0.17, Color(0, 0, 0, 0.55))
                "skull":
                        var c := glyph_color
                        draw_circle(_p(0.5, 0.42, s), s * 0.27, c)
                        draw_rect(Rect2(_p(0.38, 0.6, s), Vector2(s * 0.24, s * 0.16)), c)
                        draw_circle(_p(0.41, 0.4, s), s * 0.06, Color(0, 0, 0, 0.7))
                        draw_circle(_p(0.59, 0.4, s), s * 0.06, Color(0, 0, 0, 0.7))
                        draw_line(_p(0.47, 0.72, s), _p(0.47, 0.8, s), Color(0, 0, 0, 0.7), s * 0.03)
                        draw_line(_p(0.53, 0.72, s), _p(0.53, 0.8, s), Color(0, 0, 0, 0.7), s * 0.03)
                "swords":
                        var c := glyph_color
                        draw_line(_p(0.18, 0.18, s), _p(0.78, 0.78, s), c, s * 0.08)
                        draw_line(_p(0.82, 0.18, s), _p(0.22, 0.78, s), c, s * 0.08)
                        draw_colored_polygon(_pts([[0.06, 0.06], [0.26, 0.06], [0.06, 0.26]], s), c)
                        draw_colored_polygon(_pts([[0.94, 0.06], [0.74, 0.06], [0.94, 0.26]], s), c)
                "gem":
                        draw_colored_polygon(_pts([[0.3, 0.12], [0.7, 0.12], [0.88, 0.4], [0.5, 0.9], [0.12, 0.4]], s), glyph_color)
                "scroll":
                        var c := glyph_color
                        draw_rect(Rect2(_p(0.24, 0.12, s), Vector2(s * 0.52, s * 0.76)), c, false, s * 0.06)
                        draw_line(_p(0.34, 0.34, s), _p(0.66, 0.34, s), c, s * 0.05)
                        draw_line(_p(0.34, 0.5, s), _p(0.66, 0.5, s), c, s * 0.05)
                        draw_line(_p(0.34, 0.66, s), _p(0.58, 0.66, s), c, s * 0.05)
                "store":
                        var c := glyph_color
                        draw_colored_polygon(_pts([[0.14, 0.34], [0.86, 0.34], [0.76, 0.16], [0.24, 0.16]], s), c)
                        draw_rect(Rect2(_p(0.22, 0.38, s), Vector2(s * 0.56, s * 0.44)), c, false, s * 0.06)
                        draw_rect(Rect2(_p(0.42, 0.52, s), Vector2(s * 0.16, s * 0.3)), c)
                "star":
                        draw_colored_polygon(_star(s), glyph_color)
                "rat":
                        var c := glyph_color
                        draw_circle(_p(0.5, 0.58, s), s * 0.22, c)
                        draw_circle(_p(0.36, 0.34, s), s * 0.1, c)
                        draw_circle(_p(0.64, 0.34, s), s * 0.1, c)
                        draw_line(_p(0.7, 0.6, s), _p(0.94, 0.52, s), c, s * 0.03)
                        draw_line(_p(0.7, 0.64, s), _p(0.94, 0.7, s), c, s * 0.03)
                        draw_circle(_p(0.44, 0.56, s), s * 0.04, Color(0, 0, 0, 0.7))
                "hourglass":
                        draw_colored_polygon(_pts([[0.28, 0.14], [0.72, 0.14], [0.5, 0.48]], s), glyph_color)
                        draw_colored_polygon(_pts([[0.5, 0.52], [0.28, 0.86], [0.72, 0.86]], s), glyph_color)
                "wallet":
                        var c := glyph_color
                        draw_rect(Rect2(_p(0.18, 0.26, s), Vector2(s * 0.64, s * 0.48)), c, false, s * 0.07)
                        draw_line(_p(0.18, 0.42, s), _p(0.82, 0.42, s), c, s * 0.05)
                        draw_circle(_p(0.68, 0.56, s), s * 0.05, c)
                "scissors":
                        var c := glyph_color
                        draw_line(_p(0.3, 0.14, s), _p(0.7, 0.8, s), c, s * 0.06)
                        draw_line(_p(0.7, 0.14, s), _p(0.3, 0.8, s), c, s * 0.06)
                        draw_arc(_p(0.26, 0.86, s), s * 0.09, 0, TAU, 24, c, s * 0.05, true)
                        draw_arc(_p(0.74, 0.86, s), s * 0.09, 0, TAU, 24, c, s * 0.05, true)
                "ban":
                        draw_arc(_p(0.5, 0.5, s), s * 0.3, 0, TAU, 40, glyph_color, s * 0.08, true)
                        draw_line(_p(0.29, 0.71, s), _p(0.71, 0.29, s), glyph_color, s * 0.08)
                "shield":
                        draw_colored_polygon(_pts([[0.5, 0.08], [0.86, 0.2], [0.8, 0.6], [0.5, 0.92], [0.2, 0.6], [0.14, 0.2]], s), glyph_color)
                "droplets":
                        draw_circle(_p(0.38, 0.4, s), s * 0.16, glyph_color)
                        draw_circle(_p(0.62, 0.62, s), s * 0.12, glyph_color)
                "eye":
                        var pts := PackedVector2Array()
                        for i in 41:
                                var a := -PI * i / 40.0
                                pts.append(_p(0.5 + 0.34 * cos(a), 0.5 + 0.2 * sin(a), s))
                        draw_polyline(pts, glyph_color, s * 0.06, true)
                        draw_circle(_p(0.5, 0.5, s), s * 0.09, glyph_color)
                "bell":
                        var c := glyph_color
                        var pts := PackedVector2Array()
                        for i in 33:
                                var a := PI + PI * i / 32.0
                                pts.append(_p(0.5 + 0.26 * cos(a), 0.62 + 0.3 * sin(a), s))
                        draw_polyline(pts, c, s * 0.07, true)
                        draw_line(_p(0.18, 0.64, s), _p(0.82, 0.64, s), c, s * 0.06)
                        draw_circle(_p(0.5, 0.82, s), s * 0.05, c)
                "crown":
                        draw_colored_polygon(_pts([[0.16, 0.74], [0.16, 0.34], [0.33, 0.5], [0.5, 0.24], [0.67, 0.5], [0.84, 0.34], [0.84, 0.74]], s), glyph_color)
                "moon":
                        var outer := PackedVector2Array()
                        var inner := PackedVector2Array()
                        for i in 33:
                                var a := -PI / 2.0 + PI * i / 32.0
                                outer.append(_p(0.5 + 0.3 * cos(a), 0.5 + 0.3 * sin(a), s))
                                inner.append(_p(0.38 + 0.22 * cos(a), 0.42 + 0.22 * sin(a), s))
                        var crescent := PackedVector2Array()
                        crescent.append_array(outer)
                        for i in inner.size():
                                crescent.append(inner[inner.size() - 1 - i])
                        draw_colored_polygon(crescent, glyph_color)
                "lamp":
                        var c := glyph_color
                        draw_line(_p(0.5, 0.12, s), _p(0.5, 0.4, s), c, s * 0.05)
                        draw_colored_polygon(_pts([[0.34, 0.4], [0.66, 0.4], [0.58, 0.56], [0.42, 0.56]], s), c)
                        draw_circle(_p(0.5, 0.62, s), s * 0.05, c)
                        draw_arc(_p(0.5, 0.66, s), s * 0.22, 0.4, PI - 0.4, 24, Color(c.r, c.g, c.b, 0.5), s * 0.04, true)
                "flame":
                        draw_colored_polygon(_pts([[0.5, 0.06], [0.66, 0.3], [0.78, 0.5], [0.72, 0.72], [0.5, 0.9], [0.28, 0.72], [0.22, 0.5], [0.34, 0.3]], s), glyph_color)
                "axe":
                        var c := glyph_color
                        draw_line(_p(0.3, 0.86, s), _p(0.64, 0.3, s), c, s * 0.07)
                        draw_colored_polygon(_pts([[0.58, 0.12], [0.88, 0.24], [0.7, 0.44], [0.54, 0.3]], s), c)
                "smile":
                        var c := glyph_color
                        draw_arc(_p(0.5, 0.5, s), s * 0.32, 0, TAU, 40, c, s * 0.06, true)
                        draw_arc(_p(0.5, 0.48, s), s * 0.16, 0.4, PI - 0.4, 20, c, s * 0.05, true)
                        draw_circle(_p(0.38, 0.4, s), s * 0.04, c)
                        draw_circle(_p(0.62, 0.4, s), s * 0.04, c)
                "cross":
                        draw_line(_p(0.24, 0.24, s), _p(0.76, 0.76, s), glyph_color, s * 0.09)
                        draw_line(_p(0.76, 0.24, s), _p(0.24, 0.76, s), glyph_color, s * 0.09)
                "bone":
                        var c := glyph_color
                        draw_line(_p(0.2, 0.36, s), _p(0.8, 0.64, s), c, s * 0.12)
                        draw_line(_p(0.2, 0.64, s), _p(0.8, 0.36, s), c, s * 0.12)
                        draw_circle(_p(0.5, 0.5, s), s * 0.08, c)
                "question":
                        var f := UITheme.font(true)
                        draw_string(f, Vector2(0, s * 0.78), "?", HORIZONTAL_ALIGNMENT_CENTER, s, int(s * 0.7), glyph_color)
                _:
                        draw_circle(_p(0.5, 0.5, s), s * 0.24, glyph_color)


func _p(x: float, y: float, s: float) -> Vector2:
        return Vector2(x * s, y * s)


func _pts(arr: Array, s: float) -> PackedVector2Array:
        var out := PackedVector2Array()
        for pnt in arr:
                out.append(_p(pnt[0], pnt[1], s))
        return out


func _star(s: float) -> PackedVector2Array:
        var pts := PackedVector2Array()
        for i in 10:
                var r := 0.42 if i % 2 == 0 else 0.18
                var a := -PI / 2.0 + PI * i / 5.0
                pts.append(_p(0.5 + r * cos(a), 0.5 + r * sin(a), s))
        return pts

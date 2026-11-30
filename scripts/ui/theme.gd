# Uno Dos Tres Fight — тема и хелперы интерфейса
class_name UITheme

const BG := Color("0c0906")
const PANEL := Color("17110b")
const PANEL2 := Color("241a12")
const PANEL3 := Color("2e2116")
const FG := Color("e6dcc3")
const GOLD := Color("d8b25a")
const MUTED := Color("a3936f")
const DANGER := Color("9c3a30")
const BONE := Color("efe4c8")
const BORDER_COL := Color(0.847, 0.698, 0.353, 0.18)

static var _cache := {}


static func font(bold := false, display := false) -> Font:
	var key := "b%s_d%s" % [str(bold), str(display)]
	if not _cache.has(key):
		var path := "res://assets/fonts/RuslanDisplay-Regular.ttf"
		if not display:
			path = "res://assets/fonts/OldStandardTT-Bold.ttf" if bold else "res://assets/fonts/OldStandardTT-Regular.ttf"
		_cache[key] = load(path)
	return _cache[key]


static func sb(bg: Color, border: Color = BORDER_COL, radius := 8, border_w := 1, margin := 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.set_border_width_all(border_w)
	box.border_color = border
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(margin)
	return box


static func label(text: String, size := 16, color := FG, bold := false, display := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(bold, display))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func gothic_button(text: String, primary := false, small := false) -> Button:
	var b := Button.new()
	b.text = text
	var m := 6 if small else 10
	var normal := sb(PANEL2, BORDER_COL, 8, 1, m)
	var hover := sb(PANEL3, Color(GOLD.r, GOLD.g, GOLD.b, 0.45), 8, 1, m)
	var pressed := sb(Color("1a120b"), BORDER_COL, 8, 1, m)
	var disabled := sb(Color("16110b"), BORDER_COL, 8, 1, m)
	if primary:
		normal = sb(GOLD, Color("8a6c2e"), 8, 1, m)
		hover = sb(Color("e6c56e"), Color("8a6c2e"), 8, 1, m)
		pressed = sb(Color("b8913f"), Color("8a6c2e"), 8, 1, m)
		disabled = sb(Color("5e4d28"), Color("8a6c2e"), 8, 1, m)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_override("font", font(primary, false))
	b.add_theme_font_size_override("font_size", 14 if small else 17)
	b.add_theme_color_override("font_color", Color("1a120a") if primary else FG)
	b.add_theme_color_override("font_hover_color", Color("1a120a") if primary else GOLD)
	b.add_theme_color_override("font_pressed_color", Color("1a120a") if primary else FG)
	b.add_theme_color_override("font_disabled_color", MUTED)
	return b


static func panel_box() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(PANEL, BORDER_COL, 10, 1, 12))
	return p


static func hp_bar(fill_color: Color, width := 200.0) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, 16)
	var bg_sb := sb(Color("1a130c"), BORDER_COL, 6, 1, 0)
	var fill_sb := sb(fill_color, fill_color, 6, 0, 0)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)
	return bar


# Сборка темы: шрифт по умолчанию + стили кнопок/подписей
static func build_theme() -> Theme:
	if _cache.has("theme"):
		return _cache["theme"]
	var t := Theme.new()
	t.default_font = font(false, false)
	t.default_font_size = 16
	t.set_color("font_color", "Label", FG)
	_cache["theme"] = t
	return t

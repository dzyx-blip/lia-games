class_name UITheme
extends RefCounted
## Tema UI pastel pink yang dibuat lewat kode (tanpa file .tres).

const INK := Color("6b4a4f")
const PINK := Color("ffd6e7")
const SOFT := Color("fff0f5")
const ROSE := Color("e58aab")
const LAVENDER := Color("dccbfa")


static func _box(bg: Color, border: Color, radius: int = 22, border_w: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0.7, 0.4, 0.5, 0.25)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb


static func make() -> Theme:
	var t := Theme.new()
	var font_path := "res://assets/fonts/main.ttf"
	if ResourceLoader.exists(font_path):
		t.default_font = load(font_path)
	t.default_font_size = 26
	t.set_stylebox("normal", "Button", _box(PINK, ROSE))
	t.set_stylebox("hover", "Button", _box(SOFT, ROSE))
	t.set_stylebox("pressed", "Button", _box(Color("ffbfd8"), ROSE))
	t.set_stylebox("disabled", "Button", _box(Color("eadbe2"), Color("cdb7c2")))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color("a08a93"))
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_font_size("normal_font_size", "RichTextLabel", 28)
	t.set_stylebox("panel", "PanelContainer", _box(SOFT, ROSE, 28, 4))
	var slider := StyleBoxFlat.new()
	slider.bg_color = Color("f3c6d8")
	slider.set_corner_radius_all(8)
	slider.content_margin_top = 6
	slider.content_margin_bottom = 6
	t.set_stylebox("slider", "HSlider", slider)
	var fill := StyleBoxFlat.new()
	fill.bg_color = ROSE
	fill.set_corner_radius_all(8)
	fill.content_margin_top = 6
	fill.content_margin_bottom = 6
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_color("font_color", "CheckBox", INK)
	t.set_color("font_hover_color", "CheckBox", INK)
	t.set_color("font_pressed_color", "CheckBox", INK)
	return t

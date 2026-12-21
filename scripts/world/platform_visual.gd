class_name PlatformVisual
extends Node2D
## Gambar platform bergaya kartun: sudut membulat, garis tepi hangat, bunga kecil di rumput.

var size := Vector2(100, 24)
var kind := "ground"
var pal: Dictionary = {}


func _ready() -> void:
	if Art.has_art("tiles", "ground"):
		_build_sprites()


func _draw() -> void:
	if not Art.has_art("tiles", "ground"):
		_draw_flat()


func _build_sprites() -> void:
	match kind:
		"ground":
			_strip(Art.tile("ground"), 70.0, Vector2(0, -26), size.y + 7.0)
		"moving":
			var m := Art.tile("moving")
			_piece(m, Rect2(0, 0, m.get_width(), m.get_height()), Vector2(-8, -18), Vector2(size.x + 16, m.get_height() * 0.95))
		_:
			var f := Art.tile("float")
			_strip(f, 36.0, Vector2(0, -16), f.get_height() * 1.05)


func _piece(tex: Texture2D, src: Rect2, pos: Vector2, dst: Vector2) -> void:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.region_enabled = true
	sp.region_rect = src
	sp.position = pos
	sp.scale = Vector2(dst.x / src.size.x, dst.y / src.size.y)
	add_child(sp)


## Tutup kiri/kanan tetap, bagian tengah diulang sesuai lebar.
func _strip(tex: Texture2D, cap: float, origin: Vector2, height: float) -> void:
	var th := float(tex.get_height())
	var tw := float(tex.get_width())
	var k := height / th
	var cap_w := cap * k
	if size.x <= cap_w * 2.0 + 8.0:
		_piece(tex, Rect2(0, 0, tw, th), origin, Vector2(size.x, height))
		return
	_piece(tex, Rect2(0, 0, cap, th), origin, Vector2(cap_w, height))
	_piece(tex, Rect2(tw - cap, 0, cap, th), origin + Vector2(size.x - cap_w, 0), Vector2(cap_w, height))
	var mid_w := (tw - cap * 2.0) * k
	var x := cap_w
	var end_x := size.x - cap_w
	while x < end_x - 0.5:
		var w := minf(mid_w, end_x - x)
		_piece(tex, Rect2(cap, 0, w / k, th), origin + Vector2(x, 0), Vector2(w, height))
		x += w


func _draw_flat() -> void:
	var outline := Color(str(pal.get("outline", "7a5560")))
	if kind == "ground":
		var body := StyleBoxFlat.new()
		body.bg_color = Color(str(pal.get("ground_body", "ecc9c4")))
		body.border_color = outline
		body.set_border_width_all(4)
		body.corner_radius_top_left = 22
		body.corner_radius_top_right = 22
		draw_style_box(body, Rect2(Vector2.ZERO, size))
		var grass := StyleBoxFlat.new()
		grass.bg_color = Color(str(pal.get("ground_top", "cbe8d2")))
		grass.border_color = outline
		grass.set_border_width_all(4)
		grass.corner_radius_top_left = 22
		grass.corner_radius_top_right = 22
		grass.corner_radius_bottom_left = 10
		grass.corner_radius_bottom_right = 10
		draw_style_box(grass, Rect2(Vector2.ZERO, Vector2(size.x, 34)))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(get_parent().position.x) + 13
		var x := 50.0
		while x < size.x - 40.0:
			if rng.randf() < 0.55:
				var c := Vector2(x, rng.randf_range(12.0, 24.0))
				draw_circle(c, 5.0, Color("ffb7d0"))
				draw_circle(c, 2.0, Color("fff0b8"))
			x += 64.0
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(str(pal.get("float", "dccbfa")))
		sb.border_color = outline
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(12)
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		draw_line(Vector2(14, 6), Vector2(size.x - 14, 6), Color(1, 1, 1, 0.55), 3.0)
		if kind == "moving":
			draw_colored_polygon(Art.heart_points(Vector2(size.x / 2.0, size.y / 2.0 + 2), 0.45), Color(1, 1, 1, 0.8))

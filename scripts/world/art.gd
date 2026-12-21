class_name Art
extends RefCounted
## Helper pemuat tekstur. Jika file belum ada, dipakai tekstur placeholder agar game tetap jalan.


static func _load(path: String, fallback_size: Vector2) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	var ph := PlaceholderTexture2D.new()
	ph.size = fallback_size
	return ph


static func obj(name: String) -> Texture2D:
	return _load("res://assets/art/objects/%s.png" % name, Vector2(64, 64))


## Nama lain untuk karakter yang memakai gambar yang sama.
const ALIASES := {"sign": "tiles/sign", "bird": "chick", "villager": "fox", "keeper": "ghost", "you": "you_front"}


static func character(name: String) -> Texture2D:
	var n: String = ALIASES.get(name, name)
	if n.begins_with("tiles/"):
		return tile(n.trim_prefix("tiles/"))
	return _load("res://assets/art/characters/%s.png" % n, Vector2(192, 256))


static func tile(name: String) -> Texture2D:
	return _load("res://assets/art/tiles/%s.png" % name, Vector2(128, 128))


static func fx(name: String) -> Texture2D:
	return _load("res://assets/art/fx/%s.png" % name, Vector2(64, 64))


static func has_art(sub_dir: String, name: String) -> bool:
	return ResourceLoader.exists("res://assets/art/%s/%s.png" % [sub_dir, name])


## Frame animasi jalan, mis. frame("lia", 3) -> lia_walk_03.png
static func frame(prefix: String, index: int) -> Texture2D:
	return _load("res://assets/art/characters/%s_walk_%02d.png" % [prefix, index], Vector2(148, 198))


## Sprite berdiri di tanah (titik asal di kaki) yang diskalakan ke tinggi tertentu (piksel layar).
static func sprite_h(tex: Texture2D, height: float) -> Sprite2D:
	var s := bottom_sprite(tex, 1.0)
	var k := height / maxf(1.0, float(tex.get_height()))
	s.scale = Vector2(k, k)
	return s


static func background(name: String) -> Texture2D:
	return _load("res://assets/art/backgrounds/%s.png" % name, Vector2(1280, 720))


## Sprite dengan titik asal di tengah-bawah (kaki), cocok untuk objek yang berdiri di tanah.
static func bottom_sprite(tex: Texture2D, scale_factor: float = 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.offset = Vector2(0, -tex.get_height() / 2.0)
	s.scale = Vector2(scale_factor, scale_factor)
	return s


## Titik poligon bentuk hati, berpusat di `center`. scale 1.0 kira-kira selebar 32 px.
static func heart_points(center: Vector2, scale_factor: float = 1.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 40:
		var t := TAU * i / 40.0
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(center + Vector2(x, y) * scale_factor)
	return pts

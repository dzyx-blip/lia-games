class_name Decor
extends Node2D
## Dekorasi non-fisik di atas tanah: semak, bunga, batu, pagar, dan pohon sakura. Bergoyang pelan.

const PROPS := [
	{"tex": "grass_a", "h": 46.0, "w": 5.0, "amp": 0.05},
	{"tex": "grass_b", "h": 42.0, "w": 4.0, "amp": 0.05},
	{"tex": "bush_small", "h": 68.0, "w": 2.0, "amp": 0.015},
	{"tex": "bush_big", "h": 86.0, "w": 2.0, "amp": 0.012},
	{"tex": "flowers_bush", "h": 64.0, "w": 3.0, "amp": 0.03},
	{"tex": "flowers_row", "h": 40.0, "w": 3.0, "amp": 0.03},
	{"tex": "tulip", "h": 78.0, "w": 2.0, "amp": 0.06},
	{"tex": "rock", "h": 50.0, "w": 1.0, "amp": 0.0},
	{"tex": "stump", "h": 56.0, "w": 1.0, "amp": 0.0},
	{"tex": "fence", "h": 68.0, "w": 1.0, "amp": 0.0},
]

var _sway: Array = []
var _t := 0.0


func build(platforms: Array, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var total := 0.0
	for pr in PROPS:
		total += float(pr["w"])
	for pl in platforms:
		var kind := str(pl.get("kind", "ground"))
		var x0 := float(pl.get("x", 0))
		var w := float(pl.get("w", 0))
		var top := float(pl.get("y", 620))
		if kind == "ground":
			var tx := x0 + rng.randf_range(320.0, 620.0)
			while tx < x0 + w - 220.0:
				_add("scene_tree", 300.0, Vector2(tx, top + 6.0), 0.006, rng, -1)
				tx += rng.randf_range(680.0, 1150.0)
			var x := x0 + rng.randf_range(70.0, 150.0)
			while x < x0 + w - 70.0:
				var roll := rng.randf() * total
				var chosen: Dictionary = PROPS[0]
				for pr in PROPS:
					roll -= float(pr["w"])
					if roll <= 0.0:
						chosen = pr
						break
				var h := float(chosen["h"]) * rng.randf_range(0.9, 1.15)
				var tex := Art.tile(str(chosen["tex"]))
				var disp_w := tex.get_width() * h / maxf(1.0, float(tex.get_height()))
				_add(str(chosen["tex"]), h, Vector2(x + disp_w / 2.0, top + 5.0), float(chosen["amp"]), rng, 0)
				x += disp_w + rng.randf_range(60.0, 260.0)
		elif kind == "float" and rng.randf() < 0.6:
			_add("grass_b", 30.0, Vector2(x0 + rng.randf_range(34.0, maxf(40.0, w - 34.0)), top + 4.0), 0.05, rng, 0)
	set_process(not _sway.is_empty())


func _add(tex_name: String, height: float, pos: Vector2, amp: float, rng: RandomNumberGenerator, z: int) -> void:
	var s := Art.sprite_h(Art.tile(tex_name), height)
	s.position = pos
	s.z_index = z
	s.flip_h = rng.randf() < 0.5
	add_child(s)
	if amp > 0.0:
		_sway.append({"n": s, "ph": rng.randf() * TAU, "amp": amp, "sp": rng.randf_range(0.8, 1.4)})


func _process(delta: float) -> void:
	_t += delta
	for e in _sway:
		var n: Sprite2D = e["n"]
		n.rotation = sin(_t * float(e["sp"]) + float(e["ph"])) * float(e["amp"])

extends Node2D
## Ending lucu: Lia mengira ada hantu di semak, ternyata You yang kakinya nyangkut akar.

var _bg: Background
var _lia: Sprite2D
var _you: Sprite2D
var _bush: Node2D
var _cloud: Node2D
var _card: Control


func _ready() -> void:
	GameState.input_locked = false
	AudioManager.play_music("ending")
	_bg = Background.new()
	add_child(_bg)
	_bg.setup("castle", 3200.0, null, false)

	var floor_tiles := PlatformVisual.new()
	floor_tiles.size = Vector2(2000, 160)
	floor_tiles.kind = "ground"
	floor_tiles.pal = Background.palette("castle")
	floor_tiles.position = Vector2(-300, 620)
	add_child(floor_tiles)

	_cloud = _make_cloud()
	_cloud.position = Vector2(640, 170)
	_cloud.modulate.a = 0.0
	add_child(_cloud)

	_bush = _make_bush()
	_bush.position = Vector2(1000, 625)
	add_child(_bush)

	_you = Art.sprite_h(Art.character("you_front"), 300.0)
	_you.position = Vector2(1000, 625)
	_you.visible = false
	add_child(_you)

	_lia = Art.sprite_h(Art.character("lia_front"), 330.0)
	_lia.position = Vector2(360, 625)
	add_child(_lia)

	var hud_layer := CanvasLayer.new()
	hud_layer.layer = 5
	add_child(hud_layer)
	_card = Control.new()
	_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.theme = UITheme.make()
	hud_layer.add_child(_card)

	await get_tree().create_timer(1.0).timeout
	await _run()


func _run() -> void:
	await DialogueManager.play("ending_01")
	var shake := create_tween().set_loops()
	shake.tween_property(_bush, "rotation", 0.05, 0.08)
	shake.tween_property(_bush, "rotation", -0.05, 0.08)
	await get_tree().create_timer(1.2).timeout
	shake.kill()
	_bush.rotation = 0.0
	_hop(_lia, 1)
	_you.visible = true
	_you.position = Vector2(930, 625)
	_you.rotation = 0.35
	var pop := create_tween()
	pop.tween_property(_you, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE)
	await pop.finished
	await DialogueManager.play("ending_02")
	_hop(_lia, 2)
	var fade := create_tween()
	fade.tween_property(_cloud, "modulate:a", 1.0, 4.0)
	await DialogueManager.play("ending_03")
	await DialogueManager.play("ending_04")
	GameState.set_flag("game_complete")
	GameState.unlock_costume("eternal_love")
	SaveManager.save_game()
	_show_end_card()


func _hop(node: Node2D, times: int) -> void:
	var base_y := node.position.y
	var tw := create_tween()
	for i in times:
		tw.tween_property(node, "position:y", base_y - 40.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(node, "position:y", base_y, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _make_bush() -> Node2D:
	var n := Node2D.new()
	if Art.has_art("tiles", "bush_big"):
		n.add_child(Art.sprite_h(Art.tile("bush_big"), 230.0))
	else:
		n.add_child(_BushDraw.new())
	return n


func _make_cloud() -> Node2D:
	var n := _CloudDraw.new()
	return n


func _show_end_card() -> void:
	var dim := ColorRect.new()
	dim.color = Color(1, 0.94, 0.96, 0.0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card.add_child(dim)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.add_theme_constant_override("separation", 18)
	_card.add_child(v)
	var t := Label.new()
	t.text = "TAMAT"
	t.add_theme_font_size_override("font_size", 96)
	t.add_theme_color_override("font_color", Color("e0568c"))
	t.add_theme_color_override("font_outline_color", Color.WHITE)
	t.add_theme_constant_override("outline_size", 16)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := Label.new()
	s.text = "Selamat datang di duniamu, Lia."
	s.add_theme_font_size_override("font_size", 34)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var b := Button.new()
	b.text = "Jelajah Bebas"
	b.custom_minimum_size = Vector2(320, 70)
	b.pressed.connect(func() -> void:
		AudioManager.play_sfx("button")
		SceneManager.go_menu())
	v.add_child(b)
	var tw := create_tween()
	tw.tween_property(dim, "color:a", 0.6, 1.2)


class _BushDraw extends Node2D:
	func _draw() -> void:
		var g := Color("7cc59a")
		var d := Color("5aa56f")
		draw_circle(Vector2(-50, -50), 55.0, d)
		draw_circle(Vector2(50, -50), 55.0, d)
		draw_circle(Vector2(0, -80), 70.0, g)
		draw_circle(Vector2(-35, -45), 45.0, g)
		draw_circle(Vector2(35, -45), 45.0, g)
		for i in 6:
			draw_circle(Vector2(-60 + i * 24, -50 - (i % 3) * 22), 6.0, Color("ffb7d0"))


class _CloudDraw extends Node2D:
	func _draw() -> void:
		# Awan yang entah mirip hati, entah mirip kentang.
		var col := Color(1, 1, 1, 0.95)
		draw_circle(Vector2(-60, 0), 62.0, col)
		draw_circle(Vector2(60, 0), 62.0, col)
		draw_circle(Vector2(0, 48), 70.0, col)
		draw_circle(Vector2(-95, 38), 34.0, col)
		draw_circle(Vector2(100, 40), 30.0, col)
		draw_circle(Vector2(0, 80), 44.0, col)

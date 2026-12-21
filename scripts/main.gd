extends Node2D
## Layar pembuka singkat dengan dedikasi, lalu ke menu utama.


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color("ffd6e7")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var l := Label.new()
	l.text = "LIA\n%s" % str(GameState.config.get("dedication", ""))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.add_theme_font_size_override("font_size", 56)
	l.add_theme_color_override("font_color", Color("6b4a4f"))
	layer.add_child(l)
	await get_tree().create_timer(1.6).timeout
	SceneManager.go_menu()

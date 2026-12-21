class_name SettingsPanel
extends VBoxContainer
## Slider musik, efek suara, transparansi kontrol, dan tombol mute.


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	_add_slider("Musik", "music", 0.0, 1.0)
	_add_slider("Efek suara", "sfx", 0.0, 1.0)
	_add_slider("Transparansi kontrol", "control_opacity", 0.2, 1.0)
	var mute := CheckBox.new()
	mute.text = "Bisukan semua suara"
	mute.button_pressed = bool(SaveManager.settings.get("mute", false))
	mute.toggled.connect(func(v: bool) -> void: SaveManager.set_setting("mute", v))
	add_child(mute)


func _add_slider(title: String, key: String, lo: float, hi: float) -> void:
	var label := Label.new()
	label.text = title
	add_child(label)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.05
	s.value = float(SaveManager.settings.get(key, 1.0))
	s.custom_minimum_size = Vector2(420, 36)
	s.value_changed.connect(func(v: float) -> void:
		SaveManager.set_setting(key, v)
		if key == "sfx":
			AudioManager.play_sfx("button"))
	add_child(s)

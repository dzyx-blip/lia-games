extends Control
## Menu utama: logo, Lia di tengah, latar taman bergerak perlahan, tombol-tombol.

var _panel_root: Control
var _lia: Sprite2D
var _t := 0.0


func _ready() -> void:
	theme = UITheme.make()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("menu")
	if SaveManager.has_save():
		SaveManager.load_game()

	var bg := Background.new()
	add_child(bg)
	bg.setup("meadow", 3200.0, null, true)

	var title := Label.new()
	title.text = "LIA"
	title.add_theme_font_size_override("font_size", 130)
	title.add_theme_color_override("font_color", Color("e0568c"))
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 18)
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.offset_top = 10
	add_child(title)
	var sub := Label.new()
	sub.text = str(GameState.config.get("subtitle", "A Little World Made for You"))
	sub.add_theme_font_size_override("font_size", 34)
	sub.add_theme_color_override("font_outline_color", Color.WHITE)
	sub.add_theme_constant_override("outline_size", 10)
	sub.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.offset_top = 165
	add_child(sub)

	_lia = Art.sprite_h(Art.character("lia_front"), 440.0)
	_lia.position = Vector2(400, 690)
	add_child(_lia)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	box.offset_left = -400
	box.offset_right = -70
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(box)
	if SaveManager.has_save():
		_add_button(box, "Lanjutkan", _continue)
	_add_button(box, "Mulai Baru", _new_game)
	_add_button(box, "Peta", _open_map)
	_add_button(box, "Koleksi", _open_collection)
	_add_button(box, "Pengaturan", _open_settings)
	_add_button(box, "Kredit", _open_credits)

	var ded := Label.new()
	ded.text = str(GameState.config.get("dedication", ""))
	ded.add_theme_font_size_override("font_size", 22)
	ded.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	ded.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ded.offset_top = -50
	add_child(ded)

	_panel_root = Control.new()
	_panel_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel_root)


func _process(delta: float) -> void:
	_t += delta
	_lia.position.y = 690.0 - absf(sin(_t * 2.2)) * 14.0


func _add_button(parent: Control, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 66)
	b.pressed.connect(func() -> void:
		AudioManager.play_sfx("button")
		cb.call())
	parent.add_child(b)


func _continue() -> void:
	if SaveManager.load_game():
		SceneManager.start_level(GameState.current_level_id)


func _new_game() -> void:
	if SaveManager.has_save():
		var c := VBoxContainer.new()
		c.add_theme_constant_override("separation", 14)
		var l := Label.new()
		l.text = "Progres lama akan dihapus. Mulai dari awal?"
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(520, 0)
		c.add_child(l)
		var yes := Button.new()
		yes.text = "Ya, mulai baru"
		yes.custom_minimum_size = Vector2(0, 64)
		yes.pressed.connect(_begin_new)
		c.add_child(yes)
		_show_panel("Mulai Baru", c)
	else:
		_begin_new()


func _begin_new() -> void:
	SaveManager.delete_save()
	GameState.new_game()
	SceneManager.start_level(GameState.START_LEVEL)


func _open_map() -> void:
	var m := MapPanel.new()
	m.level_chosen.connect(func(id: String) -> void:
		GameState.checkpoint = {}
		GameState.current_level_id = id
		SceneManager.start_level(id))
	_show_panel("Peta Dreamland", m)


func _open_collection() -> void:
	_show_panel("Koleksi", CollectionPanel.new())


func _open_settings() -> void:
	_show_panel("Pengaturan", SettingsPanel.new())


func _open_credits() -> void:
	var l := Label.new()
	l.text = "LIA: A Little World Made for You\n\nDibuat dengan cinta oleh %s.\n\nMesin game: Godot Engine (lisensi MIT).\nIlustrasi dan musik di build ini masih placeholder buatan skrip; ganti dengan karya asli sesuai docs/ASSET_GUIDE.md." % GameState.partner_name
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(600, 0)
	_show_panel("Kredit", l)


func _show_panel(title: String, content: Control) -> void:
	for c in _panel_root.get_children():
		c.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0.35, 0.2, 0.28, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_root.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(760, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	scroll.add_child(content)
	var back := Button.new()
	back.text = "Kembali"
	back.custom_minimum_size = Vector2(0, 62)
	back.pressed.connect(func() -> void:
		AudioManager.play_sfx("button")
		for c in _panel_root.get_children():
			c.queue_free())
	v.add_child(back)

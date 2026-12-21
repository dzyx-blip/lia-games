class_name PauseMenu
extends CanvasLayer
## Menu jeda: lanjutkan, jurnal misi, pengaturan, kembali ke menu.

var _root: Control
var _content: VBoxContainer
var _settings: SettingsPanel
var _journal: JournalPanel
var _open := false


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.make()
	_root.visible = false
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.35, 0.2, 0.28, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	center.add_child(panel)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 14)
	_content.custom_minimum_size = Vector2(520, 0)
	panel.add_child(_content)
	_show_main()


func is_open() -> bool:
	return _open


func toggle() -> void:
	if _open:
		close()
	else:
		open()


func open() -> void:
	if DialogueManager.is_active() or GameState.input_locked:
		return
	_open = true
	_root.visible = true
	get_tree().call_group("touch_buttons", "reset")
	for a in ["move_left", "move_right", "jump", "interact"]:
		Input.action_release(a)
	get_tree().paused = true
	_show_main()


func close() -> void:
	_open = false
	_root.visible = false
	get_tree().paused = false


func _clear() -> void:
	for c in _content.get_children():
		c.queue_free()


func _title(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(l)


func _button(text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 64)
	b.pressed.connect(func() -> void:
		AudioManager.play_sfx("button")
		cb.call())
	_content.add_child(b)


func _show_main() -> void:
	_clear()
	_title("Jeda")
	_button("Lanjutkan", close)
	_button("Misi", _show_journal)
	_button("Koleksi", _show_collection)
	_button("Pengaturan", _show_settings)
	_button("Simpan dan ke Menu", func() -> void:
		SaveManager.save_game()
		SceneManager.go_menu())


func _show_journal() -> void:
	_clear()
	_title("Jurnal Misi")
	_journal = JournalPanel.new()
	_content.add_child(_journal)
	_button("Kembali", _show_main)


func _show_collection() -> void:
	_clear()
	_title("Koleksi")
	_content.add_child(CollectionPanel.new())
	_button("Kembali", _show_main)


func _show_settings() -> void:
	_clear()
	_title("Pengaturan")
	_settings = SettingsPanel.new()
	_content.add_child(_settings)
	_button("Kembali", _show_main)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()
		get_viewport().set_input_as_handled()

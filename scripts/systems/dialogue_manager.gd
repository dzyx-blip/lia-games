extends CanvasLayer
## Kotak dialog bergaya typewriter. Pakai: await DialogueManager.play("id_dialog")

signal dialogue_finished(dialogue_id: String)

var _dialogues: Dictionary = {}
var _lines: Array = []
var _index := 0
var _active := false
var _typing := false
var _current_id := ""
var _tween: Tween

var _root: Control
var _panel: PanelContainer
var _name_label: Label
var _text: RichTextLabel
var _next_mark: Label


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_all()
	_build_ui()


func is_active() -> bool:
	return _active


func _load_all() -> void:
	var dir := DirAccess.open("res://data/dialogue")
	if dir == null:
		push_warning("Folder dialog tidak ditemukan.")
		return
	for file_name in dir.get_files():
		if file_name.ends_with(".json"):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/" + file_name))
			if typeof(parsed) == TYPE_DICTIONARY:
				_dialogues.merge(parsed, true)


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UITheme.make()
	_root.visible = false
	add_child(_root)

	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 280
	_panel.offset_right = -280
	_panel.offset_top = -210
	_panel.offset_bottom = -24
	_panel.gui_input.connect(_on_panel_input)
	_root.add_child(_panel)

	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(box)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 28)
	_name_label.add_theme_color_override("font_color", Color("c8588a"))
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_name_label)

	_text = RichTextLabel.new()
	_text.fit_content = false
	_text.scroll_active = false
	_text.custom_minimum_size = Vector2(0, 96)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_text)

	_next_mark = Label.new()
	_next_mark.text = "Ketuk untuk lanjut"
	_next_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_next_mark.add_theme_font_size_override("font_size", 18)
	_next_mark.modulate = Color(1, 1, 1, 0.6)
	_next_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_next_mark)


func play(dialogue_id: String) -> void:
	if _active:
		return
	if not _dialogues.has(dialogue_id):
		push_warning("Dialog tidak ditemukan: %s" % dialogue_id)
		return
	_current_id = dialogue_id
	_lines = _dialogues[dialogue_id].get("lines", [])
	if _lines.is_empty():
		return
	_index = 0
	_active = true
	GameState.input_locked = true
	_root.visible = true
	_show_line()
	await dialogue_finished
	# Tunggu dua frame fisika agar tombol Aksi yang sama tidak memicu interaksi ulang.
	await get_tree().physics_frame
	await get_tree().physics_frame
	GameState.input_locked = false


func _fmt(text: String) -> String:
	return text.replace("{partner}", GameState.partner_name).replace("{player}", str(GameState.config.get("player_name", "Lia")))


func _show_line() -> void:
	var line: Dictionary = _lines[_index]
	var speaker := _fmt(str(line.get("speaker", "")))
	_name_label.text = speaker
	_name_label.visible = speaker != ""
	_text.text = _fmt(str(line.get("text", "")))
	_text.visible_ratio = 0.0
	_next_mark.visible = false
	_typing = true
	AudioManager.play_sfx("talk")
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	var dur := maxf(0.3, _text.text.length() * 0.02)
	_tween.tween_property(_text, "visible_ratio", 1.0, dur)
	_tween.finished.connect(_on_typing_done)


func _on_typing_done() -> void:
	_typing = false
	_next_mark.visible = true


func _advance() -> void:
	if not _active:
		return
	if _typing:
		if _tween and _tween.is_valid():
			_tween.kill()
		_text.visible_ratio = 1.0
		_on_typing_done()
		return
	_index += 1
	if _index >= _lines.size():
		_active = false
		_root.visible = false
		dialogue_finished.emit(_current_id)
	else:
		_show_line()


func _on_panel_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()


func _unhandled_input(event: InputEvent) -> void:
	if _active and event.is_action_pressed("interact"):
		_advance()
		get_viewport().set_input_as_handled()

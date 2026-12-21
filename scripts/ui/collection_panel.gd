class_name CollectionPanel
extends VBoxContainer
## Koleksi: item, kostum (wardrobe), dan pendamping.

var _body: VBoxContainer
const COMPANIONS := {"mochi": "Mochi (kelinci)", "miu": "Miu (kucing)", "bubu": "Bubu (domba)"}


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	add_child(tabs)
	for entry in [["Barang", _show_items], ["Kostum", _show_costumes], ["Pendamping", _show_companions]]:
		var b := Button.new()
		b.text = entry[0]
		b.custom_minimum_size = Vector2(150, 56)
		var cb: Callable = entry[1]
		b.pressed.connect(func() -> void:
			AudioManager.play_sfx("button")
			cb.call())
		tabs.add_child(b)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 8)
	add_child(_body)
	_show_items()


func _clear() -> void:
	for c in _body.get_children():
		c.queue_free()


func _line(text: String, size: int = 24, color: Color = UITheme.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(680, 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	_body.add_child(l)
	return l


func _show_items() -> void:
	_clear()
	for id in ["pink_flower", "star_fragment", "love_letter", "memory_piece", "golden_heart"]:
		var d := GameState.item_def(id)
		_line("%s  x%d" % [str(d.get("name", id)), GameState.get_count(id)], 28)
		_line(str(d.get("desc", "")), 20, Color("8a6a73"))


func _show_costumes() -> void:
	_clear()
	var path := "res://data/costumes.json"
	var defs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for id in defs:
		var d: Dictionary = defs[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		_body.add_child(row)
		var l := Label.new()
		l.text = str(d.get("name", id))
		l.custom_minimum_size = Vector2(250, 0)
		l.add_theme_font_size_override("font_size", 26)
		row.add_child(l)
		if GameState.unlocked_costumes.has(id):
			var b := Button.new()
			b.text = "Dipakai" if GameState.current_costume == id else "Pakai"
			b.disabled = GameState.current_costume == id
			b.custom_minimum_size = Vector2(150, 52)
			b.pressed.connect(func() -> void:
				GameState.current_costume = id
				SaveManager.save_game()
				AudioManager.play_sfx("right")
				_show_costumes())
			row.add_child(b)
		else:
			var u := Label.new()
			u.text = "Terkunci: " + str(d.get("unlock", ""))
			u.add_theme_font_size_override("font_size", 20)
			u.add_theme_color_override("font_color", Color("8a6a73"))
			row.add_child(u)


func _show_companions() -> void:
	_clear()
	for id in COMPANIONS:
		var b := Button.new()
		b.text = COMPANIONS[id] + ("  (dipilih)" if GameState.companion == id else "")
		b.disabled = GameState.companion == id
		b.custom_minimum_size = Vector2(420, 60)
		b.pressed.connect(func() -> void:
			GameState.companion = id
			SaveManager.save_game()
			AudioManager.play_sfx("right")
			_show_companions())
		_body.add_child(b)

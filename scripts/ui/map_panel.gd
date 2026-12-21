class_name MapPanel
extends VBoxContainer
## Peta enam dunia. Level yang sudah terbuka bisa dipilih.

signal level_chosen(level_id: String)


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	for w in LevelCatalog.worlds():
		var title := Label.new()
		title.text = str(w.get("name", ""))
		title.add_theme_font_size_override("font_size", 28)
		add_child(title)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		add_child(row)
		var n := 0
		for id in w.get("levels", []):
			n += 1
			var level_id := str(id)
			var b := Button.new()
			b.text = "%d. %s" % [LevelCatalog.level_ids().find(level_id) + 1, LevelCatalog.level_name(level_id)]
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(138, 86)
			b.add_theme_font_size_override("font_size", 18)
			b.disabled = not (LevelCatalog.is_unlocked(level_id) and LevelCatalog.exists(level_id))
			if GameState.completed_levels.has(level_id):
				b.text += "\n(selesai)"
			b.pressed.connect(func() -> void:
				AudioManager.play_sfx("button")
				level_chosen.emit(level_id))
			row.add_child(b)

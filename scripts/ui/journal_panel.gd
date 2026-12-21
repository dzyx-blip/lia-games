class_name JournalPanel
extends VBoxContainer
## Daftar misi aktif dan selesai.


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	refresh()


func refresh() -> void:
	for c in get_children():
		c.queue_free()
	var any := false
	for quest_id in QuestManager.active:
		any = true
		var def := QuestManager.get_def(quest_id)
		_add_line(str(def.get("title", quest_id)), true)
		var objectives: Array = def.get("objectives", [])
		for i in objectives.size():
			var done := QuestManager.is_objective_done(quest_id, i)
			var text := str(objectives[i].get("text", ""))
			var need := int(objectives[i].get("count", 1))
			if need > 1 and not done:
				text += " (%d/%d)" % [int(QuestManager.active[quest_id]["progress"][i]), need]
			_add_line(("   [x] " if done else "   [ ] ") + text, false)
	for quest_id in QuestManager.completed:
		any = true
		_add_line("Selesai: " + str(QuestManager.get_def(quest_id).get("title", quest_id)), false, Color("8a8a8a"))
	if not any:
		_add_line("Belum ada misi.", false)


func _add_line(text: String, header: bool, color: Color = UITheme.INK) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	if header:
		l.add_theme_font_size_override("font_size", 30)
	else:
		l.add_theme_font_size_override("font_size", 24)
	add_child(l)

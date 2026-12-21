class_name HUD
extends CanvasLayer
## HUD: penghitung bunga/bintang, pelacak misi, tombol jeda, dan kontrol sentuh.

var pause_menu: PauseMenu
var _flower_label: Label
var _star_label: Label
var _quest_label: Label
var _toast: Label


func _ready() -> void:
	layer = 10
	add_to_group("hud")
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UITheme.make()
	add_child(root)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	root.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	# Baris atas
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 18)
	vbox.add_child(top)
	_flower_label = _counter(top, "flower")
	_star_label = _counter(top, "star")
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.custom_minimum_size = Vector2(76, 76)
	pause_btn.pressed.connect(func() -> void: pause_menu.toggle())
	top.add_child(pause_btn)

	_quest_label = Label.new()
	_quest_label.add_theme_font_size_override("font_size", 24)
	_quest_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_quest_label)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(fill)

	# Baris bawah: kontrol
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bottom)
	var left_box := HBoxContainer.new()
	left_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_box.add_theme_constant_override("separation", 28)
	bottom.add_child(left_box)
	left_box.add_child(_touch("move_left", "left", 150))
	left_box.add_child(_touch("move_right", "right", 150))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(gap)
	var right_box := HBoxContainer.new()
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_box.add_theme_constant_override("separation", 28)
	right_box.alignment = BoxContainer.ALIGNMENT_END
	bottom.add_child(right_box)
	right_box.add_child(_touch("interact", "interact", 140))
	right_box.add_child(_touch("jump", "jump", 170))

	_toast = Label.new()
	_toast.add_theme_font_size_override("font_size", 32)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.offset_top = 120.0
	_toast.modulate.a = 0.0
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_toast)

	pause_menu = PauseMenu.new()
	add_child(pause_menu)

	GameState.item_changed.connect(func(_i: String, _c: int) -> void: _refresh())
	QuestManager.quest_started.connect(func(_q: String) -> void: _refresh())
	QuestManager.quest_updated.connect(func(_q: String) -> void: _refresh())
	QuestManager.quest_completed.connect(func(q: String) -> void:
		toast("Misi selesai: " + str(QuestManager.get_def(q).get("title", q)))
		_refresh())
	_refresh()


func _counter(parent: Control, icon_name: String) -> Label:
	var icon := TextureRect.new()
	icon.texture = Art.obj(icon_name)
	icon.custom_minimum_size = Vector2(48, 48)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 34)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _touch(action: String, kind: String, px: int) -> TouchButton:
	var b := TouchButton.new()
	b.action = action
	b.kind = kind
	b.custom_minimum_size = Vector2(px, px)
	return b


func _refresh() -> void:
	_flower_label.text = str(GameState.get_count("pink_flower"))
	_star_label.text = str(GameState.get_count("star_fragment"))
	_quest_label.text = QuestManager.tracker_text()


func toast(text: String) -> void:
	_toast.text = text
	var tw := create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.2)
	tw.tween_interval(1.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)

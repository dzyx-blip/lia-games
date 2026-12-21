class_name TouchButton
extends Control
## Tombol layar sentuh multi-touch. Mengirim aksi input saat ditekan.
## Di desktop (tanpa layar sentuh) tombol ini juga bisa diklik mouse untuk uji coba.

@export var action: String = ""
@export var kind: String = "left"      # left, right, jump, interact

var _touch_index := -1
var _mouse_down := false
var pressed := false


func _ready() -> void:
	add_to_group("touch_buttons")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	SaveManager.settings_changed.connect(_apply_opacity)
	_apply_opacity()


func _apply_opacity() -> void:
	modulate.a = clampf(float(SaveManager.settings.get("control_opacity", 0.75)), 0.2, 1.0)


func reset() -> void:
	_touch_index = -1
	_mouse_down = false
	_set_pressed(false)


func _set_pressed(value: bool) -> void:
	if pressed == value:
		return
	pressed = value
	if value:
		Input.action_press(action)
	else:
		Input.action_release(action)
	queue_redraw()


func _inside(pos: Vector2) -> bool:
	return get_global_rect().has_point(pos)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if _touch_index == -1 and _inside(event.position):
				_touch_index = event.index
				_set_pressed(true)
		elif event.index == _touch_index:
			_touch_index = -1
			_set_pressed(false)
	elif event is InputEventScreenDrag:
		if event.index == _touch_index and not _inside(event.position):
			_touch_index = -1
			_set_pressed(false)
		elif _touch_index == -1 and _inside(event.position) and (kind == "left" or kind == "right"):
			_touch_index = event.index
			_set_pressed(true)
	elif event is InputEventMouseButton and not DisplayServer.is_touchscreen_available():
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _inside(event.position):
				_mouse_down = true
				_set_pressed(true)
			elif not event.pressed and _mouse_down:
				_mouse_down = false
				_set_pressed(false)


func _exit_tree() -> void:
	if pressed:
		Input.action_release(action)


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0 - 4.0
	var fill := Color("ffd6e7") if not pressed else Color("ff9fc4")
	draw_circle(c, r, Color(fill, 0.85))
	draw_arc(c, r, 0.0, TAU, 48, Color("e58aab"), 5.0, true)
	var ink := Color("6b4a4f")
	match kind:
		"left":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.35, 0), c + Vector2(r * 0.2, -r * 0.4), c + Vector2(r * 0.2, r * 0.4)]), ink)
		"right":
			draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.35, 0), c + Vector2(-r * 0.2, -r * 0.4), c + Vector2(-r * 0.2, r * 0.4)]), ink)
		"jump":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.4), c + Vector2(-r * 0.4, r * 0.25), c + Vector2(r * 0.4, r * 0.25)]), ink)
			draw_string(ThemeDB.fallback_font, c + Vector2(-r * 0.6, r * 0.7), "Lompat", HORIZONTAL_ALIGNMENT_CENTER, r * 1.2, 20, ink)
		"interact":
			var pts := PackedVector2Array()
			for i in 40:
				var tt := TAU * i / 40.0
				var x := 16.0 * pow(sin(tt), 3.0)
				var y := -(13.0 * cos(tt) - 5.0 * cos(2.0 * tt) - 2.0 * cos(3.0 * tt) - cos(4.0 * tt))
				pts.append(c + Vector2(x, y - 4.0) * (r / 45.0))
			draw_colored_polygon(pts, Color("e0568c"))
			draw_string(ThemeDB.fallback_font, c + Vector2(-r * 0.6, r * 0.75), "Aksi", HORIZONTAL_ALIGNMENT_CENTER, r * 1.2, 20, ink)

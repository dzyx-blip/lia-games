class_name Gate
extends StaticBody2D
## Gerbang berbunga mawar. Terbuka saat flag tertentu menyala.

var gate_id := ""
var opens_on_flag := ""
var size := Vector2(36, 200)
var _col: CollisionShape2D
var _open := false


func setup(data: Dictionary) -> void:
	gate_id = str(data.get("id", ""))
	opens_on_flag = str(data.get("opens_on_flag", ""))
	size = Vector2(float(data.get("w", 36)), float(data.get("h", 200)))
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)) + size.y / 2.0)
	collision_layer = 1
	collision_mask = 0
	_col = CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = size
	_col.shape = rs
	add_child(_col)
	if GameState.has_flag(opens_on_flag):
		_open = true
		_col.disabled = true
		modulate.a = 0.0
	else:
		GameState.flag_set.connect(_on_flag)
	queue_redraw()


func _on_flag(flag_id: String) -> void:
	if flag_id != opens_on_flag or _open:
		return
	_open = true
	_col.set_deferred("disabled", true)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.0, 0.9)
	tw.tween_property(self, "scale:y", 0.6, 0.9)
	tw.tween_property(self, "position:y", position.y - size.y * 0.2, 0.9)


func _draw() -> void:
	var r := Rect2(-size.x / 2.0, -size.y / 2.0, size.x, size.y)
	draw_rect(r, Color("f6d4e2"))
	draw_rect(r, Color("7a5560"), false, 4.0)
	var y := r.position.y + 12.0
	while y < r.end.y - 6.0:
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y + 14.0), Color("5aa56f"), 4.0)
		draw_circle(Vector2(r.position.x + size.x * 0.5, y + 7.0), 8.0, Color("e0568c"))
		draw_circle(Vector2(r.position.x + size.x * 0.5, y + 7.0), 3.0, Color("fff0b8"))
		y += 34.0

class_name Interactable
extends Area2D
## Dasar objek yang bisa diperiksa dengan tombol Aksi. Menampilkan gelembung hati saat dekat.

var enabled := true
var prompt_height := 150.0
var _show := false
var _t := 0.0


func _init() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	set_process(false)


func add_shape(size: Vector2, center: Vector2) -> void:
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = size
	cs.shape = rs
	cs.position = center
	add_child(cs)


func set_highlight(on: bool) -> void:
	if on == _show:
		return
	_show = on
	set_process(on)
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## Override di subclass. `player` adalah node Player yang menekan tombol Aksi.
func interact(_player: Node) -> void:
	pass


func _draw() -> void:
	if not _show or not enabled:
		return
	var y := -prompt_height - sin(_t * 5.0) * 6.0
	draw_circle(Vector2(0, y), 26.0, Color(1, 1, 1, 0.92))
	draw_arc(Vector2(0, y), 26.0, 0.0, TAU, 32, Color("e58aab"), 3.0, true)
	draw_colored_polygon(Art.heart_points(Vector2(0, y - 1), 0.7), Color("e0568c"))

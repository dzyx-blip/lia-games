class_name Checkpoint
extends Area2D
## Lentera checkpoint. Menyimpan titik kembali dan progres otomatis.

var cp_id := ""
var _sprite: Sprite2D


func setup(data: Dictionary, level_id: String) -> void:
	cp_id = str(data.get("id", ""))
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	set_meta("level_id", level_id)
	collision_layer = 0
	collision_mask = 2
	_sprite = Art.sprite_h(Art.tile("lamp"), 168.0)
	add_child(_sprite)
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(90, 140)
	cs.shape = rs
	cs.position = Vector2(0, -70)
	add_child(cs)
	body_entered.connect(_on_body_entered)
	add_to_group("checkpoints")
	refresh()


func is_active() -> bool:
	return str(GameState.checkpoint.get("id", "")) == cp_id \
		and str(GameState.checkpoint.get("level", "")) == str(get_meta("level_id"))


func refresh() -> void:
	_sprite.modulate = Color.WHITE if is_active() else Color(0.72, 0.7, 0.78, 1.0)
	queue_redraw()


func _draw() -> void:
	if not is_active():
		return
	for i in 5:
		draw_circle(Vector2(0, -132), 70.0 - i * 12.0, Color(1.0, 0.9, 0.55, 0.07 + i * 0.03))


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_active():
		return
	GameState.checkpoint = {"level": str(get_meta("level_id")), "id": cp_id, "x": position.x, "y": position.y}
	AudioManager.play_sfx("checkpoint")
	get_tree().call_group("checkpoints", "refresh")
	get_tree().call_group("hud", "toast", "Checkpoint tersimpan")
	(body as Player).react("happy", 1.0)
	SaveManager.save_game()

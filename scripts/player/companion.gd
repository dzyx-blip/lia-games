class_name Companion
extends Node2D
## Hewan pendamping kosmetik. Mengikuti Lia dan melompat kecil saat Lia senang.

var target: Player
var _sprite: Sprite2D
var _t := 0.0


func setup(p: Player) -> void:
	target = p
	_sprite = Art.sprite_h(Art.character(GameState.companion), 66.0)
	add_child(_sprite)
	snap()


func snap() -> void:
	if target != null:
		position = target.position + Vector2(-target.facing * 80.0, 0.0)


func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	_t += delta
	var desired := target.position + Vector2(-target.facing * 80.0, 0.0)
	position.x = lerpf(position.x, desired.x, 1.0 - exp(-5.0 * delta))
	position.y = lerpf(position.y, desired.y, 1.0 - exp(-9.0 * delta))
	var moving := absf(target.velocity.x) > 30.0
	_sprite.position.y = -absf(sin(_t * 9.0)) * 9.0 if moving else sin(_t * 2.5) * 2.0
	_sprite.flip_h = target.facing < 0

class_name MovingPlatform
extends AnimatableBody2D
## Platform bergerak bolak-balik (dunia awan). Pemain ikut terbawa.

var origin := Vector2.ZERO
var path_delta := Vector2.ZERO
var speed := 90.0
var _t := 0.0


func setup(center: Vector2, delta_vec: Vector2, spd: float) -> void:
	position = center
	origin = center
	path_delta = delta_vec
	speed = spd


func _ready() -> void:
	sync_to_physics = true


func _physics_process(delta: float) -> void:
	var length := path_delta.length()
	if length < 1.0:
		return
	_t += delta
	var period := 2.0 * length / maxf(speed, 1.0)
	var f := 0.5 - 0.5 * cos(TAU * _t / period)
	position = origin + path_delta * f

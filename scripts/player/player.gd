class_name Player
extends CharacterBody2D
## Lia. Gerak halus (coyote time, jump buffer, lompat variabel), ekspresi, dan animasi kode.

signal fell

const SPEED := 340.0
const ACCEL := 2600.0
const FRICTION := 3200.0
const GRAVITY := 1700.0
const JUMP_VELOCITY := -650.0
const MAX_FALL := 1100.0
const COYOTE_TIME := 0.10
const JUMP_BUFFER := 0.12
const JUMP_CUT := 0.45
const SPRITE_HEIGHT := 134.0
const WALK_SEQ := [2, 3, 4, 5]
const RUN_SEQ := [6, 7, 8, 7]
const FRAME_IDLE := 0
const FRAME_HAPPY := 1
const FRAME_JUMP := 7
const FRAME_FALL := 9

var facing := 1
var control_locked := false
var death_y := 900.0
var world_width := 3000.0
var camera: Camera2D

var _visual: Node2D
var _sprite: Sprite2D
var _sensor: Area2D
var _nearby: Array = []
var _target: Interactable = null
var _coyote := 0.0
var _buffer := 0.0
var _was_on_floor := true
var _time := 0.0
var _expr := "neutral"
var _expr_time := 0.0
var _shown_expr := ""
var _fell_sent := false
var _frames: Array[Texture2D] = []
var _anim_t := 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(44, 100)
	cs.shape = rs
	cs.position = Vector2(0, -50)
	add_child(cs)

	_visual = Node2D.new()
	add_child(_visual)
	for i in 11:
		_frames.append(Art.frame("lia", i))
	_sprite = Art.sprite_h(_frames[0], SPRITE_HEIGHT)
	_sprite.modulate = GameState.costume_tint()
	_visual.add_child(_sprite)

	_sensor = Area2D.new()
	_sensor.collision_layer = 0
	_sensor.collision_mask = 4
	var ss := CollisionShape2D.new()
	var circ := CircleShape2D.new()
	circ.radius = 72.0
	ss.shape = circ
	ss.position = Vector2(0, -50)
	_sensor.add_child(ss)
	add_child(_sensor)
	_sensor.area_entered.connect(_on_sensor_entered)
	_sensor.area_exited.connect(_on_sensor_exited)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	add_child(camera)
	camera.make_current()


func set_bounds(width: float, height: float, death: float) -> void:
	world_width = width
	death_y = death
	camera.limit_left = 0
	camera.limit_right = int(width)
	camera.limit_top = 0
	camera.limit_bottom = int(height)


func respawn(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	_fell_sent = false
	camera.reset_smoothing()


func react(expression: String, duration: float = 1.0) -> void:
	_expr = expression
	_expr_time = duration


func _on_sensor_entered(area: Area2D) -> void:
	if area is Interactable and not _nearby.has(area):
		_nearby.append(area)


func _on_sensor_exited(area: Area2D) -> void:
	_nearby.erase(area)


func _update_target() -> void:
	var best: Interactable = null
	var best_d := INF
	for a in _nearby:
		if not is_instance_valid(a) or not a.enabled:
			continue
		var d := absf(a.global_position.x - global_position.x)
		if d < best_d:
			best_d = d
			best = a
	if best != _target:
		if _target != null and is_instance_valid(_target):
			_target.set_highlight(false)
		_target = best
		if _target != null:
			_target.set_highlight(true)


func _physics_process(delta: float) -> void:
	var locked := control_locked or GameState.input_locked
	var dir := 0.0
	if not locked:
		dir = Input.get_axis("move_left", "move_right")

	if is_on_floor():
		_coyote = COYOTE_TIME
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		_coyote -= delta

	if not locked and Input.is_action_just_pressed("jump"):
		_buffer = JUMP_BUFFER
	else:
		_buffer -= delta
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		_buffer = 0.0
		_coyote = 0.0
		AudioManager.play_sfx("jump")
		_visual.scale = Vector2(0.86, 1.18)
	if not locked and Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT

	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
		facing = 1 if dir > 0.0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	move_and_slide()
	position.x = clampf(position.x, 24.0, world_width - 24.0)

	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		_visual.scale = Vector2(1.2, 0.82)
		AudioManager.play_sfx("land")
	_was_on_floor = on_floor

	if position.y > death_y and not _fell_sent:
		_fell_sent = true
		fell.emit()

	_update_target()
	if not locked and _target != null and Input.is_action_just_pressed("interact"):
		_target.interact(self)

	_animate(delta, on_floor)


func _animate(delta: float, on_floor: bool) -> void:
	_time += delta
	var target_scale := Vector2.ONE
	var bob := 0.0
	var speed := absf(velocity.x)
	var frame := FRAME_IDLE
	if _expr_time > 0.0:
		_expr_time -= delta
		frame = FRAME_HAPPY
	elif not on_floor:
		frame = FRAME_JUMP if velocity.y < 0.0 else FRAME_FALL
		target_scale = Vector2(0.96, 1.05) if velocity.y < 0.0 else Vector2(1.03, 0.97)
	elif speed > 25.0:
		_anim_t += delta * (6.5 + speed / 80.0)
		var seq: Array = RUN_SEQ if speed > 300.0 else WALK_SEQ
		frame = int(seq[int(_anim_t) % seq.size()])
		bob = -absf(sin(_anim_t * PI)) * 4.0
	else:
		_anim_t = 0.0
		target_scale = Vector2(1.0, 1.0 + sin(_time * 3.0) * 0.015)
	_sprite.texture = _frames[frame]
	_visual.scale = _visual.scale.lerp(target_scale, minf(1.0, 14.0 * delta))
	_visual.position.y = lerpf(_visual.position.y, bob, minf(1.0, 20.0 * delta))
	_sprite.flip_h = facing < 0

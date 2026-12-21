class_name Collectible
extends Area2D
## Barang koleksi: bunga, pecahan bintang, surat, potongan kenangan, hati emas.

const ITEM_TEX := {
	"pink_flower": "flower", "star_fragment": "star", "love_letter": "letter",
	"memory_piece": "memory", "golden_heart": "golden_heart",
}
const ITEM_SFX := {
	"pink_flower": "collect", "star_fragment": "star", "love_letter": "letter",
	"memory_piece": "letter", "golden_heart": "star",
}
const SAVE_ON := ["star_fragment", "love_letter", "memory_piece", "golden_heart"]

var uid := ""
var item := ""
var on_collect: Dictionary = {}
var _sprite: Sprite2D
var _taken := false
var _t := randf() * TAU
var _base_y := 0.0


func setup(data: Dictionary) -> void:
	uid = str(data.get("uid", ""))
	item = str(data.get("item", "pink_flower"))
	on_collect = data.get("on_collect", {})
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	_base_y = position.y
	collision_layer = 8
	collision_mask = 2
	_sprite = Sprite2D.new()
	_sprite.texture = Art.obj(str(ITEM_TEX.get(item, "flower")))
	var target_h := 58.0 if item == "pink_flower" else 70.0
	_sprite.scale = Vector2.ONE * target_h / maxf(1.0, float(_sprite.texture.get_height()))
	add_child(_sprite)
	var cs := CollisionShape2D.new()
	var circ := CircleShape2D.new()
	circ.radius = 34.0
	cs.shape = circ
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_t += delta
	position.y = _base_y + sin(_t * 2.6) * 5.0
	_sprite.rotation = sin(_t * 1.7) * 0.12


func _on_body_entered(body: Node) -> void:
	if _taken or not (body is Player):
		return
	_taken = true
	set_deferred("monitoring", false)
	GameState.add_item(item)
	GameState.mark_collected(uid)
	QuestManager.report("collect", item)
	AudioManager.play_sfx(str(ITEM_SFX.get(item, "collect")))
	(body as Player).react("happy", 1.2)
	_burst()
	if item != "pink_flower":
		get_tree().call_group("hud", "toast", "+1 " + str(GameState.item_def(item).get("name", item)))
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_sprite, "scale", _sprite.scale * 1.7, 0.25)
	tw.tween_property(_sprite, "modulate:a", 0.0, 0.25)
	await tw.finished
	if not on_collect.is_empty():
		if on_collect.has("dialogue"):
			await DialogueManager.play(str(on_collect["dialogue"]))
		for f in on_collect.get("flags", []):
			GameState.set_flag(str(f))
	if item in SAVE_ON or not on_collect.is_empty():
		SaveManager.save_game()
	queue_free()


func _burst() -> void:
	var p := CPUParticles2D.new()
	p.position = position
	p.one_shot = true
	p.amount = 12
	p.lifetime = 0.6
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 170.0
	p.gravity = Vector2(0, 260)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color("ffb7d0") if item == "pink_flower" else Color("fff0b8")
	p.emitting = true
	get_parent().add_child(p)
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)

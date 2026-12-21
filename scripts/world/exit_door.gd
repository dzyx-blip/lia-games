class_name ExitDoor
extends Interactable
## Lengkung mawar menuju level berikutnya. Bisa meminta flag dan jumlah item.

signal activated(next_level: String)

var next_level := ""
var requires_flags: Array = []
var requires_items: Dictionary = {}
var locked_dialogue := ""


func setup(data: Dictionary) -> void:
	next_level = str(data.get("next", "ending"))
	requires_flags = data.get("requires_flags", [])
	requires_items = data.get("requires_items", {})
	locked_dialogue = str(data.get("locked_dialogue", ""))
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	for side in [-1, 1]:
		var lamp := Art.sprite_h(Art.tile("lamp"), 190.0)
		lamp.position = Vector2(side * 118.0, 4.0)
		add_child(lamp)
	var ring := Art.sprite_h(Art.fx("portal"), 112.0)
	ring.position = Vector2(0, 8.0)
	add_child(ring)
	var ring_tw := create_tween().set_loops()
	ring_tw.tween_property(ring, "modulate:a", 0.65, 1.1).set_trans(Tween.TRANS_SINE)
	ring_tw.tween_property(ring, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	var heart := Sprite2D.new()
	heart.texture = Art.fx("heart_glow")
	heart.scale = Vector2.ONE * 82.0 / float(heart.texture.get_height())
	heart.position = Vector2(0, -118.0)
	add_child(heart)
	var heart_tw := create_tween().set_loops()
	heart_tw.tween_property(heart, "position:y", -134.0, 1.2).set_trans(Tween.TRANS_SINE)
	heart_tw.tween_property(heart, "position:y", -118.0, 1.2).set_trans(Tween.TRANS_SINE)
	for pos in [Vector2(-62, -150), Vector2(66, -96)]:
		var sp := Sprite2D.new()
		sp.texture = Art.fx("sparkle_c")
		sp.scale = Vector2.ONE * 34.0 / float(sp.texture.get_height())
		sp.position = pos
		add_child(sp)
		var sp_tw := create_tween().set_loops()
		sp_tw.tween_property(sp, "modulate:a", 0.2, 0.8 + randf() * 0.5)
		sp_tw.tween_property(sp, "modulate:a", 1.0, 0.8 + randf() * 0.5)
	add_shape(Vector2(150, 190), Vector2(0, -95))
	prompt_height = 215.0


func _missing_items() -> String:
	for k in requires_items:
		var have := GameState.get_count(str(k))
		var need := int(requires_items[k])
		if have < need:
			return "Butuh %d %s (punya %d)" % [need, str(GameState.item_def(str(k)).get("name", k)), have]
	return ""


func interact(_player: Node) -> void:
	for f in requires_flags:
		if not GameState.has_flag(str(f)):
			AudioManager.play_sfx("wrong")
			if locked_dialogue != "":
				await DialogueManager.play(locked_dialogue)
			return
	var missing := _missing_items()
	if missing != "":
		AudioManager.play_sfx("wrong")
		get_tree().call_group("hud", "toast", missing)
		return
	enabled = false
	activated.emit(next_level)

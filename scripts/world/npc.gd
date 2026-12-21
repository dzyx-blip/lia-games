class_name NPC
extends Interactable
## NPC / papan / objek bicara. Dialog dipilih lewat "rules" di data level.

const TEXTURES := {
	"rabbit": ["mochi", 96.0], "sign": ["sign", 112.0], "fairy": ["fairy", 92.0],
	"bird": ["bird", 80.0], "villager": ["villager", 84.0], "keeper": ["keeper", 104.0],
	"you": ["you", 150.0], "cat": ["miu", 88.0], "bear": ["bubu", 88.0],
}

var npc_id := ""
var display_name := ""
var rules: Array = []
var sprite: Sprite2D
var _busy := false


func setup(data: Dictionary) -> void:
	npc_id = str(data.get("id", ""))
	display_name = str(data.get("name", ""))
	rules = data.get("rules", [])
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	var spec: Array = TEXTURES.get(str(data.get("type", "sign")), ["villager", 84.0])
	sprite = Art.sprite_h(Art.character(str(spec[0])), float(spec[1]))
	add_child(sprite)
	add_shape(Vector2(130, 130), Vector2(0, -65))
	prompt_height = 150.0 if str(data.get("type", "")) != "sign" else 125.0
	if str(data.get("type", "sign")) != "sign":
		var tw := create_tween().set_loops()
		var base_y := sprite.scale.y
		tw.tween_property(sprite, "scale:y", base_y * 1.04, 0.9).set_trans(Tween.TRANS_SINE)
		tw.tween_property(sprite, "scale:y", base_y, 0.9).set_trans(Tween.TRANS_SINE)


func interact(player: Node) -> void:
	if _busy:
		return
	var rule := Rules.pick(rules)
	if rule.is_empty():
		return
	_busy = true
	if player is Node2D:
		sprite.flip_h = (player as Node2D).global_position.x < global_position.x
	await DialogueManager.play(str(rule.get("dialogue", "")))
	for f in rule.get("set_flags", []):
		GameState.set_flag(str(f))
	QuestManager.report("talk", npc_id)
	SaveManager.save_game()
	_busy = false

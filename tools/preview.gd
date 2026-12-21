extends Node
## Pratinjau level untuk tangkapan layar. LIA_LEVEL=<id> LIA_X=<posisi x pemain> godot ... res://tools/preview.tscn


func _ready() -> void:
	var id := OS.get_environment("LIA_LEVEL")
	if id == "":
		id = "blossom_01"
	GameState.new_game()
	GameState.current_level_id = id
	var intro := str(LevelCatalog.load_level(id).get("intro_dialogue", ""))
	GameState.set_flag("seen_" + intro)
	var g: Node = load("res://scenes/game.tscn").instantiate()
	add_child(g)
	await get_tree().create_timer(0.5).timeout
	var x := OS.get_environment("LIA_X")
	if x != "" and g.get("player") != null:
		g.player.respawn(Vector2(float(x), 600.0))

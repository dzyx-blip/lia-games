extends Node2D
## Scene permainan: memuat level aktif, membuat pemain, kamera, HUD, latar, dan mengatur alur level.

var data: Dictionary = {}
var level: Level
var player: Player
var hud: HUD
var companion: Companion
var background: Background
var _respawning := false
var _finished := false


func _ready() -> void:
	var id := GameState.current_level_id
	data = LevelCatalog.load_level(id)
	if data.is_empty():
		push_warning("Level tidak ditemukan: %s" % id)
		await get_tree().process_frame
		SceneManager.go_menu()
		return

	background = Background.new()
	add_child(background)

	level = Level.new()
	add_child(level)
	level.build(data)
	level.exit_requested.connect(_on_exit)

	player = Player.new()
	player.position = _respawn_point()
	add_child(player)
	player.set_bounds(level.width, 720.0, level.death_y)
	player.fell.connect(_on_player_fell)

	companion = Companion.new()
	add_child(companion)
	companion.setup(player)

	background.setup(str(data.get("background", "meadow")), level.width, player.camera)

	hud = HUD.new()
	add_child(hud)

	AudioManager.play_music(str(data.get("music", "")))
	for q in data.get("quests", []):
		QuestManager.start_quest(str(q))
	SaveManager.save_game()

	await get_tree().create_timer(0.8).timeout
	await _show_level_title()
	var intro := str(data.get("intro_dialogue", ""))
	if intro != "" and not GameState.has_flag("seen_" + intro):
		GameState.set_flag("seen_" + intro)
		await DialogueManager.play(intro)


func _respawn_point() -> Vector2:
	var cp: Dictionary = GameState.checkpoint
	if str(cp.get("level", "")) == str(data.get("id", "")):
		return Vector2(float(cp.get("x", 0)), float(cp.get("y", 0)))
	var sp: Array = data.get("spawn", [100, 600])
	return Vector2(float(sp[0]), float(sp[1]))


func _show_level_title() -> void:
	hud.toast("%s: %s" % [str(LevelCatalog.world_of(str(data.get("id", ""))).get("name", "")), str(data.get("name", ""))])


func _on_player_fell() -> void:
	if _respawning or _finished:
		return
	_respawning = true
	player.control_locked = true
	AudioManager.play_sfx("wrong")
	await SceneManager.fade_out(0.25)
	player.respawn(_respawn_point())
	companion.snap()
	await SceneManager.fade_in(0.25)
	player.control_locked = false
	_respawning = false


func _on_exit(next: String) -> void:
	if _finished:
		return
	_finished = true
	GameState.input_locked = true
	var id := str(data.get("id", ""))
	GameState.complete_level(id)
	if LevelCatalog.is_world_final(id):
		var costume := str(LevelCatalog.world_of(id).get("costume", ""))
		if costume != "":
			GameState.unlock_costume(costume)
			hud.toast("Kostum baru terbuka!")
	GameState.checkpoint = {}
	if next != "ending" and not LevelCatalog.exists(next):
		hud.toast("Level berikutnya belum dibuat.")
		SaveManager.save_game()
		await get_tree().create_timer(1.5).timeout
		SceneManager.go_menu()
		return
	if next != "ending":
		GameState.current_level_id = next
	SaveManager.save_game()
	AudioManager.play_sfx("gate")
	await get_tree().create_timer(0.3).timeout
	SceneManager.start_level(next)



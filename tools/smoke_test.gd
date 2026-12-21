extends Node
## Uji asap headless. Jalankan:
##   godot --headless --path . res://tools/smoke_test.tscn
## Exit code 0 = lulus.

var failures := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		failures += 1
		print("  GAGAL ", msg)


func _ready() -> void:
	# Dijalankan sebagai scene (bukan -s) supaya autoload sudah terdaftar.
	_run()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _make_game(level_id: String) -> Node:
	GameState.new_game()
	GameState.current_level_id = level_id
	# Lewati dialog pembuka agar input tidak terkunci selama uji.
	GameState.set_flag("seen_" + str(LevelCatalog.load_level(level_id).get("intro_dialogue", "")))
	var g: Node = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child(g)
	await _frames(3)
	return g


func _run() -> void:
	await get_tree().process_frame
	print("== Katalog dan semua level ==")
	var ids := LevelCatalog.level_ids()
	check(ids.size() == 30, "katalog berisi 30 level")
	for id in ids:
		var g: Node = await _make_game(str(id))
		check(g.get("player") != null and g.get("level") != null, "level %s termuat" % id)
		g.queue_free()
		await _frames(2)

	print("== Gerak, lompat, koleksi ==")
	var game: Node = await _make_game("blossom_01")
	var player: Player = game.player
	var hud_root: Control = game.hud.get_child(0)
	check(hud_root.size.x > 1000.0 and hud_root.size.y > 600.0, "HUD memenuhi layar (ukuran %s)" % hud_root.size)
	var x0 := player.position.x
	Input.action_press("move_right")
	await _frames(45)
	Input.action_release("move_right")
	check(player.position.x > x0 + 100.0, "Lia berjalan ke kanan")
	check(player.is_on_floor(), "Lia berdiri di tanah")
	Input.action_press("jump")
	await _frames(4)
	check(player.velocity.y < 0.0, "Lia melompat")
	Input.action_release("jump")
	await _frames(60)
	check(player.is_on_floor(), "Lia mendarat kembali")

	var before: int = GameState.get_count("pink_flower")
	var first: Collectible = null
	for c in game.level.get_children():
		if c is Collectible and c.item == "pink_flower":
			first = c
			break
	check(first != null, "ada bunga di level")
	player.position = first.position + Vector2(0, 40)
	await _frames(6)
	check(GameState.get_count("pink_flower") == before + 1, "bunga terkumpul dan terhitung")
	check(GameState.is_collected(first.uid), "uid koleksi tercatat")

	print("== Puzzle dan gerbang ==")
	var pz: PuzzleController = game.level.puzzle
	check(pz != null, "puzzle ada")
	var by_color := {}
	for s in pz.switches:
		by_color[s.color_name] = s
	pz.press(by_color["lavender"])
	check(not GameState.has_flag("garden_gate_open"), "urutan salah belum membuka gerbang")
	for c in ["pink", "lavender", "yellow"]:
		pz.press(by_color[c])
	check(GameState.has_flag("garden_gate_open"), "urutan benar membuka gerbang")
	check(QuestManager.completed.has("q_w1_gate"), "misi gerbang selesai")

	print("== Rules dan misi NPC ==")
	GameState.add_item("pink_flower", 10)
	check(Rules.matches({"items": {"pink_flower": 10}}), "syarat item terpenuhi")
	check(not Rules.matches({"flags": ["tidak_ada"]}), "syarat flag palsu gagal")

	print("== Simpan dan muat ==")
	GameState.current_level_id = "blossom_02"
	GameState.set_flag("uji_flag")
	var flowers: int = GameState.get_count("pink_flower")
	check(SaveManager.save_game(), "save berhasil")
	GameState.new_game()
	check(SaveManager.load_game(), "load berhasil")
	check(GameState.current_level_id == "blossom_02" and GameState.has_flag("uji_flag"), "level dan flag kembali")
	check(GameState.get_count("pink_flower") == flowers, "inventori kembali")
	SaveManager.delete_save()
	game.queue_free()
	await _frames(2)

	print("== Respawn setelah jatuh ==")
	game = await _make_game("blossom_01")
	player = game.player
	player.position = Vector2(1560, 950)
	await _frames(40)
	check(player.position.y < 800.0, "Lia kembali ke titik awal setelah jatuh")
	game.queue_free()
	await _frames(2)

	print("== Menu dan ending ==")
	var menu: Node = load("res://scenes/ui/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	await _frames(3)
	check(menu.is_inside_tree(), "menu utama tampil")
	check((menu as Control).size.x >= 1200.0, "menu utama mengisi lebar layar (%d px)" % int((menu as Control).size.x))
	check(menu.size.x > 1000.0 and menu.size.y > 600.0, "menu utama memenuhi layar (ukuran %s)" % menu.size)
	check(DialogueManager._root.size.x > 1000.0, "root dialog memenuhi layar")
	menu.queue_free()
	var ending: Node = load("res://scenes/cutscenes/ending.tscn").instantiate()
	get_tree().root.add_child(ending)
	await _frames(3)
	check(ending.is_inside_tree(), "ending termuat")
	ending.queue_free()
	await _frames(2)

	print("== Selesai: %d gagal ==" % failures)
	get_tree().quit(1 if failures > 0 else 0)

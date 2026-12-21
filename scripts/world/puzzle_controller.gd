class_name PuzzleController
extends Node
## Logika puzzle urutan: tekan bunga sesuai "order". Salah urutan = ulang dari awal.

var order: Array = []
var solved_flag := ""
var hint_dialogue := ""
var hint_after := 3
var switches: Array = []
var _index := 0
var _fails := 0


func setup(data: Dictionary, switch_nodes: Array) -> void:
	order = data.get("order", [])
	solved_flag = str(data.get("solved_flag", ""))
	hint_dialogue = str(data.get("hint_dialogue", ""))
	hint_after = int(data.get("hint_after_fails", 3))
	switches = switch_nodes
	for s in switches:
		s.controller = self
	if is_solved():
		_lock_all()


func is_solved() -> bool:
	return solved_flag != "" and GameState.has_flag(solved_flag)


func _lock_all() -> void:
	for s in switches:
		s.set_lit(true)
		s.enabled = false


func press(sw: PuzzleSwitch) -> void:
	if is_solved():
		return
	if _index < order.size() and sw.color_name == str(order[_index]):
		_index += 1
		sw.set_lit(true)
		AudioManager.play_sfx("right")
		if _index >= order.size():
			_lock_all()
			AudioManager.play_sfx("gate")
			get_tree().call_group("hud", "toast", "Gerbang terbuka!")
			GameState.set_flag(solved_flag)
			SaveManager.save_game()
		return
	_index = 0
	_fails += 1
	for s in switches:
		s.set_lit(false)
	AudioManager.play_sfx("wrong")
	if _fails >= hint_after and hint_dialogue != "":
		_fails = 0
		await DialogueManager.play(hint_dialogue)

extends CanvasLayer
## Transisi scene dengan fade pink.

const GAME_SCENE := "res://scenes/game.tscn"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const ENDING_SCENE := "res://scenes/cutscenes/ending.tscn"

var _rect: ColorRect
var _busy := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color("ffd6e7")
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.modulate.a = 0.0
	add_child(_rect)


func fade_out(t: float = 0.35) -> void:
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 1.0, t)
	await tw.finished


func fade_in(t: float = 0.35) -> void:
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 0.0, t)
	await tw.finished
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


func change_scene(path: String) -> void:
	if _busy:
		return
	_busy = true
	await fade_out()
	get_tree().paused = false
	GameState.input_locked = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_in()
	_busy = false


func start_level(level_id: String) -> void:
	if level_id == "ending":
		change_scene(ENDING_SCENE)
		return
	GameState.current_level_id = level_id
	change_scene(GAME_SCENE)


func go_menu() -> void:
	change_scene(MENU_SCENE)

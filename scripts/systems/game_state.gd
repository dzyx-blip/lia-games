extends Node
## Progres sesi dan data pemain. Tidak menyentuh file; penyimpanan lewat SaveManager.

signal item_changed(item_id: String, count: int)
signal flag_set(flag_id: String)

const SAVE_VERSION := 1
const START_LEVEL := "blossom_01"

var config: Dictionary = {}
var partner_name: String = "You"
var current_level_id: String = START_LEVEL
var checkpoint: Dictionary = {}          # {"level": id, "x": float, "y": float}
var inventory: Dictionary = {}           # item_id -> jumlah
var flags: Dictionary = {}               # flag_id -> true
var collected_uids: Dictionary = {}      # uid objek dunia yang sudah diambil
var completed_levels: Array = []
var unlocked_costumes: Array = ["pink_princess"]
var current_costume: String = "pink_princess"
var companion: String = "mochi"
var input_locked: bool = false
var play_seconds: float = 0.0
var _items_def: Dictionary = {}


func _ready() -> void:
	_setup_input_map()
	_load_config()


func _process(delta: float) -> void:
	play_seconds += delta


func _setup_input_map() -> void:
	var keymap := {
		"move_left": [KEY_LEFT, KEY_A],
		"move_right": [KEY_RIGHT, KEY_D],
		"jump": [KEY_SPACE, KEY_UP, KEY_W],
		"interact": [KEY_E, KEY_ENTER],
		"pause": [KEY_ESCAPE, KEY_P],
	}
	for action in keymap:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		for key in keymap[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


func _load_config() -> void:
	var path := "res://data/config.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			config = parsed
	partner_name = str(config.get("partner_name", "You"))
	var items_path := "res://data/items.json"
	if FileAccess.file_exists(items_path):
		var items: Variant = JSON.parse_string(FileAccess.get_file_as_string(items_path))
		if typeof(items) == TYPE_DICTIONARY:
			_items_def = items


func item_def(item_id: String) -> Dictionary:
	return _items_def.get(item_id, {"name": item_id, "desc": ""})


func new_game() -> void:
	current_level_id = START_LEVEL
	checkpoint = {}
	inventory = {}
	flags = {}
	collected_uids = {}
	completed_levels = []
	unlocked_costumes = ["pink_princess"]
	current_costume = "pink_princess"
	companion = "mochi"
	play_seconds = 0.0
	QuestManager.reset()


# --- Item -------------------------------------------------------------------
func add_item(item_id: String, amount: int = 1) -> void:
	inventory[item_id] = get_count(item_id) + amount
	item_changed.emit(item_id, inventory[item_id])


func get_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


# --- Flag -------------------------------------------------------------------
func has_flag(flag_id: String) -> bool:
	return flags.has(flag_id)


func set_flag(flag_id: String) -> void:
	if flags.has(flag_id):
		return
	flags[flag_id] = true
	flag_set.emit(flag_id)


# --- Objek dunia ------------------------------------------------------------
func mark_collected(uid: String) -> void:
	collected_uids[uid] = true


func is_collected(uid: String) -> bool:
	return collected_uids.has(uid)


# --- Progres ----------------------------------------------------------------
func complete_level(level_id: String) -> void:
	if not completed_levels.has(level_id):
		completed_levels.append(level_id)


func unlock_costume(costume_id: String) -> void:
	if not unlocked_costumes.has(costume_id):
		unlocked_costumes.append(costume_id)


func costume_tint() -> Color:
	var path := "res://data/costumes.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY and parsed.has(current_costume):
			return Color(str(parsed[current_costume].get("tint", "ffffff")))
	return Color.WHITE


# --- Serialisasi ------------------------------------------------------------
func to_dict() -> Dictionary:
	return {
		"level": current_level_id,
		"checkpoint": checkpoint,
		"inventory": inventory,
		"flags": flags,
		"collected": collected_uids,
		"completed": completed_levels,
		"costumes": unlocked_costumes,
		"costume": current_costume,
		"companion": companion,
		"play_seconds": play_seconds,
	}


func from_dict(d: Dictionary) -> void:
	current_level_id = str(d.get("level", START_LEVEL))
	checkpoint = d.get("checkpoint", {}) if typeof(d.get("checkpoint", {})) == TYPE_DICTIONARY else {}
	inventory = d.get("inventory", {}) if typeof(d.get("inventory", {})) == TYPE_DICTIONARY else {}
	flags = d.get("flags", {}) if typeof(d.get("flags", {})) == TYPE_DICTIONARY else {}
	collected_uids = d.get("collected", {}) if typeof(d.get("collected", {})) == TYPE_DICTIONARY else {}
	completed_levels = d.get("completed", []) if typeof(d.get("completed", [])) == TYPE_ARRAY else []
	unlocked_costumes = d.get("costumes", ["pink_princess"]) if typeof(d.get("costumes", [])) == TYPE_ARRAY else ["pink_princess"]
	current_costume = str(d.get("costume", "pink_princess"))
	companion = str(d.get("companion", "mochi"))
	play_seconds = float(d.get("play_seconds", 0.0))

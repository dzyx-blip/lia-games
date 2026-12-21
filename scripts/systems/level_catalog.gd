class_name LevelCatalog
extends RefCounted
## Katalog dunia/level (res://data/levels/catalog.json) dan pemuat data level.

const CATALOG_PATH := "res://data/levels/catalog.json"
static var _cache: Dictionary = {}


static func _data() -> Dictionary:
	if _cache.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
		if typeof(parsed) == TYPE_DICTIONARY:
			_cache = parsed
	return _cache


static func worlds() -> Array:
	return _data().get("worlds", [])


static func level_ids() -> Array:
	var out: Array = []
	for w in worlds():
		for id in w.get("levels", []):
			out.append(str(id))
	return out


static func world_of(level_id: String) -> Dictionary:
	for w in worlds():
		var lv: Array = w.get("levels", [])
		if lv.has(level_id):
			return w
	return {}


static func is_world_final(level_id: String) -> bool:
	var lv: Array = world_of(level_id).get("levels", [])
	return not lv.is_empty() and str(lv[lv.size() - 1]) == level_id


static func next_level(level_id: String) -> String:
	var ids := level_ids()
	var i := ids.find(level_id)
	if i == -1 or i + 1 >= ids.size():
		return "ending"
	return str(ids[i + 1])


static func level_name(level_id: String) -> String:
	var lv: Dictionary = _data().get("levels", {})
	return str(lv.get(level_id, {}).get("name", level_id))


static func exists(level_id: String) -> bool:
	return FileAccess.file_exists("res://data/levels/%s.json" % level_id)


static func load_level(level_id: String) -> Dictionary:
	var path := "res://data/levels/%s.json" % level_id
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	push_warning("Data level rusak: %s" % path)
	return {}


## Level terbuka jika sudah selesai, level sebelumnya selesai, sedang aktif, atau game sudah tamat.
static func is_unlocked(level_id: String) -> bool:
	if GameState.has_flag("game_complete"):
		return true
	var ids := level_ids()
	var i := ids.find(level_id)
	if i < 0:
		return false
	if i == 0:
		return true
	return GameState.completed_levels.has(level_id) \
		or GameState.completed_levels.has(str(ids[i - 1])) \
		or GameState.current_level_id == level_id

extends Node
## Menyimpan progres (user://lia_save.json) dan pengaturan (user://lia_settings.cfg).

signal settings_changed

const SAVE_PATH := "user://lia_save.json"
const SAVE_TMP := "user://lia_save.tmp"
const SETTINGS_PATH := "user://lia_settings.cfg"

var settings: Dictionary = {"music": 0.8, "sfx": 1.0, "control_opacity": 0.75, "mute": false}


func _ready() -> void:
	load_settings()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> bool:
	var payload := {
		"version": GameState.SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"game": GameState.to_dict(),
		"quests": QuestManager.to_dict(),
	}
	var f := FileAccess.open(SAVE_TMP, FileAccess.WRITE)
	if f == null:
		push_warning("Gagal menulis save sementara: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(payload))
	f.close()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	var err := DirAccess.rename_absolute(SAVE_TMP, SAVE_PATH)
	if err != OK:
		push_warning("Gagal memindahkan save: %s" % error_string(err))
		return false
	return true


func load_game() -> bool:
	if not has_save():
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("File save rusak.")
		return false
	var data: Dictionary = parsed
	if int(data.get("version", 0)) > GameState.SAVE_VERSION:
		push_warning("Save berasal dari versi game yang lebih baru.")
		return false
	if typeof(data.get("game", null)) != TYPE_DICTIONARY:
		return false
	GameState.from_dict(data["game"])
	QuestManager.from_dict(data.get("quests", {}) if typeof(data.get("quests", {})) == TYPE_DICTIONARY else {})
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for key in settings:
			settings[key] = cfg.get_value("settings", key, settings[key])
	settings_changed.emit()


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	var cfg := ConfigFile.new()
	for k in settings:
		cfg.set_value("settings", k, settings[k])
	cfg.save(SETTINGS_PATH)
	settings_changed.emit()

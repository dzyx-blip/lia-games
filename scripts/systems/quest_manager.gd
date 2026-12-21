extends Node
## Misi berbasis data (res://data/quests.json). Tipe objective: talk, collect, flag, reach.

signal quest_started(quest_id: String)
signal quest_updated(quest_id: String)
signal quest_completed(quest_id: String)

var _defs: Dictionary = {}
var active: Dictionary = {}        # quest_id -> {"progress": [int, ...]}
var completed: Array = []


func _ready() -> void:
	var path := "res://data/quests.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			_defs = parsed
	GameState.flag_set.connect(func(f: String) -> void: report("flag", f))


func reset() -> void:
	active = {}
	completed = []


func get_def(quest_id: String) -> Dictionary:
	return _defs.get(quest_id, {})


func start_quest(quest_id: String) -> void:
	if active.has(quest_id) or completed.has(quest_id) or not _defs.has(quest_id):
		return
	var objectives: Array = _defs[quest_id].get("objectives", [])
	var progress: Array = []
	for obj in objectives:
		var start := 0
		if obj.get("type", "") == "flag" and GameState.has_flag(str(obj.get("target", ""))):
			start = int(obj.get("count", 1))
		progress.append(start)
	active[quest_id] = {"progress": progress}
	quest_started.emit(quest_id)
	_check_complete(quest_id)


func report(type: String, target: String, amount: int = 1) -> void:
	for quest_id in active.keys():
		var objectives: Array = _defs[quest_id].get("objectives", [])
		var progress: Array = active[quest_id]["progress"]
		var changed := false
		for i in objectives.size():
			var obj: Dictionary = objectives[i]
			if obj.get("type", "") == type and str(obj.get("target", "")) == target:
				var need := int(obj.get("count", 1))
				if progress[i] < need:
					progress[i] = mini(need, int(progress[i]) + amount)
					changed = true
		if changed:
			quest_updated.emit(quest_id)
			_check_complete(quest_id)


func _check_complete(quest_id: String) -> void:
	if not active.has(quest_id):
		return
	var objectives: Array = _defs[quest_id].get("objectives", [])
	var progress: Array = active[quest_id]["progress"]
	for i in objectives.size():
		if int(progress[i]) < int(objectives[i].get("count", 1)):
			return
	active.erase(quest_id)
	completed.append(quest_id)
	var rewards: Dictionary = _defs[quest_id].get("rewards", {})
	for item in rewards.get("items", {}):
		GameState.add_item(str(item), int(rewards["items"][item]))
	for flag in rewards.get("flags", []):
		GameState.set_flag(str(flag))
	quest_completed.emit(quest_id)


func is_objective_done(quest_id: String, index: int) -> bool:
	if completed.has(quest_id):
		return true
	if not active.has(quest_id):
		return false
	var obj: Dictionary = _defs[quest_id]["objectives"][index]
	return int(active[quest_id]["progress"][index]) >= int(obj.get("count", 1))


## Teks objective aktif pertama, mis. "Kumpulkan bunga pink (3/10)".
func tracker_text() -> String:
	for quest_id in active:
		var objectives: Array = _defs[quest_id].get("objectives", [])
		for i in objectives.size():
			if not is_objective_done(quest_id, i):
				var obj: Dictionary = objectives[i]
				var need := int(obj.get("count", 1))
				var text := str(obj.get("text", ""))
				if need > 1:
					text += " (%d/%d)" % [int(active[quest_id]["progress"][i]), need]
				return text
	return ""


func to_dict() -> Dictionary:
	return {"active": active, "completed": completed}


func from_dict(d: Dictionary) -> void:
	active = d.get("active", {}) if typeof(d.get("active", {})) == TYPE_DICTIONARY else {}
	completed = d.get("completed", []) if typeof(d.get("completed", [])) == TYPE_ARRAY else []
	# JSON mengembalikan angka sebagai float; paksa ke int dan buang misi yang tidak dikenal.
	for quest_id in active.keys():
		if not _defs.has(quest_id):
			active.erase(quest_id)
			continue
		var fixed: Array = []
		for v in active[quest_id].get("progress", []):
			fixed.append(int(v))
		active[quest_id]["progress"] = fixed

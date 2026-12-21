class_name Rules
extends RefCounted
## Evaluasi aturan berbasis data: {"flags": [...], "items": {"id": jumlah}}.


static func matches(cond: Dictionary) -> bool:
	for f in cond.get("flags", []):
		if not GameState.has_flag(str(f)):
			return false
	var items: Dictionary = cond.get("items", {})
	for k in items:
		if GameState.get_count(str(k)) < int(items[k]):
			return false
	return true


## Mengembalikan aturan pertama yang syarat "if"-nya terpenuhi, atau {} jika tidak ada.
static func pick(rules: Array) -> Dictionary:
	for r in rules:
		if matches(r.get("if", {})):
			return r
	return {}

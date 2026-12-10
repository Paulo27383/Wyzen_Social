extends RefCounted
class_name CampaignCatalog

const CAMPAIGN_PATH := "res://data/campaign_levels.json"
var levels: Array[Dictionary] = []

func _init() -> void:
	var file := FileAccess.open(CAMPAIGN_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o catálogo da campanha.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		var raw: Variant = parsed.get("levels", [])
		if raw is Array:
			for entry in raw:
				if entry is Dictionary:
					levels.append(entry)

func get_level(level_id: int) -> Dictionary:
	for entry in levels:
		if int(entry.get("id", -1)) == level_id:
			return entry
	return {}

func section_for(level_id: int) -> int:
	if level_id <= 7: return 1
	if level_id <= 14: return 2
	return 3

func is_boss_level(level_id: int) -> bool:
	var entry := get_level(level_id)
	return bool(entry.get("boss", false))

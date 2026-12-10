extends Node
class_name LocalSave

const SAVE_PATH := "user://wyzen_killer_save.json"
var data: Dictionary = {
	"unlocked_level": 1,
	"current_level": 1,
	"high_score": 0,
	"sound_enabled": true,
	"music_enabled": true,
	"coins": "INFINITE"
}

func _ready() -> void:
	load_game()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		data.merge(parsed, true)
	data["coins"] = "INFINITE"

func save_game() -> void:
	data["coins"] = "INFINITE"
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))

func complete_level(level_id: int, score: int) -> void:
	data["unlocked_level"] = maxi(int(data.get("unlocked_level", 1)), mini(level_id + 1, 20))
	data["current_level"] = mini(level_id + 1, 20)
	data["high_score"] = maxi(int(data.get("high_score", 0)), score)
	save_game()

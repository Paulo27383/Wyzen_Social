extends Node
class_name WyzenSaveManager

const SAVE_PATH := "user://wyzen_killer_save.cfg"

static func save_progress(level: int, score: int, health: int, unlocked_ammo: int) -> bool:
	var config := ConfigFile.new()
	config.set_value("progress", "level", clampi(level, 1, 20))
	config.set_value("progress", "score", maxi(0, score))
	config.set_value("player", "health", clampi(health, 0, 100))
	config.set_value("progress", "unlocked_ammo", clampi(unlocked_ammo, 0, 20))
	return config.save(SAVE_PATH) == OK

static func load_progress() -> Dictionary:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err != OK:
		return {"level": 1, "score": 0, "health": 100, "unlocked_ammo": 0}
	return {
		"level": int(config.get_value("progress", "level", 1)),
		"score": int(config.get_value("progress", "score", 0)),
		"health": int(config.get_value("player", "health", 100)),
		"unlocked_ammo": int(config.get_value("progress", "unlocked_ammo", 0))
	}

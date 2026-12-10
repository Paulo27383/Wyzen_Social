extends Node
class_name WyzenProgression

const TOTAL_LEVELS := 20
const SECTION_ENDS := [7, 14, 20]

var current_level := 1
var highest_unlocked_level := 1

func complete_current_level() -> Dictionary:
	highest_unlocked_level = maxi(highest_unlocked_level, mini(TOTAL_LEVELS, current_level + 1))
	var completed := current_level
	var next_level := mini(TOTAL_LEVELS, current_level + 1)
	return {
		"completed_level": completed,
		"next_level": next_level,
		"ammo_unlocked": 20,
		"all_ammo_available": true,
		"section": section_for_level(completed),
		"section_boss_defeated": completed in SECTION_ENDS,
		"game_completed": completed == TOTAL_LEVELS
	}

func select_level(level: int) -> bool:
	if level < 1 or level > highest_unlocked_level:
		return false
	current_level = level
	return true

static func section_for_level(level: int) -> int:
	if level <= 7:
		return 1
	if level <= 14:
		return 2
	return 3

static func difficulty_multiplier(level: int) -> float:
	return 1.0 + (clampi(level, 1, TOTAL_LEVELS) - 1) * 0.12

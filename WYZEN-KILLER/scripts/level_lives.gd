extends Node
class_name LevelLives

signal lives_changed(current: int, maximum: int)
signal game_over

const LIVES_PER_LEVEL := 3
var lives := LIVES_PER_LEVEL

func start_level() -> void:
	lives = LIVES_PER_LEVEL
	lives_changed.emit(lives, LIVES_PER_LEVEL)

func lose_life() -> bool:
	if lives <= 0:
		return false
	lives -= 1
	lives_changed.emit(lives, LIVES_PER_LEVEL)
	if lives == 0:
		game_over.emit()
		return false
	return true

func get_lives_display() -> String:
	return "%d/%d" % [lives, LIVES_PER_LEVEL]

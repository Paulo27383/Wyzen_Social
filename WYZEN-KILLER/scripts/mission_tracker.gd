extends Node
class_name MissionTracker

signal objective_changed(current: int, target: int)
signal mission_completed

var mission_name := ""
var objective_text := ""
var target_count := 0
var current_count := 0
var completed := false

func begin(level_data: Dictionary) -> void:
	mission_name = str(level_data.get("mission", "Missão"))
	objective_text = str(level_data.get("objective", "Conclui o objetivo"))
	target_count = maxi(1, int(level_data.get("enemies", 1)))
	current_count = 0
	completed = false
	objective_changed.emit(current_count, target_count)

func register_defeat() -> void:
	if completed: return
	current_count += 1
	objective_changed.emit(current_count, target_count)
	if current_count >= target_count:
		completed = true
		mission_completed.emit()

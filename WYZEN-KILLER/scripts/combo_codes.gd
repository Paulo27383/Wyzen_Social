extends Node
class_name WyzenComboCodes

signal code_activated(code_id: String, display_name: String)

# Botões simbólicos: LEFT, RIGHT, UP, DOWN, JUMP, FIRE, DODGE.
# A interface tátil deve enviar estes nomes a register_input().
const CODES := {
	"wyzen_power": {
		"sequence": ["LEFT", "RIGHT", "LEFT", "RIGHT", "FIRE"],
		"name": "Poder WYZEN",
		"effect": "temporary_power"
	},
	"full_health": {
		"sequence": ["UP", "UP", "DOWN", "DOWN", "JUMP"],
		"name": "Recuperação total",
		"effect": "restore_health"
	},
	"super_speed": {
		"sequence": ["RIGHT", "RIGHT", "LEFT", "LEFT", "DODGE"],
		"name": "Velocidade extrema",
		"effect": "speed_boost"
	},
	"ammo_master": {
		"sequence": ["FIRE", "JUMP", "FIRE", "JUMP", "UP"],
		"name": "Mestre das munições",
		"effect": "ammo_power"
	},
	"finisher": {
		"sequence": ["DOWN", "RIGHT", "DOWN", "RIGHT", "FIRE"],
		"name": "Finalizador WYZEN",
		"effect": "cinematic_finisher"
	}
}

var input_buffer: Array[String] = []
const MAX_SEQUENCE_LENGTH := 8

func register_input(button_name: String) -> void:
	input_buffer.append(button_name.to_upper())
	while input_buffer.size() > MAX_SEQUENCE_LENGTH:
		input_buffer.pop_front()
	for code_id in CODES:
		var data: Dictionary = CODES[code_id]
		var sequence: Array = data["sequence"]
		if input_buffer.size() >= sequence.size():
			var start := input_buffer.size() - sequence.size()
			var matched := true
			for i in range(sequence.size()):
				if input_buffer[start + i] != sequence[i]:
					matched = false
					break
			if matched:
				code_activated.emit(code_id, data["name"])
				input_buffer.clear()
				return

func clear_sequence() -> void:
	input_buffer.clear()

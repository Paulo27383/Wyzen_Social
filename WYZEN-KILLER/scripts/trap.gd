extends Area2D
class_name WyzenTrap

signal trap_triggered(damage: int)

@export_enum("spikes", "mine", "laser", "explosive_barrel", "falling_platform") var trap_type: String = "spikes"
@export_range(1, 100, 1) var damage: int = 20
@export var active_time: float = 1.5
@export var cooldown: float = 2.0
var active := true
var timer := 0.0
var player_inside := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if trap_type == "laser" or trap_type == "mine":
		timer += delta
		if timer >= (active_time if active else cooldown):
			timer = 0.0
			active = not active
			if active and player_inside:
				_apply_damage()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = true
		if active:
			_apply_damage()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = false

func _apply_damage() -> void:
	var health_component := get_tree().get_first_node_in_group("player_health")
	if health_component and health_component.has_method("take_damage"):
		health_component.take_damage(damage)
		trap_triggered.emit(damage)

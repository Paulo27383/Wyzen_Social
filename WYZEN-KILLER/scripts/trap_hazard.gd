extends Area2D
class_name TrapHazard

signal player_damaged(amount: int)
@export_enum("spikes", "proximity_mine", "laser", "explosive_barrel", "collapsing_platform", "turret") var trap_type := "spikes"
@export var damage := 18
@export var active_time := 2.0
@export var inactive_time := 1.2
var timer := 0.0
var active := true
var triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if trap_type == "laser":
		timer += delta
		if active and timer >= active_time:
			active = false
			timer = 0.0
		elif not active and timer >= inactive_time:
			active = true
			timer = 0.0
	if trap_type == "collapsing_platform" and triggered:
		timer += delta
		if timer >= 0.45:
			queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if trap_type == "laser" and not active:
		return
	if trap_type == "proximity_mine" and triggered:
		return
	if trap_type == "proximity_mine" or trap_type == "explosive_barrel":
		triggered = true
	if trap_type == "collapsing_platform":
		triggered = true
	player_damaged.emit(damage)

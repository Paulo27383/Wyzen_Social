extends Node
class_name PlayerHealth

signal health_changed(current: int, maximum: int)
signal armor_changed(current: int)
signal died

@export var max_health: int = 100
@export var max_armor: int = 100
var health: int
var armor: int = 0
var invulnerable: bool = false

func _ready() -> void:
	health = max_health
	health_changed.emit(health, max_health)

func take_damage(amount: int) -> void:
	if invulnerable or amount <= 0 or health <= 0:
		return
	var remaining := amount
	var absorbed := mini(armor, remaining)
	armor -= absorbed
	remaining -= absorbed
	armor_changed.emit(armor)
	health = maxi(0, health - remaining)
	health_changed.emit(health, max_health)
	if health == 0:
		died.emit()

func heal(amount: int) -> void:
	if amount <= 0 or health <= 0:
		return
	health = mini(max_health, health + amount)
	health_changed.emit(health, max_health)

func add_armor(amount: int) -> void:
	armor = mini(max_armor, armor + maxi(0, amount))
	armor_changed.emit(armor)

func reset() -> void:
	health = max_health
	armor = 0
	invulnerable = false
	health_changed.emit(health, max_health)
	armor_changed.emit(armor)

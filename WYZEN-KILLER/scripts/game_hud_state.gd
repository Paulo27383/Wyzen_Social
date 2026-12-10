extends Node
class_name WyzenHudState

signal hud_updated(data: Dictionary)

var health := 100
var max_health := 100
var lives := 3
var max_lives := 3
var armor := 0
var ammo_name := "Normal"
var ammo_number := 1
var ammo_total := 20
var level := 1
var section := 1
var score := 0

func publish() -> void:
 hud_updated.emit({
  "health": health,
  "max_health": max_health,
  "lives": lives,
  "max_lives": max_lives,
  "armor": armor,
  "ammo_name": ammo_name,
  "ammo_number": ammo_number,
  "ammo_total": ammo_total,
  "level": level,
  "section": section,
  "score": score,
  "coins": "∞"
 })

func set_health(value: int) -> void:
 health = clampi(value, 0, max_health)
 publish()

func set_lives(value: int) -> void:
 lives = clampi(value, 0, max_lives)
 publish()

func set_ammo(index: int, name: String) -> void:
 ammo_number = clampi(index + 1, 1, ammo_total)
 ammo_name = name
 publish()

func set_level(value: int) -> void:
 level = clampi(value, 1, 20)
 section = 1 if level <= 7 else (2 if level <= 14 else 3)
 publish()

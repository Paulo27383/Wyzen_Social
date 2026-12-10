extends CharacterBody2D
class_name ProgrammedEnemy

enum State { PATROL, CHASE, ATTACK, HURT, DEAD }

@export var patrol_speed := 70.0
@export var chase_speed := 115.0
@export var detection_range := 360.0
@export var attack_range := 55.0
@export var max_health := 60
@export var contact_damage := 8

var health := 60
var state := State.PATROL
var patrol_direction := -1.0
var attack_cooldown := 0.0
var player: Node2D

func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player") as Node2D

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if not is_instance_valid(player):
		velocity.x = patrol_direction * patrol_speed
		move_and_slide()
		return
	var distance := global_position.distance_to(player.global_position)
	if distance > detection_range:
		state = State.PATROL
		velocity.x = patrol_direction * patrol_speed
	elif distance > attack_range:
		state = State.CHASE
		velocity.x = sign(player.global_position.x - global_position.x) * chase_speed
	else:
		state = State.ATTACK
		velocity.x = 0.0
		if attack_cooldown == 0.0:
			var health_node := get_tree().get_first_node_in_group("player_health")
			if health_node and health_node.has_method("take_damage"):
				health_node.take_damage(contact_damage)
			attack_cooldown = 1.0
	move_and_slide()

func take_hit(damage: int) -> void:
	if state == State.DEAD:
		return
	health = maxi(0, health - maxi(0, damage))
	if health == 0:
		state = State.DEAD
		queue_free()
	else:
		state = State.HURT

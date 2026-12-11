extends Node2D

const Campaign = preload("res://scripts/campaign_catalog.gd")
const SaveScript = preload("res://scripts/local_save.gd")
const MissionScript = preload("res://scripts/mission_tracker.gd")
const WeaponScript = preload("res://scripts/weapon_controller.gd")
const LivesScript = preload("res://scripts/level_lives.gd")
const ComboScript = preload("res://scripts/combo_codes.gd")
const WalletScript = preload("res://scripts/infinite_wallet.gd")
const AudioScript = preload("res://scripts/procedural_audio.gd")
const LocalMultiplayerScript = preload("res://scripts/local_multiplayer.gd")
const MultiplayerMenuScript = preload("res://scripts/multiplayer_menu.gd")
const HERO_TEXTURE: Texture2D = preload("res://assets/hero.svg")
const ENEMY_TEXTURE: Texture2D = preload("res://assets/enemy.svg")
const BOSS_TEXTURE: Texture2D = preload("res://assets/boss.svg")

const VIEW := Vector2(1280, 720)
const FLOOR_Y := 606.0
const WORLD_WIDTH := 3000.0
const PLAYER_RADIUS := 27.0

var campaign: RefCounted
var save_game: Node
var mission: Node
var weapons: Node
var lives: Node
var combos: Node
var wallet: Node
var audio_system: Node
var local_multiplayer: Node
var multiplayer_menu: CanvasLayer
var remote_player_position := Vector2(230, FLOOR_Y - PLAYER_RADIUS)
var remote_player_velocity := Vector2.ZERO
var remote_facing := -1.0
var remote_health := 100
var remote_lives := 3
var remote_input: Dictionary = {}
var remote_jump_latched := false
var remote_fire_timer := 0.0
var network_snapshot_timer := 0.0

var level_number := 1
var level_data: Dictionary = {}
var player := Vector2(150, FLOOR_Y - PLAYER_RADIUS)
var velocity := Vector2.ZERO
var facing := 1.0
var camera_x := 0.0
var health := 100
var armor := 0
var score := 0
var enemies: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var checkpoint_x := 150.0
var fire_timer := 0.0
var invulnerable := 0.0
var power_timer := 0.0
var speed_timer := 0.0
var dodge_timer := 0.0
var boss_spawned := false
var boss_defeated := false
var completed := false
var failed := false
var keys_down: Dictionary = {}
var touch_points: Dictionary = {}
var mobile_controls := false
var stars: Array[Vector2] = []

func _ready() -> void:
	get_window().size = Vector2i(1280, 720)
	campaign = Campaign.new()
	save_game = SaveScript.new()
	mission = MissionScript.new()
	weapons = WeaponScript.new()
	lives = LivesScript.new()
	combos = ComboScript.new()
	wallet = WalletScript.new()
	audio_system = AudioScript.new()
	local_multiplayer = LocalMultiplayerScript.new()
	local_multiplayer.name = "LocalMultiplayer"
	multiplayer_menu = MultiplayerMenuScript.new()
	multiplayer_menu.name = "MultiplayerMenu"
	multiplayer_menu.configure(local_multiplayer)
	for node in [save_game, mission, weapons, lives, combos, wallet, audio_system, local_multiplayer, multiplayer_menu]:
		add_child(node)
	combos.code_activated.connect(_on_code_activated)
	mission.mission_completed.connect(_on_mission_completed)
	local_multiplayer.guest_input_received.connect(_on_guest_input_received)
	local_multiplayer.host_snapshot_received.connect(_on_host_snapshot_received)
	randomize()
	for i in range(90):
		stars.append(Vector2(randf_range(0, 1280), randf_range(35, 410)))
	level_number = clampi(int(save_game.data.get("current_level", 1)), 1, 20)
	_start_level()

func _start_level() -> void:
	remote_health = 100
	remote_lives = 3
	remote_player_position = Vector2(230, FLOOR_Y - PLAYER_RADIUS)
	remote_player_velocity = Vector2.ZERO
	remote_input.clear()
	remote_jump_latched = false
	level_data = campaign.get_level(level_number)
	if level_data.is_empty():
		level_number = 1
		level_data = campaign.get_level(1)
	health = 100
	armor = 0
	player = Vector2(150, FLOOR_Y - PLAYER_RADIUS)
	velocity = Vector2.ZERO
	checkpoint_x = 150.0
	camera_x = 0.0
	enemies.clear()
	projectiles.clear()
	hazards.clear()
	particles.clear()
	boss_spawned = false
	boss_defeated = false
	completed = false
	failed = false
	invulnerable = 1.0
	lives.start_level()
	mission.begin(level_data)
	var count := int(level_data.get("enemies", 3))
	for i in range(count):
		var x := 520.0 + float(i) * (WORLD_WIDTH - 950.0) / maxf(1.0, float(count))
		_spawn_enemy(x, false)
	_build_level_hazards()
	weapons.select_ammo(0)
	save_game.data["current_level"] = level_number
	save_game.save_game()

func _build_level_hazards() -> void:
	var trap_kind := str(level_data.get("trap", "spikes"))
	match trap_kind:
		"proximity_mine": trap_kind = "mine"
		"explosive_barrel": trap_kind = "barrel"
		"collapsing_platform": trap_kind = "platform"
		"mixed": trap_kind = "turret"
	for i in range(4):
		var x := 720.0 + i * 510.0
		var kind: String = trap_kind if i % 2 == 0 else str(["spikes", "laser", "mine", "barrel", "turret"][posmod(level_number + i, 5)])
		hazards.append({"x":x,"kind":kind,"width":76.0,"timer":randf_range(0, 2.5),"active":true,"triggered":false})

func _spawn_enemy(x: float, is_boss: bool) -> void:
	var hp := 55 + level_number * 12
	if is_boss:
		hp = 650 + level_number * 85
	enemies.append({
		"pos":Vector2(x, FLOOR_Y - (65.0 if is_boss else 32.0)),
		"hp":hp,"max_hp":hp,
		"speed":(72.0 + level_number * 2.5) if is_boss else (78.0 + level_number * 3.0),
		"attack":0.7 if is_boss else 1.25,
		"boss":is_boss,
		"flash":0.0,
		"burn_time":0.0,"burn_tick":0.0,
		"poison_time":0.0,"poison_tick":0.0,
		"phase":randf() * TAU
	})

func _process(delta: float) -> void:
	_network_tick(delta)
	if completed or failed:
		queue_redraw()
		return
	invulnerable = maxf(0.0, invulnerable - delta)
	power_timer = maxf(0.0, power_timer - delta)
	speed_timer = maxf(0.0, speed_timer - delta)
	fire_timer = maxf(0.0, fire_timer - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	_update_player(delta)
	_update_projectiles(delta)
	_update_enemies(delta)
	_update_hazards(delta)
	_update_particles(delta)
	if enemies.is_empty() and not boss_spawned and bool(level_data.get("boss", false)):
		boss_spawned = true
		_spawn_enemy(WORLD_WIDTH - 420.0, true)
	if enemies.is_empty() and (not bool(level_data.get("boss", false)) or boss_defeated):
		if player.x >= WORLD_WIDTH - 140.0 and (not local_multiplayer.connected or not local_multiplayer.is_host or remote_player_position.x >= WORLD_WIDTH - 140.0):
			_finish_level()
	camera_x = clampf(player.x - 420.0, 0.0, WORLD_WIDTH - VIEW.x)
	queue_redraw()

func _network_tick(delta: float) -> void:
	if not local_multiplayer.connected:
		return
	if local_multiplayer.is_host:
		_update_remote_player(delta)
		network_snapshot_timer -= delta
		if network_snapshot_timer <= 0.0:
			network_snapshot_timer = 0.05
			local_multiplayer.send_host_snapshot({
				"level": level_number,
				"completed": completed,
				"failed": failed,
				"host_pos": player,
				"guest_pos": remote_player_position,
				"host_facing": facing,
				"guest_facing": remote_facing,
				"host_health": health,
				"guest_health": remote_health,
				"host_lives": lives.lives,
				"guest_lives": remote_lives,
				"enemies": enemies,
				"projectiles": projectiles,
				"score": score
			})
	else:
		local_multiplayer.send_guest_input({
			"left": _action("left"),
			"right": _action("right"),
			"jump": _action("jump"),
			"fire": _action("fire"),
			"dodge": _action("dodge")
		})

func _update_remote_player(delta: float) -> void:
	var direction := float(int(bool(remote_input.get("right", false))) - int(bool(remote_input.get("left", false))))
	if direction != 0.0:
		remote_facing = signf(direction)
	remote_player_velocity.x = direction * 330.0
	var jump_down := bool(remote_input.get("jump", false))
	if jump_down and not remote_jump_latched and remote_player_position.y >= FLOOR_Y - PLAYER_RADIUS - 0.1:
		remote_player_velocity.y = -610.0
	remote_jump_latched = jump_down
	if remote_player_position.y < FLOOR_Y - PLAYER_RADIUS:
		remote_player_velocity.y += 1500.0 * delta
	remote_player_position += remote_player_velocity * delta
	remote_player_position.x = clampf(remote_player_position.x, 45.0, WORLD_WIDTH - 45.0)
	if remote_player_position.y >= FLOOR_Y - PLAYER_RADIUS:
		remote_player_position.y = FLOOR_Y - PLAYER_RADIUS
		remote_player_velocity.y = 0.0
	if bool(remote_input.get("dodge", false)):
		remote_player_position.x = clampf(remote_player_position.x + remote_facing * 130.0, 45.0, WORLD_WIDTH - 45.0)
	remote_fire_timer = maxf(0.0, remote_fire_timer - delta)
	if bool(remote_input.get("fire", false)) and remote_fire_timer <= 0.0:
		for shot in weapons.fire(remote_player_position + Vector2(remote_facing * 35.0, -9.0), Vector2(remote_facing, 0)):
			projectiles.append(shot)
		remote_fire_timer = 0.22

func _on_guest_input_received(input_state: Dictionary) -> void:
	remote_input = input_state

func _on_host_snapshot_received(snapshot: Dictionary) -> void:
	var incoming_level := int(snapshot.get("level", level_number))
	if incoming_level != level_number:
		level_number = clampi(incoming_level, 1, 20)
		_start_level()
	completed = bool(snapshot.get("completed", completed))
	failed = bool(snapshot.get("failed", failed))
	player = snapshot.get("guest_pos", player)
	remote_player_position = snapshot.get("host_pos", remote_player_position)
	facing = float(snapshot.get("guest_facing", facing))
	remote_facing = float(snapshot.get("host_facing", remote_facing))
	health = int(snapshot.get("guest_health", health))
	remote_health = int(snapshot.get("host_health", remote_health))
	lives.lives = int(snapshot.get("guest_lives", lives.lives))
	remote_lives = int(snapshot.get("host_lives", remote_lives))
	enemies = snapshot.get("enemies", enemies)
	projectiles = snapshot.get("projectiles", projectiles)
	score = int(snapshot.get("score", score))

func _update_player(delta: float) -> void:
	var direction := 0.0
	if _action("left"): direction -= 1.0
	if _action("right"): direction += 1.0
	if direction != 0.0:
		facing = signf(direction)
		combos.register_input("LEFT" if direction < 0 else "RIGHT")
	var run_speed := 350.0 * (1.55 if speed_timer > 0.0 else 1.0)
	velocity.x = direction * run_speed
	if _just_action("jump") and is_on_floor():
		velocity.y = -625.0
		combos.register_input("JUMP")
	if not is_on_floor():
		velocity.y += 1500.0 * delta
	player += velocity * delta
	player.x = clampf(player.x, 45.0, WORLD_WIDTH - 45.0)
	if player.y >= FLOOR_Y - PLAYER_RADIUS:
		player.y = FLOOR_Y - PLAYER_RADIUS
		velocity.y = 0.0
	if player.x >= checkpoint_x + 520.0:
		checkpoint_x = floorf(player.x / 520.0) * 520.0
	if _action("fire") and fire_timer <= 0.0:
		_fire()
		fire_timer = 0.19
	if _just_action("next"):
		weapons.next_ammo()
	if _just_action("previous"):
		weapons.previous_ammo()
	if _just_action("dodge") and dodge_timer <= 0.0:
		player.x = clampf(player.x + facing * 155.0, 45.0, WORLD_WIDTH - 45.0)
		invulnerable = maxf(invulnerable, 0.55)
		dodge_timer = 0.7
		combos.register_input("DODGE")

func is_on_floor() -> bool:
	return player.y >= FLOOR_Y - PLAYER_RADIUS - 0.1

func _action(name: String) -> bool:
	if bool(keys_down.get(name, false)):
		return true
	for p in touch_points.values():
		if str(p) == name:
			return true
	return false

func _just_action(name: String) -> bool:
	var key := "just_" + name
	if bool(keys_down.get(key, false)):
		keys_down[key] = false
		return true
	for id in touch_points:
		if str(touch_points[id]) == key:
			touch_points[id] = name
			return true
	return false

func _fire() -> void:
	combos.register_input("FIRE")
	audio_system.play_effect("shot")
	var shots: Array = weapons.fire(player + Vector2(facing * 35.0, -9.0), Vector2(facing, 0))
	for shot in shots:
		projectiles.append(shot)

func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var bullet: Dictionary = projectiles[i]
		bullet.lifetime = float(bullet.lifetime) - delta
		var pos: Vector2 = bullet.position
		var vel: Vector2 = bullet.velocity
		if str(bullet.effect) == "homing" and not enemies.is_empty():
			var nearest: Dictionary = enemies[0]
			var best := INF
			for foe in enemies:
				var dist: float = pos.distance_to(foe.pos)
				if dist < best:
					best = dist
					nearest = foe
			vel = vel.lerp((nearest.pos - pos).normalized() * vel.length(), 0.08)
			bullet.velocity = vel
		pos += vel * delta
		bullet.position = pos
		var hit := -1
		for j in range(enemies.size() - 1, -1, -1):
			if pos.distance_to(enemies[j].pos) < (58.0 if enemies[j].boss else 34.0) + float(bullet.radius):
				hit = j
				break
		if hit >= 0:
			var foe: Dictionary = enemies[hit]
			var damage := int(bullet.damage) * (2 if power_timer > 0.0 else 1)
			foe.hp -= damage
			foe.flash = 0.12
			var effect := str(bullet.effect)
			if effect == "slow": foe.speed = maxf(22.0, foe.speed * 0.58)
			if effect == "burn": foe.burn_time = 3.0
			if effect == "poison": foe.poison_time = 4.5
			if effect == "pull": foe.pos.x += signf(player.x - foe.pos.x) * 52.0
			if effect == "bounce":
				var bounce_target: Dictionary = {}
				var bounce_distance := INF
				for candidate in enemies:
					if candidate != foe and pos.distance_to(candidate.pos) < bounce_distance:
						bounce_target = candidate
						bounce_distance = pos.distance_to(candidate.pos)
				if not bounce_target.is_empty():
					bullet.velocity = (bounce_target.pos - pos).normalized() * vel.length()
					bullet.pierce_left = maxi(1, int(bullet.pierce_left))
			if effect == "chain" or float(bullet.splash_radius) > 0:
				for other in enemies:
					if other != foe and other.pos.distance_to(foe.pos) < maxf(75.0, float(bullet.splash_radius)):
						other.hp -= int(damage * 0.35)
			_spawn_burst(pos, Color("#ffd166"), 9)
			audio_system.play_effect("hit")
			if foe.hp <= 0:
				var was_boss: bool = foe.boss
				score += 1200 if was_boss else 150
				if was_boss:
					boss_defeated = true
				else:
					mission.register_defeat()
				enemies.remove_at(hit)
			if int(bullet.pierce_left) > 0:
				bullet.pierce_left = int(bullet.pierce_left) - 1
			else:
				projectiles.remove_at(i)
		elif float(bullet.lifetime) <= 0.0 or absf(pos.x - player.x) > 1150.0:
			projectiles.remove_at(i)

func _update_enemies(delta: float) -> void:
	for foe in enemies:
		foe.flash = maxf(0.0, float(foe.flash) - delta)
		foe.burn_time = maxf(0.0, float(foe.burn_time) - delta)
		foe.burn_tick = float(foe.burn_tick) - delta
		if foe.burn_time > 0.0 and foe.burn_tick <= 0.0:
			foe.hp -= 5
			foe.burn_tick = 0.55
		foe.poison_time = maxf(0.0, float(foe.poison_time) - delta)
		foe.poison_tick = float(foe.poison_tick) - delta
		if foe.poison_time > 0.0 and foe.poison_tick <= 0.0:
			foe.hp -= 4
			foe.poison_tick = 0.7
		foe.phase += delta * 2.0
		var foe_pos: Vector2 = foe["pos"]
		var targets_remote: bool = local_multiplayer.connected and local_multiplayer.is_host and foe_pos.distance_to(remote_player_position) < foe_pos.distance_to(player)
		var target_position: Vector2 = remote_player_position if targets_remote else player
		var dx: float = target_position.x - foe_pos.x
		if absf(dx) > (105.0 if foe.boss else 62.0):
			foe.pos.x += signf(dx) * float(foe.speed) * delta
		else:
			foe.attack = float(foe.attack) - delta
			if foe.attack <= 0.0:
				if targets_remote:
					_take_remote_damage(20 if foe.boss else 10)
				else:
					_take_damage(20 if foe.boss else 10)
				foe.attack = 0.82 if foe.boss else 1.15

	for i in range(enemies.size() - 1, -1, -1):
		if enemies[i].hp <= 0:
			var was_boss: bool = enemies[i].boss
			score += 1200 if was_boss else 150
			if was_boss:
				boss_defeated = true
			else:
				mission.register_defeat()
			enemies.remove_at(i)

func _update_hazards(delta: float) -> void:
	for trap in hazards:
		trap.timer = float(trap.timer) + delta
		if trap.kind == "laser":
			trap.active = fposmod(float(trap.timer), 3.0) < 1.9
		var rect := Rect2(float(trap.x) - camera_x, FLOOR_Y - 24, float(trap.width), 24)
		var player_rect := Rect2(player.x - camera_x - 20, player.y - 35, 40, 55)
		if player_rect.intersects(rect) and bool(trap.active):
			if trap.kind != "mine" and trap.kind != "barrel":
				_take_damage(14)
			elif not bool(trap.triggered):
				trap.triggered = true
				_take_damage(26)
				_spawn_burst(Vector2(float(trap.x), FLOOR_Y - 25), Color("#ff814a"), 20)
				audio_system.play_effect("explosion")

func _take_damage(amount: int) -> void:
	if invulnerable > 0.0 or failed:
		return
	var absorbed := mini(armor, amount)
	armor -= absorbed
	health -= amount - absorbed
	invulnerable = 0.9
	if health <= 0:
		if lives.lose_life():
			health = 100
			armor = 0
			player = Vector2(maxf(150.0, checkpoint_x), FLOOR_Y - PLAYER_RADIUS)
			velocity = Vector2.ZERO
			invulnerable = 2.0
		else:
			failed = true

func _take_remote_damage(amount: int) -> void:
	if remote_health <= 0:
		return
	remote_health -= amount
	if remote_health <= 0:
		remote_lives -= 1
		if remote_lives > 0:
			remote_health = 100
			remote_player_position = Vector2(maxf(150.0, floorf(remote_player_position.x / 520.0) * 520.0), FLOOR_Y - PLAYER_RADIUS)
			remote_player_velocity = Vector2.ZERO
		else:
			remote_health = 0
			remote_input.clear()

func _on_code_activated(code_id: String, _label: String) -> void:
	match code_id:
		"wyzen_power": power_timer = 14.0
		"full_health":
			health = 100
			armor = 100
		"super_speed": speed_timer = 12.0
		"ammo_master": power_timer = 22.0
		"finisher":
			for i in range(enemies.size() - 1, -1, -1):
				enemies[i].hp -= 280
				if enemies[i].hp <= 0:
					if enemies[i].boss: boss_defeated = true
					else: mission.register_defeat()
					enemies.remove_at(i)

func _on_mission_completed() -> void:
	_spawn_burst(player, Color("#71e0a1"), 28)

func _finish_level() -> void:
	completed = true
	audio_system.play_effect("pickup")
	save_game.complete_level(level_number, score)
	if level_number == 20:
		save_game.data["campaign_completed"] = true
		save_game.save_game()

func _spawn_burst(at: Vector2, tint: Color, count: int) -> void:
	for i in range(count):
		particles.append({"pos":at,"vel":Vector2.from_angle(randf() * TAU) * randf_range(50, 260),"life":randf_range(0.2,0.7),"max":0.7,"color":tint})

func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		particles[i].life -= delta
		particles[i].pos += particles[i].vel * delta
		particles[i].vel *= 0.94
		if particles[i].life <= 0:
			particles.remove_at(i)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var map := {KEY_A:"left",KEY_LEFT:"left",KEY_D:"right",KEY_RIGHT:"right",KEY_SPACE:"jump",KEY_W:"jump",KEY_J:"fire",KEY_K:"dodge",KEY_Q:"previous",KEY_E:"next"}
		if map.has(event.keycode):
			keys_down[map[event.keycode]] = event.pressed
			if event.pressed:
				keys_down["just_" + str(map[event.keycode])] = true
		if event.pressed and not event.echo:
			if event.keycode == KEY_C:
				get_tree().change_scene_to_file("res://scenes/cyber_ops.tscn")
			if event.keycode == KEY_M and is_instance_valid(multiplayer_menu):
				multiplayer_menu.visible = not multiplayer_menu.visible
			if event.keycode == KEY_UP: combos.register_input("UP")
			elif event.keycode == KEY_DOWN: combos.register_input("DOWN")
			if event.keycode == KEY_R and (completed or failed):
				if completed: level_number = mini(20, level_number + 1)
				_start_level()
			if event.keycode == KEY_ENTER and completed:
				level_number = mini(20, level_number + 1)
				_start_level()
	elif event is InputEventScreenTouch:
		mobile_controls = true
		if event.pressed and event.position.x >= 1080 and event.position.y >= 210 and event.position.y <= 260:
			get_tree().change_scene_to_file("res://scenes/cyber_ops.tscn")
			return
		if event.pressed and event.position.x >= 1080 and event.position.y <= 155:
			multiplayer_menu.visible = not multiplayer_menu.visible
			return
		if event.pressed:
			touch_points[event.index] = _touch_action(event.position)
		else:
			touch_points.erase(event.index)
	elif event is InputEventScreenDrag:
		mobile_controls = true
		if touch_points.has(event.index):
			touch_points[event.index] = _touch_action(event.position)

func _touch_action(pos: Vector2) -> String:
	if pos.y < 500: return ""
	if pos.x < 165: return "left"
	if pos.x < 315: return "right"
	if pos.x < 465: return "just_dodge"
	if pos.x < 625: return "just_previous"
	if pos.x < 785: return "just_next"
	if pos.x < 1000: return "just_jump"
	return "fire"

func _draw() -> void:
	_draw_world()
	_draw_hazards()
	_draw_enemies()
	_draw_projectiles()
	_draw_player()
	if local_multiplayer.connected:
		_draw_remote_player()
	_draw_particles()
	_draw_hud()
	if completed or failed:
		_draw_end_panel()

func _draw_world() -> void:
	var section_id: int = int(campaign.section_for(level_number))
	var background_color := Color("#17283b") if section_id == 1 else (Color("#211f2b") if section_id == 2 else Color("#241d35"))
	draw_rect(Rect2(Vector2.ZERO, VIEW), background_color)
	var sky := Color("#233e57") if section_id == 1 else (Color("#44313a") if section_id == 2 else Color("#49365b"))
	for i in range(8):
		var y := 130.0 + i * 45.0
		draw_line(Vector2(0,y), Vector2(1280,y), sky.darkened(0.22), 1.0)
	for star in stars:
		var sx := fposmod(star.x - camera_x * 0.08, 1280.0)
		draw_circle(Vector2(sx,star.y), 1.4, Color("#c8d9e7"))
	var horizon := 490.0
	for i in range(13):
		var wx := i * 270.0 - fposmod(camera_x * 0.28, 270.0) - 60.0
		var height := 110.0 + float((i * 71 + level_number * 17) % 170)
		var building := Rect2(wx,horizon-height,190,height)
		var building_color := Color("#263b4c") if section_id == 1 else (Color("#453b40") if section_id == 2 else Color("#40334e"))
		draw_rect(building, building_color)
		draw_rect(Rect2(wx+8,horizon-height+8,174,height-8), building_color.lightened(0.12))
		for row in range(int(height / 28.0)):
			for col in range(5):
				var window_color := Color("#e6bd72") if (i*3+row+col+level_number)%4==0 else Color("#55758a")
				draw_rect(Rect2(wx+18+col*32,horizon-height+20+row*28,12,13),window_color)
		draw_rect(Rect2(wx,horizon-height,190,5),Color("#66869a"))
	draw_rect(Rect2(0,FLOOR_Y,1280,114),Color("#263b36") if section_id == 1 else (Color("#393436") if section_id == 2 else Color("#393044")))
	var ground_edge := Color("#a6b87b") if section_id == 1 else (Color("#c18b62") if section_id == 2 else Color("#9a86c0"))
	draw_rect(Rect2(0,FLOOR_Y,1280,8),ground_edge)
	for i in range(24):
		var x := fposmod(i*82.0-camera_x,1280.0)
		draw_line(Vector2(x,FLOOR_Y+14),Vector2(x-34,FLOOR_Y+114),Color("#43584b"),2)
	draw_rect(Rect2(0,0,1280,720),Color(0.0,0.0,0.0,0.08))

func _draw_hazards() -> void:
	for trap in hazards:
		var x := float(trap.x)-camera_x
		if x < -100 or x > 1380: continue
		var kind := str(trap.kind)
		var active := bool(trap.active)
		var color := Color("#ff594e") if active else Color("#536c75")
		draw_rect(Rect2(x,FLOOR_Y-20,76,20),Color("#202a31"))
		if kind == "spikes":
			for k in range(5):
				var px := x + k*15.0
				draw_colored_polygon(PackedVector2Array([Vector2(px,FLOOR_Y-20),Vector2(px+8,FLOOR_Y-45),Vector2(px+16,FLOOR_Y-20)]),color)
		elif kind == "laser":
			draw_rect(Rect2(x+36,FLOOR_Y-92,5,72),color)
			draw_circle(Vector2(x+38,FLOOR_Y-94),9,color)
		elif kind == "mine" or kind == "barrel":
			draw_circle(Vector2(x+38,FLOOR_Y-28),19,Color("#ba5944") if kind=="barrel" else Color("#7c8991"))
			draw_circle(Vector2(x+32,FLOOR_Y-34),5,Color("#f7c96c"))
		else:
			draw_rect(Rect2(x+8,FLOOR_Y-42,60,22),Color("#657b84"))
			draw_circle(Vector2(x+38,FLOOR_Y-48),8,color)

func _draw_enemies() -> void:
	for foe in enemies:
		var p: Vector2 = foe.pos - Vector2(camera_x,0)
		var boss: bool = foe.boss
		var texture: Texture2D = BOSS_TEXTURE if boss else ENEMY_TEXTURE
		var size := 0.48 if boss else 0.68
		_draw_ellipse(p+Vector2(0,28),Vector2(36,8),Color(0,0,0,0.34))
		draw_set_transform(p,0.0,Vector2(size,size))
		draw_texture(texture,Vector2(-64,-64) if not boss else Vector2(-128,-128))
		draw_set_transform(Vector2.ZERO)
		if foe.flash > 0:
			draw_circle(p,55 if boss else 30,Color(1,1,1,0.18))
		var bar_width := 86.0 if boss else 56.0
		var bar_y := p.y - (75.0 if boss else 52.0)
		draw_rect(Rect2(p.x-bar_width/2,bar_y,bar_width,8),Color("#342b35"))
		draw_rect(Rect2(p.x-bar_width/2,bar_y,bar_width*clampf(float(foe.hp)/float(foe.max_hp),0,1),8),Color("#f3cf67"))

func _draw_projectiles() -> void:
	for b in projectiles:
		var p: Vector2 = b.position - Vector2(camera_x,0)
		var col := Color("#6ee7ff") if str(b.effect)=="plasma" or str(b.effect)=="beam" else Color("#ffd166")
		draw_circle(p,float(b.radius)+3,col.darkened(0.4))
		draw_circle(p,float(b.radius),col)

func _draw_player() -> void:
	var p := player - Vector2(camera_x,0)
	var blink := invulnerable > 0 and int(Time.get_ticks_msec()/90)%2==0
	_draw_ellipse(p+Vector2(0,29),Vector2(25,7),Color(0,0,0,0.34))
	draw_set_transform(p,0.0,Vector2(facing*0.58,0.58))
	draw_texture(HERO_TEXTURE,Vector2(-64,-64))
	draw_set_transform(Vector2.ZERO)
	if blink:
		draw_circle(p,39,Color(1,1,1,0.12))
	if armor > 0:
		draw_arc(p,42,0,TAU,48,Color("#6de1ed"),3)

func _draw_remote_player() -> void:
	var p := remote_player_position - Vector2(camera_x, 0)
	_draw_ellipse(p + Vector2(0, 29), Vector2(25, 7), Color(0, 0, 0, 0.34))
	draw_set_transform(p, 0.0, Vector2(remote_facing * 0.58, 0.58))
	draw_texture(HERO_TEXTURE, Vector2(-64, -64), Color("#79d8ff"))
	draw_set_transform(Vector2.ZERO)
	draw_string(ThemeDB.fallback_font, p + Vector2(-30, -52), "P2", HORIZONTAL_ALIGNMENT_CENTER, 60, 16, Color("#79d8ff"))

func _draw_particles() -> void:
	for particle in particles:
		var alpha := clampf(float(particle.life)/float(particle.max),0,1)
		var col: Color = particle.color
		col.a = alpha
		draw_circle(Vector2(particle.pos)-Vector2(camera_x,0),3.2,col)

func _draw_hud() -> void:
	draw_rect(Rect2(22,18,440,128),Color(0.035,0.07,0.11,0.83))
	draw_rect(Rect2(22,18,440,3),Color("#e5b95e"))
	draw_string(ThemeDB.fallback_font,Vector2(40,51),"WYZEN KILLER",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("#f4f2e9"))
	draw_string(ThemeDB.fallback_font,Vector2(40,78),"NÍVEL %02d/20  •  SECÇÃO %d/3" % [level_number,campaign.section_for(level_number)],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#b8cbd6"))
	draw_rect(Rect2(40,91,190,14),Color("#4b3038"))
	draw_rect(Rect2(40,91,190*clampf(float(health)/100,0,1),14),Color("#59c77d"))
	draw_string(ThemeDB.fallback_font,Vector2(242,104),"VIDA %d  |  VIDAS %s" % [health,lives.get_lives_display()],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
	draw_string(ThemeDB.fallback_font,Vector2(40,130),"MOEDAS ∞   PONTOS %07d   ARMADURA %d" % [score,armor],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#f2d18b"))
	var ammo: Dictionary = weapons.get_selected_ammo()
	draw_rect(Rect2(930,18,326,75),Color(0.035,0.07,0.11,0.83))
	draw_string(ThemeDB.fallback_font,Vector2(950,49),"ARSENAL %02d/20" % (weapons.selected_index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#f2d18b"))
	draw_string(ThemeDB.fallback_font,Vector2(950,76),str(ammo.name).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)
	draw_rect(Rect2(22,158,1234,50),Color(0.035,0.07,0.11,0.74))
	draw_string(ThemeDB.fallback_font,Vector2(40,190),str(level_data.get("mission","MISSÃO")),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f4f2e9"))
	draw_string(ThemeDB.fallback_font,Vector2(850,190),"OBJETIVO  %s" % str(level_data.get("objective","Avança")),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#c4d7e0"))
	draw_rect(Rect2(1080,110,176,38),Color("#142a3a"))
	draw_string(ThemeDB.fallback_font,Vector2(1090,136),"M: MULTIJOGADOR",HORIZONTAL_ALIGNMENT_LEFT,160,13,Color("#79d8ff"))
	draw_rect(Rect2(1080,218,176,34),Color("#142a3a"))
	draw_string(ThemeDB.fallback_font,Vector2(1090,241),"C: CYBER OPS",HORIZONTAL_ALIGNMENT_LEFT,160,14,Color("#e8bd68"))
	if local_multiplayer.connected:
		var p2_health_display: int = remote_health if local_multiplayer.is_host else health
		var p2_lives_display: int = remote_lives if local_multiplayer.is_host else lives.lives
		draw_string(ThemeDB.fallback_font,Vector2(930,116),"P2 VIDA %d  VIDAS %d" % [p2_health_display, p2_lives_display],HORIZONTAL_ALIGNMENT_LEFT,320,15,Color("#79d8ff"))
	if mobile_controls or OS.has_feature("mobile"):
		_draw_touch_controls()

func _draw_touch_controls() -> void:
	var controls := [{"x":76.0,"label":"◀"},{"x":205.0,"label":"▶"},{"x":390.0,"label":"ESQ"},{"x":545.0,"label":"−"},{"x":695.0,"label":"+"},{"x":930.0,"label":"SALTO"},{"x":1165.0,"label":"FOGO"}]
	for c in controls:
		var center := Vector2(c.x,650)
		draw_circle(center,49,Color(0.03,0.07,0.11,0.72))
		draw_arc(center,49,0,TAU,40,Color("#d9e4e9"),2)
		draw_string(ThemeDB.fallback_font,center+Vector2(-34,7),c.label,HORIZONTAL_ALIGNMENT_CENTER,68,19,Color.WHITE)

func _draw_end_panel() -> void:
	draw_rect(Rect2(0,0,1280,720),Color(0.015,0.025,0.04,0.82))
	var title := "CAMPANHA CONCLUÍDA!" if level_number == 20 and completed else ("NÍVEL CONCLUÍDO!" if completed else "FIM DE JOGO")
	draw_string(ThemeDB.fallback_font,Vector2(330,300),title,HORIZONTAL_ALIGNMENT_CENTER,620,42,Color("#f2d18b"))
	draw_string(ThemeDB.fallback_font,Vector2(360,356),"PONTUAÇÃO %07d" % score,HORIZONTAL_ALIGNMENT_CENTER,560,22,Color.WHITE)
	draw_string(ThemeDB.fallback_font,Vector2(360,414),"ENTER / R PARA CONTINUAR" if completed else "R PARA TENTAR NOVAMENTE",HORIZONTAL_ALIGNMENT_CENTER,560,19,Color("#c6d7df"))

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	draw_set_transform(center, 0.0, radius)
	draw_circle(Vector2.ZERO,1,color)
	draw_set_transform(Vector2.ZERO)

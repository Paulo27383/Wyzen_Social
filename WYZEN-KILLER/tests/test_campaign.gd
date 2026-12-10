extends SceneTree

const Campaign = preload("res://scripts/campaign_catalog.gd")
const Weapon = preload("res://scripts/weapon_controller.gd")
const Lives = preload("res://scripts/level_lives.gd")
const Wallet = preload("res://scripts/infinite_wallet.gd")
const AmmoCatalog = preload("res://scripts/ammo_catalog.gd")
const ComboCodes = preload("res://scripts/combo_codes.gd")
var failures := 0

func _initialize() -> void:
	_run_tests()

func _check(condition: bool, message: String = "Teste falhou.") -> void:
	if not condition:
		failures += 1
		push_error(message)

func _run_tests() -> void:
	var catalog := Campaign.new()
	_check(catalog.levels.size() == 20, "A campanha deve conter 20 níveis.")
	_check(catalog.section_for(1) == 1)
	_check(catalog.section_for(8) == 2)
	_check(catalog.section_for(15) == 3)
	_check(catalog.is_boss_level(7))
	_check(catalog.is_boss_level(14))
	_check(catalog.is_boss_level(20))
	_check(catalog.get_level(1).name == "Despertar na Cidade")
	_check(catalog.get_level(20).name == "O Último Inimigo")

	var arsenal := Weapon.new()
	_check(arsenal.get_ammo_count() == 20)
	_check(arsenal.all_ammo_unlocked(1).size() == 20)
	arsenal.select_ammo(19)
	_check(arsenal.get_selected_ammo().id == "supreme")
	arsenal.select_ammo(9)
	_check(arsenal.fire(Vector2.ZERO, Vector2.RIGHT).size() == 3)

	var ammo_catalog := AmmoCatalog.new()
	_check(ammo_catalog.unlocked_for_level(1).size() == 20)
	_check(ammo_catalog.unlocked_for_level(20).size() == 20)

	var life_system := Lives.new()
	life_system.start_level()
	_check(life_system.get_lives_display() == "3/3")
	_check(life_system.lose_life())
	_check(life_system.lose_life())
	_check(not life_system.lose_life())
	life_system.start_level()
	_check(life_system.get_lives_display() == "3/3", "As vidas devem reiniciar em cada nível.")

	var money := Wallet.new()
	_check(money.has_enough(999999999))
	_check(money.spend(999999999))
	money.add_coins(500)
	_check(money.get_balance_display() == "∞")

	var combo_system := ComboCodes.new()
	var activated_codes: Array[String] = []
	combo_system.code_activated.connect(func(code_id: String, _display_name: String): activated_codes.append(code_id))
	for code_id in ComboCodes.CODES:
		var sequence: Array = ComboCodes.CODES[code_id]["sequence"]
		for button_name in sequence:
			combo_system.register_input(str(button_name))
		_check(activated_codes.has(str(code_id)), "O código secreto não foi ativado: " + str(code_id))
		activated_codes.clear()

	var multiplayer_script: Script = load("res://scripts/local_multiplayer.gd")
	_check(multiplayer_script != null, "O módulo de multijogador local deve estar disponível.")
	var multiplayer_menu_script: Script = load("res://scripts/multiplayer_menu.gd")
	_check(multiplayer_menu_script != null, "O menu de multijogador deve estar disponível.")

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	_check(main_scene != null, "A cena principal tem de carregar e o script deve estar associado.")
	if failures == 0:
		print("WYZEN KILLER: todos os testes de campanha e módulos passaram.")
	else:
		printerr("WYZEN KILLER: %d teste(s) falharam." % failures)
	quit(1 if failures > 0 else 0)

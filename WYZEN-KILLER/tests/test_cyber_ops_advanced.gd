extends SceneTree

const Advanced = preload("res://scripts/cyber_ops_advanced.gd")
var failures := 0

func _initialize() -> void:
	var module = Advanced.new()
	root.add_child(module)
	var path := "user://wyzen_advanced_test.log"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("ERROR authentication failure from 192.168.1.20\nFailed password from 192.168.1.20\nWARN port scan from 192.168.1.20\nmalware quarantine from 10.0.0.5\n")
	file.close()
	var logs: Dictionary = module.analyze_logs(path)
	_check(logs.get("ok", false), "Painel de logs deve ler um ficheiro.")
	_check(logs.get("counts", {}).get("ERROR", 0) >= 1, "Painel deve contar erros.")
	var login: Dictionary = module.detect_login_attempts(path)
	_check(login.get("ok", false), "Detector de login deve analisar eventos.")
	_check(login.get("failed_events", 0) >= 2, "Detector deve encontrar falhas de autenticação.")
	var correlation: Dictionary = module.correlate_events(path)
	_check(correlation.get("ok", false), "Correlacionador deve processar logs.")
	_check(correlation.get("incident_count", 0) >= 1, "Correlacionador deve gerar incidente.")
	var missing := module.inspect_file_static("user://file-that-does-not-exist.bin")
	_check(not missing.get("ok", true), "Sandbox estática deve rejeitar ficheiro inexistente.")
	var no_auth: Dictionary = module.start_ssh_honeypot(2222, false)
	_check(not no_auth.get("ok", true), "Honeypot não pode iniciar sem autorização.")
	module.stop_ssh_honeypot()
	module.queue_free()
	if failures == 0:
		print("WYZEN CYBER OPS ADVANCED: todos os testes passaram.")
	else:
		printerr("WYZEN CYBER OPS ADVANCED: %d teste(s) falharam." % failures)
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

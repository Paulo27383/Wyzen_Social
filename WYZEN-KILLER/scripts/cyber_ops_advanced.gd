extends Node
class_name WyzenAdvancedSecurity

signal web_scan_completed(result: Dictionary)
signal honeypot_event(event: Dictionary)

var _server := TCPServer.new()
var _honeypot_active := false
var _honeypot_port := 2222
var _honeypot_events: Array[Dictionary] = []
var _web_request: HTTPRequest

func _ready() -> void:
	_web_request = HTTPRequest.new()
	_web_request.timeout = 12.0
	_web_request.max_redirects = 0
	add_child(_web_request)
	_web_request.request_completed.connect(_on_web_completed)

func analyze_logs(path: String) -> Dictionary:
	var content := _read_text(path)
	if not content.ok: return content
	var lines: PackedStringArray = content.text.split("\n", false)
	var counts := {"ERROR": 0, "WARN": 0, "INFO": 0, "OTHER": 0}
	var samples: Array[String] = []
	for line in lines:
		var upper: String = line.to_upper()
		if "ERROR" in upper or "FAILED" in upper or "FATAL" in upper:
			counts.ERROR += 1
			if samples.size() < 20: samples.append(line.substr(0, 240))
		elif "WARN" in upper:
			counts.WARN += 1
		elif "INFO" in upper:
			counts.INFO += 1
		else:
			counts.OTHER += 1
	return {"ok": true, "module": "LOG_ALERT_DASHBOARD", "file": path.get_file(), "total_lines": lines.size(), "counts": counts, "error_samples": samples, "note": "Parser local de texto; formatos específicos podem exigir adaptação."}

func detect_login_attempts(path: String) -> Dictionary:
	var content := _read_text(path)
	if not content.ok: return content
	var patterns := ["failed password", "authentication failure", "login failed", "invalid user", "failed login", "unauthorized", "authentication failed"]
	var ip_regex := RegEx.new()
	ip_regex.compile("(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)")
	var by_ip: Dictionary = {}
	var matched := 0
	for line in content.text.split("\n", false):
		var lower: String = line.to_lower()
		var is_failure := false
		for pattern in patterns:
			if pattern in lower:
				is_failure = true
				break
		if not is_failure: continue
		matched += 1
		var found := ip_regex.search(line)
		var ip := found.get_string() if found != null else "IP_NAO_IDENTIFICADO"
		by_ip[ip] = int(by_ip.get(ip, 0)) + 1
	var suspicious: Array[Dictionary] = []
	for ip in by_ip:
		if int(by_ip[ip]) >= 5:
			suspicious.append({"source": ip, "failed_attempts": by_ip[ip], "severity": "HIGH"})
	return {"ok": true, "module": "LOGIN_ATTEMPT_DETECTOR", "failed_events": matched, "sources": by_ip, "repeated_sources": suspicious, "threshold": 5, "note": "Deteção baseada nos padrões de texto do log; não monitoriza contas em tempo real."}

func correlate_events(path: String) -> Dictionary:
	var content := _read_text(path)
	if not content.ok: return content
	var ip_regex := RegEx.new()
	ip_regex.compile("(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)")
	var events: Dictionary = {}
	for line in content.text.split("\n", false):
		var lower: String = line.to_lower()
		var tags: Array[String] = []
		if "failed password" in lower or "authentication failure" in lower or "login failed" in lower: tags.append("AUTH_FAILURE")
		if "port scan" in lower or "connection refused" in lower or "syn" in lower: tags.append("NETWORK_ACTIVITY")
		if "malware" in lower or "quarantine" in lower or "virus" in lower: tags.append("MALWARE_ALERT")
		if "privilege escalation" in lower or "sudo" in lower or "admin" in lower: tags.append("PRIVILEGE_ACTIVITY")
		if tags.is_empty(): continue
		var found := ip_regex.search(line)
		var key := found.get_string() if found != null else "HOST_SEM_IP"
		if not events.has(key): events[key] = {"source": key, "signals": [], "event_count": 0}
		events[key].event_count += 1
		for tag in tags:
			if not tag in events[key].signals: events[key].signals.append(tag)
	var incidents: Array[Dictionary] = []
	for key in events:
		var item: Dictionary = events[key]
		if item.signals.size() >= 2 or item.event_count >= 10:
			item["severity"] = "HIGH" if item.signals.size() >= 3 else "MEDIUM"
			incidents.append(item)
	return {"ok": true, "module": "SECURITY_EVENT_CORRELATOR", "incident_count": incidents.size(), "incidents": incidents, "note": "Correlação heurística por origem; não substitui SIEM nem normalização temporal."}

func inspect_file_static(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {"ok": false, "error": "Ficheiro não encontrado."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {"ok": false, "error": "Não foi possível ler o ficheiro."}
	var size := file.get_length()
	if size > 64 * 1024 * 1024:
		file.close()
		return {"ok": false, "error": "Limite de análise estática: 64 MB."}
	var bytes := file.get_buffer(size)
	file.close()
	var sha := FileAccess.get_sha256(path)
	var ext := path.get_extension().to_lower()
	var entropy := _entropy(bytes)
	var indicators: Array[String] = []
	if ext in ["exe", "dll", "scr", "com", "msi", "apk", "dex", "jar", "sh", "bat", "ps1"]: indicators.append("Tipo de ficheiro executável ou instalável.")
	if bytes.size() >= 2 and bytes[0] == 0x4d and bytes[1] == 0x5a: indicators.append("Cabeçalho MZ/PE detetado.")
	if bytes.size() >= 4 and bytes[0] == 0x7f and bytes[1] == 0x45 and bytes[2] == 0x4c and bytes[3] == 0x46: indicators.append("Cabeçalho ELF detetado.")
	if entropy >= 7.2: indicators.append("Entropia elevada; pode indicar compressão ou ofuscação.")
	var printable := _extract_strings(bytes, 200)
	for token in ["powershell -enc", "cmd.exe /c", "mimikatz", "credential dump", "rundll32", "regsvr32", "base64"]: 
		if token in printable.to_lower(): indicators.append("Indicador textual: " + token)
	return {"ok": true, "module": "MALWARE_STATIC_SANDBOX", "file": path.get_file(), "size_bytes": size, "sha256": sha, "entropy": snapped(entropy, 0.01), "indicators": indicators, "classification": "REVIEW_REQUIRED" if not indicators.is_empty() else "NO_STATIC_INDICATORS", "execution_performed": false, "note": "Análise estática apenas. O ficheiro nunca é executado; isto não é uma sandbox dinâmica nem prova ausência de malware."}

func request_web_security_review(url: String) -> void:
	var value := url.strip_edges()
	if not value.begins_with("https://") or "@" in value or " " in value:
		web_scan_completed.emit({"ok": false, "error": "Indica um URL HTTPS válido. O scanner não segue redirecionamentos."})
		return
	if _web_request.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		web_scan_completed.emit({"ok": false, "error": "Já existe uma análise Web em curso."})
		return
	var err := _web_request.request(value, PackedStringArray(["User-Agent: WYZEN-CYBER-OPS/1.0", "Cache-Control: no-cache"]), HTTPClient.METHOD_GET)
	if err != OK: web_scan_completed.emit({"ok": false, "error": "Não foi possível iniciar o pedido HTTPS: " + str(err)})

func _on_web_completed(result: int, code: int, headers: PackedStringArray, _body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		web_scan_completed.emit({"ok": false, "error": "Falha de rede ou TLS: " + str(result)})
		return
	var header_text := "\n".join(headers).to_lower()
	var checks := {
		"strict_transport_security": "strict-transport-security:" in header_text,
		"content_security_policy": "content-security-policy:" in header_text,
		"x_content_type_options": "x-content-type-options:" in header_text,
		"x_frame_options_or_frame_ancestors": "x-frame-options:" in header_text or "frame-ancestors" in header_text,
		"referrer_policy": "referrer-policy:" in header_text,
		"permissions_policy": "permissions-policy:" in header_text
	}
	var missing: Array[String] = []
	for key in checks:
		if not checks[key]: missing.append(key)
	web_scan_completed.emit({"ok": true, "module": "WEB_SECURITY_HEADER_REVIEW", "http_status": code, "checks": checks, "missing_headers": missing, "redirects_followed": false, "note": "Verificação passiva de cabeçalhos HTTPS; não testa injeção, autenticação, APIs ou vulnerabilidades exploráveis. Apenas sistemas autorizados."})

func start_ssh_honeypot(port: int, authorized: bool) -> Dictionary:
	if not authorized: return {"ok": false, "error": "Confirma autorização e controlo da rede antes de abrir o listener."}
	if port < 1024 or port > 65535: return {"ok": false, "error": "Escolhe uma porta entre 1024 e 65535."}
	if _honeypot_active: return {"ok": false, "error": "Honeypot já está ativo."}
	var err := _server.listen(port, "0.0.0.0")
	if err != OK: return {"ok": false, "error": "Não foi possível abrir a porta: " + str(err)}
	_honeypot_active = true
	_honeypot_port = port
	return {"ok": true, "module": "SSH_HONEYPOT", "status": "LISTENING", "port": port, "bind": "0.0.0.0", "credential_capture": false, "note": "Banner SSH de decoy; regista apenas origem/horário e fecha a sessão sem autenticar nem guardar palavras-passe. Exposto na rede local."}

func stop_ssh_honeypot() -> Dictionary:
	if _honeypot_active: _server.stop()
	_honeypot_active = false
	return {"ok": true, "module": "SSH_HONEYPOT", "status": "STOPPED", "events": _honeypot_events.duplicate(true)}

func get_honeypot_events() -> Dictionary:
	return {"ok": true, "module": "SSH_HONEYPOT_EVENTS", "active": _honeypot_active, "port": _honeypot_port, "events": _honeypot_events.duplicate(true)}

func _process(_delta: float) -> void:
	if not _honeypot_active: return
	while _server.is_connection_available():
		var peer := _server.take_connection()
		if peer == null: continue
		var event := {"source": peer.get_connected_host(), "timestamp": Time.get_datetime_string_from_system(true), "port": _honeypot_port, "event": "SSH_CONNECTION_ATTEMPT"}
		_honeypot_events.append(event)
		if _honeypot_events.size() > 500: _honeypot_events.pop_front()
		peer.put_data("SSH-2.0-WYZEN-Defensive-Decoy\r\n".to_utf8_buffer())
		peer.disconnect_from_host()
		honeypot_event.emit(event)

func _read_text(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {"ok": false, "error": "Ficheiro não encontrado."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {"ok": false, "error": "Não foi possível abrir o ficheiro."}
	if file.get_length() > 8 * 1024 * 1024:
		file.close()
		return {"ok": false, "error": "Limite de leitura de logs: 8 MB."}
	var text := file.get_as_text()
	file.close()
	return {"ok": true, "text": text}

func _entropy(bytes: PackedByteArray) -> float:
	if bytes.is_empty(): return 0.0
	var counts := PackedInt32Array()
	counts.resize(256)
	for byte in bytes: counts[byte] += 1
	var value := 0.0
	for count in counts:
		if count > 0:
			var p := float(count) / float(bytes.size())
			value -= p * log(p) / log(2.0)
	return value

func _extract_strings(bytes: PackedByteArray, limit: int) -> String:
	var result := ""
	var current := ""
	for byte in bytes:
		if byte >= 32 and byte <= 126:
			current += String.chr(byte)
		else:
			if current.length() >= 5: result += current + "\n"
			current = ""
		if result.length() >= limit * 100: break
	if current.length() >= 5: result += current
	return result.substr(0, limit * 100)

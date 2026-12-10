extends RefCounted
class_name WyzenCyberOpsEngine
const SAFE_PORTS := [22, 53, 80, 443, 445, 3389, 5900, 8080, 8443]
const REPORT_DIR := "user://cyber_ops/reports"
func analyze_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {"ok": false, "error": "Ficheiro não encontrado."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {"ok": false, "error": "Não foi possível abrir o ficheiro."}
	var size := file.get_length()
	file.close()
	return {"ok": true, "operation": "file_integrity", "path": path.get_file(), "size_bytes": size, "sha256": FileAccess.get_sha256(path), "timestamp": Time.get_datetime_string_from_system(true)}
func analyze_url(value: String) -> Dictionary:
	var url := value.strip_edges()
	if url.is_empty(): return {"ok": false, "error": "Introduz um endereço."}
	var findings: Array[String] = []
	var lower := url.to_lower()
	if not (lower.begins_with("https://") or lower.begins_with("http://")): findings.append("Esquema ausente ou não reconhecido.")
	if lower.begins_with("http://"): findings.append("Ligação sem HTTPS: o tráfego pode não estar protegido.")
	if "@" in url: findings.append("Carácter @ pode ocultar o destino real em URLs.")
	if "xn--" in lower: findings.append("Domínio internacionalizado (Punycode): verificar caracteres semelhantes.")
	var ip_regex := RegEx.new()
	ip_regex.compile("https?://[0-9]{1,3}(\\.[0-9]{1,3}){3}")
	if ip_regex.search(lower) != null: findings.append("Destino indicado por endereço IP em vez de nome de domínio.")
	for token in ["login-verify", "account-suspended", "urgent", "password-reset", "wallet-connect", "free-gift"]:
		if token in lower: findings.append("Texto potencialmente enganador no endereço: " + token)
	var severity := "LOW" if findings.is_empty() else ("HIGH" if findings.size() >= 3 else "MEDIUM")
	return {"ok": true, "operation": "url_heuristic_review", "url": url, "severity": severity, "findings": findings, "note": "Análise heurística local; não confirma reputação, conteúdo ou segurança do site.", "timestamp": Time.get_datetime_string_from_system(true)}
func scan_private_host(host: String, authorized: bool) -> Dictionary:
	var target := host.strip_edges()
	if not authorized: return {"ok": false, "error": "Confirma a autorização para analisar este ativo."}
	if not _is_private_ipv4(target): return {"ok": false, "error": "Apenas IPv4 privado (10/8, 172.16/12 ou 192.168/16) é permitido nesta versão."}
	var results: Array[Dictionary] = []
	for port in SAFE_PORTS:
		var peer := StreamPeerTCP.new()
		var err := peer.connect_to_host(target, port)
		if err == OK:
			var start := Time.get_ticks_msec()
			while peer.get_status() == StreamPeerTCP.STATUS_CONNECTING and Time.get_ticks_msec() - start < 700:
				peer.poll()
				OS.delay_msec(10)
			peer.poll()
			results.append({"port": port, "state": "open" if peer.get_status() == StreamPeerTCP.STATUS_CONNECTED else "closed_or_filtered"})
			peer.disconnect_from_host()
		else:
			results.append({"port": port, "state": "closed_or_filtered"})
	return {"ok": true, "operation": "authorized_private_tcp_check", "target": target, "ports": results, "scope": "RFC1918 private IPv4 only", "timestamp": Time.get_datetime_string_from_system(true)}
func save_report(data: Dictionary) -> Dictionary:
	var dir := DirAccess.open("user://")
	if dir == null: return {"ok": false, "error": "Armazenamento local indisponível."}
	dir.make_dir_recursive("cyber_ops/reports")
	var path := REPORT_DIR + "/report_" + str(Time.get_unix_time_from_system()) + ".json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return {"ok": false, "error": "Não foi possível guardar o relatório."}
	file.store_string(JSON.stringify(data, "\\t"))
	file.close()
	return {"ok": true, "path": path}
func _is_private_ipv4(host: String) -> bool:
	var parts := host.split(".")
	if parts.size() != 4: return false
	var octets: Array[int] = []
	for part in parts:
		if not part.is_valid_int(): return false
		var n := int(part)
		if n < 0 or n > 255: return false
		octets.append(n)
	return octets[0] == 10 or (octets[0] == 192 and octets[1] == 168) or (octets[0] == 172 and octets[1] >= 16 and octets[1] <= 31)

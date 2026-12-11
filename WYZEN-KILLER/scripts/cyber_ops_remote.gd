extends Node
class_name WyzenCyberOpsRemote

signal completed(result: Dictionary)

var http: HTTPRequest
var _token := ""
var _busy := false

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 12.0
	http.max_redirects = 0
	add_child(http)
	http.request_completed.connect(_on_request_completed)

func request_inventory(endpoint: String, bearer_token: String, ca_pem: String) -> void:
	_request(endpoint, bearer_token, ca_pem, "/v1/inventory", "{}", HTTPClient.METHOD_POST)

func request_mobile_inventory(endpoint: String, bearer_token: String, certificate_pem: String) -> void:
	_request(endpoint, bearer_token, certificate_pem, "/v1/mobile/inventory", "", HTTPClient.METHOD_GET)

func request_file_hash(endpoint: String, bearer_token: String, ca_pem: String, file_path: String) -> void:
	if file_path.strip_edges().is_empty():
		completed.emit({"ok": false, "error": "Indica o caminho do ficheiro dentro da pasta autorizada no computador."})
		return
	_request(endpoint, bearer_token, ca_pem, "/v1/file-hash", JSON.stringify({"path": file_path.strip_edges()}), HTTPClient.METHOD_POST)

func _request(endpoint: String, bearer_token: String, ca_pem: String, route: String, payload: String, method: int) -> void:
	if _busy:
		completed.emit({"ok": false, "error": "Já existe um pedido remoto em curso."})
		return
	var base := endpoint.strip_edges().trim_suffix("/")
	if not _is_allowed_endpoint(base):
		completed.emit({"ok": false, "error": "Usa HTTPS num endereço IPv4 privado, IP Tailscale (100.64/10) ou nome .ts.net."})
		return
	if bearer_token.strip_edges().length() < 32:
		completed.emit({"ok": false, "error": "O token tem de possuir pelo menos 32 caracteres."})
		return
	var ca := X509Certificate.new()
	var cert_error := ca.load_from_string(ca_pem.strip_edges())
	if cert_error != OK:
		completed.emit({"ok": false, "error": "Certificado CA inválido. Cola o certificado público PEM correto."})
		return
	_token = bearer_token.strip_edges()
	http.set_tls_options(TLSOptions.client(ca))
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + _token,
		"Cache-Control: no-store"
	])
	_busy = true
	var err := http.request(base + route, headers, method, payload)
	if err != OK:
		_busy = false
		_token = ""
		completed.emit({"ok": false, "error": "Não foi possível iniciar a ligação HTTPS: " + str(err)})

func clear_session() -> void:
	_token = ""
	if http != null and _busy:
		http.cancel_request()
	_busy = false

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_busy = false
	_token = ""
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if result != HTTPRequest.RESULT_SUCCESS:
		completed.emit({"ok": false, "error": "Falha de rede/TLS (" + str(result) + "). Verifica VPN, certificado e endereço."})
		return
	if typeof(parsed) != TYPE_DICTIONARY:
		completed.emit({"ok": false, "error": "Resposta remota inválida."})
		return
	if response_code != 200:
		completed.emit({"ok": false, "error": str(parsed.get("error", "HTTP " + str(response_code)))})
		return
	completed.emit(parsed)

func _is_allowed_endpoint(value: String) -> bool:
	if not value.begins_with("https://") or "@" in value or " " in value:
		return false
	var authority := value.trim_prefix("https://")
	if authority.contains("/") or authority.contains("?") or authority.contains("#") or authority.is_empty():
		return false
	if authority.contains(":"):
		var host_port := authority.split(":")
		if host_port.size() != 2 or not host_port[1].is_valid_int() or int(host_port[1]) < 1 or int(host_port[1]) > 65535:
			return false
		authority = host_port[0]
	authority = authority.to_lower()
	if authority.ends_with(".ts.net"):
		return true
	var parts := authority.split(".")
	if parts.size() != 4:
		return false
	var octets: Array[int] = []
	for part in parts:
		if not part.is_valid_int():
			return false
		var n := int(part)
		if n < 0 or n > 255:
			return false
		octets.append(n)
	return octets[0] == 10 or (octets[0] == 192 and octets[1] == 168) or (octets[0] == 172 and octets[1] >= 16 and octets[1] <= 31) or (octets[0] == 100 and octets[1] >= 64 and octets[1] <= 127)

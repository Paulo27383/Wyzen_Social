extends Node
## One-host/one-guest local multiplayer transport.
## ENet works over a shared Wi-Fi/LAN network. Android Bluetooth requires
## a separate native transport plugin and is intentionally not emulated.

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal invite_ready(invite_text: String)
signal guest_input_received(input_state: Dictionary)
signal host_snapshot_received(snapshot: Dictionary)

const DEFAULT_PORT := 24567
const MAX_REMOTE_PLAYERS := 1
const PROTOCOL_VERSION := 1

var peer: ENetMultiplayerPeer
var is_host := false
var invite_code := ""
var host_address := ""
var connection_status := "offline"
var connected := false
var transport_connected := false
var authenticated_peer_id := 0

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func create_wifi_room(port: int = DEFAULT_PORT) -> Error:
	disconnect_session()
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_server(port, MAX_REMOTE_PLAYERS)
	if result != OK:
		peer = null
		_set_status("Não foi possível criar a sala Wi-Fi (%s)." % error_string(result))
		return result
	multiplayer.multiplayer_peer = peer
	is_host = true
	connected = false
	invite_code = _make_invite_code()
	host_address = _get_lan_ipv4()
	var invite := "WYZENKILLER://join?v=%d&host=%s&port=%d&code=%s" % [PROTOCOL_VERSION, host_address, port, invite_code]
	invite_ready.emit(invite)
	_set_status("Sala criada. Partilha o convite com o segundo telefone.")
	return OK

func join_wifi_room(address: String, port: int = DEFAULT_PORT, code: String = "") -> Error:
	disconnect_session()
	var clean_address := address.strip_edges()
	if clean_address.is_empty() or not clean_address.is_valid_ip_address():
		_set_status("Introduz um endereço IPv4 válido da mesma rede Wi-Fi.")
		return ERR_INVALID_PARAMETER
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_client(clean_address, port)
	if result != OK:
		peer = null
		_set_status("Não foi possível iniciar a ligação (%s)." % error_string(result))
		return result
	multiplayer.multiplayer_peer = peer
	is_host = false
	host_address = clean_address
	invite_code = code.strip_edges().to_upper()
	_set_status("A ligar ao anfitrião...")
	return OK

func join_from_invite(invite_text: String) -> Error:
	var parsed := invite_text.strip_edges()
	if not parsed.begins_with("WYZENKILLER://join?"):
		_set_status("Convite WYZEN KILLER inválido.")
		return ERR_INVALID_DATA
	var values: Dictionary = {}
	for part in parsed.get_slice("?", 1).split("&"):
		var pair := part.split("=", true, 1)
		if pair.size() == 2:
			values[pair[0]] = pair[1].uri_decode()
	if int(values.get("v", 0)) != PROTOCOL_VERSION:
		_set_status("Versão do convite incompatível.")
		return ERR_INVALID_DATA
	return join_wifi_room(str(values.get("host", "")), int(values.get("port", DEFAULT_PORT)), str(values.get("code", "")))

func send_guest_input(input_state: Dictionary) -> void:
	if connected and not is_host:
		rpc_id(1, "_rpc_guest_input", input_state)

func send_host_snapshot(snapshot: Dictionary) -> void:
	if connected and is_host:
		rpc("_rpc_host_snapshot", snapshot)

@rpc("any_peer", "call_remote", "unreliable")
func _rpc_guest_input(input_state: Dictionary) -> void:
	if not is_host or not connected:
		return
	if multiplayer.get_remote_sender_id() == authenticated_peer_id:
		guest_input_received.emit(input_state)

@rpc("any_peer", "call_remote", "reliable")
func _rpc_authenticate(code: String) -> void:
	if not is_host:
		return
	var sender := multiplayer.get_remote_sender_id()
	var connected_peers := multiplayer.get_peers()
	var accepted := sender != 0 and not connected_peers.is_empty() and sender == connected_peers[0] and code.strip_edges().to_upper() == invite_code
	if accepted:
		authenticated_peer_id = sender
		connected = true
		_set_status("Segundo telefone autenticado. Jogadores: 2.")
		rpc_id(sender, "_rpc_auth_result", true, "Ligação autorizada.")
		peer_joined.emit(sender)
	else:
		rpc_id(sender, "_rpc_auth_result", false, "Código da sala incorreto.")
		if peer != null:
			peer.disconnect_peer(sender)

@rpc("authority", "call_remote", "reliable")
func _rpc_auth_result(accepted: bool, message: String) -> void:
	if is_host:
		return
	connected = accepted
	_set_status(message)
	if not accepted and peer != null:
		disconnect_session()

@rpc("authority", "call_remote", "unreliable")
func _rpc_host_snapshot(snapshot: Dictionary) -> void:
	if not is_host:
		host_snapshot_received.emit(snapshot)

func disconnect_session() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	peer = null
	is_host = false
	connected = false
	transport_connected = false
	authenticated_peer_id = 0
	invite_code = ""
	host_address = ""
	_set_status("Desconectado.")

func get_local_ipv4_addresses() -> PackedStringArray:
	var found := PackedStringArray()
	for address in IP.get_local_addresses():
		if address.contains(".") and address.is_valid_ip_address() and not address.begins_with("127.") and not address.begins_with("169.254."):
			found.append(address)
	return found

func _get_lan_ipv4() -> String:
	var addresses := get_local_ipv4_addresses()
	return addresses[0] if not addresses.is_empty() else ""

func _make_invite_code() -> String:
	var chars := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var result := ""
	for i in range(6):
		result += chars[randi() % chars.length()]
	return result

func _set_status(message: String) -> void:
	connection_status = message
	status_changed.emit(message)

func _on_peer_connected(_id: int) -> void:
	_set_status("Telefone ligado. A validar o código da sala...")

func _on_peer_disconnected(id: int) -> void:
	connected = false
	authenticated_peer_id = 0
	peer_left.emit(id)
	_set_status("O outro telefone saiu da partida.")

func _on_connected() -> void:
	transport_connected = true
	_set_status("Wi-Fi ligado. A validar o código da sala...")
	rpc_id(1, "_rpc_authenticate", invite_code)

func _on_connection_failed() -> void:
	disconnect_session()
	_set_status("Falha na ligação. Confirma se ambos estão na mesma rede Wi-Fi.")

func _on_server_disconnected() -> void:
	disconnect_session()
	_set_status("A sala foi encerrada pelo anfitrião.")

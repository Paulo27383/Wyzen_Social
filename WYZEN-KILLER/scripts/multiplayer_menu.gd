extends CanvasLayer
## Lightweight in-game room panel. QR camera/generator and Bluetooth controls
## remain disabled until compatible Android plugins are bundled.

var manager: Node
var panel: PanelContainer
var status_label: Label
var invite_label: Label
var address_input: LineEdit
var invite_input: LineEdit
var room_code_input: LineEdit
var open_button: Button

func configure(multiplayer_manager: Node) -> void:
	manager = multiplayer_manager

func _ready() -> void:
	layer = 20
	_build_ui()
	visible = false
	if manager != null:
		manager.status_changed.connect(_on_status_changed)
		manager.invite_ready.connect(_on_invite_ready)

func open_menu() -> void:
	visible = true

func close_menu() -> void:
	visible = false

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	panel = PanelContainer.new()
	panel.position = Vector2(140, 24)
	panel.size = Vector2(1000, 670)
	root.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)
	var title := Label.new()
	title.text = "JOGAR CONECTADOS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	layout.add_child(title)
	var intro := Label.new()
	intro.text = "Dois telefones • mesma rede Wi-Fi • sem Internet"
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(intro)
	var host_button := Button.new()
	host_button.text = "CRIAR PARTIDA (ANFITRIÃO)"
	host_button.custom_minimum_size.y = 54
	host_button.pressed.connect(_create_room)
	layout.add_child(host_button)
	var address_title := Label.new()
	address_title.text = "Endereço IPv4 e código da sala do anfitrião:"
	layout.add_child(address_title)
	address_input = LineEdit.new()
	address_input.placeholder_text = "Ex.: 192.168.1.10"
	address_input.custom_minimum_size.y = 48
	layout.add_child(address_input)
	room_code_input = LineEdit.new()
	room_code_input.placeholder_text = "Código da sala (6 caracteres)"
	room_code_input.custom_minimum_size.y = 46
	layout.add_child(room_code_input)
	var join_button := Button.new()
	join_button.text = "ENTRAR NA PARTIDA"
	join_button.custom_minimum_size.y = 54
	join_button.pressed.connect(_join_room)
	layout.add_child(join_button)
	status_label = Label.new()
	status_label.text = "Estado: desligado"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(status_label)
	invite_label = Label.new()
	invite_label.text = "O convite aparecerá aqui depois de criares a sala."
	invite_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(invite_label)
	invite_input = LineEdit.new()
	invite_input.placeholder_text = "Cola aqui um convite WYZENKILLER://..."
	layout.add_child(invite_input)
	var row := HBoxContainer.new()
	layout.add_child(row)
	var copy_button := Button.new()
	copy_button.text = "COPIAR CONVITE"
	copy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_button.pressed.connect(_copy_invite)
	row.add_child(copy_button)
	var use_invite_button := Button.new()
	use_invite_button.text = "USAR CONVITE"
	use_invite_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	use_invite_button.pressed.connect(_use_invite)
	row.add_child(use_invite_button)
	var disconnect_button := Button.new()
	disconnect_button.text = "DESLIGAR DA PARTIDA"
	disconnect_button.custom_minimum_size.y = 42
	disconnect_button.pressed.connect(_disconnect_room)
	layout.add_child(disconnect_button)
	var close_button := Button.new()
	close_button.text = "FECHAR"
	close_button.custom_minimum_size.y = 46
	close_button.pressed.connect(close_menu)
	layout.add_child(close_button)
	var note := Label.new()
	note.text = "QR Code e Bluetooth ainda precisam de plugins Android. Usa o convite completo ou IPv4 + código de 6 caracteres."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#e4bd75"))
	layout.add_child(note)

func _create_room() -> void:
	if manager == null:
		return
	var result: Error = manager.create_wifi_room()
	if result == OK:
		var addresses: PackedStringArray = manager.get_local_ipv4_addresses()
		if not addresses.is_empty():
			invite_label.text = "ENDEREÇO: %s  |  PORTA: %d\nCONVITE: %s" % [manager.host_address, 24567, manager.invite_code]
		else:
			invite_label.text = "Sala criada, mas não foi possível identificar o IPv4. Confirma a rede Wi-Fi."

func _join_room() -> void:
	if manager == null:
		return
	manager.join_wifi_room(address_input.text, 24567, room_code_input.text)

func _copy_invite() -> void:
	if manager == null:
		return
	var text_to_copy := "WYZENKILLER://join?v=%d&host=%s&port=%d&code=%s" % [1, manager.host_address, 24567, manager.invite_code]
	if not manager.host_address.is_empty():
		DisplayServer.clipboard_set(text_to_copy)
		status_label.text = "Convite copiado. Envia-o ao outro jogador."

func _disconnect_room() -> void:
	if manager != null:
		manager.disconnect_session()

func _use_invite() -> void:
	if manager == null:
		return
	manager.join_from_invite(invite_input.text)

func _on_status_changed(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = "Estado: " + message

func _on_invite_ready(invite_text: String) -> void:
	if is_instance_valid(invite_label):
		invite_label.text = "CONVITE PARA PARTILHAR:\n" + invite_text

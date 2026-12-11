extends Control
const EngineScript = preload("res://scripts/cyber_ops_engine.gd")
var engine = EngineScript.new()
var output: RichTextLabel
var target_input: LineEdit
var url_input: LineEdit
var authorization: CheckBox
var last_result: Dictionary = {}
const RemoteScript = preload("res://scripts/cyber_ops_remote.gd")
var remote = RemoteScript.new()
var remote_endpoint: LineEdit
var remote_token: LineEdit
var remote_ca: TextEdit
var remote_file_path: LineEdit
var mobile_endpoint: LineEdit
var mobile_token: LineEdit
var mobile_certificate: TextEdit
func _ready() -> void:
	add_child(remote)
	remote.completed.connect(_on_remote_completed)
	_build_interface()
func _build_interface() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111d")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	root.offset_left = 22
	root.offset_right = -22
	root.offset_top = 18
	root.offset_bottom = -18
	add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "WYZEN CYBER OPS / ENTERPRISE"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#e8bd68"))
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var back := Button.new()
	back.text = "VOLTAR AO NEXUS"
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)
	var subtitle := Label.new()
	subtitle.text = "CENTRO DE OPERAÇÕES • EXECUÇÃO LOCAL • EVIDÊNCIAS VERIFICÁVEIS"
	subtitle.add_theme_color_override("font_color", Color("#9cb3c6"))
	root.add_child(subtitle)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 1
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	var file_card := _card(grid, "01  INTEGRIDADE DE FICHEIROS", "Seleciona um ficheiro para calcular SHA-256 e tamanho.")
	var file_button := Button.new()
	file_button.text = "ANALISAR FICHEIRO"
	file_button.pressed.connect(_choose_file)
	file_card.add_child(file_button)
	var url_card := _card(grid, "02  URL INTELLIGENCE", "Inspeção heurística local; não visita o endereço.")
	url_input = LineEdit.new()
	url_input.placeholder_text = "https://exemplo.com/..."
	url_card.add_child(url_input)
	var url_button := Button.new()
	url_button.text = "ANALISAR ENDEREÇO"
	url_button.pressed.connect(_analyze_url)
	url_card.add_child(url_button)
	var net_card := _card(grid, "03  PRIVATE NETWORK CHECK", "Verifica portas TCP selecionadas num IPv4 privado.")
	target_input = LineEdit.new()
	target_input.placeholder_text = "Ex.: 192.168.1.1"
	net_card.add_child(target_input)
	authorization = CheckBox.new()
	authorization.text = "Tenho autorização para analisar este dispositivo/rede."
	net_card.add_child(authorization)
	var scan_button := Button.new()
	scan_button.text = "VERIFICAR PORTAS AUTORIZADAS"
	scan_button.pressed.connect(_scan_host)
	net_card.add_child(scan_button)
	var remote_card := _card(grid, "04  ACESSO REMOTO AUTORIZADO", "Inventário remoto somente de leitura. Exige VPN/rede privada, token e CA confiável. O token fica apenas na memória desta sessão.")
	remote_endpoint = LineEdit.new()
	remote_endpoint.placeholder_text = "https://192.168.1.20:8765 ou https://pc.tailnet.ts.net"
	remote_card.add_child(remote_endpoint)
	remote_token = LineEdit.new()
	remote_token.placeholder_text = "Token secreto (mínimo 32 caracteres)"
	remote_token.secret = true
	remote_card.add_child(remote_token)
	remote_ca = TextEdit.new()
	remote_ca.custom_minimum_size.y = 90
	remote_ca.placeholder_text = "Cola aqui o certificado CA público em formato PEM (BEGIN CERTIFICATE...)"
	remote_card.add_child(remote_ca)
	var remote_button := Button.new()
	remote_button.text = "LIGAR E LER INVENTÁRIO"
	remote_button.pressed.connect(_request_remote_inventory)
	remote_card.add_child(remote_button)
	remote_file_path = LineEdit.new()
	remote_file_path.placeholder_text = "Caminho no PC dentro de WyzenCyberEvidence"
	remote_card.add_child(remote_file_path)
	var hash_remote_button := Button.new()
	hash_remote_button.text = "CALCULAR SHA-256 NO PC"
	hash_remote_button.pressed.connect(_request_remote_file_hash)
	remote_card.add_child(hash_remote_button)
	var clear_remote_button := Button.new()
	clear_remote_button.text = "DESLIGAR / LIMPAR SESSÃO"
	clear_remote_button.pressed.connect(_clear_remote_session)
	remote_card.add_child(clear_remote_button)
	var mobile_card := _card(grid, "05  ANDROID ↔ ANDROID", "Consulta autorizada e somente de leitura de outro telemóvel com WYZEN MOBILE AGENT ativo na mesma rede privada ou VPN.")
	mobile_endpoint = LineEdit.new()
	mobile_endpoint.placeholder_text = "https://IP-PRIVADO-DO-OUTRO-TELEMOVEL:8766"
	mobile_card.add_child(mobile_endpoint)
	mobile_token = LineEdit.new()
	mobile_token.secret = true
	mobile_token.placeholder_text = "Token do telemóvel de destino"
	mobile_card.add_child(mobile_token)
	mobile_certificate = TextEdit.new()
	mobile_certificate.custom_minimum_size.y = 90
	mobile_certificate.placeholder_text = "Certificado público copiado do WYZEN MOBILE AGENT"
	mobile_card.add_child(mobile_certificate)
	var mobile_button := Button.new()
	mobile_button.text = "CONSULTAR OUTRO TELEMÓVEL"
	mobile_button.pressed.connect(_request_mobile_inventory)
	mobile_card.add_child(mobile_button)
	var recovery_card := _card(grid, "06  WYZEN DEVICE RECOVERY", "Diagnóstico guiado e recuperação oficial para dispositivos Android e iPhone. Não contorna PIN, FRP ou bloqueios antirroubo.")
	var recovery_platform := OptionButton.new()
	recovery_platform.add_item("Android")
	recovery_platform.add_item("iPhone / iOS")
	recovery_card.add_child(recovery_platform)
	var recovery_brand := LineEdit.new()
	recovery_brand.placeholder_text = "Marca e modelo (ex.: itel A667L)"
	recovery_card.add_child(recovery_brand)
	var recovery_issue := OptionButton.new()
	for issue in ["PIN / padrão / senha esquecida", "Conta Google / Apple", "Bloqueio após reposição (FRP / Activation Lock)", "Ecrã danificado / não responde", "Telemóvel não inicia", "Preparar reposição de fábrica"]:
		recovery_issue.add_item(issue)
	recovery_card.add_child(recovery_issue)
	var recovery_owner := CheckBox.new()
	recovery_owner.text = "Confirmo que sou o proprietário ou técnico autorizado."
	recovery_card.add_child(recovery_owner)
	var recovery_button := Button.new()
	recovery_button.text = "GERAR PLANO DE RECUPERAÇÃO"
	recovery_button.pressed.connect(func(): _build_recovery_plan(recovery_platform, recovery_brand, recovery_issue, recovery_owner))
	recovery_card.add_child(recovery_button)
	var report_card := _card(grid, "07  EVIDÊNCIAS E RELATÓRIOS", "Guarda o resultado da última operação em JSON no armazenamento da aplicação.")
	var report_button := Button.new()
	report_button.text = "GUARDAR RELATÓRIO"
	report_button.pressed.connect(_save_report)
	report_card.add_child(report_button)
	var privacy := Label.new()
	privacy.text = "Sem exploração, força bruta ou acesso a terceiros. Resultados limitados ao que o dispositivo consegue observar."
	privacy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	privacy.add_theme_color_override("font_color", Color("#9cb3c6"))
	report_card.add_child(privacy)
	var output_title := Label.new()
	output_title.text = "CONSOLE DE RESULTADOS"
	output_title.add_theme_color_override("font_color", Color("#e8bd68"))
	root.add_child(output_title)
	output = RichTextLabel.new()
	output.bbcode_enabled = true
	output.scroll_following = true
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.custom_minimum_size.y = 120
	output.text = "[color=#9cb3c6]Pronto. Escolhe uma operação. Nenhum teste foi executado automaticamente.[/color]"
	root.add_child(output)
func _card(grid: GridContainer, title_text: String, description: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 150)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	var heading := Label.new()
	heading.text = title_text
	heading.add_theme_color_override("font_color", Color("#e8bd68"))
	box.add_child(heading)
	var detail := Label.new()
	detail.text = description
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_color_override("font_color", Color("#b7c8d6"))
	box.add_child(detail)
	grid.add_child(panel)
	return box
func _choose_file() -> void:
	var dialog := FileDialog.new()
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.title = "Selecionar ficheiro para SHA-256"
	add_child(dialog)
	dialog.file_selected.connect(func(path: String):
		_finish(engine.analyze_file(path))
		dialog.queue_free()
	)
	dialog.canceled.connect(func(): dialog.queue_free())
	dialog.popup_centered_ratio(0.85)
func _analyze_url() -> void: _finish(engine.analyze_url(url_input.text))
func _scan_host() -> void: _finish(engine.scan_private_host(target_input.text, authorization.button_pressed))
func _request_remote_inventory() -> void:
	_show("A validar endpoint, token e certificado...")
	remote.request_inventory(remote_endpoint.text, remote_token.text, remote_ca.text)

func _request_mobile_inventory() -> void:
	_show("A validar certificado e consultar o Android autorizado...")
	remote.request_mobile_inventory(mobile_endpoint.text, mobile_token.text, mobile_certificate.text)

func _request_remote_file_hash() -> void:
	_show("A calcular SHA-256 no computador autorizado...")
	remote.request_file_hash(remote_endpoint.text, remote_token.text, remote_ca.text, remote_file_path.text)

func _clear_remote_session() -> void:
	remote.clear_session()
	remote_token.clear()
	mobile_token.clear()
	remote_ca.clear()
	mobile_certificate.clear()
	_show("Sessão remota desligada. O token foi removido da memória.")

func _on_remote_completed(result: Dictionary) -> void:
	_finish(result)

func _save_report() -> void:
	if last_result.is_empty():
		_show("Ainda não existe resultado para guardar.")
		return
	_show(JSON.stringify(engine.save_report(last_result), "\\t"))
func _finish(result: Dictionary) -> void:
	last_result = result
	_show(JSON.stringify(result, "\\t"))
func _show(value: String) -> void:
	output.text = "[color=#d8e4ec]" + value.replace("[", "\\\\[").replace("]", "\\\\]") + "[/color]"


func _build_recovery_plan(platform: OptionButton, brand: LineEdit, issue: OptionButton, owner: CheckBox) -> void:
	if not owner.button_pressed:
		_show("ACESSO NEGADO: confirma que és o proprietário ou técnico autorizado. Não recolhemos documentos de identidade nesta versão.")
		return
	var device_type := "Android" if platform.selected == 0 else "iPhone / iOS"
	var issue_text := issue.get_item_text(issue.selected)
	var device_name := brand.text.strip_edges()
	if device_name.is_empty():
		device_name = "Modelo não especificado"
	var steps := PackedStringArray()
	steps.append("DISPOSITIVO: " + device_type + " — " + device_name)
	steps.append("PROBLEMA: " + issue_text)
	steps.append("1. Confirma a propriedade e regista o estado físico do equipamento.")
	if issue.selected == 0:
		if platform.selected == 0:
			steps.append("2. Usa as opções oficiais de recuperação da conta Google e do fabricante. A maioria dos Android modernos não permite remover o bloqueio de ecrã mantendo os dados sem a credencial.")
		else:
			steps.append("2. Recupera a Conta Apple em iforgot.apple.com e segue as opções oficiais de suporte Apple.")
	elif issue.selected == 1:
		steps.append("2. Android: recuperação da Conta Google em accounts.google.com/signin/recovery. iPhone: recuperação Apple em iforgot.apple.com.")
	elif issue.selected == 2:
		steps.append("2. Android: após reposição, inicia sessão com a conta Google previamente sincronizada ou contacta o fabricante/assistência autorizada com comprovativo de compra. iPhone: o Bloqueio de Ativação exige a Conta Apple do proprietário ou pedido oficial à Apple com comprovativo de compra.")
	elif issue.selected == 3:
		steps.append("2. Evita tentativas repetidas no ecrã. Procura assistência para reparar o ecrã; os dados podem continuar intactos.")
	elif issue.selected == 4:
		steps.append("2. Testa carregador/cabo compatíveis e procura diagnóstico de bateria, porta e placa numa assistência. Não faças reposição antes de avaliar os dados.")
	else:
		steps.append("2. AVISO: reposição de fábrica pode apagar dados locais. Faz cópia de segurança quando possível e confirma que conheces as credenciais da conta associada antes de prosseguir.")
	steps.append("3. Não uses ferramentas de bypass, FRP removal, exploração ou serviços que prometem desbloqueio garantido.")
	steps.append("4. Guarda o relatório do caso e encaminha para suporte oficial se a recuperação exigir validação de propriedade.")
	last_result = {"module":"WYZEN DEVICE RECOVERY","status":"GUIDANCE_GENERATED","device":device_name,"platform":device_type,"issue":issue_text,"owner_authorized":true,"steps":steps,"limitations":"Não remove PIN/padrão/senha, não contorna FRP/Activation Lock e não garante recuperação de dados."}
	_finish(last_result)

func _on_back_pressed() -> void:
	if str(ProjectSettings.get_setting("application/config/name", "")) == "WYZEN CYBER OPS":
		get_tree().quit()
	else:
		get_tree().change_scene_to_file("res://scenes/nexus_hub.tscn")

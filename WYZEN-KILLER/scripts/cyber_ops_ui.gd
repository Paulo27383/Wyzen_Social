extends Control

const EngineScript = preload("res://scripts/cyber_ops_engine.gd")
const RemoteScript = preload("res://scripts/cyber_ops_remote.gd")
const AdvancedScript = preload("res://scripts/cyber_ops_advanced.gd")

var engine = EngineScript.new()
var remote = RemoteScript.new()
var advanced: Node
var advanced_authorization: CheckBox
var web_target: LineEdit
var honeypot_port: LineEdit
var output: RichTextLabel
var target_input: LineEdit
var url_input: LineEdit
var authorization: CheckBox
var last_result: Dictionary = {}
var remote_endpoint: LineEdit
var remote_token: LineEdit
var remote_ca: TextEdit
var remote_file_path: LineEdit
var mobile_endpoint: LineEdit
var mobile_token: LineEdit
var mobile_certificate: TextEdit

const BG := Color("#0b0e12")
const SURFACE := Color("#141a20")
const SURFACE_ALT := Color("#192129")
const BORDER := Color("#27333d")
const GREEN := Color("#39c98a")
const TEXT_MAIN := Color("#edf2f5")
const TEXT_MUTED := Color("#96a3ad")
const BLUE := Color("#6ba9ed")
const ORANGE := Color("#e9a45b")
const RED := Color("#e87575")

func _ready() -> void:
	add_child(remote)
	remote.completed.connect(_on_remote_completed)
	advanced = AdvancedScript.new()
	add_child(advanced)
	advanced.web_scan_completed.connect(_on_web_scan_completed)
	advanced.honeypot_event.connect(_on_honeypot_event)
	_build_interface()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18
	root.offset_right = -18
	root.offset_top = 16
	root.offset_bottom = -14
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	root.add_child(header)

	var brand := VBoxContainer.new()
	brand.add_theme_constant_override("separation", 1)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)

	var name := Label.new()
	name.text = "WYZEN  /  CYBER OPS"
	name.add_theme_font_size_override("font_size", 18)
	name.add_theme_color_override("font_color", TEXT_MAIN)
	brand.add_child(name)

	var caption := Label.new()
	caption.text = "CENTRO DE SEGURANÇA"
	caption.add_theme_font_size_override("font_size", 10)
	caption.add_theme_color_override("font_color", GREEN)
	brand.add_child(caption)

	var back := _button("Voltar", false)
	back.custom_minimum_size = Vector2(88, 40)
	back.pressed.connect(_on_back_pressed)
	header.add_child(back)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	var intro := VBoxContainer.new()
	intro.add_theme_constant_override("separation", 3)
	content.add_child(intro)

	var heading := Label.new()
	heading.text = "Segurança, sem complicações."
	heading.add_theme_font_size_override("font_size", 23)
	heading.add_theme_color_override("font_color", TEXT_MAIN)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_child(heading)

	var description := Label.new()
	description.text = "Ferramentas locais e ligações autorizadas num só lugar."
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", TEXT_MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_child(description)

	var status_card := _card(content)
	var status_row := HBoxContainer.new()
	status_card.add_child(status_row)
	var status_dot := Label.new()
	status_dot.text = "●"
	status_dot.add_theme_color_override("font_color", GREEN)
	status_row.add_child(status_dot)
	var status_text := Label.new()
	status_text.text = "Pronto para operar"
	status_text.add_theme_color_override("font_color", TEXT_MAIN)
	status_text.add_theme_font_size_override("font_size", 14)
	status_row.add_child(status_text)
	var status_note := Label.new()
	status_note.text = "As operações só começam quando selecionares uma ferramenta."
	status_note.add_theme_font_size_override("font_size", 11)
	status_note.add_theme_color_override("font_color", TEXT_MUTED)
	status_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_card.add_child(status_note)

	_section_title(content, "Análise local", "Verificações executadas neste dispositivo.")
	var file_card := _card(content)
	_card_heading(file_card, "Integridade de ficheiros", "Calcula o tamanho e o hash SHA-256 de um ficheiro.", "01")
	var file_button := _button("Selecionar ficheiro", true)
	file_button.pressed.connect(_choose_file)
	file_card.add_child(file_button)

	var url_card := _card(content)
	_card_heading(url_card, "Análise de endereços", "Avaliação heurística local. Não abre nem visita o endereço.", "02")
	url_input = _line_input("https://exemplo.com")
	url_card.add_child(url_input)
	var url_button := _button("Analisar endereço", true)
	url_button.pressed.connect(_analyze_url)
	url_card.add_child(url_button)

	var net_card := _card(content)
	_card_heading(net_card, "Verificação de rede privada", "Verifica portas selecionadas apenas num IPv4 privado autorizado.", "03")
	target_input = _line_input("Ex.: 192.168.1.1")
	net_card.add_child(target_input)
	authorization = CheckBox.new()
	authorization.text = "Tenho autorização para analisar esta rede/dispositivo."
	authorization.add_theme_color_override("font_color", TEXT_MUTED)
	net_card.add_child(authorization)
	var scan_button := _button("Verificar portas autorizadas", true)
	scan_button.pressed.connect(_scan_host)
	net_card.add_child(scan_button)

	_build_advanced_modules(content)

	_section_title(content, "Ligações seguras", "Acesso limitado a dispositivos teus e redes privadas/VPN.")
	var remote_card := _card(content)
	_card_heading(remote_card, "Ligação ao computador", "Inventário remoto de leitura e hash de ficheiros numa pasta de evidências aprovada.", "04")
	remote_endpoint = _line_input("https://IP-PRIVADO:8765 ou https://nome.tailnet.ts.net")
	remote_card.add_child(remote_endpoint)
	remote_token = _line_input("Token secreto (mínimo 32 caracteres)")
	remote_token.secret = true
	remote_card.add_child(remote_token)
	remote_ca = _text_input("Certificado CA público em formato PEM", 78)
	remote_card.add_child(remote_ca)
	var inventory_button := _button("Ligar e consultar inventário", true)
	inventory_button.pressed.connect(_request_remote_inventory)
	remote_card.add_child(inventory_button)
	remote_file_path = _line_input("Ficheiro dentro de WyzenCyberEvidence")
	remote_card.add_child(remote_file_path)
	var hash_button := _button("Calcular SHA-256 no computador", false)
	hash_button.pressed.connect(_request_remote_file_hash)
	remote_card.add_child(hash_button)
	var clear_button := _button("Terminar sessão segura", false)
	clear_button.pressed.connect(_clear_remote_session)
	remote_card.add_child(clear_button)

	var mobile_card := _card(content)
	_card_heading(mobile_card, "Ligação a outro Android", "Consulta autorizada e somente de leitura através da mesma rede privada ou VPN.", "05")
	mobile_endpoint = _line_input("https://IP-PRIVADO-DO-ANDROID:8766")
	mobile_card.add_child(mobile_endpoint)
	mobile_token = _line_input("Token do telemóvel de destino")
	mobile_token.secret = true
	mobile_card.add_child(mobile_token)
	mobile_certificate = _text_input("Certificado público PEM do WYZEN MOBILE AGENT", 78)
	mobile_card.add_child(mobile_certificate)
	var mobile_button := _button("Consultar Android autorizado", true)
	mobile_button.pressed.connect(_request_mobile_inventory)
	mobile_card.add_child(mobile_button)

	_section_title(content, "Assistência e registos", "Orientação oficial e documentação das operações.")
	var recovery_card := _card(content)
	_card_heading(recovery_card, "Recuperação de dispositivo", "Gera passos seguros para recuperação de Android ou iPhone. Não contorna PIN, FRP ou bloqueios antirroubo.", "06")
	var recovery_platform := OptionButton.new()
	recovery_platform.add_item("Android")
	recovery_platform.add_item("iPhone / iOS")
	_style_option(recovery_platform)
	recovery_card.add_child(recovery_platform)
	var recovery_brand := _line_input("Marca e modelo do dispositivo")
	recovery_card.add_child(recovery_brand)
	var recovery_issue := OptionButton.new()
	for issue in ["PIN / padrão / senha esquecida", "Conta Google / Apple", "Bloqueio após reposição (FRP / Activation Lock)", "Ecrã danificado / não responde", "Telemóvel não inicia", "Preparar reposição de fábrica"]:
		recovery_issue.add_item(issue)
	_style_option(recovery_issue)
	recovery_card.add_child(recovery_issue)
	var recovery_owner := CheckBox.new()
	recovery_owner.text = "Sou o proprietário ou técnico autorizado."
	recovery_owner.add_theme_color_override("font_color", TEXT_MUTED)
	recovery_card.add_child(recovery_owner)
	var recovery_button := _button("Gerar plano de recuperação", true)
	recovery_button.pressed.connect(func(): _build_recovery_plan(recovery_platform, recovery_brand, recovery_issue, recovery_owner))
	recovery_card.add_child(recovery_button)

	var report_card := _card(content)
	_card_heading(report_card, "Relatórios", "Guarda o resultado da última operação em JSON no armazenamento da aplicação.", "07")
	var report_button := _button("Guardar último relatório", true)
	report_button.pressed.connect(_save_report)
	report_card.add_child(report_button)

	var privacy := Label.new()
	privacy.text = "Privacidade por padrão: sem exploração, força bruta, acesso oculto ou análise de terceiros. As ferramentas mostram apenas o que conseguem verificar."
	privacy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	privacy.add_theme_font_size_override("font_size", 10)
	privacy.add_theme_color_override("font_color", TEXT_MUTED)
	content.add_child(privacy)

	_section_title(content, "Resultado da operação", "Os resultados aparecem aqui. Nenhum teste é executado automaticamente.")
	var output_panel := _card(content)
	output = RichTextLabel.new()
	output.bbcode_enabled = true
	output.fit_content = true
	output.scroll_active = true
	output.custom_minimum_size.y = 100
	output.add_theme_font_size_override("normal_font_size", 11)
	output.text = "[color=#96a3ad]À espera de uma operação.[/color]"
	output_panel.add_child(output)


func _build_advanced_modules(content: VBoxContainer) -> void:
	_section_title(content, "Nível médio", "Análise de logs, deteção de autenticação e revisão passiva de segurança Web.")
	var logs := _card(content)
	_card_heading(logs, "Painel de alertas de Logs", "Lê ficheiros de log locais e resume erros, avisos e eventos.", "08")
	var log_button := _button("Selecionar log e analisar alertas", true)
	log_button.pressed.connect(func(): _choose_advanced_file("logs"))
	logs.add_child(log_button)
	var login_button := _button("Detetar tentativas de Login", false)
	login_button.pressed.connect(func(): _choose_advanced_file("login"))
	logs.add_child(login_button)

	var web := _card(content)
	_card_heading(web, "Scanner de Vulnerabilidades Web", "Revisão passiva HTTPS de cabeçalhos defensivos. Sem exploração nem testes de intrusão.", "09")
	web_target = _line_input("https://o-teu-dominio.com")
	web.add_child(web_target)
	var web_button := _button("Analisar cabeçalhos HTTPS", true)
	web_button.pressed.connect(func(): _request_web_review())
	web.add_child(web_button)

	_section_title(content, "Nível difícil", "Deteção defensiva, correlação e análise estática sem executar ficheiros.")
	var honey := _card(content)
	_card_heading(honey, "Honeypot SSH", "Decoy TCP com banner SSH. Regista origem e horário; não recolhe palavras-passe.", "10")
	honeypot_port = _line_input("Porta local (predefinição 2222)")
	honeypot_port.text = "2222"
	honey.add_child(honeypot_port)
	advanced_authorization = CheckBox.new()
	advanced_authorization.text = "Autorizo abrir esta porta na minha rede privada."
	advanced_authorization.add_theme_color_override("font_color", TEXT_MUTED)
	honey.add_child(advanced_authorization)
	var start_honey := _button("Iniciar Honeypot SSH", true)
	start_honey.pressed.connect(func():
		var port := int(honeypot_port.text) if honeypot_port.text.is_valid_int() else 0
		_finish(advanced.start_ssh_honeypot(port, advanced_authorization.button_pressed))
	)
	honey.add_child(start_honey)
	var events_honey := _button("Ver tentativas registadas", false)
	events_honey.pressed.connect(func(): _finish(advanced.get_honeypot_events()))
	honey.add_child(events_honey)
	var stop_honey := _button("Parar Honeypot", false)
	stop_honey.pressed.connect(func(): _finish(advanced.stop_ssh_honeypot()))
	honey.add_child(stop_honey)

	var correlate := _card(content)
	_card_heading(correlate, "Correlacionador de Eventos de Segurança", "Agrupa sinais de autenticação, rede, malware e privilégios por origem.", "11")
	var correlate_button := _button("Selecionar log e correlacionar eventos", true)
	correlate_button.pressed.connect(func(): _choose_advanced_file("correlate"))
	correlate.add_child(correlate_button)

	var malware := _card(content)
	_card_heading(malware, "Sandbox para Análise de Malware", "Análise estática: hash, cabeçalhos, entropia e strings. Nunca executa o ficheiro.", "12")
	var malware_button := _button("Selecionar ficheiro para análise estática", true)
	malware_button.pressed.connect(func(): _choose_advanced_file("malware"))
	malware.add_child(malware_button)

func _choose_advanced_file(mode: String) -> void:
	var dialog := FileDialog.new()
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.title = "Selecionar ficheiro para " + mode
	add_child(dialog)
	dialog.file_selected.connect(func(path: String):
		match mode:
			"logs": _finish(advanced.analyze_logs(path))
			"login": _finish(advanced.detect_login_attempts(path))
			"correlate": _finish(advanced.correlate_events(path))
			"malware": _finish(advanced.inspect_file_static(path))
		dialog.queue_free()
	)
	dialog.canceled.connect(func(): dialog.queue_free())
	dialog.popup_centered_ratio(0.85)

func _request_web_review() -> void:
	_show("A consultar apenas cabeçalhos HTTPS do domínio indicado...")
	advanced.request_web_security_review(web_target.text)

func _on_web_scan_completed(result: Dictionary) -> void:
	_finish(result)

func _on_honeypot_event(event: Dictionary) -> void:
	last_result = {"module": "SSH_HONEYPOT_EVENT", "event": event}

func _section_title(parent: VBoxContainer, title_text: String, detail: String) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	parent.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", TEXT_MAIN)
	box.add_child(title)
	var note := Label.new()
	note.text = detail
	note.add_theme_font_size_override("font_size", 10)
	note.add_theme_color_override("font_color", TEXT_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note)

func _card(parent: VBoxContainer) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = SURFACE
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(13)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	return box

func _card_heading(parent: VBoxContainer, title_text: String, detail: String, number: String) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var heading := Label.new()
	heading.text = title_text
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", TEXT_MAIN)
	row.add_child(heading)
	var index := Label.new()
	index.text = number
	index.add_theme_font_size_override("font_size", 10)
	index.add_theme_color_override("font_color", GREEN)
	row.add_child(index)
	var description := Label.new()
	description.text = detail
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 10)
	description.add_theme_color_override("font_color", TEXT_MUTED)
	parent.add_child(description)

func _button(label: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 42
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	var normal := StyleBoxFlat.new()
	normal.bg_color = GREEN if primary else SURFACE_ALT
	normal.border_color = GREEN if primary else BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(9)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#2caa78") if primary else Color("#222d36")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#239568") if primary else Color("#10171d")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color("#07110c") if primary else TEXT_MAIN)
	button.add_theme_color_override("font_hover_color", Color("#07110c") if primary else TEXT_MAIN)
	button.add_theme_color_override("font_pressed_color", Color("#07110c") if primary else TEXT_MAIN)
	return button

func _line_input(hint: String) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.custom_minimum_size.y = 40
	field.add_theme_color_override("font_color", TEXT_MAIN)
	field.add_theme_color_override("font_placeholder_color", TEXT_MUTED)
	field.add_theme_stylebox_override("normal", _input_style())
	field.add_theme_stylebox_override("focus", _input_style(true))
	return field

func _text_input(hint: String, height: float) -> TextEdit:
	var field := TextEdit.new()
	field.placeholder_text = hint
	field.custom_minimum_size.y = height
	field.add_theme_color_override("font_color", TEXT_MAIN)
	field.add_theme_color_override("font_placeholder_color", TEXT_MUTED)
	field.add_theme_stylebox_override("normal", _input_style())
	field.add_theme_stylebox_override("focus", _input_style(true))
	return field

func _input_style(focused: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = SURFACE_ALT
	style.border_color = GREEN if focused else BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _style_option(option: OptionButton) -> void:
	option.custom_minimum_size.y = 40
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.add_theme_color_override("font_color", TEXT_MAIN)
	option.add_theme_stylebox_override("normal", _input_style())
	option.add_theme_stylebox_override("hover", _input_style(true))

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

func _analyze_url() -> void:
	_finish(engine.analyze_url(url_input.text))

func _scan_host() -> void:
	_finish(engine.scan_private_host(target_input.text, authorization.button_pressed))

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
	_show("Sessão remota terminada. Os tokens foram removidos da memória.")

func _on_remote_completed(result: Dictionary) -> void:
	_finish(result)

func _save_report() -> void:
	if last_result.is_empty():
		_show("Ainda não existe resultado para guardar.")
		return
	_show(JSON.stringify(engine.save_report(last_result), "\t"))

func _finish(result: Dictionary) -> void:
	last_result = result
	_show(JSON.stringify(result, "\t"))

func _show(value: String) -> void:
	output.text = "[color=#edf2f5]" + value.replace("[", "\\[").replace("]", "\\]") + "[/color]"

func _build_recovery_plan(platform: OptionButton, brand: LineEdit, issue: OptionButton, owner: CheckBox) -> void:
	if not owner.button_pressed:
		_show("ACESSO NÃO AUTORIZADO: confirma que és o proprietário ou técnico autorizado.")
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
	steps.append("3. Não uses ferramentas de bypass, força bruta ou serviços que prometem desbloqueio garantido.")
	steps.append("4. Guarda o relatório do caso e encaminha para suporte oficial se a recuperação exigir validação de propriedade.")
	last_result = {"module":"WYZEN DEVICE RECOVERY","status":"GUIDANCE_GENERATED","device":device_name,"platform":device_type,"issue":issue_text,"owner_authorized":true,"steps":steps,"limitations":"Não remove PIN/padrão/senha, não contorna FRP/Activation Lock e não garante recuperação de dados."}
	_finish(last_result)

func _on_back_pressed() -> void:
	if str(ProjectSettings.get_setting("application/config/name", "")) == "WYZEN CYBER OPS":
		get_tree().quit()
	else:
		get_tree().change_scene_to_file("res://scenes/nexus_hub.tscn")

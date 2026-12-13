extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const CYBER_SCENE := "res://scenes/cyber_ops.tscn"

const BG := Color("#0b0e12")
const SURFACE := Color("#141a20")
const BORDER := Color("#27333d")
const GREEN := Color("#39c98a")
const TEXT_MAIN := Color("#edf2f5")
const TEXT_MUTED := Color("#96a3ad")

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 22
	root.offset_right = -22
	root.offset_top = 26
	root.offset_bottom = -24
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	var brand := Label.new()
	brand.text = "WYZEN  /  NEXUS"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", GREEN)
	root.add_child(brand)

	var title := Label.new()
	title.text = "Tudo num só lugar."
	title.add_theme_font_size_override("font_size", 29)
	title.add_theme_color_override("font_color", TEXT_MAIN)
	root.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Escolhe o ambiente que queres abrir."
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", TEXT_MUTED)
	root.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 8
	root.add_child(spacer)

	_add_module(root, "WYZEN KILLER", "Jogo de ação offline • campanha, níveis e arsenal.", "Abrir jogo", GAME_SCENE, Color("#6ba9ed"), "01")
	_add_module(root, "WYZEN CYBER OPS", "Ferramentas de segurança • análise, defesa e relatórios.", "Abrir Cyber Ops", CYBER_SCENE, GREEN, "02")

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(fill)

	var footer := Label.new()
	footer.text = "WYZEN NEXUS  •  ANDROID"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", TEXT_MUTED)
	root.add_child(footer)

func _add_module(parent: VBoxContainer, heading: String, detail: String, button_text: String, scene_path: String, accent: Color, number: String) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 150
	var style := StyleBoxFlat.new()
	style.bg_color = SURFACE
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(15)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var row := HBoxContainer.new()
	box.add_child(row)
	var title := Label.new()
	title.text = heading
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", TEXT_MAIN)
	row.add_child(title)

	var index := Label.new()
	index.text = number
	index.add_theme_font_size_override("font_size", 11)
	index.add_theme_color_override("font_color", accent)
	row.add_child(index)

	var description := Label.new()
	description.text = detail
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", TEXT_MUTED)
	box.add_child(description)

	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size.y = 43
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 12)
	var normal := StyleBoxFlat.new()
	normal.bg_color = accent
	normal.set_corner_radius_all(9)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = accent.lightened(0.12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = accent.darkened(0.12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#07110c"))
	button.pressed.connect(func(): get_tree().change_scene_to_file(scene_path))
	box.add_child(button)

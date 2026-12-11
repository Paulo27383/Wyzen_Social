extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const CYBER_SCENE := "res://scenes/cyber_ops.tscn"
var pulse := 0.0

func _ready() -> void:
	_build_ui()
	set_process(true)

func _process(delta: float) -> void:
	pulse += delta
	var glow := 0.72 + 0.28 * sin(pulse * 1.8)
	$Root/Header/Brand.add_theme_color_override("font_color", Color(0.28, 0.88, 1.0, glow))

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07101e")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 28
	root.offset_right = -28
	root.offset_top = 32
	root.offset_bottom = -32
	root.add_theme_constant_override("separation", 16)
	add_child(root)
	var header := VBoxContainer.new()
	header.name = "Header"
	header.add_theme_constant_override("separation", 4)
	root.add_child(header)
	var brand := Label.new()
	brand.name = "Brand"
	brand.text = "W Y Z E N   / /   N E X U S"
	brand.add_theme_font_size_override("font_size", 15)
	brand.add_theme_color_override("font_color", Color("#48e5ff"))
	header.add_child(brand)
	var title := Label.new()
	title.text = "UNIFIED OPERATIONS"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#edf7ff"))
	header.add_child(title)
	var sub := Label.new()
	sub.text = "DOIS MÓDULOS • UM ÚNICO APK • AMBIENTES INDEPENDENTES"
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", Color("#91a8c2"))
	root.add_child(sub)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 12
	root.add_child(spacer)
	_add_module(root, "01   /   WYZEN KILLER", "GAME SYSTEM  •  Campanha, níveis, arsenal e progresso offline", GAME_SCENE, Color("#15334a"))
	_add_module(root, "02   /   WYZEN CYBER OPS", "SECURITY LAB  •  Diagnóstico, análise e operações autorizadas", CYBER_SCENE, Color("#27244a"))
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(fill)
	var footer := Label.new()
	footer.text = "WYZEN NEXUS  •  ANDROID RELEASE"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color("#647d98"))
	root.add_child(footer)

func _add_module(parent: VBoxContainer, heading: String, detail: String, scene_path: String, tint: Color) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 126
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.border_color = Color("#3b7898")
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	panel.add_child(col)
	var title := Label.new()
	title.text = heading
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f0f7ff"))
	col.add_child(title)
	var description := Label.new()
	description.text = detail
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", Color("#b4c8dc"))
	col.add_child(description)
	var button := Button.new()
	button.text = "ABRIR MÓDULO   ›"
	button.custom_minimum_size.y = 40
	button.pressed.connect(func(): get_tree().change_scene_to_file(scene_path))
	col.add_child(button)

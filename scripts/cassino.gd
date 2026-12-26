extends Control

# v28 — Repaginada completa: mesmo padrão escuro/dourado do menu principal.
const OURO: Color = Color(0.85, 0.66, 0.32)
const OURO_CLARO: Color = Color(0.98, 0.86, 0.58)
const CREME: Color = Color(0.93, 0.90, 0.84)
const TEXTO_SUAVE: Color = Color(0.76, 0.74, 0.69)

@onready var botao_poquer: Button = $Menu/BotaoPoquer
@onready var status: Label = $Status


func _ready() -> void:
	var escurecer := $Escurecer as ColorRect
	escurecer.color = Color(0.02, 0.02, 0.04, 0.42)
	adicionar_vinheta()

	var titulo := $Titulo as Label
	titulo.add_theme_color_override("font_color", Color(0.93, 0.78, 0.45))
	titulo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	titulo.add_theme_constant_override("shadow_offset_x", 3)
	titulo.add_theme_constant_override("shadow_offset_y", 3)
	titulo.add_theme_font_size_override("font_size", 80)

	# Subtítulo e linha dourada fina, criados por código (cena intacta).
	var subtitulo := Label.new()
	subtitulo.text = "Fichas, mesas e a noite toda pela frente"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size", 32)
	subtitulo.add_theme_color_override("font_color", Color(0.83, 0.76, 0.60))
	subtitulo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	subtitulo.add_theme_constant_override("shadow_offset_x", 2)
	subtitulo.add_theme_constant_override("shadow_offset_y", 2)
	subtitulo.anchor_right = 1.0
	subtitulo.offset_top = 172.0
	subtitulo.offset_bottom = 218.0
	subtitulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(subtitulo)

	var divisor := ColorRect.new()
	divisor.color = Color(OURO, 0.65)
	divisor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divisor.anchor_left = 0.5
	divisor.anchor_right = 0.5
	divisor.offset_left = -210.0
	divisor.offset_right = 210.0
	divisor.offset_top = 234.0
	divisor.offset_bottom = 236.0
	add_child(divisor)

	var menu := $Menu as VBoxContainer
	menu.add_theme_constant_override("separation", 16)
	for filho in menu.get_children():
		if filho is Button:
			var b := filho as Button
			b.add_theme_font_size_override("font_size", 34)
			estilizar_botao(b)

	status.add_theme_color_override("font_color", TEXTO_SUAVE)
	status.add_theme_font_size_override("font_size", 28)

	botao_poquer.grab_focus()


func adicionar_vinheta() -> void:
	var gradiente := Gradient.new()
	gradiente.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	gradiente.colors = PackedColorArray([
		Color(0, 0, 0, 0),
		Color(0, 0, 0, 0.12),
		Color(0.01, 0.01, 0.03, 0.62),
	])
	var textura := GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.42)
	textura.fill_to = Vector2(0.5, 1.05)
	textura.width = 1920
	textura.height = 1080
	var vinheta := TextureRect.new()
	vinheta.texture = textura
	vinheta.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vinheta.stretch_mode = TextureRect.STRETCH_SCALE
	vinheta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vinheta.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(vinheta)
	move_child(vinheta, 2)  # logo depois de Background/Escurecer da cena


func estilizar_botao(b: Button) -> void:
	# Botão escuro translúcido, borda dourada fina; foco do gamepad bem claro.
	b.focus_mode = Control.FOCUS_ALL
	for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
		var s := StyleBoxFlat.new()
		match estado:
			"normal":
				s.bg_color = Color(0.05, 0.055, 0.075, 0.88)
				s.border_color = Color(OURO, 0.45)
				s.set_border_width_all(1)
			"hover":
				s.bg_color = Color(0.13, 0.10, 0.05, 0.94)
				s.border_color = Color(OURO, 0.9)
				s.set_border_width_all(1)
			"focus":
				s.bg_color = Color(0.18, 0.13, 0.05, 0.96)
				s.border_color = OURO_CLARO
				s.set_border_width_all(2)
			"pressed":
				s.bg_color = Color(0.24, 0.17, 0.06, 0.97)
				s.border_color = OURO_CLARO
				s.set_border_width_all(2)
			"disabled":
				s.bg_color = Color(0.05, 0.05, 0.06, 0.6)
				s.border_color = Color(0.42, 0.40, 0.36, 0.35)
				s.set_border_width_all(1)
		s.set_corner_radius_all(10)
		s.content_margin_left = 22.0
		s.content_margin_right = 22.0
		s.content_margin_top = 12.0
		s.content_margin_bottom = 12.0
		s.shadow_color = Color(0, 0, 0, 0.4)
		s.shadow_size = 5
		s.shadow_offset = Vector2(0, 2)
		b.add_theme_stylebox_override(estado, s)
	b.add_theme_color_override("font_color", CREME)
	b.add_theme_color_override("font_hover_color", OURO_CLARO)
	b.add_theme_color_override("font_focus_color", OURO_CLARO)
	b.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.85))
	b.add_theme_color_override("font_disabled_color", TEXTO_SUAVE)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_botao_poquer_pressed() -> void:
	status.text = "Pôquer: a mesa entra na próxima etapa do jogo."


func _on_botao_roleta_pressed() -> void:
	status.text = "Roleta: esta parte entra depois da mesa de pôquer."


func _on_botao_voltar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

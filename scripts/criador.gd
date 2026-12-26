extends Node3D
# Criador de personagem (v28): painel escuro/dourado a esquerda, personagem
# grande a direita em fundo escuro com luz de retrato de cinema (conceito).
# Morphs reais do modelo MPFB + cores + porte; escolhas salvas no EstadoJogo.

const MODELO_MASC := preload("res://assets/models/protagonista-realista.glb")
const MODELO_FEM := preload("res://assets/models/parceira-realista.glb")
const OURO := Color(0.92, 0.72, 0.32)
const PAINEL := Color(0.04, 0.045, 0.07, 0.94)

var ap: Dictionary
var modelo: Node3D
var camera: Camera3D
var giro := 0.0
var giro_alvo := 0.0
var zoom := 1.0
var enquadramento := "corpo" # corpo | rosto
var categoria_atual := "geral"
var caixa_controles: VBoxContainer
var botoes_categoria: Dictionary = {}
var tempo := 0.0
var arrastando := false
var painel: PanelContainer
var botao_salvar: Button
var status_salvar: Label
var esqueleto: Skeleton3D


func _ready() -> void:
	ap = EstadoJogo.aparencia_atual()
	criar_cenario()
	carregar_modelo()
	criar_interface()
	mostrar_categoria("geral")


func criar_cenario() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.025, 0.045)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.88, 1.0)
	env.ambient_light_energy = 0.27
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.25
	env.glow_strength = 0.7
	env.glow_bloom = 0.04
	ambiente.environment = env
	add_child(ambiente)
	# Fundo escuro elegante: gradiente vertical + halo quente atras do
	# personagem (v28), em vez de parede chapada. Shader simples e leve.
	var parede := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(30, 14)
	parede.mesh = quad
	parede.position = Vector3(0, 4.5, 3.2)
	parede.rotation_degrees = Vector3(0, 180, 0)
	var shader_fundo := Shader.new()
	shader_fundo.code = """
	shader_type spatial;
	render_mode unshaded, cull_disabled;
	void fragment() {
		vec3 topo = vec3(0.012, 0.016, 0.035);
		vec3 meio = vec3(0.055, 0.065, 0.1);
		vec3 base = vec3(0.02, 0.02, 0.035);
		// UV.y visivel na tela fica ~0.6-0.85 (parede grande, camera baixa)
		vec3 cor = mix(topo, meio, smoothstep(0.56, 0.72, UV.y));
		cor = mix(cor, base, smoothstep(0.72, 0.88, UV.y));
		vec2 p = vec2((UV.x - 0.465) * 2.14, UV.y - 0.7);
		float halo = smoothstep(0.27, 0.0, length(p));
		cor += vec3(0.085, 0.062, 0.03) * halo;
		ALBEDO = cor;
	}
	"""
	var mat_parede := ShaderMaterial.new()
	mat_parede.shader = shader_fundo
	parede.material_override = mat_parede
	add_child(parede)
	var piso := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 1.55
	disco.bottom_radius = 1.7
	disco.height = 0.12
	piso.mesh = disco
	piso.position = Vector3(1.05, -0.06, 0)
	var mat_piso := StandardMaterial3D.new()
	mat_piso.albedo_color = Color(0.09, 0.1, 0.14)
	mat_piso.roughness = 0.38
	mat_piso.metallic = 0.25
	mat_piso.metallic_specular = 0.6
	piso.material_override = mat_piso
	add_child(piso)
	var anel := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.42
	torus.outer_radius = 1.55
	anel.mesh = torus
	anel.position = Vector3(1.05, 0.01, 0)
	var mat_anel := StandardMaterial3D.new()
	mat_anel.albedo_color = OURO
	mat_anel.metallic = 0.85
	mat_anel.roughness = 0.32
	mat_anel.emission_enabled = true
	mat_anel.emission = OURO
	mat_anel.emission_energy_multiplier = 0.55
	anel.material_override = mat_anel
	add_child(anel)
	# Luz de retrato cinematografica (v28): chave quente suave de um lado,
	# preenchimento frio fraco do outro, contorno dourado atras e um toque
	# frontal baixo so para o brilho dos olhos. Rosto bem iluminado, sem estourar.
	_luz_spot(Vector3(-1.7, 2.7, -3.1), Vector3(1.05, 1.35, 0), Color(1, 0.92, 0.82), 1.2, 42.0, true)
	_luz(Vector3(3.7, 1.7, -2.7), Color(0.72, 0.84, 1), 0.45, false)
	_luz_spot(Vector3(1.9, 2.9, 2.5), Vector3(1.05, 1.45, 0), Color(1, 0.8, 0.52), 1.15, 32.0, false)
	_luz(Vector3(1.05, 1.65, -2.3), Color(1, 0.97, 0.94), 0.35, false)
	camera = Camera3D.new()
	camera.fov = 34.0
	camera.position = Vector3(1.05, 1.25, -3.4)
	add_child(camera)


func _luz(pos: Vector3, cor: Color, energia: float, sombra: bool) -> void:
	var luz := OmniLight3D.new()
	luz.position = pos
	luz.light_color = cor
	luz.light_energy = energia
	luz.omni_range = 14.0
	luz.omni_attenuation = 1.1
	luz.shadow_enabled = sombra and not OS.has_feature("web")
	add_child(luz)


func _luz_spot(pos: Vector3, alvo: Vector3, cor: Color, energia: float, angulo: float, sombra: bool) -> void:
	var luz := SpotLight3D.new()
	luz.position = pos
	luz.light_color = cor
	luz.light_energy = energia
	luz.spot_range = 14.0
	luz.spot_angle = angulo
	luz.spot_attenuation = 1.15
	luz.shadow_enabled = sombra and not OS.has_feature("web")
	add_child(luz)
	luz.look_at(alvo, Vector3.UP)


func carregar_modelo() -> void:
	if modelo != null:
		remove_child(modelo)
		modelo.queue_free()
	_repousos.clear()
	var cena: PackedScene = MODELO_FEM if str(ap["corpo"]) == "feminino" else MODELO_MASC
	modelo = cena.instantiate() as Node3D
	modelo.position = Vector3(1.05, 0, 0)
	modelo.rotation.y = PI + giro # modelo encara +Z no Godot; virar p/ camera
	add_child(modelo)
	var esqueletos := modelo.find_children("*", "Skeleton3D", true, false)
	esqueleto = esqueletos[0] as Skeleton3D if not esqueletos.is_empty() else null
	aplicar()


func aplicar() -> void:
	# Aplica a aparencia em edicao sem salvar ainda
	var backup: Dictionary = EstadoJogo.aparencia
	EstadoJogo.aparencia = ap.duplicate()
	EstadoJogo.aplicar_aparencia(modelo)
	EstadoJogo.aparencia = backup


func _process(delta: float) -> void:
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		arrastando = false
	tempo += delta
	giro = lerpf(giro, giro_alvo, clampf(delta * 6.0, 0.0, 1.0))
	if modelo != null:
		modelo.rotation.y = PI + giro
		modelo.position.y = sin(tempo * 1.6) * 0.006 # respiracao leve
	if esqueleto != null:
		aplicar_pose_natural()
	if modelo != null:
		var ciclo := fposmod(tempo * 0.3, 1.0)
		var piscar := sin(ciclo / 0.045 * PI) if ciclo < 0.045 else 0.0
		for no in modelo.find_children("*", "MeshInstance3D", true, false):
			var mi := no as MeshInstance3D
			if mi.mesh == null:
				continue
			for i in range(mi.mesh.get_blend_shape_count()):
				var nome_bs: String = mi.mesh.get_blend_shape_name(i)
				if nome_bs == "piscar":
					mi.set_blend_shape_value(i, piscar)
				elif nome_bs == "sorriso":
					mi.set_blend_shape_value(i, 0.22 + sin(tempo * 0.8) * 0.05)
	# v28: rosto com lente longa (fov curto, camera mais longe) = rosto
	# grande sem distorcer nariz/testa, como no conceito. O olhar mira um
	# pouco a esquerda do personagem para ele ficar a direita do painel.
	var alvo := Vector3(1.05, 0.95, 0)
	var dist := 3.4 * zoom
	var fov_alvo := 34.0
	var desvio := 0.55
	if enquadramento == "retrato":
		alvo = Vector3(1.05, 1.32, 0)
		dist = 2.3 * zoom
		fov_alvo = 29.0
		desvio = 0.42
	elif enquadramento == "rosto":
		alvo = Vector3(1.05, 1.52, 0)
		dist = 1.55 * zoom
		fov_alvo = 25.0
		desvio = 0.3
	var desejada := alvo + Vector3(0, 0.1 if enquadramento == "rosto" else 0.28, -dist)
	camera.global_position = camera.global_position.lerp(desejada, clampf(delta * 4.5, 0.0, 1.0))
	camera.fov = lerpf(camera.fov, fov_alvo, clampf(delta * 4.5, 0.0, 1.0))
	camera.look_at(alvo + Vector3(desvio, 0, 0), Vector3.UP)
	# Girar com controle/teclado
	if get_viewport().gui_get_focus_owner() is LineEdit:
		return
	if Input.is_key_pressed(KEY_Q) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_SHOULDER):
		giro_alvo += delta * 1.6
	if Input.is_key_pressed(KEY_E) or Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER):
		giro_alvo -= delta * 1.6


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var sobre_painel := painel.get_global_rect().has_point(mb.position)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			arrastando = mb.pressed and not sobre_painel
		if sobre_painel:
			return
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = clampf(zoom * 0.92, 0.55, 1.6)
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = clampf(zoom * 1.08, 0.55, 1.6)
	if event is InputEventMouseMotion and arrastando:
		giro_alvo += (event as InputEventMouseMotion).relative.x * 0.012
	if event.is_action_pressed("ui_cancel"):
		voltar()


# ---------- Interface ----------
func estilo_painel() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PAINEL
	s.border_color = Color(OURO.r, OURO.g, OURO.b, 0.45)
	s.set_border_width_all(1)
	s.set_corner_radius_all(18)
	s.content_margin_left = 30
	s.content_margin_right = 30
	s.content_margin_top = 26
	s.content_margin_bottom = 26
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 18
	return s


func estilo_botao(ativo: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.3, 0.22, 0.05, 0.96) if ativo else Color(0.09, 0.1, 0.15, 0.92)
	s.border_color = OURO if ativo else Color(1, 1, 1, 0.14)
	s.set_border_width_all(1)
	s.set_corner_radius_all(10)
	s.content_margin_left = 12
	s.content_margin_right = 12
	return s


func estilo_botao_foco() -> StyleBoxFlat:
	# Foco do controle/teclado bem visivel: borda dourada grossa + fundo claro
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.38, 0.28, 0.07, 0.98)
	s.border_color = Color(1, 0.85, 0.42)
	s.set_border_width_all(3)
	s.set_corner_radius_all(10)
	s.content_margin_left = 12
	s.content_margin_right = 12
	return s


func estilo_campo(foco: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.08, 0.12, 0.95)
	s.border_color = OURO if foco else Color(1, 1, 1, 0.16)
	s.set_border_width_all(2 if foco else 1)
	s.set_corner_radius_all(10)
	s.content_margin_left = 16
	s.content_margin_right = 16
	return s


func botao(texto: String, tamanho_fonte: int = 30) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", tamanho_fonte)
	b.add_theme_color_override("font_color", Color(1, 0.94, 0.82))
	b.add_theme_color_override("font_hover_color", Color(1, 0.85, 0.4))
	b.add_theme_color_override("font_focus_color", Color(1, 0.85, 0.4))
	b.add_theme_stylebox_override("normal", estilo_botao())
	b.add_theme_stylebox_override("hover", estilo_botao(true))
	b.add_theme_stylebox_override("pressed", estilo_botao(true))
	b.add_theme_stylebox_override("focus", estilo_botao_foco())
	return b


func rotulo(texto: String, tamanho_fonte: int = 30, cor: Color = Color(1, 0.94, 0.82)) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho_fonte)
	l.add_theme_color_override("font_color", cor)
	return l


func criar_interface() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	painel = PanelContainer.new()
	painel.position = Vector2(36, 36)
	painel.size = Vector2(640, 1008)
	painel.add_theme_stylebox_override("panel", estilo_painel())
	camada.add_child(painel)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	painel.add_child(caixa)
	caixa.add_child(rotulo("LAS VEGAS FUTURISTA", 26, OURO))
	caixa.add_child(rotulo("Criar Personagem", 52))
	caixa.add_child(rotulo("Dê vida a quem você quer ser.", 27, Color(0.8, 0.85, 0.95)))
	var grade := GridContainer.new()
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", 10)
	caixa.add_child(grade)
	for cat in [["geral", "Geral"], ["rosto", "Rosto"], ["olhos", "Olhos"],
			["sobrancelhas", "Sobrancel."], ["nariz", "Nariz"], ["boca", "Boca"],
			["cabelo", "Cabelo"], ["barba", "Barba"], ["roupa", "Roupa"]]:
		var b := botao(str(cat[1]), 27)
		b.custom_minimum_size = Vector2(178, 64)
		var id_cat := str(cat[0])
		b.pressed.connect(func() -> void: mostrar_categoria(id_cat))
		grade.add_child(b)
		botoes_categoria[id_cat] = b
	var rolagem := ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(572, 292)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caixa.add_child(rolagem)
	caixa_controles = VBoxContainer.new()
	caixa_controles.add_theme_constant_override("separation", 12)
	caixa_controles.custom_minimum_size = Vector2(556, 0)
	rolagem.add_child(caixa_controles)
	var linha_acoes := HBoxContainer.new()
	linha_acoes.add_theme_constant_override("separation", 10)
	caixa.add_child(linha_acoes)
	var b_aleatorio := botao("Aleatório", 27)
	b_aleatorio.custom_minimum_size = Vector2(178, 70)
	b_aleatorio.pressed.connect(aleatorio)
	linha_acoes.add_child(b_aleatorio)
	var b_restaurar := botao("Restaurar", 27)
	b_restaurar.custom_minimum_size = Vector2(178, 70)
	b_restaurar.pressed.connect(func() -> void:
		ap = EstadoJogo.aparencia_padrao()
		carregar_modelo()
		mostrar_categoria(categoria_atual))
	linha_acoes.add_child(b_restaurar)
	var b_girar := botao("Girar", 27)
	b_girar.custom_minimum_size = Vector2(178, 70)
	b_girar.pressed.connect(func() -> void: giro_alvo += PI * 0.5)
	linha_acoes.add_child(b_girar)
	var linha_fim := HBoxContainer.new()
	linha_fim.add_theme_constant_override("separation", 12)
	caixa.add_child(linha_fim)
	var b_voltar := botao("Voltar", 30)
	b_voltar.custom_minimum_size = Vector2(200, 84)
	b_voltar.pressed.connect(voltar)
	linha_fim.add_child(b_voltar)
	var b_salvar := botao("Salvar e jogar", 32)
	botao_salvar = b_salvar
	b_salvar.custom_minimum_size = Vector2(356, 84)
	b_salvar.add_theme_stylebox_override("normal", estilo_botao(true))
	b_salvar.pressed.connect(salvar_e_jogar)
	linha_fim.add_child(b_salvar)
	status_salvar = rotulo("", 22, OURO)
	caixa.add_child(status_salvar)
	var dica := rotulo("Arraste para girar • roda do mouse aproxima • Q/E ou LB/RB giram", 23, Color(0.58, 0.61, 0.68))
	dica.position = Vector2(760, 1010)
	camada.add_child(dica)
	(botoes_categoria["geral"] as Button).grab_focus()


func limpar_controles() -> void:
	for filho in caixa_controles.get_children():
		caixa_controles.remove_child(filho)
		filho.queue_free()


func controle_deslizante(titulo: String, chave: String, minimo: float = -1.0, maximo: float = 1.0) -> void:
	caixa_controles.add_child(rotulo(titulo, 29))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	caixa_controles.add_child(linha)
	var menos := botao("−", 30)
	menos.custom_minimum_size = Vector2(64, 58)
	linha.add_child(menos)
	var desl := HSlider.new()
	desl.min_value = minimo
	desl.max_value = maximo
	desl.step = 0.05
	desl.value = float(ap[chave])
	desl.custom_minimum_size = Vector2(356, 58)
	desl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = Color(0.16, 0.17, 0.22)
	trilho.set_corner_radius_all(4)
	trilho.content_margin_top = 4
	trilho.content_margin_bottom = 4
	var preenchido := StyleBoxFlat.new()
	preenchido.bg_color = OURO
	preenchido.set_corner_radius_all(4)
	preenchido.content_margin_top = 4
	preenchido.content_margin_bottom = 4
	desl.add_theme_stylebox_override("slider", trilho)
	desl.add_theme_stylebox_override("grabber_area", preenchido)
	desl.add_theme_stylebox_override("grabber_area_highlight", preenchido)
	linha.add_child(desl)
	var mais := botao("+", 30)
	mais.custom_minimum_size = Vector2(64, 58)
	linha.add_child(mais)
	desl.value_changed.connect(func(v: float) -> void:
		ap[chave] = v
		aplicar())
	menos.pressed.connect(func() -> void: desl.value = clampf(desl.value - 0.1, minimo, maximo))
	mais.pressed.connect(func() -> void: desl.value = clampf(desl.value + 0.1, minimo, maximo))


func controle_opcoes(titulo: String, chave: String, opcoes: Array) -> void:
	# opcoes: [[valor, rotulo], ...]
	caixa_controles.add_child(rotulo(titulo, 29))
	var grade := GridContainer.new()
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 8)
	caixa_controles.add_child(grade)
	for opcao in opcoes:
		var b := botao(str(opcao[1]), 26)
		b.custom_minimum_size = Vector2(176, 66)
		if str(ap[chave]) == str(opcao[0]):
			b.add_theme_stylebox_override("normal", estilo_botao(true))
		var valor = opcao[0]
		b.pressed.connect(func() -> void:
			ap[chave] = valor
			if chave == "corpo":
				carregar_modelo()
			else:
				aplicar()
			mostrar_categoria(categoria_atual))
		grade.add_child(b)


func controle_cores(titulo: String, chave: String, cores: Array) -> void:
	caixa_controles.add_child(rotulo(titulo, 29))
	var grade := GridContainer.new()
	grade.columns = 6
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", 10)
	caixa_controles.add_child(grade)
	for i in range(cores.size()):
		var b := Button.new()
		b.custom_minimum_size = Vector2(80, 64)
		var s := StyleBoxFlat.new()
		var cor: Color = cores[i]
		s.bg_color = Color(clampf(cor.r, 0, 1), clampf(cor.g, 0, 1), clampf(cor.b, 0, 1))
		s.border_color = OURO if int(ap[chave]) == i else Color(1, 1, 1, 0.25)
		s.set_border_width_all(4 if int(ap[chave]) == i else 1)
		s.set_corner_radius_all(12)
		b.add_theme_stylebox_override("normal", s)
		b.add_theme_stylebox_override("hover", s)
		var s_foco := s.duplicate() as StyleBoxFlat
		s_foco.border_color = Color(1, 0.85, 0.42)
		s_foco.set_border_width_all(4)
		b.add_theme_stylebox_override("focus", s_foco)
		var indice := i
		b.pressed.connect(func() -> void:
			ap[chave] = indice
			aplicar()
			mostrar_categoria(categoria_atual))
		grade.add_child(b)


func mostrar_categoria(cat: String) -> void:
	categoria_atual = cat
	for id_cat in botoes_categoria:
		for estado_cat in ["normal", "hover", "pressed"]:
			(botoes_categoria[id_cat] as Button).add_theme_stylebox_override(
				estado_cat, estilo_botao(id_cat == cat))
		(botoes_categoria[id_cat] as Button).add_theme_stylebox_override(
			"focus", estilo_botao_foco())
	limpar_controles()
	enquadramento = "retrato" if cat == "roupa" else ("corpo" if cat == "geral" else "rosto")
	match cat:
		"geral":
			caixa_controles.add_child(rotulo("Nome", 29))
			var campo_nome := LineEdit.new()
			campo_nome.max_length = 28
			campo_nome.text = str(ap["nome"])
			campo_nome.placeholder_text = "Seu nome"
			campo_nome.custom_minimum_size = Vector2(556, 66)
			campo_nome.add_theme_font_size_override("font_size", 30)
			campo_nome.add_theme_color_override("font_color", Color(1, 0.94, 0.82))
			campo_nome.add_theme_stylebox_override("normal", estilo_campo())
			campo_nome.add_theme_stylebox_override("focus", estilo_campo(true))
			campo_nome.text_changed.connect(func(t: String) -> void: ap["nome"] = t)
			caixa_controles.add_child(campo_nome)
			caixa_controles.add_child(rotulo("Sobrenome", 29))
			var campo_sobrenome := LineEdit.new()
			campo_sobrenome.max_length = 28
			campo_sobrenome.text = str(ap["sobrenome"])
			campo_sobrenome.placeholder_text = "Seu sobrenome"
			campo_sobrenome.custom_minimum_size = Vector2(556, 66)
			campo_sobrenome.add_theme_font_size_override("font_size", 30)
			campo_sobrenome.add_theme_color_override("font_color", Color(1, 0.94, 0.82))
			campo_sobrenome.add_theme_stylebox_override("normal", estilo_campo())
			campo_sobrenome.add_theme_stylebox_override("focus", estilo_campo(true))
			campo_sobrenome.text_changed.connect(func(t: String) -> void: ap["sobrenome"] = t)
			caixa_controles.add_child(campo_sobrenome)
			controle_opcoes("Tipo de corpo", "corpo", [["masculino", "Masculino"], ["feminino", "Feminino"]])
			controle_deslizante("Porte (magro ↔ forte)", "porte", 0.0, 1.0)
			controle_deslizante("Altura", "altura", 0.0, 1.0)
			controle_cores("Tom de pele", "pele", EstadoJogo.TONS_PELE)
		"rosto":
			controle_deslizante("Cabeça (fina ↔ larga)", "cabeca")
			controle_deslizante("Testa", "testa")
			controle_deslizante("Mandíbula", "mandibula")
			controle_deslizante("Queixo", "queixo")
			controle_deslizante("Bochechas", "bochechas")
			controle_deslizante("Orelhas", "orelhas")
		"olhos":
			controle_deslizante("Tamanho dos olhos", "olhos_tamanho")
			controle_deslizante("Distância entre os olhos", "olhos_distancia")
			controle_deslizante("Cílios", "cilios")
			controle_cores("Cor dos olhos", "olhos_cor", EstadoJogo.CORES_OLHOS)
		"sobrancelhas":
			controle_deslizante("Grossura", "sobrancelha_grossura")
			controle_deslizante("Altura", "sobrancelha_altura")
		"nariz":
			controle_deslizante("Largura do nariz", "nariz_largura")
			controle_deslizante("Ponta do nariz", "nariz_ponta")
		"boca":
			controle_deslizante("Largura da boca", "boca_largura")
			controle_deslizante("Lábios", "labios")
		"cabelo":
			controle_opcoes("Estilo", "cabelo_estilo",
				[["classico", "Clássico"], ["topete", "Topete"], ["raspado", "Raspado"], ["volume", "Volume"]])
			controle_cores("Cor do cabelo", "cabelo_cor", EstadoJogo.CORES_CABELO)
		"barba":
			if str(ap["corpo"]) == "feminino":
				caixa_controles.add_child(rotulo("Barba vale para o corpo masculino.", 28))
			else:
				controle_opcoes("Barba", "barba", [["nenhuma", "Sem barba"], ["curta", "Curta"]])
			controle_opcoes("Óculos de sol", "oculos", [[true, "Com óculos"], [false, "Sem óculos"]])
		"roupa":
			if str(ap["corpo"]) == "masculino":
				var social := botao("Traje social · camisa branca", 27)
				social.custom_minimum_size.y = 64
				social.pressed.connect(func() -> void:
					ap["roupa_cor"] = 0
					ap["camisa_cor"] = 5
					ap["gravata_cor"] = 0
					aplicar()
					mostrar_categoria("roupa"))
				caixa_controles.add_child(social)
			controle_cores("Cor do terno / blusa", "roupa_cor", EstadoJogo.CORES_ROUPA_CRIADOR)
			if str(ap["corpo"]) != "feminino":
				controle_cores("Cor da camisa", "camisa_cor", EstadoJogo.CORES_ROUPA_CRIADOR)
				controle_cores("Cor da gravata", "gravata_cor", EstadoJogo.CORES_ROUPA_CRIADOR)


func aleatorio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for chave in ["cabeca", "testa", "mandibula", "queixo", "bochechas", "orelhas",
			"olhos_tamanho", "olhos_distancia", "sobrancelha_grossura",
			"sobrancelha_altura", "nariz_largura", "nariz_ponta", "boca_largura", "labios"]:
		ap[chave] = rng.randf_range(-0.7, 0.7)
	ap["porte"] = rng.randf_range(0.25, 0.8)
	ap["altura"] = rng.randf_range(0.3, 0.75)
	ap["pele"] = rng.randi_range(0, EstadoJogo.TONS_PELE.size() - 1)
	ap["cabelo_cor"] = rng.randi_range(0, 5)
	ap["olhos_cor"] = rng.randi_range(0, EstadoJogo.CORES_OLHOS.size() - 1)
	ap["cabelo_estilo"] = ["classico", "topete", "volume"][rng.randi_range(0, 2)]
	aplicar()
	mostrar_categoria(categoria_atual)


func salvar_e_jogar() -> void:
	ap["nome"] = str(ap["nome"]).strip_edges()
	ap["sobrenome"] = str(ap["sobrenome"]).strip_edges()
	if str(ap["nome"]).is_empty():
		mostrar_categoria("geral")
		status_salvar.text = "Digite o nome para continuar."
		return
	botao_salvar.disabled = true
	status_salvar.text = ""
	EstadoJogo.aparencia = ap.duplicate()
	EstadoJogo.criador_visto = true
	EstadoJogo.cor_roupa = EstadoJogo.CORES_ROUPA_CRIADOR[
		clampi(int(ap["roupa_cor"]), 0, EstadoJogo.CORES_ROUPA_CRIADOR.size() - 1)]
	EstadoJogo.salvar()
	var erro := get_tree().change_scene_to_file("res://scenes/cidade3d.tscn")
	if erro != OK:
		status_salvar.text = "Não foi possível abrir a cidade: " + error_string(erro)
		botao_salvar.disabled = false


func voltar() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


var _repousos: Dictionary = {}


func _global_repouso(idx: int) -> Transform3D:
	if _repousos.has(idx):
		return _repousos[idx]
	var g: Transform3D = esqueleto.get_bone_rest(idx)
	var pai := esqueleto.get_bone_parent(idx)
	if pai >= 0:
		g = _global_repouso(pai) * g
	_repousos[idx] = g
	return g


func aplicar_pose_natural() -> void:
	# Bracos relaxados ao lado do corpo + respiracao + cabeca viva (v26)
	var movimentos := [
		["spine_02", Vector3(1, 0, 0), sin(tempo * 1.6) * 0.018],
		["head", Vector3(0, 1, 0), sin(tempo * 0.45) * 0.06],
		["upperarm_l", Vector3(0, 0, 1), -0.46],
		["lowerarm_l", Vector3(1, 0, 0), -0.22 + sin(tempo * 1.6) * 0.02],
		["upperarm_r", Vector3(0, 0, 1), 0.46],
		["lowerarm_r", Vector3(1, 0, 0), -0.22 - sin(tempo * 1.6) * 0.02],
	]
	var desejados: Dictionary = {}
	for mov in movimentos:
		var idx := esqueleto.find_bone(str(mov[0]))
		if idx < 0:
			continue
		var repouso_global := _global_repouso(idx)
		var pai := esqueleto.get_bone_parent(idx)
		var pai_repouso := _global_repouso(pai) if pai >= 0 else Transform3D.IDENTITY
		var pai_global: Transform3D = desejados.get(pai, pai_repouso)
		var base: Transform3D = pai_global * pai_repouso.affine_inverse() * repouso_global
		var giro_b := Basis(mov[1], float(mov[2]))
		var global_desejado := Transform3D(giro_b, base.origin - giro_b * base.origin) * base
		desejados[idx] = global_desejado
		var local := pai_global.affine_inverse() * global_desejado
		esqueleto.set_bone_pose_position(idx, local.origin)
		esqueleto.set_bone_pose_rotation(idx, local.basis.get_rotation_quaternion())

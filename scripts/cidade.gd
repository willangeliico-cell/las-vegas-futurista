extends Control

const MUNDO := Vector2(3840, 2160)
const RAIO_JOGADOR := 34.0

var jogador := Vector2(1920, 1500)
var camera := Vector2.ZERO
var tempo := 0.0
var painel_aberto := false
var dirigindo := false
var carro_pos := Vector2(2490, 980)
var carro_angulo := 0.0
var npcs: Array = []
var toque := {"esquerda": false, "direita": false, "cima": false, "baixo": false}

var hud: Label
var aviso: Label
var painel: PanelContainer
var painel_titulo: Label
var painel_texto: Label
var painel_botoes: VBoxContainer

var locais := [
	{"id": "cassino", "nome": "CASSINO NEON", "rect": Rect2(250, 220, 760, 520), "cor": Color(0.35, 0.05, 0.35), "neon": Color(1, 0.2, 0.65), "porta": Vector2(630, 790)},
	{"id": "roupas", "nome": "LOJA DE ROUPAS", "rect": Rect2(1250, 220, 620, 520), "cor": Color(0.05, 0.2, 0.35), "neon": Color(0.1, 0.85, 1), "porta": Vector2(1560, 790)},
	{"id": "carros", "nome": "CONCESSIONÁRIA", "rect": Rect2(2110, 220, 760, 520), "cor": Color(0.3, 0.18, 0.03), "neon": Color(1, 0.75, 0.15), "porta": Vector2(2490, 790)},
	{"id": "hotel", "nome": "HOTEL AURORA", "rect": Rect2(3110, 220, 520, 520), "cor": Color(0.08, 0.3, 0.25), "neon": Color(0.25, 1, 0.75), "porta": Vector2(3370, 790)},
	{"id": "boate", "nome": "BOATE ECLIPSE", "rect": Rect2(450, 1250, 680, 520), "cor": Color(0.25, 0.03, 0.45), "neon": Color(0.7, 0.3, 1), "porta": Vector2(790, 1210)},
	{"id": "restaurante", "nome": "RESTAURANTE LUXO", "rect": Rect2(2600, 1250, 760, 520), "cor": Color(0.4, 0.08, 0.08), "neon": Color(1, 0.45, 0.2), "porta": Vector2(2980, 1210)},
]


func _ready() -> void:
	randomize()
	for i in range(14):
		npcs.append({
			"pos": Vector2(300 + (i * 263) % 3300, 960 + (i % 2) * 190),
			"dir": 1.0 if i % 2 == 0 else -1.0,
			"cor": Color.from_hsv(fmod(i * 0.17, 1.0), 0.65, 0.9),
			"nome": ["Luna", "Rafa", "Mia", "Enzo", "Sofia", "Leo", "Valen", "Theo"][i % 8],
		})
	if EstadoJogo.retorno_local != "":
		for local in locais:
			if str(local["id"]) == EstadoJogo.retorno_local:
				jogador = local["porta"] + Vector2(0, 90)
		EstadoJogo.retorno_local = ""
	criar_interface()
	atualizar_hud()
	if EstadoJogo.teste_ativo:
		dirigindo = true
		jogador = carro_pos
		aviso.text = "TEST DRIVE: dirija por 60 segundos. Depois você volta à concessionária."
	elif EstadoJogo.carro != "Nenhum":
		aviso.text = "Seu carro está estacionado em frente à concessionária. Chegue perto e aperte INTERAGIR para entrar."
	else:
		aviso.text = "Bem-vindo à cidade. Ande até uma porta brilhante e aperte A / INTERAGIR."


func criar_interface() -> void:
	hud = Label.new()
	hud.position = Vector2(36, 24)
	hud.add_theme_font_size_override("font_size", 34)
	hud.add_theme_color_override("font_color", Color.WHITE)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 3)
	hud.add_theme_constant_override("shadow_offset_y", 3)
	add_child(hud)

	aviso = Label.new()
	aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	aviso.offset_left = 220
	aviso.offset_right = -220
	aviso.offset_top = -96
	aviso.offset_bottom = -34
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 32)
	aviso.add_theme_color_override("font_color", Color(1, 0.95, 0.75))
	aviso.add_theme_color_override("font_shadow_color", Color.BLACK)
	aviso.add_theme_constant_override("shadow_offset_x", 3)
	aviso.add_theme_constant_override("shadow_offset_y", 3)
	add_child(aviso)

	criar_botao_toque("◀", Vector2(40, 850), "esquerda")
	criar_botao_toque("▶", Vector2(250, 850), "direita")
	criar_botao_toque("▲", Vector2(145, 745), "cima")
	criar_botao_toque("▼", Vector2(145, 955), "baixo")

	var interagir := Button.new()
	interagir.text = "INTERAGIR"
	interagir.position = Vector2(1570, 900)
	interagir.size = Vector2(300, 110)
	interagir.focus_mode = Control.FOCUS_NONE
	interagir.add_theme_font_size_override("font_size", 34)
	interagir.pressed.connect(interagir_local)
	add_child(interagir)

	var voltar := Button.new()
	voltar.text = "MENU"
	voltar.position = Vector2(1690, 30)
	voltar.size = Vector2(190, 72)
	voltar.focus_mode = Control.FOCUS_NONE
	voltar.add_theme_font_size_override("font_size", 30)
	voltar.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	add_child(voltar)

	var celular := Button.new()
	celular.text = "CELULAR"
	celular.position = Vector2(1460, 30)
	celular.size = Vector2(210, 72)
	celular.focus_mode = Control.FOCUS_NONE
	celular.add_theme_font_size_override("font_size", 30)
	celular.pressed.connect(abrir_celular)
	add_child(celular)

	painel = PanelContainer.new()
	painel.set_anchors_preset(Control.PRESET_CENTER)
	painel.offset_left = -520
	painel.offset_top = -360
	painel.offset_right = 520
	painel.offset_bottom = 360
	painel.visible = false
	add_child(painel)

	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 42)
	margem.add_theme_constant_override("margin_right", 42)
	margem.add_theme_constant_override("margin_top", 34)
	margem.add_theme_constant_override("margin_bottom", 34)
	painel.add_child(margem)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 22)
	margem.add_child(caixa)

	painel_titulo = Label.new()
	painel_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	painel_titulo.add_theme_font_size_override("font_size", 54)
	painel_titulo.add_theme_color_override("font_color", Color(1, 0.85, 0.25))
	caixa.add_child(painel_titulo)

	painel_texto = Label.new()
	painel_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	painel_texto.add_theme_font_size_override("font_size", 34)
	caixa.add_child(painel_texto)

	painel_botoes = VBoxContainer.new()
	painel_botoes.add_theme_constant_override("separation", 14)
	caixa.add_child(painel_botoes)


func criar_botao_toque(texto: String, pos: Vector2, direcao: String) -> void:
	var b := Button.new()
	b.text = texto
	b.position = pos
	b.size = Vector2(95, 95)
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color(1, 1, 1, 0.75)
	b.add_theme_font_size_override("font_size", 42)
	b.button_down.connect(func() -> void: toque[direcao] = true)
	b.button_up.connect(func() -> void: toque[direcao] = false)
	add_child(b)


func _process(delta: float) -> void:
	tempo += delta
	EstadoJogo.avancar_tempo(delta * 0.012)
	for npc in npcs:
		var pos: Vector2 = npc["pos"]
		pos.x += float(npc["dir"]) * 95.0 * delta
		if pos.x < 180 or pos.x > MUNDO.x - 180:
			npc["dir"] = -float(npc["dir"])
		npc["pos"] = pos
	if EstadoJogo.teste_ativo and not painel_aberto:
		EstadoJogo.teste_tempo -= delta
		if EstadoJogo.teste_tempo <= 0.0:
			encerrar_test_drive()
			return
	if not painel_aberto:
		var direcao := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if toque["esquerda"]:
			direcao.x -= 1
		if toque["direita"]:
			direcao.x += 1
		if toque["cima"]:
			direcao.y -= 1
		if toque["baixo"]:
			direcao.y += 1
		direcao = direcao.limit_length(1.0)
		var velocidade := float(EstadoJogo.carro_velocidade) if dirigindo else 430.0
		mover(direcao * velocidade * delta)
		if dirigindo:
			carro_pos = jogador
			if direcao != Vector2.ZERO:
				carro_angulo = direcao.angle()
		if direcao != Vector2.ZERO:
			EstadoJogo.energia = maxi(0, EstadoJogo.energia - int(delta * 2.0))
	camera.x = clampf(jogador.x - size.x * 0.5, 0, maxf(0, MUNDO.x - size.x))
	camera.y = clampf(jogador.y - size.y * 0.5, 0, maxf(0, MUNDO.y - size.y))
	atualizar_aviso_porta()
	queue_redraw()


func mover(movimento: Vector2) -> void:
	var novo := jogador + Vector2(movimento.x, 0)
	if not bate_em_predio(novo):
		jogador.x = clampf(novo.x, 60, MUNDO.x - 60)
	novo = jogador + Vector2(0, movimento.y)
	if not bate_em_predio(novo):
		jogador.y = clampf(novo.y, 60, MUNDO.y - 60)


func bate_em_predio(pos: Vector2) -> bool:
	for local in locais:
		var r: Rect2 = local["rect"]
		if r.grow(-8).has_point(pos):
			return true
	return false


func local_perto() -> Dictionary:
	for local in locais:
		if jogador.distance_to(local["porta"]) < 150.0:
			return local
	return {}


func atualizar_aviso_porta() -> void:
	if painel_aberto:
		return
	var local := local_perto()
	if not local.is_empty():
		aviso.text = "Você está na porta: " + str(local["nome"]) + "  •  Aperte A / INTERAGIR para entrar"
	elif dirigindo:
		aviso.text = ("TEST DRIVE: " + str(maxi(0, int(EstadoJogo.teste_tempo))) + "s restantes") if EstadoJogo.teste_ativo else "Dirigindo: " + EstadoJogo.carro + "  •  Aperte INTERAGIR longe das portas para sair do carro"
	elif EstadoJogo.carro != "Nenhum" and jogador.distance_to(carro_pos) < 190.0:
		aviso.text = "Seu carro: " + EstadoJogo.carro + "  •  Aperte A / INTERAGIR para entrar"


func _unhandled_input(event: InputEvent) -> void:
	if painel_aberto:
		if event.is_action_pressed("ui_cancel"):
			fechar_painel()
		return
	if event.is_action_pressed("ui_accept"):
		interagir_local()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_E:
		interagir_local()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func interagir_local() -> void:
	if painel_aberto:
		return
	if dirigindo:
		dirigindo = false
		carro_pos = jogador
		jogador += Vector2(0, 130)
		aviso.text = "Você saiu do carro. Ele fica estacionado aqui."
		return
	if EstadoJogo.carro != "Nenhum" and jogador.distance_to(carro_pos) < 190.0:
		dirigindo = true
		jogador = carro_pos
		aviso.text = "Você entrou no " + EstadoJogo.carro + ". Acelera!"
		return
	var local := local_perto()
	if local.is_empty():
		for npc in npcs:
			if jogador.distance_to(npc["pos"]) < 130.0:
				conversar(npc)
				return
		aviso.text = "Chegue perto de uma porta, de uma pessoa ou do seu carro para interagir."
		return
	abrir_local(str(local["id"]))


func abrir_local(id: String) -> void:
	EstadoJogo.local_atual = id
	EstadoJogo.retorno_local = id
	get_tree().change_scene_to_file("res://scenes/interior3d.tscn")


func abrir_celular() -> void:
	var ultimas := "Nenhuma ainda"
	if not EstadoJogo.escolhas.is_empty():
		ultimas = ", ".join(EstadoJogo.escolhas.slice(maxi(0, EstadoJogo.escolhas.size() - 4)))
	mostrar_painel("SEU CELULAR", EstadoJogo.texto_hora() + "
" + EstadoJogo.texto_missao() + "

Dinheiro: $" + str(EstadoJogo.dinheiro) + "  Estilo: " + str(EstadoJogo.estilo) + "  Reputação: " + str(EstadoJogo.reputacao) + "  Energia: " + str(EstadoJogo.energia) + "
Roupa: " + EstadoJogo.roupa + "
Carro: " + EstadoJogo.carro + "
Garagem: " + str(EstadoJogo.carros.size()) + " carro(s)  Guarda-roupa: " + str(EstadoJogo.roupas.size()) + " peça(s)

Escolhas recentes: " + ultimas, [
		["Salvar agora", func() -> void: EstadoJogo.salvar(); mensagem("Jogo salvo com sucesso.")],
		["Testes do jogo", func() -> void: get_tree().change_scene_to_file("res://scenes/testes.tscn")],
		["Voltar ao menu principal", func() -> void: get_tree().change_scene_to_file("res://scenes/main_menu.tscn")],
		["Fechar celular", fechar_painel],
	])


func mostrar_painel(titulo: String, texto: String, opcoes: Array) -> void:
	painel_aberto = true
	painel.visible = true
	painel_titulo.text = titulo
	painel_texto.text = texto
	for filho in painel_botoes.get_children():
		filho.queue_free()
	var primeiro: Button = null
	for opcao in opcoes:
		var b := Button.new()
		b.text = str(opcao[0])
		b.custom_minimum_size = Vector2(900, 76)
		b.add_theme_font_size_override("font_size", 34)
		var acao: Callable = opcao[1]
		b.pressed.connect(acao)
		painel_botoes.add_child(b)
		if primeiro == null:
			primeiro = b
	if primeiro:
		primeiro.grab_focus()


func fechar_painel() -> void:
	painel_aberto = false
	painel.visible = false
	atualizar_hud()
	EstadoJogo.salvar()


func mensagem(texto: String) -> void:
	fechar_painel()
	aviso.text = texto


func sem_dinheiro() -> void:
	mensagem("Você não tem dinheiro suficiente. Tente o cassino ou faça escolhas mais baratas por enquanto.")


func apostar(valor: int) -> void:
	if EstadoJogo.dinheiro < valor:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= valor
	EstadoJogo.energia = maxi(0, EstadoJogo.energia - 6)
	if randf() < 0.46:
		var premio := valor * 2
		EstadoJogo.dinheiro += premio
		EstadoJogo.reputacao += 4
		EstadoJogo.registrar_escolha("Venceu $" + str(premio) + " no cassino")
		mensagem("Você venceu! Ganhou $" + str(premio) + " e a mesa inteira olhou para você.")
	else:
		EstadoJogo.registrar_escolha("Perdeu $" + str(valor) + " no cassino")
		mensagem("Não foi desta vez. Você perdeu $" + str(valor) + ". A cidade cobra caro de quem arrisca.")
	atualizar_hud()


func comprar_roupa(nome: String, preco: int, estilo: int, cor: Color) -> void:
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.roupa = nome
	EstadoJogo.cor_roupa = cor
	EstadoJogo.estilo += estilo
	EstadoJogo.registrar_escolha("Comprou " + nome)
	mensagem("Novo visual: " + nome + ". Seu estilo subiu para " + str(EstadoJogo.estilo) + ".")
	atualizar_hud()


func comprar_carro(nome: String, preco: int, estilo: int) -> void:
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.carro = nome
	EstadoJogo.estilo += estilo
	EstadoJogo.reputacao += 8
	EstadoJogo.registrar_escolha("Comprou " + nome)
	mensagem("Você comprou: " + nome + ". Longe das portas, aperte INTERAGIR para entrar ou sair do carro.")
	atualizar_hud()


func descansar(preco: int, energia: int, estilo: int) -> void:
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.energia = energia
	EstadoJogo.estilo += estilo
	mensagem("Você descansou e acordou pronto para conquistar a cidade.")
	atualizar_hud()


func comer(preco: int, energia: int, estilo: int) -> void:
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.energia = mini(100, EstadoJogo.energia + energia)
	EstadoJogo.estilo += estilo
	mensagem("Jantar maravilhoso. Energia recuperada e moral lá em cima.")
	atualizar_hud()


func vida_social(reputacao: int, gasto_energia: int, texto: String) -> void:
	EstadoJogo.reputacao += reputacao
	EstadoJogo.energia = maxi(0, EstadoJogo.energia - gasto_energia)
	EstadoJogo.registrar_escolha("Fez contatos na boate")
	mensagem(texto + " Reputação +" + str(reputacao) + ".")
	atualizar_hud()


func vida_social_paga() -> void:
	if EstadoJogo.dinheiro < 250:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= 250
	vida_social(20, 12, "A mesa VIP brindou em seu nome. Você virou assunto da noite.")


func atualizar_hud() -> void:
	hud.text = EstadoJogo.texto_hora() + "   " + EstadoJogo.texto_missao() + "\n$ " + str(EstadoJogo.dinheiro) + "   ★ Estilo " + str(EstadoJogo.estilo) + "   ♥ Reputação " + str(EstadoJogo.reputacao) + "   ⚡ Energia " + str(EstadoJogo.energia) + "\nRoupa: " + EstadoJogo.roupa + "   Carro: " + EstadoJogo.carro


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.03, 0.1))
	var fonte := ThemeDB.fallback_font
	# Ruas
	for x in range(0, int(MUNDO.x), 640):
		var px := x - camera.x
		draw_rect(Rect2(px - 70, -camera.y, 140, MUNDO.y), Color(0.08, 0.08, 0.14))
		for y in range(40, int(MUNDO.y), 160):
			draw_rect(Rect2(px - 5, y - camera.y, 10, 74), Color(1, 0.85, 0.3, 0.75))
	for y in [900, 1080]:
		draw_rect(Rect2(-camera.x, y - camera.y, MUNDO.x, 150), Color(0.08, 0.08, 0.14))
		for x in range(40, int(MUNDO.x), 180):
			draw_rect(Rect2(x - camera.x, y + 68 - camera.y, 82, 10), Color(1, 0.85, 0.3, 0.75))
	# Calçadas e prédios
	for local in locais:
		var r: Rect2 = local["rect"]
		var tela := Rect2(r.position - camera, r.size)
		draw_rect(tela.grow(26), Color(0.16, 0.15, 0.24))
		draw_rect(tela, local["cor"])
		draw_rect(tela, local["neon"], false, 8)
		for janela_x in range(int(r.position.x) + 55, int(r.end.x) - 45, 92):
			for janela_y in range(int(r.position.y) + 115, int(r.end.y) - 55, 92):
				var acesa := sin(janela_x * 0.37 + janela_y * 0.91) > -0.25
				draw_rect(Rect2(janela_x - camera.x, janela_y - camera.y, 48, 52), Color(1, 0.82, 0.35, 0.9) if acesa else Color(0.05, 0.08, 0.18))
		draw_string(fonte, tela.position + Vector2(34, 72), str(local["nome"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 48, local["neon"])
		var porta: Vector2 = local["porta"] - camera
		var pulso := 34.0 + sin(tempo * 5.0) * 6.0
		draw_circle(porta, pulso, Color(local["neon"], 0.28))
		draw_circle(porta, 22, local["neon"])
		draw_string(fonte, porta + Vector2(-62, 76), "ENTRAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
	# Palmeiras decorativas
	for i in range(28):
		var pos := Vector2(180 + (i * 397) % 3500, 860 + (i % 3) * 150) - camera
		draw_line(pos, pos + Vector2(0, -72), Color(0.35, 0.2, 0.1), 10)
		for a in range(6):
			var ang := -2.7 + a * 0.55
			draw_line(pos + Vector2(0, -72), pos + Vector2(cos(ang) * 58, -72 + sin(ang) * 38), Color(0.1, 0.75, 0.35), 7)
	for npc in npcs:
		var np: Vector2 = npc["pos"] - camera
		draw_circle(np + Vector2(0, 34), 28, Color(0, 0, 0, 0.3))
		draw_rect(Rect2(np - Vector2(24, 26), Vector2(48, 54)), npc["cor"])
		draw_circle(np + Vector2(0, -44), 21, Color(0.78, 0.55, 0.38))
		draw_string(fonte, np + Vector2(-34, -78), str(npc["nome"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
	if EstadoJogo.carro != "Nenhum" and not dirigindo:
		desenhar_carro(carro_pos - camera, carro_angulo)
	desenhar_jogador()
	desenhar_minimapa()


func desenhar_minimapa() -> void:
	var origem := Vector2(size.x - 430, 120)
	var escala := Vector2(390.0 / MUNDO.x, 220.0 / MUNDO.y)
	draw_rect(Rect2(origem, Vector2(390, 220)), Color(0.02, 0.02, 0.08, 0.82))
	draw_rect(Rect2(origem, Vector2(390, 220)), Color(0.2, 0.85, 1), false, 3)
	for local in locais:
		var r: Rect2 = local["rect"]
		draw_rect(Rect2(origem + r.position * escala, r.size * escala), local["neon"])
	if EstadoJogo.carro != "Nenhum":
		draw_circle(origem + carro_pos * escala, 7, Color(1, 0.85, 0.2))
	draw_circle(origem + jogador * escala, 8, Color.WHITE)


func desenhar_jogador() -> void:
	var pos := jogador - camera
	draw_circle(pos + Vector2(0, 42), 38, Color(0, 0, 0, 0.35))
	if dirigindo:
		desenhar_carro(pos, carro_angulo)
		return
	# Personagem estilizado visto de frente, com a cor da roupa comprada.
	draw_line(pos + Vector2(-16, 22), pos + Vector2(-24, 58), Color(0.05, 0.05, 0.09), 17)
	draw_line(pos + Vector2(16, 22), pos + Vector2(24, 58), Color(0.05, 0.05, 0.09), 17)
	draw_rect(Rect2(pos - Vector2(34, 34), Vector2(68, 66)), EstadoJogo.cor_roupa)
	draw_rect(Rect2(pos - Vector2(10, 34), Vector2(20, 66)), Color(0.95, 0.93, 0.88))
	draw_line(pos + Vector2(-32, -22), pos + Vector2(-55, 24), EstadoJogo.cor_roupa, 16)
	draw_line(pos + Vector2(32, -22), pos + Vector2(55, 24), EstadoJogo.cor_roupa, 16)
	draw_circle(pos + Vector2(0, -58), 27, Color(0.78, 0.55, 0.38))
	draw_arc(pos + Vector2(0, -66), 28, PI, TAU, 24, Color(0.08, 0.05, 0.03), 15)
	draw_rect(Rect2(pos + Vector2(-25, -64), Vector2(50, 12)), Color(0.02, 0.02, 0.04))


func desenhar_carro(pos: Vector2, angulo: float) -> void:
	draw_set_transform(pos, angulo, Vector2.ONE)
	var comprimento := 230.0
	var largura := 104.0
	if EstadoJogo.carro_tipo == "suv":
		comprimento = 240.0
		largura = 122.0
	elif EstadoJogo.carro_tipo == "limousine":
		comprimento = 300.0
		largura = 108.0
	elif EstadoJogo.carro_tipo == "conversivel":
		comprimento = 225.0
		largura = 100.0
	# sombra e carroceria
	draw_rect(Rect2(-comprimento * 0.5, -largura * 0.5 + 12, comprimento, largura), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(-comprimento * 0.5, -largura * 0.5, comprimento, largura), EstadoJogo.carro_cor)
	draw_rect(Rect2(comprimento * 0.28, -largura * 0.42, comprimento * 0.2, largura * 0.84), EstadoJogo.carro_cor.lightened(0.18))
	# cabine / vidros
	if EstadoJogo.carro_tipo == "conversivel":
		draw_rect(Rect2(-comprimento * 0.22, -largura * 0.34, comprimento * 0.4, largura * 0.68), Color(0.45, 0.25, 0.12))
	else:
		draw_rect(Rect2(-comprimento * 0.24, -largura * 0.36, comprimento * 0.46, largura * 0.72), Color(0.05, 0.09, 0.2))
		draw_line(Vector2(-comprimento * 0.02, -largura * 0.36), Vector2(-comprimento * 0.02, largura * 0.36), EstadoJogo.carro_cor, 8)
	# faróis e lanternas
	draw_circle(Vector2(comprimento * 0.5, -largura * 0.3), 11, Color(1, 0.95, 0.7))
	draw_circle(Vector2(comprimento * 0.5, largura * 0.3), 11, Color(1, 0.95, 0.7))
	draw_circle(Vector2(-comprimento * 0.5, -largura * 0.3), 9, Color(1, 0.15, 0.2))
	draw_circle(Vector2(-comprimento * 0.5, largura * 0.3), 9, Color(1, 0.15, 0.2))
	for roda in [Vector2(-comprimento * 0.34, -largura * 0.5), Vector2(comprimento * 0.34, -largura * 0.5), Vector2(-comprimento * 0.34, largura * 0.5), Vector2(comprimento * 0.34, largura * 0.5)]:
		draw_circle(roda, 25, Color(0.02, 0.02, 0.03))
		draw_circle(roda, 11, Color(0.82, 0.86, 0.92))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func encerrar_test_drive() -> void:
	EstadoJogo.teste_ativo = false
	var b := EstadoJogo.backup_carro
	if not b.is_empty():
		EstadoJogo.carro = str(b.get("carro", "Nenhum"))
		EstadoJogo.carro_cor = Color.html(str(b.get("cor", "bf1473")))
		EstadoJogo.carro_velocidade = int(b.get("velocidade", 760))
		EstadoJogo.carro_tipo = str(b.get("tipo", "esportivo"))
	EstadoJogo.local_atual = "carros"
	EstadoJogo.retorno_local = "carros"
	get_tree().change_scene_to_file("res://scenes/interior3d.tscn")


func conversar(npc: Dictionary) -> void:
	var nome := str(npc["nome"])
	mostrar_painel(nome.to_upper(), nome + " sorri para você na avenida. \"Noite bonita para ficar famoso, não acha?\"", [
		["Elogiar e conversar", func() -> void: EstadoJogo.reputacao += 3; EstadoJogo.avancar_tempo(0.25); mensagem(nome + " adorou a conversa. Reputação +3." + EstadoJogo.verificar_missao()); atualizar_hud()],
		["Pedir uma dica da cidade", func() -> void: mensagem(nome + " diz: \"Roupa boa abre portas, carro bom abre a cidade inteira.\"")],
		["Convidar para a boate — $100", func() -> void: convidar(nome)],
		["Encerrar conversa", fechar_painel],
	])


func convidar(nome: String) -> void:
	if EstadoJogo.dinheiro < 100:
		sem_dinheiro()
		return
	EstadoJogo.dinheiro -= 100
	EstadoJogo.reputacao += 8
	EstadoJogo.estilo += 3
	EstadoJogo.avancar_tempo(1.0)
	mensagem("Você e " + nome + " curtiram a boate. Reputação +8, estilo +3." + EstadoJogo.verificar_missao())
	atualizar_hud()

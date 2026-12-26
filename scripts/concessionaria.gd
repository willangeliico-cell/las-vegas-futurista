extends Control

# v28 — Repaginada completa: paleta escura/dourada contida (sem neon saturado).
const OURO: Color = Color(0.85, 0.66, 0.32)
const OURO_CLARO: Color = Color(0.98, 0.86, 0.58)
const CREME: Color = Color(0.93, 0.90, 0.84)
const TEXTO_SUAVE: Color = Color(0.76, 0.74, 0.69)

# Modelos fictícios inspirados em categorias reais de carros de luxo.
# Nomes e logotipos de marcas reais exigiriam licença para publicar no Xbox.
var catalogo := [
	{"nome": "Aurora City Coupé", "inspiracao": "cupê urbano elegante", "preco": 1800, "velocidade": 700, "estilo": 14, "tipo": "esportivo", "cor": Color(0.16, 0.38, 0.72), "descricao": "Bonito, ágil e perfeito para começar a vida de estrela."},
	{"nome": "Vetor GT Vermelho", "inspiracao": "superesportivo italiano", "preco": 4200, "velocidade": 950, "estilo": 34, "tipo": "esportivo", "cor": Color(0.85, 0.05, 0.1), "descricao": "Motor gritando, desenho afiado e presença de outro planeta."},
	{"nome": "Maré Conversível", "inspiracao": "conversível de luxo californiano", "preco": 3600, "velocidade": 820, "estilo": 32, "tipo": "conversivel", "cor": Color(0.95, 0.92, 0.88), "descricao": "Capota aberta, vento no rosto e a avenida inteira olhando."},
	{"nome": "Titan SUV Noir", "inspiracao": "SUV executivo alemão", "preco": 5200, "velocidade": 800, "estilo": 36, "tipo": "suv", "cor": Color(0.05, 0.05, 0.08), "descricao": "Grande, imponente e com interior de primeira classe."},
	{"nome": "Prata Elétrico S", "inspiracao": "sedã elétrico futurista", "preco": 6100, "velocidade": 900, "estilo": 42, "tipo": "esportivo", "cor": Color(0.75, 0.78, 0.82), "descricao": "Silencioso, rapidíssimo e cheio de tecnologia."},
	{"nome": "Neon Roadster X", "inspiracao": "roadster conceito japonês", "preco": 7800, "velocidade": 1020, "estilo": 55, "tipo": "conversivel", "cor": Color(0.52, 0.20, 0.62), "descricao": "Feito para a noite: neon, curvas e coração acelerado."},
	{"nome": "Imperador Limousine", "inspiracao": "limousine de cassino", "preco": 9800, "velocidade": 760, "estilo": 72, "tipo": "limousine", "cor": Color(0.12, 0.1, 0.2), "descricao": "Você não chega a um lugar. Você faz uma entrada."},
	{"nome": "Falcão Hipercarro", "inspiracao": "hipercarro de coleção", "preco": 15000, "velocidade": 1150, "estilo": 95, "tipo": "esportivo", "cor": Color(1, 0.72, 0.1), "descricao": "O topo da cidade. Poucos têm, todos comentam."},
]

var cores := [
	["Original", Color.TRANSPARENT],
	["Vermelho", Color(0.85, 0.05, 0.1)],
	["Azul neon", Color(0.12, 0.42, 0.78)],
	["Rosa neon", Color(0.82, 0.28, 0.52)],
	["Dourado", Color(0.85, 0.64, 0.22)],
	["Preto", Color(0.04, 0.04, 0.06)],
	["Branco", Color(0.95, 0.95, 0.95)],
	["Verde neon", Color(0.18, 0.66, 0.42)],
]

var indice := 0
var indice_cor := 0
var titulo: Label
var info: Label
var status: Label
var botao_comprar: Button
var caixa_extra: VBoxContainer
var turno_rodada := 0
var turno_acertos := 0


func _ready() -> void:
	criar_interface()
	mostrar_carro()


func criar_interface() -> void:
	var painel := PanelContainer.new()
	var estilo_painel_menu := StyleBoxFlat.new()
	estilo_painel_menu.bg_color = Color(0.04, 0.045, 0.06, 0.93)
	estilo_painel_menu.border_color = Color(OURO, 0.45)
	estilo_painel_menu.set_border_width_all(1)
	estilo_painel_menu.set_corner_radius_all(16)
	estilo_painel_menu.shadow_color = Color(0, 0, 0, 0.45)
	estilo_painel_menu.shadow_size = 8
	estilo_painel_menu.shadow_offset = Vector2(0, 3)
	painel.add_theme_stylebox_override("panel", estilo_painel_menu)
	painel.position = Vector2(1080, 70)
	painel.size = Vector2(760, 940)
	add_child(painel)
	var margem := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 34)
	painel.add_child(margem)
	var rolagem := ScrollContainer.new()
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margem.add_child(rolagem)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	caixa.custom_minimum_size = Vector2(692, 0)
	rolagem.add_child(caixa)

	var cabecalho := Label.new()
	cabecalho.text = "CONCESSIONÁRIA AURORA"
	cabecalho.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cabecalho.add_theme_font_size_override("font_size", 40)
	cabecalho.add_theme_color_override("font_color", Color(0.93, 0.78, 0.45))
	cabecalho.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	cabecalho.add_theme_constant_override("shadow_offset_x", 2)
	cabecalho.add_theme_constant_override("shadow_offset_y", 2)
	caixa.add_child(cabecalho)
	var divisor := HSeparator.new()
	var estilo_divisor := StyleBoxFlat.new()
	estilo_divisor.bg_color = Color(OURO, 0.5)
	estilo_divisor.content_margin_top = 1.0
	estilo_divisor.content_margin_bottom = 1.0
	divisor.add_theme_stylebox_override("separator", estilo_divisor)
	caixa.add_child(divisor)

	titulo = Label.new()
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titulo.add_theme_font_size_override("font_size", 46)
	titulo.add_theme_color_override("font_color", CREME)
	caixa.add_child(titulo)

	info = Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 31)
	info.add_theme_color_override("font_color", CREME)
	info.add_theme_constant_override("line_spacing", 6)
	caixa.add_child(info)

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	caixa.add_child(linha)
	linha.add_child(criar_botao("‹ ANTERIOR", func() -> void: trocar(-1), 330))
	linha.add_child(criar_botao("PRÓXIMO ›", func() -> void: trocar(1), 330))

	caixa.add_child(criar_botao("TROCAR COR", trocar_cor, 680))
	caixa.add_child(criar_botao("TEST DRIVE — 60 SEGUNDOS", test_drive, 680))
	botao_comprar = criar_botao("COMPRAR", comprar, 680)
	caixa.add_child(botao_comprar)
	caixa.add_child(criar_botao("MINHA GARAGEM / OFICINA", mostrar_garagem, 680))
	caixa.add_child(criar_botao("EMPREGO NA CONCESSIONÁRIA", mostrar_emprego, 680))
	caixa_extra = VBoxContainer.new()
	caixa_extra.add_theme_constant_override("separation", 12)
	caixa.add_child(caixa_extra)
	caixa.add_child(criar_botao("FECHAR MENU (continuar na loja)" if has_meta("overlay") else "VOLTAR À CIDADE", voltar, 680))

	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 29)
	status.add_theme_color_override("font_color", TEXTO_SUAVE)
	status.add_theme_constant_override("line_spacing", 5)
	caixa.add_child(status)


func criar_botao(texto: String, acao: Callable, largura: int) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(largura, 72)
	b.add_theme_font_size_override("font_size", 31)
	estilo_botao_menu(b)
	b.pressed.connect(acao)
	return b


func carro_atual() -> Dictionary:
	return catalogo[indice]


func cor_escolhida() -> Color:
	if indice_cor == 0:
		return carro_atual()["cor"]
	return cores[indice_cor][1]


func mostrar_carro() -> void:
	var c := carro_atual()
	titulo.text = str(c["nome"])
	var ja_tem := EstadoJogo.carros.has(str(c["nome"]))
	var nivel_carro := nivel_exigido_carro(str(c["nome"]))
	var trava := ""
	if nivel_carro > EstadoJogo.nivel_vida() and not ja_tem:
		trava = "\n\nExclusivo para " + str(EstadoJogo.NIVEIS_VIDA[nivel_carro]["titulo"]) + "+ (você é " + EstadoJogo.titulo_vida() + "). Veja a aba Vida do celular."
	info.text = "Inspirado em: " + str(c["inspiracao"]) + "\n" + str(c["descricao"]) + "\n\nPreço: $" + str(c["preco"]) + " Seu dinheiro: $" + str(EstadoJogo.dinheiro) + " Estilo: +" + str(c["estilo"]) + "\n" + EstadoJogo.texto_desempenho(str(c["nome"])) + "\nCor: " + str(cores[indice_cor][0]) + ("\n\nVocê já tem este carro na garagem." if ja_tem else "") + trava
	botao_comprar.text = "USAR ESTE CARRO" if ja_tem else "COMPRAR POR $" + str(c["preco"])
	status.text = "Carro atual: " + EstadoJogo.carro + "  • Garagem: " + str(EstadoJogo.carros.size()) + " carro(s)"


func trocar(passo: int) -> void:
	indice = wrapi(indice + passo, 0, catalogo.size())
	indice_cor = 0
	mostrar_carro()


func trocar_cor() -> void:
	indice_cor = wrapi(indice_cor + 1, 0, cores.size())
	mostrar_carro()


func aplicar_carro(c: Dictionary, cor: Color) -> void:
	EstadoJogo.carro = str(c["nome"])
	EstadoJogo.carro_cor = cor
	EstadoJogo.carro_velocidade = int(c["velocidade"])
	EstadoJogo.carro_tipo = str(c["tipo"])


func comprar() -> void:
	var c := carro_atual()
	var nome := str(c["nome"])
	if EstadoJogo.carros.has(nome):
		EstadoJogo.detalhe_carro(nome)["cor"] = cor_escolhida().to_html()
		EstadoJogo.usar_carro(nome)
		status.text = "Pronto! O " + nome + " está esperando em frente à concessionária."
		mostrar_carro()
		return
	if nivel_exigido_carro(nome) > EstadoJogo.nivel_vida():
		status.text = "O " + nome + " é exclusivo para " + str(EstadoJogo.NIVEIS_VIDA[nivel_exigido_carro(nome)]["titulo"]) + "+. Suba de nível de vida primeiro."
		return
	if EstadoJogo.dinheiro < int(c["preco"]):
		status.text = "Falta dinheiro: custa $" + str(c["preco"]) + " e você tem $" + str(EstadoJogo.dinheiro) + ". Faça um test drive enquanto junta mais."
		return
	EstadoJogo.dinheiro -= int(c["preco"])
	EstadoJogo.registrar_transacao("Carro: " + nome, -int(c["preco"]))
	EstadoJogo.estilo += int(c["estilo"])
	EstadoJogo.reputacao += 8
	EstadoJogo.carros.append(nome)
	EstadoJogo.registrar_carro_comprado(nome, cor_escolhida())
	EstadoJogo.usar_carro(nome)
	EstadoJogo.registrar_escolha("Comprou " + nome)
	status.text = "Parabéns! Você comprou o " + nome + ". Ele está estacionado em frente à loja: chegue perto e aperte INTERAGIR para entrar."
	mostrar_carro()


func test_drive() -> void:
	EstadoJogo.backup_carro = {
		"carro": EstadoJogo.carro,
		"cor": EstadoJogo.carro_cor.to_html(),
		"velocidade": EstadoJogo.carro_velocidade,
		"tipo": EstadoJogo.carro_tipo,
	}
	aplicar_carro(carro_atual(), cor_escolhida())
	EstadoJogo.teste_ativo = true
	EstadoJogo.teste_tempo = 60.0
	get_tree().change_scene_to_file("res://scenes/cidade3d.tscn")


func mostrar_garagem() -> void:
	limpar_extra()
	titulo.text = "Minha garagem"
	info.text = "Seus carros, dano, combustível e upgrades. Toque num carro para abrir a oficina dele."
	if EstadoJogo.carros.is_empty():
		status.text = "Sua garagem está vazia. Compre seu primeiro carro e ele aparece aqui, com dano, combustível e upgrades próprios."
		return
	status.text = "SUA GARAGEM (" + str(EstadoJogo.carros.size()) + " carro(s)) — toque num carro para usar, consertar, abastecer, pintar, melhorar ou vender:"
	for nome_carro in EstadoJogo.carros:
		var nome := str(nome_carro)
		var det := EstadoJogo.detalhe_carro(nome)
		botao_extra(("› " if nome == EstadoJogo.carro else "") + nome + "  •  combustível " + str(int(float(det["combustivel"]))) + "%  •  dano " + str(int(float(det["dano"]))) + "%",
			func() -> void: mostrar_oficina(nome))


func mostrar_oficina(nome: String) -> void:
	limpar_extra()
	var det := EstadoJogo.detalhe_carro(nome)
	var up: Dictionary = det["upgrades"]
	titulo.text = "Oficina — " + nome
	info.text = EstadoJogo.texto_desempenho(nome) + "\nUpgrades: motor nv." + str(int(up["motor"])) + " • freio nv." + str(int(up["freio"])) + " • pneus nv." + str(int(up["pneus"])) + " • nitro nv." + str(int(up["nitro"])) + "\nRodados: " + str(snappedf(float(det.get("km", 0.0)), 0.1)) + " km  • Seu dinheiro: $" + str(EstadoJogo.dinheiro)
	botao_extra("› Usar este carro", func() -> void:
		EstadoJogo.usar_carro(nome)
		status.text = "Pronto! O " + nome + " é seu carro ativo e espera em frente à concessionária."
		mostrar_carro()
		mostrar_oficina(nome))
	botao_extra("Consertar dano ($" + str(EstadoJogo.custo_conserto(nome)) + ")", func() -> void:
		var resultado := EstadoJogo.consertar_carro(nome)
		mostrar_oficina(nome)
		status.text = resultado + "\n" + status.text)
	botao_extra("Abastecer/recarregar aqui", func() -> void:
		var resultado := EstadoJogo.abastecer_carro(nome)
		mostrar_oficina(nome)
		status.text = resultado + "\n" + status.text)
	botao_extra("Pintura nova ($150) — próxima cor do catálogo", func() -> void:
		indice_cor = wrapi(indice_cor + 1, 0, cores.size())
		if indice_cor == 0:
			indice_cor = 1
		var resultado := EstadoJogo.trocar_cor_carro(nome, cores[indice_cor][1], str(cores[indice_cor][0]))
		mostrar_oficina(nome)
		status.text = resultado + "\n" + status.text)
	for categoria in ["motor", "freio", "pneus", "nitro"]:
		var cat: String = categoria
		var nivel := int(up[cat])
		var custo := EstadoJogo.custo_upgrade(nome, cat)
		var info_up: Dictionary = EstadoJogo.UPGRADES_CARRO[cat]
		botao_extra(str(info_up["nome"]) + " nv." + str(nivel) + ("/3 MÁXIMO" if custo < 0 else " → nv." + str(nivel + 1) + " ($" + str(custo) + ")") + " — " + str(info_up["descricao"]),
			func() -> void:
				var resultado := EstadoJogo.comprar_upgrade(nome, cat)
				mostrar_oficina(nome)
				status.text = resultado + "\n" + status.text)
	botao_extra("Vender por $" + str(EstadoJogo.valor_venda_carro(nome)) + " (valor cai com dano)", func() -> void:
		var resultado := EstadoJogo.vender_carro(nome)
		mostrar_carro()
		mostrar_garagem()
		status.text = resultado)
	botao_extra("← Voltar à garagem", mostrar_garagem)


func nivel_exigido_carro(nome: String) -> int:
	match nome:
		"Titan SUV Noir", "Prata Elétrico S":
			return 2
		"Neon Roadster X", "Imperador Limousine":
			return 3
		"Falcão Hipercarro":
			return 4
	return 0


func limpar_extra() -> void:
	for filho in caixa_extra.get_children():
		filho.queue_free()


func botao_extra(texto: String, acao: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(680, 76)
	b.add_theme_font_size_override("font_size", 28)
	estilo_botao_menu(b)
	b.pressed.connect(acao)
	caixa_extra.add_child(b)


func mostrar_emprego() -> void:
	limpar_extra()
	if EstadoJogo.emprego_atual == "carros":
		status.text = EstadoJogo.texto_emprego()
		botao_extra("› Começar o turno de hoje (3 clientes)", iniciar_turno)
	elif EstadoJogo.emprego_atual == "":
		status.text = "Vaga aberta: " + str(EstadoJogo.EMPREGOS["carros"]["cargos"][0]["titulo"]) + ". Turno 09:00–19:00, salário $" + str(EstadoJogo.EMPREGOS["carros"]["cargos"][0]["salario"]) + " + gorjetas. Carreira com 3 cargos."
		botao_extra("Candidatar-me a esta vaga", func() -> void:
			status.text = EstadoJogo.candidatar("carros")
			mostrar_emprego())
	else:
		status.text = "Você trabalha em outro lugar (" + str(EstadoJogo.cargo_de(EstadoJogo.emprego_atual)["titulo"]) + "). Trocar mantém a carreira antiga guardada."
		botao_extra("Trocar para este emprego", func() -> void:
			status.text = EstadoJogo.candidatar("carros")
			mostrar_emprego())


func iniciar_turno() -> void:
	var problema := EstadoJogo.pode_iniciar_turno("carros")
	if problema != "":
		status.text = problema
		return
	turno_rodada = 0
	turno_acertos = 0
	mostrar_cliente_turno()


func mostrar_cliente_turno() -> void:
	limpar_extra()
	var tarefas: Array = EstadoJogo.TAREFAS_EMPREGO["carros"]
	var tarefa: Array = tarefas[turno_rodada]
	status.text = "TURNO — cliente " + str(turno_rodada + 1) + "/3\n" + str(tarefa[0])
	var opcoes_tarefa: Array = tarefa[1]
	var certa := int(tarefa[2])
	var giro := (EstadoJogo.dia + int(EstadoJogo.carreira("carros")["turnos"]) + turno_rodada) % 3
	for i in range(3):
		var indice_opcao := (i + giro) % 3
		var eh_certa := indice_opcao == certa
		botao_extra(str(opcoes_tarefa[indice_opcao]), func() -> void: responder_cliente(eh_certa))


func responder_cliente(acertou: bool) -> void:
	if acertou:
		turno_acertos += 1
	turno_rodada += 1
	if turno_rodada >= 3:
		limpar_extra()
		status.text = ("Cliente feliz! " if acertou else "Esse não saiu tão feliz... ") + EstadoJogo.concluir_turno("carros", turno_acertos)
		mostrar_carro()
	else:
		mostrar_cliente_turno()
		status.text = ("Cliente feliz! Gorjeta a caminho.\n" if acertou else "Esse não saiu tão feliz...\n") + status.text


func voltar() -> void:
	if has_meta("overlay"):
		var dono = get_meta("dono")
		if dono != null and dono.has_method("fechar_menu"):
			dono.fechar_menu()
			return
	get_tree().change_scene_to_file("res://scenes/cidade3d.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		voltar()


func estilo_botao_menu(b: Button) -> void:
	# v28: botão escuro translúcido, borda dourada fina; foco do gamepad bem claro.
	b.focus_mode = Control.FOCUS_ALL
	for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
		var s := StyleBoxFlat.new()
		match estado:
			"normal":
				s.bg_color = Color(0.07, 0.075, 0.10, 0.88)
				s.border_color = Color(OURO, 0.4)
				s.set_border_width_all(1)
			"hover":
				s.bg_color = Color(0.13, 0.10, 0.05, 0.94)
				s.border_color = Color(OURO, 0.85)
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
		s.content_margin_left = 20.0
		s.content_margin_right = 20.0
		s.content_margin_top = 10.0
		s.content_margin_bottom = 10.0
		s.shadow_color = Color(0, 0, 0, 0.35)
		s.shadow_size = 4
		s.shadow_offset = Vector2(0, 2)
		b.add_theme_stylebox_override(estado, s)
	b.add_theme_color_override("font_color", CREME)
	b.add_theme_color_override("font_hover_color", OURO_CLARO)
	b.add_theme_color_override("font_focus_color", OURO_CLARO)
	b.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.85))
	b.add_theme_color_override("font_disabled_color", TEXTO_SUAVE)

extends Control

# v28 — Repaginada completa: paleta escura/dourada contida (sem neon saturado).
const OURO: Color = Color(0.85, 0.66, 0.32)
const OURO_CLARO: Color = Color(0.98, 0.86, 0.58)
const CREME: Color = Color(0.93, 0.90, 0.84)
const TEXTO_SUAVE: Color = Color(0.76, 0.74, 0.69)

var fundos := {
	"cassino": "res://assets/backgrounds/interior_cassino_futurista.jpg",
	"roupas": "res://assets/backgrounds/interior_loja_roupas_futurista.jpg",
	"hotel": "res://assets/backgrounds/interior_hotel_futurista.jpg",
	"boate": "res://assets/backgrounds/interior_boate_futurista.jpg",
	"restaurante": "res://assets/backgrounds/interior_restaurante_futurista.jpg",
	"eletronicos": "res://assets/backgrounds/interior_loja_roupas_futurista.jpg",
	"joalheria": "res://assets/backgrounds/interior_hotel_futurista.jpg",
	"bicicletas": "res://assets/backgrounds/interior_concessionaria_futurista.jpg",
	"mercado": "res://assets/backgrounds/interior_restaurante_futurista.jpg",
	"barbearia": "res://assets/backgrounds/interior_boate_futurista.jpg",
	"academia": "res://assets/backgrounds/interior_hotel_futurista.jpg",
	"farmacia": "res://assets/backgrounds/interior_loja_roupas_futurista.jpg",
	"floricultura": "res://assets/backgrounds/interior_restaurante_futurista.jpg",
	"livraria": "res://assets/backgrounds/interior_hotel_futurista.jpg",
	"oficina": "res://assets/backgrounds/interior_concessionaria_futurista.jpg",
	"imobiliaria": "res://assets/backgrounds/interior_hotel_futurista.jpg",
}
var nomes := {
	"cassino": "CASSINO NEON",
	"roupas": "LOJA DE ROUPAS",
	"hotel": "HOTEL AURORA",
	"boate": "BOATE ECLIPSE",
	"restaurante": "RESTAURANTE LUXO",
	"eletronicos": "NEON TECH ELETRÔNICOS",
	"joalheria": "JOALHERIA AURORA",
	"bicicletas": "PEDAL NEON BIKES",
	"mercado": "MERCADO 24H DA PRAÇA",
	"barbearia": "BARBEARIA ÔNIX",
	"academia": "ACADEMIA NEON", "farmacia": "FARMÁCIA VIDA 24H",
	"floricultura": "FLORICULTURA LÍRIO", "livraria": "LIVRARIA & MÚSICA PÁGINA",
	"oficina": "OFICINA & LAVA-CAR NEON", "imobiliaria": "IMOBILIÁRIA AURORA",
}
var roupas_catalogo := [
	["Camisa social azul", 180, 8, Color(0.16, 0.32, 0.62)],
	["Terno vinho elegante", 300, 12, Color(0.45, 0.05, 0.16)],
	["Jaqueta de couro", 520, 18, Color(0.16, 0.1, 0.07)],
	["Jaqueta neon futurista", 650, 22, Color(0.10, 0.45, 0.58)],
	["Terno branco de cassino", 950, 30, Color(0.92, 0.9, 0.85)],
	["Terno dourado de estrela", 1500, 40, Color(0.78, 0.58, 0.18)],
	["Smoking diamante", 2600, 58, Color(0.08, 0.12, 0.3)],
]

var local_id := "cassino"
var titulo: Label
var texto: Label
var botoes: VBoxContainer
var status: Label


func _ready() -> void:
	randomize()
	local_id = EstadoJogo.local_atual if nomes.has(EstadoJogo.local_atual) or EstadoJogo.negocios.has(EstadoJogo.local_atual) else "cassino"
	if has_meta("overlay"):
		$Background.visible = false
	elif fundos.has(local_id):
		$Background.texture = load(fundos[local_id])
	criar_interface()
	mostrar_principal()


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
	painel.position = Vector2(1060, 60)
	painel.size = Vector2(800, 960)
	add_child(painel)
	var margem := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 34)
	painel.add_child(margem)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 14)
	margem.add_child(caixa)
	titulo = Label.new()
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 44)
	titulo.add_theme_color_override("font_color", Color(0.93, 0.78, 0.45))
	titulo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	titulo.add_theme_constant_override("shadow_offset_x", 2)
	titulo.add_theme_constant_override("shadow_offset_y", 2)
	caixa.add_child(titulo)
	var divisor := HSeparator.new()
	var estilo_divisor := StyleBoxFlat.new()
	estilo_divisor.bg_color = Color(OURO, 0.5)
	estilo_divisor.content_margin_top = 1.0
	estilo_divisor.content_margin_bottom = 1.0
	divisor.add_theme_stylebox_override("separator", estilo_divisor)
	caixa.add_child(divisor)
	texto = Label.new()
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_size_override("font_size", 31)
	texto.add_theme_color_override("font_color", CREME)
	texto.add_theme_constant_override("line_spacing", 6)
	caixa.add_child(texto)
	botoes = VBoxContainer.new()
	botoes.add_theme_constant_override("separation", 12)
	caixa.add_child(botoes)
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 28)
	status.add_theme_color_override("font_color", TEXTO_SUAVE)
	status.add_theme_constant_override("line_spacing", 5)
	caixa.add_child(status)


func resumo() -> String:
	return EstadoJogo.texto_hora() + "  •  $" + str(EstadoJogo.dinheiro) + "  •  " + str(EstadoJogo.fichas) + " fichas" + "  • Estilo " + str(EstadoJogo.estilo) + "  • Reputação " + str(EstadoJogo.reputacao) + "  • Energia " + str(EstadoJogo.energia) + "\n" + EstadoJogo.texto_missao()


func montar(descricao: String, opcoes: Array) -> void:
	titulo.text = EstadoJogo.nome_negocio(local_id).to_upper() + " (SEU NEGÓCIO)" if EstadoJogo.negocios.has(local_id) else nomes[local_id]
	texto.text = descricao
	for filho in botoes.get_children():
		filho.queue_free()
	var primeiro: Button = null
	for opcao in opcoes:
		var b := Button.new()
		b.text = str(opcao[0])
		if has_meta("overlay") and b.text.begins_with("Sair"):
			b.text = "Fechar menu (continuar no local)"
		b.custom_minimum_size = Vector2(720, 62)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 28)
		estilo_botao_menu(b)
		var acao: Callable = opcao[1]
		b.pressed.connect(acao)
		botoes.add_child(b)
		if primeiro == null:
			primeiro = b
	status.text = resumo()
	if primeiro:
		primeiro.grab_focus()


func sair() -> void:
	EstadoJogo.salvar()
	if has_meta("overlay"):
		var dono = get_meta("dono")
		if dono != null and dono.has_method("fechar_menu"):
			dono.fechar_menu()
			return
	get_tree().change_scene_to_file("res://scenes/cidade3d.tscn")


func mostrar_principal() -> void:
	if EstadoJogo.negocios.has(local_id):
		mostrar_negocio_proprio()
		return
	match local_id:
		"cassino":
			montar("Mesas brilhando e fichas voando. Aqui se joga com FICHAS: compre no balcão, jogue e troque de volta quando sair.\nSuas fichas: " + str(EstadoJogo.fichas) + "  • Limite por aposta (" + EstadoJogo.titulo_vida() + "): " + str(EstadoJogo.limite_aposta_cassino()) + "  • Jackpot: " + str(EstadoJogo.jackpot) + ("\nEVENTO: fichas dobradas! Prêmios em dobro até às 23:30." if not EstadoJogo.evento_ativo_no_local("cassino").is_empty() else ""), [
				["Balcão de fichas (comprar / trocar)", mostrar_fichas],
				["Pôquer de 5 cartas (com troca)", func() -> void: mostrar_aposta("poquer")],
				["♠ Blackjack (pedir / parar / dobrar)", func() -> void: mostrar_aposta("blackjack")],
				["Roleta completa (cor, par, dúzia, número)", func() -> void: mostrar_aposta("roleta")],
				["Caça-níqueis (jackpot progressivo)", func() -> void: mostrar_aposta("slots")],
				["Emprego no cassino (carreira)", func() -> void: mostrar_emprego()],
				["Sair do cassino", sair],
			])
		"roupas":
			var opcoes: Array = [["Emprego na loja (carreira)", func() -> void: mostrar_emprego()]]
			var liquidacao := not EstadoJogo.evento_ativo_no_local("roupas").is_empty()
			for roupa in roupas_catalogo:
				var r: Array = roupa
				var preco_rotulo := preco_final_roupa(r, liquidacao)
				var rotulo := str(r[0]) + " — $" + str(preco_rotulo) + (" -40%" if liquidacao else "") + " (estilo +" + str(r[2]) + ")"
				if EstadoJogo.roupas.has(str(r[0])):
					rotulo = "VESTIR: " + str(r[0])
				elif nivel_exigido_roupa(str(r[0])) > EstadoJogo.nivel_vida():
					rotulo = str(r[0]) + " — exclusivo " + str(EstadoJogo.NIVEIS_VIDA[nivel_exigido_roupa(str(r[0]))]["titulo"]) + "+"
				opcoes.append([rotulo, func() -> void: comprar_roupa(r)])
			opcoes.append(["Sair da loja", sair])
			montar("Roupa boa abre portas nesta cidade. Seu guarda-roupa tem " + str(EstadoJogo.roupas.size()) + " peça(s)." + ("\nEVENTO: liquidação! 40% de desconto até às 18:00." if liquidacao else ""), opcoes)
		"hotel":
			montar("Silêncio, perfume caro e uma cama que abraça. Descansar também é estratégia.", [
				["Dormir até de manhã — $150, acorda 08:00", func() -> void: descansar(150, 3)],
				["Suíte de luxo — $600, estilo +15", func() -> void: descansar(600, 15)],
				["Emprego no hotel (carreira)", func() -> void: mostrar_emprego()],
				["Moradia: apartamento e cobertura", mostrar_moradia],
				["Sair do hotel", sair],
			])
		"boate":
			var opcoes_boate: Array = []
			if not EstadoJogo.evento_ativo_no_local("boate").is_empty():
				opcoes_boate.append(["Entrar na Festa VIP (reputação 25+)", func() -> void: resultado(EstadoJogo.participar_evento("vip"))])
			opcoes_boate.append_array([
				["Dançar e conhecer pessoas", func() -> void: social(0, 8, 18)],
				["Mesa VIP — $250, reputação +20", func() -> void: social(250, 20, 12)],
				["Emprego na boate (carreira)", func() -> void: mostrar_emprego()],
				["Sair da boate", sair],
			])
			montar("Música alta, luz neon e a cidade inteira querendo ser vista aqui." + ("\nEVENTO: festa VIP acontecendo agora!" if not EstadoJogo.evento_ativo_no_local("boate").is_empty() else ""), opcoes_boate)
		"restaurante":
			montar("Cheiro de comida boa e vista para a avenida. Comer bem muda o humor da noite.", [
				["Jantar simples — $80", func() -> void: comer(80, 35, 2)],
				["Chef famoso — $350, estilo +12", func() -> void: comer(350, 70, 12)],
				["Emprego no restaurante (carreira)", func() -> void: mostrar_emprego()],
				["Sair do restaurante", sair],
			])
		_:
			mostrar_loja_nova()


func resultado(msg: String) -> void:
	EstadoJogo.energia_frac = float(EstadoJogo.energia)
	EstadoJogo.salvar()
	mostrar_principal()
	status.text = msg + EstadoJogo.verificar_missao() + "\n" + resumo()


func sem_dinheiro(preco: int) -> void:
	resultado("Você precisa de $" + str(preco) + " e tem $" + str(EstadoJogo.dinheiro) + ". Trabalhe um turno ou escolha algo mais barato.")


func poquer(aposta: int) -> void:
	if EstadoJogo.dinheiro < aposta:
		sem_dinheiro(aposta)
		return
	EstadoJogo.dinheiro -= aposta
	EstadoJogo.registrar_transacao("Aposta no pôquer", -aposta)
	EstadoJogo.apostas += 1
	EstadoJogo.energia = maxi(0, EstadoJogo.energia - 6)
	EstadoJogo.avancar_tempo(0.5)
	var minha := randi_range(2, 14)
	var dele := randi_range(2, 14)
	var nomes_cartas := {11: "Valete", 12: "Dama", 13: "Rei", 14: "Ás"}
	var minha_txt: String = nomes_cartas.get(minha, str(minha))
	var dele_txt: String = nomes_cartas.get(dele, str(dele))
	var dobro := 2 if not EstadoJogo.evento_ativo_no_local("cassino").is_empty() else 1
	if minha > dele:
		EstadoJogo.dinheiro += aposta * 2 * dobro
		EstadoJogo.registrar_transacao("Prêmio do pôquer", aposta * 2 * dobro)
		EstadoJogo.reputacao += 4
		EstadoJogo.registrar_escolha("Venceu no pôquer")
		resultado("Sua carta: " + minha_txt + " contra " + dele_txt + ". Você venceu e ganhou $" + str(aposta * 2 * dobro) + "!" + (" Fichas dobradas!" if dobro == 2 else ""))
	elif minha == dele:
		EstadoJogo.dinheiro += aposta
		resultado("Empate: " + minha_txt + " contra " + dele_txt + ". Sua aposta voltou.")
	else:
		EstadoJogo.registrar_escolha("Perdeu no pôquer")
		resultado("Sua carta: " + minha_txt + " contra " + dele_txt + ". Você perdeu $" + str(aposta) + ".")


func roleta(vermelho: bool) -> void:
	if EstadoJogo.dinheiro < 100:
		sem_dinheiro(100)
		return
	EstadoJogo.dinheiro -= 100
	EstadoJogo.registrar_transacao("Aposta na roleta", -100)
	EstadoJogo.apostas += 1
	EstadoJogo.avancar_tempo(0.4)
	var numero := randi_range(0, 36)
	var saiu_vermelho := numero != 0 and numero % 2 == 1
	var dobro_roleta := 2 if not EstadoJogo.evento_ativo_no_local("cassino").is_empty() else 1
	if numero != 0 and saiu_vermelho == vermelho:
		EstadoJogo.dinheiro += 200 * dobro_roleta
		EstadoJogo.registrar_transacao("Prêmio da roleta", 200 * dobro_roleta)
		EstadoJogo.reputacao += 3
		resultado("Caiu o " + str(numero) + " " + ("vermelho" if saiu_vermelho else "preto") + ". Você ganhou $" + str(200 * dobro_roleta) + "!" + (" Fichas dobradas!" if dobro_roleta == 2 else ""))
	else:
		resultado("Caiu o " + str(numero) + ". A roleta ficou com seus $100.")


func comprar_roupa(r: Array) -> void:
	var nome := str(r[0])
	if EstadoJogo.roupas.has(nome):
		EstadoJogo.roupa = nome
		EstadoJogo.cor_roupa = r[3]
		resultado("Você vestiu: " + nome + ".")
		return
	if nivel_exigido_roupa(nome) > EstadoJogo.nivel_vida():
		resultado(nome + " é exclusivo para " + str(EstadoJogo.NIVEIS_VIDA[nivel_exigido_roupa(nome)]["titulo"]) + "+. Suba de nível de vida (veja no celular, aba Vida).")
		return
	var preco_roupa := preco_final_roupa(r, not EstadoJogo.evento_ativo_no_local("roupas").is_empty())
	if EstadoJogo.dinheiro < preco_roupa:
		sem_dinheiro(preco_roupa)
		return
	EstadoJogo.dinheiro -= preco_roupa
	EstadoJogo.registrar_transacao("Roupa: " + nome, -preco_roupa)
	EstadoJogo.estilo += int(r[2])
	EstadoJogo.roupas.append(nome)
	EstadoJogo.roupa = nome
	EstadoJogo.cor_roupa = r[3]
	EstadoJogo.avancar_tempo(0.5)
	EstadoJogo.registrar_escolha("Comprou " + nome)
	resultado("Novo visual: " + nome + ". Estilo agora é " + str(EstadoJogo.estilo) + ".")


func descansar(preco_base: int, estilo: int) -> void:
	var preco := EstadoJogo.preco_com_desconto(preco_base)
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro(preco)
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.registrar_transacao("Hotel Aurora: dormir", -preco)
	EstadoJogo.estilo += estilo
	if not EstadoJogo.escolhas.has("Descansou no hotel"):
		EstadoJogo.escolhas.append("Descansou no hotel")
	var acordou := EstadoJogo.dormir_ate_manha()
	resultado("Você dormiu como um rei. " + acordou)


func comer(preco: int, energia: int, estilo: int) -> void:
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro(preco)
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.registrar_transacao("Restaurante Luxo", -preco)
	EstadoJogo.energia = mini(100, EstadoJogo.energia + energia)
	EstadoJogo.energia_frac = float(EstadoJogo.energia)
	EstadoJogo.necessidades["fome"] = 100.0
	EstadoJogo.ajustar_necessidade("conforto", 20.0)
	EstadoJogo.estilo += estilo
	EstadoJogo.avancar_tempo(1.0)
	if not EstadoJogo.escolhas.has("Jantou no restaurante"):
		EstadoJogo.escolhas.append("Jantou no restaurante")
	resultado("Jantar maravilhoso. Energia e moral lá em cima.")


func social(preco: int, reputacao: int, gasto: int) -> void:
	if EstadoJogo.dinheiro < preco:
		sem_dinheiro(preco)
		return
	EstadoJogo.dinheiro -= preco
	if preco > 0:
		EstadoJogo.registrar_transacao("Boate Eclipse", -preco)
	EstadoJogo.mudar_reputacao(reputacao)
	EstadoJogo.energia = maxi(0, EstadoJogo.energia - gasto)
	EstadoJogo.energia_frac = float(EstadoJogo.energia)
	EstadoJogo.necessidades["diversao"] = 100.0
	EstadoJogo.ajustar_necessidade("social", 40.0)
	EstadoJogo.avancar_tempo(1.5)
	EstadoJogo.registrar_escolha("Fez contatos na boate")
	resultado("A noite rendeu contatos e olhares. Reputação +" + str(reputacao) + ".")


func trabalhar(pagamento: int, gasto: int, reputacao: int) -> void:
	if EstadoJogo.energia < gasto:
		resultado("Você está cansado demais para trabalhar. Descanse ou coma algo antes.")
		return
	EstadoJogo.dinheiro += pagamento
	EstadoJogo.energia -= gasto
	EstadoJogo.reputacao += reputacao
	EstadoJogo.trabalhos += 1
	EstadoJogo.avancar_tempo(3.0)
	EstadoJogo.registrar_escolha("Trabalhou e ganhou $" + str(pagamento))
	resultado("Turno concluído: +$" + str(pagamento) + ". Vida de estrela também se constrói trabalhando.")


func nivel_exigido_roupa(nome: String) -> int:
	match nome:
		"Terno dourado de estrela":
			return 2
		"Smoking diamante":
			return 4
	return 0


func preco_final_roupa(r: Array, liquidacao: bool) -> int:
	var preco := int(r[1])
	if liquidacao:
		preco = int(round(float(preco) * 0.6))
	return EstadoJogo.preco_com_desconto(preco)


func mesa_vip() -> void:
	if EstadoJogo.esta_barrado():
		resultado("Barrado da mesa VIP depois do escândalo, até o dia " + str(EstadoJogo.barrado_ate_dia + 1) + ". Recupere a reputação com boas ações (celular, aba Vida).")
		return
	if EstadoJogo.nivel_vida() < 2:
		resultado("A mesa VIP é para nível Respeitado+. Você é " + EstadoJogo.titulo_vida() + " — suba reputação, estilo e patrimônio (celular, aba Vida).")
		return
	iniciar_jogo("poquer", 1000)



# ----- Cassino com fichas e lojas novas (v18) -----

var aposta_atual := 100
var mao_jogador: Array = []
var mao_adversario: Array = []
var bj_mao: Array = []
var bj_dealer: Array = []
var bj_aposta := 0
var bj_baralho_usadas: Array = []

func mostrar_fichas() -> void:
	var opcoes: Array = []
	for valor in [100, 500, 1000]:
		var v: int = valor
		opcoes.append(["Comprar " + str(v) + " fichas — $" + str(v), func() -> void: resultado(EstadoJogo.comprar_fichas(v))])
	opcoes.append(["Trocar todas as fichas por dinheiro (" + str(EstadoJogo.fichas) + ")", func() -> void: resultado(EstadoJogo.sacar_fichas(EstadoJogo.fichas))])
	opcoes.append(["← Voltar às mesas", mostrar_principal])
	montar("BALCÃO DE FICHAS\n\nDinheiro: $" + str(EstadoJogo.dinheiro) + "  • Fichas: " + str(EstadoJogo.fichas) + "\nLimite por aposta no seu nível (" + EstadoJogo.titulo_vida() + "): " + str(EstadoJogo.limite_aposta_cassino()) + " fichas.\nFicha vale $1 na troca de volta.", opcoes)

func mostrar_aposta(jogo: String) -> void:
	var nomes_jogo := {"poquer": "PÔQUER DE 5 CARTAS\nVocê recebe 5 cartas, pode trocar as fracas uma vez e enfrenta a mão do adversário. Vence a melhor mão (par, trinca, sequência, flush...). Prêmio: 2x a aposta.",
		"blackjack": "♠ BLACKJACK\nChegue perto de 21 sem estourar. Pedir carta, parar ou dobrar a aposta por uma última carta. Blackjack natural paga 3:2.",
		"roleta": "ROLETA COMPLETA\nVermelho/preto e par/ímpar pagam 2x, dúzias pagam 3x e número exato paga 36x. Zero é verde e a casa agradece.",
		"slots": "CAÇA-NÍQUEIS\nPar paga 2x, três iguais pagam 10x e 777 leva o JACKPOT progressivo: " + str(EstadoJogo.jackpot) + " fichas!"}
	var opcoes: Array = []
	for valor in [25, 50, 100, 250, 500, 1000]:
		if valor > EstadoJogo.limite_aposta_cassino():
			continue
		var v: int = valor
		opcoes.append(["Apostar " + str(v) + " fichas", func() -> void: iniciar_jogo(jogo, v)])
	opcoes.append(["Comprar fichas primeiro", mostrar_fichas])
	opcoes.append(["← Voltar", mostrar_principal])
	montar(str(nomes_jogo[jogo]) + "\n\nSuas fichas: " + str(EstadoJogo.fichas), opcoes)

func iniciar_jogo(jogo: String, aposta: int) -> void:
	var erro := EstadoJogo.validar_aposta_fichas(aposta)
	if erro != "":
		resultado(erro)
		return
	aposta_atual = aposta
	match jogo:
		"poquer":
			var cartas := EstadoJogo.sortear_cartas(10)
			mao_jogador = cartas.slice(0, 5)
			mao_adversario = cartas.slice(5, 10)
			mostrar_mao_poquer()
		"blackjack":
			EstadoJogo.fichas -= aposta
			bj_aposta = aposta
			var cartas_bj := EstadoJogo.sortear_cartas(4)
			bj_mao = [cartas_bj[0], cartas_bj[2]]
			bj_dealer = [cartas_bj[1], cartas_bj[3]]
			bj_baralho_usadas = cartas_bj.duplicate()
			EstadoJogo.salvar()
			if EstadoJogo.valor_blackjack(bj_mao) == 21:
				fechar_blackjack()
			else:
				mostrar_blackjack()
		"roleta":
			mostrar_roleta_opcoes()
		"slots":
			resultado(EstadoJogo.jogar_caca_niquel(aposta))

func mostrar_mao_poquer() -> void:
	var avaliacao := EstadoJogo.avaliar_mao_poquer(mao_jogador)
	montar("Sua mão: " + EstadoJogo.texto_mao(mao_jogador) + " (" + str(avaliacao[2]) + ")\nAposta: " + str(aposta_atual) + " fichas. Trocar as cartas fracas (menores que 10 e fora de par) ou manter?", [
		["Trocar as cartas fracas", trocar_cartas_poquer],
		["Manter a mão e revelar", func() -> void: resultado(EstadoJogo.resolver_poquer(mao_jogador, mao_adversario, aposta_atual))],
		["Desistir (sem apostar)", mostrar_principal],
	])

func trocar_cartas_poquer() -> void:
	var valores: Array = []
	for carta in mao_jogador:
		valores.append(int(carta) % 100)
	var usadas: Array = mao_jogador.duplicate()
	usadas.append_array(mao_adversario)
	var novas: Array = []
	for i in range(mao_jogador.size()):
		var v := int(mao_jogador[i]) % 100
		if v < 10 and valores.count(v) == 1:
			novas.append(i)
	if novas.is_empty():
		resultado("Sua mão já está forte — nenhuma carta fraca para trocar.\n" + EstadoJogo.resolver_poquer(mao_jogador, mao_adversario, aposta_atual))
		return
	var sorteadas := EstadoJogo.sortear_cartas(novas.size(), usadas)
	for j in range(novas.size()):
		mao_jogador[novas[j]] = sorteadas[j]
	resultado("Você trocou " + str(novas.size()) + " carta(s).\n" + EstadoJogo.resolver_poquer(mao_jogador, mao_adversario, aposta_atual))

func mostrar_blackjack() -> void:
	var meu := EstadoJogo.valor_blackjack(bj_mao)
	montar("♠ BLACKJACK — aposta " + str(bj_aposta) + " fichas\n\nSua mão: " + EstadoJogo.texto_mao(bj_mao) + " = " + str(meu) + "\nDealer mostra: " + EstadoJogo.nome_carta(int(bj_dealer[0])) + " + carta virada", [
		["Pedir carta", pedir_carta_blackjack],
		["Parar", fechar_blackjack],
		["Dobrar a aposta e receber 1 carta", dobrar_blackjack],
	])

func pedir_carta_blackjack() -> void:
	var nova := EstadoJogo.sortear_cartas(1, bj_baralho_usadas)
	bj_mao.append(nova[0])
	bj_baralho_usadas.append(nova[0])
	if EstadoJogo.valor_blackjack(bj_mao) >= 21:
		fechar_blackjack()
	else:
		mostrar_blackjack()

func dobrar_blackjack() -> void:
	if EstadoJogo.fichas < bj_aposta:
		resultado("Você precisa de mais " + str(bj_aposta) + " fichas para dobrar (tem " + str(EstadoJogo.fichas) + "). A mão continua: peça ou pare.")
		mostrar_blackjack()
		return
	EstadoJogo.fichas -= bj_aposta
	bj_aposta *= 2
	var nova := EstadoJogo.sortear_cartas(1, bj_baralho_usadas)
	bj_mao.append(nova[0])
	bj_baralho_usadas.append(nova[0])
	fechar_blackjack()

func fechar_blackjack() -> void:
	while EstadoJogo.valor_blackjack(bj_dealer) < 17 and EstadoJogo.valor_blackjack(bj_mao) <= 21:
		var nova := EstadoJogo.sortear_cartas(1, bj_baralho_usadas)
		bj_dealer.append(nova[0])
		bj_baralho_usadas.append(nova[0])
	resultado(EstadoJogo.resolver_blackjack(bj_mao, bj_dealer, bj_aposta))

func mostrar_roleta_opcoes() -> void:
	montar("ROLETA — aposta de " + str(aposta_atual) + " fichas. Onde vai cair a bolinha?", [
		["● Vermelho (paga 2x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("vermelho", aposta_atual))],
		["● Preto (paga 2x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("preto", aposta_atual))],
		["Par (paga 2x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("par", aposta_atual))],
		["Ímpar (paga 2x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("impar", aposta_atual))],
		["1ª dúzia 1–12 (paga 3x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("duzia1", aposta_atual))],
		["2ª dúzia 13–24 (paga 3x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("duzia2", aposta_atual))],
		["3ª dúzia 25–36 (paga 3x)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("duzia3", aposta_atual))],
		["Número da sorte: 7 (paga 36x!)", func() -> void: resultado(EstadoJogo.jogar_roleta_completa("numero", aposta_atual, 7))],
		["← Voltar", mostrar_principal],
	])

func mostrar_loja_nova() -> void:
	var descricoes := {
		"eletronicos": "Telas, fones e o celular que comanda a cidade. Celular melhor = táxi e ônibus mais baratos pelo app.",
		"joalheria": "Ouro, prata e pedra neon. Aqui estilo se compra por grama — e todo mundo repara.",
		"bicicletas": "Bike tradicional, elétrica e acessórios. Comprou, estaciona na porta e pedala pela cidade inteira.",
		"mercado": "Aberto 24h. Lanches para a mochila: coma pelo celular quando a energia apertar.",
		"barbearia": "Navalha, máquina e conversa boa. Visual novo, estilo na hora.",
		"academia": "Esteiras de frente para a avenida, pesos cromados e música alta. Treine 1x por dia ou assine o plano mensal.",
		"farmacia": "Aberta 24h: vitaminas, kits de energia e bem-estar para guardar na mochila e usar quando quiser.",
		"floricultura": "Rosas neon, orquídeas e cestas de presente. Um presente certo abre coração — inclusive o da Luna.",
		"livraria": "Livros, vinis e violões. Cultura também é estilo nesta cidade.",
		"oficina": "Revisão de bike, lava-car e funilaria leve. Seu veículo sai daqui como novo.",
		"imobiliaria": "Apartamentos na avenida e a Cobertura Neon. Veja moradias, seguro e decoração — e trabalhe de corretor.",
	}
	var opcoes: Array = []
	for item in EstadoJogo.LOJAS_NOVAS.get(local_id, []):
		var it: Dictionary = item
		var id_item := str(it["id"])
		var preco := EstadoJogo.preco_loja(local_id, it)
		var preco_txt := "grátis (plano)" if preco == 0 else "$" + str(preco)
		if preco > 0 and preco != int(it["preco"]):
			preco_txt += " (de $" + str(int(it["preco"])) + ")"
		var rotulo := str(it["nome"]) + " — " + preco_txt + "
" + str(it["descricao"])
		if EstadoJogo.inventario.has(id_item) and not EstadoJogo.item_repetivel(local_id, it):
			rotulo = "✓ " + str(it["nome"]) + " (você já tem)"
		opcoes.append([rotulo, func() -> void: resultado(EstadoJogo.comprar_item_loja(local_id, id_item))])
		if not EstadoJogo.item_repetivel(local_id, it) and int(it["preco"]) >= 600 and not EstadoJogo.inventario.has(id_item):
			opcoes.append(["Encomendar " + str(it["nome"]) + " para casa (+$40, chega amanhã)", func() -> void: resultado(EstadoJogo.encomendar_item(local_id, id_item))])
	if local_id == "bicicletas" and EstadoJogo.bike_tipo != "":
		opcoes.append(["Recarregar bateria da e-bike — $30", func() -> void:
			if EstadoJogo.dinheiro < 30:
				resultado("Você precisa de $30 para recarregar.")
			else:
				EstadoJogo.dinheiro -= 30
				EstadoJogo.bike_bateria = 100.0
				EstadoJogo.registrar_transacao("Pedal Neon: recarga e-bike", -30)
				resultado("Bateria da e-bike cheia (100%).")])
	if local_id == "imobiliaria":
		opcoes.append(["Ver/alugar apartamento e Cobertura Neon", func() -> void: mostrar_moradia()])
	if EstadoJogo.EMPREGOS.has(local_id):
		var cargo_txt := str(EstadoJogo.cargo_de(local_id)["titulo"]) if EstadoJogo.emprego_atual == local_id else "carreira nesta loja"
		opcoes.append(["Emprego: " + cargo_txt, func() -> void: mostrar_emprego()])
	opcoes.append(["Sair da loja", sair])
	var texto := str(descricoes.get(local_id, "Bem-vindo!")) + "
Horário: " + EstadoJogo.texto_horario(local_id) + "."
	texto += "
" + EstadoJogo.texto_promocao(local_id) + "
" + EstadoJogo.texto_fidelidade(local_id)
	if local_id == "academia":
		texto += "
Plano mensal: " + ("ativo até o dia " + str(EstadoJogo.plano_academia_ate) if EstadoJogo.plano_academia_ate >= EstadoJogo.dia else "inativo") + "  • Treinos: " + str(EstadoJogo.treinos)
	if local_id == "imobiliaria":
		texto += "
" + EstadoJogo.texto_moradia()
	montar(texto, opcoes)

# ----- Emprego e carreira (v16) -----

var turno_rodada := 0
var turno_acertos := 0


func mostrar_emprego() -> void:
	var opcoes: Array = []
	var descricao := ""
	if EstadoJogo.emprego_atual == local_id:
		descricao = EstadoJogo.texto_emprego()
		opcoes.append(["› Começar o turno de hoje (3 clientes)", func() -> void: iniciar_turno()])
	elif EstadoJogo.emprego_atual == "":
		descricao = "Vaga aberta: " + str(EstadoJogo.EMPREGOS[local_id]["cargos"][0]["titulo"]) + ".\nTurno das %02d:00 às %02d:00, salário $" % [int(EstadoJogo.EMPREGOS[local_id]["turno"][0]), int(EstadoJogo.EMPREGOS[local_id]["turno"][1])] + str(EstadoJogo.EMPREGOS[local_id]["cargos"][0]["salario"]) + " + gorjetas por cliente feliz.\nCarreira com 3 cargos: XP e turnos sobem você."
		opcoes.append(["Candidatar-me a esta vaga", func() -> void: resultado(EstadoJogo.candidatar(local_id))])
	else:
		descricao = "Você trabalha em outro lugar (" + str(EstadoJogo.cargo_de(EstadoJogo.emprego_atual)["titulo"]) + ").\nTrocar para cá mantém sua carreira antiga guardada."
		opcoes.append(["Trocar para este emprego", func() -> void: resultado(EstadoJogo.candidatar(local_id))])
	opcoes.append(["← Voltar", mostrar_principal])
	montar(descricao, opcoes)


func iniciar_turno() -> void:
	var problema := EstadoJogo.pode_iniciar_turno(local_id)
	if problema != "":
		resultado(problema)
		return
	turno_rodada = 0
	turno_acertos = 0
	mostrar_cliente_turno()


func mostrar_cliente_turno() -> void:
	var tarefas: Array = EstadoJogo.TAREFAS_EMPREGO[local_id]
	if turno_rodada >= tarefas.size():
		resultado(EstadoJogo.concluir_turno(local_id, turno_acertos))
		return
	var tarefa: Array = tarefas[turno_rodada]
	var opcoes_tarefa: Array = tarefa[1]
	var certa := int(tarefa[2])
	# Gira a ordem das opcoes conforme o dia/turnos para nao decorar a posicao
	var giro := (EstadoJogo.dia + int(EstadoJogo.carreira(local_id)["turnos"]) + turno_rodada) % 3
	var opcoes: Array = []
	for i in range(3):
		var indice_opcao := (i + giro) % 3
		var eh_certa := indice_opcao == certa
		opcoes.append([str(opcoes_tarefa[indice_opcao]), func() -> void: responder_cliente(eh_certa)])
	montar("TURNO — cliente " + str(turno_rodada + 1) + "/3\n\n" + str(tarefa[0]), opcoes)


func responder_cliente(acertou: bool) -> void:
	if acertou:
		turno_acertos += 1
	turno_rodada += 1
	EstadoJogo.avancar_tempo(0.0)
	if turno_rodada >= 3:
		resultado(("Cliente feliz! " if acertou else "Esse não saiu tão feliz... ") + EstadoJogo.concluir_turno(local_id, turno_acertos))
	else:
		mostrar_cliente_turno()
		status.text = ("Cliente feliz! Gorjeta a caminho." if acertou else "Esse não saiu tão feliz...") + "\n" + resumo()


func mostrar_moradia() -> void:
	var opcoes: Array = []
	if EstadoJogo.moradia == "hotel":
		opcoes.append(["Alugar apartamento — $" + str(EstadoJogo.PRECO_APARTAMENTO) + " (semanal $" + str(EstadoJogo.MORADIAS["apartamento"]["semanal"]) + ")", func() -> void: resultado(EstadoJogo.alugar_apartamento())])
	if EstadoJogo.moradia != "cobertura":
		opcoes.append(["Comprar Cobertura Neon — $" + str(EstadoJogo.PRECO_COBERTURA), func() -> void: resultado(EstadoJogo.comprar_cobertura())])
	if EstadoJogo.moradia != "hotel":
		opcoes.append(["Ir para casa dormir (acorda 08:00)", func() -> void: resultado(EstadoJogo.dormir_em_casa())])
	opcoes.append(["← Voltar", mostrar_principal])
	montar(EstadoJogo.texto_moradia() + "\n\nDormir em casa recupera tudo e dá estilo todo dia. Contas toda semana (dia 7, 14, 21...): moradia + celular $40" + (" + carro $80" if not EstadoJogo.carros.is_empty() else "") + ".", opcoes)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		sair()


# Negocio proprio (desde a v23): menu de dono dentro do local
func mostrar_negocio_proprio() -> void:
	var chave := local_id
	montar(EstadoJogo.texto_negocios(), [
		["Retirar $500 do caixa", func() -> void: resultado(EstadoJogo.movimentar_caixa_negocio(chave, 500))],
		["Investir $500 do bolso", func() -> void: resultado(EstadoJogo.movimentar_caixa_negocio(chave, -500))],
		["Preços +10%", func() -> void: resultado(EstadoJogo.ajustar_negocio(chave, "preco", 0.10))],
		["Preços -10%", func() -> void: resultado(EstadoJogo.ajustar_negocio(chave, "preco", -0.10))],
		["Marketing +1", func() -> void: resultado(EstadoJogo.ajustar_negocio(chave, "marketing", 1.0))],
		["Contratar funcionário", func() -> void: resultado(EstadoJogo.contratar_funcionario(chave))],
		["Reformar o negócio", func() -> void: resultado(EstadoJogo.reformar_negocio(chave))],
		["Sair do seu negócio", sair],
	])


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

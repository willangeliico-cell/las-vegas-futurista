extends Control

# No jogo exportado (web/Android) o codigo-fonte .gd nao existe (vira .gdc) e as
# imagens viram .ctex: conferir por FileAccess acusava falha falsa. Aqui a
# conferencia de codigo so roda no editor; no exportado valem as checagens de
# runtime (cenas, modelos, texturas carregadas, estado, save).
func codigo_contem(caminho: String, trechos: Array) -> bool:
	if OS.has_feature("template"):
		return ResourceLoader.exists(caminho)
	var codigo := FileAccess.get_file_as_string(caminho)
	for trecho in trechos:
		if not codigo.contains(str(trecho)):
			return false
	return true



func _ready() -> void:
	var linhas: Array = []
	var falhas := 0
	var cenas := ["main_menu", "cidade", "cidade3d", "personagem", "cassino", "concessionaria", "local", "interior3d", "testes", "criador"]
	for cena in cenas:
		var ok := ResourceLoader.exists("res://scenes/" + cena + ".tscn")
		linhas.append(("OK  " if ok else "FALHOU  ") + "Cena " + cena)
		if not ok:
			falhas += 1
	var imagens := ["cidade_las_vegas_futurista_menu", "interior_cassino_futurista", "interior_concessionaria_futurista", "interior_loja_roupas_futurista", "interior_hotel_futurista", "interior_boate_futurista", "interior_restaurante_futurista"]
	for img in imagens:
		var caminho: String = "res://assets/backgrounds/" + img + ".jpg"
		var textura = load(caminho)
		var ok := textura != null
		linhas.append(("OK  " if ok else "FALHOU  ") + "Imagem " + img)
		if not ok:
			falhas += 1
	var textura_personagem = load("res://assets/characters/personagem_principal_conceito.jpg")
	var ok_personagem := textura_personagem != null
	linhas.append(("OK  " if ok_personagem else "FALHOU  ") + "Imagem personagem_principal_conceito")
	if not ok_personagem:
		falhas += 1
	var ok_test_drive := codigo_contem("res://scripts/cidade3d.gd", ["EstadoJogo.teste_tempo -= delta"]) and codigo_contem("res://scripts/cidade3d.gd", ["func encerrar_test_drive()"])
	linhas.append(("OK  " if ok_test_drive else "FALHOU  ") + "Test drive de 60s na cidade 3D")
	if not ok_test_drive:
		falhas += 1
	var ok_cidade_maior := codigo_contem("res://scripts/cidade3d.gd", ["CRUZAMENTOS"]) and codigo_contem("res://scripts/cidade3d.gd", ["criar_praca_fonte"]) and codigo_contem("res://scripts/cidade3d.gd", ["criar_minimapa"]) and codigo_contem("res://scripts/cidade3d.gd", ["func na_rua"])
	linhas.append(("OK  " if ok_cidade_maior else "FALHOU  ") + "Cidade maior: cruzamentos, praca, minimapa")
	if not ok_cidade_maior:
		falhas += 1
	for modelo_nome in ["protagonista-realista", "carro", "predio", "predio_fundo", "palmeira", "parceira-realista", "carro_transito", "pedestre_homem", "pedestre_mulher"]:
		var caminho_modelo: String = "res://assets/models/" + modelo_nome + ".glb"
		var ok_modelo := ResourceLoader.exists(caminho_modelo) and load(caminho_modelo) != null
		linhas.append(("OK  " if ok_modelo else "FALHOU  ") + "Modelo 3D " + modelo_nome)
		if not ok_modelo:
			falhas += 1
	var ok_estado := EstadoJogo != null and EstadoJogo.dinheiro >= 0 and EstadoJogo.energia >= 0 and EstadoJogo.energia <= 100
	linhas.append(("OK  " if ok_estado else "FALHOU  ") + "Status do jogador dentro dos limites")
	if not ok_estado:
		falhas += 1
	EstadoJogo.salvar()
	var ok_save := FileAccess.file_exists("user://save_las_vegas.json")
	linhas.append(("OK  " if ok_save else "FALHOU  ") + "Salvar o progresso")
	if not ok_save:
		falhas += 1
	var ok_missao := EstadoJogo.texto_missao() != ""
	linhas.append(("OK  " if ok_missao else "FALHOU  ") + "Sistema de missões")
	if not ok_missao:
		falhas += 1
	for textura_nome in ["asfalto", "calcada", "parede", "pedra", "marmore", "metal"]:
		var ok_tex := true
		for mapa in ["cor", "normal", "rugosidade"]:
			var caminho_tex: String = "res://assets/texturas/" + textura_nome + "_" + mapa + ".jpg"
			ok_tex = ok_tex and ResourceLoader.exists(caminho_tex) and load(caminho_tex) != null
		linhas.append(("OK  " if ok_tex else "FALHOU  ") + "Textura PBR " + textura_nome)
		if not ok_tex:
			falhas += 1
	var ok_historia := codigo_contem("res://scripts/cidade3d.gd", ["func falar_com_luna"]) and codigo_contem("res://scripts/cidade3d.gd", ["func dialogo_boate"]) and codigo_contem("res://scripts/cidade3d.gd", ["func dialogo_fecho_capitulo"]) and EstadoJogo.texto_objetivo_historia() != "" and EstadoJogo.afinidade >= 0 and EstadoJogo.afinidade <= 10 and EstadoJogo.hist_etapa >= 0 and EstadoJogo.hist_etapa <= 7
	linhas.append(("OK  " if ok_historia else "FALHOU  ") + "Capitulo 1: Luna, Dante, afinidade e objetivo")
	if not ok_historia:
		falhas += 1

	var ok_interior := codigo_contem("res://scripts/cidade3d.gd", ["res://scenes/interior3d.tscn"])
	for trecho in ["func criar_cassino()", "func criar_loja()", "func criar_concessionaria()", "func criar_hotel()", "func criar_boate()", "func criar_restaurante()", "func abrir_menu()", "func sair_para_rua()"]:
		ok_interior = ok_interior and codigo_contem("res://scripts/interior3d.gd", [trecho])
	linhas.append(("OK  " if ok_interior else "FALHOU  ") + "Interiores 3D dos 6 locais (v13)")
	if not ok_interior:
		falhas += 1

	var ok_cidade_viva := codigo_contem("res://scripts/cidade3d.gd", ["func criar_transito()"]) and codigo_contem("res://scripts/cidade3d.gd", ["func atualizar_transito"]) and codigo_contem("res://scripts/cidade3d.gd", ["func criar_pedestres()"]) and codigo_contem("res://scripts/cidade3d.gd", ["func falar_com_pedestre"]) and codigo_contem("res://scripts/cidade3d.gd", ["func obstaculo_a_frente"])
	linhas.append(("OK  " if ok_cidade_viva else "FALHOU  ") + "Cidade viva: transito e pedestres (v14)")
	if not ok_cidade_viva:
		falhas += 1

	EstadoJogo.gerar_eventos_do_dia()
	var ok_v15 := EstadoJogo.cv_eventos.size() == 3 and EstadoJogo.ofertas_missao().size() == 7 and EstadoJogo.periodo_do_dia() != "" and EstadoJogo.texto_horario("boate") != "" and codigo_contem("res://scripts/cidade3d.gd", ["func aplicar_ciclo_dia_noite"]) and codigo_contem("res://scripts/cidade3d.gd", ["func mostrar_aba_celular"]) and codigo_contem("res://scripts/cidade3d.gd", ["func interagir_v15"]) and codigo_contem("res://scripts/cidade3d.gd", ["func desmaiar_na_cidade"])
	linhas.append(("OK  " if ok_v15 else "FALHOU  ") + "Cidade Viva mecanica: dia/noite, eventos, missoes, celular (v15)")
	if not ok_v15:
		falhas += 1
	var ok_horarios := EstadoJogo.local_aberto("cassino") and EstadoJogo.local_aberto("hotel")
	linhas.append(("OK  " if ok_horarios else "FALHOU  ") + "Horarios: cassino e hotel 24h")
	if not ok_horarios:
		falhas += 1

	var ok_v16 := EstadoJogo.EMPREGOS.size() >= 6 and EstadoJogo.TAREFAS_EMPREGO.size() >= 6 and EstadoJogo.NIVEIS_VIDA.size() == 5 and EstadoJogo.titulo_vida() != "" and EstadoJogo.texto_progressao() != "" and EstadoJogo.texto_moradia() != "" and EstadoJogo.valor_contas_semanais() > 0 and codigo_contem("res://scripts/cidade3d.gd", ["\"vida\""]) and codigo_contem("res://scripts/cidade3d.gd", ["\"banco\""])
	linhas.append(("OK  " if ok_v16 else "FALHOU  ") + "Empregos e progressao: carreiras, niveis, moradia, banco (v16)")
	if not ok_v16:
		falhas += 1

	var ok_v17 := EstadoJogo.DESEMPENHO_CARROS.size() == 8 and EstadoJogo.UPGRADES_CARRO.size() == 4 and EstadoJogo.texto_desempenho("Falcão Hipercarro") != "" and codigo_contem("res://scripts/cidade3d.gd", ["func atualizar_dirigir"]) and codigo_contem("res://scripts/cidade3d.gd", ["func criar_posto"]) and codigo_contem("res://scripts/cidade3d.gd", ["func iniciar_corrida"]) and codigo_contem("res://scripts/cidade3d.gd", ["func mostrar_aba_carro"]) and codigo_contem("res://scripts/concessionaria.gd", ["func mostrar_oficina"])
	linhas.append(("OK  " if ok_v17 else "FALHOU  ") + "Dirigir de verdade: desempenho, dano, combustivel, oficina, corrida (v17)")
	if not ok_v17:
		falhas += 1

	var ok_v18 := EstadoJogo.LOJAS_NOVAS.size() >= 5 and EstadoJogo.limite_aposta_cassino() > 0 and EstadoJogo.avaliar_mao_poquer([14, 114, 214, 314, 13]).size() == 3 and codigo_contem("res://scripts/cidade3d.gd", ["func criar_avenidas_laterais"]) and codigo_contem("res://scripts/cidade3d.gd", ["func chamar_taxi"]) and codigo_contem("res://scripts/cidade3d.gd", ["func pegar_onibus"]) and codigo_contem("res://scripts/cidade3d.gd", ["func alugar_patinete"]) and codigo_contem("res://scripts/cidade3d.gd", ["func subir_bike"]) and codigo_contem("res://scripts/cidade3d.gd", ["func mostrar_aba_mapa"]) and codigo_contem("res://scripts/local.gd", ["func mostrar_fichas"]) and codigo_contem("res://scripts/local.gd", ["func mostrar_loja_nova"]) and codigo_contem("res://scripts/interior3d.gd", ["func criar_loja_generica"])
	linhas.append(("OK  " if ok_v18 else "FALHOU  ") + "Cidade de verdade: grade, taxi/onibus/bike/patinete, cassino com fichas e lojas novas (v18)")
	if not ok_v18:
		falhas += 1

	var ok_v19 := EstadoJogo.EMPREGOS.size() == 15 and EstadoJogo.TAREFAS_EMPREGO.size() == 15 and EstadoJogo.LOJAS_NOVAS.size() == 11 and EstadoJogo.texto_mochila() != "" and EstadoJogo.texto_fidelidades() != "" and EstadoJogo.loja_da_promocao() != "" and EstadoJogo.texto_horario("academia") != "" and EstadoJogo.texto_horario("imobiliaria") != "" and codigo_contem("res://scripts/cidade3d.gd", ["\"mochila\""]) and codigo_contem("res://scripts/cidade3d.gd", ["func dialogo_livre_luna"]) and codigo_contem("res://scripts/local.gd", ["func mostrar_loja_nova"]) and codigo_contem("res://scripts/interior3d.gd", ["func criar_clientes_loja"]) and codigo_contem("res://scripts/interior3d.gd", ["func atualizar_clientes"])
	linhas.append(("OK  " if ok_v19 else "FALHOU  ") + "Mais lojas e empregos: 11 lojas, 15 carreiras, mochila, fidelidade, clientes (v19)")
	if not ok_v19:
		falhas += 1

	var ok_v20 := EstadoJogo.ofertas_missao().size() == 7 and EstadoJogo.texto_distritos() != "" and codigo_contem("res://scripts/cidade3d.gd", ["func criar_mapa_real_v20"]) and codigo_contem("res://scripts/cidade3d.gd", ["Boulder Highway"]) and codigo_contem("res://scripts/cidade3d.gd", ["func nome_bairro"]) and codigo_contem("res://scripts/cidade3d.gd", ["PONTOS_INTERESSE"]) and codigo_contem("res://scripts/cidade3d.gd", ["func preco_onibus_para"]) and codigo_contem("res://scripts/cidade3d.gd", ["abrir_menu_taxi_distrito"])
	linhas.append(("OK  " if ok_v20 else "FALHOU  ") + "Mapa real: distritos, rodovias, aeroporto, Henderson e Lago Mead (v20)")
	if not ok_v20:
		falhas += 1

	var ok_v21 := EstadoJogo.PERSONAGENS_VIDA.size() == 7 and EstadoJogo.EVENTOS_VIDA.size() >= 6 and EstadoJogo.texto_necessidades() != "" and EstadoJogo.texto_tracos() != "" and EstadoJogo.texto_vida_completa() != "" and EstadoJogo.humor() >= 0 and EstadoJogo.humor() <= 100 and codigo_contem("res://scripts/cidade3d.gd", ["func criar_personagens_vida"]) and codigo_contem("res://scripts/cidade3d.gd", ["func fade_intimidade"]) and codigo_contem("res://scripts/cidade3d.gd", ["func abrir_evento_vida"]) and codigo_contem("res://scripts/local.gd", ["esta_barrado"])
	linhas.append(("OK  " if ok_v21 else "FALHOU  ") + "Vida adulta: necessidades/humor, 7 personagens, romance, escandalo, divida/agiota, eventos de escolha (v21)")
	if not ok_v21:
		falhas += 1

	var ok_v22 := EstadoJogo.MOVEIS_CASA.size() == 8 and EstadoJogo.METAS_VIDA.size() == 4 and EstadoJogo.EVENTOS_VIDA.size() >= 16 and EstadoJogo.texto_casa_v22() != "" and EstadoJogo.texto_saude_v22() != "" and EstadoJogo.texto_circulos() != "" and EstadoJogo.piso_conforto_casa() >= 0.0 and codigo_contem("res://scripts/cidade3d.gd", ["func opcoes_compromisso"]) and codigo_contem("res://scripts/interior3d.gd", ["func criar_casa()"]) and codigo_contem("res://scripts/interior3d.gd", ["func criar_convidados_festa_casa()"])
	linhas.append(("OK  " if ok_v22 else "FALHOU  ") + "Vida adulta aprofundada: morar junto/casamento/divorcio, casa/moveis/festa, estresse/ressaca/vicio, circulos/fofoca, metas (v22)")
	if not ok_v22:
		falhas += 1

	var ok_v23 := EstadoJogo.CATALOGO_NEGOCIOS.size() >= 6 and EstadoJogo.EVENTOS_NEGOCIO.size() >= 6 and EstadoJogo.texto_negocios() != "" and EstadoJogo.texto_catalogo_negocios() != "" and codigo_contem("res://scripts/cidade3d.gd", ["func mostrar_aba_negocios"]) and codigo_contem("res://scripts/interior3d.gd", ["func criar_funcionarios_negocio"]) and codigo_contem("res://scripts/local.gd", ["func mostrar_negocio_proprio"]) and codigo_contem("res://scripts/estado_jogo.gd", ["func processar_negocios_diario"]) and codigo_contem("res://scripts/estado_jogo.gd", ["func resolver_evento_negocio"])
	linhas.append(("OK  " if ok_v23 else "FALHOU  ") + "Negocios proprios: comprar/arrendar, gestao, equipe, lucro diario, eventos de dono, falencia (v23)")
	if not ok_v23:
		falhas += 1

	var ok_v24 := codigo_contem("res://scripts/cidade3d.gd", ["na_web", "glow_enabled = not na_web"]) and codigo_contem("res://scripts/interior3d.gd", ["na_web"])
	linhas.append(("OK  " if ok_v24 else "FALHOU  ") + "Correcao tela preta web: perfil leve WebGL (v24)")
	if not ok_v24:
		falhas += 1

	var ok_v25 := codigo_contem("res://scripts/cidade3d.gd", ["ruas_malha", "func rota_malha", "rotatorias", "func estilo_botao_ouro"])
	linhas.append(("OK  " if ok_v25 else "FALHOU  ") + "Ruas organicas: curvas, diagonais, rotatorias, rotas pela malha + visual claro/dourado (v25)")
	if not ok_v25:
		falhas += 1

	var ok_v26 := EstadoJogo.aparencia_atual().has("mandibula") and codigo_contem("res://scripts/criador.gd", ["func mostrar_categoria", "func salvar_e_jogar"]) and codigo_contem("res://scripts/estado_jogo.gd", ["func aplicar_aparencia"]) and codigo_contem("res://scripts/cidade3d.gd", ["aplicar_aparencia"])
	linhas.append(("OK  " if ok_v26 else "FALHOU  ") + "Visual v26: criador de personagem com morphs, UI escura/dourada, cidade/interiores claros")
	if not ok_v26:
		falhas += 1

	var ok_v27 := codigo_contem("res://scripts/estado_jogo.gd", ["func aplicar_detalhe_visual", "texturas_v27"]) and codigo_contem("res://scripts/cidade3d.gd", ["aplicar_detalhe_visual(luna)", "marquise"]) and ResourceLoader.exists("res://assets/texturas_v27/pele_detalhe_normal.png") and ResourceLoader.exists("res://assets/texturas_v27/tecido_normal.png")
	linhas.append(("OK  " if ok_v27 else "FALHOU  ") + "Detalhe fino v27: pele/tecido/cabelo, fachadas, interiores, dialogo perto (base editada pelo diretor)")
	if not ok_v27:
		falhas += 1

	var fundo := ColorRect.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.color = Color(0.03, 0.03, 0.1)
	add_child(fundo)
	var titulo := Label.new()
	titulo.text = "TESTES DO JOGO — " + ("TUDO PASSOU" if falhas == 0 else str(falhas) + " FALHA(S)")
	titulo.position = Vector2(120, 60)
	titulo.add_theme_font_size_override("font_size", 56)
	titulo.add_theme_color_override("font_color", Color(0.3, 1, 0.55) if falhas == 0 else Color(1, 0.4, 0.4))
	add_child(titulo)
	var corpo := Label.new()
	corpo.text = "\n".join(linhas) + "\n\nEstes testes conferem cenas, imagens, status, salvamento e missões.\nSe algo falhar, tire uma foto desta tela e mande para correção."
	corpo.position = Vector2(120, 170)
	corpo.add_theme_font_size_override("font_size", 30)
	add_child(corpo)
	var voltar := Button.new()
	voltar.text = "VOLTAR"
	voltar.position = Vector2(1450, 930)
	voltar.size = Vector2(360, 84)
	voltar.add_theme_font_size_override("font_size", 36)
	voltar.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	add_child(voltar)
	voltar.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

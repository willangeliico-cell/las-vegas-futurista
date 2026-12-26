extends Node3D

# v24: perfil leve para a versao web (WebGL2 no tablet): sem glow/probe/MSAA,
# sombras menores, menos luzes e geometria estatica mesclada em MultiMesh
# (a cidade tinha ~9.800 objetos/frame e a geometria sumia no WebGL).
# Desktop/console intactos.
var na_web := OS.has_feature("web")

var jogador: CharacterBody3D
var modelo: Node3D
var esqueleto: Skeleton3D
var ossos: Dictionary = {}
var amplitude_andar := 0.0
var carro: Node3D
var camera: Camera3D
var hud: Label
var aviso: Label
var dirigindo := false
var tempo := 0.0
var passo := 0.0
var camera_yaw := 0.0
var toque := {"esquerda": false, "direita": false, "cima": false, "baixo": false, "freio_mao": false, "nitro": false}
var portas: Array = []
var bussola: Label
var minimapa_jogador: ColorRect
var minimapa_carro: ColorRect
var minimapa_bike: ColorRect
var cache_materiais: Dictionary = {}
var cache_meshes: Dictionary = {}
var materiais_janela: Array = []
const CRUZAMENTOS: Array = [-190.0, -88.0, 58.0, 190.0]
const AVENIDAS_X: Array = [-120.0, 0.0, 120.0]
# Mapa real de Las Vegas em escala jogavel (v20): norte = -z, leste = +x.
# Limites assimetricos do vale: Summerlin/Red Rock a oeste, Boulder City e
# Lago Mead a leste, North Las Vegas/Nellis ao norte, aeroporto ao sul.
const LIMITE_X_OESTE := -332.0
const LIMITE_X_LESTE := 468.0
const LIMITE_Z_NORTE := -298.0
const LIMITE_Z_SUL := 398.0
# Segmentos de rua novos [x1, z1, x2, z2, meia-largura] (rodovias e acessos)
const SEGMENTOS_RUA: Array = [
	[110.0, 190.0, 432.0, 190.0, 8.5],    # Boulder Highway: Henderson -> Boulder City -> represa
	[110.0, -190.0, 312.0, -190.0, 8.5],  # US-95 / Craig Rd: Downtown -> Nellis
	[0.0, 238.0, 0.0, 332.0, 8.5],        # Las Vegas Blvd sul: Strip -> aeroporto
	[-178.0, 250.0, 322.0, 250.0, 8.5],   # I-215 (anel sul)
	[250.0, 104.0, 250.0, 288.0, 8.5],    # Green Valley Pkwy (Henderson)
	[184.0, 120.0, 316.0, 120.0, 8.5],    # rua norte de Henderson
	[-332.0, -88.0, -110.0, -88.0, 8.5],  # Summerlin Pkwy -> mirante Red Rock
	[265.0, -196.0, 265.0, -142.0, 8.5],  # acesso ao autodromo de Nellis
]
# Zonas livres a pe [x1, z1, x2, z2]: patios, mirantes, parques
const ZONAS_LIVRES: Array = [
	[-34.0, 306.0, 34.0, 350.0],      # patio do Aeroporto Neon
	[398.0, 164.0, 438.0, 216.0],     # mirante da represa
	[238.0, -178.0, 298.0, -138.0],   # arquibancada do autodromo
	[-308.0, -108.0, -262.0, -68.0],  # mirante Red Rock
	[130.0, 100.0, 174.0, 142.0],     # Parque Whitney
	[212.0, 226.0, 290.0, 292.0],     # margem do lago de Henderson
	[-16.0, -244.0, 16.0, -198.0],    # rua de pedestres da Fremont (Downtown)
]
const PONTOS_ONIBUS_BASE: Array = [
	{"id": "downtown", "nome": "Downtown / Fremont", "pos": Vector2(11.5, -218), "destino": Vector2(9, -218)},
	{"id": "cassino", "nome": "Cassino Neon (Strip)", "pos": Vector2(11.5, -132), "destino": Vector2(9, -132)},
	{"id": "winchester", "nome": "Winchester (Farmácia)", "pos": Vector2(108.5, -30), "destino": Vector2(111, -30)},
	{"id": "whitney", "nome": "Whitney (Floricultura)", "pos": Vector2(108.5, 150), "destino": Vector2(111, 150)},
	{"id": "henderson", "nome": "Henderson (Boulder Hwy)", "pos": Vector2(258, 180.5), "destino": Vector2(254, 185.8)},
	{"id": "praca", "nome": "Praça da Fonte Neon", "pos": Vector2(11.5, 118), "destino": Vector2(9, 118)},
	{"id": "aeroporto", "nome": "Aeroporto Neon", "pos": Vector2(11.5, 318), "destino": Vector2(9, 318)},
	{"id": "bikes", "nome": "Spring Valley (Pedal Neon)", "pos": Vector2(-108.5, 30), "destino": Vector2(-111, 30)},
	{"id": "summerlin", "nome": "Summerlin (Neon Tech)", "pos": Vector2(-108.5, -120), "destino": Vector2(-111, -120)},
	{"id": "north_lv", "nome": "North Las Vegas", "pos": Vector2(-108.5, -232), "destino": Vector2(-111, -232)},
]
const PONTOS_PATINETE_BASE: Array = [
	Vector2(13, -120), Vector2(-107, -76), Vector2(13, 106), Vector2(107, 48),
	Vector2(13, 178), Vector2(-107, 178), Vector2(107, -178), Vector2(-13, -178),
	Vector2(13, -214), Vector2(246, 180), Vector2(13, 310), Vector2(-107, -224),
]
# Destinos de taxi por distrito [nome, posicao, distrito]
const DESTINOS_TAXI_BASE: Array = [
	["Cassino Neon", Vector2(-14, -132), "Strip / Paradise"], ["Loja de Roupas", Vector2(14, -132), "Strip / Paradise"],
	["Concessionária Aurora", Vector2(-14, -48), "Strip / Paradise"], ["Hotel Aurora", Vector2(14, -48), "Strip / Paradise"],
	["Boate Eclipse", Vector2(-14, 18), "Strip / Paradise"], ["Restaurante Luxo", Vector2(14, 18), "Strip / Paradise"],
	["Praça da Fonte Neon", Vector2(14, 118), "Strip / Paradise"], ["Posto Neon", Vector2(16, 38), "Strip / Paradise"],
	["Placa de boas-vindas", Vector2(12, 250), "Strip / Paradise"],
	["Fremont / Downtown", Vector2(12, -218), "Downtown"], ["Charleston Blvd", Vector2(6, -190), "Downtown"],
	["Mercado de North Las Vegas", Vector2(-106, -232), "North Las Vegas"],
	["Neon Tech Eletrônicos", Vector2(-106, -120), "Summerlin"], ["Academia Neon", Vector2(-106, -60), "Summerlin"],
	["Mirante Red Rock", Vector2(-282, -80), "Summerlin"],
	["Pedal Neon Bikes", Vector2(-106, 30), "Spring Valley"], ["Livraria & Música Página", Vector2(-106, 90), "Spring Valley"],
	["Barbearia Ônix", Vector2(-106, 150), "Spring Valley"], ["Oficina & Lava-Car Neon", Vector2(-106, 216), "Spring Valley"],
	["Joalheria Aurora", Vector2(106, -120), "Winchester"], ["Farmácia Vida 24h", Vector2(106, -30), "Winchester"],
	["Imobiliária Aurora", Vector2(106, -216), "Winchester"],
	["Mercado 24h", Vector2(106, 60), "Whitney"], ["Floricultura Lírio", Vector2(106, 150), "Whitney"],
	["Parque Whitney", Vector2(140, 120), "Whitney"],
	["Aeroporto Neon", Vector2(12, 318), "Enterprise / Aeroporto"],
	["Lago de Henderson", Vector2(246, 238), "Henderson"], ["Centro de Henderson", Vector2(258, 182), "Henderson"],
	["Boulder City", Vector2(352, 182), "Boulder City / Lago Mead"],
	["Mirante da Represa", Vector2(414, 182), "Boulder City / Lago Mead"],
	["Autódromo de Nellis", Vector2(262, -182), "Nellis"],
]
const PRACA_Z := 118.0
const MODELO_PERSONAGEM: PackedScene = preload("res://assets/models/protagonista-realista.glb")
const MODELO_PARCEIRA: PackedScene = preload("res://assets/models/parceira-realista.glb")
const MODELO_CARRO: PackedScene = preload("res://assets/models/carro.glb")
const MODELO_PREDIO: PackedScene = preload("res://assets/models/predio.glb")
const MODELO_PREDIO_FUNDO: PackedScene = preload("res://assets/models/predio_fundo.glb")
const MODELO_PALMEIRA: PackedScene = preload("res://assets/models/palmeira.glb")
# Texturas PBR CC0 do Poly Haven (ver LICENCAS.txt), versao 12
const TEX_ASFALTO := [preload("res://assets/texturas/asfalto_cor.jpg"), preload("res://assets/texturas/asfalto_normal.jpg"), preload("res://assets/texturas/asfalto_rugosidade.jpg")]
const TEX_CALCADA := [preload("res://assets/texturas/calcada_cor.jpg"), preload("res://assets/texturas/calcada_normal.jpg"), preload("res://assets/texturas/calcada_rugosidade.jpg")]
const TEX_PAREDE := [preload("res://assets/texturas/parede_cor.jpg"), preload("res://assets/texturas/parede_normal.jpg"), preload("res://assets/texturas/parede_rugosidade.jpg")]
const TEX_PEDRA := [preload("res://assets/texturas/pedra_cor.jpg"), preload("res://assets/texturas/pedra_normal.jpg"), preload("res://assets/texturas/pedra_rugosidade.jpg")]
const TEX_MARMORE := [preload("res://assets/texturas/marmore_cor.jpg"), preload("res://assets/texturas/marmore_normal.jpg"), preload("res://assets/texturas/marmore_rugosidade.jpg")]
const TEX_METAL := [preload("res://assets/texturas/metal_cor.jpg"), preload("res://assets/texturas/metal_normal.jpg"), preload("res://assets/texturas/metal_rugosidade.jpg")]
var rodas: Array = []
var rodas_frente: Array = []
# Historia / dialogo (versao 11)
var luna: Node3D
var rival: Node3D
# v27.4: controles faciais procedurais usando blend shapes dos modelos GLB.
var rigs_faciais: Array[Dictionary] = []
var dialogo_ativo := false
var dialogo_painel: PanelContainer
var dialogo_nome: Label
var dialogo_texto: Label
var dialogo_opcoes: VBoxContainer
var celular_painel: PanelContainer
var celular_texto: Label
var marcador_objetivo: ColorRect
var camada_ui: CanvasLayer
var ui_ocultar_dialogo: Array = []  # v28: HUD limpa durante dialogo (conceito)
# Cidade viva (versao 14): transito e pedestres
const MODELO_CARRO_TRANSITO: PackedScene = preload("res://assets/models/carro_transito.glb")
const MODELO_PEDESTRE_HOMEM: PackedScene = preload("res://assets/models/pedestre_homem.glb")
const MODELO_PEDESTRE_MULHER: PackedScene = preload("res://assets/models/pedestre_mulher.glb")
var transito: Array = []
var pedestres: Array = []
var minimapa_transito: Array = []
var dialogo_alvo: Node3D
var ped_conversando := -1
var tempo_luzes_transito := 0.0
var buzina_cooldown := 0.0
# Transportes e cidade maior (v18)
var modo_transporte := ""
var bike_no: Node3D
var bike_rodas: Array = []
var bike_pedais: Node3D
var bike_vel := 0.0
var patinete_no: Node3D
var patinete_rodas: Array = []
var patinete_vel := 0.0
var patinete_cobranca := 0.0
var viagem: Dictionary = {}
var veiculo_viagem: Node3D
var veiculo_viagem_rodas: Array = []
var onibus_no: Node3D
var onibus_rodas: Array = []
var onibus_tempo := 0.0
var onibus_parada_idx := 0
var onibus_espera := 0.0
var taxi_esperando := false
# Dirigir de verdade (v17)
var carro_modelo: Node3D
var vel_carro_vec := Vector3.ZERO
var vel_frente := 0.0
var angulo_direcao := 0.0
var farois_ligados := false
var farol_jogador: SpotLight3D
var feixes_farol: Array = []
var fumaca_dano: CPUParticles3D
var postes: Array = []
var botoes_dirigir: Array = []
var painel_dirigir: Array = []
var velocimetro: Label
var barra_combustivel: ColorRect
var barra_nitro: ColorRect
var barra_dano: ColorRect
var rotulo_corrida: Label
var batida_cooldown := 0.0
var multa_cooldown := 0.0
var reserva_avisada := false
var sem_combustivel_avisado := false
var salvar_carro_timer := 0.0
var nitro_ativo := false
var corrida_ativa := false
var corrida_contagem := 0.0
var corrida_tempo := 0.0
var corrida_cp := 0
var corrida_oponentes: Array = []
var corrida_backup: Array = []
var marcador_checkpoint: Node3D
# Cidade Viva mecanica (v15)
var env_ref: Environment
var mat_ceu_ref: ProceduralSkyMaterial
var sol_lua: DirectionalLight3D
var estrelas_ref: MultiMeshInstance3D
var lua_ref: MeshInstance3D
var halo_ref: MeshInstance3D
var tempo_ciclo := 0.0
var notificacao: Label
var barras_necessidades: Dictionary = {}
var luz_retrato: OmniLight3D = null
var notificacao_tempo := 0.0
var marcador_evento: ColorRect
var marcador_missao: ColorRect
var rotulos_foto: Array = []
var rotulo_missao_3d: Label3D
# Vida adulta (v21)
var personagens_vida: Array = []
var fade_retangulo: ColorRect
var celular_caixa: VBoxContainer
const PONTOS_FOTO_BASE := {"praca": Vector3(0, 0, 104), "cassino": Vector3(-14.4, 0, -132), "boate": Vector3(-14.4, 0, 18), "comercial": Vector3(-134, 0, -120), "aurora": Vector3(134, 0, 60), "placa": Vector3(10, 0, 248), "downtown": Vector3(0, 0, -216), "represa": Vector3(414, 0, 188), "aeroporto": Vector3(8, 0, 314), "henderson": Vector3(244, 0, 240)}


# ================= RUAS ORGANICAS (v25) =================
# A malha viaria e DADO: cada rua e uma polilinha curva (Catmull-Rom sobre
# pontos de controle) com nome, tipo e meia-largura. Render, na_rua, transito,
# pedestres, taxi/onibus (grafo + Dijkstra), corrida e minimapa leem daqui.
var ruas_malha: Array = []
var rotatorias_malha: Array = []
var culdesacs_malha: Array = []
var grafo_nos: Array = []
var grafo_arestas: Array = []
var pontos_onibus: Array = []
var pontos_patinete: Array = []
var destinos_taxi: Array = []
var pontos_taxi_v20: Array = []
var pontos_interesse: Dictionary = {}
var pontos_foto: Dictionary = {}
var pos_posto := Vector3(24, 0, 38)
var rota_corrida: Array = []
var largada_corrida := Vector3(4.4, 0, 96)
var onibus_rota_cache: Array = []
var onibus_alvo_cache := -1


func _curva(controle: Array, passo: float = 9.0) -> Array:
	var pts: Array = []
	var n := controle.size()
	for i in range(n - 1):
		var p0: Vector2 = controle[maxi(i - 1, 0)]
		var p1: Vector2 = controle[i]
		var p2: Vector2 = controle[i + 1]
		var p3: Vector2 = controle[mini(i + 2, n - 1)]
		var passos := maxi(2, int(ceil(p1.distance_to(p2) / passo)))
		for j in range(passos):
			var t := float(j) / float(passos)
			var t2 := t * t
			var t3 := t2 * t
			pts.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	pts.append(controle[n - 1])
	return pts


func _add_rua(id: String, nome: String, tipo: String, meia: float, cor: Color, controle: Array) -> void:
	ruas_malha.append({"id": id, "nome": nome, "tipo": tipo, "meia": meia, "cor": cor, "pontos": _curva(controle)})


func construir_malha() -> void:
	if not ruas_malha.is_empty():
		return
	var c_strip := Color(1, 0.2, 0.65)
	var c_oeste := Color(0.2, 0.9, 1)
	var c_leste := Color(1, 0.72, 0.25)
	# Avenidas com curvas suaves (Strip em S leve, laterais serpenteando)
	_add_rua("strip", "Las Vegas Blvd (Strip)", "avenida", 8.5, c_strip,
		[Vector2(-6, -262), Vector2(8, -190), Vector2(-10, -132), Vector2(6, -88), Vector2(12, -48), Vector2(-12, 18), Vector2(-4, 58), Vector2(0, 96), Vector2(0, 140), Vector2(10, 190), Vector2(-8, 250), Vector2(0, 318), Vector2(0, 340)])
	_add_rua("oeste", "Rainbow Blvd", "avenida", 8.5, c_oeste,
		[Vector2(-110, -262), Vector2(-134, -190), Vector2(-106, -120), Vector2(-128, -88), Vector2(-136, -60), Vector2(-106, 30), Vector2(-132, 90), Vector2(-110, 150), Vector2(-134, 216), Vector2(-112, 262)])
	_add_rua("leste", "Maryland Pkwy", "avenida", 8.5, c_leste,
		[Vector2(108, -262), Vector2(134, -216), Vector2(110, -150), Vector2(136, -88), Vector2(106, -30), Vector2(128, 58), Vector2(104, 120), Vector2(126, 190), Vector2(110, 262)])
	# Transversais onduladas ligando as avenidas curvas
	_add_rua("charleston", "Charleston Blvd", "transversal", 8.0, Color(0.72, 0.3, 1),
		[Vector2(-182, -178), Vector2(-134, -190), Vector2(-60, -176), Vector2(8, -190), Vector2(70, -202), Vector2(136, -196), Vector2(182, -184)])
	_add_rua("sahara", "Sahara Ave", "transversal", 8.0, Color(0.25, 1, 0.75),
		[Vector2(-182, -76), Vector2(-128, -88), Vector2(-60, -74), Vector2(6, -88), Vector2(64, -100), Vector2(136, -88), Vector2(182, -82)])
	_add_rua("flamingo", "Flamingo Rd", "transversal", 8.0, Color(1, 0.45, 0.75),
		[Vector2(-182, 70), Vector2(-114, 58), Vector2(-56, 72), Vector2(-4, 58), Vector2(58, 44), Vector2(128, 58), Vector2(182, 66)])
	_add_rua("tropicana", "Tropicana Ave", "transversal", 8.0, Color(0.45, 0.85, 1),
		[Vector2(-182, 182), Vector2(-124, 190), Vector2(-58, 178), Vector2(10, 190), Vector2(66, 202), Vector2(126, 190), Vector2(182, 196)])
	# Boulevards diagonais cortando a grade
	_add_rua("diag_neon", "Boulevard Diagonal Neon", "diagonal", 7.5, Color(1, 0.35, 0.85),
		[Vector2(-128, -88), Vector2(-88, -48), Vector2(-44, -6), Vector2(-4, 58), Vector2(38, 104), Vector2(84, 148), Vector2(126, 190)])
	_add_rua("diag_aurora", "Diagonal Aurora", "diagonal", 7.5, Color(0.35, 0.95, 0.9),
		[Vector2(136, -196), Vector2(84, -160), Vector2(30, -128), Vector2(6, -88), Vector2(-40, -58), Vector2(-88, -18), Vector2(-114, 58)])
	# Ruas residenciais curvas e cul-de-sacs dos bairros
	_add_rua("summerlin_loop", "Rua das Palmeiras (Summerlin)", "residencial", 5.5, Color(0.4, 0.95, 0.8),
		[Vector2(-128, -88), Vector2(-168, -104), Vector2(-196, -140), Vector2(-198, -182), Vector2(-168, -206), Vector2(-134, -190)])
	_add_rua("summerlin_cul", "Travessa do Mirante", "residencial", 5.0, Color(0.4, 0.95, 0.8),
		[Vector2(-196, -140), Vector2(-228, -128), Vector2(-248, -104)])
	_add_rua("summerlin_sul", "Rua do Lago Seco (Spring Valley)", "residencial", 5.5, Color(0.4, 0.95, 0.8),
		[Vector2(-106, 30), Vector2(-150, 52), Vector2(-186, 44), Vector2(-204, 78), Vector2(-176, 112), Vector2(-140, 96), Vector2(-122, 72)])
	_add_rua("henderson_loop", "Rua do Lago (Henderson)", "residencial", 5.5, Color(0.5, 1, 0.7),
		[Vector2(126, 190), Vector2(184, 196), Vector2(230, 178), Vector2(262, 140), Vector2(250, 104)])
	_add_rua("henderson_norte", "Rua Norte de Henderson", "residencial", 6.0, Color(0.5, 1, 0.7),
		[Vector2(104, 120), Vector2(150, 108), Vector2(196, 126), Vector2(250, 104)])
	_add_rua("henderson_cul", "Travessa Verde (Henderson)", "residencial", 5.0, Color(0.5, 1, 0.7),
		[Vector2(262, 140), Vector2(296, 128), Vector2(312, 104)])
	_add_rua("north_lv", "Rua do Mercado (North Las Vegas)", "residencial", 5.5, Color(1, 0.8, 0.45),
		[Vector2(-134, -190), Vector2(-168, -214), Vector2(-206, -222), Vector2(-232, -204)])
	_add_rua("north_lv_loop", "Anel Norte (North Las Vegas)", "residencial", 5.5, Color(1, 0.8, 0.45),
		[Vector2(-206, -222), Vector2(-196, -254), Vector2(-150, -262), Vector2(-110, -262)])
	# Rodovias do vale, tambem curvas
	_add_rua("boulder", "Boulder Highway", "rodovia", 8.5, Color(0.95, 0.72, 0.25),
		[Vector2(182, 196), Vector2(240, 186), Vector2(310, 198), Vector2(380, 188), Vector2(432, 190)])
	_add_rua("us95", "US-95 / Craig Rd", "rodovia", 8.5, Color(0.95, 0.72, 0.25),
		[Vector2(182, -184), Vector2(240, -196), Vector2(300, -186), Vector2(316, -190)])
	_add_rua("nellis_acesso", "Acesso ao Autódromo de Nellis", "rodovia", 7.0, Color(0.95, 0.6, 0.3),
		[Vector2(258, -192), Vector2(272, -168), Vector2(265, -142)])
	_add_rua("i215", "I-215 (anel sul)", "rodovia", 8.5, Color(0.95, 0.72, 0.25),
		[Vector2(-178, 250), Vector2(-90, 238), Vector2(-8, 250), Vector2(80, 262), Vector2(170, 248), Vector2(250, 250), Vector2(322, 258)])
	_add_rua("green_valley", "Green Valley Pkwy (Henderson)", "rodovia", 8.0, Color(0.5, 1, 0.7),
		[Vector2(250, 104), Vector2(238, 160), Vector2(252, 214), Vector2(250, 288)])
	_add_rua("summerlin_pkwy", "Summerlin Pkwy / Red Rock", "rodovia", 8.5, Color(0.95, 0.72, 0.25),
		[Vector2(-332, -88), Vector2(-260, -76), Vector2(-200, -96), Vector2(-128, -88)])
	# Rotatorias nos cruzamentos importantes + praca existente
	rotatorias_malha = [
		{"centro": Vector2(6, -88), "raio": 15.0, "nome": "Rotatória da Sahara"},
		{"centro": Vector2(-4, 58), "raio": 15.0, "nome": "Rotatória da Flamingo"},
		{"centro": Vector2(-114, 58), "raio": 13.0, "nome": "Rotatória de Spring Valley"},
		{"centro": Vector2(126, 190), "raio": 15.0, "nome": "Rotatória da Tropicana"},
		{"centro": Vector2(-128, -88), "raio": 13.0, "nome": "Rotatória de Summerlin"},
	]
	culdesacs_malha = [Vector2(-248, -104), Vector2(-204, 78), Vector2(312, 104), Vector2(-232, -204)]
	_construir_grafo()
	# Ancoras antigas deslocadas para acompanhar a curva da avenida
	pontos_onibus = []
	for ponto in PONTOS_ONIBUS_BASE:
		pontos_onibus.append({"id": ponto["id"], "nome": ponto["nome"],
			"pos": ajustar_base2(ponto["pos"]), "destino": ajustar_base2(ponto["destino"])})
	pontos_patinete = []
	for pos2 in PONTOS_PATINETE_BASE:
		pontos_patinete.append(ajustar_base2(pos2))
	destinos_taxi = []
	for destino in DESTINOS_TAXI_BASE:
		var pos_dest: Vector2 = destino[1]
		destinos_taxi.append([destino[0], ajustar_base2(pos_dest), destino[2]])
	pontos_taxi_v20 = []
	for pos_taxi in PONTOS_TAXI_V20_BASE:
		pontos_taxi_v20.append(ajustar_base3(pos_taxi))
	pontos_interesse = {}
	for id_poi in PONTOS_INTERESSE_BASE:
		var dados_poi: Dictionary = PONTOS_INTERESSE_BASE[id_poi]
		pontos_interesse[id_poi] = {"nome": dados_poi["nome"], "pos": ajustar_base3(dados_poi["pos"]), "foto": dados_poi["foto"]}
	pontos_foto = {}
	for id_foto in PONTOS_FOTO_BASE:
		pontos_foto[id_foto] = ajustar_base3(PONTOS_FOTO_BASE[id_foto])
	pos_posto = Vector3(centro_avenida(0.0, 38.0) + 24.0, 0, 38)
	# Corrida de rua no novo tracado: Strip (curva) -> Sahara -> volta -> praca
	largada_corrida = Vector3(centro_avenida(0.0, 96.0) + 4.4, 0, 96)
	rota_corrida = []
	rota_corrida.append_array(_faixa_entre("strip", 84.0, -80.0, 4.4))
	rota_corrida.append_array(_faixa_entre("sahara", 14.0, 84.0, 4.2))
	rota_corrida.append_array(_faixa_entre("sahara", 84.0, 14.0, 4.2))
	rota_corrida.append_array(_faixa_entre("strip", -80.0, 92.0, 4.4))
	rota_corrida.append(Vector3(-10, 0, 108))
	rota_corrida.append(Vector3(-14, 0, 122))
	rota_corrida.append(Vector3(0, 0, 134))
	rota_corrida.append(Vector3(12, 0, 128))


func _construir_grafo() -> void:
	grafo_nos = []
	grafo_arestas = []
	var dono_no: Array = []
	for idx_rua in range(ruas_malha.size()):
		var pontos: Array = ruas_malha[idx_rua]["pontos"]
		var primeiro := grafo_nos.size()
		for ponto in pontos:
			grafo_nos.append(ponto)
			grafo_arestas.append([])
			dono_no.append(idx_rua)
		for i in range(pontos.size() - 1):
			var a := primeiro + i
			var peso: float = (pontos[i] as Vector2).distance_to(pontos[i + 1])
			grafo_arestas[a].append([a + 1, peso])
			grafo_arestas[a + 1].append([a, peso])
	# Liga ruas que se cruzam/encostam (cruzamentos, rotatorias, diagonais)
	var celula := 15.0
	var grade_hash: Dictionary = {}
	for i in range(grafo_nos.size()):
		var chave := str(int(floor((grafo_nos[i] as Vector2).x / celula))) + "," + str(int(floor((grafo_nos[i] as Vector2).y / celula)))
		if not grade_hash.has(chave):
			grade_hash[chave] = []
		grade_hash[chave].append(i)
	for i in range(grafo_nos.size()):
		var pi: Vector2 = grafo_nos[i]
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				var chave := str(int(floor(pi.x / celula)) + dx) + "," + str(int(floor(pi.y / celula)) + dz)
				if not grade_hash.has(chave):
					continue
				for j in grade_hash[chave]:
					if j <= i or dono_no[j] == dono_no[i]:
						continue
					var dist: float = pi.distance_to(grafo_nos[j])
					if dist <= 13.0:
						grafo_arestas[i].append([j, dist + 1.0])
						grafo_arestas[j].append([i, dist + 1.0])


func rua_por_id(id: String) -> Dictionary:
	for rua in ruas_malha:
		if str(rua["id"]) == id:
			return rua
	return {}


func centro_avenida(base_x: float, z: float) -> float:
	var id := "strip" if absf(base_x) < 60.0 else ("oeste" if base_x < 0.0 else "leste")
	var pontos: Array = rua_por_id(id)["pontos"]
	if z <= (pontos[0] as Vector2).y:
		return (pontos[0] as Vector2).x
	for i in range(pontos.size() - 1):
		var a: Vector2 = pontos[i]
		var b: Vector2 = pontos[i + 1]
		if z >= a.y and z <= b.y:
			return lerpf(a.x, b.x, (z - a.y) / maxf(b.y - a.y, 0.001))
	return (pontos[pontos.size() - 1] as Vector2).x


func ajustar_base2(v: Vector2) -> Vector2:
	if absf(v.x) <= 22.0:
		return Vector2(v.x + centro_avenida(0.0, v.y), v.y)
	if absf(v.x + 120.0) <= 22.0:
		return Vector2(v.x + centro_avenida(-120.0, v.y) + 120.0, v.y)
	if absf(v.x - 120.0) <= 22.0:
		return Vector2(v.x + centro_avenida(120.0, v.y) - 120.0, v.y)
	return v


func ajustar_base3(v: Vector3) -> Vector3:
	var ajustado := ajustar_base2(Vector2(v.x, v.z))
	return Vector3(ajustado.x, v.y, ajustado.y)


func _dist_segmento(p: Vector2, a: Vector2, b: Vector2) -> Array:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	var perto := a + ab * t
	return [p.distance_to(perto), perto, ab.normalized()]


func info_rua_mais_proxima(pos: Vector3) -> Dictionary:
	var p := Vector2(pos.x, pos.z)
	var melhor := {"dist": 99999.0, "ponto": pos, "nome": "", "meia": 8.5, "tipo": "", "tangente": Vector2(0, 1)}
	for rua in ruas_malha:
		var pontos: Array = rua["pontos"]
		for i in range(pontos.size() - 1):
			var resultado := _dist_segmento(p, pontos[i], pontos[i + 1])
			if float(resultado[0]) < float(melhor["dist"]):
				var perto: Vector2 = resultado[1]
				melhor = {"dist": float(resultado[0]), "ponto": Vector3(perto.x, 0, perto.y),
					"nome": str(rua["nome"]), "meia": float(rua["meia"]), "tipo": str(rua["tipo"]),
					"tangente": resultado[2]}
	return melhor


func _na_malha(pos: Vector3, folga: float) -> bool:
	var info := info_rua_mais_proxima(pos)
	if float(info["dist"]) <= float(info["meia"]) + folga:
		return true
	for rot in rotatorias_malha:
		if Vector2(pos.x, pos.z).distance_to(rot["centro"]) <= float(rot["raio"]) + 2.0 + folga:
			return true
	for fim in culdesacs_malha:
		if Vector2(pos.x, pos.z).distance_to(fim) <= 10.0 + folga:
			return true
	return false


func faixa_pontos(id: String, desloc: float, inverter: bool) -> Array:
	var pontos: Array = (rua_por_id(id)["pontos"] as Array).duplicate()
	if inverter:
		pontos.reverse()
	var resultado: Array = []
	for i in range(pontos.size()):
		var anterior: Vector2 = pontos[maxi(i - 1, 0)]
		var proximo: Vector2 = pontos[mini(i + 1, pontos.size() - 1)]
		var direcao := (proximo - anterior).normalized()
		var direita := Vector2(-direcao.y, direcao.x)
		var p: Vector2 = pontos[i] + direita * desloc
		resultado.append(Vector3(p.x, 0, p.y))
	return resultado


func _faixa_entre(id: String, de: float, para: float, desloc: float) -> Array:
	# Trecho de faixa entre dois valores do eixo principal da rua (z ou x)
	var rua := rua_por_id(id)
	var pontos: Array = rua["pontos"]
	var eixo_z := absf((pontos[pontos.size() - 1] as Vector2).y - (pontos[0] as Vector2).y) >= absf((pontos[pontos.size() - 1] as Vector2).x - (pontos[0] as Vector2).x)
	var inverter := para < de
	var faixa := faixa_pontos(id, desloc, inverter)
	var resultado: Array = []
	var ultimo := Vector3(9999, 0, 9999)
	for ponto in faixa:
		var valor: float = ponto.z if eixo_z else ponto.x
		var dentro := valor >= minf(de, para) - 2.0 and valor <= maxf(de, para) + 2.0
		if dentro and ponto.distance_to(ultimo) >= 14.0:
			resultado.append(ponto)
			ultimo = ponto
	return resultado


func rota_loop_rua(id: String, desloc: float = 4.2) -> Array:
	var ida := faixa_pontos(id, desloc, false)
	var volta := faixa_pontos(id, desloc, true)
	var rota: Array = []
	rota.append_array(ida)
	rota.append_array(_arco_retorno(ida[ida.size() - 1], volta[0]))
	rota.append_array(volta)
	rota.append_array(_arco_retorno(volta[volta.size() - 1], ida[0]))
	return rota


func _arco_retorno(de: Vector3, para: Vector3) -> Array:
	var centro := (de + para) * 0.5
	var raio := de.distance_to(para) * 0.5
	var ang_ini := atan2(de.z - centro.z, de.x - centro.x)
	var pontos: Array = []
	for i in range(1, 6):
		var ang := ang_ini + PI * float(i) / 6.0
		pontos.append(Vector3(centro.x + cos(ang) * raio, 0, centro.z + sin(ang) * raio))
	return pontos


func rota_calcada_rua(id: String, desloc: float) -> Array:
	var ida := faixa_pontos(id, desloc, false)
	var volta := faixa_pontos(id, desloc, true)
	var rota: Array = []
	rota.append_array(ida)
	rota.append_array(volta)
	return rota


func rota_malha(de: Vector3, para: Vector3) -> Array:
	# Caminho mais curto pelo grafo da malha organica (Dijkstra)
	var ini := _no_mais_proximo(Vector2(de.x, de.z))
	var fim := _no_mais_proximo(Vector2(para.x, para.z))
	var total := grafo_nos.size()
	var dist: Array = []
	var anterior: Array = []
	var visitado: Array = []
	for i in range(total):
		dist.append(1e18)
		anterior.append(-1)
		visitado.append(false)
	dist[ini] = 0.0
	for _passo in range(total):
		var atual := -1
		var menor := 1e18
		for i in range(total):
			if not visitado[i] and float(dist[i]) < menor:
				menor = float(dist[i])
				atual = i
		if atual == -1 or atual == fim:
			break
		visitado[atual] = true
		for aresta in grafo_arestas[atual]:
			var viz: int = aresta[0]
			var nova: float = float(dist[atual]) + float(aresta[1])
			if nova < float(dist[viz]):
				dist[viz] = nova
				anterior[viz] = atual
	var caminho: Array = []
	var cursor := fim
	while cursor != -1:
		caminho.append(cursor)
		if cursor == ini:
			break
		cursor = anterior[cursor]
	caminho.reverse()
	var pontos: Array = []
	var ultimo := de
	for idx_no in caminho:
		var p2: Vector2 = grafo_nos[idx_no]
		var ponto := Vector3(p2.x, 0, p2.y)
		if ponto.distance_to(ultimo) > 3.0:
			pontos.append(ponto)
			ultimo = ponto
	if pontos.is_empty() or (pontos[pontos.size() - 1] as Vector3).distance_to(para) > 0.5:
		pontos.append(para)
	return pontos


func _no_mais_proximo(p: Vector2) -> int:
	var melhor := 0
	var menor := 1e18
	for i in range(grafo_nos.size()):
		var d: float = p.distance_squared_to(grafo_nos[i])
		if d < menor:
			menor = d
			melhor = i
	return melhor


func ponto_na_rua_mais_proxima(pos: Vector3, desloc_calcada: float = 0.0) -> Vector3:
	var info := info_rua_mais_proxima(pos)
	var centro: Vector3 = info["ponto"]
	if desloc_calcada == 0.0:
		return centro
	var tangente: Vector2 = info["tangente"]
	var direita := Vector2(-tangente.y, tangente.x)
	var lado := 1.0 if Vector2(pos.x - centro.x, pos.z - centro.z).dot(direita) >= 0.0 else -1.0
	return centro + Vector3(direita.x, 0, direita.y) * lado * (float(info["meia"]) + desloc_calcada)


# ----- Render da malha: fitas de asfalto/calcada seguindo as curvas -----
func _fita(pontos: Array, desloc_ini: float, desloc_fim: float, y: float, mat: Material, tile: float) -> void:
	var verts := PackedVector3Array()
	var normais := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var acumulado := 0.0
	for i in range(pontos.size()):
		var anterior: Vector2 = pontos[maxi(i - 1, 0)]
		var proximo: Vector2 = pontos[mini(i + 1, pontos.size() - 1)]
		var direcao := (proximo - anterior).normalized()
		var direita := Vector2(-direcao.y, direcao.x)
		if i > 0:
			acumulado += (pontos[i] as Vector2).distance_to(pontos[i - 1])
		var a: Vector2 = pontos[i] + direita * desloc_ini
		var b: Vector2 = pontos[i] + direita * desloc_fim
		verts.append(Vector3(a.x, y, a.y))
		verts.append(Vector3(b.x, y, b.y))
		normais.append(Vector3.UP)
		normais.append(Vector3.UP)
		uvs.append(Vector2(desloc_ini / tile, acumulado / tile))
		uvs.append(Vector2(desloc_fim / tile, acumulado / tile))
		if i > 0:
			var base := (i - 1) * 2
			indices.append_array([base, base + 1, base + 2, base + 1, base + 3, base + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normais
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	malha.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func criar_malha_ruas() -> void:
	var mat_asfalto := material_pbr(TEX_ASFALTO, Color(0.58, 0.58, 0.6), 1.0, 1.0, 0.0, 0.9)
	# v27: asfalto mais fosco e microrelevo contido para evitar aspecto plastico.
	mat_asfalto.normal_scale = 0.52
	mat_asfalto.roughness = 0.9
	var mat_calcada := material_pbr(TEX_CALCADA, Color(1.02, 1.0, 0.96), 1.0, 1.0, 0.0, 0.94)
	mat_calcada.normal_scale = 0.68
	var mat_ciclovia := material(Color(0.16, 0.34, 0.26), 0.04)
	var mat_faixa := material(Color(0.88, 0.88, 0.86), 0.12)
	var idx_rua := 0
	for rua in ruas_malha:
		var pontos: Array = rua["pontos"]
		var meia: float = rua["meia"]
		var tipo: String = rua["tipo"]
		var cor: Color = rua["cor"]
		var y := 0.05 + float(idx_rua) * 0.0016
		idx_rua += 1
		if tipo in ["avenida", "transversal", "diagonal"]:
			_fita(pontos, -(meia + 5.0), meia + 5.0, y - 0.02, mat_calcada, 0.85)
		elif tipo == "residencial":
			_fita(pontos, -(meia + 2.6), meia + 2.6, y - 0.02, mat_calcada, 0.85)
		_fita(pontos, -meia, meia, y, mat_asfalto, 2.0)
		# Meio-fio neon continuo acompanhando a curva
		_fita(pontos, meia + 0.02, meia + 0.26, y + 0.03, material(cor.darkened(0.35), 0.55), 4.0)
		_fita(pontos, -(meia + 0.26), -(meia + 0.02), y + 0.03, material(cor.darkened(0.35), 0.55), 4.0)
		if tipo == "avenida":
			_fita(pontos, 4.32, 4.48, y + 0.02, mat_faixa, 4.0)
			_fita(pontos, -4.48, -4.32, y + 0.02, mat_faixa, 4.0)
		if str(rua["id"]) in ["oeste", "leste"]:
			var lado_ciclo := 6.9 if str(rua["id"]) == "oeste" else -6.9
			_fita(pontos, lado_ciclo - 0.85, lado_ciclo + 0.85, y + 0.015, mat_ciclovia, 4.0)
		# Faixa central tracejada orientada pela curva
		var acumulado := 0.0
		var proxima_faixa := 6.0
		for i in range(pontos.size() - 1):
			var a: Vector2 = pontos[i]
			var b: Vector2 = pontos[i + 1]
			acumulado += a.distance_to(b)
			if acumulado >= proxima_faixa:
				proxima_faixa += 12.0
				var direcao := (b - a).normalized()
				var faixa := caixa(self, Vector3(b.x, y + 0.025, b.y), Vector3(0.3, 0.03, 4.2), Color(0.92, 0.72, 0.28), 0.18)
				faixa.rotation.y = atan2(direcao.x, direcao.y)
				aplicar_visibilidade(faixa, 240.0)
	# Rotatorias: disco de asfalto, ilha central e anel neon
	for rot in rotatorias_malha:
		var centro: Vector2 = rot["centro"]
		var raio: float = rot["raio"]
		var disco := cilindro(self, Vector3(centro.x, 0.07, centro.y), raio + 2.0, 0.1, Color(0.16, 0.17, 0.26))
		disco.mesh.material = mat_asfalto
		var ilha := cilindro(self, Vector3(centro.x, 0.35, centro.y), raio - 6.5, 0.7, Color(0.14, 0.3, 0.24), Vector3.ZERO, 0.3)
		ilha.mesh.material = material_pbr(TEX_PEDRA, Color(0.62, 0.6, 0.56), 6.0, 2.0)
		var anel := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = raio - 6.9
		torus.outer_radius = raio - 6.3
		torus.rings = 40
		torus.ring_segments = 6
		torus.material = material(Color(0.85, 0.68, 0.32), 0.7)
		anel.mesh = torus
		anel.position = Vector3(centro.x, 0.75, centro.y)
		add_child(anel)
		criar_palmeira(Vector3(centro.x, 0.6, centro.y))
		# Paisagismo da rotatoria (v26): grama, arbustos e flores
		var grama := cilindro(self, Vector3(centro.x, 0.78, centro.y), raio - 7.2, 0.16, Color(0.3, 0.45, 0.26))
		grama.mesh.material = material_grama()
		aplicar_visibilidade(grama, 260.0)
		for i_flor in range(14):
			var ang_flor := float(i_flor) * TAU / 14.0
			var pos_flor := Vector3(centro.x + cos(ang_flor) * (raio - 8.6), 1.05, centro.y + sin(ang_flor) * (raio - 8.6))
			var arbusto := esfera_mat(self, pos_flor, 0.85, material_folhagem(Color(0.75, 0.85, 0.7)))
			arbusto.scale = Vector3(1.25, 0.7, 1.25)
			aplicar_visibilidade(arbusto, 220.0)
			var flor := esfera(self, pos_flor + Vector3(0, 0.45, 0), 0.3,
				[Color(0.85, 0.45, 0.55), Color(0.9, 0.72, 0.35), Color(0.75, 0.55, 0.8)][i_flor % 3], 0.15)
			aplicar_visibilidade(flor, 200.0)
		colisao_caixa(Vector3(centro.x, 2.0, centro.y), Vector3((raio - 6.5) * 1.5, 4.0, (raio - 6.5) * 1.5))
	# Cul-de-sacs: pracinha redonda no fim da rua residencial
	for fim in culdesacs_malha:
		var disco_fim := cilindro(self, Vector3(fim.x, 0.07, fim.y), 10.0, 0.1, Color(0.16, 0.17, 0.26))
		disco_fim.mesh.material = mat_asfalto
		criar_palmeira(Vector3(fim.x, 0, fim.y))
	# Faixas de pedestres e placas nos cruzamentos principais
	for cruz in [[Vector2(6, -88), "SAHARA AVE"], [Vector2(-4, 58), "FLAMINGO RD"],
			[Vector2(8, -190), "CHARLESTON BLVD"], [Vector2(10, 190), "TROPICANA AVE"],
			[Vector2(-128, -88), "SAHARA × RAINBOW"], [Vector2(136, -88), "SAHARA × MARYLAND"]]:
		var centro_cruz: Vector2 = cruz[0]
		for i in range(6):
			var desloc := -6.25 + float(i) * 2.5
			caixa(self, Vector3(centro_cruz.x + desloc, 0.11, centro_cruz.y - 12.5), Vector3(1.5, 0.03, 3.6), Color(0.9, 0.9, 0.88), 0.1)
			caixa(self, Vector3(centro_cruz.x + desloc, 0.11, centro_cruz.y + 12.5), Vector3(1.5, 0.03, 3.6), Color(0.9, 0.9, 0.88), 0.1)
		placa_v20(str(cruz[1]), Vector3(centro_cruz.x - 15.5, 5.6, centro_cruz.y - 13.5), Color(0.75, 0.95, 1), 0.008, 90.0)
	# Semaforos decorativos nos cruzamentos da Strip
	for centro_sema in [Vector2(6, -88), Vector2(-4, 58), Vector2(8, -190), Vector2(10, 190)]:
		for canto in [Vector2(-10.5, -10.5), Vector2(10.5, 10.5)]:
			var pos_sema: Vector2 = centro_sema + canto
			cilindro(self, Vector3(pos_sema.x, 2.6, pos_sema.y), 0.09, 5.2, Color(0.2, 0.22, 0.28))
			caixa(self, Vector3(pos_sema.x, 5.5, pos_sema.y), Vector3(0.5, 1.5, 0.5), Color(0.05, 0.05, 0.08))
			esfera(self, Vector3(pos_sema.x, 5.95, pos_sema.y), 0.17, Color(1, 0.15, 0.2), 1.6)
			esfera(self, Vector3(pos_sema.x, 5.05, pos_sema.y), 0.17, Color(0.2, 1, 0.45), 2.0)
	# Luzes da avenida seguindo a curva da Strip
	for i in range(8):
		var z_luz := -150.0 + float(i) * 43.0
		var luz_rua := OmniLight3D.new()
		luz_rua.position = Vector3(centro_avenida(0.0, z_luz), 10, z_luz)
		luz_rua.light_color = Color(1.0, 0.85, 0.6)
		luz_rua.light_energy = 0.5
		luz_rua.omni_range = 34.0
		add_child(luz_rua)
	# Reflexos molhados de neon perto das portas da Strip
	for z_ref in [-132.0, -48.0, 18.0]:
		var cx_ref := centro_avenida(0.0, z_ref)
		caixa_mat(self, Vector3(cx_ref - 6.2, 0.1, z_ref), Vector3(3.6, 0.02, 15), material_brilho(Color(1, 0.25, 0.7), 0.55, 0.2))
		caixa_mat(self, Vector3(cx_ref + 6.2, 0.1, z_ref), Vector3(3.6, 0.02, 15), material_brilho(Color(0.15, 0.8, 1), 0.55, 0.2))
	# Casas alinhadas as ruas residenciais curvas
	var cores_casa := [Color(0.85, 0.78, 0.68), Color(0.78, 0.68, 0.58), Color(0.7, 0.76, 0.82), Color(0.88, 0.72, 0.6)]
	var idx_casa := 0
	for rua in ruas_malha:
		if str(rua["tipo"]) != "residencial":
			continue
		var pontos: Array = rua["pontos"]
		var acumulado_casa := 0.0
		for i in range(1, pontos.size()):
			acumulado_casa += (pontos[i] as Vector2).distance_to(pontos[i - 1])
			if acumulado_casa < 26.0:
				continue
			acumulado_casa = 0.0
			var direcao: Vector2 = ((pontos[i] as Vector2) - (pontos[i - 1] as Vector2)).normalized()
			var direita := Vector2(-direcao.y, direcao.x)
			for lado in [-1.0, 1.0]:
				var pos_casa: Vector2 = pontos[i] + direita * lado * 12.5
				if float(info_rua_mais_proxima(Vector3(pos_casa.x, 0, pos_casa.y))["dist"]) < 10.5:
					continue
				casa_v20(Vector3(pos_casa.x, 0, pos_casa.y), cores_casa[idx_casa % cores_casa.size()], atan2(-direita.x * lado, -direita.y * lado))
				idx_casa += 1


func material(cor: Color, emissao: float = 0.0, metalico: float = 0.0) -> StandardMaterial3D:
	var chave := str(cor) + "|" + str(emissao) + "|" + str(metalico)
	if cache_materiais.has(chave):
		return cache_materiais[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.metallic = metalico
	# v28: fosco de verdade (antes 0.38 = plastico brilhante em tudo)
	m.roughness = 0.55 if emissao > 0.0 else 0.78
	m.metallic_specular = 0.32
	if emissao > 0.0:
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = emissao
	cache_materiais[chave] = m
	return m


func material_pbr(texturas: Array, cor: Color, repete_x: float, repete_y: float, metalico: float = 0.0, rugosidade: float = 1.0) -> StandardMaterial3D:
	var chave := "pbr|" + str(texturas[0].resource_path) + "|" + str(cor) + "|" + str(repete_x) + "|" + str(repete_y) + "|" + str(metalico) + "|" + str(rugosidade)
	if cache_materiais.has(chave):
		return cache_materiais[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.albedo_texture = texturas[0]
	m.normal_enabled = true
	m.normal_texture = texturas[1]
	m.normal_scale = 0.85
	m.roughness = rugosidade
	m.roughness_texture = texturas[2]
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.metallic = metalico
	m.uv1_scale = Vector3(repete_x, repete_y, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cache_materiais[chave] = m
	return m


func material_brilho(cor: Color, emissao: float, transparencia: float) -> StandardMaterial3D:
	var chave := "brilho|" + str(cor) + "|" + str(emissao) + "|" + str(transparencia)
	if cache_materiais.has(chave):
		return cache_materiais[chave]
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(cor.r, cor.g, cor.b, transparencia)
	m.metallic = 0.6
	m.roughness = 0.12
	m.emission_enabled = true
	m.emission = cor
	m.emission_energy_multiplier = emissao
	cache_materiais[chave] = m
	return m


func material_janelas(semente: int, tom: Color) -> StandardMaterial3D:
	if materiais_janela.size() > semente:
		return materiais_janela[semente]
	var img := Image.create(512, 1024, false, Image.FORMAT_RGB8)
	img.fill(Color(0.16, 0.18, 0.22))
	for andar in range(24):
		for janela in range(10):
			var v := sin(float(semente * 31 + andar * 17 + janela * 7) * 12.9898) * 43758.5453
			var sorte: float = v - floorf(v)
			var x0 := 6 + janela * 51
			var y0 := 6 + andar * 42
			# moldura da janela
			img.fill_rect(Rect2i(x0, y0, 40, 32), Color(0.42, 0.42, 0.44))
			var cor_janela := Color(0.24, 0.33, 0.44)
			if sorte > 0.978:
				cor_janela = Color(0.98, 0.8, 0.45)
			elif sorte > 0.955:
				cor_janela = tom.darkened(0.3)
			elif sorte > 0.92:
				cor_janela = Color(0.42, 0.54, 0.68)
			# vidro com gradiente vertical (reflexo do ceu/neon)
			for linha in range(28):
				var f := float(linha) / 27.0
				var c := cor_janela.lerp(Color(0.62, 0.72, 0.86), (1.0 - f) * 0.3)
				img.fill_rect(Rect2i(x0 + 2, y0 + 2 + linha, 36, 1), c)
			# persiana em algumas janelas acesas
			if sorte > 0.86 and sorte < 0.9:
				for faixa in range(5):
					img.fill_rect(Rect2i(x0 + 2, y0 + 4 + faixa * 5, 36, 2), cor_janela.darkened(0.45))
			# divisor central
			img.fill_rect(Rect2i(x0 + 19, y0 + 2, 2, 28), Color(0.08, 0.09, 0.12))
	var textura := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.92, 0.96)
	m.albedo_texture = textura
	m.emission_enabled = true
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	m.emission = Color(0.9, 0.95, 1.0)
	m.emission_texture = textura
	m.emission_energy_multiplier = 0.9
	m.roughness = 0.22
	m.metallic = 0.35
	m.clearcoat_enabled = true
	m.clearcoat = 0.7
	m.clearcoat_roughness = 0.12
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	while materiais_janela.size() <= semente:
		materiais_janela.append(m)
	materiais_janela[semente] = m
	return m


func material_vidro(neon: Color) -> StandardMaterial3D:
	var chave := "vidro|" + str(neon)
	if cache_materiais.has(chave):
		return cache_materiais[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.06, 0.12, 0.22)
	# Vidro arquitetonico escuro: reflexo definido, sem parecer metal cromado.
	m.metallic = 0.76
	m.roughness = 0.15
	m.clearcoat_enabled = true
	m.clearcoat = 0.72
	m.clearcoat_roughness = 0.18
	m.emission_enabled = true
	m.emission = neon
	m.emission_energy_multiplier = 0.12
	cache_materiais[chave] = m
	return m


func aplicar_materiais(raiz: Node, mapa: Dictionary) -> void:
	# Troca materiais do modelo .glb pelo nome (Terno, Carroceria, Neon...)
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var original := mi.mesh.surface_get_material(i)
			if original != null:
				# Blender as vezes exporta "Fachada.001"; casa pelo nome base
				var nome_base := original.resource_name.split(".")[0]
				if mapa.has(nome_base):
					mi.set_surface_override_material(i, mapa[nome_base])


func aprimorar_materiais_humanos(raiz: Node3D) -> void:
	# v27: refinamento sutil dos materiais humanos. Duplica os materiais para
	# nao alterar os recursos compartilhados/importados dos arquivos GLB.
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var atual: Material = mi.get_surface_override_material(i)
			if atual == null:
				atual = mi.mesh.surface_get_material(i)
			if not (atual is StandardMaterial3D):
				continue
			var nome := atual.resource_name.to_lower()
			var material_novo := (atual as StandardMaterial3D).duplicate() as StandardMaterial3D
			if nome.contains("high-poly") or nome.contains("human.body") or nome.contains("human.ears"):
				# Pele: resposta de luz mais suave, sem brilho plastificado.
				material_novo.metallic = 0.0
				material_novo.roughness = clampf(material_novo.roughness, 0.48, 0.62)
				material_novo.clearcoat_enabled = true
				material_novo.clearcoat = 0.08
				material_novo.clearcoat_roughness = 0.48
			elif nome.contains("hair") or nome.contains("cabelo"):
				# Cabelo com reflexo mais estreito e controlado.
				material_novo.metallic = 0.0
				material_novo.roughness = clampf(material_novo.roughness, 0.42, 0.58)
				material_novo.anisotropy_enabled = true
				material_novo.anisotropy = 0.18
			elif nome.contains("human.lips"):
				material_novo.metallic = 0.0
				material_novo.roughness = 0.42
			else:
				continue
			mi.set_surface_override_material(i, material_novo)


func adicionar_luz_recorte_personagem(raiz: Node3D) -> void:
	# Duas luzes locais discretas destacam volume do rosto sem sombras extras.
	var luz_principal := OmniLight3D.new()
	luz_principal.name = "LuzRetratoQuente"
	luz_principal.position = Vector3(-1.15, 2.65, 1.25)
	luz_principal.light_color = Color(1.0, 0.84, 0.7)
	luz_principal.light_energy = 0.28
	luz_principal.omni_range = 4.6
	luz_principal.shadow_enabled = false
	raiz.add_child(luz_principal)
	var luz_recorte := OmniLight3D.new()
	luz_recorte.name = "LuzRecorteFria"
	luz_recorte.position = Vector3(0.9, 2.45, -1.35)
	luz_recorte.light_color = Color(0.48, 0.68, 1.0)
	luz_recorte.light_energy = 0.34
	luz_recorte.omni_range = 3.8
	luz_recorte.shadow_enabled = false
	raiz.add_child(luz_recorte)


func material_pintura(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.metallic = 0.25
	m.roughness = 0.34
	m.clearcoat_enabled = true
	m.clearcoat = 0.9
	m.clearcoat_roughness = 0.08
	m.metallic_specular = 0.65
	return m


func caixa(pai: Node, pos: Vector3, tamanho: Vector3, cor: Color, emissao: float = 0.0, metalico: float = 0.0) -> MeshInstance3D:
	return caixa_mat(pai, pos, tamanho, material(cor, emissao, metalico))


func caixa_mat(pai: Node, pos: Vector3, tamanho: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var chave := "caixa|" + str(tamanho) + "|" + str(mat.get_instance_id())
	if cache_meshes.has(chave):
		mi.mesh = cache_meshes[chave]
	else:
		var mesh := BoxMesh.new()
		mesh.size = tamanho
		mesh.material = mat
		cache_meshes[chave] = mesh
		mi.mesh = mesh
	mi.position = pos
	pai.add_child(mi)
	return mi


func esfera(pai: Node, pos: Vector3, raio: float, cor: Color, emissao: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = raio
	mesh.height = raio * 2.0
	mesh.radial_segments = 20
	mesh.rings = 12
	mesh.material = material(cor, emissao)
	mi.mesh = mesh
	mi.position = pos
	pai.add_child(mi)
	return mi


const TEX_FOLHAGEM := preload("res://assets/texturas_v28/folhagem_cor.jpg")
const TEX_FOLHAGEM_N := preload("res://assets/texturas_v28/folhagem_normal.jpg")
const TEX_GRAMA := preload("res://assets/texturas_v28/grama_cor.jpg")


func material_folhagem(tom: Color) -> StandardMaterial3D:
	# v28: arbusto com textura de folhas e relevo, nao bola verde lisa
	var chave := "folhagem|" + str(tom)
	if cache_materiais.has(chave):
		return cache_materiais[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = tom
	m.albedo_texture = TEX_FOLHAGEM
	m.normal_enabled = true
	m.normal_texture = TEX_FOLHAGEM_N
	m.normal_scale = 1.1
	m.roughness = 0.95
	m.metallic_specular = 0.15
	m.uv1_scale = Vector3(2.5, 2.5, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cache_materiais[chave] = m
	return m


func material_grama() -> StandardMaterial3D:
	if cache_materiais.has("grama_v28"):
		return cache_materiais["grama_v28"]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.82, 0.9, 0.78)
	m.albedo_texture = TEX_GRAMA
	m.roughness = 0.96
	m.metallic_specular = 0.12
	m.uv1_scale = Vector3(7.0, 7.0, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cache_materiais["grama_v28"] = m
	return m


func esfera_mat(pai: Node, pos: Vector3, raio: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = raio
	mesh.height = raio * 2.0
	mesh.radial_segments = 24
	mesh.rings = 14
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	pai.add_child(mi)
	return mi


func cilindro(pai: Node, pos: Vector3, raio: float, altura: float, cor: Color, rotacao: Vector3 = Vector3.ZERO, emissao: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = raio
	mesh.bottom_radius = raio
	mesh.height = altura
	mesh.radial_segments = 20
	mesh.material = material(cor, emissao, 0.25)
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rotacao
	pai.add_child(mi)
	return mi


func colisao_caixa(pos: Vector3, tamanho: Vector3) -> void:
	var corpo := StaticBody3D.new()
	corpo.position = pos
	var forma := CollisionShape3D.new()
	var caixa_forma := BoxShape3D.new()
	caixa_forma.size = tamanho
	forma.shape = caixa_forma
	corpo.add_child(forma)
	add_child(corpo)


func _ready() -> void:
	construir_malha()
	criar_ambiente()
	criar_cidade()
	criar_mapa_real_v20()
	if na_web:
		mesclar_estaticos_web()
	criar_personagem()
	criar_luna_e_rival()
	criar_personagens_vida()
	criar_carro()
	criar_transito()
	criar_pedestres()
	criar_transportes()
	if na_web:
		for no in find_children("*", "Label3D", true, false):
			(no as Label3D).visibility_range_end = 170.0
		for item in transito:
			aplicar_visibilidade(item["no"], 110.0)
		for item in pedestres:
			aplicar_visibilidade(item["no"], 90.0)
		for item in personagens_vida:
			aplicar_visibilidade(item["no"], 90.0)
	criar_interface()
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.far = 520.0 if na_web else 900.0
	if na_web:
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		get_viewport().scaling_3d_scale = 0.75
	add_child(camera)
	if EstadoJogo.retorno_local != "":
		for porta in portas:
			if str(porta["id"]) == EstadoJogo.retorno_local:
				var pos_porta: Vector3 = porta["pos"]
				jogador.global_position = pos_porta + Vector3(3.6 if pos_porta.x < 0 else -3.6, 0.05, 0)
		EstadoJogo.retorno_local = ""
	if EstadoJogo.teste_ativo:
		dirigindo = true
		jogador.visible = false
		jogador.global_position = carro.global_position
	EstadoJogo.gerar_eventos_do_dia()
	aplicar_ciclo_dia_noite()
	criar_marcadores_v15()
	atualizar_hud()
	if EstadoJogo.teste_ativo:
		aviso.text = "TEST DRIVE: " + str(maxi(0, int(EstadoJogo.teste_tempo))) + "s restantes. Dirija pela avenida!"
	else:
		aviso.text = "Versão 28 — repaginada completa: mais real em tudo! " + EstadoJogo.texto_objetivo_historia() + "."


# v24 web: a cidade estatica tinha ~9.800 objetos e ~9.200 draw calls por
# frame; no WebGL2 (tablet/SwiftShader) a geometria inteira sumia (tela
# preta com HUD). Aqui a geometria estatica e fundida em poucas malhas
# (baldes por textura/emissao/rugosidade, cor por vertice, chunks espaciais
# para culling): visual igual, draws despencam de milhares para centenas.
const SHADER_MESCLADO := """
shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_rugosidade : filter_linear_mipmap, repeat_enable;
uniform float usa_albedo = 0.0;
uniform float usa_normal = 0.0;
uniform float usa_rugosidade = 0.0;
uniform float emissao_energia = 0.0;
uniform float rugosidade_v = 0.5;
uniform float metalico_v = 0.0;
varying vec4 cor_vertice;
void vertex() { cor_vertice = COLOR; }
void fragment() {
	vec4 alb = cor_vertice;
	if (usa_albedo > 0.5) { alb *= texture(tex_albedo, UV); }
	ALBEDO = alb.rgb;
	ALPHA = alb.a;
	ROUGHNESS = usa_rugosidade > 0.5 ? texture(tex_rugosidade, UV).r * rugosidade_v : rugosidade_v;
	METALLIC = metalico_v;
	if (usa_normal > 0.5) { NORMAL_MAP = texture(tex_normal, UV).rgb; NORMAL_MAP_DEPTH = 0.85; }
	EMISSION = alb.rgb * emissao_energia;
}
"""

func mesclar_estaticos_web() -> void:
	var baldes: Dictionary = {}
	var remover: Array = []
	for no in find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null or not mi.visible or mi.name == "MarcadorInteracao":
			continue
		var base: Transform3D = mi.global_transform
		var chunk := str(int(floor(base.origin.x / 180.0))) + "," + str(int(floor(base.origin.z / 180.0)))
		for i in range(mi.mesh.get_surface_count()):
			var mat: Material = mi.get_surface_override_material(i)
			if mat == null:
				mat = mi.mesh.surface_get_material(i)
			var cor := Color.WHITE
			var emissao := 0.0
			var rugosidade := 0.5
			var metalico := 0.0
			var tex_albedo: Texture2D = null
			var tex_normal: Texture2D = null
			var tex_rug: Texture2D = null
			var uv_escala := Vector2.ONE
			var uv_desloc := Vector2.ZERO
			if mat is StandardMaterial3D:
				var sm := mat as StandardMaterial3D
				cor = sm.albedo_color
				tex_albedo = sm.albedo_texture
				if sm.normal_enabled:
					tex_normal = sm.normal_texture
				tex_rug = sm.roughness_texture
				rugosidade = sm.roughness
				metalico = sm.metallic
				uv_escala = Vector2(sm.uv1_scale.x, sm.uv1_scale.y)
				uv_desloc = Vector2(sm.uv1_offset.x, sm.uv1_offset.y)
				if sm.emission_enabled:
					emissao = sm.emission_energy_multiplier
					if sm.emission_texture != null and tex_albedo == null:
						tex_albedo = sm.emission_texture
					if sm.emission_operator == BaseMaterial3D.EMISSION_OP_MULTIPLY:
						cor = cor * sm.emission
					else:
						cor = sm.emission
						cor.a = sm.albedo_color.a
			var chave := chunk + "|" + str(tex_albedo.get_instance_id() if tex_albedo else 0) + "|" + str(tex_normal.get_instance_id() if tex_normal else 0) + "|" + str(tex_rug.get_instance_id() if tex_rug else 0) + "|" + str(snappedf(emissao, 0.25)) + "|" + str(snappedf(rugosidade, 0.15)) + "|" + str(snappedf(metalico, 0.15)) + "|" + ("t" if cor.a < 0.99 else "o")
			if not baldes.has(chave):
				baldes[chave] = {"verts": PackedVector3Array(), "normais": PackedVector3Array(), "uvs": PackedVector2Array(), "cores": PackedColorArray(), "indices": PackedInt32Array(), "tex_albedo": tex_albedo, "tex_normal": tex_normal, "tex_rug": tex_rug, "emissao": snappedf(emissao, 0.25), "rugosidade": snappedf(rugosidade, 0.15), "metalico": snappedf(metalico, 0.15), "transparente": cor.a < 0.99}
			var b: Dictionary = baldes[chave]
			var arrays := mi.mesh.surface_get_arrays(i)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normais: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var desloc_indice: int = b["verts"].size()
			var base_normais := base.basis.inverse().transposed()
			for j in range(verts.size()):
				b["verts"].append(base * verts[j])
				b["normais"].append((base_normais * (normais[j] if j < normais.size() else Vector3.UP)).normalized())
				var uv: Vector2 = uvs[j] if j < uvs.size() else Vector2.ZERO
				b["uvs"].append(uv * uv_escala + uv_desloc)
				b["cores"].append(cor)
			if indices.is_empty():
				for j in range(verts.size()):
					b["indices"].append(desloc_indice + j)
			else:
				for idx in indices:
					b["indices"].append(desloc_indice + idx)
		remover.append(mi)
	for mi in remover:
		(mi as Node).queue_free()
	var shader := Shader.new()
	shader.code = SHADER_MESCLADO
	var criados := 0
	for chave in baldes:
		var b: Dictionary = baldes[chave]
		if b["verts"].is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = b["verts"]
		arrays[Mesh.ARRAY_NORMAL] = b["normais"]
		arrays[Mesh.ARRAY_TEX_UV] = b["uvs"]
		arrays[Mesh.ARRAY_COLOR] = b["cores"]
		arrays[Mesh.ARRAY_INDEX] = b["indices"]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var smat := ShaderMaterial.new()
		smat.shader = shader
		if b["tex_albedo"] != null:
			smat.set_shader_parameter("tex_albedo", b["tex_albedo"])
			smat.set_shader_parameter("usa_albedo", 1.0)
		if b["tex_normal"] != null:
			smat.set_shader_parameter("tex_normal", b["tex_normal"])
			smat.set_shader_parameter("usa_normal", 1.0)
		if b["tex_rug"] != null:
			smat.set_shader_parameter("tex_rugosidade", b["tex_rug"])
			smat.set_shader_parameter("usa_rugosidade", 1.0)
		smat.set_shader_parameter("emissao_energia", b["emissao"])
		smat.set_shader_parameter("rugosidade_v", b["rugosidade"])
		smat.set_shader_parameter("metalico_v", b["metalico"])
		am.surface_set_material(0, smat)
		var mmi := MeshInstance3D.new()
		mmi.mesh = am
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		criados += 1
	print("v24 web: ", remover.size(), " objetos estaticos fundidos em ", criados, " malhas")


func criar_ambiente() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env_ref = env
	var ceu := Sky.new()
	var mat_ceu := ProceduralSkyMaterial.new()
	mat_ceu_ref = mat_ceu
	mat_ceu.sky_top_color = Color(0.008, 0.012, 0.06)
	mat_ceu.sky_horizon_color = Color(0.22, 0.08, 0.38)
	mat_ceu.sky_curve = 0.09
	mat_ceu.sky_energy_multiplier = 1.15
	mat_ceu.ground_bottom_color = Color(0.01, 0.01, 0.04)
	mat_ceu.ground_horizon_color = Color(0.16, 0.06, 0.3)
	mat_ceu.sun_angle_max = 12.0
	ceu.sky_material = mat_ceu
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if na_web else Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.38
	env.ambient_light_color = Color(0.45, 0.5, 0.85)
	env.ambient_light_energy = 1.12
	env.fog_enabled = true
	env.fog_light_color = Color(0.1, 0.06, 0.24)
	env.fog_density = 0.0022
	env.glow_enabled = not na_web
	env.glow_intensity = 0.4
	env.glow_strength = 0.9
	env.glow_bloom = 0.02
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if na_web else Environment.TONE_MAPPER_FILMIC
	if not na_web:
		env.tonemap_exposure = 1.0
		env.tonemap_white = 5.0
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 0.88  # v28: cores contidas, menos neon de dia
	if na_web:
		env.ambient_light_energy = 1.45
		env.fog_density = 0.0016
	ambiente.environment = env
	add_child(ambiente)
	var lua := DirectionalLight3D.new()
	sol_lua = lua
	lua.rotation_degrees = Vector3(-48, -32, 0)
	lua.light_color = Color(0.75, 0.82, 1)
	lua.light_energy = 0.95
	lua.shadow_enabled = not na_web
	lua.directional_shadow_max_distance = 260.0
	if not na_web:
		lua.shadow_blur = 1.25
		lua.light_angular_distance = 0.35
	add_child(lua)
	if na_web:
		criar_estrelas_e_lua()
		return
	var reflexo := ReflectionProbe.new()
	reflexo.position = Vector3(0, 7, 0)
	reflexo.size = Vector3(90, 40, 360)
	reflexo.intensity = 1.1
	reflexo.update_mode = ReflectionProbe.UPDATE_ONCE
	add_child(reflexo)
	criar_estrelas_e_lua()


func criar_estrelas_e_lua() -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var estrela_mesh := SphereMesh.new()
	estrela_mesh.radius = 0.55
	estrela_mesh.height = 1.1
	estrela_mesh.radial_segments = 6
	estrela_mesh.rings = 4
	estrela_mesh.material = material(Color(0.92, 0.96, 1.0), 2.2)
	multi.mesh = estrela_mesh
	multi.instance_count = 260
	for i in range(260):
		var a := fmod(float(i) * 2.39996, TAU)
		var elevacao := 0.22 + fmod(float(i) * 0.61803, 1.0) * 1.15
		var raio := 430.0
		var pos := Vector3(cos(a) * cos(elevacao), sin(elevacao), sin(a) * cos(elevacao)) * raio
		var escala := 0.7 + fmod(float(i) * 0.37, 1.0) * 1.5
		multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * escala), pos))
	var estrelas := MultiMeshInstance3D.new()
	estrelas.multimesh = multi
	add_child(estrelas)
	estrelas_ref = estrelas
	lua_ref = esfera(self, Vector3(-130, 118, -330), 17.0, Color(0.92, 0.95, 1.0), 1.35)
	var halo := esfera(self, Vector3(-130, 118, -332), 25.0, Color(0.65, 0.75, 1.0), 0.0)
	halo_ref = halo
	halo.mesh.material = material_brilho(Color(0.6, 0.72, 1.0), 0.7, 0.16)


func criar_cidade() -> void:
	# Chao da cidade inteira: 230 x 370 (avenida de 340 de comprimento)
	# Deserto do vale inteiro por baixo da cidade (v20)
	caixa_mat(self, Vector3(68, -0.3, 50), Vector3(980, 0.2, 880), material_pbr(TEX_PEDRA, Color(0.66, 0.56, 0.44), 120.0, 110.0))
	caixa_mat(self, Vector3(0, -0.14, 0), Vector3(390, 0.2, 560), material_pbr(TEX_PEDRA, Color(0.6, 0.56, 0.5), 150.0, 210.0))
	colisao_caixa(Vector3(68, -0.45, 50), Vector3(1000, 1, 900))
	criar_malha_ruas()
	criar_praca_fonte()
	var dados := [
		["cassino", "CASSINO NEON", -24, -132, Color(0.28, 0.05, 0.36), Color(1, 0.2, 0.65)],
		["roupas", "LOJA DE ROUPAS", 24, -132, Color(0.04, 0.2, 0.38), Color(0.1, 0.85, 1)],
		["carros", "CONCESSIONÁRIA", -24, -48, Color(0.34, 0.2, 0.04), Color(1, 0.75, 0.15)],
		["hotel", "HOTEL AURORA", 24, -48, Color(0.05, 0.3, 0.26), Color(0.25, 1, 0.75)],
		["boate", "BOATE ECLIPSE", -24, 18, Color(0.24, 0.04, 0.45), Color(0.72, 0.3, 1)],
		["restaurante", "RESTAURANTE LUXO", 24, 18, Color(0.4, 0.08, 0.08), Color(1, 0.45, 0.2)],
	]
	for i in range(dados.size()):
		var d: Array = dados[i]
		criar_predio(str(d[0]), str(d[1]), centro_avenida(0.0, float(d[3])) + float(d[2]), float(d[3]), d[4], d[5], 18.0 + float(i % 3) * 5.0, i)
	criar_lojas_bairros()
	criar_quarteiroes()
	criar_vegetacao_e_postes()
	criar_posto()
	criar_pontos_transporte()
	criar_horizonte_v28()


func criar_horizonte_v28() -> void:
	# v28: cordilheira do vale ao fundo (Red Rock a oeste) + nuvens baixas.
	# MultiMesh: 2 draw calls no total, some no fog como montanha de verdade.
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.radial_segments = 7
	var mat_montanha := StandardMaterial3D.new()
	mat_montanha.albedo_color = Color(0.42, 0.38, 0.36)
	mat_montanha.roughness = 1.0
	mat_montanha.metallic_specular = 0.1
	cone.material = mat_montanha
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = cone
	var qtd := 46
	multi.instance_count = qtd
	for i in range(qtd):
		var ang := float(i) / float(qtd) * TAU + fmod(float(i) * 0.37, 0.12)
		var raio := 620.0 + fmod(float(i) * 53.0, 130.0)
		var altura := 55.0 + fmod(float(i) * 37.0, 75.0)
		var largura := 150.0 + fmod(float(i) * 71.0, 160.0)
		var pos := Vector3(cos(ang) * raio + 68.0, altura * 0.5 - 6.0, sin(ang) * raio + 50.0)
		var base := Basis(Vector3.UP, ang * 1.7).scaled(Vector3(largura, altura, largura * 0.62))
		multi.set_instance_transform(i, Transform3D(base, pos))
	var montanhas := MultiMeshInstance3D.new()
	montanhas.multimesh = multi
	montanhas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(montanhas)
	var nuvem_mesh := SphereMesh.new()
	nuvem_mesh.radius = 1.0
	nuvem_mesh.height = 2.0
	nuvem_mesh.radial_segments = 14
	nuvem_mesh.rings = 8
	var mat_nuvem := StandardMaterial3D.new()
	mat_nuvem.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_nuvem.albedo_color = Color(0.96, 0.97, 1.0, 0.5)
	mat_nuvem.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nuvem_mesh.material = mat_nuvem
	var multi_nuvem := MultiMesh.new()
	multi_nuvem.transform_format = MultiMesh.TRANSFORM_3D
	multi_nuvem.mesh = nuvem_mesh
	multi_nuvem.instance_count = 42
	for i in range(42):
		var ang_n := fmod(float(i) * 2.39996, TAU)
		var raio_n := 260.0 + fmod(float(i) * 97.0, 340.0)
		var pos_n := Vector3(cos(ang_n) * raio_n + 68.0, 130.0 + fmod(float(i) * 41.0, 70.0), sin(ang_n) * raio_n + 50.0)
		var esc := Vector3(42.0 + fmod(float(i) * 29.0, 55.0), 5.5 + fmod(float(i) * 7.0, 4.0), 16.0 + fmod(float(i) * 13.0, 20.0))
		multi_nuvem.set_instance_transform(i, Transform3D(Basis(Vector3.UP, ang_n).scaled(esc), pos_n))
	var nuvens := MultiMeshInstance3D.new()
	nuvens.multimesh = multi_nuvem
	nuvens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nuvens)


func criar_avenidas_laterais() -> void:
	pass # v25: avenidas laterais curvas fazem parte da malha organica


func criar_rua_principal() -> void:
	# Asfalto PBR molhado: textura com pedra/trinca e rugosidade baixa nas pocas
	caixa_mat(self, Vector3(0, 0.01, 0), Vector3(17, 0.05, 500), material_pbr(TEX_ASFALTO, Color(0.62, 0.66, 0.85), 3.0, 60.0, 0.0, 0.85))
	var calcada := material_pbr(TEX_CALCADA, Color(0.42, 0.44, 0.62), 1.2, 68.0)
	caixa_mat(self, Vector3(-11.5, 0.05, 0), Vector3(6, 0.12, 500), calcada)
	caixa_mat(self, Vector3(11.5, 0.05, 0), Vector3(6, 0.12, 500), calcada)
	# Meio-fio neon continuo dos dois lados
	caixa(self, Vector3(-8.65, 0.09, 0), Vector3(0.22, 0.1, 500), Color(0.1, 0.85, 1), 1.7)
	caixa(self, Vector3(8.65, 0.09, 0), Vector3(0.22, 0.1, 500), Color(1, 0.2, 0.65), 1.7)
	for z in range(-244, 248, 12):
		if absf(float(z) + 190.0) < 12.0 or absf(float(z) + 88.0) < 12.0 or absf(float(z) - 58.0) < 12.0 or absf(float(z) - 190.0) < 12.0 or absf(float(z) - PRACA_Z) < 22.0:
			continue
		caixa(self, Vector3(0, 0.06, z), Vector3(0.3, 0.03, 4.2), Color(1, 0.82, 0.25), 0.85)
		caixa(self, Vector3(-4.4, 0.055, z + 6), Vector3(0.16, 0.025, 3.0), Color(0.75, 0.85, 1), 0.5)
		caixa(self, Vector3(4.4, 0.055, z + 6), Vector3(0.16, 0.025, 3.0), Color(0.75, 0.85, 1), 0.5)
	for i in range(8):
		var luz_rua := OmniLight3D.new()
		luz_rua.position = Vector3(0, 10, -150 + i * 43)
		luz_rua.light_color = Color(1.0, 0.85, 0.6)
		luz_rua.light_energy = 0.5
		luz_rua.omni_range = 34.0
		add_child(luz_rua)
	# Reflexos molhados de neon no asfalto perto das portas
	for z_ref in [-132.0, -48.0, 18.0]:
		caixa_mat(self, Vector3(-6.2, 0.045, z_ref), Vector3(3.6, 0.02, 15), material_brilho(Color(1, 0.25, 0.7), 0.55, 0.2))
		caixa_mat(self, Vector3(6.2, 0.045, z_ref), Vector3(3.6, 0.02, 15), material_brilho(Color(0.15, 0.8, 1), 0.55, 0.2))


func criar_rua_transversal(z_cruz: float) -> void:
	caixa_mat(self, Vector3(0, 0.025, z_cruz), Vector3(340, 0.05, 16), material_pbr(TEX_ASFALTO, Color(0.62, 0.66, 0.85), 60.0, 2.8, 0.0, 0.85))
	var calcada := material_pbr(TEX_CALCADA, Color(0.42, 0.44, 0.62), 39.0, 1.1)
	caixa_mat(self, Vector3(0, 0.045, z_cruz - 10.8), Vector3(340, 0.1, 5.4), calcada)
	caixa_mat(self, Vector3(0, 0.045, z_cruz + 10.8), Vector3(340, 0.1, 5.4), calcada)
	caixa(self, Vector3(0, 0.09, z_cruz - 8.15), Vector3(340, 0.1, 0.22), Color(0.72, 0.3, 1), 1.5)
	caixa(self, Vector3(0, 0.09, z_cruz + 8.15), Vector3(340, 0.1, 0.22), Color(0.25, 1, 0.75), 1.5)
	for x in range(-164, 168, 12):
		if absf(float(x)) < 14.0:
			continue
		caixa(self, Vector3(x, 0.065, z_cruz), Vector3(4.2, 0.03, 0.3), Color(1, 0.82, 0.25), 0.85)
	# Faixas de pedestres e semaforos em todos os cruzamentos da grade
	for x_av_cruz in AVENIDAS_X:
		for i in range(6):
			var desloc := -6.25 + float(i) * 2.5
			caixa(self, Vector3(float(x_av_cruz) + desloc, 0.07, z_cruz - 11.5), Vector3(1.5, 0.03, 3.6), Color(0.9, 0.9, 0.88), 0.1)
			caixa(self, Vector3(float(x_av_cruz) + desloc, 0.07, z_cruz + 11.5), Vector3(1.5, 0.03, 3.6), Color(0.9, 0.9, 0.88), 0.1)
			caixa(self, Vector3(float(x_av_cruz) - 12.5, 0.07, z_cruz + desloc * 0.92), Vector3(3.6, 0.03, 1.4), Color(0.9, 0.9, 0.88), 0.1)
			caixa(self, Vector3(float(x_av_cruz) + 12.5, 0.07, z_cruz + desloc * 0.92), Vector3(3.6, 0.03, 1.4), Color(0.9, 0.9, 0.88), 0.1)
	var nome_rua := Label3D.new()
	nome_rua.text = nome_transversal(z_cruz)
	nome_rua.font_size = 96
	nome_rua.pixel_size = 0.008
	nome_rua.modulate = Color(0.75, 0.95, 1)
	nome_rua.outline_size = 14
	nome_rua.outline_modulate = Color(0, 0, 0, 0.85)
	nome_rua.position = Vector3(-15.5, 5.6, z_cruz - 13.5)
	nome_rua.rotation_degrees = Vector3(0, 90, 0)
	add_child(nome_rua)
	for canto in [Vector3(-10.5, 0, z_cruz - 10.5), Vector3(10.5, 0, z_cruz + 10.5), Vector3(-130.5, 0, z_cruz - 10.5), Vector3(-109.5, 0, z_cruz + 10.5), Vector3(109.5, 0, z_cruz - 10.5), Vector3(130.5, 0, z_cruz + 10.5)]:
		cilindro(self, canto + Vector3(0, 2.6, 0), 0.09, 5.2, Color(0.2, 0.22, 0.28))
		caixa(self, canto + Vector3(0, 5.5, 0), Vector3(0.5, 1.5, 0.5), Color(0.05, 0.05, 0.08))
		esfera(self, canto + Vector3(0, 5.95, 0), 0.17, Color(1, 0.15, 0.2), 1.6)
		esfera(self, canto + Vector3(0, 5.5, 0), 0.17, Color(1, 0.8, 0.2), 0.5)
		esfera(self, canto + Vector3(0, 5.05, 0), 0.17, Color(0.2, 1, 0.45), 2.0)
	var luz := OmniLight3D.new()
	luz.position = Vector3(0, 9, z_cruz)
	luz.light_color = Color(0.65, 0.75, 1)
	luz.light_energy = 0.9
	luz.omni_range = 34.0
	add_child(luz)


func criar_praca_fonte() -> void:
	var centro := Vector3(0, 0, PRACA_Z)
	var piso_praca := cilindro(self, centro + Vector3(0, 0.06, 0), 21.0, 0.14, Color(0.15, 0.14, 0.24))
	piso_praca.mesh.material = material_pbr(TEX_PEDRA, Color(0.72, 0.68, 0.6), 14.0, 2.0)
	var piso_interno := cilindro(self, centro + Vector3(0, 0.12, 0), 15.5, 0.16, Color(0.09, 0.09, 0.16))
	piso_interno.mesh.material = material_pbr(TEX_MARMORE, Color(0.78, 0.75, 0.7), 10.0, 2.0, 0.0, 0.55)
	# Anel de rua ao redor da fonte
	var anel := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 18.6
	torus.outer_radius = 19.4
	torus.rings = 48
	torus.ring_segments = 8
	torus.material = material(Color(0.85, 0.68, 0.32), 0.8)
	anel.mesh = torus
	anel.position = centro + Vector3(0, 0.22, 0)
	add_child(anel)
	# Bacia e agua brilhante
	var bacia := cilindro(self, centro + Vector3(0, 0.55, 0), 8.6, 1.1, Color(0.2, 0.18, 0.34), Vector3.ZERO, 0.25)
	bacia.mesh.material = material_pbr(TEX_MARMORE, Color(0.82, 0.8, 0.76), 8.0, 1.0, 0.0, 0.5)
	var agua := cilindro(self, centro + Vector3(0, 1.05, 0), 7.9, 0.22, Color(0.1, 0.75, 1), Vector3.ZERO, 1.1)
	agua.mesh.material = material_brilho(Color(0.25, 0.55, 0.72), 0.35, 0.82)
	# Obelisco futurista no centro
	var obelisco := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.35
	cone.bottom_radius = 2.1
	cone.height = 19.0
	cone.radial_segments = 8
	cone.material = material_pbr(TEX_METAL, Color(0.72, 0.62, 0.45), 3.0, 3.0, 0.85, 0.45)
	obelisco.mesh = cone
	obelisco.position = centro + Vector3(0, 10.4, 0)
	add_child(obelisco)
	esfera(self, centro + Vector3(0, 20.6, 0), 1.15, Color(1, 0.82, 0.45), 1.8)
	for i in range(3):
		var aro := MeshInstance3D.new()
		var t_aro := TorusMesh.new()
		var raio_aro := 4.6 - float(i) * 1.05
		t_aro.inner_radius = raio_aro - 0.14
		t_aro.outer_radius = raio_aro + 0.14
		t_aro.rings = 40
		t_aro.ring_segments = 8
		t_aro.material = material(Color(0.88, 0.7, 0.34), 1.1, 0.85)
		aro.mesh = t_aro
		aro.position = centro + Vector3(0, 4.6 + float(i) * 4.4, 0)
		aro.rotation_degrees = Vector3(14 - i * 9, 0, 8)
		add_child(aro)
	# Jatos de agua
	for i in range(8):
		var ang := float(i) * TAU / 8.0
		var base := centro + Vector3(cos(ang) * 6.4, 1.4, sin(ang) * 6.4)
		var jato := cilindro(self, base + Vector3(-cos(ang) * 1.3, 2.0, -sin(ang) * 1.3), 0.13, 5.2, Color(0.55, 0.9, 1), Vector3(sin(ang) * 0.55, 0, -cos(ang) * 0.55), 1.4)
		jato.mesh.material = material_brilho(Color(0.75, 0.88, 0.95), 0.45, 0.5)
	# Bancos neon ao redor
	for i in range(6):
		var ang2 := float(i) * TAU / 6.0 + 0.26
		var banco := caixa(self, centro + Vector3(cos(ang2) * 12.6, 0.55, sin(ang2) * 12.6), Vector3(3.4, 0.35, 1.0), Color(0.42, 0.3, 0.2), 0.0)
		banco.rotation.y = -ang2 + PI * 0.5
	colisao_caixa(centro + Vector3(0, 3, 0), Vector3(15, 6, 15))
	var luz_praca := OmniLight3D.new()
	luz_praca.position = centro + Vector3(0, 13, 0)
	luz_praca.light_color = Color(1.0, 0.82, 0.55)
	luz_praca.light_energy = 1.1
	luz_praca.omni_range = 52.0
	luz_praca.shadow_enabled = not na_web
	add_child(luz_praca)
	var letreiro := Label3D.new()
	letreiro.text = "PRAÇA DA FONTE NEON"
	letreiro.font_size = 104
	letreiro.pixel_size = 0.02
	letreiro.modulate = Color(0.95, 0.82, 0.45)
	letreiro.outline_size = 18
	letreiro.outline_modulate = Color(0, 0, 0, 0.85)
	letreiro.position = centro + Vector3(0, 24.5, 0)
	letreiro.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(letreiro)


func criar_quarteiroes() -> void:
	# Predios decorativos com janelas (textura procedural, poucos nos)
	var extras := [
		[-52, -160, 26, 34, "BAR NEON", Color(1, 0.45, 0.15)],
		[52, -160, 30, 42, "CINEMA LUX", Color(0.72, 0.3, 1)],
		[-52, -108, 24, 30, "", Color(0.1, 0.85, 1)],
		[52, -108, 28, 48, "GALERIA VIP", Color(1, 0.82, 0.25)],
		[-52, -68, 26, 38, "SPA AURORA", Color(0.25, 1, 0.75)],
		[52, -68, 24, 28, "", Color(1, 0.2, 0.65)],
		[-52, -22, 30, 52, "", Color(0.45, 0.6, 1)],
		[52, -22, 26, 36, "CLUBE ÔNIX", Color(1, 0.35, 0.85)],
		[-52, 38, 26, 32, "CAFÉ LUNA", Color(1, 0.75, 0.35)],
		[52, 38, 30, 44, "", Color(0.15, 0.9, 0.9)],
		[-46, 88, 28, 40, "TORRE VÉRTICE", Color(0.6, 0.4, 1)],
		[46, 88, 26, 34, "", Color(1, 0.5, 0.25)],
		[-46, 148, 30, 46, "", Color(0.2, 0.85, 1)],
		[46, 148, 28, 38, "MIRANTE SKY", Color(1, 0.3, 0.6)],
		[-78, -132, 24, 30, "", Color(0.8, 0.5, 1)],
		[78, -132, 26, 36, "", Color(0.3, 1, 0.8)],
		[-78, -48, 26, 42, "", Color(1, 0.7, 0.3)],
		[78, -48, 24, 30, "", Color(0.4, 0.7, 1)],
		[-78, 18, 24, 34, "", Color(1, 0.4, 0.7)],
		[78, 18, 26, 40, "", Color(0.5, 0.95, 0.6)],
		[-78, 118, 28, 48, "", Color(0.65, 0.45, 1)],
		[78, 118, 28, 44, "", Color(0.2, 0.9, 1)],
	]
	for i in range(extras.size()):
		var e: Array = extras[i]
		var pos_extra := Vector3(float(e[0]) + centro_avenida(0.0, float(e[1])) * 0.7, 0, float(e[1]))
		if float(info_rua_mais_proxima(pos_extra)["dist"]) < 25.0:
			continue
		criar_predio_fundo(pos_extra, float(e[2]), float(e[3]), str(e[4]), e[5], i % 4)
	# Quarteiroes dos bairros novos (v18)
	var nomes_grade := ["PADARIA SOL", "PET SHOP AMIGO", "PIZZARIA FORNO", "SORVETERIA GEL", "BANCO AURORA", "ESCOLA FUTURO", "CLÍNICA SAÚDE", "TEATRO LUZ", "MUSEU NEON", "HOTEL ESTRELA", "CLUBE DA FONTE", "TORRE AURORA", "ED. VÉRTICE", "ED. ÔNIX", "TORRE NEON", "GALERIA SUL"]
	var cores_grade := [Color(1, 0.55, 0.15), Color(0.2, 0.9, 1), Color(1, 0.85, 0.25), Color(0.45, 1, 0.75), Color(0.8, 0.4, 1), Color(1, 0.45, 0.75)]
	var pos_grade: Array = []
	for xg in [-166.0, -74.0, 74.0, 166.0]:
		for zg in [-216.0, -150.0, -104.0, -48.0, 8.0, 92.0, 150.0, 216.0]:
			pos_grade.append(Vector2(xg, zg))
	for xg2 in [-46.0, 46.0]:
		for zg2 in [-216.0, -150.0, 92.0, 216.0]:
			pos_grade.append(Vector2(xg2, zg2))
	var idx_grade := 0
	for pg in pos_grade:
		var pgv: Vector2 = pg
		if float(info_rua_mais_proxima(Vector3(pgv.x, 0, pgv.y))["dist"]) < 25.0:
			continue
		if pgv.distance_to(Vector2(-144, -120)) < 34.0 or pgv.distance_to(Vector2(-144, 30)) < 34.0 or pgv.distance_to(Vector2(-144, 150)) < 34.0 or pgv.distance_to(Vector2(144, -120)) < 34.0 or pgv.distance_to(Vector2(144, 60)) < 34.0 or pgv.distance_to(Vector2(-144, -60)) < 34.0 or pgv.distance_to(Vector2(-144, 90)) < 34.0 or pgv.distance_to(Vector2(-144, 216)) < 34.0 or pgv.distance_to(Vector2(144, -30)) < 34.0 or pgv.distance_to(Vector2(144, 150)) < 34.0 or pgv.distance_to(Vector2(144, -216)) < 34.0:
			continue
		criar_predio_fundo(Vector3(pgv.x, 0, pgv.y), 26.0, 28.0 + float(idx_grade % 5) * 6.0, nomes_grade[idx_grade % nomes_grade.size()], cores_grade[idx_grade % cores_grade.size()], idx_grade % 4)
		idx_grade += 1
	# Horizonte distante ao norte e ao sul
	for i in range(17):
		var altura_n := 38.0 + fmod(float(i) * 13.7, 46.0)
		instanciar_predio_fundo(Vector3(-168 + i * 21, 0, -282), 17, altura_n, 16, Color(0.4, 0.65, 1), i % 4, 0.0)
		var altura_s := 34.0 + fmod(float(i) * 11.3, 42.0)
		instanciar_predio_fundo(Vector3(-168 + i * 21, 0, 282), 17, altura_s, 16, Color(1, 0.55, 0.8), (i + 2) % 4, PI)


func instanciar_predio_fundo(pos: Vector3, larg_x: float, altura: float, prof_z: float, neon: Color, semente: int, rot_y: float) -> void:
	var modelo_fundo := MODELO_PREDIO_FUNDO.instantiate() as Node3D
	modelo_fundo.position = pos
	modelo_fundo.rotation.y = rot_y
	modelo_fundo.scale = Vector3(prof_z, altura, larg_x)
	add_child(modelo_fundo)
	aplicar_materiais(modelo_fundo, {
		"Fachada": material_janelas(semente, neon),
		"Neon": material(neon, 1.7),
	})
	aplicar_visibilidade(modelo_fundo, 240.0)


func criar_predio_fundo(pos: Vector3, largura: float, altura: float, nome: String, neon: Color, semente: int) -> void:
	# Torre chanfrada modelada no Blender, frente virada para a avenida
	instanciar_predio_fundo(pos, largura, altura, 24.0, neon, semente, -PI * 0.5 if pos.x < 0 else PI * 0.5)
	var lado_rua := 1.0 if pos.x < 0 else -1.0
	if nome != "":
		var letreiro := Label3D.new()
		letreiro.text = nome
		letreiro.font_size = 128
		letreiro.pixel_size = 0.017
		letreiro.modulate = neon
		letreiro.outline_size = 18
		letreiro.outline_modulate = Color(0, 0, 0, 0.85)
		letreiro.position = pos + Vector3(lado_rua * (largura * 0.5 + 0.9), altura * 0.8, 0)
		letreiro.rotation_degrees = Vector3(0, 90 if pos.x < 0 else -90, 0)
		add_child(letreiro)
	colisao_caixa(pos + Vector3(0, altura * 0.5, 0), Vector3(largura, altura, 24))

func criar_vegetacao_e_postes() -> void:
	for id_avenida in ["strip", "oeste", "leste"]:
		var pontos: Array = rua_por_id(id_avenida)["pontos"]
		var acumulado := 0.0
		for i in range(1, pontos.size()):
			acumulado += (pontos[i] as Vector2).distance_to(pontos[i - 1])
			if acumulado < 26.0:
				continue
			acumulado = 0.0
			var direcao: Vector2 = ((pontos[i] as Vector2) - (pontos[i - 1] as Vector2)).normalized()
			var direita := Vector2(-direcao.y, direcao.x)
			for lado in [-1.0, 1.0]:
				var pos_palmeira: Vector2 = pontos[i] + direita * lado * 13.5
				if float(info_rua_mais_proxima(Vector3(pos_palmeira.x, 0, pos_palmeira.y))["dist"]) > 11.0:
					criar_palmeira(Vector3(pos_palmeira.x, 0, pos_palmeira.y))
				var pos_poste: Vector2 = pontos[i] + direita * lado * 9.4
				criar_poste(Vector3(pos_poste.x, 0, pos_poste.y))
				# Canteiro com arbusto e flores na calcada larga (v26)
				var pos_canteiro: Vector2 = pontos[i] + direita * lado * 11.6
				if float(info_rua_mais_proxima(Vector3(pos_canteiro.x, 0, pos_canteiro.y))["dist"]) > 10.2:
					caixa(self, Vector3(pos_canteiro.x, 0.32, pos_canteiro.y), Vector3(1.4, 0.64, 4.6), Color(0.84, 0.82, 0.78), 0.04)
					for i_arb2 in range(3):
						var arb2 := esfera_mat(self, Vector3(pos_canteiro.x, 0.95, pos_canteiro.y - 1.5 + float(i_arb2) * 1.5), 0.72, material_folhagem([Color(0.8, 0.88, 0.72), Color(0.68, 0.82, 0.62), Color(0.9, 0.92, 0.78)][i_arb2 % 3]))
						arb2.scale = Vector3(1.0, 0.72, 1.15)
						aplicar_visibilidade(arb2, 210.0)
	for i in range(8):
		var ang := float(i) * TAU / 8.0 + 0.39
		criar_palmeira(Vector3(cos(ang) * 24.5, 0, PRACA_Z + sin(ang) * 24.5))


func criar_predio(id: String, nome: String, x: float, z: float, cor: Color, neon: Color, altura: float, semente: int = 0) -> void:
	# Fachada modelada no Blender: podio, marquise curva, colunas, coroa neon
	var lado := -1.0 if x < 0 else 1.0
	var centro_x := x + lado * 7.0
	var predio := MODELO_PREDIO.instantiate() as Node3D
	predio.position = Vector3(centro_x, 0, z)
	predio.rotation.y = -PI * 0.5 if x < 0 else PI * 0.5
	predio.scale = Vector3(1.0, altura / 20.0, 1.0)
	add_child(predio)
	aplicar_materiais(predio, {
		"Fachada": material_janelas(semente % 4, neon),
		"Corpo": material_pbr(TEX_PAREDE, cor.lightened(0.78).lerp(Color(0.92, 0.88, 0.8), 0.45), 3.0, 3.0, 0.08, 0.7),
		"Neon": material(neon.darkened(0.15), 1.15),
		"VidroEntrada": material_vidro(neon),
		"Pedra": material_pbr(TEX_PEDRA, Color(0.75, 0.76, 0.92), 4.0, 2.0),
	})
	var letreiro := Label3D.new()
	letreiro.text = nome
	letreiro.font_size = 128
	letreiro.pixel_size = 0.02
	letreiro.modulate = neon
	letreiro.outline_size = 18
	letreiro.outline_modulate = Color(0, 0, 0, 0.85)
	letreiro.position = Vector3(centro_x - lado * 13.9, 8.3 * altura / 20.0, z)
	letreiro.rotation_degrees = Vector3(0, 90 if x < 0 else -90, 0)
	add_child(letreiro)
	# Faixa dourada e floreiras na entrada (v26, conceito rua de dia)
	var faixa_ouro := caixa(self, Vector3(centro_x - lado * 13.55, 6.9 * altura / 20.0, z), Vector3(0.35, 0.5, 24), Color(0.9, 0.7, 0.28), 0.85, 0.85)
	aplicar_visibilidade(faixa_ouro, 300.0)
	# Detalhe de fachada v27: montantes dourados, marquise com luz quente,
	# tapete de entrada e balizadores (conceito rua de dia)
	for dz_mont in range(-12, 13, 4):
		var montante := caixa(self, Vector3(centro_x - lado * 13.7, 3.4, z + float(dz_mont)), Vector3(0.22, 6.8, 0.22), Color(0.78, 0.62, 0.3), 0.35, 0.9)
		aplicar_visibilidade(montante, 260.0)
	var marquise := caixa(self, Vector3(centro_x - lado * 14.6, 6.55, z), Vector3(2.6, 0.28, 20), Color(0.16, 0.15, 0.18), 0.12, 0.6)
	aplicar_visibilidade(marquise, 300.0)
	var luz_marquise := caixa(self, Vector3(centro_x - lado * 15.85, 6.35, z), Vector3(0.14, 0.14, 19.4), Color(1, 0.82, 0.45), 2.2)
	aplicar_visibilidade(luz_marquise, 300.0)
	var tapete := caixa(self, Vector3(centro_x - lado * 15.4, 0.09, z), Vector3(3.6, 0.05, 7.5), Color(0.42, 0.08, 0.14), 0.08)
	aplicar_visibilidade(tapete, 220.0)
	for dz_bal in [-4.6, 4.6]:
		var balizador := cilindro(self, Vector3(centro_x - lado * 16.6, 0.5, z + dz_bal), 0.13, 1.0, Color(0.2, 0.2, 0.24))
		aplicar_visibilidade(balizador, 200.0)
		var topo_bal := esfera(self, Vector3(centro_x - lado * 16.6, 1.06, z + dz_bal), 0.15, Color(1, 0.85, 0.5), 2.0)
		aplicar_visibilidade(topo_bal, 200.0)
	for dz_flor in [-10.5, -6.5, 6.5, 10.5]:
		var pos_floreira := Vector3(centro_x - lado * 14.6, 0, z + dz_flor)
		caixa(self, pos_floreira + Vector3(0, 0.45, 0), Vector3(1.1, 0.9, 3.2), Color(0.82, 0.8, 0.76), 0.05)
		for i_arb in range(3):
			var arb := esfera_mat(self, pos_floreira + Vector3(0, 1.15, -1.05 + float(i_arb) * 1.05), 0.62, material_folhagem(Color(0.78, 0.86, 0.7)))
			arb.scale = Vector3(0.9, 0.75, 1.1)
			aplicar_visibilidade(arb, 220.0)
	colisao_caixa(Vector3(centro_x, altura * 0.5, z), Vector3(19, altura, 30))
	colisao_caixa(Vector3(centro_x - lado * 10.6, 3.2, z), Vector3(5.5, 6.4, 26))
	portas.append({"id": id, "nome": nome, "pos": Vector3(centro_x - lado * 13.6, 0, z)})

func criar_palmeira(pos: Vector3) -> void:
	var palmeira := MODELO_PALMEIRA.instantiate() as Node3D
	palmeira.position = pos
	var sorte := fmod(absf(pos.x * 3.7 + pos.z * 1.3), 1.0)
	palmeira.rotation.y = sorte * TAU
	var escala := 0.92 + sorte * 0.28
	palmeira.scale = Vector3(escala, escala, escala)
	add_child(palmeira)
	aplicar_materiais(palmeira, {"Tronco": material_pbr(TEX_PAREDE, Color(0.55, 0.38, 0.24), 2.0, 4.0)})
	aplicar_visibilidade(palmeira, 170.0)

func criar_poste(pos: Vector3) -> void:
	postes.append(pos)
	var poste := cilindro(self, pos + Vector3(0, 3.4, 0), 0.09, 6.8, Color(0.22, 0.24, 0.3))
	poste.mesh.material = material_pbr(TEX_METAL, Color(0.55, 0.58, 0.7), 1.0, 3.0, 0.8, 0.7)
	aplicar_visibilidade(poste, 170.0)
	var globo_poste := esfera(self, pos + Vector3(0, 7.0, 0), 0.34, Color(1, 0.88, 0.55), 2.4)
	aplicar_visibilidade(globo_poste, 170.0)



func aplicar_visibilidade(no: Node, distancia: float) -> void:
	# Oculta longe para a cidade maior nao pesar (v18)
	if no is GeometryInstance3D:
		(no as GeometryInstance3D).visibility_range_end = distancia
		(no as GeometryInstance3D).visibility_range_end_margin = 18.0
		(no as GeometryInstance3D).visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for filho in no.get_children():
		aplicar_visibilidade(filho, distancia)


# ================= CIDADE MAIOR EM GRADE (v18) =================

func nome_transversal(z_cruz: float) -> String:
	# Transversais reais, de norte para sul
	if z_cruz <= -150.0:
		return "CHARLESTON BLVD"
	if z_cruz < 0.0:
		return "SAHARA AVE"
	if z_cruz < 120.0:
		return "FLAMINGO RD"
	return "TROPICANA AVE"


func nome_bairro(pos: Vector3) -> String:
	# Distritos na geografia real do vale (norte = -z, leste = +x)
	if pos.x > 322.0:
		return "Boulder City / Lago Mead"
	if pos.x > 184.0 and pos.z > 40.0:
		return "Henderson"
	if pos.x > 184.0 and pos.z <= -60.0:
		return "Nellis"
	if pos.x > 184.0:
		return "Whitney"
	if pos.z > 268.0:
		return "Enterprise / Aeroporto"
	if pos.z < -204.0 and pos.x >= -62.0 and pos.x <= 62.0:
		return "Downtown"
	if pos.z < -204.0 and pos.x < -62.0:
		return "North Las Vegas"
	if pos.z < -204.0:
		return "Winchester"
	if pos.x < -62.0 and pos.z < -18.0:
		return "Summerlin"
	if pos.x < -62.0:
		return "Spring Valley"
	if pos.x > 62.0 and pos.z < 42.0:
		return "Winchester"
	if pos.x > 62.0:
		return "Whitney"
	if pos.z > 196.0:
		return "Enterprise / Aeroporto"
	return "Strip / Paradise"


func nome_rua_atual(pos: Vector3) -> String:
	var info := info_rua_mais_proxima(pos)
	if float(info["dist"]) <= float(info["meia"]) + 6.0:
		return str(info["nome"])
	return nome_bairro(pos)


func criar_lojas_bairros() -> void:
	criar_predio("eletronicos", "NEON TECH ELETRÔNICOS", centro_avenida(-120.0, -120.0) - 24.0, -120, Color(0.16, 0.34, 0.66), Color(0.2, 0.9, 1), 26, 1)
	criar_predio("bicicletas", "PEDAL NEON BIKES", centro_avenida(-120.0, 30.0) - 24.0, 30, Color(0.14, 0.44, 0.3), Color(0.35, 1, 0.6), 22, 2)
	criar_predio("barbearia", "BARBEARIA ÔNIX", centro_avenida(-120.0, 150.0) - 24.0, 150, Color(0.34, 0.2, 0.5), Color(0.8, 0.45, 1), 24, 3)
	criar_predio("joalheria", "JOALHERIA AURORA", centro_avenida(120.0, -120.0) + 24.0, -120, Color(0.58, 0.44, 0.16), Color(1, 0.85, 0.3), 28, 0)
	criar_predio("mercado", "MERCADO 24H DA PRAÇA", centro_avenida(120.0, 60.0) + 24.0, 60, Color(0.62, 0.36, 0.16), Color(1, 0.7, 0.25), 22, 1)
	# Lojas e servicos novos (v19)
	criar_predio("academia", "ACADEMIA NEON", centro_avenida(-120.0, -60.0) - 24.0, -60, Color(0.16, 0.5, 0.42), Color(0.3, 1, 0.75), 24, 2)
	criar_predio("livraria", "LIVRARIA & MÚSICA PÁGINA", centro_avenida(-120.0, 90.0) - 24.0, 90, Color(0.42, 0.28, 0.55), Color(0.85, 0.6, 1), 22, 0)
	criar_predio("oficina", "OFICINA & LAVA-CAR NEON", centro_avenida(-120.0, 216.0) - 24.0, 216, Color(0.3, 0.34, 0.42), Color(1, 0.55, 0.2), 20, 1)
	criar_predio("farmacia", "FARMÁCIA VIDA 24H", centro_avenida(120.0, -30.0) + 24.0, -30, Color(0.2, 0.55, 0.5), Color(0.4, 1, 0.85), 22, 3)
	criar_predio("floricultura", "FLORICULTURA LÍRIO", centro_avenida(120.0, 150.0) + 24.0, 150, Color(0.55, 0.3, 0.45), Color(1, 0.5, 0.8), 20, 2)
	criar_predio("imobiliaria", "IMOBILIÁRIA AURORA", centro_avenida(120.0, -216.0) + 24.0, -216, Color(0.35, 0.4, 0.62), Color(0.55, 0.8, 1), 26, 0)


func rotulo_ponto(texto: String, pos: Vector3, cor: Color) -> void:
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font_size = 96
	rotulo.pixel_size = 0.0038
	rotulo.modulate = cor
	rotulo.outline_size = 14
	rotulo.outline_modulate = Color(0, 0, 0, 0.85)
	rotulo.position = pos + Vector3(0, 3.6, 0)
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(rotulo)


func criar_pontos_transporte() -> void:
	# Pontos de onibus com cobertura e placa
	for ponto in pontos_onibus:
		var pos2: Vector2 = ponto["pos"]
		var pos := Vector3(pos2.x, 0, pos2.y)
		caixa(self, pos + Vector3(0, 1.3, -1.6), Vector3(0.18, 2.6, 0.18), Color(0.25, 0.28, 0.38))
		caixa(self, pos + Vector3(0, 1.3, 1.6), Vector3(0.18, 2.6, 0.18), Color(0.25, 0.28, 0.38))
		caixa(self, pos + Vector3(0, 2.75, 0), Vector3(2.4, 0.16, 4.6), Color(0.15, 0.55, 0.9), 1.1)
		caixa(self, pos + Vector3(0, 0.55, 0), Vector3(1.2, 0.14, 3.6), Color(0.35, 0.3, 0.5), 0.5)
		rotulo_ponto(" ÔNIBUS\n" + str(ponto["nome"]), pos, Color(0.45, 0.85, 1))
	# Pontos de patinete com patinetes estacionados
	for pos2 in pontos_patinete:
		var pos := Vector3(pos2.x, 0, pos2.y)
		caixa(self, pos + Vector3(0, 0.06, 0), Vector3(3.4, 0.1, 2.0), Color(0.12, 0.5, 0.35), 0.9)
		for i in range(3):
			criar_modelo_patinete(self, pos + Vector3(-1.1 + float(i) * 1.1, 0.12, 0), 0.0, Color(0.2, 0.95, 0.55))
		rotulo_ponto(" PATINETES\n$3/min", pos, Color(0.45, 1, 0.65))
	# Pontos de taxi nos distritos (v20)
	for pos_taxi in pontos_taxi_v20:
		caixa(self, pos_taxi + Vector3(0, 0.06, 0), Vector3(4.5, 0.1, 8.0), Color(0.55, 0.42, 0.08), 0.35)
		rotulo_ponto(" PONTO DE TÁXI", pos_taxi, Color(1, 0.85, 0.3))


func criar_personagem() -> void:
	jogador = CharacterBody3D.new()
	jogador.position = Vector3(centro_avenida(0.0, 48.0), 0.05, 48)
	add_child(jogador)
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.36
	capsula.height = 1.84
	forma.shape = capsula
	forma.position = Vector3(0, 0.98, 0)
	jogador.add_child(forma)
	# Protagonista realista (MPFB/MakeHuman): terno, gravata, oculos, relogio
	modelo = (MODELO_PARCEIRA if str(EstadoJogo.aparencia_atual()["corpo"]) == "feminino" else MODELO_PERSONAGEM).instantiate() as Node3D
	jogador.add_child(modelo)
	EstadoJogo.aplicar_aparencia(modelo, EstadoJogo.cor_roupa)
	aprimorar_materiais_humanos(modelo)
	adicionar_luz_recorte_personagem(modelo)
	registrar_rig_facial(modelo, "protagonista", true)
	# Esqueleto para a animacao procedural de andar
	var esqueletos := modelo.find_children("*", "Skeleton3D", true, false)
	if not esqueletos.is_empty():
		esqueleto = esqueletos[0] as Skeleton3D
		# repouso global de cada osso, calculado da cadeia de rests
		var globais: Dictionary = {}
		for i in range(esqueleto.get_bone_count()):
			_global_repouso(esqueleto, i, globais)
		for nome_osso in ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head",
				"upperarm_l", "lowerarm_l", "upperarm_r", "lowerarm_r",
				"thigh_l", "calf_l", "foot_l", "thigh_r", "calf_r", "foot_r"]:
			var idx := esqueleto.find_bone(nome_osso)
			if idx >= 0:
				ossos[nome_osso] = {
					"idx": idx,
					"pai": esqueleto.get_bone_parent(idx),
					"global": globais[idx],
					"pai_global": globais.get(esqueleto.get_bone_parent(idx), Transform3D.IDENTITY),
				}
	var luz_personagem := OmniLight3D.new()
	luz_personagem.position = Vector3(0, 2.6, 0)
	luz_personagem.light_color = Color(1.0, 0.85, 0.7)
	luz_personagem.light_energy = 0.55
	luz_personagem.omni_range = 5.5
	jogador.add_child(luz_personagem)


func _global_repouso(skel: Skeleton3D, idx: int, cache: Dictionary) -> Transform3D:
	if cache.has(idx):
		return cache[idx]
	var g: Transform3D = skel.get_bone_rest(idx)
	var pai := skel.get_bone_parent(idx)
	if pai >= 0:
		g = _global_repouso(skel, pai, cache) * g
	cache[idx] = g
	return g


func tingir_terno(cor: Color) -> void:
	# Tinge so o tecido do terno (material "Terno"), preservando a textura;
	# camisa branca e gravata ficam como estao (material "Camisa").
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var original := mi.mesh.surface_get_material(i)
			if original != null and original.resource_name == "Terno":
				var m := original.duplicate() as BaseMaterial3D
				if m != null:
					# textura do terno e cinza claro; curva mantem preto
					# preto e cores claras (branco/dourado) vivas
					m.albedo_color = Color(pow(cor.r, 1.6) * 1.15, pow(cor.g, 1.6) * 1.15, pow(cor.b, 1.6) * 1.15)
					mi.set_surface_override_material(i, m)


func animar_andar(delta: float, andando: bool) -> void:
	# Animacao procedural no esqueleto: balanco de bracos/pernas, joelhos,
	# giro leve do tronco e balanco lateral do quadril. Parado = pose natural.
	if esqueleto == null:
		return
	amplitude_andar = lerpf(amplitude_andar, 1.0 if andando else 0.0, clampf(delta * 7.0, 0.0, 1.0))
	var a := amplitude_andar
	var s := sin(passo)
	var desejados: Dictionary = {}
	# ordem: pais antes dos filhos
	# V27.3: pequenas assimetrias e movimento respiratorio evitam a pose mecanica.
	var fase_idle := tempo * 1.6
	var respira := sin(fase_idle) * 0.018 * (1.0 - a)
	var oscilacao := sin(tempo * 0.73 + 0.4) * 0.035 * (1.0 - a)
	var gesto := sin(tempo * 2.3) * 0.16 if dialogo_ativo else sin(fase_idle + 0.8) * 0.025 * (1.0 - a)
	var movimentos := [
		["pelvis", Vector3(0, 0, 1), s * 0.045 * a + oscilacao],
		["spine_01", Vector3(1, 0, 0), -respira],
		["spine_02", Vector3(0, 1, 0), s * 0.085 * a + sin(fase_idle) * 0.012 * (1.0 - a)],
		["spine_03", Vector3(0, 1, 0), s * 0.065 * a],
		["neck_01", Vector3(0, 1, 0), -s * 0.025 * a + sin(tempo * 0.61 + 0.7) * 0.025 * (1.0 - a)],
		["head", Vector3(0, 1, 0), -s * 0.045 * a + sin(tempo * 0.45 + 0.3) * 0.035 * (1.0 - a) + (sin(tempo * 1.15) * 0.045 if dialogo_ativo else 0.0)],
		["thigh_l", Vector3(1, 0, 0), -s * 0.62 * a],
		["calf_l", Vector3(1, 0, 0), maxf(0.0, sin(passo - 0.9)) * 0.85 * a],
		["foot_l", Vector3(1, 0, 0), s * 0.22 * a],
		["thigh_r", Vector3(1, 0, 0), s * 0.62 * a],
		["calf_r", Vector3(1, 0, 0), maxf(0.0, sin(passo + PI - 0.9)) * 0.85 * a],
		["foot_r", Vector3(1, 0, 0), -s * 0.22 * a],
		["upperarm_l", Vector3(1, 0, 0), s * 0.48 * a, Vector3(0, 0, 1), -0.42],
		["lowerarm_l", Vector3(1, 0, 0), (-0.18 - maxf(0.0, -s) * 0.35) * a - 0.18 * (1.0 - a) + respira],
		["upperarm_r", Vector3(1, 0, 0), -s * 0.48 * a + gesto, Vector3(0, 0, 1), 0.42],
		["lowerarm_r", Vector3(1, 0, 0), (-0.18 - maxf(0.0, s) * 0.35) * a + gesto * 0.8 - 0.18 * (1.0 - a)],
	]
	for mov in movimentos:
		var nome: String = mov[0]
		if not ossos.has(nome):
			continue
		var info: Dictionary = ossos[nome]
		var idx: int = info["idx"]
		var repouso_global: Transform3D = info["global"]
		var pai: int = info["pai"]
		var pai_repouso: Transform3D = info["pai_global"]
		var pai_global: Transform3D = desejados.get(pai, pai_repouso)
		# osso carregado pelo movimento do pai, depois gira em torno
		# da propria origem nos eixos do esqueleto
		var base: Transform3D = pai_global * pai_repouso.affine_inverse() * repouso_global
		var giro := Basis(mov[1], mov[2])
		if mov.size() > 3:
			giro = Basis(mov[3], mov[4]) * giro
		var global_desejado := Transform3D(giro, base.origin - giro * base.origin) * base
		desejados[idx] = global_desejado
		var local := pai_global.affine_inverse() * global_desejado
		esqueleto.set_bone_pose_position(idx, local.origin)
		esqueleto.set_bone_pose_rotation(idx, local.basis.get_rotation_quaternion())
	modelo.position.y = absf(cos(passo)) * 0.045 * a + sin(tempo * 1.6) * 0.008 * (1.0 - a)


# ================= V27.4: EXPRESSOES FACIAIS =================

func registrar_rig_facial(raiz: Node3D, id: String, protagonista: bool = false) -> void:
	# Os GLBs ja trazem blend shapes reais para mandibula, labios e sobrancelha.
	# O rig guarda os valores originais para nao apagar personalizacoes do criador.
	var meshes: Array[Dictionary] = []
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_blend_shape_count() == 0:
			continue
		var indices := {"mandibula": -1, "labios": -1, "sobrancelha_alta": -1, "piscar": -1, "sorriso": -1}
		var bases := {"mandibula": 0.0, "labios": 0.0, "sobrancelha_alta": 0.0, "piscar": 0.0, "sorriso": 0.0}
		for i in range(mi.mesh.get_blend_shape_count()):
			var nome_shape: String = mi.mesh.get_blend_shape_name(i).to_lower()
			if indices.has(nome_shape):
				indices[nome_shape] = i
				bases[nome_shape] = mi.get_blend_shape_value(i)
		if int(indices["mandibula"]) >= 0 or int(indices["labios"]) >= 0 or int(indices["sobrancelha_alta"]) >= 0 or int(indices["piscar"]) >= 0 or int(indices["sorriso"]) >= 0:
			meshes.append({"mesh": mi, "indices": indices, "bases": bases})
	var esqueleto_rosto: Skeleton3D = null
	var indice_cabeca := -1
	var indice_pescoco := -1
	var rot_cabeca := Quaternion.IDENTITY
	var rot_pescoco := Quaternion.IDENTITY
	var esqueletos := raiz.find_children("*", "Skeleton3D", true, false)
	if not esqueletos.is_empty():
		esqueleto_rosto = esqueletos[0] as Skeleton3D
		indice_cabeca = esqueleto_rosto.find_bone("head")
		indice_pescoco = esqueleto_rosto.find_bone("neck_01")
		if indice_cabeca >= 0:
			rot_cabeca = esqueleto_rosto.get_bone_pose_rotation(indice_cabeca)
		if indice_pescoco >= 0:
			rot_pescoco = esqueleto_rosto.get_bone_pose_rotation(indice_pescoco)
	rigs_faciais.append({
		"id": id,
		"raiz": raiz,
		"meshes": meshes,
		"protagonista": protagonista,
		"fase": randf() * TAU,
		"esqueleto": esqueleto_rosto,
		"cabeca": indice_cabeca,
		"pescoco": indice_pescoco,
		"rot_cabeca": rot_cabeca,
		"rot_pescoco": rot_pescoco
	})


func animar_expressoes_faciais(_delta: float) -> void:
	# Sem clips externos: microexpressoes leves e articulacao durante dialogos.
	# A animacao so altera blend shapes existentes nos modelos originais.
	var alvo_fala: Node3D = dialogo_alvo if is_instance_valid(dialogo_alvo) else luna
	var fala_texto := dialogo_texto.text if dialogo_ativo and dialogo_texto != null else ""
	var enfase := 1.0
	if fala_texto.contains("!"):
		enfase = 1.18
	if fala_texto.contains("") or fala_texto.to_lower().contains("gostei"):
		enfase = 0.82
	for rig in rigs_faciais:
		var raiz: Node3D = rig["raiz"]
		if not is_instance_valid(raiz):
			continue
		var fase := float(rig["fase"])
		var falando := dialogo_ativo and alvo_fala == raiz
		var ouvindo := dialogo_ativo and bool(rig["protagonista"])
		var abertura := (0.035 + absf(sin(tempo * 5.1 + fase)) * 0.105) * enfase if falando else 0.0
		var labios := abertura * 0.34 if falando else 0.0
		var sobrancelha := 0.0
		if ouvindo:
			sobrancelha = 0.035 + maxf(0.0, sin(tempo * 1.7 + fase)) * 0.035
		elif falando and (fala_texto.contains("?") or fala_texto.contains("!")):
			sobrancelha = 0.025 + maxf(0.0, sin(tempo * 2.0 + fase)) * 0.025
		# v29: piscar natural (ciclo proprio por personagem) e sorriso
		# leve de quem fala/escuta em dialogo amigavel
		var ciclo := fposmod(tempo * 0.32 + fase * 1.7, 1.0)
		var piscar := 0.0
		if ciclo < 0.045:
			piscar = sin(ciclo / 0.045 * PI)
		var sorriso := 0.0
		if dialogo_ativo and (falando or ouvindo):
			sorriso = 0.32 if enfase < 1.0 else 0.16
		for face in rig["meshes"]:
			var mi: MeshInstance3D = face["mesh"]
			if not is_instance_valid(mi):
				continue
			var indices: Dictionary = face["indices"]
			var bases: Dictionary = face["bases"]
			var valores := {"mandibula": abertura, "labios": labios, "sobrancelha_alta": sobrancelha, "piscar": piscar, "sorriso": sorriso}
			for chave in valores:
				var indice := int(indices[chave])
				if indice < 0:
					continue
				var destino := clampf(float(bases[chave]) + float(valores[chave]), -1.0, 1.0)
				var atual := mi.get_blend_shape_value(indice)
				mi.set_blend_shape_value(indice, lerpf(atual, destino, clampf(_delta * (26.0 if chave == "piscar" else 9.0), 0.0, 1.0)))
		# Pequeno aceno de cabeca nos NPCs; o protagonista mantem seu rig de caminhada.
		if not bool(rig["protagonista"]):
			var skel: Skeleton3D = rig["esqueleto"]
			if skel != null:
				var cabeca := int(rig["cabeca"])
				var pescoco := int(rig["pescoco"])
				var aceno := sin(tempo * (2.2 if falando else 0.55) + fase) * (0.018 if falando else 0.012)
				if cabeca >= 0:
					skel.set_bone_pose_rotation(cabeca, rig["rot_cabeca"] * Quaternion(Vector3.UP, aceno))
				if pescoco >= 0:
					skel.set_bone_pose_rotation(pescoco, rig["rot_pescoco"] * Quaternion(Vector3.RIGHT, sin(tempo * 0.7 + fase) * 0.008))


func criar_carro() -> void:
	carro = Node3D.new()
	# Estacionado junto ao meio-fio, fora da faixa do transito (v14)
	carro.position = Vector3(centro_avenida(0.0, 38.0) + 7.15, 0, 38)
	carro.rotation_degrees = Vector3(0, 180, 0)
	add_child(carro)
	var cor := EstadoJogo.carro_cor if EstadoJogo.carro != "Nenhum" else Color(0.1, 0.22, 0.45)
	var comprimento := 5.2
	var largura := 2.25
	var altura_carro := 1.0
	if EstadoJogo.carro_tipo == "suv":
		comprimento = 5.5
		largura = 2.5
		altura_carro = 1.3
	elif EstadoJogo.carro_tipo == "limousine":
		comprimento = 7.2
		largura = 2.35
		altura_carro = 1.05
	# Carro modelado no Blender: carroceria curva, vidros, rodas com raios
	var modelo_carro := MODELO_CARRO.instantiate() as Node3D
	carro_modelo = modelo_carro
	modelo_carro.scale = Vector3(largura / 2.12, altura_carro, comprimento / 5.04)
	carro.add_child(modelo_carro)
	# Farois ligaveis (v17): luz de verdade + feixe falso no asfalto
	farol_jogador = SpotLight3D.new()
	farol_jogador.position = Vector3(0, 0.85, -comprimento * 0.5)
	farol_jogador.rotation_degrees = Vector3(-8, 0, 0)
	farol_jogador.light_color = Color(1, 0.9, 0.65)
	farol_jogador.light_energy = 3.0
	farol_jogador.spot_range = 38.0
	farol_jogador.spot_angle = 36.0
	farol_jogador.shadow_enabled = false
	farol_jogador.visible = false
	carro.add_child(farol_jogador)
	for lado_farol in [-0.72, 0.72]:
		var feixe := caixa_mat(carro, Vector3(lado_farol, 0.06, -comprimento * 0.5 - 3.4), Vector3(1.5, 0.03, 7.0),
			material_brilho(Color(1, 0.86, 0.55), 0.55, 0.09))
		feixe.visible = false
		feixes_farol.append(feixe)
	# Fumaca quando o dano esta alto (v17)
	fumaca_dano = CPUParticles3D.new()
	fumaca_dano.position = Vector3(0, 1.0, -comprimento * 0.42)
	fumaca_dano.amount = 22
	fumaca_dano.lifetime = 1.1
	fumaca_dano.direction = Vector3(0, 1, 0.25)
	fumaca_dano.spread = 24.0
	fumaca_dano.initial_velocity_min = 1.6
	fumaca_dano.initial_velocity_max = 3.0
	fumaca_dano.scale_amount_min = 0.22
	fumaca_dano.scale_amount_max = 0.5
	fumaca_dano.color = Color(0.32, 0.32, 0.36, 0.5)
	var fumaca_mesh := SphereMesh.new()
	fumaca_mesh.radius = 0.32
	fumaca_mesh.height = 0.64
	fumaca_mesh.material = material_brilho(Color(0.3, 0.3, 0.34), 0.15, 0.4)
	fumaca_dano.mesh = fumaca_mesh
	fumaca_dano.emitting = false
	carro.add_child(fumaca_dano)
	aplicar_materiais(modelo_carro, {"Carroceria": material_pintura(cor)})
	if EstadoJogo.carro_tipo == "conversivel":
		var cabine := modelo_carro.find_child("Cabine", true, false) as Node3D
		if cabine != null:
			cabine.visible = false
	rodas = []
	rodas_frente = []
	feixes_farol = []
	for nome_roda in ["RodaFE", "RodaFD", "RodaTE", "RodaTD"]:
		var roda := modelo_carro.find_child(nome_roda, true, false) as Node3D
		if roda != null:
			rodas.append(roda)
			if nome_roda.begins_with("RodaF"):
				rodas_frente.append(roda)
	var nome := Label3D.new()
	nome.text = EstadoJogo.carro if EstadoJogo.carro != "Nenhum" else "CARRO DE TESTE"
	nome.font_size = 64
	nome.pixel_size = 0.0035
	nome.modulate = Color(1, 0.88, 0.35)
	nome.outline_size = 14
	nome.outline_modulate = Color.BLACK
	nome.position = Vector3(0, 2.6, 0)
	nome.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	carro.add_child(nome)

func criar_interface() -> void:
	var camada := CanvasLayer.new()
	camada_ui = camada
	add_child(camada)
	var painel_hud := Panel.new()
	painel_hud.position = Vector2(22, 16)
	painel_hud.size = Vector2(980, 138)
	var estilo_hud := StyleBoxFlat.new()
	estilo_hud.bg_color = Color(0.04, 0.05, 0.08, 0.62)
	estilo_hud.border_color = Color(1, 0.78, 0.25, 0.55)
	estilo_hud.set_border_width_all(2)
	estilo_hud.set_corner_radius_all(18)
	painel_hud.add_theme_stylebox_override("panel", estilo_hud)
	camada.add_child(painel_hud)
	ui_ocultar_dialogo.append(painel_hud)
	hud = Label.new()
	hud.position = Vector2(42, 28)
	hud.add_theme_font_size_override("font_size", 28)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 3)
	hud.add_theme_constant_override("shadow_offset_y", 3)
	camada.add_child(hud)
	aviso = Label.new()
	aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	aviso.offset_left = 830
	aviso.offset_right = -420
	aviso.offset_top = -104
	aviso.offset_bottom = -34
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 31)
	aviso.add_theme_color_override("font_color", Color(1, 0.95, 0.75))
	aviso.add_theme_color_override("font_shadow_color", Color.BLACK)
	aviso.add_theme_constant_override("shadow_offset_x", 3)
	aviso.add_theme_constant_override("shadow_offset_y", 3)
	camada.add_child(aviso)
	criar_botao(camada, "◀", Vector2(40, 850), "esquerda")
	criar_botao(camada, "▶", Vector2(250, 850), "direita")
	criar_botao(camada, "▲", Vector2(145, 745), "cima")
	criar_botao(camada, "▼", Vector2(145, 955), "baixo")
	var botao_interagir := Button.new()
	botao_interagir.text = "INTERAGIR"
	botao_interagir.position = Vector2(1570, 900)
	botao_interagir.size = Vector2(300, 110)
	botao_interagir.focus_mode = Control.FOCUS_NONE
	botao_interagir.add_theme_font_size_override("font_size", 34)
	estilo_botao_ouro(botao_interagir)
	botao_interagir.pressed.connect(interagir)
	camada.add_child(botao_interagir)
	criar_minimapa(camada)
	bussola = Label.new()
	bussola.position = Vector2(1602, 502)
	bussola.size = Vector2(276, 76)
	bussola.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bussola.add_theme_font_size_override("font_size", 27)
	bussola.add_theme_color_override("font_color", Color(0.75, 0.95, 1))
	bussola.add_theme_color_override("font_shadow_color", Color.BLACK)
	bussola.add_theme_constant_override("shadow_offset_x", 3)
	bussola.add_theme_constant_override("shadow_offset_y", 3)
	camada.add_child(bussola)
	var menu := Button.new()
	menu.text = "MENU"
	menu.position = Vector2(1690, 30)
	menu.size = Vector2(190, 72)
	menu.focus_mode = Control.FOCUS_NONE
	menu.add_theme_font_size_override("font_size", 30)
	estilo_botao_ouro(menu)
	menu.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	camada.add_child(menu)
	var botao_celular := Button.new()
	botao_celular.text = "CELULAR"
	botao_celular.position = Vector2(1452, 30)
	botao_celular.size = Vector2(220, 72)
	botao_celular.focus_mode = Control.FOCUS_NONE
	botao_celular.add_theme_font_size_override("font_size", 30)
	estilo_botao_ouro(botao_celular)
	botao_celular.pressed.connect(abrir_celular)
	camada.add_child(botao_celular)
	notificacao = Label.new()
	notificacao.position = Vector2(560, 218)
	notificacao.size = Vector2(800, 56)
	notificacao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notificacao.add_theme_font_size_override("font_size", 29)
	notificacao.add_theme_color_override("font_color", Color(0.75, 0.95, 1))
	notificacao.add_theme_color_override("font_shadow_color", Color.BLACK)
	notificacao.add_theme_constant_override("shadow_offset_x", 3)
	notificacao.add_theme_constant_override("shadow_offset_y", 3)
	camada.add_child(notificacao)
	# Botoes de toque so ao dirigir (v17)
	for spec_botao in [["FREIO\nMÃO", Vector2(40, 612), "freio_mao"], ["NITRO", Vector2(250, 612), "nitro"]]:
		var antes := camada.get_child_count()
		criar_botao(camada, str(spec_botao[0]), spec_botao[1], str(spec_botao[2]))
		var botao_novo := camada.get_child(antes) as Button
		botao_novo.size = Vector2(95, 95)
		botao_novo.add_theme_font_size_override("font_size", 24)
		botao_novo.visible = false
		botoes_dirigir.append(botao_novo)
	var botao_farol := Button.new()
	botao_farol.text = "FAROL"
	botao_farol.position = Vector2(145, 505)
	botao_farol.size = Vector2(95, 80)
	botao_farol.focus_mode = Control.FOCUS_NONE
	botao_farol.modulate = Color(1, 1, 1, 0.72)
	botao_farol.add_theme_font_size_override("font_size", 24)
	botao_farol.pressed.connect(alternar_farois)
	botao_farol.visible = false
	camada.add_child(botao_farol)
	botoes_dirigir.append(botao_farol)
	# Painel do motorista: velocimetro + barras (v17)
	velocimetro = Label.new()
	velocimetro.position = Vector2(1210, 700)
	velocimetro.size = Vector2(330, 92)
	velocimetro.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	velocimetro.add_theme_font_size_override("font_size", 64)
	velocimetro.add_theme_color_override("font_color", Color(0.65, 0.95, 1))
	velocimetro.add_theme_color_override("font_shadow_color", Color.BLACK)
	velocimetro.add_theme_constant_override("shadow_offset_x", 3)
	velocimetro.add_theme_constant_override("shadow_offset_y", 3)
	velocimetro.visible = false
	camada.add_child(velocimetro)
	painel_dirigir.append(velocimetro)
	var barras_spec := [["Comb.", 800.0, Color(1, 0.75, 0.2)], ["Nitro", 836.0, Color(0.35, 0.75, 1)], ["Dano", 872.0, Color(1, 0.35, 0.3)]]
	for spec_barra in barras_spec:
		var rotulo_barra := Label.new()
		rotulo_barra.text = str(spec_barra[0])
		rotulo_barra.position = Vector2(1206, float(spec_barra[1]) - 8.0)
		rotulo_barra.add_theme_font_size_override("font_size", 28)
		rotulo_barra.visible = false
		camada.add_child(rotulo_barra)
		painel_dirigir.append(rotulo_barra)
		var fundo_barra := ColorRect.new()
		fundo_barra.position = Vector2(1252, float(spec_barra[1]))
		fundo_barra.size = Vector2(288, 20)
		fundo_barra.color = Color(0.05, 0.06, 0.14, 0.8)
		fundo_barra.visible = false
		camada.add_child(fundo_barra)
		painel_dirigir.append(fundo_barra)
		var frente_barra := ColorRect.new()
		frente_barra.position = Vector2(1252, float(spec_barra[1]))
		frente_barra.size = Vector2(288, 20)
		frente_barra.color = spec_barra[2]
		frente_barra.visible = false
		camada.add_child(frente_barra)
		painel_dirigir.append(frente_barra)
		if str(spec_barra[0]) == "Comb.":
			barra_combustivel = frente_barra
		elif str(spec_barra[0]) == "Nitro":
			barra_nitro = frente_barra
		else:
			barra_dano = frente_barra
	rotulo_corrida = Label.new()
	rotulo_corrida.position = Vector2(560, 148)
	rotulo_corrida.size = Vector2(800, 70)
	rotulo_corrida.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo_corrida.add_theme_font_size_override("font_size", 44)
	rotulo_corrida.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	rotulo_corrida.add_theme_color_override("font_shadow_color", Color.BLACK)
	rotulo_corrida.add_theme_constant_override("shadow_offset_x", 3)
	rotulo_corrida.add_theme_constant_override("shadow_offset_y", 3)
	rotulo_corrida.visible = false
	camada.add_child(rotulo_corrida)
	# Necessidades estilo Sims (v26): fome, energia, diversao, social
	var painel_nec := Panel.new()
	painel_nec.position = Vector2(368, 872)
	painel_nec.size = Vector2(430, 178)
	var estilo_nec := StyleBoxFlat.new()
	estilo_nec.bg_color = Color(0.04, 0.05, 0.08, 0.62)
	estilo_nec.border_color = Color(1, 0.78, 0.25, 0.55)
	estilo_nec.set_border_width_all(2)
	estilo_nec.set_corner_radius_all(18)
	painel_nec.add_theme_stylebox_override("panel", estilo_nec)
	camada.add_child(painel_nec)
	ui_ocultar_dialogo.append(painel_nec)
	var spec_nec := [["fome", "Fome", Color(0.5, 0.85, 0.52)], ["energia", "Energia", Color(0.95, 0.8, 0.35)],
		["diversao", "Diversão", Color(0.5, 0.72, 0.95)], ["social", "Social", Color(0.92, 0.6, 0.8)]]
	for i_nec in range(spec_nec.size()):
		var rot_nec := Label.new()
		rot_nec.text = str(spec_nec[i_nec][1])
		rot_nec.position = Vector2(388, 884 + i_nec * 42)
		rot_nec.add_theme_font_size_override("font_size", 25)
		rot_nec.add_theme_color_override("font_color", Color(1, 0.94, 0.82))
		camada.add_child(rot_nec)
		var fundo_nec := ColorRect.new()
		fundo_nec.position = Vector2(560, 892 + i_nec * 42)
		fundo_nec.size = Vector2(216, 18)
		fundo_nec.color = Color(0.12, 0.13, 0.2, 0.9)
		camada.add_child(fundo_nec)
		var frente_nec := ColorRect.new()
		frente_nec.position = fundo_nec.position
		frente_nec.size = fundo_nec.size
		frente_nec.color = spec_nec[i_nec][2]
		camada.add_child(frente_nec)
		barras_necessidades[str(spec_nec[i_nec][0])] = frente_nec
	criar_caixa_dialogo(camada)
	criar_celular(camada)


func ponto_minimapa(pos: Vector3) -> Vector2:
	# Vale inteiro: Red Rock a oeste, Lago Mead a leste, aeroporto ao sul
	var px := 16.0 + clampf((pos.x + 340.0) / 820.0, 0.0, 1.0) * 224.0
	var py := 36.0 + clampf((pos.z + 310.0) / 720.0, 0.0, 1.0) * 304.0
	return Vector2(px, py)


func criar_minimapa(camada: CanvasLayer) -> void:
	var mapa_caixa := Control.new()
	mapa_caixa.position = Vector2(1612, 122)
	mapa_caixa.size = Vector2(256, 372)
	mapa_caixa.clip_contents = true
	camada.add_child(mapa_caixa)
	ui_ocultar_dialogo.append(mapa_caixa)
	var fundo := Panel.new()
	fundo.position = Vector2.ZERO
	fundo.size = Vector2(256, 372)
	var estilo_mapa := StyleBoxFlat.new()
	estilo_mapa.bg_color = Color(0.04, 0.05, 0.1, 0.82)
	estilo_mapa.border_color = Color(1, 0.78, 0.25, 0.8)
	estilo_mapa.set_border_width_all(3)
	estilo_mapa.set_corner_radius_all(42)
	fundo.add_theme_stylebox_override("panel", estilo_mapa)
	mapa_caixa.add_child(fundo)
	var titulo := Label.new()
	titulo.text = "MAPA  •  N ↑"
	titulo.position = Vector2(58, 8)
	titulo.add_theme_font_size_override("font_size", 25)
	titulo.add_theme_color_override("font_color", Color(0.75, 0.95, 1))
	mapa_caixa.add_child(titulo)
	# Malha organica de ruas (v25): polilinhas curvas no minimapa
	for rua in ruas_malha:
		var linha_rua := Line2D.new()
		var pts_linha := PackedVector2Array()
		for ponto_rua in rua["pontos"]:
			pts_linha.append(ponto_minimapa(Vector3(ponto_rua.x, 0, ponto_rua.y)))
		linha_rua.points = pts_linha
		linha_rua.width = 3.2 if str(rua["tipo"]) in ["avenida", "rodovia"] else 2.2
		linha_rua.default_color = Color(0.95, 0.72, 0.25, 0.95) if str(rua["tipo"]) == "rodovia" else Color(0.4, 0.48, 0.78, 0.95)
		mapa_caixa.add_child(linha_rua)
	var lago_mapa := ColorRect.new()
	lago_mapa.position = ponto_minimapa(Vector3(438, 0, 84))
	lago_mapa.size = Vector2(34, 92)
	lago_mapa.color = Color(0.15, 0.55, 0.95, 0.95)
	mapa_caixa.add_child(lago_mapa)
	for rotulo_mapa in [["N.LAS VEG.", -120, -252], ["DOWNTOWN", 0, -228], ["NELLIS", 262, -228], ["SUMMERL.", -150, -130], ["STRIP", 0, -60], ["WINCHESTER", 128, -70], ["SPRING V.", -150, 70], ["WHITNEY", 128, 84], ["AEROPORTO", 0, 330], ["HENDERSON", 252, 152], ["BOULDER", 356, 164], ["LAGO MEAD", 452, 120], ["RED ROCK", -292, -104]]:
		var rot_mapa := Label.new()
		rot_mapa.text = str(rotulo_mapa[0])
		rot_mapa.position = ponto_minimapa(Vector3(float(rotulo_mapa[1]), 0, float(rotulo_mapa[2]))) - Vector2(26, 7)
		rot_mapa.add_theme_font_size_override("font_size", 12)
		rot_mapa.add_theme_color_override("font_color", Color(0.8, 0.92, 1, 0.95))
		mapa_caixa.add_child(rot_mapa)
	for ponto_onibus in pontos_onibus:
		var pb: Vector2 = ponto_onibus["pos"]
		var ponto_b := ColorRect.new()
		ponto_b.position = ponto_minimapa(Vector3(pb.x, 0, pb.y)) - Vector2(4, 4)
		ponto_b.size = Vector2(8, 8)
		ponto_b.color = Color(0.3, 0.8, 1)
		mapa_caixa.add_child(ponto_b)
	for pos_pat in pontos_patinete:
		var ponto_p := ColorRect.new()
		ponto_p.position = ponto_minimapa(Vector3(pos_pat.x, 0, pos_pat.y)) - Vector2(3.5, 3.5)
		ponto_p.size = Vector2(7, 7)
		ponto_p.color = Color(0.35, 1, 0.55)
		mapa_caixa.add_child(ponto_p)
	var praca := ColorRect.new()
	praca.position = ponto_minimapa(Vector3(0, 0, PRACA_Z)) - Vector2(11, 11)
	praca.size = Vector2(22, 22)
	praca.color = Color(0.75, 0.4, 1)
	mapa_caixa.add_child(praca)
	for porta in portas:
		var ponto := ColorRect.new()
		ponto.position = ponto_minimapa(porta["pos"]) - Vector2(6, 6)
		ponto.size = Vector2(12, 12)
		ponto.color = Color(1, 0.82, 0.25)
		mapa_caixa.add_child(ponto)
	var ponto_posto := ColorRect.new()
	ponto_posto.position = ponto_minimapa(pos_posto) - Vector2(6, 6)
	ponto_posto.size = Vector2(12, 12)
	ponto_posto.color = Color(1, 0.55, 0.15)
	mapa_caixa.add_child(ponto_posto)
	minimapa_carro = ColorRect.new()
	minimapa_carro.size = Vector2(13, 13)
	minimapa_carro.color = Color(0.25, 0.85, 1)
	mapa_caixa.add_child(minimapa_carro)
	minimapa_bike = ColorRect.new()
	minimapa_bike.size = Vector2(11, 11)
	minimapa_bike.color = Color(0.35, 1, 0.55)
	mapa_caixa.add_child(minimapa_bike)
	marcador_objetivo = ColorRect.new()
	marcador_objetivo.size = Vector2(17, 17)
	marcador_objetivo.color = Color(1, 0.35, 0.75)
	marcador_objetivo.pivot_offset = Vector2(8.5, 8.5)
	marcador_objetivo.rotation = PI * 0.25
	mapa_caixa.add_child(marcador_objetivo)
	minimapa_jogador = ColorRect.new()
	minimapa_jogador.size = Vector2(15, 15)
	minimapa_jogador.color = Color(1, 1, 1)
	mapa_caixa.add_child(minimapa_jogador)
	marcador_evento = ColorRect.new()
	marcador_evento.size = Vector2(15, 15)
	marcador_evento.color = Color(0.35, 1, 0.55)
	marcador_evento.pivot_offset = Vector2(7.5, 7.5)
	marcador_evento.rotation = PI * 0.25
	mapa_caixa.add_child(marcador_evento)
	marcador_missao = ColorRect.new()
	marcador_missao.size = Vector2(15, 15)
	marcador_missao.color = Color(1, 0.85, 0.2)
	marcador_missao.pivot_offset = Vector2(7.5, 7.5)
	marcador_missao.rotation = PI * 0.25
	mapa_caixa.add_child(marcador_missao)
	# Pontinhos do transito no minimapa (v14)
	for i in range(transito.size()):
		var ponto_carro := ColorRect.new()
		ponto_carro.size = Vector2(8, 8)
		ponto_carro.color = Color(0.55, 0.78, 1, 0.9)
		mapa_caixa.add_child(ponto_carro)
		minimapa_transito.append(ponto_carro)


func atualizar_minimapa() -> void:
	if minimapa_jogador == null:
		return
	minimapa_jogador.position = ponto_minimapa(jogador.global_position) - Vector2(7.5, 7.5)
	minimapa_carro.position = ponto_minimapa(carro.global_position) - Vector2(6.5, 6.5)
	if minimapa_bike != null:
		minimapa_bike.visible = bike_no != null and EstadoJogo.bike_tipo != ""
		if minimapa_bike.visible:
			minimapa_bike.position = ponto_minimapa(bike_no.global_position) - Vector2(5.5, 5.5)
	for i in range(mini(minimapa_transito.size(), transito.size())):
		var no_transito: Node3D = transito[i]["no"]
		(minimapa_transito[i] as ColorRect).position = ponto_minimapa(no_transito.global_position) - Vector2(4, 4)
	var rumos := ["N ↑", "NE ↗", "L →", "SE ↘", "S ↓", "SO ↙", "O ←", "NO ↖"]
	var indice := int(posmod(roundi(-camera_yaw / (PI * 0.25)), 8))
	var objetivo := pos_objetivo()
	var dist_obj: float = jogador.global_position.distance_to(objetivo)
	bussola.text = rumos[indice] + "\n◆ " + nome_objetivo() + "  " + str(int(dist_obj)) + "m"
	if marcador_objetivo != null:
		marcador_objetivo.position = ponto_minimapa(objetivo) - Vector2(8.5, 8.5)
		var pulso := 0.85 + 0.3 * sin(tempo * 5.0)
		marcador_objetivo.scale = Vector2(pulso, pulso)
	var pos_ev := pos_checkpoint_corrida() if corrida_ativa else pos_evento_atual()
	if marcador_evento != null:
		marcador_evento.visible = pos_ev != Vector3(9999, 0, 9999)
		if marcador_evento.visible:
			marcador_evento.position = ponto_minimapa(pos_ev) - Vector2(7.5, 7.5)
			var pulso_ev := 0.85 + 0.35 * sin(tempo * 6.0 + 1.0)
			marcador_evento.scale = Vector2(pulso_ev, pulso_ev)
	var pos_mi := pos_missao_atual()
	if marcador_missao != null:
		marcador_missao.visible = pos_mi != Vector3(9999, 0, 9999)
		if marcador_missao.visible:
			marcador_missao.position = ponto_minimapa(pos_mi) - Vector2(7.5, 7.5)


func estilo_botao_ouro(b: Button) -> void:
	# Painel escuro translucido com borda dourada (direcao visual v25)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.05, 0.06, 0.09, 0.78)
	normal.border_color = Color(1, 0.78, 0.25, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
	var apertado := normal.duplicate() as StyleBoxFlat
	apertado.bg_color = Color(0.35, 0.26, 0.05, 0.9)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", apertado)
	b.add_theme_stylebox_override("pressed", apertado)
	b.add_theme_color_override("font_color", Color(1, 0.92, 0.75))
	b.add_theme_color_override("font_hover_color", Color(1, 0.85, 0.4))
	b.add_theme_color_override("font_focus_color", Color(1, 0.9, 0.55))
	var foco_v27 := StyleBoxFlat.new()
	foco_v27.bg_color = Color(0.3, 0.22, 0.04, 0.92)
	foco_v27.border_color = Color(1, 0.85, 0.35)
	foco_v27.set_border_width_all(3)
	foco_v27.set_corner_radius_all(12)
	foco_v27.shadow_color = Color(1, 0.78, 0.25, 0.45)
	foco_v27.shadow_size = 6
	b.add_theme_stylebox_override("focus", foco_v27)


func criar_botao(camada: CanvasLayer, texto: String, pos: Vector2, direcao: String) -> void:
	var b := Button.new()
	b.text = texto
	b.position = pos
	b.size = Vector2(95, 95)
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color(1, 1, 1, 0.72)
	b.add_theme_font_size_override("font_size", 42)
	estilo_botao_ouro(b)
	b.button_down.connect(func() -> void: toque[direcao] = true)
	b.button_up.connect(func() -> void: toque[direcao] = false)
	camada.add_child(b)


func atualizar_hud() -> void:
	var icones := {"amanhecer": "", "dia": "", "entardecer": "", "noite": "", "madrugada": ""}
	var nao_lidas := EstadoJogo.mensagens_nao_lidas()
	var linha3 := " " + EstadoJogo.titulo_vida() + "  •   " + nome_bairro(jogador.global_position) + "  •   " + str(EstadoJogo.fichas) + " fichas"
	if nao_lidas > 0:
		linha3 += "  •   " + str(nao_lidas) + " msg"
	if not EstadoJogo.cv_missao_ativa.is_empty():
		linha3 += "\n " + EstadoJogo.texto_objetivo_missao()
	for chave_nec in barras_necessidades:
		var valor_nec := float(EstadoJogo.necessidades.get(chave_nec, 70.0))
		if chave_nec == "energia":
			valor_nec = float(EstadoJogo.energia)
		(barras_necessidades[chave_nec] as ColorRect).size.x = 216.0 * clampf(valor_nec / 100.0, 0.0, 1.0)
	hud.text = EstadoJogo.texto_hora() + "  •  " + EstadoJogo.texto_objetivo_historia() + "\n$ " + str(EstadoJogo.dinheiro) + "  •  Estilo " + str(EstadoJogo.estilo) + "  •  Reputação " + str(EstadoJogo.reputacao) + "  •  Energia " + str(EstadoJogo.energia) + "  •  " + EstadoJogo.texto_humor() + "  •  Luna " + EstadoJogo.coracoes() + "\n" + linha3


func _physics_process(delta: float) -> void:
	tempo += delta
	animar_expressoes_faciais(delta)
	atualizar_transito(delta)
	atualizar_pedestres(delta)
	atualizar_onibus_livre(delta)
	atualizar_viagem(delta)
	if dialogo_ativo or (celular_painel != null and celular_painel.visible):
		EstadoJogo.processar_tempo(delta / 240.0, 0.0)
		atualizar_cidade_viva(delta)
		animar_andar(delta, false)
		atualizar_camera(delta)
		atualizar_minimapa()
		return
	verificar_historia()
	if EstadoJogo.teste_ativo:
		EstadoJogo.teste_tempo -= delta
		if EstadoJogo.teste_tempo <= 0.0:
			encerrar_test_drive()
			return
	var gasto_extra := 2.0 if dirigindo else 0.0
	EstadoJogo.processar_tempo(delta / 120.0, gasto_extra)
	atualizar_cidade_viva(delta)
	if EstadoJogo.energia_frac <= 0.0:
		desmaiar_na_cidade()
		return
	var entrada := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_key_pressed(KEY_A):
		entrada.x -= 1
	if Input.is_key_pressed(KEY_D):
		entrada.x += 1
	if Input.is_key_pressed(KEY_W):
		entrada.y -= 1
	if Input.is_key_pressed(KEY_S):
		entrada.y += 1
	if toque["esquerda"]:
		entrada.x -= 1
	if toque["direita"]:
		entrada.x += 1
	if toque["cima"]:
		entrada.y -= 1
	if toque["baixo"]:
		entrada.y += 1
	entrada = entrada.limit_length(1.0)
	camera_yaw -= Input.get_joy_axis(0, JOY_AXIS_RIGHT_X) * delta * 1.8
	if Input.is_key_pressed(KEY_Q):
		camera_yaw += delta * 1.8
	if Input.is_key_pressed(KEY_E):
		camera_yaw -= delta * 1.8
	var frente := Vector3(sin(camera_yaw), 0, cos(camera_yaw))
	var direita := Vector3(frente.z, 0, -frente.x)
	var direcao := (direita * entrada.x - frente * entrada.y)
	if direcao.length() > 1.0:
		direcao = direcao.normalized()
	if dirigindo:
		atualizar_dirigir(delta)
	elif not viagem.is_empty():
		pass # passageiro de taxi/onibus: a viagem move o jogador
	elif modo_transporte != "":
		atualizar_transporte_leve(delta)
	else:
		if direcao.length() > 0.1:
			EstadoJogo.gastar_energia(delta * 0.02)
		jogador.velocity = direcao * 7.5
		jogador.velocity.y = -4.0
		jogador.move_and_slide()
		jogador.global_position.x = clampf(jogador.global_position.x, LIMITE_X_OESTE, LIMITE_X_LESTE)
		jogador.global_position.z = clampf(jogador.global_position.z, LIMITE_Z_NORTE, LIMITE_Z_SUL)
		var andando := direcao.length() > 0.1
		if andando:
			var alvo := atan2(direcao.x, direcao.z)
			modelo.rotation.y = lerp_angle(modelo.rotation.y, alvo, delta * 10.0)
			passo += delta * 10.0
		animar_andar(delta, andando)
	atualizar_camera(delta)
	atualizar_aviso()
	atualizar_minimapa()


func dentro_dos_limites(pos: Vector3) -> bool:
	return pos.x >= LIMITE_X_OESTE and pos.x <= LIMITE_X_LESTE and pos.z >= LIMITE_Z_NORTE and pos.z <= LIMITE_Z_SUL


func em_segmento_rua(pos: Vector3, folga: float) -> bool:
	return _na_malha(pos, -folga)


func na_rua(pos: Vector3) -> bool:
	if not dentro_dos_limites(pos):
		return false
	if _na_malha(pos, 5.0):
		return true
	for zona in ZONAS_LIVRES:
		if pos.x >= float(zona[0]) and pos.x <= float(zona[2]) and pos.z >= float(zona[1]) and pos.z <= float(zona[3]):
			return true
	if Vector2(pos.x, pos.z - PRACA_Z).length() <= 20.5:
		return true
	return false


func atualizar_camera(delta: float) -> void:
	var alvo_dialogo: Node3D = dialogo_alvo if is_instance_valid(dialogo_alvo) else luna
	if dialogo_ativo and alvo_dialogo != null and not dirigindo:
		# v28: over-shoulder fechado no rosto de quem fala (conceito),
		# expressao facial aparece; ombro do protagonista na borda do quadro
		var entre := alvo_dialogo.global_position - jogador.global_position
		entre.y = 0
		var frente := entre.normalized() if entre.length() > 0.1 else Vector3(0, 0, -1)
		var lado := Vector3(-frente.z, 0, frente.x)
		var desejada_dialogo := jogador.global_position - frente * 0.25 + lado * 0.72 + Vector3(0, 1.72, 0)
		camera.global_position = camera.global_position.lerp(desejada_dialogo, clampf(delta * 4.0, 0.0, 1.0))
		camera.fov = lerpf(camera.fov, 38.0, clampf(delta * 3.0, 0.0, 1.0))
		camera.look_at(alvo_dialogo.global_position + Vector3(0, 1.28, 0), Vector3.UP)
		if luz_retrato == null:
			luz_retrato = OmniLight3D.new()
			luz_retrato.light_color = Color(1, 0.9, 0.78)
			luz_retrato.omni_range = 7.0
			add_child(luz_retrato)
		luz_retrato.global_position = camera.global_position + Vector3(0, 0.6, 0)
		luz_retrato.light_energy = lerpf(0.2, 0.55, EstadoJogo.fator_noite())
		return
	var alvo: Vector3 = carro.global_position if dirigindo else (veiculo_viagem.global_position if not viagem.is_empty() and veiculo_viagem != null else jogador.global_position)
	var frac_vel := 0.0
	if dirigindo:
		var vel_max_cam: float = EstadoJogo.desempenho_carro(EstadoJogo.carro)["vel_max"]
		frac_vel = clampf(absf(vel_frente) / maxf(vel_max_cam, 1.0), 0.0, 1.0)
	var distancia := (13.0 + 4.5 * frac_vel) if dirigindo else (15.0 if not viagem.is_empty() else (10.5 if modo_transporte != "" else 8.0))
	var altura := (6.5 + 1.2 * frac_vel) if dirigindo else 4.2
	var desejada := alvo + Vector3(sin(camera_yaw), 0, cos(camera_yaw)) * distancia + Vector3(0, altura, 0)
	if dirigindo and frac_vel > 0.72:
		desejada += Vector3(sin(tempo * 41.0), cos(tempo * 37.0) * 0.6, 0) * 0.055 * frac_vel
	camera.global_position = camera.global_position.lerp(desejada, clampf(delta * 5.0, 0.0, 1.0))
	camera.fov = lerpf(camera.fov, 62.0 + 11.0 * frac_vel, clampf(delta * 3.0, 0.0, 1.0))
	camera.look_at(alvo + Vector3(0, 1.7, 0), Vector3.UP)


func porta_perto() -> Dictionary:
	for porta in portas:
		if jogador.global_position.distance_to(porta["pos"]) < 4.2:
			return porta
	return {}


func atualizar_aviso() -> void:
	if EstadoJogo.teste_ativo:
		aviso.text = "TEST DRIVE: " + str(maxi(0, int(EstadoJogo.teste_tempo))) + "s restantes • " + EstadoJogo.carro + " • INTERAGIR para sair do carro"
	elif dirigindo:
		if corrida_ativa:
			aviso.text = " Siga o checkpoint verde no mapa! Freio de mão nas curvas fechadas."
		elif perto_do_posto() and absf(vel_frente) < 1.5:
			aviso.text = " Posto Neon — aperte A / INTERAGIR para abastecer/recarregar."
		else:
			aviso.text = "Dirigindo " + (EstadoJogo.carro if EstadoJogo.carro != "Nenhum" else "o carro de teste") + "  •  ▲ acelera  ▼ freia/ré  •  B/Espaço freio de mão  •  INTERAGIR sai (parado)"
	elif luna != null and jogador.global_position.distance_to(luna.global_position) < 3.6:
		aviso.text = "Aperte A / INTERAGIR para falar com a Luna"
	elif rival != null and rival.visible and jogador.global_position.distance_to(rival.global_position) < 3.6:
		aviso.text = "Aperte A / INTERAGIR para falar com o Dante"
	elif personagem_vida_perto() != "":
		aviso.text = "Aperte A / INTERAGIR para falar com " + EstadoJogo.nome_personagem(personagem_vida_perto())
	elif aviso_transporte_proximo() != "":
		aviso.text = aviso_transporte_proximo()
	elif aviso_ponto_interesse() != "":
		aviso.text = aviso_ponto_interesse()
	elif pedestre_perto() >= 0:
		aviso.text = "Aperte A / INTERAGIR para falar com " + str(pedestres[pedestre_perto()]["nome"])
	elif perto_do_posto():
		aviso.text = " Posto Neon — traga o carro aqui para abastecer/recarregar."
	elif jogador.global_position.distance_to(carro.global_position) < 4.0:
		aviso.text = "Aperte A / INTERAGIR para entrar no carro"
	elif texto_interacao_v15() != "":
		aviso.text = texto_interacao_v15()
	else:
		var porta := porta_perto()
		if not porta.is_empty():
			if EstadoJogo.local_aberto(str(porta["id"])):
				aviso.text = "Aperte A / INTERAGIR para entrar: " + str(porta["nome"])
			else:
				aviso.text = " " + str(porta["nome"]) + " fechado agora (" + EstadoJogo.texto_horario(str(porta["id"])) + ")."


func interagir() -> void:
	if dirigindo:
		if perto_do_posto() and absf(vel_frente) < 1.5 and not corrida_ativa:
			abrir_menu_posto()
			return
		if absf(vel_frente) > 1.8:
			aviso.text = " Pare o carro primeiro para sair (freio ▼)!"
			return
		sair_do_carro()
		return
	if luna != null and jogador.global_position.distance_to(luna.global_position) < 3.6:
		falar_com_luna()
		return
	if rival != null and rival.visible and jogador.global_position.distance_to(rival.global_position) < 3.6:
		falar_com_rival()
		return
	var id_personagem := personagem_vida_perto()
	if id_personagem != "":
		falar_com_personagem_vida(id_personagem)
		return
	if interacao_transporte():
		return
	if interagir_ponto_interesse():
		return
	if jogador.global_position.distance_to(carro.global_position) < 4.0:
		entrar_no_carro()
		return
	var ped_idx := pedestre_perto()
	if ped_idx >= 0:
		falar_com_pedestre(ped_idx)
		return
	if interagir_v15():
		return
	var porta := porta_perto()
	if porta.is_empty():
		aviso.text = EstadoJogo.texto_objetivo_historia() + " — siga o ◆ rosa no mapa."
		return
	if not EstadoJogo.local_aberto(str(porta["id"])):
		aviso.text = " " + str(porta["nome"]) + " está fechado. Horário: " + EstadoJogo.texto_horario(str(porta["id"])) + ". O relógio anda — ou durma no Hotel Aurora (24h)."
		return
	EstadoJogo.local_atual = str(porta["id"])
	EstadoJogo.retorno_local = str(porta["id"])
	get_tree().change_scene_to_file("res://scenes/interior3d.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if dialogo_ativo:
		if event.is_action_pressed("ui_cancel"):
			fechar_dialogo()
		return
	if celular_painel != null and celular_painel.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
			celular_painel.visible = false
		return
	if event.is_action_pressed("ui_accept"):
		interagir()
	elif event.is_action_pressed("ui_cancel"):
		if not dirigindo:
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	elif event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_P:
		pular_viagem()
	elif event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F:
		if dirigindo:
			alternar_farois()
	elif event is InputEventJoypadButton and event.pressed and (event as InputEventJoypadButton).button_index == JOY_BUTTON_Y:
		if dirigindo:
			alternar_farois()


func encerrar_test_drive() -> void:
	if corrida_ativa:
		cancelar_corrida("Test drive encerrado.")
	vel_carro_vec = Vector3.ZERO
	vel_frente = 0.0
	dirigindo = false
	jogador.visible = true
	atualizar_painel_dirigir()
	EstadoJogo.teste_ativo = false
	EstadoJogo.teste_tempo = 0.0
	var b := EstadoJogo.backup_carro
	if not b.is_empty():
		EstadoJogo.carro = str(b.get("carro", "Nenhum"))
		EstadoJogo.carro_cor = Color.html(str(b.get("cor", "bf1473")))
		EstadoJogo.carro_velocidade = int(b.get("velocidade", 760))
		EstadoJogo.carro_tipo = str(b.get("tipo", "esportivo"))
	EstadoJogo.backup_carro = {}
	EstadoJogo.local_atual = "carros"
	EstadoJogo.retorno_local = "carros"
	EstadoJogo.salvar()
	get_tree().change_scene_to_file("res://scenes/interior3d.tscn")


# ================= HISTORIA: CAPITULO 1 — LUNA =================

func rotulo_cabeca(pai: Node3D, texto: String, cor: Color) -> void:
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font_size = 96
	rotulo.pixel_size = 0.0034
	rotulo.modulate = cor
	rotulo.outline_size = 16
	rotulo.outline_modulate = Color.BLACK
	rotulo.position = Vector3(0, 2.15, 0)
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	pai.add_child(rotulo)


func criar_luna_e_rival() -> void:
	luna = MODELO_PARCEIRA.instantiate() as Node3D
	add_child(luna)
	EstadoJogo.aplicar_detalhe_visual(luna)
	# v29: textura de tecido da biblioteca e cinza tingivel; identidade
	# aprovada da Luna = blusa verde-oliva, jeans claro, sandalia branca
	aplicar_tinta(luna, {
		"Human.punkduck_v_neck_top": Color(0.42, 0.5, 0.2),
		"Human.body": Color(0.88, 0.76, 0.66),
		"Human.ears": Color(0.88, 0.76, 0.66),
		"Human.elvs_jeans_straight_leg": Color(0.58, 0.7, 0.98),
		"Human.dressupdoc_sandals1": Color(1.05, 1.03, 1.0),
	})
	aprimorar_materiais_humanos(luna)
	adicionar_luz_recorte_personagem(luna)
	registrar_rig_facial(luna, "luna")
	rotulo_cabeca(luna, "LUNA", Color(1, 0.45, 0.8))
	# Rival Dante: mesma base humana realista, terno claro, sem oculos
	rival = MODELO_PERSONAGEM.instantiate() as Node3D
	rival.scale = Vector3(1.03, 1.05, 1.03)
	add_child(rival)
	EstadoJogo.aplicar_detalhe_visual(rival)
	# v29: Dante bronzeado, cabelo castanho, terno claro com textura
	aplicar_tinta(rival, {
		"Terno": Color(0.58, 0.53, 0.46),
		"Camisa": Color(0.16, 0.15, 0.2),
		"Gravata": Color(0.45, 0.1, 0.6),
		"Cabelo": Color(0.42, 0.3, 0.2),
		"Human.body": Color(0.86, 0.72, 0.6),
		"Human.ears": Color(0.86, 0.72, 0.6),
		"Oculos": Color(0, 0, 0, 0),
	})
	aprimorar_materiais_humanos(rival)
	adicionar_luz_recorte_personagem(rival)
	registrar_rig_facial(rival, "dante")
	rotulo_cabeca(rival, "DANTE", Color(1, 0.35, 0.3))
	posicionar_personagens()


func posicionar_personagens() -> void:
	if luna == null:
		return
	match EstadoJogo.hist_etapa:
		4:
			luna.position = Vector3(centro_avenida(0.0, 22.5) + 15.2, 0.02, 22.5)
			luna.rotation_degrees = Vector3(0, -90, 0)
		5, 6:
			luna.position = Vector3(centro_avenida(0.0, 22.5) - 15.2, 0.02, 22.5)
			luna.rotation_degrees = Vector3(0, 90, 0)
		_:
			luna.position = Vector3(centro_avenida(0.0, 43.5) + 1.9, 0.02, 43.5)
			luna.rotation_degrees = Vector3(0, 8, 0)
	if rival != null:
		rival.visible = EstadoJogo.hist_etapa >= 5
		rival.position = Vector3(centro_avenida(0.0, 26.2) - 13.0, 0.02, 26.2)
		rival.rotation_degrees = Vector3(0, 115, 0)


func porta_pos(id: String) -> Vector3:
	for porta in portas:
		if str(porta["id"]) == id:
			return porta["pos"]
	return Vector3.ZERO


func pos_objetivo() -> Vector3:
	match EstadoJogo.hist_etapa:
		1:
			return porta_pos("roupas")
		7:
			return porta_pos("cassino")
		_:
			return luna.global_position if luna != null else Vector3.ZERO


func nome_objetivo() -> String:
	match EstadoJogo.hist_etapa:
		1:
			return "LOJA DE ROUPAS"
		4:
			return "LUNA • RESTAURANTE"
		5, 6:
			return "LUNA • BOATE"
		7:
			return "CASSINO NEON"
		_:
			return "LUNA"


func verificar_historia() -> void:
	if EstadoJogo.hist_etapa == 1 and EstadoJogo.roupas.size() > EstadoJogo.hist_roupas_base:
		EstadoJogo.hist_etapa = 2
		EstadoJogo.salvar()
		posicionar_personagens()
		atualizar_hud()
		aviso.text = "Visual novo pronto! Volte e mostre para a Luna na avenida."


func criar_caixa_dialogo(camada: CanvasLayer) -> void:
	dialogo_painel = PanelContainer.new()
	dialogo_painel.position = Vector2(210, 632)
	dialogo_painel.size = Vector2(1500, 408)
	var estilo_painel := StyleBoxFlat.new()
	estilo_painel.bg_color = Color(0.05, 0.06, 0.09, 0.88)
	estilo_painel.border_color = Color(1, 0.78, 0.25)
	estilo_painel.set_border_width_all(2)
	estilo_painel.set_corner_radius_all(14)
	dialogo_painel.add_theme_stylebox_override("panel", estilo_painel)
	camada.add_child(dialogo_painel)
	var margem := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 30)
	dialogo_painel.add_child(margem)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 10)
	margem.add_child(caixa)
	dialogo_nome = Label.new()
	dialogo_nome.add_theme_font_size_override("font_size", 38)
	dialogo_nome.add_theme_color_override("font_color", Color(1, 0.8, 0.3))
	caixa.add_child(dialogo_nome)
	dialogo_texto = Label.new()
	dialogo_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogo_texto.custom_minimum_size = Vector2(1420, 96)
	dialogo_texto.add_theme_font_size_override("font_size", 36)
	caixa.add_child(dialogo_texto)
	dialogo_opcoes = VBoxContainer.new()
	dialogo_opcoes.add_theme_constant_override("separation", 8)
	caixa.add_child(dialogo_opcoes)
	var dica := Label.new()
	dica.text = "A / Enter confirma  •  B / Esc fecha"
	dica.add_theme_font_size_override("font_size", 24)
	dica.add_theme_color_override("font_color", Color(0.7, 0.8, 1))
	caixa.add_child(dica)
	dialogo_painel.visible = false


func mostrar_dialogo(nome: String, texto: String, opcoes: Array) -> void:
	dialogo_ativo = true
	var alvo_encarar: Node3D = dialogo_alvo if is_instance_valid(dialogo_alvo) else luna
	if alvo_encarar != null and jogador != null:
		alvo_encarar.rotation.y = atan2(jogador.global_position.x - alvo_encarar.global_position.x,
			jogador.global_position.z - alvo_encarar.global_position.z)
		if modelo != null:
			modelo.rotation.y = atan2(alvo_encarar.global_position.x - jogador.global_position.x,
				alvo_encarar.global_position.z - jogador.global_position.z)
		for filho_rotulo in alvo_encarar.get_children():
			if filho_rotulo is Label3D:
				(filho_rotulo as Label3D).visible = false
	dialogo_painel.visible = true
	aviso.visible = false
	for item_ui in ui_ocultar_dialogo:
		(item_ui as CanvasItem).visible = false
	if hud != null:
		hud.visible = false
	if bussola != null:
		bussola.visible = false
	dialogo_nome.text = nome
	dialogo_texto.text = texto
	for filho in dialogo_opcoes.get_children():
		filho.queue_free()
	var lista: Array = opcoes.duplicate()
	if lista.is_empty():
		lista = [["Continuar", "fechar"]]
	var primeiro: Button = null
	for opcao in lista:
		var b := Button.new()
		b.text = str(lista.find(opcao) + 1) + "   " + str(opcao[0])
		b.custom_minimum_size = Vector2(1420, 56)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 33)
		estilo_botao_ouro(b)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var id_opcao := str(opcao[1])
		b.pressed.connect(func() -> void: executar_opcao(id_opcao))
		dialogo_opcoes.add_child(b)
		if primeiro == null:
			primeiro = b
	if primeiro != null:
		primeiro.grab_focus()


func fechar_dialogo() -> void:
	dialogo_ativo = false
	if luz_retrato != null:
		luz_retrato.light_energy = 0.0
	var alvo_rotulo: Node3D = dialogo_alvo if is_instance_valid(dialogo_alvo) else luna
	if alvo_rotulo != null:
		for filho_rotulo in alvo_rotulo.get_children():
			if filho_rotulo is Label3D:
				(filho_rotulo as Label3D).visible = true
	ped_conversando = -1
	dialogo_alvo = null
	dialogo_painel.visible = false
	aviso.visible = true
	for item_ui in ui_ocultar_dialogo:
		(item_ui as CanvasItem).visible = true
	if hud != null:
		hud.visible = true
	if bussola != null:
		bussola.visible = true
	atualizar_hud()
	aviso.text = EstadoJogo.texto_objetivo_historia() + " — siga o ◆ rosa no mapa."


func criar_celular(camada: CanvasLayer) -> void:
	celular_painel = PanelContainer.new()
	celular_painel.position = Vector2(610, 60)
	celular_painel.size = Vector2(700, 960)
	var estilo_cel := StyleBoxFlat.new()
	estilo_cel.bg_color = Color(0.05, 0.06, 0.09, 0.94)
	estilo_cel.border_color = Color(1, 0.78, 0.25)
	estilo_cel.set_border_width_all(2)
	estilo_cel.set_corner_radius_all(36)
	celular_painel.add_theme_stylebox_override("panel", estilo_cel)
	camada.add_child(celular_painel)
	var margem := MarginContainer.new()
	for lado in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margem.add_theme_constant_override(lado, 30)
	celular_painel.add_child(margem)
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 10)
	margem.add_child(caixa)
	var titulo := Label.new()
	titulo.text = " SEU CELULAR"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 38)
	titulo.add_theme_color_override("font_color", Color(1, 0.8, 0.3))
	caixa.add_child(titulo)
	var abas := HBoxContainer.new()
	abas.add_theme_constant_override("separation", 6)
	caixa.add_child(abas)
	for aba in [["Início", "inicio"], ["Msgs", "mensagens"], ["Missões", "missoes"], ["Eventos", "eventos"], ["Mochila", "mochila"], ["Vida", "vida"], ["Banco", "banco"], ["Carro", "carro"], ["Mapa", "mapa"], ["Transp.", "transporte"], ["Negóc.", "negocios"]]:
		var b := Button.new()
		b.text = str(aba[0])
		b.custom_minimum_size = Vector2(50, 58)
		b.add_theme_font_size_override("font_size", 16)
		var id_aba := str(aba[1])
		b.pressed.connect(func() -> void: mostrar_aba_celular(id_aba))
		abas.add_child(b)
	var rolagem := ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(620, 700)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caixa.add_child(rolagem)
	celular_caixa = VBoxContainer.new()
	celular_caixa.add_theme_constant_override("separation", 10)
	celular_caixa.custom_minimum_size = Vector2(610, 0)
	rolagem.add_child(celular_caixa)
	celular_texto = Label.new()
	celular_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	celular_texto.add_theme_font_size_override("font_size", 29)
	celular_caixa.add_child(celular_texto)
	var fechar := Button.new()
	fechar.text = "FECHAR"
	fechar.custom_minimum_size = Vector2(620, 62)
	fechar.add_theme_font_size_override("font_size", 30)
	fechar.pressed.connect(func() -> void: celular_painel.visible = false)
	caixa.add_child(fechar)
	celular_painel.visible = false


func limpar_celular() -> void:
	for filho in celular_caixa.get_children():
		if filho != celular_texto:
			filho.queue_free()


func botao_celular(texto: String, acao: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.clip_text = true
	b.custom_minimum_size = Vector2(610, 88)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 27)
	b.pressed.connect(acao)
	celular_caixa.add_child(b)


func abrir_celular() -> void:
	if dialogo_ativo:
		return
	mostrar_aba_celular("mensagens" if EstadoJogo.mensagens_nao_lidas() > 0 else "inicio")
	celular_painel.visible = true


func mostrar_aba_celular(aba: String) -> void:
	limpar_celular()
	EstadoJogo.gerar_eventos_do_dia()
	match aba:
		"negocios":
			mostrar_aba_negocios()
		"mapa":
			mostrar_aba_mapa()
		"transporte":
			mostrar_aba_transporte()
		"mensagens":
			if EstadoJogo.cv_mensagens.is_empty():
				celular_texto.text = " MENSAGENS

Nenhuma mensagem ainda. A Luna e o Dante escrevem conforme o dia passa e os eventos acontecem."
			else:
				celular_texto.text = " MENSAGENS (" + str(EstadoJogo.mensagens_nao_lidas()) + " não lida(s))
Toque numa conversa para ler e responder:"
				for i in range(EstadoJogo.cv_mensagens.size() - 1, -1, -1):
					var msg: Dictionary = EstadoJogo.cv_mensagens[i]
					var prefixo := " " if not bool(msg.get("lida", true)) else ("↩ " if bool(msg.get("respondida", false)) else " ")
					var indice := i
					botao_celular(prefixo + str(msg["remetente"]) + " • Dia " + str(msg["dia"]) + " " + str(msg["hora"]) + "
" + str(msg["texto"]).left(46) + "…",
						func() -> void: abrir_mensagem(indice))
		"missoes":
			if not EstadoJogo.cv_missao_ativa.is_empty():
				celular_texto.text = " MISSÃO ATIVA

" + str(EstadoJogo.cv_missao_ativa["nome"]) + " — $" + str(EstadoJogo.cv_missao_ativa["pagamento"]) + "
" + EstadoJogo.texto_objetivo_missao() + ("
⏰ Prazo: " + str(int(ceil(float(EstadoJogo.cv_missao_ativa.get("prazo_horas", 99.0))))) + "h de jogo" if float(EstadoJogo.cv_missao_ativa.get("prazo_horas", 99.0)) < 90.0 else "")
				botao_celular(" Cancelar missão ativa", func() -> void:
					aviso.text = EstadoJogo.cancelar_missao()
					mostrar_aba_celular("missoes")
					atualizar_hud())
			else:
				celular_texto.text = " QUADRO DE MISSÕES
Trabalhos da cidade (pagamento sobe com a reputação). Concluídas: " + str(EstadoJogo.cv_missoes_concluidas)
				for oferta in EstadoJogo.ofertas_missao():
					var tipo := str(oferta["tipo"])
					botao_celular("▶ " + str(oferta["nome"]) + " — $" + str(oferta["pagamento"]) + ", rep +" + str(oferta["rep"]) + "
" + str(oferta["descricao"]),
						func() -> void:
							aviso.text = EstadoJogo.aceitar_missao(tipo)
							celular_painel.visible = false
							atualizar_hud())
		"eventos":
			var linhas := " EVENTOS DE HOJE (Dia " + str(EstadoJogo.dia) + ")
"
			for ev in EstadoJogo.cv_eventos:
				var estado_ev := " participou" if bool(ev["participado"]) else (" ACONTECENDO AGORA" if EstadoJogo.evento_ativo(ev) else " programado")
				linhas += "
" + estado_ev + "
" + str(ev["nome"]) + "
" + str(EstadoJogo.NOMES_LOCAIS.get(str(ev["local"]), ev["local"])) + " • %02d:00–%02d:00
" % [int(ev["inicio"]), int(ev["fim"]) % 24] + str(ev["descricao"]) + "
"
			celular_texto.text = linhas + "
◆ verde no minimapa = evento acontecendo."
		"mochila":
			var texto_mochila := " MOCHILA\n\n" + EstadoJogo.texto_mochila()
			texto_mochila += "\n\n" + EstadoJogo.texto_promocao("") + "\n\n⭐ FIDELIDADE NAS LOJAS\n" + EstadoJogo.texto_fidelidades()
			if not EstadoJogo.encomendas.is_empty():
				texto_mochila += "\n\n ENCOMENDAS A CAMINHO"
				for enc in EstadoJogo.encomendas:
					var item_enc := EstadoJogo.buscar_item(str(enc.get("item_id", "")))
					texto_mochila += "\n• " + str(item_enc.get("nome", "?")) + " — chega no dia " + str(int(enc.get("dia_entrega", 0)))
			if EstadoJogo.plano_academia_ate >= EstadoJogo.dia:
				texto_mochila += "\n\n Plano da academia ativo até o dia " + str(EstadoJogo.plano_academia_ate) + "."
			celular_texto.text = texto_mochila
			var ids_mochila := EstadoJogo.mochila.keys()
			ids_mochila.sort()
			for item_id_cel in ids_mochila:
				var item_cel := EstadoJogo.buscar_item(str(item_id_cel))
				var id_cel := str(item_id_cel)
				if str(item_cel.get("tipo", "")) == "mochila":
					botao_celular(" Usar " + str(item_cel["nome"]) + " ×" + str(int(EstadoJogo.mochila[id_cel])) + " (energia +" + str(int(item_cel.get("energia", 0))) + ")", func() -> void:
						aviso.text = EstadoJogo.usar_item_mochila(id_cel)
						mostrar_aba_celular("mochila")
						atualizar_hud())
				elif str(item_cel.get("tipo", "")) == "presente":
					botao_celular(" " + str(item_cel["nome"]) + " ×" + str(int(EstadoJogo.mochila[id_cel])) + " — entregue conversando com a Luna/pedestre", func() -> void:
						aviso.text = "Fale com a Luna ou com um pedestre e escolha entregar o presente.")
		"vida":
			var extrato_linhas := ""
			var ultimas: Array = EstadoJogo.extrato.slice(maxi(0, EstadoJogo.extrato.size() - 8))
			for i in range(ultimas.size() - 1, -1, -1):
				var lanc: Dictionary = ultimas[i]
				extrato_linhas += "\nDia " + str(int(lanc["dia"])) + " • " + str(lanc["descricao"]) + ": " + ("+$" if int(lanc["valor"]) >= 0 else "-$") + str(abs(int(lanc["valor"])))
			if extrato_linhas == "":
				extrato_linhas = "\nNenhum lançamento ainda."
			celular_texto.text = EstadoJogo.texto_vida_completa() + "\n\n" + EstadoJogo.texto_progressao() + "\n\n" + EstadoJogo.texto_emprego() + "\n\n" + EstadoJogo.texto_moradia() + "\n\n Fichas do cassino: " + str(EstadoJogo.fichas) + "\n\n EXTRATO RECENTE" + extrato_linhas
			var ev_vida_cel := EstadoJogo.evento_vida_disponivel()
			if not ev_vida_cel.is_empty():
				botao_celular(" DECIDIR: " + str(ev_vida_cel["titulo"]), func() -> void:
					celular_painel.visible = false
					abrir_evento_vida())
			for acao_cel in [[" Tomar banho (higiene cheia)", "banho"], [" Comer fora — $120 (fome cheia)", "comer_fora"], [" Descansar 1h30 (conforto+)", "descansar"], [" Curtir a noite — $80 (diversão cheia)", "curtir_noite"], [" Boa ação pública — $100 (reputação +6)", "ajudar"]]:
				var id_acao_cel := str(acao_cel[1])
				botao_celular(str(acao_cel[0]), func() -> void:
					aviso.text = EstadoJogo.acao_vida(id_acao_cel)
					mostrar_aba_celular("vida")
					atualizar_hud())
			botao_celular(" Entrar em casa (moradia caminhável)", func() -> void:
				EstadoJogo.local_atual = "casa"
				EstadoJogo.retorno_local = "hotel"
				EstadoJogo.salvar()
				get_tree().change_scene_to_file("res://scenes/interior3d.tscn"))
			for acao_casa_cel in [[" Dar festa em casa — $400", "festa_casa"], [" Limpar a casa", "limpar"], [" Contratar faxina — $120", "faxina"], [" Cozinhar em casa — $40", "cozinhar"], [" Receber visita", "visita"]]:
				var id_casa_cel := str(acao_casa_cel[1])
				botao_celular(str(acao_casa_cel[0]), func() -> void:
					aviso.text = EstadoJogo.acao_casa(id_casa_cel)
					mostrar_aba_celular("vida")
					atualizar_hud())
			for movel_id_cel in EstadoJogo.MOVEIS_CASA:
				if not bool(EstadoJogo.moveis_casa.get(movel_id_cel, false)):
					var id_movel_cel := str(movel_id_cel)
					botao_celular(" Comprar " + str(EstadoJogo.MOVEIS_CASA[movel_id_cel]["nome"]) + " — $" + str(EstadoJogo.preco_com_desconto(int(EstadoJogo.MOVEIS_CASA[movel_id_cel]["preco"]))), func() -> void:
						aviso.text = EstadoJogo.comprar_movel(id_movel_cel)
						mostrar_aba_celular("vida")
						atualizar_hud())
			for acao_saude_cel in [[" Check-up de saúde — $250", "checkup"], [" Terapia p/ vício em jogo — $300", "terapia_vicio"], [" Kit anti-ressaca — $60", "remedio_ressaca"]]:
				var id_saude_cel := str(acao_saude_cel[1])
				botao_celular(str(acao_saude_cel[0]), func() -> void:
					aviso.text = EstadoJogo.acao_saude(id_saude_cel)
					mostrar_aba_celular("vida")
					atualizar_hud())
			botao_celular(" Agenda da semana: " + EstadoJogo.agenda_foco + " (trocar)", func() -> void:
				var idx_agenda := EstadoJogo.AGENDAS.find(EstadoJogo.agenda_foco)
				aviso.text = EstadoJogo.definir_agenda(str(EstadoJogo.AGENDAS[(idx_agenda + 1) % EstadoJogo.AGENDAS.size()]))
				mostrar_aba_celular("vida")
				atualizar_hud())
			for meta_id_cel in EstadoJogo.METAS_VIDA:
				var id_meta_cel := str(meta_id_cel)
				botao_celular(" Meta: " + str(EstadoJogo.METAS_VIDA[meta_id_cel]["nome"]), func() -> void:
					aviso.text = EstadoJogo.definir_meta(id_meta_cel)
					mostrar_aba_celular("vida")
					atualizar_hud())
			botao_celular(" Comer lanche da mochila (" + str(EstadoJogo.comida_mochila) + ") — energia +30", func() -> void:
				aviso.text = EstadoJogo.comer_da_mochila()
				mostrar_aba_celular("vida")
				atualizar_hud())
			if EstadoJogo.moradia != "hotel":
				botao_celular(" Ir para casa dormir (acorda 08:00)", func() -> void:
					aviso.text = EstadoJogo.dormir_em_casa()
					celular_painel.visible = false
					atualizar_hud())
			else:
				botao_celular(" Alugar apartamento — $" + str(EstadoJogo.PRECO_APARTAMENTO), func() -> void:
					aviso.text = EstadoJogo.alugar_apartamento()
					mostrar_aba_celular("vida")
					atualizar_hud())
			if EstadoJogo.moradia != "cobertura":
				botao_celular(" Comprar Cobertura Neon — $" + str(EstadoJogo.PRECO_COBERTURA), func() -> void:
					aviso.text = EstadoJogo.comprar_cobertura()
					mostrar_aba_celular("vida")
					atualizar_hud())
		"carro":
			mostrar_aba_carro()
		"banco":
			celular_texto.text = " BANCO NEON\n\nDinheiro na mão: $" + str(EstadoJogo.dinheiro) + "\nSaldo no banco: $" + str(EstadoJogo.banco) + "\nDívida: $" + str(EstadoJogo.divida) + "\n\nGuardado no banco fica protegido de desmaio e rende 1% toda semana, no dia das contas (dia " + str(EstadoJogo.proxima_cobranca()) + ").\nContas da semana: $" + str(EstadoJogo.valor_contas_semanais()) + " (moradia + celular" + (" + carro" if not EstadoJogo.carros.is_empty() else "") + ")."
			for valor_dep in [100, 500]:
				var v_dep: int = valor_dep
				botao_celular("⬇ Depositar $" + str(v_dep), func() -> void:
					aviso.text = EstadoJogo.depositar(v_dep)
					mostrar_aba_celular("banco")
					atualizar_hud())
			botao_celular("⬇ Depositar tudo ($" + str(EstadoJogo.dinheiro) + ")", func() -> void:
				aviso.text = EstadoJogo.depositar(EstadoJogo.dinheiro)
				mostrar_aba_celular("banco")
				atualizar_hud())
			for valor_saq in [100, 500]:
				var v_saq: int = valor_saq
				botao_celular("⬆ Sacar $" + str(v_saq), func() -> void:
					aviso.text = EstadoJogo.sacar(v_saq)
					mostrar_aba_celular("banco")
					atualizar_hud())
			celular_texto.text += "\n Agiota (Seu Nilo, Downtown): dívida $" + str(EstadoJogo.divida_agiota) + " — empréstimo rápido, juros brutais (40% + 5%/dia)."
			botao_celular(" Pegar $1.000 com o agiota (deve $1.400)", func() -> void:
				aviso.text = EstadoJogo.emprestimo_agiota(1000)
				mostrar_aba_celular("banco")
				atualizar_hud())
			if EstadoJogo.divida_agiota > 0:
				botao_celular(" Pagar o agiota ($" + str(EstadoJogo.divida_agiota) + ")", func() -> void:
					aviso.text = EstadoJogo.pagar_agiota()
					mostrar_aba_celular("banco")
					atualizar_hud())
			if EstadoJogo.divida > 0:
				botao_celular(" Pagar dívida ($" + str(EstadoJogo.divida) + ")", func() -> void:
					aviso.text = EstadoJogo.pagar_divida()
					mostrar_aba_celular("banco")
					atualizar_hud())
		_:
			var contato_luna := "—"
			if EstadoJogo.hist_etapa >= 7:
				contato_luna = "Luna " + EstadoJogo.coracoes() + "
\"Me chama pra próxima. \""
			elif EstadoJogo.hist_etapa >= 1:
				contato_luna = "Luna (conheceu na avenida)"
			var contato_dante := "
Dante — rival declarado" if EstadoJogo.hist_etapa >= 6 else ""
			var recentes: Array = EstadoJogo.escolhas.slice(maxi(0, EstadoJogo.escolhas.size() - 4))
			var eventos_hoje := ""
			for ev in EstadoJogo.cv_eventos:
				eventos_hoje += "
• %02d:00 " % int(ev["inicio"]) + str(ev["nome"]) + (" " if EstadoJogo.evento_ativo(ev) else "")
			celular_texto.text = EstadoJogo.texto_hora() + " (" + EstadoJogo.periodo_do_dia() + ")
" + EstadoJogo.texto_objetivo_historia() + "

$ " + str(EstadoJogo.dinheiro) + "   " + str(EstadoJogo.estilo) + "   " + str(EstadoJogo.reputacao) + "   " + str(EstadoJogo.energia) + "
Afinidade Luna: " + EstadoJogo.coracoes() + " (" + str(EstadoJogo.afinidade) + "/10)

CONTATOS
" + contato_luna + contato_dante + "

EVENTOS DE HOJE" + eventos_hoje + "

MISSÃO
" + EstadoJogo.texto_objetivo_missao() + "

ESCOLHAS RECENTES
" + ("
".join(recentes) if not recentes.is_empty() else "Nenhuma ainda.")
			botao_celular(" Salvar progresso agora", func() -> void:
				EstadoJogo.salvar()
				aviso.text = " Progresso salvo no celular.")


func abrir_mensagem(indice: int) -> void:
	if indice < 0 or indice >= EstadoJogo.cv_mensagens.size():
		return
	limpar_celular()
	var msg: Dictionary = EstadoJogo.cv_mensagens[indice]
	msg["lida"] = true
	EstadoJogo.salvar()
	atualizar_hud()
	var texto_msg := " " + str(msg["remetente"]).to_upper() + " • Dia " + str(msg["dia"]) + " às " + str(msg["hora"]) + "

" + str(msg["texto"])
	if bool(msg.get("respondida", false)):
		texto_msg += "

" + str(msg.get("resposta", ""))
	celular_texto.text = texto_msg
	if not bool(msg.get("respondida", false)):
		for opcao in msg.get("opcoes", []):
			var efeito := str(opcao[1])
			botao_celular("↩ " + str(opcao[0]), func() -> void:
				var retorno := EstadoJogo.responder_mensagem(indice, efeito)
				aviso.text = retorno
				abrir_mensagem(indice)
				atualizar_hud())
	botao_celular("⬅ Voltar às mensagens", func() -> void: mostrar_aba_celular("mensagens"))


func falar_com_luna() -> void:
	dialogo_alvo = luna
	verificar_historia()
	match EstadoJogo.hist_etapa:
		0:
			dialogo_conhecer_luna()
		1:
			mostrar_dialogo("LUNA", "Ainda com esse visual, bonitão? A Loja de Roupas fica no fim da avenida, segue o marcador rosa. Capricha — eu reparo em tudo. ", [["Já estou indo", "fechar"]])
		2:
			dialogo_mostrar_visual()
		3:
			dialogo_convite_jantar()
		4:
			dialogo_jantar()
		5:
			dialogo_boate()
		6:
			dialogo_fecho_capitulo()
		_:
			dialogo_livre_luna()


func executar_opcao(id: String) -> void:
	if id == "luna_livre":
		dialogo_livre_luna()
		return
	if id.begins_with("v21_") or id.begins_with("v21ev_"):
		executar_opcao_v21(id)
		return
	if id == "presente_luna":
		var presente := EstadoJogo.presente_na_mochila()
		if presente.is_empty():
			mostrar_dialogo("LUNA", "Presente? Cadê? Não me ilude, bonitão.", [["Continuar", "fechar"]])
		else:
			var resultado_presente := EstadoJogo.dar_presente(str(presente["id"]), true)
			atualizar_hud()
			mostrar_dialogo("LUNA", "Pra mim? " + str(presente["nome"]) + "... você sabe mesmo como conquistar uma garota da avenida. \n" + resultado_presente, [["Continuar", "fechar"]])
		return
	if id.begins_with("v20_"):
		executar_opcao_v20(id)
		return
	if id.begins_with("v18_"):
		fechar_dialogo()
		if id == "v18_patinete_alugar":
			alugar_patinete()
		elif id.begins_with("v18_taxi:"):
			chamar_taxi(int(id.split(":")[1]))
		elif id.begins_with("v18_onibus:"):
			pegar_onibus(int(id.split(":")[1]))
		return
	if id.begins_with("v15_") or id.begins_with("v17_"):
		executar_opcao_v15(id)
		return
	if id.begins_with("ped_"):
		executar_opcao_pedestre(id)
		return
	match id:
		"fechar":
			fechar_dialogo()
		"conhecer_charmoso":
			EstadoJogo.mudar_afinidade(2)
			EstadoJogo.registrar_escolha("Conheceu a Luna com charme")
			mostrar_dialogo("LUNA", "Hmm. Resposta de quem sabe jogar. Gostei.  Mas charme sem presença não dura nesta cidade, viu?", [["Continuar", "desafio_roupa"]])
		"conhecer_engracado":
			EstadoJogo.mudar_afinidade(1)
			EstadoJogo.registrar_escolha("Fez a Luna rir no primeiro encontro")
			mostrar_dialogo("LUNA", "HA! Tá, você ganhou um sorriso. Isso aqui vale mais que ficha de cassino. ", [["Continuar", "desafio_roupa"]])
		"conhecer_direto":
			EstadoJogo.reputacao += 2
			EstadoJogo.registrar_escolha("Foi direto com a Luna")
			mostrar_dialogo("LUNA", "Direto assim? Reputação +2 pela coragem. Mas aqui, quem só fala alto... some rápido.", [["Continuar", "desafio_roupa"]])
		"desafio_roupa":
			dialogo_desafio_roupa()
		"aceitar_desafio":
			EstadoJogo.hist_etapa = 1
			EstadoJogo.hist_roupas_base = EstadoJogo.roupas.size()
			EstadoJogo.salvar()
			posicionar_personagens()
			fechar_dialogo()
		"mostrou_visual":
			var ganho := 0
			if EstadoJogo.estilo >= 40:
				ganho = 2
			elif EstadoJogo.estilo >= 22:
				ganho = 1
			if ganho > 0:
				EstadoJogo.mudar_afinidade(ganho)
			EstadoJogo.hist_etapa = 3
			EstadoJogo.salvar()
			fechar_dialogo()
		"aceitar_jantar":
			EstadoJogo.hist_etapa = 4
			EstadoJogo.registrar_escolha("Aceitou jantar com a Luna")
			posicionar_personagens()
			fechar_dialogo()
		"recusar_jantar":
			EstadoJogo.mudar_afinidade(-2)
			EstadoJogo.hist_etapa = 5
			EstadoJogo.registrar_escolha("Recusou o jantar com a Luna")
			posicionar_personagens()
			mostrar_dialogo("LUNA", "Sério? ...Tá. Sem ressentimento — quase.  a menos. Me encontra na Boate Eclipse depois, se tiver coragem de compensar.", [["Continuar", "fechar"]])
		"jantar_chef":
			servir_jantar(350, 3, 6, "Menu do chef com a Luna")
		"jantar_massa":
			servir_jantar(160, 2, 2, "Massa da casa com a Luna")
		"jantar_simples":
			servir_jantar(80, 1, 0, "Jantar simples com a Luna")
		"jantar_ambicao":
			EstadoJogo.mudar_afinidade(1)
			EstadoJogo.reputacao += 2
			fim_do_jantar("Ambição com brilho no olho... é o meu tipo favorito de problema. ")
		"jantar_conhecer":
			EstadoJogo.mudar_afinidade(2)
			fim_do_jantar("Resposta certa, bonitão.  Você está aprendendo rápido.")
		"jantar_rir":
			EstadoJogo.mudar_afinidade(1)
			fim_do_jantar("Você é perigoso: bonito, engraçado... e ainda paga o jantar. ")
		"ir_boate":
			EstadoJogo.hist_etapa = 5
			EstadoJogo.salvar()
			posicionar_personagens()
			fechar_dialogo()
		"boate_dante":
			mostrar_dialogo("DANTE", "Luna, querida. Trocou de companhia? E você, novato: terno bonito não compra respeito aqui. O torneio de pôquer do Cassino Neon vai te ensinar isso.", [
				["Responder à altura: \"Então me encontra na mesa.\"", "rival_encarar"],
				["Ignorar com classe e sorrir para a Luna", "rival_ignorar"],
				["Apostar: \"$500 no torneio. Quem perder, some.\"", "rival_apostar"],
			])
		"rival_encarar":
			resolver_rival(5, 1, "Encarou o Dante de frente", "LUNA", "Uuuuh. Ele não esperava essa. Reputação +5 — e eu adorei ver. ")
		"rival_ignorar":
			resolver_rival(2, 2, "Ignorou o Dante com classe", "LUNA", "Ignorar o Dante sorrindo pra mim? Isso foi... elegante. ")
		"rival_apostar":
			EstadoJogo.hist_flags["aposta_dante"] = true
			resolver_rival(3, 1, "Apostou $500 contra o Dante no torneio", "DANTE", "Fechado, novato. $500. Não some antes do torneio, ouviu?")
		"fecho_bonus":
			EstadoJogo.dinheiro += 500
			EstadoJogo.registrar_transacao("Bônus da casa (Cap. 1)", 500)
			EstadoJogo.mudar_afinidade(1)
			EstadoJogo.hist_etapa = 7
			EstadoJogo.registrar_escolha("Concluiu o Capítulo 1 com a Luna")
			posicionar_personagens()
			mostrar_dialogo("LUNA", "Torneio de pôquer no Cassino Neon — o Dante vai estar lá, e eu também. Salvei meu número no seu celular  e você ganhou um bônus de $500 da casa pela noite. Não some, bonitão.   — FIM DO CAPÍTULO 1 —", [["\"Até o torneio, Luna.\"", "fechar"]])
		"conversar_livre":
			mostrar_dialogo("LUNA", "A cidade dorme de dia e conspira à noite. Você está aprendendo o ritmo... e eu estou gostando de assistir.", [["Continuar", "fechar"]])


func dialogo_conhecer_luna() -> void:
	mostrar_dialogo("LUNA", "Ei. Você tem cara de quem acabou de chegar — e de quem não veio pra passar despercebido. Eu sou a Luna. E você, é problema ou solução?", [
		["Charmoso: \"Depende de quem está perguntando...\"", "conhecer_charmoso"],
		["Engraçado: \"Sou o erro mais bem-vestido da avenida.\"", "conhecer_engracado"],
		["Direto: \"Vim pra vencer. Me mostra a cidade.\"", "conhecer_direto"],
	])


func dialogo_desafio_roupa() -> void:
	mostrar_dialogo("LUNA", "Primeiro teste, então: esse terno está... ok. Mas Las Vegas premia quem chega chegando. Compra uma roupa nova na Loja de Roupas e volta pra me mostrar. Se eu aprovar, a noite continua.", [
		["\"Desafio aceito.\"", "aceitar_desafio"],
	])


func dialogo_mostrar_visual() -> void:
	var reacao := ""
	if EstadoJogo.estilo >= 40:
		reacao = "Uau. Agora sim: você entrou no personagem. Esse visual abre porta — e coração. "
	elif EstadoJogo.estilo >= 22:
		reacao = "Melhorou muito! Dá pra ver que você se esforçou. Ponto pra você. "
	else:
		reacao = "É... um começo. Não vou mentir: já vi vitrine com mais coragem. Mas você voltou, e isso conta."
	mostrar_dialogo("LUNA", reacao + "  (" + EstadoJogo.roupa + " • Estilo " + str(EstadoJogo.estilo) + ")", [
		["\"E agora, Luna?\"", "mostrou_visual"],
	])


func dialogo_convite_jantar() -> void:
	mostrar_dialogo("LUNA", "Agora eu estou com fome — e curiosa. Janta comigo no Restaurante Luxo? Você escolhe o prato, eu escolho se a conversa vale a pena.", [
		["Aceitar: \"Te encontro lá.\"", "aceitar_jantar"],
		["Recusar: \"Hoje não dá.\"", "recusar_jantar"],
	])


func dialogo_jantar() -> void:
	mostrar_dialogo("LUNA", "Você veio. Boa. O garçom está esperando — o que vai ser, anfitrião?", [
		["Menu do chef — $350 (impressiona)", "jantar_chef"],
		["Massa da casa — $160 (equilibrado)", "jantar_massa"],
		["Prato simples — $80 (sem gastar muito)", "jantar_simples"],
	])


func servir_jantar(preco: int, afinidade_ganha: int, estilo_ganho: int, registro: String) -> void:
	var nota := ""
	if EstadoJogo.dinheiro >= preco:
		EstadoJogo.dinheiro -= preco
		EstadoJogo.registrar_transacao("Jantar com a Luna", -preco)
	else:
		EstadoJogo.dinheiro = maxi(0, EstadoJogo.dinheiro - preco / 2)
		nota = " (A Luna cobriu metade, rindo: \"Na próxima, você paga tudo.\")"
	EstadoJogo.estilo += estilo_ganho
	EstadoJogo.energia = mini(100, EstadoJogo.energia + 45)
	EstadoJogo.avancar_tempo(1.5)
	EstadoJogo.mudar_afinidade(afinidade_ganha)
	EstadoJogo.registrar_escolha(registro)
	mostrar_dialogo("LUNA", "Comida boa, companhia melhor." + nota + " Me conta: o que você quer de verdade nesta cidade?", [
		["\"Construir uma vida lendária.\"", "jantar_ambicao"],
		["\"Primeiro, te conhecer melhor.\"", "jantar_conhecer"],
		["Fazer ela rir com uma história", "jantar_rir"],
	])


func fim_do_jantar(fala: String) -> void:
	mostrar_dialogo("LUNA", fala + " Agora: Boate Eclipse. Quero ver como você se sai no meio da multidão. Te espero na porta.", [
		["\"Vamos nessa.\"", "ir_boate"],
	])


func dialogo_boate() -> void:
	mostrar_dialogo("LUNA", "Olha só quem chegou... Cuidado: ali vem o Dante. Dono de metade dos sorrisos falsos da cidade — e ele já te notou.", [
		["Continuar", "boate_dante"],
	])


func resolver_rival(reputacao_ganha: int, afinidade_ganha: int, registro: String, quem: String, fala: String) -> void:
	EstadoJogo.reputacao += reputacao_ganha
	EstadoJogo.mudar_afinidade(afinidade_ganha)
	EstadoJogo.registrar_escolha(registro)
	EstadoJogo.hist_etapa = 6
	EstadoJogo.salvar()
	mostrar_dialogo(quem, fala + " A noite foi sua. Fala comigo antes de ir — quero fechar isso direito.", [
		["Continuar", "fechar"],
	])


func dialogo_fecho_capitulo() -> void:
	var aposta := " E não esquece: você tem $500 apostados contra o Dante." if EstadoJogo.hist_flags.get("aposta_dante", false) else ""
	mostrar_dialogo("LUNA", "Resumo da noite: você chegou, se vestiu, jantou, encarou a boate e o Dante. Nada mal para um primeiro capítulo." + aposta, [
		["\"E o próximo capítulo?\"", "fecho_bonus"],
	])


func dialogo_livre_luna() -> void:
	var fala := "O torneio está chegando. Treina esse pôquer, bonitão — quero te ver na mesa final."
	if EstadoJogo.afinidade >= 7:
		fala = "Você virou minha parte favorita da avenida.  Mas não conta pra ninguém — tenho uma reputação a manter."
	var rel_luna := EstadoJogo.relacionamento("luna")
	var opcoes_luna: Array = [["Conversar um pouco", "conversar_livre"]]
	if not EstadoJogo.comprometido(str(rel_luna["status"])):
		opcoes_luna.append([" Flertar com a Luna", "v21_flertar:luna"])
		opcoes_luna.append([" Convidar para um encontro...", "v21_menu_encontro:luna"])
	if EstadoJogo.comprometido(str(rel_luna["status"])):
		opcoes_luna.append([" Noite a dois (intimidade)", "v21_intimidade:luna"])
	opcoes_luna.append_array(opcoes_compromisso("luna"))
	var presente := EstadoJogo.presente_na_mochila()
	if not presente.is_empty():
		opcoes_luna.append([" Entregar presente: " + str(presente["nome"]), "presente_luna"])
	opcoes_luna.append(["\"Até logo, Luna.\"", "fechar"])
	mostrar_dialogo("LUNA", fala + "  (Afinidade " + EstadoJogo.coracoes() + ")", opcoes_luna)


func falar_com_rival() -> void:
	dialogo_alvo = rival
	if EstadoJogo.hist_etapa == 5:
		mostrar_dialogo("DANTE", "A Luna está te esperando na porta da boate, novato. Vai lá — quero ver a cena de perto.", [["Continuar", "fechar"]])
	elif EstadoJogo.hist_flags.get("aposta_dante", false):
		mostrar_dialogo("DANTE", "Torneio de pôquer, $500, você e eu. Treina bem — eu não perco para novato.", [["Continuar", "fechar"]])
	else:
		mostrar_dialogo("DANTE", "Aproveita a cidade enquanto pode, novato. O torneio de pôquer separa lenda de figurante.", [["Continuar", "fechar"]])


# ================= CIDADE VIVA (v14): TRANSITO =================
# Mao de direcao consistente: norte (z-) pela faixa x=+4,4, sul (z+) por
# x=-4,4, leste (x+) por z=cruz+4,2, oeste (x-) por z=cruz-4,2 e a
# rotatoria da praca no sentido anti-horario visto de cima.

func arco_praca(grau_ini: float, grau_fim: float) -> Array:
	var pontos: Array = []
	var passos := 12
	for i in range(passos + 1):
		var phi := deg_to_rad(lerpf(grau_ini, grau_fim, float(i) / float(passos)))
		pontos.append(Vector3(16.0 * cos(phi), 0, PRACA_Z - 16.0 * sin(phi)))
	return pontos


func retorno_norte() -> Array:
	return [Vector3(4.4, 0, -152), Vector3(3.1, 0, -155.1), Vector3(0, 0, -156.4),
		Vector3(-3.1, 0, -155.1), Vector3(-4.4, 0, -152)]


func retorno_sul() -> Array:
	return [Vector3(-4.4, 0, 152), Vector3(-3.1, 0, 155.1), Vector3(0, 0, 156.4),
		Vector3(3.1, 0, 155.1), Vector3(4.4, 0, 152)]


func rota_avenida() -> Array:
	return rota_loop_rua("strip", 4.4)


func rota_transversal(z_cruz: float) -> Array:
	var id := "charleston" if z_cruz <= -150.0 else ("sahara" if z_cruz < 0.0 else ("flamingo" if z_cruz < 120.0 else "tropicana"))
	return rota_loop_rua(id, 4.2)


func rota_avenida_lateral(x_av: float) -> Array:
	return rota_loop_rua("oeste" if x_av < 0 else "leste", 4.4)


func rota_grande_tour() -> Array:
	# Tour organico: Strip -> diagonal Neon -> Tropicana -> volta pela Strip
	var rota: Array = []
	rota.append_array(rota_malha(Vector3(centro_avenida(0.0, 30.0) + 4.4, 0, 30), Vector3(-124, 0, -84)))
	rota.append_array(rota_malha(Vector3(-124, 0, -84), Vector3(122, 0, 186)))
	rota.append_array(rota_malha(Vector3(122, 0, 186), Vector3(centro_avenida(0.0, 30.0) + 4.4, 0, 30)))
	return rota


func comprimento_rota(rota: Array) -> float:
	var total := 0.0
	for i in range(rota.size()):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[(i + 1) % rota.size()]
		total += a.distance_to(b)
	return total


func posicao_na_rota(rota: Array, distancia: float) -> Array:
	# Devolve [posicao, indice do proximo ponto, direcao]
	var restante := fmod(distancia, comprimento_rota(rota))
	for i in range(rota.size()):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[(i + 1) % rota.size()]
		var trecho := a.distance_to(b)
		if restante <= trecho:
			var pos := a.lerp(b, restante / maxf(trecho, 0.001))
			return [pos, (i + 1) % rota.size(), (b - a).normalized()]
		restante -= trecho
	return [rota[0], 1 % rota.size(), Vector3(0, 0, -1)]


func criar_transito() -> void:
	var rotas := {
		"avenida": rota_avenida(),
		"trans_norte": rota_transversal(-88.0),
		"trans_sul": rota_transversal(58.0),
		"tour": rota_grande_tour(),
		"comercial": rota_avenida_lateral(-120.0),
		"aurora": rota_avenida_lateral(120.0),
		"boulder": rota_rodovia_leste(190.0, 130.0, 398.0),
		"us95": rota_rodovia_leste(-190.0, 130.0, 292.0),
		"aeroporto": rota_strip_sul(),
		"diag_neon": rota_loop_rua("diag_neon", 4.0),
		"diag_aurora": rota_loop_rua("diag_aurora", 4.0),
		"summerlin": rota_loop_rua("summerlin_loop", 3.2),
		"henderson": rota_loop_rua("henderson_loop", 3.2),
	}
	# [rota, distancia inicial, cor, tipo, velocidade base m/s]
	var frota := [
		["avenida", 40.0, Color(0.75, 0.08, 0.12), "esportivo", 11.5],
		["avenida", 330.0, Color(0.92, 0.75, 0.08), "taxi", 10.0],
		["avenida", 560.0, Color(0.1, 0.12, 0.16), "limousine", 9.0],
		["avenida", 760.0, Color(0.15, 0.55, 0.35), "suv", 10.5],
		["trans_norte", 30.0, Color(0.85, 0.85, 0.9), "esportivo", 10.0],
		["trans_norte", 210.0, Color(0.32, 0.2, 0.45), "conversivel", 11.0],
		["trans_sul", 90.0, Color(0.95, 0.45, 0.1), "esportivo", 12.0],
		["trans_sul", 260.0, Color(0.2, 0.35, 0.85), "suv", 9.5],
		["tour", 120.0, Color(0.62, 0.18, 0.34), "conversivel", 11.0],
		["tour", 640.0, Color(0.55, 0.58, 0.65), "esportivo", 12.5],
		["comercial", 180.0, Color(0.2, 0.45, 0.55), "suv", 10.0],
		["aurora", 420.0, Color(0.95, 0.6, 0.2), "taxi", 10.5],
		["boulder", 60.0, Color(0.2, 0.5, 0.95), "suv", 13.0],
		["boulder", 340.0, Color(0.9, 0.85, 0.8), "esportivo", 14.0],
		["us95", 120.0, Color(0.4, 0.4, 0.45), "suv", 12.5],
		["aeroporto", 40.0, Color(0.95, 0.75, 0.1), "taxi", 11.0],
		["diag_neon", 90.0, Color(0.55, 0.25, 0.5), "esportivo", 11.0],
		["diag_aurora", 150.0, Color(0.25, 0.5, 0.55), "conversivel", 10.5],
		["summerlin", 60.0, Color(0.85, 0.8, 0.7), "suv", 8.5],
		["henderson", 80.0, Color(0.3, 0.55, 0.4), "esportivo", 9.0],
	]
	for spec in frota:
		criar_carro_transito(rotas[str(spec[0])], float(spec[1]), spec[2], str(spec[3]), float(spec[4]))


func criar_carro_transito(rota: Array, distancia: float, cor: Color, tipo: String, velocidade_base: float) -> void:
	var no := Node3D.new()
	add_child(no)
	var comprimento := 5.2
	var escala := Vector3(2.25 / 2.12, 1.0, 5.2 / 5.04)
	if tipo == "suv":
		comprimento = 5.5
		escala = Vector3(2.5 / 2.12, 1.3, 5.5 / 5.04)
	elif tipo == "limousine":
		comprimento = 7.2
		escala = Vector3(2.35 / 2.12, 1.05, 7.2 / 5.04)
	var modelo_carro := MODELO_CARRO_TRANSITO.instantiate() as Node3D
	modelo_carro.scale = escala
	no.add_child(modelo_carro)
	aplicar_materiais(modelo_carro, {
		"Carroceria": material_pintura(cor),
		"Farol": material(Color(1, 0.9, 0.6), 2.8),
		"Lanterna": material(Color(1, 0.12, 0.18), 1.9),
	})
	if tipo == "conversivel":
		var cabine := modelo_carro.find_child("Cabine", true, false) as Node3D
		if cabine != null:
			cabine.visible = false
	if tipo == "taxi":
		caixa(no, Vector3(0, 1.58, 0), Vector3(0.95, 0.3, 0.42), Color(1, 0.8, 0.1), 1.3)
		var letreiro := Label3D.new()
		letreiro.text = "TAXI"
		letreiro.font_size = 96
		letreiro.pixel_size = 0.0021
		letreiro.modulate = Color(0.1, 0.08, 0.02)
		letreiro.position = Vector3(0, 1.58, 0)
		letreiro.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		no.add_child(letreiro)
	# Feixe de farol falso no asfalto + brilho da lanterna
	caixa_mat(no, Vector3(0, 0.05, -comprimento * 0.5 - 2.2), Vector3(2.8, 0.03, 5.2),
		material_brilho(Color(1, 0.85, 0.55), 0.5, 0.07))
	caixa_mat(no, Vector3(0, 0.62, comprimento * 0.5 + 0.04), Vector3(1.7, 0.2, 0.06),
		material_brilho(Color(1, 0.15, 0.2), 1.3, 0.4))
	# Luz de verdade so nos carros mais proximos (ligada/desligada por distancia)
	var farol := SpotLight3D.new()
	farol.position = Vector3(0, 0.85, -comprimento * 0.5)
	farol.rotation_degrees = Vector3(-9, 0, 0)
	farol.light_color = Color(1, 0.88, 0.62)
	farol.light_energy = 2.4
	farol.spot_range = 30.0
	farol.spot_angle = 34.0
	farol.shadow_enabled = false
	farol.visible = false
	no.add_child(farol)
	var rodas_carro: Array = []
	var rodas_frente_carro: Array = []
	for nome_roda in ["RodaFE", "RodaFD", "RodaTE", "RodaTD"]:
		var roda := modelo_carro.find_child(nome_roda, true, false) as Node3D
		if roda != null:
			rodas_carro.append(roda)
			if nome_roda.begins_with("RodaF"):
				rodas_frente_carro.append(roda)
	var inicio := posicao_na_rota(rota, distancia)
	no.global_position = inicio[0]
	var direcao_ini: Vector3 = inicio[2]
	no.rotation.y = atan2(-direcao_ini.x, -direcao_ini.z)
	transito.append({
		"no": no, "rota": rota, "idx": int(inicio[1]),
		"vel_base": velocidade_base, "vel": velocidade_base * 0.8,
		"rodas": rodas_carro, "rodas_frente": rodas_frente_carro,
		"farol": farol, "comprimento": comprimento,
		"tempo_parado": 0.0, "desvio": 0.0, "desvio_alvo": 0.0,
	})


func obstaculo_a_frente(pos: Vector3, frente: Vector3, ignorar: Node3D) -> Array:
	# Devolve [distancia, tipo, lateral] do obstaculo mais proximo a frente
	var melhor_dist := 999.0
	var melhor_tipo := ""
	var melhor_lateral := 0.0
	var perp := Vector3(-frente.z, 0, frente.x)
	var candidatos: Array = []
	if dirigindo:
		candidatos.append([carro.global_position, 2.3, "carro_jogador"])
	else:
		candidatos.append([jogador.global_position, 0.55, "jogador"])
		candidatos.append([carro.global_position, 2.3, "carro_jogador"])
	for item in transito:
		var outro: Node3D = item["no"]
		if outro != ignorar and bool(item.get("ativo", true)):
			candidatos.append([outro.global_position, 2.3, "transito"])
	for ped in pedestres:
		var no_ped: Node3D = ped["no"]
		if bool(ped.get("ativo", true)):
			candidatos.append([no_ped.global_position, 0.55, "pedestre"])
	for cand in candidatos:
		var rel: Vector3 = cand[0] - pos
		rel.y = 0
		var dist := rel.length()
		if dist > 17.0 or dist < 0.01:
			continue
		var lateral := rel.dot(perp)
		if rel.normalized().dot(frente) > 0.7 and absf(lateral) < 2.35:
			var dist_util := dist - float(cand[1])
			if dist_util < melhor_dist:
				melhor_dist = dist_util
				melhor_tipo = str(cand[2])
				melhor_lateral = lateral
	return [melhor_dist, melhor_tipo, melhor_lateral]


func atualizar_transito(delta: float) -> void:
	buzina_cooldown = maxf(0.0, buzina_cooldown - delta)
	tempo_luzes_transito += delta
	if tempo_luzes_transito > 0.4:
		tempo_luzes_transito = 0.0
		atualizar_farois_transito()
	var limite_carros := limite_por_periodo(16, 11, 6)
	var indice_carro := 0
	for item in transito:
		var no: Node3D = item["no"]
		item["ativo"] = indice_carro < limite_carros or bool(item.get("corrida", false))
		indice_carro += 1
		if not bool(item["ativo"]):
			no.visible = false
			continue
		var rota: Array = item["rota"]
		var idx: int = item["idx"]
		var pos := no.global_position
		var dist_jogador := pos.distance_to(jogador.global_position)
		no.visible = dist_jogador < 200.0
		var frente := -no.global_transform.basis.z
		frente.y = 0
		frente = frente.normalized()
		var perp := Vector3(-frente.z, 0, frente.x)
		var alvo: Vector3 = rota[idx]
		if pos.distance_to(alvo) < 3.8:
			idx = (idx + 1) % rota.size()
			item["idx"] = idx
			alvo = rota[idx]
		var alvo_desviado := alvo + perp * float(item["desvio"])
		var desejado := alvo_desviado - pos
		desejado.y = 0
		var erro := angle_difference(no.rotation.y, atan2(-desejado.x, -desejado.z))
		no.rotation.y += clampf(erro, -1.7 * delta, 1.7 * delta)
		var vel_base: float = item["vel_base"]
		var vel_alvo := vel_base * clampf(1.12 - absf(erro) * 0.85, 0.32, 1.0)
		if bool(item.get("corrida", false)) and corrida_contagem > 0.0:
			vel_alvo = 0.0
		var obstaculo := obstaculo_a_frente(pos, frente, no)
		var dist_obstaculo: float = obstaculo[0]
		var tipo_obstaculo: String = obstaculo[1]
		if dist_obstaculo < 4.6:
			vel_alvo = 0.0
		elif dist_obstaculo < 11.0:
			vel_alvo = minf(vel_alvo, vel_base * (dist_obstaculo - 4.6) / 6.4)
		var vel: float = item["vel"]
		if vel_alvo < 0.05 and vel < 0.45:
			item["tempo_parado"] = float(item["tempo_parado"]) + delta
		else:
			item["tempo_parado"] = 0.0
		# Parado atras do jogador/pedestre por um tempo: desvia devagar
		if float(item["tempo_parado"]) > 2.2 and tipo_obstaculo in ["carro_jogador", "jogador", "pedestre"]:
			var lateral: float = obstaculo[2]
			item["desvio_alvo"] = 3.1 if lateral <= 0.0 else -3.1
			# Avanca em velocidade de manobra para contornar o obstaculo
			if dist_obstaculo > 1.1:
				vel_alvo = maxf(vel_alvo, 2.3)
		elif dist_obstaculo > 9.0 or vel > 3.5:
			item["desvio_alvo"] = 0.0
		item["desvio"] = lerpf(float(item["desvio"]), float(item["desvio_alvo"]), clampf(delta * 0.9, 0.0, 1.0))
		var taxa := 8.0 if vel_alvo < vel else 3.4
		vel = move_toward(vel, vel_alvo, taxa * delta)
		item["vel"] = vel
		no.global_position = pos + frente * vel * delta
		no.global_position.y = 0.0
		for roda in item["rodas"]:
			(roda as Node3D).rotation.x -= vel * delta / 0.37
		for roda_f in item["rodas_frente"]:
			var alvo_direcao := clampf(erro, -0.5, 0.5) * 0.85
			(roda_f as Node3D).rotation.y = lerpf((roda_f as Node3D).rotation.y, alvo_direcao, delta * 7.0)
		verificar_contato_transito(item, vel)


func verificar_contato_transito(item: Dictionary, vel: float) -> void:
	var no: Node3D = item["no"]
	var pos := no.global_position
	# Encostou no carro do jogador: empurra de leve e buzina se foi forte.
	# Caixa orientada: passar ao lado de carro estacionado nao e batida.
	var rel_carro := carro.global_position - pos
	rel_carro.y = 0
	var frente := -no.global_transform.basis.z
	frente.y = 0
	frente = frente.normalized()
	var longitudinal := rel_carro.dot(frente)
	var lateral := rel_carro.dot(Vector3(-frente.z, 0, frente.x))
	if absf(longitudinal) < 3.4 and absf(lateral) < 1.9 and rel_carro.length() > 0.01 and not (dirigindo and absf(vel_frente) > 4.0):
		var empurrao := rel_carro.normalized() * maxf(0.0, 3.15 - rel_carro.length())
		var nova_pos := carro.global_position + empurrao
		if na_rua(nova_pos):
			carro.global_position = nova_pos
			if dirigindo:
				jogador.global_position = carro.global_position
		item["vel"] = 0.0
		if vel > 3.5 and buzina_cooldown <= 0.0:
			buzina_cooldown = 5.0
			aviso.text = " BEEP! O motorista do trânsito buzinou — cuidado com as batidas!"
	# Encostou no jogador a pe: empurra para o lado, sem dano
	if not dirigindo:
		var rel_jog := jogador.global_position - pos
		rel_jog.y = 0
		if rel_jog.length() < 1.65 and rel_jog.length() > 0.01:
			jogador.global_position += rel_jog.normalized() * (1.65 - rel_jog.length())
			item["vel"] = 0.0
			if buzina_cooldown <= 0.0:
				buzina_cooldown = 5.0
				aviso.text = " BEEP! Cuidado ao atravessar — olhe para os dois lados!"


func atualizar_farois_transito() -> void:
	# So os 3 carros mais proximos ganham luz de verdade; o resto usa
	# farol emissivo + feixe falso no asfalto
	var ordenados: Array = transito.duplicate()
	ordenados.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = (a["no"] as Node3D).global_position.distance_to(jogador.global_position)
		var db: float = (b["no"] as Node3D).global_position.distance_to(jogador.global_position)
		return da < db)
	for i in range(ordenados.size()):
		var no: Node3D = ordenados[i]["no"]
		var farol: SpotLight3D = ordenados[i]["farol"]
		farol.visible = i < (1 if na_web else 3) and EstadoJogo.fator_noite() > 0.35 and no.global_position.distance_to(jogador.global_position) < 70.0


# ================= CIDADE VIVA (v14): PEDESTRES =================

func rota_calcada_avenida() -> Array:
	return rota_calcada_rua("strip", 11.2)


func rota_calcada_transversal(z_cruz: float) -> Array:
	var id := "charleston" if z_cruz <= -150.0 else ("sahara" if z_cruz < 0.0 else ("flamingo" if z_cruz < 120.0 else "tropicana"))
	return rota_calcada_rua(id, 10.8)


func rota_calcada_lateral(x_av: float) -> Array:
	return rota_calcada_rua("oeste" if x_av < 0 else "leste", 11.2)


func rota_praca() -> Array:
	var pontos: Array = []
	for i in range(14):
		var ang := float(i) * TAU / 14.0
		pontos.append(Vector3(cos(ang) * 13.8, 0, PRACA_Z + sin(ang) * 13.8))
	return pontos


func criar_animador(modelo_ped: Node3D) -> Dictionary:
	var esqueletos := modelo_ped.find_children("*", "Skeleton3D", true, false)
	if esqueletos.is_empty():
		return {}
	var skel := esqueletos[0] as Skeleton3D
	var globais: Dictionary = {}
	for i in range(skel.get_bone_count()):
		_global_repouso(skel, i, globais)
	var ossos_ped: Dictionary = {}
	for nome_osso in ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head",
			"upperarm_l", "lowerarm_l", "upperarm_r", "lowerarm_r",
			"thigh_l", "calf_l", "foot_l", "thigh_r", "calf_r", "foot_r"]:
		var idx := skel.find_bone(nome_osso)
		if idx >= 0:
			ossos_ped[nome_osso] = {
				"idx": idx,
				"pai": skel.get_bone_parent(idx),
				"global": globais[idx],
				"pai_global": globais.get(skel.get_bone_parent(idx), Transform3D.IDENTITY),
			}
	# Fase individual: pedestres nao respiram nem oscilam todos em sincronia.
	var fase_individual := fposmod(float(modelo_ped.get_instance_id()) * 0.6180339, TAU)
	return {"esqueleto": skel, "ossos": ossos_ped, "amplitude": 0.0, "passo": 0.0, "modelo": modelo_ped, "fase_idle": fase_individual}


func animar_pedestre(anim: Dictionary, delta: float, andando: bool) -> void:
	if anim.is_empty():
		return
	var skel: Skeleton3D = anim["esqueleto"]
	var ossos_ped: Dictionary = anim["ossos"]
	anim["amplitude"] = lerpf(float(anim["amplitude"]), 1.0 if andando else 0.0, clampf(delta * 7.0, 0.0, 1.0))
	var a: float = anim["amplitude"]
	var passo_ped: float = anim["passo"]
	var s := sin(passo_ped)
	var desejados: Dictionary = {}
	# V27.3: ciclos individuais de respiracao e postura em repouso.
	var fase_idle := tempo * 1.45 + float(anim.get("fase_idle", 0.0))
	var respira := sin(fase_idle) * 0.016 * (1.0 - a)
	var oscilacao := sin(fase_idle * 0.47) * 0.025 * (1.0 - a)
	var gesto := sin(fase_idle * 1.35) * 0.035 * (1.0 - a)
	var movimentos := [
		["pelvis", Vector3(0, 0, 1), s * 0.045 * a + oscilacao],
		["spine_01", Vector3(1, 0, 0), -respira],
		["spine_02", Vector3(0, 1, 0), s * 0.085 * a + sin(fase_idle) * 0.01 * (1.0 - a)],
		["spine_03", Vector3(0, 1, 0), s * 0.065 * a],
		["neck_01", Vector3(0, 1, 0), sin(fase_idle * 0.63) * 0.022 * (1.0 - a)],
		["head", Vector3(0, 1, 0), -s * 0.045 * a + sin(fase_idle * 0.55) * 0.03 * (1.0 - a)],
		["thigh_l", Vector3(1, 0, 0), -s * 0.58 * a],
		["calf_l", Vector3(1, 0, 0), maxf(0.0, sin(passo_ped - 0.9)) * 0.8 * a],
		["foot_l", Vector3(1, 0, 0), s * 0.2 * a],
		["thigh_r", Vector3(1, 0, 0), s * 0.58 * a],
		["calf_r", Vector3(1, 0, 0), maxf(0.0, sin(passo_ped + PI - 0.9)) * 0.8 * a],
		["foot_r", Vector3(1, 0, 0), -s * 0.2 * a],
		["upperarm_l", Vector3(1, 0, 0), s * 0.42 * a + gesto * 0.25, Vector3(0, 0, 1), -0.42],
		["lowerarm_l", Vector3(1, 0, 0), (-0.16 - maxf(0.0, -s) * 0.3) * a - 0.12 * (1.0 - a) + respira * 0.5],
		["upperarm_r", Vector3(1, 0, 0), -s * 0.42 * a - gesto * 0.25, Vector3(0, 0, 1), 0.42],
		["lowerarm_r", Vector3(1, 0, 0), (-0.16 - maxf(0.0, s) * 0.3) * a - 0.12 * (1.0 - a)],
	]
	for mov in movimentos:
		var nome: String = mov[0]
		if not ossos_ped.has(nome):
			continue
		var info: Dictionary = ossos_ped[nome]
		var idx: int = info["idx"]
		var repouso_global: Transform3D = info["global"]
		var pai: int = info["pai"]
		var pai_repouso: Transform3D = info["pai_global"]
		var pai_global: Transform3D = desejados.get(pai, pai_repouso)
		var base: Transform3D = pai_global * pai_repouso.affine_inverse() * repouso_global
		var giro := Basis(mov[1], mov[2])
		if mov.size() > 3:
			giro = Basis(mov[3], mov[4]) * giro
		var global_desejado := Transform3D(giro, base.origin - giro * base.origin) * base
		desejados[idx] = global_desejado
		var local := pai_global.affine_inverse() * global_desejado
		skel.set_bone_pose_position(idx, local.origin)
		skel.set_bone_pose_rotation(idx, local.basis.get_rotation_quaternion())
	(anim["modelo"] as Node3D).position.y = absf(cos(passo_ped)) * 0.035 * a + sin(fase_idle) * 0.004 * (1.0 - a)


func aplicar_tinta(raiz: Node, mapa: Dictionary) -> void:
	# Tinge materiais pelo nome completo, preservando a textura original
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var atual := mi.get_surface_override_material(i)
			var original: Material = atual if atual != null else mi.mesh.surface_get_material(i)
			if original != null and mapa.has(original.resource_name):
				var tinta: Color = mapa[original.resource_name]
				if tinta.a < 0.1:
					mi.set_surface_override_material(i, material_brilho(Color(0, 0, 0), 0.0, 0.03))
				else:
					var m := original.duplicate() as BaseMaterial3D
					if m != null:
						if original.resource_name == "Terno":
							m.albedo_color = Color(pow(tinta.r, 1.6) * 1.15, pow(tinta.g, 1.6) * 1.15, pow(tinta.b, 1.6) * 1.15)
						else:
							m.albedo_color = tinta
						mi.set_surface_override_material(i, m)


func criar_pedestres() -> void:
	var rotas := {
		"avenida": [rota_calcada_avenida(), "loop", 0.11],
		"trans_norte": [rota_calcada_transversal(-88.0), "loop", 0.11],
		"trans_sul": [rota_calcada_transversal(58.0), "loop", 0.11],
		"praca": [rota_praca(), "loop", 0.2],
		"leste": [rota_calcada_rua("diag_neon", 9.5), "loop", 0.11],
		"oeste": [rota_calcada_rua("diag_aurora", 9.5), "loop", 0.11],
		"comercial": [rota_calcada_lateral(-120.0), "loop", 0.11],
		"aurora": [rota_calcada_lateral(120.0), "loop", 0.11],
		"fremont": [[Vector3(-9, 0, -238), Vector3(-9, 0, -206), Vector3(9, 0, -206), Vector3(9, 0, -238)], "loop", 0.11],
		"henderson": [[Vector3(224, 0, 232), Vector3(278, 0, 232), Vector3(278, 0, 240), Vector3(224, 0, 240)], "loop", 0.11],
	}
	# [nome, mulher?, rota, distancia inicial, velocidade, cores]
	var elenco := [
		["Rafael", false, "avenida", 30.0, 1.75, {"Terno": Color(0.16, 0.2, 0.45), "Camisa": Color(0.9, 0.92, 0.95), "Gravata": Color(0.7, 0.1, 0.15), "Cabelo": Color(0.12, 0.08, 0.05), "Oculos": Color(0, 0, 0, 0)}],
		["Beatriz", true, "avenida", 210.0, 1.6, {"Human.punkduck_v_neck_top": Color(0.85, 0.25, 0.4), "Human.elvs_jeans_straight_leg": Color(0.25, 0.35, 0.65), "Human.elvs_lady_hippy_hair": Color(0.45, 0.25, 0.12)}],
		["Carlos", false, "avenida", 430.0, 1.9, {"Terno": Color(0.35, 0.3, 0.28), "Camisa": Color(0.55, 0.75, 0.95), "Gravata": Color(0.1, 0.35, 0.3), "Cabelo": Color(0.3, 0.3, 0.32)}],
		["Mariana", true, "trans_norte", 60.0, 1.7, {"Human.punkduck_v_neck_top": Color(0.15, 0.65, 0.7), "Human.elvs_jeans_straight_leg": Color(0.85, 0.85, 0.88), "Human.elvs_lady_hippy_hair": Color(0.15, 0.1, 0.08)}],
		["Diego", false, "trans_norte", 230.0, 1.8, {"Terno": Color(0.5, 0.12, 0.2), "Camisa": Color(0.12, 0.12, 0.14), "Gravata": Color(0.9, 0.75, 0.2), "Cabelo": Color(0.05, 0.05, 0.06), "Oculos": Color(0, 0, 0, 0)}],
		["Fernanda", true, "trans_sul", 40.0, 1.55, {"Human.punkduck_v_neck_top": Color(0.95, 0.8, 0.25), "Human.elvs_jeans_straight_leg": Color(0.2, 0.25, 0.5), "Human.elvs_lady_hippy_hair": Color(0.75, 0.45, 0.2)}],
		["Thiago", false, "trans_sul", 190.0, 1.85, {"Terno": Color(0.12, 0.35, 0.25), "Camisa": Color(0.95, 0.9, 0.8), "Gravata": Color(0.45, 0.2, 0.6), "Cabelo": Color(0.25, 0.15, 0.08)}],
		["Juliana", true, "praca", 12.0, 1.45, {"Human.punkduck_v_neck_top": Color(0.6, 0.35, 0.9), "Human.elvs_jeans_straight_leg": Color(0.3, 0.3, 0.35), "Human.elvs_lady_hippy_hair": Color(0.9, 0.75, 0.45)}],
		["Bruno", false, "praca", 55.0, 1.65, {"Terno": Color(0.75, 0.72, 0.68), "Camisa": Color(0.2, 0.5, 0.85), "Gravata": Color(0.85, 0.3, 0.1), "Cabelo": Color(0.4, 0.25, 0.12), "Oculos": Color(0, 0, 0, 0)}],
		["Camila", true, "leste", 55.0, 1.7, {"Human.punkduck_v_neck_top": Color(0.95, 0.45, 0.15), "Human.elvs_jeans_straight_leg": Color(0.55, 0.65, 0.85), "Human.elvs_lady_hippy_hair": Color(0.35, 0.18, 0.1)}],
		["André", false, "oeste", 80.0, 1.6, {"Terno": Color(0.25, 0.15, 0.4), "Camisa": Color(0.85, 0.6, 0.75), "Gravata": Color(0.15, 0.6, 0.65), "Cabelo": Color(0.6, 0.55, 0.5)}],
		["Paula", true, "comercial", 140.0, 1.65, {"Human.punkduck_v_neck_top": Color(0.25, 0.85, 0.55), "Human.elvs_jeans_straight_leg": Color(0.35, 0.3, 0.6), "Human.elvs_lady_hippy_hair": Color(0.2, 0.12, 0.08)}],
		["Sofia", true, "fremont", 20.0, 1.6, {"Human.punkduck_v_neck_top": Color(0.95, 0.35, 0.6), "Human.elvs_jeans_straight_leg": Color(0.25, 0.3, 0.55), "Human.elvs_lady_hippy_hair": Color(0.85, 0.6, 0.3)}],
		["Enzo", false, "fremont", 55.0, 1.75, {"Terno": Color(0.2, 0.45, 0.5), "Camisa": Color(0.95, 0.92, 0.85), "Gravata": Color(0.85, 0.5, 0.15), "Cabelo": Color(0.1, 0.08, 0.06), "Oculos": Color(0, 0, 0, 0)}],
		["Lara", true, "henderson", 15.0, 1.55, {"Human.punkduck_v_neck_top": Color(0.3, 0.75, 0.9), "Human.elvs_jeans_straight_leg": Color(0.9, 0.88, 0.85), "Human.elvs_lady_hippy_hair": Color(0.4, 0.22, 0.12)}],
		["Marcos", false, "aurora", 260.0, 1.7, {"Terno": Color(0.3, 0.45, 0.3), "Camisa": Color(0.95, 0.9, 0.75), "Gravata": Color(0.75, 0.45, 0.1), "Cabelo": Color(0.15, 0.1, 0.07), "Oculos": Color(0, 0, 0, 0)}],
	]
	for spec in elenco:
		var dados_rota: Array = rotas[str(spec[2])]
		criar_pedestre(str(spec[0]), bool(spec[1]), dados_rota[0], str(dados_rota[1]),
			float(dados_rota[2]), float(spec[3]), float(spec[4]), spec[5], Vector3.ZERO, 0.0)
	# Duplas paradas conversando: porta da boate e praca da fonte
	criar_pedestre("Larissa", true, [], "parado", 0.11, 0.0, 0.0,
		{"Human.punkduck_v_neck_top": Color(0.2, 0.8, 0.45), "Human.elvs_jeans_straight_leg": Color(0.15, 0.15, 0.2), "Human.elvs_lady_hippy_hair": Color(0.55, 0.3, 0.15)},
		Vector3(centro_avenida(0.0, 13.4) - 14.6, 0, 13.4), 0.0)
	criar_pedestre("Felipe", false, [], "parado", 0.11, 0.0, 0.0,
		{"Terno": Color(0.55, 0.35, 0.15), "Camisa": Color(0.9, 0.9, 0.92), "Gravata": Color(0.6, 0.1, 0.35), "Cabelo": Color(0.18, 0.12, 0.08), "Oculos": Color(0, 0, 0, 0)},
		Vector3(centro_avenida(0.0, 15.0) - 14.6, 0, 15.0), PI)
	criar_pedestre("Aline", true, [], "parado", 0.2, 0.0, 0.0,
		{"Human.punkduck_v_neck_top": Color(0.9, 0.3, 0.65), "Human.elvs_jeans_straight_leg": Color(0.75, 0.8, 0.9), "Human.elvs_lady_hippy_hair": Color(0.25, 0.15, 0.1)},
		Vector3(10.4, 0, 128.4), -2.2)
	criar_pedestre("Rodrigo", false, [], "parado", 0.2, 0.0, 0.0,
		{"Terno": Color(0.18, 0.28, 0.3), "Camisa": Color(0.65, 0.85, 0.7), "Gravata": Color(0.8, 0.55, 0.15), "Cabelo": Color(0.08, 0.06, 0.05)},
		Vector3(11.7, 0, 129.5), 0.95)


func criar_pedestre(nome: String, mulher: bool, rota: Array, modo: String, altura: float,
		distancia: float, velocidade: float, cores: Dictionary, pos_parado: Vector3, giro_parado: float) -> void:
	var no := Node3D.new()
	add_child(no)
	var modelo_ped := (MODELO_PEDESTRE_MULHER if mulher else MODELO_PEDESTRE_HOMEM).instantiate() as Node3D
	EstadoJogo.aplicar_detalhe_visual(modelo_ped)
	var escala_altura := 0.96 + fmod(float(pedestres.size()) * 0.37, 1.0) * 0.09
	modelo_ped.scale = Vector3.ONE * escala_altura
	no.add_child(modelo_ped)
	var mapa_cores := cores.duplicate()
	# Variacao leve de tom de pele
	var tons := [Color(1.0, 0.9, 0.8), Color(0.92, 0.78, 0.66), Color(0.8, 0.64, 0.52),
		Color(0.64, 0.48, 0.38), Color(0.48, 0.35, 0.28), Color(0.86, 0.7, 0.58)]
	var tom: Color = tons[pedestres.size() % tons.size()]
	mapa_cores["Human.body"] = tom
	mapa_cores["Human.ears"] = tom
	aplicar_tinta(modelo_ped, mapa_cores)
	var idx := 0
	if modo == "parado":
		no.global_position = pos_parado + Vector3(0, altura, 0)
		no.rotation.y = giro_parado
	else:
		var inicio := posicao_na_rota(rota, distancia)
		no.global_position = (inicio[0] as Vector3) + Vector3(0, altura, 0)
		idx = int(inicio[1])
		var direcao_ini: Vector3 = inicio[2]
		no.rotation.y = atan2(direcao_ini.x, direcao_ini.z)
	pedestres.append({
		"no": no, "nome": nome, "rota": rota, "modo": modo, "idx": idx,
		"altura": altura, "velocidade": velocidade,
		"anim": criar_animador(modelo_ped),
		"fase": float(pedestres.size()) * 1.37,
		"giro_base": giro_parado, "convidado": false, "dica_idx": pedestres.size(),
	})


func atualizar_pedestres(delta: float) -> void:
	var limite_ped := limite_por_periodo(16, 11, 6)
	var andando_idx := 0
	for i in range(pedestres.size()):
		var ped: Dictionary = pedestres[i]
		var no: Node3D = ped["no"]
		if str(ped["modo"]) != "parado":
			ped["ativo"] = andando_idx < limite_ped or i == ped_conversando
			andando_idx += 1
		else:
			ped["ativo"] = true
		if not bool(ped["ativo"]):
			no.visible = false
			continue
		var dist_jogador := no.global_position.distance_to(jogador.global_position)
		no.visible = dist_jogador < 170.0
		var anim: Dictionary = ped["anim"]
		if float(ped.get("susto", 0.0)) > 0.0:
			ped["susto"] = float(ped["susto"]) - delta
			no.global_position.y = float(ped["altura"]) + sin(clampf(float(ped["susto"]), 0.0, 0.55) / 0.55 * PI) * 0.55
			animar_pedestre(anim, delta, false)
			continue
		if i == ped_conversando:
			var para_jogador := jogador.global_position - no.global_position
			no.rotation.y = lerp_angle(no.rotation.y, atan2(para_jogador.x, para_jogador.z), clampf(delta * 6.0, 0.0, 1.0))
			animar_pedestre(anim, delta, false)
			continue
		if str(ped["modo"]) == "parado":
			no.rotation.y = float(ped["giro_base"]) + sin(tempo * 0.45 + float(ped["fase"])) * 0.09
			if dist_jogador < 85.0:
				animar_pedestre(anim, delta, false)
			continue
		var rota: Array = ped["rota"]
		var idx: int = ped["idx"]
		var alvo: Vector3 = rota[idx]
		alvo.y = float(ped["altura"])
		var pos := no.global_position
		if pos.distance_to(alvo) < 0.95:
			idx = (idx + 1) % rota.size()
			ped["idx"] = idx
			alvo = rota[idx]
			alvo.y = float(ped["altura"])
		var direcao := alvo - pos
		direcao.y = 0
		direcao = direcao.normalized()
		var velocidade: float = ped["velocidade"]
		# Desvia do jogador e dos outros pedestres
		var rel_jog := jogador.global_position - pos
		rel_jog.y = 0
		if rel_jog.length() < 1.8 and rel_jog.normalized().dot(direcao) > 0.3:
			var perp := Vector3(-direcao.z, 0, direcao.x)
			direcao = (direcao + perp * (0.9 if rel_jog.dot(perp) <= 0.0 else -0.9)).normalized()
			velocidade *= 0.6
		for outro in pedestres:
			if outro == ped:
				continue
			var rel: Vector3 = (outro["no"] as Node3D).global_position - pos
			rel.y = 0
			if rel.length() < 1.05 and rel.length() > 0.01:
				direcao = (direcao - rel.normalized() * 0.55).normalized()
		no.global_position = pos + direcao * velocidade * delta
		no.global_position.y = float(ped["altura"])
		no.rotation.y = lerp_angle(no.rotation.y, atan2(direcao.x, direcao.z), clampf(delta * 8.0, 0.0, 1.0))
		anim["passo"] = float(anim["passo"]) + delta * velocidade * 5.4
		if dist_jogador < 85.0:
			animar_pedestre(anim, delta, true)


func pedestre_perto() -> int:
	var melhor := -1
	var melhor_dist := 2.7
	for i in range(pedestres.size()):
		if not bool(pedestres[i].get("ativo", true)):
			continue
		var no: Node3D = pedestres[i]["no"]
		var dist := jogador.global_position.distance_to(no.global_position)
		if dist < melhor_dist:
			melhor_dist = dist
			melhor = i
	return melhor


const FRASES_PEDESTRES := [
	"Boa noite! Primeira vez na avenida? O neon aqui não dorme nunca.",
	"Você viu a fonte da praça? À noite ela fica ainda mais bonita.",
	"Cuidado atravessando: o trânsito aqui respeita a faixa, mas não testa a sorte.",
	"Esse terno... alguém está tentando impressionar alguém, hein?",
	"Ouvi dizer que vai ter torneio de pôquer no Cassino Neon. Coisa grande!",
	"A Boate Eclipse lota depois da meia-noite. Chega cedo se quiser mesa VIP.",
	"Trabalho aqui perto. A cidade muda de cara quando o sol se põe.",
	"Se for comprar roupa, a loja da avenida tem umas peças que abrem qualquer porta.",
	"O Dante passou por aqui mais cedo, todo sorrisos. Não confia naquele sorriso.",
	"Hotel Aurora tem o melhor café da manhã da avenida, anota aí.",
	"Já comeu no Restaurante Luxo? O menu do chef vale cada centavo.",
	"Essa avenida de madrugada, com o asfalto molhado refletindo neon... não tem igual.",
	"Você tem cara de quem vai longe nesta cidade. Ou de quem vai perder tudo no cassino. Um dos dois!",
	"Test drive na concessionária é de graça. Só não bate o carro dos outros, hehe.",
	"A Luna? Todo mundo conhece a Luna. Se ela te deu atenção, você fez algo certo.",
]

const DICAS_PEDESTRES := [
	"Dica: estilo alto abre conversa boa. Roupa nova na loja é o caminho mais rápido.",
	"Dica: reputação sobe fazendo vida social na boate e convidando gente legal.",
	"Dica: sem energia você rende mal. Dorme no hotel ou come no restaurante.",
	"Dica: o minimapa mostra o trânsito em azul — bom para não ser pego de surpresa.",
	"Dica: test drive dura 60 segundos e devolve o carro na concessionária. Aproveita!",
	"Dica: no cassino, aposta pequena primeiro. A casa adora quem chega com pressa.",
	"Dica: segue o marcador rosa no mapa, ele sempre aponta o próximo passo da história.",
	"Dica: convidar alguém para a boate rende reputação — e às vezes uma boa história.",
]


func falar_com_pedestre(idx: int) -> void:
	ped_conversando = idx
	registrar_panfleto(idx)
	var ped: Dictionary = pedestres[idx]
	dialogo_alvo = ped["no"]
	var frase: String = FRASES_PEDESTRES[idx % FRASES_PEDESTRES.size()]
	var opcoes_ped: Array = [
		["Pedir uma dica da cidade", "ped_dica_" + str(idx)],
		["Convidar para a Boate Eclipse", "ped_boate_" + str(idx)],
	]
	var presente_ped := EstadoJogo.presente_na_mochila()
	if not presente_ped.is_empty():
		opcoes_ped.append([" Entregar presente: " + str(presente_ped["nome"]), "ped_presente_" + str(idx)])
	opcoes_ped.append(["Tchau", "ped_tchau"])
	mostrar_dialogo(str(ped["nome"]).to_upper(), frase, opcoes_ped)


func executar_opcao_pedestre(id: String) -> void:
	if id == "ped_tchau":
		fechar_dialogo()
		return
	var partes := id.split("_")
	if partes.size() < 3:
		fechar_dialogo()
		return
	var idx := int(partes[2])
	if idx < 0 or idx >= pedestres.size():
		fechar_dialogo()
		return
	var ped: Dictionary = pedestres[idx]
	var nome_maiusculo := str(ped["nome"]).to_upper()
	if partes[1] == "dica":
		var dica_idx: int = ped["dica_idx"]
		ped["dica_idx"] = dica_idx + 1
		mostrar_dialogo(nome_maiusculo, DICAS_PEDESTRES[dica_idx % DICAS_PEDESTRES.size()], [
			["Outra dica", "ped_dica_" + str(idx)],
			["Convidar para a Boate Eclipse", "ped_boate_" + str(idx)],
			["Tchau, valeu!", "ped_tchau"],
		])
	elif partes[1] == "presente":
		var presente := EstadoJogo.presente_na_mochila()
		if presente.is_empty():
			mostrar_dialogo(nome_maiusculo, "Presente? Que presente?", [["Tchau!", "ped_tchau"]])
		else:
			var resultado_presente := EstadoJogo.dar_presente(str(presente["id"]), false)
			atualizar_hud()
			mostrar_dialogo(nome_maiusculo, "Nossa, " + str(presente["nome"]) + " pra mim? Você é dos bons! " + resultado_presente, [["Aproveita!", "ped_tchau"]])
	elif partes[1] == "boate":
		if bool(ped["convidado"]):
			mostrar_dialogo(nome_maiusculo, "Já combinamos! Te vejo na Boate Eclipse. Não some, hein?", [
				["Combinado!", "ped_tchau"],
			])
		else:
			ped["convidado"] = true
			EstadoJogo.reputacao += 1
			EstadoJogo.registrar_escolha("Convidou " + str(ped["nome"]) + " para a Boate Eclipse")
			atualizar_hud()
			mostrar_dialogo(nome_maiusculo, "Boate Eclipse? Aceito! Você tem bom gosto — reputação +1. Te vejo na pista! ", [
				["Até lá!", "ped_tchau"],
			])


# ================= CIDADE VIVA: MECANICA (v15) =================

func limite_por_periodo(noite: int, dia_qtd: int, madrugada: int) -> int:
	match EstadoJogo.periodo_do_dia():
		"noite", "entardecer":
			return noite
		"madrugada":
			return madrugada
		_:
			return dia_qtd


func aplicar_ciclo_dia_noite() -> void:
	if env_ref == null or mat_ceu_ref == null:
		return
	var f := EstadoJogo.fator_noite()  # 0 dia, 1 noite
	var h := EstadoJogo.hora_atual()
	# Ceu: azul de dia -> roxo neon a noite (entardecer alaranjado no meio)
	var topo_dia := Color(0.22, 0.42, 0.72)
	var horizonte_dia := Color(0.62, 0.74, 0.88)
	if h >= 16.5 and h < 20.0:
		var t := (h - 16.5) / 3.5
		topo_dia = topo_dia.lerp(Color(0.24, 0.14, 0.45), t)
		horizonte_dia = horizonte_dia.lerp(Color(0.98, 0.45, 0.22), t)
	elif h >= 5.0 and h < 8.5:
		var t2 := 1.0 - (h - 5.0) / 3.5
		horizonte_dia = horizonte_dia.lerp(Color(0.98, 0.6, 0.35), t2 * 0.7)
	mat_ceu_ref.sky_top_color = topo_dia.lerp(Color(0.008, 0.012, 0.06), f)
	mat_ceu_ref.sky_horizon_color = horizonte_dia.lerp(Color(0.32, 0.15, 0.46), f)
	mat_ceu_ref.ground_bottom_color = Color(0.22, 0.24, 0.3).lerp(Color(0.01, 0.01, 0.04), f)
	mat_ceu_ref.ground_horizon_color = horizonte_dia.darkened(0.25).lerp(Color(0.16, 0.06, 0.3), f)
	mat_ceu_ref.sky_energy_multiplier = lerpf(1.15, 1.15, f)
	env_ref.ambient_light_color = Color(0.88, 0.9, 0.94).lerp(Color(0.58, 0.62, 0.88), f)
	env_ref.ambient_light_energy = lerpf(0.62, 1.15, f) * (1.4 if na_web else 1.0)
	env_ref.fog_light_color = Color(0.66, 0.76, 0.9).lerp(Color(0.17, 0.11, 0.32), f)
	env_ref.fog_density = lerpf(0.0014, 0.0026, f) * (0.55 if na_web else 1.0)
	env_ref.glow_intensity = lerpf(0.12, 0.45, f)
	if sol_lua != null:
		# Sol atravessa o ceu de dia; a noite vira a luz da lua
		var angulo_sol := clampf((h - 6.0) / 12.0, 0.0, 1.0)
		sol_lua.rotation_degrees = Vector3(lerpf(-18.0, -72.0, sin(angulo_sol * PI)) if f < 0.6 else -48.0,
			lerpf(-95.0, 95.0, angulo_sol) if f < 0.6 else -32.0, 0)
		sol_lua.light_color = Color(1.0, 0.94, 0.82).lerp(Color(0.75, 0.82, 1.0), f)
		sol_lua.light_energy = lerpf(1.45, 0.8, f)
	if estrelas_ref != null:
		estrelas_ref.visible = f > 0.3
	if lua_ref != null:
		lua_ref.visible = f > 0.25
	if halo_ref != null:
		halo_ref.visible = f > 0.25
	# Letreiros/janelas/postes/farois: neon so a noite
	for mat_janela in materiais_janela:
		(mat_janela as StandardMaterial3D).emission_energy_multiplier = lerpf(0.03, 0.85, f)
	material(Color(1, 0.88, 0.55), 2.4).emission_energy_multiplier = lerpf(0.05, 2.4, f)
	material_brilho(Color(1, 0.85, 0.55), 0.5, 0.07).emission_energy_multiplier = lerpf(0.0, 0.5, f)
	material_brilho(Color(1, 0.15, 0.2), 1.3, 0.4).emission_energy_multiplier = lerpf(0.25, 1.3, f)
	material(Color(1, 0.9, 0.6), 2.8).emission_energy_multiplier = lerpf(0.35, 2.8, f)
	material(Color(1, 0.12, 0.18), 1.9).emission_energy_multiplier = lerpf(0.4, 1.9, f)


func criar_marcadores_v15() -> void:
	# Pontos de foto (so aparecem com a missao de fotografar ativa)
	for chave in pontos_foto:
		var rotulo := Label3D.new()
		rotulo.text = "FOTO"
		rotulo.font_size = 160
		rotulo.pixel_size = 0.006
		rotulo.position = pontos_foto[chave] + Vector3(0, 2.4, 0)
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.visible = false
		add_child(rotulo)
		rotulos_foto.append(rotulo)
	rotulo_missao_3d = Label3D.new()
	rotulo_missao_3d.font_size = 128
	rotulo_missao_3d.pixel_size = 0.005
	rotulo_missao_3d.modulate = Color(1, 0.85, 0.25)
	rotulo_missao_3d.outline_size = 16
	rotulo_missao_3d.outline_modulate = Color.BLACK
	rotulo_missao_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo_missao_3d.visible = false
	add_child(rotulo_missao_3d)


func atualizar_cidade_viva(delta: float) -> void:
	atualizar_personagens_vida()
	tempo_ciclo += delta
	if tempo_ciclo > 0.25:
		tempo_ciclo = 0.0
		aplicar_ciclo_dia_noite()
		atualizar_hud()
		var distrito_agora := nome_bairro(jogador.global_position)
		if EstadoJogo.registrar_distrito(distrito_agora):
			EstadoJogo.cv_notificacoes.append(" Distrito novo: " + distrito_agora + "! Estilo +1 (" + str(EstadoJogo.distritos_visitados.size()) + "/11 conhecidos)")
	# Notificacoes discretas (mensagem/evento/missao)
	if notificacao_tempo > 0.0:
		notificacao_tempo -= delta
		if notificacao_tempo <= 0.0 and notificacao != null:
			notificacao.text = ""
	if not EstadoJogo.cv_notificacoes.is_empty() and notificacao != null:
		notificacao.text = str(EstadoJogo.cv_notificacoes.pop_front())
		notificacao_tempo = 5.0
		atualizar_hud()
	# Marcadores 3D de missao/foto
	var foto_ativa := not EstadoJogo.cv_missao_ativa.is_empty() and str(EstadoJogo.cv_missao_ativa.get("tipo", "")) in ["foto", "foto_famosa"]
	for rotulo in rotulos_foto:
		(rotulo as Label3D).visible = foto_ativa
	if rotulo_missao_3d != null:
		var pos_mi := pos_missao_atual()
		rotulo_missao_3d.visible = pos_mi != Vector3(9999, 0, 9999) and not foto_ativa
		if rotulo_missao_3d.visible:
			rotulo_missao_3d.position = pos_mi + Vector3(0, 3.0 + 0.25 * sin(tempo * 3.0), 0)
			rotulo_missao_3d.text = ""
	verificar_missao_cidade()


func desmaiar_na_cidade() -> void:
	var mensagem := EstadoJogo.desmaiar()
	dirigindo = false
	jogador.visible = true
	var pos_hotel := porta_pos("hotel")
	jogador.global_position = pos_hotel + Vector3(-3.6, 0.05, 0)
	aplicar_ciclo_dia_noite()
	atualizar_hud()
	aviso.text = mensagem


func pos_evento_atual() -> Vector3:
	for ev in EstadoJogo.eventos_ativos_agora():
		if bool(ev["participado"]):
			continue
		match str(ev["local"]):
			"praca":
				return Vector3(0, 0, PRACA_Z - 14)
			"avenida":
				return Vector3(0, 0, 58)
			"downtown":
				return Vector3(0, 0, -216)
			"lago":
				return Vector3(414, 0, 188)
			"henderson":
				return Vector3(244, 0, 240)
			_:
				return porta_pos(str(ev["local"]))
	return Vector3(9999, 0, 9999)


func pos_missao_atual() -> Vector3:
	if EstadoJogo.cv_missao_ativa.is_empty():
		return Vector3(9999, 0, 9999)
	var tipo := str(EstadoJogo.cv_missao_ativa["tipo"])
	var etapa := int(EstadoJogo.cv_missao_ativa.get("etapa", 0))
	match tipo:
		"entrega":
			return porta_pos("roupas") if etapa == 0 else porta_pos("hotel")
		"entrega_distritos":
			return Vector3(0, 0, -216) if etapa == 0 else Vector3(244, 0, 240)
		"passeio_lago":
			return Vector3(414, 0, 188)
		"taxi":
			return Vector3(0, 0, PRACA_Z - 14) if etapa == 0 else porta_pos("cassino")
		"foto":
			var fotos: Array = EstadoJogo.cv_missao_ativa.get("fotos", [])
			for chave in pontos_foto:
				if not fotos.has(chave):
					return pontos_foto[chave]
			return Vector3(9999, 0, 9999)
	return Vector3(9999, 0, 9999)


func texto_interacao_v15() -> String:
	# Evento acontecendo aqui?
	for ev in EstadoJogo.eventos_ativos_agora():
		if bool(ev["participado"]):
			continue
		var pos_ev := pos_evento_atual()
		if pos_ev != Vector3(9999, 0, 9999) and jogador.global_position.distance_to(pos_ev) < 9.0:
			return " " + str(ev["nome"]) + " — aperte A / INTERAGIR para participar!"
	# Ponto de foto
	if not EstadoJogo.cv_missao_ativa.is_empty() and str(EstadoJogo.cv_missao_ativa["tipo"]) in ["foto", "foto_famosa"]:
		var fotos: Array = EstadoJogo.cv_missao_ativa.get("fotos", [])
		for chave in pontos_foto:
			if not fotos.has(chave) and jogador.global_position.distance_to(pontos_foto[chave]) < 4.5:
				return " Ponto de foto — aperte A / INTERAGIR para fotografar (" + str(fotos.size()) + "/3)"
	# Missao entrega/taxi no ponto certo
	if not EstadoJogo.cv_missao_ativa.is_empty():
		var pos_mi := pos_missao_atual()
		if pos_mi != Vector3(9999, 0, 9999) and jogador.global_position.distance_to(pos_mi) < 6.0:
			return " " + EstadoJogo.texto_objetivo_missao() + " — aperte A / INTERAGIR."
	return ""


func interagir_v15() -> bool:
	# 1) Evento ativo perto
	for ev in EstadoJogo.eventos_ativos_agora():
		if bool(ev["participado"]):
			continue
		var pos_ev := pos_evento_atual()
		if pos_ev == Vector3(9999, 0, 9999) or jogador.global_position.distance_to(pos_ev) >= 9.0:
			continue
		var id_ev := str(ev["id"])
		if id_ev == "corrida":
			mostrar_dialogo(" CORRIDA DE RUA", "Três carros na linha de largada e um circuito pela avenida, transversal e praça. Corra você mesmo (precisa estar de carro) ou aposte $100.", [
				[" CORRER EU MESMO contra os 3 carros", "v17_corrida_correr"],
				["Apostar no carro ROSA — $100", "v15_corrida_rosa"],
				["Apostar no carro AZUL — $100", "v15_corrida_azul"],
				["Só assistir", "fechar"],
			])
		elif id_ev in ["fichas", "liquidacao"]:
			aviso.text = EstadoJogo.participar_evento(id_ev) + " Entre no local para aproveitar!"
		else:
			aviso.text = EstadoJogo.participar_evento(id_ev)
		atualizar_hud()
		return true
	# 2) Foto
	if not EstadoJogo.cv_missao_ativa.is_empty() and str(EstadoJogo.cv_missao_ativa["tipo"]) in ["foto", "foto_famosa"]:
		var fotos: Array = EstadoJogo.cv_missao_ativa.get("fotos", [])
		for chave in pontos_foto:
			if not fotos.has(chave) and jogador.global_position.distance_to(pontos_foto[chave]) < 4.5:
				fotos.append(chave)
				EstadoJogo.cv_missao_ativa["fotos"] = fotos
				EstadoJogo.cv_missao_ativa["progresso"] = fotos.size()
				EstadoJogo.gastar_energia(2.0)
				if fotos.size() >= 3:
					aviso.text = " Última foto! " + EstadoJogo.concluir_missao()
				else:
					aviso.text = " Foto registrada (" + str(fotos.size()) + "/3)! Siga o ◆ amarelo no mapa."
					EstadoJogo.salvar()
				atualizar_hud()
				return true
	# 3) Entrega / taxi (etapas)
	if not EstadoJogo.cv_missao_ativa.is_empty():
		var tipo := str(EstadoJogo.cv_missao_ativa["tipo"])
		var etapa := int(EstadoJogo.cv_missao_ativa.get("etapa", 0))
		var pos_mi := pos_missao_atual()
		if tipo in ["entrega", "taxi", "entrega_distritos"] and pos_mi != Vector3(9999, 0, 9999) and jogador.global_position.distance_to(pos_mi) < 7.0:
			if etapa == 0:
				if tipo == "taxi" and not dirigindo:
					aviso.text = " O passageiro espera você DE CARRO aqui na praça. Busque seu carro!"
					return true
				EstadoJogo.cv_missao_ativa["etapa"] = 1
				EstadoJogo.salvar()
				aviso.text = " Pacote pego! Agora entregue na porta do Hotel Aurora dirigindo." if tipo == "entrega" else (" Pacote pego na Fremont! Entregue junto ao lago de Henderson, pela Boulder Highway." if tipo == "entrega_distritos" else " Passageiro a bordo! Leve até a porta do Cassino Neon.")
				atualizar_hud()
				return true
			if not dirigindo:
				aviso.text = " A entrega precisa ser de carro — entre no seu carro e volte aqui." if tipo != "entrega_distritos" else " Entrega entre distritos é dirigindo — chegue de carro junto ao lago de Henderson."
				return true
			aviso.text = EstadoJogo.concluir_missao()
			atualizar_hud()
			return true
	return false


func verificar_missao_cidade() -> void:
	# Panfleto conclui sozinho ao bater a meta de conversas
	if EstadoJogo.cv_missao_ativa.is_empty():
		return
	if str(EstadoJogo.cv_missao_ativa["tipo"]) == "panfleto" and int(EstadoJogo.cv_missao_ativa.get("progresso", 0)) >= int(EstadoJogo.cv_missao_ativa.get("meta", 4)):
		EstadoJogo.cv_notificacoes.append(EstadoJogo.concluir_missao())
		atualizar_hud()


func registrar_panfleto(idx: int) -> void:
	if EstadoJogo.cv_missao_ativa.is_empty() or str(EstadoJogo.cv_missao_ativa["tipo"]) != "panfleto":
		return
	var ped: Dictionary = pedestres[idx]
	if bool(ped.get("panfletado", false)):
		return
	ped["panfletado"] = true
	EstadoJogo.cv_missao_ativa["progresso"] = int(EstadoJogo.cv_missao_ativa.get("progresso", 0)) + 1
	EstadoJogo.salvar()
	atualizar_hud()


func executar_opcao_v15(id: String) -> void:
	match id:
		"v17_corrida_correr":
			fechar_dialogo()
			iniciar_corrida()
		"v17_posto_abastecer":
			fechar_dialogo()
			aviso.text = EstadoJogo.abastecer_carro(EstadoJogo.carro)
			sem_combustivel_avisado = false
			reserva_avisada = false
			atualizar_hud()
		"v17_guincho":
			fechar_dialogo()
			aviso.text = EstadoJogo.chamar_guincho()
			levar_carro_concessionaria()
			atualizar_hud()
		"v15_corrida_rosa":
			var resultado_rosa := EstadoJogo.participar_evento("corrida", "rosa")
			fechar_dialogo()
			aviso.text = resultado_rosa
		"v15_corrida_azul":
			var resultado_corrida := EstadoJogo.participar_evento("corrida", "azul")
			fechar_dialogo()
			aviso.text = resultado_corrida
		_:
			fechar_dialogo()
	atualizar_hud()


# ================= DIRIGIR DE VERDADE (v17) =================

func criar_posto() -> void:
	# Posto Neon: patio simples na avenida, sem modelo pesado
	caixa_mat(self, pos_posto + Vector3(0, 0.02, 0), Vector3(26, 0.06, 22),
		material_pbr(TEX_ASFALTO, Color(0.55, 0.58, 0.75), 4.0, 4.0, 0.0, 0.9))
	caixa(self, pos_posto + Vector3(0, 5.4, 0), Vector3(19, 0.55, 14), Color(0.1, 0.12, 0.22))
	caixa(self, pos_posto + Vector3(0, 5.05, 0), Vector3(19.4, 0.22, 14.4), Color(1, 0.55, 0.15), 1.8)
	for dx in [-8.0, 8.0]:
		for dz in [-5.5, 5.5]:
			cilindro(self, pos_posto + Vector3(dx, 2.6, dz), 0.22, 5.2, Color(0.35, 0.38, 0.45))
	for dx in [-4.0, 4.0]:
		caixa(self, pos_posto + Vector3(dx, 0.85, 0), Vector3(1.1, 1.7, 0.7), Color(0.85, 0.3, 0.1))
		caixa(self, pos_posto + Vector3(dx, 1.25, -0.38), Vector3(0.8, 0.55, 0.06), Color(0.4, 0.95, 1), 1.6)
		caixa(self, pos_posto + Vector3(dx, 0.45, -0.38), Vector3(0.8, 0.3, 0.06), Color(1, 0.8, 0.2), 1.2)
	cilindro(self, pos_posto + Vector3(-11.5, 3.4, -8), 0.16, 6.8, Color(0.3, 0.32, 0.4))
	var letreiro := Label3D.new()
	letreiro.text = " POSTO NEON"
	letreiro.font_size = 128
	letreiro.pixel_size = 0.018
	letreiro.modulate = Color(1, 0.62, 0.2)
	letreiro.outline_size = 16
	letreiro.outline_modulate = Color.BLACK
	letreiro.position = pos_posto + Vector3(-11.5, 7.6, -8)
	letreiro.rotation_degrees = Vector3(0, -90, 0)
	add_child(letreiro)
	var preco := Label3D.new()
	preco.text = "gasolina $1,20/%  •  recarga $0,70/%"
	preco.font_size = 80
	preco.pixel_size = 0.011
	preco.modulate = Color(0.75, 0.95, 1)
	preco.outline_size = 12
	preco.outline_modulate = Color.BLACK
	preco.position = pos_posto + Vector3(-11.5, 6.2, -8)
	preco.rotation_degrees = Vector3(0, -90, 0)
	add_child(preco)
	var luz_posto := OmniLight3D.new()
	luz_posto.position = pos_posto + Vector3(0, 4.6, 0)
	luz_posto.light_color = Color(1, 0.8, 0.55)
	luz_posto.light_energy = 1.1
	luz_posto.omni_range = 26.0
	luz_posto.shadow_enabled = false
	add_child(luz_posto)


func perto_do_posto() -> bool:
	return jogador.global_position.distance_to(pos_posto) < 9.0


func abrir_menu_posto() -> void:
	if EstadoJogo.carro == "Nenhum":
		aviso.text = " Posto Neon: compre um carro na concessionária para abastecer aqui."
		return
	var det := EstadoJogo.detalhe_carro(EstadoJogo.carro)
	var eletrico := bool(EstadoJogo.desempenho_carro(EstadoJogo.carro)["eletrico"])
	var rotulo := "bateria" if eletrico else "tanque"
	mostrar_dialogo(" POSTO NEON",
		EstadoJogo.carro + " — " + rotulo + " em " + str(int(float(det["combustivel"]))) + "%" +
		"  •  dano " + str(int(float(det["dano"]))) + "%  •  seu dinheiro: $" + str(EstadoJogo.dinheiro) +
		"\nEncher custa até $" + str(int(ceil((100.0 - float(det["combustivel"])) * EstadoJogo.preco_porcento_energia(EstadoJogo.carro)))) + ".",
		[[" Encher o " + rotulo, "v17_posto_abastecer"], ["Agora não", "fechar"]])


func levar_carro_concessionaria() -> void:
	var porta := porta_pos("carros")
	carro.global_position = Vector3(centro_avenida(0.0, porta.z + 6.0) - 7.15, 0, porta.z + 6.0)
	carro.rotation.y = PI
	vel_carro_vec = Vector3.ZERO
	vel_frente = 0.0
	if dirigindo:
		jogador.global_position = carro.global_position


func entrar_no_carro() -> void:
	dirigindo = true
	jogador.visible = false
	jogador.global_position = carro.global_position
	vel_carro_vec = Vector3.ZERO
	vel_frente = 0.0
	reserva_avisada = false
	sem_combustivel_avisado = false
	if EstadoJogo.fator_noite() > 0.35 and not farois_ligados:
		alternar_farois()
	atualizar_painel_dirigir()
	if EstadoJogo.carro != "Nenhum" and not EstadoJogo.teste_ativo:
		var det := EstadoJogo.detalhe_carro(EstadoJogo.carro)
		if float(det["combustivel"]) <= 0.5:
			aviso.text = " Sem combustível! Vá a pé ao Posto Neon ou chame o guincho pelo celular (aba Carro)."
			return
		if float(det["dano"]) >= 70.0:
			aviso.text = " Dano alto (" + str(int(float(det["dano"]))) + "%): o carro está fraco e puxando. Oficina na concessionária/celular!"
			return
	aviso.text = "Você entrou no carro. ▲ acelera, ▼ freia/ré, B freio de mão. Acelera!"


func sair_do_carro() -> void:
	if corrida_ativa:
		cancelar_corrida("Você saiu do carro e abandonou a corrida.")
	dirigindo = false
	jogador.visible = true
	var direita := carro.global_transform.basis.x
	direita.y = 0
	jogador.global_position = carro.global_position + direita.normalized() * 2.4 + Vector3(0, 0.05, 0)
	vel_carro_vec = Vector3.ZERO
	vel_frente = 0.0
	if EstadoJogo.carro != "Nenhum" and not EstadoJogo.teste_ativo:
		EstadoJogo.salvar()
	atualizar_painel_dirigir()
	aviso.text = "Você saiu do carro. Ele fica estacionado aqui."


func alternar_farois() -> void:
	farois_ligados = not farois_ligados
	if farol_jogador != null:
		farol_jogador.visible = farois_ligados
	for feixe in feixes_farol:
		(feixe as Node3D).visible = farois_ligados
	if dirigindo:
		aviso.text = " Faróis " + ("ligados." if farois_ligados else "desligados.")


func atualizar_painel_dirigir() -> void:
	for no_ui in botoes_dirigir:
		(no_ui as Control).visible = dirigindo
	for no_ui in painel_dirigir:
		(no_ui as Control).visible = dirigindo
	if not dirigindo and rotulo_corrida != null:
		rotulo_corrida.visible = false


func na_rua_carro(pos: Vector3) -> bool:
	if not dentro_dos_limites(pos):
		return false
	# Patio do Posto Neon
	if absf(pos.x - pos_posto.x) <= 13.0 and absf(pos.z - pos_posto.z) <= 11.0:
		return true
	if _na_malha(pos, 2.6):
		return true
	var dist_praca := Vector2(pos.x, pos.z - PRACA_Z).length()
	if dist_praca <= 19.5 and dist_praca >= 9.6:
		return true
	return false


func registrar_batida(forca: float, motivo: String) -> void:
	# forca = velocidade do impacto em m/s
	if forca < 3.5 or batida_cooldown > 0.0:
		return
	batida_cooldown = 0.7
	var dano_ganho := clampf((forca - 3.0) * 1.6, 1.0, 26.0)
	if EstadoJogo.carro != "Nenhum" and not EstadoJogo.teste_ativo:
		var total := EstadoJogo.aplicar_dano_carro(EstadoJogo.carro, dano_ganho)
		aviso.text = " Batida " + motivo + "! Dano +" + str(int(dano_ganho)) + "% (total " + str(int(total)) + "%)." + (" Fumaça no capô — oficina já!" if total >= 55.0 else "")
		EstadoJogo.salvar()
	else:
		aviso.text = " Batida " + motivo + "! Cuidado com o carro."


func atualizar_dirigir(delta: float) -> void:
	batida_cooldown = maxf(0.0, batida_cooldown - delta)
	multa_cooldown = maxf(0.0, multa_cooldown - delta)
	var nome_carro := EstadoJogo.carro
	var perf := EstadoJogo.desempenho_carro(nome_carro)
	var det := EstadoJogo.detalhe_carro(nome_carro) if nome_carro != "Nenhum" else {}
	var combustivel := 100.0 if (nome_carro == "Nenhum" or EstadoJogo.teste_ativo) else float(det.get("combustivel", 100.0))
	# --- Entradas: controle (gatilhos/analogico), teclado (setas/WASD), toque
	var acelerador := clampf(maxf(Input.get_action_strength("ui_up"),
		maxf(1.0 if Input.is_key_pressed(KEY_W) else 0.0,
		maxf(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT), 1.0 if toque["cima"] else 0.0))), 0.0, 1.0)
	var freio := clampf(maxf(Input.get_action_strength("ui_down"),
		maxf(1.0 if Input.is_key_pressed(KEY_S) else 0.0,
		maxf(Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT), 1.0 if toque["baixo"] else 0.0))), 0.0, 1.0)
	var direcao_volante := clampf(Input.get_axis("ui_left", "ui_right")
		+ (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
		+ (1.0 if toque["direita"] else 0.0) - (1.0 if toque["esquerda"] else 0.0), -1.0, 1.0)
	var freio_mao: bool = toque["freio_mao"] or Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0, JOY_BUTTON_B)
	var quer_nitro: bool = toque["nitro"] or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_X)
	var segurando_largada := corrida_ativa and corrida_contagem > 0.0
	if segurando_largada:
		acelerador = 0.0
		freio = 0.0
		freio_mao = false
		quer_nitro = false
	# --- Decompoe velocidade no referencial do carro
	var frente := -carro.global_transform.basis.z
	frente.y = 0
	frente = frente.normalized()
	var direita := Vector3(-frente.z, 0, frente.x)
	var vf := vel_carro_vec.dot(frente)
	var vl := vel_carro_vec.dot(direita)
	var vel_max: float = perf["vel_max"]
	var nitro_nivel: int = perf["nitro_nivel"]
	var carga_nitro := 100.0 if nome_carro == "Nenhum" else float(det.get("nitro_carga", 100.0))
	nitro_ativo = quer_nitro and nitro_nivel > 0 and carga_nitro > 1.0 and vf > 2.0 and combustivel > 0.5
	if nitro_ativo:
		vel_max *= 1.10 + 0.05 * float(nitro_nivel)
	# --- Motor, freio e re
	if acelerador > 0.02 and combustivel > 0.5:
		var empurrao: float = perf["aceleracao"] * acelerador * clampf(1.0 - vf / maxf(vel_max, 1.0) * 0.82, 0.12, 1.15)
		if nitro_ativo:
			empurrao += 5.0 + 2.2 * float(nitro_nivel)
		vf += empurrao * delta
	elif freio > 0.02:
		if vf > 0.6:
			vf = maxf(0.0, vf - float(perf["freio"]) * freio * delta)
		elif combustivel > 0.5:
			vf = maxf(-8.5, vf - float(perf["aceleracao"]) * 0.55 * freio * delta)
	# Arrasto e resistencia ao rolamento
	if acelerador <= 0.02:
		vf = move_toward(vf, 0.0, (0.7 + absf(vf) * 0.028) * delta)
	if freio_mao:
		vf = move_toward(vf, 0.0, 13.0 * delta)
	if segurando_largada:
		vf = move_toward(vf, 0.0, 30.0 * delta)
	vf = clampf(vf, -8.5, vel_max * 1.06)
	# --- Direcao: pesa com a velocidade; dano alto puxa para um lado
	var frac := clampf(absf(vf) / maxf(float(perf["vel_max"]), 1.0), 0.0, 1.0)
	var angulo_max := lerpf(0.56, 0.15, frac) * float(perf["curva"])
	angulo_direcao = lerpf(angulo_direcao, direcao_volante * angulo_max, clampf(delta * 9.0, 0.0, 1.0))
	var taxa_giro := vf / 2.8 * tan(angulo_direcao)
	if freio_mao and absf(vf) > 4.0:
		taxa_giro *= 1.65
	var dano_atual: float = perf["dano"]
	if dano_atual >= 55.0 and absf(vf) > 3.0:
		taxa_giro += 0.16 * signf(vf) * (dano_atual - 55.0) / 45.0
	carro.rotation.y -= taxa_giro * delta
	frente = -carro.global_transform.basis.z
	frente.y = 0
	frente = frente.normalized()
	direita = Vector3(-frente.z, 0, frente.x)
	# --- Aderencia lateral (derrapagem com freio de mao)
	var grude := float(perf["aderencia"]) * (2.1 if freio_mao else 7.0)
	vl *= exp(-grude * delta)
	vel_carro_vec = frente * vf + direita * vl
	vel_frente = vf
	# --- Combustivel/bateria e nitro
	if nome_carro != "Nenhum" and not EstadoJogo.teste_ativo:
		if absf(vf) > 0.4 or acelerador > 0.05:
			var gasto: float = perf["consumo"] * (0.25 + acelerador) * delta
			det["combustivel"] = clampf(float(det["combustivel"]) - gasto, 0.0, 100.0)
			det["km"] = float(det.get("km", 0.0)) + absf(vf) * delta / 1000.0
			if float(det["combustivel"]) <= 15.0 and float(det["combustivel"]) > 0.5 and not reserva_avisada:
				reserva_avisada = true
				aviso.text = " Reserva! " + ("Bateria" if bool(perf["eletrico"]) else "Combustível") + " em " + str(int(float(det["combustivel"]))) + "%. Posto Neon fica na avenida (ponto laranja no mapa)."
			if float(det["combustivel"]) <= 0.5 and not sem_combustivel_avisado and absf(vf) < 1.0:
				sem_combustivel_avisado = true
				mostrar_dialogo(" SEM " + ("BATERIA" if bool(perf["eletrico"]) else "COMBUSTÍVEL"),
					"O " + nome_carro + " parou. O Posto Neon fica na avenida, perto da Boate Eclipse. Ou chame o guincho por $150 até a concessionária.",
					[[" Chamar guincho ($150)", "v17_guincho"], ["Sair a pé e resolver", "fechar"]])
		if nitro_ativo:
			det["nitro_carga"] = clampf(carga_nitro - 34.0 * delta / (0.7 + 0.3 * float(nitro_nivel)), 0.0, 100.0)
		elif nitro_nivel > 0:
			det["nitro_carga"] = clampf(carga_nitro + 7.0 * delta, 0.0, 100.0)
		salvar_carro_timer += delta
		if salvar_carro_timer > 6.0:
			salvar_carro_timer = 0.0
			EstadoJogo.salvar()
	# --- Movimento com colisao (predios, fonte, limites)
	var pos := carro.global_position
	var passo := vel_carro_vec * delta
	var destino := pos + passo
	if na_rua_carro(destino):
		carro.global_position = destino
	else:
		var tent_x := pos + Vector3(passo.x, 0, 0)
		var tent_z := pos + Vector3(0, 0, passo.z)
		var moveu := false
		if na_rua_carro(tent_x) and absf(passo.x) > 0.001:
			carro.global_position = tent_x
			registrar_batida(absf(vel_carro_vec.z), "na parede")
			vel_carro_vec.z = 0.0
			moveu = true
		elif na_rua_carro(tent_z) and absf(passo.z) > 0.001:
			carro.global_position = tent_z
			registrar_batida(absf(vel_carro_vec.x), "na parede")
			vel_carro_vec.x = 0.0
			moveu = true
		if not moveu:
			registrar_batida(vel_carro_vec.length(), "de frente")
			vel_carro_vec = Vector3.ZERO
			vel_frente = 0.0
	carro.global_position.y = 0.0
	jogador.global_position = carro.global_position
	colidir_com_cidade(delta)
	# --- Rodas, inclinacao da carroceria, fumaca
	for roda in rodas:
		(roda as Node3D).rotation.x -= vf * delta / 0.37
	for roda_f in rodas_frente:
		(roda_f as Node3D).rotation.y = lerpf((roda_f as Node3D).rotation.y, angulo_direcao, clampf(delta * 10.0, 0.0, 1.0))
	if carro_modelo != null:
		var rolar := clampf(taxa_giro * vf * 0.0038, -0.09, 0.09)
		carro_modelo.rotation.z = lerpf(carro_modelo.rotation.z, rolar, clampf(delta * 6.0, 0.0, 1.0))
		var empinar := clampf(-acelerador * 0.022 + (0.03 if freio > 0.1 and vf > 2.0 else 0.0), -0.035, 0.045)
		carro_modelo.rotation.x = lerpf(carro_modelo.rotation.x, empinar, clampf(delta * 5.0, 0.0, 1.0))
	if fumaca_dano != null:
		fumaca_dano.emitting = dano_atual >= 55.0
		fumaca_dano.amount = int(lerpf(6.0, 26.0, clampf((dano_atual - 50.0) / 50.0, 0.0, 1.0)))
	atualizar_painel_motorista(perf, det)
	if corrida_ativa:
		atualizar_corrida(delta)


func colidir_com_cidade(delta: float) -> void:
	var pos := carro.global_position
	var velocidade := vel_carro_vec.length()
	# Postes
	for pos_poste in postes:
		var rel_poste: Vector3 = pos - pos_poste
		rel_poste.y = 0
		if rel_poste.length() < 1.15 and rel_poste.length() > 0.01:
			registrar_batida(velocidade, "num poste")
			carro.global_position = pos_poste + rel_poste.normalized() * 1.15
			carro.global_position.y = 0.0
			vel_carro_vec = vel_carro_vec.slide(rel_poste.normalized()) * 0.45
			pos = carro.global_position
	# Carros do transito
	for item in transito:
		if not bool(item.get("ativo", true)):
			continue
		var no: Node3D = item["no"]
		var rel := pos - no.global_position
		rel.y = 0
		if rel.length() > 6.5 or rel.length() < 0.01:
			continue
		var frente_t := -no.global_transform.basis.z
		frente_t.y = 0
		frente_t = frente_t.normalized()
		var longitudinal := rel.dot(frente_t)
		var lateral := rel.dot(Vector3(-frente_t.z, 0, frente_t.x))
		var limite_long := float(item["comprimento"]) * 0.5 + 2.45
		if absf(longitudinal) < limite_long and absf(lateral) < 2.05:
			var vel_relativa := (vel_carro_vec - frente_t * float(item["vel"])).length()
			registrar_batida(vel_relativa, "num carro do trânsito")
			if vel_relativa > 9.0 and multa_cooldown <= 0.0 and not EstadoJogo.teste_ativo:
				multa_cooldown = 12.0
				aviso.text = EstadoJogo.cobrar_multa(200, "batida forte no trânsito")
			var empurrao := rel.normalized() * (limite_long - absf(longitudinal) if absf(lateral) < 1.2 else 2.05 - absf(lateral))
			var nova_pos := pos + empurrao * 0.7
			if na_rua_carro(nova_pos):
				carro.global_position = nova_pos
				carro.global_position.y = 0.0
				pos = carro.global_position
			vel_carro_vec *= 0.35
			item["vel"] = 0.0
			jogador.global_position = carro.global_position
	# Pedestres: pulam para o lado (sem atropelamento grafico)
	if velocidade > 2.5:
		for ped in pedestres:
			if not bool(ped.get("ativo", true)) or float(ped.get("susto", 0.0)) > 0.0:
				continue
			var no_ped: Node3D = ped["no"]
			var rel_ped := no_ped.global_position - pos
			rel_ped.y = 0
			if rel_ped.length() < 2.6 and rel_ped.length() > 0.01:
				var lado_pulo := Vector3(-vel_carro_vec.z, 0, vel_carro_vec.x).normalized()
				if rel_ped.dot(lado_pulo) < 0.0:
					lado_pulo = -lado_pulo
				no_ped.global_position += lado_pulo * 2.3
				ped["susto"] = 0.55
				if rel_ped.length() < 1.5 and velocidade > 10.0 and multa_cooldown <= 0.0 and not EstadoJogo.teste_ativo:
					multa_cooldown = 12.0
					aviso.text = EstadoJogo.cobrar_multa(150, "quase atropelou um pedestre")
				elif buzina_cooldown <= 0.0:
					buzina_cooldown = 4.0
					aviso.text = " " + str(ped["nome"]) + " pulou para o lado! Cuidado com os pedestres."


func atualizar_painel_motorista(perf: Dictionary, det: Dictionary) -> void:
	if velocimetro == null:
		return
	var marcha := "D" if vel_frente > 0.4 else ("R" if vel_frente < -0.4 else "N")
	velocimetro.text = str(int(absf(vel_frente) * 6.0)) + " km/h  " + marcha
	var combustivel := 100.0 if (EstadoJogo.carro == "Nenhum" or EstadoJogo.teste_ativo) else float(det.get("combustivel", 100.0))
	barra_combustivel.size.x = 288.0 * clampf(combustivel / 100.0, 0.0, 1.0)
	barra_combustivel.color = Color(1, 0.3, 0.25) if combustivel <= 15.0 else Color(1, 0.75, 0.2)
	var carga := float(det.get("nitro_carga", 100.0)) if int(perf["nitro_nivel"]) > 0 else 0.0
	barra_nitro.size.x = 288.0 * clampf(carga / 100.0, 0.0, 1.0)
	barra_nitro.color = Color(0.4, 0.9, 1) if nitro_ativo else Color(0.35, 0.65, 1)
	barra_dano.size.x = 288.0 * clampf(float(perf["dano"]) / 100.0, 0.0, 1.0)


# ================= CORRIDA DE RUA JOGAVEL (v17) =================

func pos_checkpoint_corrida() -> Vector3:
	if not corrida_ativa or corrida_cp >= rota_corrida.size():
		return Vector3(9999, 0, 9999)
	return rota_corrida[corrida_cp]


func comprimento_circuito() -> float:
	var total := largada_corrida.distance_to(rota_corrida[0])
	for i in range(rota_corrida.size() - 1):
		total += (rota_corrida[i] as Vector3).distance_to(rota_corrida[i + 1])
	return total


func progresso_corrida_jogador() -> float:
	var feito := largada_corrida.distance_to(rota_corrida[0])
	for i in range(mini(corrida_cp, rota_corrida.size() - 1)):
		feito += (rota_corrida[i] as Vector3).distance_to(rota_corrida[i + 1])
	if corrida_cp < rota_corrida.size():
		feito -= carro.global_position.distance_to(rota_corrida[corrida_cp])
	return feito


func iniciar_corrida() -> void:
	if corrida_ativa:
		return
	if not dirigindo:
		aviso.text = " Para correr, entre no seu carro primeiro e volte aqui!"
		return
	if EstadoJogo.teste_ativo:
		aviso.text = " No test drive não vale correr. Compre o carro e volte!"
		return
	corrida_ativa = true
	corrida_contagem = 3.2
	corrida_tempo = 0.0
	corrida_cp = 0
	carro.global_position = largada_corrida
	carro.rotation.y = 0.0
	vel_carro_vec = Vector3.ZERO
	vel_frente = 0.0
	jogador.global_position = carro.global_position
	corrida_oponentes = []
	corrida_backup = []
	var grade := [largada_corrida + Vector3(-4.4, 0, -4), largada_corrida + Vector3(-8.8, 0, 0), largada_corrida + Vector3(-4.4, 0, 4)]
	var velocidades := [14.5, 15.5, 16.5]
	for i in range(3):
		var item: Dictionary = transito[i]
		var no: Node3D = item["no"]
		corrida_backup.append({"rota": item["rota"], "idx": item["idx"], "vel_base": item["vel_base"], "pos": no.global_position})
		item["rota"] = rota_corrida.duplicate()
		item["idx"] = 0
		item["vel_base"] = velocidades[i]
		item["vel"] = 0.0
		item["corrida"] = true
		item["corrida_progresso"] = -float(i) * 4.0
		item["desvio"] = 0.0
		item["desvio_alvo"] = 0.0
		no.global_position = grade[i]
		no.rotation.y = 0.0
		no.visible = true
		corrida_oponentes.append(item)
	if marcador_checkpoint == null:
		marcador_checkpoint = Node3D.new()
		var anel := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 3.4
		torus.outer_radius = 3.85
		torus.rings = 36
		torus.ring_segments = 8
		torus.material = material(Color(0.35, 1, 0.55), 2.0)
		anel.mesh = torus
		anel.position = Vector3(0, 3.6, 0)
		marcador_checkpoint.add_child(anel)
		var rotulo := Label3D.new()
		rotulo.text = ""
		rotulo.font_size = 160
		rotulo.pixel_size = 0.008
		rotulo.position = Vector3(0, 8.2, 0)
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marcador_checkpoint.add_child(rotulo)
		add_child(marcador_checkpoint)
	marcador_checkpoint.visible = true
	marcador_checkpoint.global_position = rota_corrida[0]
	rotulo_corrida.visible = true
	aviso.text = " Corrida de rua! Circuito curvo: Strip → Sahara → praça. Siga os checkpoints verdes."


func restaurar_oponentes_corrida() -> void:
	for i in range(corrida_oponentes.size()):
		var item: Dictionary = corrida_oponentes[i]
		var backup: Dictionary = corrida_backup[i]
		item["rota"] = backup["rota"]
		item["idx"] = backup["idx"]
		item["vel_base"] = backup["vel_base"]
		item["corrida"] = false
		(item["no"] as Node3D).global_position = backup["pos"]
	corrida_oponentes = []
	corrida_backup = []


func cancelar_corrida(motivo: String) -> void:
	if not corrida_ativa:
		return
	corrida_ativa = false
	restaurar_oponentes_corrida()
	if marcador_checkpoint != null:
		marcador_checkpoint.visible = false
	if rotulo_corrida != null:
		rotulo_corrida.visible = false
	aviso.text = " " + motivo


func atualizar_corrida(delta: float) -> void:
	if corrida_contagem > 0.0:
		corrida_contagem -= delta
		rotulo_corrida.text = " " + (str(maxi(1, int(ceil(corrida_contagem)))) if corrida_contagem > 0.2 else "VAI!")
		if corrida_contagem <= 0.0:
			aviso.text = " VAI! Acelera!"
		return
	corrida_tempo += delta
	for item in corrida_oponentes:
		item["corrida_progresso"] = float(item.get("corrida_progresso", 0.0)) + float(item["vel"]) * delta
	var alvo_cp := pos_checkpoint_corrida()
	if alvo_cp != Vector3(9999, 0, 9999) and carro.global_position.distance_to(alvo_cp) < 11.0:
		corrida_cp += 1
		if corrida_cp >= rota_corrida.size():
			var meu_progresso := comprimento_circuito()
			var posicao := 1
			for item in corrida_oponentes:
				if float(item.get("corrida_progresso", 0.0)) >= meu_progresso:
					posicao += 1
			corrida_ativa = false
			restaurar_oponentes_corrida()
			if marcador_checkpoint != null:
				marcador_checkpoint.visible = false
			rotulo_corrida.visible = false
			aviso.text = EstadoJogo.concluir_corrida(posicao, corrida_tempo)
			atualizar_hud()
			return
		marcador_checkpoint.global_position = rota_corrida[corrida_cp]
		aviso.text = " Checkpoint " + str(corrida_cp) + "/" + str(rota_corrida.size()) + "!"
	var meu := progresso_corrida_jogador()
	var posicao_atual := 1
	for item in corrida_oponentes:
		if float(item.get("corrida_progresso", 0.0)) > meu:
			posicao_atual += 1
	rotulo_corrida.text = " " + str(posicao_atual) + "º/4  •  checkpoint " + str(mini(corrida_cp + 1, rota_corrida.size())) + "/" + str(rota_corrida.size()) + "  •  " + str(snappedf(corrida_tempo, 0.1)) + "s"
	if corrida_tempo > 300.0:
		cancelar_corrida("Tempo esgotado — a corrida acabou sem você. Tente de novo no próximo evento.")


# ================= CELULAR: ABA CARRO / GARAGEM (v17) =================

func mostrar_aba_carro() -> void:
	if EstadoJogo.carros.is_empty():
		celular_texto.text = " GARAGEM\n\nVocê ainda não tem carro. Passe na Concessionária Aurora (avenida, lado oeste) e faça um test drive.\n\n O Posto Neon fica na avenida, perto da Boate Eclipse (ponto laranja no mapa)."
		return
	var ativo := EstadoJogo.carro
	var det := EstadoJogo.detalhe_carro(ativo)
	var up: Dictionary = det["upgrades"]
	celular_texto.text = " GARAGEM E OFICINA\n\nCarro ativo: " + ativo + "\n" + EstadoJogo.texto_desempenho(ativo) + \
		"\n Upgrades: motor nv." + str(int(up["motor"])) + " • freio nv." + str(int(up["freio"])) + " • pneus nv." + str(int(up["pneus"])) + " • nitro nv." + str(int(up["nitro"])) + \
		"\n Rodados: " + str(snappedf(float(det.get("km", 0.0)), 0.1)) + " km" + \
		"\n Corridas vencidas: " + str(EstadoJogo.corrida_vitorias) + ("  •  melhor tempo " + str(snappedf(EstadoJogo.corrida_melhor_tempo, 0.1)) + "s" if EstadoJogo.corrida_melhor_tempo > 0.0 else "") + \
		"\n\nSeus carros (" + str(EstadoJogo.carros.size()) + "): toque para usar."
	for nome_carro in EstadoJogo.carros:
		var nome := str(nome_carro)
		var det_c := EstadoJogo.detalhe_carro(nome)
		botao_celular(("▶ " if nome == ativo else " ") + nome + "  •  " + str(int(float(det_c["combustivel"]))) + "%  " + str(int(float(det_c["dano"]))) + "%  •  venda $" + str(EstadoJogo.valor_venda_carro(nome)),
			func() -> void:
				if dirigindo:
					aviso.text = "Pare e saia do carro para trocar de carro."
					return
				if EstadoJogo.usar_carro(nome):
					reconstruir_carro()
					aviso.text = " Carro ativo: " + nome + ". Ele espera onde você estacionou — ou na frente da concessionária se acabou de trocar."
				mostrar_aba_celular("carro")
				atualizar_hud())
	botao_celular(" Abastecer/recarregar " + ativo, func() -> void:
		aviso.text = EstadoJogo.abastecer_carro(ativo)
		mostrar_aba_celular("carro")
		atualizar_hud())
	botao_celular(" Consertar " + ativo + " ($" + str(EstadoJogo.custo_conserto(ativo)) + ")", func() -> void:
		aviso.text = EstadoJogo.consertar_carro(ativo)
		mostrar_aba_celular("carro")
		atualizar_hud())
	for categoria in ["motor", "freio", "pneus", "nitro"]:
		var cat: String = categoria
		var nivel := int(up[cat])
		var custo := EstadoJogo.custo_upgrade(ativo, cat)
		var info_up: Dictionary = EstadoJogo.UPGRADES_CARRO[cat]
		botao_celular(" " + str(info_up["nome"]) + " nv." + str(nivel) + ("/3 — MÁXIMO" if custo < 0 else " → nv." + str(nivel + 1) + " ($" + str(custo) + ")") + "\n" + str(info_up["descricao"]),
			func() -> void:
				aviso.text = EstadoJogo.comprar_upgrade(ativo, cat)
				mostrar_aba_celular("carro")
				atualizar_hud())
	botao_celular(" Pintura nova ($150) — cor aleatória neon", func() -> void:
		var cores_pintura := [["Vermelho", Color(0.85, 0.05, 0.1)], ["Azul neon", Color(0.05, 0.55, 1)], ["Rosa neon", Color(1, 0.15, 0.65)], ["Dourado", Color(0.95, 0.68, 0.1)], ["Verde neon", Color(0.1, 0.9, 0.45)], ["Roxo neon", Color(0.55, 0.2, 0.95)]]
		var escolha: Array = cores_pintura[randi() % cores_pintura.size()]
		aviso.text = EstadoJogo.trocar_cor_carro(ativo, escolha[1], str(escolha[0]))
		reconstruir_carro()
		mostrar_aba_celular("carro")
		atualizar_hud())
	botao_celular(" Vender " + ativo + " por $" + str(EstadoJogo.valor_venda_carro(ativo)), func() -> void:
		if dirigindo:
			aviso.text = "Pare e saia do carro para vender."
			return
		aviso.text = EstadoJogo.vender_carro(ativo)
		reconstruir_carro()
		mostrar_aba_celular("carro")
		atualizar_hud())
	botao_celular(" Guincho até a concessionária ($150)", func() -> void:
		aviso.text = EstadoJogo.chamar_guincho()
		levar_carro_concessionaria()
		celular_painel.visible = false
		atualizar_hud())


func reconstruir_carro() -> void:
	var pos_antiga := carro.global_position
	var giro_antigo := carro.rotation.y
	remove_child(carro)
	carro.queue_free()
	criar_carro()
	carro.global_position = pos_antiga
	carro.rotation.y = giro_antigo
	if farois_ligados:
		farois_ligados = false
		alternar_farois()

# ================= TRANSPORTES DA CIDADE (v18) =================
# Taxi, onibus, bicicleta, e-bike e patinete. Modelos simples e
# reconheciveis feitos com formas limpas e materiais atuais.

func criar_roda_transporte(pai: Node3D, pos: Vector3, raio: float, cor: Color) -> Node3D:
	var roda := Node3D.new()
	roda.position = pos
	pai.add_child(roda)
	var pneu := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = raio * 0.82
	torus.outer_radius = raio
	torus.rings = 24
	torus.ring_segments = 10
	torus.material = material(Color(0.05, 0.05, 0.07), 0.0)
	pneu.mesh = torus
	pneu.rotation_degrees = Vector3(0, 90, 0)
	roda.add_child(pneu)
	for i in range(3):
		var raio_metal := caixa(roda, Vector3.ZERO, Vector3(0.035, raio * 1.72, 0.035), cor, 0.7)
		raio_metal.rotation_degrees = Vector3(float(i) * 60.0, 0, 0)
	esfera(roda, Vector3.ZERO, raio * 0.16, cor, 1.2)
	return roda


func tubo(pai: Node3D, de: Vector3, para: Vector3, raio: float, cor: Color, emissao: float = 0.6) -> MeshInstance3D:
	var meio := (de + para) * 0.5
	var comprimento := de.distance_to(para)
	var inst := cilindro(pai, meio, raio, comprimento, cor, Vector3.ZERO, emissao)
	var direcao := (para - de).normalized()
	var eixo := Vector3.UP.cross(direcao)
	if eixo.length() > 0.001:
		inst.transform.basis = Basis(eixo.normalized(), acos(clampf(Vector3.UP.dot(direcao), -1.0, 1.0)))
		inst.position = meio
	elif direcao.y < 0.0:
		inst.rotation_degrees = Vector3(180, 0, 0)
	return inst


func criar_modelo_bike(pai: Node3D, pos: Vector3, giro: float, eletrica: bool) -> Dictionary:
	var raiz := Node3D.new()
	raiz.position = pos
	raiz.rotation.y = giro
	pai.add_child(raiz)
	var cor_quadro := Color(0.15, 0.85, 1) if eletrica else Color(1, 0.3, 0.55)
	var roda_tras := criar_roda_transporte(raiz, Vector3(0, 0.36, 0.62), 0.36, cor_quadro)
	var roda_frente := criar_roda_transporte(raiz, Vector3(0, 0.36, -0.62), 0.36, cor_quadro)
	# Quadro: triangulos classicos da bicicleta
	tubo(raiz, Vector3(0, 0.36, 0.62), Vector3(0, 0.86, 0.28), 0.035, cor_quadro, 0.9)
	tubo(raiz, Vector3(0, 0.86, 0.28), Vector3(0, 0.92, -0.42), 0.035, cor_quadro, 0.9)
	tubo(raiz, Vector3(0, 0.92, -0.42), Vector3(0, 0.36, -0.62), 0.03, cor_quadro, 0.9)
	tubo(raiz, Vector3(0, 0.86, 0.28), Vector3(0, 0.4, 0.05), 0.035, cor_quadro, 0.9)
	tubo(raiz, Vector3(0, 0.4, 0.05), Vector3(0, 0.92, -0.42), 0.035, cor_quadro, 0.9)
	tubo(raiz, Vector3(0, 0.4, 0.05), Vector3(0, 0.36, 0.62), 0.028, cor_quadro, 0.9)
	# Selim, guidao, pedais
	caixa(raiz, Vector3(0, 0.94, 0.3), Vector3(0.2, 0.07, 0.34), Color(0.08, 0.07, 0.1), 0.2)
	tubo(raiz, Vector3(0, 0.92, -0.42), Vector3(0, 1.06, -0.46), 0.03, Color(0.75, 0.78, 0.85), 0.8)
	tubo(raiz, Vector3(-0.3, 1.07, -0.44), Vector3(0.3, 1.07, -0.44), 0.028, Color(0.75, 0.78, 0.85), 0.8)
	var pedais := Node3D.new()
	pedais.position = Vector3(0, 0.4, 0.05)
	raiz.add_child(pedais)
	caixa(pedais, Vector3(0.17, 0.16, 0), Vector3(0.16, 0.04, 0.24), Color(0.15, 0.15, 0.2), 0.4)
	caixa(pedais, Vector3(-0.17, -0.16, 0), Vector3(0.16, 0.04, 0.24), Color(0.15, 0.15, 0.2), 0.4)
	tubo(pedais, Vector3(0.1, 0, 0), Vector3(0.17, 0.16, 0), 0.022, Color(0.75, 0.78, 0.85), 0.8)
	tubo(pedais, Vector3(-0.1, 0, 0), Vector3(-0.17, -0.16, 0), 0.022, Color(0.75, 0.78, 0.85), 0.8)
	esfera(raiz, Vector3(0, 0.98, -0.58), 0.07, Color(1, 0.95, 0.7), 2.4)
	esfera(raiz, Vector3(0, 0.62, 0.78), 0.055, Color(1, 0.2, 0.25), 2.0)
	if eletrica:
		caixa(raiz, Vector3(0, 0.58, 0.18), Vector3(0.14, 0.3, 0.5), Color(0.1, 0.12, 0.2), 0.5)
		caixa(raiz, Vector3(0, 0.58, 0.18), Vector3(0.16, 0.08, 0.52), Color(0.3, 1, 0.6), 1.8)
		esfera(raiz, Vector3(0, 0.4, 0.05), 0.13, Color(0.3, 1, 0.6), 1.2)
	return {"raiz": raiz, "rodas": [roda_tras, roda_frente], "pedais": pedais}


func criar_modelo_patinete(pai: Node3D, pos: Vector3, giro: float, cor: Color) -> Dictionary:
	var raiz := Node3D.new()
	raiz.position = pos
	raiz.rotation.y = giro
	pai.add_child(raiz)
	var roda_tras := criar_roda_transporte(raiz, Vector3(0, 0.14, 0.42), 0.14, cor)
	var roda_frente := criar_roda_transporte(raiz, Vector3(0, 0.14, -0.42), 0.14, cor)
	caixa(raiz, Vector3(0, 0.2, 0.02), Vector3(0.2, 0.07, 0.95), Color(0.12, 0.13, 0.2), 0.4)
	caixa(raiz, Vector3(0, 0.25, 0.02), Vector3(0.22, 0.03, 0.97), cor, 1.6)
	tubo(raiz, Vector3(0, 0.2, -0.42), Vector3(0, 1.08, -0.34), 0.032, Color(0.75, 0.78, 0.85), 0.8)
	tubo(raiz, Vector3(-0.26, 1.1, -0.33), Vector3(0.26, 1.1, -0.33), 0.026, Color(0.75, 0.78, 0.85), 0.8)
	esfera(raiz, Vector3(0, 1.02, -0.4), 0.055, Color(1, 0.95, 0.7), 2.4)
	esfera(raiz, Vector3(0, 0.3, 0.52), 0.045, Color(1, 0.2, 0.25), 2.0)
	return {"raiz": raiz, "rodas": [roda_tras, roda_frente]}


func criar_modelo_veiculo_grande(cor: Color, taxi: bool) -> Dictionary:
	# Onibus/taxi com formas limpas: carroceria, vidros, rodas, letreiro
	var raiz := Node3D.new()
	add_child(raiz)
	var comprimento := 5.2 if taxi else 10.5
	var altura := 1.55 if taxi else 3.1
	var largura := 2.0 if taxi else 2.6
	caixa(raiz, Vector3(0, 0.45 + altura * 0.5, 0), Vector3(largura, altura, comprimento), cor, 0.55)
	caixa(raiz, Vector3(0, 0.5 + altura * 0.72, 0), Vector3(largura + 0.06, altura * 0.34, comprimento * 0.92), Color(0.12, 0.35, 0.55), 1.1)
	caixa(raiz, Vector3(0, 0.32, 0), Vector3(largura * 0.94, 0.5, comprimento * 0.96), Color(0.08, 0.08, 0.12), 0.3)
	var rodas: Array = []
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var roda := criar_roda_transporte(raiz, Vector3(sx * largura * 0.5, 0.42, sz * comprimento * 0.34), 0.42, Color(0.8, 0.82, 0.9))
			rodas.append(roda)
	esfera(raiz, Vector3(-largura * 0.34, 0.85, -comprimento * 0.51), 0.17, Color(1, 0.95, 0.7), 2.6)
	esfera(raiz, Vector3(largura * 0.34, 0.85, -comprimento * 0.51), 0.17, Color(1, 0.95, 0.7), 2.6)
	esfera(raiz, Vector3(-largura * 0.34, 0.9, comprimento * 0.51), 0.14, Color(1, 0.2, 0.25), 2.2)
	esfera(raiz, Vector3(largura * 0.34, 0.9, comprimento * 0.51), 0.14, Color(1, 0.2, 0.25), 2.2)
	var letreiro := Label3D.new()
	letreiro.text = "TÁXI" if taxi else "ÔNIBUS NEON"
	letreiro.font_size = 128
	letreiro.pixel_size = 0.0045 if taxi else 0.006
	letreiro.modulate = Color(0.1, 0.1, 0.15) if taxi else Color(0.85, 0.97, 1)
	letreiro.outline_size = 10
	letreiro.outline_modulate = Color(1, 0.85, 0.25) if taxi else Color(0, 0, 0, 0.8)
	letreiro.position = Vector3(0, 0.65 + altura, 0)
	letreiro.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	raiz.add_child(letreiro)
	if taxi:
		caixa(raiz, Vector3(0, 0.55 + altura, 0), Vector3(0.9, 0.3, 0.45), Color(1, 0.85, 0.25), 1.9)
	return {"raiz": raiz, "rodas": rodas}


func criar_transportes() -> void:
	# Bike do jogador (se ja comprou), estacionada onde ficou
	if EstadoJogo.bike_tipo != "":
		if float(EstadoJogo.bike_pos[0]) == -96.0 and float(EstadoJogo.bike_pos[1]) == -20.0:
			EstadoJogo.bike_pos = [-133.0, 30.0]
			EstadoJogo.salvar()
		var pos_bike := Vector3(float(EstadoJogo.bike_pos[0]), 0, float(EstadoJogo.bike_pos[1]))
		if not na_rua(pos_bike):
			pos_bike = ponto_na_rua_mais_proxima(pos_bike, 2.5)
			EstadoJogo.bike_pos = [pos_bike.x, pos_bike.z]
			EstadoJogo.salvar()
		var modelo_bike := criar_modelo_bike(self, pos_bike, 0.0, EstadoJogo.bike_tipo == "ebike")
		bike_no = modelo_bike["raiz"]
		bike_rodas = modelo_bike["rodas"]
		bike_pedais = modelo_bike["pedais"]
	# Patinete alugado continua com o jogador
	var modelo_pat := criar_modelo_patinete(self, Vector3(13, 0.12, 106), 0.0, Color(0.2, 0.95, 0.55))
	patinete_no = modelo_pat["raiz"]
	patinete_rodas = modelo_pat["rodas"]
	patinete_no.visible = EstadoJogo.patinete_alugado
	# Onibus da linha circulando entre as paradas
	var modelo_onibus := criar_modelo_veiculo_grande(Color(0.15, 0.55, 0.95), false)
	onibus_no = modelo_onibus["raiz"]
	onibus_rodas = modelo_onibus["rodas"]
	onibus_parada_idx = 0
	onibus_no.global_position = pos_parada_onibus(0) + Vector3(0, 0, 0)
	onibus_espera = 4.0


func pos_parada_onibus(idx: int) -> Vector3:
	var destino: Vector2 = pontos_onibus[idx % pontos_onibus.size()]["destino"]
	return Vector3(destino.x, 0, destino.y)


func acesso_grade(pos: Vector3) -> Array:
	# Ponto da grade antiga + trecho de rodovia para chegar/sair dele (v20)
	if pos.x > 184.0:
		var z_rod := 190.0 if pos.z > -60.0 else -190.0
		return [Vector3(120, 0, z_rod), [Vector3(pos.x, 0, z_rod), pos]]
	if pos.x < -184.0:
		return [Vector3(-120, 0, -88), [Vector3(pos.x, 0, -88), pos]]
	if pos.z > 262.0:
		return [Vector3(0, 0, 190), [Vector3(0, 0, pos.z), pos]]
	if pos.z < -262.0:
		return [Vector3(avenida_mais_proxima(pos.x), 0, -190), [pos]]
	return [pos, []]


func rota_grade(de: Vector3, para: Vector3) -> Array:
	# v25: caminho mais curto pela malha organica (grafo de ruas curvas)
	return rota_malha(de, para)


func avenida_mais_proxima(x: float) -> float:
	var melhor := 0.0
	var menor := absf(x)
	for x_av in AVENIDAS_X:
		if absf(x - float(x_av)) < menor:
			menor = absf(x - float(x_av))
			melhor = float(x_av)
	return melhor


func transversal_mais_proxima(z: float) -> float:
	var melhor := float(CRUZAMENTOS[0])
	var menor := absf(z - melhor)
	for z_cruz in CRUZAMENTOS:
		if absf(z - float(z_cruz)) < menor:
			menor = absf(z - float(z_cruz))
			melhor = float(z_cruz)
	return melhor


func comprimento_rota_grade(de: Vector3, rota: Array) -> float:
	var total := 0.0
	var ultimo := de
	for ponto in rota:
		total += ultimo.distance_to(ponto)
		ultimo = ponto
	return total


func preco_taxi(de: Vector3, para: Vector3) -> int:
	var distancia := comprimento_rota_grade(de, rota_grade(de, para))
	var bruto := 25.0 + distancia * 0.55
	return maxi(30, int(round(bruto * (1.0 - EstadoJogo.desconto_transporte()))))


func preco_onibus() -> int:
	return maxi(5, int(round(12.0 * (1.0 - EstadoJogo.desconto_transporte()))))


func preco_onibus_para(de: Vector3, para: Vector3) -> int:
	# Passagem por distancia entre distritos: curta $12, vale inteiro ate ~$48
	var distancia := comprimento_rota_grade(de, rota_grade(de, para))
	var bruto := clampf(8.0 + distancia * 0.055, 12.0, 48.0)
	return maxi(5, int(round(bruto * (1.0 - EstadoJogo.desconto_transporte()))))


# ----- Interacoes de transporte (prioridade depois da historia) -----

func interacao_transporte() -> bool:
	if modo_transporte != "":
		descer_transporte()
		return true
	if not viagem.is_empty():
		return true
	var pos := jogador.global_position
	# Bike propria estacionada
	if bike_no != null and bike_no.visible and pos.distance_to(bike_no.global_position) < 3.2:
		subir_bike()
		return true
	# Ponto de patinete
	for pos2 in pontos_patinete:
		if pos.distance_to(Vector3(pos2.x, 0, pos2.y)) < 3.6:
			if EstadoJogo.patinete_alugado:
				devolver_patinete()
			else:
				mostrar_dialogo(" PATINETES NEON", "Aluguel: $3 por minuto de jogo, bateria cheia. Ideal para distâncias curtas entre bairros vizinhos. Devolva em qualquer ponto verde.\nSeu dinheiro: $" + str(EstadoJogo.dinheiro),
					[[" Desbloquear patinete", "v18_patinete_alugar"], ["Agora não", "fechar"]])
			return true
	# Ponto de onibus
	for i in range(pontos_onibus.size()):
		var ponto: Dictionary = pontos_onibus[i]
		var pos2: Vector2 = ponto["pos"]
		if pos.distance_to(Vector3(pos2.x, 0, pos2.y)) < 4.2:
			abrir_menu_onibus(i)
			return true
	# Ponto de taxi
	for pos_taxi in pontos_taxi_v20:
		if pos.distance_to(pos_taxi) < 5.0:
			abrir_menu_taxi()
			return true
	return false


func aviso_transporte_proximo() -> String:
	if modo_transporte == "bike":
		return " Pedalando! ▲ acelera, ▼ freia. INTERAGIR desce e estaciona aqui. (gasta energia)"
	if modo_transporte == "ebike":
		return " E-bike! Bateria " + str(int(EstadoJogo.bike_bateria)) + "%. ▲ acelera, ▼ freia. INTERAGIR desce e estaciona."
	if modo_transporte == "patinete":
		return " Patinete alugado ($3/min de jogo) • bateria " + str(int(EstadoJogo.patinete_bateria)) + "%. INTERAGIR desce; devolva num ponto verde."
	if not viagem.is_empty():
		return " Viagem em andamento... aperte P ou o botão PULAR para chegar já (mesmo preço)."
	var pos := jogador.global_position
	if bike_no != null and bike_no.visible and pos.distance_to(bike_no.global_position) < 3.2:
		return "INTERAGIR para pedalar na sua " + ("bicicleta elétrica" if EstadoJogo.bike_tipo == "ebike" else "bicicleta") + "."
	for pos2 in pontos_patinete:
		if pos.distance_to(Vector3(pos2.x, 0, pos2.y)) < 3.6:
			return "INTERAGIR para " + ("devolver o patinete aqui." if EstadoJogo.patinete_alugado else "alugar um patinete elétrico ($3/min).")
	for ponto in pontos_onibus:
		var pos2: Vector2 = ponto["pos"]
		if pos.distance_to(Vector3(pos2.x, 0, pos2.y)) < 4.2:
			return " Ponto " + str(ponto["nome"]) + " — INTERAGIR para ver a linha (passagem $" + str(preco_onibus()) + ")."
	for pos_taxi in pontos_taxi_v20:
		if pos.distance_to(pos_taxi) < 5.0:
			return " Ponto de táxi — INTERAGIR para escolher o destino."
	return ""


# ----- Bicicleta / e-bike / patinete -----

func subir_bike() -> void:
	modo_transporte = EstadoJogo.bike_tipo
	bike_vel = 0.0
	jogador.global_position = bike_no.global_position
	jogador.rotation.y = bike_no.rotation.y
	modelo.rotation.y = PI
	aviso.text = " Você subiu na " + ("e-bike (bateria " + str(int(EstadoJogo.bike_bateria)) + "%)" if modo_transporte == "ebike" else "bicicleta") + ". ▲ pedala, ▼ freia, INTERAGIR desce."


func descer_transporte() -> void:
	if modo_transporte == "bike" or modo_transporte == "ebike":
		EstadoJogo.bike_pos = [bike_no.global_position.x, bike_no.global_position.z]
		EstadoJogo.salvar()
		aviso.text = " Bicicleta estacionada aqui (marcador verde no mapa). Volte quando quiser pedalar de novo."
	elif modo_transporte == "patinete":
		aviso.text = " Você desceu do patinete, mas o aluguel continua ($3/min). Devolva num ponto verde para parar de pagar."
	modo_transporte = ""
	bike_vel = 0.0
	patinete_vel = 0.0
	jogador.global_position += jogador.global_transform.basis.x * 1.1 + Vector3(0, 0.05, 0)
	if esqueleto != null:
		esqueleto.reset_bone_poses()


func devolver_patinete() -> void:
	var minutos := EstadoJogo.patinete_minutos
	EstadoJogo.patinete_alugado = false
	EstadoJogo.patinete_minutos = 0.0
	patinete_no.visible = false
	EstadoJogo.salvar()
	aviso.text = " Patinete devolvido! Foram " + str(int(ceil(minutos))) + " min de aluguel. Obrigado por rodar de patinete."
	atualizar_hud()


func alugar_patinete() -> void:
	if EstadoJogo.dinheiro < 15:
		aviso.text = " Você precisa de pelo menos $15 para desbloquear o patinete."
		return
	EstadoJogo.dinheiro -= 15
	EstadoJogo.registrar_transacao("Patinete: desbloqueio", -15)
	EstadoJogo.patinete_alugado = true
	EstadoJogo.patinete_bateria = 100.0
	EstadoJogo.patinete_minutos = 0.0
	patinete_cobranca = 0.0
	patinete_no.visible = true
	patinete_no.global_position = jogador.global_position
	patinete_no.rotation.y = jogador.rotation.y
	modelo.rotation.y = PI
	modo_transporte = "patinete"
	patinete_vel = 0.0
	EstadoJogo.salvar()
	aviso.text = " Patinete desbloqueado ($15) + $3/min de jogo. ▲ acelera, ▼ freia. Devolva em qualquer ponto verde."
	atualizar_hud()


func atualizar_transporte_leve(delta: float) -> void:
	# Pedalar / patinete: fisica simples pelas ruas, sem dano
	var acelerador := clampf(maxf(Input.get_action_strength("ui_up"),
		maxf(1.0 if Input.is_key_pressed(KEY_W) else 0.0, 1.0 if toque["cima"] else 0.0)), 0.0, 1.0)
	var freio := clampf(maxf(Input.get_action_strength("ui_down"),
		maxf(1.0 if Input.is_key_pressed(KEY_S) else 0.0, 1.0 if toque["baixo"] else 0.0)), 0.0, 1.0)
	var direcao := clampf(Input.get_axis("ui_left", "ui_right")
		+ (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
		+ (1.0 if toque["direita"] else 0.0) - (1.0 if toque["esquerda"] else 0.0), -1.0, 1.0)
	var vel_max := 9.5
	var aceleracao := 3.4
	if modo_transporte == "ebike":
		vel_max = 14.5 if EstadoJogo.bike_bateria > 1.0 else 8.0
		aceleracao = 5.2 if EstadoJogo.bike_bateria > 1.0 else 3.0
	elif modo_transporte == "patinete":
		vel_max = 11.0 if EstadoJogo.patinete_bateria > 1.0 else 4.0
		aceleracao = 4.6 if EstadoJogo.patinete_bateria > 1.0 else 2.0
	var vel_atual := patinete_vel if modo_transporte == "patinete" else bike_vel
	if acelerador > 0.02:
		vel_atual = minf(vel_max, vel_atual + aceleracao * acelerador * delta)
	elif freio > 0.02:
		vel_atual = maxf(0.0, vel_atual - 7.5 * freio * delta)
	else:
		vel_atual = move_toward(vel_atual, 0.0, 1.1 * delta)
	var veiculo: Node3D = patinete_no if modo_transporte == "patinete" else bike_no
	if vel_atual > 0.15:
		veiculo.rotation.y -= direcao * clampf(1.7 - vel_atual * 0.055, 0.75, 1.7) * delta
	var frente := -veiculo.global_transform.basis.z
	frente.y = 0
	frente = frente.normalized()
	var destino := veiculo.global_position + frente * vel_atual * delta
	if na_rua(destino) or Vector2(destino.x, destino.z - PRACA_Z).length() <= 20.5:
		veiculo.global_position = destino
	else:
		vel_atual = move_toward(vel_atual, 0.0, 9.0 * delta)
	veiculo.global_position.y = 0.0
	jogador.global_position = veiculo.global_position + Vector3(0, 0.02, 0)
	jogador.rotation.y = veiculo.rotation.y
	var rodas: Array = patinete_rodas if modo_transporte == "patinete" else bike_rodas
	var raio_roda := 0.14 if modo_transporte == "patinete" else 0.36
	for roda in rodas:
		(roda as Node3D).rotation.x -= vel_atual * delta / raio_roda
	if modo_transporte != "patinete" and bike_pedais != null:
		bike_pedais.rotation.x -= vel_atual * delta * 1.15
	# Custos: energia, bateria e aluguel
	if modo_transporte == "bike" and vel_atual > 0.5:
		EstadoJogo.gastar_energia(delta * 0.55 * (0.4 + acelerador))
	elif modo_transporte == "ebike" and vel_atual > 0.5:
		EstadoJogo.bike_bateria = clampf(EstadoJogo.bike_bateria - delta * 0.85, 0.0, 100.0)
		EstadoJogo.gastar_energia(delta * 0.14)
		if EstadoJogo.bike_bateria <= 1.0:
			aviso.text = " Bateria da e-bike acabou! Ela virou bike comum. Recarregue na Pedal Neon ou no Posto Neon."
	elif modo_transporte == "patinete":
		if vel_atual > 0.5:
			EstadoJogo.patinete_bateria = clampf(EstadoJogo.patinete_bateria - delta * 1.0, 0.0, 100.0)
		EstadoJogo.patinete_minutos += delta * 0.5
		patinete_cobranca += delta * 0.5
		if patinete_cobranca >= 1.0:
			patinete_cobranca -= 1.0
			if EstadoJogo.dinheiro >= 3:
				EstadoJogo.dinheiro -= 3
				EstadoJogo.registrar_transacao("Patinete: aluguel por minuto", -3)
			else:
				aviso.text = " Sem dinheiro para o aluguel! O patinete desligou. Devolva num ponto verde."
				EstadoJogo.patinete_bateria = 0.0
			atualizar_hud()
	if modo_transporte == "patinete":
		patinete_vel = vel_atual
	else:
		bike_vel = vel_atual
	aplicar_pose_pedalando(vel_atual, modo_transporte == "patinete")


func aplicar_pose_pedalando(velocidade: float, em_pe: bool) -> void:
	# Pose procedural no mesmo metodo da animacao de andar:
	# osso carregado pelo pai e girado em torno da propria origem.
	if esqueleto == null:
		return
	var fase := Time.get_ticks_msec() * 0.001 * (2.2 + velocidade * 0.85)
	var pedal := sin(fase) * clampf(velocidade / 6.0, 0.25, 1.0)
	var movimentos: Array
	if em_pe:
		movimentos = [
			["spine_02", Vector3(1, 0, 0), -0.14],
			["thigh_l", Vector3(1, 0, 0), -0.12], ["calf_l", Vector3(1, 0, 0), 0.18],
			["thigh_r", Vector3(1, 0, 0), 0.3], ["calf_r", Vector3(1, 0, 0), 0.5],
			["upperarm_l", Vector3(1, 0, 0), -0.85, Vector3(0, 0, 1), -0.35], ["lowerarm_l", Vector3(1, 0, 0), -0.3],
			["upperarm_r", Vector3(1, 0, 0), -0.85, Vector3(0, 0, 1), 0.35], ["lowerarm_r", Vector3(1, 0, 0), -0.3],
		]
	else:
		movimentos = [
			["spine_02", Vector3(1, 0, 0), -0.2],
			["spine_03", Vector3(1, 0, 0), -0.08],
			["thigh_l", Vector3(1, 0, 0), -1.15 + pedal * 0.45], ["calf_l", Vector3(1, 0, 0), 1.05 - pedal * 0.4],
			["thigh_r", Vector3(1, 0, 0), -1.15 - pedal * 0.45], ["calf_r", Vector3(1, 0, 0), 1.05 + pedal * 0.4],
			["upperarm_l", Vector3(1, 0, 0), -0.75, Vector3(0, 0, 1), -0.35], ["lowerarm_l", Vector3(1, 0, 0), -0.25],
			["upperarm_r", Vector3(1, 0, 0), -0.75, Vector3(0, 0, 1), 0.35], ["lowerarm_r", Vector3(1, 0, 0), -0.25],
		]
	var desejados: Dictionary = {}
	for mov in movimentos:
		var nome: String = mov[0]
		if not ossos.has(nome):
			continue
		var info: Dictionary = ossos[nome]
		var idx: int = info["idx"]
		var repouso_global: Transform3D = info["global"]
		var pai: int = info["pai"]
		var pai_repouso: Transform3D = info["pai_global"]
		var pai_global: Transform3D = desejados.get(pai, pai_repouso)
		var base: Transform3D = pai_global * pai_repouso.affine_inverse() * repouso_global
		var giro := Basis(mov[1], mov[2])
		if mov.size() > 3:
			giro = Basis(mov[3], mov[4]) * giro
		var global_desejado := Transform3D(giro, base.origin - giro * base.origin) * base
		desejados[idx] = global_desejado
		var local := pai_global.affine_inverse() * global_desejado
		esqueleto.set_bone_pose_position(idx, local.origin)
		esqueleto.set_bone_pose_rotation(idx, local.basis.get_rotation_quaternion())


# ----- Taxi -----

func abrir_menu_taxi() -> void:
	var distritos: Array = []
	for destino in destinos_taxi:
		if not distritos.has(str(destino[2])):
			distritos.append(str(destino[2]))
	var opcoes: Array = []
	for distrito in distritos:
		opcoes.append([" " + distrito, "v20_taxi_distrito:" + distrito])
	opcoes.append(["Agora não", "fechar"])
	mostrar_dialogo(" TÁXI NEON — para qual distrito?",
		"Você está em " + nome_bairro(jogador.global_position) + ". Preço fechado pela distância pelas ruas e rodovias" + (" (desconto do celular aplicado)" if EstadoJogo.desconto_transporte() > 0.0 else "") + ". Seu dinheiro: $" + str(EstadoJogo.dinheiro), opcoes)


func abrir_menu_taxi_distrito(distrito: String) -> void:
	var opcoes: Array = []
	for i in range(destinos_taxi.size()):
		var destino: Array = destinos_taxi[i]
		if str(destino[2]) != distrito:
			continue
		var pos_destino := Vector3((destino[1] as Vector2).x, 0, (destino[1] as Vector2).y)
		if jogador.global_position.distance_to(pos_destino) < 18.0:
			continue
		opcoes.append([" " + str(destino[0]) + " — $" + str(preco_taxi(jogador.global_position, pos_destino)), "v18_taxi:" + str(i)])
	opcoes.append(["← Voltar aos distritos", "v20_taxi_voltar"])
	opcoes.append(["Agora não", "fechar"])
	mostrar_dialogo(" TÁXI NEON — " + distrito, "Escolha o destino. Você acompanha a viagem pelas ruas ou pula pagando o mesmo.", opcoes)


func chamar_taxi(indice_destino: int) -> void:
	var destino: Array = destinos_taxi[indice_destino]
	var pos_destino := Vector3((destino[1] as Vector2).x, 0, (destino[1] as Vector2).y)
	var preco := preco_taxi(jogador.global_position, pos_destino)
	if EstadoJogo.dinheiro < preco:
		aviso.text = " A corrida custa $" + str(preco) + " e você tem $" + str(EstadoJogo.dinheiro) + ". Ônibus custa só $" + str(preco_onibus()) + "!"
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.registrar_transacao("Táxi para " + str(destino[0]), -preco)
	var modelo_taxi := criar_modelo_veiculo_grande(Color(1, 0.78, 0.12), true)
	veiculo_viagem = modelo_taxi["raiz"]
	veiculo_viagem_rodas = modelo_taxi["rodas"]
	var partida := jogador.global_position
	if partida.x > 184.0:
		partida = Vector3(partida.x, 0, (190.0 if partida.z > -60.0 else -190.0) + 4.2)
	elif partida.x < -184.0:
		partida = Vector3(partida.x, 0, -83.8)
	elif partida.z > 262.0:
		partida = Vector3(4.4, 0, partida.z)
	else:
		partida = Vector3(avenida_mais_proxima(partida.x) + 4.4, 0, partida.z)
	veiculo_viagem.global_position = partida
	viagem = {"tipo": "taxi", "nome": str(destino[0]), "rota": rota_grade(partida, pos_destino), "idx": 0, "vel": 0.0, "vel_base": 15.0, "destino": pos_destino, "preco": preco}
	EstadoJogo.viagens_transporte += 1
	EstadoJogo.salvar()
	jogador.visible = false
	aviso.text = " Táxi a caminho de " + str(destino[0]) + " ($" + str(preco) + "). Aperte P para pular a viagem."
	atualizar_hud()


# ----- Onibus -----

func abrir_menu_onibus(parada_atual: int) -> void:
	var opcoes: Array = []
	for i in range(pontos_onibus.size()):
		if i == parada_atual:
			continue
		opcoes.append([" " + str(pontos_onibus[i]["nome"]) + " — $" + str(preco_onibus_para(pos_parada_onibus(parada_atual), pos_parada_onibus(i))), "v18_onibus:" + str(i)])
	opcoes.append(["Agora não", "fechar"])
	mostrar_dialogo(" LINHA DO VALE — ponto " + str(pontos_onibus[parada_atual]["nome"]),
		"Passagem por distância entre distritos. A linha gira pelo vale: Downtown → Strip → Winchester → Whitney → Henderson → Praça → Aeroporto → Spring Valley → Summerlin → North Las Vegas. Escolha onde descer; você acompanha ou pula a viagem.",
		opcoes)


func pegar_onibus(parada_destino: int) -> void:
	var preco := preco_onibus_para(onibus_no.global_position, pos_parada_onibus(parada_destino))
	if EstadoJogo.dinheiro < preco:
		aviso.text = " A passagem custa $" + str(preco) + " e você tem $" + str(EstadoJogo.dinheiro) + "."
		return
	EstadoJogo.dinheiro -= preco
	EstadoJogo.registrar_transacao("Ônibus para " + str(pontos_onibus[parada_destino]["nome"]), -preco)
	# Rota pelas paradas na ordem da linha ate o destino
	var rota: Array = []
	var idx := onibus_parada_idx
	var partida := onibus_no.global_position
	var guarda := 0
	while idx != parada_destino and guarda < 14:
		idx = (idx + 1) % pontos_onibus.size()
		var trecho := rota_grade(partida, pos_parada_onibus(idx))
		for ponto in trecho:
			rota.append(ponto)
		partida = pos_parada_onibus(idx)
		guarda += 1
	veiculo_viagem = onibus_no
	veiculo_viagem_rodas = onibus_rodas
	viagem = {"tipo": "onibus", "nome": str(pontos_onibus[parada_destino]["nome"]), "rota": rota, "idx": 0, "vel": 0.0, "vel_base": 12.5, "destino": pos_parada_onibus(parada_destino), "preco": preco, "parada_destino": parada_destino}
	EstadoJogo.viagens_transporte += 1
	EstadoJogo.salvar()
	jogador.visible = false
	aviso.text = " Você embarcou! Destino: " + str(pontos_onibus[parada_destino]["nome"]) + ". Aperte P para pular a viagem."
	atualizar_hud()


func atualizar_onibus_livre(delta: float) -> void:
	if onibus_no == null:
		return
	if not viagem.is_empty() and str(viagem.get("tipo", "")) == "onibus":
		return
	if onibus_espera > 0.0:
		onibus_espera -= delta
		return
	var proxima := (onibus_parada_idx + 1) % pontos_onibus.size()
	var alvo := pos_parada_onibus(proxima)
	if onibus_no.global_position.distance_to(alvo) < 4.0:
		onibus_parada_idx = proxima
		onibus_espera = 5.0
		onibus_rota_cache = []
		onibus_alvo_cache = -1
		return
	if onibus_alvo_cache != proxima or onibus_rota_cache.is_empty():
		onibus_rota_cache = rota_grade(onibus_no.global_position, alvo)
		onibus_alvo_cache = proxima
	mover_veiculo_por_rota(onibus_no, onibus_rodas, onibus_rota_cache, 11.0, delta)


func mover_veiculo_por_rota(veiculo: Node3D, rodas: Array, rota: Array, vel_base: float, delta: float) -> bool:
	# Move em direcao ao primeiro ponto util da rota; true quando chegou ao fim
	var alvo := veiculo.global_position
	for ponto in rota:
		if veiculo.global_position.distance_to(ponto) > 3.5:
			alvo = ponto
			break
		alvo = ponto
	var rel := alvo - veiculo.global_position
	rel.y = 0
	if rel.length() < 2.5:
		return true
	var giro_alvo := atan2(-rel.x, -rel.z)
	veiculo.rotation.y = lerp_angle(veiculo.rotation.y, giro_alvo, clampf(delta * 2.2, 0.0, 1.0))
	var frente := -veiculo.global_transform.basis.z
	frente.y = 0
	frente = frente.normalized()
	var alinhamento := clampf(frente.dot(rel.normalized()), 0.15, 1.0)
	veiculo.global_position += frente * vel_base * alinhamento * delta
	veiculo.global_position.y = 0.0
	for roda in rodas:
		(roda as Node3D).rotation.x -= vel_base * alinhamento * delta / 0.42
	return false


func atualizar_viagem(delta: float) -> void:
	if viagem.is_empty() or veiculo_viagem == null:
		return
	var rota: Array = viagem["rota"]
	var idx := int(viagem["idx"])
	while idx < rota.size() and veiculo_viagem.global_position.distance_to(rota[idx]) < 4.0:
		idx += 1
	viagem["idx"] = idx
	if idx >= rota.size():
		concluir_viagem()
		return
	var restante: Array = rota.slice(idx)
	mover_veiculo_por_rota(veiculo_viagem, veiculo_viagem_rodas, restante, float(viagem["vel_base"]), delta)
	jogador.global_position = veiculo_viagem.global_position
	# O relogio anda durante a viagem (alem do tempo normal do jogo)
	EstadoJogo.avancar_tempo(delta * 0.012)


func pular_viagem() -> void:
	if viagem.is_empty():
		return
	EstadoJogo.avancar_tempo(0.6)
	concluir_viagem()


func concluir_viagem() -> void:
	var destino: Vector3 = viagem["destino"]
	var tipo := str(viagem["tipo"])
	var nome := str(viagem["nome"])
	if tipo == "onibus":
		onibus_parada_idx = int(viagem["parada_destino"])
		onibus_no.global_position = destino
		onibus_espera = 5.0
	elif veiculo_viagem != null:
		veiculo_viagem.queue_free()
	veiculo_viagem = null
	veiculo_viagem_rodas = []
	viagem = {}
	jogador.visible = true
	jogador.global_position = destino + Vector3(2.5, 0.05, 0)
	aviso.text = (" Chegamos: " if tipo == "taxi" else " Você desceu em: ") + nome + ". Boa noite na cidade!"
	EstadoJogo.salvar()
	atualizar_hud()


# ----- Celular: mapa e transporte (v18) -----

func mostrar_aba_mapa() -> void:
	var pos := jogador.global_position
	var linhas: Array = []
	linhas.append(" MAPA DO VALE DE LAS VEGAS (norte ↑)")
	linhas.append("Você está em: " + nome_rua_atual(pos) + " — " + nome_bairro(pos))
	linhas.append(EstadoJogo.texto_distritos())
	linhas.append("")
	linhas.append(" [N.LAS VEGAS] [DOWNTOWN] [NELLIS]")
	linhas.append(" [SUMMERLIN] [STRIP] [WINCHESTER]")
	linhas.append(" [SPRING V.] [STRIP] [WHITNEY]")
	linhas.append(" [AEROPORTO] [HENDERSON]")
	linhas.append(" [BOULDER CITY → LAGO MEAD]")
	linhas.append("")
	linhas.append("DISTRITOS E PONTOS FAMOSOS")
	for id_poi in pontos_interesse:
		var dados_poi: Dictionary = pontos_interesse[id_poi]
		var pos_poi: Vector3 = dados_poi["pos"]
		linhas.append("⭐ " + str(dados_poi["nome"]) + " — " + str(int(pos.distance_to(pos_poi))) + "m (" + nome_bairro(pos_poi) + ")")
	linhas.append("")
	linhas.append("RUAS E RODOVIAS")
	linhas.append("• Las Vegas Blvd (Strip) liga Downtown ao aeroporto, passando pela placa de boas-vindas.")
	linhas.append("• Avenidas curvas, transversais onduladas, Boulevards Diagonais Neon/Aurora e rotatórias na Sahara e na Flamingo.")
	linhas.append("• Bairros com ruas residenciais curvas e cul-de-sacs: Summerlin, Spring Valley, Henderson e North Las Vegas.")
	linhas.append("• Boulder Highway: Strip → Henderson → Boulder City → represa do Lago Mead.")
	linhas.append("• US-95/Craig Rd: Downtown → Nellis. Summerlin Pkwy: Summerlin → mirante Red Rock.")
	linhas.append("")
	linhas.append("LOCAIS E DISTÂNCIAS")
	for porta in portas:
		var dist := int(pos.distance_to(porta["pos"]))
		var horario := EstadoJogo.texto_horario(str(porta["id"]))
		linhas.append("• " + str(porta["nome"]).capitalize() + " — " + str(dist) + "m • " + horario + (" • ABERTO" if EstadoJogo.local_aberto(str(porta["id"])) else " • fechado"))
	linhas.append("• Posto Neon — " + str(int(pos.distance_to(pos_posto))) + "m")
	if EstadoJogo.carro != "Nenhum":
		linhas.append(" Seu carro: " + str(int(pos.distance_to(carro.global_position))) + "m daqui (ponto azul no minimapa).")
	if bike_no != null and EstadoJogo.bike_tipo != "":
		linhas.append(" Sua bike: " + str(int(pos.distance_to(bike_no.global_position))) + "m daqui (ponto verde no minimapa).")
	linhas.append("")
	linhas.append("LINHA DE ÔNIBUS DO VALE (passagem por distância)")
	for i in range(pontos_onibus.size()):
		linhas.append(str(i + 1) + ". " + str(pontos_onibus[i]["nome"]))
	celular_texto.text = "\n".join(linhas)


func mostrar_aba_transporte() -> void:
	var pos := jogador.global_position
	var texto := " TRANSPORTE\n\n"
	texto += " Táxi: preço pela distância, daqui até a Praça sai $" + str(preco_taxi(pos, Vector3(14, 0, 118))) + ". Chame daqui ou num ponto de táxi.\n"
	texto += " Ônibus do Vale: passagem por distância (a partir de $" + str(preco_onibus()) + "), 10 paradas de Downtown a Henderson e ao aeroporto.\n"
	texto += " Patinete: $15 para desbloquear + $3/min, em 12 pontos verdes pelos distritos.\n"
	if EstadoJogo.bike_tipo == "":
		texto += " Bicicleta: compre na Pedal Neon Bikes (Spring Valley) — tradicional $450, elétrica $1.600.\n"
	else:
		texto += " Sua " + ("e-bike (bateria " + str(int(EstadoJogo.bike_bateria)) + "%)" if EstadoJogo.bike_tipo == "ebike" else "bicicleta") + " está a " + str(int(pos.distance_to(bike_no.global_position))) + "m daqui.\n"
	if EstadoJogo.patinete_alugado:
		texto += " Patinete alugado agora: " + str(int(ceil(EstadoJogo.patinete_minutos))) + " min, bateria " + str(int(EstadoJogo.patinete_bateria)) + "%.\n"
	texto += " Aeroporto Neon (Enterprise): voos pagos para Downtown, Henderson e Boulder City, além do voo panorâmico.\n"
	texto += "Viagens de transporte feitas: " + str(EstadoJogo.viagens_transporte) + " • voos: " + str(EstadoJogo.voos_feitos) + "."
	celular_texto.text = texto
	botao_celular(" Chamar táxi aqui", func() -> void:
		celular_painel.visible = false
		abrir_menu_taxi())
	botao_celular(" Ver mapa e linha de ônibus", func() -> void: mostrar_aba_celular("mapa"))
	if EstadoJogo.bike_tipo == "ebike":
		botao_celular(" Recarregar e-bike no Posto Neon ($30)", func() -> void:
			if jogador.global_position.distance_to(pos_posto) > 12.0:
				aviso.text = " Vá até o Posto Neon (avenida central) para recarregar a e-bike."
			elif EstadoJogo.dinheiro < 30:
				aviso.text = " Recarga custa $30."
			else:
				EstadoJogo.dinheiro -= 30
				EstadoJogo.bike_bateria = 100.0
				EstadoJogo.registrar_transacao("Posto Neon: recarga e-bike", -30)
				aviso.text = " E-bike recarregada (100%)!"
			mostrar_aba_celular("transporte")
			atualizar_hud())

# ================= MAPA REAL DE LAS VEGAS (v20) =================
# Geografia real em escala jogavel: norte = -z, leste = +x. Estabelecimentos
# ficticios; nomes de distritos, ruas e rodovias seguem o mapa de verdade.
const PONTOS_TAXI_V20_BASE: Array = [
	Vector3(14, 0, 96), Vector3(-14, 0, -104), Vector3(14, 0, -210),
	Vector3(246, 0, 180), Vector3(14, 0, 306), Vector3(-106, 0, -224),
]
const PONTOS_INTERESSE_BASE := {
	"fremont": {"nome": "Fremont — Downtown", "pos": Vector3(0, 0, -216), "foto": "downtown"},
	"placa": {"nome": "Placa de boas-vindas", "pos": Vector3(10, 0, 248), "foto": "placa"},
	"aeroporto": {"nome": "Aeroporto Neon", "pos": Vector3(8, 0, 314), "foto": "aeroporto"},
	"henderson_lago": {"nome": "Lago de Henderson", "pos": Vector3(244, 0, 240), "foto": "henderson"},
	"represa": {"nome": "Mirante da Represa — Lago Mead", "pos": Vector3(414, 0, 188), "foto": "represa"},
	"boulder": {"nome": "Boulder City", "pos": Vector3(352, 0, 182), "foto": ""},
	"nellis": {"nome": "Autódromo de Nellis", "pos": Vector3(262, 0, -182), "foto": ""},
	"red_rock": {"nome": "Mirante Red Rock — Summerlin", "pos": Vector3(-282, 0, -80), "foto": ""},
	"north_mercado": {"nome": "Mercado de North Las Vegas", "pos": Vector3(-106, 0, -232), "foto": ""},
	"winchester_mercado": {"nome": "Mercado de Winchester", "pos": Vector3(106, 0, -60), "foto": ""},
	"whitney_parque": {"nome": "Parque Whitney", "pos": Vector3(140, 0, 120), "foto": ""},
}


func rota_rodovia_leste(z_rod: float, x_ini: float, x_fim: float) -> Array:
	return rota_loop_rua("boulder" if z_rod > 0 else "us95", 4.2)


func rota_strip_sul() -> Array:
	var rota: Array = []
	rota.append_array(_faixa_entre("strip", 170.0, 300.0, 4.4))
	rota.append_array(_faixa_entre("strip", 300.0, 170.0, 4.4))
	return rota


func placa_v20(texto: String, pos: Vector3, cor: Color, tamanho: float = 0.012, giro_y: float = 0.0) -> void:
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font_size = 128
	rotulo.pixel_size = tamanho
	rotulo.modulate = cor
	rotulo.outline_size = 16
	rotulo.outline_modulate = Color(0, 0, 0, 0.88)
	rotulo.position = pos
	rotulo.rotation_degrees = Vector3(0, giro_y, 0)
	add_child(rotulo)
	aplicar_visibilidade(rotulo, 300.0)


func casa_v20(pos: Vector3, cor: Color, giro_y: float = 0.0) -> void:
	if not ruas_malha.is_empty() and float(info_rua_mais_proxima(pos)["dist"]) < 9.0:
		return
	var casa := caixa(self, pos + Vector3(0, 2.2, 0), Vector3(9, 4.4, 8), cor, 0.12)
	casa.rotation.y = giro_y
	aplicar_visibilidade(casa, 230.0)
	var telhado := caixa(self, pos + Vector3(0, 5.1, 0), Vector3(10, 1.6, 9), Color(0.42, 0.2, 0.14), 0.05)
	telhado.rotation.y = giro_y + PI * 0.25
	telhado.scale.y = 0.75
	aplicar_visibilidade(telhado, 230.0)
	var janela := caixa(self, pos + Vector3(0, 2.4, 0) + Vector3(sin(giro_y), 0, cos(giro_y)) * 4.05, Vector3(5.5, 1.6, 0.15), Color(1, 0.85, 0.45), 1.6)
	janela.rotation.y = giro_y
	aplicar_visibilidade(janela, 230.0)
	colisao_caixa(pos + Vector3(0, 2.5, 0), Vector3(9.5, 5, 8.5))


func cacto_v20(pos: Vector3) -> void:
	var tronco := cilindro(self, pos + Vector3(0, 1.6, 0), 0.32, 3.2, Color(0.16, 0.45, 0.28), Vector3.ZERO, 0.15)
	aplicar_visibilidade(tronco, 170.0)
	var braco := cilindro(self, pos + Vector3(0.75, 2.0, 0), 0.2, 1.5, Color(0.16, 0.45, 0.28), Vector3.ZERO, 0.15)
	aplicar_visibilidade(braco, 170.0)


func montanha_v20(pos: Vector3, raio: float, altura: float, cor: Color) -> void:
	var monte := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = raio * 0.16
	cone.bottom_radius = raio
	cone.height = altura
	cone.radial_segments = 7
	cone.material = material(cor, 0.04)
	monte.mesh = cone
	monte.position = pos + Vector3(0, altura * 0.5 - 2.0, 0)
	monte.rotation.y = fmod(absf(pos.x * 1.7 + pos.z), TAU)
	add_child(monte)
	aplicar_visibilidade(monte, 850.0)


func estrada_v20(seg: Array) -> void:
	var x1 := float(seg[0]); var z1 := float(seg[1]); var x2 := float(seg[2]); var z2 := float(seg[3])
	var centro := Vector3((x1 + x2) * 0.5, 0.015, (z1 + z2) * 0.5)
	var tamanho := Vector3(maxf(absf(x2 - x1), 17.0), 0.05, maxf(absf(z2 - z1), 17.0))
	caixa_mat(self, centro, tamanho, material_pbr(TEX_ASFALTO, Color(0.6, 0.62, 0.78), maxf(tamanho.x, tamanho.z) / 8.0, 3.0, 0.0, 0.9))
	var comprimento := maxf(absf(x2 - x1), absf(z2 - z1))
	var passos := int(comprimento / 26.0)
	for i in range(passos + 1):
		var t := float(i) / maxf(float(passos), 1.0)
		var faixa := caixa(self, Vector3(lerpf(x1, x2, t), 0.06, lerpf(z1, z2, t)),
			Vector3(4.2, 0.03, 0.3) if absf(x2 - x1) > absf(z2 - z1) else Vector3(0.3, 0.03, 4.2),
			Color(1, 0.82, 0.25), 0.8)
		aplicar_visibilidade(faixa, 240.0)


func criar_mapa_real_v20() -> void:
	pass # v25: rodovias curvas desenhadas pela malha organica
	# ---- Downtown / Fremont: teto de luzes e cassinos antigos ficticios ----
	for i in range(7):
		var z_pilar := -240.0 + float(i) * 6.0
		for lado in [-11.0, 11.0]:
			var pilar := cilindro(self, Vector3(lado, 4.5, z_pilar), 0.35, 9.0, Color(0.3, 0.3, 0.42), Vector3.ZERO, 0.4)
			aplicar_visibilidade(pilar, 260.0)
	var teto := caixa_mat(self, Vector3(0, 9.4, -222), Vector3(24, 0.35, 42), material_brilho(Color(0.55, 0.3, 0.95), 0.85, 0.4))
	aplicar_visibilidade(teto, 320.0)
	for i in range(6):
		var faixa_luz := caixa(self, Vector3(-9.0 + float(i) * 3.6, 9.05, -222), Vector3(1.1, 0.18, 40),
			Color.from_hsv(fmod(float(i) * 0.17, 1.0), 0.9, 1.0), 2.2)
		aplicar_visibilidade(faixa_luz, 320.0)
	placa_v20("FREMONT — DOWNTOWN", Vector3(0, 9.6, -210), Color(1, 0.45, 0.85), 0.015, 0.0)
	var cassinos_antigos := [["CASSINO OURO VELHO", -27.0, -232.0, Color(1, 0.8, 0.25)],
		["CLUBE DA FREMONT", 27.0, -226.0, Color(0.3, 0.95, 1)], ["HOTEL ESTRELA ANTIGA", -27.0, -212.0, Color(1, 0.4, 0.6)],
		["CASSINO LUAR", 27.0, -208.0, Color(0.7, 0.5, 1)]]
	for dados in cassinos_antigos:
		var fachada := caixa(self, Vector3(float(dados[1]), 7, float(dados[2])), Vector3(18, 14, 16), Color(0.3, 0.22, 0.38), 0.25)
		aplicar_visibilidade(fachada, 280.0)
		placa_v20(str(dados[0]), Vector3(float(dados[1]) * 0.62, 11.5, float(dados[2])), dados[3], 0.011, 90.0 if float(dados[1]) < 0 else -90.0)
		colisao_caixa(Vector3(float(dados[1]), 7, float(dados[2])), Vector3(18, 14, 16))
	var luz_downtown := OmniLight3D.new()
	luz_downtown.position = Vector3(0, 11, -222)
	luz_downtown.light_color = Color(0.9, 0.55, 1)
	luz_downtown.light_energy = 1.3
	luz_downtown.omni_range = 46.0
	add_child(luz_downtown)
	# ---- Placa de boas-vindas ao sul da Strip (original, ficticia) ----
	for lado in [-4.5, 4.5]:
		cilindro(self, Vector3(16 + lado, 3.5, 252), 0.28, 7.0, Color(0.35, 0.35, 0.45))
	var painel_placa := caixa(self, Vector3(16, 8.6, 252), Vector3(15, 4.6, 0.4), Color(0.08, 0.3, 0.55), 0.9)
	painel_placa.rotation.z = 0.0
	placa_v20("BEM-VINDO A\nLAS VEGAS NEON", Vector3(16, 8.6, 251.6), Color(1, 0.9, 0.4), 0.013, 180.0)
	for i in range(5):
		esfera(self, Vector3(10.0 + float(i) * 3.0, 11.6, 252), 0.45, Color(1, 0.35, 0.6), 2.4)
	# ---- Enterprise / Aeroporto Neon ----
	var terminal := caixa(self, Vector3(0, 5, 340), Vector3(76, 10, 18), Color(0.32, 0.38, 0.52), 0.3)
	aplicar_visibilidade(terminal, 340.0)
	caixa_mat(self, Vector3(0, 3.2, 330.6), Vector3(70, 5.5, 0.4), material_vidro(Color(0.35, 0.85, 1)))
	placa_v20("AEROPORTO NEON", Vector3(0, 11.2, 330), Color(0.45, 0.9, 1), 0.018, 180.0)
	colisao_caixa(Vector3(0, 5, 342), Vector3(76, 10, 16))
	var torre := cilindro(self, Vector3(-46, 13, 322), 2.2, 26.0, Color(0.45, 0.48, 0.6), Vector3.ZERO, 0.3)
	aplicar_visibilidade(torre, 340.0)
	caixa_mat(self, Vector3(-46, 27.5, 322), Vector3(7, 3.4, 7), material_vidro(Color(0.4, 0.95, 1)))
	caixa_mat(self, Vector3(58, 0.04, 322), Vector3(20, 0.06, 118), material_pbr(TEX_ASFALTO, Color(0.42, 0.44, 0.55), 3.0, 16.0, 0.0, 0.95))
	for i in range(9):
		caixa(self, Vector3(58, 0.09, 272 + i * 12), Vector3(0.5, 0.03, 6), Color(0.95, 0.95, 1), 0.7)
	for pos_aviao in [Vector3(34, 0, 306), Vector3(58, 0, 348)]:
		var fuselagem := cilindro(self, pos_aviao + Vector3(0, 3.4, 0), 1.9, 24.0, Color(0.88, 0.9, 0.95), Vector3(PI * 0.5, 0, 0), 0.25)
		aplicar_visibilidade(fuselagem, 320.0)
		var asa := caixa(self, pos_aviao + Vector3(0, 3.1, 1.5), Vector3(21, 0.35, 4.2), Color(0.2, 0.55, 0.95), 0.5)
		aplicar_visibilidade(asa, 320.0)
		var cauda := caixa(self, pos_aviao + Vector3(0, 6.2, 11.2), Vector3(0.4, 5.2, 3.6), Color(1, 0.35, 0.6), 0.9)
		aplicar_visibilidade(cauda, 320.0)
	# ---- Henderson: casas, lago artificial e arco de entrada ----
	placa_v20("HENDERSON", Vector3(192, 10.5, 190), Color(0.4, 1, 0.8), 0.02, -90.0)
	for lado in [-8.5, 8.5]:
		cilindro(self, Vector3(192, 4.5, 190 + lado), 0.3, 9.0, Color(0.3, 0.45, 0.5))
	var cores_casa := [Color(0.85, 0.78, 0.68), Color(0.78, 0.68, 0.58), Color(0.7, 0.76, 0.82), Color(0.88, 0.72, 0.6)]
	var idx_casa := 0
	for hx in [208.0, 226.0, 274.0, 296.0]:
		for hz in [142.0, 162.0, 214.0]:
			casa_v20(Vector3(hx, 0, hz), cores_casa[idx_casa % cores_casa.size()], 0.0 if hz < 190.0 else PI)
			idx_casa += 1
	var lago_henderson := cilindro(self, Vector3(252, 0.12, 264), 26.0, 0.25, Color(0.12, 0.55, 0.95), Vector3.ZERO, 0.9)
	lago_henderson.scale = Vector3(1.25, 1.0, 0.72)
	lago_henderson.mesh.material = material_brilho(Color(0.14, 0.6, 1), 0.95, 0.78)
	aplicar_visibilidade(lago_henderson, 320.0)
	for i in range(7):
		criar_palmeira(Vector3(222.0 + float(i) * 10.0, 0, 240.0))
	placa_v20("LAGO DE HENDERSON", Vector3(244, 5.5, 238), Color(0.5, 0.9, 1), 0.012, 180.0)
	# ---- Boulder City: cidadezinha historica ficticia ----
	placa_v20("BOULDER CITY", Vector3(352, 9.5, 190), Color(1, 0.85, 0.4), 0.018, -90.0)
	for bx in [332.0, 352.0, 374.0]:
		for bz in [158.0, 222.0]:
			casa_v20(Vector3(bx, 0, bz), cores_casa[idx_casa % cores_casa.size()], 0.0 if bz < 190.0 else PI)
			idx_casa += 1
	cilindro(self, Vector3(392, 8, 160), 1.1, 16.0, Color(0.5, 0.52, 0.6))
	esfera(self, Vector3(392, 17.5, 160), 4.2, Color(0.35, 0.65, 0.9), 0.5)
	# ---- Represa e Lago Mead ----
	var lago_mead := caixa_mat(self, Vector3(512, 2.6, 192), Vector3(150, 0.12, 240), material_brilho(Color(0.1, 0.5, 0.95), 0.8, 0.82))
	aplicar_visibilidade(lago_mead, 700.0)
	for i in range(7):
		if i == 3:
			continue  # vao central: a estrada cruza a represa por uma ponte
		var t_arco := float(i) / 6.0
		var ang_arco := lerpf(-0.62, 0.62, t_arco)
		var pos_muro := Vector3(428.0 + cos(ang_arco) * 14.0, 3.5, 190.0 + sin(ang_arco) * 46.0)
		var muro := caixa_mat(self, pos_muro, Vector3(7, 7, 17), material_pbr(TEX_PAREDE, Color(0.72, 0.7, 0.75), 2.0, 2.0))
		muro.rotation.y = -ang_arco
		aplicar_visibilidade(muro, 420.0)
	caixa_mat(self, Vector3(438, 6.4, 190), Vector3(34, 0.8, 15), material_pbr(TEX_ASFALTO, Color(0.55, 0.57, 0.7), 5.0, 2.0, 0.0, 0.9))
	for lado_ponte in [-7.2, 7.2]:
		caixa(self, Vector3(438, 7.4, 190 + lado_ponte), Vector3(34, 1.1, 0.35), Color(0.4, 0.9, 1), 1.6)
	caixa_mat(self, Vector3(412, 0.18, 190), Vector3(18, 0.36, 26), material_pbr(TEX_PEDRA, Color(0.85, 0.8, 0.88), 6.0, 8.0))
	placa_v20("REPRESA NEON\nLAGO MEAD", Vector3(432, 10.0, 158), Color(0.55, 0.92, 1), 0.012, -90.0)
	var luz_lago := OmniLight3D.new()
	luz_lago.position = Vector3(414, 12, 190)
	luz_lago.light_color = Color(0.55, 0.8, 1)
	luz_lago.light_energy = 1.0
	luz_lago.omni_range = 48.0
	add_child(luz_lago)
	# ---- Nellis: autodromo + area restrita decorativa ----
	var pista := MeshInstance3D.new()
	var anel_pista := TorusMesh.new()
	anel_pista.inner_radius = 17.0
	anel_pista.outer_radius = 24.0
	anel_pista.rings = 40
	anel_pista.ring_segments = 6
	anel_pista.material = material(Color(0.16, 0.16, 0.22), 0.25)
	pista.mesh = anel_pista
	pista.position = Vector3(268, 0.25, -158)
	pista.scale = Vector3(1.0, 0.25, 1.35)
	add_child(pista)
	aplicar_visibilidade(pista, 340.0)
	for i in range(4):
		var degrau := caixa(self, Vector3(240, 1.2 + float(i) * 1.5, -158), Vector3(5, 2.2, 34 - i * 4), Color(0.35 + float(i) * 0.08, 0.3, 0.48), 0.4)
		aplicar_visibilidade(degrau, 300.0)
	placa_v20("AUTÓDROMO DE NELLIS", Vector3(262, 10.5, -182), Color(1, 0.55, 0.3), 0.016, 0.0)
	for hx in [300.0, 326.0]:
		var hangar := caixa(self, Vector3(hx, 5, -238), Vector3(22, 10, 30), Color(0.42, 0.46, 0.52), 0.2)
		aplicar_visibilidade(hangar, 320.0)
	placa_v20("NELLIS — ÁREA RESTRITA", Vector3(300, 8.5, -216), Color(1, 0.4, 0.35), 0.013, 0.0)
	# ---- Summerlin / Red Rock e North Las Vegas: casas e mirante ----
	for sx in [-196.0, -180.0]:
		for sz in [-168.0, -140.0, -44.0]:
			casa_v20(Vector3(sx, 0, sz), cores_casa[idx_casa % cores_casa.size()], PI * 0.5)
			idx_casa += 1
	caixa(self, Vector3(-284, 0.35, -84), Vector3(30, 0.7, 26), Color(0.55, 0.32, 0.24), 0.3)
	placa_v20("MIRANTE RED ROCK", Vector3(-284, 7.5, -92), Color(1, 0.6, 0.4), 0.016, 90.0)
	for nx in [-162.0, -146.0]:
		for nz in [-246.0, -226.0]:
			casa_v20(Vector3(nx, 0, nz), cores_casa[idx_casa % cores_casa.size()], PI * 0.5)
			idx_casa += 1
	var mercado_north := caixa(self, Vector3(centro_avenida(-120.0, -232.0) - 14.0, 3.4, -232), Vector3(16, 6.8, 20), Color(0.5, 0.42, 0.3), 0.35)
	aplicar_visibilidade(mercado_north, 280.0)
	placa_v20("MERCADO NORTH LAS VEGAS", Vector3(centro_avenida(-120.0, -232.0) - 4.0, 8.6, -232), Color(1, 0.85, 0.45), 0.011, 90.0)
	colisao_caixa(Vector3(centro_avenida(-120.0, -232.0) - 14.0, 3.4, -232), Vector3(16, 6.8, 20))
	var mercado_win := caixa(self, Vector3(centro_avenida(120.0, -60.0) + 14.0, 3.4, -60), Vector3(16, 6.8, 20), Color(0.32, 0.5, 0.42), 0.35)
	aplicar_visibilidade(mercado_win, 280.0)
	placa_v20("MERCADO WINCHESTER", Vector3(centro_avenida(120.0, -60.0) + 4.0, 8.6, -60), Color(0.5, 1, 0.75), 0.011, -90.0)
	colisao_caixa(Vector3(centro_avenida(120.0, -60.0) + 14.0, 3.4, -60), Vector3(16, 6.8, 20))
	# Parque Whitney
	for i in range(8):
		criar_palmeira(Vector3(138.0 + fmod(float(i) * 13.0, 30.0), 0, 108.0 + fmod(float(i) * 17.0, 28.0)))
	placa_v20("PARQUE WHITNEY", Vector3(140, 6.5, 118), Color(0.5, 1, 0.65), 0.013, 0.0)
	# ---- Placas de rodovia e distritos ----
	placa_v20("I-15 →", Vector3(-16, 7.5, -96), Color(0.45, 1, 0.7), 0.016, 90.0)
	placa_v20("US-95 → NELLIS", Vector3(150, 7.5, -182), Color(0.45, 1, 0.7), 0.014, -90.0)
	placa_v20("I-215", Vector3(-60, 7.5, 242), Color(0.45, 1, 0.7), 0.016, 180.0)
	placa_v20("BOULDER HWY → HENDERSON • LAGO MEAD", Vector3(160, 8.5, 182), Color(0.45, 1, 0.7), 0.013, -90.0)
	placa_v20("SUMMERLIN", Vector3(-120, 10.5, -196), Color(0.4, 0.95, 1), 0.018, 0.0)
	placa_v20("NORTH LAS VEGAS", Vector3(-120, 10.5, -252), Color(1, 0.8, 0.45), 0.016, 0.0)
	placa_v20("ENTERPRISE", Vector3(-60, 9.5, 226), Color(0.7, 0.85, 1), 0.016, 0.0)
	# ---- Montanhas do vale e deserto com cactos ----
	var cor_monte := Color(0.38, 0.26, 0.42)
	var cor_vermelha := Color(0.58, 0.3, 0.22)
	for i in range(9):
		montanha_v20(Vector3(-356.0 - fmod(float(i) * 37.0, 60.0), 0, -300.0 + float(i) * 82.0), 62.0, 74.0 + fmod(float(i) * 23.0, 46.0), cor_vermelha)
		montanha_v20(Vector3(596.0 + fmod(float(i) * 29.0, 50.0), 0, -280.0 + float(i) * 86.0), 66.0, 80.0 + fmod(float(i) * 19.0, 42.0), cor_monte)
	for i in range(8):
		montanha_v20(Vector3(-320.0 + float(i) * 118.0, 0, -386.0), 70.0, 86.0 + fmod(float(i) * 27.0, 40.0), cor_monte)
		montanha_v20(Vector3(-300.0 + float(i) * 112.0, 0, 486.0), 68.0, 78.0 + fmod(float(i) * 21.0, 44.0), cor_vermelha)
	for i in range(14):
		cacto_v20(Vector3(196.0 + float(i) * 17.0, 0, 172.0 if i % 2 == 0 else 208.0))
		cacto_v20(Vector3(-196.0 - float(i) * 10.0, 0, -104.0 if i % 2 == 0 else -70.0))
	for i in range(8):
		cacto_v20(Vector3(170.0 + float(i) * 18.0, 0, -208.0 if i % 2 == 0 else -172.0))
	# Marcadores dos pontos de interesse
	for id_poi in pontos_interesse:
		var dados_poi: Dictionary = pontos_interesse[id_poi]
		var pos_poi: Vector3 = dados_poi["pos"]
		var anel_poi := cilindro(self, pos_poi + Vector3(0, 0.1, 0), 2.1, 0.14, Color(1, 0.75, 0.25), Vector3.ZERO, 1.7)
		aplicar_visibilidade(anel_poi, 220.0)
		rotulo_ponto("⭐ " + str(dados_poi["nome"]), pos_poi, Color(1, 0.85, 0.4))


func ponto_interesse_perto() -> String:
	for id_poi in pontos_interesse:
		var pos_poi: Vector3 = pontos_interesse[id_poi]["pos"]
		if jogador.global_position.distance_to(pos_poi) < 6.5:
			return id_poi
	return ""


func aviso_ponto_interesse() -> String:
	var id_poi := ponto_interesse_perto()
	if id_poi == "":
		return ""
	return "⭐ " + str(pontos_interesse[id_poi]["nome"]) + " (" + nome_bairro(jogador.global_position) + ") — aperte A / INTERAGIR."


func interagir_ponto_interesse() -> bool:
	var id_poi := ponto_interesse_perto()
	if id_poi == "":
		return false
	# Evento, missao ou foto ativos aqui tem prioridade (fluxos antigos)
	var pos_ev := pos_evento_atual()
	if pos_ev != Vector3(9999, 0, 9999) and jogador.global_position.distance_to(pos_ev) < 9.0:
		return false
	var pos_mi := pos_missao_atual()
	if pos_mi != Vector3(9999, 0, 9999) and jogador.global_position.distance_to(pos_mi) < 7.0 and not EstadoJogo.cv_missao_ativa.is_empty() and str(EstadoJogo.cv_missao_ativa.get("tipo", "")) != "passeio_lago":
		return false
	abrir_ponto_interesse(id_poi)
	return true


func abrir_ponto_interesse(id_poi: String) -> void:
	var dados_poi: Dictionary = pontos_interesse[id_poi]
	var nome_poi := str(dados_poi["nome"])
	var opcoes: Array = []
	match id_poi:
		"fremont":
			opcoes = [[" Assistir ao show de luzes da Fremont", "v20_poi:fremont:show"],
				[" Fotografar o teto de luzes", "v20_poi:fremont:foto"]]
		"placa":
			opcoes = [[" Fotografar na placa de boas-vindas", "v20_poi:placa:foto"]]
		"aeroporto":
			opcoes = [[" Voo panorâmico sobre o vale — $300", "v20_poi:aeroporto:voo_panoramico"],
				[" Voar para Boulder City — $200", "v20_poi:aeroporto:voo_boulder"],
				[" Voar para Henderson — $150", "v20_poi:aeroporto:voo_henderson"],
				[" Voar para Downtown — $120", "v20_poi:aeroporto:voo_downtown"],
				[" Fotografar o terminal", "v20_poi:aeroporto:foto"]]
		"henderson_lago":
			opcoes = [[" Passeio de barco no lago — $80", "v20_poi:henderson_lago:barco"],
				[" Fotografar o lago", "v20_poi:henderson_lago:foto"]]
		"represa":
			opcoes = [[" Passeio de barco pelo Lago Mead — $60", "v20_poi:represa:passeio"],
				[" Fotografar a represa", "v20_poi:represa:foto"]]
		"boulder":
			opcoes = [[" Comprar lanche da cidadezinha — $45", "v20_poi:boulder:lanche"]]
		"nellis":
			opcoes = [[" Assistir ao treino no autódromo — $50", "v20_poi:nellis:treino"],
				[" Apostar $100 no treino cronometrado", "v20_poi:nellis:aposta"]]
		"red_rock":
			opcoes = [[" Trilha curta entre as rochas vermelhas", "v20_poi:red_rock:trilha"],
				[" Fotografar o mirante", "v20_poi:red_rock:foto"]]
		"north_mercado", "winchester_mercado":
			opcoes = [[" Comprar lanche do bairro — $40", "v20_poi:" + id_poi + ":lanche"]]
		"whitney_parque":
			opcoes = [[" Descansar à sombra das palmeiras", "v20_poi:whitney_parque:descansar"],
				[" Fotografar o parque", "v20_poi:whitney_parque:foto"]]
	opcoes.append(["Só olhar e seguir", "fechar"])
	mostrar_dialogo("⭐ " + nome_poi.to_upper(),
		"Você está em " + nome_bairro(jogador.global_position) + ", no vale de Las Vegas. Seu dinheiro: $" + str(EstadoJogo.dinheiro) + ".", opcoes)


func aplicar_poi(id_poi: String, acao: String, custo: int, energia: float, estilo: int, reputacao: int, mensagem: String, uma_vez_dia: bool = true) -> void:
	var chave := id_poi + ":" + acao
	if uma_vez_dia and not EstadoJogo.ponto_interesse_disponivel(chave):
		aviso.text = "⭐ Você já aproveitou isso hoje aqui. Volte amanhã!"
		return
	if EstadoJogo.dinheiro < custo:
		aviso.text = " Isso custa $" + str(custo) + " e você tem $" + str(EstadoJogo.dinheiro) + "."
		return
	if custo > 0:
		EstadoJogo.dinheiro -= custo
		EstadoJogo.registrar_transacao(str(pontos_interesse[id_poi]["nome"]) + ": " + acao, -custo)
	if energia > 0.0:
		EstadoJogo.gastar_energia(energia)
	elif energia < 0.0:
		EstadoJogo.recuperar_energia(-energia)
	EstadoJogo.estilo += estilo
	EstadoJogo.reputacao += reputacao
	if uma_vez_dia:
		EstadoJogo.registrar_ponto_interesse(chave)
	EstadoJogo.registrar_escolha(mensagem)
	aviso.text = mensagem
	atualizar_hud()


func registrar_foto_poi(id_poi: String) -> void:
	var chave_foto := str(pontos_interesse[id_poi].get("foto", ""))
	if chave_foto != "" and not EstadoJogo.fotos_famosas.has(chave_foto):
		EstadoJogo.fotos_famosas.append(chave_foto)
	aplicar_poi(id_poi, "foto", 0, 2.0, 3, 1,
		" Foto registrada em " + str(pontos_interesse[id_poi]["nome"]) + "! Estilo +3, reputação +1.", true)


func voar_para(destino: Vector3, nome_destino: String, custo: int) -> void:
	if EstadoJogo.dinheiro < custo:
		aviso.text = " O voo custa $" + str(custo) + " e você tem $" + str(EstadoJogo.dinheiro) + "."
		return
	EstadoJogo.dinheiro -= custo
	EstadoJogo.registrar_transacao("Voo para " + nome_destino, -custo)
	EstadoJogo.avancar_tempo(0.8)
	EstadoJogo.voos_feitos += 1
	EstadoJogo.viagens_transporte += 1
	jogador.global_position = destino + Vector3(0, 0.05, 0)
	camera_yaw = 0.0
	EstadoJogo.salvar()
	aviso.text = " Você voou do Aeroporto Neon e pousou perto de " + nome_destino + " ($" + str(custo) + ")."
	atualizar_hud()


func executar_opcao_v20(id: String) -> void:
	if id.begins_with("v20_taxi_distrito:"):
		abrir_menu_taxi_distrito(id.split(":", true, 1)[1])
		return
	if id == "v20_taxi_voltar":
		abrir_menu_taxi()
		return
	fechar_dialogo()
	if not id.begins_with("v20_poi:"):
		return
	var partes := id.split(":")
	var id_poi := partes[1]
	var acao := partes[2]
	match acao:
		"foto":
			registrar_foto_poi(id_poi)
		"show":
			aplicar_poi(id_poi, acao, 0, 6.0, 4, 6, " Show de luzes da Fremont! Reputação +6, estilo +4.")
		"voo_panoramico":
			aplicar_poi(id_poi, acao, 300, 4.0, 8, 5, " Voo panorâmico: Strip, Downtown, Henderson e o lago lá de cima. Estilo +8, reputação +5.")
			EstadoJogo.avancar_tempo(1.0)
			EstadoJogo.voos_feitos += 1
			EstadoJogo.salvar()
		"voo_boulder":
			voar_para(Vector3(352, 0, 182), "Boulder City", 200)
		"voo_henderson":
			voar_para(Vector3(258, 0, 182), "Henderson", 150)
		"voo_downtown":
			voar_para(Vector3(12, 0, -218), "Downtown", 120)
		"barco":
			aplicar_poi(id_poi, acao, 80, 5.0, 5, 3, " Passeio de barco no lago de Henderson. Estilo +5, reputação +3.")
		"passeio":
			aplicar_poi(id_poi, acao, 60, 6.0, 6, 4, " Passeio pelo Lago Mead, com a represa gigante ao fundo. Estilo +6, reputação +4.")
			if not EstadoJogo.cv_missao_ativa.is_empty() and str(EstadoJogo.cv_missao_ativa.get("tipo", "")) == "passeio_lago":
				aviso.text += " " + EstadoJogo.concluir_missao()
				atualizar_hud()
		"lanche":
			var preco_lanche := 45 if id_poi == "boulder" else 40
			if EstadoJogo.dinheiro < preco_lanche:
				aviso.text = " O lanche custa $" + str(preco_lanche) + "."
			else:
				EstadoJogo.dinheiro -= preco_lanche
				EstadoJogo.mochila["lanche"] = int(EstadoJogo.mochila.get("lanche", 0)) + 1
				EstadoJogo.registrar_transacao("Lanche em " + str(pontos_interesse[id_poi]["nome"]), -preco_lanche)
				EstadoJogo.salvar()
				aviso.text = " Lanche guardado na mochila (+30 energia quando comer pelo celular)."
				atualizar_hud()
		"treino":
			aplicar_poi(id_poi, acao, 50, 4.0, 3, 4, " Treino no autódromo de Nellis: cheiro de pneu e motor. Reputação +4, estilo +3.")
		"aposta":
			if EstadoJogo.dinheiro < 100:
				aviso.text = " A aposta é de $100."
			else:
				EstadoJogo.dinheiro -= 100
				EstadoJogo.registrar_transacao("Aposta no autódromo de Nellis", -100)
				if randf() < 0.45:
					EstadoJogo.dinheiro += 220
					EstadoJogo.registrar_transacao("Prêmio do autódromo de Nellis", 220)
					EstadoJogo.reputacao += 3
					aviso.text = " Seu piloto fez a volta perfeita! Ganhou $220 e reputação +3."
				else:
					aviso.text = " Por um décimo! Os $100 ficaram no autódromo."
				EstadoJogo.salvar()
				atualizar_hud()
		"trilha":
			aplicar_poi(id_poi, acao, 0, 12.0, 6, 3, " Trilha no Red Rock: silêncio, pedra vermelha e o vale inteiro lá embaixo. Estilo +6, reputação +3.")
		"descansar":
			aplicar_poi(id_poi, acao, 0, -14.0, 2, 0, " Descanso no Parque Whitney: energia +14 e estilo +2.")

# ================= VIDA ADULTA (v21): PERSONAGENS E ESCOLHAS =================
# [id, mulher?, posicao, giro, hora_ini, hora_fim, cores]
const ELENCO_VIDA := [
	["valentina", true, Vector3(-16.5, 0, 11.0), 1.35, 19.0, 4.0, {"Human.punkduck_v_neck_top": Color(0.85, 0.1, 0.25), "Human.elvs_jeans_straight_leg": Color(0.12, 0.12, 0.16), "Human.elvs_lady_hippy_hair": Color(0.16, 0.11, 0.13), "Human.body": Color(0.78, 0.6, 0.48), "Human.ears": Color(0.78, 0.6, 0.48)}],
	["marina", true, Vector3(-16.5, 0, -124.0), 1.35, 14.0, 2.0, {"Human.punkduck_v_neck_top": Color(0.08, 0.35, 0.3), "Human.elvs_jeans_straight_leg": Color(0.1, 0.1, 0.14), "Human.elvs_lady_hippy_hair": Color(0.55, 0.3, 0.15), "Human.body": Color(0.95, 0.82, 0.7), "Human.ears": Color(0.95, 0.82, 0.7)}],
	["rafael", false, Vector3(16.5, 0, 27.0), -1.35, 11.0, 23.0, {"Terno": Color(0.2, 0.2, 0.24), "Camisa": Color(0.95, 0.95, 0.97), "Gravata": Color(0.55, 0.08, 0.18), "Cabelo": Color(0.22, 0.16, 0.12), "Human.body": Color(0.62, 0.47, 0.38), "Human.ears": Color(0.62, 0.47, 0.38), "Oculos": Color(0, 0, 0, 0)}],
	["sofia", true, Vector3(240.0, 0, 236.0), -0.6, 8.0, 19.0, {"Human.punkduck_v_neck_top": Color(0.92, 0.9, 0.85), "Human.elvs_jeans_straight_leg": Color(0.75, 0.72, 0.68), "Human.elvs_lady_hippy_hair": Color(0.95, 0.78, 0.5), "Human.body": Color(1.0, 0.9, 0.8), "Human.ears": Color(1.0, 0.9, 0.8)}],
	["beatriz", true, Vector3(-127.0, 0, 209.0), 1.2, 8.0, 19.0, {"Human.punkduck_v_neck_top": Color(0.9, 0.45, 0.12), "Human.elvs_jeans_straight_leg": Color(0.25, 0.35, 0.6), "Human.elvs_lady_hippy_hair": Color(0.4, 0.22, 0.14), "Human.body": Color(0.52, 0.38, 0.3), "Human.ears": Color(0.52, 0.38, 0.3)}],
	["diego", false, Vector3(5.5, 0, -211.0), 3.14, 17.0, 1.0, {"Terno": Color(0.45, 0.2, 0.55), "Camisa": Color(0.15, 0.15, 0.2), "Gravata": Color(0.95, 0.75, 0.25), "Cabelo": Color(0.14, 0.12, 0.12), "Human.body": Color(0.88, 0.74, 0.62), "Human.ears": Color(0.88, 0.74, 0.62), "Oculos": Color(0, 0, 0, 0)}],
]


func criar_personagens_vida() -> void:
	for spec in ELENCO_VIDA:
		var no := Node3D.new()
		add_child(no)
		# v29: NPC nomeado usa o modelo completo de biblioteca (rosto,
		# cabelo com fios, expressoes), nao o pedestre decimado
		var modelo_pers := (MODELO_PARCEIRA if bool(spec[1]) else MODELO_PERSONAGEM).instantiate() as Node3D
		EstadoJogo.aplicar_detalhe_visual(modelo_pers)
		no.add_child(modelo_pers)
		aplicar_tinta(modelo_pers, spec[6])
		registrar_rig_facial(modelo_pers, str(spec[0]))
		no.global_position = ajustar_base3(spec[2]) + Vector3(0, 0.11, 0)
		no.rotation.y = float(spec[3])
		rotulo_cabeca(no, EstadoJogo.nome_personagem(str(spec[0])).to_upper(), Color(1, 0.75, 0.35))
		personagens_vida.append({"id": str(spec[0]), "no": no, "ini": float(spec[4]), "fim": float(spec[5])})
	atualizar_personagens_vida()


func personagem_no_horario(ini: float, fim: float) -> bool:
	var h := EstadoJogo.hora_atual()
	if ini <= fim:
		return h >= ini and h < fim
	return h >= ini or h < fim


func atualizar_personagens_vida() -> void:
	for pers in personagens_vida:
		var no: Node3D = pers["no"]
		no.visible = personagem_no_horario(float(pers["ini"]), float(pers["fim"]))


func personagem_vida_perto() -> String:
	var melhor := ""
	var melhor_dist := 3.6
	for pers in personagens_vida:
		var no: Node3D = pers["no"]
		if not no.visible:
			continue
		var dist := jogador.global_position.distance_to(no.global_position)
		if dist < melhor_dist:
			melhor_dist = dist
			melhor = str(pers["id"])
	return melhor


func no_personagem_vida(id: String) -> Node3D:
	if id == "luna":
		return luna
	for pers in personagens_vida:
		if str(pers["id"]) == id:
			return pers["no"]
	return null


func falar_com_personagem_vida(id: String) -> void:
	dialogo_alvo = no_personagem_vida(id)
	var p: Dictionary = EstadoJogo.PERSONAGENS_VIDA[id]
	var rel := EstadoJogo.relacionamento(id)
	var fala := ""
	if str(rel["status"]) == "desconhecido":
		fala = "Oi... não te conheço ainda. Sou " + str(p["nome"]) + ", " + str(int(p["idade"])) + " anos, " + str(p["papel"]).to_lower() + ". " + str(p["personalidade"])
	elif str(rel["status"]) == "casado":
		fala = "Oi, meu bem. A casa sentiu sua falta — e eu também. "
	elif str(rel["status"]) in ["morando", "noivado"]:
		fala = "Oi, amor. Comprou o que faltava em casa? Brincadeira... vem cá. "
	elif str(rel["status"]) == "namoro":
		fala = "Oi, amor. Sentiu minha falta? Porque eu senti a sua... "
	elif str(rel["status"]) == "ficando":
		fala = "Olha quem apareceu... sem rótulo, mas com saudade. "
	elif str(rel["status"]) == "ex":
		fala = "Você. Depois de tudo... fala logo o que quer."
	elif int(rel["romance"]) >= 50:
		fala = "Você de novo... e eu fingindo que não estava te esperando. "
	else:
		fala = "E aí? " + str(p["personalidade"])
	mostrar_dialogo(str(p["nome"]).to_upper(), fala + "\n" + EstadoJogo.texto_relacionamento(id), opcoes_personagem_vida(id))


func opcoes_personagem_vida(id: String) -> Array:
	var rel := EstadoJogo.relacionamento(id)
	var opcoes: Array = [[" Conversar", "v21_conversar:" + id]]
	if not EstadoJogo.comprometido(str(rel["status"])):
		opcoes.append([" Elogiar", "v21_elogiar:" + id])
		opcoes.append([" Flertar", "v21_flertar:" + id])
	opcoes.append([" Convidar para um encontro...", "v21_menu_encontro:" + id])
	var presente := EstadoJogo.presente_na_mochila()
	if not presente.is_empty():
		opcoes.append([" Entregar presente: " + str(presente["nome"]), "v21_presente:" + id])
	if EstadoJogo.comprometido(str(rel["status"])):
		opcoes.append([" Noite a dois (intimidade)", "v21_intimidade:" + id])
	opcoes.append_array(opcoes_compromisso(id))
	if int(rel["ciume"]) >= 25 or int(rel["confianca"]) < 25:
		opcoes.append([" Pedir desculpas ($100)", "v21_desculpas:" + id])
	opcoes.append(["Até logo", "fechar"])
	return opcoes


func opcoes_compromisso(id: String) -> Array:
	# v22: estagios conhecido -> ficando -> namoro -> morando -> noivado -> casado (+ volta)
	var rel := EstadoJogo.relacionamento(id)
	var status := str(rel["status"])
	var opcoes: Array = []
	match status:
		"conhecido", "ex":
			if int(rel["romance"]) >= 35:
				opcoes.append([" Ficar sério (sem rótulo)", "v21_ficando:" + id])
			opcoes.append([" Pedir para namorar", "v21_namorar:" + id])
		"ficando":
			opcoes.append([" Pedir para namorar", "v21_namorar:" + id])
			opcoes.append([" Parar de ficar", "v21_terminar:" + id])
		"namoro":
			opcoes.append([" Café juntos", "v21_cafe_casal:" + id])
			opcoes.append([" Tempo juntos", "v21_tempo_juntos:" + id])
			opcoes.append([" Morar junto (dividir contas)", "v21_morar_junto:" + id])
			opcoes.append([" Terminar o namoro", "v21_terminar:" + id])
		"morando":
			opcoes.append([" Café juntos em casa", "v21_cafe_casal:" + id])
			opcoes.append([" Conversar em casa", "v21_conversa_casa:" + id])
			opcoes.append([" Noite romântica em casa", "v21_noite_romantica_casa:" + id])
			opcoes.append([" Pedir em casamento (anel $1.500)", "v21_noivar:" + id])
			opcoes.append([" Separar", "v21_separar:" + id])
		"noivado":
			opcoes.append([" Café juntos em casa", "v21_cafe_casal:" + id])
			opcoes.append([" Noite romântica em casa", "v21_noite_romantica_casa:" + id])
			opcoes.append([" Casar na capela ($2.000)", "v21_casar:" + id])
			opcoes.append([" Separar", "v21_separar:" + id])
		"casado":
			opcoes.append([" Café juntos em casa", "v21_cafe_casal:" + id])
			opcoes.append([" Conversar em casa", "v21_conversa_casa:" + id])
			opcoes.append([" Noite romântica em casa", "v21_noite_romantica_casa:" + id])
			opcoes.append([" Pedir divórcio (partilha 30%)", "v21_divorciar:" + id])
	if bool(rel.get("crise", false)):
		opcoes.append([" Resolver a briga ($150)", "v21_resolver_briga:" + id])
	return opcoes


func executar_opcao_v21(id_opcao: String) -> void:
	if id_opcao.begins_with("v21ev_"):
		var partes_ev := id_opcao.split(":")
		var resultado_ev := EstadoJogo.resolver_evento_vida(str(partes_ev[0]).trim_prefix("v21ev_"), int(partes_ev[1]))
		atualizar_hud()
		mostrar_dialogo(" A VIDA DECIDIU", resultado_ev, [["Continuar vivendo", "fechar"]])
		return
	var partes := id_opcao.split(":")
	if partes.size() < 2:
		fechar_dialogo()
		return
	var acao := str(partes[0]).trim_prefix("v21_")
	var id_pers := str(partes[1])
	dialogo_alvo = no_personagem_vida(id_pers)
	if acao == "menu_encontro":
		mostrar_dialogo(EstadoJogo.nome_personagem(id_pers).to_upper(), "Um encontro? Hmm... depende do plano, bonitão/bonitona. Escolhe:", [
			[" Jantar no Restaurante Luxo — $220", "v21_encontro_restaurante:" + id_pers],
			[" Noite na Boate Eclipse — $150", "v21_encontro_boate:" + id_pers],
			[" Passeio no Lago Mead — $80", "v21_encontro_lago:" + id_pers],
			["Deixa para depois", "fechar"],
		])
		return
	var resultado := EstadoJogo.interagir_personagem(id_pers, acao)
	atualizar_hud()
	aplicar_ciclo_dia_noite()
	if acao in ["intimidade", "noite_romantica_casa"] and resultado.contains("tela escurece"):
		fade_intimidade(EstadoJogo.nome_personagem(id_pers).to_upper(), resultado)
		return
	mostrar_dialogo(EstadoJogo.nome_personagem(id_pers).to_upper(), resultado, opcoes_personagem_vida(id_pers) if id_pers != "luna" else [["Continuar conversando", "luna_livre"], ["Até logo", "fechar"]])


func fade_intimidade(nome: String, texto: String) -> void:
	# Intimidade adulta com consentimento: a tela escurece, nada grafico.
	if fade_retangulo == null:
		fade_retangulo = ColorRect.new()
		fade_retangulo.set_anchors_preset(Control.PRESET_FULL_RECT)
		fade_retangulo.color = Color(0, 0, 0, 0)
		fade_retangulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		camada_ui.add_child(fade_retangulo)
	dialogo_painel.visible = false
	var tween := create_tween()
	tween.tween_property(fade_retangulo, "color:a", 1.0, 0.9)
	tween.tween_interval(1.2)
	tween.tween_callback(func() -> void:
		mostrar_dialogo(nome, texto, [[" Bom dia...", "fechar"]]))
	tween.tween_property(fade_retangulo, "color:a", 0.0, 0.9)


func abrir_evento_vida() -> void:
	var ev := EstadoJogo.evento_vida_disponivel()
	if ev.is_empty():
		aviso.text = "Nenhum evento de vida agora. Continue vivendo: dinheiro, romance e reputação chamam a história."
		return
	var opcoes_ev: Array = []
	for i in range((ev["opcoes"] as Array).size()):
		opcoes_ev.append([str(ev["opcoes"][i]), "v21ev_" + str(ev["id"]) + ":" + str(i)])
	mostrar_dialogo(" " + str(ev["titulo"]).to_upper() + " — " + str(ev["quem"]), str(ev["texto"]), opcoes_ev)



# ================= NEGOCIOS PROPRIOS (v23): aba do celular =================
func mostrar_aba_negocios() -> void:
	celular_texto.text = EstadoJogo.texto_negocios()
	if not EstadoJogo.negocio_evento_pendente.is_empty():
		var ev: Dictionary = EstadoJogo.negocio_evento_pendente
		celular_texto.text += "\n\n DECISÃO DE DONO: " + str(ev["titulo"]) + "\n" + str(ev["texto"])
		var opcoes_ev: Array = ev["opcoes"]
		for i in range(opcoes_ev.size()):
			var idx_ev := i
			botao_celular("▶ " + str(opcoes_ev[i]), func() -> void:
				aviso.text = EstadoJogo.resolver_evento_negocio(idx_ev)
				mostrar_aba_celular("negocios")
				atualizar_hud())
	for chave_variante in EstadoJogo.negocios.keys():
		var chave := str(chave_variante)
		var nome := EstadoJogo.nome_negocio(chave)
		botao_celular(" Entrar em " + nome + " (seu negócio)", func() -> void:
			EstadoJogo.local_atual = chave
			EstadoJogo.salvar()
			get_tree().change_scene_to_file("res://scenes/interior3d.tscn"))
		botao_celular(" Retirar $500 do caixa de " + nome, func() -> void:
			aviso.text = EstadoJogo.movimentar_caixa_negocio(chave, 500)
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Investir $500 em " + nome, func() -> void:
			aviso.text = EstadoJogo.movimentar_caixa_negocio(chave, -500)
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Preços +10% em " + nome, func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "preco", 0.10)
			mostrar_aba_celular("negocios"))
		botao_celular(" Preços -10% em " + nome, func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "preco", -0.10)
			mostrar_aba_celular("negocios"))
		botao_celular("⭐ Qualidade +12 em " + nome + " ($400)", func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "qualidade", 0.0)
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Marketing +1 em " + nome, func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "marketing", 1.0)
			mostrar_aba_celular("negocios"))
		botao_celular(" Marketing -1 em " + nome, func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "marketing", -1.0)
			mostrar_aba_celular("negocios"))
		botao_celular(" Mudar horário de " + nome, func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "horario", 0.0)
			mostrar_aba_celular("negocios"))
		botao_celular(" Repor estoque de " + nome + " ($500)", func() -> void:
			aviso.text = EstadoJogo.ajustar_negocio(chave, "estoque", 0.0)
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular("‍‍ Contratar funcionário para " + nome, func() -> void:
			aviso.text = EstadoJogo.contratar_funcionario(chave)
			mostrar_aba_celular("negocios"))
		botao_celular(" Demitir o mais fraco de " + nome, func() -> void:
			aviso.text = EstadoJogo.demitir_funcionario(chave)
			mostrar_aba_celular("negocios"))
		botao_celular(" Reformar " + nome, func() -> void:
			aviso.text = EstadoJogo.reformar_negocio(chave)
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Vender " + nome, func() -> void:
			aviso.text = EstadoJogo.vender_negocio(chave)
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Fechar " + nome, func() -> void:
			aviso.text = EstadoJogo.fechar_negocio(chave)
			mostrar_aba_celular("negocios")
			atualizar_hud())
	celular_texto.text += "\n\n" + EstadoJogo.texto_catalogo_negocios()
	for base_variante in EstadoJogo.CATALOGO_NEGOCIOS.keys():
		var base := str(base_variante)
		var cat: Dictionary = EstadoJogo.CATALOGO_NEGOCIOS[base]
		botao_celular(" Comprar " + str(cat["nome"]) + " à vista ($" + str(int(cat["preco"])) + ")", func() -> void:
			aviso.text = EstadoJogo.comprar_negocio(base, "vista")
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Financiar " + str(cat["nome"]) + " (entrada $" + str(int(round(float(int(cat["preco"])) * 0.25))) + ")", func() -> void:
			aviso.text = EstadoJogo.comprar_negocio(base, "financiado")
			mostrar_aba_celular("negocios")
			atualizar_hud())
		botao_celular(" Arrendar " + str(cat["nome"]) + " ($" + str(int(round(float(int(cat["preco"])) * 0.10))) + ")", func() -> void:
			aviso.text = EstadoJogo.comprar_negocio(base, "arrendar")
			mostrar_aba_celular("negocios")
			atualizar_hud())

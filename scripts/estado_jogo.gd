extends Node

var dinheiro: int = 2500
var estilo: int = 10
var reputacao: int = 5
var energia: int = 100
var roupa: String = "Terno preto"
var carro: String = "Nenhum"
var cor_roupa: Color = Color(0.08, 0.08, 0.12)
var escolhas: Array = []
var carros: Array = []
var carro_cor: Color = Color(0.75, 0.08, 0.45)
var carro_velocidade: int = 760
var carro_tipo: String = "esportivo"
var teste_ativo: bool = false
var teste_tempo: float = 0.0
var backup_carro: Dictionary = {}
var roupas: Array = ["Terno preto"]
var dia: int = 1
var hora: float = 20.0
var missao: int = 0
var local_atual: String = ""
var retorno_local: String = ""
var apostas: int = 0
var trabalhos: int = 0
# Capitulo 1 da historia (versao 11)
var hist_etapa: int = 0
var afinidade: int = 0
var hist_roupas_base: int = 1
var hist_flags: Dictionary = {}
# Cidade Viva mecanica (versao 15): relogio, eventos, missoes, mensagens
var cv_eventos: Array = []
var cv_eventos_dia: int = 0
var cv_missao_ativa: Dictionary = {}
var cv_missoes_concluidas: int = 0
var cv_mensagens: Array = []
var cv_msg_flags: Dictionary = {}
var cv_notificacoes: Array = []
var cv_desmaios: int = 0
var energia_frac: float = 100.0
# Empregos e progressao (versao 16)
var emprego_atual: String = ""
var carreiras: Dictionary = {}
var dia_contratacao: int = 0
var ultimo_dia_turno: int = 0
var faltas: int = 0
var moradia: String = "hotel"
var banco: int = 0
var divida: int = 0
var extrato: Array = []
var ultimo_dia_processado: int = 1
var nivel_vida_conhecido: int = 0
# Dirigir de verdade (versao 17): garagem detalhada por carro
var garagem_detalhes: Dictionary = {}
var corrida_vitorias: int = 0
var corrida_melhor_tempo: float = 0.0
var multas_pagas: int = 0
# Cidade de verdade + cassino/lojas (versao 18)
var fichas: int = 0
var jackpot: int = 5000
var inventario: Dictionary = {}
var celular_nivel: int = 1
var comida_mochila: int = 0
var bike_tipo: String = "" # "", "bike", "ebike"
var bike_pos: Array = [-96.0, -20.0]
var bike_bateria: float = 100.0
var patinete_alugado: bool = false
var patinete_bateria: float = 100.0
var patinete_minutos: float = 0.0
var viagens_transporte: int = 0
# Mais lojas e empregos (versao 19)
var mochila: Dictionary = {}
var fidelidade: Dictionary = {}
var encomendas: Array = []
var plano_academia_ate: int = 0
var ultimo_treino_dia: int = 0
var treinos: int = 0
var presentes_dados: int = 0
var seguro_moradia_ate: int = 0
# Bairros novos / mapa real de Las Vegas (versao 20)
var distritos_visitados: Array = []
var pontos_interesse_dia: Dictionary = {}
var fotos_famosas: Array = []
var voos_feitos: int = 0
# Vida adulta (v21): necessidades, relacionamentos, tracos, diario, regresso
var necessidades: Dictionary = {"fome": 80.0, "higiene": 80.0, "diversao": 70.0, "social": 70.0, "conforto": 75.0}
var relacionamentos: Dictionary = {}
var tracos: Dictionary = {"charmoso": 0, "apostador": 0, "trabalhador": 0, "generoso": 0, "ambicioso": 0}
var diario_vida: Array = []
var escandalo_ate_dia: int = 0
var barrado_ate_dia: int = 0
var divida_agiota: int = 0
var dias_em_divida: int = 0
var falencias: int = 0
var eventos_vida_dia: Dictionary = {}
var ultimo_aviso_evento_vida: int = 0
var intimidades: int = 0
# Vida adulta aprofundada (v22)
var moveis_casa: Dictionary = {}
var limpeza_casa: float = 80.0
var estresse: float = 20.0
var ressaca: float = 0.0
var saude: float = 85.0
var vicio_jogo: float = 0.0
var em_tratamento_vicio: bool = false
var ultimo_checkup_dia: int = 0
var agenda_foco: String = "equilibrio"
var reputacao_circulos: Dictionary = {"cassino": 5, "boate": 5, "bairro": 5, "ricos": 5}
var fofocas_rede: Array = []
var segredo_risco: int = 0
var dante_influencia: float = 30.0
var meta_vida: String = ""
var meta_concluida: bool = false
var festas_casa: int = 0
var festa_casa_ativa: bool = false
var casamentos: int = 0
var divorcios: int = 0
# Negocios proprios (v23)
var negocios: Dictionary = {}
var negocio_evento_pendente: Dictionary = {}
var negocios_falidos: int = 0
var dante_negocio_rival: bool = false
var ultimo_evento_negocio_dia: int = 0
# Criador de personagem (v26): aparencia salva e aplicada no jogo inteiro
var aparencia: Dictionary = {}
var criador_visto: bool = false

# Desempenho de verdade de cada modelo (arcade): vel_max em m/s no mundo,
# velocimetro mostra km/h de arcade (m/s x 6). Aderencia = grude lateral,
# curva = rapidez de virar. Eletrico gasta bateria em vez de gasolina.
const DESEMPENHO_CARROS := {
	"Aurora City Coupé": {"preco": 1800, "tipo": "esportivo", "vel_max": 25.0, "aceleracao": 9.0, "aderencia": 0.90, "curva": 0.90, "freio": 16.0, "tanque": 45, "consumo": 0.20, "eletrico": false, "perfil": "Ágil e equilibrado, perfeito para aprender a avenida."},
	"Vetor GT Vermelho": {"preco": 4200, "tipo": "esportivo", "vel_max": 32.0, "aceleracao": 13.0, "aderencia": 0.95, "curva": 1.00, "freio": 20.0, "tanque": 55, "consumo": 0.30, "eletrico": false, "perfil": "Superesportivo afiado: acelera forte e gruda na curva."},
	"Maré Conversível": {"preco": 3600, "tipo": "conversivel", "vel_max": 28.0, "aceleracao": 11.0, "aderencia": 0.88, "curva": 0.90, "freio": 18.0, "tanque": 50, "consumo": 0.24, "eletrico": false, "perfil": "Conversível de passeio: rápido sem ser nervoso."},
	"Titan SUV Noir": {"preco": 5200, "tipo": "suv", "vel_max": 26.0, "aceleracao": 8.5, "aderencia": 1.00, "curva": 0.70, "freio": 15.0, "tanque": 70, "consumo": 0.32, "eletrico": false, "perfil": "SUV pesado e estável: vira devagar, mas não sai do chão."},
	"Prata Elétrico S": {"preco": 6100, "tipo": "esportivo", "vel_max": 30.0, "aceleracao": 12.5, "aderencia": 0.95, "curva": 0.95, "freio": 19.0, "tanque": 75, "consumo": 0.18, "eletrico": true, "perfil": "Elétrico silencioso: arrancada instantânea e recarga barata."},
	"Neon Roadster X": {"preco": 7800, "tipo": "conversivel", "vel_max": 34.0, "aceleracao": 14.0, "aderencia": 0.90, "curva": 1.05, "freio": 21.0, "tanque": 48, "consumo": 0.30, "eletrico": false, "perfil": "Roadster da noite: o mais rápido nas curvas fechadas."},
	"Imperador Limousine": {"preco": 9800, "tipo": "limousine", "vel_max": 24.0, "aceleracao": 7.5, "aderencia": 0.92, "curva": 0.55, "freio": 14.0, "tanque": 80, "consumo": 0.34, "eletrico": false, "perfil": "Limousine longa: entrada de estrela, curva de navio."},
	"Falcão Hipercarro": {"preco": 15000, "tipo": "esportivo", "vel_max": 38.0, "aceleracao": 16.0, "aderencia": 0.82, "curva": 1.10, "freio": 23.0, "tanque": 60, "consumo": 0.38, "eletrico": false, "perfil": "Hipercarro nervoso: o mais rápido e o mais fácil de rodar."},
}
const UPGRADES_CARRO := {
	"motor": {"nome": "Motor", "descricao": "+8% velocidade máxima e +10% aceleração por nível"},
	"freio": {"nome": "Freios", "descricao": "+12% força de freio por nível"},
	"pneus": {"nome": "Pneus", "descricao": "+10% aderência e curva por nível"},
	"nitro": {"nome": "Nitro", "descricao": "Impulso com botão; nível maior = tanque e força maiores"},
}
const CUSTO_UPGRADE_BASE := [600, 1200, 2200]

const HORARIOS_LOCAIS := {
	"cassino": [0.0, 24.0],
	"roupas": [9.0, 21.0],
	"carros": [9.0, 19.0],
	"hotel": [0.0, 24.0],
	"boate": [20.0, 4.0],
	"restaurante": [11.0, 23.0],
	"eletronicos": [9.0, 21.0],
	"joalheria": [10.0, 20.0],
	"bicicletas": [8.0, 20.0],
	"mercado": [0.0, 24.0],
	"barbearia": [9.0, 20.0],
	"academia": [6.0, 22.0],
	"farmacia": [0.0, 24.0],
	"floricultura": [8.0, 20.0],
	"livraria": [9.0, 21.0],
	"oficina": [8.0, 19.0],
	"imobiliaria": [9.0, 19.0],
}
const NOMES_LOCAIS := {
	"cassino": "Cassino Neon", "roupas": "Loja de Roupas", "carros": "Concessionária",
	"hotel": "Hotel Aurora", "boate": "Boate Eclipse", "restaurante": "Restaurante Luxo",
	"praca": "Praça da Fonte Neon", "avenida": "Avenida Neon",
	"eletronicos": "Neon Tech Eletrônicos", "joalheria": "Joalheria Aurora",
	"bicicletas": "Pedal Neon Bikes", "mercado": "Mercado 24h da Praça",
	"barbearia": "Barbearia Ônix",
	"academia": "Academia Neon", "farmacia": "Farmácia Vida 24h",
	"floricultura": "Floricultura Lírio", "livraria": "Livraria & Música Página",
	"oficina": "Oficina & Lava-Car Neon", "imobiliaria": "Imobiliária Aurora",
	"downtown": "Downtown / Fremont", "henderson": "Henderson",
	"lago": "Represa e Lago Mead", "aeroporto": "Aeroporto Neon",
	"summerlin": "Summerlin", "nellis": "Autódromo de Nellis",
}
const LOJAS_NOVAS := {
	"eletronicos": [
		{"id": "celular2", "nome": "Celular Neon X2", "preco": 900, "descricao": "Mapa e táxi com 15% de desconto", "estilo": 8},
		{"id": "celular3", "nome": "Celular Neon Ultra", "preco": 2400, "descricao": "Táxi/ônibus com 30% de desconto e avisos premium", "estilo": 16},
		{"id": "fone", "nome": "Fone sem fio premium", "preco": 350, "descricao": "Estilo +6", "estilo": 6},
		{"id": "relogio_smart", "nome": "Relógio inteligente", "preco": 650, "descricao": "Estilo +10", "estilo": 10},
	],
	"joalheria": [
		{"id": "relogio_ouro", "nome": "Relógio de ouro", "preco": 1800, "descricao": "Estilo +22", "estilo": 22},
		{"id": "corrente", "nome": "Corrente de prata", "preco": 700, "descricao": "Estilo +12", "estilo": 12},
		{"id": "anel", "nome": "Anel com pedra neon", "preco": 1200, "descricao": "Estilo +16", "estilo": 16},
		{"id": "oculos_ouro", "nome": "Óculos banhados a ouro", "preco": 950, "descricao": "Estilo +14", "estilo": 14},
	],
	"bicicletas": [
		{"id": "bike", "nome": "Bicicleta tradicional", "preco": 450, "descricao": "Sua, para sempre. Gasta energia ao pedalar", "estilo": 4},
		{"id": "ebike", "nome": "Bicicleta elétrica", "preco": 1600, "descricao": "Mais rápida, bateria recarregável", "estilo": 10},
		{"id": "capacete", "nome": "Capacete neon", "preco": 180, "descricao": "Estilo +5", "estilo": 5},
		{"id": "cadeado", "nome": "Cadeado reforçado", "preco": 90, "descricao": "Estilo +2", "estilo": 2},
	],
	"mercado": [
		{"id": "lanche", "nome": "Lanche para levar", "preco": 35, "descricao": "Guarda na mochila: +30 energia ao comer", "estilo": 0, "tipo": "mochila", "energia": 30, "repetivel": true},
		{"id": "energetico", "nome": "Energético Neon", "preco": 25, "descricao": "Guarda na mochila: +18 energia ao beber", "estilo": 0, "tipo": "mochila", "energia": 18, "repetivel": true},
		{"id": "marmita", "nome": "Marmita completa", "preco": 70, "descricao": "Guarda na mochila: +55 energia ao comer", "estilo": 1, "tipo": "mochila", "energia": 55, "repetivel": true},
	],
	"barbearia": [
		{"id": "corte", "nome": "Corte moderno", "preco": 80, "descricao": "Estilo +8 na hora", "estilo": 8, "tipo": "servico", "repetivel": true},
		{"id": "barba", "nome": "Barba desenhada", "preco": 60, "descricao": "Estilo +6 na hora", "estilo": 6, "tipo": "servico", "repetivel": true},
		{"id": "combo_visual", "nome": "Combo visual completo", "preco": 180, "descricao": "Estilo +18 e reputação +3", "estilo": 18, "tipo": "servico", "repetivel": true},
	],
	"academia": [
		{"id": "treino", "nome": "Treino do dia", "preco": 60, "descricao": "1x por dia: estilo +3, reputação +1, energia -15 (grátis com plano)", "estilo": 0, "tipo": "servico", "repetivel": true},
		{"id": "plano_academia", "nome": "Plano mensal da academia", "preco": 600, "descricao": "30 dias de treino grátis", "estilo": 4, "tipo": "servico", "repetivel": true},
		{"id": "roupa_treino", "nome": "Roupa de treino neon", "preco": 320, "descricao": "Estilo +8", "estilo": 8},
		{"id": "proteina", "nome": "Shake de proteína", "preco": 45, "descricao": "Mochila: +45 energia ao beber", "estilo": 0, "tipo": "mochila", "energia": 45, "repetivel": true},
	],
	"farmacia": [
		{"id": "vitamina", "nome": "Vitamina completa", "preco": 55, "descricao": "Mochila: +35 energia", "estilo": 0, "tipo": "mochila", "energia": 35, "repetivel": true},
		{"id": "kit_energia", "nome": "Kit energia total", "preco": 120, "descricao": "Mochila: +80 energia", "estilo": 0, "tipo": "mochila", "energia": 80, "repetivel": true},
		{"id": "cha_ervas", "nome": "Chá de ervas da avenida", "preco": 30, "descricao": "Mochila: +20 energia e estilo +1", "estilo": 1, "tipo": "mochila", "energia": 20, "repetivel": true},
		{"id": "protetor_neon", "nome": "Protetor solar neon", "preco": 90, "descricao": "Estilo +4, pele de estrela", "estilo": 4},
	],
	"floricultura": [
		{"id": "buque", "nome": "Buquê de rosas neon", "preco": 120, "descricao": "Presente: Luna afinidade +2 (ou reputação +2 com pedestre)", "estilo": 2, "tipo": "presente", "afinidade": 2, "repetivel": true},
		{"id": "orquidea", "nome": "Orquídea Aurora", "preco": 260, "descricao": "Presente fino: Luna afinidade +3", "estilo": 4, "tipo": "presente", "afinidade": 3, "repetivel": true},
		{"id": "cesta_presente", "nome": "Cesta presente luxo", "preco": 450, "descricao": "Presente inesquecível: Luna afinidade +4", "estilo": 6, "tipo": "presente", "afinidade": 4, "repetivel": true},
		{"id": "planta_casa", "nome": "Planta para casa", "preco": 200, "descricao": "Estilo +8 (precisa de apartamento/cobertura)", "estilo": 8},
	],
	"livraria": [
		{"id": "livro_cidade", "nome": "Livro: Segredos da Avenida", "preco": 140, "descricao": "Estilo +8, reputação +3", "estilo": 8},
		{"id": "vinil_neon", "nome": "Vinil clássico da Strip", "preco": 380, "descricao": "Estilo +12", "estilo": 12},
		{"id": "violao", "nome": "Violão acústico", "preco": 900, "descricao": "Estilo +20, reputação +5", "estilo": 20},
		{"id": "caderno", "nome": "Caderno de ideias", "preco": 60, "descricao": "Estilo +2, reputação +1", "estilo": 2, "tipo": "servico", "repetivel": true},
	],
	"oficina": [
		{"id": "revisao_bike", "nome": "Revisão completa da bike/e-bike", "preco": 120, "descricao": "Bateria cheia e estilo +2", "estilo": 2, "tipo": "servico", "repetivel": true},
		{"id": "lavagem_carro", "nome": "Lavagem e enceramento do carro", "preco": 150, "descricao": "Estilo +4, reputação +1, dano -5", "estilo": 4, "tipo": "servico", "repetivel": true},
		{"id": "alinhamento", "nome": "Alinhamento e funilaria leve", "preco": 400, "descricao": "Repara 25 de dano do carro ativo", "estilo": 0, "tipo": "servico", "repetivel": true},
		{"id": "recarga_patinete", "nome": "Recarga rápida de patinete", "preco": 25, "descricao": "Bateria do patinete alugado cheia", "estilo": 0, "tipo": "servico", "repetivel": true},
	],
	"imobiliaria": [
		{"id": "avaliacao_imovel", "nome": "Avaliação e consultoria de imóvel", "preco": 300, "descricao": "Reputação +3, estilo +3 e mapa de moradias", "estilo": 3},
		{"id": "seguro_moradia", "nome": "Seguro moradia (28 dias)", "preco": 500, "descricao": "Contas semanais da moradia 20% mais baratas", "estilo": 2, "tipo": "servico", "repetivel": true},
		{"id": "decoracao_casa", "nome": "Decoração neon para casa", "preco": 800, "descricao": "Estilo +14 (apartamento/cobertura)", "estilo": 14},
		{"id": "quadro_cidade", "nome": "Quadro da avenida à noite", "preco": 650, "descricao": "Estilo +10", "estilo": 10},
	],
}


func _ready() -> void:
	carregar()


func registrar_escolha(texto: String) -> void:
	escolhas.append(texto)
	registrar_diario(texto)
	salvar()


func salvar() -> void:
	var dados := {
		"dinheiro": dinheiro,
		"estilo": estilo,
		"reputacao": reputacao,
		"energia": energia,
		"roupa": roupa,
		"carro": carro,
		"cor_roupa": cor_roupa.to_html(),
		"escolhas": escolhas,
		"roupas": roupas,
		"dia": dia,
		"hora": hora,
		"missao": missao,
		"apostas": apostas,
		"trabalhos": trabalhos,
		"carros": carros,
		"carro_cor": carro_cor.to_html(),
		"carro_velocidade": carro_velocidade,
		"carro_tipo": carro_tipo,
		"hist_etapa": hist_etapa,
		"afinidade": afinidade,
		"hist_roupas_base": hist_roupas_base,
		"hist_flags": hist_flags,
		"cv_eventos": cv_eventos,
		"cv_eventos_dia": cv_eventos_dia,
		"cv_missao_ativa": cv_missao_ativa,
		"cv_missoes_concluidas": cv_missoes_concluidas,
		"cv_mensagens": cv_mensagens,
		"cv_msg_flags": cv_msg_flags,
		"cv_desmaios": cv_desmaios,
		"energia_frac": energia_frac,
		"emprego_atual": emprego_atual,
		"carreiras": carreiras,
		"dia_contratacao": dia_contratacao,
		"ultimo_dia_turno": ultimo_dia_turno,
		"faltas": faltas,
		"moradia": moradia,
		"banco": banco,
		"divida": divida,
		"extrato": extrato,
		"ultimo_dia_processado": ultimo_dia_processado,
		"nivel_vida_conhecido": nivel_vida_conhecido,
		"garagem_detalhes": garagem_detalhes,
		"corrida_vitorias": corrida_vitorias,
		"corrida_melhor_tempo": corrida_melhor_tempo,
		"multas_pagas": multas_pagas,
		"fichas": fichas, "jackpot": jackpot, "inventario": inventario,
		"celular_nivel": celular_nivel, "comida_mochila": comida_mochila,
		"bike_tipo": bike_tipo, "bike_pos": bike_pos, "bike_bateria": bike_bateria,
		"patinete_alugado": patinete_alugado, "patinete_bateria": patinete_bateria,
		"patinete_minutos": patinete_minutos, "viagens_transporte": viagens_transporte,
		"mochila": mochila, "fidelidade": fidelidade, "encomendas": encomendas,
		"plano_academia_ate": plano_academia_ate, "ultimo_treino_dia": ultimo_treino_dia,
		"treinos": treinos, "presentes_dados": presentes_dados, "seguro_moradia_ate": seguro_moradia_ate,
		"distritos_visitados": distritos_visitados, "pontos_interesse_dia": pontos_interesse_dia,
		"fotos_famosas": fotos_famosas, "voos_feitos": voos_feitos,
		"necessidades": necessidades, "relacionamentos": relacionamentos, "tracos": tracos,
		"diario_vida": diario_vida, "escandalo_ate_dia": escandalo_ate_dia,
		"barrado_ate_dia": barrado_ate_dia, "divida_agiota": divida_agiota,
		"dias_em_divida": dias_em_divida, "falencias": falencias,
		"eventos_vida_dia": eventos_vida_dia, "ultimo_aviso_evento_vida": ultimo_aviso_evento_vida,
		"intimidades": intimidades,
		"moveis_casa": moveis_casa, "limpeza_casa": limpeza_casa, "estresse": estresse,
		"ressaca": ressaca, "saude": saude, "vicio_jogo": vicio_jogo,
		"em_tratamento_vicio": em_tratamento_vicio, "ultimo_checkup_dia": ultimo_checkup_dia,
		"agenda_foco": agenda_foco, "reputacao_circulos": reputacao_circulos,
		"fofocas_rede": fofocas_rede, "segredo_risco": segredo_risco,
		"dante_influencia": dante_influencia, "meta_vida": meta_vida,
		"meta_concluida": meta_concluida, "festas_casa": festas_casa,
		"festa_casa_ativa": festa_casa_ativa, "casamentos": casamentos, "divorcios": divorcios,
		"negocios": negocios, "negocio_evento_pendente": negocio_evento_pendente,
		"negocios_falidos": negocios_falidos, "dante_negocio_rival": dante_negocio_rival,
		"ultimo_evento_negocio_dia": ultimo_evento_negocio_dia,
		"aparencia": aparencia, "criador_visto": criador_visto,
	}
	var arquivo := FileAccess.open("user://save_las_vegas.json", FileAccess.WRITE)
	if arquivo:
		arquivo.store_string(JSON.stringify(dados))


func carregar() -> void:
	if not FileAccess.file_exists("user://save_las_vegas.json"):
		return
	var arquivo := FileAccess.open("user://save_las_vegas.json", FileAccess.READ)
	if not arquivo:
		return
	var dados = JSON.parse_string(arquivo.get_as_text())
	if typeof(dados) != TYPE_DICTIONARY:
		return
	dinheiro = int(dados.get("dinheiro", dinheiro))
	estilo = int(dados.get("estilo", estilo))
	reputacao = int(dados.get("reputacao", reputacao))
	energia = int(dados.get("energia", energia))
	roupa = str(dados.get("roupa", roupa))
	carro = str(dados.get("carro", carro))
	cor_roupa = Color.html(str(dados.get("cor_roupa", "14141f")))
	escolhas = dados.get("escolhas", [])
	carros = dados.get("carros", [])
	carro_cor = Color.html(str(dados.get("carro_cor", "bf1473")))
	carro_velocidade = int(dados.get("carro_velocidade", 760))
	carro_tipo = str(dados.get("carro_tipo", "esportivo"))
	roupas = dados.get("roupas", ["Terno preto"])
	dia = int(dados.get("dia", 1))
	hora = float(dados.get("hora", 20.0))
	missao = int(dados.get("missao", 0))
	apostas = int(dados.get("apostas", 0))
	trabalhos = int(dados.get("trabalhos", 0))
	hist_etapa = int(dados.get("hist_etapa", 0))
	afinidade = clampi(int(dados.get("afinidade", 0)), 0, 10)
	hist_roupas_base = int(dados.get("hist_roupas_base", 1))
	var flags_salvas = dados.get("hist_flags", {})
	hist_flags = flags_salvas if typeof(flags_salvas) == TYPE_DICTIONARY else {}
	var ev_salvos = dados.get("cv_eventos", [])
	cv_eventos = ev_salvos if typeof(ev_salvos) == TYPE_ARRAY else []
	cv_eventos_dia = int(dados.get("cv_eventos_dia", 0))
	var missao_salva = dados.get("cv_missao_ativa", {})
	cv_missao_ativa = missao_salva if typeof(missao_salva) == TYPE_DICTIONARY else {}
	cv_missoes_concluidas = int(dados.get("cv_missoes_concluidas", 0))
	var msg_salvas = dados.get("cv_mensagens", [])
	cv_mensagens = msg_salvas if typeof(msg_salvas) == TYPE_ARRAY else []
	var msg_flags_salvas = dados.get("cv_msg_flags", {})
	cv_msg_flags = msg_flags_salvas if typeof(msg_flags_salvas) == TYPE_DICTIONARY else {}
	cv_desmaios = int(dados.get("cv_desmaios", 0))
	energia_frac = clampf(float(dados.get("energia_frac", float(energia))), 0.0, 100.0)
	energia = int(round(energia_frac))
	emprego_atual = str(dados.get("emprego_atual", ""))
	var carreiras_salvas = dados.get("carreiras", {})
	carreiras = carreiras_salvas if typeof(carreiras_salvas) == TYPE_DICTIONARY else {}
	dia_contratacao = int(dados.get("dia_contratacao", 0))
	ultimo_dia_turno = int(dados.get("ultimo_dia_turno", 0))
	faltas = int(dados.get("faltas", 0))
	moradia = str(dados.get("moradia", "hotel"))
	banco = int(dados.get("banco", 0))
	divida = int(dados.get("divida", 0))
	var extrato_salvo = dados.get("extrato", [])
	extrato = extrato_salvo if typeof(extrato_salvo) == TYPE_ARRAY else []
	ultimo_dia_processado = int(dados.get("ultimo_dia_processado", dia))
	nivel_vida_conhecido = int(dados.get("nivel_vida_conhecido", 0))
	var garagem_salva = dados.get("garagem_detalhes", {})
	garagem_detalhes = garagem_salva if typeof(garagem_salva) == TYPE_DICTIONARY else {}
	corrida_vitorias = int(dados.get("corrida_vitorias", 0))
	corrida_melhor_tempo = float(dados.get("corrida_melhor_tempo", 0.0))
	multas_pagas = int(dados.get("multas_pagas", 0))
	fichas = int(dados.get("fichas", 0))
	jackpot = int(dados.get("jackpot", 5000))
	var inv_salvo = dados.get("inventario", {})
	inventario = inv_salvo if typeof(inv_salvo) == TYPE_DICTIONARY else {}
	celular_nivel = int(dados.get("celular_nivel", 1))
	comida_mochila = int(dados.get("comida_mochila", 0))
	bike_tipo = str(dados.get("bike_tipo", ""))
	var bp_salva = dados.get("bike_pos", [-96.0, -20.0])
	bike_pos = bp_salva if typeof(bp_salva) == TYPE_ARRAY and bp_salva.size() >= 2 else [-96.0, -20.0]
	bike_bateria = clampf(float(dados.get("bike_bateria", 100.0)), 0.0, 100.0)
	patinete_alugado = bool(dados.get("patinete_alugado", false))
	patinete_bateria = clampf(float(dados.get("patinete_bateria", 100.0)), 0.0, 100.0)
	patinete_minutos = float(dados.get("patinete_minutos", 0.0))
	viagens_transporte = int(dados.get("viagens_transporte", 0))
	var mochila_salva = dados.get("mochila", {})
	mochila = mochila_salva if typeof(mochila_salva) == TYPE_DICTIONARY else {}
	var fidelidade_salva = dados.get("fidelidade", {})
	fidelidade = fidelidade_salva if typeof(fidelidade_salva) == TYPE_DICTIONARY else {}
	var encomendas_salvas = dados.get("encomendas", [])
	encomendas = encomendas_salvas if typeof(encomendas_salvas) == TYPE_ARRAY else []
	plano_academia_ate = int(dados.get("plano_academia_ate", 0))
	ultimo_treino_dia = int(dados.get("ultimo_treino_dia", 0))
	treinos = int(dados.get("treinos", 0))
	presentes_dados = int(dados.get("presentes_dados", 0))
	seguro_moradia_ate = int(dados.get("seguro_moradia_ate", 0))
	var distritos_salvos = dados.get("distritos_visitados", [])
	distritos_visitados = distritos_salvos if typeof(distritos_salvos) == TYPE_ARRAY else []
	var pontos_salvos = dados.get("pontos_interesse_dia", {})
	pontos_interesse_dia = pontos_salvos if typeof(pontos_salvos) == TYPE_DICTIONARY else {}
	var fotos_salvas = dados.get("fotos_famosas", [])
	fotos_famosas = fotos_salvas if typeof(fotos_salvas) == TYPE_ARRAY else []
	voos_feitos = int(dados.get("voos_feitos", 0))
	var nec_salvas = dados.get("necessidades", {})
	if typeof(nec_salvas) == TYPE_DICTIONARY:
		for chave_nec in necessidades:
			necessidades[chave_nec] = clampf(float(nec_salvas.get(chave_nec, necessidades[chave_nec])), 0.0, 100.0)
	var rel_salvos = dados.get("relacionamentos", {})
	relacionamentos = rel_salvos if typeof(rel_salvos) == TYPE_DICTIONARY else {}
	var tracos_salvos = dados.get("tracos", {})
	if typeof(tracos_salvos) == TYPE_DICTIONARY:
		for chave_traco in tracos:
			tracos[chave_traco] = clampi(int(tracos_salvos.get(chave_traco, 0)), 0, 100)
	var diario_salvo = dados.get("diario_vida", [])
	diario_vida = diario_salvo if typeof(diario_salvo) == TYPE_ARRAY else []
	escandalo_ate_dia = int(dados.get("escandalo_ate_dia", 0))
	barrado_ate_dia = int(dados.get("barrado_ate_dia", 0))
	divida_agiota = int(dados.get("divida_agiota", 0))
	dias_em_divida = int(dados.get("dias_em_divida", 0))
	falencias = int(dados.get("falencias", 0))
	var ev_vida_salvos = dados.get("eventos_vida_dia", {})
	eventos_vida_dia = ev_vida_salvos if typeof(ev_vida_salvos) == TYPE_DICTIONARY else {}
	ultimo_aviso_evento_vida = int(dados.get("ultimo_aviso_evento_vida", 0))
	intimidades = int(dados.get("intimidades", 0))
	var moveis_salvos = dados.get("moveis_casa", {})
	moveis_casa = moveis_salvos if typeof(moveis_salvos) == TYPE_DICTIONARY else {}
	limpeza_casa = clampf(float(dados.get("limpeza_casa", 80.0)), 0.0, 100.0)
	estresse = clampf(float(dados.get("estresse", 20.0)), 0.0, 100.0)
	ressaca = clampf(float(dados.get("ressaca", 0.0)), 0.0, 100.0)
	saude = clampf(float(dados.get("saude", 85.0)), 0.0, 100.0)
	vicio_jogo = clampf(float(dados.get("vicio_jogo", 0.0)), 0.0, 100.0)
	em_tratamento_vicio = bool(dados.get("em_tratamento_vicio", false))
	ultimo_checkup_dia = int(dados.get("ultimo_checkup_dia", 0))
	agenda_foco = str(dados.get("agenda_foco", "equilibrio"))
	var circulos_salvos = dados.get("reputacao_circulos", {})
	if typeof(circulos_salvos) == TYPE_DICTIONARY:
		for chave_circ in reputacao_circulos:
			reputacao_circulos[chave_circ] = clampi(int(circulos_salvos.get(chave_circ, 5)), -60, 300)
	var fofocas_salvas = dados.get("fofocas_rede", [])
	fofocas_rede = fofocas_salvas if typeof(fofocas_salvas) == TYPE_ARRAY else []
	segredo_risco = clampi(int(dados.get("segredo_risco", 0)), 0, 100)
	dante_influencia = clampf(float(dados.get("dante_influencia", 30.0)), 0.0, 100.0)
	meta_vida = str(dados.get("meta_vida", ""))
	meta_concluida = bool(dados.get("meta_concluida", false))
	festas_casa = int(dados.get("festas_casa", 0))
	festa_casa_ativa = bool(dados.get("festa_casa_ativa", false))
	casamentos = int(dados.get("casamentos", 0))
	divorcios = int(dados.get("divorcios", 0))
	var negocios_salvos = dados.get("negocios", {})
	negocios = negocios_salvos if typeof(negocios_salvos) == TYPE_DICTIONARY else {}
	var ev_neg_salvo = dados.get("negocio_evento_pendente", {})
	negocio_evento_pendente = ev_neg_salvo if typeof(ev_neg_salvo) == TYPE_DICTIONARY else {}
	negocios_falidos = int(dados.get("negocios_falidos", 0))
	dante_negocio_rival = bool(dados.get("dante_negocio_rival", false))
	ultimo_evento_negocio_dia = int(dados.get("ultimo_evento_negocio_dia", 0))
	var aparencia_salva = dados.get("aparencia", {})
	aparencia = aparencia_salva if typeof(aparencia_salva) == TYPE_DICTIONARY else {}
	criador_visto = bool(dados.get("criador_visto", false))
	# Migracao v20: posicao salva fora do vale novo volta para dentro do mapa
	bike_pos = [clampf(float(bike_pos[0]), -320.0, 455.0), clampf(float(bike_pos[1]), -290.0, 390.0)]
	if mochila.is_empty() and comida_mochila > 0:
		mochila["lanche"] = comida_mochila
	sincronizar_garagem()


func texto_hora() -> String:
	var h := int(hora) % 24
	var m := int((hora - floor(hora)) * 60.0)
	return "Dia " + str(dia) + " • " + "%02d:%02d" % [h, m]


func avancar_tempo(horas: float) -> void:
	hora += horas
	while hora >= 24.0:
		hora -= 24.0
		dia += 1


func texto_missao() -> String:
	match missao:
		0:
			return "Missão: compre uma roupa nova na loja"
		1:
			return "Missão: faça contatos na boate (reputação 15)"
		2:
			return "Missão: compre seu primeiro carro"
		3:
			return "Missão: aposte uma vez no cassino"
		4:
			return "Missão: jante no restaurante"
		5:
			return "Missão: descanse no hotel"
		6:
			return "Missão: chegue a 100 de estilo"
		_:
			return "Missão: viva como uma lenda de Las Vegas"


func verificar_missao() -> String:
	var concluida := false
	match missao:
		0:
			concluida = roupas.size() > 1
		1:
			concluida = reputacao >= 15
		2:
			concluida = carros.size() > 0
		3:
			concluida = apostas > 0
		4:
			concluida = escolhas.has("Jantou no restaurante")
		5:
			concluida = escolhas.has("Descansou no hotel")
		6:
			concluida = estilo >= 100
	if concluida and missao < 7:
		missao += 1
		dinheiro += 250
		salvar()
		return " Missão concluída! Bônus de $250. " + texto_missao() + "."
	return ""


func coracoes() -> String:
	var cheios := clampi(afinidade, 0, 10)
	return "♥".repeat(cheios) + "♡".repeat(10 - cheios)


func mudar_afinidade(delta: int) -> void:
	afinidade = clampi(afinidade + delta, 0, 10)
	salvar()


func texto_objetivo_historia() -> String:
	match hist_etapa:
		0:
			return "Cap. 1: fale com a moça de blusa verde na avenida"
		1:
			return "Cap. 1: compre uma roupa nova na Loja de Roupas"
		2:
			return "Cap. 1: mostre o visual novo para a Luna"
		3:
			return "Cap. 1: fale com a Luna"
		4:
			return "Cap. 1: encontre a Luna no Restaurante Luxo"
		5:
			return "Cap. 1: encontre a Luna na Boate Eclipse"
		6:
			return "Cap. 1: fale com a Luna para fechar a noite"
		_:
			return "Cap. 1 concluído — em breve: torneio de pôquer"


# ================= CIDADE VIVA: MECANICA (v15) =================

func hora_atual() -> float:
	return fposmod(hora, 24.0)


func periodo_do_dia() -> String:
	var h := hora_atual()
	if h >= 5.5 and h < 8.0:
		return "amanhecer"
	if h >= 8.0 and h < 17.5:
		return "dia"
	if h >= 17.5 and h < 20.0:
		return "entardecer"
	if h >= 20.0 or h < 2.0:
		return "noite"
	return "madrugada"


func fator_noite() -> float:
	# 0 = dia claro, 1 = noite neon fechada (transicao suave)
	var h := hora_atual()
	if h >= 20.0 or h < 5.0:
		return 1.0
	if h >= 17.5:
		return (h - 17.5) / 2.5
	if h < 8.0:
		return 1.0 - (h - 5.0) / 3.0
	return 0.0


func local_aberto(id: String) -> bool:
	# A historia nunca trava: se o objetivo atual e naquele local, ele abre.
	if id == "roupas" and hist_etapa == 1:
		return true
	if id == "restaurante" and hist_etapa == 4:
		return true
	if id == "boate" and hist_etapa >= 5 and hist_etapa <= 6:
		return true
	if not HORARIOS_LOCAIS.has(id):
		return true
	var faixa: Array = HORARIOS_LOCAIS[id]
	var ini := float(faixa[0])
	var fim := float(faixa[1])
	var h := hora_atual()
	if ini <= fim:
		return h >= ini and h < fim
	return h >= ini or h < fim


func texto_horario(id: String) -> String:
	if not HORARIOS_LOCAIS.has(id):
		return "aberto sempre"
	var faixa: Array = HORARIOS_LOCAIS[id]
	if float(faixa[0]) == 0.0 and float(faixa[1]) == 24.0:
		return "aberto 24h"
	return "abre às %02d:00, fecha às %02d:00" % [int(faixa[0]), int(faixa[1]) % 24]


func gerar_eventos_do_dia() -> void:
	if cv_eventos_dia == dia and not cv_eventos.is_empty():
		return
	cv_eventos_dia = dia
	# Pool de 5 tipos; 3 acontecem por dia, girando conforme o dia
	var pool := [
		{"id": "liquidacao", "nome": "Liquidação na Loja de Roupas", "local": "roupas", "inicio": 14.0, "fim": 18.0,
			"descricao": "40% de desconto em todas as roupas."},
		{"id": "corrida", "nome": "Corrida de rua na Avenida", "local": "avenida", "inicio": 19.0, "fim": 20.5,
			"descricao": "Corra você mesmo contra 3 carros ou aposte $100 no rosa/azul."},
		{"id": "show", "nome": "Show na Praça da Fonte", "local": "praca", "inicio": 20.0, "fim": 22.0,
			"descricao": "Música ao vivo junto à fonte. Reputação +8 e estilo +5."},
		{"id": "fichas", "nome": "Noite de fichas dobradas", "local": "cassino", "inicio": 21.0, "fim": 23.5,
			"descricao": "Prêmios do pôquer e da roleta em dobro."},
		{"id": "vip", "nome": "Festa VIP na Boate Eclipse", "local": "boate", "inicio": 23.0, "fim": 25.0,
			"descricao": "Só para reputação 25+. Reputação +15 e estilo +10."},
		{"id": "show_fremont", "nome": "Show de luzes da Fremont", "local": "downtown", "inicio": 21.0, "fim": 23.0,
			"descricao": "O teto de luzes de Downtown acende. Reputação +6 e estilo +4."},
		{"id": "por_do_sol", "nome": "Pôr do sol na represa", "local": "lago", "inicio": 17.5, "fim": 19.5,
			"descricao": "O sol se põe sobre o Lago Mead. Estilo +6 e reputação +4."},
		{"id": "feira_henderson", "nome": "Feira de Henderson", "local": "henderson", "inicio": 10.0, "fim": 14.0,
			"descricao": "Feira da cidade vizinha, junto ao lago. Reputação +5 e estilo +3."},
	]
	cv_eventos = []
	for i in range(3):
		var ev: Dictionary = pool[(dia + i * 3) % pool.size()].duplicate()
		ev["dia"] = dia
		ev["participado"] = false
		ev["anunciado"] = false
		cv_eventos.append(ev)
	salvar()


func evento_ativo(ev: Dictionary) -> bool:
	# fim pode passar de 24 (festa VIP ate 01:00 do dia seguinte)
	var agora := hora_atual()
	if int(ev.get("dia", dia)) == dia:
		return agora >= float(ev["inicio"]) and agora < minf(float(ev["fim"]), 24.0)
	if int(ev.get("dia", dia)) == dia - 1 and float(ev["fim"]) > 24.0:
		return agora < float(ev["fim"]) - 24.0
	return false


func eventos_ativos_agora() -> Array:
	gerar_eventos_do_dia()
	var lista: Array = []
	for ev in cv_eventos:
		if evento_ativo(ev):
			lista.append(ev)
	return lista


func evento_ativo_no_local(local: String) -> Dictionary:
	for ev in eventos_ativos_agora():
		if str(ev["local"]) == local:
			return ev
	return {}


func participar_evento(id: String, aposta_corrida: String = "") -> String:
	gerar_eventos_do_dia()
	for ev in cv_eventos:
		if str(ev["id"]) != id:
			continue
		if bool(ev["participado"]):
			return "Você já participou de " + str(ev["nome"]) + " hoje."
		if not evento_ativo(ev):
			return str(ev["nome"]) + " acontece das %02d:00 às %02d:00." % [int(ev["inicio"]), int(ev["fim"]) % 24]
		match id:
			"show":
				ev["participado"] = true
				reputacao += 8
				estilo += 5
				gastar_energia(8.0)
				ajustar_necessidade("diversao", 45.0)
				ajustar_necessidade("social", 30.0)
				registrar_escolha("Curtiu o show na Praça da Fonte")
				return "Que show! A praça inteira cantando junto. Reputação +8, estilo +5."
			"vip":
				if esta_barrado():
					return "Barrado! Depois do escândalo, a Boate Eclipse não te deixa entrar na festa VIP até o dia " + str(barrado_ate_dia + 1) + ". Recupere a reputação com boas ações."
				if reputacao < 25 and nivel_vida() < 2:
					return "O segurança barrou: festa VIP pede reputação 25+ ou nível Respeitado (reputação atual: " + str(reputacao) + "). Faça vida social e volte."
				ev["participado"] = true
				reputacao += 15
				estilo += 10
				gastar_energia(12.0)
				ajustar_necessidade("diversao", 60.0)
				ajustar_necessidade("social", 45.0)
				registrar_escolha("Entrou na festa VIP da Boate Eclipse")
				return "Festa VIP! Champanhe, contatos e olhares. Reputação +15, estilo +10."
			"corrida":
				if aposta_corrida == "":
					return "A corrida vai largar! Aposte $100: carro rosa ou carro azul?"
				if dinheiro < 100:
					return "Você precisa de $100 para apostar na corrida."
				ev["participado"] = true
				dinheiro -= 100
				registrar_transacao("Aposta na corrida de rua", -100)
				gastar_energia(4.0)
				var vencedor := "rosa" if randf() < 0.5 else "azul"
				if aposta_corrida == vencedor:
					dinheiro += 250
					registrar_transacao("Prêmio da corrida de rua", 250)
					reputacao += 5
					registrar_escolha("Acertou a aposta na corrida de rua")
					salvar()
					return "O carro " + vencedor + " venceu por um focinho! Você ganhou $250 e reputação +5."
				registrar_escolha("Perdeu a aposta na corrida de rua")
				salvar()
				return "O carro " + vencedor + " venceu. Seus $100 foram embora com a fumaça dos pneus."
			"fichas":
				ev["participado"] = true
				salvar()
				return "Fichas dobradas ativadas: prêmios do cassino em dobro até às 23:30!"
			"liquidacao":
				ev["participado"] = true
				salvar()
				return "Liquidação valendo: 40% de desconto nas roupas até às 18:00!"
			"show_fremont":
				ev["participado"] = true
				reputacao += 6
				estilo += 4
				gastar_energia(6.0)
				registrar_escolha("Viu o show de luzes da Fremont em Downtown")
				return "O teto da Fremont explodiu em cores! Reputação +6, estilo +4."
			"por_do_sol":
				ev["participado"] = true
				estilo += 6
				reputacao += 4
				gastar_energia(4.0)
				registrar_escolha("Viu o pôr do sol na represa do Lago Mead")
				return "O lago inteiro virou ouro. Estilo +6, reputação +4."
			"feira_henderson":
				ev["participado"] = true
				reputacao += 5
				estilo += 3
				gastar_energia(5.0)
				registrar_escolha("Passeou na feira de Henderson")
				return "Feira de Henderson: comida boa e gente acolhedora. Reputação +5, estilo +3."
	return "Evento não encontrado."


func gastar_energia(quantidade: float) -> void:
	energia_frac = clampf(energia_frac - quantidade, 0.0, 100.0)
	energia = int(round(energia_frac))


func recuperar_energia(quantidade: float) -> void:
	energia_frac = clampf(energia_frac + quantidade, 0.0, 100.0)
	energia = int(round(energia_frac))


func dormir_ate_manha() -> String:
	# Dorme e acorda as 08:00 (mesmo dia se ainda e madrugada, senao dia seguinte)
	if hora_atual() >= 8.0:
		dia += 1
	hora = 8.0
	energia_frac = 100.0
	energia = 100
	ajustar_necessidade("conforto", 55.0 if moradia != "rua" else 10.0)
	ajustar_necessidade("higiene", 25.0 if moradia != "rua" else -15.0)
	ajustar_necessidade("fome", -20.0)
	gerar_eventos_do_dia()
	verificar_mensagens()
	verificar_pendencias_diarias()
	ressaca = clampf(ressaca - 70.0, 0.0, 100.0)
	estresse = clampf(estresse - 22.0, 0.0, 100.0)
	salvar()
	return "Você dormiu e acordou às 08:00 do dia " + str(dia) + ", energia cheia."


func desmaiar() -> String:
	var perda := mini(200, int(dinheiro * 0.1))
	dinheiro = maxi(0, dinheiro - perda)
	if perda > 0:
		registrar_transacao("Desmaio: diária e táxi (banco protegido)", -perda)
	cv_desmaios += 1
	if hora_atual() >= 8.0:
		dia += 1
	hora = 8.0
	energia_frac = 60.0
	energia = 60
	necessidades["conforto"] = 35.0
	necessidades["higiene"] = 40.0
	gerar_eventos_do_dia()
	verificar_pendencias_diarias()
	registrar_escolha("Desmaiou de cansaço e acordou no hotel")
	salvar()
	return "Você desmaiou de cansaço! Acordou no Hotel Aurora às 08:00, energia 60 e -$" + str(perda) + " da diária e do táxi."


func processar_tempo(delta_horas: float, gasto_extra_por_hora: float = 0.0) -> void:
	# Chamado a cada frame pela cidade: relogio, energia, eventos, mensagens
	var dia_antes := dia
	avancar_tempo(delta_horas)
	gastar_energia(delta_horas * (3.0 + gasto_extra_por_hora))
	# Necessidades estilo Sims (v21): caem com o tempo
	ajustar_necessidade("fome", -4.2 * delta_horas)
	ajustar_necessidade("higiene", -2.6 * delta_horas)
	ajustar_necessidade("diversao", -3.0 * delta_horas)
	ajustar_necessidade("social", -2.6 * delta_horas)
	ajustar_necessidade("conforto", -2.0 * delta_horas)
	if float(necessidades["fome"]) <= 0.0:
		gastar_energia(2.5 * delta_horas)
	# v22: ressaca passa, casa suja devagar, conforto tende ao piso da moradia/moveis
	ressaca = clampf(ressaca - 7.0 * delta_horas, 0.0, 100.0)
	limpeza_casa = clampf(limpeza_casa - 0.55 * delta_horas, 0.0, 100.0)
	var piso_conf := piso_conforto_casa()
	if float(necessidades["conforto"]) < piso_conf:
		ajustar_necessidade("conforto", minf(piso_conf - float(necessidades["conforto"]), 2.2 * delta_horas))
	if estresse > 75.0:
		saude = clampf(saude - 0.35 * delta_horas, 0.0, 100.0)
	if dia != dia_antes:
		verificar_pendencias_diarias()
		gerar_eventos_do_dia()
		cv_notificacoes.append("Dia " + str(dia) + " em Las Vegas! Veja os eventos de hoje no celular.")
	gerar_eventos_do_dia()
	for ev in cv_eventos:
		if evento_ativo(ev) and not bool(ev["anunciado"]):
			ev["anunciado"] = true
			cv_notificacoes.append("Começou: " + str(ev["nome"]) + " (" + str(NOMES_LOCAIS.get(str(ev["local"]), ev["local"])) + ", até às %02d:00)" % (int(ev["fim"]) % 24))
			salvar()
	verificar_mensagens()
	if not cv_missao_ativa.is_empty() and float(cv_missao_ativa.get("prazo_horas", 99.0)) < 90.0:
		cv_missao_ativa["prazo_horas"] = float(cv_missao_ativa["prazo_horas"]) - delta_horas
		if float(cv_missao_ativa["prazo_horas"]) <= 0.0:
			var nome_missao := str(cv_missao_ativa.get("nome", "Missão"))
			cv_missao_ativa = {}
			cv_notificacoes.append("⏰ Prazo perdido: " + nome_missao + ". Sem pagamento desta vez.")
			salvar()


# ----- Missoes secundarias (trabalhos da cidade) -----

func ofertas_missao() -> Array:
	var bonus := mini(300, reputacao * 4)
	return [
		{"tipo": "entrega", "nome": "Entrega expressa", "descricao": "Pegue o pacote na Loja de Roupas e entregue no Hotel Aurora dirigindo, em até 2h de jogo.",
			"pagamento": 220 + bonus, "prazo_horas": 4.0, "rep": 3},
		{"tipo": "taxi", "nome": "Corrida de táxi", "descricao": "Busque o passageiro na Praça da Fonte e leve até o Cassino Neon dirigindo, em até 2h de jogo.",
			"pagamento": 200 + bonus, "prazo_horas": 4.0, "rep": 3},
		{"tipo": "panfleto", "nome": "Panfletar para a boate", "descricao": "Converse com 4 pedestres na rua e divulgue a Boate Eclipse. Sem prazo apertado.",
			"pagamento": 150 + bonus, "prazo_horas": 99.0, "rep": 5},
		{"tipo": "foto", "nome": "Fotografar a cidade", "descricao": "Fotografe 3 pontos da cidade (escolha entre Praça, Cassino, Boate, Summerlin e Winchester — chegue perto e aperte INTERAGIR no ponto ).",
			"pagamento": 180 + bonus, "prazo_horas": 99.0, "rep": 2},
		{"tipo": "entrega_distritos", "nome": "Entrega entre distritos", "descricao": "Pegue o pacote na Fremont, em Downtown, e entregue junto ao lago de Henderson dirigindo pela Boulder Highway, em até 6h de jogo.",
			"pagamento": 450 + bonus, "prazo_horas": 6.0, "rep": 5},
		{"tipo": "foto_famosa", "nome": "Pontos famosos do vale", "descricao": "Fotografe 3 pontos famosos: placa de boas-vindas, Downtown/Fremont, aeroporto, lago de Henderson ou a represa do Lago Mead (ponto ).",
			"pagamento": 350 + bonus, "prazo_horas": 99.0, "rep": 4},
		{"tipo": "passeio_lago", "nome": "Passeio ao Lago Mead", "descricao": "Vá até o mirante da represa, no fim da Boulder Highway, e faça o passeio de barco pelo lago.",
			"pagamento": 300 + bonus, "prazo_horas": 99.0, "rep": 4},
	]


func aceitar_missao(tipo: String) -> String:
	if not cv_missao_ativa.is_empty():
		return "Você já tem uma missão ativa: " + str(cv_missao_ativa["nome"]) + ". Termine ou cancele no celular."
	for oferta in ofertas_missao():
		if str(oferta["tipo"]) == tipo:
			cv_missao_ativa = oferta.duplicate()
			cv_missao_ativa["etapa"] = 0
			cv_missao_ativa["progresso"] = 0
			cv_missao_ativa["meta"] = 4 if tipo == "panfleto" else (3 if tipo in ["foto", "foto_famosa"] else 1)
			cv_missao_ativa["fotos"] = []
			salvar()
			return "Missão aceita: " + str(oferta["nome"]) + " — " + texto_objetivo_missao()
	return "Missão não encontrada."


func cancelar_missao() -> String:
	if cv_missao_ativa.is_empty():
		return "Nenhuma missão ativa."
	var nome_missao := str(cv_missao_ativa["nome"])
	cv_missao_ativa = {}
	salvar()
	return "Missão cancelada: " + nome_missao + "."


func texto_objetivo_missao() -> String:
	if cv_missao_ativa.is_empty():
		return "Sem missão ativa — veja o quadro no celular."
	var tipo := str(cv_missao_ativa["tipo"])
	var etapa := int(cv_missao_ativa.get("etapa", 0))
	match tipo:
		"entrega":
			return "Pegue o pacote na porta da Loja de Roupas (a pé ou de carro)." if etapa == 0 else "Entregue o pacote na porta do Hotel Aurora dirigindo!"
		"taxi":
			return "Busque o passageiro na Praça da Fonte (chegue de carro)." if etapa == 0 else "Leve o passageiro até a porta do Cassino Neon!"
		"panfleto":
			return "Panflete conversando com pedestres: " + str(int(cv_missao_ativa["progresso"])) + "/" + str(int(cv_missao_ativa["meta"]))
		"foto":
			return "Fotografe os pontos : " + str(int(cv_missao_ativa["progresso"])) + "/" + str(int(cv_missao_ativa["meta"])) + " (praça, cassino, boate)"
		"entrega_distritos":
			return "Pegue o pacote na Fremont, em Downtown (norte da Strip)." if etapa == 0 else "Entregue o pacote junto ao lago de Henderson, dirigindo pela Boulder Highway!"
		"foto_famosa":
			return "Fotografe pontos famosos : " + str(int(cv_missao_ativa["progresso"])) + "/" + str(int(cv_missao_ativa["meta"])) + " (placa, Downtown, aeroporto, Henderson, represa)"
		"passeio_lago":
			return "Vá ao mirante da represa (fim da Boulder Highway) e faça o passeio pelo Lago Mead."
	return str(cv_missao_ativa["nome"])


func concluir_missao() -> String:
	if cv_missao_ativa.is_empty():
		return ""
	var pagamento := int(cv_missao_ativa["pagamento"])
	var rep := int(cv_missao_ativa.get("rep", 2))
	var nome_missao := str(cv_missao_ativa["nome"])
	dinheiro += pagamento
	registrar_transacao("Missão: " + nome_missao, pagamento)
	reputacao += rep
	trabalhos += 1
	cv_missoes_concluidas += 1
	cv_missao_ativa = {}
	registrar_escolha("Concluiu a missão " + nome_missao)
	salvar()
	return "» Missão concluída: " + nome_missao + "! +$" + str(pagamento) + " e reputação +" + str(rep) + "."


# ----- Mensagens do celular -----

func receber_mensagem(remetente: String, texto: String, opcoes: Array) -> void:
	cv_mensagens.append({
		"remetente": remetente, "texto": texto, "dia": dia,
		"hora": "%02d:%02d" % [int(hora_atual()), int((hora_atual() - floor(hora_atual())) * 60.0)],
		"lida": false, "respondida": false, "opcoes": opcoes, "resposta": "",
	})
	if cv_mensagens.size() > 30:
		cv_mensagens = cv_mensagens.slice(cv_mensagens.size() - 30)
	cv_notificacoes.append("Mensagem de " + remetente + " — abra o CELULAR.")
	salvar()


func mensagens_nao_lidas() -> int:
	var total := 0
	for msg in cv_mensagens:
		if not bool(msg.get("lida", true)):
			total += 1
	return total


func verificar_mensagens() -> void:
	var h := hora_atual()
	# Luna de manha (a partir do dia 2, se ja se conhecem)
	var chave_luna := "luna_manha_" + str(dia)
	if dia >= 2 and hist_etapa >= 1 and h >= 8.0 and h < 12.0 and not cv_msg_flags.has(chave_luna):
		cv_msg_flags[chave_luna] = true
		var textos_luna := [
			"Bom dia, bonitão Dormiu bem? A cidade de dia é outra — passa na loja, tem coisa boa hoje.",
			"Acordei pensando naquela noite na avenida... Não some, viu?",
			"Bom dia! Hoje tem evento na cidade, olha no seu celular. Quem sabe a gente se esbarra.",
		]
		receber_mensagem("Luna", textos_luna[dia % textos_luna.size()], [
			["Bom dia, Luna! Que tal um café?", "luna_cafe"],
			["Hoje vou ficar rico primeiro.", "luna_rico"],
			["Só não some você também.", "luna_charme"],
		])
	# Dante provoca a noite (depois de aparecer no Capitulo 1)
	var chave_dante := "dante_noite_" + str(dia)
	if hist_etapa >= 5 and h >= 20.0 and h < 23.0 and not cv_msg_flags.has(chave_dante):
		cv_msg_flags[chave_dante] = true
		receber_mensagem("Dante", "Novato. Vi você rondando a avenida como se fosse dono. O torneio do Cassino Neon vai separar os homens dos turistas.", [
			["Então prepara as fichas, Dante.", "dante_firme"],
			["Turista aqui é quem fala muito.", "dante_ironia"],
			["Ignorar (deixar no vácuo)", "dante_vacuo"],
		])
	# Luna avisa de evento comecando
	for ev in eventos_ativos_agora():
		var chave_ev := "luna_evento_" + str(dia) + "_" + str(ev["id"])
		if hist_etapa >= 1 and not cv_msg_flags.has(chave_ev):
			cv_msg_flags[chave_ev] = true
			receber_mensagem("Luna", "Ei! Começou " + str(ev["nome"]) + " agora. Se for, me conta como foi — ou melhor: me encontra lá.", [
				["Já estou a caminho!", "luna_evento_vou"],
				["Hoje não dá, mas te conto depois.", "luna_evento_nao"],
			])
			break


func responder_mensagem(indice: int, efeito: String) -> String:
	if indice < 0 or indice >= cv_mensagens.size():
		return ""
	var msg: Dictionary = cv_mensagens[indice]
	if bool(msg.get("respondida", false)):
		return "Você já respondeu essa mensagem."
	msg["respondida"] = true
	msg["lida"] = true
	var retorno := ""
	match efeito:
		"luna_cafe":
			mudar_afinidade(1)
			retorno = "Luna: Café aceito Me encontra no Restaurante Luxo quando der. ♥"
		"luna_rico":
			reputacao += 2
			retorno = "Luna: Ambicioso... gosto. Só não esquece de quem te mostrou a cidade. Reputação +2."
		"luna_charme":
			mudar_afinidade(1)
			retorno = "Luna: Eu? Sumir? Nunca. ♥"
		"dante_firme":
			reputacao += 3
			retorno = "Dante: Hah. Coragem não é o mesmo que talento. Reputação +3 pela ousadia."
		"dante_ironia":
			reputacao += 2
			estilo += 2
			retorno = "Dante: Engraçadinho. Vamos ver se ri na mesa. Reputação +2, estilo +2."
		"dante_vacuo":
			mudar_afinidade(1)
			retorno = "Você deixou o Dante no vácuo. A Luna soube e adorou a classe. ♥"
		"luna_evento_vou":
			mudar_afinidade(1)
			retorno = "Luna: Sabia que você ia. Te vejo lá! ♥"
		"luna_evento_nao":
			retorno = "Luna: Tá bom... mas me deve uma noite dessas."
		_:
			retorno = "Mensagem respondida."
	msg["resposta"] = retorno
	salvar()
	return retorno


# ================= EMPREGOS E PROGRESSAO (v16) =================

const EMPREGOS := {
	"cassino": {"turno": [16.0, 2.0], "cargos": [
		{"titulo": "Anfitrião do Cassino Neon", "salario": 240, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Crupiê do Cassino Neon", "salario": 460, "xp_req": 40, "turnos_req": 3, "rep_req": 25, "estilo_req": 0},
		{"titulo": "Gerente de salão do Cassino Neon", "salario": 900, "xp_req": 120, "turnos_req": 8, "rep_req": 60, "estilo_req": 0}]},
	"boate": {"turno": [20.0, 4.0], "cargos": [
		{"titulo": "Promoter da Boate Eclipse", "salario": 260, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "DJ da Boate Eclipse", "salario": 520, "xp_req": 40, "turnos_req": 3, "rep_req": 0, "estilo_req": 30},
		{"titulo": "Dono da noite da Boate Eclipse", "salario": 1050, "xp_req": 120, "turnos_req": 8, "rep_req": 60, "estilo_req": 60}]},
	"restaurante": {"turno": [11.0, 22.0], "cargos": [
		{"titulo": "Garçom do Restaurante Luxo", "salario": 210, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Chef do Restaurante Luxo", "salario": 430, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Sócio do Restaurante Luxo", "salario": 850, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"hotel": {"turno": [8.0, 20.0], "cargos": [
		{"titulo": "Recepcionista do Hotel Aurora", "salario": 200, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Concierge do Hotel Aurora", "salario": 400, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Gerente do Hotel Aurora", "salario": 800, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"roupas": {"turno": [9.0, 21.0], "cargos": [
		{"titulo": "Vendedor da Loja de Roupas", "salario": 190, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Personal stylist da Loja de Roupas", "salario": 390, "xp_req": 40, "turnos_req": 3, "rep_req": 0, "estilo_req": 25},
		{"titulo": "Diretor de estilo da Loja de Roupas", "salario": 780, "xp_req": 120, "turnos_req": 8, "rep_req": 0, "estilo_req": 70}]},
	"carros": {"turno": [9.0, 19.0], "cargos": [
		{"titulo": "Vendedor da Concessionária Aurora", "salario": 230, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Consultor VIP da Concessionária", "salario": 480, "xp_req": 40, "turnos_req": 3, "rep_req": 25, "estilo_req": 0},
		{"titulo": "Diretor VIP da Concessionária", "salario": 950, "xp_req": 120, "turnos_req": 8, "rep_req": 60, "estilo_req": 0}]},
	"eletronicos": {"turno": [9.0, 21.0], "cargos": [
		{"titulo": "Atendente da Neon Tech", "salario": 210, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Técnico da Neon Tech", "salario": 420, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Gerente tech da Neon Tech", "salario": 840, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"joalheria": {"turno": [10.0, 20.0], "cargos": [
		{"titulo": "Atendente da Joalheria Aurora", "salario": 240, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Consultor de luxo da Joalheria Aurora", "salario": 500, "xp_req": 40, "turnos_req": 3, "rep_req": 0, "estilo_req": 35},
		{"titulo": "Diretor Aurora da Joalheria", "salario": 980, "xp_req": 120, "turnos_req": 8, "rep_req": 50, "estilo_req": 70}]},
	"bicicletas": {"turno": [8.0, 20.0], "cargos": [
		{"titulo": "Mecânico da Pedal Neon", "salario": 200, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Vendedor especialista da Pedal Neon", "salario": 400, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Dono da Pedal Neon Bikes", "salario": 800, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"mercado": {"turno": [7.0, 23.0], "cargos": [
		{"titulo": "Repositor/caixa do Mercado 24h", "salario": 180, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Supervisor do Mercado 24h", "salario": 360, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Gerente do Mercado 24h", "salario": 720, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"barbearia": {"turno": [9.0, 20.0], "cargos": [
		{"titulo": "Ajudante da Barbearia Ônix", "salario": 190, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Barbeiro da Barbearia Ônix", "salario": 390, "xp_req": 40, "turnos_req": 3, "rep_req": 0, "estilo_req": 30},
		{"titulo": "Mestre Ônix da Barbearia", "salario": 780, "xp_req": 120, "turnos_req": 8, "rep_req": 0, "estilo_req": 75}]},
	"academia": {"turno": [6.0, 22.0], "cargos": [
		{"titulo": "Instrutor da Academia Neon", "salario": 200, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Personal trainer da Academia Neon", "salario": 410, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Diretor fitness da Academia Neon", "salario": 820, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"livraria": {"turno": [9.0, 21.0], "cargos": [
		{"titulo": "Atendente da Livraria Página", "salario": 180, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Curador da Livraria Página", "salario": 370, "xp_req": 40, "turnos_req": 3, "rep_req": 20, "estilo_req": 0},
		{"titulo": "Diretor cultural da Livraria Página", "salario": 740, "xp_req": 120, "turnos_req": 8, "rep_req": 55, "estilo_req": 0}]},
	"oficina": {"turno": [8.0, 19.0], "cargos": [
		{"titulo": "Mecânico da Oficina Neon", "salario": 220, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Chefe de oficina da Oficina Neon", "salario": 450, "xp_req": 40, "turnos_req": 3, "rep_req": 25, "estilo_req": 0},
		{"titulo": "Dono da Oficina & Lava-Car Neon", "salario": 900, "xp_req": 120, "turnos_req": 8, "rep_req": 60, "estilo_req": 0}]},
	"imobiliaria": {"turno": [9.0, 19.0], "cargos": [
		{"titulo": "Corretor da Imobiliária Aurora", "salario": 260, "xp_req": 0, "turnos_req": 0, "rep_req": 0, "estilo_req": 0},
		{"titulo": "Corretor sênior da Imobiliária Aurora", "salario": 540, "xp_req": 40, "turnos_req": 3, "rep_req": 30, "estilo_req": 0},
		{"titulo": "Diretor da Imobiliária Aurora", "salario": 1100, "xp_req": 120, "turnos_req": 8, "rep_req": 70, "estilo_req": 0}]},
}

# Cada turno: 3 clientes/situacoes, 3 opcoes, indice da certa
const TAREFAS_EMPREGO := {
	"cassino": [
		["Um cliente perdeu três mãos e está irritado. O que você faz?", ["Oferece água, conversa calma e sugere uma pausa", "Ri da sorte dele", "Incentiva a apostar o dobro para recuperar"], 0],
		["Uma cliente VIP chega sem conhecer o salão. Você...", ["Aponta a mesa mais longe e some", "Recebe pelo nome, mostra a mesa VIP e chama o crupiê", "Pede para ela esperar na fila comum"], 1],
		["Um jogador tenta trocar fichas de outro cliente. Você...", ["Finge que não viu", "Deixa, fichas são fichas", "Intervém com educação e chama a segurança do salão"], 2]],
	"boate": [
		["A fila está enorme e um grupo quer furar oferecendo dinheiro. Você...", ["Aceita e deixa passar", "Mantém a ordem da fila com um sorriso", "Fecha a porta para todo mundo"], 1],
		["A pista esfriou no meio da noite. Para animar, você...", ["Toca o sucesso do momento e chama a galera", "Baixa a música e acende a luz", "Anuncia que a festa acabou"], 0],
		["Um cliente exagerou na bebida e está incomodando. Você...", ["Empurra ele para fora sem falar nada", "Serve mais uma para ele relaxar", "Chama um táxi e acompanha até a porta com respeito"], 2]],
	"restaurante": [
		["Três mesas chamam ao mesmo tempo. Qual a ordem certa?", ["A que gritar mais alto", "A que chegou primeiro, avisando as outras com um sorriso", "Ignora todas até a cozinha chamar"], 1],
		["O cliente pede o prato do chef, mas é alérgico a frutos do mar. Você...", ["Serve assim mesmo", "Avisa a cozinha e sugere a versão sem frutos do mar", "Diz que não tem mais nada no cardápio"], 1],
		["Uma mesa VIP quer comemorar um aniversário. Você...", ["Traz a sobremesa com vela e a equipe cantando", "Cobra taxa de aniversário", "Pede silêncio para não incomodar"], 0]],
	"hotel": [
		["Um hóspede chega cansado e o quarto ainda não está pronto. Você...", ["Manda esperar na rua", "Oferece o lounge, um café e avisa assim que liberar", "Entrega a chave de outro quarto qualquer"], 1],
		["Uma hóspede pede flores e um jantar romântico para hoje. Você...", ["Diz que não é seu problema", "Reserva o Restaurante Luxo e encomenda as flores", "Sugere ela mesma procurar na internet"], 1],
		["O elevador parou com hóspedes dentro. Você...", ["Mantém a calma, chama a manutenção e tranquiliza todos", "Finge que não ouviu", "Manda todo mundo subir de escada"], 0]],
	"roupas": [
		["Um cliente quer um look para a boate, estilo chamativo. Você monta...", ["Terno bege apagado", "Jaqueta neon com calça escura", "Pijama de seda"], 1],
		["Uma cliente procura elegância clássica para um jantar. Você sugere...", ["Terno vinho elegante com sapato social", "Shorts e chinelo", "Camisa de time"], 0],
		["O cliente está entre dois tamanhos e com pressa. Você...", ["Empurra o mais caro", "Leva os dois ao provador e ajuda a comparar", "Diz para voltar outro dia"], 1]],
	"carros": [
		["Um cliente quer presença e luxo para chegar aos eventos. Você apresenta...", ["O cupê urbano mais barato", "A limusine Imperador, entrada de estrela", "Um carro qualquer do fundo do salão"], 1],
		["Uma cliente ama velocidade e tecnologia limpa. Você mostra...", ["O Prata Elétrico S, silencioso e rapidíssimo", "A limusine lenta e pesada", "O modelo sem teto para dias de chuva"], 0],
		["O cliente hesita no preço. Para fechar com classe, você...", ["Pressiona até ele assinar", "Oferece um test drive e mostra o custo-benefício", "Baixa o preço pela metade sem avisar o gerente"], 1]],
	"eletronicos": [
		["Um cliente quer o celular mais caro, mas só usa para mensagens. Você...", ["Vende o topo de linha sem perguntar", "Mostra o modelo certo para o uso dele e o desconto no transporte", "Diz que celular é tudo igual"], 1],
		["A tela de um cliente trincou antes de uma viagem. Você...", ["Manda ele comprar outro na hora", "Oferece reparo rápido e película de brinde", "Ri da queda"], 1],
		["Uma cliente VIP quer montar o setup completo. Você...", ["Entrega tudo e soma o total", "Monta por etapas: celular, fone e relógio combinando", "Diz para voltar amanhã"], 1]],
	"joalheria": [
		["Um cliente quer impressionar no jantar de hoje. Você sugere...", ["A peça mais cara da vitrine", "Relógio de ouro discreto, combina com terno escuro", "Nada, ele que se vire"], 1],
		["Uma cliente compara duas correntes e hesita. Você...", ["Pressiona pela mais cara", "Coloca as duas no pescoço dela, com espelho e luz boa", "Guarda as peças e encerra"], 1],
		["Um anel caiu atrás do balcão na frente do cliente. Você...", ["Finge que não viu", "Recupera com calma, limpa e entrega na caixinha", "Cobra uma taxa de busca"], 1]],
	"bicicletas": [
		["Uma cliente quer pedalar até o trabalho, 3 km. Você indica...", ["A e-bike mais cara sempre", "Bike tradicional leve e capacete, caminho pela ciclovia", "Um patinete sem bateria"], 1],
		["A e-bike de um cliente não carrega. Você...", ["Troca a bateria sem testar", "Testa carregador e conector antes de condenar a bateria", "Manda pedalar assim mesmo"], 1],
		["Um cliente alto reclama de dor no joelho pedalando. Você...", ["Ajusta o selim na altura certa e testa com ele", "Diz que dor é normal", "Vende uma bike menor"], 0]],
	"mercado": [
		["Fila no caixa e um cliente só com um lanche. Você...", ["Fecha o caixa", "Abre o caixa rápido e chama quem tem poucos itens", "Atende só quem comprar muito"], 1],
		["Um produto venceu ontem na prateleira. Você...", ["Deixa, ninguém repara", "Retira, registra e confere o lote inteiro", "Baixa o preço e vende"], 1],
		["Uma cliente não acha os lanches para levar. Você...", ["Aponta o corredor de longe", "Leva até a prateleira e sugere o que guarda bem na mochila", "Diz que acabou"], 1]],
	"barbearia": [
		["Um cliente quer mudar o visual para a boate hoje. Você...", ["Raspa tudo sem perguntar", "Pergunta o estilo da noite e propõe corte + barba desenhada", "Copia o corte do cliente anterior"], 1],
		["A navalha escorregou e fez um cortezinho. Você...", ["Esconde e continua", "Para, cuida do corte e pede desculpas com classe", "Culpa o cliente por se mexer"], 1],
		["Um cliente fiel chegou atrasado e a agenda está cheia. Você...", ["Manda embora", "Encaixa o acabamento rápido e remarca o completo", "Atende ele e atrasa todos sem avisar"], 1]],
	"academia": [
		["Um aluno novo quer resultado em uma semana. Você...", ["Promete milagre", "Monta treino realista e explica constância e descanso", "Passa o treino mais pesado da casa"], 1],
		["Uma aluna sente tontura no meio do treino. Você...", ["Manda continuar", "Para o treino, senta, água e avalia antes de seguir", "Ignora, faz parte"], 1],
		["O horário de pico lotou os aparelhos. Você...", ["Fecha a porta", "Organiza revezamento e circuito rápido para ninguém esperar", "Deixa a fila se virar"], 1]],
	"livraria": [
		["Um cliente quer um livro para impressionar no jantar. Você indica...", ["O mais grosso da prateleira", "Segredos da Avenida: conversa boa garantida", "Um manual técnico qualquer"], 1],
		["Uma cliente procura vinil para presentear. Você...", ["Entrega o primeiro da pilha", "Pergunta o gosto da pessoa e monta 3 opções", "Diz que vinil saiu de moda"], 1],
		["Um leitor quer começar a tocar violão. Você...", ["Vende o mais caro", "Mostra um acústico confortável e indica as primeiras aulas", "Diz que é tarde demais"], 1]],
	"oficina": [
		["Um carro chegou com dano e o dono tem pressa. Você...", ["Promete em 10 minutos sem olhar", "Avalia o dano, passa prazo e preço antes de mexer", "Troca peças sem avisar"], 1],
		["A bike elétrica de uma cliente faz barulho no freio. Você...", ["Passa óleo em tudo", "Testa, ajusta a pastilha e entrega com teste na rua", "Diz que barulho é normal"], 1],
		["Um cliente quer o carro brilhando para hoje à noite. Você...", ["Lava só por fora correndo", "Lavagem completa com enceramento e entrega no horário", "Cobra o dobro sem explicar"], 1]],
	"imobiliaria": [
		["Um casal quer sair do hotel e alugar apartamento. Você...", ["Mostra só a cobertura mais cara", "Mostra o apartamento na avenida, contas e estilo de vida", "Diz para continuarem no hotel"], 1],
		["Um cliente rico quer a cobertura, mas hesita no preço. Você...", ["Pressiona para assinar hoje", "Mostra vista, patrimônio e custo semanal com calma", "Baixa o preço sem autorização"], 1],
		["Uma cliente teme as contas semanais. Você...", ["Esconde os valores", "Explica moradia + celular + carro e o seguro que reduz 20%", "Diz que conta é problema dela"], 1]],
}

const NIVEIS_VIDA := [
	{"titulo": "Novato", "pontos": 0, "desbloqueio": "Começo da jornada na avenida."},
	{"titulo": "Conhecido", "pontos": 80, "desbloqueio": "10% de desconto na loja e no hotel."},
	{"titulo": "Respeitado", "pontos": 200, "desbloqueio": "Festa VIP liberada, mesa VIP do cassino ($1.000) e carros Titan/Prata."},
	{"titulo": "Estrela da Avenida", "pontos": 400, "desbloqueio": "Roupas exclusivas, carros Neon/Imperador e 20% de desconto."},
	{"titulo": "Lenda de Neon", "pontos": 750, "desbloqueio": "Falcão Hipercarro, smoking diamante e 25% de desconto."},
]

const MORADIAS := {
	"rua": {"nome": "Sem teto (banco da praça)", "semanal": 0, "estilo_dia": -2},
	"quarto_barato": {"nome": "Quarto barato em Downtown", "semanal": 180, "estilo_dia": 0},
	"hotel": {"nome": "Quarto simples no Hotel Aurora", "semanal": 420, "estilo_dia": 0},
	"apartamento": {"nome": "Apartamento na Avenida Neon", "semanal": 700, "estilo_dia": 1},
	"cobertura": {"nome": "Cobertura Neon (sua!)", "semanal": 500, "estilo_dia": 3},
}
const PRECO_APARTAMENTO := 700
const PRECO_COBERTURA := 25000


func registrar_transacao(descricao: String, valor: int) -> void:
	extrato.append({"dia": dia, "descricao": descricao, "valor": valor})
	if extrato.size() > 40:
		extrato = extrato.slice(extrato.size() - 40)


func patrimonio() -> int:
	var total := dinheiro + banco - divida - divida_agiota
	for nome_carro in carros:
		total += valor_venda_carro(str(nome_carro))
	if moradia == "cobertura":
		total += PRECO_COBERTURA
	elif moradia == "apartamento":
		total += 2000
	total += valor_imperio_negocios()
	return total


func pontos_vida() -> int:
	var pontos := reputacao * 2 + estilo + patrimonio() / 100
	if hist_etapa >= 7:
		pontos += 50
	pontos += negocios.size() * 25
	return pontos


func nivel_vida() -> int:
	var nivel := 0
	for i in range(NIVEIS_VIDA.size()):
		if pontos_vida() >= int(NIVEIS_VIDA[i]["pontos"]):
			nivel = i
	return nivel


func titulo_vida() -> String:
	return str(NIVEIS_VIDA[nivel_vida()]["titulo"])


func desconto_vida() -> float:
	match nivel_vida():
		1, 2:
			return 0.10
		3:
			return 0.20
		4:
			return 0.25
	return 0.0


func preco_com_desconto(preco: int) -> int:
	return int(round(float(preco) * (1.0 - desconto_vida())))


func texto_progressao() -> String:
	var nivel := nivel_vida()
	var pontos := pontos_vida()
	var texto := "" + titulo_vida() + " (nível " + str(nivel + 1) + "/5)\nPontos de vida: " + str(pontos)
	if nivel < NIVEIS_VIDA.size() - 1:
		var proximo: Dictionary = NIVEIS_VIDA[nivel + 1]
		var faltam := int(proximo["pontos"]) - pontos
		var base := int(NIVEIS_VIDA[nivel]["pontos"])
		var faixa := int(proximo["pontos"]) - base
		var cheios := clampi(int(round(10.0 * float(pontos - base) / float(maxi(1, faixa)))), 0, 10)
		texto += "\n[" + "█".repeat(cheios) + "░".repeat(10 - cheios) + "] faltam " + str(faltam) + " pts para " + str(proximo["titulo"])
		texto += "\nPróximo desbloqueio: " + str(proximo["desbloqueio"])
	else:
		texto += "\n[██████████] topo da cidade!"
	texto += "\nDesbloqueado agora: " + str(NIVEIS_VIDA[nivel]["desbloqueio"])
	texto += "\nPontos vêm de reputação, estilo, patrimônio e capítulos."
	return texto


func verificar_subida_nivel() -> String:
	var nivel := nivel_vida()
	if nivel < nivel_vida_conhecido:
		var titulo_antigo := str(NIVEIS_VIDA[nivel_vida_conhecido]["titulo"])
		nivel_vida_conhecido = nivel
		var aviso_queda := "Você REGREDIU de " + titulo_antigo + " para " + titulo_vida() + ". Desbloqueios do nível antigo ficam suspensos até recuperar reputação/patrimônio."
		cv_notificacoes.append(aviso_queda)
		registrar_diario("Regrediu para " + titulo_vida())
		salvar()
		return aviso_queda
	if nivel > nivel_vida_conhecido:
		nivel_vida_conhecido = nivel
		var aviso_nivel := "Você subiu para " + titulo_vida() + "! " + str(NIVEIS_VIDA[nivel]["desbloqueio"])
		cv_notificacoes.append(aviso_nivel)
		registrar_escolha("Subiu para o nível " + titulo_vida())
		salvar()
		return aviso_nivel
	return ""


# ----- Carreiras -----

func carreira(local: String) -> Dictionary:
	if not carreiras.has(local):
		carreiras[local] = {"nivel": 0, "xp": 0, "turnos": 0}
	return carreiras[local]


func cargo_de(local: String) -> Dictionary:
	var nivel_cargo := clampi(int(carreira(local)["nivel"]), 0, 2)
	return EMPREGOS[local]["cargos"][nivel_cargo]


func texto_emprego() -> String:
	if emprego_atual == "":
		return "Sem emprego — candidate-se no balcão de qualquer local."
	var c := carreira(emprego_atual)
	var texto := "" + str(cargo_de(emprego_atual)["titulo"]) + "\nTurno: %02d:00–%02d:00 • salário $" % [int(EMPREGOS[emprego_atual]["turno"][0]), int(EMPREGOS[emprego_atual]["turno"][1])] + str(cargo_de(emprego_atual)["salario"]) + " + gorjetas"
	texto += "\nXP " + str(int(c["xp"])) + " • turnos feitos: " + str(int(c["turnos"]))
	if int(c["nivel"]) < 2:
		var prox: Dictionary = EMPREGOS[emprego_atual]["cargos"][int(c["nivel"]) + 1]
		texto += "\nPromoção para " + str(prox["titulo"]) + ": XP " + str(int(prox["xp_req"])) + ", " + str(int(prox["turnos_req"])) + " turnos" + (", reputação " + str(int(prox["rep_req"])) if int(prox["rep_req"]) > 0 else "") + (", estilo " + str(int(prox["estilo_req"])) if int(prox["estilo_req"]) > 0 else "")
	else:
		texto += "\nCargo máximo da casa!"
	if ultimo_dia_turno == dia:
		texto += "\n» Turno de hoje já feito."
	return texto


func candidatar(local: String) -> String:
	if not EMPREGOS.has(local):
		return "Aqui não há vagas."
	if emprego_atual == local:
		return "Você já trabalha aqui: " + str(cargo_de(local)["titulo"]) + "."
	var anterior := emprego_atual
	emprego_atual = local
	dia_contratacao = dia
	carreira(local)
	registrar_escolha("Começou a trabalhar: " + str(cargo_de(local)["titulo"]))
	salvar()
	var texto := "Contratado! Você agora é " + str(cargo_de(local)["titulo"]) + "."
	if anterior != "":
		texto += " (Saiu do emprego anterior; sua carreira lá fica guardada.)"
	texto += "\nTurno das %02d:00 às %02d:00, salário $" % [int(EMPREGOS[local]["turno"][0]), int(EMPREGOS[local]["turno"][1])] + str(cargo_de(local)["salario"]) + " + gorjetas. Não falte: reputação sofre."
	return texto


func no_horario_turno(local: String) -> bool:
	var faixa: Array = EMPREGOS[local]["turno"]
	var ini := float(faixa[0])
	var fim := float(faixa[1])
	var h := hora_atual()
	if ini <= fim:
		return h >= ini and h < fim
	return h >= ini or h < fim


func pode_iniciar_turno(local: String) -> String:
	if emprego_atual != local:
		return "Você não trabalha aqui. Candidate-se primeiro."
	if ultimo_dia_turno == dia:
		return "Turno de hoje já feito. Volte amanhã — ou aproveite a cidade!"
	if not no_horario_turno(local):
		return "Fora do horário do turno (%02d:00–%02d:00). Volte no horário." % [int(EMPREGOS[local]["turno"][0]), int(EMPREGOS[local]["turno"][1])]
	if energia < 20:
		return "Cansado demais para o turno (energia " + str(energia) + "). Coma ou descanse antes."
	return ""


func concluir_turno(local: String, acertos: int) -> String:
	var c := carreira(local)
	var cargo := cargo_de(local)
	var salario := int(cargo["salario"])
	var gorjeta := int(round(float(acertos * (30 + int(c["nivel"]) * 25)) * fator_humor_gorjeta()))
	var total := salario + gorjeta
	dinheiro += total
	registrar_transacao("Turno: " + str(cargo["titulo"]), total)
	var xp_ganho := 10 + acertos * 5
	c["xp"] = int(c["xp"]) + xp_ganho
	c["turnos"] = int(c["turnos"]) + 1
	trabalhos += 1
	evoluir_traco("trabalhador", 3)
	estresse = clampf(estresse + (7.0 if agenda_foco == "trabalho" else 11.0), 0.0, 100.0)
	if parceiro_atual() != "" and agenda_foco == "trabalho":
		mudar_satisfacao(parceiro_atual(), -2.0)
	ajustar_necessidade("diversao", -12.0)
	ajustar_necessidade("social", 10.0)
	ajustar_necessidade("higiene", -10.0)
	ultimo_dia_turno = dia
	reputacao += acertos
	gastar_energia(18.0)
	avancar_tempo(3.0)
	var texto := "Turno concluído como " + str(cargo["titulo"]) + "!\nSalário $" + str(salario) + " + gorjetas $" + str(gorjeta) + " (" + str(acertos) + "/3 clientes felizes) = +$" + str(total) + "\nXP +" + str(xp_ganho) + " (total " + str(int(c["xp"])) + "), reputação +" + str(acertos) + "."
	# Promocao
	if int(c["nivel"]) < 2:
		var prox: Dictionary = EMPREGOS[local]["cargos"][int(c["nivel"]) + 1]
		if int(c["xp"]) >= int(prox["xp_req"]) and int(c["turnos"]) >= int(prox["turnos_req"]) and reputacao >= int(prox["rep_req"]) and estilo >= int(prox["estilo_req"]):
			c["nivel"] = int(c["nivel"]) + 1
			estilo += 5 + int(c["nivel"]) * 5
			reputacao += 5
			texto += "\nPROMOÇÃO! Você agora é " + str(prox["titulo"]) + " — salário $" + str(int(prox["salario"])) + ", uniforme novo (estilo +) e respeito na casa!"
			registrar_escolha("Promovido a " + str(prox["titulo"]))
	registrar_escolha("Fez turno e ganhou $" + str(total))
	var subida := verificar_subida_nivel()
	if subida != "":
		texto += "\n" + subida
	salvar()
	return texto


# ----- Moradia, contas e banco -----

func texto_moradia() -> String:
	var m: Dictionary = MORADIAS[moradia]
	var texto := "" + str(m["nome"]) + "\nConta semanal: $" + str(int(m["semanal"]))
	if int(m["estilo_dia"]) > 0:
		texto += " • estilo +" + str(int(m["estilo_dia"])) + "/dia morando aqui"
	texto += "\nPróxima cobrança: dia " + str(proxima_cobranca()) + " (moradia + carro + celular)"
	if divida > 0:
		texto += "\n! Dívida pendente: $" + str(divida) + " — pague no celular (aba Banco)."
	return texto


func proxima_cobranca() -> int:
	return (dia / 7 + 1) * 7


func valor_contas_semanais() -> int:
	var semanal := int(MORADIAS[moradia]["semanal"])
	semanal = maxi(0, semanal - contribuicao_parceiro_semanal())
	if seguro_moradia_ate >= dia:
		semanal = int(round(float(semanal) * 0.8))
	var total := semanal + 40
	if not carros.is_empty():
		total += 80
	return total


func alugar_apartamento() -> String:
	if moradia == "apartamento" or moradia == "cobertura":
		return "Você já tem moradia própria/alugada boa."
	if dinheiro < PRECO_APARTAMENTO:
		return "Precisa de $" + str(PRECO_APARTAMENTO) + " para o primeiro aluguel (você tem $" + str(dinheiro) + ")."
	dinheiro -= PRECO_APARTAMENTO
	registrar_transacao("Primeiro aluguel do apartamento", -PRECO_APARTAMENTO)
	moradia = "apartamento"
	estilo += 10
	registrar_escolha("Alugou um apartamento na Avenida Neon")
	var subida := verificar_subida_nivel()
	salvar()
	return "Apartamento seu! Vista para a avenida, estilo +10 e dormir em casa rende mais." + ("\n" + subida if subida != "" else "")


func comprar_cobertura() -> String:
	if moradia == "cobertura":
		return "A cobertura já é sua, Lenda."
	if dinheiro + banco < PRECO_COBERTURA:
		return "A cobertura custa $" + str(PRECO_COBERTURA) + " (você tem $" + str(dinheiro + banco) + " somando banco). Continue subindo na vida!"
	var falta := PRECO_COBERTURA - dinheiro
	if falta > 0:
		banco -= falta
		dinheiro = 0
	else:
		dinheiro -= PRECO_COBERTURA
	registrar_transacao("Compra da Cobertura Neon", -PRECO_COBERTURA)
	moradia = "cobertura"
	estilo += 30
	reputacao += 15
	registrar_escolha("Comprou a Cobertura Neon")
	var subida := verificar_subida_nivel()
	salvar()
	return "COBERTURA NEON É SUA! O topo da cidade, estilo +30 e reputação +15." + ("\n" + subida if subida != "" else "")


func dormir_em_casa() -> String:
	if moradia == "rua":
		var acordou_rua := dormir_ate_manha()
		return "Você dormiu como deu, sem teto. Conforto e higiene no chão — junte $700 e alugue um apartamento. " + acordou_rua
	if moradia == "hotel" or moradia == "quarto_barato":
		return "Seu quarto é no Hotel Aurora — durma lá pela recepção."
	estilo += int(MORADIAS[moradia]["estilo_dia"])
	var acordou := dormir_ate_manha()
	return "Você dormiu em casa (" + str(MORADIAS[moradia]["nome"]) + "), acordou renovado e com estilo. " + acordou


func depositar(valor: int) -> String:
	valor = mini(valor, dinheiro)
	if valor <= 0:
		return "Sem dinheiro na mão para depositar."
	dinheiro -= valor
	banco += valor
	registrar_transacao("Depósito no banco", -valor)
	salvar()
	return "Depositados $" + str(valor) + ". Saldo no banco: $" + str(banco) + " (protegido de desmaio e rende 1% por semana)."


func sacar(valor: int) -> String:
	valor = mini(valor, banco)
	if valor <= 0:
		return "Sem saldo no banco para sacar."
	banco -= valor
	dinheiro += valor
	registrar_transacao("Saque do banco", valor)
	salvar()
	return "Sacados $" + str(valor) + ". Dinheiro na mão: $" + str(dinheiro) + "."


func pagar_divida() -> String:
	if divida <= 0:
		return "Sem dívida. Vida limpa!"
	var pagamento := mini(divida, dinheiro + banco)
	if pagamento <= 0:
		return "Sem dinheiro para pagar a dívida de $" + str(divida) + ". Trabalhe um turno!"
	var do_banco := maxi(0, pagamento - dinheiro)
	dinheiro -= pagamento - do_banco
	banco -= do_banco
	divida -= pagamento
	registrar_transacao("Pagamento de dívida", -pagamento)
	if divida == 0:
		reputacao += 3
		salvar()
		return "» Dívida quitada! Reputação +3 pela palavra cumprida."
	salvar()
	return "Pagou $" + str(pagamento) + " da dívida. Restam $" + str(divida) + "."


func cobrar_contas(dia_cobranca: int) -> void:
	var total := valor_contas_semanais()
	var rendimento := int(banco * 0.01)
	if rendimento > 0:
		banco += rendimento
		registrar_transacao("Rendimento do banco (1%)", rendimento)
	var pago := mini(total, dinheiro + banco)
	var do_banco := maxi(0, pago - dinheiro)
	dinheiro -= pago - do_banco
	banco -= do_banco
	registrar_transacao("Contas da semana (dia " + str(dia_cobranca) + ")", -pago)
	if pago < total:
		var resto := total - pago
		divida += resto
		mudar_reputacao(-5)
		cv_notificacoes.append("Contas do dia " + str(dia_cobranca) + ": faltaram $" + str(resto) + " — virou dívida e a reputação caiu. Pague no celular (Banco).")
	else:
		cv_notificacoes.append("Contas da semana pagas: $" + str(total) + " (moradia, celular" + (", carro" if not carros.is_empty() else "") + ")." + (" Banco rendeu +$" + str(rendimento) + "." if rendimento > 0 else ""))


func verificar_pendencias_diarias() -> void:
	# Processa cada dia que terminou: falta no emprego, estilo da moradia, contas semanais
	while ultimo_dia_processado < dia:
		var dia_fechado := ultimo_dia_processado
		if emprego_atual != "" and dia_fechado > dia_contratacao and ultimo_dia_turno < dia_fechado:
			faltas += 1
			if faltas == 1:
				cv_notificacoes.append("! Você faltou ao turno de ontem. O chefe avisou: da próxima, a reputação cai.")
			else:
				mudar_reputacao(-3)
				cv_notificacoes.append("! Faltou ao turno de novo! Reputação -3. Seu emprego é " + str(cargo_de(emprego_atual)["titulo"]) + ".")
		estilo = maxi(0, estilo + int(MORADIAS[moradia]["estilo_dia"]))
		processar_vida_diaria(dia_fechado)
		processar_negocios_diario(dia_fechado)
		entregar_encomendas()
		processar_divida_diaria()
		if dia_fechado % 7 == 0:
			cobrar_contas(dia_fechado)
		ultimo_dia_processado += 1
	verificar_subida_nivel()
	var ev_vida := evento_vida_disponivel()
	if not ev_vida.is_empty() and ultimo_aviso_evento_vida != dia:
		ultimo_aviso_evento_vida = dia
		cv_notificacoes.append("A vida te chamou: " + str(ev_vida["titulo"]) + " — abra o celular, aba Vida, e decida.")


# ================= DIRIGIR DE VERDADE (v17): GARAGEM E OFICINA =================

func detalhe_carro(nome: String) -> Dictionary:
	if not garagem_detalhes.has(nome):
		garagem_detalhes[nome] = {
			"cor": carro_cor.to_html() if nome == carro else "bf1473",
			"dano": 0.0, "combustivel": 100.0, "km": 0.0, "nitro_carga": 100.0,
			"upgrades": {"motor": 0, "freio": 0, "pneus": 0, "nitro": 0},
		}
	var det: Dictionary = garagem_detalhes[nome]
	if not det.has("upgrades") or typeof(det["upgrades"]) != TYPE_DICTIONARY:
		det["upgrades"] = {"motor": 0, "freio": 0, "pneus": 0, "nitro": 0}
	for cat in UPGRADES_CARRO:
		if not det["upgrades"].has(cat):
			det["upgrades"][cat] = 0
	return det


func sincronizar_garagem() -> void:
	for nome_carro in carros:
		detalhe_carro(str(nome_carro))
	if carro != "Nenhum" and DESEMPENHO_CARROS.has(carro):
		detalhe_carro(carro)


func desempenho_base(nome: String) -> Dictionary:
	if DESEMPENHO_CARROS.has(nome):
		return DESEMPENHO_CARROS[nome]
	return DESEMPENHO_CARROS["Aurora City Coupé"]


func desempenho_carro(nome: String) -> Dictionary:
	# Desempenho efetivo: base + upgrades - dano
	var base := desempenho_base(nome)
	var det := detalhe_carro(nome)
	var up: Dictionary = det["upgrades"]
	var dano := clampf(float(det.get("dano", 0.0)), 0.0, 100.0)
	var fator_dano := 1.0 - dano / 100.0 * 0.45
	return {
		"vel_max": float(base["vel_max"]) * (1.0 + 0.08 * int(up["motor"])) * fator_dano,
		"aceleracao": float(base["aceleracao"]) * (1.0 + 0.10 * int(up["motor"])) * (1.0 - dano / 100.0 * 0.3),
		"aderencia": float(base["aderencia"]) * (1.0 + 0.10 * int(up["pneus"])),
		"curva": float(base["curva"]) * (1.0 + 0.10 * int(up["pneus"])),
		"freio": float(base["freio"]) * (1.0 + 0.12 * int(up["freio"])),
		"tanque": int(base["tanque"]), "consumo": float(base["consumo"]),
		"eletrico": bool(base["eletrico"]), "tipo": str(base["tipo"]),
		"nitro_nivel": int(up["nitro"]), "dano": dano,
		"combustivel": clampf(float(det.get("combustivel", 100.0)), 0.0, 100.0),
	}


func texto_desempenho(nome: String) -> String:
	var d := desempenho_carro(nome)
	var base := desempenho_base(nome)
	var energia_txt := "Bateria" if bool(d["eletrico"]) else "Tanque"
	return str(base["perfil"]) + "\nVel. máxima ~" + str(int(float(d["vel_max"]) * 6.0)) + " km/h  •  Aceleração " + str(snappedf(float(d["aceleracao"]), 0.1)) + "  •  Aderência " + str(int(float(d["aderencia"]) * 100.0)) + "%  •  Freio " + str(int(float(d["freio"]))) + "\n" + energia_txt + " " + str(int(d["tanque"])) + (" kWh" if bool(d["eletrico"]) else " L") + " (" + str(int(float(d["combustivel"]))) + "%)  •  Dano " + str(int(float(d["dano"]))) + "%"


func registrar_carro_comprado(nome: String, cor: Color) -> void:
	var det := detalhe_carro(nome)
	det["cor"] = cor.to_html()
	det["dano"] = 0.0
	det["combustivel"] = 100.0
	det["nitro_carga"] = 100.0


func usar_carro(nome: String) -> bool:
	if not carros.has(nome):
		return false
	var det := detalhe_carro(nome)
	carro = nome
	carro_cor = Color.html(str(det.get("cor", "bf1473")))
	carro_tipo = str(desempenho_base(nome)["tipo"])
	carro_velocidade = int(float(desempenho_carro(nome)["vel_max"]) * 30.0)
	salvar()
	return true


func valor_venda_carro(nome: String) -> int:
	var base := desempenho_base(nome)
	var det := detalhe_carro(nome)
	var up: Dictionary = det["upgrades"]
	var niveis_up := int(up["motor"]) + int(up["freio"]) + int(up["pneus"]) + int(up["nitro"])
	var valor := float(base["preco"]) * 0.55 * (1.0 - float(det.get("dano", 0.0)) / 200.0) * (1.0 + 0.03 * float(niveis_up))
	return maxi(200, int(valor))


func vender_carro(nome: String) -> String:
	if not carros.has(nome):
		return "Esse carro não está na sua garagem."
	var valor := valor_venda_carro(nome)
	carros.erase(nome)
	garagem_detalhes.erase(nome)
	dinheiro += valor
	registrar_transacao("Venda do carro: " + nome, valor)
	if carro == nome:
		if carros.is_empty():
			carro = "Nenhum"
			carro_tipo = "esportivo"
		else:
			usar_carro(str(carros[0]))
	registrar_escolha("Vendeu " + nome)
	salvar()
	return "Você vendeu o " + nome + " por $" + str(valor) + "." + (" Carro ativo agora: " + carro + "." if carro != "Nenhum" else " Sua garagem ficou vazia.")


func custo_conserto(nome: String) -> int:
	var det := detalhe_carro(nome)
	return int(ceil(float(det.get("dano", 0.0)) * float(desempenho_base(nome)["preco"]) * 0.004))


func consertar_carro(nome: String) -> String:
	var custo := custo_conserto(nome)
	if custo <= 0:
		return "O " + nome + " já está sem dano. Oficina agradece a visita!"
	if dinheiro < custo:
		return "Consertar o " + nome + " custa $" + str(custo) + " e você tem $" + str(dinheiro) + "."
	dinheiro -= custo
	registrar_transacao("Oficina: conserto do " + nome, -custo)
	detalhe_carro(nome)["dano"] = 0.0
	salvar()
	return "" + nome + " consertado por $" + str(custo) + ". Como novo!"


func preco_porcento_energia(nome: String) -> float:
	return 0.7 if bool(desempenho_base(nome)["eletrico"]) else 1.2


func abastecer_carro(nome: String) -> String:
	var det := detalhe_carro(nome)
	var atual := clampf(float(det.get("combustivel", 100.0)), 0.0, 100.0)
	var falta := 100.0 - atual
	var rotulo := "bateria" if bool(desempenho_base(nome)["eletrico"]) else "tanque"
	if falta < 1.0:
		return "O " + rotulo + " do " + nome + " já está cheio."
	var custo_cheio := int(ceil(falta * preco_porcento_energia(nome)))
	if dinheiro <= 0:
		return "Sem dinheiro para abastecer. Faça um turno ou uma missão primeiro."
	var pago := mini(dinheiro, custo_cheio)
	var ganho := falta if pago >= custo_cheio else float(pago) / preco_porcento_energia(nome)
	det["combustivel"] = clampf(atual + ganho, 0.0, 100.0)
	dinheiro -= pago
	registrar_transacao(("Recarga" if rotulo == "bateria" else "Combustível") + ": " + nome, -pago)
	avancar_tempo(0.08)
	salvar()
	return "" + nome + " com " + rotulo + " em " + str(int(float(det["combustivel"]))) + "% por $" + str(pago) + "."


func custo_upgrade(nome: String, categoria: String) -> int:
	var nivel := int(detalhe_carro(nome)["upgrades"].get(categoria, 0))
	if nivel >= 3:
		return -1
	var fator := clampf(float(desempenho_base(nome)["preco"]) / 4000.0, 0.6, 3.0)
	return int(round(float(CUSTO_UPGRADE_BASE[nivel]) * fator / 10.0)) * 10


func comprar_upgrade(nome: String, categoria: String) -> String:
	var det := detalhe_carro(nome)
	var nivel := int(det["upgrades"].get(categoria, 0))
	var info_up: Dictionary = UPGRADES_CARRO[categoria]
	if nivel >= 3:
		return "" + str(info_up["nome"]) + " do " + nome + " já está no nível máximo (3)."
	var custo := custo_upgrade(nome, categoria)
	if dinheiro < custo:
		return str(info_up["nome"]) + " nível " + str(nivel + 1) + " custa $" + str(custo) + " e você tem $" + str(dinheiro) + "."
	dinheiro -= custo
	registrar_transacao("Upgrade " + str(info_up["nome"]) + " nv." + str(nivel + 1) + ": " + nome, -custo)
	det["upgrades"][categoria] = nivel + 1
	if categoria == "nitro":
		det["nitro_carga"] = 100.0
	estilo += 2
	salvar()
	return "" + str(info_up["nome"]) + " do " + nome + " agora é nível " + str(nivel + 1) + " ($" + str(custo) + "). " + str(info_up["descricao"]) + "."


func trocar_cor_carro(nome: String, cor: Color, nome_cor: String) -> String:
	var custo := 150
	if dinheiro < custo:
		return "Pintura nova custa $" + str(custo) + " e você tem $" + str(dinheiro) + "."
	dinheiro -= custo
	registrar_transacao("Pintura " + nome_cor + ": " + nome, -custo)
	detalhe_carro(nome)["cor"] = cor.to_html()
	if carro == nome:
		carro_cor = cor
	estilo += 1
	salvar()
	return "" + nome + " pintado de " + nome_cor + " por $" + str(custo) + "."


func aplicar_dano_carro(nome: String, quantidade: float) -> float:
	var det := detalhe_carro(nome)
	det["dano"] = clampf(float(det.get("dano", 0.0)) + quantidade, 0.0, 100.0)
	return float(det["dano"])


func cobrar_multa(valor: int, motivo: String) -> String:
	var pago := mini(dinheiro, valor)
	dinheiro -= pago
	if pago < valor:
		divida += valor - pago
	multas_pagas += 1
	mudar_reputacao(-2)
	registrar_transacao("Multa: " + motivo, -pago)
	salvar()
	return "Multa de $" + str(valor) + " (" + motivo + ")" + (" — parte virou dívida." if pago < valor else ".") + " Reputação -2."


func chamar_guincho() -> String:
	var custo := 150
	var pago := mini(dinheiro, custo)
	dinheiro -= pago
	if pago < custo:
		divida += custo - pago
	registrar_transacao("Guincho até a concessionária", -pago)
	avancar_tempo(0.5)
	salvar()
	return "Guincho chamado ($" + str(custo) + "): carro levado à Concessionária Aurora."


func concluir_corrida(posicao: int, tempo_corrida: float) -> String:
	gerar_eventos_do_dia()
	for ev in cv_eventos:
		if str(ev["id"]) == "corrida":
			ev["participado"] = true
	var premios := [800, 400, 200, 50]
	var premio: int = premios[clampi(posicao - 1, 0, 3)]
	dinheiro += premio
	registrar_transacao("Prêmio da corrida de rua (" + str(posicao) + "º lugar)", premio)
	reputacao += [10, 6, 3, 1][clampi(posicao - 1, 0, 3)]
	estilo += [6, 4, 2, 0][clampi(posicao - 1, 0, 3)]
	gastar_energia(6.0)
	if posicao == 1:
		corrida_vitorias += 1
	if corrida_melhor_tempo <= 0.0 or tempo_corrida < corrida_melhor_tempo:
		corrida_melhor_tempo = tempo_corrida
	registrar_escolha("Correu na corrida de rua: " + str(posicao) + "º lugar")
	salvar()
	var medalha: String = ["", "", "", ""][clampi(posicao - 1, 0, 3)]
	return medalha + " Você terminou em " + str(posicao) + "º lugar em " + str(snappedf(tempo_corrida, 0.1)) + "s e ganhou $" + str(premio) + "!"


# ================= CASSINO E LOJAS (v18) =================

func limite_aposta_cassino() -> int:
	match nivel_vida():
		0: return 200
		1: return 500
		2: return 1000
		3: return 2500
		_: return 5000

func comprar_fichas(valor: int) -> String:
	if valor <= 0 or dinheiro < valor:
		return "Você precisa de $" + str(valor) + " para comprar essas fichas (tem $" + str(dinheiro) + ")."
	dinheiro -= valor
	fichas += valor
	registrar_transacao("Cassino: comprou fichas", -valor)
	salvar()
	return "Você trocou $" + str(valor) + " por " + str(valor) + " fichas. Saldo de fichas: " + str(fichas) + "."

func sacar_fichas(valor: int) -> String:
	var v := mini(valor, fichas)
	if v <= 0:
		return "Você não tem fichas para trocar. Compre fichas no balcão primeiro."
	fichas -= v
	dinheiro += v
	registrar_transacao("Cassino: trocou fichas por dinheiro", v)
	salvar()
	return "Você trocou " + str(v) + " fichas por $" + str(v) + ". Fichas restantes: " + str(fichas) + "."

func validar_aposta_fichas(aposta: int) -> String:
	if aposta >= 1000 and esta_barrado():
		return "Mesa VIP barrada depois do escândalo (até o dia " + str(barrado_ate_dia + 1) + "). Aposte baixo ou recupere a reputação."
	if aposta <= 0:
		return "Escolha um valor de aposta."
	if aposta > limite_aposta_cassino():
		return "Seu nível " + titulo_vida() + " aposta até " + str(limite_aposta_cassino()) + " fichas por vez. Suba de nível para mesas maiores."
	if fichas < aposta:
		return "Você tem " + str(fichas) + " fichas e a aposta é " + str(aposta) + ". Compre fichas no balcão."
	return ""

func premio_cassino(base: int) -> int:
	return base * (2 if not evento_ativo_no_local("cassino").is_empty() else 1)

func nome_carta(carta: int) -> String:
	var valores := ["", "", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
	var naipes := ["♠", "♥", "♦", "♣"]
	return valores[carta % 100] + naipes[carta / 100]

func sortear_cartas(quantidade: int, usadas: Array = []) -> Array:
	var baralho: Array = []
	for naipe in range(4):
		for valor in range(2, 15):
			var carta := naipe * 100 + valor
			if not usadas.has(carta):
				baralho.append(carta)
	baralho.shuffle()
	return baralho.slice(0, quantidade)

func texto_mao(mao: Array) -> String:
	var partes: Array = []
	for carta in mao:
		partes.append(nome_carta(int(carta)))
	return " ".join(partes)

func avaliar_mao_poquer(mao: Array) -> Array:
	# Devolve [categoria 0..8, desempate, nome]
	var valores: Array = []
	var naipes: Array = []
	for carta in mao:
		valores.append(int(carta) % 100)
		naipes.append(int(carta) / 100)
	valores.sort()
	valores.reverse()
	var flush := true
	for n in naipes:
		if n != naipes[0]:
			flush = false
	var unicos: Array = []
	for v in valores:
		if not unicos.has(v):
			unicos.append(v)
	var sequencia := false
	var topo_seq := 0
	if unicos.size() == 5:
		if int(unicos[0]) - int(unicos[4]) == 4:
			sequencia = true
			topo_seq = int(unicos[0])
		elif unicos == [14, 5, 4, 3, 2]:
			sequencia = true
			topo_seq = 5
	var contagens: Array = []
	for v in unicos:
		contagens.append([valores.count(v), v])
	contagens.sort_custom(func(a: Array, b: Array) -> bool:
		return int(a[0]) > int(b[0]) or (int(a[0]) == int(b[0]) and int(a[1]) > int(b[1])))
	var desempate := 0
	for i in range(contagens.size()):
		desempate += int(contagens[i][1]) * int(pow(15, 4 - i))
	if sequencia and flush:
		return [8, topo_seq, "Straight flush"]
	if int(contagens[0][0]) == 4:
		return [7, desempate, "Quadra"]
	if int(contagens[0][0]) == 3 and contagens.size() > 1 and int(contagens[1][0]) == 2:
		return [6, desempate, "Full house"]
	if flush:
		return [5, desempate, "Flush"]
	if sequencia:
		return [4, topo_seq, "Sequência"]
	if int(contagens[0][0]) == 3:
		return [3, desempate, "Trinca"]
	if int(contagens[0][0]) == 2 and contagens.size() > 1 and int(contagens[1][0]) == 2:
		return [2, desempate, "Dois pares"]
	if int(contagens[0][0]) == 2:
		return [1, desempate, "Um par"]
	return [0, desempate, "Carta alta"]

func resolver_poquer(mao_jogador: Array, mao_adversario: Array, aposta: int) -> String:
	var erro := validar_aposta_fichas(aposta)
	if erro != "":
		return erro
	fichas -= aposta
	apostas += 1
	registrar_aposta_vicio(aposta)
	gastar_energia(6.0)
	avancar_tempo(0.5)
	var minha := avaliar_mao_poquer(mao_jogador)
	var dele := avaliar_mao_poquer(mao_adversario)
	var cabecalho := "Sua mão: " + texto_mao(mao_jogador) + " (" + str(minha[2]) + ")\nAdversário: " + texto_mao(mao_adversario) + " (" + str(dele[2]) + ")\n"
	if int(minha[0]) > int(dele[0]) or (int(minha[0]) == int(dele[0]) and int(minha[1]) > int(dele[1])):
		var premio := premio_cassino(aposta * 2)
		fichas += premio
		reputacao += 4
		registrar_transacao("Cassino: prêmio do pôquer (fichas)", premio)
		registrar_escolha("Venceu no pôquer de 5 cartas")
		salvar()
		return cabecalho + "Você venceu e recebeu " + str(premio) + " fichas! Saldo: " + str(fichas) + " fichas."
	if int(minha[0]) == int(dele[0]) and int(minha[1]) == int(dele[1]):
		fichas += aposta
		salvar()
		return cabecalho + "Empate! Sua aposta de " + str(aposta) + " fichas voltou."
	registrar_transacao("Cassino: perdeu no pôquer (fichas)", -aposta)
	registrar_escolha("Perdeu no pôquer de 5 cartas")
	salvar()
	return cabecalho + "A casa venceu desta vez. -" + str(aposta) + " fichas. Saldo: " + str(fichas) + "."

func valor_blackjack(mao: Array) -> int:
	var total := 0
	var ases := 0
	for carta in mao:
		var v := int(carta) % 100
		if v == 14:
			ases += 1
			total += 11
		else:
			total += mini(v, 10)
	while total > 21 and ases > 0:
		total -= 10
		ases -= 1
	return total

func resolver_blackjack(mao_jogador: Array, mao_dealer: Array, aposta: int, dobrou: bool = false) -> String:
	# A aposta ja foi debitada ao abrir a mao (e o dobro ao dobrar)
	apostas += 1
	registrar_aposta_vicio(aposta)
	gastar_energia(4.0)
	avancar_tempo(0.35)
	var meu := valor_blackjack(mao_jogador)
	var dele := valor_blackjack(mao_dealer)
	var cabecalho := "Sua mão: " + texto_mao(mao_jogador) + " = " + str(meu) + "\nDealer: " + texto_mao(mao_dealer) + " = " + str(dele) + "\n"
	var premio := 0
	var fim := ""
	if meu > 21:
		fim = "Estourou! A casa fica com " + str(aposta) + " fichas."
	elif dele > 21 or meu > dele:
		premio = premio_cassino(aposta * 2)
		if mao_jogador.size() == 2 and meu == 21:
			premio = premio_cassino(aposta + int(aposta * 1.5))
			fim = "BLACKJACK! Pagamento 3:2 — você recebeu " + str(premio) + " fichas!"
		else:
			fim = "Você venceu e recebeu " + str(premio) + " fichas!"
		reputacao += 3
	elif meu == dele:
		premio = aposta
		fim = "Empate. Suas " + str(aposta) + " fichas voltaram."
	else:
		fim = "O dealer venceu. -" + str(aposta) + " fichas."
	fichas += premio
	if premio > aposta:
		registrar_transacao("Cassino: prêmio do blackjack (fichas)", premio)
	elif premio == 0:
		registrar_transacao("Cassino: perdeu no blackjack (fichas)", -aposta)
	registrar_escolha("Jogou blackjack no Cassino Neon")
	salvar()
	return cabecalho + fim + " Saldo: " + str(fichas) + " fichas."

func jogar_roleta_completa(tipo: String, aposta: int, numero_escolhido: int = -1) -> String:
	var erro := validar_aposta_fichas(aposta)
	if erro != "":
		return erro
	fichas -= aposta
	apostas += 1
	registrar_aposta_vicio(aposta)
	avancar_tempo(0.35)
	gastar_energia(3.0)
	var vermelhos := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
	var numero := randi_range(0, 36)
	var cor := "verde" if numero == 0 else ("vermelho" if vermelhos.has(numero) else "preto")
	var ganhou := false
	var multiplicador := 2
	match tipo:
		"vermelho": ganhou = cor == "vermelho"
		"preto": ganhou = cor == "preto"
		"par": ganhou = numero != 0 and numero % 2 == 0
		"impar": ganhou = numero % 2 == 1
		"duzia1": ganhou = numero >= 1 and numero <= 12; multiplicador = 3
		"duzia2": ganhou = numero >= 13 and numero <= 24; multiplicador = 3
		"duzia3": ganhou = numero >= 25 and numero <= 36; multiplicador = 3
		"numero": ganhou = numero == numero_escolhido; multiplicador = 36
	if ganhou:
		var premio := premio_cassino(aposta * multiplicador)
		fichas += premio
		reputacao += 3
		registrar_transacao("Cassino: prêmio da roleta (fichas)", premio)
		salvar()
		return "Caiu o " + str(numero) + " " + cor + "! Você ganhou " + str(premio) + " fichas (pagamento " + str(multiplicador) + "x). Saldo: " + str(fichas) + "."
	registrar_transacao("Cassino: perdeu na roleta (fichas)", -aposta)
	salvar()
	return "Caiu o " + str(numero) + " " + cor + ". A roleta ficou com " + str(aposta) + " fichas. Saldo: " + str(fichas) + "."

func jogar_caca_niquel(aposta: int) -> String:
	var erro := validar_aposta_fichas(aposta)
	if erro != "":
		return erro
	fichas -= aposta
	apostas += 1
	registrar_aposta_vicio(aposta)
	avancar_tempo(0.2)
	jackpot += maxi(5, int(aposta * 0.1))
	var simbolos := ["♥", "♦", "♣", "★", "$", "7"]
	var rolos: Array = []
	for i in range(3):
		rolos.append(simbolos[randi_range(0, simbolos.size() - 1)])
	var tela := " ".join(rolos)
	if rolos[0] == "7" and rolos[1] == "7" and rolos[2] == "7":
		var premio_jackpot := premio_cassino(jackpot)
		fichas += premio_jackpot
		reputacao += 15
		registrar_transacao("Cassino: JACKPOT do caça-níqueis", premio_jackpot)
		registrar_escolha("Ganhou o jackpot do caça-níqueis")
		jackpot = 5000
		salvar()
		return "" + tela + "\nJACKPOT!!! Você ganhou " + str(premio_jackpot) + " fichas! A máquina inteira piscou. Saldo: " + str(fichas) + "."
	if rolos[0] == rolos[1] and rolos[1] == rolos[2]:
		var premio := premio_cassino(aposta * 10)
		fichas += premio
		reputacao += 5
		registrar_transacao("Cassino: prêmio do caça-níqueis", premio)
		salvar()
		return "" + tela + "\nTrês iguais! Você ganhou " + str(premio) + " fichas. Jackpot atual: " + str(jackpot) + "."
	if rolos[0] == rolos[1] or rolos[1] == rolos[2] or rolos[0] == rolos[2]:
		var premio2 := premio_cassino(aposta * 2)
		fichas += premio2
		salvar()
		return "" + tela + "\nParzinho! Você recebeu " + str(premio2) + " fichas. Jackpot: " + str(jackpot) + "."
	registrar_transacao("Cassino: perdeu no caça-níqueis", -aposta)
	salvar()
	return "" + tela + "\nNada desta vez. -" + str(aposta) + " fichas. O jackpot subiu para " + str(jackpot) + "."

func desconto_transporte() -> float:
	if celular_nivel >= 3:
		return 0.30
	if celular_nivel >= 2:
		return 0.15
	return 0.0

# ================= MAIS LOJAS E EMPREGOS (v19): COMPRAS, MOCHILA, FIDELIDADE =================

func loja_da_promocao() -> String:
	var lojas := LOJAS_NOVAS.keys()
	lojas.sort()
	return str(lojas[(dia * 7 + 3) % lojas.size()])


func texto_promocao(loja: String) -> String:
	if loja == loja_da_promocao():
		return "PROMOÇÃO DO DIA nesta loja: -25% em tudo!"
	return "Promoção do dia: " + str(NOMES_LOCAIS.get(loja_da_promocao(), loja_da_promocao())) + " -25%."


func pontos_fidelidade(loja: String) -> int:
	return int(fidelidade.get(loja, 0))


func desconto_fidelidade(loja: String) -> float:
	var pontos := pontos_fidelidade(loja)
	if pontos >= 300:
		return 0.15
	if pontos >= 150:
		return 0.10
	if pontos >= 60:
		return 0.05
	return 0.0


func texto_fidelidade(loja: String) -> String:
	var pontos := pontos_fidelidade(loja)
	var desconto := int(desconto_fidelidade(loja) * 100.0)
	var proxima := ""
	if pontos < 60:
		proxima = " (60 pts = -5%)"
	elif pontos < 150:
		proxima = " (150 pts = -10%)"
	elif pontos < 300:
		proxima = " (300 pts = -15%)"
	return "★ Fidelidade " + str(NOMES_LOCAIS.get(loja, loja)) + ": " + str(pontos) + " pts" + (" = -" + str(desconto) + "%" if desconto > 0 else "") + proxima


func preco_loja(loja: String, item: Dictionary) -> int:
	if str(item.get("id", "")) == "treino" and plano_academia_ate >= dia:
		return 0
	var preco := float(int(item["preco"])) * (1.0 - desconto_vida())
	if loja == loja_da_promocao():
		preco *= 0.75
	preco *= 1.0 - desconto_fidelidade(loja)
	return maxi(1, int(round(preco)))


func buscar_item(item_id: String) -> Dictionary:
	for loja in LOJAS_NOVAS:
		for item in LOJAS_NOVAS[loja]:
			if str(item["id"]) == item_id:
				var copia: Dictionary = item.duplicate()
				copia["loja"] = loja
				return copia
	return {}


func item_repetivel(loja: String, item: Dictionary) -> bool:
	return bool(item.get("repetivel", false)) or loja == "mercado" or loja == "barbearia"


func adicionar_mochila(item_id: String, quantidade: int = 1) -> void:
	mochila[item_id] = int(mochila.get(item_id, 0)) + quantidade
	sincronizar_comida_mochila()


func sincronizar_comida_mochila() -> void:
	var total := 0
	for item_id in mochila:
		var item := buscar_item(str(item_id))
		if str(item.get("tipo", "")) == "mochila":
			total += int(mochila[item_id])
	comida_mochila = total


func aplicar_efeito_item(loja: String, item: Dictionary) -> String:
	var item_id := str(item["id"])
	estilo += int(item.get("estilo", 0))
	var extra := ""
	match item_id:
		"celular2":
			celular_nivel = maxi(celular_nivel, 2)
			extra = " Táxi e ônibus agora têm 15% de desconto."
		"celular3":
			celular_nivel = 3
			extra = " Táxi e ônibus agora têm 30% de desconto."
		"bike", "ebike":
			bike_tipo = item_id
			bike_pos = [-132.0, 30.0]
			bike_bateria = 100.0
			extra = " Ela está estacionada na porta da Pedal Neon: chegue perto e aperte INTERAGIR para pedalar."
		"combo_visual":
			reputacao += 3
		"treino":
			ultimo_treino_dia = dia
			treinos += 1
			gastar_energia(15.0)
			estilo += 3
			reputacao += 1
			extra = " Treino feito: estilo +3, reputação +1, energia -15. Total de treinos: " + str(treinos) + "."
		"plano_academia":
			plano_academia_ate = dia + 30
			extra = " Plano ativo até o dia " + str(plano_academia_ate) + ": treino grátis todo dia."
		"revisao_bike":
			bike_bateria = 100.0
			extra = " Bike revisada e bateria cheia."
		"lavagem_carro":
			reputacao += 1
			var det_lav := detalhe_carro(carro)
			det_lav["dano"] = maxf(0.0, float(det_lav.get("dano", 0.0)) - 5.0)
			extra = " " + carro + " brilhando para a noite."
		"alinhamento":
			var det_ali := detalhe_carro(carro)
			det_ali["dano"] = maxf(0.0, float(det_ali.get("dano", 0.0)) - 25.0)
			extra = " Dano do " + carro + " agora é " + str(int(float(det_ali["dano"]))) + "%."
		"recarga_patinete":
			patinete_bateria = 100.0
			extra = " Patinete com bateria cheia."
		"seguro_moradia":
			seguro_moradia_ate = dia + 28
			extra = " Seguro ativo até o dia " + str(seguro_moradia_ate) + ": moradia 20% mais barata nas contas."
		"avaliacao_imovel":
			reputacao += 3
			extra = " Moradias: apartamento $" + str(PRECO_APARTAMENTO) + " para alugar, Cobertura Neon $" + str(PRECO_COBERTURA) + " para comprar."
		"livro_cidade":
			reputacao += 3
		"violao":
			reputacao += 5
		"caderno":
			reputacao += 1
	if str(item.get("tipo", "")) == "mochila" or str(item.get("tipo", "")) == "presente":
		adicionar_mochila(item_id)
		extra += " Guardado na mochila (celular, aba Mochila)."
	if not item_repetivel(loja, item):
		inventario[item_id] = true
	return extra


func bloqueio_compra(loja: String, item: Dictionary) -> String:
	var item_id := str(item["id"])
	if not item_repetivel(loja, item) and inventario.has(item_id):
		return "Você já tem: " + str(item["nome"]) + "."
	match item_id:
		"treino":
			if ultimo_treino_dia == dia:
				return "Você já treinou hoje. Volte amanhã para o próximo treino!"
			if energia < 20:
				return "Energia baixa demais para treinar. Coma algo ou descanse antes."
		"revisao_bike":
			if bike_tipo == "":
				return "Você ainda não tem bike. Compre uma na Pedal Neon Bikes."
		"lavagem_carro", "alinhamento":
			if carro == "Nenhum" or carros.is_empty():
				return "Você ainda não tem carro para esse serviço."
			if item_id == "alinhamento" and float(detalhe_carro(carro).get("dano", 0.0)) <= 0.0:
				return "Seu carro está sem dano. Nada para alinhar!"
		"recarga_patinete":
			if not patinete_alugado:
				return "Você não está com patinete alugado agora."
		"planta_casa", "decoracao_casa":
			if moradia == "hotel":
				return "Isso é para apartamento ou cobertura. Alugue um na Imobiliária Aurora ou no hotel."
	return ""


func comprar_item_loja(loja: String, item_id: String) -> String:
	if not LOJAS_NOVAS.has(loja):
		return "Loja desconhecida."
	for item in LOJAS_NOVAS[loja]:
		if str(item["id"]) != item_id:
			continue
		var bloqueio := bloqueio_compra(loja, item)
		if bloqueio != "":
			return bloqueio
		var preco := preco_loja(loja, item)
		if dinheiro < preco:
			return "Dinheiro insuficiente: " + str(item["nome"]) + " custa $" + str(preco) + " e você tem $" + str(dinheiro) + "."
		dinheiro -= preco
		if preco > 0:
			registrar_transacao(str(item["nome"]) + " (" + str(NOMES_LOCAIS.get(loja, loja)) + ")", -preco)
		var pontos := maxi(1, preco / 10) if preco > 0 else 2
		fidelidade[loja] = pontos_fidelidade(loja) + pontos
		var extra := aplicar_efeito_item(loja, item)
		avancar_tempo(0.4)
		registrar_escolha("Comprou " + str(item["nome"]) + " na " + str(NOMES_LOCAIS.get(loja, loja)))
		verificar_subida_nivel()
		salvar()
		var preco_txt := "grátis pelo plano" if preco == 0 else "$" + str(preco)
		return "» " + str(item["nome"]) + " por " + preco_txt + "." + extra + " ★ +" + str(pontos) + " pts de fidelidade (" + str(pontos_fidelidade(loja)) + " no total)."
	return "Item não encontrado."


func encomendar_item(loja: String, item_id: String) -> String:
	if not LOJAS_NOVAS.has(loja):
		return "Loja desconhecida."
	for item in LOJAS_NOVAS[loja]:
		if str(item["id"]) != item_id:
			continue
		if item_repetivel(loja, item):
			return "Encomenda é para itens grandes/únicos. Esse você leva na hora."
		var bloqueio := bloqueio_compra(loja, item)
		if bloqueio != "":
			return bloqueio
		for enc in encomendas:
			if str(enc.get("item_id", "")) == item_id:
				return "Você já encomendou esse item. Ele chega amanhã em casa."
		var preco := preco_loja(loja, item) + 40
		if dinheiro < preco:
			return "Dinheiro insuficiente: encomenda custa $" + str(preco) + " (item + $40 de entrega)."
		dinheiro -= preco
		registrar_transacao("Encomenda: " + str(item["nome"]) + " (" + str(NOMES_LOCAIS.get(loja, loja)) + ")", -preco)
		fidelidade[loja] = pontos_fidelidade(loja) + maxi(1, preco / 10)
		encomendas.append({"loja": loja, "item_id": item_id, "dia_entrega": dia + 1})
		registrar_escolha("Encomendou " + str(item["nome"]) + " para entregar em casa")
		salvar()
		return "Encomenda feita: " + str(item["nome"]) + " por $" + str(preco) + ". Chega amanhã na sua moradia (" + str(MORADIAS[moradia]["nome"]) + ")."
	return "Item não encontrado."


func entregar_encomendas() -> void:
	var restantes: Array = []
	for enc in encomendas:
		if int(enc.get("dia_entrega", 0)) <= dia:
			var item := buscar_item(str(enc.get("item_id", "")))
			if not item.is_empty():
				aplicar_efeito_item(str(enc.get("loja", "")), item)
				cv_notificacoes.append("Encomenda entregue em casa: " + str(item["nome"]) + ".")
		else:
			restantes.append(enc)
	encomendas = restantes


func usar_item_mochila(item_id: String) -> String:
	if int(mochila.get(item_id, 0)) <= 0:
		return "Você não tem esse item na mochila."
	var item := buscar_item(item_id)
	if item.is_empty():
		return "Item desconhecido."
	if str(item.get("tipo", "")) == "presente":
		return str(item["nome"]) + " é presente: entregue para a Luna ou para um pedestre conversando com eles."
	if str(item.get("tipo", "")) != "mochila":
		return "Esse item não se usa da mochila."
	mochila[item_id] = int(mochila[item_id]) - 1
	if int(mochila[item_id]) <= 0:
		mochila.erase(item_id)
	sincronizar_comida_mochila()
	recuperar_energia(float(int(item.get("energia", 30))))
	ajustar_necessidade("fome", 45.0)
	ajustar_necessidade("conforto", 8.0)
	avancar_tempo(0.2)
	salvar()
	return "Você usou " + str(item["nome"]) + ": energia +" + str(int(item.get("energia", 30))) + " (agora " + str(energia) + ")."


func presente_na_mochila() -> Dictionary:
	for item_id in mochila:
		var item := buscar_item(str(item_id))
		if str(item.get("tipo", "")) == "presente" and int(mochila[item_id]) > 0:
			return item
	return {}


func dar_presente(item_id: String, eh_luna: bool) -> String:
	if int(mochila.get(item_id, 0)) <= 0:
		return "Você não tem esse presente na mochila."
	var item := buscar_item(item_id)
	mochila[item_id] = int(mochila[item_id]) - 1
	if int(mochila[item_id]) <= 0:
		mochila.erase(item_id)
	presentes_dados += 1
	evoluir_traco("generoso", 3)
	ajustar_necessidade("social", 15.0)
	if eh_luna:
		mudar_afinidade(int(item.get("afinidade", 1)))
		reputacao += 1
		registrar_escolha("Deu " + str(item["nome"]) + " de presente para a Luna")
		salvar()
		return "Luna recebeu " + str(item["nome"]) + ": afinidade +" + str(int(item.get("afinidade", 1))) + " (" + coracoes() + ")."
	reputacao += 2
	registrar_escolha("Deu " + str(item["nome"]) + " de presente na rua")
	salvar()
	return "Presente entregue: reputação +2."


func texto_mochila() -> String:
	if mochila.is_empty():
		return "Mochila vazia. Compre lanches no Mercado 24h, vitaminas na Farmácia Vida e presentes na Floricultura Lírio."
	var linhas: Array[String] = []
	var ids := mochila.keys()
	ids.sort()
	for item_id in ids:
		var item := buscar_item(str(item_id))
		var efeito := ""
		if str(item.get("tipo", "")) == "presente":
			efeito = "presente (Luna +" + str(int(item.get("afinidade", 1))) + " afinidade)"
		elif str(item.get("tipo", "")) == "mochila":
			efeito = "+" + str(int(item.get("energia", 0))) + " energia"
		linhas.append("• " + str(item.get("nome", item_id)) + " ×" + str(int(mochila[item_id])) + " — " + efeito)
	return "
".join(linhas)


func texto_fidelidades() -> String:
	var linhas: Array[String] = []
	for loja in LOJAS_NOVAS:
		if pontos_fidelidade(loja) > 0:
			linhas.append(texto_fidelidade(loja))
	if linhas.is_empty():
		return "Nenhum ponto ainda: comprar nas lojas gera pontos que viram desconto (60/150/300 pts = -5%/-10%/-15%)."
	return "
".join(linhas)


func comer_da_mochila() -> String:
	# Compatibilidade: usa o item de energia mais forte da mochila
	var melhor_id := ""
	var melhor_energia := -1
	for item_id in mochila:
		var item := buscar_item(str(item_id))
		if str(item.get("tipo", "")) == "mochila" and int(item.get("energia", 0)) > melhor_energia:
			melhor_energia = int(item.get("energia", 0))
			melhor_id = str(item_id)
	if melhor_id == "":
		return "Mochila vazia. Compre lanches no Mercado 24h ou vitaminas na Farmácia Vida 24h."
	return usar_item_mochila(melhor_id)

# ----- Distritos e pontos de interesse do vale (v20) -----
func registrar_distrito(nome: String) -> bool:
	if nome == "" or distritos_visitados.has(nome):
		return false
	distritos_visitados.append(nome)
	estilo += 1
	salvar()
	return true


func ponto_interesse_disponivel(id: String) -> bool:
	return int(pontos_interesse_dia.get(id, 0)) != dia


func registrar_ponto_interesse(id: String) -> void:
	pontos_interesse_dia[id] = dia
	salvar()


func texto_distritos() -> String:
	return "Distritos conhecidos: " + str(distritos_visitados.size()) + "/11" + ((" — " + ", ".join(distritos_visitados)) if not distritos_visitados.is_empty() else "")

# ================= VIDA ADULTA (v21): SIMULADOR DE VIDA +18 =================
# Romance e intimidade entre adultos, sempre com consentimento e fade:
# nada grafico. Progresso E regresso financeiro/social de verdade.

const PERSONAGENS_VIDA := {
	"luna": {"nome": "Luna", "idade": 28, "papel": "A estrela da avenida", "local": "Avenida Neon", "personalidade": "Confiante, bem-humorada e exigente: repara em tudo.", "gosta": "charmoso"},
	"valentina": {"nome": "Valentina", "idade": 26, "papel": "Dançarina da Boate Eclipse", "local": "Boate Eclipse (noite)", "personalidade": "Intensa e divertida; odeia homem inseguro.", "gosta": "charmoso"},
	"marina": {"nome": "Marina", "idade": 31, "papel": "Crupiê do Cassino Neon", "local": "Porta do Cassino Neon", "personalidade": "Fria na mesa, afiada fora dela. Respeita quem joga limpo.", "gosta": "apostador"},
	"rafael": {"nome": "Rafael", "idade": 30, "papel": "Bartender do Restaurante Luxo", "local": "Restaurante Luxo", "personalidade": "Ouvinte nato, memória de elefante para drinks e segredos.", "gosta": "generoso"},
	"sofia": {"nome": "Sofia", "idade": 35, "papel": "Empresária de Henderson", "local": "Lago de Henderson (dia)", "personalidade": "Ambiciosa e direta; dinheiro e atitude chamam a atenção dela.", "gosta": "ambicioso"},
	"beatriz": {"nome": "Beatriz", "idade": 29, "papel": "Mecânica da Oficina Neon", "local": "Oficina & Lava-Car (dia)", "personalidade": "Mão na graxa, humor seco. Valoriza quem trabalha.", "gosta": "trabalhador"},
	"diego": {"nome": "Diego", "idade": 27, "papel": "Cantor de rua da Fremont", "local": "Downtown / Fremont (noite)", "personalidade": "Romântico incurável, vive de gorjeta e de sonho.", "gosta": "generoso"},
}

const EVENTOS_VIDA := [
	{"id": "negocio_arriscado", "titulo": "Negócio arriscado em Downtown", "quem": "Um conhecido do Dante", "texto": "Um conhecido oferece sociedade numa casa de shows em Downtown: $2.000 agora, pode dobrar em uma semana — ou sumir com seu dinheiro. O que você faz?", "opcoes": ["Investir $2.000 no negócio", "Recusar e guardar o dinheiro", "Investir só $500 para testar"]},
	{"id": "convite_dante", "titulo": "Convite do Dante", "quem": "Dante", "texto": "Dante te chama para uma noite VIP com os contatos dele: reputação sobe, mas você fica devendo um favor — e a Luna pode não gostar. Aceita?", "opcoes": ["Aceitar a noite VIP", "Recusar com classe", "Aceitar, mas avisar a Luna antes"]},
	{"id": "luna_compromisso", "titulo": "Luna quer compromisso", "quem": "Luna", "texto": "Luna, séria como nunca: \"Cansei de ser só a garota da avenida pra você. Ou a gente assume, ou eu sigo minha vida.\" O que responde?", "opcoes": ["Assumir namoro com a Luna", "Pedir mais tempo", "Terminar de vez"]},
	{"id": "investimento_sofia", "titulo": "Oportunidade da Sofia", "quem": "Sofia", "texto": "Sofia, a empresária de Henderson, oferece entrar num loteamento: $3.000 agora, retorno de $4.500 em 7 dias se o mercado ajudar. Topa?", "opcoes": ["Investir $3.000 com a Sofia", "Recusar por enquanto", "Negociar: investir $1.500"]},
	{"id": "trapaca_cassino", "titulo": "Tentação no cassino", "quem": "Um apostador veterano", "texto": "Um veterano sussurra um esquema para trapacear no pôquer: ganho fácil de fichas, mas se pegarem, é banimento e escândalo. E aí?", "opcoes": ["Entrar no esquema", "Recusar e jogar limpo", "Denunciar o esquema à casa"]},
	{"id": "agiota_cobranca", "titulo": "O agiota cobrou", "quem": "Seu Nilo, o agiota", "texto": "Seu Nilo aparece com dois seguranças: a dívida com ele está vencendo e os juros correm todo dia. Como resolve?", "opcoes": ["Pagar tudo agora", "Pedir prazo (juros sobem)", "Fugir da conversa"]},
	{"id": "gala_ricos", "titulo": "Convite para a gala", "quem": "Organização da Gala Neon", "texto": "Sua riqueza chamou atenção: convite para a Gala Neon, a noite mais exclusiva da cidade. Presença custa $600, mas abre portas. Vai?", "opcoes": ["Ir à gala ($600)", "Não ir desta vez", "Ir e levar um acompanhante ($900)"]},
	{"id": "parceiro_morar_junto", "titulo": "Morar junto?", "quem": "Seu parceiro(a)", "texto": "Seu parceiro(a) aparece com uma caixa de coisas: \"A gente já dorme junto quase toda noite. Por que não morar junto de verdade — e dividir as contas?\"", "opcoes": ["Aceitar: morar junto e dividir contas", "Pedir mais tempo", "Recusar: cada um no seu canto"]},
	{"id": "parceiro_casar", "titulo": "Pedido de casamento", "quem": "Seu parceiro(a)", "texto": "Anel na mão, olho marejado, Las Vegas brilhando atrás: \"Casa comigo? Tem uma capela linda a duas ruas daqui...\"", "opcoes": ["Aceitar e casar na capela ($2.000)", "Noivar primeiro, casar depois", "Recusar o pedido"]},
	{"id": "ex_voltando", "titulo": "Um ex voltou", "quem": "Um amor antigo", "texto": "Um ex reaparece na cidade, mais bonito(a) e cheio(a) de saudade: \"A gente errou uma vez. E se tentasse de novo — sem ninguém saber, por enquanto?\"", "opcoes": ["Dar uma chance escondida", "Recusar com respeito", "Contar tudo ao parceiro atual"]},
	{"id": "festa_exclusiva", "titulo": "Festa exclusiva", "quem": "Círculo dos ricos", "texto": "Convite dourado: festa fechada numa cobertura de Henderson, só quem importa na cidade. Entrada $500, contatos que valem ouro — e tentação por todo lado.", "opcoes": ["Ir e brilhar ($500)", "Ir com o parceiro ($800)", "Não ir"]},
	{"id": "fama_oportunidade", "titulo": "Chance de fama", "quem": "Produtor de TV local", "texto": "Um produtor quer você num reality sobre a vida noturna de Las Vegas: $3.000 e fama — mas sua vida amorosa vira espetáculo público.", "opcoes": ["Aceitar a fama ($3.000)", "Negociar privacidade ($1.500)", "Recusar e preservar a vida"]},
	{"id": "crise_casal", "titulo": "Crise no casal", "quem": "Seu parceiro(a)", "texto": "Mala pronta na porta e choro contido: \"Você vive para o trabalho e para a rua. Eu não sei mais se caibo na sua vida.\" É agora ou nunca.", "opcoes": ["Largar tudo e conversar a noite toda", "Propor terapia de casal ($400)", "Deixar ir embora"]},
	{"id": "carreira_vs_relacionamento", "titulo": "Carreira ou relacionamento?", "quem": "Seu chefe", "texto": "Promoção grande à vista — mas exige noites e fins de semana por um mês. Seu parceiro(a) já anda reclamando da sua ausência.", "opcoes": ["Aceitar a promoção e o risco", "Recusar pela relação", "Negociar meio-termo"]},
	{"id": "segredo_vazar", "titulo": "Segredo prestes a vazar", "quem": "Coluna social", "texto": "Uma jornalista descobriu um segredo seu — traição, dívida ou esquema — e oferece silêncio por $1.000. Se vazar, é escândalo.", "opcoes": ["Pagar pelo silêncio ($1.000)", "Assumir publicamente antes dela", "Ignorar e torcer"]},
	{"id": "sociedade_proposta", "titulo": "Proposta de sociedade", "quem": "Sofia / contatos", "texto": "Oportunidade de virar sócio de um negócio da cidade: $5.000 de entrada, lucro semanal se der certo — e dor de cabeça se der errado.", "opcoes": ["Entrar de sócio ($5.000)", "Entrar com metade ($2.500)", "Recusar"]},
	{"id": "fofoca_cidade", "titulo": "Fofoca na cidade", "quem": "Coluna social da avenida", "texto": "Seu nome anda na boca do povo pelos motivos errados. Uma jornalista quer sua versão. Como lida com a má fama?", "opcoes": ["Dar entrevista e assumir os erros", "Ignorar a fofoca", "Fazer uma boa ação pública ($300)"]},
]


func registrar_diario(texto: String) -> void:
	diario_vida.append("Dia " + str(dia) + " — " + texto)
	if diario_vida.size() > 60:
		diario_vida = diario_vida.slice(diario_vida.size() - 60)


func texto_diario() -> String:
	if diario_vida.is_empty():
		return "Diário vazio: suas escolhas vão escrever sua história aqui."
	var ultimas: Array = diario_vida.slice(maxi(0, diario_vida.size() - 10))
	ultimas.reverse()
	return "\n".join(ultimas)


# ----- Necessidades e humor -----
func ajustar_necessidade(nome: String, delta: float) -> void:
	if necessidades.has(nome):
		necessidades[nome] = clampf(float(necessidades[nome]) + delta, 0.0, 100.0)


func humor() -> int:
	var soma := energia_frac + float(necessidades["fome"]) + float(necessidades["higiene"]) + float(necessidades["diversao"]) + float(necessidades["social"]) + float(necessidades["conforto"])
	return clampi(int(round(soma / 6.0)), 0, 100)


func texto_humor() -> String:
	var h := humor()
	if h >= 75:
		return "Humor ótimo (" + str(h) + ")"
	if h >= 55:
		return "Humor bom (" + str(h) + ")"
	if h >= 38:
		return "Humor mais ou menos (" + str(h) + ")"
	if h >= 22:
		return "Humor ruim (" + str(h) + ") — gorjetas e diálogos sofrem"
	return "No limite (" + str(h) + ") — cuide das necessidades!"


func fator_humor_gorjeta() -> float:
	var h := humor()
	var base := 1.3 if h >= 75 else (1.1 if h >= 55 else (1.0 if h >= 38 else (0.7 if h >= 22 else 0.45)))
	# v22: estresse, ressaca e saude baixa derrubam o desempenho
	base *= clampf(1.0 - estresse / 260.0, 0.62, 1.0)
	base *= clampf(1.0 - ressaca / 210.0, 0.55, 1.0)
	if saude < 35.0:
		base *= 0.8
	return base


func barra_necessidade(valor: float) -> String:
	var cheios := clampi(int(round(valor / 10.0)), 0, 10)
	return "[" + "█".repeat(cheios) + "░".repeat(10 - cheios) + "] " + str(int(round(valor)))


func necessidade_mais_baixa() -> String:
	var pior := "energia"
	var menor := energia_frac
	for nome in necessidades:
		if float(necessidades[nome]) < menor:
			menor = float(necessidades[nome])
			pior = str(nome)
	return pior


func texto_necessidades() -> String:
	var linhas := texto_humor() + "\n"
	linhas += "⚡ Energia  " + barra_necessidade(energia_frac) + "\n"
	linhas += "Fome     " + barra_necessidade(float(necessidades["fome"])) + "\n"
	linhas += "Higiene  " + barra_necessidade(float(necessidades["higiene"])) + "\n"
	linhas += "Diversão " + barra_necessidade(float(necessidades["diversao"])) + "\n"
	linhas += "Social   " + barra_necessidade(float(necessidades["social"])) + "\n"
	linhas += "Conforto " + barra_necessidade(float(necessidades["conforto"]))
	if humor() < 38:
		linhas += "\n! Cuide primeiro de: " + necessidade_mais_baixa() + " (comer, banho, boate, conversar, descansar)."
	return linhas


func acao_vida(acao: String) -> String:
	match acao:
		"banho":
			if moradia == "rua":
				if dinheiro < 30:
					return "Sem teto e sem $30 para o banho do posto. A higiene continua no chão."
				dinheiro -= 30
				registrar_transacao("Banho no posto", -30)
			necessidades["higiene"] = 100.0
			ajustar_necessidade("conforto", 20.0)
			avancar_tempo(0.5)
			salvar()
			return "Banho tomado, roupa limpa, cheiro de gente rica. Higiene cheia!"
		"comer_fora":
			if dinheiro < 120:
				return "Refeição decente custa $120 (você tem $" + str(dinheiro) + "). Lanche da mochila quebra o galho."
			dinheiro -= 120
			registrar_transacao("Refeição completa", -120)
			necessidades["fome"] = 100.0
			recuperar_energia(25.0)
			ajustar_necessidade("conforto", 15.0)
			avancar_tempo(1.0)
			salvar()
			return "Barriga cheia e energia de volta. Fome zerada."
		"descansar":
			ajustar_necessidade("conforto", 45.0)
			estresse = clampf(estresse - 18.0, 0.0, 100.0)
			recuperar_energia(20.0)
			ajustar_necessidade("diversao", 10.0)
			avancar_tempo(1.5)
			salvar()
			return "Você descansou sem pressa. Conforto e energia recuperados."
		"curtir_noite":
			if dinheiro < 80:
				return "Noite na boate custa $80 de entrada e drinks (você tem $" + str(dinheiro) + ")."
			dinheiro -= 80
			registrar_transacao("Noite na boate", -80)
			necessidades["diversao"] = 100.0
			ajustar_necessidade("social", 40.0)
			gastar_energia(12.0)
			estresse = clampf(estresse - 16.0, 0.0, 100.0)
			ressaca = clampf(ressaca + 55.0, 0.0, 100.0)
			avancar_tempo(2.0)
			salvar()
			return "Música, neon e gente bonita: diversão cheia, social em alta. Amanhã a ressaca cobra..."
		"ajudar":
			if dinheiro < 100:
				return "Ajudar a comunidade custa $100 de doação (você tem $" + str(dinheiro) + ")."
			dinheiro -= 100
			registrar_transacao("Doação / boa ação", -100)
			mudar_reputacao(6)
			ajustar_necessidade("social", 25.0)
			evoluir_traco("generoso", 4)
			registrar_diario("Fez uma boa ação pública e a cidade notou")
			salvar()
			return "Boa ação registrada: reputação +6. É assim que se limpa um nome."
	return "Ação desconhecida."


# ----- Reputação, escândalo e regresso social -----
func mudar_reputacao(delta: int) -> void:
	reputacao = clampi(reputacao + delta, -60, 300)


func esta_barrado() -> bool:
	return dia <= barrado_ate_dia


func texto_reputacao_vida() -> String:
	var texto := "♥ Reputação: " + str(reputacao)
	if reputacao < 0:
		texto += " (MÁ FAMA — a cidade desconfia de você)"
	elif reputacao >= 60:
		texto += " (respeitado na cidade inteira)"
	if esta_barrado():
		texto += "\nBarrado de festa VIP e mesa VIP até o dia " + str(barrado_ate_dia + 1) + " (escândalo)."
	return texto


func gerar_escandalo(motivo: String) -> String:
	espalhar_fofoca(parceiro_atual(), motivo, 3)
	mudar_reputacao_circulo("boate", -6)
	mudar_reputacao_circulo("bairro", -6)
	mudar_reputacao_circulo("ricos", -8)
	escandalo_ate_dia = dia + 4
	barrado_ate_dia = dia + 3
	mudar_reputacao(-12)
	estilo = maxi(0, estilo - 5)
	ajustar_necessidade("social", -35.0)
	registrar_diario("ESCÂNDALO: " + motivo)
	cv_notificacoes.append("Escândalo! " + motivo + " Reputação -12 e barrado de VIP por 3 dias.")
	verificar_subida_nivel()
	salvar()
	return "ESCÂNDALO! " + motivo + " A coluna social da avenida só fala disso: reputação -12, estilo -5 e barrado de festa/mesa VIP por 3 dias. Recupere com boas ações."


# ----- Traços de personalidade -----
func evoluir_traco(nome: String, delta: int) -> void:
	if tracos.has(nome):
		tracos[nome] = clampi(int(tracos[nome]) + delta, 0, 100)


func traco_dominante() -> String:
	var melhor := ""
	var maior := 14
	for nome in tracos:
		if int(tracos[nome]) > maior:
			maior = int(tracos[nome])
			melhor = str(nome)
	return melhor


func texto_tracos() -> String:
	var nomes := {"charmoso": "Charmoso", "apostador": "Apostador", "trabalhador": "Trabalhador", "generoso": "Generoso", "ambicioso": "Ambicioso"}
	var linhas: Array[String] = []
	for nome in nomes:
		linhas.append(str(nomes[nome]) + " " + barra_necessidade(float(int(tracos.get(nome, 0)))))
	var dominante := traco_dominante()
	if dominante != "":
		linhas.append("Traço dominante: " + str(nomes[dominante]) + " — abre opções especiais de diálogo.")
	else:
		linhas.append("Seus traços nascem das suas escolhas: flertar, apostar, trabalhar, presentear, investir.")
	return "\n".join(linhas)


# ----- Relacionamentos adultos -----
func relacionamento(id: String) -> Dictionary:
	if not relacionamentos.has(id):
		var base := {"amizade": 0, "romance": 0, "confianca": 0, "ciume": 0, "status": "desconhecido", "encontros": 0, "satisfacao": 55.0, "humor_parceiro": 65.0, "dias_juntos": 0, "ultimo_contato_dia": 0, "crise": false}
		if id == "luna":
			base["amizade"] = clampi(afinidade * 8, 0, 100)
			base["romance"] = clampi(afinidade * 9, 0, 100)
			base["confianca"] = clampi(afinidade * 7, 0, 100)
			base["status"] = "conhecido" if hist_etapa >= 1 else "desconhecido"
		relacionamentos[id] = base
	var rel_existente: Dictionary = relacionamentos[id]
	for campo_v22 in ["satisfacao", "humor_parceiro", "dias_juntos", "ultimo_contato_dia", "crise"]:
		if not rel_existente.has(campo_v22):
			rel_existente[campo_v22] = {"satisfacao": 55.0, "humor_parceiro": 65.0, "dias_juntos": 0, "ultimo_contato_dia": 0, "crise": false}[campo_v22]
	return rel_existente


func namorando_com() -> String:
	for id in relacionamentos:
		if comprometido(str(relacionamentos[id].get("status", ""))):
			return str(id)
	return ""


func nome_personagem(id: String) -> String:
	return str(PERSONAGENS_VIDA.get(id, {}).get("nome", id))


func mudar_rel(id: String, campo: String, delta: int) -> void:
	var rel := relacionamento(id)
	rel[campo] = clampi(int(rel.get(campo, 0)) + delta, 0, 100)
	if id == "luna":
		afinidade = clampi(int(round(float(int(rel["romance"])) / 10.0)), 0, 10)


func texto_relacionamento(id: String) -> String:
	var p: Dictionary = PERSONAGENS_VIDA[id]
	var rel := relacionamento(id)
	var status_txt: String = str({"desconhecido": "não conhece", "conhecido": "conhecido(a)", "ficando": "ficando", "namoro": "♥ NAMORANDO", "morando": "MORANDO JUNTO", "noivado": "NOIVADO(A)", "casado": "CASADO(A)", "ex": "ex"}.get(str(rel["status"]), str(rel["status"])))
	if bool(rel.get("crise", false)):
		status_txt += " ! EM CRISE"
	var linha_rel := str(p["nome"]) + " (" + str(int(p["idade"])) + ", " + str(p["papel"]) + ") — " + status_txt + "\nAmizade " + str(int(rel["amizade"])) + " • Romance " + str(int(rel["romance"])) + " • Confiança " + str(int(rel["confianca"])) + " • Ciúme " + str(int(rel["ciume"]))
	if comprometido(str(rel["status"])):
		linha_rel += "\nSatisfação do casal " + str(int(float(rel.get("satisfacao", 55.0)))) + " • humor dele(a) " + str(int(float(rel.get("humor_parceiro", 65.0)))) + " • " + str(int(rel.get("dias_juntos", 0))) + " dia(s) juntos"
	return linha_rel


func texto_relacionamentos() -> String:
	var linhas: Array[String] = []
	for id in PERSONAGENS_VIDA:
		var rel := relacionamento(str(id))
		if str(rel["status"]) != "desconhecido":
			linhas.append(texto_relacionamento(str(id)))
	if linhas.is_empty():
		return "Ninguém ainda: fale com as pessoas nomeadas da cidade (Luna, Valentina, Marina, Rafael, Sofia, Beatriz, Diego)."
	var namoro := namorando_com()
	var cabeca := ("♥ Compromisso: " + nome_personagem(namoro) + " (" + str(relacionamento(namoro)["status"]) + ")\n") if namoro != "" else "Solteiro(a) na cidade que nunca dorme.\n"
	return cabeca + "\n".join(linhas)


func verificar_ciume(id_alvo: String, intensidade: int) -> String:
	var namoro := namorando_com()
	if namoro == "" or namoro == id_alvo:
		return ""
	mudar_rel(namoro, "ciume", intensidade)
	var ciume_atual := int(relacionamento(namoro)["ciume"])
	if ciume_atual >= 80 or randf() * 100.0 < float(ciume_atual) * 0.55:
		var nome_namoro := nome_personagem(namoro)
		var rel_namoro := relacionamento(namoro)
		rel_namoro["status"] = "ex"
		mudar_rel(namoro, "romance", -30)
		mudar_rel(namoro, "confianca", -40)
		mudar_rel(namoro, "ciume", -50)
		return gerar_escandalo(nome_namoro + " descobriu você com " + nome_personagem(id_alvo) + " e terminou em público.")
	return "" + nome_personagem(namoro) + " ouviu falar... o ciúme subiu (" + str(ciume_atual) + "). Cuidado."


func interagir_personagem(id: String, acao: String) -> String:
	if not PERSONAGENS_VIDA.has(id):
		return "Pessoa desconhecida."
	var p: Dictionary = PERSONAGENS_VIDA[id]
	var rel := relacionamento(id)
	if str(rel["status"]) == "desconhecido":
		rel["status"] = "conhecido"
		registrar_diario("Conheceu " + str(p["nome"]) + " (" + str(p["papel"]) + ")")
	rel["ultimo_contato_dia"] = dia
	var bonus_gosto := 3 if traco_dominante() == str(p["gosta"]) else 0
	var resultado := ""
	match acao:
		"conversar":
			var ganho := 4 if humor() >= 38 else 2
			mudar_rel(id, "amizade", ganho + bonus_gosto)
			mudar_rel(id, "confianca", 2)
			ajustar_necessidade("social", 22.0)
			ajustar_necessidade("diversao", 8.0)
			avancar_tempo(0.5)
			resultado = "Boa conversa com " + str(p["nome"]) + ". Amizade +" + str(ganho + bonus_gosto) + ", social recuperado." + (" Seu jeito " + str(p["gosta"]) + " impressiona." if bonus_gosto > 0 else "")
		"elogiar":
			mudar_rel(id, "amizade", 3)
			mudar_rel(id, "romance", 2 + bonus_gosto)
			ajustar_necessidade("social", 12.0)
			evoluir_traco("charmoso", 2)
			avancar_tempo(0.25)
			resultado = "Elogio na medida: " + str(p["nome"]) + " sorriu. Amizade +3, romance +" + str(2 + bonus_gosto) + "."
		"flertar":
			evoluir_traco("charmoso", 3)
			if int(rel["amizade"]) >= 10 or int(tracos["charmoso"]) >= 20:
				mudar_rel(id, "romance", 7 + bonus_gosto)
				mudar_rel(id, "confianca", 1)
				resultado = "Flertou e funcionou: romance +" + str(7 + bonus_gosto) + " com " + str(p["nome"]) + "."
			else:
				mudar_rel(id, "romance", 2)
				mudar_rel(id, "confianca", -2)
				resultado = "Flertou cedo demais: " + str(p["nome"]) + " achou apressado. Romance +2, confiança -2. Conheça melhor antes."
			ajustar_necessidade("social", 15.0)
			ajustar_necessidade("diversao", 10.0)
			avancar_tempo(0.5)
			var ciume_txt := verificar_ciume(id, 22)
			if ciume_txt != "":
				resultado += "\n" + ciume_txt
		"presente":
			var presente := presente_na_mochila()
			if presente.is_empty():
				return "Sem presente na mochila. Passe na Floricultura Lírio."
			var item_id := str(presente["id"])
			mochila[item_id] = int(mochila[item_id]) - 1
			if int(mochila[item_id]) <= 0:
				mochila.erase(item_id)
			presentes_dados += 1
			evoluir_traco("generoso", 3)
			var ganho_romance := int(presente.get("afinidade", 1)) * 3
			mudar_rel(id, "romance", ganho_romance)
			mudar_satisfacao(id, 6.0)
			mudar_rel(id, "amizade", 5)
			mudar_rel(id, "confianca", 3)
			ajustar_necessidade("social", 18.0)
			resultado = "" + str(p["nome"]) + " recebeu " + str(presente["nome"]) + ": romance +" + str(ganho_romance) + ", amizade +5."
			var ciume_presente := verificar_ciume(id, 14)
			if ciume_presente != "":
				resultado += "\n" + ciume_presente
		"encontro_restaurante", "encontro_boate", "encontro_lago":
			if int(rel["romance"]) < 25 and int(rel["amizade"]) < 35:
				mudar_rel(id, "confianca", -3)
				salvar()
				return "" + str(p["nome"]) + " recusou o convite: \"A gente mal se conhece.\" Suba amizade/romance antes (confiança -3)."
			var custo := 220 if acao == "encontro_restaurante" else (150 if acao == "encontro_boate" else 80)
			if dinheiro < custo:
				return "Encontro custa $" + str(custo) + " e você tem $" + str(dinheiro) + ". Trabalhe ou escolha o lago ($80)."
			dinheiro -= custo
			registrar_transacao("Encontro com " + str(p["nome"]), -custo)
			rel["encontros"] = int(rel["encontros"]) + 1
			if str(rel["status"]) == "conhecido" and int(rel["romance"]) >= 35:
				rel["status"] = "ficando"
			mudar_satisfacao(id, 8.0)
			mudar_rel(id, "romance", 10 + bonus_gosto)
			mudar_rel(id, "amizade", 6)
			mudar_rel(id, "confianca", 4)
			evoluir_traco("generoso", 2)
			if acao == "encontro_restaurante":
				necessidades["fome"] = 100.0
				ajustar_necessidade("conforto", 25.0)
				resultado = "Jantar à luz de velas com " + str(p["nome"]) + ": romance +" + str(10 + bonus_gosto) + ". A noite rendeu olhares demorados."
			elif acao == "encontro_boate":
				necessidades["diversao"] = 100.0
				ajustar_necessidade("social", 40.0)
				gastar_energia(12.0)
				resultado = "Noite na Boate Eclipse com " + str(p["nome"]) + ": romance +" + str(10 + bonus_gosto) + ", diversão cheia."
			else:
				ajustar_necessidade("conforto", 35.0)
				ajustar_necessidade("diversao", 30.0)
				resultado = "Passeio no Lago Mead com " + str(p["nome"]) + ": romance +" + str(10 + bonus_gosto) + ". Silêncio bom, mão na mão."
			ajustar_necessidade("social", 35.0)
			avancar_tempo(2.0)
			registrar_diario("Encontro com " + str(p["nome"]) + " (" + acao.replace("encontro_", "") + ")")
			var ciume_encontro := verificar_ciume(id, 30)
			if ciume_encontro != "":
				resultado += "\n" + ciume_encontro
		"namorar":
			var atual := namorando_com()
			if atual == id:
				return "Vocês já namoram. ♥"
			if atual != "":
				mudar_rel(id, "confianca", -10)
				salvar()
				return "" + str(p["nome"]) + " sabe que você namora " + nome_personagem(atual) + ": \"Não sou plano B de ninguém.\" Confiança -10."
			if int(rel["romance"]) < 60 or int(rel["confianca"]) < 40:
				salvar()
				return "♥ " + str(p["nome"]) + " ainda não está pronto(a): pede romance 60+ e confiança 40+ (agora " + str(int(rel["romance"])) + "/" + str(int(rel["confianca"])) + ")."
			rel["status"] = "namoro"
			rel["satisfacao"] = 68.0
			rel["crise"] = false
			mudar_rel(id, "ciume", -20)
			mudar_reputacao(3)
			ajustar_necessidade("social", 40.0)
			registrar_diario("Começou a namorar " + str(p["nome"]))
			resultado = "♥ OFICIAL! Você e " + str(p["nome"]) + " estão namorando. Reputação +3 — a cidade aprovou o casal."
		"terminar":
			if str(rel["status"]) == "casado":
				return interagir_personagem(id, "divorciar")
			if str(rel["status"]) in ["morando", "noivado"]:
				return interagir_personagem(id, "separar")
			if str(rel["status"]) not in ["namoro", "ficando"]:
				return "Vocês não namoram."
			rel["status"] = "ex"
			mudar_rel(id, "romance", -30)
			mudar_rel(id, "confianca", -25)
			mudar_reputacao(-2)
			ajustar_necessidade("social", -25.0)
			registrar_diario("Terminou o namoro com " + str(p["nome"]))
			resultado = "♥ Terminou com " + str(p["nome"]) + ". Doeu dos dois lados: reputação -2, social caiu."
		"intimidade":
			if not comprometido(str(rel["status"])) and int(rel["romance"]) < 75:
				return "" + str(p["nome"]) + " freou com carinho: \"Ainda não. Quero te conhecer de verdade primeiro.\" (namoro ou romance 75+)"
			if int(rel["confianca"]) < 50:
				return "Falta confiança para esse passo (confiança " + str(int(rel["confianca"])) + "/50). Construa a relação antes."
			intimidades += 1
			mudar_satisfacao(id, 7.0)
			estresse = clampf(estresse - 14.0, 0.0, 100.0)
			mudar_rel(id, "romance", 5)
			mudar_rel(id, "confianca", 5)
			necessidades["diversao"] = 100.0
			necessidades["social"] = 100.0
			ajustar_necessidade("conforto", 40.0)
			gastar_energia(15.0)
			avancar_tempo(2.0)
			registrar_diario("Noite especial com " + str(p["nome"]))
			resultado = "A porta se fechou, a cidade ficou lá fora... [tela escurece] Vocês acordam abraçados, rindo à toa. Romance +5, confiança +5, humor nas alturas."
			var ciume_intimidade := verificar_ciume(id, 45)
			if ciume_intimidade != "":
				resultado += "\n" + ciume_intimidade
		"desculpas":
			if dinheiro < 100:
				return "Pedir desculpas direito custa $100 (flores e jantar). Você tem $" + str(dinheiro) + "."
			dinheiro -= 100
			registrar_transacao("Desculpas para " + str(p["nome"]), -100)
			mudar_rel(id, "confianca", 10)
			mudar_rel(id, "ciume", -30)
			evoluir_traco("generoso", 2)
			resultado = "Desculpas aceitas por " + str(p["nome"]) + ": confiança +10, ciúme -30."
		"ficando", "morar_junto", "noivar", "casar", "separar", "divorciar", "cafe_casal", "conversa_casa", "noite_romantica_casa", "resolver_briga", "tempo_juntos":
			resultado = interagir_compromisso(id, acao)
		_:
			return "Interação desconhecida."
	salvar()
	return resultado + "\n" + texto_relacionamento(id)


# ----- Financeiro: dívida, agiota, perder bens, falência parcial -----
func emprestimo_agiota(valor: int) -> String:
	if valor <= 0:
		return "Valor inválido."
	if divida_agiota > 5000:
		return "Seu Nilo negou: \"Você já me deve $" + str(divida_agiota) + ". Paga primeiro, depois a gente conversa.\""
	dinheiro += valor
	var devido := int(round(float(valor) * 1.4))
	divida_agiota += devido
	registrar_transacao("Empréstimo do agiota (Downtown)", valor)
	registrar_diario("Pegou $" + str(valor) + " com o agiota Seu Nilo (deve $" + str(devido) + ")")
	salvar()
	return "Seu Nilo entregou $" + str(valor) + " em dinheiro vivo. Você deve $" + str(devido) + " (40% de juros de cara + 5% ao dia). Não atrase."


func pagar_agiota() -> String:
	if divida_agiota <= 0:
		return "Sem dívida com o agiota. Durma tranquilo."
	var pagamento := mini(divida_agiota, dinheiro + banco)
	if pagamento <= 0:
		return "Sem dinheiro para o Seu Nilo ($" + str(divida_agiota) + "). Ele não vai gostar..."
	var do_banco := maxi(0, pagamento - dinheiro)
	dinheiro -= pagamento - do_banco
	banco -= do_banco
	divida_agiota -= pagamento
	registrar_transacao("Pagamento ao agiota", -pagamento)
	if divida_agiota == 0:
		mudar_reputacao(2)
		registrar_diario("Quitou a dívida com o agiota")
		salvar()
		return "» Seu Nilo quitado! Reputação +2 e ninguém te seguindo na rua."
	salvar()
	return "Pagou $" + str(pagamento) + " ao agiota. Restam $" + str(divida_agiota) + " correndo juros."


func rebaixar_moradia(motivo: String) -> String:
	var ordem := ["cobertura", "apartamento", "hotel", "quarto_barato", "rua"]
	var idx := ordem.find(moradia)
	if idx < 0 or idx >= ordem.size() - 1:
		return ""
	var antiga: String = moradia
	moradia = str(ordem[idx + 1])
	estilo = maxi(0, estilo - 8)
	registrar_diario("Perdeu moradia: " + str(MORADIAS[antiga]["nome"]) + " -> " + str(MORADIAS[moradia]["nome"]) + " (" + motivo + ")")
	return "Você perdeu a moradia (" + str(MORADIAS[antiga]["nome"]) + ") e caiu para: " + str(MORADIAS[moradia]["nome"]) + ". Estilo -8."


func falencia_parcial() -> String:
	falencias += 1
	var texto := "FALÊNCIA PARCIAL! Os credores tomaram o que deu: "
	var abate := 0
	if not carros.is_empty():
		var carro_perdido := str(carros[carros.size() - 1])
		abate += valor_venda_carro(carro_perdido)
		carros.erase(carro_perdido)
		garagem_detalhes.erase(carro_perdido)
		if carro == carro_perdido:
			carro = str(carros[carros.size() - 1]) if not carros.is_empty() else "Nenhum"
		texto += "o carro " + carro_perdido + " foi vendido pelos credores. "
	var rebaixou := rebaixar_moradia("falência")
	if rebaixou != "":
		texto += rebaixou + " "
	divida = maxi(0, divida - abate - 1500)
	divida_agiota = maxi(0, divida_agiota - 1000)
	mudar_reputacao(-15)
	dias_em_divida = 0
	registrar_diario("Falência parcial: perdeu bens e reputação, mas segue no jogo")
	verificar_subida_nivel()
	salvar()
	return texto + "Parte da dívida foi abatida, reputação -15. Sem game over: trabalhe, recupere e suba de novo."


func processar_divida_diaria() -> void:
	var total_devido := divida + divida_agiota
	if total_devido <= 0:
		dias_em_divida = 0
		return
	dias_em_divida += 1
	if divida > 0:
		divida += maxi(1, int(ceil(float(divida) * 0.02)))
	if divida_agiota > 0:
		divida_agiota += maxi(1, int(ceil(float(divida_agiota) * 0.05)))
	if dias_em_divida == 3:
		cv_notificacoes.append("Cobrança: dívida de $" + str(divida + divida_agiota) + " correndo juros todo dia. Pague no celular (Banco).")
	if dias_em_divida == 7:
		mudar_reputacao(-5)
		cv_notificacoes.append("Uma semana endividado: reputação -5. Os credores estão perdendo a paciência.")
	if total_devido >= 6000 and dias_em_divida >= 10:
		cv_notificacoes.append(falencia_parcial())
	elif total_devido >= 3000 and dias_em_divida >= 7 and moradia != "rua":
		var rebaixou := rebaixar_moradia("dívida atrasada")
		if rebaixou != "":
			cv_notificacoes.append(rebaixou + " Quite a dívida para parar a queda.")
			dias_em_divida = 3
	verificar_subida_nivel()


# ----- História emergente: eventos de escolha -----
func evento_vida_disponivel() -> Dictionary:
	var candidatos: Array = []
	for ev in EVENTOS_VIDA:
		var id := str(ev["id"])
		if dia - int(eventos_vida_dia.get(id, -99)) < 6:
			continue
		var pode := false
		match id:
			"negocio_arriscado":
				pode = dinheiro >= 2000 and dia >= 3
			"convite_dante":
				pode = hist_etapa >= 6
			"luna_compromisso":
				pode = hist_etapa >= 7 and int(relacionamento("luna")["romance"]) >= 55 and namorando_com() != "luna"
			"investimento_sofia":
				pode = dinheiro >= 3000 and str(relacionamento("sofia")["status"]) != "desconhecido"
			"trapaca_cassino":
				pode = apostas >= 3 or fichas >= 500
			"agiota_cobranca":
				pode = divida_agiota > 0
			"gala_ricos":
				pode = patrimonio() >= 15000
			"fofoca_cidade":
				pode = reputacao < 0 or dia <= escandalo_ate_dia
			"parceiro_morar_junto":
				pode = parceiro_atual() != "" and str(relacionamento(parceiro_atual())["status"]) == "namoro" and float(relacionamento(parceiro_atual()).get("satisfacao", 0.0)) >= 60.0
			"parceiro_casar":
				pode = parceiro_atual() != "" and str(relacionamento(parceiro_atual())["status"]) in ["morando", "noivado"] and float(relacionamento(parceiro_atual()).get("satisfacao", 0.0)) >= 65.0
			"ex_voltando":
				pode = tem_ex() and dia >= 5
			"festa_exclusiva":
				pode = reputacao >= 35 or patrimonio() >= 12000
			"fama_oportunidade":
				pode = reputacao >= 45 and dia >= 6
			"crise_casal":
				pode = parceiro_atual() != "" and bool(relacionamento(parceiro_atual()).get("crise", false))
			"carreira_vs_relacionamento":
				pode = emprego_atual != "" and parceiro_atual() != ""
			"segredo_vazar":
				pode = segredo_risco >= 40
			"sociedade_proposta":
				pode = dinheiro >= 2500 and dia >= 7
		if pode:
			candidatos.append(ev)
	if candidatos.is_empty():
		return {}
	return candidatos[dia % candidatos.size()]


func resolver_evento_vida(id: String, escolha: int) -> String:
	var ev: Dictionary = {}
	for candidato in EVENTOS_VIDA:
		if str(candidato["id"]) == id:
			ev = candidato
	if ev.is_empty():
		return "Evento desconhecido."
	eventos_vida_dia[id] = dia
	var resultado := ""
	match id:
		"negocio_arriscado":
			if escolha == 0:
				if dinheiro < 2000:
					resultado = "Sem os $2.000, o negócio fechou sem você."
				else:
					dinheiro -= 2000
					registrar_transacao("Sociedade em casa de shows", -2000)
					evoluir_traco("ambicioso", 5)
					if randf() < 0.55:
						dinheiro += 4000
						registrar_transacao("Lucro da casa de shows", 4000)
						mudar_reputacao(6)
						resultado = "A casa de shows LOTOU! Seus $2.000 viraram $4.000 e reputação +6. Visão de empresário!"
					else:
						mudar_reputacao(-4)
						resultado = "A casa de shows faliu em um mês. Perdeu os $2.000 e reputação -4. Las Vegas cobra caro dos ousados."
			elif escolha == 2:
				if dinheiro < 500:
					resultado = "Sem nem $500 para testar. Ficou de fora."
				else:
					dinheiro -= 500
					registrar_transacao("Teste em casa de shows", -500)
					evoluir_traco("ambicioso", 2)
					if randf() < 0.55:
						dinheiro += 1000
						registrar_transacao("Lucro da casa de shows", 1000)
						resultado = "Teste certeiro: $500 viraram $1.000."
					else:
						resultado = "O teste falhou: perdeu $500, mas aprendeu barato."
			else:
				evoluir_traco("trabalhador", 2)
				resultado = "Você recusou o risco e dormiu tranquilo. Nem toda porta é para entrar."
		"convite_dante":
			if escolha == 0:
				mudar_reputacao(10)
				estilo += 6
				ajustar_necessidade("diversao", 40.0)
				ajustar_necessidade("social", 40.0)
				hist_flags["favor_dante"] = true
				resultado = "Noite VIP com os contatos do Dante: reputação +10, estilo +6. Mas agora você deve um favor a ele..."
				var ciume_dante := verificar_ciume("valentina", 18)
				if ciume_dante != "":
					resultado += "\n" + ciume_dante
			elif escolha == 2:
				mudar_reputacao(7)
				mudar_rel("luna", "confianca", 8)
				estilo += 4
				resultado = "Foi à noite VIP, mas avisou a Luna antes: reputação +7 e confiança dela +8. Transparência é charme."
			else:
				mudar_reputacao(2)
				mudar_rel("luna", "confianca", 4)
				resultado = "Você recusou o Dante com classe: reputação +2 e a Luna aprovou."
		"luna_compromisso":
			if escolha == 0:
				var atual_luna := namorando_com()
				if atual_luna != "" and atual_luna != "luna":
					resultado = gerar_escandalo("Luna descobriu que você já namorava " + nome_personagem(atual_luna) + " ao pedir compromisso.")
					mudar_rel("luna", "romance", -25)
					mudar_rel("luna", "confianca", -30)
				else:
					relacionamento("luna")["status"] = "namoro"
					relacionamento("luna")["satisfacao"] = 68.0
					mudar_rel("luna", "romance", 10)
					mudar_rel("luna", "confianca", 10)
					mudar_reputacao(4)
					resultado = "♥ Você e a Luna assumiram! A avenida inteira comentou o casal. Reputação +4."
			elif escolha == 1:
				mudar_rel("luna", "confianca", -8)
				mudar_rel("luna", "ciume", 15)
				resultado = "⏳ \"Mais tempo?\" Luna aceitou, mas o olhar esfriou: confiança -8, ciúme +15. Não demore."
			else:
				relacionamento("luna")["status"] = "ex"
				mudar_rel("luna", "romance", -35)
				mudar_rel("luna", "confianca", -30)
				mudar_reputacao(-4)
				ajustar_necessidade("social", -30.0)
				resultado = "♥ Você terminou com a Luna. Ela saiu de cabeça erguida; você ficou com o silêncio. Reputação -4."
		"investimento_sofia":
			var valor_inv := 3000 if escolha == 0 else (1500 if escolha == 2 else 0)
			if valor_inv == 0:
				resultado = "Você recusou por enquanto. Sofia respeitou a cautela — desta vez."
			elif dinheiro < valor_inv:
				resultado = "Sem os $" + str(valor_inv) + " para investir com a Sofia."
			else:
				dinheiro -= valor_inv
				registrar_transacao("Investimento com Sofia (Henderson)", -valor_inv)
				evoluir_traco("ambicioso", 5)
				mudar_rel("sofia", "confianca", 8)
				if randf() < 0.65:
					var retorno := int(round(float(valor_inv) * 1.5))
					dinheiro += retorno
					registrar_transacao("Retorno do loteamento", retorno)
					mudar_reputacao(5)
					resultado = "O loteamento vendeu tudo: $" + str(valor_inv) + " viraram $" + str(retorno) + ", reputação +5 e Sofia te olha diferente."
				else:
					mudar_reputacao(-3)
					resultado = "O mercado esfriou e o loteamento travou: perdeu $" + str(valor_inv) + ". Sofia sumiu por uns dias."
		"trapaca_cassino":
			evoluir_traco("apostador", 4)
			if escolha == 0:
				if randf() < 0.45:
					fichas += 1500
					resultado = "O esquema funcionou... desta vez: +1.500 fichas. O veterano piscou: \"Amanhã tem mais.\" O risco mora aí."
				else:
					fichas = maxi(0, fichas - 500)
					resultado = "PEGO! Segurança, câmeras e vergonha pública. Perdeu 500 fichas. " + gerar_escandalo("Você foi pego trapaceando no pôquer do Cassino Neon.")
			elif escolha == 2:
				mudar_reputacao(8)
				mudar_rel("marina", "confianca", 10)
				resultado = "Você denunciou o esquema: a casa agradeceu, reputação +8 e Marina, a crupiê, passou a te respeitar."
			else:
				mudar_rel("marina", "confianca", 4)
				resultado = "Você recusou e jogou limpo. Marina notou — e aprovou."
		"agiota_cobranca":
			if escolha == 0:
				resultado = pagar_agiota()
			elif escolha == 1:
				divida_agiota = int(round(float(divida_agiota) * 1.2))
				mudar_reputacao(-3)
				resultado = "Prazo concedido, juros de 20% em cima: agora deve $" + str(divida_agiota) + ". Reputação -3."
			else:
				mudar_reputacao(-8)
				ajustar_necessidade("social", -20.0)
				resultado = "Você fugiu da conversa. Seu Nilo não esquece: reputação -8 e a dívida continua correndo."
		"gala_ricos":
			var custo_gala := 600 if escolha == 0 else (900 if escolha == 2 else 0)
			if custo_gala == 0:
				resultado = "Você não foi à gala. Os ricos brindaram sem você."
			elif dinheiro < custo_gala:
				resultado = "Sem $" + str(custo_gala) + " para a gala. Riqueza de fachada não entra."
			else:
				dinheiro -= custo_gala
				registrar_transacao("Gala Neon", -custo_gala)
				mudar_reputacao(12)
				estilo += 10
				ajustar_necessidade("social", 50.0)
				necessidades["diversao"] = 100.0
				evoluir_traco("ambicioso", 3)
				resultado = "Gala Neon: champanhe, contatos milionários e foto na coluna social. Reputação +12, estilo +10."
				if escolha == 2:
					var namoro_gala := namorando_com()
					if namoro_gala != "":
						mudar_rel(namoro_gala, "romance", 8)
						resultado += " " + nome_personagem(namoro_gala) + " brilhou ao seu lado: romance +8."
		"fofoca_cidade":
			if escolha == 0:
				mudar_reputacao(6)
				mudar_rel("luna", "confianca", 4)
				resultado = "Você assumiu os erros em entrevista: a cidade respeitou a coragem. Reputação +6."
			elif escolha == 2:
				if dinheiro < 300:
					resultado = "Sem $300 para a boa ação pública."
				else:
					dinheiro -= 300
					registrar_transacao("Boa ação pública", -300)
					mudar_reputacao(10)
					evoluir_traco("generoso", 5)
					resultado = "Boa ação pública com foto e tudo: reputação +10. O nome começou a limpar."
			else:
				mudar_reputacao(-3)
				resultado = "Você ignorou a fofoca e ela cresceu sozinha: reputação -3."
		"parceiro_morar_junto", "parceiro_casar", "ex_voltando", "festa_exclusiva", "fama_oportunidade", "crise_casal", "carreira_vs_relacionamento", "segredo_vazar", "sociedade_proposta":
			resultado = resolver_evento_v22(id, escolha)
	registrar_diario(str(ev["titulo"]) + ": " + str(ev["opcoes"][clampi(escolha, 0, 2)]))
	verificar_subida_nivel()
	salvar()
	return resultado


func texto_vida_completa() -> String:
	var texto := "VIDA ADULTA — escolhas que sobem ou derrubam\n\n" + texto_necessidades()
	texto += "\n\n" + texto_reputacao_vida()
	texto += "\nPatrimônio: $" + str(patrimonio()) + " (mão $" + str(dinheiro) + " + banco $" + str(banco) + " - dívida $" + str(divida + divida_agiota) + ")"
	if divida_agiota > 0:
		texto += "\nDívida com o agiota: $" + str(divida_agiota) + " (5% ao dia!)"
	texto += "\n\nTRAÇOS\n" + texto_tracos()
	texto += "\n\n♥ RELACIONAMENTOS\n" + texto_relacionamentos()
	texto += "\n\n" + texto_casa_v22()
	texto += "\n\n" + texto_saude_v22()
	texto += "\n\n" + texto_circulos()
	texto += "\n\n" + texto_meta_vida()
	texto += "\n\nDIÁRIO DE VIDA\n" + texto_diario()
	return texto



# ================= VIDA ADULTA APROFUNDADA (v22) =================
# Morar junto/casamento/divorcio, casa com moveis e festa, rotina/estresse/
# ressaca/vicio/saude, circulos sociais e fofoca na rede, metas de vida.
# Adulto com consentimento; intimidade sempre fade to black, nada grafico.

const RENDA_PARCEIRO := {"luna": 420, "valentina": 380, "marina": 520, "rafael": 460, "sofia": 1100, "beatriz": 540, "diego": 220}
const MOVEIS_CASA := {
	"cama_boa": {"nome": "Cama king confortável", "preco": 900, "conforto": 8, "estilo": 4},
	"chuveiro_bom": {"nome": "Chuveiro spa", "preco": 700, "conforto": 5, "estilo": 3},
	"cozinha": {"nome": "Cozinha equipada", "preco": 1100, "conforto": 6, "estilo": 4},
	"tv_games": {"nome": "TV 65\" + games", "preco": 1300, "conforto": 6, "estilo": 6},
	"bar_casa": {"nome": "Bar em casa", "preco": 1000, "conforto": 5, "estilo": 7},
	"sofa": {"nome": "Sofá de couro", "preco": 800, "conforto": 7, "estilo": 5},
	"mesa_jantar": {"nome": "Mesa de jantar", "preco": 600, "conforto": 4, "estilo": 4},
	"jacuzzi": {"nome": "Jacuzzi na cobertura", "preco": 3500, "conforto": 12, "estilo": 12},
}
const METAS_VIDA := {
	"rico": {"nome": "Ficar rico", "descricao": "Patrimônio de $50.000"},
	"lenda_social": {"nome": "Lenda social", "descricao": "Reputação 120+ e respeito em todos os círculos"},
	"casal_estavel": {"nome": "Casal estável", "descricao": "Morando junto/casado, satisfação 80+ por 14 dias juntos"},
	"dono_negocio": {"nome": "Dono de negócio", "descricao": "Cargo máximo numa carreira e patrimônio de $20.000"},
}
const REDE_SOCIAL := {
	"luna|valentina": -25, "luna|diego": 30, "luna|sofia": -10, "luna|rafael": 15,
	"valentina|rafael": 40, "valentina|diego": 35, "marina|rafael": 25, "marina|sofia": 10,
	"beatriz|rafael": 20, "beatriz|marina": 15, "sofia|beatriz": -5, "diego|marina": 5,
	"dante|luna": -40, "dante|valentina": 20, "dante|marina": -15, "dante|sofia": 25,
}
const AGENDAS := ["equilibrio", "trabalho", "social", "romance", "descanso"]


func comprometido(status: String) -> bool:
	return status in ["namoro", "morando", "noivado", "casado"]


func parceiro_atual() -> String:
	return namorando_com()


func tem_ex() -> bool:
	for id in relacionamentos:
		if str(relacionamentos[id].get("status", "")) == "ex":
			return true
	return false


func mudar_satisfacao(id: String, delta: float) -> void:
	if id == "":
		return
	var rel := relacionamento(id)
	rel["satisfacao"] = clampf(float(rel.get("satisfacao", 55.0)) + delta, 0.0, 100.0)
	rel["humor_parceiro"] = clampf(float(rel.get("humor_parceiro", 65.0)) + delta * 0.6, 0.0, 100.0)
	if comprometido(str(rel["status"])):
		rel["crise"] = float(rel["satisfacao"]) < 32.0


func contribuicao_parceiro_semanal() -> int:
	var parceiro := parceiro_atual()
	if parceiro == "":
		return 0
	if str(relacionamento(parceiro)["status"]) not in ["morando", "noivado", "casado"]:
		return 0
	var renda := int(RENDA_PARCEIRO.get(parceiro, 300))
	# Quem ganha bem ajuda nas contas; quem ganha pouco pesa um pouco.
	if renda < 300:
		return -150
	return int(round(float(renda) * 0.55))


func interagir_compromisso(id: String, acao: String) -> String:
	var p: Dictionary = PERSONAGENS_VIDA[id]
	var rel := relacionamento(id)
	var nome := str(p["nome"])
	match acao:
		"ficando":
			if comprometido(str(rel["status"])):
				return "Vocês já têm compromisso."
			if int(rel["romance"]) < 35:
				return "" + nome + ": \"Calma... me conquista um pouco mais primeiro.\" (romance 35+)"
			rel["status"] = "ficando"
			ajustar_necessidade("social", 25.0)
			registrar_diario("Começou a ficar com " + nome)
			return "Você e " + nome + " estão ficando: sem rótulo, com muita química. O próximo passo é namorar — se houver confiança."
		"morar_junto":
			if str(rel["status"]) in ["morando", "noivado", "casado"]:
				return "Vocês já moram juntos."
			if str(rel["status"]) != "namoro":
				return "" + nome + ": \"Morar junto sem nem namorar direito? Um passo de cada vez.\""
			if int(rel["romance"]) < 75 or int(rel["confianca"]) < 60 or float(rel.get("satisfacao", 0.0)) < 55.0:
				return "" + nome + " ainda não topa dividir o teto: pede romance 75+, confiança 60+ e satisfação 55+ (agora " + str(int(rel["romance"])) + "/" + str(int(rel["confianca"])) + "/" + str(int(float(rel.get("satisfacao", 0.0)))) + ")."
			if moradia == "rua":
				return "Sem teto não dá para morar junto. Alugue um apartamento primeiro."
			if dinheiro < 300:
				return "A mudança custa $300 (caixas, frete, pizza). Você tem $" + str(dinheiro) + "."
			dinheiro -= 300
			registrar_transacao("Mudança: morar junto com " + nome, -300)
			rel["status"] = "morando"
			mudar_satisfacao(id, 10.0)
			mudar_reputacao(2)
			registrar_diario("Passou a morar junto com " + nome)
			var contrib := contribuicao_parceiro_semanal()
			var txt_contrib := ("divide as contas: -$" + str(contrib) + "/semana para você") if contrib > 0 else "ganha pouco por enquanto: as contas pesam +$150/semana"
			return "MORANDO JUNTO! " + nome + " trouxe as caixas, o perfume e a bagunça boa. " + nome + " " + txt_contrib + ". Reputação +2. Cuide da satisfação do casal: atenção, café juntos, nada de sumir."
		"noivar":
			if str(rel["status"]) != "morando":
				return "Noivado pede morar junto antes — conhecer o outro de pijama e de mau humor."
			if int(rel["romance"]) < 85 or int(rel["confianca"]) < 70 or float(rel.get("satisfacao", 0.0)) < 65.0:
				return "" + nome + " quer, mas ainda não é a hora: romance 85+, confiança 70+, satisfação 65+."
			if dinheiro < 1500:
				return "O anel da Joalheria Aurora custa $1.500. Você tem $" + str(dinheiro) + "."
			dinheiro -= 1500
			registrar_transacao("Anel de noivado (" + nome + ")", -1500)
			rel["status"] = "noivado"
			mudar_satisfacao(id, 12.0)
			mudar_reputacao(5)
			estilo += 5
			registrar_diario("Noivou com " + nome)
			espalhar_fofoca(id, "noivado de " + nome, 1)
			return "NOIVADO! Joelho no chão, anel brilhando, " + nome + " chorando e rindo ao mesmo tempo. Reputação +5, estilo +5. A capela de Las Vegas espera vocês."
		"casar":
			if str(rel["status"]) == "casado":
				return "Vocês já são casados."
			if str(rel["status"]) != "noivado":
				return "Casamento pede noivado antes (morar junto → noivar → casar)."
			if dinheiro < 2000:
				return "Capela + festa para os amigos custa $2.000. Você tem $" + str(dinheiro) + "."
			dinheiro -= 2000
			registrar_transacao("Casamento na capela com " + nome, -2000)
			rel["status"] = "casado"
			casamentos += 1
			mudar_satisfacao(id, 15.0)
			mudar_reputacao(8)
			estilo += 8
			mudar_reputacao_circulo("bairro", 8)
			mudar_reputacao_circulo("ricos", 5)
			necessidades["social"] = 100.0
			necessidades["diversao"] = 100.0
			registrar_diario("Casou com " + nome + " numa capela de Las Vegas")
			espalhar_fofoca(id, "casamento com " + nome, 1)
			verificar_meta()
			return "CASADOS! Capela neon, Elvis de mentira cantando, amigos brindando e " + nome + " radiante. Reputação +8, estilo +8. Agora é vida a dois de verdade: contas, rotina, crise e reconciliação."
		"separar":
			if str(rel["status"]) not in ["morando", "noivado"]:
				return "Vocês não moram juntos para separar."
			var custo_sep := mini(400, dinheiro)
			dinheiro -= custo_sep
			registrar_transacao("Separação de " + nome + " (mudança)", -custo_sep)
			rel["status"] = "ex"
			rel["crise"] = false
			mudar_rel(id, "romance", -35)
			mudar_rel(id, "confianca", -30)
			mudar_reputacao(-4)
			ajustar_necessidade("social", -35.0)
			estresse = clampf(estresse + 25.0, 0.0, 100.0)
			registrar_diario("Separou-se de " + nome)
			espalhar_fofoca(id, "separação de " + nome, 2)
			return "♥ Separação: caixas de volta, silêncio na casa e -$" + str(custo_sep) + " de mudança. Reputação -4, estresse subiu. A vida continua — e o diário registrou."
		"divorciar":
			if str(rel["status"]) != "casado":
				return "Vocês não são casados."
			var partilha := int(round(float(maxi(0, dinheiro + banco)) * 0.3))
			var advogado := 800
			var total_div := partilha + advogado
			var pago_div := mini(total_div, dinheiro + banco)
			var do_banco_div := maxi(0, pago_div - dinheiro)
			dinheiro -= pago_div - do_banco_div
			banco -= do_banco_div
			if pago_div < total_div:
				divida += total_div - pago_div
			registrar_transacao("Divórcio de " + nome + " (partilha + advogado)", -pago_div)
			rel["status"] = "ex"
			rel["crise"] = false
			divorcios += 1
			mudar_rel(id, "romance", -45)
			mudar_rel(id, "confianca", -40)
			mudar_reputacao(-6)
			mudar_reputacao_circulo("bairro", -6)
			ajustar_necessidade("social", -40.0)
			estresse = clampf(estresse + 35.0, 0.0, 100.0)
			registrar_diario("Divorciou-se de " + nome + " (partilha de $" + str(partilha) + ")")
			espalhar_fofoca(id, "divórcio de " + nome, 3)
			return "DIVÓRCIO assinado: partilha de 30% ($" + str(partilha) + ") + advogado $800. Reputação -6 e a casa ficou grande demais. Sem game over: reconstruir também é história."
		"cafe_casal":
			if not comprometido(str(rel["status"])):
				return "Café de casal pede compromisso."
			mudar_satisfacao(id, 7.0)
			mudar_rel(id, "amizade", 3)
			ajustar_necessidade("fome", 30.0)
			ajustar_necessidade("social", 25.0)
			estresse = clampf(estresse - 8.0, 0.0, 100.0)
			avancar_tempo(0.75)
			return "Café juntos, conversa boba e plano do dia: satisfação do casal +7. É o pequeno que segura o grande."
		"conversa_casa":
			if not comprometido(str(rel["status"])):
				return "Conversa em casa pede compromisso."
			mudar_satisfacao(id, 6.0)
			mudar_rel(id, "confianca", 4)
			ajustar_necessidade("social", 30.0)
			avancar_tempo(1.0)
			return "Vocês conversaram de verdade — dinheiro, ciúme, sonhos. Confiança +4, satisfação +6."
		"noite_romantica_casa":
			if str(rel["status"]) not in ["morando", "noivado", "casado"]:
				return "Noite romântica em casa pede morar junto."
			if int(rel["confianca"]) < 45:
				return "Falta confiança para essa noite (confiança 45+)."
			intimidades += 1
			mudar_satisfacao(id, 10.0)
			mudar_rel(id, "romance", 5)
			necessidades["social"] = 100.0
			necessidades["diversao"] = 100.0
			ajustar_necessidade("conforto", 40.0)
			estresse = clampf(estresse - 18.0, 0.0, 100.0)
			gastar_energia(12.0)
			avancar_tempo(2.0)
			registrar_diario("Noite romântica em casa com " + nome)
			return "Vinho, luz baixa e " + nome + " rindo no sofá... a porta do quarto se fechou. [tela escurece] Satisfação do casal +10."
		"resolver_briga":
			if not bool(rel.get("crise", false)):
				return "Sem briga para resolver — aproveite a paz."
			if dinheiro < 150:
				return "Flores e jantar de reconciliação custam $150."
			dinheiro -= 150
			registrar_transacao("Reconciliação com " + nome, -150)
			mudar_satisfacao(id, 22.0)
			mudar_rel(id, "ciume", -25)
			mudar_rel(id, "confianca", 5)
			rel["crise"] = float(rel["satisfacao"]) < 32.0
			avancar_tempo(1.5)
			return "Vocês brigaram, choraram e se entenderam: satisfação +22, ciúme -25. Crise " + ("superada!" if not bool(rel["crise"]) else "ainda aberta — cuide mais.")
		"tempo_juntos":
			if not comprometido(str(rel["status"])):
				return "Tempo juntos pede compromisso."
			mudar_satisfacao(id, 8.0)
			ajustar_necessidade("social", 35.0)
			ajustar_necessidade("diversao", 25.0)
			estresse = clampf(estresse - 10.0, 0.0, 100.0)
			avancar_tempo(2.0)
			return "♥ Tarde inteira só de vocês dois, sem celular: satisfação +8, estresse caiu."
	return "Interação desconhecida."


# ----- Casa de verdade: moveis, limpeza, festa -----
func bonus_conforto_casa() -> float:
	var bonus := 0.0
	for movel_id in moveis_casa:
		if bool(moveis_casa[movel_id]) and MOVEIS_CASA.has(movel_id):
			bonus += float(MOVEIS_CASA[movel_id]["conforto"])
	return bonus


func piso_conforto_casa() -> float:
	var base := {"rua": 8.0, "quarto_barato": 30.0, "hotel": 45.0, "apartamento": 55.0, "cobertura": 70.0}
	var piso := float(base.get(moradia, 40.0)) + bonus_conforto_casa()
	if limpeza_casa < 35.0:
		piso -= 18.0
	return clampf(piso, 0.0, 96.0)


func comprar_movel(movel_id: String) -> String:
	if not MOVEIS_CASA.has(movel_id):
		return "Móvel desconhecido."
	var movel: Dictionary = MOVEIS_CASA[movel_id]
	if bool(moveis_casa.get(movel_id, false)):
		return "Você já tem: " + str(movel["nome"]) + "."
	if moradia == "rua":
		return "Sem teto não tem onde pôr móvel. Alugue um apartamento."
	if movel_id == "jacuzzi" and moradia != "cobertura":
		return "Jacuzzi só cabe na Cobertura Neon."
	if movel_id in ["cozinha", "bar_casa"] and moradia not in ["apartamento", "cobertura"]:
		return "" + str(movel["nome"]) + " pede apartamento ou cobertura."
	var preco := preco_com_desconto(int(movel["preco"]))
	if dinheiro < preco:
		return str(movel["nome"]) + " custa $" + str(preco) + " (você tem $" + str(dinheiro) + ")."
	dinheiro -= preco
	registrar_transacao("Móvel: " + str(movel["nome"]), -preco)
	moveis_casa[movel_id] = true
	estilo += int(movel["estilo"])
	ajustar_necessidade("conforto", float(movel["conforto"]) * 2.0)
	registrar_diario("Comprou " + str(movel["nome"]) + " para casa")
	salvar()
	return "" + str(movel["nome"]) + " instalada! Conforto da casa subiu (piso " + str(int(piso_conforto_casa())) + "), estilo +" + str(int(movel["estilo"])) + "."


func texto_casa_v22() -> String:
	var texto := "CASA — " + str(MORADIAS[moradia]["nome"])
	texto += "\nLimpeza " + barra_necessidade(limpeza_casa) + " • piso de conforto " + str(int(piso_conforto_casa()))
	var parceiro := parceiro_atual()
	if parceiro != "" and str(relacionamento(parceiro)["status"]) in ["morando", "noivado", "casado"]:
		var contrib := contribuicao_parceiro_semanal()
		texto += "\n♥ " + nome_personagem(parceiro) + " mora com você (satisfação " + str(int(float(relacionamento(parceiro).get("satisfacao", 55.0)))) + ", contas " + (("-$" + str(contrib) + "/semana") if contrib > 0 else ("+$" + str(-contrib) + "/semana")) + ")"
	var tem: Array = []
	var falta: Array = []
	for movel_id in MOVEIS_CASA:
		if bool(moveis_casa.get(movel_id, false)):
			tem.append(str(MOVEIS_CASA[movel_id]["nome"]))
		else:
			falta.append(str(MOVEIS_CASA[movel_id]["nome"]) + " $" + str(preco_com_desconto(int(MOVEIS_CASA[movel_id]["preco"]))))
	texto += "\nMóveis: " + (", ".join(tem) if not tem.is_empty() else "só o básico")
	if not falta.is_empty():
		texto += "\nComprar (botões abaixo): " + " • ".join(falta)
	return texto


func acao_casa(acao: String) -> String:
	match acao:
		"limpar":
			limpeza_casa = 100.0
			estresse = clampf(estresse - 6.0, 0.0, 100.0)
			gastar_energia(8.0)
			avancar_tempo(1.0)
			salvar()
			return "Casa limpa por você: cheiro de lar, conforto liberado e cabeça mais leve."
		"faxina":
			if dinheiro < 120:
				return "Faxina profissional custa $120."
			dinheiro -= 120
			registrar_transacao("Faxina em casa", -120)
			limpeza_casa = 100.0
			salvar()
			return "Equipe de faxina deixou tudo brilhando por $120."
		"cozinhar":
			if not bool(moveis_casa.get("cozinha", false)) and moradia not in ["apartamento", "cobertura"]:
				return "Sem cozinha equipada/apartamento, cozinhar em casa não rola."
			if dinheiro < 40:
				return "Ingredientes custam $40."
			dinheiro -= 40
			registrar_transacao("Cozinhar em casa", -40)
			necessidades["fome"] = 100.0
			ajustar_necessidade("conforto", 20.0)
			var parceiro_cozinha := parceiro_atual()
			if parceiro_cozinha != "":
				mudar_satisfacao(parceiro_cozinha, 5.0)
			avancar_tempo(1.0)
			salvar()
			return "Você cozinhou em casa: fome zerada, conforto +20" + (" e o parceiro(a) aprovou (+5 satisfação)." if parceiro_cozinha != "" else ".")
		"banho_casa":
			necessidades["higiene"] = 100.0
			ajustar_necessidade("conforto", 30.0 if bool(moveis_casa.get("chuveiro_bom", false)) else 15.0)
			estresse = clampf(estresse - 10.0, 0.0, 100.0)
			avancar_tempo(0.5)
			salvar()
			return "Banho em casa" + (" no chuveiro spa: outro nível." if bool(moveis_casa.get("chuveiro_bom", false)) else ".") + " Higiene cheia, estresse caiu."
		"tv_casa":
			necessidades["diversao"] = clampf(float(necessidades["diversao"]) + (55.0 if bool(moveis_casa.get("tv_games", false)) else 30.0), 0.0, 100.0)
			estresse = clampf(estresse - 12.0, 0.0, 100.0)
			avancar_tempo(1.5)
			salvar()
			return "TV/games no sofá: diversão recuperada e estresse caiu."
		"jacuzzi":
			if not bool(moveis_casa.get("jacuzzi", false)):
				return "Sem jacuzzi ainda — ela é da Cobertura Neon ($3.500)."
			necessidades["conforto"] = 100.0
			ajustar_necessidade("higiene", 30.0)
			estresse = clampf(estresse - 25.0, 0.0, 100.0)
			var parceiro_jac := parceiro_atual()
			if parceiro_jac != "":
				mudar_satisfacao(parceiro_jac, 6.0)
			avancar_tempo(1.0)
			salvar()
			return "Jacuzzi com vista para a Strip: conforto cheio, estresse despencou" + (" e o casal agradeceu (+6)." if parceiro_jac != "" else ".")
		"visita":
			ajustar_necessidade("social", 45.0)
			ajustar_necessidade("diversao", 25.0)
			limpeza_casa = clampf(limpeza_casa - 10.0, 0.0, 100.0)
			avancar_tempo(2.0)
			salvar()
			return "Visita em casa: conversa boa, social recuperado (e uma baguncinha para limpar)."
		"festa_casa":
			return dar_festa_em_casa()
		"dormir_casa":
			return dormir_em_casa()
	return "Ação de casa desconhecida."


func dar_festa_em_casa() -> String:
	if moradia in ["rua", "quarto_barato"]:
		return "Festa pede apartamento, cobertura ou pelo menos o quarto do hotel... melhor: apartamento."
	var custo_festa := 400
	if dinheiro < custo_festa:
		return "Festa em casa custa $400 (bebida, comida, som). Você tem $" + str(dinheiro) + "."
	dinheiro -= custo_festa
	registrar_transacao("Festa em casa", -custo_festa)
	festas_casa += 1
	festa_casa_ativa = true
	var convidados := 0
	for id in PERSONAGENS_VIDA:
		var rel_festa := relacionamento(str(id))
		if str(rel_festa["status"]) != "desconhecido" and int(rel_festa["amizade"]) >= 25:
			convidados += 1
			mudar_rel(str(id), "amizade", 4)
	var pontos_festa := convidados * 2 + int(limpeza_casa / 20.0) + (3 if bool(moveis_casa.get("bar_casa", false)) else 0) + (2 if bool(moveis_casa.get("tv_games", false)) else 0) + int(humor() / 25.0)
	necessidades["social"] = 100.0
	necessidades["diversao"] = 100.0
	limpeza_casa = clampf(limpeza_casa - 35.0, 0.0, 100.0)
	estresse = clampf(estresse - 10.0, 0.0, 100.0)
	ressaca = clampf(ressaca + 45.0, 0.0, 100.0)
	gastar_energia(15.0)
	avancar_tempo(3.0)
	var parceiro_festa := parceiro_atual()
	var resultado_festa := ""
	if pontos_festa >= 10:
		mudar_reputacao(8)
		mudar_reputacao_circulo("boate", 8)
		mudar_reputacao_circulo("bairro", 5)
		if parceiro_festa != "":
			mudar_satisfacao(parceiro_festa, 6.0)
		resultado_festa = "FESTA LENDÁRIA em casa! " + str(convidados) + " convidados do seu círculo, casa cheia e história para contar: reputação +8. A bagunça ficou para amanhã (limpeza caiu, ressaca vem aí)."
	elif pontos_festa >= 6:
		mudar_reputacao(4)
		mudar_reputacao_circulo("bairro", 3)
		resultado_festa = "Festa boa em casa com " + str(convidados) + " convidados: reputação +4, social e diversão cheios."
	else:
		mudar_reputacao(-3)
		if parceiro_festa != "":
			mudar_satisfacao(parceiro_festa, -5.0)
		resultado_festa = "Festa fraca: pouca gente (" + str(convidados) + "), casa " + ("suja" if limpeza_casa < 40.0 else "sem estrutura") + " e clima morno. Reputação -3. Faça amigos, limpe a casa e compre um bar."
	registrar_diario("Deu festa em casa (" + str(convidados) + " convidados)")
	salvar()
	return resultado_festa


# ----- Rotina, estresse, ressaca, vicio, saude -----
func texto_saude_v22() -> String:
	var texto := "ROTINA E SAÚDE — agenda da semana: " + agenda_foco
	texto += "\nEstresse " + barra_necessidade(estresse) + "\nRessaca  " + barra_necessidade(ressaca)
	texto += "\nSaúde    " + barra_necessidade(saude) + "\nVício em jogo " + barra_necessidade(vicio_jogo)
	if vicio_jogo >= 60.0:
		texto += "\n! Compulsão por apostar: emoção na hora, risco financeiro depois. Terapia ajuda (botão abaixo)."
	if em_tratamento_vicio:
		texto += "\n♥ Em tratamento: o vício cai um pouco a cada dia sem apostar alto."
	if estresse >= 70.0:
		texto += "\n! Estresse alto derruba gorjeta, humor e saúde. Descanse, fique com quem ama, tome banho."
	return texto


func definir_agenda(foco: String) -> String:
	if foco not in AGENDAS:
		return "Agenda desconhecida."
	agenda_foco = foco
	salvar()
	return "Agenda da semana: foco em " + foco + ". Isso mexe todo dia em estresse, relação e círculos."


func registrar_aposta_vicio(aposta: int) -> void:
	var ganho_vicio := clampf(float(aposta) / 220.0, 0.4, 6.0)
	if em_tratamento_vicio:
		ganho_vicio *= 0.45
	vicio_jogo = clampf(vicio_jogo + ganho_vicio, 0.0, 100.0)
	ajustar_necessidade("diversao", 6.0)
	estresse = clampf(estresse - 3.0, 0.0, 100.0)
	if vicio_jogo >= 60.0:
		segredo_risco = clampi(segredo_risco + 4, 0, 100)


func acao_saude(acao: String) -> String:
	match acao:
		"checkup":
			if dinheiro < 250:
				return "Check-up completo custa $250."
			dinheiro -= 250
			registrar_transacao("Check-up de saúde", -250)
			ultimo_checkup_dia = dia
			saude = clampf(saude + 18.0, 0.0, 100.0)
			estresse = clampf(estresse - 10.0, 0.0, 100.0)
			avancar_tempo(1.5)
			salvar()
			return "Check-up feito: saúde +18, estresse caiu. " + ("O médico avisou: cuide do estresse e do jogo." if estresse > 55.0 or vicio_jogo > 45.0 else "Tudo em ordem, continue assim.")
		"terapia_vicio":
			if dinheiro < 300:
				return "Terapia para vício em jogo custa $300 a sessão."
			dinheiro -= 300
			registrar_transacao("Terapia (vício em jogo)", -300)
			em_tratamento_vicio = true
			vicio_jogo = clampf(vicio_jogo - 28.0, 0.0, 100.0)
			estresse = clampf(estresse - 15.0, 0.0, 100.0)
			saude = clampf(saude + 6.0, 0.0, 100.0)
			registrar_diario("Começou terapia para vício em jogo")
			avancar_tempo(1.0)
			salvar()
			return "♥ Terapia feita: vício -28 e tratamento ativo (cai todo dia). Apostar alto agora pesa menos — mas ainda pesa."
		"remedio_ressaca":
			if dinheiro < 60:
				return "Kit anti-ressaca da farmácia custa $60."
			dinheiro -= 60
			registrar_transacao("Kit anti-ressaca", -60)
			ressaca = clampf(ressaca - 55.0, 0.0, 100.0)
			ajustar_necessidade("fome", 20.0)
			salvar()
			return "Água, vitamina e caldo: ressaca -55. Da próxima, maneire na boate."
	return "Ação de saúde desconhecida."


# ----- Circulos sociais, rede e fofoca -----
func mudar_reputacao_circulo(circulo: String, delta: int) -> void:
	if reputacao_circulos.has(circulo):
		reputacao_circulos[circulo] = clampi(int(reputacao_circulos[circulo]) + delta, -60, 300)


func relacao_rede(a: String, b: String) -> int:
	if REDE_SOCIAL.has(a + "|" + b):
		return int(REDE_SOCIAL[a + "|" + b])
	if REDE_SOCIAL.has(b + "|" + a):
		return int(REDE_SOCIAL[b + "|" + a])
	return 0


func espalhar_fofoca(sobre: String, tema: String, intensidade: int) -> String:
	var registro := "Dia " + str(dia) + ": " + tema
	fofocas_rede.append(registro)
	if fofocas_rede.size() > 30:
		fofocas_rede = fofocas_rede.slice(fofocas_rede.size() - 30)
	if sobre == "":
		return ""
	for id in PERSONAGENS_VIDA:
		if str(id) == sobre:
			continue
		var ligacao := relacao_rede(sobre, str(id))
		if ligacao >= 25:
			# Amigo do alvo defende o casal / fica do lado dele(a)
			mudar_rel(str(id), "confianca", -2 * intensidade)
		elif ligacao <= -20:
			# Rival aproveita a fofoca
			mudar_rel(str(id), "amizade", 2 * intensidade)
	segredo_risco = clampi(segredo_risco + intensidade * 6, 0, 100)
	return "A fofoca se espalhou pela rede: " + tema + "."


func texto_circulos() -> String:
	var texto := "CÍRCULOS SOCIAIS"
	texto += "\nCassino " + str(int(reputacao_circulos["cassino"])) + " • Boate " + str(int(reputacao_circulos["boate"]))
	texto += "\nBairro " + str(int(reputacao_circulos["bairro"])) + " • Ricos " + str(int(reputacao_circulos["ricos"]))
	texto += "\nInfluência do Dante: " + str(int(dante_influencia)) + (" (ele está ganhando espaço...)" if dante_influencia >= 60.0 else "")
	if segredo_risco >= 40:
		texto += "\nRisco de segredo vazar: " + str(segredo_risco) + " — a coluna social está farejando."
	if not fofocas_rede.is_empty():
		texto += "\nÚltima fofoca: " + str(fofocas_rede[fofocas_rede.size() - 1])
	return texto


# ----- Metas de vida -----
func definir_meta(meta_id: String) -> String:
	if not METAS_VIDA.has(meta_id):
		return "Meta desconhecida."
	meta_vida = meta_id
	meta_concluida = false
	registrar_diario("Meta de vida: " + str(METAS_VIDA[meta_id]["nome"]))
	salvar()
	return "Meta de vida definida: " + str(METAS_VIDA[meta_id]["nome"]) + " — " + str(METAS_VIDA[meta_id]["descricao"]) + ". Recompensa ao concluir: $2.000 + reputação."


func progresso_meta() -> Array:
	match meta_vida:
		"rico":
			return [patrimonio(), 50000]
		"lenda_social":
			var soma_circulos := int(reputacao_circulos["cassino"]) + int(reputacao_circulos["boate"]) + int(reputacao_circulos["bairro"]) + int(reputacao_circulos["ricos"])
			return [reputacao + soma_circulos, 220]
		"casal_estavel":
			var parceiro := parceiro_atual()
			if parceiro == "":
				return [0, 14]
			var rel_meta := relacionamento(parceiro)
			if str(rel_meta["status"]) not in ["morando", "noivado", "casado"] or float(rel_meta.get("satisfacao", 0.0)) < 80.0:
				return [mini(int(rel_meta.get("dias_juntos", 0)), 13), 14]
			return [int(rel_meta.get("dias_juntos", 0)), 14]
		"dono_negocio":
			return [valor_imperio_negocios() + negocios.size() * 5000, 60000]
	return [0, 1]


func verificar_meta() -> String:
	if meta_vida == "" or meta_concluida:
		return ""
	var prog := progresso_meta()
	if int(prog[0]) >= int(prog[1]):
		meta_concluida = true
		dinheiro += 2000
		registrar_transacao("Recompensa da meta de vida", 2000)
		mudar_reputacao(10)
		estilo += 10
		registrar_diario("META DE VIDA CUMPRIDA: " + str(METAS_VIDA[meta_vida]["nome"]))
		cv_notificacoes.append("Meta de vida cumprida: " + str(METAS_VIDA[meta_vida]["nome"]) + "! +$2.000, reputação +10, estilo +10.")
		salvar()
		return "Meta cumprida!"
	return ""


func texto_meta_vida() -> String:
	if meta_vida == "":
		return "META DE VIDA: nenhuma ainda — escolha nos botões abaixo (rico, lenda social, casal estável, dono de negócio)."
	var prog := progresso_meta()
	var texto := "META: " + str(METAS_VIDA[meta_vida]["nome"]) + " — " + str(METAS_VIDA[meta_vida]["descricao"])
	texto += "\nProgresso: " + str(int(prog[0])) + " / " + str(int(prog[1])) + (" » CUMPRIDA" if meta_concluida else "")
	return texto


# ----- Processamento diario da vida adulta -----
func processar_vida_diaria(dia_fechado: int) -> void:
	festa_casa_ativa = false
	# Agenda da semana
	match agenda_foco:
		"trabalho":
			estresse = clampf(estresse + 5.0, 0.0, 100.0)
			evoluir_traco("trabalhador", 1)
		"social":
			ajustar_necessidade("social", 18.0)
			mudar_reputacao_circulo("boate", 1)
			mudar_reputacao_circulo("bairro", 1)
			estresse = clampf(estresse - 4.0, 0.0, 100.0)
		"romance":
			var parceiro_agenda := parceiro_atual()
			if parceiro_agenda != "":
				mudar_satisfacao(parceiro_agenda, 5.0)
			estresse = clampf(estresse - 6.0, 0.0, 100.0)
		"descanso":
			estresse = clampf(estresse - 14.0, 0.0, 100.0)
			saude = clampf(saude + 3.0, 0.0, 100.0)
		_:
			estresse = clampf(estresse - 4.0, 0.0, 100.0)
	# Casal: satisfacao, ausencia, crise, abandono
	var parceiro := parceiro_atual()
	if parceiro != "":
		var rel := relacionamento(parceiro)
		rel["dias_juntos"] = int(rel.get("dias_juntos", 0)) + 1
		var teve_contato := int(rel.get("ultimo_contato_dia", 0)) >= dia_fechado
		if teve_contato:
			mudar_satisfacao(parceiro, 3.0)
		else:
			mudar_satisfacao(parceiro, -7.0)
			if int(rel.get("dias_juntos", 0)) % 3 == 0:
				cv_notificacoes.append("♥ " + nome_personagem(parceiro) + " está se sentindo deixado(a) de lado. Um café juntos resolve muito.")
		if int(rel["ciume"]) >= 60:
			mudar_satisfacao(parceiro, -4.0)
		if estresse >= 75.0:
			mudar_satisfacao(parceiro, -3.0)
		if limpeza_casa < 30.0 and str(rel["status"]) in ["morando", "noivado", "casado"]:
			mudar_satisfacao(parceiro, -3.0)
		rel["humor_parceiro"] = clampf(float(rel.get("humor_parceiro", 65.0)) + (4.0 if teve_contato else -6.0), 0.0, 100.0)
		if float(rel.get("satisfacao", 55.0)) < 15.0 and bool(rel.get("crise", false)):
			var nome_abandono := nome_personagem(parceiro)
			rel["status"] = "ex"
			rel["crise"] = false
			mudar_reputacao(-5)
			estresse = clampf(estresse + 20.0, 0.0, 100.0)
			registrar_diario(nome_abandono + " foi embora: satisfação no chão")
			cv_notificacoes.append("♥ " + nome_abandono + " fez as malas e foi embora. Satisfação do casal chegou ao limite.")
			espalhar_fofoca(parceiro, nome_abandono + " largou você", 2)
	# Vicio e saude
	if em_tratamento_vicio:
		vicio_jogo = clampf(vicio_jogo - 3.0, 0.0, 100.0)
		if vicio_jogo <= 5.0:
			em_tratamento_vicio = false
			cv_notificacoes.append("♥ Tratamento concluído: você venceu a compulsão por apostar.")
	elif vicio_jogo >= 60.0:
		estresse = clampf(estresse + 7.0, 0.0, 100.0)
		ajustar_necessidade("diversao", -12.0)
		cv_notificacoes.append("A compulsão por apostar está falando alto (vício " + str(int(vicio_jogo)) + "). Terapia na aba Vida ajuda.")
	if estresse >= 70.0:
		saude = clampf(saude - 4.0, 0.0, 100.0)
	elif saude < 92.0:
		saude = clampf(saude + 1.5, 0.0, 100.0)
	if saude < 30.0:
		cv_notificacoes.append("Saúde baixa (" + str(int(saude)) + "): faça check-up e descanse, ou o corpo cobra.")
	# Dante, rival social ativo
	if reputacao < 15 or (parceiro != "" and float(relacionamento(parceiro).get("satisfacao", 55.0)) < 40.0):
		dante_influencia = clampf(dante_influencia + 6.0, 0.0, 100.0)
		if dante_influencia >= 65.0 and dia_fechado % 4 == 0:
			mudar_reputacao_circulo("boate", -4)
			if parceiro != "":
				mudar_rel(parceiro, "ciume", 8)
			cv_notificacoes.append("Dante anda ocupando seu espaço na noite — e mandando mensagem para quem você ama. Suba reputação e cuide do casal.")
	else:
		dante_influencia = clampf(dante_influencia - 4.0, 0.0, 100.0)
	segredo_risco = clampi(segredo_risco - 2, 0, 100)
	verificar_meta()


# ----- Eventos novos da v22 -----
func resolver_evento_v22(id: String, escolha: int) -> String:
	var parceiro := parceiro_atual()
	var nome_parceiro := nome_personagem(parceiro) if parceiro != "" else "seu parceiro(a)"
	match id:
		"parceiro_morar_junto":
			if parceiro == "":
				return "Sem parceiro(a) no momento, a caixa de mudança ficou para depois."
			if escolha == 0:
				return interagir_personagem(parceiro, "morar_junto")
			if escolha == 1:
				mudar_satisfacao(parceiro, -6.0)
				return "⏳ Você pediu tempo. " + nome_parceiro + " entendeu — mas a satisfação caiu um pouco."
			mudar_satisfacao(parceiro, -14.0)
			mudar_rel(parceiro, "confianca", -10)
			return "Você recusou morar junto. " + nome_parceiro + " ficou em silêncio por um longo minuto. Satisfação -14."
		"parceiro_casar":
			if parceiro == "":
				return "Sem parceiro(a), sem pedido. A capela continua lá."
			if escolha == 0:
				if str(relacionamento(parceiro)["status"]) == "morando":
					var noivado_txt := interagir_personagem(parceiro, "noivar")
					if str(relacionamento(parceiro)["status"]) != "noivado":
						return noivado_txt
				return interagir_personagem(parceiro, "casar")
			if escolha == 1:
				if str(relacionamento(parceiro)["status"]) == "morando":
					return interagir_personagem(parceiro, "noivar")
				mudar_satisfacao(parceiro, 5.0)
				return "Noivado assumido, casamento marcado para quando o coração (e o bolso) estiverem prontos."
			mudar_satisfacao(parceiro, -20.0)
			mudar_rel(parceiro, "confianca", -15)
			espalhar_fofoca(parceiro, "pedido de casamento recusado", 2)
			return "♥ Você recusou o pedido. A cidade inteira ficou sabendo antes do jantar. Satisfação -20."
		"ex_voltando":
			var ex_id := ""
			for candidato_ex in relacionamentos:
				if str(relacionamentos[candidato_ex].get("status", "")) == "ex":
					ex_id = str(candidato_ex)
			if ex_id == "":
				return "O ex sumiu tão rápido quanto apareceu."
			if escolha == 0:
				mudar_rel(ex_id, "romance", 18)
				segredo_risco = clampi(segredo_risco + 35, 0, 100)
				ajustar_necessidade("diversao", 35.0)
				var ciume_ex := verificar_ciume(ex_id, 35)
				return "Você deu uma chance escondida a " + nome_personagem(ex_id) + ": romance reacendeu e o risco de segredo vazando subiu." + (("\n" + ciume_ex) if ciume_ex != "" else "")
			if escolha == 2:
				if parceiro != "":
					mudar_rel(parceiro, "confianca", 12)
					mudar_satisfacao(parceiro, 8.0)
				segredo_risco = clampi(segredo_risco - 20, 0, 100)
				return "Você contou tudo a " + nome_parceiro + ": confiança +12. Transparência é o maior afrodisíaco de Las Vegas."
			mudar_reputacao(2)
			return "Você recusou o ex com respeito e seguiu sua vida. Reputação +2."
		"festa_exclusiva":
			var custo_festa_ex := 500 if escolha == 0 else (800 if escolha == 1 else 0)
			if custo_festa_ex == 0:
				return "Você não foi à festa exclusiva. Os ricos brindaram sem você."
			if dinheiro < custo_festa_ex:
				return "Sem $" + str(custo_festa_ex) + " para a festa exclusiva."
			dinheiro -= custo_festa_ex
			registrar_transacao("Festa exclusiva (Henderson)", -custo_festa_ex)
			mudar_reputacao(9)
			mudar_reputacao_circulo("ricos", 12)
			mudar_reputacao_circulo("boate", 5)
			estilo += 7
			necessidades["social"] = 100.0
			necessidades["diversao"] = 100.0
			ressaca = clampf(ressaca + 40.0, 0.0, 100.0)
			if escolha == 1 and parceiro != "":
				mudar_satisfacao(parceiro, 9.0)
				return "Festa exclusiva com " + nome_parceiro + " ao seu lado: círculo dos ricos +12, reputação +9 e satisfação do casal +9."
			if parceiro != "":
				mudar_satisfacao(parceiro, -6.0)
				mudar_rel(parceiro, "ciume", 10)
			return "Você brilhou na festa exclusiva: ricos +12, reputação +9." + ((" Mas " + nome_parceiro + " ficou em casa... ciúme +10.") if parceiro != "" else "")
		"fama_oportunidade":
			if escolha == 2:
				mudar_reputacao(2)
				if parceiro != "":
					mudar_satisfacao(parceiro, 6.0)
				return "Você recusou a fama e preservou sua vida. " + (nome_parceiro + " agradeceu (+6 satisfação)." if parceiro != "" else "Reputação +2.")
			var ganho_fama := 3000 if escolha == 0 else 1500
			dinheiro += ganho_fama
			registrar_transacao("Reality show da vida noturna", ganho_fama)
			mudar_reputacao(14 if escolha == 0 else 8)
			estilo += 10
			segredo_risco = clampi(segredo_risco + (30 if escolha == 0 else 10), 0, 100)
			if parceiro != "" and escolha == 0:
				mudar_satisfacao(parceiro, -12.0)
				mudar_rel(parceiro, "ciume", 15)
			espalhar_fofoca(parceiro, "você virou estrela de reality", 2)
			return "FAMA! +$" + str(ganho_fama) + ", reputação e estilo subiram — e sua vida amorosa virou assunto público." + ((" " + nome_parceiro + " não amou a exposição.") if parceiro != "" and escolha == 0 else "")
		"crise_casal":
			if parceiro == "":
				return "A crise passou porque não há mais casal. O diário registrou."
			if escolha == 0:
				mudar_satisfacao(parceiro, 24.0)
				mudar_rel(parceiro, "confianca", 8)
				relacionamento(parceiro)["crise"] = float(relacionamento(parceiro)["satisfacao"]) < 32.0
				estresse = clampf(estresse - 10.0, 0.0, 100.0)
				avancar_tempo(3.0)
				return "Noite inteira conversando, sem celular: satisfação +24 e a mala foi desfeita. Crise " + ("superada." if not bool(relacionamento(parceiro)["crise"]) else "ainda aberta, mas há caminho.")
			if escolha == 1:
				if dinheiro < 400:
					return "Terapia de casal custa $400."
				dinheiro -= 400
				registrar_transacao("Terapia de casal", -400)
				mudar_satisfacao(parceiro, 18.0)
				mudar_rel(parceiro, "confianca", 10)
				mudar_rel(parceiro, "ciume", -20)
				relacionamento(parceiro)["crise"] = float(relacionamento(parceiro)["satisfacao"]) < 32.0
				return "♥ Terapia de casal: satisfação +18, confiança +10, ciúme -20. Adultos resolvem conversando — com ajuda profissional."
			return interagir_personagem(parceiro, "terminar")
		"carreira_vs_relacionamento":
			if escolha == 0:
				dinheiro += 1200
				registrar_transacao("Bônus da promoção", 1200)
				mudar_reputacao(6)
				estresse = clampf(estresse + 22.0, 0.0, 100.0)
				evoluir_traco("ambicioso", 5)
				if parceiro != "":
					mudar_satisfacao(parceiro, -16.0)
				return "Promoção aceita: +$1.200 e reputação +6, mas estresse disparou" + ((" e " + nome_parceiro + " sentiu sua ausência (-16 satisfação).") if parceiro != "" else ".")
			if escolha == 2:
				dinheiro += 500
				registrar_transacao("Bônus negociado", 500)
				estresse = clampf(estresse + 8.0, 0.0, 100.0)
				if parceiro != "":
					mudar_satisfacao(parceiro, -4.0)
					mudar_rel(parceiro, "confianca", 5)
				return "Meio-termo negociado: +$500, estresse moderado e o casal sobreviveu à agenda."
			if parceiro != "":
				mudar_satisfacao(parceiro, 14.0)
				mudar_rel(parceiro, "confianca", 8)
			estresse = clampf(estresse - 8.0, 0.0, 100.0)
			return "♥ Você recusou a promoção pela relação: satisfação +14. Dinheiro volta; gente, nem sempre."
		"segredo_vazar":
			if escolha == 0:
				if dinheiro < 1000:
					return "Sem $1.000 para comprar o silêncio. A jornalista sorriu e foi embora..."
				dinheiro -= 1000
				registrar_transacao("Silêncio da coluna social", -1000)
				segredo_risco = clampi(segredo_risco - 45, 0, 100)
				return "Silêncio comprado por $1.000. O segredo dormiu — por enquanto."
			if escolha == 1:
				segredo_risco = 0
				mudar_reputacao(-4)
				if parceiro != "":
					mudar_rel(parceiro, "confianca", 10)
				registrar_diario("Assumiu o segredo publicamente")
				return "Você assumiu tudo antes dela publicar: reputação -4 hoje, respeito amanhã. Segredo zerado."
			if randf() < 0.6:
				segredo_risco = 0
				return gerar_escandalo("Seu segredo vazou na coluna social da avenida.")
			segredo_risco = clampi(segredo_risco - 25, 0, 100)
			return "Você ignorou e a história morreu na redação. Desta vez."
		"sociedade_proposta":
			var entrada := 5000 if escolha == 0 else (2500 if escolha == 1 else 0)
			if entrada == 0:
				return "Você recusou a sociedade e guardou o dinheiro."
			if dinheiro < entrada:
				return "Sem $" + str(entrada) + " para entrar de sócio."
			dinheiro -= entrada
			registrar_transacao("Sociedade em negócio da cidade", -entrada)
			evoluir_traco("ambicioso", 6)
			if randf() < 0.62:
				var lucro := int(round(float(entrada) * 1.7))
				dinheiro += lucro
				registrar_transacao("Lucro da sociedade", lucro)
				mudar_reputacao(7)
				mudar_reputacao_circulo("ricos", 8)
				return "A sociedade vingou: $" + str(entrada) + " viraram $" + str(lucro) + ", reputação +7 e os ricos te chamam de sócio."
			mudar_reputacao(-4)
			estresse = clampf(estresse + 18.0, 0.0, 100.0)
			return "O negócio quebrou: perdeu $" + str(entrada) + " e reputação -4. Las Vegas ensina cobrando."
	return "Evento desconhecido."


# ================= NEGOCIOS PROPRIOS (v23) =================
const CATALOGO_NEGOCIOS := {
	"bar_fremont": {"nome": "Bar Neon da Fremont", "tipo": "Bar", "distrito": "Downtown / Fremont", "retorno": "boate", "preco": 18000, "clientes": 90.0, "ticket": 28.0, "custo_var": 0.42, "aluguel_dia": 180, "circulo": "boate", "descricao": "Bar de neon no teto de luzes de Downtown."},
	"boutique_strip": {"nome": "Boutique Aurora da Strip", "tipo": "Loja de roupas", "distrito": "Strip / Paradise", "retorno": "roupas", "preco": 22000, "clientes": 70.0, "ticket": 65.0, "custo_var": 0.50, "aluguel_dia": 260, "circulo": "ricos", "descricao": "Boutique de luxo para turistas da Strip."},
	"oficina_whitney": {"nome": "Oficina Relâmpago", "tipo": "Oficina", "distrito": "Whitney", "retorno": "oficina", "preco": 20000, "clientes": 45.0, "ticket": 120.0, "custo_var": 0.45, "aluguel_dia": 170, "circulo": "bairro", "descricao": "Oficina de bairro com clientela fiel."},
	"academia_summerlin": {"nome": "Academia Vista Red Rock", "tipo": "Academia", "distrito": "Summerlin", "retorno": "academia", "preco": 26000, "clientes": 80.0, "ticket": 35.0, "custo_var": 0.30, "aluguel_dia": 300, "circulo": "bairro", "descricao": "Academia nobre perto das montanhas vermelhas."},
	"cafe_winchester": {"nome": "Café Página Aberta", "tipo": "Café", "distrito": "Winchester", "retorno": "restaurante", "preco": 15000, "clientes": 110.0, "ticket": 18.0, "custo_var": 0.40, "aluguel_dia": 150, "circulo": "bairro", "descricao": "Café de esquina, movimento o dia todo."},
	"boate_downtown": {"nome": "Clube Eclipse Mirim", "tipo": "Boate pequena", "distrito": "Downtown / Fremont", "retorno": "boate", "preco": 45000, "clientes": 130.0, "ticket": 45.0, "custo_var": 0.38, "aluguel_dia": 450, "circulo": "boate", "descricao": "Boate pequena e quente no coração da noite."},
	"lounge_vip": {"nome": "Lounge VIP Ônix", "tipo": "Cassino lounge VIP", "distrito": "Strip / Paradise", "retorno": "cassino", "preco": 90000, "clientes": 40.0, "ticket": 220.0, "custo_var": 0.35, "aluguel_dia": 800, "circulo": "cassino", "descricao": "Lounge de apostas altas para poucos e ricos."},
	"mercado_north": {"nome": "Mercado Boa Praça", "tipo": "Mercado de bairro", "distrito": "North Las Vegas", "retorno": "mercado", "preco": 16000, "clientes": 140.0, "ticket": 16.0, "custo_var": 0.55, "aluguel_dia": 140, "circulo": "bairro", "descricao": "Mercado de bairro que nunca fica vazio."},
}
const NOMES_FUNCIONARIOS := ["Camila", "Bruno", "Aline", "Thiago", "Paula", "Renan", "Juliana", "Marcos", "Fernanda", "Igor", "Larissa", "Otávio"]
const EVENTOS_NEGOCIO := ["cliente_vip", "fiscalizacao", "pedido_aumento", "funcionario_faltou", "dante_rival", "franquia", "socio_investidor", "crise_caixa"]


func base_negocio(chave: String) -> String:
	return chave.split("#")[0]


func negocio(chave: String) -> Dictionary:
	if not negocios.has(chave):
		return {}
	return negocios[chave]


func nome_negocio(chave: String) -> String:
	var base := base_negocio(chave)
	if not CATALOGO_NEGOCIOS.has(base):
		return chave
	var nome := str(CATALOGO_NEGOCIOS[base]["nome"])
	if "#" in chave:
		nome += " (unidade " + chave.split("#")[1] + ")"
	return nome


func valor_negocio(chave: String) -> int:
	var neg := negocio(chave)
	if neg.is_empty():
		return 0
	var cat: Dictionary = CATALOGO_NEGOCIOS[base_negocio(chave)]
	if bool(neg.get("arrendamento", false)):
		return int(neg.get("caixa", 0)) - int(neg.get("divida_negocio", 0))
	var valor := float(cat["preco"]) * (0.75 + float(neg.get("reputacao_neg", 50.0)) / 200.0)
	valor += float(int(neg.get("reforma", 0))) * float(cat["preco"]) * 0.12
	valor += float(int(neg.get("caixa", 0)))
	valor -= float(int(neg.get("divida_financ", 0))) + float(int(neg.get("divida_negocio", 0)))
	return int(round(valor))


func valor_imperio_negocios() -> int:
	var total := 0
	for chave in negocios:
		total += valor_negocio(str(chave))
	return total


func lucro_semana_negocios() -> int:
	var total := 0
	for chave in negocios:
		var hist: Array = negocio(str(chave)).get("historico", [])
		for i in range(maxi(0, hist.size() - 7), hist.size()):
			total += int(hist[i])
	return total


func comprar_negocio(base: String, modo: String) -> String:
	if not CATALOGO_NEGOCIOS.has(base):
		return "Negócio desconhecido."
	var cat: Dictionary = CATALOGO_NEGOCIOS[base]
	var preco := int(cat["preco"])
	var chave := base
	var unidade := 1
	while negocios.has(chave):
		unidade += 1
		chave = base + "#" + str(unidade)
	var entrada := preco
	var divida_financ := 0
	var arrendamento := false
	match modo:
		"financiado":
			entrada = int(round(float(preco) * 0.25))
			divida_financ = int(round(float(preco) * 0.85))
		"arrendar":
			entrada = int(round(float(preco) * 0.10))
			arrendamento = true
	if dinheiro < entrada:
		return "Sem $" + str(entrada) + " de entrada para " + str(cat["nome"]) + " (preço $" + str(preco) + "). Junte, financie ou arrende."
	dinheiro -= entrada
	registrar_transacao(("Arrendamento" if arrendamento else "Compra") + " de negócio: " + str(cat["nome"]), -entrada)
	negocios[chave] = {
		"comprado_dia": dia, "arrendamento": arrendamento,
		"divida_financ": divida_financ, "parcela_dia": int(ceil(float(divida_financ) / 60.0)) if divida_financ > 0 else 0,
		"caixa": 800, "divida_negocio": 0,
		"preco_mult": 1.0, "qualidade": 50.0, "marketing": 0,
		"horario": "normal", "reforma": 0, "reputacao_neg": 50.0,
		"funcionarios": [
			{"nome": NOMES_FUNCIONARIOS[randi() % NOMES_FUNCIONARIOS.size()], "habilidade": randi_range(45, 75), "humor": 65.0, "salario": 130},
			{"nome": NOMES_FUNCIONARIOS[randi() % NOMES_FUNCIONARIOS.size()], "habilidade": randi_range(40, 70), "humor": 60.0, "salario": 120},
		],
		"estoque": 70.0, "ultimo_lucro": 0, "ultima_receita": 0, "ultimos_custos": 0,
		"historico": [], "dias_prejuizo": 0, "socio_pct": 0, "dias_dono": 0,
	}
	evoluir_traco("ambicioso", 6)
	mudar_reputacao_circulo(str(cat["circulo"]), 4)
	registrar_diario("Virou dono(a): " + nome_negocio(chave) + " (" + modo + ")")
	verificar_meta()
	salvar()
	var extra := ""
	if modo == "financiado":
		extra = " Financiamento: deve $" + str(divida_financ) + ", parcela de $" + str(int(negocios[chave]["parcela_dia"])) + "/dia por 60 dias."
	elif arrendamento:
		extra = " Arrendamento: aluguel diário mais caro e o ponto não entra no patrimônio."
	return "Agora é seu: " + nome_negocio(chave) + " (" + str(cat["tipo"]) + ", " + str(cat["distrito"]) + ")! Entrada $" + str(entrada) + "." + extra + " Gerencie no celular, aba Negócios."


func ajustar_negocio(chave: String, campo: String, delta: float) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	match campo:
		"preco":
			neg["preco_mult"] = clampf(float(neg["preco_mult"]) + delta, 0.6, 1.8)
			salvar()
			return "" + nome_negocio(chave) + ": preços agora em " + str(int(round(float(neg["preco_mult"]) * 100.0))) + "% do padrão. " + ("Caro espanta cliente, mas cada um paga mais." if delta > 0.0 else "Barato lota a casa, mas aperta a margem.")
		"qualidade":
			var custo := 400
			if dinheiro < custo:
				return "Sem $" + str(custo) + " para investir em qualidade."
			dinheiro -= custo
			registrar_transacao("Qualidade em " + nome_negocio(chave), -custo)
			neg["qualidade"] = clampf(float(neg["qualidade"]) + 12.0, 0.0, 100.0)
			salvar()
			return "★ Qualidade de " + nome_negocio(chave) + " subiu para " + str(int(neg["qualidade"])) + " (-$400). Cliente percebe e volta."
		"marketing":
			neg["marketing"] = clampi(int(neg["marketing"]) + int(delta), 0, 3)
			salvar()
			return "Marketing de " + nome_negocio(chave) + " no nível " + str(int(neg["marketing"])) + "/3 (custa $" + str(120 * int(neg["marketing"])) + "/dia e traz cliente)."
		"horario":
			var ordem := ["normal", "estendido", "24h"]
			var idx := (ordem.find(str(neg["horario"])) + 1) % ordem.size()
			neg["horario"] = ordem[idx]
			salvar()
			return "" + nome_negocio(chave) + " agora funciona: " + str(neg["horario"]) + ". Mais hora aberta = mais venda e mais custo."
		"estoque":
			var custo_estoque := 500
			if dinheiro < custo_estoque:
				return "Sem $" + str(custo_estoque) + " para repor estoque."
			dinheiro -= custo_estoque
			registrar_transacao("Estoque de " + nome_negocio(chave), -custo_estoque)
			neg["estoque"] = clampf(float(neg["estoque"]) + 45.0, 0.0, 100.0)
			salvar()
			return "Estoque de " + nome_negocio(chave) + " reposto para " + str(int(neg["estoque"])) + "% (-$500)."
	return "Ajuste desconhecido."


func contratar_funcionario(chave: String) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	var equipe: Array = neg["funcionarios"]
	if equipe.size() >= 6:
		return "Equipe cheia (6) em " + nome_negocio(chave) + "."
	var habilidade := randi_range(40, 92)
	var salario := 90 + habilidade
	var nome_func := str(NOMES_FUNCIONARIOS[randi() % NOMES_FUNCIONARIOS.size()])
	equipe.append({"nome": nome_func, "habilidade": habilidade, "humor": 70.0, "salario": salario})
	salvar()
	return "‍‍" + nome_func + " contratado(a) em " + nome_negocio(chave) + " (habilidade " + str(habilidade) + ", salário $" + str(salario) + "/dia). Equipe: " + str(equipe.size()) + "."


func demitir_funcionario(chave: String) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	var equipe: Array = neg["funcionarios"]
	if equipe.is_empty():
		return "Ninguém para demitir em " + nome_negocio(chave) + "."
	var pior := 0
	for i in range(equipe.size()):
		if int(equipe[i]["habilidade"]) < int(equipe[pior]["habilidade"]):
			pior = i
	var nome_func := str(equipe[pior]["nome"])
	equipe.remove_at(pior)
	for func_restante in equipe:
		func_restante["humor"] = clampf(float(func_restante["humor"]) - 8.0, 0.0, 100.0)
	mudar_reputacao_circulo("bairro", -1)
	salvar()
	return "" + nome_func + " foi demitido(a) de " + nome_negocio(chave) + ". A equipe sentiu o clima. Restam " + str(equipe.size()) + "."


func reformar_negocio(chave: String) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	var nivel := int(neg["reforma"])
	if nivel >= 3:
		return nome_negocio(chave) + " já está no nível máximo de reforma (3)."
	var cat: Dictionary = CATALOGO_NEGOCIOS[base_negocio(chave)]
	var custo := int(round(float(int(cat["preco"])) * 0.18 * float(nivel + 1)))
	if dinheiro < custo:
		return "Reforma nível " + str(nivel + 1) + " custa $" + str(custo) + ". Sem esse dinheiro agora."
	dinheiro -= custo
	registrar_transacao("Reforma de " + nome_negocio(chave), -custo)
	neg["reforma"] = nivel + 1
	neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) + 10.0, 0.0, 100.0)
	neg["qualidade"] = clampf(float(neg["qualidade"]) + 6.0, 0.0, 100.0)
	salvar()
	return "" + nome_negocio(chave) + " reformado para o nível " + str(nivel + 1) + "/3 (-$" + str(custo) + "): mais bonito, mais cliente, mais valor."


func movimentar_caixa_negocio(chave: String, valor: int) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	if valor > 0:
		var retirado := mini(valor, maxi(0, int(neg["caixa"])))
		if retirado <= 0:
			return "Caixa de " + nome_negocio(chave) + " está vazio ou no vermelho."
		neg["caixa"] = int(neg["caixa"]) - retirado
		dinheiro += retirado
		registrar_transacao("Retirada do caixa: " + nome_negocio(chave), retirado)
		salvar()
		return "Você retirou $" + str(retirado) + " do caixa de " + nome_negocio(chave) + "."
	var investimento := -valor
	if dinheiro < investimento:
		return "Sem $" + str(investimento) + " no bolso para investir."
	dinheiro -= investimento
	neg["caixa"] = int(neg["caixa"]) + investimento
	registrar_transacao("Investimento em " + nome_negocio(chave), -investimento)
	salvar()
	return "Você investiu $" + str(investimento) + " em " + nome_negocio(chave) + ". Caixa agora: $" + str(int(neg["caixa"])) + "."


func vender_negocio(chave: String) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	var nome := nome_negocio(chave)
	if bool(neg.get("arrendamento", false)):
		negocios.erase(chave)
		registrar_diario("Devolveu o arrendamento: " + nome)
		salvar()
		return "Você devolveu o ponto arrendado " + nome + ". Sem multa, sem patrimônio."
	var recebido := maxi(0, valor_negocio(chave))
	dinheiro += recebido
	registrar_transacao("Venda de negócio: " + nome, recebido)
	negocios.erase(chave)
	registrar_diario("Vendeu o negócio: " + nome + " por $" + str(recebido))
	salvar()
	return "" + nome + " vendido por $" + str(recebido) + " (valor já descontando dívidas e somando o caixa)."


func fechar_negocio(chave: String, falencia: bool = false) -> String:
	var neg := negocio(chave)
	if neg.is_empty():
		return "Você não tem esse negócio."
	var nome := nome_negocio(chave)
	negocios.erase(chave)
	if falencia:
		negocios_falidos += 1
		mudar_reputacao(-8)
		estresse = clampf(estresse + 18.0, 0.0, 100.0)
		registrar_diario("FALIU o negócio: " + nome)
		cv_notificacoes.append("" + nome + " faliu: credores fecharam as portas. Reputação -8, mas a vida continua — dá para recomeçar.")
		salvar()
		return "" + nome + " faliu e fechou. Dói no bolso e na fama, mas não é o fim: Las Vegas sempre dá outra chance."
	registrar_diario("Fechou o negócio: " + nome)
	salvar()
	return "Você fechou " + nome + " e entregou as chaves."


func simular_dia_negocio(chave: String, aleatoriedade: float = -1.0) -> Dictionary:
	var neg := negocio(chave)
	var cat: Dictionary = CATALOGO_NEGOCIOS[base_negocio(chave)]
	var equipe: Array = neg.get("funcionarios", [])
	var habilidade_media := 35.0
	var humor_medio := 40.0
	if not equipe.is_empty():
		var soma_hab := 0.0
		var soma_humor := 0.0
		for func_equipe in equipe:
			soma_hab += float(func_equipe["habilidade"])
			soma_humor += float(func_equipe["humor"])
		habilidade_media = soma_hab / float(equipe.size())
		humor_medio = soma_humor / float(equipe.size())
	var fator_equipe := clampf(0.40 + 0.20 * float(equipe.size()), 0.40, 1.10) * (0.85 + habilidade_media / 400.0) * (0.90 + humor_medio / 500.0)
	var fator_preco := clampf(1.25 - float(neg["preco_mult"]) * 0.35, 0.45, 1.10)
	var fator_qualidade := 0.75 + float(neg["qualidade"]) / 250.0
	var fator_rep := 0.70 + float(neg["reputacao_neg"]) / 200.0
	var fator_marketing := 1.0 + 0.12 * float(int(neg["marketing"]))
	var fator_horario := 1.0
	if str(neg["horario"]) == "estendido":
		fator_horario = 1.18
	elif str(neg["horario"]) == "24h":
		fator_horario = 1.35
	var fator_reforma := 1.0 + 0.12 * float(int(neg["reforma"]))
	var fator_rival := 1.0
	if dante_negocio_rival and str(cat["circulo"]) in ["boate", "cassino"]:
		fator_rival = 0.82
	var fator_estoque := 1.0
	if float(neg["estoque"]) < 15.0:
		fator_estoque = 0.35 + float(neg["estoque"]) / 15.0 * 0.65
	var sorte := aleatoriedade if aleatoriedade > 0.0 else randf_range(0.85, 1.15)
	var clientes := float(cat["clientes"]) * fator_equipe * fator_preco * fator_qualidade * fator_rep * fator_marketing * fator_horario * fator_reforma * fator_rival * fator_estoque * sorte
	var receita := clientes * float(cat["ticket"]) * float(neg["preco_mult"])
	var custo_estoque := receita * float(cat["custo_var"]) * (1.15 - float(neg["qualidade"]) / 250.0)
	var salarios := 0
	for func_equipe in equipe:
		salarios += int(func_equipe["salario"])
	var aluguel := int(cat["aluguel_dia"])
	if bool(neg.get("arrendamento", false)):
		aluguel = int(round(float(aluguel) * 1.6))
	var custos := custo_estoque + float(salarios) + float(aluguel) + 120.0 * float(int(neg["marketing"]))
	if str(neg["horario"]) == "estendido":
		custos += 90.0
	elif str(neg["horario"]) == "24h":
		custos += 220.0
	var parcela := mini(int(neg.get("parcela_dia", 0)), int(neg.get("divida_financ", 0)))
	custos += float(parcela)
	return {"clientes": int(round(clientes)), "receita": int(round(receita)), "custos": int(round(custos)), "lucro": int(round(receita - custos)), "parcela": parcela}



func processar_negocios_diario(dia_fechado: int) -> void:
	if negocios.is_empty():
		return
	var lucro_total := 0
	var chaves := negocios.keys()
	for chave_variante in chaves:
		var chave := str(chave_variante)
		if not negocios.has(chave):
			continue
		var neg := negocio(chave)
		var cat: Dictionary = CATALOGO_NEGOCIOS[base_negocio(chave)]
		var sim := simular_dia_negocio(chave)
		var lucro := int(sim["lucro"])
		# Socio leva a parte dele do lucro positivo
		var socio_pct := int(neg.get("socio_pct", 0))
		if lucro > 0 and socio_pct > 0:
			lucro -= int(round(float(lucro) * float(socio_pct) / 100.0))
		neg["ultimo_lucro"] = lucro
		neg["ultima_receita"] = int(sim["receita"])
		neg["ultimos_custos"] = int(sim["custos"])
		neg["dias_dono"] = int(neg.get("dias_dono", 0)) + 1
		var hist: Array = neg.get("historico", [])
		hist.append(lucro)
		if hist.size() > 30:
			hist = hist.slice(hist.size() - 30)
		neg["historico"] = hist
		neg["caixa"] = int(neg["caixa"]) + lucro
		if int(sim["parcela"]) > 0:
			neg["divida_financ"] = maxi(0, int(neg["divida_financ"]) - int(sim["parcela"]))
		neg["estoque"] = clampf(float(neg["estoque"]) - float(int(sim["clientes"])) / float(cat["clientes"]) * 9.0, 0.0, 100.0)
		# Reputacao do negocio caminha para qualidade/preco justo
		var alvo_rep := clampf(float(neg["qualidade"]) * 0.8 + (1.3 - float(neg["preco_mult"])) * 35.0 + float(int(neg["reforma"])) * 6.0, 0.0, 100.0)
		neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) + clampf(alvo_rep - float(neg["reputacao_neg"]), -3.0, 3.0), 0.0, 100.0)
		for func_equipe in neg["funcionarios"]:
			var justo := 90 + int(func_equipe["habilidade"])
			var delta_humor := 2.0 if int(func_equipe["salario"]) >= justo else -4.0
			if lucro < 0:
				delta_humor -= 2.0
			func_equipe["humor"] = clampf(float(func_equipe["humor"]) + delta_humor, 0.0, 100.0)
		if lucro < 0:
			neg["dias_prejuizo"] = int(neg.get("dias_prejuizo", 0)) + 1
		else:
			neg["dias_prejuizo"] = 0
		# Caixa negativo vira divida do negocio com juros
		if int(neg["caixa"]) < 0:
			neg["divida_negocio"] = int(neg.get("divida_negocio", 0)) + (-int(neg["caixa"]))
			neg["caixa"] = 0
		if int(neg.get("divida_negocio", 0)) > 0:
			neg["divida_negocio"] = int(neg["divida_negocio"]) + int(ceil(float(int(neg["divida_negocio"])) * 0.02))
			# Caixa positivo abate a divida
			var abate := mini(int(neg["caixa"]), int(neg["divida_negocio"]))
			neg["caixa"] = int(neg["caixa"]) - abate
			neg["divida_negocio"] = int(neg["divida_negocio"]) - abate
		lucro_total += lucro
		# Efeitos no dono e nos circulos
		if lucro >= 600:
			mudar_reputacao_circulo(str(cat["circulo"]), 1)
		elif lucro <= -400:
			estresse = clampf(estresse + 4.0, 0.0, 100.0)
		# Falencia: divida grande + prejuizo seguido
		var limite_falencia := int(round(float(int(cat["preco"])) * 0.55))
		if int(neg.get("divida_negocio", 0)) > limite_falencia and (int(neg.get("dias_prejuizo", 0)) >= 4 or int(neg.get("divida_negocio", 0)) > int(cat["preco"])):
			fechar_negocio(chave, true)
			continue
		if int(neg.get("dias_prejuizo", 0)) == 3:
			cv_notificacoes.append("! " + nome_negocio(chave) + " está há 3 dias no prejuízo. Ajuste preço, marketing ou equipe na aba Negócios antes que a dívida feche as portas.")
	if lucro_total != 0:
		cv_notificacoes.append("Seus negócios fecharam o dia: " + ("lucro de $" + str(lucro_total) if lucro_total > 0 else "prejuízo de $" + str(-lucro_total)) + " (caixa de cada um, aba Negócios).")
	if lucro_total > 1500:
		evoluir_traco("ambicioso", 2)
	verificar_meta()
	# Evento de dono a cada 3 dias, se nao houver um esperando
	if negocio_evento_pendente.is_empty() and not negocios.is_empty() and dia_fechado - ultimo_evento_negocio_dia >= 3:
		gerar_evento_negocio()


func gerar_evento_negocio(forcado: String = "") -> Dictionary:
	if negocios.is_empty():
		return {}
	var chaves := negocios.keys()
	var chave := str(chaves[randi() % chaves.size()])
	var tipo := forcado
	if tipo == "" or tipo not in EVENTOS_NEGOCIO:
		tipo = str(EVENTOS_NEGOCIO[(dia + negocios.size()) % EVENTOS_NEGOCIO.size()])
	var nome := nome_negocio(chave)
	var textos := {
		"cliente_vip": ["Cliente VIP na casa", "Um cliente rico quer fechar " + nome + " para uma noite privada por $2.500. A equipe topa, mas os clientes fiéis vão ficar de fora.", ["Aceitar os $2.500", "Recusar e cuidar dos fiéis", "Cobrar $4.000 para valer a pena"]],
		"fiscalizacao": ["Fiscalização surpresa", "A prefeitura apareceu em " + nome + " pedindo alvarás e notas. Está quase tudo certo... quase.", ["Pagar a multa de $900 e regularizar", "Tentar conversar e ganhar prazo", "Ignorar e torcer"]],
		"pedido_aumento": ["Equipe pede aumento", "Sua melhor funcionária de " + nome + " pediu aumento de $40/dia para todo mundo. Ela segura a casa nas costas.", ["Dar o aumento para todos", "Dar só para ela", "Negar: o caixa não aguenta"]],
		"funcionario_faltou": ["Funcionário faltou no pico", "Sexta à noite e dois funcionários de " + nome + " não apareceram. A fila está virando a esquina.", ["Você mesmo cobre o turno", "Pagar hora extra para quem ficou ($300)", "Fechar mais cedo hoje"]],
		"dante_rival": ["Dante abriu um rival", "Dante inaugurou um negócio concorrente a duas quadras de " + nome + " e está roubando seus clientes com promoção.", ["Guerra de preço: baixar 15%", "Investir em qualidade e segurar os fiéis", "Ignorar: ele quebra sozinho"]],
		"franquia": ["Oportunidade de franquia", "Um investidor quer abrir uma segunda unidade de " + nome + " com seu nome na fachada.", ["Abrir a unidade 2 (financiada)", "Vender a franquia por $6.000", "Recusar: uma casa já dá trabalho"]],
		"socio_investidor": ["Sócio investidor", "Uma investidora oferece $8.000 para o caixa de " + nome + " em troca de 25% dos lucros para sempre.", ["Aceitar o sócio", "Negociar: $8.000 por 12%", "Recusar e seguir sozinho"]],
		"crise_caixa": ["Crise no caixa", "As contas de " + nome + " apertaram: fornecedor quer $1.500 esta semana ou corta o estoque.", ["Pagar do bolso", "Negociar prazo com juros", "Cortar marketing e equipe por um tempo"]],
	}
	var dados: Array = textos[tipo]
	negocio_evento_pendente = {"tipo": tipo, "negocio": chave, "titulo": dados[0], "texto": dados[1], "opcoes": dados[2], "dia": dia}
	ultimo_evento_negocio_dia = dia
	cv_notificacoes.append("Decisão de dono: " + str(dados[0]) + " — abra o celular, aba Negócios.")
	salvar()
	return negocio_evento_pendente


func resolver_evento_negocio(escolha: int) -> String:
	if negocio_evento_pendente.is_empty():
		return "Nenhuma decisão de dono esperando."
	var tipo := str(negocio_evento_pendente["tipo"])
	var chave := str(negocio_evento_pendente["negocio"])
	var neg := negocio(chave)
	negocio_evento_pendente = {}
	if neg.is_empty():
		salvar()
		return "O negócio já não é seu. A decisão perdeu o sentido."
	var nome := nome_negocio(chave)
	var cat: Dictionary = CATALOGO_NEGOCIOS[base_negocio(chave)]
	var resultado := ""
	match tipo:
		"cliente_vip":
			if escolha == 0:
				neg["caixa"] = int(neg["caixa"]) + 2500
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) - 6.0, 0.0, 100.0)
				resultado = "Noite privada fechada: +$2.500 no caixa de " + nome + ", mas os fiéis ficaram magoados (reputação do negócio -6)."
			elif escolha == 1:
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) + 7.0, 0.0, 100.0)
				mudar_reputacao_circulo(str(cat["circulo"]), 3)
				resultado = "Você protegeu seus clientes fiéis: reputação de " + nome + " +7. Dinheiro vem depois."
			else:
				if randf() < 0.55:
					neg["caixa"] = int(neg["caixa"]) + 4000
					resultado = "Ele pagou os $4.000 rindo. Caixa de " + nome + " agradece."
				else:
					neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) - 4.0, 0.0, 100.0)
					resultado = "Ele achou caro e fechou no concorrente. Reputação de " + nome + " -4."
		"fiscalizacao":
			if escolha == 0:
				if dinheiro < 900:
					neg["divida_negocio"] = int(neg.get("divida_negocio", 0)) + 900
					resultado = "Sem dinheiro no bolso: a multa de $900 virou dívida de " + nome + ", mas está tudo regularizado."
				else:
					dinheiro -= 900
					registrar_transacao("Multa e regularização: " + nome, -900)
					resultado = "Multa paga e papéis em ordem em " + nome + " (-$900). Dormir tranquilo não tem preço."
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) + 3.0, 0.0, 100.0)
			elif escolha == 1:
				if randf() < 0.6:
					resultado = "Você conversou, mostrou boa vontade e ganhou 30 dias de prazo sem multa."
				else:
					neg["divida_negocio"] = int(neg.get("divida_negocio", 0)) + 1200
					resultado = "A conversa não colou: multa de $1.200 virou dívida de " + nome + "."
			else:
				if randf() < 0.5:
					neg["divida_negocio"] = int(neg.get("divida_negocio", 0)) + 2000
					mudar_reputacao(-4)
					resultado = "Ignorar saiu caro: multa de $2.000 em dívida e reputação -4. A cidade comentou."
				else:
					resultado = "Você ignorou e a fiscalização não voltou. Desta vez."
		"pedido_aumento":
			var equipe_aumento: Array = neg["funcionarios"]
			if escolha == 0:
				for func_aumento in equipe_aumento:
					func_aumento["salario"] = int(func_aumento["salario"]) + 40
					func_aumento["humor"] = clampf(float(func_aumento["humor"]) + 18.0, 0.0, 100.0)
				resultado = "♥ Aumento para todos em " + nome + ": equipe feliz rende mais (custo +$" + str(40 * equipe_aumento.size()) + "/dia)."
			elif escolha == 1:
				if not equipe_aumento.is_empty():
					var melhor := 0
					for i in range(equipe_aumento.size()):
						if int(equipe_aumento[i]["habilidade"]) > int(equipe_aumento[melhor]["habilidade"]):
							melhor = i
					equipe_aumento[melhor]["salario"] = int(equipe_aumento[melhor]["salario"]) + 60
					equipe_aumento[melhor]["humor"] = clampf(float(equipe_aumento[melhor]["humor"]) + 20.0, 0.0, 100.0)
					for i in range(equipe_aumento.size()):
						if i != melhor:
							equipe_aumento[i]["humor"] = clampf(float(equipe_aumento[i]["humor"]) - 10.0, 0.0, 100.0)
				resultado = "★ Só a estrela de " + nome + " ganhou aumento. Ela brilha, o resto resmunga."
			else:
				for func_aumento in equipe_aumento:
					func_aumento["humor"] = clampf(float(func_aumento["humor"]) - 16.0, 0.0, 100.0)
				resultado = "Você negou o aumento em " + nome + ". A equipe trabalha de cara feia — e cliente percebe."
		"funcionario_faltou":
			if escolha == 0:
				energia_frac = clampf(energia_frac - 25.0, 0.0, 100.0)
				energia = int(round(energia_frac))
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) + 5.0, 0.0, 100.0)
				neg["caixa"] = int(neg["caixa"]) + 600
				resultado = "Você cobriu o turno em " + nome + ": energia -25, caixa +$600 e a equipe te respeita mais."
			elif escolha == 1:
				neg["caixa"] = int(neg["caixa"]) - 300
				for func_extra in neg["funcionarios"]:
					func_extra["humor"] = clampf(float(func_extra["humor"]) + 10.0, 0.0, 100.0)
				resultado = "⏰ Hora extra paga (-$300 do caixa): quem ficou em " + nome + " segurou a noite e saiu feliz."
			else:
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) - 8.0, 0.0, 100.0)
				resultado = "Fechar cedo em " + nome + " espantou a fila: reputação do negócio -8."
		"dante_rival":
			dante_negocio_rival = true
			dante_influencia = clampf(dante_influencia + 8.0, 0.0, 100.0)
			if escolha == 0:
				neg["preco_mult"] = clampf(float(neg["preco_mult"]) - 0.15, 0.6, 1.8)
				resultado = "Guerra de preço declarada: " + nome + " baixou 15%. Dante vai sentir, sua margem também."
			elif escolha == 1:
				if dinheiro >= 800:
					dinheiro -= 800
					registrar_transacao("Qualidade contra o Dante: " + nome, -800)
				neg["qualidade"] = clampf(float(neg["qualidade"]) + 10.0, 0.0, 100.0)
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) + 6.0, 0.0, 100.0)
				resultado = "★ Você respondeu com qualidade em " + nome + ": cliente fiel não troca por promoção."
			else:
				neg["reputacao_neg"] = clampf(float(neg["reputacao_neg"]) - 5.0, 0.0, 100.0)
				resultado = "Você ignorou o Dante e ele mordeu um pedaço da sua clientela de " + nome + "."
		"franquia":
			if escolha == 0:
				var base := base_negocio(chave)
				var entrada_unidade := int(round(float(int(cat["preco"])) * 0.25))
				if dinheiro < entrada_unidade:
					resultado = "Sem $" + str(entrada_unidade) + " de entrada para a unidade 2 de " + nome + "."
				else:
					resultado = comprar_negocio(base, "financiado")
			elif escolha == 1:
				dinheiro += 6000
				registrar_transacao("Franquia vendida: " + nome, 6000)
				mudar_reputacao_circulo("ricos", 5)
				resultado = "Franquia de " + nome + " vendida por $6.000. Seu nome na fachada de outro bairro, dinheiro no bolso."
			else:
				resultado = "Você recusou a franquia. " + nome + " segue sendo sua única casa."
		"socio_investidor":
			if escolha == 0:
				neg["caixa"] = int(neg["caixa"]) + 8000
				neg["socio_pct"] = mini(60, int(neg.get("socio_pct", 0)) + 25)
				resultado = "Sócia dentro: +$8.000 no caixa de " + nome + ", mas 25% de todo lucro futuro é dela."
			elif escolha == 1:
				if randf() < 0.6:
					neg["caixa"] = int(neg["caixa"]) + 8000
					neg["socio_pct"] = mini(60, int(neg.get("socio_pct", 0)) + 12)
					resultado = "Negociação fechada: +$8.000 no caixa de " + nome + " por só 12% dos lucros. Você manda bem."
				else:
					resultado = "Ela não aceitou 12% e foi investir no Dante. " + nome + " segue 100% sua."
			else:
				evoluir_traco("ambicioso", 3)
				resultado = "Você recusou a sócia: " + nome + " é sua, só sua — no lucro e no prejuízo."
		"crise_caixa":
			if escolha == 0:
				if dinheiro < 1500:
					resultado = "Sem $1.500 no bolso para salvar " + nome + " agora."
				else:
					dinheiro -= 1500
					registrar_transacao("Socorro ao caixa: " + nome, -1500)
					neg["estoque"] = clampf(float(neg["estoque"]) + 30.0, 0.0, 100.0)
					resultado = "Você pagou o fornecedor de " + nome + " do bolso (-$1.500) e o estoque voltou."
			elif escolha == 1:
				neg["divida_negocio"] = int(neg.get("divida_negocio", 0)) + 1800
				resultado = "Prazo negociado com juros: dívida de " + nome + " +$1.800. Respira hoje, paga amanhã."
			else:
				neg["marketing"] = 0
				if not neg["funcionarios"].is_empty():
					neg["funcionarios"].remove_at(neg["funcionarios"].size() - 1)
				estresse = clampf(estresse + 8.0, 0.0, 100.0)
				resultado = "Corte seco em " + nome + ": marketing zerado e um funcionário a menos. A casa sente."
	registrar_diario("Decisão de dono (" + nome + "): " + resultado.left(80))
	verificar_meta()
	salvar()
	return resultado


func texto_negocios() -> String:
	var linhas := "NEGÓCIOS PRÓPRIOS\n"
	if negocios.is_empty():
		linhas += "\nVocê ainda não é dono de nada. Compre, financie ou arrende um negócio abaixo e vire patrão em Las Vegas.\n"
	else:
		linhas += "Império: $" + str(valor_imperio_negocios()) + " • Lucro da semana: $" + str(lucro_semana_negocios()) + " • Negócios: " + str(negocios.size()) + "\n"
		for chave_variante in negocios:
			var chave := str(chave_variante)
			var neg := negocio(chave)
			var cat: Dictionary = CATALOGO_NEGOCIOS[base_negocio(chave)]
			var sim := simular_dia_negocio(chave, 1.0)
			linhas += "\n" + nome_negocio(chave) + " (" + str(cat["tipo"]) + " • " + str(cat["distrito"]) + ")"
			linhas += "\nCaixa $" + str(int(neg["caixa"])) + " • Valor $" + str(valor_negocio(chave)) + " • Reputação " + str(int(neg["reputacao_neg"])) + "/100"
			linhas += "\nOntem: receita $" + str(int(neg["ultima_receita"])) + " - custos $" + str(int(neg["ultimos_custos"])) + " = " + ("lucro $" + str(int(neg["ultimo_lucro"])) if int(neg["ultimo_lucro"]) >= 0 else "prejuízo $" + str(-int(neg["ultimo_lucro"])))
			linhas += "\nPrevisão de hoje: ~" + str(int(sim["clientes"])) + " clientes, lucro ~$" + str(int(sim["lucro"]))
			linhas += "\nPreço " + str(int(round(float(neg["preco_mult"]) * 100.0))) + "% • Qualidade " + str(int(neg["qualidade"])) + " • Marketing " + str(int(neg["marketing"])) + "/3 • Horário " + str(neg["horario"]) + " • Reforma " + str(int(neg["reforma"])) + "/3 • Estoque " + str(int(neg["estoque"])) + "%"
			var equipe_txt := []
			for func_equipe in neg["funcionarios"]:
				equipe_txt.append(str(func_equipe["nome"]) + " (hab " + str(int(func_equipe["habilidade"])) + ", $" + str(int(func_equipe["salario"])) + "/dia)")
			linhas += "\nEquipe (" + str(neg["funcionarios"].size()) + "): " + (", ".join(equipe_txt) if not equipe_txt.is_empty() else "ninguém — contrate!")
			if int(neg.get("divida_financ", 0)) > 0:
				linhas += "\nFinanciamento: deve $" + str(int(neg["divida_financ"])) + " (parcela $" + str(int(neg["parcela_dia"])) + "/dia)"
			if int(neg.get("divida_negocio", 0)) > 0:
				linhas += "\n! Dívida do negócio: $" + str(int(neg["divida_negocio"])) + " (juros 2%/dia)"
			if int(neg.get("socio_pct", 0)) > 0:
				linhas += "\nSócio leva " + str(int(neg["socio_pct"])) + "% do lucro"
			if bool(neg.get("arrendamento", false)):
				linhas += "\nArrendado (não entra no patrimônio)"
	if dante_negocio_rival:
		linhas += "\nDante tem negócio rival roubando clientes da noite."
	if negocios_falidos > 0:
		linhas += "\nNegócios que já faliram com você: " + str(negocios_falidos)
	return linhas


func texto_catalogo_negocios() -> String:
	var linhas := "NEGÓCIOS À VENDA NA CIDADE\n"
	for base in CATALOGO_NEGOCIOS:
		var cat: Dictionary = CATALOGO_NEGOCIOS[base]
		linhas += "\n" + str(cat["nome"]) + " — " + str(cat["tipo"]) + " (" + str(cat["distrito"]) + ")"
		linhas += "\nPreço $" + str(int(cat["preco"])) + " • Financiado: entrada $" + str(int(round(float(int(cat["preco"])) * 0.25))) + " • Arrendar: $" + str(int(round(float(int(cat["preco"])) * 0.10)))
		linhas += "\n" + str(cat["descricao"])
	return linhas


# ---------- Criador de personagem (v28) ----------
const TONS_PELE := [Color(0.92, 0.86, 0.82), Color(0.86, 0.75, 0.66), Color(0.78, 0.65, 0.55), Color(0.64, 0.51, 0.42), Color(0.48, 0.38, 0.32), Color(0.34, 0.27, 0.23)]
const CORES_CABELO := [Color(0.13, 0.1, 0.09), Color(0.27, 0.18, 0.12), Color(0.5, 0.35, 0.2), Color(0.78, 0.62, 0.4), Color(0.9, 0.8, 0.6), Color(0.58, 0.24, 0.13), Color(0.7, 0.7, 0.73), Color(0.22, 0.32, 0.55)]
const CORES_OLHOS := [Color(0.5, 0.35, 0.24), Color(0.32, 0.5, 0.34), Color(0.35, 0.5, 0.75), Color(0.55, 0.6, 0.65), Color(0.8, 0.62, 0.3)]
# v28: cores contidas de alfaiataria (preto, azul-marinho, chumbo, vinho,
# verde-garrafa, off-white, camel, roxo fechado) - nada de azul eletrico
const CORES_ROUPA_CRIADOR := [Color(0.07, 0.07, 0.09), Color(0.1, 0.13, 0.24), Color(0.26, 0.27, 0.3), Color(0.36, 0.1, 0.14), Color(0.1, 0.24, 0.19), Color(0.82, 0.8, 0.76), Color(0.58, 0.45, 0.24), Color(0.32, 0.2, 0.4)]


func aparencia_padrao() -> Dictionary:
	return {
		"nome": "", "sobrenome": "", "corpo": "masculino", "porte": 0.5, "altura": 0.5,
		"pele": 1, "cabeca": 0.0, "testa": 0.0, "mandibula": 0.0, "queixo": 0.0,
		"bochechas": 0.0, "orelhas": 0.0, "olhos_tamanho": 0.0, "olhos_distancia": 0.0,
		"olhos_cor": 0, "sobrancelha_grossura": 0.0, "sobrancelha_altura": 0.0, "cilios": 0.0,
		"nariz_largura": 0.0, "nariz_ponta": 0.0, "boca_largura": 0.0, "labios": 0.0,
		"cabelo_estilo": "classico", "cabelo_cor": 0, "barba": "curta", "oculos": false,
		"roupa_cor": 0, "camisa_cor": 5, "gravata_cor": 3,
	}


func aparencia_atual() -> Dictionary:
	var ap := aparencia_padrao()
	for chave in aparencia:
		ap[chave] = aparencia[chave]
	return ap


func nome_jogador() -> String:
	var ap := aparencia_atual()
	var nome := (str(ap["nome"]) + " " + str(ap["sobrenome"])).strip_edges()
	return nome if nome != "" else "Você"


func _detalhe_v28(m: BaseMaterial3D, tipo: String) -> void:
	# Acabamento v29 (personagens de biblioteca): pele MPFB com poros,
	# cabelo com alpha de fios em recorte, tecidos PBR da Poly Haven (CC0,
	# pasta texturas_v29) e couro/cetim de biblioteca.
	if m == null:
		return
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.emission_enabled = false
	m.metallic = 0.0
	m.clearcoat_enabled = false
	match tipo:
		"pele":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v27/pele_detalhe_normal.png")
			m.normal_scale = 0.07
			m.roughness = 0.64
			m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			m.metallic_specular = 0.2
			# Umidade leve da pele, sem verniz: clearcoat fraco e bem difuso
			m.clearcoat_enabled = true
			m.clearcoat = 0.03
			m.clearcoat_roughness = 0.55
			# Luz atravessando a pele (orelha/nariz); no renderer web e ignorado
			# sem custo, no console da o tom quente natural que faltava.
			m.subsurf_scatter_enabled = true
			m.subsurf_scatter_strength = 0.3
			m.subsurf_scatter_skin_mode = true
			# Contorno quente sutil: separa o rosto do fundo escuro
			m.rim_enabled = true
			m.rim = 0.08
			m.rim_tint = 0.7
		"tecido":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v27/tecido_normal.png")
			m.normal_scale = 0.28
			m.roughness = 0.88
			m.metallic_specular = 0.12
		"sarja":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v27/sarja_normal.png")
			m.normal_scale = 0.32
			m.roughness = 0.9
			m.metallic_specular = 0.1
		"cabelo":
			# Fios da biblioteca com alpha: recorte nitido, nao veu BLEND
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.38
			if not m.normal_enabled or m.normal_texture == null:
				m.normal_enabled = true
				m.normal_texture = load("res://assets/texturas_v27/cabelo_fios_normal.png")
				m.normal_scale = 0.3
			else:
				m.normal_scale = 0.55
			m.roughness = 0.56
			m.metallic_specular = 0.2
			m.anisotropy_enabled = true
			m.anisotropy = 0.35
			# Brilho de fio saudavel, nao de capacete: clearcoat minimo e difuso
			m.clearcoat_enabled = true
			m.clearcoat = 0.1
			m.clearcoat_roughness = 0.5
		"couro":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v29/couro_normal.jpg")
			m.normal_scale = 0.3
			m.uv1_scale = Vector3(6, 6, 1)
			m.roughness = 0.42
			m.metallic_specular = 0.5
			m.clearcoat_enabled = true
			m.clearcoat = 0.32
			m.clearcoat_roughness = 0.28
		"la":
			# La espinha-de-peixe Poly Haven (CC0) no terno
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v29/la_terno_normal.jpg")
			m.normal_scale = 0.32
			m.roughness_texture = load("res://assets/texturas_v29/la_terno_rough.jpg")
			m.roughness = 0.92
			m.uv1_scale = Vector3(7, 7, 1)
			m.metallic_specular = 0.1
		"algodao":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v29/algodao_normal.jpg")
			m.normal_scale = 0.3
			m.uv1_scale = Vector3(8, 8, 1)
			m.roughness = 0.86
			m.metallic_specular = 0.1
		"denim":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v29/denim_normal.jpg")
			m.normal_scale = 0.42
			m.roughness_texture = load("res://assets/texturas_v29/denim_rough.jpg")
			m.roughness = 0.94
			m.uv1_scale = Vector3(6, 6, 1)
			m.metallic_specular = 0.08
		"cetim":
			m.normal_enabled = true
			m.normal_texture = load("res://assets/texturas_v29/cetim_normal.jpg")
			m.normal_scale = 0.18
			m.uv1_scale = Vector3(5, 5, 1)
			m.roughness = 0.48
			m.metallic_specular = 0.35
			m.clearcoat_enabled = true
			m.clearcoat = 0.22
			m.clearcoat_roughness = 0.3


func _acabamento_v28(m: BaseMaterial3D, nome_mat: String) -> bool:
	# So acabamento (brilho/textura), sem tocar na cor: serve igual para o
	# protagonista, Luna, rival, pedestres e clientes, sem mudar identidade.
	# Retorna false se o material nao e de personagem.
	if nome_mat in ["Human.body", "Human.ears"]:
		_detalhe_v28(m, "pele")
	elif nome_mat == "Human.lips":
		m.roughness = 0.42
		m.metallic = 0.0
		m.metallic_specular = 0.45
		m.clearcoat_enabled = true
		m.clearcoat = 0.25
		m.clearcoat_roughness = 0.4
	elif nome_mat == "Cabelo" or nome_mat.contains("hippy_hair") or nome_mat.contains("hair"):
		_detalhe_v28(m, "cabelo")
	elif nome_mat.contains("eyebrows") or nome_mat.contains("eyelashes"):
		# Sobrancelha/cilios (e a barba, que vive na textura da pele) foscos
		m.roughness = 0.72
		m.metallic = 0.0
		m.metallic_specular = 0.15
		m.clearcoat_enabled = false
	elif nome_mat == "Human.high-poly":
		# Olhos da biblioteca: globo opaco, cornea recortada pelo alpha
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.08
		m.roughness = 0.08
		m.metallic = 0.0
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.04
		m.metallic_specular = 0.9
	elif nome_mat == "Terno":
		_detalhe_v28(m, "la")
	elif nome_mat == "Camisa" or nome_mat.contains("v_neck_top"):
		_detalhe_v28(m, "algodao")
	elif nome_mat == "Gravata":
		_detalhe_v28(m, "cetim")
	elif nome_mat.contains("jeans"):
		_detalhe_v28(m, "denim")
	elif nome_mat == "Sapato" or nome_mat.contains("sandals"):
		_detalhe_v28(m, "couro")
	elif nome_mat == "Oculos":
		# Lente escura de vidro + armacao com reflexo metalico discreto
		m.roughness = 0.07
		m.metallic = 0.25
		m.metallic_specular = 0.9
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.05
	elif nome_mat == "RelogioOuro":
		m.albedo_color = Color(0.8, 0.58, 0.18)
		m.metallic = 0.95
		m.roughness = 0.3
		m.metallic_specular = 0.6
	elif nome_mat == "RelogioMostrador":
		m.metallic = 0.4
		m.roughness = 0.12
		m.clearcoat_enabled = true
		m.clearcoat = 1.0
		m.clearcoat_roughness = 0.06
	elif nome_mat.contains("teeth"):
		m.roughness = 0.28
		m.metallic = 0.0
		m.metallic_specular = 0.5
		m.clearcoat_enabled = true
		m.clearcoat = 0.5
		m.clearcoat_roughness = 0.2
	elif nome_mat.contains("tongue"):
		m.roughness = 0.35
		m.metallic = 0.0
		m.clearcoat_enabled = true
		m.clearcoat = 0.4
		m.clearcoat_roughness = 0.3
	elif nome_mat.contains("fingernails") or nome_mat.contains("toenails"):
		m.roughness = 0.32
		m.metallic = 0.0
		m.clearcoat_enabled = true
		m.clearcoat = 0.55
		m.clearcoat_roughness = 0.25
	else:
		return false
	return true


func _cor_contida(cor: Color, dessaturacao: float) -> Color:
	# Cor de roupa de alfaiataria (v28): tira o neon de qualquer cor que
	# venha da loja/criador e escurece um fio, para a textura de dobras do
	# modelo aparecer em vez de virar bloco de cor eletrica brilhante.
	var lum: float = 0.2126 * cor.r + 0.7152 * cor.g + 0.0722 * cor.b
	var saturacao: float = maxf(cor.r, maxf(cor.g, cor.b)) - minf(cor.r, minf(cor.g, cor.b))
	var forca: float = dessaturacao + clampf((saturacao - 0.35) * 0.7, 0.0, 0.35)
	var base: Color = cor.lerp(Color(lum, lum, lum), clampf(forca, 0.0, 0.75))
	return Color(clampf(pow(base.r, 1.25) * 1.06, 0.0, 1.0),
		clampf(pow(base.g, 1.25) * 1.06, 0.0, 1.0),
		clampf(pow(base.b, 1.25) * 1.06, 0.0, 1.0))


func aplicar_detalhe_visual(modelo: Node3D) -> void:
	# Mesmo acabamento v28 para Luna, rival, pedestres e clientes,
	# sem mudar cores/identidade: so material (poros, trama, fios, brilho).
	if modelo == null:
		return
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var atual := mi.get_surface_override_material(i)
			var original: Material = atual if atual != null else mi.mesh.surface_get_material(i)
			if original == null:
				continue
			var m := original.duplicate() as BaseMaterial3D
			if m == null:
				continue
			if _acabamento_v28(m, original.resource_name):
				mi.set_surface_override_material(i, m)


func aplicar_aparencia(modelo: Node3D, cor_terno_jogo: Color = Color(-1, -1, -1)) -> void:
	# Aplica morphs, cores e porte ao modelo do protagonista (v28).
	# cor_terno_jogo: cor da roupa comprada na loja (manda sobre a do criador).
	if modelo == null:
		return
	var ap := aparencia_atual()
	var feminino := str(ap["corpo"]) == "feminino"
	var porte := clampf(float(ap["porte"]), 0.0, 1.0)
	var altura := clampf(float(ap["altura"]), 0.0, 1.0)
	modelo.scale = Vector3(0.9 + porte * 0.24, 0.94 + altura * 0.12, 0.9 + porte * 0.24)
	var morphs := {
		"mandibula": float(ap["mandibula"]), "queixo": float(ap["queixo"]),
		"nariz_largo": float(ap["nariz_largura"]), "nariz_ponta": float(ap["nariz_ponta"]),
		"orelhas": float(ap["orelhas"]), "boca_larga": float(ap["boca_largura"]),
		"labios": float(ap["labios"]), "cabeca_larga": float(ap["cabeca"]),
		"bochechas": float(ap["bochechas"]), "testa": float(ap["testa"]),
		"olhos_grandes": float(ap["olhos_tamanho"]), "olhos_afastados": float(ap["olhos_distancia"]),
		"sobrancelha_grossa": float(ap["sobrancelha_grossura"]),
		"sobrancelha_alta": float(ap["sobrancelha_altura"]), "cilios": float(ap["cilios"]),
		"cabelo_topete": 1.0 if str(ap["cabelo_estilo"]) == "topete" else 0.0,
		"cabelo_raspado": 1.0 if str(ap["cabelo_estilo"]) == "raspado" else 0.0,
		"cabelo_volume": 1.0 if str(ap["cabelo_estilo"]) == "volume" else 0.0,
	}
	var tom_pele: Color = TONS_PELE[clampi(int(ap["pele"]), 0, TONS_PELE.size() - 1)]
	var cor_cabelo: Color = CORES_CABELO[clampi(int(ap["cabelo_cor"]), 0, CORES_CABELO.size() - 1)]
	var cor_olhos: Color = CORES_OLHOS[clampi(int(ap["olhos_cor"]), 0, CORES_OLHOS.size() - 1)]
	var cor_roupa_criador: Color = CORES_ROUPA_CRIADOR[clampi(int(ap["roupa_cor"]), 0, CORES_ROUPA_CRIADOR.size() - 1)]
	var cor_camisa: Color = CORES_ROUPA_CRIADOR[clampi(int(ap["camisa_cor"]), 0, CORES_ROUPA_CRIADOR.size() - 1)]
	var cor_gravata: Color = CORES_ROUPA_CRIADOR[clampi(int(ap["gravata_cor"]), 0, CORES_ROUPA_CRIADOR.size() - 1)]
	var cor_terno := cor_terno_jogo if cor_terno_jogo.r >= 0.0 else cor_roupa_criador
	var sem_barba := load("res://assets/models/pele_sem_barba.jpg") as Texture2D
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_blend_shape_count()):
			var nome_morph: String = mi.mesh.get_blend_shape_name(i)
			if morphs.has(nome_morph):
				mi.set_blend_shape_value(i, clampf(float(morphs[nome_morph]), -1.0, 1.0))
		for i in range(mi.mesh.get_surface_count()):
			var original := mi.mesh.surface_get_material(i)
			if original == null:
				continue
			var nome_mat: String = original.resource_name
			var m := original.duplicate() as BaseMaterial3D
			if m == null:
				continue
			var mudou := true
			if nome_mat in ["Human.body", "Human.ears"]:
				m.albedo_color = tom_pele
				if not feminino and str(ap["barba"]) == "nenhuma" and sem_barba != null:
					m.albedo_texture = sem_barba
			elif nome_mat == "Human.lips":
				# Labios naturais (v28): rosado suave sobre o tom de pele
				m.albedo_color = Color(0.96, 0.9, 0.88)
			elif nome_mat == "Cabelo" or nome_mat.contains("hippy_hair"):
				# Textura do cabelo e clara; multiplica pela cor escolhida.
				# v28: x1.7 (era x2.2, lavava e dava brilho de plastico no preto)
				m.albedo_color = Color(pow(cor_cabelo.r, 0.55) * 1.15, pow(cor_cabelo.g, 0.55) * 1.15, pow(cor_cabelo.b, 0.55) * 1.15)
			elif nome_mat.contains("eyebrows") or nome_mat.contains("eyelashes"):
				m.albedo_color = Color(cor_cabelo.r * 1.3, cor_cabelo.g * 1.3, cor_cabelo.b * 1.3)
			elif nome_mat == "Human.high-poly":
				m.albedo_color = Color(0.92 + cor_olhos.r * 0.08, 0.92 + cor_olhos.g * 0.08, 0.92 + cor_olhos.b * 0.08)
			elif nome_mat == "Terno":
				m.albedo_color = _cor_contida(cor_terno, 0.42)
			elif nome_mat == "Camisa":
				if int(ap["camisa_cor"]) == 5:
					m.albedo_color = Color(0.94, 0.93, 0.9)
				else:
					m.albedo_color = _cor_contida(cor_camisa, 0.12)
			elif nome_mat == "Gravata":
				m.albedo_color = _cor_contida(cor_gravata, 0.15)
			elif nome_mat.contains("v_neck_top"):
				m.albedo_color = _cor_contida(cor_roupa_criador, 0.18)
			elif nome_mat.contains("jeans"):
				m.albedo_color = Color(0.62, 0.72, 0.92)
			else:
				mudou = false
			# Acabamento v28 por cima da cor (pele, tecido, couro, vidro, metal);
			# tambem alcanca sapato/oculos/relogio/dentes, antes sem tratamento.
			if _acabamento_v28(m, nome_mat):
				mudou = true
			if mudou:
				mi.set_surface_override_material(i, m)
	# Oculos de sol liga/desliga
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi2 := no as MeshInstance3D
		if mi2.mesh != null and mi2.mesh.get_surface_count() > 0:
			var mat0 := mi2.mesh.surface_get_material(0)
			if mat0 != null and mat0.resource_name == "Oculos":
				mi2.visible = bool(ap["oculos"]) and not feminino

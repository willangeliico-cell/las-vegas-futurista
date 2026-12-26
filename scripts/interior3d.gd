extends Node3D

var na_web := OS.has_feature("web")
# Versao 28: repaginada visual dos interiores (restaurante claro tipo
# conceito v26, cassino dourado contido, materiais/luz realistas, HUD limpa).
# Interiores 3D caminhaveis dos locais.
# Os menus de acao existentes (local.gd / concessionaria.gd) abrem como
# interface sobre o 3D ao interagir com mesas, balcoes, araras etc.

const MODELO_PERSONAGEM: PackedScene = preload("res://assets/models/protagonista-realista.glb")
const MODELO_PARCEIRA: PackedScene = preload("res://assets/models/parceira-realista.glb")
const MODELO_CARRO: PackedScene = preload("res://assets/models/carro.glb")
const MODELO_PEDESTRE_HOMEM: PackedScene = preload("res://assets/models/pedestre_homem.glb")
const MODELO_PEDESTRE_MULHER: PackedScene = preload("res://assets/models/pedestre_mulher.glb")
const TEX_PAREDE := [preload("res://assets/texturas/parede_cor.jpg"), preload("res://assets/texturas/parede_normal.jpg"), preload("res://assets/texturas/parede_rugosidade.jpg")]
const TEX_PEDRA := [preload("res://assets/texturas/pedra_cor.jpg"), preload("res://assets/texturas/pedra_normal.jpg"), preload("res://assets/texturas/pedra_rugosidade.jpg")]
const TEX_MARMORE := [preload("res://assets/texturas/marmore_cor.jpg"), preload("res://assets/texturas/marmore_normal.jpg"), preload("res://assets/texturas/marmore_rugosidade.jpg")]
const TEX_METAL := [preload("res://assets/texturas/metal_cor.jpg"), preload("res://assets/texturas/metal_normal.jpg"), preload("res://assets/texturas/metal_rugosidade.jpg")]
const TEX_CALCADA := [preload("res://assets/texturas/calcada_cor.jpg"), preload("res://assets/texturas/calcada_normal.jpg"), preload("res://assets/texturas/calcada_rugosidade.jpg")]

const LARGURA := 36.0
const PROFUNDIDADE := 28.0
const ALTURA := 7.6

var temas := {
	"cassino": {"nome": "CASSINO NEON", "parede": Color(0.32, 0.2, 0.34), "neon": Color(0.85, 0.55, 0.3), "luz": Color(1, 0.82, 0.58), "piso": Color(0.36, 0.26, 0.38)},
	"roupas": {"nome": "LOJA DE ROUPAS", "parede": Color(0.55, 0.6, 0.68), "neon": Color(0.55, 0.72, 0.85), "luz": Color(0.94, 0.95, 0.97), "piso": Color(0.62, 0.64, 0.68)},
	"carros": {"nome": "CONCESSIONÁRIA AURORA", "parede": Color(0.62, 0.56, 0.48), "neon": Color(0.88, 0.7, 0.38), "luz": Color(1, 0.93, 0.84), "piso": Color(0.56, 0.56, 0.58)},
	"hotel": {"nome": "HOTEL AURORA", "parede": Color(0.48, 0.58, 0.54), "neon": Color(0.72, 0.66, 0.42), "luz": Color(1, 0.9, 0.76), "piso": Color(0.6, 0.6, 0.56)},
	"boate": {"nome": "BOATE ECLIPSE", "parede": Color(0.26, 0.18, 0.38), "neon": Color(0.62, 0.42, 0.85), "luz": Color(0.78, 0.62, 0.95), "piso": Color(0.24, 0.2, 0.36)},
	"restaurante": {"nome": "RESTAURANTE LUXO", "parede": Color(0.82, 0.72, 0.62), "neon": Color(0.85, 0.62, 0.35), "luz": Color(1, 0.88, 0.72), "piso": Color(0.66, 0.6, 0.54)},
	"eletronicos": {"nome": "NEON TECH ELETRÔNICOS", "parede": Color(0.42, 0.52, 0.66), "neon": Color(0.5, 0.78, 0.9), "luz": Color(0.93, 0.96, 1), "piso": Color(0.54, 0.58, 0.66)},
	"joalheria": {"nome": "JOALHERIA AURORA", "parede": Color(0.72, 0.62, 0.46), "neon": Color(0.9, 0.76, 0.42), "luz": Color(1, 0.93, 0.8), "piso": Color(0.7, 0.66, 0.58)},
	"bicicletas": {"nome": "PEDAL NEON BIKES", "parede": Color(0.48, 0.62, 0.54), "neon": Color(0.55, 0.85, 0.65), "luz": Color(0.94, 0.98, 0.94), "piso": Color(0.56, 0.62, 0.58)},
	"mercado": {"nome": "MERCADO 24H DA PRAÇA", "parede": Color(0.74, 0.62, 0.5), "neon": Color(0.9, 0.7, 0.4), "luz": Color(1, 0.96, 0.9), "piso": Color(0.68, 0.63, 0.56)},
	"barbearia": {"nome": "BARBEARIA ÔNIX", "parede": Color(0.42, 0.36, 0.48), "neon": Color(0.72, 0.58, 0.85), "luz": Color(0.96, 0.93, 1), "piso": Color(0.48, 0.44, 0.54)},
	"academia": {"nome": "ACADEMIA NEON", "parede": Color(0.44, 0.6, 0.54), "neon": Color(0.55, 0.88, 0.72), "luz": Color(0.96, 1, 0.97), "piso": Color(0.44, 0.54, 0.5)},
	"farmacia": {"nome": "FARMÁCIA VIDA 24H", "parede": Color(0.56, 0.72, 0.68), "neon": Color(0.6, 0.9, 0.8), "luz": Color(0.97, 1, 0.98), "piso": Color(0.68, 0.76, 0.72)},
	"floricultura": {"nome": "FLORICULTURA LÍRIO", "parede": Color(0.72, 0.58, 0.62), "neon": Color(0.9, 0.65, 0.75), "luz": Color(1, 0.95, 0.91), "piso": Color(0.7, 0.63, 0.62)},
	"livraria": {"nome": "LIVRARIA & MÚSICA PÁGINA", "parede": Color(0.54, 0.48, 0.62), "neon": Color(0.8, 0.68, 0.9), "luz": Color(1, 0.95, 0.89), "piso": Color(0.58, 0.54, 0.64)},
	"oficina": {"nome": "OFICINA & LAVA-CAR NEON", "parede": Color(0.5, 0.54, 0.62), "neon": Color(0.92, 0.66, 0.42), "luz": Color(1, 0.96, 0.91), "piso": Color(0.52, 0.54, 0.58)},
	"imobiliaria": {"nome": "IMOBILIÁRIA AURORA", "parede": Color(0.56, 0.62, 0.74), "neon": Color(0.68, 0.82, 0.95), "luz": Color(0.97, 0.98, 1), "piso": Color(0.62, 0.65, 0.74)},
	"casa": {"nome": "SUA CASA", "parede": Color(0.62, 0.56, 0.64), "neon": Color(0.9, 0.7, 0.5), "luz": Color(1, 0.91, 0.8), "piso": Color(0.62, 0.58, 0.62)},
}

var local_id := "cassino"
var tema: Dictionary = {}
var jogador: CharacterBody3D
var modelo: Node3D
var esqueleto: Skeleton3D
var ossos: Dictionary = {}
var amplitude_andar := 0.0
var passo := 0.0
var tempo := 0.0
var camera: Camera3D
var camera_yaw := 0.0
var toque := {"esquerda": false, "direita": false, "cima": false, "baixo": false}
var pontos: Array = []
var hud: Label
var aviso: Label
var camada_ui: CanvasLayer
var menu_aberto: Control = null
var luzes_pulsantes: Array = []
var cache_materiais: Dictionary = {}
var cache_meshes: Dictionary = {}
var clientes: Array = []


func material(cor: Color, emissao: float = 0.0, metalico: float = 0.0, rugosidade: float = 0.62) -> StandardMaterial3D:
	var chave := str(cor) + "|" + str(emissao) + "|" + str(metalico) + "|" + str(rugosidade)
	if cache_materiais.has(chave):
		return cache_materiais[chave]
	# v28: cor contida (puxa p/ o cinza da propria luminancia) e emissao
	# segurada p/ neon nao estourar; metal mantem um pouco mais de cor.
	var lum := cor.r * 0.299 + cor.g * 0.587 + cor.b * 0.114
	var dessat := 0.1 if emissao >= 0.6 else 0.2
	var cor_final := cor.lerp(Color(lum, lum, lum, cor.a), dessat)
	var m := StandardMaterial3D.new()
	m.albedo_color = cor_final
	m.metallic = metalico
	m.metallic_specular = 0.42
	m.roughness = rugosidade
	if emissao > 0.0:
		m.emission_enabled = true
		m.emission = cor_final
		m.emission_energy_multiplier = emissao * 0.72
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
	# v28: normal suave, sem relevo plastico.
	m.normal_scale = clampf(0.55 - maxf(0.0, 0.7 - rugosidade) * 0.2, 0.36, 0.6)
	m.metallic_specular = 0.45
	m.roughness = rugosidade
	m.roughness_texture = texturas[2]
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.metallic = metalico
	m.uv1_scale = Vector3(repete_x, repete_y, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cache_materiais[chave] = m
	return m


func material_vidro(cor: Color, emissao: float = 0.25) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(cor.r, cor.g, cor.b, 0.34)
	# v28: vidro discreto, reflexo suave (nada de espelho).
	m.metallic = 0.25
	m.metallic_specular = 0.5
	m.roughness = 0.28
	m.clearcoat_enabled = true
	m.clearcoat = 0.35
	m.clearcoat_roughness = 0.3
	m.emission_enabled = true
	m.emission = cor
	m.emission_energy_multiplier = emissao * 0.55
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


func esfera(pai: Node, pos: Vector3, raio: float, cor: Color, emissao: float = 0.0, metalico: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mat := material(cor, emissao, metalico, 0.48)
	var chave := "esfera|" + str(raio) + "|" + str(mat.get_instance_id())
	if cache_meshes.has(chave):
		mi.mesh = cache_meshes[chave]
	else:
		var mesh := SphereMesh.new()
		mesh.radius = raio
		mesh.height = raio * 2.0
		mesh.radial_segments = 20
		mesh.rings = 12
		mesh.material = mat
		cache_meshes[chave] = mesh
		mi.mesh = mesh
	mi.position = pos
	pai.add_child(mi)
	return mi


func cilindro(pai: Node, pos: Vector3, raio: float, altura: float, cor: Color, rotacao: Vector3 = Vector3.ZERO, emissao: float = 0.0, raio_topo: float = -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mat := material(cor, emissao, 0.25)
	var chave := "cil|" + str(raio) + "|" + str(altura) + "|" + str(raio_topo) + "|" + str(mat.get_instance_id())
	if cache_meshes.has(chave):
		mi.mesh = cache_meshes[chave]
	else:
		var mesh := CylinderMesh.new()
		mesh.top_radius = raio if raio_topo < 0.0 else raio_topo
		mesh.bottom_radius = raio
		mesh.height = altura
		mesh.radial_segments = 24
		mesh.material = mat
		cache_meshes[chave] = mesh
		mi.mesh = mesh
	mi.position = pos
	mi.rotation = rotacao
	pai.add_child(mi)
	return mi


func cilindro_mat(pai: Node, pos: Vector3, raio: float, altura: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var chave := "cilmat|" + str(raio) + "|" + str(altura) + "|" + str(mat.get_instance_id())
	if cache_meshes.has(chave):
		mi.mesh = cache_meshes[chave]
	else:
		var mesh := CylinderMesh.new()
		mesh.top_radius = raio
		mesh.bottom_radius = raio
		mesh.height = altura
		mesh.radial_segments = 36
		mesh.material = mat
		cache_meshes[chave] = mesh
		mi.mesh = mesh
	mi.position = pos
	pai.add_child(mi)
	return mi


func torus(pai: Node, pos: Vector3, raio: float, tubo: float, cor: Color, emissao: float = 0.0, rotacao: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mat := material(cor, emissao, 0.4, 0.4)
	var chave := "torus|" + str(raio) + "|" + str(tubo) + "|" + str(mat.get_instance_id())
	if cache_meshes.has(chave):
		mi.mesh = cache_meshes[chave]
	else:
		var mesh := TorusMesh.new()
		mesh.inner_radius = raio - tubo
		mesh.outer_radius = raio + tubo
		mesh.rings = 32
		mesh.ring_segments = 10
		mesh.material = mat
		cache_meshes[chave] = mesh
		mi.mesh = mesh
	mi.position = pos
	mi.rotation = rotacao
	pai.add_child(mi)
	return mi


func colisao(pos: Vector3, tamanho: Vector3) -> void:
	var corpo := StaticBody3D.new()
	corpo.position = pos
	var forma := CollisionShape3D.new()
	var caixa_forma := BoxShape3D.new()
	caixa_forma.size = tamanho
	forma.shape = caixa_forma
	corpo.add_child(forma)
	add_child(corpo)


func rotulo(texto: String, pos: Vector3, cor: Color, tamanho_px: float = 0.012, rot_y: float = 0.0, billboard: bool = false) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 128
	# v28: rotulos menores e dourados, sem poluir a cena.
	l.pixel_size = tamanho_px * 0.3
	l.modulate = cor.lerp(Color(0.93, 0.8, 0.52), 0.45)
	l.outline_size = 10
	l.outline_modulate = Color(0.05, 0.04, 0.02, 0.8)
	l.position = pos
	l.rotation_degrees = Vector3(0, rot_y, 0)
	if billboard:
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l)
	return l


func luz(pos: Vector3, cor: Color, energia: float, alcance: float, sombra: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = cor
	l.light_energy = energia
	l.omni_range = alcance
	l.omni_attenuation = 1.15
	l.shadow_enabled = sombra
	l.shadow_blur = 1.6
	l.shadow_opacity = 0.72
	add_child(l)
	return l


func ponto_interacao(pos: Vector3, rotulo_texto: String, acao: String) -> void:
	var marcador := esfera(self, pos + Vector3(0, 2.05, 0), 0.08, Color(0.95, 0.78, 0.42), 1.5)
	marcador.name = "MarcadorInteracao"
	var anel := torus(self, pos + Vector3(0, 2.05, 0), 0.17, 0.018, Color(0.95, 0.78, 0.42), 0.9, Vector3(PI * 0.5, 0, 0))
	var tam_rotulo := 0.0036 if acao == "sair" else 0.005
	var rotulo_no := rotulo(rotulo_texto.to_upper(), pos + Vector3(0, 2.38, 0), Color(1, 0.93, 0.78), tam_rotulo, 0.0, true)
	pontos.append({"pos": pos, "rotulo": rotulo_texto, "acao": acao, "marcador": marcador, "rotulo_no": rotulo_no, "anel": anel})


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
	print("v28 web: ", remover.size(), " objetos estaticos fundidos em ", criados, " malhas")

func _ready() -> void:
	randomize()
	local_id = EstadoJogo.local_atual if temas.has(EstadoJogo.local_atual) or EstadoJogo.negocios.has(EstadoJogo.local_atual) else "cassino"
	if EstadoJogo.negocios.has(local_id):
		tema = {"nome": EstadoJogo.nome_negocio(local_id).to_upper() + " (SEU NEGÓCIO)", "parede": Color(0.52, 0.46, 0.6), "neon": Color(0.9, 0.72, 0.4), "luz": Color(1, 0.92, 0.82), "piso": Color(0.6, 0.56, 0.62)}
	else:
		tema = temas[local_id].duplicate()
	if local_id == "casa":
		tema["nome"] = str(EstadoJogo.MORADIAS[EstadoJogo.moradia]["nome"]).to_upper()
	criar_ambiente()
	criar_sala()
	match local_id:
		"cassino":
			criar_cassino()
		"roupas":
			criar_loja()
		"carros":
			criar_concessionaria()
		"hotel":
			criar_hotel()
		"boate":
			criar_boate()
		"restaurante":
			criar_restaurante()
		"casa":
			criar_casa()
		_:
			criar_loja_generica()
	if na_web:
		mesclar_estaticos_web()
	ponto_interacao(Vector3(0, 0, PROFUNDIDADE * 0.5 - 1.2), "Sair para a rua", "sair")
	criar_clientes_loja()
	if EstadoJogo.negocios.has(local_id):
		criar_funcionarios_negocio()
	criar_personagem()
	criar_interface()
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.far = 200.0
	add_child(camera)
	var luz_camera := OmniLight3D.new()
	luz_camera.light_color = Color(1, 0.96, 0.9)
	luz_camera.light_energy = 0.5
	luz_camera.omni_range = 9.0
	luz_camera.omni_attenuation = 1.2
	camera.add_child(luz_camera)
	atualizar_hud()
	aviso.text = "Você entrou: " + str(tema["nome"]) + ". Ande pelo salão e aperte INTERAGIR nos pontos brilhantes."


func criar_ambiente() -> void:
	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	# Perfis de luz por local: [fundo, ambiente, energia_ambiente, saturacao, glow]
	var perfil: Array = [Color(0.07, 0.06, 0.1), tema["luz"], 0.62, 0.96, 0.45]
	match local_id:
		"restaurante":
			perfil = [Color(0.72, 0.8, 0.88), Color(0.97, 0.94, 0.89), 0.85, 0.94, 0.25]
		"cassino":
			perfil = [Color(0.14, 0.1, 0.13), Color(1, 0.86, 0.64), 0.92, 0.98, 0.5]
		"boate":
			perfil = [Color(0.09, 0.07, 0.15), Color(0.78, 0.68, 0.98), 0.68, 1.0, 0.6]
		"hotel", "joalheria":
			perfil = [Color(0.12, 0.11, 0.1), Color(1, 0.91, 0.78), 0.7, 0.95, 0.35]
		"carros", "roupas", "eletronicos", "farmacia":
			perfil = [Color(0.4, 0.46, 0.54), Color(0.96, 0.97, 0.99), 1.0, 0.92, 0.3]
		"casa":
			perfil = [Color(0.16, 0.13, 0.16), Color(1, 0.92, 0.82), 0.72, 0.95, 0.32]
	env.background_mode = Environment.BG_COLOR
	env.background_color = perfil[0]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = perfil[1]
	env.ambient_light_energy = float(perfil[2]) * (1.18 if na_web else 1.0)
	env.glow_enabled = not na_web
	env.glow_intensity = float(perfil[4])
	env.glow_strength = 0.75
	env.glow_bloom = 0.04
	# Filmic tambem na web: segura os brilhos sem custo relevante.
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.02
	env.tonemap_white = 1.1
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = float(perfil[3])
	# Neblina bem leve so p/ dar profundidade ao fundo do salao.
	env.fog_enabled = true
	env.fog_light_color = perfil[0]
	env.fog_light_energy = 0.55
	env.fog_density = 0.005 if local_id != "restaurante" else 0.0025
	if not na_web:
		env.ssao_enabled = true
		env.ssao_radius = 1.1
		env.ssao_intensity = 1.15
	ambiente.environment = env
	add_child(ambiente)
	if na_web:
		return
	var reflexo := ReflectionProbe.new()
	reflexo.position = Vector3(0, 3.5, 0)
	reflexo.size = Vector3(LARGURA, ALTURA, PROFUNDIDADE)
	reflexo.intensity = 0.72
	reflexo.box_projection = true
	reflexo.update_mode = ReflectionProbe.UPDATE_ONCE
	add_child(reflexo)

func criar_sala() -> void:
	var neon: Color = tema["neon"]
	# Piso PBR + tapete central na cor do local
	var piso_tex: Array = TEX_MARMORE if local_id in ["hotel", "carros", "restaurante"] else TEX_PEDRA
	if local_id == "restaurante":
		# v28: xadrez menor escala, tons suaves e reflexo discreto (sem espelho)
		var img_xadrez := Image.create(512, 512, false, Image.FORMAT_RGB8)
		for qy in range(8):
			for qx in range(8):
				var cor_quad := Color(0.88, 0.86, 0.82) if (qx + qy) % 2 == 0 else Color(0.17, 0.16, 0.18)
				img_xadrez.fill_rect(Rect2i(qx * 64, qy * 64, 64, 64), cor_quad)
				img_xadrez.fill_rect(Rect2i(qx * 64, qy * 64, 64, 2), Color(0.62, 0.58, 0.52))
				img_xadrez.fill_rect(Rect2i(qx * 64, qy * 64, 2, 64), Color(0.62, 0.58, 0.52))
				for veio in range(4):
					var vy := qy * 64 + 10 + veio * 14
					img_xadrez.fill_rect(Rect2i(qx * 64 + 8 + veio * 11, vy, 22, 1), cor_quad.lightened(0.1) if (qx + qy) % 2 == 0 else cor_quad.lightened(0.22))
		var mat_xadrez := StandardMaterial3D.new()
		mat_xadrez.albedo_texture = ImageTexture.create_from_image(img_xadrez)
		mat_xadrez.uv1_scale = Vector3(14.0, 11.0, 1)
		mat_xadrez.roughness = 0.38
		mat_xadrez.metallic_specular = 0.38
		mat_xadrez.clearcoat_enabled = true
		mat_xadrez.clearcoat = 0.25
		mat_xadrez.clearcoat_roughness = 0.35
		mat_xadrez.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat_xadrez.metallic = 0.0
		caixa_mat(self, Vector3(0, -0.1, 0), Vector3(LARGURA, 0.2, PROFUNDIDADE), mat_xadrez)
	else:
		caixa_mat(self, Vector3(0, -0.1, 0), Vector3(LARGURA, 0.2, PROFUNDIDADE), material_pbr(piso_tex, tema["piso"].lightened(0.18), 10.0, 8.0, 0.02, 0.55))
		# Tapete central com borda e losangos (padrao de carpete, sem emissao)
		var cor_tapete: Color = Color(0.34, 0.12, 0.18) if local_id == "cassino" else tema["parede"].darkened(0.42)
		var cor_detalhe: Color = Color(0.72, 0.55, 0.3) if local_id in ["cassino", "hotel", "boate"] else tema["parede"].lightened(0.12)
		caixa(self, Vector3(0, 0.02, 1.5), Vector3(13.4, 0.04, 19.4), cor_tapete.darkened(0.18))
		caixa(self, Vector3(0, 0.045, 1.5), Vector3(12.6, 0.02, 18.6), cor_tapete)
		for lado_tapete in [-1.0, 1.0]:
			caixa(self, Vector3(lado_tapete * 6.05, 0.06, 1.5), Vector3(0.16, 0.015, 18.2), cor_detalhe)
			caixa(self, Vector3(0, 0.06, 1.5 + lado_tapete * 9.05), Vector3(12.2, 0.015, 0.16), cor_detalhe)
		for ix_tapete in range(4):
			for iz_tapete in range(6):
				var losango := caixa(self, Vector3(-4.5 + float(ix_tapete) * 3.0, 0.06, -6.0 + float(iz_tapete) * 3.0), Vector3(0.85, 0.015, 0.85), cor_detalhe.darkened(0.25))
				losango.rotation.y = PI * 0.25
	colisao(Vector3(0, -0.55, 0), Vector3(LARGURA + 2, 1, PROFUNDIDADE + 2))
	# Teto com vigas e faixas de luz
	var cor_teto: Color = Color(0.2, 0.17, 0.26) if local_id in ["boate", "cassino"] else Color(0.88, 0.85, 0.8)
	caixa_mat(self, Vector3(0, ALTURA + 0.15, 0), Vector3(LARGURA, 0.3, PROFUNDIDADE), material_pbr(TEX_PAREDE, cor_teto, 8.0, 6.0, 0.0, 0.85))
	for x in [-12.0, -6.0, 0.0, 6.0, 12.0]:
		caixa(self, Vector3(x, ALTURA - 0.18, 0), Vector3(0.5, 0.36, PROFUNDIDADE), Color(0.32, 0.24, 0.17) if local_id == "restaurante" else Color(0.16, 0.14, 0.2), 0.0, 0.2)
		caixa(self, Vector3(x, ALTURA - 0.38, 0), Vector3(0.14, 0.05, PROFUNDIDADE - 3), neon.lerp(Color(1, 0.9, 0.7), 0.45), 0.75)
	# Paredes PBR (fundo, laterais e frente com porta)
	var clarear := 0.38 if local_id in ["boate", "cassino"] else (0.72 if local_id == "restaurante" else 0.58)
	var mat_parede := material_pbr(TEX_PAREDE, tema["parede"].lerp(Color(0.94, 0.92, 0.88), clarear), 9.0, 2.0)
	var mat_parede_lat := material_pbr(TEX_PAREDE, tema["parede"].lerp(Color(0.94, 0.92, 0.88), clarear).darkened(0.06), 7.0, 2.0)
	caixa_mat(self, Vector3(0, ALTURA * 0.5, -PROFUNDIDADE * 0.5 - 0.25), Vector3(LARGURA + 1, ALTURA, 0.5), mat_parede)
	caixa_mat(self, Vector3(-LARGURA * 0.5 - 0.25, ALTURA * 0.5, 0), Vector3(0.5, ALTURA, PROFUNDIDADE + 1), mat_parede_lat)
	caixa_mat(self, Vector3(LARGURA * 0.5 + 0.25, ALTURA * 0.5, 0), Vector3(0.5, ALTURA, PROFUNDIDADE + 1), mat_parede_lat)
	# Parede da frente em dois trechos, deixando a porta no centro
	var trecho := (LARGURA - 5.0) * 0.5
	caixa_mat(self, Vector3(-(2.5 + trecho * 0.5), ALTURA * 0.5, PROFUNDIDADE * 0.5 + 0.25), Vector3(trecho, ALTURA, 0.5), mat_parede)
	caixa_mat(self, Vector3(2.5 + trecho * 0.5, ALTURA * 0.5, PROFUNDIDADE * 0.5 + 0.25), Vector3(trecho, ALTURA, 0.5), mat_parede)
	caixa_mat(self, Vector3(0, ALTURA - 1.1, PROFUNDIDADE * 0.5 + 0.25), Vector3(5.0, 2.2, 0.5), mat_parede)
	colisao(Vector3(0, ALTURA * 0.5, -PROFUNDIDADE * 0.5 - 0.4), Vector3(LARGURA + 2, ALTURA, 0.8))
	colisao(Vector3(-LARGURA * 0.5 - 0.4, ALTURA * 0.5, 0), Vector3(0.8, ALTURA, PROFUNDIDADE + 2))
	colisao(Vector3(LARGURA * 0.5 + 0.4, ALTURA * 0.5, 0), Vector3(0.8, ALTURA, PROFUNDIDADE + 2))
	colisao(Vector3(-(2.5 + trecho * 0.5), ALTURA * 0.5, PROFUNDIDADE * 0.5 + 0.4), Vector3(trecho, ALTURA, 0.8))
	colisao(Vector3(2.5 + trecho * 0.5, ALTURA * 0.5, PROFUNDIDADE * 0.5 + 0.4), Vector3(trecho, ALTURA, 0.8))
	# v28: rodape de madeira, lambri com moldura e filete luminoso discreto
	var cor_madeira: Color = Color(0.38, 0.27, 0.18) if local_id in ["restaurante", "hotel", "cassino", "casa"] else Color(0.3, 0.29, 0.34)
	var cor_filete: Color = Color(0.85, 0.68, 0.38) if local_id in ["restaurante", "hotel", "cassino", "carros", "joalheria", "casa"] else neon
	var emissao_filete := 0.35 if local_id in ["restaurante", "hotel", "carros", "casa"] else 0.8
	for lado in [-1.0, 1.0]:
		caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.07), 0.22, 0), Vector3(0.14, 0.44, PROFUNDIDADE - 0.6), cor_madeira)
		caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.06), 1.28, 0), Vector3(0.12, 0.1, PROFUNDIDADE - 0.6), cor_madeira.lightened(0.15))
		caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.05), 0.82, 0), Vector3(0.08, 0.82, PROFUNDIDADE - 0.6), tema["parede"].lerp(Color(0.9, 0.87, 0.82), clarear * 0.55).darkened(0.14))
		caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.06), 5.72, 0), Vector3(0.12, 0.09, PROFUNDIDADE - 1), cor_filete, emissao_filete)
		caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.08), ALTURA - 0.32, 0), Vector3(0.16, 0.34, PROFUNDIDADE - 0.6), cor_madeira.lightened(0.08))
	caixa(self, Vector3(0, 0.22, -PROFUNDIDADE * 0.5 + 0.07), Vector3(LARGURA - 0.6, 0.44, 0.14), cor_madeira)
	caixa(self, Vector3(0, 1.28, -PROFUNDIDADE * 0.5 + 0.06), Vector3(LARGURA - 0.6, 0.1, 0.12), cor_madeira.lightened(0.15))
	caixa(self, Vector3(0, 0.82, -PROFUNDIDADE * 0.5 + 0.05), Vector3(LARGURA - 0.6, 0.82, 0.08), tema["parede"].lerp(Color(0.9, 0.87, 0.82), clarear * 0.55).darkened(0.14))
	caixa(self, Vector3(0, 5.72, -PROFUNDIDADE * 0.5 + 0.06), Vector3(LARGURA - 1, 0.09, 0.12), cor_filete, emissao_filete)
	caixa(self, Vector3(0, ALTURA - 0.32, -PROFUNDIDADE * 0.5 + 0.08), Vector3(LARGURA - 0.6, 0.34, 0.16), cor_madeira.lightened(0.08))
	# Quadros com moldura dourada na parede do fundo (laterais do letreiro)
	quadro(Vector3(-13.8, 3.9, -PROFUNDIDADE * 0.5 + 0.18), 0.0, tema["parede"].lerp(Color(0.75, 0.6, 0.42), 0.5))
	quadro(Vector3(13.8, 3.9, -PROFUNDIDADE * 0.5 + 0.18), 0.0, tema["parede"].lerp(Color(0.45, 0.55, 0.6), 0.5))
	quadro(Vector3(-8.5, 3.9, PROFUNDIDADE * 0.5 - 0.18), PI, tema["parede"].lerp(Color(0.6, 0.5, 0.62), 0.5))
	quadro(Vector3(8.5, 3.9, PROFUNDIDADE * 0.5 - 0.18), PI, tema["parede"].lerp(Color(0.72, 0.58, 0.45), 0.5))
	# Janelas laterais: no restaurante entram como luz de dia suave
	var cor_vidro_janela: Color = Color(0.78, 0.86, 0.94) if local_id in ["restaurante", "hotel", "carros", "roupas", "casa"] else neon
	var emissao_janela := 0.55 if local_id == "restaurante" else 0.3
	for lado in [-1.0, 1.0]:
		for z in [-9.0, -3.0, 3.0, 9.0]:
			var vidro := caixa_mat(self, Vector3(lado * (LARGURA * 0.5 - 0.04), 3.4, z), Vector3(0.08, 3.6, 4.4), material_vidro(cor_vidro_janela, emissao_janela))
			vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.1), 5.28, z), Vector3(0.16, 0.16, 4.7), Color(0.72, 0.58, 0.36), 0.25, 0.7)
			caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.1), 1.52, z), Vector3(0.2, 0.16, 4.7), Color(0.72, 0.58, 0.36), 0.25, 0.7)
			caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.09), 3.4, z), Vector3(0.12, 3.6, 0.14), Color(0.6, 0.48, 0.32), 0.15, 0.6)
			caixa(self, Vector3(lado * (LARGURA * 0.5 - 0.09), 3.4, z), Vector3(0.12, 0.14, 4.4), Color(0.6, 0.48, 0.32), 0.15, 0.6)
	# Colunas com capitel dourado
	for x in [-14.5, 14.5]:
		for z in [-9.5, 0.0, 9.5]:
			cilindro_mat(self, Vector3(x, ALTURA * 0.5, z), 0.55, ALTURA, material_pbr(TEX_MARMORE, Color(0.84, 0.82, 0.8), 2.0, 3.0, 0.0, 0.42))
			cilindro(self, Vector3(x, ALTURA - 0.55, z), 0.78, 0.5, Color(0.78, 0.62, 0.34), Vector3.ZERO, 0.25)
			cilindro(self, Vector3(x, 0.4, z), 0.8, 0.8, Color(0.34, 0.3, 0.32), Vector3.ZERO, 0.05)
			colisao(Vector3(x, ALTURA * 0.5, z), Vector3(1.3, ALTURA, 1.3))
	# Letreiro principal na parede do fundo
	rotulo(str(tema["nome"]), Vector3(0, 6.5, -PROFUNDIDADE * 0.5 + 0.35), neon, 0.019)
	caixa(self, Vector3(0, 5.92, -PROFUNDIDADE * 0.5 + 0.12), Vector3(15, 0.07, 0.08), Color(0.85, 0.68, 0.38), 0.8)
	# Porta de saida: moldura, vidros e letreiro SAIDA
	caixa(self, Vector3(-2.65, 2.7, PROFUNDIDADE * 0.5 - 0.1), Vector3(0.35, 5.4, 0.35), Color(0.78, 0.62, 0.36), 0.3, 0.75)
	caixa(self, Vector3(2.65, 2.7, PROFUNDIDADE * 0.5 - 0.1), Vector3(0.35, 5.4, 0.35), Color(0.78, 0.62, 0.36), 0.3, 0.75)
	caixa(self, Vector3(0, 5.55, PROFUNDIDADE * 0.5 - 0.1), Vector3(5.7, 0.35, 0.35), Color(0.78, 0.62, 0.36), 0.3, 0.75)
	for lado in [-1.0, 1.0]:
		var folha := caixa_mat(self, Vector3(lado * 1.22, 2.55, PROFUNDIDADE * 0.5 + 0.05), Vector3(2.35, 5.1, 0.12), material_vidro(cor_vidro_janela, 0.35))
		folha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cilindro(self, Vector3(lado * 0.32, 2.4, PROFUNDIDADE * 0.5 - 0.25), 0.05, 1.5, Color(0.85, 0.68, 0.38), Vector3.ZERO, 0.4)
	rotulo("SAÍDA", Vector3(0, 6.15, PROFUNDIDADE * 0.5 - 0.3), Color(0.75, 0.9, 0.7), 0.011, 180.0)
	# Lustres so onde combinam; restaurante tem pendentes proprios e a
	# boate tem o globo. Nos demais, luminarias de teto so com emissao.
	if local_id in ["cassino", "hotel", "carros", "joalheria"]:
		for z in [-7.5, 3.5]:
			criar_lustre(Vector3(0, ALTURA - 1.5, z), neon)
	elif local_id not in ["restaurante", "boate"]:
		for x_lum in [-9.0, 0.0, 9.0]:
			for z_lum in [-7.0, 2.0, 9.0]:
				cilindro(self, Vector3(x_lum, ALTURA - 0.52, z_lum), 0.62, 0.14, Color(0.78, 0.62, 0.36), Vector3.ZERO, 0.3, 0.45)
				cilindro(self, Vector3(x_lum, ALTURA - 0.62, z_lum), 0.46, 0.08, Color(1, 0.92, 0.78), Vector3.ZERO, 1.5)
	luz(Vector3(0, 6.4, -6), tema["luz"], 1.15, 30.0, true)
	luz(Vector3(0, 6.4, 7), tema["luz"], 0.95, 28.0)


func criar_lustre(pos: Vector3, neon: Color) -> void:
	cilindro(self, pos + Vector3(0, 0.85, 0), 0.045, 1.5, Color(0.72, 0.58, 0.34), Vector3.ZERO, 0.25)
	torus(self, pos, 1.55, 0.09, Color(0.85, 0.68, 0.38), 0.55, Vector3(PI * 0.5, 0, 0))
	torus(self, pos + Vector3(0, -0.45, 0), 1.0, 0.07, Color(0.85, 0.68, 0.38), 0.55, Vector3(PI * 0.5, 0, 0))
	for i in range(10):
		var ang := float(i) * TAU / 10.0
		esfera(self, pos + Vector3(cos(ang) * 1.55, 0.16, sin(ang) * 1.55), 0.13, Color(1, 0.9, 0.68), 1.7)
		cilindro(self, pos + Vector3(cos(ang) * 1.3, -0.42, sin(ang) * 1.3), 0.03, 0.5, Color(0.92, 0.9, 0.86), Vector3.ZERO, 0.7)
	esfera(self, pos + Vector3(0, -0.72, 0), 0.26, Color(1, 0.88, 0.62), 1.3)
	luz(pos + Vector3(0, -0.3, 0), tema["luz"], 0.85, 19.0)


func quadro(pos: Vector3, rot_y: float, cor_tela: Color) -> void:
	var q := Node3D.new()
	q.position = pos
	q.rotation.y = rot_y
	add_child(q)
	caixa(q, Vector3.ZERO, Vector3(2.5, 1.8, 0.12), Color(0.72, 0.56, 0.32), 0.2, 0.6)
	caixa(q, Vector3(0, 0, 0.05), Vector3(2.24, 1.54, 0.08), cor_tela, 0.12)
	caixa(q, Vector3(-0.45, 0.18, 0.1), Vector3(1.05, 0.72, 0.04), cor_tela.lightened(0.28), 0.18)
	caixa(q, Vector3(0.55, -0.3, 0.1), Vector3(0.8, 0.5, 0.04), cor_tela.darkened(0.3), 0.1)
	esfera(q, Vector3(0.62, 0.42, 0.12), 0.2, Color(0.92, 0.78, 0.5), 0.5)


# ---------- Moveis genericos ----------

func cadeira(pos: Vector3, rot_y: float, cor: Color) -> void:
	var c := Node3D.new()
	c.position = pos
	c.rotation.y = rot_y
	add_child(c)
	caixa(c, Vector3(0, 0.46, 0), Vector3(0.66, 0.09, 0.64), Color(0.36, 0.26, 0.18))
	caixa(c, Vector3(0, 0.56, 0), Vector3(0.6, 0.13, 0.58), cor)
	caixa(c, Vector3(0, 1.04, 0.31), Vector3(0.66, 1.0, 0.1), Color(0.36, 0.26, 0.18))
	caixa(c, Vector3(0, 1.04, 0.25), Vector3(0.54, 0.86, 0.09), cor.darkened(0.06))
	for x in [-0.26, 0.26]:
		for z in [-0.25, 0.25]:
			cilindro(c, Vector3(x, 0.23, z), 0.033, 0.46, Color(0.3, 0.22, 0.15))


func banqueta(pos: Vector3, cor: Color) -> void:
	cilindro(self, pos + Vector3(0, 0.76, 0), 0.43, 0.16, cor.darkened(0.12))
	cilindro(self, pos + Vector3(0, 0.87, 0), 0.4, 0.09, cor)
	torus(self, pos + Vector3(0, 0.34, 0), 0.3, 0.028, Color(0.72, 0.58, 0.36), 0.25, Vector3(PI * 0.5, 0, 0))
	cilindro(self, pos + Vector3(0, 0.38, 0), 0.065, 0.76, Color(0.62, 0.6, 0.58), Vector3.ZERO, 0.15)
	cilindro(self, pos + Vector3(0, 0.05, 0), 0.36, 0.09, Color(0.28, 0.26, 0.28), Vector3.ZERO, 0.05)


func balcao(pos: Vector3, tamanho: Vector3, cor: Color, neon: Color) -> void:
	var corpo := caixa_mat(self, pos + Vector3(0, tamanho.y * 0.5, 0), tamanho, material_pbr(TEX_PAREDE, cor, 3.0, 1.0, 0.05, 0.72))
	corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	caixa_mat(self, pos + Vector3(0, tamanho.y + 0.07, 0), Vector3(tamanho.x + 0.35, 0.14, tamanho.z + 0.35), material_pbr(TEX_MARMORE, Color(0.9, 0.88, 0.85), 3.0, 1.0, 0.0, 0.34))
	caixa(self, pos + Vector3(0, tamanho.y - 0.16, tamanho.z * 0.5 + 0.04), Vector3(tamanho.x - 0.4, 0.06, 0.06), neon.lerp(Color(0.9, 0.74, 0.44), 0.4), 0.85)
	caixa(self, pos + Vector3(0, 0.09, tamanho.z * 0.5 + 0.03), Vector3(tamanho.x - 0.2, 0.18, 0.06), Color(0.3, 0.26, 0.24), 0.0, 0.5)
	# Paineis rebaixados na frente (frente = +z local do salao)
	var qtd_paineis := maxi(2, int(tamanho.x / 1.9))
	for i_painel in range(qtd_paineis):
		var px := pos.x + (float(i_painel) - float(qtd_paineis - 1) * 0.5) * (tamanho.x / float(qtd_paineis))
		caixa(self, Vector3(px, tamanho.y * 0.52, pos.z + tamanho.z * 0.5 + 0.03), Vector3(tamanho.x / float(qtd_paineis) - 0.34, tamanho.y - 0.52, 0.05), cor.darkened(0.22))
	colisao(pos + Vector3(0, tamanho.y * 0.5, 0), tamanho + Vector3(0.25, 0, 0.25))


func planta(pos: Vector3, escala: float = 1.0) -> void:
	cilindro(self, pos + Vector3(0, 0.42 * escala, 0), 0.5 * escala, 0.85 * escala, Color(0.52, 0.4, 0.32), Vector3.ZERO, 0.0, 0.38 * escala)
	cilindro(self, pos + Vector3(0, 0.86 * escala, 0), 0.44 * escala, 0.07 * escala, Color(0.24, 0.19, 0.15))
	cilindro(self, pos + Vector3(0, 1.25 * escala, 0), 0.08 * escala, 1.0 * escala, Color(0.34, 0.26, 0.18))
	for i in range(7):
		var ang := float(i) * TAU / 7.0
		var folha := esfera(self, pos + Vector3(cos(ang) * 0.52 * escala, (1.92 + fmod(float(i) * 0.37, 0.5)) * escala, sin(ang) * 0.52 * escala), 0.48 * escala, Color(0.2, 0.42, 0.26) if i % 2 == 0 else Color(0.26, 0.48, 0.3), 0.05)
		folha.scale = Vector3(1.3, 0.55, 0.75)
		folha.rotation.y = -ang
		folha.rotation.z = 0.35
	esfera(self, pos + Vector3(0, 2.32 * escala, 0), 0.56 * escala, Color(0.24, 0.46, 0.28), 0.06)


func sofa(pos: Vector3, rot_y: float, cor: Color) -> void:
	var s := Node3D.new()
	s.position = pos
	s.rotation.y = rot_y
	add_child(s)
	caixa(s, Vector3(0, 0.48, 0), Vector3(3.2, 0.62, 1.25), cor)
	caixa(s, Vector3(0, 1.12, 0.52), Vector3(3.2, 1.05, 0.34), cor.darkened(0.12))
	for x in [-1.48, 1.48]:
		caixa(s, Vector3(x, 0.82, 0), Vector3(0.42, 0.95, 1.3), cor.darkened(0.18))
	for x in [-0.78, 0.78]:
		caixa(s, Vector3(x, 0.84, -0.08), Vector3(1.38, 0.2, 1.0), cor.lightened(0.1))
		caixa(s, Vector3(x, 1.18, 0.34), Vector3(1.3, 0.72, 0.24), cor.lightened(0.05))
	var almofada1 := caixa(s, Vector3(-1.05, 1.05, 0.18), Vector3(0.52, 0.52, 0.18), Color(0.85, 0.72, 0.5))
	almofada1.rotation.z = 0.16
	var almofada2 := caixa(s, Vector3(1.05, 1.05, 0.18), Vector3(0.52, 0.52, 0.18), cor.lightened(0.32))
	almofada2.rotation.z = -0.16
	for x in [-1.42, 1.42]:
		for z in [-0.48, 0.48]:
			cilindro(s, Vector3(x, 0.09, z), 0.045, 0.18, Color(0.3, 0.22, 0.15))
	colisao(pos + Vector3(0, 0.7, 0), Vector3(3.4, 1.4, 1.5) if absf(sin(rot_y)) < 0.5 else Vector3(1.5, 1.4, 3.4))


func mesa_redonda(pos: Vector3, raio: float, cor_tampo: Color, cor_cadeira: Color, com_toalha: bool = false) -> void:
	if com_toalha:
		cilindro(self, pos + Vector3(0, 0.52, 0), raio, 1.04, cor_tampo.darkened(0.07), Vector3.ZERO, 0.0, raio * 0.86)
		cilindro(self, pos + Vector3(0, 1.05, 0), raio * 0.94, 0.05, cor_tampo)
		torus(self, pos + Vector3(0, 0.16, 0), raio * 0.97, 0.035, Color(0.72, 0.56, 0.34), 0.15, Vector3(PI * 0.5, 0, 0))
	else:
		cilindro(self, pos + Vector3(0, 0.82, 0), raio, 0.14, cor_tampo, Vector3.ZERO, 0.05)
		cilindro(self, pos + Vector3(0, 0.4, 0), 0.14, 0.8, Color(0.34, 0.28, 0.24), Vector3.ZERO, 0.05)
		cilindro(self, pos + Vector3(0, 0.06, 0), raio * 0.45, 0.12, Color(0.28, 0.24, 0.22), Vector3.ZERO, 0.05)
	for i in range(4):
		var ang := float(i) * TAU / 4.0 + 0.4
		var cp := pos + Vector3(cos(ang) * (raio + 0.75), 0, sin(ang) * (raio + 0.75))
		cadeira(cp, atan2(-cos(ang), -sin(ang)) + PI, cor_cadeira)
	colisao(pos + Vector3(0, 0.7, 0), Vector3(raio * 2.0, 1.4, raio * 2.0))


func garrafas(pos: Vector3, quantidade: int, espacamento: float) -> void:
	var cores := [Color(0.22, 0.42, 0.28), Color(0.62, 0.38, 0.18), Color(0.3, 0.42, 0.55), Color(0.45, 0.2, 0.26), Color(0.78, 0.66, 0.38)]
	for i in range(quantidade):
		var cor: Color = cores[i % cores.size()]
		var p := pos + Vector3((float(i) - float(quantidade - 1) * 0.5) * espacamento, 0, 0)
		cilindro(self, p + Vector3(0, 0.3, 0), 0.09, 0.6, cor, Vector3.ZERO, 0.32)
		cilindro(self, p + Vector3(0, 0.32, 0), 0.094, 0.24, Color(0.92, 0.88, 0.8), Vector3.ZERO, 0.08)
		cilindro(self, p + Vector3(0, 0.72, 0), 0.035, 0.28, cor, Vector3.ZERO, 0.32)
		cilindro(self, p + Vector3(0, 0.89, 0), 0.04, 0.07, Color(0.72, 0.56, 0.34), Vector3.ZERO, 0.3)


# ---------- Cassino ----------

func criar_cassino() -> void:
	var neon: Color = tema["neon"]
	# Mesas de poquer
	mesa_poquer(Vector3(-8.5, 0, -4.5), 0.3)
	mesa_poquer(Vector3(8.5, 0, -4.5), -0.3)
	mesa_poquer(Vector3(0, 0, -9.5), 0.0)
	ponto_interacao(Vector3(-8.5, 0, -1.2), "Mesa de pôquer", "menu")
	ponto_interacao(Vector3(8.5, 0, -1.2), "Mesa de pôquer VIP", "menu")
	# Roleta no centro
	criar_roleta(Vector3(0, 0, 1.8))
	ponto_interacao(Vector3(0, 0, 5.4), "Roleta", "menu")
	# Caca-niqueis nas laterais
	for lado in [-1.0, 1.0]:
		for i in range(4):
			caca_niquel(Vector3(lado * 16.2, 0, -8.5 + float(i) * 4.6), -lado * PI * 0.5, i)
	ponto_interacao(Vector3(-14.2, 0, -1.5), "Caça-níqueis", "menu")
	ponto_interacao(Vector3(14.2, 0, -1.5), "Caça-níqueis", "menu")
	# Balcao de fichas ao fundo + banquetas
	balcao(Vector3(-11, 0, -12.2), Vector3(9, 1.25, 1.5), Color(0.4, 0.22, 0.26), neon)
	rotulo("FICHAS", Vector3(-11, 2.55, -12.9), Color(0.95, 0.8, 0.5), 0.009)
	for x in [-13.5, -11.0, -8.5]:
		banqueta(Vector3(x, 0, -10.7), Color(0.48, 0.14, 0.18))
	ponto_interacao(Vector3(-11, 0, -10.2), "Balcão de fichas / trabalhar", "menu")
	# Bar do outro lado
	balcao(Vector3(11, 0, -12.2), Vector3(9, 1.25, 1.5), Color(0.34, 0.24, 0.3), neon)
	garrafas(Vector3(11, 1.42, -12.45), 9, 0.85)
	rotulo("BAR", Vector3(11, 2.55, -12.9), Color(0.95, 0.8, 0.5), 0.009)
	for x in [8.5, 11.0, 13.5]:
		banqueta(Vector3(x, 0, -10.7), Color(0.42, 0.26, 0.42))
	# Sofas de espera e plantas perto da entrada
	sofa(Vector3(-11.5, 0, 9.5), PI, Color(0.44, 0.16, 0.22))
	sofa(Vector3(11.5, 0, 9.5), PI, Color(0.44, 0.16, 0.22))
	planta(Vector3(-16, 0, 11.5))
	planta(Vector3(16, 0, 11.5))
	planta(Vector3(-16, 0, -12.3), 1.2)
	planta(Vector3(16, 0, -12.3), 1.2)
	# Pendentes dourados sobre as mesas (so emissao) + luz quente real contida
	for pos_pendente in [Vector3(-8.5, 0, -4.5), Vector3(8.5, 0, -4.5), Vector3(0, 0, -9.5), Vector3(0, 0, 1.8)]:
		cilindro(self, pos_pendente + Vector3(0, ALTURA - 0.8, 0), 0.03, 1.6, Color(0.45, 0.36, 0.24))
		cilindro(self, pos_pendente + Vector3(0, ALTURA - 1.72, 0), 0.85, 0.42, Color(0.78, 0.6, 0.32), Vector3.ZERO, 0.45, 0.3)
		cilindro(self, pos_pendente + Vector3(0, ALTURA - 1.96, 0), 0.68, 0.07, Color(1, 0.88, 0.62), Vector3.ZERO, 1.6)
	luz(Vector3(-8.5, 5.2, -4.5), Color(1, 0.8, 0.55), 0.95, 18.0)
	luz(Vector3(8.5, 5.2, -4.5), Color(1, 0.8, 0.55), 0.95, 18.0)


func mesa_poquer(pos: Vector3, rot_y: float) -> void:
	var m := Node3D.new()
	m.position = pos
	m.rotation.y = rot_y
	add_child(m)
	var tampo := cilindro(m, Vector3(0, 0.88, 0), 1.9, 0.16, Color(0.1, 0.34, 0.22), Vector3.ZERO, 0.04)
	tampo.scale = Vector3(1.35, 1, 1)
	var linha_aposta := torus(m, Vector3(0, 0.97, 0), 1.28, 0.022, Color(0.9, 0.84, 0.68), 0.25, Vector3(PI * 0.5, 0, 0))
	linha_aposta.scale = Vector3(1.35, 1, 1)
	var borda := torus(m, Vector3(0, 0.98, 0), 1.92, 0.14, Color(0.4, 0.27, 0.17), 0.08, Vector3(PI * 0.5, 0, 0))
	borda.scale = Vector3(1.35, 1, 1)
	caixa(m, Vector3(0, 0.42, 0), Vector3(3.6, 0.84, 2.2), Color(0.32, 0.22, 0.16), 0.02)
	caixa(m, Vector3(0, 0.99, -1.28), Vector3(1.5, 0.07, 0.42), Color(0.24, 0.18, 0.14), 0.05)
	# Cartas e pilhas de fichas
	var cores_ficha := [Color(0.72, 0.22, 0.24), Color(0.24, 0.38, 0.68), Color(0.85, 0.7, 0.32), Color(0.28, 0.58, 0.36)]
	for i in range(6):
		var ang := float(i) * TAU / 6.0
		var carta := caixa(m, Vector3(cos(ang) * 1.55, 1.0, sin(ang) * 1.05), Vector3(0.42, 0.03, 0.6), Color(0.94, 0.92, 0.88), 0.1)
		carta.rotation.y = -ang + 0.4
		for j in range(3):
			cilindro(m, Vector3(cos(ang) * 2.05, 1.02 + float(j) * 0.07, sin(ang) * 1.4), 0.17, 0.06, cores_ficha[(i + j) % 4], Vector3.ZERO, 0.22)
	for i in range(6):
		var ang2 := float(i) * TAU / 6.0 + 0.5
		var cp := Vector3(cos(ang2) * 3.1, 0, sin(ang2) * 2.5)
		var cadeira_local := Node3D.new()
		cadeira_local.position = cp
		cadeira_local.rotation.y = atan2(-cos(ang2), -sin(ang2)) + PI
		m.add_child(cadeira_local)
		caixa(cadeira_local, Vector3(0, 0.52, 0), Vector3(0.62, 0.14, 0.6), Color(0.48, 0.16, 0.2))
		caixa(cadeira_local, Vector3(0, 1.02, 0.3), Vector3(0.62, 0.95, 0.13), Color(0.44, 0.14, 0.18))
	colisao(pos + Vector3(0, 0.7, 0), Vector3(5.4, 1.4, 4.0))


func criar_roleta(pos: Vector3) -> void:
	cilindro(self, pos + Vector3(0, 0.45, 0), 2.5, 0.9, Color(0.36, 0.25, 0.17), Vector3.ZERO, 0.03)
	cilindro(self, pos + Vector3(0, 0.95, 0), 2.65, 0.18, Color(0.1, 0.34, 0.22), Vector3.ZERO, 0.05)
	cilindro(self, pos + Vector3(0, 1.12, 0), 1.55, 0.16, Color(0.52, 0.4, 0.26), Vector3.ZERO, 0.12)
	for i in range(18):
		var ang := float(i) * TAU / 18.0
		var cor := Color(0.68, 0.18, 0.2) if i % 2 == 0 else Color(0.12, 0.12, 0.14)
		if i == 0:
			cor = Color(0.2, 0.55, 0.32)
		var casa := caixa(self, pos + Vector3(cos(ang) * 1.28, 1.22, sin(ang) * 1.28), Vector3(0.34, 0.05, 0.5), cor, 0.35)
		casa.rotation.y = -ang
	cilindro(self, pos + Vector3(0, 1.45, 0), 0.16, 0.55, Color(0.85, 0.68, 0.38), Vector3.ZERO, 0.55)
	esfera(self, pos + Vector3(1.05, 1.32, 0.75), 0.13, Color(0.95, 0.94, 0.92), 0.7)
	for i in range(5):
		var ang2 := float(i) * TAU / 5.0 + 0.7
		banqueta(pos + Vector3(cos(ang2) * 3.6, 0, sin(ang2) * 3.6), Color(0.48, 0.16, 0.2))
	for i_ficha in range(6):
		var ang_ficha := float(i_ficha) * TAU / 6.0 + 0.35
		cilindro(self, pos + Vector3(cos(ang_ficha) * 2.25, 1.08, sin(ang_ficha) * 2.25), 0.16, 0.06, [Color(0.72, 0.22, 0.24), Color(0.85, 0.7, 0.32), Color(0.24, 0.38, 0.68)][i_ficha % 3], Vector3.ZERO, 0.25)
	colisao(pos + Vector3(0, 0.7, 0), Vector3(5.2, 1.4, 5.2))


func caca_niquel(pos: Vector3, rot_y: float, semente: int) -> void:
	var m := Node3D.new()
	m.position = pos
	m.rotation.y = rot_y
	add_child(m)
	var cores := [Color(0.82, 0.5, 0.55), Color(0.45, 0.68, 0.82), Color(0.9, 0.74, 0.4), Color(0.62, 0.52, 0.82)]
	var cor: Color = cores[semente % cores.size()]
	caixa(m, Vector3(0, 1.15, 0), Vector3(1.15, 2.3, 0.85), Color(0.2, 0.18, 0.26), 0.08, 0.45)
	caixa(m, Vector3(0, 2.52, 0), Vector3(1.3, 0.45, 0.9), cor.lerp(Color(0.9, 0.72, 0.4), 0.45), 1.05)
	rotulo("777", pos + Vector3(sin(rot_y) * 0.55, 2.55, cos(rot_y) * 0.55), Color(1, 0.9, 0.62), 0.007, rad_to_deg(rot_y))
	caixa(m, Vector3(0, 1.72, 0.45), Vector3(0.92, 0.85, 0.06), Color(0.82, 0.88, 0.92), 0.85)
	for i in range(3):
		caixa(m, Vector3(-0.3 + float(i) * 0.3, 1.72, 0.5), Vector3(0.24, 0.55, 0.04), cores[(semente + i) % cores.size()], 0.95)
	caixa(m, Vector3(0, 1.02, 0.46), Vector3(0.95, 0.32, 0.08), Color(0.16, 0.15, 0.2), 0.3, 0.6)
	for i in range(4):
		esfera(m, Vector3(-0.36 + float(i) * 0.24, 1.02, 0.53), 0.07, cores[i % cores.size()], 1.2)
	cilindro(m, Vector3(0.68, 1.45, 0.2), 0.04, 0.85, Color(0.72, 0.7, 0.68), Vector3(0, 0, 0.35), 0.3)
	esfera(m, Vector3(0.83, 1.88, 0.2), 0.12, Color(0.72, 0.22, 0.26), 0.85)
	banqueta(pos + Vector3(sin(rot_y) * 1.35, 0, cos(rot_y) * 1.35), cor.darkened(0.25))
	colisao(pos + Vector3(0, 1.1, 0), Vector3(1.3, 2.2, 1.1))



# ---------- Lojas novas dos bairros (v18): salao reaproveitado ----------

func criar_loja_generica() -> void:
	var neon: Color = tema["neon"]
	# Prateleiras com produtos coloridos dos dois lados
	var cores_produto := [Color(0.78, 0.5, 0.36), Color(0.45, 0.62, 0.78), Color(0.88, 0.76, 0.48), Color(0.52, 0.72, 0.52), Color(0.78, 0.55, 0.68), Color(0.62, 0.56, 0.8)]
	for lado in [-1.0, 1.0]:
		for i in range(3):
			var z_prat := -8.0 + float(i) * 7.5
			caixa(self, Vector3(lado * 15.6, 1.5, z_prat), Vector3(1.1, 3.0, 6.2), Color(0.34, 0.3, 0.32), 0.03, 0.35)
			for nivel in range(3):
				caixa(self, Vector3(lado * 15.0, 0.75 + float(nivel) * 0.95, z_prat), Vector3(0.35, 0.07, 6.0), Color(0.82, 0.78, 0.72), 0.35, 0.4)
				for j in range(5):
					var cor_prod: Color = cores_produto[(i * 5 + j + nivel) % cores_produto.size()]
					caixa(self, Vector3(lado * 15.0, 1.05 + float(nivel) * 0.95, z_prat - 2.4 + float(j) * 1.2), Vector3(0.55, 0.55, 0.8), cor_prod, 0.14)
			colisao(Vector3(lado * 15.6, 1.5, z_prat), Vector3(1.5, 3.0, 6.4))
	# Vitrines/balcoes centrais com produtos em destaque
	for x_vit in [-6.5, 6.5]:
		balcao(Vector3(x_vit, 0, -3.5), Vector3(7.5, 1.1, 1.8), tema["parede"], neon)
		for j in range(5):
			var cor_vit: Color = cores_produto[j % cores_produto.size()]
			cilindro(self, Vector3(x_vit - 2.8 + float(j) * 1.4, 1.32, -3.5), 0.42, 0.1, Color(0.78, 0.62, 0.38), Vector3.ZERO, 0.3)
			caixa(self, Vector3(x_vit - 2.8 + float(j) * 1.4, 1.72, -3.5), Vector3(0.72, 0.68, 0.72), cor_vit, 0.3)
			esfera(self, Vector3(x_vit - 2.8 + float(j) * 1.4, 2.22, -3.5), 0.11, Color(1, 0.9, 0.68), 1.1)
	# Caixa ao fundo + ponto de interacao principal
	balcao(Vector3(0, 0, -11.8), Vector3(10, 1.25, 1.6), tema["parede"].darkened(0.15), neon)
	rotulo("CAIXA", Vector3(0, 2.6, -12.6), Color(0.95, 0.85, 0.62), 0.009)
	ponto_interacao(Vector3(0, 0, -9.6), "Ver catálogo da loja", "menu")
	ponto_interacao(Vector3(-6.5, 0, -0.8), "Vitrine", "menu")
	ponto_interacao(Vector3(6.5, 0, -0.8), "Vitrine", "menu")
	ponto_interacao(Vector3(-13.6, 0, 0), "Prateleiras", "menu")
	ponto_interacao(Vector3(13.6, 0, 0), "Prateleiras", "menu")
	sofa(Vector3(-10.5, 0, 9.5), PI, tema["parede"].darkened(0.2))
	sofa(Vector3(10.5, 0, 9.5), PI, tema["parede"].darkened(0.2))
	planta(Vector3(-16, 0, 11.5))
	planta(Vector3(16, 0, 11.5))
	luz(Vector3(-8, 5.5, -2), tema["luz"], 0.9, 20.0)
	luz(Vector3(8, 5.5, -2), tema["luz"], 0.9, 20.0)

# ---------- Loja de roupas ----------

func criar_loja() -> void:
	var neon: Color = tema["neon"]
	# Araras dos dois lados e no centro
	arara(Vector3(-11, 0, -6), 0.0)
	arara(Vector3(-11, 0, 1.5), 0.0)
	arara(Vector3(11, 0, -6), 0.0)
	arara(Vector3(11, 0, 1.5), 0.0)
	arara(Vector3(-5.5, 0, -9.5), PI * 0.5)
	arara(Vector3(5.5, 0, -9.5), PI * 0.5)
	ponto_interacao(Vector3(-8.2, 0, -2.2), "Araras de roupas", "menu")
	ponto_interacao(Vector3(8.2, 0, -2.2), "Araras de roupas", "menu")
	ponto_interacao(Vector3(0, 0, -7.2), "Coleção nova", "menu")
	# Manequins na vitrine central
	manequim(Vector3(-3.2, 0, 4.5), Color(0.62, 0.2, 0.3))
	manequim(Vector3(0, 0, 5.6), Color(0.12, 0.12, 0.2))
	manequim(Vector3(3.2, 0, 4.5), Color(0.8, 0.66, 0.4))
	ponto_interacao(Vector3(0, 0, 7.6), "Vitrine / provar roupa", "menu")
	# Balcao caixa ao fundo
	balcao(Vector3(0, 0, -12.3), Vector3(8, 1.2, 1.5), Color(0.42, 0.5, 0.62), neon)
	rotulo("CAIXA", Vector3(0, 2.55, -12.9), Color(0.95, 0.85, 0.62), 0.009)
	caixa(self, Vector3(-2.2, 1.62, -12.3), Vector3(0.9, 0.65, 0.08), Color(0.72, 0.84, 0.9), 0.8)
	caixa(self, Vector3(2.4, 1.45, -12.3), Vector3(1.5, 0.3, 0.9), Color(0.88, 0.87, 0.85), 0.08)
	ponto_interacao(Vector3(0, 0, -10.4), "Caixa da loja", "menu")
	# Provadores laterais com cortina e espelho
	for lado in [-1.0, 1.0]:
		caixa(self, Vector3(lado * 16.4, 1.7, 8.5), Vector3(2.2, 3.4, 0.18), Color(0.48, 0.3, 0.5), 0.08)
		caixa(self, Vector3(lado * 15.2, 1.7, 7.2), Vector3(0.18, 3.4, 2.6), Color(0.42, 0.26, 0.46), 0.06)
		caixa(self, Vector3(lado * 17.58, 1.9, 5.2), Vector3(0.1, 3.6, 1.9), Color(0.72, 0.56, 0.34), 0.2, 0.6)
		var espelho := caixa_mat(self, Vector3(lado * 17.5, 1.9, 5.2), Vector3(0.08, 3.4, 1.7), material_vidro(Color(0.82, 0.88, 0.92), 0.35))
		espelho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rotulo("PROVADOR", Vector3(lado * 15.6, 3.8, 8.5), Color(0.95, 0.85, 0.62), 0.0075, 0.0, true)
		sofa(Vector3(lado * 12.5, 0, 9.8), PI, Color(0.4, 0.52, 0.66))
		planta(Vector3(lado * 16, 0, 12))
	ponto_interacao(Vector3(-14.6, 0, 8.2), "Provador", "menu")
	ponto_interacao(Vector3(14.6, 0, 8.2), "Provador", "menu")
	# Prateleiras com pecas dobradas
	for lado in [-1.0, 1.0]:
		for nivel in range(3):
			caixa(self, Vector3(lado * 17.2, 0.8 + float(nivel) * 0.95, -11.5), Vector3(0.9, 0.1, 5.5), Color(0.78, 0.76, 0.74), 0.08, 0.5)
			for i in range(5):
				caixa(self, Vector3(lado * 17.2, 1.05 + float(nivel) * 0.95, -13.6 + float(i) * 1.05), Vector3(0.7, 0.38, 0.85), Color.from_hsv(fmod(float(nivel * 5 + i) * 0.17, 1.0), 0.36, 0.82), 0.05)
	luz(Vector3(0, 6.2, -3), Color(0.95, 0.96, 1), 1.05, 30.0)


func arara(pos: Vector3, rot_y: float) -> void:
	var a := Node3D.new()
	a.position = pos
	a.rotation.y = rot_y
	add_child(a)
	for x in [-2.3, 2.3]:
		cilindro(a, Vector3(x, 1.05, 0), 0.055, 2.1, Color(0.72, 0.7, 0.68), Vector3.ZERO, 0.18)
		caixa(a, Vector3(x, 0.06, 0), Vector3(0.5, 0.12, 1.1), Color(0.32, 0.3, 0.32), 0.05, 0.5)
	cilindro(a, Vector3(0, 2.12, 0), 0.045, 4.8, Color(0.78, 0.76, 0.74), Vector3(0, 0, PI * 0.5), 0.25)
	var cores := [Color(0.28, 0.42, 0.66), Color(0.48, 0.18, 0.24), Color(0.24, 0.2, 0.18), Color(0.42, 0.62, 0.72), Color(0.92, 0.9, 0.86), Color(0.8, 0.64, 0.38), Color(0.3, 0.36, 0.52), Color(0.72, 0.48, 0.58)]
	for i in range(8):
		var x := -2.0 + float(i) * 0.57
		var cor: Color = cores[i % cores.size()]
		cilindro(a, Vector3(x, 2.02, 0), 0.025, 0.3, Color(0.72, 0.7, 0.68))
		var peca := caixa(a, Vector3(x, 1.32, 0), Vector3(0.46, 1.25, 0.16), cor, 0.03)
		peca.rotation.z = sin(float(i) * 2.3) * 0.045
		caixa(a, Vector3(x, 1.78, 0.1), Vector3(0.3, 0.34, 0.05), cor.lightened(0.2), 0.05)
	colisao(pos + Vector3(0, 1.1, 0), Vector3(5.0, 2.2, 1.0) if absf(sin(rot_y)) < 0.5 else Vector3(1.0, 2.2, 5.0))


func manequim(pos: Vector3, cor_roupa: Color) -> void:
	cilindro(self, pos + Vector3(0, 0.08, 0), 0.55, 0.16, Color(0.32, 0.3, 0.32), Vector3.ZERO, 0.08)
	cilindro(self, pos + Vector3(0, 0.55, 0), 0.07, 0.9, Color(0.72, 0.7, 0.68), Vector3.ZERO, 0.18)
	var torso := cilindro(self, pos + Vector3(0, 1.5, 0), 0.3, 0.95, cor_roupa, Vector3.ZERO, 0.05, 0.3)
	torso.scale = Vector3(1.25, 1, 0.72)
	esfera(self, pos + Vector3(0, 2.2, 0), 0.19, Color(0.9, 0.88, 0.86), 0.06)
	cilindro(self, pos + Vector3(0, 2.16, 0), 0.11, 0.25, Color(0.92, 0.9, 0.88))
	caixa(self, pos + Vector3(0, 1.62, -0.34), Vector3(0.3, 0.75, 0.06), Color(0.94, 0.92, 0.88), 0.08)
	colisao(pos + Vector3(0, 1.1, 0), Vector3(1.1, 2.2, 1.1))


# ---------- Concessionaria ----------

func criar_concessionaria() -> void:
	var neon: Color = tema["neon"]
	# Carros em exposicao sobre plataformas
	var exposicao := [
		[Vector3(-10.5, 0, -7.5), 0.5, Color(0.62, 0.1, 0.12), "VETOR GT"],
		[Vector3(10.5, 0, -7.5), -0.5, Color(0.9, 0.88, 0.85), "MARÉ CONVERSÍVEL"],
		[Vector3(-10.5, 0, 3.5), 2.65, Color(0.5, 0.28, 0.62), "NEON ROADSTER X"],
		[Vector3(10.5, 0, 3.5), -2.65, Color(0.88, 0.66, 0.28), "FALCÃO HIPERCARRO"],
	]
	for item in exposicao:
		var pos: Vector3 = item[0]
		cilindro_mat(self, pos + Vector3(0, 0.14, 0), 4.1, 0.28, material_pbr(TEX_MARMORE, Color(0.82, 0.81, 0.79), 4.0, 1.0, 0.0, 0.32))
		torus(self, pos + Vector3(0, 0.3, 0), 4.05, 0.055, Color(0.85, 0.68, 0.38), 0.9, Vector3(PI * 0.5, 0, 0))
		var carro_exp := MODELO_CARRO.instantiate() as Node3D
		carro_exp.position = pos + Vector3(0, 0.3, 0)
		carro_exp.rotation.y = float(item[1])
		add_child(carro_exp)
		aplicar_pintura(carro_exp, item[2])
		rotulo(str(item[3]), pos + Vector3(0, 2.6, 0), Color(0.95, 0.85, 0.62), 0.0075, 0.0, true)
		colisao(pos + Vector3(0, 0.8, 0), Vector3(6.4, 1.6, 6.4))
		var foco := SpotLight3D.new()
		foco.position = pos + Vector3(0, 6.8, 0)
		foco.rotation_degrees = Vector3(-90, 0, 0)
		foco.light_color = Color(1, 0.95, 0.85)
		foco.light_energy = 1.6
		foco.spot_range = 12.0
		foco.spot_angle = 34.0
		foco.spot_attenuation = 1.2
		foco.shadow_blur = 1.6
		add_child(foco)
	ponto_interacao(Vector3(-6.2, 0, -4.2), "Ver catálogo de carros", "menu")
	ponto_interacao(Vector3(6.2, 0, -4.2), "Ver catálogo de carros", "menu")
	ponto_interacao(Vector3(-6.2, 0, 6.8), "Test drive / comprar", "menu")
	ponto_interacao(Vector3(6.2, 0, 6.8), "Test drive / comprar", "menu")
	# Balcao de vendas ao fundo
	balcao(Vector3(0, 0, -12.3), Vector3(9, 1.25, 1.6), Color(0.52, 0.44, 0.36), neon)
	rotulo("VENDAS - TEST DRIVE", Vector3(0, 2.6, -12.9), Color(0.95, 0.85, 0.62), 0.009)
	caixa(self, Vector3(-2.4, 1.7, -12.3), Vector3(1.5, 0.85, 0.08), Color(0.68, 0.8, 0.88), 0.85)
	caixa(self, Vector3(2.4, 1.7, -12.3), Vector3(1.5, 0.85, 0.08), Color(0.92, 0.8, 0.58), 0.8)
	for x in [-3.2, 0.0, 3.2]:
		cadeira(Vector3(x, 0, -10.6), PI, Color(0.3, 0.3, 0.34))
	ponto_interacao(Vector3(0, 0, -10.2), "Balcão de vendas", "menu")
	# Lounge de espera
	sofa(Vector3(-13.5, 0, 10.5), PI, Color(0.38, 0.38, 0.42))
	sofa(Vector3(13.5, 0, 10.5), PI, Color(0.38, 0.38, 0.42))
	mesa_redonda(Vector3(0, 0, 9.8), 0.9, Color(0.42, 0.36, 0.3), Color(0.4, 0.4, 0.44))
	planta(Vector3(-16.2, 0, -12.2), 1.25)
	planta(Vector3(16.2, 0, -12.2), 1.25)
	planta(Vector3(-16.2, 0, 12.2))
	planta(Vector3(16.2, 0, 12.2))
	luz(Vector3(0, 6.4, -1), Color(1, 0.94, 0.86), 1.05, 34.0)


func aplicar_pintura(raiz: Node, cor: Color) -> void:
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var original := mi.mesh.surface_get_material(i)
			if original != null and original.resource_name.split(".")[0] == "Carroceria":
				var m := StandardMaterial3D.new()
				m.albedo_color = cor
				m.metallic = 0.55
				m.metallic_specular = 0.6
				m.roughness = 0.32
				m.clearcoat_enabled = true
				m.clearcoat = 0.55
				m.clearcoat_roughness = 0.22
				mi.set_surface_override_material(i, m)


# ---------- Hotel ----------

func criar_hotel() -> void:
	var neon: Color = tema["neon"]
	# Recepcao ao fundo com parede de chaves
	balcao(Vector3(0, 0, -11.8), Vector3(11, 1.3, 1.8), Color(0.42, 0.5, 0.46), neon)
	rotulo("RECEPÇÃO", Vector3(0, 3.0, -13.2), Color(0.95, 0.85, 0.62), 0.011)
	for linha in range(3):
		for i in range(10):
			caixa(self, Vector3(-4.5 + float(i) * 1.0, 3.9 + float(linha) * 0.75, -13.65), Vector3(0.62, 0.5, 0.08), Color.from_hsv(fmod(float(linha * 10 + i) * 0.09, 1.0), 0.3, 0.85), 0.45)
	caixa(self, Vector3(-3.4, 1.78, -11.8), Vector3(1.3, 0.75, 0.08), Color(0.72, 0.85, 0.84), 0.8)
	esfera(self, Vector3(3.2, 1.5, -11.5), 0.16, Color(0.85, 0.68, 0.38), 0.7, 0.85)
	planta(Vector3(-7.6, 0, -12.2), 1.3)
	planta(Vector3(7.6, 0, -12.2), 1.3)
	ponto_interacao(Vector3(0, 0, -9.6), "Recepção: descansar / trabalhar", "menu")
	# Elevadores laterais
	for lado in [-1.0, 1.0]:
		caixa_mat(self, Vector3(lado * 16.9, 2.5, -6), Vector3(0.35, 5.0, 4.6), material_pbr(TEX_METAL, Color(0.78, 0.77, 0.75), 1.0, 2.0, 0.8, 0.38))
		caixa(self, Vector3(lado * 16.68, 2.3, -6), Vector3(0.1, 4.4, 0.14), Color(0.15, 0.15, 0.22), 0.4, 0.7)
		caixa(self, Vector3(lado * 16.68, 5.25, -6), Vector3(0.1, 0.34, 1.5), Color(0.85, 0.68, 0.38), 0.9)
		rotulo("ELEVADOR", Vector3(lado * 15.9, 5.85, -6), Color(0.95, 0.85, 0.62), 0.0075, 0.0, true)
		esfera(self, Vector3(lado * 16.55, 2.5, -3.6), 0.1, Color(0.85, 0.68, 0.38), 0.9)
	ponto_interacao(Vector3(-15.2, 0, -6), "Elevador / suítes", "menu")
	ponto_interacao(Vector3(15.2, 0, -6), "Elevador / suítes", "menu")
	# Lounge com sofas, mesas e lareira neon
	sofa(Vector3(-8.5, 0, 0.5), PI * 0.5, Color(0.36, 0.52, 0.48))
	sofa(Vector3(8.5, 0, 0.5), -PI * 0.5, Color(0.36, 0.52, 0.48))
	sofa(Vector3(0, 0, 6.8), PI, Color(0.42, 0.58, 0.52))
	mesa_redonda(Vector3(0, 0, 1.2), 1.15, Color(0.88, 0.86, 0.82), Color(0.4, 0.52, 0.48))
	garrafas(Vector3(0, 0.92, 1.2), 3, 0.45)
	caixa(self, Vector3(0, 1.15, -6.5), Vector3(5.2, 2.3, 0.7), Color(0.36, 0.3, 0.28), 0.05)
	caixa(self, Vector3(0, 1.0, -6.08), Vector3(4.2, 1.35, 0.1), Color(0.92, 0.58, 0.3), 1.15)
	for i in range(7):
		esfera(self, Vector3(-1.8 + float(i) * 0.6, 0.72 + sin(float(i) * 1.7) * 0.22, -5.95), 0.22, Color(0.95, 0.62, 0.3), 1.6)
	colisao(Vector3(0, 1.1, -6.5), Vector3(5.4, 2.2, 1.0))
	luz(Vector3(0, 1.6, -5.2), Color(1, 0.68, 0.4), 0.95, 12.0)
	ponto_interacao(Vector3(0, 0, 3.6), "Lounge do hotel", "menu")
	planta(Vector3(-15.8, 0, 11.8), 1.15)
	planta(Vector3(15.8, 0, 11.8), 1.15)
	planta(Vector3(-15.8, 0, 4.5))
	planta(Vector3(15.8, 0, 4.5))
	luz(Vector3(0, 6.2, 2), Color(1, 0.9, 0.76), 1.0, 32.0)


# ---------- Boate ----------

func criar_boate() -> void:
	var neon: Color = tema["neon"]
	# Pista de danca com placas luminosas
	for ix in range(6):
		for iz in range(6):
			var cor := Color.from_hsv(fmod(float(ix * 6 + iz) * 0.13, 1.0), 0.62, 0.82)
			var placa := caixa(self, Vector3(-5.0 + float(ix) * 2.0, 0.07, -3.5 + float(iz) * 2.0), Vector3(1.82, 0.1, 1.82), cor, 0.85)
			luzes_pulsantes.append({"no": placa, "fase": float(ix + iz) * 0.7, "cor": cor})
	ponto_interacao(Vector3(0, 0, 8.6), "Pista de dança", "menu")
	# Palco e cabine do DJ ao fundo
	caixa(self, Vector3(0, 0.45, -11.3), Vector3(15, 0.9, 4.6), Color(0.2, 0.16, 0.3), 0.12)
	caixa(self, Vector3(0, 0.95, -9.05), Vector3(15, 0.09, 0.12), neon, 1.1)
	colisao(Vector3(0, 0.8, -11.3), Vector3(15, 1.6, 4.6))
	balcao(Vector3(0, 0.9, -11.6), Vector3(5.2, 1.25, 1.3), Color(0.34, 0.26, 0.48), neon)
	rotulo("DJ ECLIPSE", Vector3(0, 4.35, -13.4), neon, 0.014)
	for lado in [-1.0, 1.0]:
		var disco := cilindro(self, Vector3(lado * 1.35, 2.32, -11.6), 0.52, 0.07, Color(0.14, 0.13, 0.18), Vector3.ZERO, 0.35)
		disco.rotation.x = 0.12
		cilindro(self, Vector3(lado * 1.35, 2.38, -11.6), 0.16, 0.05, neon, Vector3.ZERO, 0.95)
		# Caixas de som empilhadas
		for nivel in range(3):
			caixa(self, Vector3(lado * 6.3, 1.45 + float(nivel) * 1.25, -11.8), Vector3(1.7, 1.2, 1.3), Color(0.16, 0.15, 0.2), 0.08)
			cilindro(self, Vector3(lado * 6.3, 1.45 + float(nivel) * 1.25, -11.1), 0.42, 0.12, Color(0.36, 0.32, 0.48), Vector3(PI * 0.5, 0, 0), 0.45)
	ponto_interacao(Vector3(0, 0, -8.2), "Palco / ser DJ", "menu")
	# Globo espelhado e feixes de luz
	esfera(self, Vector3(0, 5.9, 0.5), 0.85, Color(0.82, 0.84, 0.9), 0.9, 0.9)
	cilindro(self, Vector3(0, 6.95, 0.5), 0.04, 1.3, Color(0.62, 0.62, 0.66))
	for i in range(4):
		var cor_luz := Color.from_hsv(float(i) * 0.25, 0.68, 0.92)
		var l := luz(Vector3(-9.0 + float(i) * 6.0, 6.3, -5.0 + float(i % 2) * 9.0), cor_luz, 1.15, 24.0)
		luzes_pulsantes.append({"luz": l, "fase": float(i) * 1.6, "cor": cor_luz})
	# Bar lateral esquerdo
	balcao(Vector3(-15.2, 0, 3.5), Vector3(2.2, 1.3, 11), Color(0.36, 0.28, 0.5), neon)
	garrafas(Vector3(-15.6, 1.5, 3.5), 1, 1.0)
	for i in range(7):
		garrafas(Vector3(-15.7, 1.5, -0.5 + float(i) * 1.35), 1, 1.0)
		banqueta(Vector3(-13.4, 0, -0.5 + float(i) * 1.35), Color(0.46, 0.34, 0.62))
	rotulo("BAR", Vector3(-16.8, 3.55, 3.5), neon, 0.01, 90.0)
	ponto_interacao(Vector3(-12.6, 0, 3.5), "Bar da boate", "menu")
	# Camarotes VIP do lado direito
	for i in range(3):
		var z := -2.5 + float(i) * 5.2
		sofa(Vector3(14.8, 0, z), -PI * 0.5, Color(0.4, 0.28, 0.52))
		mesa_redonda(Vector3(12.2, 0, z), 0.72, Color(0.3, 0.26, 0.4), Color(0.44, 0.34, 0.58))
		garrafas(Vector3(12.2, 0.92, z), 2, 0.4)
	rotulo("VIP", Vector3(16.8, 4.15, 2.7), Color(0.95, 0.82, 0.52), 0.011, -90.0)
	ponto_interacao(Vector3(11.2, 0, 2.7), "Mesa VIP", "menu")
	planta(Vector3(-16, 0, 12), 0.95)
	planta(Vector3(16, 0, 12), 0.95)


# ---------- Restaurante ----------

func criar_restaurante() -> void:
	var neon: Color = tema["neon"]
	# v28: restaurante claro do conceito v26 - mesas postas, booths vinho,
	# pendentes dourados e janeloes com luz de dia. Poucas luzes reais:
	# o resto e emissao (vela/pendente), fundido na web.
	var posicoes := [Vector3(-10.5, 0, -5.5), Vector3(-3.6, 0, -5.8), Vector3(3.6, 0, -5.8), Vector3(10.5, 0, -5.5),
		Vector3(-10.5, 0, 2.2), Vector3(10.5, 0, 2.2), Vector3(-6.8, 0, 7.8), Vector3(6.8, 0, 7.8)]
	for pos in posicoes:
		mesa_redonda(pos, 1.35, Color(0.94, 0.92, 0.88), Color(0.5, 0.36, 0.28), true)
		for i in range(4):
			var ang := float(i) * TAU / 4.0 + 0.4
			var dir_lugar := Vector3(cos(ang), 0, sin(ang))
			var lado_lugar := Vector3(-sin(ang), 0, cos(ang))
			# Prato raso + prato fundo + guardanapo vinho
			cilindro(self, pos + dir_lugar * 0.82 + Vector3(0, 1.09, 0), 0.28, 0.035, Color(0.96, 0.95, 0.92), Vector3.ZERO, 0.08)
			cilindro(self, pos + dir_lugar * 0.82 + Vector3(0, 1.13, 0), 0.19, 0.045, Color(0.92, 0.9, 0.86), Vector3.ZERO, 0.08)
			var guardanapo := caixa(self, pos + dir_lugar * 0.82 + Vector3(0, 1.17, 0), Vector3(0.2, 0.03, 0.2), Color(0.48, 0.16, 0.2))
			guardanapo.rotation.y = -ang + 0.6
			# Talheres dos dois lados do prato
			for sinal_talher in [-1.0, 1.0]:
				var talher := caixa(self, pos + dir_lugar * 0.82 + lado_lugar * sinal_talher * 0.36 + Vector3(0, 1.09, 0), Vector3(0.035, 0.018, 0.3), Color(0.78, 0.77, 0.75), 0.25, 0.9)
				talher.rotation.y = -ang
			# Taca de vinho (haste + bojo de vidro)
			var pos_taca: Vector3 = pos + dir_lugar * 0.52 + lado_lugar * 0.3
			cilindro(self, pos_taca + Vector3(0, 1.14, 0), 0.018, 0.13, Color(0.85, 0.88, 0.9), Vector3.ZERO, 0.4)
			var bojo := esfera(self, pos_taca + Vector3(0, 1.27, 0), 0.075, Color(0.55, 0.2, 0.26), 0.35)
			bojo.scale = Vector3(1.0, 1.25, 1.0)
		# Centro: vela em suporte dourado + vasinho com flores
		cilindro(self, pos + Vector3(-0.3, 1.12, -0.18), 0.11, 0.05, Color(0.78, 0.62, 0.36), Vector3.ZERO, 0.4)
		cilindro(self, pos + Vector3(-0.3, 1.24, -0.18), 0.055, 0.2, Color(0.94, 0.9, 0.84), Vector3.ZERO, 0.25)
		esfera(self, pos + Vector3(-0.3, 1.42, -0.18), 0.065, Color(1, 0.76, 0.42), 2.0)
		cilindro(self, pos + Vector3(0.3, 1.2, 0.16), 0.07, 0.26, Color(0.45, 0.58, 0.52), Vector3.ZERO, 0.2, 0.05)
		esfera(self, pos + Vector3(0.3, 1.45, 0.16), 0.12, Color(0.82, 0.52, 0.58), 0.35)
		esfera(self, pos + Vector3(0.2, 1.52, 0.1), 0.09, Color(0.92, 0.78, 0.72), 0.35)
		esfera(self, pos + Vector3(0.4, 1.5, 0.24), 0.08, Color(0.72, 0.34, 0.4), 0.35)
		var folha_centro := esfera(self, pos + Vector3(0.3, 1.36, 0.16), 0.13, Color(0.28, 0.46, 0.3), 0.08)
		folha_centro.scale = Vector3(1.3, 0.55, 1.3)
	# So duas luzes quentes reais sobre o salao (velas/pendentes sao emissao)
	luz(Vector3(-5.5, 3.4, -2.0), Color(1, 0.82, 0.58), 0.85, 17.0)
	luz(Vector3(5.5, 3.4, 3.5), Color(1, 0.82, 0.58), 0.85, 17.0)
	ponto_interacao(Vector3(-3.6, 0, -2.9), "Mesa: jantar", "menu")
	ponto_interacao(Vector3(3.6, 0, -2.9), "Mesa: jantar", "menu")
	ponto_interacao(Vector3(0, 0, 5.2), "Salão do restaurante", "menu")
	# Balcao e janela da cozinha ao fundo, com menu do chef ao lado
	balcao(Vector3(0, 0, -12.2), Vector3(13, 1.3, 1.7), Color(0.52, 0.4, 0.32), neon)
	caixa(self, Vector3(0, 3.6, -13.72), Vector3(10.9, 2.7, 0.12), Color(0.45, 0.34, 0.24))
	caixa(self, Vector3(0, 3.6, -13.64), Vector3(10.5, 2.5, 0.1), Color(0.98, 0.84, 0.62), 0.8)
	for i in range(6):
		caixa(self, Vector3(-4.4 + float(i) * 1.75, 3.6, -13.56), Vector3(0.13, 2.5, 0.08), Color(0.45, 0.34, 0.24))
	for i_lamp_cozinha in range(4):
		cilindro(self, Vector3(-3.9 + float(i_lamp_cozinha) * 2.6, 4.55, -13.5), 0.3, 0.22, Color(0.78, 0.62, 0.36), Vector3.ZERO, 0.5, 0.12)
		esfera(self, Vector3(-3.9 + float(i_lamp_cozinha) * 2.6, 4.36, -13.5), 0.13, Color(1, 0.88, 0.64), 1.5)
	rotulo("COZINHA DO CHEF", Vector3(0, 5.35, -13.5), Color(0.95, 0.82, 0.55), 0.01)
	for lado_menu in [-1.0, 1.0]:
		caixa(self, Vector3(lado_menu * 8.6, 3.5, -13.68), Vector3(3.4, 2.6, 0.12), Color(0.72, 0.56, 0.34), 0.2, 0.5)
		caixa(self, Vector3(lado_menu * 8.6, 3.5, -13.6), Vector3(3.1, 2.3, 0.08), Color(0.22, 0.2, 0.2), 0.06)
		for linha_menu in range(5):
			caixa(self, Vector3(lado_menu * 8.6, 4.25 - float(linha_menu) * 0.38, -13.54), Vector3(2.3 - float(linha_menu % 2) * 0.6, 0.07, 0.04), Color(0.9, 0.82, 0.64), 0.45)
	garrafas(Vector3(-4.2, 1.5, -12.35), 6, 0.62)
	garrafas(Vector3(4.2, 1.5, -12.35), 6, 0.62)
	for x in [-4.5, -1.5, 1.5, 4.5]:
		banqueta(Vector3(x, 0, -10.5), Color(0.52, 0.2, 0.22))
	ponto_interacao(Vector3(0, 0, -10.1), "Balcão / trabalhar de garçom", "menu")
	# Adega lateral e recepcao de reservas
	caixa(self, Vector3(-17.35, 2.1, -3), Vector3(0.5, 4.2, 8.8), Color(0.4, 0.3, 0.22))
	for nivel in range(4):
		caixa(self, Vector3(-17.05, 0.7 + float(nivel) * 0.95, -3), Vector3(0.75, 0.09, 8.5), Color(0.5, 0.38, 0.27))
		for i in range(8):
			cilindro(self, Vector3(-17.05, 1.06 + float(nivel) * 0.95, -6.6 + float(i) * 1.02), 0.12, 0.68, Color(0.3, 0.16, 0.2), Vector3(PI * 0.5, 0, 0), 0.18)
			cilindro(self, Vector3(-17.05, 1.06 + float(nivel) * 0.95, -6.6 + float(i) * 1.02), 0.125, 0.2, Color(0.9, 0.85, 0.76), Vector3(PI * 0.5, 0, 0), 0.06)
	rotulo("ADEGA", Vector3(-16.7, 4.75, -3), Color(0.95, 0.82, 0.55), 0.009, 90.0)
	balcao(Vector3(13.8, 0, 9.8), Vector3(4.6, 1.25, 1.5), Color(0.54, 0.42, 0.34), neon)
	rotulo("RESERVAS", Vector3(13.8, 2.55, 10.9), Color(0.95, 0.82, 0.55), 0.0085, 180.0)
	ponto_interacao(Vector3(13.8, 0, 7.9), "Reservas", "menu")
	sofa(Vector3(-13.5, 0, 10.2), PI, Color(0.5, 0.24, 0.26))
	planta(Vector3(-16.2, 0, 12.2), 1.1)
	planta(Vector3(16.2, 0, -12.2), 1.2)
	planta(Vector3(-16.2, 0, -12.2), 1.2)
	planta(Vector3(16.2, 0, 12.2), 1.05)
	# Booths vinho capitone junto aos janeloes
	for z_booth in [-7.5, -1.5, 4.5]:
		for lado_booth in [-1.0, 1.0]:
			var pos_booth := Vector3(lado_booth * 15.2, 0, z_booth)
			caixa(self, pos_booth + Vector3(0, 0.18, 0), Vector3(1.7, 0.36, 4.8), Color(0.36, 0.27, 0.2))
			caixa(self, pos_booth + Vector3(0, 0.58, 0), Vector3(1.5, 0.5, 4.6), Color(0.46, 0.15, 0.18))
			caixa(self, pos_booth + Vector3(lado_booth * 0.82, 1.3, 0), Vector3(0.48, 1.85, 4.6), Color(0.42, 0.13, 0.16))
			cilindro(self, pos_booth + Vector3(lado_booth * 0.82, 2.28, 0), 0.26, 4.6, Color(0.46, 0.15, 0.18), Vector3(PI * 0.5, 0, 0))
			# Capitone: botoes em duas fileiras + costuras verticais
			for dz_botao in [-1.8, -0.9, 0.0, 0.9, 1.8]:
				for y_botao in [1.15, 1.72]:
					esfera(self, pos_booth + Vector3(lado_booth * 0.56, y_botao, dz_botao), 0.06, Color(0.3, 0.09, 0.11))
				caixa(self, pos_booth + Vector3(lado_booth * 0.57, 1.32, dz_botao + 0.45), Vector3(0.04, 1.7, 0.045), Color(0.34, 0.1, 0.13))
			# Mesa do booth: tampo madeira, caminho de mesa, lugares e vela
			caixa(self, pos_booth + Vector3(-lado_booth * 1.7, 0.8, 0), Vector3(1.7, 0.09, 3.4), Color(0.48, 0.36, 0.26))
			caixa(self, pos_booth + Vector3(-lado_booth * 1.7, 0.86, 0), Vector3(0.72, 0.03, 3.3), Color(0.94, 0.92, 0.88))
			cilindro(self, pos_booth + Vector3(-lado_booth * 1.7, 0.38, 0), 0.12, 0.76, Color(0.36, 0.3, 0.26))
			cilindro(self, pos_booth + Vector3(-lado_booth * 1.7, 0.95, 0), 0.09, 0.14, Color(0.94, 0.9, 0.84), Vector3.ZERO, 0.25)
			esfera(self, pos_booth + Vector3(-lado_booth * 1.7, 1.09, 0), 0.06, Color(1, 0.76, 0.42), 2.0)
			for dz_prato in [-1.1, 1.1]:
				cilindro(self, pos_booth + Vector3(-lado_booth * 1.45, 0.88, dz_prato), 0.26, 0.035, Color(0.96, 0.95, 0.92), Vector3.ZERO, 0.08)
				cilindro(self, pos_booth + Vector3(-lado_booth * 1.95, 0.88, dz_prato), 0.26, 0.035, Color(0.96, 0.95, 0.92), Vector3.ZERO, 0.08)
				cilindro(self, pos_booth + Vector3(-lado_booth * 1.7, 0.95, dz_prato + 0.34), 0.05, 0.16, Color(0.82, 0.88, 0.92), Vector3.ZERO, 0.45)
				caixa(self, pos_booth + Vector3(-lado_booth * 1.45, 0.9, dz_prato), Vector3(0.18, 0.03, 0.18), Color(0.48, 0.16, 0.2))
			colisao(pos_booth + Vector3(0, 0.8, 0), Vector3(2.2, 1.6, 4.8))
	# Janeloes com luz de dia: vidro claro, montantes bronze, floreiras
	for lado_janela in [-1.0, 1.0]:
		var janelao := caixa_mat(self, Vector3(lado_janela * (LARGURA * 0.5 - 0.09), 3.9, 0), Vector3(0.06, 5.6, 22), material_vidro(Color(0.82, 0.89, 0.95), 0.6))
		janelao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i_montante in range(7):
			caixa(self, Vector3(lado_janela * (LARGURA * 0.5 - 0.17), 3.9, -10.5 + float(i_montante) * 3.5), Vector3(0.15, 5.8, 0.2), Color(0.62, 0.5, 0.34), 0.15, 0.6)
		caixa(self, Vector3(lado_janela * (LARGURA * 0.5 - 0.17), 3.9, 0), Vector3(0.14, 0.16, 22), Color(0.62, 0.5, 0.34), 0.15, 0.6)
		caixa(self, Vector3(lado_janela * (LARGURA * 0.5 - 0.22), 1.02, 0), Vector3(0.42, 0.22, 21), Color(0.5, 0.4, 0.3))
		for i_floreira in range(9):
			var verde := esfera(self, Vector3(lado_janela * (LARGURA * 0.5 - 0.25), 1.3, -9.6 + float(i_floreira) * 2.4), 0.42, Color(0.28, 0.46, 0.3), 0.06)
			verde.scale = Vector3(0.8, 0.65, 1.25)
		luz(Vector3(lado_janela * 13.0, 4.6, 0), Color(0.88, 0.93, 1), 0.95, 22.0)
	# Pendentes dourados sobre as mesas (emissao; sem luz real extra)
	for x_pendente in [-8.0, 0.0, 8.0]:
		for z_pendente in [-5.0, 3.0]:
			cilindro(self, Vector3(x_pendente, ALTURA - 0.75, z_pendente), 0.028, 1.5, Color(0.45, 0.36, 0.24))
			cilindro(self, Vector3(x_pendente, ALTURA - 1.62, z_pendente), 0.52, 0.4, Color(0.8, 0.63, 0.34), Vector3.ZERO, 0.5, 0.18)
			cilindro(self, Vector3(x_pendente, ALTURA - 1.84, z_pendente), 0.4, 0.06, Color(1, 0.89, 0.66), Vector3.ZERO, 1.7)
			esfera(self, Vector3(x_pendente, ALTURA - 1.98, z_pendente), 0.17, Color(1, 0.9, 0.7), 1.9)

# ---------- Protagonista (mesmo da cidade) ----------

# ---------- Casa do jogador: moradia caminhavel estilo Sims ----------
func criar_casa() -> void:
	var neon: Color = tema["neon"]
	var nivel_casa: int = int({"rua": 0, "quarto_barato": 1, "hotel": 1, "apartamento": 2, "cobertura": 3}.get(EstadoJogo.moradia, 1))
	# Quarto: cama (melhor se comprou cama_boa)
	var cor_cama := Color(0.62, 0.34, 0.44) if bool(EstadoJogo.moveis_casa.get("cama_boa", false)) else Color(0.52, 0.54, 0.62)
	caixa(self, Vector3(-12.5, 0.45, -9.5), Vector3(4.6, 0.9, 6.4), Color(0.42, 0.34, 0.3))
	caixa(self, Vector3(-12.5, 0.95, -9.5), Vector3(4.2, 0.35, 6.0), cor_cama)
	caixa(self, Vector3(-12.5, 1.16, -8.2), Vector3(4.25, 0.1, 3.4), cor_cama.lightened(0.18))
	caixa(self, Vector3(-13.6, 1.18, -11.9), Vector3(1.5, 0.22, 1.0), Color(0.94, 0.92, 0.88))
	caixa(self, Vector3(-11.4, 1.18, -11.9), Vector3(1.5, 0.22, 1.0), Color(0.94, 0.92, 0.88))
	caixa(self, Vector3(-12.5, 1.15, -12.0), Vector3(3.4, 0.3, 1.2), Color(0.95, 0.93, 0.9))
	caixa(self, Vector3(-12.5, 1.6, -12.9), Vector3(4.6, 2.6, 0.35), Color(0.48, 0.38, 0.34), 0.03)
	colisao(Vector3(-12.5, 0.8, -9.5), Vector3(4.8, 1.6, 6.6))
	rotulo("QUARTO", Vector3(-12.5, 3.55, -12.6), Color(0.95, 0.85, 0.62), 0.009)
	ponto_interacao(Vector3(-9.2, 0, -9.5), "Dormir em casa (acorda 08:00)", "casa_dormir_casa")
	# Banheiro: chuveiro
	caixa(self, Vector3(-15.8, 0.15, -2.0), Vector3(3.4, 0.3, 3.4), Color(0.8, 0.85, 0.86), 0.06)
	var box_vidro := caixa_mat(self, Vector3(-15.8, 1.9, -2.0), Vector3(3.2, 3.8, 3.2), material_vidro(Color(0.72, 0.85, 0.9), 0.3))
	box_vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cilindro(self, Vector3(-15.8, 3.7, -2.0), 0.55, 0.18, Color(0.82, 0.82, 0.84), Vector3.ZERO, 0.4)
	if bool(EstadoJogo.moveis_casa.get("chuveiro_bom", false)):
		caixa(self, Vector3(-15.8, 4.15, -2.0), Vector3(2.6, 0.12, 0.14), Color(0.85, 0.68, 0.38), 0.9)
	rotulo("BANHEIRO", Vector3(-15.8, 4.65, -2.0), Color(0.95, 0.85, 0.62), 0.009)
	ponto_interacao(Vector3(-13.2, 0, -2.0), "Tomar banho em casa", "casa_banho_casa")
	# Sala: sofa + TV
	sofa(Vector3(0, 0, 2.5), 3.14, Color(0.52, 0.38, 0.5) if bool(EstadoJogo.moveis_casa.get("sofa", false)) else Color(0.48, 0.48, 0.52))
	caixa(self, Vector3(0, 2.5, -3.52), Vector3(5.3, 3.0, 0.18), Color(0.18, 0.17, 0.2), 0.05)
	var tela := caixa(self, Vector3(0, 2.5, -3.4), Vector3(5.0, 2.7, 0.16), Color(0.34, 0.5, 0.68), 0.8 if bool(EstadoJogo.moveis_casa.get("tv_games", false)) else 0.45)
	tela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	caixa(self, Vector3(0, 0.55, -3.4), Vector3(7.0, 1.1, 0.9), Color(0.42, 0.34, 0.3))
	rotulo("SALA", Vector3(0, 4.95, -3.4), Color(0.95, 0.85, 0.62), 0.009)
	ponto_interacao(Vector3(0, 0, 0.4), "TV / games no sofá", "casa_tv_casa")
	ponto_interacao(Vector3(-3.6, 0, 5.2), "Receber visita", "casa_visita")
	# Cozinha / jantar
	balcao(Vector3(12.5, 0, -10.6), Vector3(9.0, 1.15, 1.6), Color(0.5, 0.44, 0.4), neon)
	for i in range(4):
		caixa(self, Vector3(9.4 + float(i) * 2.1, 3.1, -11.9), Vector3(1.8, 1.7, 0.5), Color(0.58, 0.52, 0.5), 0.05)
	mesa_redonda(Vector3(11.5, 0, -5.5), 1.7, Color(0.92, 0.89, 0.84), Color(0.52, 0.4, 0.48), true)
	rotulo("COZINHA", Vector3(12.5, 4.55, -11.6), Color(0.95, 0.85, 0.62), 0.009)
	ponto_interacao(Vector3(12.5, 0, -8.6), "Cozinhar em casa ($40)", "casa_cozinhar")
	# Bar (se comprou) ou cantinho da festa
	if bool(EstadoJogo.moveis_casa.get("bar_casa", false)):
		balcao(Vector3(14.8, 0, 3.5), Vector3(1.6, 1.15, 7.0), Color(0.42, 0.32, 0.34), Color(0.9, 0.68, 0.4))
		garrafas(Vector3(14.8, 1.35, 3.5), 5, 0.28)
		rotulo("BAR", Vector3(14.8, 3.35, 3.5), Color(0.95, 0.82, 0.55), 0.009)
	ponto_interacao(Vector3(11.8, 0, 3.5), "Dar festa em casa ($400)", "casa_festa_casa")
	ponto_interacao(Vector3(-6.5, 0, 7.5), "Limpar a casa", "casa_limpar")
	# Jacuzzi da cobertura
	if bool(EstadoJogo.moveis_casa.get("jacuzzi", false)):
		cilindro(self, Vector3(-13.5, 0.65, 8.5), 2.6, 1.3, Color(0.84, 0.84, 0.86), Vector3.ZERO, 0.08)
		var agua := cilindro(self, Vector3(-13.5, 1.32, 8.5), 2.25, 0.12, Color(0.45, 0.72, 0.85), Vector3.ZERO, 0.9)
		agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rotulo("JACUZZI", Vector3(-13.5, 3.15, 8.5), Color(0.8, 0.9, 0.95), 0.009)
		ponto_interacao(Vector3(-10.2, 0, 8.5), "Jacuzzi com vista", "casa_jacuzzi")
	elif int(nivel_casa) >= 3:
		rotulo("ESPAÇO DA JACUZZI ($3.500 no celular)", Vector3(-13.5, 2.2, 8.5), Color(0.82, 0.86, 0.9), 0.0075)
	# Janela panoramica da cobertura/apartamento
	if int(nivel_casa) >= 2:
		var janela := caixa_mat(self, Vector3(0, 3.8, -PROFUNDIDADE * 0.5 + 0.18), Vector3(20, 4.6, 0.1), material_vidro(Color(0.62, 0.74, 0.9), 0.45))
		janela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Parceiro(a) morando junto: presente de manha/noite (e na foto, sempre)
	var parceiro := EstadoJogo.parceiro_atual()
	if parceiro != "" and str(EstadoJogo.relacionamento(parceiro)["status"]) in ["morando", "noivado", "casado"]:
		var no_parceiro := Node3D.new()
		add_child(no_parceiro)
		var eh_mulher := parceiro not in ["rafael", "diego"]
		var modelo_parceiro := (MODELO_PEDESTRE_MULHER if eh_mulher else MODELO_PEDESTRE_HOMEM).instantiate() as Node3D
		no_parceiro.add_child(modelo_parceiro)
		EstadoJogo.aplicar_detalhe_visual(modelo_parceiro)
		tingir_cliente(modelo_parceiro, Color(0.78, 0.52, 0.6) if eh_mulher else Color(0.42, 0.54, 0.74))
		no_parceiro.global_position = Vector3(3.4, 0.11, -0.6)
		no_parceiro.rotation.y = -0.7
		var rot_parceiro := Label3D.new()
		rot_parceiro.text = EstadoJogo.nome_personagem(parceiro).to_upper()
		rot_parceiro.font_size = 96
		rot_parceiro.pixel_size = 0.0027
		rot_parceiro.modulate = Color(0.96, 0.86, 0.68)
		rot_parceiro.outline_size = 10
		rot_parceiro.outline_modulate = Color.BLACK
		rot_parceiro.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rot_parceiro.position = Vector3(0, 2.25, 0)
		no_parceiro.add_child(rot_parceiro)
		ponto_interacao(Vector3(3.4, 0, 1.2), "Café com " + EstadoJogo.nome_personagem(parceiro), "parceiro_casa")
	# Festa acontecendo: convidados andando pela sala
	if EstadoJogo.festa_casa_ativa:
		criar_convidados_festa_casa()


func criar_convidados_festa_casa() -> void:
	var rotas_festa := [
		[Vector3(-6, 0, 6), Vector3(6, 0, 6), Vector3(6, 0, -1), Vector3(-6, 0, -1)],
		[Vector3(8, 0, -4), Vector3(8, 0, 7), Vector3(-3, 0, 7), Vector3(-3, 0, -4)],
		[Vector3(-9, 0, 0), Vector3(0, 0, 8), Vector3(9, 0, 0), Vector3(0, 0, -6)],
		[Vector3(3, 0, 8.5), Vector3(-8, 0, 8.5), Vector3(-8, 0, 2), Vector3(3, 0, 2)],
		[Vector3(12, 0, 6), Vector3(4, 0, -7), Vector3(-5, 0, 5), Vector3(12, 0, -2)],
	]
	var cores_festa := [Color(0.78, 0.42, 0.5), Color(0.45, 0.62, 0.85), Color(0.88, 0.76, 0.48), Color(0.52, 0.76, 0.58), Color(0.7, 0.56, 0.85)]
	for i in range(rotas_festa.size()):
		var no := Node3D.new()
		add_child(no)
		var modelo_convidado := (MODELO_PEDESTRE_MULHER if i % 2 == 1 else MODELO_PEDESTRE_HOMEM).instantiate() as Node3D
		modelo_convidado.scale = Vector3.ONE * (0.96 + float(i) * 0.025)
		no.add_child(modelo_convidado)
		EstadoJogo.aplicar_detalhe_visual(modelo_convidado)
		tingir_cliente(modelo_convidado, cores_festa[i])
		var rota: Array = rotas_festa[i]
		no.global_position = rota[0]
		clientes.append({"no": no, "rota": rota, "idx": 1, "pausa": float(i) * 1.3,
			"velocidade": 1.25 + float(i) * 0.1, "anim": criar_animador_cliente(modelo_convidado)})
	# Luzes de festa pulsantes
	for pos_luz in [Vector3(-7, 5.5, 2), Vector3(7, 5.5, 2), Vector3(0, 5.8, 8)]:
		var luz_festa := OmniLight3D.new()
		luz_festa.position = pos_luz
		luz_festa.light_energy = 1.1
		luz_festa.omni_range = 16.0
		add_child(luz_festa)
		luzes_pulsantes.append({"luz": luz_festa, "fase": randf() * 6.0})
	rotulo("FESTA EM CASA", Vector3(0, 6.35, 6.5), Color(0.95, 0.82, 0.6), 0.012)



func criar_personagem() -> void:
	jogador = CharacterBody3D.new()
	jogador.position = Vector3(0, 0.05, 9.4)
	add_child(jogador)
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.36
	capsula.height = 1.84
	forma.shape = capsula
	forma.position = Vector3(0, 0.98, 0)
	jogador.add_child(forma)
	modelo = (MODELO_PARCEIRA if str(EstadoJogo.aparencia_atual()["corpo"]) == "feminino" else MODELO_PERSONAGEM).instantiate() as Node3D
	modelo.rotation.y = PI
	jogador.add_child(modelo)
	EstadoJogo.aplicar_aparencia(modelo, EstadoJogo.cor_roupa)
	var esqueletos := modelo.find_children("*", "Skeleton3D", true, false)
	if not esqueletos.is_empty():
		esqueleto = esqueletos[0] as Skeleton3D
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
	luz_personagem.light_color = Color(1.0, 0.9, 0.8)
	luz_personagem.light_energy = 0.85
	luz_personagem.omni_range = 6.0
	luz_personagem.omni_attenuation = 1.2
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
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var original := mi.mesh.surface_get_material(i)
			if original != null and original.resource_name == "Terno":
				var m := original.duplicate() as BaseMaterial3D
				if m != null:
					m.albedo_color = Color(pow(cor.r, 1.6) * 1.15, pow(cor.g, 1.6) * 1.15, pow(cor.b, 1.6) * 1.15)
					mi.set_surface_override_material(i, m)


func animar_andar(delta: float, andando: bool) -> void:
	if esqueleto == null:
		return
	amplitude_andar = lerpf(amplitude_andar, 1.0 if andando else 0.0, clampf(delta * 7.0, 0.0, 1.0))
	var a := amplitude_andar
	var s := sin(passo)
	var desejados: Dictionary = {}
	var movimentos := [
		["pelvis", Vector3(0, 0, 1), s * 0.055 * a],
		["spine_01", Vector3(0, 1, 0), s * 0.05 * a, Vector3(1, 0, 0), 0.04 * a],
		["spine_02", Vector3(0, 1, 0), s * 0.10 * a],
		["spine_03", Vector3(0, 1, 0), s * 0.08 * a],
		["neck_01", Vector3(0, 1, 0), -s * 0.04 * a],
		["head", Vector3(0, 1, 0), -s * 0.06 * a + sin(tempo * 0.45) * 0.05 * (1.0 - a) + (sin(tempo * 1.15) * 0.045 if menu_aberto != null else 0.0)],
		["thigh_l", Vector3(1, 0, 0), -s * 0.62 * a],
		["calf_l", Vector3(1, 0, 0), maxf(0.0, sin(passo - 0.9)) * 0.85 * a],
		["foot_l", Vector3(1, 0, 0), s * 0.22 * a],
		["thigh_r", Vector3(1, 0, 0), s * 0.62 * a],
		["calf_r", Vector3(1, 0, 0), maxf(0.0, sin(passo + PI - 0.9)) * 0.85 * a],
		["foot_r", Vector3(1, 0, 0), -s * 0.22 * a],
		["upperarm_l", Vector3(1, 0, 0), s * 0.48 * a, Vector3(0, 0, 1), -0.42],
		["lowerarm_l", Vector3(1, 0, 0), (-0.18 - maxf(0.0, -s) * 0.35) * a - 0.18 * (1.0 - a)],
		["upperarm_r", Vector3(1, 0, 0), -s * 0.48 * a, Vector3(0, 0, 1), 0.42],
		["lowerarm_r", Vector3(1, 0, 0), (-0.18 - maxf(0.0, s) * 0.35) * a - 0.18 * (1.0 - a) + sin(tempo * 1.6) * 0.03 * (1.0 - a)],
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


# ---------- Clientes NPC dentro das lojas ----------

func quantidade_clientes() -> int:
	var h := EstadoJogo.hora_atual()
	if (h >= 10.0 and h < 13.0) or (h >= 17.0 and h < 20.0):
		return 4
	if h >= 8.0 and h < 22.0:
		return 2
	return 1


func criar_clientes_loja() -> void:
	if not EstadoJogo.LOJAS_NOVAS.has(local_id) and local_id != "roupas" and not EstadoJogo.negocios.has(local_id):
		return
	var rotas := [
		[Vector3(-11, 0, 6), Vector3(-11, 0, -6), Vector3(-3, 0, -8.2), Vector3(-3, 0, 2)],
		[Vector3(11, 0, -6), Vector3(11, 0, 6), Vector3(3, 0, 2), Vector3(3, 0, -8.2)],
		[Vector3(-1.6, 0, -8.6), Vector3(-1.6, 0, -6.4), Vector3(-6, 0, 0), Vector3(-11, 0, 4)],
		[Vector3(1.6, 0, -6.4), Vector3(1.6, 0, -8.6), Vector3(6, 0, 0), Vector3(11, 0, -4)],
	]
	var cores_roupa := [Color(0.72, 0.42, 0.46), Color(0.42, 0.58, 0.8), Color(0.86, 0.74, 0.48), Color(0.5, 0.74, 0.56)]
	for i in range(quantidade_clientes()):
		var no := Node3D.new()
		add_child(no)
		var modelo_cli := (MODELO_PEDESTRE_MULHER if i % 2 == 1 else MODELO_PEDESTRE_HOMEM).instantiate() as Node3D
		modelo_cli.scale = Vector3.ONE * (0.96 + float(i) * 0.03)
		no.add_child(modelo_cli)
		EstadoJogo.aplicar_detalhe_visual(modelo_cli)
		tingir_cliente(modelo_cli, cores_roupa[i % cores_roupa.size()])
		var rota: Array = rotas[i % rotas.size()]
		no.global_position = rota[0]
		clientes.append({"no": no, "rota": rota, "idx": 1, "pausa": float(i) * 1.7,
			"velocidade": 1.15 + float(i) * 0.12, "anim": criar_animador_cliente(modelo_cli)})


func tingir_cliente(raiz: Node, cor: Color) -> void:
	# v29: preserva o detalhe PBR (override) e varia pele/cabelo por cliente
	var tons := [Color(1.0, 0.9, 0.8), Color(0.8, 0.64, 0.52), Color(0.56, 0.42, 0.33), Color(0.9, 0.76, 0.64)]
	var cabelos := [Color(0.25, 0.18, 0.13), Color(0.55, 0.38, 0.24), Color(0.95, 0.8, 0.55), Color(0.16, 0.13, 0.12)]
	var idx_cli := int(absf(cor.r * 7.0 + cor.g * 13.0)) % 4
	for no in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := no as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var atual := mi.get_surface_override_material(i)
			var original: Material = atual if atual != null else mi.mesh.surface_get_material(i)
			if original == null:
				continue
			var nome_m: String = original.resource_name
			var tinta := Color(-1, -1, -1)
			if nome_m in ["Terno", "Camisa"] or nome_m.contains("v_neck_top"):
				tinta = cor
			elif nome_m in ["Human.body", "Human.ears"]:
				tinta = tons[idx_cli]
			elif nome_m == "Cabelo" or nome_m.contains("hippy_hair"):
				tinta = cabelos[idx_cli]
			if tinta.r >= 0.0:
				var m := original.duplicate() as BaseMaterial3D
				if m != null:
					m.albedo_color = tinta
					mi.set_surface_override_material(i, m)


func atualizar_clientes(delta: float) -> void:
	for cli in clientes:
		var no: Node3D = cli["no"]
		var rota: Array = cli["rota"]
		var andando := false
		if float(cli["pausa"]) > 0.0:
			cli["pausa"] = float(cli["pausa"]) - delta
		else:
			var alvo: Vector3 = rota[int(cli["idx"]) % rota.size()]
			var diff := alvo - no.global_position
			diff.y = 0.0
			if diff.length() < 0.35:
				cli["idx"] = int(cli["idx"]) + 1
				cli["pausa"] = 2.2
				no.rotation.y = atan2(-no.global_position.x, -11.8 - no.global_position.z)
			else:
				andando = true
				var dir := diff.normalized()
				no.global_position += dir * float(cli["velocidade"]) * delta
				no.rotation.y = lerp_angle(no.rotation.y, atan2(dir.x, dir.z), clampf(delta * 7.0, 0.0, 1.0))
				var anim: Dictionary = cli["anim"]
				if not anim.is_empty():
					anim["passo"] = float(anim["passo"]) + delta * 7.5
		animar_cliente(cli["anim"], delta, andando)


func criar_animador_cliente(modelo_cli: Node3D) -> Dictionary:
	var esqueletos := modelo_cli.find_children("*", "Skeleton3D", true, false)
	if esqueletos.is_empty():
		return {}
	var skel := esqueletos[0] as Skeleton3D
	var globais: Dictionary = {}
	for i in range(skel.get_bone_count()):
		_global_repouso(skel, i, globais)
	var ossos_cli: Dictionary = {}
	for nome_osso in ["pelvis", "spine_02", "spine_03", "head",
			"upperarm_l", "lowerarm_l", "upperarm_r", "lowerarm_r",
			"thigh_l", "calf_l", "foot_l", "thigh_r", "calf_r", "foot_r"]:
		var idx := skel.find_bone(nome_osso)
		if idx >= 0:
			ossos_cli[nome_osso] = {"idx": idx, "pai": skel.get_bone_parent(idx),
				"global": globais[idx],
				"pai_global": globais.get(skel.get_bone_parent(idx), Transform3D.IDENTITY)}
	return {"esqueleto": skel, "ossos": ossos_cli, "amplitude": 0.0, "passo": 0.0, "modelo": modelo_cli}


func animar_cliente(anim: Dictionary, delta: float, andando: bool) -> void:
	if anim.is_empty():
		return
	var skel: Skeleton3D = anim["esqueleto"]
	var ossos_cli: Dictionary = anim["ossos"]
	anim["amplitude"] = lerpf(float(anim["amplitude"]), 1.0 if andando else 0.0, clampf(delta * 7.0, 0.0, 1.0))
	var a: float = anim["amplitude"]
	var passo_cli: float = anim["passo"]
	var s := sin(passo_cli)
	var desejados: Dictionary = {}
	var movimentos := [
		["pelvis", Vector3(0, 0, 1), s * 0.055 * a],
		["spine_01", Vector3(0, 1, 0), s * 0.05 * a, Vector3(1, 0, 0), 0.04 * a],
		["spine_02", Vector3(0, 1, 0), s * 0.10 * a],
		["neck_01", Vector3(0, 1, 0), -s * 0.04 * a],
		["head", Vector3(0, 1, 0), -s * 0.06 * a + sin(tempo * 0.45) * 0.05 * (1.0 - a) + (sin(tempo * 1.15) * 0.045 if menu_aberto != null else 0.0)],
		["thigh_l", Vector3(1, 0, 0), -s * 0.52 * a],
		["calf_l", Vector3(1, 0, 0), maxf(0.0, sin(passo_cli - 0.9)) * 0.75 * a],
		["thigh_r", Vector3(1, 0, 0), s * 0.52 * a],
		["calf_r", Vector3(1, 0, 0), maxf(0.0, sin(passo_cli + PI - 0.9)) * 0.75 * a],
		["upperarm_l", Vector3(1, 0, 0), s * 0.4 * a, Vector3(0, 0, 1), -0.42],
		["lowerarm_l", Vector3(1, 0, 0), (-0.18 - maxf(0.0, -s) * 0.3) * a],
		["upperarm_r", Vector3(1, 0, 0), -s * 0.4 * a, Vector3(0, 0, 1), 0.42],
		["lowerarm_r", Vector3(1, 0, 0), (-0.18 - maxf(0.0, s) * 0.3) * a],
	]
	for mov in movimentos:
		var nome: String = mov[0]
		if not ossos_cli.has(nome):
			continue
		var info: Dictionary = ossos_cli[nome]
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
	(anim["modelo"] as Node3D).position.y = absf(cos(passo_cli)) * 0.04 * a


# ---------- Interface ----------

func criar_interface() -> void:
	camada_ui = CanvasLayer.new()
	add_child(camada_ui)
	# v28: HUD limpa escura/dourada, menor, sem emojis.
	var painel_hud := Panel.new()
	painel_hud.position = Vector2(20, 16)
	painel_hud.size = Vector2(880, 122)
	var estilo_hud := StyleBoxFlat.new()
	estilo_hud.bg_color = Color(0.04, 0.045, 0.06, 0.78)
	estilo_hud.border_color = Color(0.85, 0.68, 0.38, 0.4)
	estilo_hud.set_border_width_all(1)
	estilo_hud.set_corner_radius_all(12)
	painel_hud.add_theme_stylebox_override("panel", estilo_hud)
	camada_ui.add_child(painel_hud)
	hud = Label.new()
	hud.position = Vector2(40, 26)
	hud.add_theme_font_size_override("font_size", 26)
	hud.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
	hud.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	camada_ui.add_child(hud)
	aviso = Label.new()
	aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	aviso.offset_left = 420
	aviso.offset_right = -420
	aviso.offset_top = -88
	aviso.offset_bottom = -30
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 25)
	aviso.add_theme_color_override("font_color", Color(0.97, 0.92, 0.8))
	var estilo_aviso := StyleBoxFlat.new()
	estilo_aviso.bg_color = Color(0.04, 0.045, 0.06, 0.62)
	estilo_aviso.border_color = Color(0.85, 0.68, 0.38, 0.3)
	estilo_aviso.set_border_width_all(1)
	estilo_aviso.set_corner_radius_all(10)
	estilo_aviso.content_margin_left = 18
	estilo_aviso.content_margin_right = 18
	estilo_aviso.content_margin_top = 8
	estilo_aviso.content_margin_bottom = 8
	aviso.add_theme_stylebox_override("normal", estilo_aviso)
	camada_ui.add_child(aviso)
	criar_botao("<", Vector2(40, 862), "esquerda")
	criar_botao(">", Vector2(238, 862), "direita")
	criar_botao("^", Vector2(139, 763), "cima")
	criar_botao("v", Vector2(139, 961), "baixo")
	var botao_interagir := Button.new()
	botao_interagir.text = "INTERAGIR"
	botao_interagir.position = Vector2(1610, 912)
	botao_interagir.size = Vector2(262, 92)
	botao_interagir.focus_mode = Control.FOCUS_NONE
	botao_interagir.add_theme_font_size_override("font_size", 28)
	estilo_botao_ouro_interior(botao_interagir)
	botao_interagir.pressed.connect(interagir)
	camada_ui.add_child(botao_interagir)
	var botao_sair := Button.new()
	botao_sair.text = "SAIR"
	botao_sair.position = Vector2(1652, 26)
	botao_sair.size = Vector2(220, 60)
	botao_sair.focus_mode = Control.FOCUS_NONE
	botao_sair.add_theme_font_size_override("font_size", 24)
	estilo_botao_ouro_interior(botao_sair)
	botao_sair.pressed.connect(sair_para_rua)
	camada_ui.add_child(botao_sair)


func criar_botao(texto: String, pos: Vector2, direcao: String) -> void:
	var b := Button.new()
	b.text = texto
	b.position = pos
	b.size = Vector2(84, 84)
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color(1, 1, 1, 0.85)
	b.add_theme_font_size_override("font_size", 34)
	estilo_botao_ouro_interior(b)
	b.button_down.connect(func() -> void: toque[direcao] = true)
	b.button_up.connect(func() -> void: toque[direcao] = false)
	camada_ui.add_child(b)

func atualizar_hud() -> void:
	hud.text = str(tema["nome"]) + "  -  " + EstadoJogo.texto_hora() + "\n$ " + str(EstadoJogo.dinheiro) + "   Estilo " + str(EstadoJogo.estilo) + "   Reputação " + str(EstadoJogo.reputacao) + "   Energia " + str(EstadoJogo.energia) + "\n" + EstadoJogo.texto_objetivo_historia()


# ---------- Movimento e camera ----------

func _physics_process(delta: float) -> void:
	tempo += delta
	pulsar_luzes()
	atualizar_clientes(delta)
	if menu_aberto != null:
		animar_andar(delta, false)
		atualizar_camera(delta)
		return
	var entrada := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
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
	var direcao := direita * entrada.x - frente * entrada.y
	if direcao.length() > 1.0:
		direcao = direcao.normalized()
	jogador.velocity = direcao * 6.4
	jogador.velocity.y = -4.0
	jogador.move_and_slide()
	jogador.global_position.x = clampf(jogador.global_position.x, -LARGURA * 0.5 + 0.7, LARGURA * 0.5 - 0.7)
	jogador.global_position.z = clampf(jogador.global_position.z, -PROFUNDIDADE * 0.5 + 0.7, PROFUNDIDADE * 0.5 - 0.7)
	var andando := direcao.length() > 0.1
	if andando:
		var alvo := atan2(direcao.x, direcao.z)
		modelo.rotation.y = lerp_angle(modelo.rotation.y, alvo, delta * 10.0)
		passo += delta * 9.2
	animar_andar(delta, andando)
	atualizar_camera(delta)
	atualizar_aviso()


func atualizar_camera(delta: float) -> void:
	var alvo := jogador.global_position
	var desejada := alvo + Vector3(sin(camera_yaw), 0, cos(camera_yaw)) * 5.4 + Vector3(0, 3.15, 0)
	# Camera sempre dentro da sala: nao atravessa parede nem teto
	desejada.x = clampf(desejada.x, -LARGURA * 0.5 + 0.55, LARGURA * 0.5 - 0.55)
	desejada.z = clampf(desejada.z, -PROFUNDIDADE * 0.5 + 0.55, PROFUNDIDADE * 0.5 - 0.55)
	if Vector2(desejada.x - alvo.x, desejada.z - alvo.z).length() < 3.2:
		desejada.y = 4.6
	desejada.y = clampf(desejada.y, 1.15, ALTURA - 0.55)
	if camera.global_position == Vector3.ZERO:
		camera.global_position = desejada
	else:
		camera.global_position = camera.global_position.lerp(desejada, clampf(delta * 6.0, 0.0, 1.0))
	camera.look_at(alvo + Vector3(0, 1.55, 0), Vector3.UP)


func pulsar_luzes() -> void:
	for item in luzes_pulsantes:
		var fase: float = item["fase"]
		var pulso := 0.55 + 0.45 * sin(tempo * 4.2 + fase)
		if item.has("luz") and is_instance_valid(item["luz"]):
			var l := item["luz"] as OmniLight3D
			l.light_energy = 0.45 + pulso * 0.95
			l.light_color = Color.from_hsv(fmod(tempo * 0.07 + fase * 0.16, 1.0), 0.68, 0.95)
		elif item.has("no") and is_instance_valid(item["no"]):
			# Na web as placas sao fundidas e liberadas: o is_instance_valid
			# acima evita acessar no freed; override nao muta a mesh em cache.
			var mi := item["no"] as MeshInstance3D
			var cor: Color = item["cor"]
			mi.set_surface_override_material(0, material(cor, 0.35 + pulso * 0.85))


func ponto_perto() -> Dictionary:
	var melhor: Dictionary = {}
	var melhor_dist := 3.4
	for ponto in pontos:
		var d: float = jogador.global_position.distance_to(ponto["pos"])
		if d < melhor_dist:
			melhor_dist = d
			melhor = ponto
	return melhor


func atualizar_aviso() -> void:
	# Letreiro/marcador somem quando a camera esta colada neles (ex.: porta de saida)
	if is_instance_valid(camera):
		for p in pontos:
			var perto_camera := camera.global_position.distance_to((p["pos"] as Vector3) + Vector3(0, 2.3, 0)) < 3.0
			(p["rotulo_no"] as Node3D).visible = not perto_camera
			(p["marcador"] as Node3D).visible = not perto_camera
			if p.has("anel") and is_instance_valid(p["anel"]):
				(p["anel"] as Node3D).visible = not perto_camera
	var ponto := ponto_perto()
	if not ponto.is_empty():
		aviso.text = "Aperte A / INTERAGIR: " + str(ponto["rotulo"])
	else:
		aviso.text = str(tema["nome"]) + " — ande até um ponto brilhante para interagir. Porta de saída atrás de você."


func interagir() -> void:
	if menu_aberto != null:
		return
	var ponto := ponto_perto()
	if ponto.is_empty():
		aviso.text = "Chegue perto de uma mesa, balcão ou arara brilhante para interagir."
		return
	if str(ponto["acao"]) == "sair":
		sair_para_rua()
	elif str(ponto["acao"]).begins_with("casa_"):
		aviso.text = EstadoJogo.acao_casa(str(ponto["acao"]).trim_prefix("casa_"))
		atualizar_hud()
	elif str(ponto["acao"]) == "parceiro_casa":
		var parceiro_casa := EstadoJogo.parceiro_atual()
		aviso.text = EstadoJogo.interagir_personagem(parceiro_casa, "cafe_casal") if parceiro_casa != "" else "Ninguém mora com você ainda."
		atualizar_hud()
	else:
		abrir_menu()


func sair_para_rua() -> void:
	EstadoJogo.local_atual = local_id
	if local_id == "casa":
		EstadoJogo.retorno_local = "hotel"
	elif EstadoJogo.negocios.has(local_id):
		EstadoJogo.retorno_local = str(EstadoJogo.CATALOGO_NEGOCIOS[EstadoJogo.base_negocio(local_id)]["retorno"])
	else:
		EstadoJogo.retorno_local = local_id
	EstadoJogo.salvar()
	get_tree().change_scene_to_file("res://scenes/cidade3d.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if menu_aberto != null:
		return
	if event.is_action_pressed("ui_accept"):
		interagir()
	elif event.is_action_pressed("ui_cancel"):
		sair_para_rua()


# ---------- Menus existentes sobre o 3D ----------

func abrir_menu() -> void:
	if menu_aberto != null:
		return
	var controle := Control.new()
	controle.set_anchors_preset(Control.PRESET_FULL_RECT)
	controle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controle.set_meta("overlay", true)
	controle.set_meta("dono", self)
	if local_id == "carros":
		controle.set_script(load("res://scripts/concessionaria.gd"))
	else:
		var fundo := TextureRect.new()
		fundo.name = "Background"
		fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
		fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		controle.add_child(fundo)
		controle.set_script(load("res://scripts/local.gd"))
	menu_aberto = controle
	camada_ui.add_child(controle)
	aviso.visible = false


func fechar_menu() -> void:
	if menu_aberto != null:
		menu_aberto.queue_free()
		menu_aberto = null
	aviso.visible = true
	# Roupa comprada/vestida no menu muda o terno na hora
	EstadoJogo.aplicar_aparencia(modelo, EstadoJogo.cor_roupa)
	atualizar_hud()
	EstadoJogo.salvar()
	aviso.text = "Pronto. Continue andando pelo " + str(tema["nome"]) + " ou saia pela porta atrás de você."


# Negocio proprio: funcionarios atras do balcao com nome
func criar_funcionarios_negocio() -> void:
	var neg: Dictionary = EstadoJogo.negocio(local_id)
	rotulo("SEU NEGÓCIO", Vector3(0, 4.55, -12.8), Color(0.95, 0.82, 0.55), 0.01)
	var equipe: Array = neg.get("funcionarios", [])
	for i in range(equipe.size()):
		var func_dados: Dictionary = equipe[i]
		var no := Node3D.new()
		add_child(no)
		var modelo_func := (MODELO_PEDESTRE_MULHER if i % 2 == 0 else MODELO_PEDESTRE_HOMEM).instantiate() as Node3D
		no.add_child(modelo_func)
		EstadoJogo.aplicar_detalhe_visual(modelo_func)
		tingir_cliente(modelo_func, Color(0.85, 0.7, 0.42))
		no.global_position = Vector3(-4.8 + float(i) * 2.4, 0, -10.7)
		no.rotation.y = 0.0
		rotulo(str(func_dados["nome"]) + " - equipe", no.global_position + Vector3(0, 2.3, 0), Color(0.96, 0.88, 0.7), 0.007, 0.0, true)
		clientes.append({"no": no, "rota": [no.global_position, no.global_position + Vector3(0.8, 0, 0.4)], "idx": 1, "pausa": 3.0 + float(i), "velocidade": 0.55, "anim": criar_animador_cliente(modelo_func)})
	ponto_interacao(Vector3(0, 0, -9.6), "Seu caixa e sua equipe", "menu")


func estilo_botao_ouro_interior(b: Button) -> void:
	for estado in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.28, 0.21, 0.07, 0.92) if estado != "normal" else Color(0.04, 0.045, 0.06, 0.82)
		s.border_color = Color(0.85, 0.68, 0.38, 0.75)
		s.set_border_width_all(1)
		s.set_corner_radius_all(12)
		b.add_theme_stylebox_override(estado, s)
	b.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
	b.add_theme_color_override("font_hover_color", Color(0.98, 0.88, 0.62))
	b.add_theme_color_override("font_focus_color", Color(0.98, 0.9, 0.68))
	var foco_v28 := StyleBoxFlat.new()
	foco_v28.bg_color = Color(0.28, 0.21, 0.07, 0.92)
	foco_v28.border_color = Color(0.92, 0.76, 0.44)
	foco_v28.set_border_width_all(2)
	foco_v28.set_corner_radius_all(12)
	foco_v28.shadow_color = Color(0.85, 0.68, 0.38, 0.35)
	foco_v28.shadow_size = 5
	b.add_theme_stylebox_override("focus", foco_v28)

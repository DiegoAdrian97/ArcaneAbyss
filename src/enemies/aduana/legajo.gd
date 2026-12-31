extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas de la Aduana del Olvido (Dimensión del Vacío): lo que se confisca en la frontera y nadie reclama.
## Papel, lacre, tinta, abrigos y mostradores que se quedaron tanto tiempo en depósito que aprendieron a atender solos.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"papel": ["revoque", "e8dec4", 0.9, 1.2, 1.0, 0.0], "papel_viejo": ["revoque", "c6b48c", 0.95, 1.6, 1.0, 0.0],
	"carton": ["cuero", "a8875a", 0.95, 1.8, 1.0, 0.0], "ficha_rosa": ["revoque", "d99a90", 0.9, 1.4, 1.0, 0.0],
	"tinta": ["obsidiana", "10131f", 0.06, 1.6, 1.0, 0.1], "tinta_azul": ["obsidiana", "1c2f6b", 0.08, 1.6, 1.0, 0.1],
	"lacre": ["cera", "a51d22", 0.28, 1.6, 1.0, 0.0], "lacre_hondo": ["cera", "6a1014", 0.35, 2.0, 1.0, 0.0],
	"almohadilla": ["tela", "2a2350", 0.7, 3.0, 1.0, 0.0], "goma": ["cera", "c47a72", 0.6, 1.6, 1.0, 0.0],
	"caoba": ["madera_tabla", "6e3423", 0.35, 1.8, 1.0, 0.0], "pino": ["madera_tabla", "a98254", 0.8, 2.0, 1.0, 0.0],
	"mango": ["madera_viga", "3c2418", 0.4, 2.2, 1.0, 0.0], "corcho": ["corteza", "b08a5c", 0.95, 3.0, 1.0, 0.0],
	"hierro": ["hierro", "33363c", 0.5, 2.6, 1.0, 0.8], "acero": ["hierro", "a9b0b8", 0.22, 2.6, 1.0, 0.95],
	"oxido": ["hierro", "7a4a32", 0.8, 2.4, 1.0, 0.5], "bronce": ["bronce", "9c743c", 0.35, 1.8, 1.0, 0.9],
	"laton": ["bronce", "d2ab52", 0.2, 1.8, 1.0, 0.95], "oro": ["oro", "e2b848", 0.25, 1.6, 1.0, 1.0],
	"hueso": ["hueso", "ded6c2", 0.55, 2.2, 1.0, 0.0], "marfil": ["colmillo", "efe6cf", 0.3, 1.6, 1.0, 0.0],
	"marmol": ["marmol_aguja", "d9d6d0", 0.35, 1.4, 1.0, 0.0], "vidrio": ["cristal", "ffe6b0", 0.05, 1.4, 0.4, 0.0],
	"cuero": ["cuero", "74482e", 0.6, 2.4, 1.0, 0.0], "cuero_rojo": ["cuero", "7c2426", 0.5, 2.0, 1.0, 0.0],
	"cuero_negro": ["cuero", "1f1b1c", 0.4, 2.4, 1.0, 0.0], "guante": ["tela", "eceae4", 0.8, 3.0, 1.0, 0.0],
	"luto": ["tela", "17141c", 0.95, 2.2, 1.0, 0.0], "encaje": ["tela", "2b2633", 0.95, 5.0, 0.62, 0.0],
	"pano_gris": ["tela", "62656d", 0.92, 2.2, 1.0, 0.0], "pano_pardo": ["tela", "6d5138", 0.95, 2.2, 1.0, 0.0],
	"pano_verde": ["tela", "2f4a3e", 0.92, 2.2, 1.0, 0.0], "pano_azul": ["tela", "24304f", 0.9, 2.2, 1.0, 0.0],
	"pano_rojo": ["tela", "8c2430", 0.9, 2.2, 1.0, 0.0], "lino": ["tela", "d3c5a6", 0.95, 2.6, 1.0, 0.0],
	"hilo": ["paja", "c23a44", 0.8, 5.0, 1.0, 0.0], "hilo_claro": ["paja", "d9cba4", 0.85, 5.0, 1.0, 0.0],
	"vinilo": ["obsidiana", "17171c", 0.14, 1.2, 1.0, 0.0], "etiqueta": ["revoque", "c2452f", 0.7, 1.4, 1.0, 0.0],
	"piel": ["piel_bicho", "cdbda6", 0.5, 2.0, 1.0, 0.0], "coraza": ["piel_bicho", "8b4a3c", 0.35, 1.8, 1.0, 0.1],
	"quitina": ["piel_bicho", "23262e", 0.22, 2.4, 1.0, 0.3], "pelusa": ["pelaje", "8d8478", 0.95, 3.0, 1.0, 0.0],
	"pelusa_clara": ["pelaje", "d8cdb8", 0.95, 3.0, 1.0, 0.0], "pluma": ["plumas", "7b6650", 0.85, 2.0, 1.0, 0.0],
	"pluma_clara": ["plumas", "d6c7a8", 0.85, 2.0, 1.0, 0.0], "ceniza": ["ceniza", "56524f", 1.0, 2.0, 1.0, 0.0],
	"ala": ["membrana", "cfc4a6", 0.5, 1.6, 0.72, 0.0], "hueco": ["roca", "08070b", 1.0, 1.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe2a0", 4.0], "ojo_frio": ["b8d8ff", 4.0], "ojo_rojo": ["ff4a3a", 3.6], "vacio": ["9a5cff", 2.8],
	"lampara": ["ffd27a", 4.2], "brasa": ["ff7a2a", 3.2], "tampon": ["6f7dff", 1.8], "corona": ["f4e6ff", 4.5]}
const POR_AIRE: Array[StringName] = [&"mosca_rubrica", &"pasaporte_alado", &"polilla_vinilo"]
const RASTREROS: Array[StringName] = [&"cangrejo_sellos", &"gramofono_ciego", &"lebrel_lacre", &"salamandra_folio", &"valija_viuda",
	&"buho_indice"]

static var _deposito: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _deposito.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_deposito[especie] = l
	return _deposito[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "aduana_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"aguatero_tinta": _aguatero(l)
		&"boton_equipaje": _boton(l)
		&"buho_indice": _buho(l)
		&"candado_sordo": _candado(l)
		&"cangrejo_sellos": _sellador(l)
		&"canilla_hueso": _canilla(l)
		&"farol_ausentes": _farolero(l)
		&"gramofono_ciego": _gramofono(l)
		&"lebrel_lacre": _lebrel(l)
		&"mosca_rubrica": _mosca(l)
		&"ordenador_llaves": _llavero(l)
		&"pasaporte_alado": _pasaporte(l)
		&"polilla_vinilo": _polilla(l)
		&"prefecto_nadie": _prefecto(l)
		&"salamandra_folio": _folio(l)
		&"sastre_bolsillo": _sastre(l)
		&"testigo_hueco": _testigo(l)
		&"torniquete_vivo": _torniquete(l)
		&"ujier_pliegue": _ujier(l)
		&"valija_viuda": _valija(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Un peón encorvado bajo la vara: trae la tinta en dos baldes y por cabeza tiene el tintero dado vuelta, que gotea.
static func _aguatero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.86, 0), NULO, "cono", [0.23, 0.2, 0.26, 12], "pano_azul")
	_tramo(l, "muslo_*", "cadera", Vector3(0.12, -0.08, 0), Vector3(6, 0, 3), 0.38, 0.1, 0.08, "pano_azul")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.38, 0), Vector3(-10, 0, -3), 0.36, 0.075, 0.06, "lino")
	_q(l, "bota_*", "pierna_*", Vector3(0, -0.335, -0.05), Vector3(4, 0, 0), "caja", [0.15, 0.12, 0.3], "cuero_negro")
	_q(l, "delantal", "cadera", Vector3(0, 0.04, -0.2), Vector3(4, 0, 0), "caja", [0.4, 0.56, 0.03], "cuero", Vector3(0, -0.2, 0))
	_q(l, "mancha_0", "delantal", Vector3(0.06, -0.26, -0.018), Vector3(90, 0, 0), "cono", [0.1, 0.1, 0.012, 11], "tinta")
	_q(l, "mancha_1", "delantal", Vector3(-0.09, -0.1, -0.018), Vector3(90, 0, 0), "cono", [0.06, 0.06, 0.012, 9], "tinta")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-24, 0, 0), "cono", [0.21, 0.29, 0.56, 14], "lino", Vector3(0, 0.26, 0), NULO, Vector3(1.1, 1, 0.85))
	_q(l, "chaleco", "torso", Vector3(0, 0.2, 0), NULO, "cono", [0.24, 0.29, 0.34, 14], "pano_azul", Vector3(0, 0.02, 0.01), NULO, Vector3(1.12, 1, 0.88))
	_q(l, "cuello", "torso", Vector3(0, 0.52, -0.04), Vector3(8, 0, 0), "cono", [0.09, 0.07, 0.16, 10], "piel", Vector3(0, 0.04, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, -0.02), Vector3(10, 0, 0), "cono", [0.12, 0.2, 0.26, 16], "vidrio", Vector3(0, 0.13, 0))
	_q(l, "tinta_cabeza", "cabeza", Vector3(0, 0.1, 0), NULO, "cono", [0.1, 0.15, 0.16, 14], "tinta")
	_q(l, "tapa", "cabeza", Vector3(0, 0.27, 0), NULO, "cono", [0.21, 0.19, 0.06, 16], "bronce")
	_q(l, "perilla", "tapa", Vector3(0, 0.05, 0), NULO, "esfera", [0.045], "laton")
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.16, -0.155), NULO, "esfera", [0.032], "ojo_frio")
	_q(l, "pico", "cabeza", Vector3(0, 0.06, -0.12), Vector3(-26, 0, 0), "cono", [0.045, 0.02, 0.2, 8], "bronce", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "gota", "pico", Vector3(0, -0.03, -0.18), NULO, "esfera", [0.028, 0.09], "tinta")
	_q(l, "vara", "torso", Vector3(0, 0.55, 0.11), Vector3(24, 0, 0), "cono", [0.036, 0.036, 1.7, 8], "mango", NULO, Vector3(0, 0, 90))
	_tramo(l, "brazo_*", "torso", Vector3(0.29, 0.44, 0), Vector3(-6, 0, 54), 0.32, 0.075, 0.06, "lino")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.32, 0), Vector3(20, 0, 96), 0.28, 0.058, 0.045, "piel")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.29, 0), NULO, "caja", [0.09, 0.1, 0.1], "tinta")
	for c in 2:
		var s := -1.0 if c == 0 else 1.0
		_q(l, "soga_%d" % c, "vara", Vector3(0.8 * s, 0, 0), NULO, "cono", [0.014, 0.014, 0.5, 6], "hilo_claro", Vector3(0, -0.25, 0))
		_q(l, "asa_%d" % c, "soga_%d" % c, Vector3(0, -0.56, 0), NULO, "toro", [0.13, 0.155], "hierro", NULO, Vector3(90, 0, 0))
		_q(l, "balde_%d" % c, "soga_%d" % c, Vector3(0, -0.58, 0), NULO, "cono", [0.13, 0.18, 0.32, 14], "caoba", Vector3(0, -0.16, 0))
		_q(l, "zuncho_%d" % c, "balde_%d" % c, Vector3(0, -0.24, 0), NULO, "toro", [0.13, 0.165], "hierro")
		_q(l, "carga_%d" % c, "balde_%d" % c, Vector3(0, 0.005, 0), NULO, "cono", [0.16, 0.16, 0.03, 14], "tinta")
		_q(l, "chorreo_%d" % c, "balde_%d" % c, Vector3(0.05, -0.1, -0.165), NULO, "capsula", [0.022, 0.2], "tinta")
	_aro(l, "cabeza", Vector3(0, 0.44, 0), 0.17)


## Un botón de cuatro agujeros que se cosió tres abrigos ajenos. Adentro no hay nadie: las mangas cuelgan vacías.
static func _boton(l: Array) -> void:
	_q(l, "percha", "raiz", Vector3(0, 1.5, 0), NULO, "cono", [0.035, 0.035, 0.86, 8], "caoba", NULO, Vector3(0, 0, 90))
	_q(l, "abrigo", "percha", Vector3(0, 0.04, 0), NULO, "cono", [0.42, 0.3, 1.2, 16], "pano_pardo", Vector3(0, -0.6, 0), NULO, Vector3(1.05, 1, 0.72))
	_q(l, "segundo", "percha", Vector3(0, 0.06, 0.03), NULO, "cono", [0.45, 0.34, 0.9, 16], "pano_verde", Vector3(0, -0.46, 0.03), NULO, Vector3(1.05, 1, 0.74))
	_q(l, "tercero", "percha", Vector3(0, 0.09, 0.05), NULO, "cono", [0.46, 0.36, 0.5, 16], "pano_gris", Vector3(0, -0.24, 0.04), NULO, Vector3(1.05, 1, 0.76))
	_q(l, "solapa_*", "percha", Vector3(0.12, -0.08, -0.29), Vector3(6, 0, 16), "prisma", [0.2, 0.5, 0.05], "pano_rojo", Vector3(0, -0.14, 0), Vector3(180, 0, 0))
	for k in 4:
		_q(l, "faldon_%d" % k, "percha", Vector3(-0.27 + 0.18 * k, -1.12, -0.14 if k % 2 == 0 else 0.14), Vector3(0, 0, -6 + 4 * k), "prisma", [0.26, 0.4, 0.06], "pano_pardo" if k % 2 == 0 else "pano_verde", Vector3(0, -0.1, 0), Vector3(180, 0, 0))
	_q(l, "zapato_*", "raiz", Vector3(0.17, 0.07, -0.05), Vector3(0, -8, 0), "caja", [0.17, 0.14, 0.36], "cuero_negro")
	_q(l, "cana_*", "zapato_*", Vector3(0, 0.05, 0.09), NULO, "cono", [0.075, 0.09, 0.36, 9], "cuero", Vector3(0, 0.17, 0))
	_q(l, "cara", "percha", Vector3(0, 0.3, -0.12), Vector3(8, 0, 0), "cono", [0.36, 0.36, 0.09, 26], "marfil", NULO, Vector3(90, 0, 0))
	_q(l, "borde", "cara", NULO, NULO, "toro", [0.31, 0.4], "marfil", NULO, Vector3(90, 0, 0))
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_q(l, "agujero_%d" % k, "cara", Vector3(cos(a) * 0.13, sin(a) * 0.13, -0.045), NULO, "cono", [0.058, 0.058, 0.02, 12], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cara", Vector3(0.092, 0.092, -0.06), NULO, "esfera", [0.03], "ojo_rojo")
	_q(l, "puntada_0", "cara", Vector3(0, 0, -0.06), Vector3(0, 0, 45), "caja", [0.3, 0.025, 0.025], "hilo")
	_q(l, "puntada_1", "cara", Vector3(0, 0, -0.065), Vector3(0, 0, -45), "caja", [0.3, 0.025, 0.025], "hilo")
	_q(l, "hebra", "cara", Vector3(0.1, -0.12, -0.05), Vector3(8, 0, 10), "cono", [0.012, 0.008, 0.62, 5], "hilo", Vector3(0, -0.3, 0))
	_q(l, "aguja", "hebra", Vector3(0, -0.62, 0), NULO, "cono", [0.004, 0.014, 0.2, 6], "acero", Vector3(0, -0.06, 0))
	_tramo(l, "manga_*", "percha", Vector3(0.38, 0.02, 0), Vector3(8, 0, 16), 0.46, 0.13, 0.11, "pano_gris")
	_tramo(l, "puno_*", "manga_*", Vector3(0, -0.45, 0), Vector3(22, 0, -10), 0.42, 0.11, 0.14, "pano_gris")
	_q(l, "forro_*", "puno_*", Vector3(0, -0.41, 0), NULO, "cono", [0.125, 0.125, 0.03, 12], "hueco")
	for k in 3:
		_q(l, "gemelo_*%d" % k, "puno_*", Vector3(0.1, -0.32 + 0.09 * k, -0.06), NULO, "esfera", [0.022], "laton")
	for k in 3:
		_q(l, "etiqueta_%d" % k, "percha", Vector3(-0.3 + 0.3 * k, -0.36 - 0.14 * k, -0.33), Vector3(-6, 0, 10 - 12 * k), "caja", [0.13, 0.2, 0.02], "papel", Vector3(0, -0.08, 0))
	_aro(l, "cara", Vector3(0, 0.52, 0), 0.2)


## El fichero general, que empolló sus propias fichas: pecho de cajones, plumas de cartulina y dos portaetiquetas por ojos.
static func _buho(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, 0), Vector3(6, 0, 0), "caja", [0.72, 0.86, 0.5], "caoba", Vector3(0, 0.43, 0))
	for f in 3:
		for c in 2:
			_q(l, "cajon_%d%d" % [f, c], "cuerpo", Vector3(-0.17 + 0.34 * c, 0.17 + 0.26 * f, -0.26), NULO, "caja", [0.3, 0.22, 0.06], "pino")
			_q(l, "tirador_%d%d" % [f, c], "cajon_%d%d" % [f, c], Vector3(0, -0.03, -0.04), NULO, "toro", [0.02, 0.04], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "zocalo", "cuerpo", Vector3(0, 0.0, 0), NULO, "caja", [0.8, 0.07, 0.58], "mango")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.19, -0.02, -0.02), Vector3(-6, 0, 0), 0.26, 0.055, 0.04, "laton")
	for k in 3:
		_q(l, "garra_*%d" % k, "pata_*0", Vector3(0, -0.29, -0.02), Vector3(0, 26 - 26 * k, 0), "cono", [0.036, 0.008, 0.22, 6], "hierro", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.86, -0.03), NULO, "caja", [0.76, 0.42, 0.5], "caoba", Vector3(0, 0.23, 0))
	_q(l, "cornisa", "cabeza", Vector3(0, 0.46, 0), NULO, "caja", [0.84, 0.06, 0.58], "mango")
	_q(l, "marco_*", "cabeza", Vector3(0.18, 0.25, -0.26), NULO, "toro", [0.11, 0.16], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.18, 0.25, -0.25), NULO, "esfera", [0.12, 0.24], "ojo", NULO, NULO, Vector3(1, 1, 0.35))
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.04), NULO, "caja", [0.03, 0.16, 0.03], "hueco")
	_q(l, "pico", "cabeza", Vector3(0, 0.17, -0.25), Vector3(28, 0, 0), "cono", [0.004, 0.06, 0.2, 4], "bronce", Vector3(0, -0.06, -0.03))
	_q(l, "oreja_*", "cabeza", Vector3(0.3, 0.48, -0.06), Vector3(0, 0, -16), "prisma", [0.16, 0.24, 0.05], "papel", Vector3(0, 0.1, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.38, 0.76, 0), Vector3(0, 0, 8), "caja", [0.07, 0.36, 0.44], "caoba", Vector3(0.01, -0.12, 0))
	for k in 5:
		_q(l, "ficha_*%d" % k, "ala_*", Vector3(0.02, -0.22, -0.16 + 0.08 * k), Vector3(-10 + 7 * k, 0, 0), "caja", [0.025, 0.4 - 0.03 * k, 0.12], "papel" if k % 2 == 0 else "ficha_rosa", Vector3(0, -0.18, 0))
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(-0.14 + 0.14 * k, 0.08, 0.24), Vector3(30, -12 + 12 * k, 0), "caja", [0.13, 0.03, 0.36], "papel_viejo", Vector3(0, 0, 0.14))
	_aro(l, "cabeza", Vector3(0, 0.66, 0), 0.24)


## Un candado que se tapó los oídos con corcho para no saber qué guarda. Lleva el arco como quien lleva una maza.
static func _candado(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, 0), NULO, "caja", [0.94, 0.8, 0.44], "hierro", Vector3(0, 0.42, 0))
	_q(l, "chapa", "cuerpo", Vector3(0, 0.42, -0.23), NULO, "caja", [0.74, 0.62, 0.05], "bronce")
	for k in 4:
		_q(l, "remache_%d" % k, "cuerpo", Vector3(0.4 * (-1 if k % 2 == 0 else 1), 0.1 if k < 2 else 0.74, -0.225), NULO, "esfera", [0.04], "laton")
	_q(l, "ojal", "chapa", Vector3(0, 0.1, -0.03), NULO, "cono", [0.12, 0.12, 0.03, 18], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "ranura", "chapa", Vector3(0, -0.1, -0.03), NULO, "prisma", [0.18, 0.34, 0.03], "hueco")
	_q(l, "ojo", "ojal", Vector3(0, 0, -0.01), NULO, "esfera", [0.055], "ojo_rojo")
	_q(l, "ceja_*", "chapa", Vector3(0.16, 0.24, -0.04), Vector3(0, 0, 14), "caja", [0.24, 0.05, 0.05], "hierro")
	_q(l, "oreja_*", "cuerpo", Vector3(0.48, 0.5, 0), NULO, "toro", [0.09, 0.16], "bronce", Vector3(0.01, 0, 0), Vector3(0, 0, 90))
	_q(l, "corcho_*", "oreja_*", Vector3(0.02, 0, 0), NULO, "cono", [0.08, 0.1, 0.14, 10], "corcho", Vector3(0.03, 0, 0), Vector3(0, 0, -90))
	# El arco gira sobre la pata izquierda: por eso todo cuelga de "arco".
	_q(l, "arco", "cuerpo", Vector3(0, 0.82, 0.0), NULO, "cono", [0.075, 0.075, 0.42, 12], "acero", Vector3(-0.28, 0.16, 0))
	_q(l, "arco_pata", "arco", Vector3(0.28, 0.16, 0), NULO, "cono", [0.075, 0.075, 0.42, 12], "acero")
	for k in 5:
		var a := PI * (k + 0.5) / 5.0
		_q(l, "curva_%d" % k, "arco", Vector3(cos(a) * 0.28, 0.37 + sin(a) * 0.28, 0), Vector3(0, 0, rad_to_deg(a)), "capsula", [0.075, 0.3], "acero")
	_q(l, "muesca", "arco_pata", Vector3(-0.07, -0.08, 0), NULO, "caja", [0.05, 0.08, 0.16], "hueco")
	_q(l, "pata_*0", "cuerpo", Vector3(0.24, 0.04, 0), NULO, "caja", [0.24, 0.3, 0.28], "oxido", Vector3(0, -0.13, 0))
	_q(l, "pie_*", "pata_*0", Vector3(0, -0.36, -0.06), NULO, "caja", [0.3, 0.22, 0.46], "hierro", Vector3(0, -0.01, 0))
	for k in 4:
		var padre := "cuerpo" if k == 0 else "cadena_*%d" % (k - 1)
		_q(l, "cadena_*%d" % k, padre, Vector3(0.52, 0.24, 0) if k == 0 else Vector3(0, -0.13, 0), Vector3(0, 0, 24) if k == 0 else NULO, "toro", [0.035, 0.075], "acero", Vector3(0, -0.05, 0), Vector3(90, 90 * (k % 2), 0), Vector3(1, 1, 1.25))
	_q(l, "pesa_*", "cadena_*3", Vector3(0, -0.12, 0), NULO, "caja", [0.2, 0.18, 0.2], "hierro", Vector3(0, -0.07, 0))
	_aro(l, "cuerpo", Vector3(0, 1.62, 0), 0.24)


## Cangrejo de escritorio: la almohadilla mojada en el lomo y un sello de goma en cada pinza, de provincias que no existen.
static func _sellador(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.46, 0), NULO, "esfera", [0.5, 0.44], "coraza", NULO, NULO, Vector3(1.15, 1, 0.85))
	_q(l, "lata", "cuerpo", Vector3(0, 0.2, 0.04), Vector3(-4, 0, 0), "caja", [0.74, 0.1, 0.52], "hierro")
	_q(l, "tampon", "lata", Vector3(0, 0.055, 0), NULO, "caja", [0.64, 0.04, 0.42], "almohadilla")
	_q(l, "tapa", "lata", Vector3(0, 0.05, 0.26), Vector3(24, 0, 0), "caja", [0.74, 0.5, 0.05], "hierro", Vector3(0, 0.24, 0))
	_q(l, "rotulo", "tapa", Vector3(0, 0.26, -0.03), NULO, "caja", [0.5, 0.24, 0.02], "papel_viejo")
	for k in 3:
		_q(l, "sello_%d" % k, "tampon", Vector3(-0.2 + 0.2 * k, 0.02, 0.1), Vector3(6 * k - 6, 0, 5 - 5 * k), "cono", [0.055, 0.045, 0.07, 10], "goma", Vector3(0, 0.03, 0))
		_q(l, "mango_%d" % k, "sello_%d" % k, Vector3(0, 0.06, 0), NULO, "cono", [0.02, 0.034, 0.16, 9], "caoba", Vector3(0, 0.07, 0))
		_q(l, "pomo_%d" % k, "mango_%d" % k, Vector3(0, 0.16, 0), NULO, "esfera", [0.042], "caoba")
	_q(l, "tallo_*", "cuerpo", Vector3(0.14, 0.1, -0.36), Vector3(-14, 0, -8), "cono", [0.03, 0.024, 0.24, 8], "coraza", Vector3(0, 0.1, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.23, 0), NULO, "esfera", [0.052], "ojo")
	_q(l, "boca", "cuerpo", Vector3(0, -0.06, -0.4), NULO, "caja", [0.24, 0.1, 0.08], "quitina")
	_q(l, "bigote_*", "boca", Vector3(0.06, -0.04, -0.03), Vector3(20, 0, -10), "cono", [0.004, 0.022, 0.13, 6], "coraza", Vector3(0, -0.05, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.44, -0.04, -0.14 + 0.19 * k), Vector3(0, 20 - 24 * k, 118), 0.36, 0.06, 0.045, "coraza")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.36, 0), Vector3(0, 0, -106), 0.62, 0.045, 0.01, "quitina")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.4, 0.02, -0.26), Vector3(40, -10, 60), 0.32, 0.085, 0.07, "coraza")
	_q(l, "pinza_*", "brazo_*", Vector3(0, -0.33, 0), Vector3(-26, 20, -56), "esfera", [0.17, 0.3], "coraza", Vector3(0, 0.02, -0.1), NULO, Vector3(0.85, 1, 1.2))
	_q(l, "dedo_*", "pinza_*", Vector3(0.05, 0.12, -0.24), Vector3(-10, 0, 0), "cono", [0.07, 0.012, 0.26, 7], "coraza", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "taco_*", "pinza_*", Vector3(-0.01, -0.08, -0.2), NULO, "cono", [0.13, 0.12, 0.12, 14], "caoba", Vector3(0, -0.03, 0))
	_q(l, "goma_*", "taco_*", Vector3(0, -0.1, 0), NULO, "cono", [0.13, 0.13, 0.05, 14], "goma", Vector3(0, -0.01, 0))
	_q(l, "tinta_*", "goma_*", Vector3(0, -0.04, 0), NULO, "toro", [0.07, 0.11], "tampon")
	_aro(l, "cuerpo", Vector3(0, 0.92, 0), 0.2)


## Dos canillas larguísimas y un carrete de marfil por cadera: camina en zancos y va enrollando lo que le dejan dicho.
static func _canilla(l: Array) -> void:
	_q(l, "carrete", "raiz", Vector3(0, 1.36, 0), NULO, "cono", [0.17, 0.17, 0.44, 16], "hilo", NULO, Vector3(0, 0, 90))
	_q(l, "tapa_*", "carrete", Vector3(0.25, 0, 0), NULO, "cono", [0.29, 0.26, 0.07, 20], "marfil", NULO, Vector3(0, 0, -90))
	_q(l, "roseta_*", "tapa_*", Vector3(0.045, 0, 0), NULO, "toro", [0.1, 0.15], "bronce", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "vuelta_%d" % k, "carrete", Vector3(-0.15 + 0.1 * k, 0, 0), Vector3(0, 0, 4 - 3 * k), "toro", [0.15, 0.195], "hilo" if k % 2 == 0 else "hilo_claro", NULO, Vector3(0, 0, 90))
	for k in 5:
		_q(l, "cabo_%d" % k, "carrete", Vector3(-0.16 + 0.08 * k, -0.12, 0.08), Vector3(-6, 0, -8 + 4 * k), "cono", [0.004, 0.01, 0.4 + 0.12 * (k % 3), 5], "hilo", Vector3(0, -0.2 - 0.06 * (k % 3), 0))
	_tramo(l, "muslo_*", "carrete", Vector3(0.33, 0, 0), Vector3(16, 0, 4), 0.62, 0.055, 0.04, "hueso")
	_q(l, "condilo_*", "muslo_*", Vector3(0, 0, 0), NULO, "esfera", [0.085], "hueso")
	_q(l, "rodilla_*", "muslo_*", Vector3(0, -0.62, 0), NULO, "esfera", [0.075], "marfil")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.62, 0), Vector3(-30, 0, -4), 0.72, 0.05, 0.03, "hueso")
	_q(l, "gemela_*", "pierna_*", Vector3(0.05, -0.06, 0.03), Vector3(0, 0, -3), "cono", [0.014, 0.018, 0.6, 7], "hueso", Vector3(0, -0.3, 0))
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.74, -0.04), Vector3(14, 0, 0), "caja", [0.09, 0.07, 0.22], "marfil")
	_q(l, "zuncho_*", "pierna_*", Vector3(0, -0.5, 0), NULO, "toro", [0.035, 0.06], "bronce")
	for k in 4:
		var padre := "carrete" if k == 0 else "vertebra_%d" % (k - 1)
		_q(l, "vertebra_%d" % k, padre, Vector3(0, 0.2, 0.04) if k == 0 else Vector3(0, 0.12, 0), Vector3(-14 if k > 1 else 12, 0, 0), "caja", [0.13 - 0.015 * k, 0.09, 0.11], "hueso", Vector3(0, 0.04, 0))
		_q(l, "apofisis_%d" % k, "vertebra_%d" % k, Vector3(0, 0.04, 0.05), Vector3(-20, 0, 0), "cono", [0.025, 0.006, 0.12, 5], "hueso", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	_q(l, "cabeza", "vertebra_3", Vector3(0, 0.1, -0.01), Vector3(4, 0, 0), "cono", [0.075, 0.05, 0.36, 12], "marfil", Vector3(0, 0.02, -0.12), Vector3(-90, 0, 0), Vector3(1, 1, 1.2))
	_q(l, "ojal", "cabeza", Vector3(0, 0.03, 0.0), NULO, "toro", [0.05, 0.09], "hueso", NULO, Vector3(0, 0, 90))
	_q(l, "ojo_*", "cabeza", Vector3(0.06, 0.05, -0.12), NULO, "esfera", [0.026], "ojo_frio")
	_q(l, "hebra", "cabeza", Vector3(0, 0.0, -0.3), Vector3(10, 0, 0), "cono", [0.004, 0.009, 0.7, 5], "hilo", Vector3(0, -0.34, 0))
	_q(l, "plomada", "hebra", Vector3(0, -0.7, 0), NULO, "cono", [0.004, 0.035, 0.12, 8], "bronce", Vector3(0, -0.05, 0))
	_tramo(l, "brazo_*", "vertebra_1", Vector3(0.07, 0.05, -0.02), Vector3(40, 0, 34), 0.3, 0.025, 0.018, "hueso")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.3, 0), Vector3(50, 0, -40), 0.28, 0.018, 0.012, "hueso")
	_q(l, "garfio_*", "antebrazo_*", Vector3(0, -0.29, 0), Vector3(0, 0, 0), "toro", [0.026, 0.046], "acero", Vector3(0, -0.02, 0), Vector3(0, 0, 90))
	_aro(l, "cabeza", Vector3(0, 0.24, 0), 0.12)


## El farol del andén, doblado de tanto mirar para abajo. De la barra le cuelgan los sombreros que se olvidaron los que no están.
static func _farolero(l: Array) -> void:
	_q(l, "base", "raiz", Vector3(0, 0.16, 0), NULO, "cono", [0.24, 0.13, 0.28, 12], "hierro", Vector3(0, 0.05, 0))
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_q(l, "voluta_%d" % k, "base", Vector3(sin(a) * 0.16, 0.02, cos(a) * 0.16), Vector3(0, rad_to_deg(a), 0), "caja", [0.09, 0.08, 0.36], "hierro", Vector3(0, -0.02, 0.12))
		_q(l, "una_%d" % k, "voluta_%d" % k, Vector3(0, -0.04, 0.28), NULO, "esfera", [0.085], "bronce", Vector3(0, -0.01, 0))
	_q(l, "poste_0", "base", Vector3(0, 0.16, 0), NULO, "cono", [0.075, 0.055, 0.8, 12], "hierro", Vector3(0, 0.38, 0))
	_q(l, "nudo_0", "poste_0", Vector3(0, 0.76, 0), NULO, "toro", [0.045, 0.1], "bronce")
	_q(l, "poste_1", "poste_0", Vector3(0, 0.76, 0), Vector3(8, 0, 0), "cono", [0.055, 0.045, 0.72, 12], "hierro", Vector3(0, 0.34, 0))
	_q(l, "nudo_1", "poste_1", Vector3(0, 0.68, 0), NULO, "toro", [0.04, 0.085], "bronce")
	_q(l, "poste_2", "poste_1", Vector3(0, 0.68, 0), Vector3(-34, 0, 0), "cono", [0.045, 0.036, 0.36, 10], "hierro", Vector3(0, 0.17, 0))
	_q(l, "poste_3", "poste_2", Vector3(0, 0.33, 0), Vector3(-60, 0, 0), "cono", [0.036, 0.03, 0.34, 10], "hierro", Vector3(0, 0.15, 0))
	_q(l, "gancho", "poste_3", Vector3(0, 0.32, 0), Vector3(86, 0, 0), "toro", [0.026, 0.05], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "gancho", Vector3(0, -0.04, 0), NULO, "cono", [0.2, 0.05, 0.14, 6], "hierro", Vector3(0, -0.06, 0))
	_q(l, "vidrio", "cabeza", Vector3(0, -0.13, 0), NULO, "cono", [0.12, 0.17, 0.34, 6], "vidrio", Vector3(0, -0.16, 0))
	for k in 3:
		var b := TAU * k / 3.0
		_q(l, "varilla_%d" % k, "cabeza", Vector3(sin(b) * 0.155, -0.12, cos(b) * 0.155), Vector3(-9 * cos(b), 0, 9 * sin(b)), "cono", [0.014, 0.014, 0.36, 5], "bronce", Vector3(0, -0.17, 0))
	_q(l, "culote", "cabeza", Vector3(0, -0.47, 0), NULO, "cono", [0.05, 0.14, 0.08, 6], "hierro")
	_q(l, "llama", "vidrio", Vector3(0, -0.28, 0), NULO, "cono", [0.06, 0.004, 0.2, 9], "lampara", Vector3(0, 0.09, 0))
	_q(l, "ojo_*", "vidrio", Vector3(0.06, -0.1, -0.13), NULO, "esfera", [0.026], "ojo_frio")
	_q(l, "travesano", "poste_1", Vector3(0, 0.36, 0), Vector3(-8, 0, 0), "cono", [0.024, 0.024, 0.92, 8], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "sombrero", "travesano", Vector3(0.36, -0.06, 0), Vector3(20, 0, -14), "cono", [0.15, 0.15, 0.025, 14], "luto")
	_q(l, "copa", "sombrero", NULO, NULO, "cono", [0.09, 0.1, 0.15, 14], "luto", Vector3(0, 0.08, 0))
	_q(l, "boina", "travesano", Vector3(-0.38, -0.05, 0), Vector3(0, 0, 18), "esfera", [0.13, 0.1], "pano_rojo")
	_q(l, "bufanda", "travesano", Vector3(-0.2, 0.0, 0), NULO, "caja", [0.13, 0.7, 0.03], "pano_verde", Vector3(0, -0.32, -0.03))
	_q(l, "fleco", "bufanda", Vector3(0, -0.66, -0.03), NULO, "prisma", [0.13, 0.12, 0.03], "pano_verde", Vector3(0, -0.04, 0), Vector3(180, 0, 0))
	_q(l, "paraguas", "travesano", Vector3(0.18, 0, 0), Vector3(4, 0, 0), "cono", [0.008, 0.055, 0.66, 8], "luto", Vector3(0, -0.38, 0))
	_q(l, "puno_paraguas", "travesano", Vector3(0.18, -0.02, 0), NULO, "toro", [0.026, 0.05], "caoba", NULO, Vector3(90, 0, 0))
	_q(l, "reloj", "poste_0", Vector3(0, 0.52, -0.07), NULO, "cono", [0.11, 0.11, 0.05, 16], "marfil", NULO, Vector3(90, 0, 0))
	_q(l, "aguja_reloj", "reloj", Vector3(0, 0.03, -0.03), Vector3(0, 0, 24), "caja", [0.016, 0.09, 0.012], "hueco")
	_aro(l, "poste_2", Vector3(0, 0.55, 0), 0.16)


## Un gramófono con la bocina vendada: no ve a quién despide. Los discos rotos los lleva a la espalda, como quien lleva cartas.
static func _gramofono(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 0.62, 0), NULO, "caja", [0.66, 0.34, 0.62], "caoba")
	_q(l, "moldura", "caja", Vector3(0, -0.16, 0), NULO, "caja", [0.74, 0.06, 0.7], "mango")
	_q(l, "borde", "caja", Vector3(0, 0.17, 0), NULO, "caja", [0.72, 0.05, 0.68], "mango")
	_q(l, "rejilla", "caja", Vector3(0, 0, -0.315), NULO, "caja", [0.42, 0.18, 0.02], "laton")
	for k in 4:
		_q(l, "barrote_%d" % k, "rejilla", Vector3(-0.15 + 0.1 * k, 0, -0.012), NULO, "caja", [0.03, 0.16, 0.02], "hueco")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "caja", Vector3(0.29, -0.16, -0.26 + 0.52 * k), Vector3(8 - 16 * k, 0, 8), 0.38, 0.07, 0.04, "mango")
		_q(l, "zarpa_*%d" % k, "pata_*%d" % k, Vector3(0, -0.4, -0.02), Vector3(-8 + 16 * k, 0, -8), "esfera", [0.075, 0.12], "laton")
	_q(l, "plato", "caja", Vector3(0, 0.21, 0), NULO, "cono", [0.29, 0.29, 0.04, 24], "hierro")
	_q(l, "disco", "plato", Vector3(0, 0.03, 0), Vector3(2, 0, 0), "cono", [0.3, 0.3, 0.018, 26], "vinilo")
	_q(l, "etiqueta", "disco", Vector3(0, 0.012, 0), NULO, "cono", [0.09, 0.09, 0.012, 14], "etiqueta")
	_q(l, "surco", "disco", Vector3(0, 0.006, 0), NULO, "toro", [0.19, 0.21], "vacio")
	_q(l, "manivela", "caja", Vector3(0.34, 0.02, 0.1), NULO, "cono", [0.02, 0.02, 0.18, 7], "acero", Vector3(0.08, 0, 0), Vector3(0, 0, 90))
	_q(l, "codo_manivela", "manivela", Vector3(0.17, 0, 0), NULO, "caja", [0.03, 0.2, 0.04], "acero", Vector3(0, 0.08, 0))
	_q(l, "perilla", "codo_manivela", Vector3(0.04, 0.17, 0), NULO, "capsula", [0.03, 0.12], "caoba", NULO, Vector3(0, 0, 90))
	_q(l, "cuello", "caja", Vector3(0, 0.18, 0.28), Vector3(6, 0, 0), "cono", [0.06, 0.05, 0.44, 10], "laton", Vector3(0, 0.2, 0))
	_q(l, "codo", "cuello", Vector3(0, 0.42, 0), NULO, "esfera", [0.075], "laton")
	_q(l, "bocina", "codo", NULO, Vector3(14, 0, 0), "cono", [0.055, 0.13, 0.36, 14], "laton", Vector3(0, 0, -0.18), Vector3(-90, 0, 0))
	_q(l, "campana", "bocina", Vector3(0, 0, -0.34), NULO, "cono", [0.13, 0.4, 0.28, 18], "laton", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "labio", "campana", Vector3(0, 0, -0.26), NULO, "toro", [0.36, 0.43], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "campana", Vector3(0, 0, -0.262), NULO, "cono", [0.3, 0.3, 0.012, 18], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "venda", "campana", Vector3(0, 0.08, -0.27), Vector3(0, 0, 6), "caja", [0.86, 0.16, 0.05], "lino")
	_q(l, "venda_2", "campana", Vector3(0, -0.04, -0.28), Vector3(0, 0, -10), "caja", [0.84, 0.12, 0.04], "lino")
	_q(l, "nudo", "campana", Vector3(0.4, 0.1, -0.2), Vector3(0, 0, 30), "prisma", [0.1, 0.34, 0.03], "lino", Vector3(0, -0.12, 0.03), Vector3(180, 0, 0))
	_q(l, "pivote", "caja", Vector3(-0.27, 0.19, 0.22), NULO, "cono", [0.045, 0.036, 0.16, 9], "acero", Vector3(0, 0.07, 0))
	_q(l, "brazo", "pivote", Vector3(0, 0.15, 0), Vector3(-10, -26, 0), "capsula", [0.026, 0.44], "acero", Vector3(0, 0, -0.2), Vector3(90, 0, 0))
	_q(l, "capsula", "brazo", Vector3(0, -0.02, -0.4), NULO, "cono", [0.06, 0.06, 0.05, 12], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "pua", "capsula", Vector3(0, -0.05, -0.02), Vector3(16, 0, 0), "cono", [0.004, 0.016, 0.1, 6], "acero", Vector3(0, -0.04, 0))
	for k in 3:
		_q(l, "roto_%d" % k, "caja", Vector3(-0.12 + 0.12 * k, 0.06, 0.34 + 0.014 * k), Vector3(8, 0, 10 * k - 10), "cono", [0.24, 0.24, 0.016, 7 + k], "vinilo", Vector3(0, 0.1, 0), Vector3(90, 0, 0))
	_aro(l, "codo", Vector3(0, 0.5, -0.3), 0.18)


## Galgo de lacre que se derritió corriendo. En el flanco le estamparon un escudo y del collar le cuelga la última firma que olió.
static func _lebrel(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.84, 0.04), Vector3(4, 0, 0), "capsula", [0.15, 0.78], "lacre", NULO, Vector3(90, 0, 0), Vector3(0.9, 1, 1.15))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.05, -0.28), NULO, "esfera", [0.19, 0.46], "lacre", NULO, NULO, Vector3(0.85, 1, 1))
	_q(l, "anca", "cuerpo", Vector3(0, -0.01, 0.32), NULO, "esfera", [0.16, 0.36], "lacre", NULO, NULO, Vector3(0.95, 1, 1.05))
	for k in 5:
		_q(l, "chorreo_%d" % k, "cuerpo", Vector3(-0.08 + 0.05 * (k % 3), -0.12 - 0.02 * (k % 2), -0.16 + 0.11 * k), NULO, "capsula", [0.024, 0.18 + 0.05 * (k % 3)], "lacre_hondo", Vector3(0, -0.05, 0))
	_q(l, "sello_*", "cuerpo", Vector3(0.135, 0.03, 0.06), NULO, "cono", [0.13, 0.11, 0.05, 11], "lacre_hondo", NULO, Vector3(0, 0, -90))
	_q(l, "escudo_*", "sello_*", Vector3(0.025, 0, 0), NULO, "toro", [0.05, 0.075], "oro", NULO, Vector3(0, 0, 90))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.1, -0.36), Vector3(-42, 0, 0), "cono", [0.11, 0.07, 0.38, 11], "lacre", Vector3(0, 0.15, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.14, 0), Vector3(4, 0, 0), "toro", [0.075, 0.115], "oro")
	_q(l, "cinta", "collar", Vector3(0.02, -0.04, -0.1), Vector3(40, 0, 6), "caja", [0.08, 0.32, 0.012], "papel", Vector3(0, -0.14, 0))
	_q(l, "firma", "cinta", Vector3(0, -0.2, -0.01), Vector3(0, 0, 14), "caja", [0.05, 0.014, 0.008], "tinta")
	_q(l, "cabeza", "cuello", Vector3(0, 0.33, 0), Vector3(36, 0, 0), "esfera", [0.085, 0.17], "lacre", Vector3(0, 0.03, -0.02), NULO, Vector3(0.9, 1, 1.2))
	_q(l, "hocico", "cabeza", Vector3(0, 0.02, -0.09), Vector3(-6, 0, 0), "cono", [0.058, 0.028, 0.26, 9], "lacre", Vector3(0, 0, -0.11), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.012, -0.24), NULO, "esfera", [0.03], "tinta")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.035, -0.08), Vector3(-10, 0, 0), "cono", [0.036, 0.016, 0.2, 8], "lacre_hondo", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	for k in 2:
		_q(l, "colmillo_*%d" % k, "hocico", Vector3(0.024 - 0.006 * k, -0.03, -0.2 + 0.07 * k), NULO, "cono", [0.002, 0.01, 0.055, 5], "marfil", Vector3(0, -0.012, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.058, 0.06, -0.075), NULO, "esfera", [0.018], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.05, 0.08, 0.03), Vector3(40, 0, -14), "prisma", [0.06, 0.18, 0.024], "lacre_hondo", Vector3(0, 0.07, 0))
	for k in 2:
		var z := -0.3 + 0.66 * k
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.09, -0.08, z), Vector3(-10 + 22 * k, 0, 2), 0.36, 0.062, 0.034, "lacre")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.36, 0), Vector3(18 - 44 * k, 0, -2), 0.36, 0.032, 0.02, "lacre")
		_q(l, "zarpa_*%d" % k, "cana_*%d" % k, Vector3(0, -0.35, -0.03), Vector3(-12 + 18 * k, 0, 0), "esfera", [0.046, 0.06], "lacre_hondo", NULO, NULO, Vector3(0.9, 1, 1.5))
	for k in 4:
		var padre := "cuerpo" if k == 0 else "cola_%d" % (k - 1)
		_q(l, "cola_%d" % k, padre, Vector3(0, 0.02, 0.44) if k == 0 else Vector3(0, 0, 0.17), Vector3(38 if k == 0 else -16, 0, 0), "caja", [0.07 - 0.008 * k, 0.016, 0.19], "pano_rojo", Vector3(0, 0, 0.085))
	_aro(l, "cabeza", Vector3(0, 0.26, 0), 0.1)


## Mosca de escritorio: el abdomen es un tintero, la trompa una pluma de acero, y las alas dos contratos firmados sin leer.
static func _mosca(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.36, 0), Vector3(14, 0, 0), "esfera", [0.2, 0.36], "quitina", NULO, NULO, Vector3(1, 1, 1.2))
	for k in 5:
		_q(l, "cerda_%d" % k, "cuerpo", Vector3(-0.1 + 0.05 * k, 0.15, 0.04 * (k % 2)), Vector3(24, 0, 24 - 12 * k), "cono", [0.01, 0.002, 0.18, 5], "quitina", Vector3(0, 0.07, 0))
	_q(l, "cintura", "cuerpo", Vector3(0, -0.01, 0.2), NULO, "toro", [0.09, 0.15], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "abdomen", "cuerpo", Vector3(0, -0.02, 0.22), Vector3(20, 0, 0), "cono", [0.13, 0.23, 0.42, 12], "vidrio", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
	_q(l, "carga", "abdomen", Vector3(0, -0.03, 0.18), NULO, "esfera", [0.16, 0.3], "tinta_azul")
	for k in 3:
		_q(l, "banda_%d" % k, "abdomen", Vector3(0, 0, 0.08 + 0.12 * k), NULO, "toro", [0.15 + 0.03 * k, 0.185 + 0.03 * k], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "tapon", "abdomen", Vector3(0, 0, 0.4), NULO, "cono", [0.1, 0.07, 0.08, 10], "corcho", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.24), Vector3(-10, 0, 0), "esfera", [0.12, 0.22], "quitina")
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.04, -0.04), NULO, "esfera", [0.1, 0.2], "ojo_rojo", NULO, NULO, Vector3(0.8, 1, 1))
	_q(l, "reja_*", "ojo_*", Vector3(0.03, 0, -0.01), NULO, "toro", [0.07, 0.092], "quitina", NULO, Vector3(0, 0, 80))
	_q(l, "antena_*", "cabeza", Vector3(0.03, 0.09, -0.08), Vector3(-50, 0, -20), "cono", [0.008, 0.003, 0.16, 5], "quitina", Vector3(0, 0.07, 0))
	_q(l, "portapluma", "cabeza", Vector3(0, -0.06, -0.08), Vector3(-44, 0, 0), "cono", [0.036, 0.03, 0.2, 9], "caoba", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "plumin", "portapluma", Vector3(0, 0, -0.18), NULO, "cono", [0.036, 0.002, 0.26, 4], "acero", Vector3(0, 0, -0.12), Vector3(-90, 0, 0), Vector3(1, 1, 0.5))
	_q(l, "gota", "plumin", Vector3(0, -0.005, -0.23), NULO, "esfera", [0.02], "tinta_azul")
	_q(l, "ala_*", "cuerpo", Vector3(0.12, 0.13, 0.02), Vector3(8, -30, 16), "caja", [0.72, 0.012, 0.32], "papel", Vector3(0.36, 0, 0.06))
	for k in 4:
		_q(l, "renglon_*%d" % k, "ala_*", Vector3(0.36, 0.01, -0.04 + 0.06 * k), NULO, "caja", [0.54 - 0.09 * (k % 3), 0.008, 0.014], "tinta")
	_q(l, "rubrica_*", "ala_*", Vector3(0.56, 0.01, 0.17), Vector3(0, 24, 0), "toro", [0.036, 0.05], "tinta_azul", NULO, NULO, Vector3(1.6, 0.6, 0.7))
	_q(l, "balancin_*", "cuerpo", Vector3(0.14, 0.04, 0.16), Vector3(0, 0, -70), "cono", [0.008, 0.024, 0.14, 7], "laton", Vector3(0, 0.06, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.1, -0.12, -0.12 + 0.12 * k), Vector3(30 - 30 * k, 0, 48), 0.2, 0.018, 0.013, "quitina")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.2, 0), Vector3(10 - 20 * k, 0, -60), 0.26, 0.013, 0.004, "quitina")
	_aro(l, "cuerpo", Vector3(0, 0.42, 0), 0.14)


## Costillar parado que ordena llaves de casas demolidas: cada costilla tiene su gancho y cada gancho una puerta que ya no está.
static func _llavero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.0, 0), NULO, "caja", [0.32, 0.13, 0.2], "bronce")
	_tramo(l, "muslo_*", "cadera", Vector3(0.12, -0.04, 0), Vector3(8, 0, 4), 0.46, 0.05, 0.036, "hierro")
	_q(l, "rodilla_*", "muslo_*", Vector3(0, -0.46, 0), NULO, "toro", [0.026, 0.066], "laton", NULO, Vector3(0, 0, 90))
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.46, 0), Vector3(-14, 0, -4), 0.46, 0.036, 0.028, "hierro")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.46, -0.04), Vector3(6, 0, 0), "caja", [0.1, 0.07, 0.24], "bronce")
	_q(l, "columna", "cadera", Vector3(0, 0.05, 0.05), Vector3(-6, 0, 0), "cono", [0.05, 0.036, 0.8, 10], "bronce", Vector3(0, 0.38, 0))
	for k in 4:
		var y := 0.24 + 0.14 * k
		_q(l, "costilla_%d" % k, "columna", Vector3(0, y, -0.11), Vector3(-8, 0, 0), "toro", [0.17 + 0.02 * k, 0.205 + 0.02 * k], "hueso", NULO, NULO, Vector3(1.15, 1.3, 0.8))
	for k in 7:
		var b := -1.35 + 0.45 * k
		var fila := k % 3
		var r := 0.19 + 0.02 * fila
		_q(l, "llave_%d" % k, "costilla_%d" % (1 + fila), Vector3(sin(b) * r * 1.15, -0.02, -cos(b) * r * 0.8), Vector3(0, rad_to_deg(-b) + 90, 0), "toro", [0.022, 0.042], "laton" if k % 2 == 0 else "oxido", Vector3(0, -0.03, 0), Vector3(0, 0, 90))
		_q(l, "tija_%d" % k, "llave_%d" % k, Vector3(0, -0.06, 0), NULO, "cono", [0.009, 0.011, 0.18, 6], "laton" if k % 2 == 0 else "oxido", Vector3(0, -0.08, 0))
		_q(l, "paleton_%d" % k, "tija_%d" % k, Vector3(0, -0.14, 0.03), NULO, "caja", [0.012, 0.05, 0.05], "laton" if k % 2 == 0 else "oxido")
	_q(l, "clavicula", "columna", Vector3(0, 0.76, 0), NULO, "cono", [0.04, 0.04, 0.66, 9], "bronce", NULO, Vector3(0, 0, 90))
	# La cabeza es el ojo de una llave enorme: por ahí mira.
	_q(l, "cabeza", "columna", Vector3(0, 0.8, -0.02), Vector3(6, 0, 0), "toro", [0.1, 0.19], "laton", Vector3(0, 0.24, 0), Vector3(90, 0, 0), Vector3(1, 1.1, 1.1))
	_q(l, "lobulo_*", "cabeza", Vector3(0.17, 0.12, 0), NULO, "toro", [0.045, 0.095], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "nuca", "cabeza", Vector3(0, 0.03, 0), NULO, "cono", [0.055, 0.06, 0.12, 10], "laton")
	_q(l, "ojo_*", "cabeza", Vector3(0.052, 0.26, 0), NULO, "esfera", [0.036], "ojo")
	_tramo(l, "brazo_*", "clavicula", Vector3(0.33, 0, 0), Vector3(6, 0, 10), 0.42, 0.036, 0.028, "hierro")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(28, 0, -8), 0.4, 0.028, 0.022, "hierro")
	_q(l, "llavon", "antebrazo_d", Vector3(0, -0.4, 0), Vector3(50, 0, 0), "cono", [0.026, 0.026, 0.66, 9], "acero", Vector3(0, -0.24, 0))
	_q(l, "diente_0", "llavon", Vector3(0, -0.52, -0.07), NULO, "caja", [0.03, 0.07, 0.12], "acero")
	_q(l, "diente_1", "llavon", Vector3(0, -0.4, -0.06), NULO, "caja", [0.03, 0.06, 0.1], "acero")
	_q(l, "argolla", "antebrazo_i", Vector3(0, -0.52, 0), NULO, "toro", [0.12, 0.145], "hierro", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "manojo_%d" % k, "argolla", Vector3(0, -0.12, -0.06 + 0.04 * k), Vector3(-24 + 16 * k, 0, 0), "caja", [0.014, 0.2, 0.034], "laton" if k % 2 == 0 else "acero", Vector3(0, -0.08, 0))
	_aro(l, "cabeza", Vector3(0, 0.6, 0), 0.14)


## Un pasaporte que se abre solo por la página que no querés ver. Las tapas son alas y la foto parpadea.
static func _pasaporte(l: Array) -> void:
	_q(l, "lomo", "raiz", Vector3(0, 1.42, 0), Vector3(-18, 0, 0), "cono", [0.045, 0.045, 0.76, 9], "cuero_rojo")
	_q(l, "tapa_*", "lomo", Vector3(0.02, 0, 0.01), Vector3(0, -24, 0), "caja", [0.58, 0.76, 0.03], "cuero_rojo", Vector3(0.29, 0, 0))
	_q(l, "escudo_*", "tapa_*", Vector3(0.3, 0.08, 0.018), NULO, "toro", [0.07, 0.1], "oro", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "canto_*%d" % k, "tapa_*", Vector3(0.55, 0.35 - 0.7 * k, 0), NULO, "caja", [0.09, 0.09, 0.045], "laton")
	for k in 3:
		_q(l, "hoja_*%d" % k, "lomo", Vector3(0.015, 0, -0.02 - 0.012 * k), Vector3(0, -12 + 14 * k, 0), "caja", [0.52 - 0.03 * k, 0.68, 0.008], "papel", Vector3(0.26 - 0.015 * k, 0, 0))
	_q(l, "foto", "hoja_i2", Vector3(-0.24, 0.14, -0.012), NULO, "caja", [0.24, 0.3, 0.014], "papel_viejo")
	_q(l, "busto", "foto", Vector3(0, -0.09, -0.01), NULO, "esfera", [0.09, 0.16], "tinta", NULO, NULO, Vector3(1, 1, 0.2))
	_q(l, "rostro", "foto", Vector3(0, 0.03, -0.01), NULO, "esfera", [0.06, 0.15], "tinta", NULO, NULO, Vector3(1, 1, 0.3))
	_q(l, "ojo_*", "foto", Vector3(0.024, 0.04, -0.026), NULO, "esfera", [0.014], "ojo_rojo")
	for k in 4:
		_q(l, "renglon_%d" % k, "hoja_i2", Vector3(-0.24, -0.1 - 0.055 * k, -0.007), NULO, "caja", [0.34 - 0.05 * (k % 2), 0.016, 0.006], "tinta")
	_q(l, "visado", "hoja_d2", Vector3(0.24, 0.12, -0.008), Vector3(0, 0, 18), "toro", [0.1, 0.13], "lacre", NULO, Vector3(90, 0, 0))
	_q(l, "aspa_0", "visado", NULO, Vector3(0, 0, 45), "caja", [0.2, 0.026, 0.01], "lacre")
	_q(l, "aspa_1", "visado", NULO, Vector3(0, 0, -45), "caja", [0.2, 0.026, 0.01], "lacre")
	_q(l, "timbre", "hoja_d2", Vector3(0.22, -0.2, -0.008), Vector3(0, 0, -8), "caja", [0.26, 0.14, 0.008], "tinta_azul")
	for k in 4:
		var padre := "lomo" if k == 0 else "cinta_%d" % (k - 1)
		_q(l, "cinta_%d" % k, padre, Vector3(0, -0.37, 0) if k == 0 else Vector3(0, -0.15, 0), Vector3(-14, 0, 0), "caja", [0.05, 0.17, 0.012], "pano_rojo", Vector3(0, -0.07, 0))
	_q(l, "garra_*", "lomo", Vector3(0.06, -0.38, 0), Vector3(14, 0, 10), "cono", [0.004, 0.022, 0.2, 5], "laton", Vector3(0, -0.08, 0))
	_aro(l, "lomo", Vector3(0, 0.6, 0), 0.14)


## Polilla con alas de vinilo: donde las otras tienen ocelos ésta tiene surcos, y le faltan los pedazos que se comió.
static func _polilla(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.4, 0), Vector3(-30, 0, 0), "esfera", [0.17, 0.4], "pelusa_clara", NULO, NULO, Vector3(1.1, 1, 1))
	_q(l, "gola", "cuerpo", Vector3(0, 0.15, -0.02), NULO, "toro", [0.08, 0.19], "pelusa")
	for k in 5:
		var padre := "cuerpo" if k == 0 else "anillo_%d" % (k - 1)
		_q(l, "anillo_%d" % k, padre, Vector3(0, -0.2, 0.02) if k == 0 else Vector3(0, -0.1, 0), Vector3(-6, 0, 0), "esfera", [0.135 - 0.018 * k, 0.17], "pelusa" if k % 2 == 0 else "pelusa_clara")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.25, -0.02), Vector3(28, 0, 0), "esfera", [0.12, 0.22], "pelusa")
	_q(l, "ojo_*", "cabeza", Vector3(0.085, 0.02, -0.065), NULO, "esfera", [0.052], "ojo")
	_q(l, "trompa", "cabeza", Vector3(0, -0.06, -0.1), NULO, "toro", [0.026, 0.046], "acero", Vector3(0, -0.02, -0.02), Vector3(0, 0, 90))
	# Las antenas son dos brazos de tocadiscos, con su púa.
	_q(l, "antena_*", "cabeza", Vector3(0.045, 0.08, -0.04), Vector3(-36, 0, -30), "cono", [0.014, 0.01, 0.34, 7], "acero", Vector3(0, 0.16, 0))
	_q(l, "capsula_*", "antena_*", Vector3(0, 0.34, 0), Vector3(-40, 0, 0), "caja", [0.04, 0.09, 0.05], "laton", Vector3(0, 0.03, 0))
	_q(l, "pua_*", "capsula_*", Vector3(0, 0.07, -0.03), Vector3(-50, 0, 0), "cono", [0.009, 0.001, 0.07, 5], "acero", Vector3(0, 0.03, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.12, 0.08, 0.06), Vector3(30, 0, 12), "cono", [0.42, 0.42, 0.018, 26], "vinilo", Vector3(0.44, 0.1, 0), Vector3(90, 0, 0))
	_q(l, "etiqueta_*", "ala_*", Vector3(0.44, 0.1, 0), NULO, "cono", [0.13, 0.13, 0.03, 16], "etiqueta", NULO, Vector3(90, 0, 0))
	_q(l, "eje_*", "ala_*", Vector3(0.44, 0.1, 0), NULO, "esfera", [0.026], "hueco")
	for k in 2:
		_q(l, "surco_*%d" % k, "ala_*", Vector3(0.44, 0.1, 0), NULO, "toro", [0.23 + 0.1 * k, 0.245 + 0.1 * k], "pano_gris" if k == 0 else "vacio", NULO, Vector3(90, 0, 0))
	_q(l, "mordida_*", "ala_*", Vector3(0.78, 0.33, 0), NULO, "cono", [0.12, 0.12, 0.026, 9], "ala", NULO, Vector3(90, 0, 0))
	_q(l, "alita_*", "cuerpo", Vector3(0.1, -0.08, 0.08), Vector3(30, 0, -28), "cono", [0.27, 0.27, 0.016, 22], "vinilo", Vector3(0.28, -0.12, 0.01), Vector3(90, 0, 0))
	_q(l, "etiquetita_*", "alita_*", Vector3(0.28, -0.12, 0.01), NULO, "cono", [0.085, 0.085, 0.026, 12], "ficha_rosa", NULO, Vector3(90, 0, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.09, 0.08 - 0.09 * k, -0.12), Vector3(50, 0, 24), 0.24, 0.016, 0.006, "quitina")
	_aro(l, "cabeza", Vector3(0, 0.28, 0), 0.12)


## El uniforme que un error de copia nombró dueño de todo. Adentro del cuello no hay nadie: la gorra flota donde iría la cara.
static func _prefecto(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.06, 0), NULO, "cono", [0.26, 0.23, 0.22, 14], "pano_azul", NULO, NULO, Vector3(1.05, 1, 0.8))
	_tramo(l, "muslo_*", "cadera", Vector3(0.14, -0.06, 0), Vector3(3, 0, 3), 0.48, 0.13, 0.1, "pano_azul")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.48, 0), Vector3(-5, 0, -3), 0.44, 0.1, 0.085, "cuero_negro")
	_q(l, "bota_*", "pierna_*", Vector3(0, -0.45, -0.06), NULO, "caja", [0.17, 0.13, 0.36], "cuero_negro")
	_q(l, "franja_*", "muslo_*", Vector3(0.115, -0.24, 0), NULO, "caja", [0.02, 0.46, 0.05], "oro")
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-3, 0, 0), "cono", [0.24, 0.38, 0.74, 16], "pano_azul", Vector3(0, 0.36, 0), NULO, Vector3(1.1, 1, 0.72))
	_q(l, "faja", "torso", Vector3(0, 0.06, 0), NULO, "cono", [0.27, 0.28, 0.12, 16], "pano_rojo", NULO, NULO, Vector3(1.1, 1, 0.74))
	_q(l, "hebilla", "faja", Vector3(0, 0, -0.21), NULO, "caja", [0.13, 0.13, 0.03], "oro")
	for k in 5:
		_q(l, "boton_*%d" % k, "torso", Vector3(0.08 + 0.008 * k, 0.18 + 0.11 * k, -0.2 - 0.016 * k), NULO, "esfera", [0.026], "oro")
	for k in 3:
		_q(l, "medalla_%d" % k, "torso", Vector3(-0.27 + 0.07 * k, 0.5, -0.24), Vector3(-6, 0, 0), "cono", [0.036, 0.036, 0.02, 9], "oro" if k != 1 else "lacre", Vector3(0, -0.06, 0), Vector3(90, 0, 0))
		_q(l, "pasador_%d" % k, "medalla_%d" % k, Vector3(0, 0, 0.004), NULO, "caja", [0.05, 0.08, 0.012], "pano_rojo" if k != 1 else "pano_verde")
	_q(l, "charretera_*", "torso", Vector3(0.38, 0.7, 0), Vector3(0, 0, -8), "cono", [0.16, 0.13, 0.07, 14], "oro")
	for k in 4:
		_q(l, "canuto_*%d" % k, "charretera_*", Vector3(0.05 + 0.03 * k, -0.02, -0.12 + 0.08 * k), NULO, "capsula", [0.018, 0.15], "oro", Vector3(0, -0.06, 0))
	_q(l, "cuello", "torso", Vector3(0, 0.71, 0), NULO, "cono", [0.17, 0.19, 0.22, 14], "pano_azul", Vector3(0, 0.08, 0))
	_q(l, "vacio_cuello", "cuello", Vector3(0, 0.185, 0), NULO, "cono", [0.165, 0.165, 0.03, 14], "hueco")
	_q(l, "bruma", "cuello", Vector3(0, 0.2, 0), NULO, "cono", [0.13, 0.05, 0.24, 9], "vacio", Vector3(0, 0.09, 0))
	_q(l, "gorra", "cuello", Vector3(0, 0.42, -0.02), Vector3(6, 0, 0), "cono", [0.2, 0.3, 0.17, 18], "pano_azul", Vector3(0, 0.02, 0))
	_q(l, "cinta_gorra", "gorra", Vector3(0, -0.06, 0), NULO, "cono", [0.205, 0.215, 0.07, 18], "pano_rojo")
	_q(l, "visera", "gorra", Vector3(0, -0.09, -0.15), Vector3(-14, 0, 0), "caja", [0.32, 0.025, 0.2], "cuero_negro")
	_q(l, "escarapela", "gorra", Vector3(0, 0.03, -0.25), Vector3(-14, 0, 0), "cono", [0.06, 0.06, 0.04, 8], "oro", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "gorra", Vector3(0.07, -0.13, -0.08), NULO, "esfera", [0.032], "ojo_rojo")
	_tramo(l, "brazo_*", "torso", Vector3(0.42, 0.62, 0), Vector3(4, 0, 8), 0.42, 0.105, 0.085, "pano_azul")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(24, 0, -6), 0.38, 0.085, 0.075, "pano_azul")
	_q(l, "vuelta_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "cono", [0.1, 0.095, 0.12, 12], "pano_rojo")
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.45, 0), NULO, "caja", [0.12, 0.17, 0.14], "guante")
	# El sello del cargo, a modo de bastón: es lo único suyo que pesa.
	_q(l, "baston", "guante_d", Vector3(0, -0.02, -0.02), Vector3(-24, 0, 0), "cono", [0.032, 0.032, 1.3, 9], "caoba", Vector3(0, 0.12, 0))
	_q(l, "maza", "baston", Vector3(0, 0.78, 0), NULO, "cono", [0.1, 0.17, 0.18, 14], "bronce")
	_q(l, "goma_maza", "maza", Vector3(0, 0.1, 0), NULO, "cono", [0.17, 0.17, 0.05, 14], "goma")
	_q(l, "capa", "torso", Vector3(0, 0.66, 0.24), Vector3(8, 0, 0), "caja", [0.74, 1.36, 0.04], "pano_rojo", Vector3(0, -0.66, 0.02))
	for k in 6:
		_q(l, "expediente_%d" % k, "capa", Vector3(-0.24 + 0.24 * (k % 3), -0.42 if k < 3 else -0.86, 0.05), Vector3(0, 0, 8 * (k % 3) - 6), "caja", [0.2, 0.28, 0.025], "papel" if k % 2 == 0 else "papel_viejo")
	_aro(l, "gorra", Vector3(0, 0.26, 0), 0.2)


## Salamandra plegada con las actas donde figura su nombre. Las quema de a una, y las va siendo.
static func _folio(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, 0), NULO, "prisma", [0.46, 0.3, 0.72], "papel")
	_q(l, "vientre", "cuerpo", Vector3(0, -0.15, 0), NULO, "prisma", [0.44, 0.14, 0.7], "papel_viejo", Vector3(0, -0.05, 0), Vector3(180, 0, 0))
	for k in 5:
		_q(l, "acta_%d" % k, "cuerpo", Vector3(0, 0.06, -0.3 + 0.14 * k), Vector3(34, 0, 0), "caja", [0.32 - 0.03 * absi(k - 2), 0.3 - 0.02 * absi(k - 2), 0.012], "papel" if k % 2 == 0 else "ficha_rosa", Vector3(0, 0.1, 0))
		_q(l, "filo_%d" % k, "acta_%d" % k, Vector3(0, 0.24 - 0.01 * absi(k - 2), 0), Vector3(0, 0, 4 * (k - 2)), "caja", [0.3 - 0.03 * absi(k - 2), 0.05, 0.02], "brasa")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.0, -0.36), Vector3(10, 0, 0), "prisma", [0.34, 0.2, 0.2], "papel_viejo", Vector3(0, 0, -0.05))
	_q(l, "cabeza", "cuello", Vector3(0, 0.01, -0.14), Vector3(-12, 0, 0), "prisma", [0.4, 0.17, 0.4], "papel", Vector3(0, 0.02, -0.15))
	_q(l, "hocico", "cabeza", Vector3(0, -0.01, -0.36), NULO, "prisma", [0.13, 0.26, 0.09], "papel", Vector3(0, 0, -0.05), Vector3(-90, 0, 0), Vector3(2, 1, 1))
	_q(l, "quijada", "cabeza", Vector3(0, -0.07, -0.06), Vector3(-6, 0, 0), "caja", [0.32, 0.035, 0.4], "ficha_rosa", Vector3(0, 0, -0.16))
	_q(l, "ojo_*", "cabeza", Vector3(0.11, 0.06, -0.22), NULO, "esfera", [0.042], "brasa")
	_q(l, "lengua", "quijada", Vector3(0, 0.03, -0.2), Vector3(4, 0, 0), "caja", [0.05, 0.012, 0.26], "pano_rojo", Vector3(0, 0, -0.1))
	for k in 3:
		_q(l, "branquia_*%d" % k, "cabeza", Vector3(0.17, 0.01, 0.0 + 0.05 * k), Vector3(0, -30 - 14 * k, 26), "prisma", [0.08, 0.2, 0.014], "brasa" if k == 1 else "ficha_rosa", Vector3(0.08, 0.0, 0.0), Vector3(0, 0, -90))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.18, -0.1, -0.22 + 0.46 * k), Vector3(0, 22 - 44 * k, 84), 0.24, 0.05, 0.036, "papel_viejo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.23, 0), Vector3(0, 0, -78), 0.22, 0.04, 0.028, "papel")
		_q(l, "mano_*%d" % k, "cana_*%d" % k, Vector3(0, -0.2, -0.04), Vector3(0, 0, -6), "prisma", [0.15, 0.17, 0.024], "papel", NULO, Vector3(-90, 0, 0))
	for k in 5:
		var padre := "cuerpo" if k == 0 else "cola_%d" % (k - 1)
		_q(l, "cola_%d" % k, padre, Vector3(0, -0.02, 0.34) if k == 0 else Vector3(0, 0, 0.18), Vector3(-10 if k == 0 else 6, 0, 0), "prisma", [0.28 - 0.045 * k, 0.2 - 0.03 * k, 0.2], ["papel", "papel_viejo", "ficha_rosa", "ceniza", "ceniza"][k], Vector3(0, 0, 0.08))
	_q(l, "rescoldo", "cola_4", Vector3(0, 0.0, 0.2), NULO, "cono", [0.05, 0.004, 0.2, 7], "brasa", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.26, -0.1), 0.12)


## Sastre sobre pie de maniquí: tiene más bolsillos que cuerpo, un alfiletero por cabeza y la tijera soldada a la mano.
static func _sastre(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.042, 0.036, 0.6, 10], "caoba")
	for k in 3:
		_tramo(l, "pata_%d" % k, "pie", Vector3(0, -0.22, 0), Vector3(0, 60 + 120 * k, 0), 0.02, 0.05, 0.05, "laton")
		_q(l, "cana_%d" % k, "pata_%d" % k, Vector3(0, 0, 0), Vector3(-50, 0, 0), "cono", [0.02, 0.036, 0.52, 8], "caoba", Vector3(0, -0.24, 0))
		_q(l, "rueda_%d" % k, "cana_%d" % k, Vector3(0, -0.52, 0), Vector3(50, 0, 0), "toro", [0.02, 0.055], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "torso", "pie", Vector3(0, 0.3, 0), Vector3(-6, 0, 0), "cono", [0.25, 0.17, 0.26, 16], "lino", Vector3(0, 0.12, 0), NULO, Vector3(1, 1, 0.78))
	_q(l, "busto", "torso", Vector3(0, 0.24, 0), NULO, "cono", [0.17, 0.27, 0.42, 16], "lino", Vector3(0, 0.2, 0), NULO, Vector3(1, 1, 0.78))
	_q(l, "costura_centro", "busto", Vector3(0, 0.2, -0.172), Vector3(-10, 0, 0), "caja", [0.012, 0.4, 0.016], "hilo")
	_q(l, "saco_*", "busto", Vector3(0.14, 0.12, 0.0), Vector3(0, 0, 4), "caja", [0.24, 0.7, 0.4], "pano_verde", Vector3(0, -0.04, 0.02))
	for k in 5:
		var lado := -1.0 if k % 2 == 0 else 1.0
		_q(l, "bolsillo_%d" % k, "busto", Vector3(0.15 * lado, 0.24 - 0.13 * k, -0.2), Vector3(-4, 0, -5 * lado), "caja", [0.16, 0.13, 0.05], ["pano_rojo", "pano_gris", "pano_pardo", "pano_azul", "lino"][k])
		_q(l, "tapeta_%d" % k, "bolsillo_%d" % k, Vector3(0, 0.06, -0.02), Vector3(-14, 0, 0), "caja", [0.18, 0.04, 0.03], "pano_verde")
	_q(l, "papelito", "bolsillo_1", Vector3(0.02, 0.09, 0.0), Vector3(0, 0, 12), "caja", [0.07, 0.12, 0.012], "papel")
	_q(l, "cuello", "busto", Vector3(0, 0.4, 0), NULO, "cono", [0.1, 0.06, 0.12, 12], "caoba", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.1, -0.01), Vector3(-6, 0, 0), "esfera", [0.17, 0.27], "pano_rojo", Vector3(0, 0.12, 0))
	for k in 3:
		_q(l, "gajo_%d" % k, "cabeza", Vector3(0, 0.12, 0), Vector3(0, 60 * k, 0), "toro", [0.128, 0.142], "hilo_claro", NULO, Vector3(90, 0, 0), Vector3(1.18, 1, 0.98))
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "alfiler_%d" % k, "cabeza", Vector3(0, 0.12, 0), Vector3(cos(a) * 40, 0, sin(a) * 40), "cono", [0.004, 0.006, 0.18, 5], "acero", Vector3(0, 0.2, 0))
		_q(l, "bolita_%d" % k, "alfiler_%d" % k, Vector3(0, 0.29, 0), NULO, "esfera", [0.022], ["laton", "ojo_frio", "marfil"][k % 3])
	_q(l, "ojo_*", "cabeza", Vector3(0.066, 0.13, -0.15), NULO, "esfera", [0.03], "ojo")
	_q(l, "cinta_*", "cuello", Vector3(0.1, 0.02, -0.08), Vector3(-6, 0, 4), "caja", [0.045, 0.72, 0.014], "laton", Vector3(0.02, -0.34, -0.15))
	_q(l, "cinta_nuca", "cuello", Vector3(0, 0.03, 0.02), NULO, "toro", [0.08, 0.13], "laton")
	_tramo(l, "brazo_*", "busto", Vector3(0.28, 0.34, 0), Vector3(16, 0, 14), 0.36, 0.075, 0.055, "pano_verde")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(46, 0, -16), 0.32, 0.055, 0.04, "lino")
	_q(l, "tijera", "antebrazo_d", Vector3(0, -0.34, 0), NULO, "esfera", [0.035], "laton")
	for k in 2:
		var s := -1.0 if k == 0 else 1.0
		_q(l, "hoja_%d" % k, "tijera", NULO, Vector3(0, 0, 9 * s), "prisma", [0.07, 0.5, 0.018], "acero", Vector3(0, -0.24, 0.008 * s), Vector3(180, 0, 0))
		_q(l, "dedal_%d" % k, "hoja_%d" % k, Vector3(-0.05 * s, 0.09, 0), NULO, "toro", [0.036, 0.06], "acero", NULO, Vector3(90, 0, 0))
	_q(l, "aguja", "antebrazo_i", Vector3(0, -0.32, 0), Vector3(20, 0, 0), "cono", [0.003, 0.014, 0.44, 6], "acero", Vector3(0, -0.2, 0))
	_q(l, "hebra", "aguja", Vector3(0, -0.02, 0.0), Vector3(-60, 0, 0), "cono", [0.004, 0.008, 0.46, 5], "hilo", Vector3(0, -0.22, 0))
	_aro(l, "cabeza", Vector3(0, 0.5, 0), 0.16)


## Se sacó la cara para poder jurar por cualquiera. Le quedó el marco, y un manojo de caras prestadas en la cintura.
static func _testigo(l: Array) -> void:
	_q(l, "toga", "raiz", Vector3(0, 0.05, 0), NULO, "cono", [0.44, 0.2, 1.2, 18], "luto", Vector3(0, 0.6, 0), NULO, Vector3(1, 1, 0.85))
	for k in 7:
		var a := TAU * k / 7.0
		_q(l, "pliegue_%d" % k, "toga", Vector3(sin(a) * 0.4, 0.02, cos(a) * 0.34), Vector3(-9 * cos(a), 0, 9 * sin(a)), "capsula", [0.05, 0.9], "luto", Vector3(0, 0.42, 0))
	_q(l, "torso", "toga", Vector3(0, 1.14, 0), Vector3(-4, 0, 0), "cono", [0.2, 0.3, 0.44, 14], "luto", Vector3(0, 0.2, 0), NULO, Vector3(1.1, 1, 0.7))
	_q(l, "golilla", "torso", Vector3(0, 0.42, 0), NULO, "cono", [0.26, 0.2, 0.06, 18], "guante")
	_q(l, "pechera_*", "torso", Vector3(0.05, 0.38, -0.16), Vector3(-4, 0, 7), "caja", [0.08, 0.34, 0.02], "guante", Vector3(0, -0.15, -0.03))
	_q(l, "cuello", "torso", Vector3(0, 0.44, 0), NULO, "cono", [0.06, 0.05, 0.16, 10], "hueso", Vector3(0, 0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, 0), Vector3(4, 0, 0), "toro", [0.13, 0.19], "caoba", Vector3(0, 0.2, 0), Vector3(90, 0, 0), Vector3(0.95, 1, 1.25))
	_q(l, "hondura", "cabeza", Vector3(0, 0.2, 0.05), NULO, "esfera", [0.15, 0.4], "hueco", NULO, NULO, Vector3(0.95, 1, 0.35))
	_q(l, "chispa_*", "cabeza", Vector3(0.05, 0.24, -0.012), NULO, "esfera", [0.018], "vacio")
	_q(l, "peluca", "cabeza", Vector3(0, 0.4, 0.05), NULO, "esfera", [0.2, 0.18], "pelusa_clara")
	for k in 3:
		_q(l, "rulo_*%d" % k, "cabeza", Vector3(0.2, 0.34 - 0.11 * k, 0.05), NULO, "capsula", [0.05, 0.17], "pelusa_clara", NULO, Vector3(90, 0, 0))
	# La derecha jura en alto; la izquierda sostiene la cara que le toca hoy.
	_tramo(l, "brazo_d", "torso", Vector3(0.31, 0.34, 0), Vector3(20, 0, 120), 0.36, 0.1, 0.12, "luto")
	_tramo(l, "antebrazo_d", "brazo_d", Vector3(0, -0.34, 0), Vector3(0, 0, 52), 0.34, 0.05, 0.04, "hueso")
	_q(l, "mano_d", "antebrazo_d", Vector3(0, -0.38, 0), NULO, "caja", [0.19, 0.2, 0.06], "guante", Vector3(0, -0.04, 0))
	for k in 4:
		_q(l, "dedo_%d" % k, "mano_d", Vector3(-0.072 + 0.048 * k, -0.13, 0), Vector3(0, 0, -7 + 5 * k), "capsula", [0.022, 0.19 - 0.02 * absi(k - 1)], "guante", Vector3(0, -0.07, 0))
	_q(l, "pulgar", "mano_d", Vector3(0.1, -0.02, 0), Vector3(0, 0, 50), "capsula", [0.024, 0.15], "guante", Vector3(0, -0.05, 0))
	_tramo(l, "brazo_i", "torso", Vector3(-0.31, 0.34, 0), Vector3(26, 0, -12), 0.36, 0.1, 0.12, "luto")
	_tramo(l, "antebrazo_i", "brazo_i", Vector3(0, -0.34, 0), Vector3(54, 0, 24), 0.32, 0.05, 0.04, "hueso")
	_q(l, "mascara", "antebrazo_i", Vector3(0, -0.4, 0), Vector3(-80, 0, 0), "esfera", [0.13, 0.34], "marfil", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "cuenca_*", "mascara", Vector3(0.05, 0.04, -0.045), NULO, "esfera", [0.026], "hueco")
	_q(l, "mueca", "mascara", Vector3(0, -0.08, -0.042), NULO, "caja", [0.09, 0.022, 0.02], "lacre")
	for k in 3:
		var b := -0.7 + 0.7 * k
		_q(l, "cara_%d" % k, "toga", Vector3(sin(b) * 0.3, 0.72, -cos(b) * 0.25), Vector3(-10, rad_to_deg(-b), 8 - 8 * k), "esfera", [0.1, 0.26], ["piel", "papel_viejo", "marmol"][k], NULO, NULO, Vector3(1, 1, 0.4))
		_q(l, "boca_%d" % k, "cara_%d" % k, Vector3(0, -0.05, -0.034), NULO, "caja", [0.06, 0.03, 0.02], "hueco")
	_q(l, "cordon", "toga", Vector3(0, 0.86, 0), NULO, "toro", [0.235, 0.285], "hilo", NULO, NULO, Vector3(1, 1, 0.86))
	_aro(l, "cabeza", Vector3(0, 0.66, 0), 0.17)


## El molinete de la salida. Da una vuelta por cada pasajero que se arrepiente, y perdió la cuenta hace rato.
static func _torniquete(l: Array) -> void:
	_q(l, "base", "raiz", Vector3(0, 0.14, 0), NULO, "cono", [0.36, 0.22, 0.22, 12], "hierro")
	for k in 3:
		_q(l, "zanca_%d" % k, "base", Vector3(0, 0, 0), Vector3(0, 120 * k, 0), "caja", [0.13, 0.12, 0.42], "oxido", Vector3(0, -0.02, -0.38))
		_q(l, "perno_%d" % k, "zanca_%d" % k, Vector3(0, 0.05, -0.5), NULO, "cono", [0.05, 0.04, 0.05, 6], "acero")
	_q(l, "poste", "base", Vector3(0, 0.1, 0), NULO, "cono", [0.13, 0.12, 0.66, 14], "hierro", Vector3(0, 0.32, 0))
	for k in 4:
		_q(l, "franja_%d" % k, "poste", Vector3(0, 0.06 + 0.12 * k, 0), NULO, "cono", [0.137, 0.136, 0.055, 14], "pano_rojo" if k % 2 == 0 else "guante")
	_q(l, "eje", "poste", Vector3(0, 0.62, 0), NULO, "cono", [0.19, 0.19, 0.2, 16], "laton", Vector3(0, 0.08, 0))
	for k in 4:
		_q(l, "barra_%d" % k, "eje", Vector3(0, 0.08, 0), Vector3(0, 45 + 90 * k, 0), "cono", [0.036, 0.036, 0.72, 10], "acero", Vector3(0, 0, -0.5), Vector3(90, 0, 0))
		_q(l, "codo_%d" % k, "barra_%d" % k, Vector3(0, 0, -0.86), NULO, "capsula", [0.036, 0.4], "acero", Vector3(0, -0.15, 0))
		_q(l, "mano_%d" % k, "barra_%d" % k, Vector3(0, -0.36, -0.86), NULO, "caja", [0.09, 0.12, 0.12], "goma")
	_q(l, "cabeza", "poste", Vector3(0, 0.82, 0), NULO, "caja", [0.48, 0.42, 0.36], "hierro", Vector3(0, 0.2, 0))
	_q(l, "remate", "cabeza", Vector3(0, 0.42, 0), NULO, "prisma", [0.52, 0.12, 0.4], "laton", Vector3(0, 0.05, 0))
	_q(l, "contador", "cabeza", Vector3(0, 0.27, -0.185), NULO, "caja", [0.38, 0.14, 0.03], "hueco")
	for k in 3:
		_q(l, "cifra_%d" % k, "contador", Vector3(-0.12 + 0.12 * k, 0, -0.02), NULO, "cono", [0.055, 0.055, 0.1, 10], "marfil", NULO, Vector3(0, 0, 90))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.27, -0.215), Vector3(0, 0, 0), "esfera", [0.026], "ojo_rojo")
	_q(l, "ranura", "cabeza", Vector3(0, 0.1, -0.185), NULO, "caja", [0.2, 0.05, 0.03], "laton")
	_q(l, "boleto", "ranura", Vector3(0, -0.01, -0.01), Vector3(20, 0, 0), "caja", [0.13, 0.2, 0.01], "ficha_rosa", Vector3(0, -0.08, -0.01))
	_q(l, "semaforo", "cabeza", Vector3(0, 0.52, 0), NULO, "cono", [0.05, 0.05, 0.12, 10], "hierro", Vector3(0, 0.03, 0))
	_q(l, "luz", "semaforo", Vector3(0, 0.12, 0), NULO, "esfera", [0.075], "ojo_rojo")
	_aro(l, "cabeza", Vector3(0, 0.84, 0), 0.17)


## El que se dobla para colarse: un biombo con guantes blancos. De frente es un señor, de canto no ocupa lugar.
static func _ujier(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.9, 0), NULO, "caja", [0.34, 0.14, 0.2], "luto")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.04, 0), Vector3(6, 0, 2), 0.42, 0.06, 0.046, "luto")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.42, 0), Vector3(-10, 0, -2), 0.42, 0.046, 0.036, "luto")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.41, -0.07), Vector3(4, 0, 0), "caja", [0.09, 0.07, 0.3], "cuero_negro")
	_q(l, "polaina_*", "pierna_*", Vector3(0, -0.34, 0), NULO, "cono", [0.055, 0.045, 0.1, 9], "guante")
	# El cuerpo es una tira doblada en zigzag: cada pliegue cuelga del anterior.
	for k in 6:
		var padre := "cadera" if k == 0 else "pliegue_%d" % (k - 1)
		var vaiven := 32.0 if k % 2 == 0 else -32.0
		_q(l, "pliegue_%d" % k, padre, Vector3(0, 0.05, 0.05) if k == 0 else Vector3(0, 0.17, 0), Vector3(vaiven if k == 0 else vaiven * 2.0, 0, 0), "caja", [0.42 + 0.03 * k, 0.19, 0.03], "pano_rojo" if k % 2 == 0 else "luto", Vector3(0, 0.085, 0))
		_q(l, "vivo_%d" % k, "pliegue_%d" % k, Vector3(0, 0.17, 0), NULO, "cono", [0.016, 0.016, 0.42 + 0.03 * k, 6], "oro", NULO, Vector3(0, 0, 90))
	_q(l, "hombros", "pliegue_5", Vector3(0, 0.17, 0), Vector3(32, 0, 0), "caja", [0.68, 0.09, 0.2], "luto", Vector3(0, 0.03, 0))
	_q(l, "monio", "hombros", Vector3(0, 0.1, -0.08), NULO, "prisma", [0.09, 0.2, 0.04], "guante", NULO, Vector3(0, 0, 90))
	_q(l, "cuello", "hombros", Vector3(0, 0.06, 0), NULO, "cono", [0.055, 0.05, 0.16, 9], "papel", Vector3(0, 0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.13, 0), Vector3(-4, 18, 0), "prisma", [0.3, 0.34, 0.05], "papel", Vector3(0, 0.12, 0.0), Vector3(180, 0, 0))
	_q(l, "perfil", "cabeza", Vector3(0, 0.12, 0), Vector3(0, 74, 0), "prisma", [0.28, 0.32, 0.04], "papel_viejo", NULO, Vector3(180, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.07, 0.18, -0.035), NULO, "esfera", [0.024], "ojo_frio")
	_q(l, "bigote", "cabeza", Vector3(0, 0.08, -0.07), NULO, "prisma", [0.2, 0.05, 0.05], "luto")
	_q(l, "gorro", "cabeza", Vector3(0, 0.29, 0), Vector3(0, 0, -8), "cono", [0.13, 0.13, 0.12, 14], "pano_rojo", Vector3(0, 0.05, 0))
	_q(l, "galon", "gorro", Vector3(0, 0.01, 0), NULO, "toro", [0.115, 0.145], "oro")
	_tramo(l, "brazo_*", "hombros", Vector3(0.34, 0.02, 0), Vector3(10, 0, 10), 0.4, 0.05, 0.04, "luto")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.4, 0), Vector3(40, 0, -14), 0.38, 0.04, 0.034, "luto")
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.42, 0), NULO, "caja", [0.09, 0.15, 0.06], "guante")
	for k in 3:
		_q(l, "dedo_*%d" % k, "guante_*", Vector3(-0.03 + 0.03 * k, -0.07, 0), Vector3(6, 0, -6 + 6 * k), "capsula", [0.014, 0.13], "guante", Vector3(0, -0.05, 0))
	_q(l, "cordel", "guante_i", Vector3(0, 0.0, -0.05), NULO, "toro", [0.1, 0.13], "pano_rojo", Vector3(0, -0.06, 0), Vector3(0, 0, 90))
	_q(l, "borla", "cordel", Vector3(0, -0.18, 0), NULO, "cono", [0.045, 0.02, 0.13, 9], "oro", Vector3(0, -0.04, 0))
	_aro(l, "cabeza", Vector3(0, 0.6, 0), 0.13)


## Una valija que enviudó de su dueño. Un día al año abre para cambiarse el luto, y lo que asoma es ropa de otro.
static func _valija(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 0.52, 0), NULO, "caja", [1.0, 0.42, 0.62], "cuero_negro")
	_q(l, "forro", "caja", Vector3(0, 0.21, 0), NULO, "caja", [0.92, 0.03, 0.54], "pano_rojo")
	for k in 2:
		_q(l, "correa_*%d" % k, "caja", Vector3(0.3, 0, -0.315 + 0.63 * k), NULO, "caja", [0.08, 0.42, 0.025], "cuero")
	for k in 2:
		_q(l, "canto_*%d" % k, "caja", Vector3(0.46, -0.17 + 0.34 * k, -0.28), NULO, "caja", [0.12, 0.11, 0.12], "laton")
	_q(l, "broche_*", "caja", Vector3(0.18, 0.15, -0.33), NULO, "caja", [0.1, 0.1, 0.05], "laton")
	# La tapa abre desde la bisagra del fondo: es la boca.
	_q(l, "tapa", "caja", Vector3(0, 0.23, 0.3), Vector3(12, 0, 0), "caja", [1.0, 0.2, 0.62], "cuero_negro", Vector3(0, 0.1, -0.31))
	_q(l, "asa", "caja", Vector3(0, 0.0, -0.33), Vector3(14, 0, 0), "toro", [0.1, 0.14], "cuero", Vector3(0, -0.06, 0), Vector3(90, 0, 0))
	for k in 6:
		_q(l, "diente_%d" % k, "tapa", Vector3(-0.38 + 0.152 * k, 0.0, -0.6), NULO, "cono", [0.004, 0.03, 0.12, 4], "marfil", Vector3(0, -0.04, 0))
	_q(l, "ojo_*", "tapa", Vector3(0.26, 0.1, -0.62), NULO, "esfera", [0.055], "vacio")
	_q(l, "sombrero", "tapa", Vector3(0, 0.2, -0.32), Vector3(-10, 0, 0), "cono", [0.4, 0.38, 0.03, 20], "luto", Vector3(0, 0.02, 0))
	_q(l, "copa", "sombrero", Vector3(0, 0.03, 0), NULO, "cono", [0.19, 0.16, 0.2, 16], "luto", Vector3(0, 0.09, 0))
	_q(l, "crespon", "copa", Vector3(0, 0.03, 0), NULO, "toro", [0.165, 0.205], "encaje")
	_q(l, "flor", "copa", Vector3(0.17, 0.08, -0.08), NULO, "esfera", [0.07], "lacre_hondo")
	_q(l, "velo", "sombrero", Vector3(0, 0, -0.38), Vector3(-6, 0, 0), "caja", [0.76, 0.5, 0.014], "encaje", Vector3(0, -0.23, -0.05))
	for k in 3:
		_q(l, "puntilla_%d" % k, "velo", Vector3(-0.25 + 0.25 * k, -0.46, -0.05), NULO, "prisma", [0.25, 0.14, 0.014], "encaje", Vector3(0, -0.05, 0), Vector3(180, 0, 0))
	_q(l, "corbata", "caja", Vector3(-0.17, 0.22, -0.3), Vector3(6, 0, -5), "caja", [0.12, 0.46, 0.025], "pano_azul", Vector3(0, -0.2, -0.06))
	_q(l, "punta_corbata", "corbata", Vector3(0, -0.42, -0.06), NULO, "prisma", [0.15, 0.12, 0.025], "pano_azul", Vector3(0, -0.05, 0), Vector3(180, 0, 0))
	_q(l, "manga", "caja", Vector3(0.24, 0.2, 0.3), Vector3(-30, 0, 10), "cono", [0.06, 0.08, 0.46, 10], "pano_gris", Vector3(0, -0.2, 0.02))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "caja", Vector3(0.38, -0.18, -0.2 + 0.4 * k), Vector3(6 - 12 * k, 0, 10), 0.26, 0.05, 0.036, "caoba")
		_q(l, "zapatito_*%d" % k, "pata_*%d" % k, Vector3(0, -0.27, -0.04), Vector3(-6 + 12 * k, 0, -10), "caja", [0.1, 0.09, 0.2], "cuero_negro")
	_q(l, "etiqueta", "caja", Vector3(0.44, 0.0, -0.32), Vector3(0, 0, -12), "caja", [0.12, 0.2, 0.012], "papel", Vector3(0, -0.06, -0.01))
	_aro(l, "copa", Vector3(0, 0.36, 0), 0.16)


# --- Animaciones ---

## Andares: [articulación, grados, fase, veces] | [art, "p", metros, fase, veces] | [art, "e", cuánto, fase, veces].
static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"aguatero_tinta": # la vara manda: los baldes se atrasan y salpican
			var baldes := func(a: float) -> Array: return [["soga_0", Vector3(a, 0, a * 0.4), 0.15, 1], ["soga_1", Vector3(a, 0, a * 0.4), 0.65, 1], ["balde_0", Vector3(a * 0.5, 0, 0), 0.3, 1], ["balde_1", Vector3(a * 0.5, 0, 0), 0.8, 1]]
			return {"idle": [3.2, [["torso", Vector3(2.5, 0, 1.5), 0, 1], ["cabeza", Vector3(4, 0, 5), 0.2, 1], ["gota", "e", 0.7, 0.0, 2]] + baldes.call(3.0)],
				"walk": [1.3, _bipedo(22, 20) + [["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["torso", Vector3(2, 6, 3), 0.25, 1], ["vara", Vector3(0, 0, 4), 0.25, 1]] + baldes.call(12.0)],
				"run": [0.8, _bipedo(34, 36) + [["cadera", "p", Vector3(0, 0.05, 0), 0, 1], ["torso", Vector3(4, 10, 4), 0.25, 1], ["vara", Vector3(0, 0, 8), 0.25, 1], ["cabeza", Vector3(6, 0, 6), 0.1, 2]] + baldes.call(24.0)]}
		&"boton_equipaje": # los zapatos caminan solos y los abrigos llegan después
			return {"idle": [3.6, [["percha", "p", Vector3(0, 0.02, 0), 0, 1], ["cara", Vector3(0, 0, 14), 0, 1], ["manga_i", Vector3(4, 0, 3), 0.2, 1], ["manga_d", Vector3(4, 0, -3), 0.5, 1], ["hebra", Vector3(8, 0, 6), 0.3, 1]]],
				"walk": [1.4, [["zapato_i", "p", Vector3(0, 0.1, -0.16), 0, 1], ["zapato_d", "p", Vector3(0, 0.1, 0.16), 0, 1], ["percha", Vector3(3, 6, 5), 0.1, 1], ["cara", Vector3(0, 0, 20), 0.2, 1], ["manga_i", Vector3(18, 0, 0), 0.6, 1], ["manga_d", Vector3(18, 0, 0), 0.1, 1], ["faldon_0", Vector3(12, 0, 0), 0.2, 1], ["faldon_1", Vector3(12, 0, 0), 0.5, 1], ["faldon_2", Vector3(12, 0, 0), 0.7, 1], ["faldon_3", Vector3(12, 0, 0), 0.9, 1], ["hebra", Vector3(16, 0, 10), 0.4, 1]]],
				"run": [0.8, [["zapato_i", "p", Vector3(0, 0.18, -0.26), 0, 1], ["zapato_d", "p", Vector3(0, 0.18, 0.26), 0, 1], ["percha", Vector3(6, 10, 9), 0.1, 1], ["cara", Vector3(0, 0, 40), 0.2, 1], ["manga_i", Vector3(40, 0, 10), 0.6, 1], ["manga_d", Vector3(40, 0, -10), 0.1, 1], ["faldon_0", Vector3(24, 0, 0), 0.2, 1], ["faldon_3", Vector3(24, 0, 0), 0.6, 1], ["hebra", Vector3(34, 0, 14), 0.4, 1]]]}
		&"buho_indice": # los cajones respiran, la cabeza busca por letra
			return {"idle": [4.4, [["cabeza", Vector3(0, 46, 0), 0, 1], ["cajon_00", "p", Vector3(0, 0, -0.03), 0, 1], ["cajon_11", "p", Vector3(0, 0, -0.04), 0.3, 1], ["cajon_20", "p", Vector3(0, 0, -0.03), 0.6, 1], ["ala_i", Vector3(0, 0, -4), 0, 2], ["ala_d", Vector3(0, 0, 4), 0, 2]]],
				"walk": [1.2, _pasos(1, Vector3(24, 0, 0)) + [["cuerpo", Vector3(0, 0, 7), 0.25, 1], ["cabeza", Vector3(0, 10, -6), 0.25, 1], ["ala_i", Vector3(0, 0, -10), 0.1, 1], ["ala_d", Vector3(0, 0, 10), 0.6, 1], ["cola_1", Vector3(8, 0, 0), 0, 2]]],
				"run": [0.6, _pasos(1, Vector3(36, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0, 1], ["cuerpo", Vector3(5, 0, 9), 0.25, 1], ["ala_i", Vector3(0, 0, -44), 0, 1], ["ala_d", Vector3(0, 0, 44), 0, 1], ["cajon_00", "p", Vector3(0, 0, -0.05), 0, 1], ["cajon_21", "p", Vector3(0, 0, -0.05), 0.5, 1]]]}
		&"candado_sordo": # pasos de plomo; las pesas van y vienen como péndulos
			var pesas := func(a: float) -> Array: return [["cadena_i0", Vector3(a, 0, 0), 0.0, 1], ["cadena_d0", Vector3(a, 0, 0), 0.5, 1], ["cadena_i2", Vector3(a * 0.7, 0, 0), 0.15, 1], ["cadena_d2", Vector3(a * 0.7, 0, 0), 0.65, 1]]
			return {"idle": [3.8, [["arco", "p", Vector3(0, 0.03, 0), 0, 1], ["ojo", "e", 0.3, 0, 1], ["oreja_i", Vector3(0, 0, 4), 0, 1], ["oreja_d", Vector3(0, 0, -4), 0, 1]] + pesas.call(4.0)],
				"walk": [1.6, _pasos(1, Vector3(20, 0, 0)) + [["cuerpo", Vector3(0, 5, 5), 0.25, 1], ["arco", Vector3(3, 0, 0), 0.4, 2]] + pesas.call(16.0)],
				"run": [1.0, _pasos(1, Vector3(30, 0, 0)) + [["cuerpo", Vector3(3, 9, 8), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0, 1], ["arco", Vector3(8, 0, 0), 0.4, 2]] + pesas.call(30.0)]}
		&"cangrejo_sellos": # anda de costado y tamborilea los sellos
			return {"idle": [2.6, [["tallo_i", Vector3(10, 0, 8), 0, 1], ["tallo_d", Vector3(10, 0, 8), 0.4, 1], ["pinza_i", Vector3(8, 0, 0), 0, 1], ["pinza_d", Vector3(8, 0, 0), 0.5, 1], ["tapa", Vector3(4, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0, 1]]],
				"walk": [0.9, _pasos(3, Vector3(0, 14, 7)) + [["cuerpo", Vector3(0, 0, 3), 0, 1], ["tapa", Vector3(6, 0, 0), 0, 2], ["pinza_i", Vector3(10, 0, 0), 0, 1], ["pinza_d", Vector3(10, 0, 0), 0.5, 1]]],
				"run": [0.5, _pasos(3, Vector3(0, 22, 7)) + [["cuerpo", Vector3(3, 0, 4), 0, 1], ["tapa", Vector3(16, 0, 0), 0, 1], ["tallo_i", Vector3(14, 0, 0), 0, 1], ["tallo_d", Vector3(14, 0, 0), 0.5, 1], ["brazo_i", Vector3(0, 8, 0), 0, 1], ["brazo_d", Vector3(0, 8, 0), 0.5, 1]]]}
		&"canilla_hueso": # zancos: la cadera sube y baja y el hilo cuelga detrás
			return {"idle": [4.0, _onda("vertebra_%d", 4, Vector3(4, 0, 4), 0.12) + [["cabeza", Vector3(0, 16, 0), 0, 1], ["hebra", Vector3(6, 0, 8), 0.2, 1], ["cabo_1", Vector3(8, 0, 4), 0, 1], ["cabo_3", Vector3(8, 0, 4), 0.4, 1], ["antebrazo_i", Vector3(12, 0, 0), 0, 1], ["antebrazo_d", Vector3(12, 0, 0), 0.5, 1]]],
				"walk": [1.5, _bipedo(20, 16) + _onda("vertebra_%d", 4, Vector3(3, 0, 5), 0.1) + [["carrete", "p", Vector3(0, 0.04, 0), 0, 1], ["carrete", Vector3(0, 0, 4), 0.25, 1], ["hebra", Vector3(18, 0, 6), 0.3, 1], ["cabo_0", Vector3(20, 0, 0), 0.2, 1], ["cabo_2", Vector3(20, 0, 0), 0.4, 1], ["cabo_4", Vector3(20, 0, 0), 0.6, 1]]],
				"run": [0.85, _bipedo(32, 26) + _onda("vertebra_%d", 4, Vector3(6, 0, 7), 0.1) + [["carrete", "p", Vector3(0, 0.08, 0), 0, 1], ["hebra", Vector3(34, 0, 10), 0.3, 1], ["cabo_0", Vector3(34, 0, 0), 0.2, 1], ["cabo_2", Vector3(34, 0, 0), 0.4, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0, 1]]]}
		&"farol_ausentes": # no camina: se planta de un saquito al otro y la lámpara llega tarde
			return {"idle": [4.6, [["poste_1", Vector3(1.5, 0, 1.5), 0, 1], ["cabeza", Vector3(6, 0, 5), 0.2, 1], ["llama", "e", 0.35, 0, 3], ["bufanda", Vector3(6, 0, 3), 0.3, 1], ["paraguas", Vector3(3, 0, 5), 0.5, 1], ["aguja_reloj", Vector3(0, 0, 40), 0, 1]]],
				"walk": [1.2, [["base", "p", Vector3(0, 0.09, 0), 0, 1], ["base", Vector3(4, 0, 3), 0.25, 1], ["poste_1", Vector3(6, 0, 0), 0.35, 1], ["poste_2", Vector3(5, 0, 0), 0.5, 1], ["cabeza", Vector3(20, 0, 8), 0.6, 1], ["bufanda", Vector3(20, 0, 0), 0.5, 1], ["paraguas", Vector3(18, 0, 6), 0.6, 1], ["llama", "e", 0.5, 0, 2]]],
				"run": [0.7, [["base", "p", Vector3(0, 0.2, 0), 0, 1], ["base", Vector3(7, 0, 4), 0.25, 1], ["poste_1", Vector3(12, 0, 0), 0.35, 1], ["poste_2", Vector3(8, 0, 0), 0.5, 1], ["cabeza", Vector3(38, 0, 12), 0.6, 1], ["bufanda", Vector3(40, 0, 0), 0.5, 1], ["paraguas", Vector3(34, 0, 10), 0.6, 1], ["llama", "e", 0.9, 0, 2]]]}
		&"gramofono_ciego": # el disco patina siempre en la misma frase; la bocina olfatea
			return {"idle": [3.4, [["disco", Vector3(0, 60, 0), 0, 1], ["brazo", Vector3(1.5, 4, 0), 0, 3], ["bocina", Vector3(5, 14, 0), 0, 1], ["campana", "e", 0.06, 0, 2], ["nudo", Vector3(8, 0, 6), 0.3, 1]]],
				"walk": [1.0, _pasos(2, Vector3(22, 0, 0)) + [["caja", Vector3(0, 0, 4), 0.25, 1], ["cuello", Vector3(4, 0, 5), 0.35, 1], ["bocina", Vector3(6, 8, 0), 0.4, 1], ["codo_manivela", Vector3(50, 0, 0), 0, 1], ["disco", Vector3(0, 50, 0), 0, 1]]],
				"run": [0.55, _pasos(2, Vector3(34, 0, 0)) + [["caja", "p", Vector3(0, 0.06, 0), 0, 1], ["caja", Vector3(5, 0, 5), 0.25, 1], ["cuello", Vector3(9, 0, 5), 0.35, 1], ["bocina", Vector3(12, 0, 0), 0.4, 1], ["codo_manivela", Vector3(80, 0, 0), 0, 1], ["roto_0", Vector3(6, 0, 0), 0, 2], ["roto_2", Vector3(6, 0, 0), 0.5, 2]]]}
		&"lebrel_lacre": # trota con el espinazo y galopa de a pares
			return {"idle": [2.8, _onda("cola_%d", 4, Vector3(5, 14, 0), 0.12) + [["pecho", "e", 0.07, 0, 1], ["cuello", Vector3(4, 10, 0), 0.1, 1], ["cabeza", Vector3(6, 8, 6), 0.3, 1], ["oreja_i", Vector3(12, 0, 0), 0, 2], ["oreja_d", Vector3(12, 0, 0), 0.3, 2], ["cinta", Vector3(6, 0, 6), 0.2, 1]]],
				"walk": [0.9, _pasos(2, Vector3(24, 0, 0)) + _onda("cola_%d", 4, Vector3(4, 12, 0), 0.1) + [["cana_i0", Vector3(-16, 0, 0), 0.25, 1], ["cana_d0", Vector3(-16, 0, 0), 0.75, 1], ["cana_i1", Vector3(14, 0, 0), 0.75, 1], ["cana_d1", Vector3(14, 0, 0), 0.25, 1], ["cuello", Vector3(6, 0, 0), 0, 2], ["cinta", Vector3(14, 0, 4), 0.2, 1]]],
				"run": [0.46, [["pata_i0", Vector3(46, 0, 0), 0.0, 1], ["pata_d0", Vector3(46, 0, 0), 0.08, 1], ["pata_i1", Vector3(44, 0, 0), 0.5, 1], ["pata_d1", Vector3(44, 0, 0), 0.58, 1], ["cana_i0", Vector3(-30, 0, 0), 0.25, 1], ["cana_d0", Vector3(-30, 0, 0), 0.33, 1], ["cana_i1", Vector3(26, 0, 0), 0.75, 1], ["cana_d1", Vector3(26, 0, 0), 0.83, 1], ["cuerpo", Vector3(8, 0, 0), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.1, 1], ["cuello", Vector3(12, 0, 0), 0.75, 1], ["cinta", Vector3(40, 0, 0), 0.2, 1]] + _onda("cola_%d", 4, Vector3(10, 4, 0), 0.1)]}
		&"mosca_rubrica": # vuela a tirones, como quien firma apurado
			var aleteo := func(a: float, n: int) -> Array: return [["ala_i", Vector3(0, 0, -a), 0, n], ["ala_d", Vector3(0, 0, a), 0, n]]
			return {"idle": [1.6, aleteo.call(26.0, 10) + [["cuerpo", "p", Vector3(0.05, 0.07, 0.03), 0, 1], ["cabeza", Vector3(0, 16, 0), 0, 1], ["portapluma", Vector3(10, 0, 0), 0, 2], ["abdomen", Vector3(6, 0, 0), 0.2, 1], ["pata_i0", Vector3(16, 0, 0), 0, 3], ["pata_d0", Vector3(16, 0, 0), 0.5, 3]]],
				"walk": [0.9, aleteo.call(32.0, 7) + [["cuerpo", "p", Vector3(0.1, 0.08, 0), 0, 1], ["cuerpo", Vector3(6, 8, 10), 0.25, 1], ["abdomen", Vector3(8, 0, 0), 0.3, 1], ["pata_i2", Vector3(12, 0, 0), 0, 1], ["pata_d2", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.5, aleteo.call(38.0, 5) + [["cuerpo", "p", Vector3(0.14, 0.12, 0), 0, 1], ["cuerpo", Vector3(10, 10, 18), 0.25, 1], ["abdomen", Vector3(14, 0, 0), 0.3, 1], ["portapluma", Vector3(14, 0, 0), 0, 1]]]}
		&"ordenador_llaves": # un paso y suenan todas; ninguna suena igual
			var llaves := func(a: float) -> Array: return [["llave_0", Vector3(a, 0, 0), 0.0, 1], ["llave_1", Vector3(a, 0, 0), 0.18, 1], ["llave_2", Vector3(a, 0, 0), 0.4, 1], ["llave_3", Vector3(a, 0, 0), 0.55, 1], ["llave_4", Vector3(a, 0, 0), 0.7, 1], ["llave_5", Vector3(a, 0, 0), 0.85, 1], ["llave_6", Vector3(a, 0, 0), 0.3, 1]]
			return {"idle": [3.6, [["columna", Vector3(2, 6, 0), 0, 1], ["cabeza", Vector3(0, 24, 0), 0.2, 1], ["argolla", Vector3(8, 0, 0), 0.4, 1], ["antebrazo_i", Vector3(8, 0, 0), 0, 1]] + llaves.call(7.0)],
				"walk": [1.2, _bipedo(26, 26) + [["columna", Vector3(2, 8, 2), 0.25, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["brazo_d", Vector3(12, 0, 0), 0, 1], ["argolla", Vector3(24, 0, 0), 0.6, 1]] + llaves.call(16.0)],
				"run": [0.7, _bipedo(40, 44) + [["columna", Vector3(5, 12, 3), 0.25, 1], ["cadera", "p", Vector3(0, 0.06, 0), 0, 1], ["brazo_i", Vector3(36, 0, 0), 0.5, 1], ["brazo_d", Vector3(22, 0, 0), 0, 1], ["argolla", Vector3(46, 0, 0), 0.6, 1]] + llaves.call(34.0)]}
		&"pasaporte_alado": # aletea con las tapas; las hojas van un renglón atrasadas
			var hojas := func(a: float) -> Array: return [["tapa_i", Vector3(0, -a, 0), 0, 1], ["tapa_d", Vector3(0, a, 0), 0, 1], ["hoja_i0", Vector3(0, -a * 0.8, 0), 0.05, 1], ["hoja_d0", Vector3(0, a * 0.8, 0), 0.05, 1], ["hoja_i1", Vector3(0, -a * 0.6, 0), 0.1, 1], ["hoja_d1", Vector3(0, a * 0.6, 0), 0.1, 1], ["hoja_i2", Vector3(0, -a * 0.45, 0), 0.15, 1], ["hoja_d2", Vector3(0, a * 0.45, 0), 0.15, 1]]
			return {"idle": [1.8, hojas.call(22.0) + _onda("cinta_%d", 4, Vector3(10, 0, 6), 0.12) + [["lomo", "p", Vector3(0, 0.08, 0), 0.1, 1]]],
				"walk": [0.9, hojas.call(34.0) + _onda("cinta_%d", 4, Vector3(14, 0, 4), 0.12) + [["lomo", "p", Vector3(0, 0.12, 0), 0.1, 1], ["lomo", Vector3(6, 0, 6), 0.25, 1]]],
				"run": [0.5, hojas.call(48.0) + _onda("cinta_%d", 4, Vector3(20, 0, 4), 0.12) + [["lomo", "p", Vector3(0, 0.16, 0), 0.1, 1], ["lomo", Vector3(10, 0, 10), 0.25, 1]]]}
		&"polilla_vinilo": # aletea en tres y se saltea el cuarto
			var discos := func(a: float, n: int) -> Array: return [["ala_i", Vector3(0, -a, 0), 0, n], ["ala_d", Vector3(0, a, 0), 0, n], ["alita_i", Vector3(0, -a * 0.8, 0), 0.12, n], ["alita_d", Vector3(0, a * 0.8, 0), 0.12, n]]
			return {"idle": [2.4, discos.call(20.0, 3) + _onda("anillo_%d", 5, Vector3(5, 0, 3), 0.1) + [["cuerpo", "p", Vector3(0.03, 0.08, 0), 0, 1], ["antena_i", Vector3(8, 0, 6), 0, 1], ["antena_d", Vector3(8, 0, -6), 0.3, 1], ["etiqueta_i", Vector3(0, 0, 90), 0, 1], ["etiqueta_d", Vector3(0, 0, 90), 0, 1]]],
				"walk": [1.2, discos.call(32.0, 3) + _onda("anillo_%d", 5, Vector3(7, 0, 4), 0.1) + [["cuerpo", "p", Vector3(0.08, 0.12, 0), 0, 1], ["cuerpo", Vector3(4, 0, 8), 0.25, 1]]],
				"run": [0.8, discos.call(46.0, 3) + _onda("anillo_%d", 5, Vector3(10, 0, 3), 0.1) + [["cuerpo", "p", Vector3(0.12, 0.18, 0), 0, 1], ["cuerpo", Vector3(8, 0, 12), 0.25, 1], ["antena_i", Vector3(16, 0, 0), 0, 1], ["antena_d", Vector3(16, 0, 0), 0, 1]]]}
		&"prefecto_nadie": # camina despacio porque todos esperan; la gorra lo sigue sin tocarlo
			return {"idle": [5.0, [["gorra", "p", Vector3(0, 0.05, 0), 0, 1], ["gorra", Vector3(3, 12, 0), 0.2, 1], ["bruma", "e", 0.4, 0, 2], ["torso", Vector3(1.5, 0, 0), 0, 1], ["capa", Vector3(4, 0, 0), 0.3, 1], ["brazo_i", Vector3(3, 0, 0), 0, 1]]],
				"walk": [1.7, _bipedo(20, 14) + [["cadera", "p", Vector3(0, 0.025, 0), 0, 1], ["torso", Vector3(1, 5, 1), 0.25, 1], ["gorra", "p", Vector3(0, 0.04, 0.02), 0.2, 1], ["capa", Vector3(8, 0, 2), 0.3, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(7, 0, 0), 0, 1], ["expediente_1", Vector3(10, 0, 0), 0, 1], ["expediente_4", Vector3(10, 0, 0), 0.4, 1]]],
				"run": [1.05, _bipedo(32, 28) + [["cadera", "p", Vector3(0, 0.05, 0), 0, 1], ["torso", Vector3(3, 8, 2), 0.25, 1], ["gorra", "p", Vector3(0, 0.09, 0.05), 0.2, 1], ["capa", Vector3(18, 0, 3), 0.3, 1], ["brazo_i", Vector3(30, 0, 0), 0.5, 1], ["brazo_d", Vector3(12, 0, 0), 0, 1], ["expediente_0", Vector3(20, 0, 0), 0, 1], ["expediente_5", Vector3(20, 0, 0), 0.4, 1]]]}
		&"salamandra_folio": # serpentea; el papel cruje de la cabeza a la punta
			var brasas := [["filo_0", "e", 0.5, 0.0, 2], ["filo_1", "e", 0.5, 0.2, 2], ["filo_2", "e", 0.5, 0.4, 2], ["filo_3", "e", 0.5, 0.6, 2], ["filo_4", "e", 0.5, 0.8, 2], ["rescoldo", "e", 0.8, 0.1, 3]]
			return {"idle": [3.4, brasas + _onda("cola_%d", 5, Vector3(0, 7, 0), 0.1) + [["cabeza", Vector3(5, 10, 0), 0, 1], ["lengua", "p", Vector3(0, 0, -0.09), 0, 2], ["branquia_i1", Vector3(0, 16, 0), 0, 1], ["branquia_d1", Vector3(0, -16, 0), 0, 1]]],
				"walk": [1.0, _pasos(2, Vector3(0, 24, 0)) + _onda("cola_%d", 5, Vector3(0, 13, 0), 0.12) + [["cuerpo", Vector3(0, 8, 0), 0, 1], ["cuello", Vector3(0, 9, 0), 0.5, 1], ["cabeza", Vector3(0, 7, 0), 0.55, 1]]],
				"run": [0.5, _pasos(2, Vector3(0, 36, 0)) + _onda("cola_%d", 5, Vector3(0, 18, 0), 0.12) + [["cuerpo", Vector3(0, 13, 0), 0, 1], ["cuello", Vector3(0, 14, 0), 0.5, 1], ["cabeza", Vector3(0, 9, 0), 0.55, 1], ["acta_1", Vector3(12, 0, 0), 0, 1], ["acta_3", Vector3(12, 0, 0), 0.4, 1]] + brasas]}
		&"sastre_bolsillo": # rueda sobre su pie de maniquí, cortando el aire
			var tijeras := func(a: float, n: int) -> Array: return [["hoja_0", Vector3(0, 0, -a), 0, n], ["hoja_1", Vector3(0, 0, a), 0, n]]
			return {"idle": [3.0, tijeras.call(8.0, 2) + [["busto", Vector3(2, 8, 0), 0, 1], ["cabeza", Vector3(4, 0, 10), 0.2, 1], ["antebrazo_i", Vector3(12, 0, 0), 0, 1], ["hebra", Vector3(10, 0, 8), 0.3, 1], ["papelito", "p", Vector3(0, 0.03, 0), 0, 1]]],
				"walk": [1.1, tijeras.call(10.0, 2) + [["pie", Vector3(3, 0, 3), 0, 1], ["rueda_0", Vector3(70, 0, 0), 0, 1], ["rueda_1", Vector3(70, 0, 0), 0.3, 1], ["rueda_2", Vector3(70, 0, 0), 0.6, 1], ["busto", Vector3(4, 10, 3), 0.25, 1], ["cinta_i", Vector3(10, 0, 4), 0.4, 1], ["cinta_d", Vector3(10, 0, 4), 0.7, 1], ["brazo_i", Vector3(12, 0, 0), 0, 1], ["brazo_d", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.6, tijeras.call(16.0, 2) + [["pie", Vector3(4, 0, 4), 0, 1], ["rueda_0", Vector3(100, 0, 0), 0, 1], ["rueda_1", Vector3(100, 0, 0), 0.3, 1], ["rueda_2", Vector3(100, 0, 0), 0.6, 1], ["busto", Vector3(8, 14, 4), 0.25, 1], ["cinta_i", Vector3(24, 0, 6), 0.4, 1], ["cinta_d", Vector3(24, 0, 6), 0.7, 1], ["brazo_i", Vector3(24, 0, 0), 0, 1], ["brazo_d", Vector3(24, 0, 0), 0.5, 1]]]}
		&"testigo_hueco": # no se le ven los pies ni el apuro: la toga hace el paso sola
			var toga := func(a: float) -> Array: return [["pliegue_0", Vector3(a, 0, 0), 0.0, 1], ["pliegue_1", Vector3(a, 0, 0), 0.14, 1], ["pliegue_2", Vector3(a, 0, 0), 0.28, 1], ["pliegue_3", Vector3(a, 0, 0), 0.43, 1], ["pliegue_4", Vector3(a, 0, 0), 0.57, 1], ["pliegue_5", Vector3(a, 0, 0), 0.71, 1], ["pliegue_6", Vector3(a, 0, 0), 0.86, 1]]
			return {"idle": [4.2, toga.call(1.5) + [["torso", Vector3(2, 4, 0), 0, 1], ["cabeza", Vector3(0, 0, 12), 0.2, 1], ["mano_d", Vector3(0, 0, 6), 0.1, 1], ["mascara", Vector3(8, 0, 10), 0.4, 1], ["chispa_i", "e", 0.8, 0, 2], ["chispa_d", "e", 0.8, 0.5, 2]]],
				"walk": [1.6, toga.call(4.0) + [["toga", Vector3(2, 6, 2), 0.25, 1], ["toga", "p", Vector3(0, 0.03, 0), 0, 1], ["cabeza", Vector3(4, 0, 8), 0.3, 1], ["cara_0", Vector3(12, 0, 0), 0, 1], ["cara_1", Vector3(12, 0, 0), 0.3, 1], ["cara_2", Vector3(12, 0, 0), 0.6, 1], ["brazo_i", Vector3(6, 0, 0), 0, 1]]],
				"run": [0.9, toga.call(7.0) + [["toga", Vector3(3, 10, 4), 0.25, 1], ["toga", "p", Vector3(0, 0.06, 0), 0, 1], ["torso", Vector3(6, 0, 0), 0, 1], ["cabeza", Vector3(8, 0, 14), 0.3, 1], ["cara_0", Vector3(26, 0, 0), 0, 1], ["cara_1", Vector3(26, 0, 0), 0.3, 1], ["cara_2", Vector3(26, 0, 0), 0.6, 1], ["brazo_i", Vector3(14, 0, 0), 0, 1]]]}
		&"torniquete_vivo": # avanza bailoteando la base; los brazos nunca paran del todo
			return {"idle": [3.0, [["eje", Vector3(0, 14, 0), 0, 1], ["cabeza", Vector3(0, 8, 0), 0.4, 1], ["cifra_2", Vector3(70, 0, 0), 0, 1], ["boleto", Vector3(12, 0, 0), 0, 2], ["luz", "e", 0.3, 0, 2]]],
				"walk": [1.1, [["base", Vector3(3, 12, 3), 0, 1], ["base", "p", Vector3(0, 0.05, 0), 0, 1], ["eje", Vector3(0, 40, 0), 0.2, 1], ["cabeza", Vector3(4, 0, 6), 0.3, 1], ["cifra_1", Vector3(60, 0, 0), 0, 1], ["cifra_2", Vector3(120, 0, 0), 0, 1]]],
				"run": [0.6, [["base", Vector3(5, 18, 5), 0, 1], ["base", "p", Vector3(0, 0.1, 0), 0, 1], ["eje", Vector3(0, 70, 0), 0.2, 1], ["cabeza", Vector3(8, 0, 9), 0.3, 1], ["cifra_0", Vector3(60, 0, 0), 0, 1], ["cifra_2", Vector3(140, 0, 0), 0, 1], ["boleto", Vector3(30, 0, 0), 0, 1]]]}
		&"ujier_pliegue": # el cuerpo se estira y se junta como un fuelle a cada paso
			var fuelle := func(a: float, n: int) -> Array: return [["pliegue_0", Vector3(-a, 0, 0), 0, n], ["pliegue_1", Vector3(a * 2.0, 0, 0), 0, n], ["pliegue_2", Vector3(-a * 2.0, 0, 0), 0, n], ["pliegue_3", Vector3(a * 2.0, 0, 0), 0, n], ["pliegue_4", Vector3(-a * 2.0, 0, 0), 0, n], ["pliegue_5", Vector3(a * 2.0, 0, 0), 0, n], ["hombros", Vector3(-a, 0, 0), 0, n]]
			return {"idle": [3.8, fuelle.call(4.0, 1) + [["cabeza", Vector3(0, 30, 0), 0, 1], ["cordel", Vector3(8, 0, 0), 0.3, 1], ["guante_d", Vector3(8, 0, 0), 0.1, 1]]],
				"walk": [1.1, _bipedo(28, 24) + fuelle.call(7.0, 2) + [["cadera", Vector3(0, 8, 0), 0, 1], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0, 1], ["borla", Vector3(20, 0, 0), 0.2, 1]]],
				"run": [0.6, _bipedo(42, 40) + fuelle.call(12.0, 2) + [["cadera", Vector3(0, 14, 0), 0, 1], ["cadera", "p", Vector3(0, 0.05, 0), 0, 1], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(40, 0, 0), 0, 1], ["borla", Vector3(40, 0, 0), 0.2, 1]]]}
		&"valija_viuda": # pasitos cortos y la tapa que no termina de cerrar
			return {"idle": [3.6, [["tapa", Vector3(5, 0, 0), 0, 1], ["velo", Vector3(4, 0, 2), 0.2, 1], ["copa", Vector3(3, 0, 3), 0.3, 1], ["corbata", Vector3(5, 0, 4), 0.4, 1], ["manga", Vector3(6, 0, 4), 0.1, 1], ["etiqueta", Vector3(0, 0, 10), 0, 1]]],
				"walk": [0.8, _pasos(2, Vector3(24, 0, 0)) + [["caja", Vector3(0, 0, 4), 0.25, 1], ["tapa", Vector3(8, 0, 0), 0, 2], ["velo", Vector3(8, 0, 4), 0.2, 1], ["corbata", Vector3(12, 0, 8), 0.3, 1], ["manga", Vector3(14, 0, 6), 0.1, 1]]],
				"run": [0.44, _pasos(2, Vector3(38, 0, 0)) + [["caja", "p", Vector3(0, 0.08, 0), 0, 1], ["caja", Vector3(6, 0, 4), 0.25, 1], ["tapa", Vector3(18, 0, 0), 0, 1], ["velo", Vector3(16, 0, 4), 0.2, 1], ["corbata", Vector3(26, 0, 12), 0.3, 1], ["manga", Vector3(30, 0, 8), 0.1, 1]]]}
	return {}


## Golpes por poses: [t, {articulación: grados | "p:art": metros | "e:art": escala}]. El motor estira el gesto para que el
## segundo 1.0 caiga justo cuando sale el golpe: ahí va siempre la clave más fuerte.
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"aguatero_tinta": # revolea un balde / levanta la vara y vuelca los dos
			o["attack_a"] = [1.7, [[0.0, {}], [0.7, {"torso": Vector3(8, -34, 0), "soga_1": Vector3(-50, 0, 10), "cadera": Vector3(0, -12, 0), "cabeza": Vector3(0, 20, 0)}], [1.0, {"torso": Vector3(-8, 38, 0), "soga_1": Vector3(94, 0, 0), "balde_1": Vector3(30, 0, 0), "cadera": Vector3(0, 12, 0), "e:chorreo_1": Vector3(1.6, 1.8, 1.6)}], [1.2, {"torso": Vector3(-6, 30, 0), "soga_1": Vector3(60, 0, 0), "balde_1": Vector3(50, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.65, {"torso": Vector3(20, 0, 0), "p:vara": Vector3(0, 0.2, 0.02), "brazo_i": Vector3(0, 0, -34), "brazo_d": Vector3(0, 0, 34), "soga_0": Vector3(-20, 0, 0), "soga_1": Vector3(-20, 0, 0), "cabeza": Vector3(24, 0, 0)}], [1.0, {"torso": Vector3(-26, 0, 0), "soga_0": Vector3(70, 0, 0), "soga_1": Vector3(70, 0, 0), "balde_0": Vector3(70, 0, 0), "balde_1": Vector3(70, 0, 0), "cabeza": Vector3(-46, 0, 0), "e:gota": Vector3(2.4, 3, 2.4)}],
				[1.7, {"torso": Vector3(-22, 0, 0), "soga_0": Vector3(50, 0, 0), "soga_1": Vector3(50, 0, 0), "balde_0": Vector3(80, 0, 0), "balde_1": Vector3(80, 0, 0), "cabeza": Vector3(-40, 0, 0)}], [2.4, {}]]]
		&"boton_equipaje": # enhebra de frente / separa los abrigos y los manda a desfilar
			hit = "percha"
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"percha": Vector3(8, -20, 0), "cara": Vector3(16, 0, -60), "hebra": Vector3(-30, 0, 0), "manga_d": Vector3(-30, 0, 10)}], [1.0, {"percha": Vector3(-12, 20, 0), "cara": Vector3(-14, 0, 60), "hebra": Vector3(96, 0, 0), "manga_d": Vector3(80, 0, 0), "p:cara": Vector3(0, 0, -0.16)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"p:percha": Vector3(0, 0.14, 0), "manga_i": Vector3(0, 0, -76), "manga_d": Vector3(0, 0, 76), "cara": Vector3(10, 0, 90), "faldon_0": Vector3(30, 0, 0), "faldon_2": Vector3(30, 0, 0)}], [1.0, {"p:percha": Vector3(0, -0.02, -0.05), "p:segundo": Vector3(0.3, -0.03, 0), "p:tercero": Vector3(-0.3, -0.03, 0), "segundo": Vector3(0, 0, -12), "tercero": Vector3(0, 0, 12), "manga_i": Vector3(70, 0, -10), "manga_d": Vector3(70, 0, 10), "cara": Vector3(-10, 0, 180)}],
				[1.8, {"p:segundo": Vector3(0.2, 0, 0), "p:tercero": Vector3(-0.2, 0, 0), "manga_i": Vector3(56, 0, -10), "manga_d": Vector3(56, 0, 10), "cara": Vector3(0, 0, 270)}], [2.6, {"cara": Vector3(0, 0, 360)}]]]
		&"buho_indice": # se para en una pata y rasga / abre todos los cajones de golpe
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(16, 0, 6), "pata_d0": Vector3(70, 0, 0), "cabeza": Vector3(-10, 0, 0), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [1.0, {"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0.12, -0.2), "pata_d0": Vector3(30, 0, 0), "pata_i0": Vector3(40, 0, 0), "ala_i": Vector3(0, 0, -20), "ala_d": Vector3(0, 0, 20), "cabeza": Vector3(8, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cabeza": Vector3(0, 130, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "p:cuerpo": Vector3(0, -0.03, 0)}], [1.0, {"cabeza": Vector3(0, 10, 0), "ala_i": Vector3(0, 0, -110), "ala_d": Vector3(0, 0, 110), "p:cajon_00": Vector3(0, 0, -0.24), "p:cajon_11": Vector3(0, 0, -0.26), "p:cajon_20": Vector3(0, 0, -0.24), "p:cajon_21": Vector3(0, 0, -0.14), "e:pupila_i": Vector3(3, 1, 1), "e:pupila_d": Vector3(3, 1, 1)}],
				[1.8, {"cabeza": Vector3(0, -20, 0), "ala_i": Vector3(0, 0, -90), "ala_d": Vector3(0, 0, 90), "p:cajon_01": Vector3(0, 0, -0.24), "p:cajon_10": Vector3(0, 0, -0.26), "p:cajon_21": Vector3(0, 0, -0.24)}], [2.6, {}]]]
		&"candado_sordo": # descarga el arco como una maza / lo saca entero y lo clava de vuelta
			hit = "cuerpo"
			o["attack_a"] = [1.8, [[0.0, {}], [0.7, {"cuerpo": Vector3(12, 0, 0), "arco": Vector3(56, 0, 0), "cadena_i0": Vector3(-20, 0, 0), "cadena_d0": Vector3(-20, 0, 0)}], [1.0, {"cuerpo": Vector3(-22, 0, 0), "arco": Vector3(-92, 0, 0), "cadena_i0": Vector3(40, 0, 0), "cadena_d0": Vector3(40, 0, 0)}], [1.25, {"cuerpo": Vector3(-20, 0, 0), "arco": Vector3(-80, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.75, {"p:arco": Vector3(0, 0.42, 0), "arco": Vector3(0, 60, 0), "cadena_i0": Vector3(0, 0, -50), "cadena_d0": Vector3(0, 0, 50), "e:ojo": Vector3(1.6, 1.6, 1.6)}], [1.0, {"p:arco": Vector3(0, -0.12, 0), "e:cuerpo": Vector3(1.08, 0.9, 1.08), "e:ojo": Vector3(0.4, 0.4, 0.4), "cadena_i0": Vector3(0, 0, 10), "cadena_d0": Vector3(0, 0, -10)}], [1.8, {"p:arco": Vector3(0, -0.12, 0), "e:ojo": Vector3(0.4, 0.4, 0.4)}], [2.6, {}]]]
		&"cangrejo_sellos": # uno, dos y los dos / levanta la tapa y sella a cada lado de la frontera
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"brazo_i": Vector3(50, 0, -20), "brazo_d": Vector3(20, 0, 10), "cuerpo": Vector3(8, -8, 0)}], [1.0, {"brazo_i": Vector3(-14, 0, 0), "brazo_d": Vector3(54, 0, 20), "cuerpo": Vector3(-6, 8, 0), "p:cuerpo": Vector3(0, -0.03, -0.1)}], [1.2, {"brazo_d": Vector3(-14, 0, 0), "cuerpo": Vector3(-6, -8, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.7, {"brazo_i": Vector3(56, 0, -30), "brazo_d": Vector3(56, 0, 30), "tapa": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0), "tallo_i": Vector3(-20, 0, 0), "tallo_d": Vector3(-20, 0, 0)}], [1.0, {"brazo_i": Vector3(-10, 0, -44), "brazo_d": Vector3(-10, 0, 44), "tapa": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0)}], [1.7, {"brazo_i": Vector3(-8, 0, -40), "brazo_d": Vector3(-8, 0, 40), "tapa": Vector3(-30, 0, 0)}], [2.4, {}]]]
		&"canilla_hueso": # tira los garfios y recoge / hace girar la plomada por encima
			hit = "carrete"
			o["attack_a"] = [1.6, [[0.0, {}], [0.6, {"vertebra_0": Vector3(16, 0, 0), "brazo_i": Vector3(-30, 0, -20), "brazo_d": Vector3(-30, 0, 20), "antebrazo_i": Vector3(40, 0, 0), "antebrazo_d": Vector3(40, 0, 0)}], [1.0, {"vertebra_0": Vector3(-34, 0, 0), "vertebra_2": Vector3(-16, 0, 0), "brazo_i": Vector3(50, 0, 10), "brazo_d": Vector3(50, 0, -10), "antebrazo_i": Vector3(-46, 0, 0), "antebrazo_d": Vector3(-46, 0, 0)}], [1.3, {"vertebra_0": Vector3(20, 0, 0), "brazo_i": Vector3(-20, 0, 0), "brazo_d": Vector3(-20, 0, 0), "antebrazo_i": Vector3(50, 0, 0), "antebrazo_d": Vector3(50, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"vertebra_0": Vector3(10, 0, 0), "cabeza": Vector3(20, 90, 0), "hebra": Vector3(60, 0, 0), "vuelta_1": Vector3(60, 0, 0)}], [1.0, {"cabeza": Vector3(10, -50, 0), "hebra": Vector3(100, 0, 0), "vuelta_1": Vector3(-60, 0, 0), "brazo_i": Vector3(0, 0, -60), "brazo_d": Vector3(0, 0, 60)}], [1.5, {"cabeza": Vector3(10, -180, 0), "hebra": Vector3(100, 0, 0), "brazo_i": Vector3(0, 0, -60), "brazo_d": Vector3(0, 0, 60)}], [2.0, {"cabeza": Vector3(10, -310, 0), "hebra": Vector3(80, 0, 0)}], [2.8, {"cabeza": Vector3(0, -360, 0)}]]]
		&"farol_ausentes": # cabecea la lámpara hacia los costados vacíos / se endereza y alumbra lejos
			hit = "poste_0"
			o["attack_a"] = [1.7, [[0.0, {}], [0.7, {"poste_0": Vector3(8, 0, 0), "poste_1": Vector3(22, 0, 0), "cabeza": Vector3(-30, 0, 0), "e:llama": Vector3(0.6, 0.6, 0.6)}], [1.0, {"poste_0": Vector3(-14, 0, 0), "poste_1": Vector3(-38, 0, 0), "cabeza": Vector3(50, 0, 0), "e:llama": Vector3(2, 2, 2), "bufanda": Vector3(40, 0, 0)}], [1.2, {"poste_0": Vector3(-8, 0, 0), "poste_1": Vector3(-20, 20, 0), "cabeza": Vector3(-20, 0, 20)}], [1.7, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.7, {"poste_1": Vector3(-10, 0, 0), "poste_2": Vector3(-20, 0, 0), "e:llama": Vector3(0.2, 0.2, 0.2), "cabeza": Vector3(-14, 0, 0)}], [1.0, {"poste_1": Vector3(6, 0, 0), "poste_2": Vector3(34, 0, 0), "poste_3": Vector3(20, 0, 0), "cabeza": Vector3(-40, 0, 0), "e:llama": Vector3(2.6, 2.2, 2.6), "e:ojo_i": Vector3(2, 2, 2), "e:ojo_d": Vector3(2, 2, 2), "aguja_reloj": Vector3(0, 0, 120)}],
				[1.9, {"poste_2": Vector3(30, 0, 0), "poste_3": Vector3(20, 0, 0), "cabeza": Vector3(-36, 30, 0), "e:llama": Vector3(2.4, 2, 2.4), "aguja_reloj": Vector3(0, 0, 240)}], [2.7, {"aguja_reloj": Vector3(0, 0, 360)}]]]
		&"gramofono_ciego": # raya con la púa / da cuerda y la bocina se hincha
			hit = "caja"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"brazo": Vector3(34, 60, 0), "caja": Vector3(8, 0, 0), "cuello": Vector3(10, 0, 0)}], [1.0, {"brazo": Vector3(8, -40, 0), "caja": Vector3(-14, 0, 0), "p:caja": Vector3(0, -0.02, -0.16), "p:brazo": Vector3(0, 0.02, -0.3), "disco": Vector3(0, -120, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.35, {"codo_manivela": Vector3(120, 0, 0), "bocina": Vector3(10, 0, 0)}], [0.7, {"codo_manivela": Vector3(240, 0, 0), "bocina": Vector3(20, 0, 0), "e:campana": Vector3(0.8, 0.8, 0.9), "cuello": Vector3(12, 0, 0)}], [1.0, {"codo_manivela": Vector3(360, 0, 0), "bocina": Vector3(-14, 0, 0), "e:campana": Vector3(1.35, 1.35, 1.25), "cuello": Vector3(-16, 0, 0), "nudo": Vector3(-70, 0, 0), "disco": Vector3(0, 140, 0)}],
				[2.0, {"codo_manivela": Vector3(360, 0, 0), "bocina": Vector3(-10, 0, 0), "e:campana": Vector3(1.25, 1.25, 1.2), "nudo": Vector3(-50, 0, 0), "disco": Vector3(0, 280, 0)}], [2.8, {"codo_manivela": Vector3(360, 0, 0), "disco": Vector3(0, 360, 0)}]]]
		&"lebrel_lacre": # se agacha y muerde / olfatea, aúlla y sale a dar la vuelta
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, -0.12, 0.2), "cuerpo": Vector3(-6, 0, 0), "pata_i0": Vector3(30, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_i0": Vector3(-40, 0, 0), "cana_d0": Vector3(-40, 0, 0), "pata_i1": Vector3(-20, 0, 0), "pata_d1": Vector3(-20, 0, 0), "cana_i1": Vector3(30, 0, 0), "cana_d1": Vector3(30, 0, 0), "cuello": Vector3(24, 0, 0)}],
				[1.0, {"p:cuerpo": Vector3(0, 0.12, -0.45), "cuerpo": Vector3(8, 0, 0), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(40, 0, 0), "pata_i1": Vector3(-46, 0, 0), "pata_d1": Vector3(-40, 0, 0), "cuello": Vector3(-34, 0, 0), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(-30, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.4, {"cuello": Vector3(-50, 20, 0), "cabeza": Vector3(-10, 0, 0)}], [0.7, {"cuello": Vector3(30, 0, 0), "cabeza": Vector3(40, 0, 0), "mandibula": Vector3(-26, 0, 0), "oreja_i": Vector3(40, 0, 0), "oreja_d": Vector3(40, 0, 0)}], [1.0, {"cuerpo": Vector3(0, -20, 12), "p:cuerpo": Vector3(0.1, 0.06, -0.3), "cuello": Vector3(-20, -20, 0), "pata_i0": Vector3(46, 0, 0), "pata_d0": Vector3(40, 0, 0), "pata_i1": Vector3(-44, 0, 0), "pata_d1": Vector3(-38, 0, 0), "cola_0": Vector3(-20, 30, 0)}], [2.2, {}]]]
		&"mosca_rubrica": # se cuadra y cae en picada con la pluma / traza el ocho en el aire
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.65, {"p:cuerpo": Vector3(0, 0.36, 0.2), "cuerpo": Vector3(26, 0, 0), "portapluma": Vector3(-30, 0, 0), "abdomen": Vector3(-20, 0, 0), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [1.0, {"p:cuerpo": Vector3(0, -0.55, -0.5), "cuerpo": Vector3(-40, 0, 0), "portapluma": Vector3(20, 0, 0), "abdomen": Vector3(24, 0, 0), "ala_i": Vector3(0, 40, 20), "ala_d": Vector3(0, -40, -20)}], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.4, {"cuerpo": Vector3(0, -30, 50), "p:cuerpo": Vector3(-0.4, 0.2, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30)}], [0.7, {"cuerpo": Vector3(0, 30, -50), "p:cuerpo": Vector3(0.4, 0.2, 0), "ala_i": Vector3(0, 0, 20), "ala_d": Vector3(0, 0, -20)}], [1.0, {"cuerpo": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.3), "e:abdomen": Vector3(0.75, 0.75, 1.15), "portapluma": Vector3(30, 0, 0), "ala_i": Vector3(0, 0, -44), "ala_d": Vector3(0, 0, 44)}],
				[1.7, {"cuerpo": Vector3(-20, 0, 20), "e:abdomen": Vector3(0.8, 0.8, 1.1), "ala_i": Vector3(0, 0, -20), "ala_d": Vector3(0, 0, 20)}], [2.4, {}]]]
		&"ordenador_llaves": # mete el llavón y gira la muñeca / sacude el manojo hasta que suena la cerradura
			hit = "columna"
			o["attack_a"] = [1.7, [[0.0, {}], [0.65, {"columna": Vector3(6, -34, 0), "brazo_d": Vector3(-40, 0, 20), "antebrazo_d": Vector3(50, 0, 0)}], [1.0, {"columna": Vector3(-14, 34, 0), "brazo_d": Vector3(66, 0, -10), "antebrazo_d": Vector3(-20, 0, 0), "llavon": Vector3(0, 90, 0), "muslo_i": Vector3(24, 0, 0)}], [1.3, {"columna": Vector3(-12, -20, 0), "brazo_d": Vector3(60, 0, 20), "llavon": Vector3(0, -50, 0)}], [1.7, {}]]]
			var suelta := {"columna": Vector3(-8, 0, 0), "brazo_i": Vector3(90, 0, -10), "antebrazo_i": Vector3(30, 0, 0), "argolla": Vector3(-60, 0, 0), "brazo_d": Vector3(40, 0, 30), "llavon": Vector3(0, 120, 0)}
			var cuelga := {"columna": Vector3(-6, 0, 0), "brazo_i": Vector3(84, 0, -10), "antebrazo_i": Vector3(30, 0, 0), "argolla": Vector3(20, 0, 0), "llavon": Vector3(0, 0, 0)}
			for k in 7:
				suelta["llave_%d" % k] = Vector3(0, 0, 56)
				cuelga["llave_%d" % k] = Vector3(0, 0, -30 if k % 2 == 0 else 30)
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"columna": Vector3(10, 0, 0), "brazo_i": Vector3(130, 0, -10), "antebrazo_i": Vector3(10, 0, 0), "argolla": Vector3(40, 0, 0)}], [1.0, suelta], [1.6, cuelga], [2.8, {}]]]
		&"pasaporte_alado": # se cierra de golpe y corta con el canto / se abre entero y estampa el visado
			hit = "lomo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"lomo": Vector3(20, 0, 0), "p:lomo": Vector3(0, 0.2, 0.2), "tapa_i": Vector3(0, 40, 0), "tapa_d": Vector3(0, -40, 0)}], [1.0, {"lomo": Vector3(-40, 0, 0), "p:lomo": Vector3(0, -0.2, -0.5), "tapa_i": Vector3(0, -104, 0), "tapa_d": Vector3(0, 104, 0), "hoja_i0": Vector3(0, -90, 0), "hoja_d0": Vector3(0, 90, 0), "hoja_i1": Vector3(0, -76, 0), "hoja_d1": Vector3(0, 76, 0), "hoja_i2": Vector3(0, -62, 0), "hoja_d2": Vector3(0, 62, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.3, [[0.0, {}], [0.65, {"p:lomo": Vector3(0, 0.34, 0.1), "lomo": Vector3(24, 0, 0), "tapa_i": Vector3(0, -30, 0), "tapa_d": Vector3(0, 30, 0), "e:visado": Vector3(0.4, 0.4, 0.4)}], [1.0, {"p:lomo": Vector3(0, -0.1, -0.3), "lomo": Vector3(-18, 0, 0), "tapa_i": Vector3(0, 24, 0), "tapa_d": Vector3(0, -24, 0), "e:visado": Vector3(2, 2, 1.4), "visado": Vector3(0, 0, 90), "cinta_0": Vector3(50, 0, 0)}], [1.6, {"lomo": Vector3(-10, 0, 0), "e:visado": Vector3(1.8, 1.8, 1.2), "visado": Vector3(0, 0, 90)}], [2.3, {}]]]
		&"polilla_vinilo": # junta las alas adelante y sacude el polvo / tres golpes de ala y falta uno
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"ala_i": Vector3(0, 50, 0), "ala_d": Vector3(0, -50, 0), "alita_i": Vector3(0, 40, 0), "alita_d": Vector3(0, -40, 0), "p:cuerpo": Vector3(0, 0.14, 0.2)}], [1.0, {"ala_i": Vector3(0, -76, 0), "ala_d": Vector3(0, 76, 0), "alita_i": Vector3(0, -60, 0), "alita_d": Vector3(0, 60, 0), "p:cuerpo": Vector3(0, -0.1, -0.25), "cuerpo": Vector3(12, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.35, {"ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "p:cuerpo": Vector3(0, 0.16, 0)}], [0.65, {"ala_i": Vector3(0, 0, 24), "ala_d": Vector3(0, 0, -24)}], [1.0, {"ala_i": Vector3(0, -30, -44), "ala_d": Vector3(0, 30, 44), "p:cuerpo": Vector3(0, 0.24, -0.1), "antena_i": Vector3(-40, 0, 0), "antena_d": Vector3(-40, 0, 0), "etiqueta_i": Vector3(0, 0, 120), "etiqueta_d": Vector3(0, 0, -120)}], [1.9, {"ala_i": Vector3(0, 0, 30), "ala_d": Vector3(0, 0, -30), "etiqueta_i": Vector3(0, 0, 240), "etiqueta_d": Vector3(0, 0, -240)}], [2.8, {"etiqueta_i": Vector3(0, 0, 360), "etiqueta_d": Vector3(0, 0, -360)}]]]
		&"prefecto_nadie": # apoya el sello del cargo / señala la salida y se le abre la capa
			o["attack_a"] = [1.9, [[0.0, {}], [0.7, {"torso": Vector3(10, 18, 0), "brazo_d": Vector3(120, 0, 10), "antebrazo_d": Vector3(20, 0, 0), "baston": Vector3(-20, 0, 0)}], [1.0, {"torso": Vector3(-20, -10, 0), "brazo_d": Vector3(50, 0, 0), "antebrazo_d": Vector3(10, 0, 0), "baston": Vector3(-84, 0, 0), "muslo_i": Vector3(26, 0, 0), "pierna_i": Vector3(-20, 0, 0), "p:gorra": Vector3(0, 0.08, -0.04)}], [1.3, {"torso": Vector3(-18, -8, 0), "brazo_d": Vector3(46, 0, 0), "baston": Vector3(-80, 0, 0)}], [1.9, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"torso": Vector3(8, 0, 0), "brazo_i": Vector3(40, 0, -50), "brazo_d": Vector3(40, 0, 50), "p:gorra": Vector3(0, 0.22, 0), "e:bruma": Vector3(1.8, 1.8, 1.8), "capa": Vector3(-10, 0, 0)}], [1.0, {"torso": Vector3(-8, 24, 0), "brazo_i": Vector3(94, 0, 0), "antebrazo_i": Vector3(-20, 0, 0), "brazo_d": Vector3(0, 0, 40), "p:gorra": Vector3(0, 0.1, -0.06), "e:bruma": Vector3(2.4, 2.6, 2.4), "capa": Vector3(-34, 0, 0), "e:capa": Vector3(1.5, 1, 1)}],
				[2.1, {"torso": Vector3(-6, -20, 0), "brazo_i": Vector3(92, 0, 0), "antebrazo_i": Vector3(-20, 0, 0), "p:gorra": Vector3(0, 0.12, 0), "e:bruma": Vector3(2, 2.2, 2), "capa": Vector3(-28, 0, 0), "e:capa": Vector3(1.4, 1, 1)}], [3.0, {}]]]
		&"salamandra_folio": # gira sobre las manos y barre con la cola / se para y enciende las actas
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"cuerpo": Vector3(0, -30, 0), "cola_0": Vector3(0, -26, 0), "cola_1": Vector3(0, -26, 0), "cola_2": Vector3(0, -20, 0), "cuello": Vector3(0, 30, 0)}], [1.0, {"cuerpo": Vector3(0, 80, 0), "cola_0": Vector3(0, 30, 0), "cola_1": Vector3(0, 30, 0), "cola_2": Vector3(0, 26, 0), "cola_3": Vector3(0, 20, 0), "e:rescoldo": Vector3(2.4, 2.4, 2.4), "cuello": Vector3(0, -40, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0.05), "quijada": Vector3(-6, 0, 0)}], [1.0, {"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "cuello": Vector3(20, 0, 0), "cabeza": Vector3(-16, 0, 0), "quijada": Vector3(-30, 0, 0), "acta_0": Vector3(-30, 0, 0), "acta_1": Vector3(-30, 0, 0), "acta_2": Vector3(-30, 0, 0), "acta_3": Vector3(-30, 0, 0), "acta_4": Vector3(-30, 0, 0), "e:filo_0": Vector3(1.2, 3, 2), "e:filo_1": Vector3(1.2, 3.6, 2), "e:filo_2": Vector3(1.2, 4, 2), "e:filo_3": Vector3(1.2, 3.6, 2), "e:filo_4": Vector3(1.2, 3, 2), "cola_0": Vector3(-10, 0, 0)}],
				[1.8, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0), "quijada": Vector3(-20, 0, 0), "acta_1": Vector3(-20, 0, 0), "acta_3": Vector3(-20, 0, 0), "e:filo_1": Vector3(1.1, 2.4, 2), "e:filo_3": Vector3(1.1, 2.4, 2)}], [2.6, {}]]]
		&"sastre_bolsillo": # puntada corta y puntada larga / abre la tijera entera y corta la tela del piso
			hit = "busto"
			o["attack_a"] = [1.4, [[0.0, {}], [0.45, {"busto": Vector3(-4, 14, 0), "brazo_i": Vector3(30, 0, 0)}], [0.7, {"busto": Vector3(6, 30, 0), "brazo_i": Vector3(-30, 0, 0), "antebrazo_i": Vector3(40, 0, 0)}], [1.0, {"busto": Vector3(-14, -28, 0), "brazo_i": Vector3(66, 0, 8), "antebrazo_i": Vector3(-30, 0, 0), "aguja": Vector3(16, 0, 0), "hebra": Vector3(-40, 0, 0), "cabeza": Vector3(-10, 10, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.5, [[0.0, {}], [0.7, {"busto": Vector3(12, -16, 0), "brazo_d": Vector3(110, 0, 10), "antebrazo_d": Vector3(-10, 0, 0), "hoja_0": Vector3(0, 0, -44), "hoja_1": Vector3(0, 0, 44), "brazo_i": Vector3(20, 0, -40)}], [1.0, {"busto": Vector3(-24, 10, 0), "brazo_d": Vector3(24, 0, 0), "antebrazo_d": Vector3(-10, 0, 0), "hoja_0": Vector3(0, 0, 8), "hoja_1": Vector3(0, 0, -8), "cabeza": Vector3(-14, 0, 0), "p:papelito": Vector3(0, 0.12, 0)}], [1.6, {"busto": Vector3(-20, 20, 0), "brazo_d": Vector3(26, 0, 20), "hoja_0": Vector3(0, 0, -26), "hoja_1": Vector3(0, 0, 26)}], [2.5, {}]]]
		&"testigo_hueco": # la mano que jura baja a dar vuelta la cara / se pone una máscara y se parte en dos
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"torso": Vector3(6, -34, 0), "brazo_d": Vector3(-20, 0, 10), "mano_d": Vector3(-20, 0, 0)}], [1.0, {"torso": Vector3(-10, 40, 0), "brazo_d": Vector3(94, 0, -30), "antebrazo_d": Vector3(0, 0, -30), "cabeza": Vector3(0, 30, 0)}], [1.25, {"torso": Vector3(-6, 50, 0), "brazo_d": Vector3(80, 0, -50), "cabeza": Vector3(0, -20, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.7, {"brazo_i": Vector3(50, 0, 20), "antebrazo_i": Vector3(30, 0, 10), "cabeza": Vector3(-10, 0, 0), "brazo_d": Vector3(0, 0, 20)}], [1.0, {"torso": Vector3(8, 0, 0), "brazo_i": Vector3(20, 0, -70), "antebrazo_i": Vector3(-30, 0, 0), "brazo_d": Vector3(20, 0, -40), "antebrazo_d": Vector3(0, 0, -30), "e:cabeza": Vector3(1.35, 1.1, 1), "e:chispa_i": Vector3(3, 3, 3), "e:chispa_d": Vector3(3, 3, 3)}], [1.8, {"torso": Vector3(-8, 0, 0), "brazo_i": Vector3(40, 0, -40), "brazo_d": Vector3(30, 0, 0), "e:cabeza": Vector3(1.2, 1.1, 1)}], [2.7, {}]]]
		&"torniquete_vivo": # una vuelta de barra / clava la base y gira sin parar
			hit = "poste"
			o["attack_a"] = [1.5, [[0.0, {}], [0.55, {"eje": Vector3(0, 60, 0), "poste": Vector3(6, 0, 0)}], [0.78, {"eje": Vector3(0, -50, 0), "poste": Vector3(-4, 0, 0)}], [1.0, {"eje": Vector3(0, -180, 0), "poste": Vector3(-10, 0, 0), "cabeza": Vector3(-8, 0, 0), "cifra_2": Vector3(120, 0, 0)}], [1.5, {"eje": Vector3(0, -270, 0)}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.4, {"p:base": Vector3(0, 0.24, 0), "eje": Vector3(0, 40, 0)}], [0.7, {"p:base": Vector3(0, 0.3, 0), "eje": Vector3(0, 90, 0), "cabeza": Vector3(0, -30, 0), "e:luz": Vector3(1.4, 1.4, 1.4)}], [1.0, {"p:base": Vector3(0, -0.02, 0), "eje": Vector3(0, -30, 0), "cabeza": Vector3(-10, 0, 0), "e:luz": Vector3(2.2, 2.2, 2.2), "cifra_0": Vector3(110, 0, 0), "cifra_1": Vector3(110, 0, 0), "cifra_2": Vector3(110, 0, 0)}], [1.5, {"eje": Vector3(0, -150, 0), "e:luz": Vector3(2, 2, 2)}], [2.0, {"eje": Vector3(0, -260, 0), "e:luz": Vector3(1.6, 1.6, 1.6)}], [2.6, {"eje": Vector3(0, -360, 0)}]]]
		&"ujier_pliegue": # codos afuera y paso al frente / se dobla entero, se estira y cierra el pasillo
			hit = "cadera"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"brazo_i": Vector3(-10, 0, -10), "brazo_d": Vector3(-10, 0, 10), "antebrazo_i": Vector3(60, 0, 0), "antebrazo_d": Vector3(60, 0, 0), "cadera": Vector3(0, -14, 0)}], [1.0, {"brazo_i": Vector3(0, 0, -74), "brazo_d": Vector3(0, 0, 74), "antebrazo_i": Vector3(50, 0, 60), "antebrazo_d": Vector3(50, 0, -60), "cadera": Vector3(0, 14, 0), "muslo_d": Vector3(26, 0, 0), "cabeza": Vector3(0, 40, 0)}], [1.4, {}]]]
			var chico := {"pliegue_0": Vector3(20, 0, 0), "hombros": Vector3(20, 0, 0), "cabeza": Vector3(0, 60, 0), "brazo_i": Vector3(0, 0, -20), "brazo_d": Vector3(0, 0, 20)}
			var largo := {"pliegue_0": Vector3(-20, 0, 0), "hombros": Vector3(-20, 0, 0), "cabeza": Vector3(0, -30, 0), "brazo_i": Vector3(70, 0, -40), "brazo_d": Vector3(70, 0, 40), "antebrazo_i": Vector3(-30, 0, 30), "antebrazo_d": Vector3(-30, 0, -30)}
			var junta := {"pliegue_0": Vector3(-14, 0, 0), "hombros": Vector3(-14, 0, 0), "brazo_i": Vector3(80, 0, 14), "brazo_d": Vector3(80, 0, -14), "antebrazo_i": Vector3(-30, 0, 10), "antebrazo_d": Vector3(-30, 0, -10)}
			for k in range(1, 6):
				var s := -1.0 if k % 2 == 1 else 1.0
				chico["pliegue_%d" % k] = Vector3(40.0 * s, 0, 0)
				largo["pliegue_%d" % k] = Vector3(-40.0 * s, 0, 0)
				junta["pliegue_%d" % k] = Vector3(-28.0 * s, 0, 0)
			o["attack_b"] = [2.6, [[0.0, {}], [0.65, chico], [1.0, largo], [1.8, junta], [2.6, {}]]]
		&"valija_viuda": # abre y muerde / se abre de par en par y chupa la ropa ajena
			hit = "caja"
			o["attack_a"] = [1.4, [[0.0, {}], [0.65, {"tapa": Vector3(46, 0, 0), "caja": Vector3(10, 0, 0), "p:caja": Vector3(0, 0.02, 0.16), "corbata": Vector3(-20, 0, 0)}], [1.0, {"tapa": Vector3(-10, 0, 0), "caja": Vector3(-10, 0, 0), "p:caja": Vector3(0, 0.08, -0.4), "pata_i0": Vector3(40, 0, 0), "pata_d0": Vector3(40, 0, 0), "pata_i1": Vector3(-30, 0, 0), "pata_d1": Vector3(-30, 0, 0), "velo": Vector3(-30, 0, 0), "corbata": Vector3(50, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"caja": Vector3(-6, 0, 0), "tapa": Vector3(-8, 0, 0), "e:caja": Vector3(1.06, 0.92, 1.06)}], [1.0, {"caja": Vector3(8, 0, 0), "tapa": Vector3(78, 0, 0), "corbata": Vector3(94, 0, 20), "manga": Vector3(-60, 0, 20), "velo": Vector3(60, 0, 0), "p:sombrero": Vector3(0, 0.08, 0), "e:forro": Vector3(1, 3, 1)}], [2.0, {"caja": Vector3(4, 0, 4), "tapa": Vector3(70, 0, 0), "corbata": Vector3(70, 0, -20), "manga": Vector3(-40, 0, -20), "velo": Vector3(50, 0, 0)}], [2.25, {"tapa": Vector3(-10, 0, 0), "p:caja": Vector3(0, 0.05, -0.1)}], [2.8, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas de Villa Callada (Cumbres Eternas): lo que el alud tapó hace cuarenta inviernos y ahora vuelve
## a casa caminando, y los bichos del cerro que aprendieron a vivir sin ruido. El armado, las mallas y las animaciones
## vienen de la Vidriera y de la Costra; acá están solo sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"nieve": ["nieve", "e9f1f7", 0.9, 1.6, 1.0, 0.0], "nieve_vieja": ["nieve", "b4c0ca", 0.85, 2.0, 1.0, 0.0],
	"hielo": ["hielo", "a6d2e8", 0.08, 1.6, 0.78, 0.0], "hielo_hondo": ["hielo", "4688b0", 0.08, 1.8, 0.86, 0.0],
	"escarcha": ["roca_helada", "bcd4e2", 0.45, 2.2, 1.0, 0.0], "pizarra": ["roca_helada", "5e6c78", 0.7, 2.0, 1.0, 0.0],
	"viga": ["madera_viga", "6b4d36", 0.8, 2.0, 1.0, 0.0], "tabla": ["madera_tabla", "93704c", 0.75, 2.0, 1.0, 0.0],
	"tabla_gris": ["madera_tabla", "7d7a76", 0.9, 2.2, 1.0, 0.0], "teja": ["teja", "6d4a42", 0.8, 1.8, 1.0, 0.0],
	"rama": ["corteza", "4c3a2c", 0.9, 3.0, 1.0, 0.0], "hierro": ["hierro", "3d4146", 0.5, 2.8, 1.0, 0.8],
	"chapa": ["hierro", "8d979e", 0.35, 2.6, 1.0, 0.85], "bronce": ["bronce", "a47a42", 0.35, 1.8, 1.0, 0.9],
	"lana_cruda": ["pelaje", "dccfb6", 0.95, 3.0, 1.0, 0.0], "lana_roja": ["tela", "a62f34", 0.95, 3.4, 1.0, 0.0],
	"lana_azul": ["tela", "33567e", 0.95, 3.4, 1.0, 0.0], "lana_mostaza": ["tela", "c08a30", 0.95, 3.4, 1.0, 0.0],
	"pano_gris": ["tela", "565a62", 0.9, 2.4, 1.0, 0.0], "pano_verde": ["tela", "40543f", 0.9, 2.4, 1.0, 0.0],
	"forro": ["tela", "17191f", 1.0, 2.0, 1.0, 0.0], "cuero": ["cuero", "6a4530", 0.65, 2.6, 1.0, 0.0],
	"arpillera": ["tela", "97805a", 0.95, 2.6, 1.0, 0.0], "soga": ["paja", "b99c66", 0.9, 4.0, 1.0, 0.0],
	"pelo_blanco": ["pelaje", "eceae4", 0.9, 2.6, 1.0, 0.0], "pelo_pardo": ["pelaje", "8a6a4a", 0.9, 2.6, 1.0, 0.0],
	"pelo_yak": ["pelaje", "33261f", 0.95, 2.2, 1.0, 0.0], "pelo_cabra": ["pelaje", "9b9186", 0.9, 2.6, 1.0, 0.0],
	"pluma_nival": ["plumas", "eef0ee", 0.85, 2.2, 1.0, 0.0], "pluma_barrada": ["plumas", "8b8780", 0.85, 2.6, 1.0, 0.0],
	"asta": ["hueso", "cbb892", 0.5, 3.0, 1.0, 0.0], "hueso": ["hueso", "e0d8c6", 0.6, 2.6, 1.0, 0.0],
	"cuerno": ["colmillo", "4d4238", 0.5, 3.0, 1.0, 0.0], "colmillo": ["colmillo", "e4d9c0", 0.35, 3.0, 1.0, 0.0],
	"carbon": ["corteza_muerta", "201e20", 0.9, 3.0, 1.0, 0.0], "zanahoria": ["corteza", "dc7228", 0.7, 4.0, 1.0, 0.0],
	"pellejo": ["piel_bicho", "b8c6d2", 0.4, 2.4, 1.0, 0.0], "encia": ["piel_bicho", "8a4a62", 0.3, 3.0, 1.0, 0.0],
	"congelado": ["cuero", "8fa3b2", 0.4, 2.6, 1.0, 0.0], "vidrio": ["cristal", "d2e8f2", 0.05, 1.6, 0.4, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["c4ecff", 4.0], "ojo_tibio": ["ffcf7a", 4.0], "azul": ["4aa8ff", 3.2], "frio": ["9fdcff", 2.4],
	"corona": ["e2f6ff", 4.5]}
const POR_AIRE: Array[StringName] = [&"buho_nival", &"copo_errante", &"abrigo_vacio"]
const RASTREROS: Array[StringName] = [&"trineo_astado", &"cabra_cornisa", &"yak_cencerro", &"liebre_sorda", &"erizo_carambano",
	&"oso_techo", &"ovillo_agujas", &"ventisquero_manos"]

static var _nevada: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _nevada.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_nevada[especie] = l
	return _nevada[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "alud_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"muneco_alud": _muneco(l)
		&"trineo_astado": _trineo(l)
		&"abrigo_vacio": _abrigo(l)
		&"cabra_cornisa": _cabra(l)
		&"buho_nival": _buho(l)
		&"yak_cencerro": _yak(l)
		&"liebre_sorda": _liebre(l)
		&"erizo_carambano": _erizo(l)
		&"oso_techo": _oso(l)
		&"soga_perdida": _soga(l)
		&"esquiador_hondo": _esquiador(l)
		&"campana_muda": _campana(l)
		&"marmota_vigia": _marmota(l)
		&"gusano_nieve": _gusano(l)
		&"estufa_fria": _estufa(l)
		&"farol_errante": _farol(l)
		&"ovillo_agujas": _ovillo(l)
		&"copo_errante": _copo(l)
		&"ventisquero_manos": _ventisquero(l)
		&"cucu_helado": _cucu(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Las tres bolas de siempre, pero nadie lo hizo: se fue juntando solo. Rueda sobre la de abajo y no pierde el sombrero.
static func _muneco(l: Array) -> void:
	_q(l, "base", "raiz", Vector3(0, 0.48, 0), NULO, "esfera", [0.54, 1.0], "nieve")
	for k in 7:
		_q(l, "piedra_%d" % k, "base", Vector3(sin(k * 2.4) * 0.47, -0.16 + 0.08 * (k % 4), cos(k * 2.4) * 0.47), Vector3(30 * k, 50 * k, 0), "caja", [0.1, 0.07, 0.09], "pizarra")
	_q(l, "torso", "raiz", Vector3(0, 0.88, 0), NULO, "esfera", [0.38, 0.72], "nieve", Vector3(0, 0.22, 0))
	for k in 3:
		_q(l, "boton_%d" % k, "torso", Vector3(0, 0.08 + 0.14 * k, -0.36 + 0.02 * absi(k - 1)), NULO, "esfera", [0.04], "carbon")
	_q(l, "bufanda", "torso", Vector3(0, 0.52, 0), Vector3(6, 0, 4), "toro", [0.15, 0.29], "lana_roja")
	_q(l, "punta_bufanda", "bufanda", Vector3(0.16, -0.02, -0.2), Vector3(10, 0, 12), "caja", [0.14, 0.42, 0.04], "lana_roja", Vector3(0, -0.2, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.56, 0), NULO, "esfera", [0.27, 0.5], "nieve", Vector3(0, 0.18, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.25, -0.225), NULO, "esfera", [0.042], "carbon")
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.034), NULO, "esfera", [0.018], "ojo")
	_q(l, "nariz", "cabeza", Vector3(0, 0.17, -0.25), Vector3(6, 8, 0), "cono", [0.05, 0.006, 0.34, 9], "zanahoria", Vector3(0, 0, -0.15), Vector3(-90, 0, 0))
	for k in 6:
		_q(l, "diente_%d" % k, "cabeza", Vector3(-0.125 + 0.05 * k, 0.05 + 0.012 * absf(k - 2.5), -0.225 + 0.012 * absf(k - 2.5)), Vector3(0, 0, 14 * k), "caja", [0.035, 0.035, 0.03], "carbon")
	_q(l, "ala", "cabeza", Vector3(0.02, 0.38, 0), Vector3(-6, 0, 8), "cono", [0.31, 0.3, 0.03, 18], "forro")
	_q(l, "copa", "ala", Vector3(0, 0.02, 0), NULO, "cono", [0.19, 0.21, 0.3, 16], "forro", Vector3(0, 0.15, 0))
	_q(l, "cinta", "copa", Vector3(0, 0.05, 0), NULO, "cono", [0.198, 0.202, 0.07, 16], "lana_mostaza")
	_q(l, "brazo_*", "torso", Vector3(0.32, 0.34, 0), Vector3(-14, 0, -62), "cono", [0.035, 0.022, 0.62, 7], "rama", Vector3(0, 0.31, 0))
	for k in 3:
		_q(l, "dedo_*%d" % k, "brazo_*", Vector3(0, 0.58, 0), Vector3(20 * (k - 1), 0, 34 * (k - 1)), "cono", [0.016, 0.004, 0.24, 5], "rama", Vector3(0, 0.11, 0))
	_q(l, "guante_*", "brazo_*", Vector3(0, 0.44, 0), NULO, "cono", [0.07, 0.05, 0.12, 9], "lana_azul")
	_aro(l, "copa", Vector3(0, 0.38, 0), 0.17)


## Trineo de reparto. El reno que lo tiraba quedó en los huesos y los patines le crecieron como astas.
static func _trineo(l: Array) -> void:
	_q(l, "chasis", "raiz", Vector3(0, 0.36, 0), NULO, "caja", [0.72, 0.07, 1.5], "viga")
	_q(l, "patin_*", "chasis", Vector3(0.38, -0.27, 0.05), NULO, "caja", [0.06, 0.07, 1.7], "chapa")
	_q(l, "rulo_*", "patin_*", Vector3(0, 0.17, -0.86), NULO, "toro", [0.14, 0.2], "chapa", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "parante_*%d" % k, "chasis", Vector3(0.36, -0.12, -0.5 + 0.5 * k), Vector3(0, 0, 6), "caja", [0.05, 0.26, 0.07], "viga")
	for k in 5:
		_q(l, "liston_%d" % k, "chasis", Vector3(0, 0.06, -0.6 + 0.3 * k), Vector3(0, 0, 2 - k), "caja", [0.82, 0.04, 0.2], "tabla")
	_q(l, "respaldo", "chasis", Vector3(0, 0.05, 0.72), Vector3(14, 0, 0), "caja", [0.72, 0.6, 0.06], "tabla", Vector3(0, 0.3, 0))
	_q(l, "bulto", "chasis", Vector3(0, 0.3, 0.32), Vector3(0, 12, 0), "esfera", [0.34, 0.56], "arpillera")
	_q(l, "atadura", "bulto", NULO, Vector3(0, 0, 90), "toro", [0.3, 0.345], "soga")
	_q(l, "regalo", "chasis", Vector3(-0.18, 0.2, -0.1), Vector3(0, -20, 0), "caja", [0.28, 0.24, 0.26], "lana_roja")
	_q(l, "mono", "regalo", Vector3(0, 0.13, 0), NULO, "toro", [0.03, 0.07], "lana_mostaza", NULO, Vector3(90, 0, 0))
	_q(l, "cuello", "chasis", Vector3(0, 0.08, -0.66), Vector3(-34, 0, 0), "cono", [0.09, 0.07, 0.5, 9], "hueso", Vector3(0, 0.25, 0))
	for k in 4:
		_q(l, "vertebra_%d" % k, "cuello", Vector3(0, 0.08 + 0.11 * k, 0.06), Vector3(30, 0, 0), "prisma", [0.06, 0.12, 0.05], "hueso")
	_q(l, "cabeza", "cuello", Vector3(0, 0.5, 0), Vector3(30, 0, 0), "esfera", [0.15, 0.27], "hueso", NULO, NULO, Vector3(0.95, 1, 1.15))
	_q(l, "hocico", "cabeza", Vector3(0, -0.03, -0.12), NULO, "cono", [0.1, 0.055, 0.32, 9], "hueso", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.01, -0.31), NULO, "esfera", [0.06], "azul")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.11, -0.06), Vector3(-8, 0, 0), "caja", [0.13, 0.035, 0.32], "hueso", Vector3(0, 0, -0.15))
	_q(l, "ojo_*", "cabeza", Vector3(0.095, 0.03, -0.1), NULO, "esfera", [0.042], "ojo")
	_q(l, "asta_*", "cabeza", Vector3(0.07, 0.11, 0.03), Vector3(16, 0, -34), "cono", [0.035, 0.025, 0.46, 7], "asta", Vector3(0, 0.23, 0))
	_q(l, "rama_*", "asta_*", Vector3(0, 0.45, 0), Vector3(-26, 0, 30), "cono", [0.026, 0.008, 0.44, 7], "asta", Vector3(0, 0.21, 0))
	for k in 3:
		_q(l, "pua_*%d" % k, "asta_*", Vector3(0, 0.14 + 0.14 * k, 0), Vector3(-56, 0, 14), "cono", [0.02, 0.004, 0.22 + 0.04 * k, 6], "asta", Vector3(0, 0.11, 0))
	_q(l, "rienda_*", "cabeza", Vector3(0.1, -0.06, 0), Vector3(66, 6, 0), "cono", [0.013, 0.013, 0.8, 6], "soga", Vector3(0, -0.38, 0.1))
	_aro(l, "cabeza", Vector3(0, 0.3, 0.05), 0.16)


## Un gabán con la capucha puesta y nadie adentro. Camina a la altura de quien lo usaba; los guantes van sueltos.
static func _abrigo(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 1.28, 0), NULO, "cono", [0.3, 0.2, 0.62, 14], "pano_verde", Vector3(0, 0.02, 0), NULO, Vector3(1.15, 1, 0.8))
	_q(l, "falda", "torso", Vector3(0, -0.28, 0), NULO, "cono", [0.48, 0.3, 0.7, 14], "pano_verde", Vector3(0, -0.34, 0), NULO, Vector3(1.1, 1, 0.85))
	_q(l, "hueco", "falda", Vector3(0, -0.68, 0), NULO, "cono", [0.44, 0.44, 0.03, 14], "forro", NULO, NULO, Vector3(1.1, 1, 0.85))
	_q(l, "vuelo_*", "falda", Vector3(0.16, -0.05, -0.27), Vector3(8, 14, 5), "caja", [0.3, 0.66, 0.025], "pano_verde", Vector3(0, -0.33, 0))
	_q(l, "ribete_*", "vuelo_*", Vector3(0, -0.66, 0), NULO, "caja", [0.31, 0.07, 0.045], "lana_cruda")
	for k in 4:
		_q(l, "alamar_%d" % k, "torso", Vector3(0, -0.2 + 0.14 * k, -0.225 + 0.012 * k), Vector3(0, 0, 90), "capsula", [0.018, 0.11], "asta")
	_q(l, "bolsillo_*", "falda", Vector3(0.2, -0.24, -0.34), Vector3(10, 16, 0), "caja", [0.16, 0.15, 0.03], "pano_gris")
	_q(l, "capucha", "torso", Vector3(0, 0.32, 0.02), Vector3(8, 0, 0), "esfera", [0.23, 0.46], "pano_verde", Vector3(0, 0.17, 0))
	_q(l, "pico", "capucha", Vector3(0, 0.34, 0.1), Vector3(52, 0, 0), "cono", [0.13, 0.01, 0.34, 10], "pano_verde", Vector3(0, 0.12, 0))
	_q(l, "sombra", "capucha", Vector3(0, 0.16, -0.12), NULO, "esfera", [0.16, 0.32], "forro", NULO, NULO, Vector3(1, 1, 0.75))
	_q(l, "piel", "capucha", Vector3(0, 0.16, -0.15), Vector3(-6, 0, 0), "toro", [0.15, 0.24], "lana_cruda", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "sombra", Vector3(0.055, 0.02, -0.115), NULO, "esfera", [0.024], "ojo")
	_q(l, "bufanda", "torso", Vector3(0, 0.29, -0.01), NULO, "toro", [0.13, 0.24], "lana_mostaza")
	_q(l, "cola_bufanda", "bufanda", Vector3(-0.1, 0, 0.18), Vector3(-52, 0, 0), "caja", [0.15, 0.6, 0.03], "lana_mostaza", Vector3(0, -0.3, 0))
	_q(l, "manga_*", "torso", Vector3(0.27, 0.22, 0), Vector3(16, 0, 14), "cono", [0.12, 0.09, 0.44, 11], "pano_verde", Vector3(0, -0.2, 0))
	_q(l, "puno_*", "manga_*", Vector3(0, -0.42, 0), Vector3(38, 0, 0), "cono", [0.13, 0.1, 0.3, 11], "pano_verde", Vector3(0, -0.12, 0))
	_q(l, "vuelta_*", "puno_*", Vector3(0, -0.28, 0), NULO, "toro", [0.08, 0.145], "lana_cruda")
	_q(l, "guante_*", "puno_*", Vector3(0, -0.46, 0), NULO, "esfera", [0.09, 0.22], "lana_roja", NULO, NULO, Vector3(1, 1, 0.6))
	_q(l, "pulgar_*", "guante_*", Vector3(-0.08, 0.02, 0), Vector3(0, 0, 40), "capsula", [0.032, 0.12], "lana_roja")
	_q(l, "bota_*", "raiz", Vector3(0.15, 0.02, 0), NULO, "cono", [0.1, 0.11, 0.3, 11], "cuero", Vector3(0, 0.17, 0.03))
	_q(l, "puntera_*", "bota_*", Vector3(0, 0.07, -0.08), NULO, "capsula", [0.08, 0.28], "cuero", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "copo_%d" % k, "falda", Vector3(sin(k * 2.4) * 0.22, -0.8 - 0.07 * k, cos(k * 2.4) * 0.2), NULO, "esfera", [0.025], "nieve")
	_aro(l, "capucha", Vector3(0, 0.56, 0), 0.18)


## Cabra del filo: lleva un pedazo de cornisa en el lomo y unos cuernos de hielo que dan la vuelta entera.
static func _cabra(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.84, 0), NULO, "capsula", [0.25, 0.98], "pelo_cabra", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.03, -0.3), NULO, "esfera", [0.27, 0.56], "pelo_cabra")
	_q(l, "faldon", "cuerpo", Vector3(0, -0.2, 0), NULO, "caja", [0.36, 0.18, 0.7], "lana_cruda")
	_q(l, "cornisa", "cuerpo", Vector3(0, 0.25, 0.08), Vector3(-5, 0, 0), "caja", [0.66, 0.12, 0.84], "pizarra")
	_q(l, "manto", "cornisa", Vector3(0, 0.12, 0), NULO, "esfera", [0.42, 0.3], "nieve", NULO, NULO, Vector3(0.95, 1, 1.15))
	for k in 5:
		_q(l, "chupon_*%d" % k, "cornisa", Vector3(0.32, -0.05, -0.34 + 0.17 * k), NULO, "cono", [0.002, 0.03, 0.16 + 0.05 * (k % 3), 6], "hielo", Vector3(0, -0.09, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.1, -0.42), Vector3(-38, 0, 0), "cono", [0.17, 0.11, 0.42, 12], "pelo_cabra", Vector3(0, 0.18, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.4, 0), Vector3(22, 0, 0), "esfera", [0.13, 0.25], "pelo_cabra", NULO, NULO, Vector3(0.9, 1, 1.15))
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.09), Vector3(-10, 0, 0), "cono", [0.1, 0.055, 0.24, 10], "lana_cruda", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "barba", "hocico", Vector3(0, -0.05, -0.12), Vector3(-12, 0, 0), "cono", [0.004, 0.05, 0.3, 7], "hielo", Vector3(0, -0.14, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.095, 0.03, -0.07), NULO, "esfera", [0.03], "ojo_tibio")
	_q(l, "oreja_*", "cabeza", Vector3(0.11, 0.05, 0.04), Vector3(0, 0, -72), "prisma", [0.07, 0.2, 0.03], "pelo_cabra", Vector3(0, 0.1, 0))
	for k in 5:
		_q(l, "cuerno_*%d" % k, "cabeza" if k == 0 else "cuerno_*%d" % (k - 1), Vector3(0.05, 0.1, 0) if k == 0 else Vector3(0, 0.2, 0), Vector3(28, 0, -14) if k == 0 else Vector3(46, 0, -4), "cono", [0.055 - 0.009 * k, 0.046 - 0.009 * k, 0.22, 8], "hielo_hondo" if k % 2 == 0 else "hielo", Vector3(0, 0.1, 0))
	_q(l, "cola", "cuerpo", Vector3(0, 0.12, 0.48), Vector3(-40, 0, 0), "cono", [0.05, 0.01, 0.18, 7], "lana_cruda", Vector3(0, 0.08, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.15, -0.14, -0.32 + 0.64 * k), Vector3(-6 + 16 * k, 0, 0), 0.36, 0.085, 0.05, "pelo_cabra")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.36, 0), Vector3(8 - 24 * k, 0, 0), 0.3, 0.045, 0.035, "pelo_cabra")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.31, -0.01), NULO, "cono", [0.055, 0.04, 0.08, 8], "cuerno")
	_aro(l, "cabeza", Vector3(0, 0.36, 0), 0.14)


## Búho del filo: dos platos enormes por cara, porque acá arriba se caza mirando y no escuchando.
static func _buho(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.42, 0), Vector3(-14, 0, 0), "esfera", [0.32, 0.84], "pluma_nival")
	for k in 9:
		_q(l, "barra_%d" % k, "cuerpo", Vector3(-0.16 + 0.16 * (k % 3), 0.12 - 0.13 * floori(k / 3.0), -0.27 + 0.02 * floori(k / 3.0)), Vector3(12, 0, 0), "prisma", [0.13, 0.09, 0.03], "pluma_barrada", NULO, Vector3(180, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.4, -0.04), Vector3(14, 0, 0), "esfera", [0.29, 0.5], "pluma_nival", Vector3(0, 0.08, 0))
	_q(l, "plato_*", "cabeza", Vector3(0.125, 0.1, -0.21), Vector3(0, -16, 0), "cono", [0.165, 0.14, 0.06, 20], "pluma_barrada", NULO, Vector3(-90, 0, 0))
	_q(l, "aro_*", "plato_*", Vector3(0, 0, -0.03), NULO, "toro", [0.1, 0.15], "pluma_nival", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "plato_*", Vector3(0, 0, -0.04), NULO, "esfera", [0.085], "ojo_tibio")
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.06), NULO, "esfera", [0.04], "forro")
	_q(l, "ceja_*", "cabeza", Vector3(0.05, 0.22, -0.23), Vector3(-20, 0, -58), "prisma", [0.08, 0.36, 0.05], "pluma_nival", Vector3(0, 0.17, 0))
	_q(l, "pico", "cabeza", Vector3(0, 0.05, -0.29), Vector3(-30, 0, 0), "cono", [0.004, 0.045, 0.15, 7], "cuerno", Vector3(0, -0.06, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.26, 0.2, 0.02), Vector3(0, 0, -6), "caja", [0.6, 0.07, 0.5], "pluma_nival", Vector3(0.3, 0, 0.05))
	_q(l, "punta_*", "ala_*", Vector3(0.6, 0, 0), Vector3(0, 6, 10), "caja", [0.5, 0.05, 0.4], "pluma_nival", Vector3(0.24, 0, 0.05))
	for k in 5:
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0.08 + 0.1 * k, -0.01, 0.16), Vector3(0, 6 + 12 * k, 0), "caja", [0.1, 0.02, 0.44], "pluma_barrada" if k % 2 == 0 else "pluma_nival", Vector3(0, 0, 0.2))
		_q(l, "timon_%d" % k, "cuerpo", Vector3(-0.14 + 0.07 * k, -0.34, 0.1), Vector3(-34, 0, 10 - 5 * k), "caja", [0.09, 0.42, 0.025], "pluma_barrada" if k % 2 == 0 else "pluma_nival", Vector3(0, -0.18, 0))
	_tramo(l, "pata_*", "cuerpo", Vector3(0.12, -0.34, -0.04), Vector3(10, 0, 0), 0.24, 0.09, 0.06, "pluma_nival")
	for k in 3:
		_q(l, "garra_*%d" % k, "pata_*", Vector3(0, -0.24, 0), Vector3(-122, -30 + 30 * k, 0), "cono", [0.026, 0.003, 0.17, 6], "cuerno", Vector3(0, 0.07, 0))
	_aro(l, "cabeza", Vector3(0, 0.44, 0), 0.18)


## Yak de carga que siguió subiendo solo. El cencerro va tapado con lana, pero igual se lo oye venir por los pies.
static func _yak(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.12, 0), NULO, "capsula", [0.44, 1.6], "pelo_yak", NULO, Vector3(90, 0, 0))
	_q(l, "joroba", "cuerpo", Vector3(0, 0.3, -0.34), NULO, "esfera", [0.4, 0.66], "pelo_yak", NULO, NULO, Vector3(0.95, 1, 1.2))
	_q(l, "nevado", "joroba", Vector3(0, 0.2, 0.1), NULO, "esfera", [0.34, 0.3], "nieve", NULO, NULO, Vector3(1, 1, 1.4))
	for k in 7:
		_q(l, "fleco_*%d" % k, "cuerpo", Vector3(0.38, -0.12, -0.66 + 0.22 * k), Vector3(0, 0, 4), "prisma", [0.06, 0.62 + 0.08 * (k % 2), 0.24], "pelo_yak", Vector3(0, -0.24, 0), Vector3(180, 0, 0))
	_q(l, "albarda", "cuerpo", Vector3(0, 0.42, 0.3), NULO, "caja", [0.78, 0.07, 0.56], "lana_roja")
	_q(l, "alforja_*", "albarda", Vector3(0.45, -0.2, 0), Vector3(0, 0, 6), "caja", [0.2, 0.42, 0.44], "arpillera")
	_q(l, "hebilla_*", "alforja_*", Vector3(0.105, 0.04, 0), NULO, "caja", [0.02, 0.1, 0.1], "bronce")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.02, -0.74), Vector3(-104, 0, 0), "cono", [0.32, 0.22, 0.4, 12], "pelo_yak", Vector3(0, 0.14, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.36, 0), Vector3(80, 0, 0), "esfera", [0.24, 0.46], "pelo_yak", NULO, NULO, Vector3(0.95, 1, 1.1))
	_q(l, "hocico", "cabeza", Vector3(0, -0.12, -0.17), NULO, "cono", [0.17, 0.13, 0.26, 12], "pelo_cabra", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "ollar_*", "hocico", Vector3(0.05, 0.02, -0.21), NULO, "esfera", [0.026], "forro")
	_q(l, "flequillo", "cabeza", Vector3(0, 0.12, -0.22), Vector3(14, 0, 0), "prisma", [0.36, 0.34, 0.05], "pelo_yak", Vector3(0, -0.1, 0), Vector3(180, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.17, 0, -0.18), NULO, "esfera", [0.034], "ojo")
	_q(l, "cuerno_*", "cabeza", Vector3(0.17, 0.12, 0), Vector3(0, 0, -78), "cono", [0.075, 0.055, 0.36, 10], "cuerno", Vector3(0, 0.17, 0))
	_q(l, "punta_*", "cuerno_*", Vector3(0, 0.35, 0), Vector3(-18, 0, 74), "cono", [0.055, 0.005, 0.44, 10], "cuerno", Vector3(0, 0.2, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.12, 0), NULO, "toro", [0.27, 0.34], "cuero")
	_q(l, "cencerro", "cuello", Vector3(0, 0.12, -0.32), Vector3(104, 0, 0), "cono", [0.16, 0.1, 0.32, 10], "bronce", Vector3(0, -0.2, 0))
	_q(l, "tapon", "cencerro", Vector3(0, -0.36, 0), NULO, "esfera", [0.15, 0.2], "lana_cruda")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.25, -0.26, -0.52 + 1.04 * k), NULO, 0.46, 0.17, 0.12, "pelo_yak")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.46, 0), NULO, 0.32, 0.11, 0.09, "pelo_yak")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.34, -0.02), NULO, "cono", [0.13, 0.1, 0.12, 10], "cuerno")
	_q(l, "cola", "cuerpo", Vector3(0, 0.2, 0.78), Vector3(14, 0, 0), "cono", [0.13, 0.04, 0.7, 8], "pelo_yak", Vector3(0, -0.33, 0.04))
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.2)


## Liebre del cerro, con las orejas taponadas de lana para no oír el alud. Le cuelgan hasta el piso y se las pisa.
static func _liebre(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.38, 0.06), Vector3(24, 0, 0), "esfera", [0.2, 0.5], "pelo_blanco", NULO, Vector3(90, 0, 0))
	_q(l, "anca_*", "cuerpo", Vector3(0.14, -0.04, 0.14), NULO, "esfera", [0.14, 0.32], "pelo_blanco", NULO, NULO, Vector3(0.7, 1, 1.2))
	_q(l, "rabo", "cuerpo", Vector3(0, 0.06, 0.27), NULO, "esfera", [0.085], "lana_cruda")
	_q(l, "pechera", "cuerpo", Vector3(0, -0.02, -0.18), NULO, "esfera", [0.15, 0.3], "lana_cruda")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.16, -0.26), Vector3(-24, 0, 0), "esfera", [0.13, 0.25], "pelo_blanco", NULO, NULO, Vector3(0.95, 1, 1.15))
	_q(l, "hocico", "cabeza", Vector3(0, -0.035, -0.12), NULO, "esfera", [0.065, 0.1], "lana_cruda")
	_q(l, "nariz", "hocico", Vector3(0, 0.025, -0.055), NULO, "esfera", [0.02], "encia")
	_q(l, "paleta_*", "hocico", Vector3(0.013, -0.05, -0.04), NULO, "caja", [0.022, 0.07, 0.012], "colmillo")
	_q(l, "bigote_*", "hocico", Vector3(0.05, 0, -0.03), Vector3(0, -20, -84), "cono", [0.004, 0.001, 0.18, 4], "pelo_blanco", Vector3(0, 0.09, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.095, 0.035, -0.06), NULO, "esfera", [0.035], "azul")
	for k in 4:
		_q(l, "oreja_*%d" % k, "cabeza" if k == 0 else "oreja_*%d" % (k - 1), Vector3(0.06, 0.1, 0.02) if k == 0 else Vector3(0, 0.17, 0), [Vector3(20, 0, -24), Vector3(34, 0, -20), Vector3(50, 0, -8), Vector3(40, 0, 0)][k], "caja", [0.085 - 0.008 * k, 0.19, 0.03], "pelo_blanco" if k < 3 else "pelo_pardo", Vector3(0, 0.085, 0))
	_q(l, "tapon_*", "cabeza", Vector3(0.085, 0.12, 0), NULO, "esfera", [0.06], "lana_roja")
	_q(l, "vincha", "cabeza", Vector3(0, 0.06, 0.01), Vector3(10, 0, 0), "toro", [0.115, 0.15], "lana_azul")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.07, -0.08, -0.2), Vector3(-30, 0, 0), 0.26, 0.05, 0.032, "pelo_blanco")
	_q(l, "mano_*", "pata_*0", Vector3(0, -0.26, -0.02), NULO, "esfera", [0.042, 0.06], "lana_cruda", NULO, NULO, Vector3(1, 1, 1.4))
	_tramo(l, "pata_*1", "cuerpo", Vector3(0.16, -0.12, 0.14), Vector3(-64, 0, 0), 0.24, 0.08, 0.05, "pelo_blanco")
	_q(l, "pie_*", "pata_*1", Vector3(0, -0.22, 0), Vector3(46, 0, 0), "caja", [0.09, 0.05, 0.36], "lana_cruda", Vector3(0, -0.02, -0.12))
	for k in 3:
		_q(l, "una_*%d" % k, "pie_*", Vector3(-0.03 + 0.03 * k, -0.02, -0.3), NULO, "cono", [0.012, 0.002, 0.07, 5], "cuerno", Vector3(0, 0, -0.03), Vector3(-90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.26, 0), 0.1)


## Erizo que durmió un invierno bajo un alero: las púas son los carámbanos que le gotearon encima.
static func _erizo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.32, 0), NULO, "esfera", [0.34, 0.5], "escarcha", NULO, NULO, Vector3(1, 1, 1.25))
	_q(l, "panza", "cuerpo", Vector3(0, -0.09, -0.03), NULO, "esfera", [0.29, 0.34], "pelo_pardo", NULO, NULO, Vector3(1, 1, 1.2))
	for r in 4:
		var n: int = [9, 8, 6, 3][r]
		for k in n:
			var ang := deg_to_rad(-120.0 + 240.0 * (k + 0.5) / n)
			var alza: float = [10.0, 34.0, 58.0, 80.0][r]
			var fuera := Vector3(sin(ang), 0, cos(ang))
			_q(l, "pua_%d_%d" % [r, k], "cuerpo", Vector3(fuera.x * 0.3 * cos(deg_to_rad(alza)), 0.21 * sin(deg_to_rad(alza)), fuera.z * 0.38 * cos(deg_to_rad(alza))),
				Vector3(90.0 - alza, rad_to_deg(ang), 0), "cono", [0.05, 0.002, 0.3 + 0.07 * ((k + r) % 3), 6], "hielo" if (k + r) % 3 != 0 else "hielo_hondo", Vector3(0, 0.15, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.04, -0.36), NULO, "esfera", [0.15, 0.26], "pelo_pardo")
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.09), Vector3(6, 0, 0), "cono", [0.085, 0.022, 0.2, 9], "pelo_pardo", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0, -0.19), NULO, "esfera", [0.032], "forro")
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.045, -0.11), NULO, "esfera", [0.028], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.1, -0.01), Vector3(0, 0, -20), "esfera", [0.05], "pelo_pardo", NULO, NULO, Vector3(1, 1, 0.5))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.19, -0.14, -0.2 + 0.4 * k), Vector3(0, 0, 12), 0.15, 0.055, 0.04, "pelo_pardo")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.15, -0.03), NULO, "caja", [0.09, 0.04, 0.14], "cuerno")
	_aro(l, "cuerpo", Vector3(0, 0.72, 0), 0.18)


## Oso que hibernó en un altillo. Cuando se levantó se llevó el techo puesto, con chimenea y todo.
static func _oso(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.14, 0), NULO, "capsula", [0.52, 1.7], "pelo_blanco", NULO, Vector3(90, 0, 0))
	_q(l, "hombros", "cuerpo", Vector3(0, 0.08, -0.4), NULO, "esfera", [0.56, 1.04], "pelo_blanco")
	_q(l, "techo", "cuerpo", Vector3(0, 0.48, 0.18), Vector3(4, 0, 3), "prisma", [1.6, 0.66, 1.5], "tabla_gris", Vector3(0, 0.3, 0))
	_q(l, "faldon_*", "techo", Vector3(0.44, 0.34, 0), Vector3(0, 0, -39), "caja", [1.14, 0.07, 1.66], "teja")
	_q(l, "nieve_*", "faldon_*", Vector3(-0.1, 0.08, 0.05), NULO, "caja", [0.8, 0.1, 1.5], "nieve")
	_q(l, "cumbrera", "techo", Vector3(0, 0.68, 0), NULO, "caja", [0.14, 0.1, 1.72], "viga")
	_q(l, "ventanita", "techo", Vector3(0, 0.2, -0.76), NULO, "cono", [0.14, 0.14, 0.05, 14], "azul", NULO, Vector3(90, 0, 0))
	_q(l, "cruz", "ventanita", Vector3(0, 0, -0.03), NULO, "caja", [0.3, 0.035, 0.03], "viga")
	_q(l, "chimenea", "techo", Vector3(0.36, 0.34, 0.36), NULO, "caja", [0.26, 0.62, 0.26], "pizarra", Vector3(0, 0.24, 0))
	_q(l, "sombrerete", "chimenea", Vector3(0, 0.58, 0), NULO, "caja", [0.36, 0.06, 0.36], "pizarra")
	for k in 6:
		_q(l, "chupon_*%d" % k, "techo", Vector3(0.84, -0.02, -0.66 + 0.26 * k), NULO, "cono", [0.002, 0.034, 0.2 + 0.06 * (k % 3), 6], "hielo", Vector3(0, -0.12, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.86), Vector3(-76, 0, 0), "cono", [0.36, 0.25, 0.36, 12], "pelo_blanco", Vector3(0, 0.14, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.36, 0), Vector3(70, 0, 0), "esfera", [0.27, 0.5], "pelo_blanco", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.2), NULO, "cono", [0.15, 0.1, 0.26, 11], "pelo_blanco", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.05, -0.23), NULO, "esfera", [0.055, 0.08], "forro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.15, -0.14), NULO, "caja", [0.18, 0.06, 0.28], "pelo_blanco", Vector3(0, 0, -0.12))
	_q(l, "colmillo_*", "hocico", Vector3(0.06, -0.09, -0.18), NULO, "cono", [0.002, 0.022, 0.12, 6], "colmillo", Vector3(0, -0.04, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.12, 0.06, -0.21), NULO, "esfera", [0.034], "ojo_tibio")
	_q(l, "oreja_*", "cabeza", Vector3(0.18, 0.2, 0.03), NULO, "esfera", [0.085], "pelo_blanco", NULO, NULO, Vector3(1, 1, 0.55))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.34, -0.2, -0.54 + 1.1 * k), NULO, 0.5, 0.23, 0.18, "pelo_blanco")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.48, 0), NULO, 0.36, 0.18, 0.16, "pelo_blanco")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.38, -0.07), NULO, "caja", [0.3, 0.14, 0.4], "pelo_blanco")
		for j in 3:
			_q(l, "una_*%d%d" % [k, j], "pie_*%d" % k, Vector3(-0.09 + 0.09 * j, -0.03, -0.2), NULO, "cono", [0.026, 0.003, 0.14, 6], "cuerno", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.4, 0), 0.22)


## La soga de una cordada que no bajó. Se para sola como una culebra y tiene un nudo donde iría la cabeza.
static func _soga(l: Array) -> void:
	for k in 4:
		_q(l, "vuelta_%d" % k, "raiz" if k == 0 else "vuelta_%d" % (k - 1), Vector3(0, 0.07, 0) if k == 0 else Vector3(0.02 * (1 - k), 0.11, 0.015 * k), Vector3(0, 40 * k, 3 - 2 * k), "toro", [0.27 - 0.03 * k, 0.4 - 0.035 * k], "soga")
	for k in 6:
		_q(l, "cuello_%d" % k, "vuelta_3" if k == 0 else "cuello_%d" % (k - 1), Vector3(0, 0.04, 0.16) if k == 0 else Vector3(0, 0.2, 0), Vector3([26, 6, -18, -18, 4, -26][k], 0, 0), "capsula", [0.075 - 0.003 * k, 0.32], "soga", Vector3(0, 0.1, 0))
	for k in 3:
		_q(l, "atado_%d" % k, "cuello_%d" % (2 * k), Vector3(0, 0.12, 0), Vector3(10, 0, 0), "toro", [0.055, 0.105], "lana_roja")
	_q(l, "nudo", "cuello_5", Vector3(0, 0.22, 0), Vector3(20, 0, 0), "esfera", [0.12, 0.22], "soga")
	_q(l, "lazada_*", "nudo", Vector3(0.09, 0.03, 0.04), Vector3(20, 0, -36), "toro", [0.055, 0.12], "soga", NULO, Vector3(90, 0, 0))
	_q(l, "cruce", "nudo", Vector3(0, 0, -0.02), Vector3(0, 0, 40), "toro", [0.08, 0.145], "soga", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "nudo", Vector3(0.055, 0.045, -0.115), NULO, "esfera", [0.028], "ojo")
	_q(l, "mosqueton", "nudo", Vector3(0, -0.05, -0.11), Vector3(-30, 0, 0), "toro", [0.07, 0.1], "chapa", Vector3(0, 0, -0.08), Vector3(0, 0, 90), Vector3(1, 1, 1.4))
	_q(l, "gatillo", "mosqueton", Vector3(0, -0.05, -0.16), Vector3(20, 0, 0), "cono", [0.02, 0.004, 0.18, 6], "chapa", Vector3(0, -0.05, 0), Vector3(180, 0, 0))
	for k in 4:
		_q(l, "clavija_%d" % k, "cuello_%d" % (k + 1), Vector3(0.07 * (1 if k % 2 == 0 else -1), 0.05, 0), Vector3(0, 0, 40 * (1 if k % 2 == 0 else -1)), "cono", [0.004, 0.024, 0.24, 6], "hierro", Vector3(0, -0.14, 0))
		_q(l, "ojal_%d" % k, "clavija_%d" % k, Vector3(0, -0.01, 0), NULO, "toro", [0.022, 0.042], "hierro", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "cabo_%d" % k, "vuelta_0" if k == 0 else "cabo_%d" % (k - 1), Vector3(0, -0.01, 0.36) if k == 0 else Vector3(0, 0, 0.22), Vector3(-4, [30, -44, 38][k], 0), "capsula", [0.06, 0.32], "soga", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "hebras", "cabo_2", Vector3(0, 0, 0.28), NULO, "cono", [0.1, 0.05, 0.14, 8], "arpillera", Vector3(0, 0, 0.04), Vector3(-90, 0, 0))
	_aro(l, "nudo", Vector3(0, 0.22, 0), 0.13)


## Esquiador que cruzaba el paso cuando se vino todo. Quedó en la posición en que lo agarró, y así sigue bajando.
static func _esquiador(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.86, 0.06), Vector3(-14, 0, 0), "caja", [0.38, 0.22, 0.26], "pano_gris")
	_tramo(l, "muslo_*", "cadera", Vector3(0.12, -0.08, 0), Vector3(44, 0, 0), 0.42, 0.11, 0.09, "pano_gris")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.42, 0), Vector3(-54, 0, 0), 0.4, 0.09, 0.08, "lana_mostaza")
	_q(l, "bota_*", "pierna_*", Vector3(0, -0.42, -0.04), Vector3(24, 0, 0), "caja", [0.14, 0.13, 0.32], "cuero")
	_q(l, "esqui_*", "bota_*", Vector3(0, -0.085, -0.12), NULO, "caja", [0.12, 0.03, 1.6], "tabla")
	_q(l, "espatula_*", "esqui_*", Vector3(0, 0, -0.78), Vector3(34, 0, 0), "prisma", [0.12, 0.28, 0.03], "tabla", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-16, 0, 0), "cono", [0.18, 0.25, 0.56, 12], "lana_azul", Vector3(0, 0.26, 0), NULO, Vector3(1, 1, 0.72))
	for k in 3:
		_q(l, "guarda_%d" % k, "torso", Vector3(0, 0.16 + 0.14 * k, 0), NULO, "cono", [0.208 + 0.018 * k, 0.212 + 0.018 * k, 0.035, 12], "lana_cruda", NULO, NULO, Vector3(1.03, 1, 0.75))
	_q(l, "mochila", "torso", Vector3(0, 0.3, 0.26), Vector3(-4, 0, 0), "caja", [0.36, 0.44, 0.2], "arpillera")
	_q(l, "rollo", "mochila", Vector3(0, 0.27, 0), NULO, "capsula", [0.08, 0.5], "lana_roja", NULO, Vector3(0, 0, 90))
	_q(l, "costra", "torso", Vector3(0.12, 0.42, 0.02), Vector3(0, 0, -20), "esfera", [0.2, 0.24], "nieve")
	_q(l, "cabeza", "torso", Vector3(0, 0.6, 0), Vector3(24, 0, 0), "esfera", [0.145, 0.32], "congelado", Vector3(0, 0.1, 0))
	_q(l, "antiparra", "cabeza", Vector3(0, 0.13, -0.115), NULO, "caja", [0.25, 0.1, 0.07], "cuero")
	_q(l, "ojo_*", "antiparra", Vector3(0.06, 0, -0.035), NULO, "cono", [0.045, 0.045, 0.02, 12], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "gorro", "cabeza", Vector3(0, 0.19, 0.01), Vector3(6, 0, 0), "cono", [0.16, 0.05, 0.22, 12], "lana_roja", Vector3(0, 0.08, 0))
	_q(l, "pompon", "gorro", Vector3(0, 0.22, 0), NULO, "esfera", [0.065], "lana_cruda")
	for k in 5:
		_q(l, "barba_%d" % k, "cabeza", Vector3(-0.08 + 0.04 * k, 0.02, -0.115 + 0.012 * absi(k - 2)), NULO, "cono", [0.002, 0.022, 0.22 - 0.04 * absi(k - 2), 5], "hielo", Vector3(0, -0.09, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.25, 0.5, 0), Vector3(-34, 0, 14), 0.34, 0.08, 0.065, "lana_azul")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(88, 0, 0), 0.3, 0.065, 0.055, "lana_azul")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "esfera", [0.07], "cuero")
	_q(l, "baston_*", "mano_*", NULO, Vector3(-26, 0, 0), "cono", [0.012, 0.018, 1.25, 7], "rama", Vector3(0, -0.4, 0))
	_q(l, "roseta_*", "baston_*", Vector3(0, -0.9, 0), NULO, "toro", [0.055, 0.075], "cuero")
	_aro(l, "gorro", Vector3(0, 0.38, 0), 0.13)


## Campana de capilla con la boca atada. La sacaron para fundirla y el yugo se la llevó caminando.
static func _campana(l: Array) -> void:
	_q(l, "yugo", "raiz", Vector3(0, 1.72, 0), NULO, "caja", [1.4, 0.2, 0.24], "viga")
	_q(l, "herraje_*", "yugo", Vector3(0.42, 0, 0), NULO, "caja", [0.08, 0.24, 0.28], "hierro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "yugo", Vector3(0.6, -0.04, -0.06 + 0.12 * k), Vector3(18 - 36 * k, 0, 9), 0.9, 0.08, 0.07, "viga")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.88, 0), Vector3(-10 + 20 * k, 0, -5), 0.78, 0.07, 0.055, "viga")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.76, 0), NULO, "cono", [0.11, 0.08, 0.1, 9], "hierro")
	_q(l, "asa", "yugo", Vector3(0, -0.12, 0), NULO, "toro", [0.07, 0.13], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "campana", "yugo", Vector3(0, -0.2, 0), NULO, "cono", [0.36, 0.2, 0.56, 20], "bronce", Vector3(0, -0.28, 0))
	_q(l, "hombro", "campana", Vector3(0, -0.02, 0), NULO, "esfera", [0.2, 0.2], "bronce")
	_q(l, "labio", "campana", Vector3(0, -0.6, 0), NULO, "cono", [0.45, 0.36, 0.14, 20], "bronce", Vector3(0, 0.02, 0))
	_q(l, "faja", "campana", Vector3(0, -0.14, 0), NULO, "toro", [0.21, 0.27], "bronce")
	_q(l, "ojo_*", "campana", Vector3(0.12, -0.2, -0.24), Vector3(-16, 0, 0), "caja", [0.09, 0.05, 0.03], "azul")
	for k in 3:
		_q(l, "bufanda_%d" % k, "campana", Vector3(0, -0.34 - 0.1 * k, 0), Vector3(5 - 5 * k, 0, 4 * (k - 1)), "toro", [0.26 + 0.03 * k, 0.38 + 0.035 * k], "lana_roja" if k != 1 else "lana_cruda")
	_q(l, "nudo", "campana", Vector3(0.08, -0.44, -0.4), NULO, "esfera", [0.09], "lana_roja")
	_q(l, "punta_*", "nudo", Vector3(0.04, -0.03, 0), Vector3(14, 0, 16), "caja", [0.13, 0.44, 0.04], "lana_roja", Vector3(0, -0.22, 0))
	_q(l, "badajo", "campana", Vector3(0, -0.3, 0), NULO, "cono", [0.035, 0.03, 0.56, 8], "hierro", Vector3(0, -0.26, 0))
	_q(l, "mota", "badajo", Vector3(0, -0.56, 0), NULO, "esfera", [0.13], "lana_cruda")
	_q(l, "cuerda", "yugo", Vector3(-0.62, 0, 0.14), Vector3(-8, 0, 0), "cono", [0.02, 0.02, 1.1, 6], "soga", Vector3(0, -0.52, 0))
	_q(l, "escarcha_a", "yugo", Vector3(0.16, 0.12, 0), NULO, "esfera", [0.3, 0.14], "nieve", NULO, NULO, Vector3(1.3, 1, 0.5))
	_aro(l, "yugo", Vector3(0, 0.3, 0), 0.2)


## Marmota de guardia: gorra, silbato y dos banderines. Avisa con las banderas; si nadie le hace caso, silba.
static func _marmota(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 0.42, 0.02), NULO, "esfera", [0.24, 0.66], "pelo_pardo")
	_q(l, "panza", "torso", Vector3(0, -0.04, -0.08), NULO, "esfera", [0.19, 0.5], "lana_cruda")
	_q(l, "chaleco", "torso", Vector3(0, 0.06, 0), NULO, "cono", [0.25, 0.2, 0.26, 14], "lana_azul")
	_q(l, "boton_*", "chaleco", Vector3(0.05, 0.02, -0.23), NULO, "esfera", [0.018], "bronce")
	_q(l, "cabeza", "torso", Vector3(0, 0.36, -0.03), NULO, "esfera", [0.17, 0.3], "pelo_pardo", Vector3(0, 0.05, 0), NULO, Vector3(1, 1, 1.1))
	_q(l, "cachete_*", "cabeza", Vector3(0.08, 0, -0.12), NULO, "esfera", [0.08], "lana_cruda")
	_q(l, "nariz", "cabeza", Vector3(0, 0.05, -0.2), NULO, "esfera", [0.034], "forro")
	_q(l, "paletas", "cabeza", Vector3(0, -0.055, -0.175), NULO, "caja", [0.06, 0.09, 0.015], "colmillo")
	_q(l, "ojo_*", "cabeza", Vector3(0.085, 0.1, -0.145), NULO, "esfera", [0.026], "ojo_tibio")
	_q(l, "oreja_*", "cabeza", Vector3(0.14, 0.14, 0.02), NULO, "esfera", [0.045], "pelo_pardo", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "gorra", "cabeza", Vector3(0, 0.18, 0), Vector3(-6, 0, 0), "cono", [0.14, 0.16, 0.1, 16], "pano_gris", Vector3(0, 0.03, 0))
	_q(l, "visera", "gorra", Vector3(0, -0.01, -0.14), Vector3(-10, 0, 0), "caja", [0.2, 0.015, 0.12], "forro")
	_q(l, "chapita", "gorra", Vector3(0, 0.04, -0.15), NULO, "esfera", [0.03], "bronce")
	_q(l, "silbato", "cabeza", Vector3(0.03, -0.02, -0.2), Vector3(0, -14, 0), "capsula", [0.026, 0.12], "chapa", Vector3(0, 0, -0.04), Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.18, 0.18, -0.03), Vector3(20, 0, 34), 0.24, 0.055, 0.045, "pelo_pardo")
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.25, 0), NULO, "esfera", [0.055], "pelo_pardo")
	_q(l, "palo_*", "mano_*", NULO, Vector3(-50, 0, 0), "cono", [0.011, 0.011, 0.62, 6], "rama", Vector3(0, 0.22, 0))
	_q(l, "bandera_i", "palo_i", Vector3(0, 0.4, 0), NULO, "caja", [0.02, 0.2, 0.28], "lana_roja", Vector3(0, 0, 0.14))
	_q(l, "bandera_d", "palo_d", Vector3(0, 0.4, 0), NULO, "caja", [0.02, 0.2, 0.28], "lana_mostaza", Vector3(0, 0, 0.14))
	_tramo(l, "muslo_*", "torso", Vector3(0.12, -0.24, 0), NULO, 0.12, 0.1, 0.07, "pelo_pardo")
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.13, -0.04), NULO, "caja", [0.1, 0.05, 0.24], "cuerno")
	_q(l, "cola", "torso", Vector3(0, -0.24, 0.18), Vector3(-14, 0, 0), "capsula", [0.075, 0.42], "pelo_pardo", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_aro(l, "gorra", Vector3(0, 0.18, 0), 0.11)


## Lombriz de glaciar: sale parada de la nieve y abre la boca en cuatro pétalos. Adentro hay más dientes que garganta.
static func _gusano(l: Array) -> void:
	_q(l, "monton", "raiz", Vector3(0, 0.04, 0), NULO, "cono", [0.8, 0.44, 0.26, 16], "nieve", Vector3(0, 0.1, 0))
	for k in 6:
		_q(l, "terron_%d" % k, "monton", Vector3(sin(k * 1.05) * 0.66, 0.08, cos(k * 1.05) * 0.66), Vector3(20 * k, 33 * k, 12), "caja", [0.2, 0.15, 0.17], "nieve_vieja")
	for k in 6:
		_q(l, "seg_%d" % k, "raiz" if k == 0 else "seg_%d" % (k - 1), Vector3(0, 0.1, 0.1) if k == 0 else Vector3(0, 0.32, 0), Vector3([8, 10, 4, -14, -26, -30][k], 0, 0), "esfera", [0.34 - 0.022 * k, 0.5], "pellejo", Vector3(0, 0.16, 0))
		_q(l, "anillo_%d" % k, "seg_%d" % k, Vector3(0, 0.3, 0), NULO, "toro", [0.23 - 0.02 * k, 0.33 - 0.022 * k], "escarcha")
	for k in 5:
		_q(l, "espina_%d" % k, "seg_%d" % k, Vector3(0, 0.2, 0.28 - 0.02 * k), Vector3(56, 0, 0), "cono", [0.055, 0.003, 0.3, 6], "hielo_hondo", Vector3(0, 0.14, 0))
	_q(l, "boca", "seg_5", Vector3(0, 0.34, 0), Vector3(-10, 0, 0), "cono", [0.19, 0.24, 0.16, 14], "pellejo", Vector3(0, 0.05, 0))
	_q(l, "garganta", "boca", Vector3(0, 0.12, 0), NULO, "cono", [0.19, 0.2, 0.04, 14], "encia")
	_q(l, "luz", "garganta", Vector3(0, 0.02, 0), NULO, "esfera", [0.09, 0.06], "azul")
	for k in 4:
		_q(l, "giro_%d" % k, "boca", Vector3(0, 0.12, 0), Vector3(0, 45 + 90 * k, 0))
		_q(l, "petalo_%d" % k, "giro_%d" % k, Vector3(0, 0, -0.21), Vector3(-34, 0, 0), "prisma", [0.3, 0.42, 0.07], "pellejo", Vector3(0, 0.2, 0))
		_q(l, "paladar_%d" % k, "petalo_%d" % k, Vector3(0, 0.17, 0.04), NULO, "prisma", [0.22, 0.32, 0.03], "encia")
		for j in 3:
			_q(l, "diente_%d_%d" % [k, j], "petalo_%d" % k, Vector3(-0.07 + 0.07 * j, 0.1 + 0.14 * (1 if j == 1 else 0), 0.06), Vector3(80, 0, 0), "cono", [0.02, 0.002, 0.13, 5], "hielo", Vector3(0, 0.05, 0))
	_aro(l, "boca", Vector3(0, 0.62, 0), 0.2)


## Salamandra de hierro que se apagó con la familia adentro. No le quedó fuego, así que sale a buscar calor.
static func _estufa(l: Array) -> void:
	_q(l, "panza", "raiz", Vector3(0, 0.92, 0), NULO, "esfera", [0.4, 0.8], "hierro")
	_q(l, "base", "panza", Vector3(0, -0.36, 0), NULO, "cono", [0.34, 0.28, 0.12, 16], "hierro")
	_q(l, "faja_a", "panza", Vector3(0, 0.12, 0), NULO, "toro", [0.35, 0.42], "chapa")
	_q(l, "faja_b", "panza", Vector3(0, -0.18, 0), NULO, "toro", [0.32, 0.39], "chapa")
	_q(l, "cuello", "panza", Vector3(0, 0.34, 0), NULO, "cono", [0.3, 0.26, 0.16, 16], "hierro", Vector3(0, 0.06, 0))
	_q(l, "tapa", "cuello", Vector3(0, 0.15, 0.24), NULO, "cono", [0.32, 0.3, 0.05, 18], "chapa", Vector3(0, 0.02, -0.24))
	_q(l, "perilla", "tapa", Vector3(0, 0.07, -0.24), NULO, "esfera", [0.05], "bronce")
	_q(l, "ojo_*", "cuello", Vector3(0.11, 0.05, -0.27), NULO, "caja", [0.09, 0.045, 0.03], "azul")
	_q(l, "hogar", "panza", Vector3(0, -0.04, -0.33), NULO, "esfera", [0.18, 0.32], "azul", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "puerta", "panza", Vector3(-0.19, -0.04, -0.37), Vector3(0, 28, 0), "caja", [0.38, 0.36, 0.045], "hierro", Vector3(0.19, 0, 0))
	for k in 4:
		_q(l, "reja_%d" % k, "puerta", Vector3(0.06 + 0.085 * k, 0, -0.03), NULO, "caja", [0.03, 0.26, 0.025], "chapa")
	_q(l, "manija", "puerta", Vector3(0.36, 0, -0.04), NULO, "esfera", [0.035], "bronce")
	_q(l, "escarcha_a", "panza", Vector3(0.2, 0.24, 0.1), Vector3(0, 0, -34), "esfera", [0.2, 0.12], "nieve")
	_q(l, "cano_a", "tapa", Vector3(0, 0.04, -0.06), NULO, "cono", [0.085, 0.085, 0.46, 12], "hierro", Vector3(0, 0.23, 0))
	_q(l, "cano_b", "cano_a", Vector3(0, 0.44, 0), Vector3(62, 0, 0), "cono", [0.085, 0.085, 0.4, 12], "hierro", Vector3(0, 0.16, 0))
	_q(l, "aro_cano", "cano_a", Vector3(0, 0.43, 0), Vector3(30, 0, 0), "toro", [0.075, 0.11], "chapa")
	_q(l, "aliento", "cano_b", Vector3(0, 0.38, 0), NULO, "esfera", [0.075], "frio")
	for k in 3:
		_tramo(l, "pata_%d" % k, "base", Vector3(sin(TAU * k / 3.0) * 0.24, -0.02, -cos(TAU * k / 3.0) * 0.24), Vector3(cos(TAU * k / 3.0) * 16.0, 0, sin(TAU * k / 3.0) * 16.0), 0.3, 0.06, 0.045, "hierro")
		_tramo(l, "cana_%d" % k, "pata_%d" % k, Vector3(0, -0.3, 0), Vector3(cos(TAU * k / 3.0) * -22.0, 0, sin(TAU * k / 3.0) * -22.0), 0.24, 0.045, 0.06, "hierro")
	_tramo(l, "brazo_*", "panza", Vector3(0.38, 0.14, 0), Vector3(12, 0, 40), 0.36, 0.045, 0.035, "chapa")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(64, 0, -30), 0.34, 0.035, 0.03, "chapa")
	_q(l, "atizador", "antebrazo_d", Vector3(0, -0.3, 0), NULO, "cono", [0.016, 0.02, 0.6, 7], "hierro", Vector3(0, -0.28, 0))
	_q(l, "gancho", "atizador", Vector3(0, -0.56, 0), Vector3(0, 0, 80), "cono", [0.004, 0.02, 0.16, 6], "hierro", Vector3(0, -0.07, 0))
	_q(l, "palita", "antebrazo_i", Vector3(0, -0.42, 0), NULO, "caja", [0.2, 0.26, 0.03], "chapa", Vector3(0, -0.1, 0))
	_aro(l, "tapa", Vector3(0, 0.24, -0.3), 0.2)


## Farol de camino con la mano que lo llevaba todavía agarrada. La luz es fría y no alumbra nada conocido.
static func _farol(l: Array) -> void:
	_q(l, "vara", "raiz", Vector3(0, 0.5, 0), Vector3(-4, 0, 0), "cono", [0.045, 0.034, 1.5, 9], "rama", Vector3(0, 0.6, 0))
	for k in 5:
		_q(l, "gancho_%d" % k, "vara" if k == 0 else "gancho_%d" % (k - 1), Vector3(0, 1.32, 0) if k == 0 else Vector3(0, 0.15, 0), Vector3(-34, 0, 0), "cono", [0.034, 0.03, 0.18, 8], "rama", Vector3(0, 0.08, 0))
	_q(l, "cadena", "gancho_4", Vector3(0, 0.14, 0), Vector3(174, 0, 0), "cono", [0.012, 0.012, 0.18, 6], "hierro", Vector3(0, -0.08, 0))
	_q(l, "farol", "cadena", Vector3(0, -0.2, 0), NULO, "cono", [0.2, 0.05, 0.13, 6], "hierro", Vector3(0, -0.04, 0))
	_q(l, "vidrio", "farol", Vector3(0, -0.25, 0), NULO, "cono", [0.13, 0.17, 0.3, 6], "vidrio")
	_q(l, "luz", "vidrio", NULO, NULO, "esfera", [0.075, 0.2], "frio")
	_q(l, "piso_farol", "vidrio", Vector3(0, -0.17, 0), NULO, "cono", [0.1, 0.15, 0.05, 6], "hierro")
	for k in 6:
		_q(l, "varilla_%d" % k, "vidrio", Vector3(sin(TAU * k / 6.0) * 0.155, 0, cos(TAU * k / 6.0) * 0.155), NULO, "caja", [0.018, 0.32, 0.018], "hierro")
	_q(l, "ojo_*", "vidrio", Vector3(0.055, 0.03, -0.15), NULO, "esfera", [0.026], "ojo_tibio")
	_q(l, "capa", "vara", Vector3(0, 0.86, 0.02), NULO, "cono", [0.4, 0.07, 0.9, 12], "pano_gris", Vector3(0, -0.42, 0.04))
	for k in 5:
		_q(l, "jiron_%d" % k, "capa", Vector3(0, -0.74, 0.04), Vector3(0, 72 * k, 0), "prisma", [0.3, 0.44, 0.025], "pano_gris", Vector3(0, -0.12, -0.34), Vector3(188, 0, 0))
	_q(l, "cuello_capa", "capa", Vector3(0, -0.02, 0.02), NULO, "toro", [0.05, 0.13], "lana_cruda")
	_q(l, "manga", "vara", Vector3(0.2, 0.7, 0.14), Vector3(-34, 0, 62), "cono", [0.07, 0.1, 0.3, 10], "pano_gris")
	_q(l, "guante", "vara", Vector3(0.03, 0.8, 0), NULO, "esfera", [0.085], "lana_roja")
	for k in 3:
		_q(l, "dedo_%d" % k, "guante", Vector3(-0.04, -0.045 + 0.045 * k, -0.05), Vector3(0, 30, 90), "capsula", [0.022, 0.12], "lana_roja")
		_tramo(l, "pata_%d" % k, "raiz", Vector3(sin(TAU * k / 3.0) * 0.06, 0.52, -cos(TAU * k / 3.0) * 0.06), Vector3(cos(TAU * k / 3.0) * 34.0, 0, sin(TAU * k / 3.0) * 34.0), 0.56, 0.05, 0.012, "hielo_hondo")
	_aro(l, "farol", Vector3(0, 0.08, 0), 0.2)


## Ovillo del tejido que quedó a medio hacer. Camina en cuatro agujas y arrastra la media que nadie terminó.
static func _ovillo(l: Array) -> void:
	_q(l, "bola", "raiz", Vector3(0, 0.82, 0), NULO, "esfera", [0.4], "lana_roja")
	for k in 9:
		_q(l, "hebra_%d" % k, "bola", NULO, Vector3(20 * k, 47 * k, 31 * k), "toro", [0.365, 0.418], ["lana_roja", "lana_mostaza", "lana_roja"][k % 3])
	_q(l, "ojo_*", "bola", Vector3(0.15, 0.1, -0.36), Vector3(0, -20, 0), "cono", [0.09, 0.09, 0.035, 16], "asta", NULO, Vector3(-90, 0, 0))
	for k in 2:
		_q(l, "agujero_*%d" % k, "ojo_*", Vector3(-0.025 + 0.05 * k, 0, -0.02), NULO, "esfera", [0.017], "azul")
	_q(l, "boca", "bola", Vector3(0, -0.1, -0.39), NULO, "caja", [0.2, 0.05, 0.05], "forro")
	for k in 3:
		_q(l, "media_%d" % k, "boca" if k == 0 else "media_%d" % (k - 1), Vector3(0, -0.02, -0.02) if k == 0 else Vector3(0, -0.17, 0), Vector3([20, -8, -30][k], 0, 0), "caja", [0.17 - 0.015 * k, 0.19, 0.045], ["lana_azul", "lana_cruda", "lana_azul"][k], Vector3(0, -0.085, 0))
	_q(l, "punta_media", "media_2", Vector3(0, -0.17, -0.04), NULO, "capsula", [0.06, 0.2], "lana_azul", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "pata_*%d" % k, "bola", Vector3(0.24, -0.02, -0.18 + 0.36 * k), Vector3(28 - 56 * k, 0, 42), "cono", [0.024, 0.024, 0.8, 8], "chapa", Vector3(0, -0.14, 0))
		_q(l, "tope_*%d" % k, "pata_*%d" % k, Vector3(0, 0.27, 0), NULO, "esfera", [0.055], "lana_mostaza")
		_q(l, "aguja_*%d" % k, "pata_*%d" % k, Vector3(0, -0.52, 0), Vector3(-24 + 48 * k, 0, -40), "cono", [0.003, 0.024, 0.52, 8], "chapa", Vector3(0, -0.24, 0))
	_q(l, "agujon_*", "bola", Vector3(0.07, 0.28, 0.06), Vector3(18, 0, -30), "cono", [0.02, 0.02, 0.6, 8], "tabla", Vector3(0, 0.18, 0))
	_q(l, "remate_*", "agujon_*", Vector3(0, 0.49, 0), NULO, "esfera", [0.05], "bronce")
	for k in 4:
		_q(l, "hilo_%d" % k, "bola" if k == 0 else "hilo_%d" % (k - 1), Vector3(0, -0.24, 0.32) if k == 0 else Vector3(0, 0, 0.26), Vector3([50, -30, -14, 0][k], [0, 34, -50, 40][k], 0), "capsula", [0.022, 0.29], "lana_roja", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_aro(l, "bola", Vector3(0, 0.6, 0), 0.22)


## Un copo solo, del tamaño de una puerta. Dicen que fue el primero que se despegó aquella noche.
static func _copo(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 1.4, 0), Vector3(-6, 0, 0), "esfera", [0.15, 0.3], "hielo_hondo", NULO, NULO, Vector3(1, 1, 0.8))
	_q(l, "ojo", "eje", Vector3(0, 0, -0.11), NULO, "esfera", [0.075], "ojo")
	_q(l, "parpado", "eje", Vector3(0, 0, -0.1), NULO, "toro", [0.075, 0.115], "escarcha", NULO, Vector3(90, 0, 0))
	_q(l, "rosa", "eje", NULO, NULO, "cono", [0.24, 0.24, 0.06, 6], "hielo", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "brazo_%d" % k, "rosa", NULO, Vector3(0, 0, 60 * k), "caja", [0.07, 0.68, 0.06], "hielo", Vector3(0, 0.42, 0))
		_q(l, "punta_%d" % k, "brazo_%d" % k, Vector3(0, 0.76, 0), NULO, "prisma", [0.17, 0.24, 0.05], "hielo_hondo", Vector3(0, 0.08, 0))
		_q(l, "rama_a*%d" % k, "brazo_%d" % k, Vector3(0, 0.34, 0), Vector3(0, 0, -58), "caja", [0.045, 0.28, 0.045], "hielo", Vector3(0, 0.14, 0))
		_q(l, "rama_b*%d" % k, "brazo_%d" % k, Vector3(0, 0.56, 0), Vector3(0, 0, -58), "caja", [0.035, 0.18, 0.035], "hielo", Vector3(0, 0.09, 0))
	_q(l, "rosa_atras", "eje", Vector3(0, 0, 0.13), Vector3(0, 0, 30), "toro", [0.27, 0.31], "frio", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "aguja_%d" % k, "rosa_atras", NULO, Vector3(0, 0, 60 * k), "cono", [0.03, 0.002, 0.42, 6], "hielo_hondo", Vector3(0, 0.42, 0))
		_q(l, "polvo_%d" % k, "raiz", Vector3(sin(k * 1.9) * 0.4, 0.3 + 0.12 * k, cos(k * 1.9) * 0.3), NULO, "esfera", [0.022], "corona")
	_aro(l, "eje", Vector3(0, 1.16, 0), 0.2)


## Un montón de nieve con manos. No está claro cuántos son ni si quieren salir o que entres.
static func _ventisquero(l: Array) -> void:
	_q(l, "lomo", "raiz", Vector3(0, 0.12, 0), NULO, "esfera", [0.86, 1.1], "nieve", Vector3(0, 0.12, 0), NULO, Vector3(1, 1, 0.92))
	_q(l, "giba_*", "lomo", Vector3(0.46, 0.1, 0.2), NULO, "esfera", [0.5, 0.7], "nieve")
	_q(l, "cresta", "lomo", Vector3(0.06, 0.58, 0.16), Vector3(-20, 0, 8), "cono", [0.36, 0.03, 0.56, 12], "nieve", Vector3(0, 0.14, 0))
	_q(l, "grieta", "lomo", Vector3(0, 0.3, -0.72), Vector3(-24, 0, 0), "esfera", [0.24, 0.24], "forro", NULO, NULO, Vector3(1.25, 1, 0.4))
	_q(l, "ojo_*", "grieta", Vector3(0.12, 0.02, -0.08), NULO, "esfera", [0.036], "ojo")
	_q(l, "ojito_*", "grieta", Vector3(0.05, -0.05, -0.085), NULO, "esfera", [0.022], "ojo")
	var telas := ["pano_verde", "lana_azul", "pano_gris", "lana_mostaza", "lana_roja", "arpillera"]
	for k in 6:
		var a := deg_to_rad([-38.0, 38.0, -82.0, 82.0, -140.0, 140.0][k])
		var lado := signf(a)
		_q(l, "brazo_%d" % k, "lomo", Vector3(sin(a) * 0.6, 0.34 + 0.05 * (k % 3), -cos(a) * 0.55), Vector3(-34 * cos(a), 0, -46 * lado), "cono", [0.085, 0.065, 0.44, 10], telas[k], Vector3(0, 0.2, 0))
		_q(l, "codo_%d" % k, "brazo_%d" % k, Vector3(0, 0.42, 0), Vector3(-30, 0, 34 * lado), "cono", [0.065, 0.055, 0.34, 10], telas[k], Vector3(0, 0.16, 0))
		_q(l, "mano_%d" % k, "codo_%d" % k, Vector3(0, 0.36, 0), Vector3(-10, 0, 0), "esfera", [0.075, 0.15], "congelado", NULO, NULO, Vector3(1, 1, 0.55))
		for j in 4:
			_q(l, "dedo_%d_%d" % [k, j], "mano_%d" % k, Vector3(-0.05 + 0.034 * j, 0.06, 0), Vector3(-22, 0, 12 - 8 * j), "capsula", [0.016, 0.15], "congelado", Vector3(0, 0.06, 0))
	_q(l, "bota", "lomo", Vector3(0.5, 0.5, 0.36), Vector3(128, 20, 30), "cono", [0.09, 0.1, 0.3, 10], "cuero")
	_q(l, "tablon", "lomo", Vector3(-0.44, 0.46, 0.3), Vector3(24, 10, 32), "caja", [0.16, 0.8, 0.05], "tabla_gris")
	_aro(l, "lomo", Vector3(0, 1.16, 0), 0.24)


## Reloj de cucú que siguió dando la hora abajo de la nieve. Camina con las pesas, y el pájaro ya no canta: pega.
static func _cucu(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 1.02, 0), NULO, "caja", [0.62, 0.72, 0.34], "tabla", Vector3(0, 0.36, 0))
	_q(l, "frente", "caja", Vector3(0, 0.72, 0), NULO, "prisma", [0.62, 0.3, 0.34], "tabla", Vector3(0, 0.15, 0))
	_q(l, "agua_*", "caja", Vector3(0.21, 0.86, 0), Vector3(0, 0, -44), "caja", [0.58, 0.06, 0.5], "viga")
	_q(l, "nieve_*", "agua_*", Vector3(-0.02, 0.05, 0), NULO, "caja", [0.48, 0.06, 0.44], "nieve")
	for k in 4:
		_q(l, "hoja_*%d" % k, "caja", Vector3(0.33, 0.1 + 0.17 * k, -0.17), Vector3(0, 0, -52), "prisma", [0.14, 0.24, 0.04], "pano_verde", Vector3(0, 0.05, 0))
	_q(l, "esfera", "caja", Vector3(0, 0.28, -0.18), NULO, "cono", [0.22, 0.22, 0.04, 24], "hueso", NULO, Vector3(90, 0, 0))
	for k in 12:
		_q(l, "hora_%d" % k, "esfera", Vector3(sin(TAU * k / 12.0) * 0.18, cos(TAU * k / 12.0) * 0.18, -0.025), Vector3(0, 0, -30 * k), "caja", [0.014, 0.05, 0.012], "forro")
	_q(l, "horaria", "esfera", Vector3(0, 0, -0.035), Vector3(0, 0, 40), "caja", [0.028, 0.12, 0.012], "azul", Vector3(0, 0.05, 0))
	_q(l, "minutera", "esfera", Vector3(0, 0, -0.045), Vector3(0, 0, -70), "caja", [0.018, 0.17, 0.012], "azul", Vector3(0, 0.075, 0))
	_q(l, "nicho", "caja", Vector3(0, 0.68, -0.165), NULO, "caja", [0.2, 0.22, 0.03], "forro")
	_q(l, "postigo_*", "nicho", Vector3(0.1, 0, -0.02), NULO, "caja", [0.1, 0.22, 0.02], "lana_roja", Vector3(-0.05, 0, 0))
	_q(l, "resorte", "nicho", Vector3(0, -0.02, 0.1), NULO, "caja", [0.05, 0.05, 0.12], "chapa")
	_q(l, "pajaro", "resorte", Vector3(0, 0.02, -0.04), NULO, "esfera", [0.07, 0.13], "lana_azul", NULO, NULO, Vector3(0.9, 1, 1.1))
	_q(l, "pico", "pajaro", Vector3(0, 0.02, -0.06), NULO, "cono", [0.026, 0.002, 0.1, 6], "zanahoria", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "pajaro", Vector3(0.035, 0.035, -0.05), NULO, "esfera", [0.016], "ojo_tibio")
	_q(l, "pendulo", "caja", Vector3(0, 0.02, 0.02), NULO, "caja", [0.03, 0.5, 0.02], "bronce", Vector3(0, -0.24, 0))
	_q(l, "lenteja", "pendulo", Vector3(0, -0.5, 0), NULO, "cono", [0.11, 0.11, 0.035, 18], "bronce", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "pata_*%d" % k, "caja", Vector3(0.2, 0.02, -0.1 + 0.2 * k), Vector3(10 - 20 * k, 0, 8), "cono", [0.018, 0.018, 0.6, 6], "hierro", Vector3(0, -0.3, 0))
		_q(l, "pesa_*%d" % k, "pata_*%d" % k, Vector3(0, -0.8, 0), NULO, "cono", [0.05, 0.11, 0.42, 9], "rama")
		for j in 3:
			_q(l, "escama_*%d%d" % [k, j], "pesa_*%d" % k, Vector3(0, 0.12 - 0.12 * j, 0), NULO, "cono", [0.115 - 0.02 * j, 0.06, 0.05, 9], "viga")
	_aro(l, "caja", Vector3(0, 1.3, 0), 0.16)


# --- Cómo andan ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"muneco_alud":
			var rueda := func(cuanto: float) -> Array:
				return [["base", Vector3(cuanto, 0, 0), 0.0, 1], ["torso", Vector3(5, 0, cuanto * 0.12), 0.1, 1], ["cabeza", Vector3(0, 9, 5), 0.2, 1], ["punta_bufanda", Vector3(16, 0, 10), 0.0, 2],
					["brazo_i", Vector3(12, 0, 8), 0.0, 1], ["brazo_d", Vector3(12, 0, 8), 0.5, 1], ["torso", "p", Vector3(0, 0.03, 0), 0.0, 2]]
			return {
				"idle": [3.4, [["cabeza", Vector3(0, 16, 4), 0.0, 1], ["torso", Vector3(2, 0, 2), 0.2, 1], ["punta_bufanda", Vector3(6, 0, 4), 0.0, 1], ["ala", Vector3(0, 0, 3), 0.4, 1]]],
				"walk": [1.3, rueda.call(42.0)], "run": [0.75, rueda.call(74.0)],
			}
		&"trineo_astado":
			return {
				"idle": [2.8, [["cuello", Vector3(6, 8, 0), 0.0, 1], ["mandibula", Vector3(-6, 0, 0), 0.0, 2], ["bulto", "e", 0.03, 0.0, 1], ["nariz", "e", 0.2, 0.0, 2]]],
				"walk": [1.2, [["chasis", Vector3(3, 0, 3), 0.0, 1], ["chasis", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cuello", Vector3(12, 0, 0), 0.25, 1], ["rienda_i", Vector3(8, 0, 0), 0.0, 2], ["rienda_d", Vector3(8, 0, 0), 0.5, 2], ["bulto", Vector3(0, 0, 5), 0.3, 1]]],
				"run": [0.6, [["chasis", Vector3(5, 0, 6), 0.0, 1], ["chasis", "p", Vector3(0, 0.07, 0), 0.0, 2], ["cuello", Vector3(18, 0, 0), 0.25, 1], ["mandibula", Vector3(-14, 0, 0), 0.0, 2], ["bulto", Vector3(6, 0, 9), 0.3, 1], ["regalo", "p", Vector3(0, 0.06, 0), 0.2, 2]]],
			}
		&"abrigo_vacio":
			var flota := func(paso: float) -> Array:
				return [["torso", "p", Vector3(0, 0.05, 0), 0.0, 1], ["guante_i", "p", Vector3(0.05, 0.06, 0.04), 0.0, 1], ["guante_d", "p", Vector3(0.05, 0.06, 0.04), 0.4, 1], ["cola_bufanda", Vector3(14, 0, 10), 0.0, 1],
					["bota_i", "p", Vector3(0, paso * 0.3, -paso), 0.0, 1], ["bota_d", "p", Vector3(0, paso * 0.3, -paso), 0.5, 1]]
			return {
				"idle": [3.2, flota.call(0.0) + [["capucha", Vector3(4, 14, 0), 0.0, 1], ["falda", Vector3(3, 0, 3), 0.2, 1]]],
				"walk": [1.1, flota.call(0.2) + [["falda", Vector3(8, 0, 4), 0.0, 1], ["manga_i", Vector3(22, 0, 0), 0.5, 1], ["manga_d", Vector3(22, 0, 0), 0.0, 1], ["vuelo_i", Vector3(12, 0, 0), 0.0, 1], ["vuelo_d", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.65, flota.call(0.34) + [["torso", Vector3(6, 0, 4), 0.0, 1], ["falda", Vector3(16, 0, 6), 0.0, 1], ["manga_i", Vector3(44, 0, 0), 0.5, 1], ["manga_d", Vector3(44, 0, 0), 0.0, 1], ["vuelo_i", Vector3(24, 0, 0), 0.0, 1], ["vuelo_d", Vector3(24, 0, 0), 0.5, 1]]],
			}
		&"cabra_cornisa":
			return {
				"idle": [2.8, [["cuello", Vector3(8, 6, 0), 0.0, 1], ["cola", Vector3(0, 0, 22), 0.0, 3], ["oreja_i", Vector3(0, 0, 10), 0.0, 2], ["oreja_d", Vector3(0, 0, -10), 0.3, 2], ["cuerpo", "e", 0.02, 0.0, 1]]],
				"walk": [0.95, _pasos(2, Vector3(24, 0, 0)) + [["cuello", Vector3(8, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.025, 0), 0.0, 2], ["cola", Vector3(10, 0, 0), 0.0, 2]]],
				"run": [0.5, _pasos(2, Vector3(44, 0, 0)) + [["cuerpo", Vector3(8, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuello", Vector3(-12, 0, 0), 0.0, 1]]],
			}
		&"buho_nival":
			var aletea := func(cuanto: float) -> Array:
				return [["ala_i", Vector3(0, 0, cuanto), 0.0, 1], ["ala_d", Vector3(0, 0, -cuanto), 0.0, 1], ["punta_i", Vector3(0, 0, cuanto * 0.6), 0.2, 1], ["punta_d", Vector3(0, 0, -cuanto * 0.6), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.5, 1]]
			return {
				"idle": [1.9, aletea.call(16.0) + [["cabeza", Vector3(0, 70, 0), 0.0, 1]]],
				"walk": [1.2, aletea.call(28.0) + [["pata_i", Vector3(10, 0, 0), 0.0, 1], ["pata_d", Vector3(10, 0, 0), 0.0, 1]]],
				"run": [0.7, aletea.call(42.0) + [["cuerpo", Vector3(-10, 0, 0), 0.0, 1], ["pata_i", Vector3(-24, 0, 0), 0.0, 1], ["pata_d", Vector3(-24, 0, 0), 0.0, 1]]],
			}
		&"yak_cencerro":
			var flecos := []
			for k in 7:
				for c: String in ["i", "d"]:
					flecos.append(["fleco_%s%d" % [c, k], Vector3(7, 0, 4), k * 0.12, 1])
			return {
				"idle": [3.6, flecos + [["cuello", Vector3(5, 8, 0), 0.0, 1], ["cola", Vector3(0, 0, 14), 0.0, 1], ["cencerro", Vector3(4, 0, 0), 0.3, 1], ["cuerpo", "e", 0.015, 0.0, 1]]],
				"walk": [1.5, flecos + _pasos(2, Vector3(18, 0, 0)) + [["cuello", Vector3(6, 0, 0), 0.0, 2], ["cencerro", Vector3(18, 0, 8), 0.0, 2], ["cuerpo", Vector3(0, 0, 2), 0.0, 1], ["cola", Vector3(8, 0, 8), 0.0, 1]]],
				"run": [0.8, flecos + _pasos(2, Vector3(34, 0, 0)) + [["cuerpo", Vector3(4, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 1], ["cuello", Vector3(-10, 0, 0), 0.0, 1], ["cencerro", Vector3(34, 0, 12), 0.0, 2]]],
			}
		&"liebre_sorda":
			var brinca := func(alto: float, abre: float) -> Array:
				return [["cuerpo", "p", Vector3(0, alto, 0), 0.0, 1], ["cuerpo", Vector3(abre * 0.3, 0, 0), 0.25, 1], ["pata_i0", Vector3(abre, 0, 0), 0.0, 1], ["pata_d0", Vector3(abre, 0, 0), 0.05, 1],
					["pata_i1", Vector3(-abre, 0, 0), 0.0, 1], ["pata_d1", Vector3(-abre, 0, 0), 0.05, 1]] + _onda("oreja_i%d", 4, Vector3(16, 0, 0), 0.12) + _onda("oreja_d%d", 4, Vector3(16, 0, 0), 0.12)
			return {
				"idle": [2.0, [["hocico", "e", 0.08, 0.0, 4], ["cabeza", Vector3(5, 18, 0), 0.0, 1], ["rabo", Vector3(0, 0, 14), 0.0, 3]] + _onda("oreja_i%d", 4, Vector3(5, 0, 3), 0.15) + _onda("oreja_d%d", 4, Vector3(5, 0, -3), 0.2)],
				"walk": [0.7, brinca.call(0.12, 26.0)], "run": [0.42, brinca.call(0.26, 46.0)],
			}
		&"erizo_carambano":
			return {
				"idle": [2.4, [["cabeza", Vector3(8, 14, 0), 0.0, 1], ["hocico", Vector3(6, 0, 0), 0.0, 4], ["cuerpo", "e", 0.025, 0.0, 1]]],
				"walk": [0.6, _pasos(2, Vector3(28, 0, 0)) + [["cuerpo", Vector3(0, 0, 5), 0.0, 1], ["cabeza", Vector3(6, 0, 0), 0.0, 2]]],
				"run": [0.36, _pasos(2, Vector3(44, 0, 0)) + [["cuerpo", Vector3(0, 0, 9), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
			}
		&"oso_techo":
			return {
				"idle": [3.8, [["cuello", Vector3(6, 10, 0), 0.0, 1], ["mandibula", Vector3(-6, 0, 0), 0.0, 1], ["techo", Vector3(1.5, 0, 1.5), 0.2, 1], ["cuerpo", "e", 0.018, 0.0, 1]]],
				"walk": [1.4, _pasos(2, Vector3(20, 0, 0)) + [["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["techo", Vector3(2, 0, 4), 0.2, 1], ["cuello", Vector3(6, 0, 0), 0.0, 2]]],
				"run": [0.75, _pasos(2, Vector3(36, 0, 0)) + [["cuerpo", Vector3(7, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["techo", Vector3(6, 0, 4), 0.4, 1], ["techo", "p", Vector3(0, 0.05, 0), 0.4, 1], ["mandibula", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"soga_perdida":
			var ondula := func(cuanto: float) -> Array:
				return _onda("cuello_%d", 6, Vector3(cuanto * 0.3, 0, cuanto), 0.13) + _onda("cabo_%d", 3, Vector3(0, cuanto * 1.6, 0), 0.2) + _onda("vuelta_%d", 4, Vector3(0, cuanto, 0), 0.1)
			return {
				"idle": [3.0, ondula.call(5.0) + [["nudo", Vector3(8, 14, 0), 0.0, 1], ["mosqueton", Vector3(14, 0, 0), 0.0, 1]]],
				"walk": [1.1, ondula.call(11.0) + [["mosqueton", Vector3(24, 0, 0), 0.0, 2]]],
				"run": [0.65, ondula.call(17.0) + [["mosqueton", Vector3(34, 0, 0), 0.0, 2]]],
			}
		&"esquiador_hondo":
			var rema := func(cuanto: float) -> Array:
				return [["brazo_i", Vector3(cuanto, 0, 0), 0.0, 1], ["brazo_d", Vector3(cuanto, 0, 0), 0.0, 1], ["antebrazo_i", Vector3(-cuanto * 0.6, 0, 0), 0.2, 1], ["antebrazo_d", Vector3(-cuanto * 0.6, 0, 0), 0.2, 1],
					["torso", Vector3(cuanto * 0.4, 0, 0), 0.1, 1], ["muslo_i", Vector3(cuanto * 0.3, 0, 0), 0.0, 1], ["muslo_d", Vector3(cuanto * 0.3, 0, 0), 0.5, 1], ["cadera", "p", Vector3(0, 0.03, 0.02), 0.0, 1]]
			return {
				"idle": [3.4, [["cabeza", Vector3(0, 18, 0), 0.0, 1], ["torso", Vector3(2, 0, 1), 0.0, 1], ["pompon", Vector3(0, 0, 10), 0.2, 1], ["antebrazo_i", Vector3(4, 0, 0), 0.0, 1], ["antebrazo_d", Vector3(4, 0, 0), 0.5, 1]]],
				"walk": [1.4, rema.call(26.0)], "run": [0.8, rema.call(44.0)],
			}
		&"campana_muda":
			return {
				"idle": [3.4, [["campana", Vector3(7, 0, 0), 0.0, 1], ["badajo", Vector3(-12, 0, 0), 0.15, 1], ["cuerda", Vector3(6, 0, 6), 0.0, 1], ["punta_i", Vector3(6, 0, 0), 0.2, 1], ["punta_d", Vector3(6, 0, 0), 0.4, 1]]],
				"walk": [1.4, _pasos(2, Vector3(16, 0, 0)) + [["campana", Vector3(16, 0, 0), 0.0, 1], ["badajo", Vector3(-22, 0, 0), 0.15, 1], ["yugo", Vector3(0, 0, 3), 0.0, 1], ["cuerda", Vector3(14, 0, 0), 0.3, 1]]],
				"run": [0.85, _pasos(2, Vector3(28, 0, 0)) + [["campana", Vector3(30, 0, 0), 0.0, 1], ["badajo", Vector3(-36, 0, 0), 0.15, 1], ["yugo", Vector3(4, 0, 5), 0.0, 1], ["cuerda", Vector3(26, 0, 0), 0.3, 1]]],
			}
		&"marmota_vigia":
			return {
				"idle": [2.4, [["cabeza", Vector3(0, 34, 0), 0.0, 1], ["brazo_i", Vector3(30, 0, 0), 0.0, 1], ["brazo_d", Vector3(30, 0, 0), 0.5, 1], ["bandera_i", Vector3(0, 16, 0), 0.0, 2], ["bandera_d", Vector3(0, 16, 0), 0.3, 2], ["torso", "e", 0.03, 0.0, 2]]],
				"walk": [0.6, _bipedo(30, 20) + [["torso", Vector3(0, 0, 7), 0.0, 1], ["cola", Vector3(0, 16, 0), 0.0, 1], ["bandera_i", Vector3(0, 20, 0), 0.0, 2], ["bandera_d", Vector3(0, 20, 0), 0.3, 2]]],
				"run": [0.38, _bipedo(48, 30) + [["torso", Vector3(-8, 0, 10), 0.0, 1], ["torso", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cola", Vector3(14, 0, 0), 0.0, 2], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(40, 0, 0), 0.0, 1]]],
			}
		&"gusano_nieve":
			var masca := func(cuanto: float, vaiven: float) -> Array:
				return _onda("seg_%d", 6, Vector3(vaiven, 0, vaiven * 0.8), 0.12) + _onda("petalo_%d", 4, Vector3(cuanto, 0, 0), 0.08) + [["luz", "e", 0.3, 0.0, 2]]
			return {
				"idle": [3.0, masca.call(8.0, 3.0)],
				"walk": [1.2, masca.call(12.0, 6.0) + [["monton", "e", 0.08, 0.0, 2]]],
				"run": [0.7, masca.call(20.0, 9.0) + [["monton", "e", 0.16, 0.0, 2]]],
			}
		&"estufa_fria":
			return {
				"idle": [2.8, [["puerta", Vector3(0, 12, 0), 0.0, 1], ["hogar", "e", 0.15, 0.0, 2], ["tapa", Vector3(4, 0, 0), 0.3, 1], ["aliento", "e", 0.4, 0.0, 1], ["brazo_i", Vector3(6, 0, 0), 0.0, 1], ["brazo_d", Vector3(6, 0, 0), 0.5, 1]]],
				"walk": [1.1, _onda("pata_%d", 3, Vector3(20, 0, 0), 0.33) + [["panza", Vector3(0, 0, 6), 0.0, 1], ["puerta", Vector3(0, 20, 0), 0.0, 2], ["tapa", Vector3(8, 0, 0), 0.0, 2], ["brazo_i", Vector3(16, 0, 0), 0.0, 1], ["brazo_d", Vector3(16, 0, 0), 0.5, 1]]],
				"run": [0.65, _onda("pata_%d", 3, Vector3(34, 0, 0), 0.33) + [["panza", Vector3(4, 0, 10), 0.0, 1], ["panza", "p", Vector3(0, 0.05, 0), 0.0, 3], ["puerta", Vector3(0, 36, 0), 0.0, 2], ["tapa", Vector3(18, 0, 0), 0.0, 3]]],
			}
		&"farol_errante":
			return {
				"idle": [3.0, [["cadena", Vector3(10, 0, 8), 0.0, 1], ["vara", Vector3(2, 0, 2), 0.0, 1], ["luz", "e", 0.18, 0.0, 3], ["capa", Vector3(3, 0, 0), 0.2, 1]]],
				"walk": [1.3, _onda("pata_%d", 3, Vector3(18, 0, 0), 0.33) + [["vara", Vector3(7, 0, 3), 0.0, 1], ["cadena", Vector3(22, 0, 8), 0.2, 1], ["capa", Vector3(8, 0, 4), 0.0, 1], ["vara", "p", Vector3(0, 0.05, 0), 0.0, 3]]],
				"run": [0.75, _onda("pata_%d", 3, Vector3(32, 0, 0), 0.33) + [["vara", Vector3(12, 0, 5), 0.0, 1], ["cadena", Vector3(38, 0, 12), 0.2, 1], ["capa", Vector3(18, 0, 6), 0.0, 1], ["vara", "p", Vector3(0, 0.1, 0), 0.0, 3]]],
			}
		&"ovillo_agujas":
			return {
				"idle": [2.4, [["bola", Vector3(4, 8, 4), 0.0, 1], ["agujon_i", Vector3(8, 0, 6), 0.0, 2], ["agujon_d", Vector3(8, 0, -6), 0.5, 2]] + _onda("media_%d", 3, Vector3(7, 0, 0), 0.15)],
				"walk": [0.8, _pasos(2, Vector3(22, 14, 0)) + _onda("media_%d", 3, Vector3(14, 0, 0), 0.15) + _onda("hilo_%d", 4, Vector3(0, 20, 0), 0.15) + [["bola", Vector3(0, 0, 6), 0.0, 1], ["bola", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
				"run": [0.45, _pasos(2, Vector3(36, 20, 0)) + _onda("media_%d", 3, Vector3(26, 0, 0), 0.15) + _onda("hilo_%d", 4, Vector3(0, 32, 0), 0.15) + [["bola", Vector3(6, 0, 10), 0.0, 1], ["bola", "p", Vector3(0, 0.08, 0), 0.0, 2]]],
			}
		&"copo_errante":
			var gira := func(cuanto: float) -> Array:
				return [["rosa", Vector3(0, 0, cuanto), 0.0, 1], ["rosa_atras", Vector3(0, 0, -cuanto * 1.4), 0.0, 1], ["eje", "p", Vector3(0.05, 0.08, 0), 0.0, 1], ["ojo", "e", 0.12, 0.0, 2]]
			return {
				"idle": [3.6, gira.call(24.0) + [["eje", Vector3(4, 12, 0), 0.0, 1]]],
				"walk": [1.8, gira.call(50.0) + [["eje", Vector3(6, 16, 4), 0.0, 1]]],
				"run": [1.0, gira.call(90.0) + [["eje", Vector3(-10, 0, 10), 0.0, 1]]],
			}
		&"ventisquero_manos":
			var manotea := func(cuanto: float) -> Array:
				return _onda("brazo_%d", 6, Vector3(cuanto, 0, cuanto * 0.4), 0.17) + _onda("codo_%d", 6, Vector3(cuanto * 0.8, 0, 0), 0.23)
			return {
				"idle": [3.4, manotea.call(8.0) + [["lomo", "e", 0.02, 0.0, 1]] + _onda("mano_%d", 6, Vector3(18, 0, 8), 0.2)],
				"walk": [1.3, manotea.call(24.0) + [["lomo", Vector3(3, 0, 3), 0.0, 1], ["cresta", Vector3(6, 0, 4), 0.2, 1]]],
				"run": [0.75, manotea.call(40.0) + [["lomo", Vector3(6, 0, 5), 0.0, 1], ["lomo", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"cucu_helado":
			var tic := func(cuanto: float) -> Array:
				return [["pendulo", Vector3(0, 0, 18), 0.0, 2], ["minutera", Vector3(0, 0, 14), 0.0, 4], ["caja", Vector3(0, 0, cuanto), 0.0, 1]]
			return {
				"idle": [2.0, tic.call(1.5) + [["postigo_i", Vector3(0, 14, 0), 0.0, 1], ["postigo_d", Vector3(0, -14, 0), 0.0, 1]]],
				"walk": [1.0, tic.call(5.0) + _pasos(2, Vector3(20, 0, 0)) + [["caja", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.6, tic.call(8.0) + _pasos(2, Vector3(34, 0, 0)) + [["caja", "p", Vector3(0, 0.07, 0), 0.0, 2], ["postigo_i", Vector3(0, 40, 0), 0.0, 1], ["postigo_d", Vector3(0, -40, 0), 0.0, 1]]],
			}
	return {}


# --- Cómo pegan ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"muneco_alud":
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"torso": Vector3(10, 34, 0), "brazo_d": Vector3(30, 0, 60)}], [0.72, {"torso": Vector3(-14, -40, 0), "brazo_d": Vector3(-60, 0, 10)}], [1.3, {}]]]
			o["attack_b"] = [2.3, [[0.0, {}], [0.7, {"p:cabeza": Vector3(0, 0.12, 0), "e:base": Vector3(1.12, 0.9, 1.12), "brazo_i": Vector3(0, 0, -40), "brazo_d": Vector3(0, 0, 40)}], [1.1, {"p:cabeza": Vector3(0, 0.3, 0), "p:torso": Vector3(0, 0.22, 0), "cabeza": Vector3(0, 90, 0)}],
				[1.35, {"torso": Vector3(-22, 0, 0), "brazo_i": Vector3(-50, 0, 0), "brazo_d": Vector3(-50, 0, 0)}], [2.3, {}]]]
		&"trineo_astado":
			hit = "chasis"
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"cuello": Vector3(36, 0, 0), "p:chasis": Vector3(0, 0, 0.3)}], [0.72, {"cuello": Vector3(-34, 0, 0), "p:chasis": Vector3(0, 0, -0.5)}], [1.3, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [0.9, {"chasis": Vector3(16, 0, 0), "p:chasis": Vector3(0, 0.12, 0.35), "mandibula": Vector3(-30, 0, 0)}], [1.15, {"chasis": Vector3(-4, 0, 10), "p:chasis": Vector3(0, 0, -0.5), "cuello": Vector3(-20, 0, 0)}], [1.5, {"chasis": Vector3(-2, 0, -10)}], [2.0, {}]]]
		&"abrigo_vacio":
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"torso": Vector3(12, 0, 0), "manga_i": Vector3(70, 0, 40), "manga_d": Vector3(70, 0, -40)}], [0.62, {"torso": Vector3(-16, 0, 0), "manga_i": Vector3(80, 0, -24), "manga_d": Vector3(80, 0, 24), "p:guante_i": Vector3(0, -0.3, 0), "p:guante_d": Vector3(0, -0.3, 0)}], [1.1, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.8, {"vuelo_i": Vector3(0, -70, 0), "vuelo_d": Vector3(0, 70, 0), "manga_i": Vector3(0, 0, -70), "manga_d": Vector3(0, 0, 70)}], [1.3, {"vuelo_i": Vector3(0, -84, 0), "vuelo_d": Vector3(0, 84, 0), "p:guante_i": Vector3(-0.6, -0.5, -0.4), "p:guante_d": Vector3(0.6, -0.5, -0.4), "capucha": Vector3(16, 0, 0)}],
				[1.9, {"p:guante_i": Vector3(0.6, -0.5, -0.4), "p:guante_d": Vector3(-0.6, -0.5, -0.4)}], [2.4, {}]]]
		&"cabra_cornisa":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"cuello": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.25)}], [0.66, {"cuello": Vector3(-46, 0, 0), "cabeza": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0, -0.45)}], [1.2, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.8, {"cuerpo": Vector3(38, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(40, 0, 0), "pata_i1": Vector3(-38, 0, 0), "pata_d1": Vector3(-38, 0, 0)}], [1.0, {"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.1)}], [2.2, {}]]]
		&"buho_nival":
			hit = "cuerpo"
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.2), "ala_i": Vector3(0, 0, -46), "ala_d": Vector3(0, 0, 46)}], [0.62, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.55, -0.5), "pata_i": Vector3(70, 0, 0), "pata_d": Vector3(70, 0, 0)}], [1.1, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.5, {"cabeza": Vector3(0, 120, 0)}], [0.9, {"cabeza": Vector3(-10, 0, 0), "e:ojo_i": Vector3(1.4, 1.4, 1.2), "e:ojo_d": Vector3(1.4, 1.4, 1.2)}], [1.9, {"cabeza": Vector3(-14, 0, 24), "e:ojo_i": Vector3(1.4, 1.4, 1.2), "e:ojo_d": Vector3(1.4, 1.4, 1.2)}], [2.4, {}]]]
		&"yak_cencerro":
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"cuello": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0.3)}], [0.84, {"cuello": Vector3(40, 0, 14), "p:cuerpo": Vector3(0, 0.04, -0.5)}], [1.5, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.4, {"pata_i0": Vector3(44, 0, 0)}], [0.7, {"pata_i0": Vector3(-6, 0, 0)}], [1.0, {"pata_d0": Vector3(44, 0, 0), "cuello": Vector3(30, 0, 0)}], [1.2, {"pata_d0": Vector3(-6, 0, 0), "cuello": Vector3(-20, 0, 0), "cencerro": Vector3(70, 0, 0)}], [2.4, {}]]]
		&"liebre_sorda":
			hit = "cuerpo"
			o["attack_a"] = [0.95, [[0.0, {}], [0.4, {"cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0.1)}], [0.54, {"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.3, -0.35), "pata_i1": Vector3(90, 0, 0), "pata_d1": Vector3(90, 0, 0)}], [0.95, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [0.4, {"pata_i1": Vector3(30, 0, 0)}], [0.55, {"pata_i1": Vector3(-14, 0, 0)}], [0.7, {"pata_i1": Vector3(30, 0, 0)}], [0.85, {"pata_i1": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0)}], [1.1, {"p:cuerpo": Vector3(0, -0.7, 0), "cuerpo": Vector3(-40, 0, 0)}], [1.6, {"p:cuerpo": Vector3(0, -0.6, 0)}], [2.0, {}]]]
		&"erizo_carambano":
			hit = "cuerpo"
			o["attack_a"] = [1.0, [[0.0, {}], [0.4, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0, 0.15)}], [0.55, {"cuerpo": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, 0.12, -0.4)}], [1.0, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [0.8, {"e:cuerpo": Vector3(0.82, 0.82, 0.82), "p:cuerpo": Vector3(0, -0.06, 0), "cabeza": Vector3(-60, 0, 0)}], [1.0, {"e:cuerpo": Vector3(1.25, 1.25, 1.25), "p:cuerpo": Vector3(0, 0.1, 0), "cuerpo": Vector3(0, 160, 0)}], [1.4, {"cuerpo": Vector3(0, 170, 0)}], [2.0, {}]]]
		&"oso_techo":
			hit = "cuerpo"
			o["attack_a"] = [1.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(14, 0, 0), "pata_d0": Vector3(80, 0, 30), "mandibula": Vector3(-26, 0, 0)}], [0.9, {"cuerpo": Vector3(-4, 14, 0), "pata_d0": Vector3(30, 0, -30)}], [1.6, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.9, {"cuerpo": Vector3(42, 0, 0), "p:cuerpo": Vector3(0, 0.5, 0.2), "pata_i0": Vector3(60, 0, -20), "pata_d0": Vector3(60, 0, 20), "pata_i1": Vector3(-42, 0, 0), "pata_d1": Vector3(-42, 0, 0), "mandibula": Vector3(-30, 0, 0)}],
				[1.9, {"cuerpo": Vector3(46, 0, 0), "p:cuerpo": Vector3(0, 0.5, 0.2), "pata_i0": Vector3(90, 0, -20), "pata_d0": Vector3(90, 0, 20), "pata_i1": Vector3(-46, 0, 0), "pata_d1": Vector3(-46, 0, 0), "techo": Vector3(-20, 0, 0)}], [2.1, {"cuerpo": Vector3(-6, 0, 0), "techo": Vector3(8, 0, 0)}], [2.8, {}]]]
		&"soga_perdida":
			hit = "cuello_2"
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(20, 0, 0), "cuello_3": Vector3(16, 0, 0)}], [0.6, {"cuello_1": Vector3(-34, 0, 0), "cuello_2": Vector3(-30, 0, 0), "cuello_3": Vector3(-14, 0, 0), "nudo": Vector3(20, 0, 0)}], [1.1, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"cuello_2": Vector3(10, 0, 24), "cuello_3": Vector3(0, 0, 24), "cuello_4": Vector3(0, 0, 24)}], [1.0, {"cuello_2": Vector3(-20, 0, 0), "cuello_3": Vector3(-20, 0, 0)}], [1.4, {"cuello_2": Vector3(10, 0, -24), "cuello_3": Vector3(0, 0, -24), "cuello_4": Vector3(0, 0, -24)}],
				[1.8, {"cuello_1": Vector3(26, 0, 0), "cuello_2": Vector3(26, 0, 0), "e:vuelta_0": Vector3(0.85, 1.2, 0.85)}], [2.4, {}]]]
		&"esquiador_hondo":
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"torso": Vector3(8, 34, 0), "brazo_d": Vector3(60, 0, 30)}], [0.66, {"torso": Vector3(-18, -30, 0), "brazo_d": Vector3(110, 0, 0), "antebrazo_d": Vector3(-60, 0, 0)}], [1.2, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [0.8, {"p:cadera": Vector3(0, -0.2, 0.1), "muslo_i": Vector3(30, 0, 0), "muslo_d": Vector3(30, 0, 0), "pierna_i": Vector3(-44, 0, 0), "pierna_d": Vector3(-44, 0, 0), "brazo_i": Vector3(80, 0, 0), "brazo_d": Vector3(80, 0, 0)}],
				[1.05, {"p:cadera": Vector3(0, 0.1, -0.4), "torso": Vector3(-24, 0, 0), "brazo_i": Vector3(-40, 0, 0), "brazo_d": Vector3(-40, 0, 0)}], [2.0, {}]]]
		&"campana_muda":
			hit = "campana"
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"campana": Vector3(-46, 0, 0), "badajo": Vector3(20, 0, 0)}], [0.85, {"campana": Vector3(64, 0, 0), "badajo": Vector3(-20, 0, 0), "p:yugo": Vector3(0, 0, -0.2)}], [1.5, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"campana": Vector3(34, 0, 0), "badajo": Vector3(-40, 0, 0)}], [1.2, {"campana": Vector3(-34, 0, 0), "badajo": Vector3(40, 0, 0)}], [1.7, {"campana": Vector3(34, 0, 0), "badajo": Vector3(-40, 0, 0)}], [2.2, {"campana": Vector3(-34, 0, 0), "badajo": Vector3(40, 0, 0)}], [2.7, {"campana": Vector3(18, 0, 0), "badajo": Vector3(-20, 0, 0)}], [3.2, {}]]]
		&"marmota_vigia":
			o["attack_a"] = [0.95, [[0.0, {}], [0.4, {"brazo_i": Vector3(120, 0, 0), "brazo_d": Vector3(120, 0, 0), "torso": Vector3(12, 0, 0)}], [0.54, {"brazo_i": Vector3(40, 0, -20), "brazo_d": Vector3(40, 0, 20), "torso": Vector3(-20, 0, 0)}], [0.95, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.7, {"torso": Vector3(14, 0, 0), "e:torso": Vector3(1.14, 1.06, 1.14), "brazo_i": Vector3(0, 0, -100), "brazo_d": Vector3(0, 0, 100)}], [1.0, {"torso": Vector3(-16, 0, 0), "cabeza": Vector3(10, 0, 0), "brazo_i": Vector3(150, 0, 0), "brazo_d": Vector3(0, 0, 60)}],
				[1.5, {"torso": Vector3(-16, 0, 0), "brazo_i": Vector3(0, 0, -60), "brazo_d": Vector3(150, 0, 0)}], [2.2, {}]]]
		&"gusano_nieve":
			hit = "seg_3"
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"seg_1": Vector3(14, 0, 0), "seg_3": Vector3(16, 0, 0), "petalo_0": Vector3(-30, 0, 0), "petalo_1": Vector3(-30, 0, 0), "petalo_2": Vector3(-30, 0, 0), "petalo_3": Vector3(-30, 0, 0)}],
				[0.72, {"seg_1": Vector3(-26, 0, 0), "seg_2": Vector3(-24, 0, 0), "seg_3": Vector3(-22, 0, 0), "petalo_0": Vector3(30, 0, 0), "petalo_1": Vector3(30, 0, 0), "petalo_2": Vector3(30, 0, 0), "petalo_3": Vector3(30, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"seg_3": Vector3(14, 0, 0), "seg_4": Vector3(26, 0, 0), "seg_5": Vector3(30, 0, 0), "petalo_0": Vector3(-40, 0, 0), "petalo_1": Vector3(-40, 0, 0), "petalo_2": Vector3(-40, 0, 0), "petalo_3": Vector3(-40, 0, 0)}], [1.1, {"p:raiz": Vector3(0, -2.4, 0)}], [2.0, {"p:raiz": Vector3(0, -2.3, 0)}], [2.6, {}]]]
		&"estufa_fria":
			hit = "panza"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"panza": Vector3(6, -34, 0), "brazo_d": Vector3(90, 0, 40)}], [0.78, {"panza": Vector3(-10, 34, 0), "brazo_d": Vector3(60, 0, -40)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"puerta": Vector3(0, 100, 0), "tapa": Vector3(10, 0, 0)}], [1.8, {"puerta": Vector3(0, 112, 0), "e:hogar": Vector3(1.4, 1.4, 1.6), "e:panza": Vector3(1.1, 1.06, 1.1), "tapa": Vector3(26, 0, 0)}], [2.05, {"puerta": Vector3(0, -20, 0), "tapa": Vector3(-4, 0, 0), "e:aliento": Vector3(3, 3, 3)}], [2.8, {}]]]
		&"farol_errante":
			hit = "vara"
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"vara": Vector3(26, 0, 0), "cadena": Vector3(-20, 0, 0)}], [0.72, {"vara": Vector3(-36, 0, 0), "cadena": Vector3(60, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"p:vara": Vector3(0, 0.25, 0), "e:luz": Vector3(0.3, 0.3, 0.3)}], [1.6, {"p:vara": Vector3(0, 0.25, 0), "vara": Vector3(0, 120, 0), "e:luz": Vector3(0.1, 0.1, 0.1)}], [1.9, {"p:vara": Vector3(0, -0.08, 0), "vara": Vector3(0, 150, 0), "e:luz": Vector3(2.2, 2.2, 2.2)}], [2.6, {}]]]
		&"ovillo_agujas":
			hit = "bola"
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"bola": Vector3(28, 0, 0), "p:bola": Vector3(0, 0.1, 0.1), "pata_i0": Vector3(60, 0, 0), "pata_d0": Vector3(60, 0, 0)}], [0.6, {"bola": Vector3(-16, 0, 0), "p:bola": Vector3(0, -0.05, -0.3), "pata_i0": Vector3(20, 0, 0), "pata_d0": Vector3(20, 0, 0)}], [1.1, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.5, {"agujon_i": Vector3(0, 0, -40), "agujon_d": Vector3(0, 0, 40)}], [0.8, {"agujon_i": Vector3(0, 0, 20), "agujon_d": Vector3(0, 0, -20)}], [1.1, {"agujon_i": Vector3(0, 0, -40), "agujon_d": Vector3(0, 0, 40), "bola": Vector3(0, 60, 0)}], [1.4, {"agujon_i": Vector3(0, 0, 20), "agujon_d": Vector3(0, 0, -20), "bola": Vector3(0, 120, 0), "p:bola": Vector3(0, -0.12, 0)}], [2.2, {}]]]
		&"copo_errante":
			hit = "eje"
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"eje": Vector3(-10, 0, 0), "rosa": Vector3(0, 0, -60), "p:eje": Vector3(0, 0.1, 0.25)}], [0.62, {"eje": Vector3(-60, 0, 0), "rosa": Vector3(0, 0, 100), "p:eje": Vector3(0, -0.35, -0.5)}], [1.1, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.8, {"eje": Vector3(-86, 0, 0), "p:eje": Vector3(0, 0.4, 0), "e:rosa": Vector3(0.6, 0.6, 1)}], [1.1, {"eje": Vector3(-90, 0, 0), "p:eje": Vector3(0, -0.9, 0), "e:rosa": Vector3(1.5, 1.5, 1)}], [1.6, {"eje": Vector3(-90, 0, 0), "p:eje": Vector3(0, -0.9, 0), "rosa": Vector3(0, 0, 60)}], [2.2, {}]]]
		&"ventisquero_manos":
			hit = "lomo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"lomo": Vector3(14, 0, 0), "brazo_0": Vector3(40, 0, 0), "brazo_1": Vector3(40, 0, 0)}], [0.78, {"lomo": Vector3(-18, 0, 0), "p:lomo": Vector3(0, 0, -0.35), "brazo_0": Vector3(-60, 0, 0), "brazo_1": Vector3(-60, 0, 0)}], [1.4, {}]]]
			var alto := {"lomo": Vector3(8, 0, 0)}
			var bajo := {"e:lomo": Vector3(1.12, 0.8, 1.12)}
			for k in 6:
				alto["brazo_%d" % k] = Vector3(0, 0, 50.0 * (-1.0 if k % 2 == 0 else 1.0))
				bajo["brazo_%d" % k] = Vector3(-40.0 if k < 4 else 40.0, 0, 0)
			o["attack_b"] = [2.4, [[0.0, {}], [0.8, alto], [1.0, bajo], [1.4, alto], [1.6, bajo], [2.4, {}]]]
		&"cucu_helado":
			hit = "caja"
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"caja": Vector3(14, 0, 0), "postigo_i": Vector3(0, -100, 0), "postigo_d": Vector3(0, 100, 0)}], [0.64, {"caja": Vector3(-12, 0, 0), "postigo_i": Vector3(0, -110, 0), "postigo_d": Vector3(0, 110, 0), "p:resorte": Vector3(0, 0, -0.6), "e:pajaro": Vector3(1.5, 1.5, 1.5)}], [1.2, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"horaria": Vector3(0, 0, -120), "minutera": Vector3(0, 0, -170), "pendulo": Vector3(0, 0, 40)}], [1.4, {"horaria": Vector3(0, 0, -160), "minutera": Vector3(0, 0, 60), "pendulo": Vector3(0, 0, -40)}],
				[2.1, {"postigo_i": Vector3(0, -110, 0), "postigo_d": Vector3(0, 110, 0), "p:resorte": Vector3(0, 0, -0.9), "e:pajaro": Vector3(2, 2, 2), "caja": Vector3(-8, 0, 0)}], [2.8, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

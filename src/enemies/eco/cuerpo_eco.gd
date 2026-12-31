extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas de la Posta del Eco (Valle): el correo que no llegó y lo que se crió con él.
## Sobres, lacre, tinta, miel y herrajes de diligencia que siguen haciendo el reparto por su cuenta.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"papel": ["revoque", "e9dfc6", 0.9, 1.2, 1.0, 0.0], "papel_viejo": ["revoque", "c9b58a", 0.95, 1.6, 1.0, 0.0],
	"sobre": ["revoque", "b9925c", 0.92, 1.6, 1.0, 0.0], "carbonico": ["tela", "262a4a", 0.5, 3.0, 1.0, 0.0],
	"tinta": ["obsidiana", "12141f", 0.06, 1.6, 1.0, 0.1], "tinta_verde": ["obsidiana", "12332c", 0.08, 1.6, 1.0, 0.1],
	"lacre": ["cera", "a8201f", 0.3, 1.6, 1.0, 0.0], "lacre_hondo": ["cera", "651013", 0.36, 2.0, 1.0, 0.0],
	"cera": ["cera", "e3b04a", 0.45, 1.8, 1.0, 0.0], "cera_palida": ["cera", "e8dcc0", 0.5, 1.6, 1.0, 0.0],
	"miel": ["cristal", "d98a1a", 0.06, 1.4, 0.72, 0.0], "vidrio": ["cristal", "bfe0c8", 0.05, 1.4, 0.42, 0.0],
	"roble": ["madera_viga", "7a5432", 0.7, 2.0, 1.0, 0.0], "roble_oscuro": ["madera_viga", "46301f", 0.6, 2.2, 1.0, 0.0],
	"pino": ["madera_tabla", "ad8757", 0.8, 2.0, 1.0, 0.0], "corteza": ["corteza", "6b523a", 0.95, 1.8, 1.0, 0.0],
	"corteza_seca": ["corteza_muerta", "8d7a60", 0.95, 2.0, 1.0, 0.0], "corcho": ["corteza", "b48d5e", 0.95, 3.0, 1.0, 0.0],
	"hierro": ["hierro", "383a3f", 0.5, 2.6, 1.0, 0.8], "acero": ["hierro", "b4bac0", 0.22, 2.6, 1.0, 0.95],
	"plomo": ["hierro", "6f747c", 0.5, 2.4, 1.0, 0.7], "bronce": ["bronce", "a0763a", 0.35, 1.8, 1.0, 0.9],
	"laton": ["bronce", "d6ad50", 0.2, 1.8, 1.0, 0.95], "oro": ["oro", "e4ba4a", 0.25, 1.6, 1.0, 1.0],
	"buzon": ["hierro", "b0261f", 0.4, 2.0, 1.0, 0.3], "hueso": ["hueso", "ded6c2", 0.55, 2.2, 1.0, 0.0],
	"cuero": ["cuero", "7a4c2e", 0.6, 2.4, 1.0, 0.0], "cuero_negro": ["cuero", "231d1b", 0.45, 2.4, 1.0, 0.0],
	"pano_verde": ["tela", "2f4c3a", 0.92, 2.2, 1.0, 0.0], "pano_pardo": ["tela", "6a5038", 0.95, 2.2, 1.0, 0.0],
	"pano_rojo": ["tela", "94232a", 0.9, 2.2, 1.0, 0.0], "luto": ["tela", "17151b", 0.95, 2.2, 1.0, 0.0],
	"tul": ["tela", "d8cdb0", 0.95, 5.0, 0.5, 0.0], "lino": ["tela", "d2c4a4", 0.95, 2.6, 1.0, 0.0],
	"hilo": ["paja", "c0303a", 0.8, 5.0, 1.0, 0.0], "hilo_claro": ["paja", "d8caa2", 0.85, 5.0, 1.0, 0.0],
	"mimbre": ["paja", "b58a45", 0.9, 3.0, 1.0, 0.0], "piel": ["piel_bicho", "cbb79c", 0.55, 2.0, 1.0, 0.0],
	"babosa": ["piel_bicho", "6f7a3a", 0.18, 2.0, 1.0, 0.0], "babosa_clara": ["piel_bicho", "a9a45c", 0.2, 2.0, 1.0, 0.0],
	"caracol": ["piel_bicho", "5c7350", 0.22, 2.0, 1.0, 0.0], "quitina": ["piel_bicho", "2a2320", 0.25, 2.4, 1.0, 0.2],
	"quitina_verde": ["piel_bicho", "3f6a35", 0.28, 2.4, 1.0, 0.1], "pelo_pardo": ["pelaje", "80603f", 0.92, 2.6, 1.0, 0.0],
	"pelo_claro": ["pelaje", "d0bd98", 0.92, 2.8, 1.0, 0.0], "pelusa": ["pelaje", "4a4038", 0.95, 3.0, 1.0, 0.0],
	"pluma_negra": ["plumas", "1d1c24", 0.7, 2.0, 1.0, 0.0], "pluma": ["plumas", "9c8462", 0.85, 2.0, 1.0, 0.0],
	"pluma_clara": ["plumas", "e2d6bc", 0.85, 2.0, 1.0, 0.0], "ala": ["membrana", "e0cf9a", 0.4, 1.6, 0.6, 0.0],
	"tierra": ["tela", "4d3a29", 1.0, 2.0, 1.0, 0.0], "hueco": ["roca", "08070a", 1.0, 1.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffdf9a", 4.0], "ojo_rojo": ["ff5040", 3.6], "eco": ["58d6c8", 3.2], "llama": ["6ff0dc", 4.6],
	"brasa": ["ff8a34", 3.0], "miel_viva": ["ffb52e", 2.2], "corona": ["f6ecc4", 4.5]}
const POR_AIRE: Array[StringName] = [&"avispon_cera", &"lechuza_actas", &"polilla_margen"]
const RASTREROS: Array[StringName] = [&"babosa_miel", &"caracol_buzon", &"ciervo_timbres", &"cizalla_andante", &"galgo_hilo",
	&"grillo_clave", &"liebre_plica", &"rastreador_lacre", &"rueda_relevo", &"tintero_errante"]

static var _deposito: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _deposito.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_deposito[especie] = l
	return _deposito[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "eco_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"avispon_cera": _avispon(l)
		&"babosa_miel": _babosa(l)
		&"caracol_buzon": _caracol(l)
		&"ciervo_timbres": _ciervo(l)
		&"cizalla_andante": _cizalla(l)
		&"copista_hueco": _copista(l)
		&"corneja_luto": _corneja(l)
		&"escribano_ciego": _escribano(l)
		&"galgo_hilo": _galgo(l)
		&"grillo_clave": _grillo(l)
		&"lechuza_actas": _lechuza(l)
		&"liebre_plica": _liebre(l)
		&"mordaza_tipo": _mordaza(l)
		&"notario_final": _notario(l)
		&"panalero": _panalero(l)
		&"polilla_margen": _polilla(l)
		&"rastreador_lacre": _rastreador(l)
		&"rueda_relevo": _rueda(l)
		&"sello_real": _sello(l)
		&"sepulturero_sobres": _sepulturero(l)
		&"tintero_errante": _tintero(l)
		&"velon_duelo": _velon(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Avispón que cerraba cartas: la panza es una barra de lacre en anillos y el aguijón, un sello de latón. Todavía lleva un sobre.
static func _avispon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.3, 0), Vector3(12, 0, 0), "esfera", [0.2, 0.36], "cera", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "collar", "cuerpo", Vector3(0, 0.02, -0.16), Vector3(80, 0, 0), "toro", [0.1, 0.2], "pelusa")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.0, -0.3), Vector3(-8, 0, 0), "esfera", [0.15, 0.28], "cera", NULO, NULO, Vector3(1.1, 1, 0.8))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.03, -0.07), Vector3(0, 0, 18), "esfera", [0.075, 0.18], "ojo_rojo", NULO, NULO, Vector3(0.7, 1, 0.9))
	_q(l, "mandibula_*", "cabeza", Vector3(0.05, -0.1, -0.09), Vector3(20, 0, 14), "cono", [0.004, 0.03, 0.16, 5], "quitina", Vector3(0, -0.06, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.05, 0.1, -0.08), Vector3(-56, 0, -24), "cono", [0.014, 0.006, 0.26, 5], "quitina", Vector3(0, 0.13, 0))
	_q(l, "cintura", "cuerpo", Vector3(0, -0.04, 0.24), NULO, "esfera", [0.07], "quitina")
	_q(l, "anillo_0", "cintura", Vector3(0, -0.02, 0.05), Vector3(-26, 0, 0), "cono", [0.1, 0.19, 0.18, 14], "lacre", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "anillo_1", "anillo_0", Vector3(0, 0, 0.16), Vector3(-14, 0, 0), "cono", [0.2, 0.2, 0.16, 14], "cera", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "anillo_2", "anillo_1", Vector3(0, 0, 0.14), Vector3(-16, 0, 0), "cono", [0.19, 0.15, 0.16, 14], "lacre", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "anillo_3", "anillo_2", Vector3(0, 0, 0.14), Vector3(-18, 0, 0), "cono", [0.14, 0.07, 0.16, 12], "cera", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "mango_sello", "anillo_3", Vector3(0, 0, 0.14), NULO, "cono", [0.035, 0.03, 0.12, 10], "laton", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	_q(l, "aguijon", "mango_sello", Vector3(0, 0, 0.1), NULO, "cono", [0.07, 0.09, 0.05, 14], "laton", Vector3(0, 0, 0.02), Vector3(90, 0, 0))
	_q(l, "gota", "aguijon", Vector3(0, 0, 0.05), NULO, "esfera", [0.05, 0.05], "lacre", NULO, Vector3(90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.1, 0.16, -0.02), Vector3(0, -16, 22), "esfera", [0.3, 0.02], "ala", Vector3(0.3, 0, 0.06), NULO, Vector3(1.15, 1, 0.42))
	_q(l, "nervio_*", "ala_*", Vector3(0.02, 0.005, 0), NULO, "cono", [0.014, 0.004, 0.6, 5], "quitina", Vector3(0.3, 0, 0), Vector3(0, 0, -90))
	_q(l, "alita_*", "cuerpo", Vector3(0.1, 0.13, 0.12), Vector3(0, -40, 12), "esfera", [0.18, 0.02], "ala", Vector3(0.18, 0, 0.04), NULO, Vector3(1.1, 1, 0.46))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.09, -0.12, -0.12 + 0.11 * k), Vector3(34 - 30 * k, 0, 30), 0.22, 0.025, 0.016, "quitina")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.21, 0), Vector3(-30, 0, -34), 0.2, 0.016, 0.006, "quitina")
	_q(l, "carta", "cuerpo", Vector3(0, -0.36, -0.1), Vector3(12, 0, 0), "caja", [0.3, 0.02, 0.2], "papel")
	_q(l, "lacrado", "carta", Vector3(0, 0.012, 0), NULO, "cono", [0.045, 0.045, 0.02, 12], "lacre")
	_aro(l, "cabeza", Vector3(0, 0.3, 0), 0.13)


## Babosa que guarda promesas: seis gotas de miel en el lomo, cada una con una carta doblada adentro que no se cumplió.
static func _babosa(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.07, 0.1), NULO, "esfera", [0.34, 0.14], "babosa_clara", NULO, NULO, Vector3(0.9, 1, 2.3))
	_q(l, "lomo_0", "pie", Vector3(0, 0.12, -0.28), NULO, "esfera", [0.28, 0.42], "babosa", NULO, NULO, Vector3(0.95, 1, 1.15))
	_q(l, "lomo_1", "pie", Vector3(0, 0.15, 0.08), NULO, "esfera", [0.31, 0.5], "babosa", NULO, NULO, Vector3(0.95, 1, 1.1))
	_q(l, "lomo_2", "pie", Vector3(0, 0.1, 0.44), NULO, "esfera", [0.24, 0.36], "babosa", NULO, NULO, Vector3(0.9, 1, 1.2))
	_q(l, "cola", "lomo_2", Vector3(0, -0.02, 0.2), Vector3(6, 0, 0), "cono", [0.17, 0.02, 0.44, 12], "babosa_clara", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "manto", "lomo_0", Vector3(0, 0.1, 0.06), Vector3(-8, 0, 0), "esfera", [0.24, 0.2], "babosa_clara", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "cuello", "lomo_0", Vector3(0, 0.04, -0.2), Vector3(-34, 0, 0), "cono", [0.2, 0.15, 0.34, 14], "babosa", Vector3(0, 0.13, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.3, 0), Vector3(30, 0, 0), "esfera", [0.17, 0.28], "babosa", Vector3(0, 0.02, -0.04), NULO, Vector3(1, 1, 1.1))
	_q(l, "boca", "cabeza", Vector3(0, -0.05, -0.19), NULO, "esfera", [0.08, 0.07], "hueco")
	_q(l, "hilo_miel", "boca", Vector3(0, -0.02, -0.01), NULO, "capsula", [0.022, 0.2], "miel", Vector3(0, -0.08, 0))
	_q(l, "tallo_*", "cabeza", Vector3(0.08, 0.13, -0.05), Vector3(-16, 0, -20), "cono", [0.035, 0.02, 0.28, 8], "babosa_clara", Vector3(0, 0.12, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.27, 0), NULO, "esfera", [0.045], "ojo")
	_q(l, "tentaculo_*", "cabeza", Vector3(0.08, -0.04, -0.17), Vector3(-80, 0, -20), "cono", [0.02, 0.01, 0.12, 6], "babosa_clara", Vector3(0, 0.05, 0))
	for k in 6:
		var r := 0.15 - 0.012 * k
		_q(l, "gota_%d" % k, ["lomo_0", "lomo_0", "lomo_1", "lomo_1", "lomo_2", "lomo_2"][k], Vector3(-0.1 + 0.2 * (k % 2), 0.27 - 0.025 * k, 0.1 - 0.06 * (k % 3)), Vector3(8, 40 * k, 6), "esfera", [r, r * 1.9], "miel")
		_q(l, "promesa_%d" % k, "gota_%d" % k, NULO, Vector3(20 * k, 30, 40), "caja", [r * 1.1, 0.015, r * 0.75], "papel")
	_q(l, "resplandor", "lomo_1", Vector3(0, 0.22, 0), NULO, "esfera", [0.09, 0.1], "miel_viva")
	_q(l, "chorreo_*", "lomo_1", Vector3(0.24, -0.02, 0.06), Vector3(0, 0, 10), "capsula", [0.045, 0.26], "miel")
	_q(l, "franja_*", "pie", Vector3(0.28, 0.03, 0), Vector3(0, 0, -20), "caja", [0.04, 0.03, 1.0], "lacre_hondo")
	_aro(l, "cabeza", Vector3(0, 0.5, 0), 0.13)


## Caracol con la casilla a cuestas: la tapa de la ranura es una mandíbula y el techito tiene la banderita levantada.
static func _caracol(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.09, 0.05), NULO, "esfera", [0.36, 0.18], "caracol", NULO, NULO, Vector3(0.95, 1, 2.1))
	_q(l, "cola", "pie", Vector3(0, 0, 0.66), NULO, "cono", [0.18, 0.02, 0.4, 12], "caracol", Vector3(0, -0.03, 0.1), Vector3(90, 0, 0), Vector3(1, 1, 0.45))
	_q(l, "cuello", "pie", Vector3(0, 0.02, -0.52), Vector3(-30, 0, 0), "cono", [0.2, 0.14, 0.5, 14], "caracol", Vector3(0, 0.2, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.46, 0), Vector3(26, 0, 0), "esfera", [0.18, 0.28], "caracol", Vector3(0, 0, -0.04), NULO, Vector3(1, 1, 1.15))
	_q(l, "labio", "cabeza", Vector3(0, -0.08, -0.17), NULO, "caja", [0.2, 0.05, 0.08], "lacre_hondo")
	_q(l, "tallo_*", "cabeza", Vector3(0.09, 0.1, -0.06), Vector3(-14, 0, -18), "cono", [0.035, 0.018, 0.3, 8], "caracol", Vector3(0, 0.13, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.29, 0), NULO, "esfera", [0.05], "ojo")
	_q(l, "caja", "pie", Vector3(0, 0.08, 0.14), Vector3(-6, 0, 0), "caja", [0.72, 0.8, 0.74], "buzon", Vector3(0, 0.4, 0))
	_q(l, "zocalo", "caja", Vector3(0, 0.04, 0), NULO, "caja", [0.8, 0.1, 0.82], "hierro")
	_q(l, "techo", "caja", Vector3(0, 0.8, 0), NULO, "cono", [0.37, 0.37, 0.8, 20], "laton", NULO, Vector3(90, 0, 0), Vector3(1, 1, 0.62))
	_q(l, "alero_*", "caja", Vector3(0.37, 0.8, 0), NULO, "caja", [0.06, 0.05, 0.84], "laton")
	_q(l, "ranura", "caja", Vector3(0, 0.62, -0.365), NULO, "caja", [0.52, 0.16, 0.03], "hueco")
	_q(l, "tapa", "caja", Vector3(0, 0.71, -0.4), Vector3(-14, 0, 0), "caja", [0.58, 0.2, 0.035], "laton", Vector3(0, -0.1, 0))
	for k in 5:
		_q(l, "diente_%d" % k, "tapa", Vector3(-0.22 + 0.11 * k, -0.19, 0), NULO, "cono", [0.004, 0.035, 0.09, 4], "acero", Vector3(0, -0.04, 0))
	_q(l, "carta_0", "ranura", Vector3(-0.1, 0, 0), Vector3(18, 10, 4), "caja", [0.26, 0.015, 0.2], "papel", Vector3(0, 0, -0.06))
	_q(l, "carta_1", "ranura", Vector3(0.13, -0.03, 0), Vector3(10, -14, -5), "caja", [0.24, 0.015, 0.2], "sobre", Vector3(0, 0, -0.05))
	_q(l, "puerta", "caja", Vector3(0, 0.28, -0.375), NULO, "caja", [0.5, 0.38, 0.03], "lacre_hondo")
	_q(l, "cerradura", "puerta", Vector3(0.18, 0, -0.02), NULO, "cono", [0.04, 0.04, 0.03, 12], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "corneta", "puerta", Vector3(-0.05, 0.02, -0.02), NULO, "toro", [0.07, 0.1], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "espiral_*", "caja", Vector3(0.365, 0.4, 0), NULO, "toro", [0.16, 0.22], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "caracolito_*", "caja", Vector3(0.37, 0.4, 0), NULO, "toro", [0.05, 0.1], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "asta", "caja", Vector3(0.4, 0.52, 0.2), Vector3(-10, 0, 0), "caja", [0.04, 0.5, 0.04], "hierro", Vector3(0, 0.22, 0))
	_q(l, "bandera", "asta", Vector3(0, 0.44, 0), NULO, "caja", [0.03, 0.16, 0.24], "lacre", Vector3(0, 0, 0.1))
	_aro(l, "techo", Vector3(0, 0.44, 0), 0.2)


## Ciervo de posta: lleva el collar de la diligencia que se perdió, una careta de papel y seis campanillas en las astas.
static func _ciervo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.08, 0.1), NULO, "capsula", [0.24, 1.0], "pelo_pardo", NULO, Vector3(90, 0, 0), Vector3(0.95, 1, 1.1))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.02, -0.32), NULO, "esfera", [0.27, 0.6], "pelo_pardo", NULO, NULO, Vector3(0.95, 1, 0.9))
	_q(l, "anca", "cuerpo", Vector3(0, 0.03, 0.34), NULO, "esfera", [0.26, 0.56], "pelo_pardo", NULO, NULO, Vector3(0.95, 1, 0.9))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.14, -0.08, -0.32 + 0.66 * k), Vector3(4 - 12 * k, 0, 2), 0.48, 0.1, 0.05, "pelo_pardo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.47, 0), Vector3(-6 + 18 * k, 0, -2), 0.46, 0.045, 0.035, "pelusa")
		_q(l, "casco_*%d" % k, "cana_*%d" % k, Vector3(0, -0.48, -0.01), NULO, "cono", [0.065, 0.045, 0.1, 8], "hierro")
	_q(l, "cola", "anca", Vector3(0, 0.14, 0.2), Vector3(-40, 0, 0), "capsula", [0.05, 0.22], "pelo_claro", Vector3(0, -0.08, 0))
	_q(l, "cuello", "pecho", Vector3(0, 0.12, -0.12), Vector3(-34, 0, 0), "cono", [0.19, 0.11, 0.6, 14], "pelo_pardo", Vector3(0, 0.26, 0))
	_q(l, "pechera", "cuello", Vector3(0, 0.12, 0), NULO, "toro", [0.17, 0.25], "cuero_negro")
	_q(l, "cencerro", "pechera", Vector3(0, -0.02, -0.24), Vector3(34, 0, 0), "cono", [0.1, 0.05, 0.16, 12], "bronce", Vector3(0, -0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.54, 0), Vector3(20, 0, 0), "esfera", [0.12, 0.26], "pelo_pardo", Vector3(0, 0.02, -0.03), NULO, Vector3(1, 1, 1.2))
	_q(l, "careta", "cabeza", Vector3(0, 0.02, -0.1), Vector3(-10, 0, 0), "cono", [0.12, 0.06, 0.34, 4], "papel", Vector3(0, -0.02, -0.14), Vector3(-90, 45, 0))
	_q(l, "hocico", "careta", Vector3(0, -0.02, -0.31), NULO, "esfera", [0.05], "tinta")
	_q(l, "ojo_*", "careta", Vector3(0.085, 0.05, -0.05), NULO, "esfera", [0.035], "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.08, 0.04), Vector3(0, 0, -62), "cono", [0.05, 0.01, 0.2, 6], "pelo_claro", Vector3(0, 0.09, 0))
	_q(l, "asta_*", "cabeza", Vector3(0.06, 0.12, 0.02), Vector3(10, 0, -34), "cono", [0.035, 0.024, 0.44, 7], "roble", Vector3(0, 0.2, 0))
	_q(l, "punta_*", "asta_*", Vector3(0, 0.4, 0), Vector3(-10, 0, 46), "cono", [0.024, 0.006, 0.36, 6], "roble", Vector3(0, 0.17, 0))
	_q(l, "gajo_*", "asta_*", Vector3(0, 0.2, 0), Vector3(-50, 0, -10), "cono", [0.022, 0.006, 0.28, 6], "roble", Vector3(0, 0.13, 0))
	_q(l, "rama_*", "asta_*", Vector3(0, 0.36, 0), Vector3(6, 0, -34), "cono", [0.022, 0.008, 0.26, 6], "roble", Vector3(0, 0.12, 0))
	_q(l, "timbre_*0", "gajo_*", Vector3(0, 0.24, 0), Vector3(20, 0, 44), "cono", [0.06, 0.025, 0.1, 10], "laton", Vector3(0, -0.055, 0))
	_q(l, "timbre_*1", "rama_*", Vector3(0, 0.23, 0), Vector3(-10, 0, 68), "cono", [0.07, 0.03, 0.12, 10], "laton", Vector3(0, -0.065, 0))
	_q(l, "timbre_*2", "punta_*", Vector3(0, 0.3, 0), Vector3(0, 0, -12), "cono", [0.055, 0.025, 0.1, 10], "laton", Vector3(0, -0.055, 0))
	_q(l, "rienda_*", "pecho", Vector3(0.25, 0.1, 0), Vector3(82, 0, 4), "caja", [0.02, 0.6, 0.04], "cuero_negro", Vector3(0, -0.28, 0))
	_aro(l, "cabeza", Vector3(0, 0.6, 0), 0.16)


## Guillotina de papel: la tabla cuadriculada camina en seis patas y lleva la cuchilla levantada atrás, como cola de escorpión.
static func _cizalla(l: Array) -> void:
	_q(l, "tabla", "raiz", Vector3(0, 0.46, 0), NULO, "caja", [0.62, 0.08, 1.0], "roble")
	_q(l, "faldon", "tabla", Vector3(0, -0.07, 0), NULO, "caja", [0.5, 0.08, 0.86], "roble_oscuro")
	for k in 4:
		_q(l, "regla_%d" % k, "tabla", Vector3(-0.02, 0.042, -0.36 + 0.24 * k), NULO, "caja", [0.52, 0.006, 0.012], "tinta")
	_q(l, "escala", "tabla", Vector3(-0.29, 0.06, 0), NULO, "caja", [0.05, 0.05, 1.02], "laton")
	_q(l, "filo_fijo", "tabla", Vector3(0.32, 0.03, 0), NULO, "caja", [0.03, 0.08, 1.04], "acero")
	_q(l, "resma", "tabla", Vector3(-0.06, 0.09, 0.14), Vector3(0, 8, 0), "caja", [0.34, 0.09, 0.44], "papel")
	_q(l, "hoja_suelta", "resma", Vector3(0.02, 0.05, -0.1), Vector3(-4, -14, 0), "caja", [0.32, 0.01, 0.42], "papel_viejo")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "faldon", Vector3(0.22, 0, -0.34 + 0.34 * k), Vector3(18 - 18 * k, 0, 62), 0.3, 0.04, 0.028, "hierro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.29, 0), Vector3(0, 0, -58), 0.26, 0.03, 0.008, "acero")
	_q(l, "perno", "tabla", Vector3(0.36, 0.08, 0.46), NULO, "cono", [0.08, 0.08, 0.1, 14], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "brazo", "perno", Vector3(0, 0, 0), Vector3(56, 0, 0), "caja", [0.04, 0.12, 1.0], "hierro", Vector3(0, 0.05, -0.48))
	_q(l, "cuchilla", "brazo", Vector3(-0.025, -0.06, -0.5), NULO, "caja", [0.016, 0.16, 0.92], "acero")
	_q(l, "mango", "brazo", Vector3(0, 0.05, -0.94), Vector3(-30, 0, 0), "cono", [0.05, 0.035, 0.26, 10], "lacre", Vector3(0, 0, -0.12), Vector3(90, 0, 0))
	_q(l, "contrapeso", "brazo", Vector3(0, 0.05, 0.08), NULO, "esfera", [0.1], "plomo")
	_q(l, "frente", "tabla", Vector3(0, -0.02, -0.52), NULO, "caja", [0.4, 0.16, 0.08], "hierro")
	_q(l, "ojo_*", "frente", Vector3(0.12, 0.03, -0.045), NULO, "cono", [0.05, 0.05, 0.03, 12], "ojo_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "tijera_*", "frente", Vector3(0.14, -0.05, -0.04), Vector3(0, -8, 0), "prisma", [0.09, 0.34, 0.02], "acero", Vector3(0, 0, -0.16), Vector3(-90, 0, 0))
	_q(l, "recorte", "frente", Vector3(-0.02, 0.02, -0.05), Vector3(20, 0, 8), "caja", [0.05, 0.3, 0.008], "papel", Vector3(0, -0.14, 0))
	_aro(l, "tabla", Vector3(0, 0.4, -0.1), 0.18)


## Tronco hueco que aprendió a escribir: tiene el pecho vacío con las letras encendidas adentro, y dos ramas que terminan en plumín.
static func _copista(l: Array) -> void:
	_q(l, "tronco", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.42, 0.34, 1.1, 14], "corteza", Vector3(0, 0.5, 0))
	for k in 5:
		_tramo(l, "raiz_%d" % k, "tronco", Vector3(sin(k * TAU / 5.0) * 0.28, 0.04, -cos(k * TAU / 5.0) * 0.28), Vector3(0, -72 * k, 0), 0.4, 0.16, 0.1, "corteza")
		_tramo(l, "raicilla_%d" % k, "raiz_%d" % k, Vector3(0, -0.36, 0), Vector3(30, 0, 0), 0.36, 0.1, 0.05, "corteza_seca")
	_q(l, "hueco", "tronco", Vector3(0, 0.52, -0.31), Vector3(4, 0, 0), "esfera", [0.2, 0.66], "hueco", NULO, NULO, Vector3(1, 1, 0.45))
	_q(l, "labio", "tronco", Vector3(0, 0.52, -0.36), Vector3(4, 0, 0), "toro", [0.19, 0.27], "corteza_seca", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.6))
	for k in 4:
		_q(l, "letra_%d" % k, "hueco", Vector3(-0.06 + 0.12 * (k % 2), 0.2 - 0.13 * k, -0.085), Vector3(0, 0, 20 * k), "caja", [0.07, 0.025, 0.02], "eco")
	_q(l, "copa", "tronco", Vector3(0, 1.02, 0), Vector3(-6, 0, 0), "cono", [0.34, 0.26, 0.56, 12], "corteza", Vector3(0, 0.24, 0))
	_q(l, "nudo_*", "copa", Vector3(0.12, 0.22, -0.26), NULO, "toro", [0.045, 0.09], "corteza_seca", NULO, Vector3(80, 0, 0))
	_q(l, "ojo_*", "nudo_*", NULO, NULO, "esfera", [0.05], "eco")
	_q(l, "boca", "copa", Vector3(0, 0.04, -0.31), Vector3(0, 0, 6), "caja", [0.22, 0.04, 0.05], "hueco")
	_q(l, "gajo_*", "copa", Vector3(0.16, 0.42, 0.04), Vector3(8, 0, -30), "cono", [0.07, 0.02, 0.56, 7], "corteza", Vector3(0, 0.24, 0))
	_q(l, "gajo_medio", "copa", Vector3(0, 0.46, 0.06), Vector3(14, 0, 6), "cono", [0.08, 0.02, 0.5, 7], "corteza_seca", Vector3(0, 0.22, 0))
	_q(l, "hoja_*0", "gajo_*", Vector3(0.02, 0.4, 0), Vector3(20, 30, -40), "caja", [0.24, 0.32, 0.012], "papel", Vector3(0.06, 0.08, 0))
	_q(l, "hoja_*1", "gajo_*", Vector3(-0.02, 0.24, -0.03), Vector3(-20, -20, 30), "caja", [0.2, 0.28, 0.012], "papel_viejo", Vector3(-0.04, 0.08, 0))
	_q(l, "hoja_medio", "gajo_medio", Vector3(0, 0.42, 0), Vector3(-10, 14, 12), "caja", [0.24, 0.3, 0.012], "papel", Vector3(0, 0.08, 0))
	_tramo(l, "rama_*", "tronco", Vector3(0.32, 0.86, -0.04), Vector3(22, 0, 34), 0.56, 0.1, 0.07, "corteza")
	_tramo(l, "antebrazo_*", "rama_*", Vector3(0, -0.52, 0), Vector3(40, 0, -30), 0.5, 0.075, 0.05, "corteza_seca")
	_q(l, "virola_*", "antebrazo_*", Vector3(0, -0.5, 0), NULO, "cono", [0.055, 0.065, 0.12, 10], "laton")
	_q(l, "plumin_*", "virola_*", Vector3(0, -0.05, 0), NULO, "cono", [0.004, 0.06, 0.34, 4], "acero", Vector3(0, -0.17, 0), NULO, Vector3(1, 1, 0.45))
	_q(l, "tinta_*", "plumin_*", Vector3(0, -0.29, 0), NULO, "esfera", [0.022, 0.08], "tinta")
	_q(l, "carbon", "tronco", Vector3(0, 0.14, -0.4), Vector3(10, 0, 0), "caja", [0.4, 0.36, 0.012], "carbonico", Vector3(0, -0.12, 0))
	_q(l, "copia", "carbon", Vector3(0.02, 0, -0.016), Vector3(3, 0, 3), "caja", [0.36, 0.32, 0.01], "papel", Vector3(0, -0.12, 0))
	_aro(l, "copa", Vector3(0, 1.0, 0), 0.24)


## Corneja de entierro: capa de cintas de luto, pico dorado y la cruz sin nombre apretada en una pata.
static func _corneja(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.74, 0.02), Vector3(-34, 0, 0), "esfera", [0.25, 0.74], "pluma_negra", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.02, -0.17), NULO, "esfera", [0.17, 0.5], "luto", NULO, NULO, Vector3(1, 1, 0.7))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.12, -0.2, 0.04), Vector3(20, 0, 4), 0.26, 0.08, 0.04, "pluma_negra")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.25, 0), Vector3(26, 0, -4), 0.3, 0.025, 0.02, "bronce")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.3, 0), Vector3(-12, 30 - 30 * k, 0), "cono", [0.02, 0.006, 0.17, 5], "bronce", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.28, -0.04), Vector3(10, 0, 0), "cono", [0.18, 0.13, 0.28, 12], "pluma_negra", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, -0.02), Vector3(24, 0, 0), "esfera", [0.155, 0.29], "pluma_negra", Vector3(0, 0.03, 0), NULO, Vector3(1, 1, 1.15))
	_q(l, "pico", "cabeza", Vector3(0, 0.02, -0.14), Vector3(-8, 0, 0), "cono", [0.065, 0.006, 0.34, 8], "oro", Vector3(0, 0, -0.16), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.03, -0.14), Vector3(-4, 0, 0), "cono", [0.045, 0.006, 0.26, 6], "oro", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.115, 0.06, -0.09), NULO, "esfera", [0.034], "ojo_rojo")
	_q(l, "cresta", "cabeza", Vector3(0, 0.14, 0.06), Vector3(48, 0, 0), "cono", [0.06, 0.005, 0.22, 5], "pluma_negra", Vector3(0, 0.09, 0))
	_q(l, "lazo", "cuello", Vector3(0, 0.06, -0.16), NULO, "esfera", [0.045], "pano_rojo")
	_q(l, "cinta_*", "lazo", Vector3(0.02, 0, -0.01), Vector3(26, 0, 16), "caja", [0.06, 0.34, 0.01], "pano_rojo", Vector3(0, -0.17, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.21, 0.18, 0.02), Vector3(10, 0, 9), "caja", [0.05, 0.56, 0.32], "pluma_negra", Vector3(0.01, -0.24, 0.04))
	for k in 3:
		_q(l, "remera_*%d" % k, "ala_*", Vector3(0.015, -0.4, -0.04 + 0.1 * k), Vector3(12 + 8 * k, 0, 2), "caja", [0.025, 0.4, 0.09], "luto", Vector3(0, -0.16, 0))
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(0, -0.28, 0.12), Vector3(66, -18 + 18 * k, 0), "caja", [0.1, 0.42, 0.02], "pluma_negra", Vector3(0, -0.2, 0))
	_q(l, "cruz", "cana_d0", Vector3(0, -0.24, -0.06), Vector3(20, 0, -12), "caja", [0.045, 0.62, 0.035], "roble_oscuro", Vector3(0, 0.12, 0))
	_q(l, "travesano", "cruz", Vector3(0, 0.26, 0), Vector3(0, 0, 4), "caja", [0.28, 0.045, 0.036], "roble_oscuro")
	_q(l, "chapa", "cruz", Vector3(0, 0.26, -0.025), NULO, "caja", [0.13, 0.07, 0.01], "laton")
	_aro(l, "cabeza", Vector3(0, 0.34, 0), 0.13)


## Escribano que firma a tientas: la venda, los dedos larguísimos y la pluma clavada en el brazo derecho, que usa de antebrazo.
static func _escribano(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.9, 0), NULO, "cono", [0.24, 0.2, 0.24, 12], "pano_verde")
	_tramo(l, "muslo_*", "cadera", Vector3(0.11, -0.06, 0), Vector3(8, 0, 3), 0.42, 0.1, 0.08, "pano_verde")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.41, 0), Vector3(-14, 0, -3), 0.4, 0.075, 0.055, "lino")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.4, -0.04), Vector3(6, 0, 0), "caja", [0.13, 0.1, 0.28], "cuero_negro")
	_q(l, "toga", "cadera", Vector3(0, 0.06, 0), NULO, "cono", [0.34, 0.23, 0.66, 14], "pano_verde", Vector3(0, -0.24, 0.02), NULO, Vector3(1, 1, 0.8))
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-20, 0, 0), "cono", [0.2, 0.26, 0.6, 12], "pano_verde", Vector3(0, 0.28, 0), NULO, Vector3(1.1, 1, 0.8))
	_q(l, "gorguera", "torso", Vector3(0, 0.58, 0), NULO, "cono", [0.16, 0.24, 0.1, 16], "papel")
	_q(l, "cuello", "torso", Vector3(0, 0.6, 0), Vector3(-8, 0, 0), "cono", [0.07, 0.06, 0.16, 10], "piel", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.14, -0.02), Vector3(14, 0, 0), "esfera", [0.13, 0.34], "piel", Vector3(0, 0.1, 0), NULO, Vector3(1, 1, 1.05))
	_q(l, "venda", "cabeza", Vector3(0, 0.12, 0), Vector3(4, 0, 0), "toro", [0.1, 0.15], "pano_rojo", NULO, NULO, Vector3(1, 1.7, 1.05))
	_q(l, "punta_venda_*", "venda", Vector3(0.03, 0, 0.14), Vector3(-24, 0, 10), "caja", [0.05, 0.34, 0.01], "pano_rojo", Vector3(0, -0.16, 0))
	_q(l, "lagrima_*", "cabeza", Vector3(0.05, 0.05, -0.125), NULO, "capsula", [0.012, 0.1], "tinta")
	_q(l, "boca", "cabeza", Vector3(0, -0.01, -0.115), NULO, "caja", [0.08, 0.012, 0.02], "tinta")
	_q(l, "mechon_*", "cabeza", Vector3(0.11, 0.1, 0.04), Vector3(0, 0, 8), "capsula", [0.04, 0.24], "pelo_claro", Vector3(0, -0.06, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.27, 0.52, 0), Vector3(28, 0, 14), 0.38, 0.09, 0.07, "pano_verde")
	_tramo(l, "antebrazo_i", "brazo_i", Vector3(0, -0.37, 0), Vector3(46, 0, 6), 0.4, 0.075, 0.045, "lino")
	_q(l, "palma", "antebrazo_i", Vector3(0, -0.42, 0), NULO, "caja", [0.1, 0.1, 0.05], "piel")
	for k in 4:
		_q(l, "dedo_%d" % k, "palma", Vector3(-0.04 + 0.027 * k, -0.04, 0), Vector3(-10 + 4 * k, 0, -8 + 5 * k), "cono", [0.004, 0.014, 0.28, 5], "tinta", Vector3(0, -0.13, 0))
	_tramo(l, "antebrazo_d", "brazo_d", Vector3(0, -0.37, 0), Vector3(40, 0, -6), 0.24, 0.08, 0.06, "lino")
	_q(l, "herida", "antebrazo_d", Vector3(0, -0.22, 0), NULO, "toro", [0.04, 0.08], "lacre")
	_q(l, "canon", "antebrazo_d", Vector3(0, -0.2, 0), NULO, "cono", [0.006, 0.03, 0.6, 6], "hueso", Vector3(0, -0.26, 0))
	_q(l, "barba_*", "canon", Vector3(0.015, 0.02, 0), Vector3(0, 0, -160), "caja", [0.09, 0.5, 0.012], "pluma_clara", Vector3(0.03, -0.24, 0))
	_q(l, "tablilla", "cadera", Vector3(-0.2, 0.0, -0.2), Vector3(8, 16, 4), "caja", [0.26, 0.34, 0.025], "pino", Vector3(0, -0.12, 0))
	_q(l, "firma", "tablilla", Vector3(0, -0.12, -0.018), NULO, "caja", [0.22, 0.28, 0.01], "papel")
	_q(l, "tintero", "cadera", Vector3(0.24, -0.04, -0.12), NULO, "cono", [0.06, 0.045, 0.11, 10], "tinta_verde")
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.13)


## Galgo cosido: el lomo es una bobina con los topes dorados y cuando corre se desenrolla. Las patas son hebras trenzadas.
static func _galgo(l: Array) -> void:
	_q(l, "bobina", "raiz", Vector3(0, 0.76, 0.02), NULO, "cono", [0.16, 0.16, 0.5, 16], "hilo", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "vuelta_%d" % k, "bobina", Vector3(0, 0, -0.2 + 0.1 * k), Vector3(6, 4, 0), "toro", [0.145, 0.185 + 0.012 * (k % 2)], "hilo", NULO, Vector3(90, 0, 0))
	_q(l, "tope_0", "bobina", Vector3(0, 0, -0.27), NULO, "cono", [0.22, 0.22, 0.045, 18], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "tope_1", "bobina", Vector3(0, 0, 0.27), NULO, "cono", [0.22, 0.22, 0.045, 18], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "bobina", Vector3(0, -0.03, -0.34), NULO, "esfera", [0.17, 0.46], "luto", NULO, NULO, Vector3(0.85, 1, 1))
	_q(l, "anca", "bobina", Vector3(0, 0.0, 0.36), NULO, "esfera", [0.15, 0.36], "luto", NULO, NULO, Vector3(0.9, 1, 1.1))
	_tramo(l, "pata_*0", "pecho", Vector3(0.09, -0.08, 0), Vector3(-10, 0, 2), 0.34, 0.06, 0.03, "luto")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.33, 0), Vector3(14, 0, -2), 0.34, 0.028, 0.02, "hilo_claro")
	_tramo(l, "pata_*1", "anca", Vector3(0.09, -0.04, 0), Vector3(24, 0, 2), 0.36, 0.08, 0.035, "luto")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.35, 0), Vector3(-52, 0, 0), 0.24, 0.03, 0.022, "hilo_claro")
	_tramo(l, "garron_*", "cana_*1", Vector3(0, -0.23, 0), Vector3(34, 0, 0), 0.2, 0.022, 0.018, "hilo_claro")
	_q(l, "pie_*0", "cana_*0", Vector3(0, -0.35, -0.03), Vector3(-4, 0, 0), "caja", [0.06, 0.045, 0.12], "cuero_negro")
	_q(l, "pie_*1", "garron_*", Vector3(0, -0.2, -0.03), Vector3(-6, 0, 0), "caja", [0.06, 0.045, 0.12], "cuero_negro")
	_q(l, "cuello", "pecho", Vector3(0, 0.12, -0.08), Vector3(-46, 0, 0), "cono", [0.1, 0.06, 0.4, 10], "luto", Vector3(0, 0.17, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.2, 0), NULO, "toro", [0.07, 0.1], "laton")
	_q(l, "cabeza", "cuello", Vector3(0, 0.36, 0), Vector3(34, 0, 0), "cono", [0.085, 0.03, 0.4, 10], "luto", Vector3(0, 0.01, -0.13), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.04, -0.06), Vector3(-4, 0, 0), "cono", [0.045, 0.015, 0.24, 8], "luto", Vector3(0, 0, -0.11), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.062, 0.05, -0.08), NULO, "esfera", [0.024], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.05, 0.07, 0.03), Vector3(56, 0, -26), "cono", [0.035, 0.004, 0.2, 5], "luto", Vector3(0, 0.08, 0))
	_q(l, "aguja", "cabeza", Vector3(0.02, -0.01, -0.3), Vector3(0, 0, 78), "cono", [0.012, 0.003, 0.4, 5], "acero")
	for k in 4:
		_tramo(l, "cola_%d" % k, "anca" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.06, 0.13) if k == 0 else Vector3(0, -0.2, 0), Vector3(-58, 0, 0) if k == 0 else Vector3(-10 - 6 * k, 0, 0), 0.22, 0.028 - 0.005 * k, 0.022 - 0.005 * k, "hilo")
	_aro(l, "cabeza", Vector3(0, 0.34, -0.06), 0.12)


## Grillo de clavicordio: el teclado en el lomo, un caballete de cuerdas y las patas de atrás, que son las que saben la contraseña.
static func _grillo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.56, 0.06), Vector3(-6, 0, 0), "esfera", [0.24, 0.42], "quitina_verde", NULO, NULO, Vector3(0.95, 1, 2.0))
	_q(l, "torax", "cuerpo", Vector3(0, 0.03, -0.4), NULO, "cono", [0.24, 0.2, 0.3, 14], "quitina_verde", NULO, Vector3(-90, 0, 0))
	_q(l, "cabeza", "torax", Vector3(0, 0.01, -0.22), NULO, "esfera", [0.19, 0.4], "quitina", NULO, NULO, Vector3(1, 1, 0.8))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.07, -0.06), NULO, "esfera", [0.06], "ojo")
	_q(l, "palpo_*", "cabeza", Vector3(0.06, -0.16, -0.08), Vector3(20, 0, 10), "cono", [0.008, 0.03, 0.16, 6], "quitina_verde", Vector3(0, -0.06, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.06, 0.16, -0.08), Vector3(-30, 0, -22), "cono", [0.016, 0.005, 0.6, 5], "laton", Vector3(0, 0.29, 0))
	_q(l, "mueble", "cuerpo", Vector3(0, 0.21, 0.08), Vector3(10, 0, 0), "caja", [0.46, 0.08, 0.78], "roble_oscuro")
	for k in 7:
		_q(l, "tecla_%d" % k, "mueble", Vector3(0, 0.05, -0.32 + 0.1 * k), NULO, "caja", [0.4, 0.035, 0.085], "hueso")
	for k in 5:
		_q(l, "sostenido_%d" % k, "mueble", Vector3(0.09, 0.085, [-0.27, -0.17, 0.03, 0.13, 0.23][k]), NULO, "caja", [0.2, 0.04, 0.04], "tinta")
	_q(l, "rasquido_*", "mueble", Vector3(0.24, 0.08, 0.02), Vector3(0, 0, 16), "caja", [0.02, 0.14, 0.7], "ala")
	_q(l, "abdomen", "cuerpo", Vector3(0, 0, 0.42), Vector3(8, 0, 0), "cono", [0.17, 0.05, 0.36, 12], "quitina", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "llave", "abdomen", Vector3(0, 0, 0.26), NULO, "cono", [0.02, 0.02, 0.26, 8], "laton", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "paleton", "llave", Vector3(0, -0.05, 0.18), NULO, "caja", [0.03, 0.12, 0.08], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "torax" if k == 0 else "cuerpo", Vector3(0.18, -0.08, -0.02 - 0.06 * k), Vector3(24 - 34 * k, 0, 48), 0.32, 0.04, 0.026, "quitina_verde")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.31, 0), Vector3(0, 0, -54), 0.32, 0.026, 0.012, "quitina")
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.2, 0.0, 0.2), Vector3(-140, 0, 10), 0.6, 0.1, 0.045, "lacre")
	_tramo(l, "tibia_*", "muslo_*", Vector3(0, -0.59, 0), Vector3(156, 0, 0), 1.0, 0.04, 0.02, "quitina")
	_q(l, "espuela_*", "tibia_*", Vector3(0, -0.98, 0), Vector3(40, 0, 0), "cono", [0.004, 0.03, 0.2, 5], "laton", Vector3(0, -0.06, 0))
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.16)


## Lechuza de archivo: dos carpetas por alas, los renglones del acta en el pecho y unos quevedos de latón que nunca se saca.
static func _lechuza(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.25, 0), Vector3(-12, 0, 0), "esfera", [0.24, 0.66], "pluma", NULO, NULO, Vector3(1, 1, 0.95))
	_q(l, "acta", "cuerpo", Vector3(0, -0.04, -0.2), Vector3(-4, 0, 0), "caja", [0.26, 0.42, 0.03], "papel")
	for k in 4:
		_q(l, "renglon_%d" % k, "acta", Vector3(-0.02 * (k % 2), 0.13 - 0.08 * k, -0.018), NULO, "caja", [0.2 - 0.05 * (k % 2), 0.016, 0.01], "tinta")
	_q(l, "sello", "acta", Vector3(0.07, -0.17, -0.02), NULO, "cono", [0.045, 0.045, 0.02, 12], "lacre", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.36, -0.03), Vector3(12, 0, 0), "esfera", [0.24, 0.4], "pluma", Vector3(0, 0.06, 0), NULO, Vector3(1.05, 1, 0.9))
	_q(l, "disco_*", "cabeza", Vector3(0.1, 0.07, -0.18), Vector3(0, 14, 0), "cono", [0.125, 0.1, 0.06, 16], "pluma_clara", NULO, Vector3(90, 0, 0))
	_q(l, "quevedo_*", "disco_*", Vector3(0, 0, -0.04), NULO, "toro", [0.07, 0.092], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "disco_*", Vector3(0, 0, -0.03), NULO, "cono", [0.068, 0.068, 0.02, 14], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.012), NULO, "cono", [0.026, 0.026, 0.012, 10], "tinta", NULO, Vector3(90, 0, 0))
	_q(l, "puente", "cabeza", Vector3(0, 0.08, -0.23), NULO, "caja", [0.08, 0.016, 0.03], "laton")
	_q(l, "pico", "cabeza", Vector3(0, 0.0, -0.22), Vector3(-30, 0, 0), "cono", [0.004, 0.04, 0.13, 6], "oro", Vector3(0, -0.05, 0))
	_q(l, "penacho_*", "cabeza", Vector3(0.13, 0.2, -0.04), Vector3(-10, 0, -28), "cono", [0.05, 0.004, 0.2, 5], "pluma", Vector3(0, 0.08, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.2, 0.18, 0.02), Vector3(0, 0, 8), "caja", [0.46, 0.03, 0.42], "sobre", Vector3(0.24, 0, 0.06))
	_q(l, "mano_*", "ala_*", Vector3(0.46, 0, 0), Vector3(0, -8, -14), "caja", [0.4, 0.025, 0.36], "papel_viejo", Vector3(0.2, 0, 0.08))
	_q(l, "pestana_*", "ala_*", Vector3(0.3, 0.02, -0.16), NULO, "caja", [0.14, 0.02, 0.08], "lacre")
	_q(l, "folio_*", "mano_*", Vector3(0.08, -0.02, 0.2), Vector3(6, 4, 0), "caja", [0.36, 0.012, 0.3], "papel", Vector3(0.1, 0, 0.06))
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(0, -0.26, 0.12), Vector3(50, -20 + 20 * k, 0), "caja", [0.11, 0.36, 0.015], "pluma_clara", Vector3(0, -0.16, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.24, -0.02), Vector3(30, 0, 0), 0.2, 0.06, 0.04, "pluma_clara")
	_q(l, "garra_*0", "pata_*0", Vector3(0, -0.21, 0), Vector3(-20, 14, 0), "cono", [0.003, 0.022, 0.17, 5], "hierro", Vector3(0, -0.06, -0.03), Vector3(20, 0, 0))
	_q(l, "garra_*1", "pata_*0", Vector3(0, -0.21, 0), Vector3(-20, -20, 0), "cono", [0.003, 0.022, 0.17, 5], "hierro", Vector3(0, -0.06, -0.03), Vector3(20, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.15)


## Liebre de papel plegado: cada músculo es un doblez, y en las orejas lleva cosida la ruta del correo con hilo colorado.
static func _liebre(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, 0.06), Vector3(10, 0, 0), "prisma", [0.34, 0.34, 0.62], "papel")
	_q(l, "panza", "cuerpo", Vector3(0, -0.2, 0), NULO, "prisma", [0.32, 0.14, 0.56], "papel_viejo", NULO, Vector3(180, 0, 0))
	_q(l, "anca", "cuerpo", Vector3(0, 0.0, 0.26), Vector3(-20, 0, 0), "prisma", [0.38, 0.38, 0.3], "papel")
	_q(l, "doblez_*", "cuerpo", Vector3(0.09, 0.02, 0), Vector3(0, 0, 26), "caja", [0.006, 0.3, 0.6], "tinta", Vector3(0, 0, 0))
	_q(l, "cola", "anca", Vector3(0, -0.02, 0.19), Vector3(30, 0, 45), "caja", [0.11, 0.11, 0.11], "papel")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.28), Vector3(-34, 0, 0), "cono", [0.12, 0.07, 0.26, 4], "papel", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.22, 0), Vector3(24, 0, 0), "cono", [0.13, 0.03, 0.32, 4], "papel", Vector3(0, 0.02, -0.08), Vector3(-90, 45, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0.02, -0.24), NULO, "esfera", [0.028], "lacre")
	_q(l, "ojo_*", "cabeza", Vector3(0.068, 0.06, -0.06), NULO, "esfera", [0.028], "ojo")
	_q(l, "bigote_*", "cabeza", Vector3(0.03, 0.0, -0.2), Vector3(0, 20, 8), "caja", [0.18, 0.004, 0.006], "tinta", Vector3(0.09, 0, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.05, 0.08, 0.03), Vector3(26, 0, -14), "caja", [0.1, 0.36, 0.014], "lacre", Vector3(0, 0.17, 0))
	_q(l, "punta_*", "oreja_*", Vector3(0, 0.35, 0), Vector3(-24, 0, 0), "prisma", [0.1, 0.18, 0.014], "lacre", Vector3(0, 0.08, 0))
	for k in 3:
		_q(l, "ruta_*%d" % k, "oreja_*", Vector3(-0.02 + 0.02 * (k % 2), 0.07 + 0.09 * k, -0.01), Vector3(0, 0, 30 - 50 * (k % 2)), "caja", [0.012, 0.09, 0.008], "hilo_claro")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.09, -0.12, -0.22), Vector3(-6, 0, 2), 0.18, 0.05, 0.03, "papel")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.17, 0), Vector3(6, 0, 0), 0.16, 0.03, 0.02, "papel_viejo")
	_tramo(l, "pata_*1", "anca", Vector3(0.14, -0.02, 0.0), Vector3(60, 0, 4), 0.28, 0.09, 0.05, "papel")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.27, 0), Vector3(-104, 0, 0), 0.26, 0.05, 0.03, "papel_viejo")
	_q(l, "pie_*1", "cana_*1", Vector3(0, -0.25, 0), Vector3(54, 0, 0), "caja", [0.08, 0.035, 0.3], "papel", Vector3(0, 0, -0.1))
	_q(l, "talon_*", "pie_*1", Vector3(0, 0.01, 0.05), NULO, "cono", [0.035, 0.035, 0.09, 10], "lacre", NULO, Vector3(0, 0, 90))
	_q(l, "silbato", "cuello", Vector3(0, 0.02, -0.11), Vector3(20, 0, 0), "capsula", [0.022, 0.1], "laton", NULO, Vector3(0, 0, 90))
	_aro(l, "cabeza", Vector3(0, 0.5, 0.12), 0.11)


## Una prensa de tipos con piernas: la quijada de arriba baja con el tornillo y los dientes son letras de plomo, al revés.
static func _mordaza(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.62, 0.06), NULO, "caja", [0.6, 0.16, 0.42], "hierro")
	_tramo(l, "muslo_*", "cadera", Vector3(0.22, -0.04, 0), Vector3(16, 0, 4), 0.28, 0.14, 0.11, "hierro")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.27, 0), Vector3(-26, 0, -4), 0.24, 0.1, 0.12, "roble_oscuro")
	_q(l, "zapata_*", "pierna_*", Vector3(0, -0.23, -0.05), Vector3(10, 0, 0), "caja", [0.24, 0.1, 0.38], "plomo")
	_q(l, "quijada", "cadera", Vector3(0, 0.08, -0.02), Vector3(-6, 0, 0), "caja", [0.72, 0.2, 0.78], "hierro", Vector3(0, 0.1, -0.08))
	_q(l, "lengua", "quijada", Vector3(0, 0.22, -0.1), Vector3(4, 0, 0), "caja", [0.44, 0.03, 0.62], "papel")
	_q(l, "fecha", "lengua", Vector3(0.02, 0.018, -0.14), Vector3(0, 180, 0), "caja", [0.3, 0.008, 0.08], "tinta")
	_q(l, "columna_*", "quijada", Vector3(0.31, 0.2, 0.24), NULO, "cono", [0.055, 0.045, 0.8, 10], "acero", Vector3(0, 0.36, 0))
	_q(l, "puente", "quijada", Vector3(0, 0.94, 0.24), NULO, "caja", [0.8, 0.14, 0.22], "hierro")
	_q(l, "tornillo", "puente", Vector3(0, -0.02, 0), NULO, "cono", [0.07, 0.07, 0.56, 12], "acero", Vector3(0, 0.02, 0))
	_q(l, "volante", "tornillo", Vector3(0, 0.3, 0), NULO, "toro", [0.24, 0.29], "laton")
	_q(l, "cruceta", "volante", NULO, NULO, "caja", [0.52, 0.04, 0.06], "laton")
	_q(l, "manija", "volante", Vector3(0.26, 0.09, 0), NULO, "cono", [0.03, 0.04, 0.16, 8], "roble")
	_q(l, "paladar", "quijada", Vector3(0, 0.6, 0.26), Vector3(8, 0, 0), "caja", [0.72, 0.18, 0.78], "hierro", Vector3(0, 0, -0.32))
	_q(l, "rama", "paladar", Vector3(0, -0.1, -0.32), NULO, "caja", [0.64, 0.03, 0.7], "roble")
	for k in 6:
		_q(l, "diente_%d" % k, "paladar", Vector3(-0.275 + 0.11 * k, -0.1, -0.66), Vector3(6, 0, 0), "caja", [0.085, 0.17, 0.09], "plomo", Vector3(0, -0.07, 0))
		_q(l, "tipo_%d" % k, "quijada", Vector3(-0.275 + 0.11 * k, 0.2, -0.42), Vector3(-6, 0, 0), "caja", [0.085, 0.15, 0.09], "plomo", Vector3(0, 0.06, 0))
	_q(l, "ojo_*", "paladar", Vector3(0.22, 0.04, -0.71), NULO, "cono", [0.065, 0.065, 0.05, 12], "ojo_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "ceja_*", "paladar", Vector3(0.22, 0.11, -0.7), Vector3(0, 0, 14), "caja", [0.2, 0.04, 0.1], "hierro")
	_q(l, "rodillo", "paladar", Vector3(0, 0.13, -0.3), NULO, "cono", [0.07, 0.07, 0.66, 14], "tinta", NULO, Vector3(0, 0, 90))
	_q(l, "caja_tipos", "cadera", Vector3(0, 0.0, 0.3), Vector3(-12, 0, 0), "caja", [0.56, 0.3, 0.14], "pino")
	_aro(l, "volante", Vector3(0, 0.26, 0), 0.2)


## El Notario del Silencio: careta de oro sin boca, toga de folios, dos brazos para tachar y dos más finos que dan vuelta las hojas.
static func _notario(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.0, 0), NULO, "cono", [0.26, 0.22, 0.24, 14], "luto")
	_q(l, "toga", "cadera", Vector3(0, 0.02, 0), NULO, "cono", [0.5, 0.25, 0.98, 18], "luto", Vector3(0, -0.48, 0.03), NULO, Vector3(1, 1, 0.86))
	for k in 6:
		_q(l, "folio_%d" % k, "cadera", Vector3(0, -0.06, 0.02), Vector3(0, -75 + 30 * k, 0), "caja", [0.2, 0.62 + 0.06 * (k % 2), 0.012], ["papel", "papel_viejo"][k % 2], Vector3(0, -0.36, -0.36), Vector3(-17, 0, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-6, 0, 0), "cono", [0.2, 0.3, 0.72, 14], "luto", Vector3(0, 0.34, 0), NULO, Vector3(1.12, 1, 0.78))
	_q(l, "estola_*", "torso", Vector3(0.12, 0.62, -0.17), Vector3(-6, 0, -3), "caja", [0.1, 0.94, 0.02], "lacre_hondo", Vector3(0, -0.42, -0.03))
	_q(l, "hombrera_*", "torso", Vector3(0.32, 0.66, 0), Vector3(0, 0, -18), "esfera", [0.17, 0.2], "papel_viejo")
	_q(l, "cuello", "torso", Vector3(0, 0.7, 0), NULO, "cono", [0.18, 0.1, 0.18, 12], "papel", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.14, -0.01), Vector3(6, 0, 0), "esfera", [0.16, 0.42], "luto", Vector3(0, 0.14, 0))
	_q(l, "careta", "cabeza", Vector3(0, 0.13, -0.08), NULO, "esfera", [0.14, 0.38], "oro", NULO, NULO, Vector3(1, 1, 0.62))
	_q(l, "nariz", "careta", Vector3(0, -0.01, -0.09), Vector3(-10, 0, 0), "prisma", [0.05, 0.14, 0.05], "oro")
	_q(l, "ojo_*", "careta", Vector3(0.055, 0.04, -0.08), Vector3(0, 0, -10), "caja", [0.06, 0.02, 0.03], "eco")
	for k in 3:
		_q(l, "puntada_%d" % k, "careta", Vector3(-0.045 + 0.045 * k, -0.1, -0.072), Vector3(0, 0, 14), "caja", [0.01, 0.06, 0.02], "hilo")
	_q(l, "birrete", "cabeza", Vector3(0, 0.34, 0.01), Vector3(-6, 0, 0), "caja", [0.42, 0.035, 0.42], "luto", NULO, Vector3(0, 45, 0))
	_q(l, "halo", "cabeza", Vector3(0, 0.16, 0.16), NULO, "toro", [0.33, 0.36], "eco", NULO, Vector3(90, 0, 0))
	for k in 7:
		_q(l, "nombre_%d" % k, "halo", Vector3(sin(k * TAU / 7.0) * 0.36, cos(k * TAU / 7.0) * 0.36, 0), Vector3(0, 0, -51.4 * k), "caja", [0.13, 0.17, 0.01], "papel")
	_tramo(l, "brazo_*", "torso", Vector3(0.34, 0.6, 0), Vector3(16, 0, 16), 0.46, 0.1, 0.08, "luto")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.45, 0), Vector3(44, 0, -8), 0.42, 0.11, 0.05, "luto")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.44, 0), NULO, "caja", [0.09, 0.12, 0.05], "hueso")
	_q(l, "pluma", "mano_d", Vector3(0, -0.04, -0.02), Vector3(50, 0, 0), "cono", [0.004, 0.02, 0.6, 6], "tinta", Vector3(0, -0.1, 0))
	_q(l, "barba", "pluma", Vector3(0, 0.02, 0.02), NULO, "caja", [0.015, 0.4, 0.12], "pluma_negra", Vector3(0, 0.1, 0.03))
	_tramo(l, "bracito_*", "torso", Vector3(0.2, 0.36, -0.1), Vector3(40, 0, -4), 0.3, 0.05, 0.035, "hueso")
	_tramo(l, "manita_*", "bracito_*", Vector3(0, -0.29, 0), Vector3(46, 0, -22), 0.24, 0.035, 0.02, "hueso")
	_q(l, "padron", "torso", Vector3(0, 0.18, -0.46), Vector3(34, 0, 0), "caja", [0.5, 0.06, 0.34], "cuero")
	_q(l, "paginas", "padron", Vector3(0, 0.04, 0), NULO, "caja", [0.46, 0.04, 0.3], "papel")
	_q(l, "tachon", "paginas", Vector3(0.04, 0.022, 0.02), Vector3(0, 12, 0), "caja", [0.32, 0.01, 0.03], "tinta")
	_aro(l, "cabeza", Vector3(0, 0.66, 0.1), 0.22)


## Panalero: la colmena lo eligió. Carga el panal de mimbre a la espalda y las celdas ya le ganaron el pecho y el puño.
static func _panalero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.82, 0), NULO, "cono", [0.26, 0.24, 0.24, 12], "pano_pardo")
	_tramo(l, "muslo_*", "cadera", Vector3(0.15, -0.06, 0), Vector3(10, 0, 4), 0.38, 0.13, 0.1, "pano_pardo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.37, 0), Vector3(-16, 0, -4), 0.34, 0.1, 0.085, "cuero")
	_q(l, "bota_*", "pierna_*", Vector3(0, -0.33, -0.05), Vector3(6, 0, 0), "caja", [0.18, 0.13, 0.32], "cuero_negro")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-22, 0, 0), "cono", [0.26, 0.36, 0.66, 14], "cera", Vector3(0, 0.3, 0), NULO, Vector3(1.05, 1, 0.85))
	for k in 7:
		_q(l, "celda_%d" % k, "torso", Vector3(0.0 if k == 0 else sin(k * TAU / 6.0) * 0.17, 0.34 if k == 0 else 0.34 + cos(k * TAU / 6.0) * 0.17, -0.27), Vector3(-6, 0, 0), "cono", [0.09, 0.09, 0.07, 6], ["miel_viva", "miel", "hueco"][k % 3], NULO, Vector3(90, 0, 0))
	_q(l, "colmena", "torso", Vector3(0, 0.26, 0.24), Vector3(20, 0, 0), "cono", [0.36, 0.3, 0.44, 16], "mimbre", Vector3(0, 0.16, 0.12))
	_q(l, "cupula", "colmena", Vector3(0, 0.38, 0.12), NULO, "esfera", [0.3, 0.5], "mimbre")
	for k in 3:
		_q(l, "rodete_%d" % k, "colmena", Vector3(0, 0.02 + 0.16 * k, 0.12), NULO, "toro", [0.31 - 0.02 * k, 0.38 - 0.02 * k], "mimbre")
	_q(l, "piquera", "colmena", Vector3(0, 0.12, 0.46), NULO, "esfera", [0.09, 0.12], "hueco", NULO, NULO, Vector3(1, 1, 0.6))
	_q(l, "correa_*", "torso", Vector3(0.2, 0.36, -0.2), Vector3(-6, 0, 4), "caja", [0.06, 0.5, 0.03], "cuero_negro", Vector3(0, 0, -0.03))
	_q(l, "cabeza", "torso", Vector3(0, 0.66, -0.06), Vector3(20, 0, 0), "esfera", [0.16, 0.34], "cera", Vector3(0, 0.08, 0))
	_q(l, "sombrero", "cabeza", Vector3(0, 0.2, 0), NULO, "cono", [0.36, 0.34, 0.03, 20], "mimbre")
	_q(l, "copa", "sombrero", Vector3(0, 0.08, 0), NULO, "cono", [0.17, 0.13, 0.16, 14], "mimbre")
	_q(l, "velo", "sombrero", Vector3(0, -0.02, 0), NULO, "cono", [0.25, 0.31, 0.34, 16], "tul", Vector3(0, -0.15, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.06, 0.1, -0.14), NULO, "cono", [0.038, 0.038, 0.03, 6], "miel_viva", NULO, Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.38, 0.54, 0), Vector3(18, 0, 14), 0.4, 0.12, 0.1, "pano_pardo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.39, 0), Vector3(40, 0, -10), 0.34, 0.1, 0.12, "cera")
	_q(l, "puno_d", "antebrazo_d", Vector3(0, -0.42, 0), NULO, "cono", [0.21, 0.19, 0.26, 6], "cera")
	_q(l, "alveolo", "puno_d", Vector3(0, -0.13, 0), NULO, "cono", [0.15, 0.15, 0.03, 6], "miel")
	_q(l, "guante", "antebrazo_i", Vector3(0, -0.38, 0), NULO, "caja", [0.15, 0.17, 0.12], "cuero")
	_q(l, "ahumador", "guante", Vector3(0, -0.14, -0.04), Vector3(-40, 0, 0), "cono", [0.1, 0.1, 0.22, 12], "plomo")
	_q(l, "pico_humo", "ahumador", Vector3(0, 0.1, 0), Vector3(-30, 0, 0), "cono", [0.09, 0.03, 0.18, 10], "plomo", Vector3(0, 0.08, 0))
	_aro(l, "cabeza", Vector3(0, 0.56, 0), 0.2)


## Polilla que come márgenes: las alas son hojas con la raya colorada y la panza, un bloque de palabras apretadas.
static func _polilla(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, 0), Vector3(-30, 0, 0), "esfera", [0.13, 0.32], "pelusa", NULO, NULO, Vector3(1, 1, 1))
	_q(l, "gola", "cuerpo", Vector3(0, 0.13, -0.02), NULO, "toro", [0.07, 0.17], "pelo_claro")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.22, -0.02), Vector3(26, 0, 0), "esfera", [0.1, 0.18], "pelusa")
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.02, -0.05), NULO, "esfera", [0.045], "ojo_rojo")
	_q(l, "trompa", "cabeza", Vector3(0, -0.06, -0.07), Vector3(30, 0, 0), "cono", [0.006, 0.018, 0.22, 6], "tinta", Vector3(0, -0.09, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.04, 0.07, -0.03), Vector3(-34, 0, -30), "cono", [0.012, 0.005, 0.32, 5], "pelusa", Vector3(0, 0.15, 0))
	_q(l, "peine_*", "antena_*", Vector3(0, 0.18, 0), NULO, "caja", [0.09, 0.22, 0.008], "pelo_claro")
	for k in 4:
		_q(l, "bloque_%d" % k, "cuerpo" if k == 0 else "bloque_%d" % (k - 1), Vector3(0, -0.14 if k == 0 else -0.12, 0), Vector3(-6, 0, 0), "caja", [0.2 - 0.03 * k, 0.12, 0.18 - 0.03 * k], "papel_viejo", Vector3(0, -0.05, 0))
		_q(l, "palabras_%d" % k, "bloque_%d" % k, Vector3(0, -0.05, 0), Vector3(0, 0, 0), "caja", [0.206 - 0.03 * k, 0.05, 0.186 - 0.03 * k], "tinta")
	_q(l, "ala_*", "cuerpo", Vector3(0.08, 0.08, 0.06), Vector3(24, -12, 14), "caja", [0.66, 0.5, 0.01], "papel", Vector3(0.34, 0.14, 0))
	_q(l, "raya_*", "ala_*", Vector3(0.12, 0.14, 0), NULO, "caja", [0.014, 0.5, 0.014], "lacre")
	_q(l, "ocelo_*", "ala_*", Vector3(0.44, 0.2, 0), NULO, "cono", [0.09, 0.09, 0.016, 14], "tinta", NULO, Vector3(90, 0, 0))
	_q(l, "brillo_*", "ocelo_*", NULO, NULO, "cono", [0.035, 0.035, 0.024, 10], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "mordida_*", "ala_*", Vector3(0.66, 0.3, 0), Vector3(0, 0, 30), "caja", [0.12, 0.12, 0.012], "papel_viejo")
	_q(l, "alita_*", "cuerpo", Vector3(0.07, -0.04, 0.07), Vector3(14, -20, -18), "caja", [0.42, 0.38, 0.01], "papel_viejo", Vector3(0.21, -0.12, 0))
	_q(l, "margen_*", "alita_*", Vector3(0.1, -0.12, 0), NULO, "caja", [0.012, 0.38, 0.014], "lacre")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.06, 0.02 - 0.08 * k, -0.09), Vector3(50 - 20 * k, 0, 20), 0.22, 0.016, 0.006, "pelusa")
	_aro(l, "cabeza", Vector3(0, 0.26, 0), 0.11)


## Sabueso de lacre: la trompa termina en un sello, las orejas son solapas de sobre y la cera le chorrea por el lomo.
static func _rastreador(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.58, 0.04), NULO, "capsula", [0.18, 0.8], "lacre", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.12))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.02, -0.26), NULO, "esfera", [0.21, 0.46], "lacre")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.12, -0.08, -0.26 + 0.52 * k), Vector3(-8 + 24 * k, 0, 2), 0.28, 0.08, 0.05, "lacre_hondo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.27, 0), Vector3(12 - 30 * k, 0, -2), 0.22, 0.05, 0.04, "lacre")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.21, -0.03), Vector3(-4 + 6 * k, 0, 0), "esfera", [0.065, 0.08], "lacre_hondo", NULO, NULO, Vector3(1, 1, 1.3))
	for k in 5:
		_q(l, "chorro_%d" % k, "cuerpo", Vector3([-0.13, 0.14, -0.15, 0.12, 0.0][k], 0.08, -0.24 + 0.13 * k), Vector3(0, 0, [-12, 14, -16, 12, 0][k]), "capsula", [0.05, 0.22 + 0.05 * (k % 3)], "lacre_hondo", Vector3(0, -0.03 if k < 4 else 0.06, 0))
	_q(l, "pabilo", "cuerpo", Vector3(0, 0.19, 0.2), Vector3(16, 0, 0), "cono", [0.016, 0.012, 0.14, 6], "tinta", Vector3(0, 0.05, 0))
	_q(l, "llamita", "pabilo", Vector3(0, 0.15, 0), NULO, "esfera", [0.04, 0.13], "brasa")
	_q(l, "cuello", "pecho", Vector3(0, 0.1, -0.08), Vector3(-52, 0, 0), "cono", [0.16, 0.12, 0.3, 12], "lacre", Vector3(0, 0.12, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.13, 0), NULO, "toro", [0.12, 0.16], "cuero_negro")
	_q(l, "chapa", "collar", Vector3(0, -0.02, -0.15), Vector3(50, 0, 0), "cono", [0.05, 0.05, 0.015, 12], "laton", Vector3(0, 0, 0), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.28, 0), Vector3(34, 0, 0), "esfera", [0.15, 0.28], "lacre", Vector3(0, 0.02, -0.02), NULO, Vector3(1, 1, 1.05))
	_q(l, "trompa", "cabeza", Vector3(0, -0.02, -0.12), Vector3(-4, 0, 0), "cono", [0.1, 0.075, 0.24, 12], "lacre", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "sello_nariz", "trompa", Vector3(0, 0.01, -0.22), NULO, "cono", [0.08, 0.09, 0.04, 14], "laton", NULO, Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.08, -0.08), Vector3(-10, 0, 0), "caja", [0.13, 0.04, 0.22], "lacre_hondo", Vector3(0, 0, -0.09))
	_q(l, "colmillo_*", "mandibula", Vector3(0.045, 0.01, -0.17), NULO, "cono", [0.016, 0.003, 0.08, 5], "hueso", Vector3(0, 0.03, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.06, -0.11), NULO, "esfera", [0.034], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.09, 0.0), Vector3(4, 0, 18), "caja", [0.03, 0.3, 0.18], "sobre", Vector3(0.01, -0.13, 0))
	_q(l, "solapa_*", "oreja_*", Vector3(0.012, -0.27, 0), Vector3(0, 0, 0), "prisma", [0.18, 0.12, 0.03], "papel", Vector3(0, -0.05, 0), Vector3(180, 90, 0))
	_tramo(l, "cola_0", "cuerpo", Vector3(0, 0.04, 0.4), Vector3(-128, 0, 0), 0.26, 0.05, 0.035, "lacre")
	_tramo(l, "cola_1", "cola_0", Vector3(0, -0.25, 0), Vector3(-20, 0, 0), 0.22, 0.035, 0.012, "lacre_hondo")
	_aro(l, "cabeza", Vector3(0, 0.3, 0), 0.13)


## Rueda de diligencia con cara en la maza: le quedó medio eje de cada lado, con el farol de camino y las riendas cortadas.
static func _rueda(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 0.86, 0), NULO, "cono", [0.07, 0.07, 0.72, 12], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "llanta", "eje", NULO, NULO, "toro", [0.72, 0.86], "hierro", NULO, Vector3(0, 0, 90), Vector3(1, 1.5, 1))
	_q(l, "pina", "llanta", NULO, NULO, "toro", [0.62, 0.76], "roble", NULO, Vector3(0, 0, 90), Vector3(1, 1.7, 1))
	for k in 10:
		_q(l, "rayo_%d" % k, "llanta", NULO, Vector3(36 * k, 0, 0), "cono", [0.045, 0.03, 0.56, 8], ["roble", "laton"][k % 2], Vector3(0, 0.4, 0))
	for k in 10:
		_q(l, "clavo_%d" % k, "llanta", NULO, Vector3(18 + 36 * k, 0, 0), "cono", [0.05, 0.02, 0.09, 6], "acero", Vector3(0, 0.88, 0))
	_q(l, "maza", "eje", NULO, NULO, "cono", [0.2, 0.2, 0.3, 16], "roble_oscuro", NULO, Vector3(0, 0, 90))
	_q(l, "cara", "eje", Vector3(0, 0, -0.17), NULO, "esfera", [0.17, 0.36], "lacre", NULO, NULO, Vector3(0.8, 1, 0.5))
	_q(l, "ojo_*", "cara", Vector3(0.055, 0.04, -0.07), NULO, "esfera", [0.034], "ojo")
	_q(l, "boca", "cara", Vector3(0, -0.07, -0.07), NULO, "caja", [0.1, 0.035, 0.04], "hueco")
	_q(l, "tapacubo_*", "eje", Vector3(0.18, 0, 0), NULO, "cono", [0.15, 0.08, 0.1, 14], "laton", NULO, Vector3(0, 0, -90))
	_q(l, "astilla_*", "eje", Vector3(0.36, 0, 0), Vector3(0, 0, 0), "cono", [0.06, 0.01, 0.2, 5], "roble", Vector3(0.08, 0, 0), Vector3(0, 0, -90))
	_q(l, "gancho", "eje", Vector3(0.36, -0.03, 0), NULO, "caja", [0.03, 0.2, 0.03], "hierro", Vector3(0, -0.08, 0))
	_q(l, "farol", "gancho", Vector3(0, -0.18, 0), NULO, "cono", [0.08, 0.07, 0.18, 8], "vidrio", Vector3(0, -0.09, 0))
	_q(l, "lumbre", "farol", Vector3(0, -0.09, 0), NULO, "esfera", [0.04, 0.1], "brasa")
	_q(l, "sombrerete", "farol", Vector3(0, 0.02, 0), NULO, "cono", [0.1, 0.03, 0.06, 8], "hierro")
	_tramo(l, "rienda_0", "eje", Vector3(-0.36, 0, -0.02), Vector3(30, 0, -6), 0.34, 0.025, 0.02, "cuero_negro")
	_tramo(l, "rienda_1", "rienda_0", Vector3(0, -0.33, 0), Vector3(20, 0, 0), 0.26, 0.02, 0.015, "cuero")
	_aro(l, "eje", Vector3(0, 1.12, 0), 0.24)


## Sello de un rey que ya no está: el mango es el cuerpo, la corona quedó sin cabeza y salta sobre la matriz para dejar la marca.
static func _sello(l: Array) -> void:
	_q(l, "matriz", "raiz", Vector3(0, 0.07, 0), NULO, "cono", [0.5, 0.48, 0.14, 24], "lacre", NULO)
	_q(l, "relieve", "matriz", Vector3(0, -0.04, 0), NULO, "cono", [0.42, 0.42, 0.06, 20], "lacre_hondo")
	_q(l, "disco", "matriz", Vector3(0, 0.12, 0), NULO, "cono", [0.48, 0.42, 0.14, 24], "oro")
	for k in 8:
		_q(l, "perla_%d" % k, "disco", Vector3(sin(k * TAU / 8.0) * 0.46, 0, cos(k * TAU / 8.0) * 0.46), NULO, "esfera", [0.05], "laton")
	_q(l, "garganta", "disco", Vector3(0, 0.05, 0), NULO, "cono", [0.3, 0.13, 0.3, 18], "oro", Vector3(0, 0.14, 0))
	_q(l, "mango", "garganta", Vector3(0, 0.26, 0), NULO, "cono", [0.14, 0.27, 0.5, 18], "roble", Vector3(0, 0.24, 0))
	_q(l, "panza", "mango", Vector3(0, 0.5, 0), NULO, "esfera", [0.285, 0.5], "roble")
	_q(l, "faja", "mango", Vector3(0, 0.14, 0), NULO, "toro", [0.15, 0.22], "laton")
	_q(l, "cuello", "panza", Vector3(0, 0.2, 0), NULO, "cono", [0.17, 0.12, 0.2, 14], "roble_oscuro", Vector3(0, 0.08, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.16, 0), NULO, "esfera", [0.2, 0.34], "oro", Vector3(0, 0.12, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.13, -0.17), Vector3(0, 0, 12), "caja", [0.09, 0.035, 0.04], "eco")
	_q(l, "frunce", "cabeza", Vector3(0, 0.05, -0.18), NULO, "caja", [0.12, 0.02, 0.03], "hueco")
	_q(l, "corona_aro", "cabeza", Vector3(0, 0.3, 0), Vector3(-8, 0, 6), "cono", [0.17, 0.2, 0.09, 16], "oro")
	for k in 5:
		_q(l, "florin_%d" % k, "corona_aro", Vector3(sin(k * TAU / 5.0) * 0.18, 0.04, -cos(k * TAU / 5.0) * 0.18), NULO, "cono", [0.045, 0.01, 0.16, 5], "oro", Vector3(0, 0.07, 0))
	_q(l, "gema", "corona_aro", Vector3(0, 0.02, -0.2), Vector3(0, 0, 45), "caja", [0.07, 0.07, 0.05], "eco")
	_tramo(l, "brazo_*", "panza", Vector3(0.27, 0.06, 0), Vector3(14, 0, 30), 0.36, 0.05, 0.04, "laton")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.35, 0), Vector3(50, 0, -30), 0.32, 0.045, 0.05, "laton")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "esfera", [0.09], "oro")
	_q(l, "orden", "mano_i", Vector3(0, -0.05, -0.03), Vector3(-40, 0, 0), "cono", [0.045, 0.045, 0.4, 10], "papel", NULO, Vector3(0, 0, 90))
	_q(l, "cinta", "orden", Vector3(0, 0, 0), NULO, "toro", [0.035, 0.06], "pano_rojo", NULO, Vector3(0, 0, 90))
	_aro(l, "cabeza", Vector3(0, 0.62, 0), 0.2)


## Sepulturero del correo: la bolsa de muertos es una saca llena, la pala termina en cuña y de los bolsillos le asoman los sobres.
static func _sepulturero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.88, 0), NULO, "cono", [0.25, 0.23, 0.24, 12], "tierra")
	_tramo(l, "muslo_*", "cadera", Vector3(0.14, -0.06, 0), Vector3(8, 0, 4), 0.4, 0.12, 0.1, "tierra")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.39, 0), Vector3(-14, 0, -4), 0.38, 0.1, 0.09, "tierra")
	_q(l, "bota_*", "pierna_*", Vector3(0, -0.37, -0.05), Vector3(6, 0, 0), "caja", [0.17, 0.14, 0.32], "cuero_negro")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-26, 0, 0), "cono", [0.25, 0.34, 0.66, 14], "pano_verde", Vector3(0, 0.3, 0), NULO, Vector3(1.1, 1, 0.85))
	_q(l, "levita", "cadera", Vector3(0, 0.06, 0.03), NULO, "cono", [0.36, 0.27, 0.6, 14], "pano_verde", Vector3(0, -0.2, 0.02), NULO, Vector3(1, 1, 0.82))
	for k in 4:
		_q(l, "sobre_%d" % k, "torso", Vector3(-0.21 + 0.14 * k, 0.12 + 0.05 * (k % 2), -0.27), Vector3(0, 0, -16 + 11 * k), "caja", [0.15, 0.2, 0.02], ["papel", "sobre"][k % 2])
	_q(l, "bolsillo", "torso", Vector3(0, 0.05, -0.28), Vector3(4, 0, 0), "caja", [0.52, 0.16, 0.04], "luto")
	_q(l, "bufanda", "torso", Vector3(0, 0.62, 0), Vector3(10, 0, 0), "toro", [0.1, 0.22], "luto")
	_q(l, "cabeza", "torso", Vector3(0, 0.68, -0.06), Vector3(24, 0, 0), "esfera", [0.15, 0.36], "piel", Vector3(0, 0.1, 0))
	_q(l, "mortaja", "cabeza", Vector3(0, 0.04, -0.11), Vector3(6, 0, 0), "caja", [0.22, 0.14, 0.08], "papel_viejo")
	_q(l, "ojo_*", "cabeza", Vector3(0.055, 0.14, -0.135), NULO, "esfera", [0.026], "ojo")
	_q(l, "ala_sombrero", "cabeza", Vector3(0, 0.21, 0), Vector3(-4, 0, 0), "cono", [0.32, 0.31, 0.03, 18], "luto")
	_q(l, "copa", "ala_sombrero", Vector3(0, 0.0, 0), NULO, "cono", [0.17, 0.2, 0.32, 14], "luto", Vector3(0, 0.15, 0))
	_q(l, "cinta", "copa", Vector3(0, 0.04, 0), NULO, "cono", [0.182, 0.186, 0.05, 14], "lacre")
	_q(l, "saca", "torso", Vector3(-0.1, 0.4, 0.34), Vector3(14, 0, 12), "esfera", [0.3, 0.74], "lino", NULO, NULO, Vector3(1, 1, 0.85))
	_q(l, "boca_saca", "saca", Vector3(0, 0.34, 0), NULO, "cono", [0.12, 0.17, 0.12, 12], "lino")
	for k in 3:
		_q(l, "asomado_%d" % k, "boca_saca", Vector3(-0.07 + 0.07 * k, 0.09, 0.02 * k), Vector3(8 * k, 20 * k, 16 - 16 * k), "caja", [0.13, 0.18, 0.012], ["papel", "papel_viejo", "sobre"][k])
	_tramo(l, "brazo_*", "torso", Vector3(0.36, 0.54, 0), Vector3(34, 0, 10), 0.4, 0.11, 0.09, "pano_verde")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.39, 0), Vector3(48, 0, -10), 0.34, 0.085, 0.07, "pano_verde")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "caja", [0.11, 0.13, 0.1], "piel")
	_q(l, "pala", "mano_d", Vector3(0, -0.02, 0), Vector3(-74, 0, 0), "cono", [0.028, 0.028, 1.3, 8], "roble", Vector3(0, 0.15, 0))
	_q(l, "hoja", "pala", Vector3(0, -0.49, 0), NULO, "caja", [0.26, 0.34, 0.03], "hierro", Vector3(0, -0.14, 0))
	_q(l, "filo", "hoja", Vector3(0, -0.31, 0), NULO, "prisma", [0.26, 0.14, 0.03], "acero", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	_q(l, "manija", "pala", Vector3(0, 0.8, 0), NULO, "caja", [0.2, 0.04, 0.04], "roble")
	_aro(l, "copa", Vector3(0, 0.48, 0), 0.18)


## Tintero cuadrado al que le pusieron patas de león: la tinta va y viene adentro, y la pluma le quedó de cola.
static func _tintero(l: Array) -> void:
	_q(l, "bandeja", "raiz", Vector3(0, 0.36, 0), NULO, "caja", [0.66, 0.07, 0.66], "bronce")
	_q(l, "moldura", "bandeja", Vector3(0, 0.045, 0), NULO, "caja", [0.72, 0.035, 0.72], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "bandeja", Vector3(0.27, -0.01, -0.27 + 0.54 * k), Vector3(14 - 28 * k, 0, 22), 0.2, 0.07, 0.045, "bronce")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.19, 0), Vector3(-14 + 28 * k, 0, -22), 0.13, 0.045, 0.05, "bronce")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.13, -0.03), NULO, "esfera", [0.07, 0.08], "laton", NULO, NULO, Vector3(1, 1, 1.4))
	_q(l, "frasco", "bandeja", Vector3(0, 0.06, 0), NULO, "caja", [0.54, 0.44, 0.54], "vidrio", Vector3(0, 0.22, 0))
	_q(l, "tinta", "frasco", Vector3(0, 0.03, 0), NULO, "caja", [0.47, 0.28, 0.47], "tinta_verde", Vector3(0, 0.14, 0))
	_q(l, "ola", "tinta", Vector3(0, 0.27, 0), Vector3(4, 0, 6), "caja", [0.46, 0.05, 0.46], "tinta")
	_q(l, "hombro", "frasco", Vector3(0, 0.44, 0), NULO, "cono", [0.34, 0.17, 0.12, 4], "vidrio", Vector3(0, 0.05, 0), Vector3(0, 45, 0))
	_q(l, "boca", "hombro", Vector3(0, 0.12, 0), NULO, "cono", [0.16, 0.18, 0.1, 16], "vidrio", Vector3(0, 0.03, 0))
	_q(l, "aro_boca", "boca", Vector3(0, 0.08, 0), NULO, "toro", [0.15, 0.21], "laton")
	_q(l, "tapa", "boca", Vector3(0, 0.1, 0.17), Vector3(38, 0, 0), "cono", [0.19, 0.17, 0.07, 16], "laton", Vector3(0, 0.03, -0.17))
	_q(l, "corcho", "tapa", Vector3(0, -0.04, -0.17), NULO, "cono", [0.11, 0.13, 0.09, 12], "corcho")
	_q(l, "derrame", "boca", Vector3(0.02, 0.08, -0.16), NULO, "capsula", [0.05, 0.32], "tinta", Vector3(0, -0.12, -0.04))
	_q(l, "charco", "bandeja", Vector3(0.04, 0.07, -0.29), NULO, "esfera", [0.13, 0.05], "tinta", NULO, NULO, Vector3(1.3, 1, 0.6))
	_q(l, "ojo_*", "frasco", Vector3(0.13, 0.25, -0.275), NULO, "cono", [0.06, 0.06, 0.03, 14], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "etiqueta", "frasco", Vector3(0, 0.1, -0.275), Vector3(0, 0, -3), "caja", [0.26, 0.12, 0.012], "papel_viejo")
	_q(l, "portapluma", "bandeja", Vector3(0.22, 0.05, 0.3), Vector3(28, 0, -14), "cono", [0.05, 0.035, 0.14, 10], "laton", Vector3(0, 0.05, 0))
	_q(l, "canon", "portapluma", Vector3(0, 0.08, 0), NULO, "cono", [0.016, 0.006, 0.7, 6], "hueso", Vector3(0, 0.33, 0))
	_q(l, "barba", "canon", Vector3(0, 0.42, 0), Vector3(0, 30, 0), "caja", [0.15, 0.46, 0.012], "pluma_clara", Vector3(0.03, 0, 0))
	_q(l, "gota_*", "frasco", Vector3(0.28, 0.1, 0.05), NULO, "capsula", [0.03, 0.2], "tinta")
	_aro(l, "boca", Vector3(0, 0.4, 0), 0.15)


## Velón de velorio: la cera le cayó hasta hacerse vestido, el plato es la cintura y arde con la llama verde de las cartas devueltas.
static func _velon(l: Array) -> void:
	_q(l, "falda", "raiz", Vector3(0, 0.3, 0), NULO, "cono", [0.42, 0.26, 0.6, 16], "cera_palida")
	for k in 7:
		_q(l, "lagrimon_%d" % k, "falda", Vector3(sin(k * TAU / 7.0) * 0.33, 0.04 - 0.06 * (k % 2), cos(k * TAU / 7.0) * 0.33), NULO, "capsula", [0.07, 0.44 - 0.06 * (k % 3)], "cera_palida")
	_q(l, "plato", "falda", Vector3(0, 0.32, 0), NULO, "cono", [0.3, 0.4, 0.07, 20], "laton")
	_q(l, "asa", "plato", Vector3(0, 0.0, 0.44), NULO, "toro", [0.07, 0.11], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "torso", "plato", Vector3(0, 0.03, 0), Vector3(-4, 0, 0), "cono", [0.21, 0.17, 0.56, 14], "cera_palida", Vector3(0, 0.28, 0))
	_q(l, "chorreo_*", "torso", Vector3(0.16, 0.36, -0.04), Vector3(0, 0, 4), "capsula", [0.055, 0.36], "cera_palida")
	_q(l, "esquela", "torso", Vector3(0, 0.3, -0.21), Vector3(-4, 0, 3), "caja", [0.24, 0.17, 0.012], "tinta")
	_q(l, "hoja_esquela", "esquela", Vector3(0, 0, -0.006), NULO, "caja", [0.2, 0.13, 0.008], "papel")
	_q(l, "crespon", "torso", Vector3(0, 0.44, 0), Vector3(8, 0, 0), "toro", [0.13, 0.21], "luto")
	_q(l, "cabeza", "torso", Vector3(0, 0.58, 0), Vector3(6, 0, 0), "cono", [0.17, 0.15, 0.3, 14], "cera_palida", Vector3(0, 0.12, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.13, -0.145), NULO, "capsula", [0.022, 0.08], "eco")
	_q(l, "llanto_*", "cabeza", Vector3(0.07, 0.02, -0.15), NULO, "capsula", [0.022, 0.16], "cera_palida")
	_q(l, "borde", "cabeza", Vector3(0, 0.27, 0), Vector3(4, 0, 6), "toro", [0.09, 0.18], "cera_palida")
	_q(l, "pabilo", "cabeza", Vector3(0, 0.27, 0), Vector3(-6, 0, 4), "cono", [0.02, 0.014, 0.14, 6], "tinta", Vector3(0, 0.05, 0))
	_q(l, "llama", "pabilo", Vector3(0, 0.12, 0), NULO, "esfera", [0.085, 0.3], "llama", Vector3(0, 0.1, 0))
	_q(l, "lengua", "llama", Vector3(0.03, 0.2, 0), Vector3(0, 0, -10), "cono", [0.05, 0.003, 0.2, 8], "llama", Vector3(0, 0.06, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.2, 0.44, 0), Vector3(30, 0, 18), 0.34, 0.07, 0.05, "cera_palida")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.33, 0), Vector3(62, 0, -10), 0.3, 0.05, 0.04, "cera_palida")
	_q(l, "apagador", "antebrazo_d", Vector3(0, -0.3, 0), Vector3(-90, 0, 0), "cono", [0.1, 0.02, 0.2, 12], "laton", Vector3(0, 0.02, 0))
	_q(l, "velita", "antebrazo_i", Vector3(0, -0.29, 0), Vector3(-92, 0, 0), "cono", [0.045, 0.04, 0.2, 10], "cera", Vector3(0, 0.07, 0))
	_q(l, "llamita", "velita", Vector3(0, 0.22, 0), NULO, "esfera", [0.035, 0.13], "llama")
	_aro(l, "cabeza", Vector3(0, 0.86, 0), 0.15)


# --- Andares ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"avispon_cera": # la panza de lacre pesa: se hamaca atrás del vuelo y la carta cuelga de las patas
			var aleteo := func(a: float, n: int) -> Array: return [["ala_i", Vector3(0, 0, -a), 0, n], ["ala_d", Vector3(0, 0, a), 0, n], ["alita_i", Vector3(0, 0, -a * 0.8), 0.1, n], ["alita_d", Vector3(0, 0, a * 0.8), 0.1, n]]
			return {"idle": [1.2, aleteo.call(24.0, 7) + [["cuerpo", "p", Vector3(0.03, 0.08, 0), 0, 1], ["anillo_0", Vector3(8, 0, 0), 0.1, 1], ["anillo_2", Vector3(8, 0, 0), 0.25, 1], ["antena_i", Vector3(10, 0, 0), 0, 2], ["antena_d", Vector3(10, 0, 0), 0.4, 2], ["carta", Vector3(6, 0, 4), 0.3, 1]]],
				"walk": [1.0, aleteo.call(30.0, 7) + [["cuerpo", "p", Vector3(0.06, 0.1, 0), 0, 1], ["cuerpo", Vector3(4, 6, 6), 0.25, 1], ["anillo_0", Vector3(12, 0, 0), 0.2, 1], ["anillo_1", Vector3(8, 0, 0), 0.3, 1], ["carta", Vector3(12, 0, 6), 0.4, 1]]],
				"run": [0.6, aleteo.call(36.0, 5) + [["cuerpo", "p", Vector3(0.1, 0.12, 0), 0, 1], ["cuerpo", Vector3(8, 8, 12), 0.25, 1], ["anillo_0", Vector3(18, 0, 0), 0.2, 1], ["anillo_1", Vector3(10, 0, 0), 0.3, 1], ["carta", Vector3(22, 0, 8), 0.4, 1]]]}
		&"babosa_miel": # la onda sube por el lomo y las gotas tiemblan un poco después
			var gotas := func(a: float) -> Array: return [["gota_0", "e", a, 0.0, 1], ["gota_1", "e", a, 0.15, 1], ["gota_2", "e", a, 0.3, 1], ["gota_3", "e", a, 0.45, 1], ["gota_4", "e", a, 0.6, 1], ["gota_5", "e", a, 0.75, 1]]
			return {"idle": [4.6, gotas.call(0.1) + [["cuello", Vector3(6, 8, 0), 0, 1], ["tallo_i", Vector3(10, 0, 8), 0, 1], ["tallo_d", Vector3(10, 0, 8), 0.4, 1], ["hilo_miel", "e", 0.3, 0, 1], ["resplandor", "e", 0.5, 0.2, 1]]],
				"walk": [2.0, gotas.call(0.16) + [["pie", "e", 0.05, 0, 2], ["lomo_0", "p", Vector3(0, 0.04, -0.03), 0.0, 1], ["lomo_1", "p", Vector3(0, 0.05, -0.03), 0.2, 1], ["lomo_2", "p", Vector3(0, 0.04, -0.03), 0.4, 1], ["cola", Vector3(0, 10, 0), 0.5, 1], ["cuello", Vector3(5, 0, 0), 0, 2], ["tallo_i", Vector3(14, 0, 0), 0.2, 2], ["tallo_d", Vector3(14, 0, 0), 0.4, 2]]],
				"run": [1.0, gotas.call(0.24) + [["lomo_0", "p", Vector3(0, 0.07, -0.05), 0.0, 1], ["lomo_1", "p", Vector3(0, 0.09, -0.05), 0.2, 1], ["lomo_2", "p", Vector3(0, 0.07, -0.05), 0.4, 1], ["cola", Vector3(0, 18, 0), 0.5, 1], ["cuello", Vector3(10, 0, 0), 0, 2], ["tallo_i", Vector3(22, 0, 0), 0.2, 2], ["tallo_d", Vector3(22, 0, 0), 0.4, 2]]]}
		&"caracol_buzon": # la casilla se bambolea y a cada tirón golpea la tapa
			return {"idle": [4.2, [["tapa", Vector3(5, 0, 0), 0, 1], ["carta_0", "p", Vector3(0, 0, -0.03), 0.2, 1], ["asta", Vector3(4, 0, 0), 0.3, 1], ["cuello", Vector3(6, 10, 0), 0, 1], ["tallo_i", Vector3(8, 0, 10), 0, 1], ["tallo_d", Vector3(8, 0, 10), 0.4, 1]]],
				"walk": [1.8, [["pie", "e", 0.05, 0, 1], ["caja", Vector3(4, 0, 5), 0.2, 1], ["tapa", Vector3(12, 0, 0), 0.4, 1], ["asta", Vector3(10, 0, 0), 0.5, 1], ["cuello", Vector3(8, 0, 0), 0, 1], ["cola", Vector3(0, 10, 0), 0.4, 1], ["tallo_i", Vector3(12, 0, 0), 0.2, 1], ["tallo_d", Vector3(12, 0, 0), 0.4, 1]]],
				"run": [1.0, [["pie", "e", 0.08, 0, 1], ["caja", Vector3(8, 0, 8), 0.2, 1], ["caja", "p", Vector3(0, 0.04, 0), 0, 1], ["tapa", Vector3(24, 0, 0), 0.4, 1], ["asta", Vector3(22, 0, 0), 0.5, 1], ["cuello", Vector3(12, 0, 0), 0, 1], ["cola", Vector3(0, 16, 0), 0.4, 1], ["carta_0", "p", Vector3(0, 0, -0.08), 0.4, 1]]]}
		&"ciervo_timbres": # paso de tiro, parejo; las campanillas suenan de a una
			var timbres := func(a: float) -> Array: return [["timbre_i0", Vector3(a, 0, a), 0.0, 1], ["timbre_d0", Vector3(a, 0, a), 0.5, 1], ["timbre_i1", Vector3(a, 0, a), 0.17, 1], ["timbre_d1", Vector3(a, 0, a), 0.67, 1], ["timbre_i2", Vector3(a, 0, a), 0.33, 1], ["timbre_d2", Vector3(a, 0, a), 0.83, 1], ["cencerro", Vector3(a, 0, 0), 0.4, 1]]
			return {"idle": [4.0, timbres.call(6.0) + [["cuello", Vector3(5, 8, 0), 0, 1], ["cabeza", Vector3(4, 0, 4), 0.2, 1], ["oreja_i", Vector3(0, 20, 0), 0, 2], ["oreja_d", Vector3(0, 20, 0), 0.3, 2], ["cola", Vector3(0, 0, 14), 0, 2], ["rienda_i", Vector3(4, 0, 0), 0.1, 1], ["rienda_d", Vector3(4, 0, 0), 0.5, 1]]],
				"walk": [1.3, _pasos(2, Vector3(20, 0, 0)) + timbres.call(14.0) + [["cana_i0", Vector3(-14, 0, 0), 0.25, 1], ["cana_d0", Vector3(-14, 0, 0), 0.75, 1], ["cana_i1", Vector3(12, 0, 0), 0.75, 1], ["cana_d1", Vector3(12, 0, 0), 0.25, 1], ["cuello", Vector3(6, 0, 0), 0, 2], ["rienda_i", Vector3(12, 0, 0), 0.1, 1], ["rienda_d", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.6, timbres.call(30.0) + [["pata_i0", Vector3(40, 0, 0), 0.0, 1], ["pata_d0", Vector3(40, 0, 0), 0.1, 1], ["pata_i1", Vector3(38, 0, 0), 0.5, 1], ["pata_d1", Vector3(38, 0, 0), 0.6, 1], ["cana_i0", Vector3(-24, 0, 0), 0.25, 1], ["cana_d0", Vector3(-24, 0, 0), 0.35, 1], ["cana_i1", Vector3(20, 0, 0), 0.75, 1], ["cana_d1", Vector3(20, 0, 0), 0.85, 1], ["cuerpo", Vector3(6, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0, 1], ["cuello", Vector3(10, 0, 0), 0.5, 1]]]}
		&"cizalla_andante": # la cuchilla baja y sube sola, como quien mide sin cortar
			return {"idle": [3.2, [["brazo", Vector3(8, 0, 0), 0, 1], ["mango", Vector3(6, 0, 0), 0.2, 1], ["tijera_i", Vector3(0, 10, 0), 0, 2], ["tijera_d", Vector3(0, 10, 0), 0, 2], ["hoja_suelta", Vector3(3, 0, 0), 0.3, 1], ["recorte", Vector3(8, 0, 8), 0.2, 1], ["tabla", "p", Vector3(0, 0.012, 0), 0, 1]]],
				"walk": [0.9, _pasos(3, Vector3(0, 16, 8)) + [["tabla", Vector3(0, 0, 3), 0.1, 1], ["brazo", Vector3(6, 0, 0), 0, 2], ["recorte", Vector3(18, 0, 0), 0, 2], ["tijera_i", Vector3(0, 14, 0), 0, 1], ["tijera_d", Vector3(0, 14, 0), 0.5, 1]]],
				"run": [0.5, _pasos(3, Vector3(0, 26, 8)) + [["tabla", Vector3(3, 0, 4), 0.1, 1], ["brazo", Vector3(14, 0, 0), 0, 1], ["mango", Vector3(16, 0, 0), 0.2, 1], ["recorte", Vector3(34, 0, 0), 0, 1], ["hoja_suelta", Vector3(8, 0, 0), 0.4, 1], ["tijera_i", Vector3(0, 20, 0), 0, 2], ["tijera_d", Vector3(0, 20, 0), 0, 2]]]}
		&"copista_hueco": # camina con las raíces y las letras de adentro se apagan de a una
			var raices := func(a: float) -> Array: return [["raiz_0", Vector3(a, 0, 0), 0.0, 1], ["raiz_1", Vector3(a, 0, 0), 0.4, 1], ["raiz_2", Vector3(a, 0, 0), 0.8, 1], ["raiz_3", Vector3(a, 0, 0), 0.2, 1], ["raiz_4", Vector3(a, 0, 0), 0.6, 1]]
			var letras := func(a: float) -> Array: return [["letra_0", "e", a, 0.0, 1], ["letra_1", "e", a, 0.25, 1], ["letra_2", "e", a, 0.5, 1], ["letra_3", "e", a, 0.75, 1]]
			return {"idle": [4.4, letras.call(0.8) + [["copa", Vector3(2, 6, 2), 0, 1], ["gajo_i", Vector3(3, 0, 3), 0.2, 1], ["gajo_d", Vector3(3, 0, 3), 0.6, 1], ["antebrazo_i", Vector3(10, 0, 0), 0, 1], ["antebrazo_d", Vector3(10, 0, 0), 0.5, 1], ["carbon", Vector3(4, 0, 0), 0.3, 1]]],
				"walk": [1.7, raices.call(12.0) + letras.call(0.6) + [["tronco", Vector3(0, 6, 4), 0.25, 1], ["copa", Vector3(3, 0, 4), 0.4, 1], ["rama_i", Vector3(12, 0, 0), 0.5, 1], ["rama_d", Vector3(12, 0, 0), 0, 1], ["hoja_medio", Vector3(10, 0, 8), 0, 2], ["copia", Vector3(6, 0, 0), 0.2, 2]]],
				"run": [1.0, raices.call(20.0) + letras.call(1.0) + [["tronco", Vector3(4, 9, 6), 0.25, 1], ["tronco", "p", Vector3(0, 0.05, 0), 0, 1], ["copa", Vector3(6, 0, 7), 0.4, 1], ["rama_i", Vector3(24, 0, 0), 0.5, 1], ["rama_d", Vector3(24, 0, 0), 0, 1], ["hoja_medio", Vector3(18, 0, 14), 0, 2], ["carbon", Vector3(14, 0, 0), 0.3, 1]]]}
		&"corneja_luto": # pasos cortos de velorio; corre a saltos, abriendo la capa
			return {"idle": [3.6, [["cabeza", Vector3(0, 34, 0), 0, 1], ["cabeza", Vector3(0, 0, 10), 0.3, 1], ["cuello", Vector3(5, 0, 0), 0.2, 2], ["cinta_i", Vector3(5, 0, 5), 0, 1], ["cinta_d", Vector3(5, 0, 5), 0.4, 1], ["ala_i", Vector3(0, 0, 3), 0, 1], ["ala_d", Vector3(0, 0, 3), 0, 1], ["cola_1", Vector3(5, 0, 0), 0.5, 1]]],
				"walk": [1.1, _pasos(1, Vector3(24, 0, 0)) + [["cana_i0", Vector3(-18, 0, 0), 0.25, 1], ["cana_d0", Vector3(-18, 0, 0), 0.75, 1], ["cuerpo", Vector3(0, 0, 6), 0.25, 1], ["cuello", Vector3(12, 0, 0), 0, 2], ["cinta_i", Vector3(12, 0, 0), 0, 1], ["cinta_d", Vector3(12, 0, 0), 0.4, 1], ["cruz", Vector3(6, 0, 0), 0, 1]]],
				"run": [0.62, [["pata_i0", Vector3(34, 0, 0), 0, 1], ["pata_d0", Vector3(34, 0, 0), 0.12, 1], ["cana_i0", Vector3(-26, 0, 0), 0.25, 1], ["cana_d0", Vector3(-26, 0, 0), 0.37, 1], ["cuerpo", "p", Vector3(0, 0.16, 0), 0, 1], ["cuerpo", Vector3(8, 0, 0), 0.2, 1], ["ala_i", Vector3(0, 0, 36), 0, 1], ["ala_d", Vector3(0, 0, 36), 0, 1], ["cinta_i", Vector3(26, 0, 0), 0.3, 1], ["cinta_d", Vector3(26, 0, 0), 0.5, 1]]]}
		&"escribano_ciego": # tantea con los dedos y la pluma le va atrás, goteando
			return {"idle": [3.8, [["torso", Vector3(3, 6, 0), 0, 1], ["cabeza", Vector3(4, 18, 8), 0.2, 1], ["antebrazo_i", Vector3(10, 0, 6), 0, 1], ["dedo_0", Vector3(14, 0, 0), 0.0, 2], ["dedo_1", Vector3(14, 0, 0), 0.15, 2], ["dedo_2", Vector3(14, 0, 0), 0.3, 2], ["dedo_3", Vector3(14, 0, 0), 0.45, 2], ["punta_venda_i", Vector3(6, 0, 4), 0.3, 1]]],
				"walk": [1.4, _bipedo(20, 24) + [["cadera", "p", Vector3(0, 0.025, 0), 0, 2], ["torso", Vector3(3, 8, 2), 0.25, 1], ["brazo_i", Vector3(10, 14, 0), 0.5, 1], ["antebrazo_i", Vector3(8, 0, 12), 0, 1], ["brazo_d", Vector3(12, 0, 0), 0, 1], ["punta_venda_i", Vector3(14, 0, 0), 0.2, 2], ["punta_venda_d", Vector3(14, 0, 0), 0.4, 2], ["tablilla", Vector3(8, 0, 4), 0.3, 1]]],
				"run": [0.75, _bipedo(34, 40) + [["cadera", "p", Vector3(0, 0.05, 0), 0, 2], ["torso", Vector3(6, 12, 4), 0.25, 1], ["brazo_i", Vector3(20, 20, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0, 1], ["cabeza", Vector3(4, 12, 0), 0, 1], ["punta_venda_i", Vector3(30, 0, 0), 0.2, 1], ["punta_venda_d", Vector3(30, 0, 0), 0.4, 1], ["tablilla", Vector3(18, 0, 6), 0.3, 1]]]}
		&"galgo_hilo": # la bobina gira con cada tranco: se está gastando
			return {"idle": [2.8, _onda("cola_%d", 4, Vector3(4, 10, 0), 0.12) + [["bobina", Vector3(0, 0, 8), 0, 1], ["cuello", Vector3(5, 10, 0), 0.1, 1], ["cabeza", Vector3(4, 8, 0), 0.3, 1], ["oreja_i", Vector3(12, 0, 0), 0, 2], ["oreja_d", Vector3(12, 0, 0), 0.4, 2], ["pecho", "e", 0.06, 0, 1]]],
				"walk": [1.0, _pasos(2, Vector3(22, 0, 0)) + _onda("cola_%d", 4, Vector3(4, 12, 0), 0.1) + [["cana_i0", Vector3(-14, 0, 0), 0.25, 1], ["cana_d0", Vector3(-14, 0, 0), 0.75, 1], ["cana_i1", Vector3(12, 0, 0), 0.75, 1], ["cana_d1", Vector3(12, 0, 0), 0.25, 1], ["vuelta_0", Vector3(0, 0, 40), 0, 1], ["vuelta_2", Vector3(0, 0, 40), 0.2, 1], ["vuelta_4", Vector3(0, 0, 40), 0.4, 1], ["cuello", Vector3(6, 0, 0), 0, 2]]],
				"run": [0.42, _onda("cola_%d", 4, Vector3(10, 0, 0), 0.1) + [["pata_i0", Vector3(50, 0, 0), 0.0, 1], ["pata_d0", Vector3(50, 0, 0), 0.08, 1], ["pata_i1", Vector3(48, 0, 0), 0.5, 1], ["pata_d1", Vector3(48, 0, 0), 0.58, 1], ["cana_i0", Vector3(-30, 0, 0), 0.25, 1], ["cana_d0", Vector3(-30, 0, 0), 0.33, 1], ["cana_i1", Vector3(24, 0, 0), 0.75, 1], ["cana_d1", Vector3(24, 0, 0), 0.83, 1], ["bobina", Vector3(9, 0, 0), 0.2, 1], ["bobina", "p", Vector3(0, 0.12, 0), 0, 1], ["cuello", Vector3(12, 0, 0), 0.6, 1]]]}
		&"grillo_clave": # las teclas bajan solas, en el orden de la contraseña
			var teclas := func(a: float) -> Array: return [["tecla_1", "p", Vector3(0, -a, 0), 0.0, 1], ["tecla_4", "p", Vector3(0, -a, 0), 0.2, 1], ["tecla_2", "p", Vector3(0, -a, 0), 0.4, 1], ["tecla_5", "p", Vector3(0, -a, 0), 0.6, 1], ["tecla_3", "p", Vector3(0, -a, 0), 0.8, 1]]
			return {"idle": [2.6, teclas.call(0.015) + [["antena_i", Vector3(8, 0, 10), 0, 1], ["antena_d", Vector3(8, 0, 10), 0.4, 1], ["rasquido_i", Vector3(0, 0, 8), 0, 6], ["rasquido_d", Vector3(0, 0, 8), 0.5, 6], ["abdomen", Vector3(5, 0, 0), 0.2, 1], ["palpo_i", Vector3(12, 0, 0), 0, 3], ["palpo_d", Vector3(12, 0, 0), 0.5, 3]]],
				"walk": [0.9, _pasos(2, Vector3(14, 10, 0)) + teclas.call(0.02) + [["cuerpo", Vector3(3, 0, 2), 0, 1], ["muslo_i", Vector3(6, 0, 0), 0.5, 1], ["muslo_d", Vector3(6, 0, 0), 0, 1], ["antena_i", Vector3(12, 0, 0), 0, 1], ["antena_d", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.55, teclas.call(0.02) + [["cuerpo", "p", Vector3(0, 0.34, 0), 0, 1], ["cuerpo", Vector3(9, 0, 0), 0.25, 1], ["muslo_i", Vector3(26, 0, 0), 0.4, 1], ["muslo_d", Vector3(26, 0, 0), 0.4, 1], ["tibia_i", Vector3(-24, 0, 0), 0.4, 1], ["tibia_d", Vector3(-24, 0, 0), 0.4, 1], ["pata_i0", Vector3(20, 0, 0), 0, 1], ["pata_d0", Vector3(20, 0, 0), 0, 1], ["antena_i", Vector3(24, 0, 0), 0.2, 1], ["antena_d", Vector3(24, 0, 0), 0.2, 1]]]}
		&"lechuza_actas": # vuelo callado: dos aleteos largos y los folios que llegan tarde
			var tapas := func(a: float) -> Array: return [["ala_i", Vector3(0, 0, -a), 0, 1], ["ala_d", Vector3(0, 0, a), 0, 1], ["mano_i", Vector3(0, 0, -a * 0.8), 0.12, 1], ["mano_d", Vector3(0, 0, a * 0.8), 0.12, 1], ["folio_i", Vector3(a * 0.5, 0, 0), 0.25, 1], ["folio_d", Vector3(a * 0.5, 0, 0), 0.25, 1]]
			return {"idle": [2.4, tapas.call(20.0) + [["cuerpo", "p", Vector3(0, 0.07, 0), 0.1, 1], ["cabeza", Vector3(0, 40, 0), 0, 1], ["pupila_i", "e", 0.5, 0.2, 1], ["pupila_d", "e", 0.5, 0.2, 1]]],
				"walk": [1.3, tapas.call(30.0) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.1, 1], ["cuerpo", Vector3(4, 0, 5), 0.25, 1], ["cabeza", Vector3(-4, 14, 0), 0, 1], ["cola_1", Vector3(8, 0, 0), 0.3, 1]]],
				"run": [0.7, tapas.call(44.0) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.1, 1], ["cuerpo", Vector3(9, 0, 8), 0.25, 1], ["cola_0", Vector3(12, 0, 0), 0.3, 1], ["cola_2", Vector3(12, 0, 0), 0.4, 1], ["pata_i0", Vector3(16, 0, 0), 0, 1], ["pata_d0", Vector3(16, 0, 0), 0.5, 1]]]}
		&"liebre_plica": # quieta nunca del todo; cuando corre se pliega y se despliega
			return {"idle": [2.0, [["oreja_i", Vector3(16, 0, 6), 0, 1], ["oreja_d", Vector3(16, 0, 6), 0.35, 2], ["punta_i", Vector3(18, 0, 0), 0.2, 1], ["punta_d", Vector3(18, 0, 0), 0.5, 2], ["cabeza", Vector3(3, 12, 0), 0, 1], ["hocico", "e", 0.4, 0, 5], ["cuerpo", "e", 0.04, 0, 2]]],
				"walk": [0.8, [["cuerpo", "p", Vector3(0, 0.1, 0), 0, 1], ["cuerpo", Vector3(8, 0, 0), 0.25, 1], ["pata_i0", Vector3(26, 0, 0), 0.1, 1], ["pata_d0", Vector3(26, 0, 0), 0.2, 1], ["pata_i1", Vector3(24, 0, 0), 0.5, 1], ["pata_d1", Vector3(24, 0, 0), 0.5, 1], ["oreja_i", Vector3(16, 0, 0), 0.3, 1], ["oreja_d", Vector3(16, 0, 0), 0.4, 1]]],
				"run": [0.44, [["cuerpo", "p", Vector3(0, 0.26, 0), 0, 1], ["cuerpo", Vector3(18, 0, 0), 0.25, 1], ["anca", Vector3(-14, 0, 0), 0.25, 1], ["pata_i0", Vector3(48, 0, 0), 0.05, 1], ["pata_d0", Vector3(48, 0, 0), 0.12, 1], ["pata_i1", Vector3(44, 0, 0), 0.5, 1], ["pata_d1", Vector3(44, 0, 0), 0.5, 1], ["cana_i1", Vector3(-30, 0, 0), 0.6, 1], ["cana_d1", Vector3(-30, 0, 0), 0.6, 1], ["oreja_i", Vector3(30, 0, 0), 0.3, 1], ["oreja_d", Vector3(30, 0, 0), 0.38, 1]]]}
		&"mordaza_tipo": # el volante gira medio diente por paso y la mandíbula castañetea
			return {"idle": [3.4, [["paladar", Vector3(5, 0, 0), 0, 1], ["volante", Vector3(0, 30, 0), 0, 1], ["rodillo", Vector3(40, 0, 0), 0.2, 1], ["cadera", "p", Vector3(0, 0.015, 0), 0, 1], ["lengua", "p", Vector3(0, 0, -0.03), 0.3, 1]]],
				"walk": [1.4, _bipedo(22, 18) + [["cadera", Vector3(2, 6, 5), 0.25, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0, 2], ["paladar", Vector3(6, 0, 0), 0.2, 2], ["volante", Vector3(0, 60, 0), 0, 1], ["rodillo", Vector3(60, 0, 0), 0, 1]]],
				"run": [0.8, _bipedo(34, 30) + [["cadera", Vector3(4, 9, 8), 0.25, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 2], ["paladar", Vector3(12, 0, 0), 0.2, 2], ["volante", Vector3(0, 110, 0), 0, 1], ["rodillo", Vector3(100, 0, 0), 0, 1]]]}
		&"notario_final": # no camina: los folios barren el piso y el halo pasa lista
			var folios := func(a: float) -> Array: return [["folio_0", Vector3(a, 0, 0), 0.0, 1], ["folio_1", Vector3(a, 0, 0), 0.16, 1], ["folio_2", Vector3(a, 0, 0), 0.33, 1], ["folio_3", Vector3(a, 0, 0), 0.5, 1], ["folio_4", Vector3(a, 0, 0), 0.66, 1], ["folio_5", Vector3(a, 0, 0), 0.83, 1]]
			return {"idle": [5.0, folios.call(3.0) + [["halo", Vector3(0, 0, 26), 0, 1], ["torso", Vector3(2, 3, 0), 0, 1], ["cabeza", Vector3(3, 8, 0), 0.2, 1], ["manita_i", Vector3(16, 0, 0), 0, 2], ["manita_d", Vector3(16, 0, 0), 0.5, 2], ["antebrazo_d", Vector3(6, 0, 6), 0.1, 1], ["pluma", Vector3(0, 0, 8), 0, 3]]],
				"walk": [2.0, folios.call(8.0) + [["cadera", "p", Vector3(0, 0.05, 0), 0, 1], ["torso", Vector3(3, 6, 2), 0.25, 1], ["halo", Vector3(0, 0, 40), 0, 1], ["brazo_i", Vector3(10, 0, 0), 0.5, 1], ["brazo_d", Vector3(10, 0, 0), 0, 1], ["manita_i", Vector3(12, 0, 0), 0, 2], ["manita_d", Vector3(12, 0, 0), 0.5, 2]]],
				"run": [1.2, folios.call(15.0) + [["cadera", "p", Vector3(0, 0.1, 0), 0, 1], ["torso", Vector3(6, 9, 3), 0.25, 1], ["halo", Vector3(0, 0, 70), 0, 1], ["brazo_i", Vector3(20, 0, 8), 0.5, 1], ["brazo_d", Vector3(20, 0, 8), 0, 1], ["estola_i", Vector3(8, 0, 0), 0.2, 1], ["estola_d", Vector3(8, 0, 0), 0.4, 1]]]}
		&"panalero": # encorvado por la carga; la colmena respira aparte
			return {"idle": [3.6, [["torso", Vector3(3, 0, 0), 0, 1], ["colmena", "e", 0.05, 0.2, 1], ["cabeza", Vector3(4, 10, 0), 0.3, 1], ["celda_0", "e", 0.35, 0, 2], ["celda_3", "e", 0.35, 0.4, 2], ["ahumador", Vector3(0, 0, 10), 0, 1], ["velo", Vector3(3, 0, 3), 0, 1]]],
				"walk": [1.5, _bipedo(20, 20) + [["cadera", "p", Vector3(0, 0.03, 0), 0, 2], ["torso", Vector3(3, 6, 4), 0.25, 1], ["colmena", Vector3(4, 0, 5), 0.4, 1], ["brazo_i", Vector3(14, 0, 0), 0.5, 1], ["brazo_d", Vector3(8, 0, 0), 0, 1], ["ahumador", Vector3(16, 0, 0), 0.3, 1], ["velo", Vector3(6, 0, 0), 0.2, 2]]],
				"run": [0.9, _bipedo(32, 34) + [["cadera", "p", Vector3(0, 0.06, 0), 0, 2], ["torso", Vector3(5, 10, 6), 0.25, 1], ["colmena", Vector3(8, 0, 8), 0.4, 1], ["brazo_i", Vector3(28, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0, 1], ["velo", Vector3(12, 0, 0), 0.2, 1]]]}
		&"polilla_margen": # aletea como hoja en la corriente: cae, y de golpe sube
			var hojas := func(a: float, n: int) -> Array: return [["ala_i", Vector3(0, -a, -a * 0.4), 0, n], ["ala_d", Vector3(0, a, a * 0.4), 0, n], ["alita_i", Vector3(0, -a * 0.8, 0), 0.14, n], ["alita_d", Vector3(0, a * 0.8, 0), 0.14, n]]
			return {"idle": [2.2, hojas.call(22.0, 3) + _onda("bloque_%d", 4, Vector3(6, 0, 3), 0.12) + [["cuerpo", "p", Vector3(0.06, 0.12, 0), 0, 1], ["antena_i", Vector3(10, 0, 0), 0, 1], ["antena_d", Vector3(10, 0, 0), 0.3, 1], ["trompa", Vector3(14, 0, 0), 0.2, 1]]],
				"walk": [1.1, hojas.call(34.0, 2) + _onda("bloque_%d", 4, Vector3(8, 0, 3), 0.12) + [["cuerpo", "p", Vector3(0.12, 0.16, 0), 0, 1], ["cuerpo", Vector3(5, 0, 12), 0.25, 1]]],
				"run": [0.6, hojas.call(46.0, 2) + _onda("bloque_%d", 4, Vector3(12, 0, 4), 0.12) + [["cuerpo", "p", Vector3(0.16, 0.2, 0), 0, 1], ["cuerpo", Vector3(10, 0, 18), 0.25, 1], ["antena_i", Vector3(18, 0, 0), 0, 1], ["antena_d", Vector3(18, 0, 0), 0, 1]]]}
		&"rastreador_lacre": # la nariz va por el piso y las orejas le pegan en la cara
			return {"idle": [2.6, [["cuello", Vector3(-10, 16, 0), 0, 1], ["cabeza", Vector3(6, 0, 6), 0.2, 2], ["oreja_i", Vector3(0, 0, 8), 0.1, 2], ["oreja_d", Vector3(0, 0, 8), 0.5, 2], ["cola_0", Vector3(0, 22, 0), 0, 3], ["llamita", "e", 0.5, 0, 4], ["mandibula", Vector3(-6, 0, 0), 0, 3]]],
				"walk": [0.9, _pasos(2, Vector3(22, 0, 0)) + [["cana_i0", Vector3(-16, 0, 0), 0.25, 1], ["cana_d0", Vector3(-16, 0, 0), 0.75, 1], ["cana_i1", Vector3(14, 0, 0), 0.75, 1], ["cana_d1", Vector3(14, 0, 0), 0.25, 1], ["cuello", Vector3(-10, 12, 0), 0, 1], ["oreja_i", Vector3(8, 0, 12), 0.2, 2], ["oreja_d", Vector3(8, 0, 12), 0.4, 2], ["cola_0", Vector3(0, 24, 0), 0, 2]]],
				"run": [0.5, [["pata_i0", Vector3(42, 0, 0), 0.0, 1], ["pata_d0", Vector3(42, 0, 0), 0.12, 1], ["pata_i1", Vector3(40, 0, 0), 0.5, 1], ["pata_d1", Vector3(40, 0, 0), 0.62, 1], ["cana_i0", Vector3(-26, 0, 0), 0.25, 1], ["cana_d0", Vector3(-26, 0, 0), 0.37, 1], ["cana_i1", Vector3(22, 0, 0), 0.75, 1], ["cana_d1", Vector3(22, 0, 0), 0.87, 1], ["cuerpo", Vector3(7, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0, 1], ["oreja_i", Vector3(0, 0, 34), 0.3, 1], ["oreja_d", Vector3(0, 0, 34), 0.3, 1], ["llamita", "e", 0.8, 0, 3]]]}
		&"rueda_relevo": # rueda para adelante y para atrás, buscando la huella; el eje la sigue con la cara derecha
			return {"idle": [3.8, [["llanta", Vector3(12, 0, 0), 0, 1], ["eje", Vector3(0, 0, 3), 0.2, 1], ["cara", Vector3(4, 10, 0), 0.3, 1], ["gancho", Vector3(8, 0, 4), 0.1, 2], ["rienda_0", Vector3(8, 0, 0), 0.4, 1], ["lumbre", "e", 0.4, 0, 3]]],
				"walk": [1.5, [["llanta", Vector3(70, 0, 0), 0, 1], ["eje", Vector3(0, 6, 7), 0.25, 1], ["cara", Vector3(6, 0, 0), 0.4, 1], ["gancho", Vector3(18, 0, 6), 0.2, 1], ["rienda_0", Vector3(22, 0, 0), 0.5, 1], ["rienda_1", Vector3(20, 0, 0), 0.7, 1]]],
				"run": [0.7, [["llanta", Vector3(120, 0, 0), 0, 1], ["eje", Vector3(0, 8, 12), 0.25, 1], ["eje", "p", Vector3(0, 0.08, 0), 0, 1], ["cara", Vector3(12, 0, 0), 0.4, 1], ["gancho", Vector3(40, 0, 10), 0.2, 1], ["rienda_0", Vector3(44, 0, 0), 0.5, 1], ["rienda_1", Vector3(34, 0, 0), 0.7, 1]]]}
		&"sello_real": # avanza a sellazos: cada salto deja una marca
			return {"idle": [4.0, [["mango", Vector3(2, 0, 3), 0, 1], ["cabeza", Vector3(3, 14, 0), 0.2, 1], ["corona_aro", Vector3(4, 0, 5), 0.4, 1], ["gema", "e", 0.4, 0, 2], ["antebrazo_i", Vector3(8, 0, 0), 0, 1], ["antebrazo_d", Vector3(8, 0, 0), 0.5, 1]]],
				"walk": [1.2, [["matriz", "p", Vector3(0, 0.14, 0), 0, 1], ["matriz", Vector3(5, 0, 4), 0.25, 1], ["mango", Vector3(6, 0, 0), 0.4, 1], ["cabeza", Vector3(6, 0, 0), 0.5, 1], ["brazo_i", Vector3(0, 0, 14), 0.1, 1], ["brazo_d", Vector3(0, 0, 14), 0.1, 1], ["corona_aro", "p", Vector3(0, 0.03, 0), 0.6, 1]]],
				"run": [0.7, [["matriz", "p", Vector3(0, 0.3, 0), 0, 1], ["matriz", Vector3(9, 0, 6), 0.25, 1], ["mango", Vector3(10, 0, 0), 0.4, 1], ["cabeza", Vector3(10, 0, 0), 0.5, 1], ["brazo_i", Vector3(0, 0, 34), 0.1, 1], ["brazo_d", Vector3(0, 0, 34), 0.1, 1], ["corona_aro", "p", Vector3(0, 0.07, 0), 0.6, 1]]]}
		&"sepulturero_sobres": # paso de cortejo, con la pala de bastón y la saca que lo tira para atrás
			return {"idle": [4.4, [["torso", Vector3(3, 0, 2), 0, 1], ["cabeza", Vector3(5, 14, 0), 0.2, 1], ["saca", Vector3(3, 0, 4), 0.4, 1], ["asomado_1", Vector3(6, 0, 6), 0, 2], ["antebrazo_d", Vector3(4, 0, 0), 0.1, 1], ["sobre_1", "p", Vector3(0, 0.02, 0), 0, 1]]],
				"walk": [1.7, _bipedo(20, 20) + [["cadera", "p", Vector3(0, 0.03, 0), 0, 2], ["torso", Vector3(3, 6, 4), 0.25, 1], ["saca", Vector3(6, 0, 8), 0.4, 1], ["brazo_d", Vector3(14, 0, 0), 0, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["cabeza", Vector3(4, 0, 0), 0, 2]]],
				"run": [0.95, _bipedo(32, 36) + [["cadera", "p", Vector3(0, 0.06, 0), 0, 2], ["torso", Vector3(5, 10, 6), 0.25, 1], ["saca", Vector3(12, 0, 14), 0.4, 1], ["brazo_d", Vector3(18, 0, 0), 0, 1], ["brazo_i", Vector3(32, 0, 0), 0.5, 1], ["asomado_0", Vector3(14, 0, 0), 0, 2], ["asomado_2", Vector3(14, 0, 0), 0.5, 2]]]}
		&"tintero_errante": # camina con cuidado de no volcarse y la tinta no le hace caso
			return {"idle": [3.0, [["ola", Vector3(6, 0, 8), 0, 1], ["tapa", Vector3(6, 0, 0), 0.2, 1], ["canon", Vector3(3, 0, 5), 0, 1], ["barba", Vector3(0, 10, 0), 0.2, 1], ["derrame", "e", 0.2, 0, 1], ["bandeja", "p", Vector3(0, 0.012, 0), 0, 1]]],
				"walk": [0.9, _pasos(2, Vector3(24, 0, 0)) + [["bandeja", Vector3(3, 0, 4), 0.25, 1], ["ola", Vector3(12, 0, 14), 0.5, 1], ["tapa", Vector3(12, 0, 0), 0.1, 2], ["canon", Vector3(10, 0, 8), 0.4, 1]]],
				"run": [0.5, _pasos(2, Vector3(38, 0, 0)) + [["bandeja", Vector3(6, 0, 6), 0.25, 1], ["bandeja", "p", Vector3(0, 0.06, 0), 0, 1], ["ola", Vector3(20, 0, 18), 0.5, 1], ["tapa", Vector3(28, 0, 0), 0.1, 1], ["canon", Vector3(22, 0, 10), 0.4, 1], ["barba", Vector3(0, 20, 0), 0.6, 1]]]}
		&"velon_duelo": # se arrastra entero y la llama se inclina para el lado contrario
			return {"idle": [4.8, [["llama", "e", 0.25, 0, 3], ["lengua", Vector3(0, 0, 22), 0, 2], ["torso", Vector3(2, 0, 2), 0, 1], ["cabeza", Vector3(5, 6, 0), 0.2, 1], ["antebrazo_i", Vector3(6, 0, 0), 0.3, 1], ["llamita", "e", 0.4, 0.3, 3]]],
				"walk": [1.8, [["falda", "p", Vector3(0, 0.05, 0), 0, 1], ["falda", Vector3(3, 6, 4), 0.25, 1], ["torso", Vector3(4, 0, 3), 0.4, 1], ["llama", Vector3(14, 0, 0), 0.5, 1], ["llama", "e", 0.3, 0, 3], ["brazo_i", Vector3(10, 0, 0), 0.5, 1], ["brazo_d", Vector3(10, 0, 0), 0, 1]]],
				"run": [1.0, [["falda", "p", Vector3(0, 0.1, 0), 0, 1], ["falda", Vector3(6, 9, 6), 0.25, 1], ["torso", Vector3(8, 0, 5), 0.4, 1], ["llama", Vector3(30, 0, 0), 0.5, 1], ["llama", "e", 0.6, 0, 3], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0, 1]]]}
	return {}


## Golpes por poses: [t, {articulación: grados | "p:art": metros | "e:art": escala}]. El motor estira el gesto para que el
## segundo 1.0 caiga justo cuando sale el golpe: ahí va siempre la clave más fuerte.
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"avispon_cera": # dobla la panza y sella / suelta la carta y abre las alas para mandar las copias
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.2), "anillo_0": Vector3(24, 0, 0), "anillo_1": Vector3(16, 0, 0)}], [1.0, {"cuerpo": Vector3(46, 0, 0), "p:cuerpo": Vector3(0, -0.25, -0.35), "anillo_0": Vector3(30, 0, 0), "anillo_1": Vector3(34, 0, 0), "anillo_2": Vector3(34, 0, 0), "anillo_3": Vector3(24, 0, 0), "e:gota": Vector3(1.8, 1.8, 1.8)}], [1.4, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.65, {"p:cuerpo": Vector3(0, 0.35, 0.1), "cuerpo": Vector3(-14, 0, 0), "p:carta": Vector3(0, 0.12, -0.05), "carta": Vector3(-30, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [1.0, {"p:cuerpo": Vector3(0, 0.1, -0.1), "cuerpo": Vector3(16, 0, 0), "p:carta": Vector3(0, -0.1, -0.3), "carta": Vector3(40, 60, 0), "e:carta": Vector3(1.5, 1, 1.5), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}],
				[1.6, {"p:cuerpo": Vector3(0, 0.22, 0), "carta": Vector3(20, 180, 0), "ala_i": Vector3(0, 0, -20), "ala_d": Vector3(0, 0, 20)}], [2.4, {"carta": Vector3(0, 310, 0)}]]]
		&"babosa_miel": # estira el cuello y lame / hincha las gotas y las larga
			hit = "cuello"
			o["attack_a"] = [1.7, [[0.0, {}], [0.65, {"cuello": Vector3(30, 0, 0), "cabeza": Vector3(20, 0, 0), "p:lomo_0": Vector3(0, 0.04, 0.12)}], [1.0, {"cuello": Vector3(-24, 0, 0), "cabeza": Vector3(16, 0, 0), "p:lomo_0": Vector3(0, 0, -0.16), "e:boca": Vector3(1.4, 1.4, 1.3), "hilo_miel": Vector3(80, 0, 0), "e:hilo_miel": Vector3(1.6, 2.4, 1.6)}], [1.7, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuello": Vector3(34, 0, 0), "e:gota_0": Vector3(1.4, 1.5, 1.4), "e:gota_1": Vector3(1.4, 1.5, 1.4), "e:gota_2": Vector3(1.5, 1.7, 1.5), "e:gota_3": Vector3(1.5, 1.7, 1.5), "p:lomo_1": Vector3(0, 0.1, 0)}], [1.0, {"cuello": Vector3(-26, 0, 0), "e:gota_0": Vector3(0.5, 0.5, 0.5), "e:gota_2": Vector3(0.5, 0.5, 0.5), "e:gota_3": Vector3(0.5, 0.5, 0.5), "p:lomo_1": Vector3(0, -0.06, 0), "e:resplandor": Vector3(2.4, 2.4, 2.4)}],
				[1.8, {"cuello": Vector3(-10, 0, 0), "e:gota_0": Vector3(0.7, 0.7, 0.7), "e:gota_2": Vector3(0.8, 0.8, 0.8), "e:gota_3": Vector3(0.6, 0.6, 0.6), "e:resplandor": Vector3(1.6, 1.6, 1.6)}], [2.6, {}]]]
		&"caracol_buzon": # abre la tapa entera y la cierra de golpe / escupe las estampillas por la ranura
			hit = "caja"
			o["attack_a"] = [1.8, [[0.0, {}], [0.7, {"caja": Vector3(16, 0, 0), "tapa": Vector3(110, 0, 0), "cuello": Vector3(20, 0, 0)}], [1.0, {"caja": Vector3(-24, 0, 0), "tapa": Vector3(-6, 0, 0), "cuello": Vector3(-30, 0, 0), "p:caja": Vector3(0, 0, -0.14)}], [1.25, {"caja": Vector3(-20, 0, 0), "tapa": Vector3(46, 0, 0), "cuello": Vector3(-24, 0, 0)}], [1.4, {"caja": Vector3(-22, 0, 0), "tapa": Vector3(-4, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"caja": Vector3(12, 0, 0), "e:caja": Vector3(1.06, 0.92, 1.06), "tapa": Vector3(30, 0, 0), "asta": Vector3(80, 0, 0)}], [1.0, {"caja": Vector3(-10, 0, 0), "e:caja": Vector3(0.96, 1.1, 0.96), "tapa": Vector3(130, 0, 0), "asta": Vector3(0, 0, 0), "p:carta_0": Vector3(0, 0.02, -0.4), "p:carta_1": Vector3(0, 0.02, -0.46)}],
				[1.8, {"tapa": Vector3(120, 0, 0), "asta": Vector3(0, 0, 0), "p:carta_0": Vector3(0, 0, -0.1)}], [2.6, {}]]]
		&"ciervo_timbres": # baja la cabeza y cornea / se para en dos patas y sacude todas las campanillas
			hit = "cuello"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"cuello": Vector3(18, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.16), "pata_i0": Vector3(34, 0, 0), "cana_i0": Vector3(-50, 0, 0)}], [1.0, {"cuello": Vector3(-64, 0, 0), "cabeza": Vector3(-30, 0, 0), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3), "timbre_i0": Vector3(50, 0, 0), "timbre_d0": Vector3(50, 0, 0)}], [1.25, {"cuello": Vector3(-20, 0, 0), "cabeza": Vector3(20, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_i0": Vector3(-70, 0, 0), "cana_d0": Vector3(-60, 0, 0), "pata_i1": Vector3(-30, 0, 0), "pata_d1": Vector3(-30, 0, 0), "cuello": Vector3(10, 0, 0)}], [1.0, {"cuerpo": Vector3(-4, 0, 0), "cuello": Vector3(16, 0, 34), "timbre_i1": Vector3(60, 0, 40), "timbre_d1": Vector3(60, 0, 40), "timbre_i2": Vector3(50, 0, 40), "timbre_d2": Vector3(50, 0, 40), "cencerro": Vector3(50, 0, 0)}],
				[1.35, {"cuello": Vector3(16, 0, -34), "timbre_i1": Vector3(-60, 0, -40), "timbre_d1": Vector3(-60, 0, -40), "cencerro": Vector3(-40, 0, 0)}], [1.7, {"cuello": Vector3(12, 0, 24), "timbre_i2": Vector3(40, 0, 0), "timbre_d2": Vector3(40, 0, 0)}], [2.6, {}]]]
		&"cizalla_andante": # baja la palanca de atrás hacia adelante / corta cinco veces en el lugar, girando la tabla
			hit = "tabla"
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"brazo": Vector3(46, 0, 0), "tabla": Vector3(8, 0, 6)}], [1.0, {"brazo": Vector3(-54, 0, 0), "tabla": Vector3(-5, 0, -4), "p:tabla": Vector3(0, 0, -0.18), "mango": Vector3(24, 0, 0)}], [1.15, {"brazo": Vector3(-50, 0, 0), "tabla": Vector3(-4, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"brazo": Vector3(50, 0, 0), "p:tabla": Vector3(0, 0.08, 0), "tijera_i": Vector3(0, 34, 0), "tijera_d": Vector3(0, 34, 0)}], [1.0, {"brazo": Vector3(-54, 0, 0), "p:tabla": Vector3(0, -0.02, 0), "resma": Vector3(0, 40, 0)}], [1.3, {"brazo": Vector3(20, 0, 0), "resma": Vector3(0, 90, 0), "hoja_suelta": Vector3(20, 0, 0)}], [1.5, {"brazo": Vector3(-54, 0, 0), "resma": Vector3(0, 90, 0)}], [1.8, {"brazo": Vector3(20, 0, 0), "resma": Vector3(0, 180, 0), "hoja_suelta": Vector3(20, 0, 0)}],
				[2.0, {"brazo": Vector3(-54, 0, 0), "resma": Vector3(0, 180, 0)}], [2.8, {"resma": Vector3(0, 180, 0)}]]]
		&"copista_hueco": # clava los dos plumines y corre el carro / apoya el carbónico y aprieta
			hit = "tronco"
			o["attack_a"] = [1.8, [[0.0, {}], [0.7, {"tronco": Vector3(8, 16, 0), "rama_i": Vector3(60, 0, 20), "rama_d": Vector3(70, 0, 20), "antebrazo_i": Vector3(30, 0, 0), "antebrazo_d": Vector3(30, 0, 0)}], [1.0, {"tronco": Vector3(-16, 0, 0), "rama_i": Vector3(24, 0, -30), "rama_d": Vector3(24, 0, -30), "antebrazo_i": Vector3(-26, 0, 0), "antebrazo_d": Vector3(-26, 0, 0), "copa": Vector3(-10, 0, 0)}], [1.45, {"tronco": Vector3(-14, 26, 0), "rama_i": Vector3(24, 0, -10), "rama_d": Vector3(24, 0, 10)}], [1.8, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"tronco": Vector3(12, 0, 0), "rama_i": Vector3(90, 0, 20), "rama_d": Vector3(90, 0, 20), "e:hueco": Vector3(1.2, 1.1, 1.2), "gajo_i": Vector3(10, 0, 14), "gajo_d": Vector3(10, 0, 14)}], [1.0, {"tronco": Vector3(-24, 0, 0), "rama_i": Vector3(10, 0, 0), "rama_d": Vector3(10, 0, 0), "carbon": Vector3(66, 0, 0), "e:letra_0": Vector3(2.2, 2.2, 2.2), "e:letra_2": Vector3(2.2, 2.2, 2.2), "gajo_i": Vector3(-14, 0, 0), "gajo_d": Vector3(-14, 0, 0)}],
				[1.4, {"tronco": Vector3(-8, 0, 0), "carbon": Vector3(20, 0, 0), "rama_i": Vector3(30, 0, 0), "rama_d": Vector3(30, 0, 0)}], [1.75, {"tronco": Vector3(-20, 0, 0), "carbon": Vector3(60, 0, 0), "e:letra_1": Vector3(2, 2, 2), "e:letra_3": Vector3(2, 2, 2)}], [2.8, {}]]]
		&"corneja_luto": # abre la capa y pica por el medio / levanta la cruz y la planta
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"cuerpo": Vector3(14, 0, 0), "ala_i": Vector3(-20, 0, 80), "ala_d": Vector3(-20, 0, 80), "cuello": Vector3(30, 0, 0)}], [1.0, {"cuerpo": Vector3(-10, 0, 0), "ala_i": Vector3(70, 0, 40), "ala_d": Vector3(70, 0, 40), "cuello": Vector3(6, 0, 0)}], [1.3, {"cuerpo": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, -0.02, -0.2), "cuello": Vector3(-46, 0, 0), "cabeza": Vector3(16, 0, 0), "ala_i": Vector3(0, 0, 50), "ala_d": Vector3(0, 0, 50)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(20, 0, -8), "p:cuerpo": Vector3(0, 0.1, 0), "pata_d0": Vector3(56, 0, 0), "cana_d0": Vector3(-20, 0, 0), "ala_i": Vector3(0, 0, 60), "ala_d": Vector3(0, 0, 60), "cabeza": Vector3(-20, 0, 0)}], [1.0, {"cuerpo": Vector3(-12, 0, 0), "pata_d0": Vector3(14, 0, 0), "ala_i": Vector3(0, 0, 14), "ala_d": Vector3(0, 0, 14), "cuello": Vector3(-20, 0, 0), "mandibula": Vector3(-24, 0, 0)}],
				[1.8, {"cuello": Vector3(24, 0, 0), "mandibula": Vector3(-30, 0, 0), "cabeza": Vector3(-20, 20, 0), "ala_i": Vector3(0, 0, 24), "ala_d": Vector3(0, 0, 24)}], [2.6, {}]]]
		&"escribano_ciego": # rasguña y después entra con la pluma / escribe en el aire, de izquierda a derecha
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"torso": Vector3(8, -30, 0), "brazo_i": Vector3(80, 0, 40), "antebrazo_i": Vector3(20, 0, 0)}], [1.0, {"torso": Vector3(-14, 30, 0), "brazo_i": Vector3(50, 0, -30), "antebrazo_i": Vector3(-30, 0, 0), "dedo_0": Vector3(20, 0, -14), "dedo_3": Vector3(20, 0, 14)}], [1.3, {"torso": Vector3(-20, -26, 0), "brazo_d": Vector3(54, 0, -10), "antebrazo_d": Vector3(-30, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.7, {"torso": Vector3(6, 34, 0), "brazo_d": Vector3(50, 0, -50), "antebrazo_d": Vector3(10, 0, 0), "cabeza": Vector3(-20, -30, 0)}], [1.0, {"torso": Vector3(-10, 24, 0), "brazo_d": Vector3(66, 0, -40), "antebrazo_d": Vector3(-20, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [1.5, {"torso": Vector3(-6, 0, 0), "brazo_d": Vector3(76, 0, 0), "antebrazo_d": Vector3(-10, 0, 0)}], [2.0, {"torso": Vector3(-10, -26, 0), "brazo_d": Vector3(66, 0, 50), "antebrazo_d": Vector3(-20, 0, 0)}],
				[2.3, {"torso": Vector3(-26, 20, 0), "brazo_d": Vector3(40, 0, -40)}], [2.9, {}]]]
		&"galgo_hilo": # se planta y revolea el carretel / baja el pecho y recoge hilo con todo el cuerpo
			hit = "bobina"
			o["attack_a"] = [1.7, [[0.0, {}], [0.6, {"bobina": Vector3(-6, -24, 0), "cuello": Vector3(20, -30, 0), "cola_0": Vector3(0, 40, 0)}], [1.0, {"bobina": Vector3(-4, 20, 0), "cuello": Vector3(-10, 40, 0), "cola_0": Vector3(0, -50, 0), "vuelta_2": Vector3(0, 0, 120)}], [1.35, {"bobina": Vector3(-4, -10, 0), "cuello": Vector3(-10, -30, 0), "cola_0": Vector3(0, 40, 0), "vuelta_2": Vector3(0, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.65, {"bobina": Vector3(8, 0, 0), "cuello": Vector3(30, 0, 0), "mandibula": Vector3(-24, 0, 0)}], [1.0, {"bobina": Vector3(-14, 0, 0), "p:bobina": Vector3(0, -0.06, 0.14), "pata_i0": Vector3(40, 0, 0), "pata_d0": Vector3(40, 0, 0), "cuello": Vector3(-24, 0, 0), "mandibula": Vector3(-4, 0, 0)}], [1.7, {"bobina": Vector3(-14, 0, 14), "p:bobina": Vector3(0, -0.06, 0.18), "pata_i0": Vector3(40, 0, 0), "pata_d0": Vector3(40, 0, 0), "cuello": Vector3(-20, 24, 0), "vuelta_0": Vector3(0, 0, 130), "vuelta_4": Vector3(0, 0, 130)}],
				[2.2, {"bobina": Vector3(-10, 0, -14), "p:bobina": Vector3(0, -0.04, 0.1), "pata_i0": Vector3(30, 0, 0), "pata_d0": Vector3(30, 0, 0), "cuello": Vector3(-20, -24, 0), "vuelta_0": Vector3(0, 0, 260), "vuelta_4": Vector3(0, 0, 260)}], [2.8, {"vuelta_0": Vector3(0, 0, 360), "vuelta_4": Vector3(0, 0, 360)}]]]
		&"grillo_clave": # levanta las patas de atrás y golpea la puerta / toca la contraseña en el lomo
			hit = "cuerpo"
			o["attack_a"] = [1.9, [[0.0, {}], [0.65, {"cuerpo": Vector3(-12, 0, 0), "muslo_i": Vector3(-30, 0, 0), "muslo_d": Vector3(-30, 0, 0), "tibia_i": Vector3(20, 0, 0), "tibia_d": Vector3(20, 0, 0)}], [1.0, {"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.2, -0.2), "muslo_i": Vector3(44, 0, 0), "muslo_d": Vector3(44, 0, 0), "tibia_i": Vector3(-14, 0, 0), "tibia_d": Vector3(-14, 0, 0)}], [1.2, {"cuerpo": Vector3(4, 0, 0), "muslo_i": Vector3(10, 0, 0), "muslo_d": Vector3(10, 0, 0)}], [1.5, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.24, -0.24), "muslo_i": Vector3(48, 0, 0), "muslo_d": Vector3(48, 0, 0), "tibia_i": Vector3(-16, 0, 0), "tibia_d": Vector3(-16, 0, 0)}], [1.9, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"cuerpo": Vector3(10, 0, 0), "rasquido_i": Vector3(0, 0, -50), "rasquido_d": Vector3(0, 0, -50), "antena_i": Vector3(40, 0, 0), "antena_d": Vector3(40, 0, 0)}], [1.0, {"cuerpo": Vector3(-6, 0, 0), "p:tecla_1": Vector3(0, -0.03, 0), "rasquido_i": Vector3(0, 0, 10), "rasquido_d": Vector3(0, 0, 10), "antena_i": Vector3(-30, 0, 0), "antena_d": Vector3(-30, 0, 0)}], [1.3, {"cuerpo": Vector3(3, 0, 0), "p:tecla_4": Vector3(0, -0.03, 0), "rasquido_i": Vector3(0, 0, -40)}], [1.6, {"cuerpo": Vector3(-6, 0, 0), "p:tecla_2": Vector3(0, -0.03, 0), "rasquido_d": Vector3(0, 0, -40)}],
				[2.0, {"cuerpo": Vector3(3, 0, 0), "p:tecla_5": Vector3(0, -0.03, 0), "rasquido_i": Vector3(0, 0, -40)}], [2.2, {"cuerpo": Vector3(-6, 0, 0), "p:tecla_3": Vector3(0, -0.03, 0), "rasquido_d": Vector3(0, 0, -40)}], [2.8, {}]]]
		&"lechuza_actas": # cae con las dos garras adelante / queda suspendida y lee moviendo toda la cabeza
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, 0.35, 0.2), "cuerpo": Vector3(-10, 0, 0), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [1.0, {"p:cuerpo": Vector3(0, -0.35, -0.4), "cuerpo": Vector3(40, 0, 0), "pata_i0": Vector3(50, 0, 14), "pata_d0": Vector3(50, 0, 14), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "cabeza": Vector3(-34, 0, 0)}], [1.2, {"p:cuerpo": Vector3(0, -0.1, -0.2), "cuerpo": Vector3(20, 0, 0), "ala_i": Vector3(0, 0, 40), "ala_d": Vector3(0, 0, -40)}], [1.4, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.7, {"p:cuerpo": Vector3(0, 0.25, 0), "ala_i": Vector3(0, 0, -24), "ala_d": Vector3(0, 0, 24), "cabeza": Vector3(-10, 0, 0), "e:pupila_i": Vector3(0.5, 1, 0.5), "e:pupila_d": Vector3(0.5, 1, 0.5)}], [1.0, {"p:cuerpo": Vector3(0, 0.2, 0), "cabeza": Vector3(0, 44, 0), "e:pupila_i": Vector3(2, 1, 2), "e:pupila_d": Vector3(2, 1, 2), "mano_i": Vector3(0, 0, -30), "mano_d": Vector3(0, 0, 30)}], [1.4, {"p:cuerpo": Vector3(0, 0.2, 0), "cabeza": Vector3(0, -44, 0), "e:pupila_i": Vector3(2, 1, 2), "e:pupila_d": Vector3(2, 1, 2)}], [1.5, {"p:cuerpo": Vector3(0, 0.18, 0), "cabeza": Vector3(-8, 44, 0), "e:pupila_i": Vector3(2, 1, 2), "e:pupila_d": Vector3(2, 1, 2)}],
				[2.0, {"p:cuerpo": Vector3(0, 0.15, 0), "cabeza": Vector3(-8, -44, 0)}], [2.1, {"p:cuerpo": Vector3(0, 0.12, 0), "cabeza": Vector3(-18, 44, 0)}], [2.5, {"cabeza": Vector3(-18, -44, 0)}], [2.9, {}]]]
		&"liebre_plica": # patalea en el lugar y sale disparada / se pliega entera y se abre de golpe
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.05), "pie_i1": Vector3(-30, 0, 0), "pie_d1": Vector3(-30, 0, 0), "oreja_i": Vector3(-20, 0, 0), "oreja_d": Vector3(-20, 0, 0)}], [1.0, {"cuerpo": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0), "pata_i1": Vector3(-14, 0, 0), "pata_d1": Vector3(14, 0, 0), "oreja_i": Vector3(30, 0, 0), "oreja_d": Vector3(30, 0, 0)}], [1.25, {"cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0.2, -0.5), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(50, 0, 0), "pata_i1": Vector3(-60, 0, 0), "pata_d1": Vector3(-60, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.7, {"e:cuerpo": Vector3(0.9, 0.7, 0.8), "p:cuerpo": Vector3(0, -0.1, 0), "cuello": Vector3(-40, 0, 0), "oreja_i": Vector3(60, 0, 0), "oreja_d": Vector3(60, 0, 0)}], [1.0, {"e:cuerpo": Vector3(1.1, 1.15, 1.1), "p:cuerpo": Vector3(0, 0.34, 0), "cuerpo": Vector3(12, 0, 0), "cuello": Vector3(20, 0, 0), "oreja_i": Vector3(-40, 0, 30), "oreja_d": Vector3(-40, 0, 30), "punta_i": Vector3(-40, 0, 0), "punta_d": Vector3(-40, 0, 0)}],
				[1.5, {"cuerpo": Vector3(4, 90, 0), "oreja_i": Vector3(10, 0, 40), "oreja_d": Vector3(10, 0, 40)}], [2.2, {"cuerpo": Vector3(0, 0, 0)}]]]
		&"mordaza_tipo": # muerde de un lado, del otro y entera / sube el paladar con el volante y lo suelta
			hit = "cadera"
			o["attack_a"] = [1.7, [[0.0, {}], [0.65, {"paladar": Vector3(34, 0, 0), "cadera": Vector3(8, 0, 10)}], [1.0, {"paladar": Vector3(-16, 0, 0), "cadera": Vector3(-14, 14, 8), "p:cadera": Vector3(0, 0, -0.16)}], [1.15, {"paladar": Vector3(24, 0, 0), "cadera": Vector3(-12, 0, 0)}], [1.3, {"paladar": Vector3(-16, 0, 0), "cadera": Vector3(-14, -14, -8), "p:cadera": Vector3(0, 0, -0.18)}], [1.45, {"paladar": Vector3(28, 0, 0), "cadera": Vector3(-10, 0, 0)}], [1.6, {"paladar": Vector3(-16, 0, 0), "cadera": Vector3(-16, 0, 0)}], [1.7, {"cadera": Vector3(-6, 0, 0)}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.35, {"volante": Vector3(0, 120, 0), "p:paladar": Vector3(0, 0.05, 0)}], [0.75, {"volante": Vector3(0, 240, 0), "p:paladar": Vector3(0, 0.12, 0), "paladar": Vector3(14, 0, 0), "p:cadera": Vector3(0, 0.03, 0)}], [1.0, {"volante": Vector3(0, 120, 0), "p:paladar": Vector3(0, -0.12, 0), "paladar": Vector3(-6, 0, 0), "p:lengua": Vector3(0, 0, -0.2), "rodillo": Vector3(120, 0, 0)}], [1.9, {"volante": Vector3(0, 100, 0), "p:paladar": Vector3(0, -0.12, 0), "paladar": Vector3(-6, 0, 0), "p:lengua": Vector3(0, 0, -0.34)}], [2.8, {}]]]
		&"notario_final": # da vuelta una hoja con todo el brazo / tacha el aire cuatro veces mientras gira el halo
			o["attack_a"] = [1.8, [[0.0, {}], [0.65, {"torso": Vector3(4, 40, 0), "brazo_i": Vector3(60, 0, 50), "cabeza": Vector3(0, -30, 0)}], [1.0, {"torso": Vector3(-8, -40, 0), "brazo_i": Vector3(70, 0, -40), "antebrazo_i": Vector3(-30, 0, 0), "cabeza": Vector3(0, 20, 0)}], [1.5, {"torso": Vector3(-8, 40, 0), "brazo_d": Vector3(70, 0, -40), "antebrazo_d": Vector3(-30, 0, 0), "cabeza": Vector3(0, -20, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"torso": Vector3(8, 20, 0), "brazo_d": Vector3(110, 0, 20), "halo": Vector3(0, 0, 60), "p:cadera": Vector3(0, 0.12, 0), "manita_i": Vector3(40, 0, 0), "manita_d": Vector3(40, 0, 0)}], [1.0, {"torso": Vector3(-14, -24, 0), "brazo_d": Vector3(46, 0, -30), "antebrazo_d": Vector3(-24, 0, 0), "halo": Vector3(0, 0, 120), "e:halo": Vector3(1.15, 1.15, 1.15)}], [1.35, {"torso": Vector3(-4, 20, 0), "brazo_d": Vector3(90, 0, 40), "halo": Vector3(0, 0, 160), "e:halo": Vector3(1.15, 1.15, 1.15)}], [1.6, {"torso": Vector3(-14, -24, 0), "brazo_d": Vector3(46, 0, -30), "antebrazo_d": Vector3(-24, 0, 0), "halo": Vector3(0, 0, 200), "e:halo": Vector3(1.2, 1.2, 1.2)}],
				[1.95, {"torso": Vector3(-4, 20, 0), "brazo_d": Vector3(90, 0, 40), "halo": Vector3(0, 0, 250)}], [2.2, {"torso": Vector3(-14, -24, 0), "brazo_d": Vector3(46, 0, -30), "antebrazo_d": Vector3(-24, 0, 0), "halo": Vector3(0, 0, 300)}], [3.0, {"halo": Vector3(0, 0, 360)}]]]
		&"panalero": # descarga el puño de seis caras / ahúma la espalda y la colmena se agranda
			o["attack_a"] = [1.8, [[0.0, {}], [0.7, {"torso": Vector3(14, -26, 0), "brazo_d": Vector3(120, 0, 20), "antebrazo_d": Vector3(30, 0, 0)}], [1.0, {"torso": Vector3(-24, 20, 0), "brazo_d": Vector3(36, 0, -10), "antebrazo_d": Vector3(-34, 0, 0), "e:alveolo": Vector3(1.3, 1, 1.3)}], [1.3, {"torso": Vector3(-22, 16, 0), "brazo_d": Vector3(32, 0, -8), "antebrazo_d": Vector3(-30, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"torso": Vector3(18, 0, 0), "brazo_i": Vector3(110, 0, 10), "antebrazo_i": Vector3(30, 0, 0), "e:colmena": Vector3(0.9, 0.9, 0.9), "cabeza": Vector3(14, 0, 0)}], [1.0, {"torso": Vector3(-30, 0, 0), "brazo_i": Vector3(50, 0, 30), "e:colmena": Vector3(1.25, 1.2, 1.25), "e:celda_0": Vector3(1.6, 1.8, 1.6), "e:celda_3": Vector3(1.6, 1.8, 1.6), "e:celda_6": Vector3(1.6, 1.8, 1.6), "cabeza": Vector3(-10, 0, 0)}],
				[1.9, {"torso": Vector3(-24, 0, 0), "brazo_i": Vector3(40, 0, 24), "e:colmena": Vector3(1.12, 1.15, 1.12), "e:celda_0": Vector3(1.3, 1.4, 1.3)}], [2.8, {}]]]
		&"polilla_margen": # abre las alas y muerde los costados / se envuelve en ellas y suelta el polvo
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, 0.25, 0.1), "ala_i": Vector3(0, -40, -20), "ala_d": Vector3(0, 40, 20)}], [1.0, {"p:cuerpo": Vector3(0, -0.25, -0.3), "cuerpo": Vector3(-24, 0, 0), "ala_i": Vector3(0, 50, 10), "ala_d": Vector3(0, -50, -10), "trompa": Vector3(-50, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"ala_i": Vector3(0, 74, 0), "ala_d": Vector3(0, -74, 0), "alita_i": Vector3(0, 60, 0), "alita_d": Vector3(0, -60, 0), "bloque_0": Vector3(20, 0, 0), "e:bloque_1": Vector3(1.3, 1.2, 1.3)}], [1.0, {"p:cuerpo": Vector3(0, 0.2, 0), "cuerpo": Vector3(16, 0, 0), "ala_i": Vector3(0, -40, -30), "ala_d": Vector3(0, 40, 30), "alita_i": Vector3(0, -30, 0), "alita_d": Vector3(0, 30, 0), "e:bloque_1": Vector3(0.8, 0.9, 0.8), "bloque_0": Vector3(-20, 0, 0)}],
				[1.8, {"p:cuerpo": Vector3(0, 0.1, 0), "ala_i": Vector3(0, 30, 0), "ala_d": Vector3(0, -30, 0)}], [2.6, {}]]]
		&"rastreador_lacre": # muerde y sacude / clava el sello de la nariz en el piso y sopla
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, -0.06, 0.18), "cuello": Vector3(26, 0, 0), "mandibula": Vector3(-34, 0, 0), "pata_i0": Vector3(20, 0, 0), "pata_d0": Vector3(20, 0, 0)}], [1.0, {"p:cuerpo": Vector3(0, 0.03, -0.3), "cuello": Vector3(-16, -34, 0), "cabeza": Vector3(0, 0, -20), "mandibula": Vector3(-4, 0, 0), "oreja_i": Vector3(0, 0, 60), "oreja_d": Vector3(0, 0, 20)}], [1.2, {"p:cuerpo": Vector3(0, 0.03, -0.3), "cuello": Vector3(-16, 34, 0), "cabeza": Vector3(0, 0, 20), "oreja_i": Vector3(0, 0, 20), "oreja_d": Vector3(0, 0, 60)}], [1.5, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.65, {"cuello": Vector3(34, 0, 0), "cabeza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.03, 0.08), "e:llamita": Vector3(1.8, 1.8, 1.8)}], [1.0, {"cuello": Vector3(-46, 0, 0), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(-7, 0, 0), "e:sello_nariz": Vector3(1.3, 1, 1.3), "e:llamita": Vector3(2.6, 3, 2.6)}], [1.6, {"cuello": Vector3(-40, 20, 0), "cabeza": Vector3(-16, 0, 0), "cuerpo": Vector3(-5, 0, 0), "cola_0": Vector3(-30, 0, 0)}], [2.4, {}]]]
		&"rueda_relevo": # se inclina y pasa por arriba / gira en el lugar y larga la huella
			hit = "eje"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"p:eje": Vector3(0, 0, 0.35), "llanta": Vector3(60, 0, 0), "eje": Vector3(8, 0, 0)}], [1.0, {"p:eje": Vector3(0, 0.06, -0.55), "llanta": Vector3(-90, 0, 0), "eje": Vector3(-10, 0, 0), "rienda_0": Vector3(-60, 0, 0), "gancho": Vector3(-40, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"llanta": Vector3(80, 0, 0), "eje": Vector3(0, 20, 0), "e:lumbre": Vector3(2, 2, 2)}], [1.0, {"llanta": Vector3(-60, 0, 0), "eje": Vector3(0, -40, 14), "rienda_0": Vector3(60, 0, 0), "gancho": Vector3(0, 0, 50)}], [1.5, {"llanta": Vector3(-190, 0, 0), "eje": Vector3(0, -140, 14), "rienda_0": Vector3(70, 0, 0), "gancho": Vector3(0, 0, 50)}], [2.0, {"llanta": Vector3(-300, 0, 0), "eje": Vector3(0, -250, 10), "rienda_0": Vector3(50, 0, 0), "gancho": Vector3(0, 0, 30)}], [2.8, {"llanta": Vector3(-360, 0, 0), "eje": Vector3(0, -360, 0)}]]]
		&"sello_real": # salta y cae a plomo / desenrolla la orden y sella tres veces más
			hit = "mango"
			o["attack_a"] = [1.8, [[0.0, {}], [0.45, {"e:mango": Vector3(1.06, 0.86, 1.06)}], [0.75, {"p:matriz": Vector3(0, 0.75, 0), "matriz": Vector3(10, 0, 0), "brazo_i": Vector3(0, 0, 60), "brazo_d": Vector3(0, 0, 60), "p:corona_aro": Vector3(0, 0.1, 0)}], [1.0, {"p:matriz": Vector3(0, -0.02, 0), "e:mango": Vector3(1.12, 0.8, 1.12), "brazo_i": Vector3(0, 0, -10), "brazo_d": Vector3(0, 0, -10), "cabeza": Vector3(-14, 0, 0)}], [1.3, {"e:mango": Vector3(0.98, 1.05, 0.98)}], [1.8, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"brazo_i": Vector3(80, 0, 0), "brazo_d": Vector3(80, 0, 0), "orden": Vector3(0, 0, 20), "cabeza": Vector3(-20, 0, 0), "e:gema": Vector3(1.8, 1.8, 1.8)}], [1.0, {"brazo_i": Vector3(40, 0, 40), "brazo_d": Vector3(110, 0, 20), "e:orden": Vector3(2, 1, 2), "p:matriz": Vector3(0, 0.3, 0), "e:gema": Vector3(2.4, 2.4, 2.4)}], [1.15, {"p:matriz": Vector3(0, -0.02, 0), "brazo_d": Vector3(40, 0, 0), "e:mango": Vector3(1.08, 0.88, 1.08)}], [1.55, {"p:matriz": Vector3(0, 0.3, 0), "brazo_d": Vector3(110, 0, 20)}],
				[1.7, {"p:matriz": Vector3(0, -0.02, 0), "brazo_d": Vector3(40, 0, 0), "e:mango": Vector3(1.08, 0.88, 1.08)}], [2.1, {"p:matriz": Vector3(0, 0.3, 0), "brazo_d": Vector3(110, 0, 20)}], [2.3, {"p:matriz": Vector3(0, -0.02, 0), "brazo_d": Vector3(40, 0, 0), "e:mango": Vector3(1.08, 0.88, 1.08)}], [3.0, {}]]]
		&"sepulturero_sobres": # planazo y tierra por encima del hombro / hunde la pala y tapa
			o["attack_a"] = [1.8, [[0.0, {}], [0.7, {"torso": Vector3(16, -30, 0), "brazo_d": Vector3(80, 0, 30), "pala": Vector3(20, 0, 0)}], [1.0, {"torso": Vector3(-18, 24, 0), "brazo_d": Vector3(24, 0, -20), "antebrazo_d": Vector3(-20, 0, 0), "pala": Vector3(20, 0, 0), "saca": Vector3(-10, 0, 0)}], [1.35, {"torso": Vector3(10, 10, 0), "brazo_d": Vector3(90, 0, 0), "pala": Vector3(-30, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"torso": Vector3(12, 0, 0), "brazo_d": Vector3(60, 0, 0), "brazo_i": Vector3(50, 0, -10), "pala": Vector3(70, 0, 0)}], [1.0, {"torso": Vector3(-20, 0, 0), "brazo_d": Vector3(10, 0, -10), "brazo_i": Vector3(20, 0, -20), "antebrazo_d": Vector3(-20, 0, 0), "pala": Vector3(60, 0, 0)}], [1.5, {"torso": Vector3(6, -40, 0), "brazo_d": Vector3(50, 0, 0), "brazo_i": Vector3(40, 0, 0), "pala": Vector3(10, 0, 0)}], [1.8, {"torso": Vector3(-18, 0, 0), "brazo_d": Vector3(10, 0, -10), "pala": Vector3(60, 0, 0)}], [2.3, {"torso": Vector3(4, 40, 0), "brazo_d": Vector3(50, 0, 0), "pala": Vector3(10, 0, 0)}], [3.0, {}]]]
		&"tintero_errante": # se inclina y vuelca de costado / se agacha y la tinta salta para los dos lados
			hit = "bandeja"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"frasco": Vector3(12, 0, -16), "tapa": Vector3(20, 0, 0), "ola": Vector3(-14, 0, 0)}], [1.0, {"frasco": Vector3(-30, 0, 20), "p:frasco": Vector3(0, 0.12, 0), "tapa": Vector3(80, 0, 0), "ola": Vector3(26, 0, 0), "e:derrame": Vector3(2.2, 1.8, 2.2), "canon": Vector3(-20, 0, 0)}], [1.3, {"frasco": Vector3(-24, 0, -10), "p:frasco": Vector3(0, 0.1, 0), "tapa": Vector3(60, 0, 0), "e:derrame": Vector3(1.6, 1.6, 1.6)}], [1.6, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"e:frasco": Vector3(1.05, 0.88, 1.05), "tapa": Vector3(10, 0, 0), "barba": Vector3(0, 60, 0), "ola": Vector3(0, 0, 20)}], [1.0, {"e:frasco": Vector3(0.95, 1.14, 0.95), "tapa": Vector3(100, 0, 0), "p:ola": Vector3(0, 0.08, 0), "ola": Vector3(0, 0, -24), "canon": Vector3(20, 0, 30), "e:gota_i": Vector3(2.2, 1.6, 2.2)}], [1.9, {"tapa": Vector3(80, 0, 0), "ola": Vector3(0, 0, 24), "canon": Vector3(10, 0, -30), "e:gota_d": Vector3(2.2, 1.6, 2.2)}], [2.8, {}]]]
		&"velon_duelo": # agacha la llama y prende el piso / alza las dos manos y apaga las velas de a una
			o["attack_a"] = [1.7, [[0.0, {}], [0.65, {"torso": Vector3(12, 0, 0), "cabeza": Vector3(16, 0, 0), "e:llama": Vector3(0.7, 1.5, 0.7)}], [1.0, {"torso": Vector3(-34, 0, 0), "cabeza": Vector3(-46, 0, 0), "llama": Vector3(-30, 0, 0), "e:llama": Vector3(1.6, 1.8, 1.6), "brazo_i": Vector3(-20, 0, 20), "brazo_d": Vector3(-20, 0, 20)}], [1.7, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"brazo_i": Vector3(80, 0, 40), "brazo_d": Vector3(80, 0, 40), "e:llama": Vector3(1.5, 2, 1.5), "cabeza": Vector3(14, 0, 0)}], [1.0, {"brazo_i": Vector3(50, 0, 60), "brazo_d": Vector3(50, 0, 60), "e:llama": Vector3(0.4, 0.4, 0.4), "e:llamita": Vector3(2.6, 2.4, 2.6), "torso": Vector3(-8, 0, 0)}], [1.9, {"brazo_i": Vector3(60, 0, 20), "brazo_d": Vector3(70, 0, -20), "apagador": Vector3(-40, 0, 0), "e:llama": Vector3(0.5, 0.6, 0.5), "torso": Vector3(-6, 20, 0)}], [2.4, {"e:llama": Vector3(2, 2.2, 2), "brazo_i": Vector3(40, 0, 40), "brazo_d": Vector3(40, 0, 40)}], [3.0, {}]]]
	var cae := Vector3(0, -1.0, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

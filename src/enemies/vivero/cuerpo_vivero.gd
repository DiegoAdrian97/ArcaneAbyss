extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Las veinte criaturas de El Vivero de Huecos (Dimensión del Vacío). Acá se siembran los agujeros de todas las cosas, desde el ojal
## hasta el pozo, y alguno salió con dueño adentro. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"acero": ["hierro", "c4ccd0", 0.22, 2.2, 1.0, 0.9], "ala": ["membrana", "d8f0ff", 0.12, 1.4, 0.4, 0.0],
	"arana": ["pelaje", "6a4a5c", 0.9, 2.0, 1.0, 0.0], "arana_osc": ["pelaje", "38283c", 0.9, 2.2, 1.0, 0.0],
	"arpillera": ["tela", "b89868", 1.0, 3.0, 1.0, 0.0], "bronce": ["bronce", "c8963c", 0.3, 2.0, 1.0, 0.9],
	"brote": ["piel_bicho", "8cc858", 0.55, 2.0, 1.0, 0.0], "cal": ["cera", "f4efe2", 0.8, 2.0, 1.0, 0.0],
	"camisa": ["tela", "c8c0a4", 0.95, 2.2, 1.0, 0.0], "cana_clara": ["madera_tabla", "dcb870", 0.5, 2.4, 1.0, 0.0],
	"cana_osc": ["madera_tabla", "a87838", 0.55, 2.4, 1.0, 0.0], "cana_pelo": ["pelaje", "c8c4cc", 0.95, 2.2, 1.0, 0.0],
	"corcho": ["corteza", "c89864", 1.0, 2.4, 1.0, 0.0], "cuerno": ["colmillo", "d8c49c", 0.45, 2.2, 1.0, 0.0],
	"cuero": ["cuero", "6c4428", 0.6, 2.2, 1.0, 0.0], "esmalte": ["cera", "3c8c88", 0.22, 1.6, 1.0, 0.0],
	"esmalte_osc": ["cera", "2a5c64", 0.26, 1.6, 1.0, 0.0], "garra": ["colmillo", "6c5c54", 0.5, 2.4, 1.0, 0.0],
	"goma": ["cuero", "2c2c34", 0.85, 1.8, 1.0, 0.0], "guante": ["cuero", "b87c4c", 0.8, 2.2, 1.0, 0.0],
	"gusano": ["piel_bicho", "c4dc7c", 0.35, 2.0, 1.0, 0.0], "gusano_osc": ["piel_bicho", "94b454", 0.4, 2.0, 1.0, 0.0],
	"hierro": ["hierro", "4c4a50", 0.55, 2.4, 1.0, 0.85], "hoja_osc": ["piel_bicho", "3c7048", 0.6, 1.8, 1.0, 0.0],
	"hoja_seca": ["paja", "b07838", 0.95, 2.0, 1.0, 0.0], "hongo": ["cuero", "e4d4c0", 0.95, 1.6, 1.0, 0.0],
	"hongo_osc": ["cuero", "a08470", 0.95, 1.8, 1.0, 0.0], "hueco": ["tela", "07040e", 1.0, 2.0, 1.0, 0.0],
	"humo": ["membrana", "c8a8f0", 0.9, 1.0, 0.26, 0.0], "indigo": ["tela", "34408c", 0.9, 2.0, 1.0, 0.0],
	"lamprea": ["piel_bicho", "5c6c84", 0.3, 1.8, 1.0, 0.0], "lamprea_clara": ["piel_bicho", "c0b8b4", 0.35, 1.8, 1.0, 0.0],
	"lamprea_osc": ["piel_bicho", "3c4860", 0.3, 1.8, 1.0, 0.0], "lana_roja": ["tela", "c0404c", 0.95, 2.6, 1.0, 0.0],
	"lana_verde": ["tela", "4c8060", 0.95, 2.6, 1.0, 0.0], "lata": ["hierro", "a8b4ac", 0.4, 2.0, 1.0, 0.75],
	"lino": ["tela", "e8dcc4", 0.95, 2.4, 1.0, 0.0], "lona_verde": ["tela", "4a6450", 0.95, 1.8, 1.0, 0.0],
	"loza": ["cera", "f0c8c0", 0.18, 1.4, 1.0, 0.0], "loza_rosa": ["cera", "dc7c88", 0.2, 1.6, 1.0, 0.0],
	"madera_osc": ["madera_viga", "5a3c2c", 0.8, 1.8, 1.0, 0.0], "madera_vieja": ["madera_tabla", "a47c54", 0.9, 2.0, 1.0, 0.0],
	"manzana": ["cera", "c42c3c", 0.16, 1.2, 1.0, 0.0], "manzana_osc": ["cera", "7c1c2c", 0.3, 1.4, 1.0, 0.0],
	"membrana_v": ["membrana", "9c8cd8", 0.25, 1.4, 0.6, 0.0], "musgo": ["tela", "5c7c48", 1.0, 2.4, 1.0, 0.0],
	"naranja": ["cera", "ec8c2c", 0.3, 1.8, 1.0, 0.0], "negro": ["cuero", "18161c", 0.5, 2.0, 1.0, 0.0],
	"nepente": ["piel_bicho", "84a850", 0.35, 1.6, 1.0, 0.0], "nepente_rojo": ["piel_bicho", "a83450", 0.32, 1.8, 1.0, 0.0],
	"oro": ["oro", "e8b840", 0.22, 1.8, 1.0, 0.95], "oruga": ["piel_bicho", "d8b494", 0.5, 2.0, 1.0, 0.0],
	"oruga_osc": ["piel_bicho", "7c5444", 0.5, 2.0, 1.0, 0.0], "paja": ["paja", "d8b464", 0.95, 2.4, 1.0, 0.0],
	"papel": ["cera", "f0ead8", 1.0, 2.0, 1.0, 0.0], "petalo": ["cera", "f4d8e8", 0.45, 1.4, 1.0, 0.0],
	"piedra": ["piedra_partida", "948ca4", 0.92, 1.4, 1.0, 0.0], "piedra_osc": ["piedra_partida", "5c5470", 0.92, 1.5, 1.0, 0.0],
	"piel": ["cuero", "d0a084", 0.8, 2.0, 1.0, 0.0], "pluma_azul": ["plumas", "3c64b0", 0.8, 2.2, 1.0, 0.0],
	"pluma_blanca": ["plumas", "f0ece4", 0.85, 2.2, 1.0, 0.0], "pluma_negra": ["plumas", "28242c", 0.7, 2.2, 1.0, 0.0],
	"polen": ["cera", "f0c040", 0.8, 2.0, 1.0, 0.0], "pollera": ["tela", "5c4478", 0.95, 1.6, 1.0, 0.0],
	"pulpa": ["cera", "f4e4bc", 0.6, 1.8, 1.0, 0.0], "queso": ["cera", "ecc458", 0.5, 1.2, 1.0, 0.0],
	"queso_osc": ["cera", "c08c34", 0.6, 1.4, 1.0, 0.0], "raiz_c": ["corteza", "b49878", 0.95, 2.0, 1.0, 0.0],
	"raton": ["pelaje", "84788c", 0.95, 2.4, 1.0, 0.0], "raton_claro": ["pelaje", "c4bcc4", 0.95, 2.4, 1.0, 0.0],
	"rosado": ["cuero", "e09c98", 0.7, 2.0, 1.0, 0.0], "seda": ["tela", "d4ccb8", 0.9, 2.8, 1.0, 0.0],
	"soga": ["paja", "c8a468", 0.95, 3.0, 1.0, 0.0], "teja_osc": ["barro", "843c34", 0.8, 2.0, 1.0, 0.0],
	"teja_viva": ["barro", "b45444", 0.75, 2.0, 1.0, 0.0], "tela_osc": ["tela", "2c2030", 0.95, 2.4, 1.0, 0.0],
	"tierra_negra": ["barro", "3c2c2c", 1.0, 1.6, 1.0, 0.0], "tornasol": ["piel_bicho", "2c9c84", 0.15, 2.4, 1.0, 0.5],
	"vizcacha": ["pelaje", "8c8494", 0.95, 2.0, 1.0, 0.0], "vizcacha_clara": ["pelaje", "dcd4cc", 0.95, 2.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["d8b0ff", 3.6], "ojo_rojo": ["ff5c7c", 3.6], "borde": ["a45cff", 2.6], "llama": ["ffb84c", 3.6], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"picaflor_sacabocado", &"lamprea_flotante", &"remolino_podas"]
const RASTREROS: Array[StringName] = [&"quena_enroscada", &"horma_ratonera", &"migala_tapadera", &"bejin_hinchado", &"almaciguera_inquieta", &"nepente_goloso", &"floripondio_ronco", &"bicho_canuto", &"perforadora_mordedora"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "vivero_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"chancha_alcancia": _chancha(l)
		&"quena_enroscada": _quena(l)
		&"horma_ratonera": _horma(l)
		&"tucan_podador": _tucan(l)
		&"picaflor_sacabocado": _picaflor(l)
		&"brocal_errante": _brocal(l)
		&"vizcacha_cuevera": _vizcacha(l)
		&"migala_tapadera": _migala(l)
		&"lamprea_flotante": _lamprea(l)
		&"bejin_hinchado": _bejin(l)
		&"almaciguera_inquieta": _almaciguera(l)
		&"jardinero_sin_cara": _jardinero(l)
		&"hortelana_mayor": _hortelana(l)
		&"nepente_goloso": _nepente(l)
		&"floripondio_ronco": _floripondio(l)
		&"bicho_canuto": _canuto(l)
		&"carpintero_taladro": _carpintero(l)
		&"manzana_agusanada": _manzana(l)
		&"perforadora_mordedora": _perforadora(l)
		&"remolino_podas": _remolino(l)

## Un par de ojos con su aro de bronce. `frente`: miran para adelante; si no, uno para cada lado.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", frente := true) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.75, r * 1.25], "bronce", NULO, Vector3(90, 0, 0) if frente else Vector3(0, 0, 90))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## Le pidieron que guardara y guardó. Un día quiso saber cuánto tenía, se miró por la ranura y vio que atrás no había fondo.
static func _chancha(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0.04), NULO, "esfera", [0.42, 0.76], "loza", NULO, NULO, Vector3(0.95, 1, 1.3))
	_q(l, "faja_flor", "cuerpo", Vector3(0, -0.02, 0.06), NULO, "toro", [0.395, 0.43], "loza_rosa", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "flor_%d" % k, "faja_flor", Vector3(0.415 * sin(k * 1.047 + 0.5), 0.39 * cos(k * 1.047 + 0.5), 0), Vector3(0, 0, -60 * k - 29), "cono", [0.07, 0.05, 0.04, 8], ["loza_rosa","indigo"][k%2])
	_q(l, "ranura", "cuerpo", Vector3(0, 0.375, 0.02), NULO, "caja", [0.07, 0.05, 0.38], "borde")
	_q(l, "labio_*", "ranura", Vector3(0.055, 0.005, 0), Vector3(0, 0, -14), "caja", [0.05, 0.05, 0.44], "loza")
	_q(l, "moneda", "ranura", Vector3(0, 0.09, -0.04), Vector3(0, 8, 0), "cono", [0.13, 0.13, 0.025, 16], "oro", NULO, Vector3(0, 0, 90))
	for k in 5:
		_q(l, "grieta_%d" % k, "cuerpo", Vector3(0.3 + 0.012 * k, 0.2 - 0.075 * k, -0.2 + 0.05 * (k % 2)), Vector3(30 - 60 * (k % 2), 0, -50), "caja", [0.014, 0.12, 0.014], "borde")
	_q(l, "tapon", "cuerpo", Vector3(0, -0.36, 0.1), NULO, "cono", [0.1, 0.12, 0.08, 12], "corcho")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.08, -0.42), Vector3(8, 0, 0), "esfera", [0.27, 0.48], "loza")
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.2), NULO, "cono", [0.14, 0.16, 0.16, 14], "loza_rosa", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "narina_*", "hocico", Vector3(0.055, 0, -0.13), NULO, "cono", [0.035, 0.03, 0.02, 10], "hueco", NULO, Vector3(-90, 0, 0))
	_q(l, "quijada", "cabeza", Vector3(0, -0.17, -0.14), Vector3(-10, 0, 0), "caja", [0.2, 0.06, 0.22], "loza_rosa", Vector3(0, 0, -0.05))
	_q(l, "colmillo_*", "quijada", Vector3(0.08, 0.04, -0.12), Vector3(14, 0, -14), "cono", [0.004, 0.028, 0.13, 6], "cal", Vector3(0, 0.05, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.17, 0.18, 0.02), Vector3(-24, 0, -32), "prisma", [0.18, 0.22, 0.05], "loza_rosa", Vector3(0, 0.09, 0))
	_ojo(l, "cabeza", Vector3(0.13, 0.08, -0.19), 0.036, "ojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.24, -0.26 + 0.54 * k), Vector3(4 - 8 * k, 0, 3), 0.2, 0.12, 0.095, "loza")
		_q(l, "pezuna_*%d" % k, "pata_*%d" % k, Vector3(0, -0.21, 0), NULO, "cono", [0.1, 0.115, 0.1, 12], "loza_rosa")
	for k in 4:
		_q(l, "rulo_%d" % k, "cuerpo" if k == 0 else "rulo_%d" % (k - 1), Vector3(0, 0.08, 0.52) if k == 0 else Vector3(0, 0.09, 0), Vector3((60 if k == 0 else 52), 0, (0 if k == 0 else 34)), "cono", [0.022, 0.026, 0.11, 7], "loza_rosa", Vector3(0, 0.05, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.4, 0.02), 0.16)


## Una caña que alguien agujereó siete veces para que cantara. Aprendió a morder con el octavo.
static func _quena(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, -0.1), Vector3(62, 0, 0), "cono", [0.1, 0.11, 0.4, 12], "cana_clara", NULO, Vector3(-90, 0, 0))
	_q(l, "atado_a", "cuerpo", Vector3(0, 0, -0.12), NULO, "cono", [0.12, 0.12, 0.05, 12], "lana_roja", NULO, Vector3(90, 0, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.0, -0.2), Vector3(-20, 0, 0), "cono", [0.1, 0.1, 0.36, 12], "cana_clara", Vector3(0, 0, -0.16), Vector3(-90, 0, 0))
	_q(l, "nota_a", "cuello", Vector3(0, 0.09, -0.16), NULO, "cono", [0.032, 0.032, 0.03, 10], "hueco")
	_q(l, "cabeza", "cuello", Vector3(0, 0, -0.36), Vector3(-46, 0, 0), "cono", [0.11, 0.1, 0.26, 12], "cana_osc", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "bisel", "cabeza", Vector3(0, 0.09, -0.2), Vector3(28, 0, 0), "caja", [0.13, 0.02, 0.1], "cana_clara")
	_q(l, "boca", "cabeza", Vector3(0, 0, -0.23), NULO, "cono", [0.085, 0.085, 0.02, 12], "borde", NULO, Vector3(-90, 0, 0))
	for k in 6:
		_q(l, "diente_%d" % k, "boca", Vector3(0.075 * sin(k * 1.047), 0.075 * cos(k * 1.047), -0.02), Vector3(0, 0, -60 * k), "prisma", [0.04, 0.09, 0.02], "cal", NULO, Vector3(180, 0, 0))
	_q(l, "lengueta", "boca", Vector3(0, -0.02, -0.03), Vector3(10, 0, 0), "caja", [0.03, 0.01, 0.22], "lana_roja", Vector3(0, 0, -0.09))
	_ojo(l, "cabeza", Vector3(0.085, 0.06, -0.07), 0.026, "ojo", false)
	for k in 3:
		_q(l, "pluma_%d" % k, "cabeza", Vector3(-0.05 + 0.05 * k, 0.09, 0.04), Vector3(40, 14 - 14 * k, 0), "prisma", [0.05, 0.26, 0.012], ["lana_roja","indigo","lana_verde"][k], Vector3(0, 0.12, 0))
	for k in 8:
		_q(l, "tramo_%d" % k, "cuerpo" if k == 0 else "tramo_%d" % (k - 1), Vector3(0, 0, 0.2) if k == 0 else Vector3(0, 0, 0.3), Vector3((-34 if k == 0 else (-28 if k == 1 else 0)), [20,-50,-58,-40,54,60,44,20][k], 0), "cono", [0.105 - 0.008 * k, 0.108 - 0.008 * k, 0.32, 12], ["cana_clara","cana_osc"][k%2], Vector3(0, 0, 0.14), Vector3(90, 0, 0))
		_q(l, "nudo_%d" % k, "tramo_%d" % k, Vector3(0, 0, 0.0), NULO, "toro", [0.085 - 0.008 * k, 0.122 - 0.008 * k], "cana_osc", NULO, Vector3(90, 0, 0))
		_q(l, "nota_%d" % k, "tramo_%d" % k, Vector3(0, 0.098 - 0.008 * k, 0.15), NULO, "cono", [0.03, 0.03, 0.02, 10], "hueco")
		_q(l, "brillo_%d" % k, "tramo_%d" % k, Vector3(0, 0.1 - 0.008 * k, 0.15), NULO, "toro", [0.026, 0.036], "borde")
	_q(l, "borla", "tramo_7", Vector3(0, 0, 0.3), Vector3(20, 0, 0), "cono", [0.07, 0.02, 0.2, 8], "lana_roja", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.42, 0), 0.13)


## Un queso de feria con tantos agujeros que los ratones le pusieron número a las puertas. Rueda a donde vota la mayoría.
static func _horma(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.72, 0), NULO, "esfera", [0.12], "queso_osc")
	_q(l, "horma", "cuerpo", NULO, NULO, "cono", [0.7, 0.7, 0.46, 24], "queso", NULO, Vector3(0, 0, 90))
	_q(l, "corteza_*", "horma", Vector3(0.2, 0, 0), NULO, "toro", [0.64, 0.73], "queso_osc", NULO, Vector3(0, 0, 90))
	for k in 7:
		_q(l, "ojal_%d" % k, "horma", Vector3(0, 0.69 * cos(k * 0.898), 0.69 * sin(k * 0.898)), Vector3(51.4 * k, 0, 0), "cono", [0.115 - 0.02 * (k % 3), 0.1 - 0.02 * (k % 3), 0.03, 12], "hueco")
		_q(l, "aro_%d" % k, "ojal_%d" % k, Vector3(0, 0.012, 0), NULO, "toro", [0.1 - 0.02 * (k % 3), 0.125 - 0.02 * (k % 3)], "queso_osc")
	for k in 5:
		_q(l, "pozo_*%d" % k, "horma", Vector3(0.235, 0.42 * cos(k * 1.257 + 0.3), 0.42 * sin(k * 1.257 + 0.3)), NULO, "cono", [0.11 - 0.02 * (k % 2), 0.1 - 0.02 * (k % 2), 0.02, 12], "hueco", NULO, Vector3(0, 0, 90))
	_q(l, "centro_*", "horma", Vector3(0.235, 0, 0), NULO, "cono", [0.1, 0.1, 0.03, 14], "hueco", NULO, Vector3(0, 0, 90))
	_q(l, "farolito_*", "centro_*", Vector3(0.012, 0, 0), NULO, "toro", [0.075, 0.105], "borde", NULO, Vector3(0, 0, 90))
	for k in 2:
		_q(l, "vecino_*%d" % k, "horma", Vector3(0.24, 0.42 * cos(k * 2.513 + 0.3), 0.42 * sin(k * 2.513 + 0.3)), NULO, "esfera", [0.07, 0.12], "raton")
		_q(l, "vecino_ojo_*%d" % k, "vecino_*%d" % k, Vector3(0.055, 0.02, -0.03), NULO, "esfera", [0.014], "negro")
		_q(l, "vecino_oreja_*%d" % k, "vecino_*%d" % k, Vector3(0.02, 0.06, 0.03), NULO, "esfera", [0.035, 0.06], "rosado")
	_q(l, "capitan", "cuerpo", Vector3(0, 0.88, 0), Vector3(-8, 0, 0), "esfera", [0.13, 0.26], "raton", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "cabeza", "capitan", Vector3(0, 0.13, -0.14), Vector3(6, 0, 0), "esfera", [0.1, 0.18], "raton")
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.07), NULO, "cono", [0.055, 0.015, 0.13, 10], "raton_claro", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.0, -0.11), NULO, "esfera", [0.018], "negro")
	_q(l, "oreja_*", "cabeza", Vector3(0.08, 0.09, 0.03), Vector3(0, 0, -20), "cono", [0.075, 0.075, 0.02, 12], "rosado", NULO, Vector3(90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.05, 0.03, -0.075), 0.022, "ojo")
	_q(l, "gorra", "cabeza", Vector3(0, 0.09, -0.01), Vector3(-10, 0, 6), "cono", [0.07, 0.09, 0.05, 12], "indigo")
	_q(l, "visera", "gorra", Vector3(0, -0.015, -0.09), NULO, "caja", [0.13, 0.015, 0.1], "negro")
	_q(l, "bracito_*", "capitan", Vector3(0.1, 0.06, -0.08), Vector3(60, 0, 16), "cono", [0.018, 0.024, 0.18, 7], "raton", Vector3(0, -0.08, 0))
	_q(l, "timon", "capitan", Vector3(0, -0.02, -0.24), NULO, "cono", [0.012, 0.012, 0.34, 7], "madera_osc", NULO, Vector3(0, 0, 90))
	_q(l, "piecito_*", "capitan", Vector3(0.06, -0.13, 0.0), Vector3(10, 0, 0), "caja", [0.05, 0.05, 0.13], "rosado", Vector3(0, 0, -0.03))
	for k in 4:
		_q(l, "colita_%d" % k, "capitan" if k == 0 else "colita_%d" % (k - 1), Vector3(0, -0.04, 0.14) if k == 0 else Vector3(0, 0, 0.11), Vector3((34 if k == 0 else -16), 0, 0), "cono", [0.012, 0.016, 0.13, 6], "rosado", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	Salon._corona(l, "gorra", Vector3(0, 0.28, 0), 0.12)


## Le enseñaron a cortar lo que sobra. Nadie le enseñó a parar, y a él todo le parece que sobra.
static func _tucan(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0), Vector3(-28, 0, 0), "esfera", [0.24, 0.52], "pluma_negra", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "pechera", "cuerpo", Vector3(0, 0.1, -0.13), NULO, "esfera", [0.18, 0.34], "pluma_blanca")
	_q(l, "monio", "cuerpo", Vector3(0, 0.2, -0.23), Vector3(20, 0, 0), "prisma", [0.16, 0.09, 0.04], "lana_roja")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.36, -0.06), Vector3(30, 0, 0), "esfera", [0.17, 0.32], "pluma_negra")
	_q(l, "antifaz_*", "cabeza", Vector3(0.1, 0.04, -0.08), NULO, "esfera", [0.08, 0.13], "naranja")
	_ojo(l, "cabeza", Vector3(0.125, 0.05, -0.115), 0.026, "ojo", false)
	_q(l, "hoja_alta", "cabeza", Vector3(0, 0.03, -0.13), Vector3(6, 0, 0), "prisma", [0.15, 0.68, 0.055], "acero", Vector3(0, 0.03, -0.3), Vector3(-90, 0, 0))
	_q(l, "filo_alto", "hoja_alta", Vector3(0, -0.02, -0.3), NULO, "caja", [0.012, 0.06, 0.52], "cal")
	_q(l, "hoja_baja", "cabeza", Vector3(0, -0.05, -0.12), Vector3(-12, 0, 0), "prisma", [0.12, 0.58, 0.05], "acero", Vector3(0, -0.02, -0.26), Vector3(-90, 0, 0))
	_q(l, "filo_bajo", "hoja_baja", Vector3(0, 0.02, -0.26), NULO, "caja", [0.012, 0.05, 0.44], "cal")
	_q(l, "perno", "cabeza", Vector3(0, -0.01, -0.15), NULO, "cono", [0.045, 0.045, 0.2, 10], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "mango_*", "cabeza", Vector3(0.07, 0.1, 0.1), Vector3(-52, 0, -12), "cono", [0.028, 0.024, 0.38, 8], "naranja", Vector3(0, 0.17, 0))
	_q(l, "argolla_*", "mango_*", Vector3(0, 0.38, 0), NULO, "toro", [0.05, 0.085], "naranja", NULO, Vector3(90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.21, 0.12, 0.02), Vector3(0, 0, -9), "caja", [0.05, 0.42, 0.3], "pluma_negra", Vector3(0.01, -0.18, 0.04))
	_q(l, "remera_*", "ala_*", Vector3(0.01, -0.36, 0.06), Vector3(14, 0, 0), "prisma", [0.24, 0.24, 0.03], "pluma_azul", NULO, Vector3(180, 90, 0))
	for k in 3:
		_q(l, "timonera_%d" % k, "cuerpo", Vector3(-0.06 + 0.06 * k, -0.2, 0.17), Vector3(40, 12 * (k - 1), 0), "caja", [0.075, 0.025, 0.4], ["pluma_azul","pluma_negra","pluma_azul"][k], Vector3(0, 0, 0.18))
	_q(l, "cinto", "cuerpo", Vector3(0, -0.08, 0), NULO, "toro", [0.2, 0.262], "cuero")
	for k in 3:
		_q(l, "util_%d" % k, "cinto", Vector3(-0.13 + 0.13 * k, -0.04, -0.215), Vector3(8, 0, 6 - 6 * k), "caja", [0.03, 0.17, 0.02], ["acero","madera_osc","bronce"][k], Vector3(0, -0.05, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.2, 0.0), Vector3(32, 0, 2), 0.26, 0.055, 0.035, "pluma_negra")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.25, 0), Vector3(-6, 0, -2), 0.36, 0.026, 0.022, "garra")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.36, 0), Vector3(2, 28 - 28 * k, 0), "cono", [0.018, 0.006, 0.2, 6], "garra", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "talon_*", "cana_*0", Vector3(0, -0.36, 0), Vector3(2, 0, 0), "cono", [0.006, 0.018, 0.14, 6], "garra", Vector3(0, 0, 0.06), Vector3(-90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.4, 0), 0.15)


## El sacabocado del talabartero se cansó del cuero. Ahora hace agujeros en el aire y les chupa lo que tienen.
static func _picaflor(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.45, 0), Vector3(-38, 0, 0), "esfera", [0.13, 0.34], "tornasol", NULO, NULO, Vector3(1, 1, 1))
	_q(l, "garganta", "cuerpo", Vector3(0, 0.08, -0.07), NULO, "esfera", [0.105, 0.2], "lana_roja")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.23, -0.03), Vector3(38, 0, 0), "esfera", [0.115, 0.2], "tornasol")
	_q(l, "tubo", "cabeza", Vector3(0, 0, -0.09), NULO, "cono", [0.034, 0.05, 0.3, 12], "acero", Vector3(0, 0, -0.13), Vector3(-90, 0, 0))
	_q(l, "casquillo", "tubo", Vector3(0, 0, -0.27), NULO, "toro", [0.026, 0.052], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "corte", "tubo", Vector3(0, 0, -0.31), NULO, "cono", [0.042, 0.036, 0.1, 12], "acero", Vector3(0, 0, -0.03), Vector3(-90, 0, 0))
	_q(l, "fondo", "corte", Vector3(0, 0, -0.08), NULO, "cono", [0.034, 0.034, 0.012, 12], "borde", NULO, Vector3(-90, 0, 0))
	_q(l, "torre", "cabeza", Vector3(0, 0.09, 0.01), NULO, "cono", [0.05, 0.055, 0.07, 10], "bronce")
	for k in 5:
		_q(l, "boca_%d" % k, "torre", Vector3(0.055 * sin(k * 1.257), 0.03, 0.055 * cos(k * 1.257)), Vector3(78, 72 * k, 0), "cono", [0.018, 0.024, 0.08, 8], "acero", Vector3(0, 0.03, 0))
	_ojo(l, "cabeza", Vector3(0.085, 0.03, -0.055), 0.022, "ojo", false)
	_q(l, "ala_*", "cuerpo", Vector3(0.1, 0.12, 0.03), Vector3(20, 0, 18), "caja", [0.56, 0.012, 0.17], "ala", Vector3(0.28, 0, 0.02))
	_q(l, "pluma_*0", "ala_*", Vector3(0.5, 0, 0.05), Vector3(0, -20, 0), "prisma", [0.16, 0.34, 0.012], "ala", Vector3(0.08, 0, 0), Vector3(0, 0, -90))
	_q(l, "hombro_*", "ala_*", Vector3(0.03, 0, 0), NULO, "esfera", [0.045, 0.08], "tornasol")
	_q(l, "cola_a", "cuerpo", Vector3(0, -0.15, 0.04), Vector3(-14, 0, 0), "cono", [0.09, 0.05, 0.16, 10], "tornasol", Vector3(0, -0.06, 0))
	for k in 4:
		_q(l, "cinta_%d" % k, "cola_a", Vector3(-0.06 + 0.04 * k, -0.12, 0.01), Vector3(-10 - 6 * (k % 2), 0, 18 - 12 * k), "prisma", [0.045, 0.4, 0.012], ["tornasol","pluma_azul"][k%2], Vector3(0, -0.18, 0), Vector3(180, 0, 0))
	_q(l, "garrita_*", "cuerpo", Vector3(0.05, -0.12, -0.07), Vector3(40, 0, 8), "cono", [0.008, 0.014, 0.12, 6], "garra", Vector3(0, -0.05, 0))
	for k in 6:
		_q(l, "redondel_%d" % k, "cuerpo", Vector3(0.14 * sin(k * 1.047), -0.26 + 0.12 * (k % 3), 0.14 * cos(k * 1.047)), Vector3(40 * k, 30 * k, 20), "cono", [0.032, 0.032, 0.008, 10], ["papel","lana_roja","indigo"][k%3])
	Salon._corona(l, "cabeza", Vector3(0, 0.3, 0), 0.11)


## El borde de un pozo que se quedó sin pozo. Anda buscando uno que le calce, y prueba con lo que encuentra.
static func _brocal(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.65, 0), NULO, "cono", [0.62, 0.66, 0.56, 20], "piedra")
	for k in 2:
		_q(l, "anillo_%d" % k, "cuerpo", Vector3(0, -0.14 + 0.3 * k, 0), NULO, "toro", [0.6, 0.7], "piedra_osc")
	for k in 9:
		_q(l, "canto_%d" % k, "cuerpo", Vector3(0.62 * sin(k * 0.698), 0.33, 0.62 * cos(k * 0.698)), Vector3(0, 40 * k, 0), "caja", [0.4, 0.13, 0.2], ["piedra","piedra_osc"][k%2])
	_q(l, "negro_a", "cuerpo", Vector3(0, 0.285, 0), NULO, "cono", [0.55, 0.55, 0.02, 20], "hueco")
	_q(l, "aro_luz", "cuerpo", Vector3(0, 0.3, 0), NULO, "toro", [0.5, 0.54], "borde")
	_ojo(l, "negro_a", Vector3(0.16, 0.1, -0.34), 0.06, "ojo")
	_q(l, "ceja_*", "negro_a", Vector3(0.17, 0.2, -0.36), Vector3(0, 0, 12), "caja", [0.22, 0.06, 0.07], "piedra_osc")
	for k in 5:
		_q(l, "diente_%d" % k, "cuerpo", Vector3(-0.32 + 0.16 * k, 0.13 - 0.04 * absf(k - 2.0), -0.61 + 0.03 * absf(k - 2.0)), Vector3(8, -10 + 5 * k, 0), "prisma", [0.12, 0.16, 0.08], "cal", NULO, Vector3(180, 0, 0))
	_q(l, "poste_*", "cuerpo", Vector3(0.54, 0.36, 0), Vector3(0, 0, 2), "caja", [0.09, 0.86, 0.11], "madera_osc", Vector3(0, 0.42, 0))
	_q(l, "torno", "cuerpo", Vector3(0, 0.98, 0), NULO, "cono", [0.075, 0.075, 1.06, 12], "madera_vieja", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "vuelta_%d" % k, "torno", Vector3(-0.12 + 0.08 * k, 0, 0), NULO, "toro", [0.07, 0.105], "soga", NULO, Vector3(0, 0, 90))
	_q(l, "manivela", "torno", Vector3(0.6, 0, 0), NULO, "caja", [0.03, 0.28, 0.04], "hierro", Vector3(0, 0.11, 0))
	_q(l, "puno_man", "manivela", Vector3(0.06, 0.24, 0), NULO, "cono", [0.03, 0.03, 0.14, 8], "madera_osc", NULO, Vector3(0, 0, 90))
	_q(l, "techo_*", "cuerpo", Vector3(0.3, 1.26, 0), Vector3(0, 0, -34), "caja", [0.76, 0.05, 0.74], "teja_viva")
	_q(l, "cumbrera", "cuerpo", Vector3(0, 1.46, 0), NULO, "caja", [0.12, 0.07, 0.8], "teja_osc")
	_q(l, "soga_a", "torno", Vector3(0.02, -0.02, -0.08), Vector3(16, 0, 0), "cono", [0.014, 0.014, 0.5, 6], "soga", Vector3(0, -0.24, 0))
	_q(l, "balde", "soga_a", Vector3(0, -0.5, 0), NULO, "cono", [0.15, 0.11, 0.24, 12], "madera_vieja", Vector3(0, -0.1, 0))
	_q(l, "aro_balde", "balde", Vector3(0, -0.04, 0), NULO, "toro", [0.125, 0.155], "hierro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.4, -0.22, -0.34 + 0.68 * k), Vector3(8 - 16 * k, 0, 8), 0.28, 0.15, 0.13, "piedra_osc")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.32, -0.02), Vector3(-8 + 16 * k, 0, -8), "caja", [0.32, 0.18, 0.36], "piedra")
	_q(l, "musgo_a", "cuerpo", Vector3(-0.5, 0.2, -0.36), Vector3(0, 40, 0), "esfera", [0.16, 0.12], "musgo")
	_q(l, "musgo_b", "cuerpo", Vector3(0.56, -0.06, 0.24), NULO, "esfera", [0.13, 0.26], "musgo")
	Salon._corona(l, "cumbrera", Vector3(0, 0.3, 0), 0.22)


## Cava porque sí, y en la puerta de la cueva junta lo que nadie reclamó. Dice que es un museo.
static func _vizcacha(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.56, 0.04), Vector3(-20, 0, 0), "esfera", [0.27, 0.56], "vizcacha", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "panza", "cuerpo", Vector3(0, -0.03, -0.09), NULO, "esfera", [0.22, 0.44], "vizcacha_clara")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.33, -0.1), Vector3(20, 0, 0), "esfera", [0.2, 0.34], "vizcacha", NULO, NULO, Vector3(1.05, 1, 1.1))
	_q(l, "franja", "cabeza", Vector3(0, 0.0, -0.11), NULO, "esfera", [0.15, 0.1], "negro", NULO, NULO, Vector3(1.25, 1, 0.75))
	_q(l, "bigotera", "cabeza", Vector3(0, -0.07, -0.14), NULO, "esfera", [0.12, 0.13], "vizcacha_clara")
	_q(l, "trufa", "cabeza", Vector3(0, -0.01, -0.235), NULO, "esfera", [0.032, 0.05], "rosado")
	_q(l, "incisivo_*", "cabeza", Vector3(0.025, -0.14, -0.2), NULO, "caja", [0.042, 0.13, 0.02], "cal")
	for k in 3:
		_q(l, "bigote_*%d" % k, "bigotera", Vector3(0.08, 0.0, -0.05), Vector3(0, -20 - 14 * k, -12 + 12 * k), "cono", [0.004, 0.002, 0.3, 5], "negro", Vector3(0.14, 0, 0), Vector3(0, 0, -90))
	_q(l, "oreja_*", "cabeza", Vector3(0.13, 0.13, 0.05), Vector3(-8, 0, -26), "esfera", [0.075, 0.2], "vizcacha", Vector3(0, 0.06, 0), NULO, Vector3(1, 1, 0.5))
	_ojo(l, "cabeza", Vector3(0.12, 0.06, -0.14), 0.032, "ojo")
	_q(l, "vincha", "cabeza", Vector3(0, 0.1, 0), Vector3(-14, 0, 0), "toro", [0.16, 0.195], "cuero")
	_q(l, "carburo", "cabeza", Vector3(0, 0.14, -0.17), Vector3(-10, 0, 0), "cono", [0.075, 0.05, 0.08, 12], "bronce", NULO, Vector3(-90, 0, 0))
	_q(l, "llama", "carburo", Vector3(0, 0, -0.05), NULO, "esfera", [0.045], "llama")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.2, 0.12, -0.1), Vector3(50, 0, 18), 0.2, 0.07, 0.055, "vizcacha")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.19, 0), Vector3(40, 0, -14), 0.17, 0.055, 0.06, "vizcacha")
	_q(l, "palma_*", "antebrazo_*", Vector3(0, -0.18, 0), NULO, "esfera", [0.075, 0.1], "negro")
	for k in 3:
		_q(l, "una_*%d" % k, "palma_*", Vector3(-0.045 + 0.045 * k, -0.03, -0.02), Vector3(20, 0, -10 + 10 * k), "cono", [0.018, 0.003, 0.17, 6], "garra", Vector3(0, -0.07, 0), Vector3(180, 0, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.17, -0.16, 0.0), Vector3(46, 0, 6), 0.22, 0.11, 0.08, "vizcacha")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.2, 0), Vector3(-50, 0, -4), 0.18, 0.06, 0.045, "vizcacha_clara")
	_q(l, "pie_*0", "cana_*0", Vector3(0, -0.17, 0), Vector3(24, 0, 0), "caja", [0.1, 0.055, 0.3], "negro", Vector3(0, -0.01, -0.09))
	_q(l, "cola", "cuerpo", Vector3(0, -0.18, 0.24), Vector3(34, 0, 0), "cono", [0.05, 0.07, 0.22, 10], "vizcacha", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_q(l, "penacho", "cola", Vector3(0, 0, 0.2), Vector3(20, 0, 0), "cono", [0.11, 0.04, 0.24, 10], "negro", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "bolsa", "cuerpo", Vector3(0, 0.14, 0.25), Vector3(16, 0, 0), "esfera", [0.22, 0.42], "arpillera")
	_q(l, "correa_*", "cuerpo", Vector3(0.13, 0.18, 0.02), Vector3(0, 0, 8), "caja", [0.04, 0.05, 0.46], "cuero")
	_q(l, "cachivache_a", "bolsa", Vector3(-0.09, 0.2, 0.0), Vector3(20, 0, 24), "cono", [0.07, 0.06, 0.16, 10], "loza_rosa")
	_q(l, "cachivache_b", "bolsa", Vector3(0.08, 0.2, 0.03), Vector3(-14, 30, -20), "caja", [0.05, 0.24, 0.05], "madera_osc")
	_q(l, "cachivache_c", "bolsa", Vector3(0.02, 0.24, -0.04), Vector3(60, 0, 10), "toro", [0.05, 0.08], "bronce")
	Salon._corona(l, "cabeza", Vector3(0, 0.4, 0.02), 0.15)


## Vive debajo de una puertita y se llevó la puertita puesta. Golpeá antes de pasar: adentro hay lugar.
static func _migala(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0.0), NULO, "esfera", [0.26, 0.3], "arana", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "fovea", "cuerpo", Vector3(0, 0.13, 0.04), NULO, "cono", [0.07, 0.09, 0.04, 10], "arana_osc")
	_q(l, "abdomen", "cuerpo", Vector3(0, 0.07, 0.4), Vector3(-12, 0, 0), "esfera", [0.38, 0.6], "arana_osc", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "pozo_ab", "abdomen", Vector3(0, 0.2, 0.04), NULO, "cono", [0.28, 0.28, 0.05, 16], "borde")
	_q(l, "marco_ab", "abdomen", Vector3(0, 0.225, 0.04), NULO, "toro", [0.25, 0.33], "madera_osc")
	_q(l, "tapa", "abdomen", Vector3(0, 0.26, 0.32), Vector3(26, 0, 0), "cono", [0.31, 0.31, 0.06, 16], "madera_vieja", Vector3(0, 0.03, -0.29))
	for k in 3:
		_q(l, "tabla_%d" % k, "tapa", Vector3(-0.17 + 0.17 * k, 0.065, -0.29), NULO, "caja", [0.02, 0.012, 0.52 - 0.12 * absf(k - 1.0)], "madera_osc")
	_q(l, "fleje_ta", "tapa", Vector3(0, 0.066, -0.29), NULO, "caja", [0.56, 0.014, 0.05], "hierro")
	_q(l, "aldaba", "tapa", Vector3(0, 0.08, -0.48), Vector3(70, 0, 0), "toro", [0.04, 0.06], "bronce")
	_q(l, "bisagra_*", "tapa", Vector3(0.1, 0.02, 0), NULO, "caja", [0.08, 0.05, 0.07], "hierro")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.05, -0.28), Vector3(8, 0, 0), "esfera", [0.18, 0.26], "arana")
	for k in 2:
		_q(l, "quelicero_*%d" % k, "cabeza", Vector3(0.06, -0.02 - 0.06 * k, -0.13), Vector3(-30 + 34 * k, 0, 2), "cono", [0.075 - 0.02 * k, 0.06 - 0.03 * k, 0.22, 8], "arana_osc", Vector3(0, -0.08, -0.02))
	_q(l, "colmillo_*", "cabeza", Vector3(0.06, -0.22, -0.16), Vector3(26, 0, 0), "cono", [0.028, 0.003, 0.18, 6], "negro", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	_ojo(l, "cabeza", Vector3(0.06, 0.09, -0.12), 0.034, "ojo_rojo")
	_q(l, "ojito_*", "cabeza", Vector3(0.12, 0.07, -0.08), NULO, "esfera", [0.02], "ojo_rojo")
	for k in 4:
		Salon._zanca(l, k, Vector3(0.2, 0.02, -0.2 + 0.13 * k), 54 - 36 * k, 46.0, 0.5, 0.98, 0.06, "arana")
		_q(l, "rodilla_*%d" % k, "pata_*%d" % k, Vector3(0, 0.5, 0), NULO, "esfera", [0.065, 0.11], "tela_osc")
		_q(l, "pelo_*%d" % k, "cana_*%d" % k, Vector3(0, 0.3, 0), Vector3(0, 60 * k, 0), "cono", [0.075, 0.05, 0.16, 7], "arana_osc")
	_q(l, "palpo_*", "cabeza", Vector3(0.13, -0.04, -0.1), Vector3(66, -14, 0), "cono", [0.03, 0.045, 0.3, 7], "arana", Vector3(0, -0.13, 0))
	_q(l, "hilera_*", "abdomen", Vector3(0.07, -0.06, 0.42), Vector3(60, 0, 0), "cono", [0.012, 0.035, 0.14, 7], "arana_osc", Vector3(0, 0.05, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.42, 0.05), 0.16)


## Nada en lo que no hay. Se prende de un borde, chupa, y lo que era un ojal pasa a ser una puerta.
static func _lamprea(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, -0.3), NULO, "cono", [0.17, 0.18, 0.4, 14], "lamprea", NULO, Vector3(-90, 0, 0))
	_q(l, "ventosa", "cuerpo", Vector3(0, 0, -0.18), NULO, "cono", [0.27, 0.17, 0.18, 18], "lamprea_clara", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "labio", "ventosa", Vector3(0, 0, -0.155), NULO, "toro", [0.22, 0.3], "rosado", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "ventosa", Vector3(0, 0, -0.135), NULO, "cono", [0.23, 0.23, 0.02, 16], "hueco", NULO, Vector3(-90, 0, 0))
	for k in 10:
		_q(l, "diente_%d" % k, "garganta", Vector3(0.185 * sin(k * 0.628), 0.185 * cos(k * 0.628), -0.02), Vector3(16, 0, -36 * k), "prisma", [0.05, 0.13, 0.03], "cal", NULO, Vector3(180, 0, 0))
	for k in 5:
		_q(l, "muela_%d" % k, "garganta", Vector3(0.09 * sin(k * 1.257), 0.09 * cos(k * 1.257), -0.02), Vector3(16, 0, -72 * k), "prisma", [0.04, 0.09, 0.03], "cuerno", NULO, Vector3(180, 0, 0))
	_q(l, "fondo", "garganta", Vector3(0, 0, -0.012), NULO, "cono", [0.05, 0.05, 0.02, 10], "borde", NULO, Vector3(-90, 0, 0))
	_ojo(l, "cuerpo", Vector3(0.165, 0.07, -0.04), 0.034, "ojo", false)
	for k in 4:
		_q(l, "branquia_*%d" % k, "cuerpo", Vector3(0.172, -0.02, 0.02 + 0.07 * k), NULO, "cono", [0.022, 0.022, 0.02, 8], "borde", NULO, Vector3(0, 0, 90))
	for k in 8:
		_q(l, "tramo_%d" % k, "cuerpo" if k == 0 else "tramo_%d" % (k - 1), Vector3(0, 0, 0.18) if k == 0 else Vector3(0, 0, 0.25), Vector3([-6,8,10,4,-10,-12,-8,6][k], [10,-14,-18,-12,14,20,16,10][k], 0), "cono", [0.17 - 0.017 * k, 0.18 - 0.017 * k, 0.28, 12], ["lamprea","lamprea_osc"][k%2], Vector3(0, 0, 0.12), Vector3(90, 0, 0))
		_q(l, "aleta_%d" % k, "tramo_%d" % k, Vector3(0, 0.15 - 0.015 * k, 0.12), Vector3(-10, 0, 0), "prisma", [0.26, 0.16 + 0.02 * (k % 3), 0.014], "membrana_v", NULO, Vector3(0, 90, 0))
		_q(l, "vientre_%d" % k, "tramo_%d" % k, Vector3(0, -0.1 + 0.01 * k, 0.12), NULO, "caja", [0.16 - 0.016 * k, 0.08, 0.24], "lamprea_clara")
	_q(l, "cola", "tramo_7", Vector3(0, 0, 0.24), NULO, "prisma", [0.3, 0.36, 0.016], "membrana_v", Vector3(0, 0, 0.14), Vector3(90, 0, 90))
	for k in 2:
		_q(l, "velo_*%d" % k, "tramo_%d" % k, Vector3(0.13, -0.04, 0.1), Vector3(20, -20, -24), "prisma", [0.2, 0.34, 0.012], "membrana_v", Vector3(0.12, 0, 0.04), Vector3(0, 0, -90))
	Salon._corona(l, "cuerpo", Vector3(0, 0.42, 0), 0.15)


## Un hongo que es puro aire con cáscara. Si lo tocás se desinfla, y el aire que suelta estaba esperando hace años.
static func _bejin(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.44, 0.8], "hongo", NULO, NULO, Vector3(1, 1, 1))
	_q(l, "arruga", "cuerpo", Vector3(0, -0.3, 0), NULO, "cono", [0.34, 0.2, 0.22, 14], "hongo_osc")
	for k in 11:
		_q(l, "verruga_%d" % k, "cuerpo", Vector3(0.4 * sin(k * 2.4) * (0.62 + 0.034 * k), 0.36 - 0.05 * k, 0.4 * cos(k * 2.4) * (0.62 + 0.034 * k)), Vector3(24 * cos(k * 2.4), 0, -24 * sin(k * 2.4)), "cono", [0.02, 0.05, 0.07, 7], "hongo_osc")
	_q(l, "ostiolo", "cuerpo", Vector3(0, 0.37, 0.0), NULO, "cono", [0.13, 0.18, 0.12, 14], "hongo_osc")
	_q(l, "labio_o", "ostiolo", Vector3(0, 0.06, 0), NULO, "toro", [0.09, 0.145], "rosado")
	_q(l, "fondo_o", "ostiolo", Vector3(0, 0.062, 0), NULO, "cono", [0.1, 0.1, 0.02, 12], "borde")
	for k in 3:
		_q(l, "espora_%d" % k, "ostiolo", Vector3(-0.06 + 0.06 * k, 0.13 + 0.1 * k, 0.03 - 0.03 * k), NULO, "esfera", [0.05 + 0.02 * k, 0.1 + 0.03 * k], "humo")
	_q(l, "boca", "cuerpo", Vector3(0, -0.05, -0.41), Vector3(-8, 0, 0), "esfera", [0.14, 0.09], "hueco", NULO, NULO, Vector3(1.4, 1, 0.5))
	for k in 4:
		_q(l, "dientito_%d" % k, "boca", Vector3(-0.12 + 0.08 * k, 0.045, -0.03), NULO, "prisma", [0.05, 0.07, 0.03], "cal", NULO, Vector3(180, 0, 0))
	_ojo(l, "cuerpo", Vector3(0.16, 0.1, -0.375), 0.042, "ojo")
	_q(l, "parpado_*", "cuerpo", Vector3(0.16, 0.16, -0.37), Vector3(-20, 0, -10), "caja", [0.15, 0.05, 0.09], "hongo_osc")
	_q(l, "cria_a", "cuerpo", Vector3(-0.36, -0.2, 0.16), NULO, "esfera", [0.17, 0.3], "hongo")
	_q(l, "cria_b", "cuerpo", Vector3(0.3, -0.22, 0.26), NULO, "esfera", [0.14, 0.24], "hongo")
	_q(l, "cria_c", "cuerpo", Vector3(-0.16, -0.24, 0.36), NULO, "esfera", [0.11, 0.2], "hongo")
	_q(l, "ostiolito_a", "cria_a", Vector3(-0.02, 0.14, 0), NULO, "cono", [0.03, 0.05, 0.05, 8], "hongo_osc")
	_q(l, "ostiolito_b", "cria_b", Vector3(0.01, 0.11, 0), NULO, "cono", [0.025, 0.045, 0.05, 8], "hongo_osc")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.36, -0.02, -0.12), Vector3(30, 0, 46), 0.28, 0.07, 0.05, "hongo_osc")
	_q(l, "puno_*", "brazo_*", Vector3(0, -0.3, 0), NULO, "esfera", [0.1, 0.16], "hongo")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.17, -0.33, -0.04), Vector3(0, 0, 4), 0.1, 0.09, 0.1, "hongo_osc")
	_q(l, "pie_*0", "pata_*0", Vector3(0, -0.09, -0.04), NULO, "esfera", [0.13, 0.13], "hongo_osc")
	for k in 5:
		_q(l, "micelio_%d" % k, "arruga", Vector3(0.17 * sin(k * 1.257), -0.06, 0.17 * cos(k * 1.257)), Vector3((60 * cos(k * 1.257)), 0, (-60 * sin(k * 1.257))), "cono", [0.024, 0.006, 0.26, 6], "cal", Vector3(0, -0.1, 0), Vector3(180, 0, 0))
	Salon._corona(l, "ostiolo", Vector3(0, 0.42, 0), 0.16)


## Un cajón de almácigos que se cansó de esperar el trasplante. Se sacó las patas de abajo y salió a plantarse sola.
static func _almaciguera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "caja", [0.84, 0.2, 1.1], "madera_vieja")
	_q(l, "tabla_*", "cuerpo", Vector3(0.43, 0.03, 0), NULO, "caja", [0.04, 0.3, 1.16], "madera_osc")
	_q(l, "frente_a", "cuerpo", Vector3(0, 0.03, -0.56), NULO, "caja", [0.86, 0.3, 0.04], "madera_osc")
	_q(l, "fondo_a", "cuerpo", Vector3(0, 0.03, 0.56), NULO, "caja", [0.86, 0.3, 0.04], "madera_osc")
	_q(l, "tierra", "cuerpo", Vector3(0, 0.11, 0), NULO, "caja", [0.8, 0.06, 1.06], "tierra_negra")
	for k in 6:
		_q(l, "hoyo_%d" % k, "tierra", Vector3(-0.2 + 0.4 * (k % 2), 0.032, -0.34 + 0.34 * (k/2)), NULO, "cono", [0.12, 0.12, 0.014, 14], "hueco")
		_q(l, "cerco_%d" % k, "hoyo_%d" % k, Vector3(0, 0.006, 0), NULO, "toro", [0.105, 0.135], "borde")
		_q(l, "tallo_%d" % k, "hoyo_%d" % k, NULO, Vector3(8 - 16 * (k % 2), 0, 6 - 4 * (k % 3)), "cono", [0.012, 0.02, 0.2 + 0.05 * (k % 3), 6], "brote", Vector3(0, 0.1, 0))
		_q(l, "hojita_*%d" % k, "tallo_%d" % k, Vector3(0.01, 0.18 + 0.04 * (k % 3), 0), Vector3(0, 0, -52), "prisma", [0.09, 0.17, 0.014], "brote", Vector3(0, 0.07, 0))
	_ojo(l, "frente_a", Vector3(0.2, 0.06, -0.03), 0.042, "ojo")
	_q(l, "boca", "frente_a", Vector3(0, -0.07, -0.022), NULO, "caja", [0.34, 0.05, 0.02], "hueco")
	for k in 5:
		_q(l, "astilla_%d" % k, "boca", Vector3(-0.14 + 0.07 * k, 0.02, -0.012), NULO, "prisma", [0.05, 0.06, 0.02], "cal", NULO, Vector3(180, 0, 0))
	_q(l, "rotulo", "fondo_a", Vector3(0, 0.3, 0), Vector3(4, 0, -3), "caja", [0.34, 0.2, 0.02], "papel")
	_q(l, "palito", "rotulo", Vector3(0, -0.12, 0.014), NULO, "caja", [0.03, 0.4, 0.02], "madera_vieja")
	_q(l, "regadera", "cuerpo", Vector3(0.5, 0.08, 0.26), Vector3(0, 0, -8), "cono", [0.09, 0.11, 0.2, 14], "lata")
	_q(l, "pico_reg", "regadera", Vector3(0.05, 0.02, -0.08), Vector3(-52, 0, 0), "cono", [0.018, 0.024, 0.3, 8], "lata", Vector3(0, 0.13, 0))
	_q(l, "flor_reg", "pico_reg", Vector3(0, 0.28, 0), NULO, "cono", [0.055, 0.02, 0.05, 10], "bronce")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.34, -0.08, -0.4 + 0.4 * k), Vector3(10 - 10 * k, 0, 14), 0.24, 0.042, 0.034, "madera_osc")
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.22, 0), Vector3(0, 0, -14), "cono", [0.03, 0.022, 0.32, 8], "raiz_c", Vector3(0, -0.14, 0), Vector3(180, 0, 0))
		_q(l, "raicilla_*%d" % k, "cana_*%d" % k, Vector3(0, -0.27, 0), Vector3(70, 30 * k - 30, 0), "cono", [0.016, 0.003, 0.16, 5], "raiz_c", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	Salon._corona(l, "rotulo", Vector3(0, 0.26, 0), 0.18)


## Se podó la cara para no reconocer lo que estaba sembrando. Desde entonces trabaja mucho mejor.
static func _jardinero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0), NULO, "cono", [0.2, 0.24, 0.24, 14], "lona_verde")
	_q(l, "torso", "cuerpo", Vector3(0, 0.1, 0), NULO, "cono", [0.27, 0.2, 0.56, 14], "camisa", Vector3(0, 0.27, 0))
	_q(l, "delantal", "torso", Vector3(0, 0.14, -0.235), Vector3(-3, 0, 0), "caja", [0.38, 0.62, 0.025], "lona_verde", Vector3(0, -0.1, 0))
	_q(l, "bolsillo", "delantal", Vector3(0, -0.16, -0.02), NULO, "caja", [0.26, 0.18, 0.04], "cuero")
	_q(l, "tijerita", "bolsillo", Vector3(0.06, 0.12, 0), Vector3(0, 0, -10), "prisma", [0.05, 0.2, 0.02], "acero")
	_q(l, "cuello", "torso", Vector3(0, 0.56, 0), NULO, "cono", [0.08, 0.1, 0.12, 10], "lino")
	_q(l, "cabeza", "cuello", Vector3(0, 0.16, 0), NULO, "cono", [0.15, 0.13, 0.3, 16], "lino", Vector3(0, 0.02, 0))
	_q(l, "vacio", "cabeza", Vector3(0, 0.03, -0.1), NULO, "cono", [0.12, 0.12, 0.09, 18], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "bordado", "vacio", Vector3(0, 0, -0.05), NULO, "toro", [0.1, 0.135], "borde", NULO, Vector3(90, 0, 0))
	for k in 7:
		_q(l, "puntada_%d" % k, "bordado", Vector3(0.118 * sin(k * 0.898), 0.118 * cos(k * 0.898), -0.012), Vector3(0, 0, -51.4 * k), "caja", [0.012, 0.05, 0.012], "lana_roja")
	_q(l, "semilla", "vacio", Vector3(0, 0, -0.05), NULO, "esfera", [0.028], "ojo")
	_q(l, "ala_som", "cabeza", Vector3(0, 0.18, 0), Vector3(-4, 0, 3), "cono", [0.36, 0.38, 0.03, 20], "paja")
	_q(l, "copa", "ala_som", Vector3(0, 0.08, 0), NULO, "cono", [0.15, 0.18, 0.17, 16], "paja")
	_q(l, "cinta", "copa", Vector3(0, -0.05, 0), NULO, "cono", [0.183, 0.187, 0.045, 16], "lana_verde")
	_tramo(l, "brazo_*", "torso", Vector3(0.29, 0.48, 0), Vector3(8, 0, 12), 0.32, 0.075, 0.06, "camisa")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(24, 0, -10), 0.3, 0.058, 0.045, "lino")
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "caja", [0.09, 0.13, 0.1], "cuero")
	_q(l, "azadin", "guante_d", Vector3(0, -0.03, -0.02), Vector3(-80, 0, 0), "cono", [0.02, 0.022, 1.15, 8], "madera_osc", Vector3(0, 0.24, 0))
	_q(l, "hoja_az", "azadin", Vector3(0, 0.82, 0), NULO, "caja", [0.2, 0.03, 0.26], "acero", Vector3(0, 0, -0.1))
	for k in 3:
		_q(l, "diente_az_%d" % k, "hoja_az", Vector3(-0.075 + 0.075 * k, -0.03, -0.22), Vector3(26, 0, 0), "prisma", [0.04, 0.14, 0.02], "acero", NULO, Vector3(180, 0, 0))
	_q(l, "almocafre", "guante_i", Vector3(0, -0.05, -0.02), Vector3(-60, 0, 0), "cono", [0.018, 0.02, 0.3, 8], "madera_osc", Vector3(0, 0.08, 0))
	_q(l, "punta_al", "almocafre", Vector3(0, 0.24, 0), Vector3(30, 0, 0), "prisma", [0.1, 0.24, 0.03], "acero", Vector3(0, 0.1, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.12, -0.08, 0), Vector3(4, 0, 3), 0.42, 0.1, 0.075, "lona_verde")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.4, 0), Vector3(-6, 0, -3), 0.32, 0.075, 0.07, "camisa")
	_q(l, "pie_*0", "cana_*0", Vector3(0, -0.38, -0.05), Vector3(2, 0, 0), "caja", [0.14, 0.16, 0.32], "goma")
	_q(l, "rodillera_*0", "cana_*0", Vector3(0, 0.0, -0.06), NULO, "caja", [0.13, 0.14, 0.05], "cuero")
	Salon._corona(l, "copa", Vector3(0, 0.34, 0), 0.17)


## Sembró el primero, uno chiquito, para guardar un dedal. Lo regó tanto que un día ella cupo adentro.
static func _hortelana(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.15, 0), NULO, "cono", [0.42, 0.72, 0.5, 18], "pollera")
	for k in 9:
		_q(l, "tabla_p_%d" % k, "cuerpo", Vector3(0.56 * sin(k * 0.698), -0.08, 0.56 * cos(k * 0.698)), Vector3(-28, 40 * k, 0), "caja", [0.05, 0.5, 0.03], ["lana_roja","indigo","lana_verde"][k%3])
	_q(l, "ruedo", "cuerpo", Vector3(0, -0.5, 0), NULO, "cono", [0.72, 0.94, 0.5, 18], "pollera")
	_q(l, "puntilla", "ruedo", Vector3(0, -0.24, 0), NULO, "toro", [0.88, 0.97], "cal")
	_q(l, "delantal", "cuerpo", Vector3(0, -0.12, -0.6), Vector3(20, 0, 0), "caja", [0.66, 0.86, 0.03], "lino")
	_q(l, "torso", "cuerpo", Vector3(0, 0.24, 0), NULO, "cono", [0.38, 0.4, 0.72, 16], "camisa", Vector3(0, 0.34, 0))
	_q(l, "hueco_p", "torso", Vector3(0, 0.36, -0.3), NULO, "cono", [0.2, 0.2, 0.18, 20], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "brocal_p", "hueco_p", Vector3(0, 0, -0.1), NULO, "toro", [0.17, 0.24], "borde", NULO, Vector3(90, 0, 0))
	_q(l, "brote_p", "hueco_p", Vector3(0, -0.06, -0.05), Vector3(-14, 0, 0), "cono", [0.012, 0.022, 0.3, 6], "brote", Vector3(0, 0.12, 0))
	_q(l, "hoja_p_*", "brote_p", Vector3(0.01, 0.24, 0), Vector3(0, 0, -50), "prisma", [0.1, 0.2, 0.016], "brote", Vector3(0, 0.09, 0))
	_q(l, "chal_*", "torso", Vector3(0.26, 0.64, 0.02), Vector3(0, 0, -34), "caja", [0.42, 0.09, 0.5], "lana_roja")
	_q(l, "cuello", "torso", Vector3(0, 0.7, -0.02), NULO, "cono", [0.12, 0.14, 0.14, 12], "piel")
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.03), NULO, "esfera", [0.23, 0.44], "piel")
	_q(l, "nariz", "cabeza", Vector3(0, -0.02, -0.22), Vector3(-20, 0, 0), "cono", [0.03, 0.055, 0.14, 8], "piel", NULO, Vector3(-60, 0, 0))
	_ojo(l, "cabeza", Vector3(0.085, 0.05, -0.195), 0.034, "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.085, 0.12, -0.2), Vector3(0, 0, 10), "caja", [0.1, 0.026, 0.03], "cana_pelo")
	_q(l, "boca", "cabeza", Vector3(0, -0.13, -0.19), Vector3(0, 0, -3), "caja", [0.12, 0.022, 0.03], "hueco")
	_q(l, "paniuelo", "cabeza", Vector3(0, 0.07, 0.03), Vector3(-12, 0, 0), "esfera", [0.255, 0.42], "lana_verde")
	_q(l, "nudo_pa", "cabeza", Vector3(0, -0.2, -0.13), NULO, "prisma", [0.13, 0.1, 0.05], "lana_verde")
	_q(l, "rodete", "paniuelo", Vector3(0, 0.04, 0.23), NULO, "esfera", [0.12, 0.2], "cana_pelo")
	_tramo(l, "brazo_*", "torso", Vector3(0.42, 0.56, 0), Vector3(14, 0, 18), 0.48, 0.125, 0.1, "camisa")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.46, 0), Vector3(34, 0, -16), 0.46, 0.095, 0.075, "piel")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.5, 0), NULO, "esfera", [0.11, 0.19], "guante")
	for k in 3:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.05 + 0.05 * k, -0.07, -0.03), Vector3(22, 0, 0), "cono", [0.024, 0.014, 0.15, 6], "guante", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	_q(l, "plantador", "mano_d", Vector3(0, -0.05, -0.04), Vector3(-76, 0, 0), "cono", [0.045, 0.05, 1.7, 10], "madera_osc", Vector3(0, 0.3, 0))
	_q(l, "mango_pl", "plantador", Vector3(0, -0.56, 0), NULO, "cono", [0.05, 0.05, 0.44, 10], "madera_vieja", NULO, Vector3(0, 0, 90))
	_q(l, "punta_pl", "plantador", Vector3(0, 1.14, 0), NULO, "cono", [0.004, 0.1, 0.42, 10], "acero", Vector3(0, 0.19, 0))
	_q(l, "estribo_pl", "plantador", Vector3(0, 0.86, 0), NULO, "caja", [0.34, 0.05, 0.07], "hierro")
	_q(l, "canasta", "mano_i", Vector3(0, -0.18, -0.02), NULO, "cono", [0.26, 0.18, 0.22, 14], "paja")
	_q(l, "asa_can", "canasta", Vector3(0, 0.1, 0), NULO, "toro", [0.21, 0.25], "paja", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "semilla_%d" % k, "canasta", Vector3(0.12 * sin(k * 1.257), 0.12, 0.12 * cos(k * 1.257)), NULO, "esfera", [0.055], ["borde","brote"][k%2])
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.6, -0.18 + 0.36 * k), Vector3(4 - 8 * k, 0, 4), 0.4, 0.12, 0.1, "piel")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.44, -0.07), Vector3(-4 + 8 * k, 0, -4), "caja", [0.2, 0.18, 0.42], "goma")
	Salon._corona(l, "rodete", Vector3(0, 0.42, -0.16), 0.26)


## Un jarro con tapa que aprendió a caminar atrás de la comida. Lo que cae adentro no hace ruido al llegar.
static func _nepente(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.64, 0), Vector3(8, 0, 0), "cono", [0.3, 0.2, 0.56, 18], "nepente")
	_q(l, "panza_n", "cuerpo", Vector3(0, -0.22, 0), NULO, "esfera", [0.29, 0.44], "nepente_rojo")
	_q(l, "labio_n", "cuerpo", Vector3(0, 0.29, 0), Vector3(-10, 0, 0), "toro", [0.24, 0.36], "nepente_rojo")
	_q(l, "garganta", "labio_n", Vector3(0, 0.02, 0), NULO, "cono", [0.27, 0.27, 0.02, 18], "hueco")
	_q(l, "jugo", "garganta", Vector3(0, 0.012, 0), NULO, "toro", [0.2, 0.235], "borde")
	for k in 8:
		_q(l, "estria_%d" % k, "labio_n", Vector3(0.3 * sin(k * 0.785), 0.02, 0.3 * cos(k * 0.785)), Vector3(0, 45 * k, 0), "caja", [0.03, 0.07, 0.13], "nepente")
	for k in 4:
		_q(l, "colmillo_%d" % k, "labio_n", Vector3(0.25 * sin(k * 0.5 - 0.75), -0.02, -0.25 * cos(k * 0.5 - 0.75)), Vector3(-12, -28.6 * k + 43, 0), "cono", [0.022, 0.003, 0.16, 6], "cal", Vector3(0, -0.07, 0), Vector3(180, 0, 0))
	_q(l, "tapa", "labio_n", Vector3(0, 0.05, 0.29), Vector3(38, 0, 0), "cono", [0.32, 0.29, 0.045, 18], "nepente", Vector3(0, 0.03, -0.27))
	_q(l, "mancha_t", "tapa", Vector3(0, 0.0, -0.27), NULO, "cono", [0.2, 0.2, 0.02, 14], "nepente_rojo")
	_q(l, "espolon", "tapa", Vector3(0, 0.03, 0.04), Vector3(-50, 0, 0), "cono", [0.004, 0.03, 0.24, 6], "nepente_rojo", Vector3(0, 0.1, 0))
	_ojo(l, "cuerpo", Vector3(0.13, 0.1, -0.25), 0.04, "ojo")
	_q(l, "parpado_*", "cuerpo", Vector3(0.13, 0.16, -0.26), Vector3(0, 0, -14), "caja", [0.13, 0.035, 0.05], "nepente_rojo")
	for k in 2:
		_q(l, "costilla_%d" % k, "cuerpo", Vector3(-0.06 + 0.12 * k, -0.08, -0.262), Vector3(-8, 0, -4 + 8 * k), "caja", [0.03, 0.44, 0.05], "nepente_rojo")
	for k in 2:
		_q(l, "zarcillo_a_*%d" % k, "cuerpo", Vector3(0.25, 0.0, -0.12 + 0.26 * k), Vector3(20 - 40 * k, 0, 58), "cono", [0.03, 0.045, 0.4, 8], "brote", Vector3(0, 0.19, 0))
		_q(l, "zarcillo_b_*%d" % k, "zarcillo_a_*%d" % k, Vector3(0, 0.38, 0), Vector3(0, 0, -120), "cono", [0.018, 0.03, 0.34, 8], "brote", Vector3(0, 0.16, 0))
		_q(l, "rulito_*%d" % k, "zarcillo_b_*%d" % k, Vector3(0, 0.33, 0), NULO, "toro", [0.03, 0.065], "brote", NULO, Vector3(90, 0, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.16, -0.36, -0.16 + 0.16 * k), Vector3(22 - 22 * k, 0, 26), 0.2, 0.045, 0.035, "raiz_c")
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.18, 0), Vector3(0, 0, -26), "cono", [0.036, 0.05, 0.13, 7], "raiz_c", Vector3(0, -0.05, 0))
	Salon._corona(l, "tapa", Vector3(0, 0.36, -0.22), 0.16)


## Una campana de flor que alguien plantó boca abajo. Ronca, y los que la escuchan sueñan que se caen.
static func _floripondio(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.38, 0), NULO, "esfera", [0.3, 0.42], "raiz_c")
	for k in 5:
		_q(l, "bulbo_%d" % k, "cuerpo", Vector3(0.22 * sin(k * 1.257), -0.05, 0.22 * cos(k * 1.257)), Vector3((24 * cos(k * 1.257)), 0, (-24 * sin(k * 1.257))), "esfera", [0.13, 0.26], "raiz_c")
	_q(l, "tronco", "cuerpo", Vector3(0, 0.14, 0.04), Vector3(10, 0, 0), "cono", [0.075, 0.12, 0.62, 10], "brote", Vector3(0, 0.28, 0))
	_q(l, "curva", "tronco", Vector3(0, 0.58, 0), Vector3(52, 0, 0), "cono", [0.05, 0.075, 0.36, 10], "brote", Vector3(0, 0.16, 0))
	_q(l, "caida", "curva", Vector3(0, 0.33, 0), Vector3(58, 0, 0), "cono", [0.075, 0.055, 0.2, 10], "brote", Vector3(0, 0.08, 0))
	_q(l, "caliz", "caida", Vector3(0, 0.17, 0), NULO, "cono", [0.12, 0.08, 0.18, 10], "brote", Vector3(0, 0.07, 0))
	_q(l, "campana", "caliz", Vector3(0, 0.13, 0), NULO, "cono", [0.2, 0.11, 0.42, 14], "petalo", Vector3(0, 0.2, 0))
	_q(l, "vuelo_c", "campana", Vector3(0, 0.4, 0), NULO, "cono", [0.42, 0.2, 0.16, 18], "petalo", Vector3(0, 0.07, 0))
	_q(l, "ribete", "vuelo_c", Vector3(0, 0.15, 0), NULO, "toro", [0.38, 0.45], "lana_roja")
	_q(l, "boca_c", "vuelo_c", Vector3(0, 0.145, 0), NULO, "cono", [0.34, 0.34, 0.02, 18], "hueco")
	_q(l, "fondo_c", "boca_c", Vector3(0, 0.012, 0), NULO, "toro", [0.1, 0.14], "borde")
	for k in 5:
		_q(l, "pico_c_%d" % k, "vuelo_c", Vector3(0.42 * sin(k * 1.257), 0.14, 0.42 * cos(k * 1.257)), Vector3(62, 72 * k, 0), "cono", [0.004, 0.07, 0.24, 8], "petalo", Vector3(0, 0.09, 0))
	_q(l, "pistilo", "boca_c", NULO, NULO, "cono", [0.02, 0.02, 0.32, 8], "brote", Vector3(0, 0.15, 0))
	_q(l, "badajo", "pistilo", Vector3(0, 0.33, 0), NULO, "esfera", [0.055], "polen")
	for k in 4:
		_q(l, "estambre_%d" % k, "boca_c", Vector3(0.1 * sin(k * 1.571), 0, 0.1 * cos(k * 1.571)), Vector3(14, 90 * k, 0), "cono", [0.01, 0.01, 0.24, 6], "cal", Vector3(0, 0.11, 0))
	_ojo(l, "cuerpo", Vector3(0.12, 0.05, -0.25), 0.034, "ojo")
	_q(l, "parpado_*", "cuerpo", Vector3(0.12, 0.1, -0.25), Vector3(0, 0, -10), "caja", [0.11, 0.04, 0.06], "raiz_c")
	_q(l, "bostezo", "cuerpo", Vector3(0, -0.07, -0.28), NULO, "esfera", [0.07, 0.08], "hueco", NULO, NULO, Vector3(1.3, 1, 0.4))
	for k in 3:
		_q(l, "hoja_*%d" % k, "tronco", Vector3(0.05, 0.1 + 0.16 * k, 0), Vector3(0, 70 * k - 60, -64), "prisma", [0.2, 0.5, 0.014], ["brote","hoja_osc"][k%2], Vector3(0, 0.24, 0))
	_q(l, "capullo_*", "tronco", Vector3(0.06, 0.5, 0.04), Vector3(0, 0, -120), "cono", [0.05, 0.02, 0.28, 8], "petalo", Vector3(0, 0.14, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.1, -0.14 + 0.28 * k), Vector3(24 - 48 * k, 0, 20), 0.22, 0.07, 0.05, "raiz_c")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.2, 0), Vector3(-24 + 48 * k, 0, -20), "cono", [0.05, 0.1, 0.12, 9], "raiz_c", Vector3(0, -0.03, 0))
	Salon._corona(l, "curva", Vector3(0, 0.5, 0.18), 0.17)


## Se hace la casa con palitos y un agujero arriba. Dice que la casa es el agujero y que los palitos son para agarrarlo.
static func _canuto(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.46, -0.34), Vector3(-12, 0, 0), "esfera", [0.17, 0.34], "oruga")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.1, -0.17), Vector3(12, 0, 0), "esfera", [0.16, 0.27], "oruga_osc")
	_q(l, "mandibula_*", "cabeza", Vector3(0.06, -0.09, -0.12), Vector3(20, 16, 0), "cono", [0.028, 0.004, 0.15, 6], "negro", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.06, 0.1, -0.08), Vector3(-40, -22, 0), "cono", [0.008, 0.004, 0.24, 5], "negro", Vector3(0, 0.11, 0))
	_ojo(l, "cabeza", Vector3(0.09, 0.03, -0.12), 0.03, "ojo")
	_q(l, "cuello_o", "cuerpo", Vector3(0, 0.02, 0.14), NULO, "cono", [0.16, 0.18, 0.18, 12], "oruga", NULO, Vector3(90, 0, 0))
	_q(l, "canuto", "cuerpo", Vector3(0, 0.12, 0.26), Vector3(24, 0, 0), "cono", [0.26, 0.2, 1.15, 12], "seda", Vector3(0, 0, 0.5), Vector3(90, 0, 0))
	for k in 11:
		_q(l, "palito_%d" % k, "canuto", Vector3(0.235 * sin(k * 0.571) * (1 + 0.04 * (k % 2)), 0.235 * cos(k * 0.571) * (1 + 0.04 * (k % 2)), 0.42 + 0.09 * (k % 3)), Vector3(5 - 10 * (k % 2), 4 * (k % 3) - 4, -32.7 * k), "caja", [0.055, 0.055, 1.0 - 0.12 * (k % 4)], ["madera_vieja","madera_osc","brote"][k%3])
	_q(l, "collar", "canuto", Vector3(0, 0, -0.06), NULO, "toro", [0.18, 0.25], "lana_roja", NULO, Vector3(90, 0, 0))
	_q(l, "boca_can", "canuto", Vector3(0, 0, 1.07), NULO, "cono", [0.23, 0.23, 0.02, 16], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "aro_can", "boca_can", Vector3(0, 0, 0.014), NULO, "toro", [0.2, 0.26], "borde", NULO, Vector3(90, 0, 0))
	_q(l, "hojita_a", "canuto", Vector3(0.1, 0.27, 0.7), Vector3(50, 20, -20), "prisma", [0.16, 0.3, 0.014], "hoja_osc")
	_q(l, "hojita_b", "canuto", Vector3(-0.16, 0.22, 0.34), Vector3(40, -30, 24), "prisma", [0.14, 0.26, 0.014], "brote")
	_q(l, "boton_a", "canuto", Vector3(0.0, 0.29, 0.16), NULO, "cono", [0.06, 0.06, 0.024, 14], "bronce")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.1, -0.08, -0.12 + 0.13 * k), Vector3(14 - 14 * k, 0, 34), 0.18, 0.036, 0.026, "oruga_osc")
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.17, 0), Vector3(0, 0, -40), "cono", [0.024, 0.01, 0.2, 6], "negro", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	for k in 3:
		_q(l, "segmento_%d" % k, "cuerpo" if k == 0 else "segmento_%d" % (k - 1), Vector3(0, -0.12, 0.14) if k == 0 else Vector3(0, -0.02, 0.15), Vector3((10 if k == 0 else 4), 0, 0), "cono", [0.15 - 0.02 * k, 0.16 - 0.02 * k, 0.18, 10], ["oruga","oruga_osc"][k%2], Vector3(0, 0, 0.07), Vector3(90, 0, 0))
		_q(l, "patita_*%d" % k, "segmento_%d" % k, Vector3(0.08, -0.12, 0.07), NULO, "cono", [0.04, 0.05, 0.12 - 0.02 * k, 7], "oruga_osc")
	Salon._corona(l, "cabeza", Vector3(0, 0.36, 0), 0.13)


## Cambió el pico por un barreno porque la madera se le terminaba muy pronto. El aire le rinde más.
static func _carpintero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.0, 0), Vector3(-26, 0, 0), "esfera", [0.23, 0.58], "pluma_negra")
	_q(l, "chaleco", "cuerpo", Vector3(0, 0.04, -0.09), NULO, "esfera", [0.19, 0.44], "pluma_blanca")
	for k in 3:
		_q(l, "raya_%d" % k, "chaleco", Vector3(0, -0.12 + 0.12 * k, -0.155 + 0.03 * absf(k - 1.0)), Vector3(-8 + 8 * k, 0, 0), "caja", [0.24, 0.03, 0.04], "pluma_negra")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.4, -0.05), Vector3(26, 0, 0), "esfera", [0.165, 0.31], "pluma_negra")
	_q(l, "mejilla_*", "cabeza", Vector3(0.1, -0.02, -0.07), NULO, "esfera", [0.08, 0.12], "pluma_blanca")
	for k in 4:
		_q(l, "cresta_%d" % k, "cabeza", Vector3(0, 0.13 - 0.02 * k, -0.06 + 0.07 * k), Vector3(20 + 22 * k, 0, 0), "prisma", [0.05, 0.26 - 0.03 * k, 0.05], "lana_roja", Vector3(0, 0.09, 0))
	_ojo(l, "cabeza", Vector3(0.12, 0.05, -0.08), 0.026, "ojo", false)
	_q(l, "portabroca", "cabeza", Vector3(0, 0.0, -0.13), NULO, "cono", [0.055, 0.075, 0.14, 12], "bronce", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "barreno", "portabroca", Vector3(0, 0, -0.1), NULO, "cono", [0.03, 0.036, 0.56, 10], "acero", Vector3(0, 0, -0.26), Vector3(-90, 0, 0))
	for k in 6:
		_q(l, "helice_%d" % k, "barreno", Vector3(0, 0, -0.05 - 0.085 * k), Vector3(26, 0, 60 * k), "toro", [0.03, 0.066 - 0.004 * k], "acero", NULO, Vector3(90, 0, 0))
	_q(l, "punta_b", "barreno", Vector3(0, 0, -0.55), NULO, "cono", [0.002, 0.05, 0.12, 8], "cal", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.2, 0.14, 0.03), Vector3(0, 0, -10), "caja", [0.055, 0.5, 0.32], "pluma_negra", Vector3(0.01, -0.2, 0.04))
	for k in 3:
		_q(l, "barra_*%d" % k, "ala_*", Vector3(0.036, -0.1 - 0.12 * k, 0.04), NULO, "caja", [0.016, 0.04, 0.3], "pluma_blanca")
	_q(l, "manija_*", "cuerpo", Vector3(0.1, 0.2, 0.16), Vector3(30, 0, -20), "cono", [0.02, 0.02, 0.26, 8], "hierro", Vector3(0, 0.11, 0))
	_q(l, "perilla_*", "manija_*", Vector3(0, 0.24, 0), NULO, "esfera", [0.045], "madera_osc")
	for k in 3:
		_q(l, "timonera_%d" % k, "cuerpo", Vector3(-0.07 + 0.07 * k, -0.26, 0.12), Vector3(62, 10 * (k - 1), 0), "prisma", [0.09, 0.42, 0.03], ["pluma_negra","lana_roja","pluma_negra"][k], Vector3(0, -0.16, 0), Vector3(180, 0, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.24, -0.02), Vector3(34, 0, 3), 0.28, 0.055, 0.034, "pluma_negra")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.27, 0), Vector3(-10, 0, -3), 0.44, 0.026, 0.022, "garra")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.45, 0), Vector3(4, 30 - 30 * k, 0), "cono", [0.018, 0.005, 0.2, 6], "garra", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "espolon_*", "cana_*0", Vector3(0, -0.45, 0), Vector3(4, 0, 0), "cono", [0.005, 0.018, 0.15, 6], "garra", Vector3(0, 0, 0.06), Vector3(-90, 0, 0))
	for k in 5:
		_q(l, "viruta_%d" % k, "portabroca", Vector3(0.08 * sin(k * 1.257), 0.08 * cos(k * 1.257), -0.05 - 0.03 * k), Vector3(40 * k, 30, 60 * k), "toro", [0.018, 0.034], "madera_vieja")
	Salon._corona(l, "cabeza", Vector3(0, 0.52, 0.06), 0.14)


## Tan rica que vino el gusano, y tan grande el agujero que se mudó toda la familia. La manzana es la que camina.
static func _manzana(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.55, 0), NULO, "esfera", [0.44, 0.78], "manzana", NULO, NULO, Vector3(1, 1, 1))
	_q(l, "cachete_*", "cuerpo", Vector3(0.16, 0.06, 0.02), NULO, "esfera", [0.32, 0.7], "manzana")
	_q(l, "hombro_m", "cuerpo", Vector3(0, 0.33, 0), NULO, "cono", [0.1, 0.2, 0.08, 14], "manzana_osc")
	_q(l, "cabo", "hombro_m", Vector3(0, 0.02, 0), Vector3(10, 0, -12), "cono", [0.03, 0.022, 0.28, 7], "madera_osc", Vector3(0, 0.12, 0))
	_q(l, "hoja_m", "cabo", Vector3(0, 0.16, 0), Vector3(0, 30, -66), "prisma", [0.18, 0.38, 0.016], "hoja_osc", Vector3(0, 0.18, 0))
	_q(l, "mordida", "cuerpo", Vector3(-0.36, 0.12, -0.2), Vector3(0, 60, 0), "cono", [0.17, 0.17, 0.07, 16], "pulpa", NULO, Vector3(90, 0, 0))
	_q(l, "hueco_m", "mordida", Vector3(0, 0, -0.04), NULO, "cono", [0.12, 0.12, 0.02, 16], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "aro_m", "hueco_m", Vector3(0, 0, -0.014), NULO, "toro", [0.1, 0.135], "borde", NULO, Vector3(90, 0, 0))
	_q(l, "hueco_n", "cuerpo", Vector3(0.34, -0.12, -0.24), Vector3(0, -55, 0), "cono", [0.09, 0.09, 0.06, 14], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "hueco_o", "cuerpo", Vector3(0.1, 0.24, -0.35), Vector3(-28, -14, 0), "cono", [0.075, 0.075, 0.05, 14], "hueco", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "gusano_%d" % k, "hueco_m" if k == 0 else "gusano_%d" % (k - 1), Vector3(0, 0, -0.02) if k == 0 else Vector3(0, 0, -0.13), Vector3((-20 if k == 0 else [26,30,-20,-26,20][k]), (10 if k == 0 else [0,-26,-20,24,16][k]), 0), "cono", [0.075 - 0.004 * k, 0.078 - 0.004 * k, 0.15, 10], ["gusano","gusano_osc"][k%2], Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "cabeza", "gusano_4", Vector3(0, 0.01, -0.16), NULO, "esfera", [0.1, 0.17], "gusano")
	_q(l, "galera", "cabeza", Vector3(0, 0.08, 0.02), Vector3(-12, 0, 8), "cono", [0.06, 0.065, 0.12, 12], "indigo")
	_q(l, "ala_gal", "galera", Vector3(0, -0.055, 0), NULO, "cono", [0.11, 0.11, 0.014, 14], "indigo")
	_ojo(l, "cabeza", Vector3(0.045, 0.03, -0.085), 0.024, "ojo")
	_q(l, "dientes", "cabeza", Vector3(0, -0.045, -0.085), NULO, "caja", [0.06, 0.035, 0.02], "cal")
	_q(l, "primo", "hueco_n", Vector3(0, 0, -0.05), Vector3(-20, 0, 0), "esfera", [0.07, 0.13], "gusano_osc")
	_q(l, "primo_ojo_*", "primo", Vector3(0.03, 0.02, -0.06), NULO, "esfera", [0.014], "negro")
	_q(l, "sobrina", "hueco_o", Vector3(0, 0, -0.04), NULO, "esfera", [0.055, 0.1], "gusano")
	_q(l, "sobrina_ojo_*", "sobrina", Vector3(0.022, 0.02, -0.046), NULO, "esfera", [0.011], "negro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.28, -0.14 + 0.28 * k), Vector3(10 - 20 * k, 0, 10), 0.2, 0.05, 0.038, "madera_osc")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.2, -0.03), Vector3(-10 + 20 * k, 0, -10), "esfera", [0.085, 0.11], "madera_vieja", NULO, NULO, Vector3(1, 1, 1.5))
	Salon._corona(l, "cabeza", Vector3(0, 0.36, 0), 0.13)


## Dos agujeros por hoja, seis centímetros entre uno y otro. Le sacaron las hojas, y a ella el hambre no se le fue.
static func _perforadora(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, 0.0), NULO, "caja", [0.5, 0.16, 1.1], "esmalte")
	_q(l, "base_p", "cuerpo", Vector3(0, -0.1, 0), NULO, "caja", [0.56, 0.05, 1.16], "goma")
	_q(l, "regleta", "cuerpo", Vector3(0, 0.02, -0.5), NULO, "caja", [0.62, 0.05, 0.06], "acero")
	for k in 5:
		_q(l, "marca_%d" % k, "regleta", Vector3(-0.24 + 0.12 * k, 0.028, 0), NULO, "caja", [0.008, 0.006, 0.05], "negro")
	_q(l, "matriz_*", "cuerpo", Vector3(0.15, 0.09, -0.36), NULO, "cono", [0.085, 0.085, 0.03, 14], "acero")
	_q(l, "ojal_*", "matriz_*", Vector3(0, 0.017, 0), NULO, "cono", [0.06, 0.06, 0.008, 14], "hueco")
	_q(l, "luz_*", "ojal_*", Vector3(0, 0.004, 0), NULO, "toro", [0.056, 0.072], "borde")
	_q(l, "torre_*", "cuerpo", Vector3(0.22, 0.2, 0.26), NULO, "caja", [0.05, 0.34, 0.3], "esmalte")
	_q(l, "eje_p", "cuerpo", Vector3(0, 0.3, 0.26), NULO, "cono", [0.04, 0.04, 0.54, 12], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "brazo_p", "eje_p", Vector3(0, 0.02, 0.02), Vector3(16, 0, 0), "caja", [0.4, 0.1, 1.0], "esmalte_osc", Vector3(0, 0.05, -0.42))
	_q(l, "lomo_p", "brazo_p", Vector3(0, 0.12, -0.42), NULO, "caja", [0.3, 0.05, 0.8], "esmalte")
	_q(l, "goma_p", "brazo_p", Vector3(0, 0.12, -0.82), NULO, "caja", [0.32, 0.06, 0.2], "goma")
	_q(l, "punzon_*", "brazo_p", Vector3(0.15, -0.02, -0.62), NULO, "cono", [0.05, 0.05, 0.24, 12], "acero", Vector3(0, -0.09, 0))
	_q(l, "corona_p_*", "punzon_*", Vector3(0, -0.21, 0), NULO, "cono", [0.052, 0.034, 0.05, 12], "cal")
	_ojo(l, "brazo_p", Vector3(0.14, 0.1, -0.9), 0.044, "ojo")
	_q(l, "ceja_*", "brazo_p", Vector3(0.14, 0.17, -0.9), Vector3(0, 0, 14), "caja", [0.13, 0.03, 0.05], "goma")
	_q(l, "resorte_*", "cuerpo", Vector3(0.1, 0.17, 0.06), NULO, "cono", [0.035, 0.035, 0.2, 8], "bronce")
	for k in 3:
		_q(l, "espira_*%d" % k, "resorte_*", Vector3(0, -0.06 + 0.06 * k, 0), NULO, "toro", [0.03, 0.05], "acero")
	_q(l, "cajon_p", "cuerpo", Vector3(0, -0.02, 0.6), NULO, "caja", [0.42, 0.12, 0.14], "lata")
	for k in 6:
		_q(l, "redondel_%d" % k, "cajon_p", Vector3(-0.17 + 0.07 * k, 0.09 + 0.035 * (k % 2), 0.02 * (k % 3)), Vector3(30 * k, 20 * k, 14 * k), "cono", [0.05, 0.05, 0.012, 12], ["papel","lana_roja","indigo"][k%3])
	_q(l, "lengua_p", "cuerpo", Vector3(0, 0.07, -0.6), Vector3(8, 0, 0), "caja", [0.3, 0.012, 0.4], "papel", Vector3(0, 0, -0.12))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.25, -0.06, -0.38 + 0.38 * k), Vector3(14 - 14 * k, 0, 40), 0.2, 0.036, 0.03, "hierro")
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.19, 0), Vector3(0, 0, -46), "cono", [0.028, 0.036, 0.22, 8], "goma", Vector3(0, -0.09, 0))
	Salon._corona(l, "brazo_p", Vector3(0, 0.44, -0.6), 0.16)


## Todo lo que se cortó y nadie barrió. Gira alrededor de un agujerito, para no perderlo de vista.
static func _remolino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.05, 0), NULO, "esfera", [0.2, 0.3], "hueco")
	_q(l, "aro_v", "cuerpo", NULO, Vector3(14, 0, 0), "toro", [0.2, 0.27], "borde")
	_q(l, "aro_w", "cuerpo", NULO, Vector3(-24, 0, 60), "toro", [0.25, 0.29], "bronce")
	_ojo(l, "cuerpo", Vector3(0.075, 0.04, -0.19), 0.036, "ojo")
	_q(l, "giro_a", "cuerpo", Vector3(0, -0.52, 0), NULO, "cono", [0.24, 0.12, 0.5, 14], "humo")
	for k in 8:
		_q(l, "hojarasca_%d" % k, "giro_a", Vector3(0.24 * sin(k * 0.785), -0.14 + 0.09 * (k % 4), 0.24 * cos(k * 0.785)), Vector3(20 * k, 45 * k, 40 - 20 * (k % 3)), "prisma", [0.13, 0.24, 0.014], ["brote","hoja_osc","petalo","hoja_seca"][k%4])
	_q(l, "giro_b", "cuerpo", Vector3(0, -0.06, 0), NULO, "cono", [0.5, 0.28, 0.34, 16], "humo")
	for k in 9:
		_q(l, "rama_%d" % k, "giro_b", Vector3(0.46 * sin(k * 0.698), -0.06 + 0.06 * (k % 3), 0.46 * cos(k * 0.698)), Vector3(14 * (k % 3) - 14, 40 * k + 90, 18 - 12 * (k % 4)), "caja", [0.5, 0.03, 0.03], ["madera_osc","brote","raiz_c"][k%3])
		_q(l, "hoja_r_%d" % k, "rama_%d" % k, Vector3(0.18, 0.04, 0), Vector3(20, 30, -40), "prisma", [0.13, 0.22, 0.012], ["hoja_seca","brote","hoja_osc"][k%3])
	_q(l, "giro_c", "cuerpo", Vector3(0, 0.34, 0), NULO, "cono", [0.66, 0.46, 0.3, 16], "humo")
	for k in 7:
		_q(l, "recorte_%d" % k, "giro_c", Vector3(0.58 * sin(k * 0.898), 0.02 + 0.07 * (k % 2), 0.58 * cos(k * 0.898)), Vector3(30 * k, 51 * k, 24), "prisma", [0.2, 0.26, 0.014], ["petalo","hoja_seca","papel"][k%3])
	_q(l, "brazo_*", "cuerpo", Vector3(0.3, 0.05, -0.06), Vector3(0, -30, -70), "cono", [0.02, 0.035, 0.7, 7], "raiz_c", Vector3(0, 0.33, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.86, 0), 0.24)


# --- Movimientos ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"chancha_alcancia": # trota pesada, y a cada paso la moneda pega contra la ranura
			return {
				"idle": [3.2, Salon._par("oreja_*", Vector3(0, 0, 12), 0.3, 2) + _onda("rulo_%d", 4, Vector3(0, 6, 0), 0.1) + [["cabeza", Vector3(6, 14, 0), 0.1, 1], ["hocico", Vector3(8, 0, 0), 0.0, 4], ["moneda", "p", Vector3(0, 0.03, 0), 0.2, 3], ["quijada", Vector3(-8, 0, 0), 0.5, 2]]],
				"walk": [0.9, _pasos(2, Vector3(22, 0, 0)) + Salon._par("oreja_*", Vector3(-12, 0, 0), 0.2, 2) + _onda("rulo_%d", 4, Vector3(6, 0, 0), 0.1) + [["cuerpo", Vector3(3, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cabeza", Vector3(-6, 0, 0), 0.15, 2], ["moneda", "p", Vector3(0, 0.07, 0), 0.2, 2], ["moneda", Vector3(0, 0, 20), 0.1, 1]]],
				"run": [0.5, Salon._par("pata_*0", Vector3(44, 0, 0), 0.0, 1, 0.1) + Salon._par("pata_*1", Vector3(44, 0, 0), 0.5, 1, 0.1) + Salon._par("oreja_*", Vector3(-34, 0, 0), 0.1, 1) + [["cuerpo", Vector3(9, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.13, 0), 0.0, 1], ["cabeza", Vector3(-14, 0, 0), 0.2, 1], ["moneda", "p", Vector3(0, 0.12, 0), 0.3, 2], ["quijada", Vector3(-16, 0, 0), 0.1, 2]]],
			}
		&"quena_enroscada": # se desliza en ese, y cada tramo suena un poco después que el anterior
			return {
				"idle": [3.6, _onda("tramo_%d", 8, Vector3(0, 4, 0), 0.12) + [["cuello", Vector3(6, 12, 0), 0.0, 1], ["cabeza", Vector3(-6, 14, 0), 0.15, 1], ["lengueta", "p", Vector3(0, 0, -0.08), 0.0, 3], ["pluma_1", Vector3(10, 0, 0), 0.2, 2], ["borla", Vector3(0, 0, 20), 0.4, 2]]],
				"walk": [1.2, _onda("tramo_%d", 8, Vector3(0, 18, 0), 0.13) + [["cuerpo", Vector3(0, 10, 0), 0.0, 1], ["cuello", Vector3(0, -12, 0), 0.1, 1], ["cabeza", Vector3(0, 8, 0), 0.2, 1], ["borla", Vector3(0, 24, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.03, -0.04), 0.0, 2]]],
				"run": [0.62, _onda("tramo_%d", 8, Vector3(0, 26, 0), 0.13) + [["cuerpo", Vector3(12, 16, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, -0.06, -0.1), 0.0, 2], ["cuello", Vector3(-10, -18, 0), 0.1, 1], ["cabeza", Vector3(10, 10, 0), 0.2, 1], ["lengueta", "p", Vector3(0, 0, -0.1), 0.0, 2]]],
			}
		&"horma_ratonera": # la horma rueda y el capitán camina arriba para no caerse
			return {
				"idle": [2.6, _onda("colita_%d", 4, Vector3(0, 14, 0), 0.1) + Salon._par("bracito_*", Vector3(10, 0, 0), 0.0, 2) + Salon._par("oreja_*", Vector3(0, 0, 14), 0.3, 3) + [["capitan", Vector3(0, 30, 0), 0.0, 1], ["cabeza", Vector3(8, 20, 0), 0.2, 1], ["horma", Vector3(6, 0, 0), 0.0, 1], ["vecino_i0", "e", 0.15, 0.4, 2], ["vecino_d1", "e", 0.15, 0.1, 2]]],
				"walk": [1.0, _onda("colita_%d", 4, Vector3(8, 0, 0), 0.1) + [["horma", Vector3(-150, 0, 0), 0.0, 1], ["capitan", Vector3(0, 0, 8), 0.0, 2], ["piecito_i", Vector3(40, 0, 0), 0.0, 3], ["piecito_d", Vector3(40, 0, 0), 0.5, 3], ["bracito_i", Vector3(30, 0, 0), 0.0, 1], ["bracito_d", Vector3(30, 0, 0), 0.5, 1], ["cuerpo", Vector3(0, 0, 4), 0.0, 1]]],
				"run": [0.56, _onda("colita_%d", 4, Vector3(16, 0, 0), 0.1) + [["horma", Vector3(-175, 0, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["capitan", Vector3(-14, 0, 10), 0.0, 2], ["piecito_i", Vector3(54, 0, 0), 0.0, 3], ["piecito_d", Vector3(54, 0, 0), 0.5, 3], ["gorra", Vector3(-10, 0, 0), 0.1, 2]]],
			}
		&"tucan_podador": # camina con las hojas a medio abrir, probando el filo contra nada
			return {
				"idle": [3.0, Salon._par("mango_*", Vector3(0, 0, 8), 0.1, 3) + Salon._par("ala_*", Vector3(0, 0, 6), 0.5, 1) + [["cabeza", Vector3(4, 28, 8), 0.0, 1], ["hoja_alta", Vector3(10, 0, 0), 0.1, 3], ["hoja_baja", Vector3(-10, 0, 0), 0.1, 3], ["cinto", Vector3(0, 0, 4), 0.3, 1], ["timonera_1", Vector3(8, 0, 0), 0.2, 2]]],
				"walk": [0.8, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-24, 0, 0)) + [["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["cabeza", Vector3(-10, 0, 0), 0.1, 2], ["cabeza", "p", Vector3(0, 0, -0.05), 0.1, 2], ["hoja_alta", Vector3(6, 0, 0), 0.0, 2], ["hoja_baja", Vector3(-6, 0, 0), 0.0, 2], ["util_1", Vector3(16, 0, 0), 0.2, 2]]],
				"run": [0.46, _pasos(1, Vector3(48, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 44), 0.0, 2) + [["cuerpo", Vector3(14, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["hoja_alta", Vector3(16, 0, 0), 0.0, 2], ["hoja_baja", Vector3(-14, 0, 0), 0.0, 2], ["util_0", Vector3(30, 0, 0), 0.2, 2], ["util_2", Vector3(30, 0, 0), 0.3, 2]]],
			}
		&"picaflor_sacabocado": # se queda clavado en el aire, retrocede un dedo y vuelve
			return {
				"idle": [1.4, [["ala_i", Vector3(0, 0, 42), 0.0, 11], ["ala_d", Vector3(0, 0, 42), 0.0, 11], ["cuerpo", "p", Vector3(0, 0.05, 0.05), 0.2, 1], ["cabeza", Vector3(0, 20, 0), 0.0, 1], ["torre", Vector3(0, 30, 0), 0.3, 1], ["cola_a", Vector3(10, 0, 0), 0.1, 2], ["redondel_1", Vector3(60, 0, 0), 0.0, 1], ["redondel_4", Vector3(0, 60, 0), 0.5, 1]]],
				"walk": [0.9, Salon._par("ala_*", Vector3(0, 0, 46), 0.0, 8) + [["cuerpo", "p", Vector3(0.07, 0.08, 0), 0.2, 1], ["cuerpo", Vector3(-6, 0, 8), 0.0, 1], ["cabeza", Vector3(6, 0, -8), 0.1, 1], ["cola_a", Vector3(16, 0, 0), 0.2, 2], ["cinta_0", Vector3(0, 0, 10), 0.3, 1], ["cinta_3", Vector3(0, 0, -10), 0.3, 1], ["redondel_2", Vector3(60, 60, 0), 0.0, 1]]],
				"run": [0.5, Salon._par("ala_*", Vector3(0, 0, 50), 0.0, 5) + Salon._par("garrita_*", Vector3(20, 0, 0), 0.0, 1) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.2, 1], ["cuerpo", Vector3(-14, 0, 12), 0.0, 1], ["cabeza", Vector3(12, 0, -12), 0.1, 1], ["cola_a", Vector3(-20, 0, 0), 0.2, 1], ["redondel_0", Vector3(90, 0, 0), 0.0, 1], ["redondel_3", Vector3(0, 90, 0), 0.0, 1]]],
			}
		&"brocal_errante": # camina como una mesa de piedra, y el balde llega tarde a todos lados
			return {
				"idle": [4.6, Salon._par("ceja_*", Vector3(0, 0, 6), 0.3, 1) + Salon._par("techo_*", Vector3(0, 0, 1.5), 0.5, 2) + [["soga_a", Vector3(8, 0, 4), 0.0, 1], ["balde", Vector3(-6, 0, 0), 0.1, 1], ["torno", Vector3(20, 0, 0), 0.2, 1], ["aro_luz", "e", 0.06, 0.0, 2]]],
				"walk": [1.7, _pasos(2, Vector3(20, 0, 0)) + Salon._par("techo_*", Vector3(0, 0, 2), 0.2, 2) + [["cuerpo", Vector3(0, 4, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["soga_a", Vector3(20, 0, 8), 0.25, 1], ["balde", Vector3(-10, 0, 0), 0.35, 1], ["torno", Vector3(30, 0, 0), 0.1, 1]]],
				"run": [0.9, _pasos(2, Vector3(34, 0, 0)) + Salon._par("techo_*", Vector3(0, 0, 4), 0.2, 2) + Salon._par("ceja_*", Vector3(0, 0, -10), 0.1, 1) + [["cuerpo", Vector3(5, 5, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["soga_a", Vector3(40, 0, 14), 0.25, 1], ["balde", Vector3(-20, 0, 0), 0.35, 1], ["torno", Vector3(60, 0, 0), 0.1, 1]]],
			}
		&"vizcacha_cuevera": # anda a los saltitos con la bolsa golpeándole el lomo, y se para a oler
			return {
				"idle": [2.8, Salon._par("oreja_*", Vector3(0, 0, 14), 0.2, 2) + Salon._par("antebrazo_*", Vector3(10, 0, 0), 0.1, 2) + [["cabeza", Vector3(8, 30, 0), 0.0, 1], ["bigotera", Vector3(6, 0, 0), 0.0, 6], ["cola", Vector3(0, 18, 0), 0.3, 1], ["cachivache_b", Vector3(0, 0, 6), 0.4, 1], ["llama", "e", 0.2, 0.0, 5]]],
				"walk": [0.7, Salon._par("pata_*0", Vector3(26, 0, 0), 0.0, 1, 0.1) + Salon._par("cana_*0", Vector3(-24, 0, 0), 0.1, 1, 0.1) + [["cuerpo", "p", Vector3(0, 0.09, 0), 0.1, 1], ["cuerpo", Vector3(8, 0, 0), 0.2, 1], ["brazo_i", Vector3(16, 0, 0), 0.0, 1], ["brazo_d", Vector3(16, 0, 0), 0.5, 1], ["bolsa", Vector3(-10, 0, 6), 0.3, 1], ["cola", Vector3(16, 0, 0), 0.4, 1], ["cabeza", Vector3(-8, 0, 0), 0.25, 1], ["llama", "e", 0.3, 0.0, 3]]],
				"run": [0.42, Salon._par("pata_*0", Vector3(48, 0, 0), 0.0, 1, 0.1) + Salon._par("cana_*0", Vector3(-40, 0, 0), 0.1, 1, 0.1) + Salon._par("brazo_*", Vector3(50, 0, 0), 0.4, 1) + Salon._par("oreja_*", Vector3(-30, 0, 0), 0.2, 1) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.1, 1], ["cuerpo", Vector3(16, 0, 0), 0.2, 1], ["bolsa", Vector3(-22, 0, 0), 0.3, 1], ["cola", Vector3(34, 0, 0), 0.4, 1], ["cachivache_a", Vector3(20, 0, 0), 0.3, 1]]],
			}
		&"migala_tapadera": # levanta las patas de a una, muy alto, y la tapa golpea en cada paso
			return {
				"idle": [3.6, Salon._fila("pata_*", 4, Vector3(0, 3, 4), 0.13) + Salon._par("palpo_*", Vector3(14, 0, 0), 0.0, 3) + Salon._par("colmillo_*", Vector3(0, 0, 8), 0.4, 2) + [["tapa", Vector3(5, 0, 0), 0.1, 2], ["abdomen", Vector3(4, 0, 0), 0.2, 1], ["aldaba", Vector3(10, 0, 0), 0.15, 2]]],
				"walk": [1.1, Salon._fila("pata_*", 4, Vector3(0, 16, 14), 0.25) + Salon._fila("cana_*", 4, Vector3(0, 0, -12), 0.3) + Salon._par("palpo_*", Vector3(20, 0, 0), 0.0, 2) + [["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["abdomen", Vector3(5, 0, 4), 0.1, 1], ["tapa", Vector3(9, 0, 0), 0.1, 2]]],
				"run": [0.58, Salon._fila("pata_*", 4, Vector3(0, 26, 20), 0.25) + Salon._fila("cana_*", 4, Vector3(0, 0, -20), 0.3) + [["cuerpo", Vector3(5, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["abdomen", Vector3(10, 0, 6), 0.1, 1], ["tapa", Vector3(18, 0, 0), 0.1, 2], ["aldaba", Vector3(30, 0, 0), 0.15, 2]]],
			}
		&"lamprea_flotante": # ondula de lado como en el agua; la boca se abre y se cierra sola
			return {
				"idle": [3.0, _onda("tramo_%d", 8, Vector3(0, 9, 0), 0.12) + Salon._par("velo_*0", Vector3(0, 0, 14), 0.1, 2) + _onda("aleta_%d", 8, Vector3(0, 0, 8), 0.1) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.2, 1], ["labio", "e", 0.08, 0.0, 2], ["garganta", Vector3(0, 0, 14), 0.0, 1], ["cola", Vector3(0, 16, 0), 0.3, 1]]],
				"walk": [1.3, _onda("tramo_%d", 8, Vector3(0, 17, 0), 0.13) + Salon._par("velo_*0", Vector3(0, 0, 20), 0.1, 2) + Salon._par("velo_*1", Vector3(0, 0, 20), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.2, 1], ["cuerpo", Vector3(0, 12, 6), 0.0, 1], ["garganta", Vector3(0, 0, 24), 0.0, 1], ["cola", Vector3(0, 24, 0), 0.3, 1]]],
				"run": [0.7, _onda("tramo_%d", 8, Vector3(0, 24, 0), 0.13) + Salon._par("velo_*0", Vector3(0, 0, 30), 0.1, 2) + [["cuerpo", Vector3(-6, 16, 10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.2, 1], ["labio", "e", 0.12, 0.0, 2], ["garganta", Vector3(0, 0, 40), 0.0, 1], ["cola", Vector3(0, 30, 0), 0.3, 1]]],
			}
		&"bejin_hinchado": # se infla, da un saltito, se desinfla; las crías lo siguen un poco después
			return {
				"idle": [3.0, Salon._par("brazo_*", Vector3(0, 0, 10), 0.2, 1) + Salon._par("parpado_*", Vector3(12, 0, 0), 0.6, 1) + [["cuerpo", "e", 0.05, 0.0, 1], ["ostiolo", "e", 0.12, 0.4, 1], ["espora_0", "p", Vector3(0, 0.06, 0), 0.0, 1], ["espora_1", "p", Vector3(0, 0.1, 0), 0.2, 1], ["espora_2", "p", Vector3(0, 0.14, 0), 0.4, 1], ["cria_a", "e", 0.08, 0.3, 1], ["cria_b", "e", 0.1, 0.5, 1]]],
				"walk": [0.9, _pasos(1, Vector3(26, 0, 0)) + Salon._par("brazo_*", Vector3(20, 0, 12), 0.0, 2) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["cuerpo", Vector3(0, 8, 10), 0.0, 1], ["cuerpo", "e", 0.05, 0.25, 2], ["cria_a", "e", 0.12, 0.3, 2], ["cria_c", "e", 0.14, 0.5, 2], ["espora_1", "p", Vector3(0, 0.12, 0), 0.0, 1]]],
				"run": [0.5, Salon._par("pata_*0", Vector3(30, 0, 0), 0.0, 1) + Salon._par("brazo_*", Vector3(-20, 0, 40), 0.1, 1) + [["cuerpo", "p", Vector3(0, 0.2, 0), 0.0, 1], ["cuerpo", "e", 0.09, 0.3, 1], ["cuerpo", Vector3(12, 0, 0), 0.1, 1], ["ostiolo", "e", 0.3, 0.4, 1], ["cria_b", "e", 0.16, 0.5, 1]]],
			}
		&"almaciguera_inquieta": # camina con las seis patas de a dos y los brotes se balancean todos juntos
			return {
				"idle": [3.2, [["tallo_0", Vector3(6, 0, 4), 0.0, 1], ["tallo_1", Vector3(6, 0, -4), 0.1, 1], ["tallo_2", Vector3(6, 0, 4), 0.2, 1], ["tallo_3", Vector3(6, 0, -4), 0.3, 1], ["tallo_4", Vector3(6, 0, 4), 0.4, 1], ["tallo_5", Vector3(6, 0, -4), 0.5, 1], ["rotulo", Vector3(0, 0, 5), 0.2, 1], ["regadera", Vector3(0, 0, 5), 0.3, 1], ["boca", Vector3(0, 0, 2), 0.0, 2]]],
				"walk": [1.0, Salon._fila("pata_*", 3, Vector3(22, 0, 0), 0.33) + Salon._fila("cana_*", 3, Vector3(-14, 0, 0), 0.4) + [["cuerpo", Vector3(2, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 3], ["tallo_0", Vector3(-12, 0, 0), 0.1, 1], ["tallo_3", Vector3(-12, 0, 0), 0.2, 1], ["tallo_5", Vector3(-12, 0, 0), 0.3, 1], ["rotulo", Vector3(10, 0, 0), 0.2, 2], ["regadera", Vector3(10, 0, 0), 0.1, 2]]],
				"run": [0.54, Salon._fila("pata_*", 3, Vector3(38, 0, 0), 0.33) + Salon._fila("cana_*", 3, Vector3(-26, 0, 0), 0.4) + [["cuerpo", Vector3(4, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 3], ["tallo_0", Vector3(-26, 0, 0), 0.1, 1], ["tallo_1", Vector3(-26, 0, 0), 0.15, 1], ["tallo_2", Vector3(-26, 0, 0), 0.2, 1], ["tallo_4", Vector3(-26, 0, 0), 0.3, 1], ["rotulo", Vector3(22, 0, 0), 0.2, 2], ["regadera", Vector3(20, 0, 0), 0.1, 2]]],
			}
		&"jardinero_sin_cara": # camina midiendo los pasos, con el azadín al hombro y la cara vuelta al piso
			return {
				"idle": [3.8, [["torso", Vector3(5, 0, 2), 0.0, 1], ["cabeza", Vector3(16, 14, 0), 0.1, 1], ["semilla", "p", Vector3(0.04, 0, 0), 0.0, 2], ["vacio", Vector3(0, 0, 20), 0.2, 1], ["antebrazo_i", Vector3(-10, 0, 0), 0.3, 1], ["ala_som", Vector3(0, 0, 4), 0.2, 1], ["azadin", Vector3(4, 0, 0), 0.4, 1], ["tijerita", Vector3(0, 0, 10), 0.5, 2]]],
				"walk": [1.1, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + [["torso", Vector3(5, 8, 2), 0.0, 1], ["cabeza", Vector3(10, -8, 0), 0.1, 1], ["brazo_i", Vector3(26, 0, 0), 0.0, 1], ["brazo_d", Vector3(12, 0, 0), 0.5, 1], ["delantal", Vector3(14, 0, 0), 0.1, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["tijerita", Vector3(0, 0, 14), 0.2, 2]]],
				"run": [0.62, _pasos(1, Vector3(48, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + [["torso", Vector3(18, 12, 4), 0.0, 1], ["cabeza", Vector3(-6, -10, 0), 0.1, 1], ["brazo_i", Vector3(52, 0, 0), 0.0, 1], ["brazo_d", Vector3(26, 0, 10), 0.5, 1], ["delantal", Vector3(34, 0, 0), 0.1, 2], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["ala_som", Vector3(-10, 0, 0), 0.1, 2]]],
			}
		&"hortelana_mayor": # camina despacio y no se agacha nunca: la tierra le sube hasta la mano
			return {
				"idle": [4.4, Salon._par("chal_*", Vector3(0, 0, 3), 0.1, 1) + [["torso", Vector3(3, 0, 2), 0.0, 1], ["cabeza", Vector3(8, 18, 0), 0.1, 1], ["brote_p", Vector3(8, 0, 6), 0.2, 1], ["brazo_i", Vector3(5, 0, 0), 0.3, 1], ["canasta", Vector3(-4, 0, 4), 0.35, 1], ["brocal_p", "e", 0.05, 0.0, 2], ["plantador", Vector3(2, 0, 0), 0.4, 1], ["semilla_1", Vector3(0, 40, 0), 0.0, 1]]],
				"walk": [1.5, _pasos(2, Vector3(18, 0, 0)) + [["cuerpo", Vector3(0, 5, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["torso", Vector3(3, -6, -3), 0.05, 1], ["cabeza", Vector3(0, 6, 0), 0.1, 1], ["brazo_i", Vector3(16, 0, 0), 0.0, 1], ["brazo_d", Vector3(10, 0, 0), 0.5, 1], ["canasta", Vector3(-14, 0, 6), 0.15, 1], ["ruedo", Vector3(6, 0, 4), 0.1, 1], ["brote_p", Vector3(12, 0, 0), 0.2, 2], ["delantal", Vector3(-6, 0, 0), 0.1, 2]]],
				"run": [0.86, _pasos(2, Vector3(30, 0, 0)) + [["cuerpo", Vector3(8, 7, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["torso", Vector3(8, -9, -4), 0.05, 1], ["cabeza", Vector3(-10, 8, 0), 0.1, 1], ["brazo_i", Vector3(34, 0, 0), 0.0, 1], ["brazo_d", Vector3(22, 0, 0), 0.5, 1], ["canasta", Vector3(-26, 0, 10), 0.15, 1], ["ruedo", Vector3(12, 0, 6), 0.1, 1], ["brote_p", Vector3(26, 0, 0), 0.2, 2], ["rodete", Vector3(8, 0, 0), 0.2, 2]]],
			}
		&"nepente_goloso": # se bambolea con el jugo adentro, y la tapa mastica en el aire
			return {
				"idle": [2.8, Salon._par("zarcillo_a_*0", Vector3(0, 0, 8), 0.2, 1) + Salon._par("zarcillo_b_*0", Vector3(0, 0, -14), 0.3, 1) + Salon._par("zarcillo_a_*1", Vector3(0, 0, 8), 0.5, 1) + Salon._par("rulito_*0", Vector3(0, 0, 30), 0.4, 1) + [["tapa", Vector3(10, 0, 0), 0.0, 2], ["cuerpo", Vector3(3, 0, 4), 0.0, 1], ["labio_n", "e", 0.04, 0.1, 2]]],
				"walk": [0.9, Salon._fila("pata_*", 3, Vector3(24, 0, 0), 0.33) + Salon._par("zarcillo_a_*0", Vector3(14, 0, 0), 0.2, 1) + Salon._par("zarcillo_a_*1", Vector3(-14, 0, 0), 0.3, 1) + Salon._par("rulito_*1", Vector3(0, 0, 40), 0.4, 1) + [["cuerpo", Vector3(4, 0, 9), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 3], ["tapa", Vector3(16, 0, 0), 0.1, 2]]],
				"run": [0.5, Salon._fila("pata_*", 3, Vector3(40, 0, 0), 0.33) + Salon._par("zarcillo_a_*0", Vector3(30, 0, 0), 0.2, 1) + Salon._par("zarcillo_a_*1", Vector3(30, 0, 0), 0.35, 1) + Salon._par("zarcillo_b_*0", Vector3(0, 0, -20), 0.3, 1) + [["cuerpo", Vector3(12, 0, 12), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 3], ["tapa", Vector3(30, 0, 0), 0.1, 2]]],
			}
		&"floripondio_ronco": # arrastra el bulbo, y la campana va y viene como si llamara a comer
			return {
				"idle": [4.0, Salon._par("parpado_*", Vector3(16, 0, 0), 0.5, 1) + Salon._par("hoja_*0", Vector3(0, 0, 6), 0.2, 1) + Salon._par("hoja_*1", Vector3(0, 0, 6), 0.3, 1) + [["curva", Vector3(5, 0, 4), 0.0, 1], ["caida", Vector3(6, 0, 5), 0.15, 1], ["campana", Vector3(5, 0, 6), 0.25, 1], ["pistilo", Vector3(12, 0, 8), 0.4, 1], ["bostezo", "e", 0.5, 0.0, 1], ["cuerpo", "e", 0.03, 0.0, 1]]],
				"walk": [1.3, _pasos(2, Vector3(24, 0, 0)) + Salon._par("hoja_*1", Vector3(0, 0, 10), 0.2, 2) + [["cuerpo", Vector3(0, 4, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["tronco", Vector3(4, 0, -7), 0.1, 1], ["caida", Vector3(8, 0, 10), 0.2, 1], ["campana", Vector3(0, 0, 12), 0.3, 1], ["pistilo", Vector3(20, 0, 14), 0.4, 1]]],
				"run": [0.7, _pasos(2, Vector3(40, 0, 0)) + Salon._par("hoja_*0", Vector3(0, 0, 20), 0.1, 2) + Salon._par("hoja_*2", Vector3(0, 0, 20), 0.3, 2) + [["cuerpo", Vector3(6, 5, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["tronco", Vector3(-12, 0, -9), 0.1, 1], ["caida", Vector3(20, 0, 14), 0.2, 1], ["campana", Vector3(12, 0, 16), 0.3, 1], ["pistilo", Vector3(34, 0, 20), 0.4, 1]]],
			}
		&"bicho_canuto": # avanza la cabeza, se planta, y arrastra la casa de un tirón
			return {
				"idle": [3.2, Salon._par("antena_*", Vector3(16, 0, 8), 0.0, 3) + Salon._par("mandibula_*", Vector3(0, 12, 0), 0.1, 4) + _onda("segmento_%d", 3, Vector3(5, 0, 0), 0.1) + [["cabeza", Vector3(8, 24, 0), 0.0, 1], ["canuto", Vector3(2, 0, 3), 0.3, 1], ["hojita_a", Vector3(10, 0, 0), 0.2, 2], ["hojita_b", Vector3(-10, 0, 0), 0.4, 2]]],
				"walk": [1.2, Salon._fila("pata_*", 3, Vector3(26, 0, 0), 0.33) + Salon._fila("cana_*", 3, Vector3(0, 0, -12), 0.4) + _onda("segmento_%d", 3, Vector3(10, 0, 0), 0.12) + Salon._par("antena_*", Vector3(14, 0, 0), 0.0, 2) + [["cuerpo", "p", Vector3(0, 0.02, -0.07), 0.0, 1], ["cuerpo", Vector3(6, 0, 0), 0.1, 1], ["canuto", "p", Vector3(0, 0, 0.05), 0.3, 1], ["canuto", Vector3(-5, 0, 4), 0.2, 1]]],
				"run": [0.6, Salon._fila("pata_*", 3, Vector3(42, 0, 0), 0.33) + Salon._fila("cana_*", 3, Vector3(0, 0, -20), 0.4) + Salon._par("antena_*", Vector3(-30, 0, 0), 0.1, 1) + [["cuerpo", "p", Vector3(0, 0.05, -0.12), 0.0, 1], ["cuerpo", Vector3(10, 0, 0), 0.1, 1], ["canuto", "p", Vector3(0, 0, 0.1), 0.3, 1], ["canuto", Vector3(-10, 0, 7), 0.2, 1], ["hojita_a", Vector3(30, 0, 0), 0.1, 2]]],
			}
		&"carpintero_taladro": # camina a tirones, y la mecha gira sola cuando se distrae
			return {
				"idle": [2.6, Salon._par("manija_*", Vector3(16, 0, 0), 0.0, 2) + Salon._par("ala_*", Vector3(0, 0, 6), 0.4, 1) + [["barreno", Vector3(0, 0, 160), 0.0, 1], ["cabeza", Vector3(0, 30, 0), 0.2, 1], ["cresta_0", Vector3(-10, 0, 0), 0.1, 2], ["cresta_2", Vector3(-10, 0, 0), 0.2, 2]]],
				"walk": [0.72, _pasos(1, Vector3(32, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + [["cabeza", Vector3(-14, 0, 0), 0.1, 2], ["cabeza", "p", Vector3(0, 0, -0.06), 0.1, 2], ["barreno", Vector3(0, 0, 170), 0.0, 1], ["cuerpo", Vector3(3, 0, 4), 0.0, 1], ["timonera_1", Vector3(10, 0, 0), 0.2, 2]]],
				"run": [0.42, _pasos(1, Vector3(50, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 50), 0.0, 2) + [["cuerpo", Vector3(14, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["barreno", Vector3(0, 0, 175), 0.0, 1], ["cresta_0", Vector3(-24, 0, 0), 0.1, 2], ["cresta_1", Vector3(-24, 0, 0), 0.2, 2], ["cresta_3", Vector3(-24, 0, 0), 0.3, 2]]],
			}
		&"manzana_agusanada": # la manzana trota y el gusano se da vuelta para saludar
			return {
				"idle": [3.0, [["gusano_0", Vector3(8, 10, 0), 0.0, 1], ["gusano_1", Vector3(0, 12, 0), 0.1, 1], ["gusano_2", Vector3(0, -12, 0), 0.2, 1], ["gusano_3", Vector3(8, 14, 0), 0.3, 1], ["cabeza", Vector3(0, 20, 0), 0.4, 1], ["primo", "e", 0.2, 0.0, 2], ["sobrina", "e", 0.25, 0.3, 3], ["hoja_m", Vector3(0, 0, 10), 0.2, 2], ["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["galera", Vector3(0, 0, 8), 0.5, 1]]],
				"walk": [0.8, _pasos(2, Vector3(30, 0, 0)) + [["cuerpo", Vector3(4, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["gusano_1", Vector3(10, 0, 0), 0.1, 2], ["gusano_3", Vector3(-12, 0, 0), 0.2, 2], ["cabeza", Vector3(8, 0, 0), 0.3, 2], ["hoja_m", Vector3(0, 0, 16), 0.1, 2], ["cabo", Vector3(8, 0, 0), 0.1, 1]]],
				"run": [0.46, _pasos(2, Vector3(48, 0, 0)) + [["cuerpo", Vector3(12, 0, 10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["gusano_0", Vector3(-16, 0, 0), 0.1, 1], ["gusano_2", Vector3(20, 0, 0), 0.2, 1], ["gusano_4", Vector3(-20, 0, 0), 0.3, 1], ["galera", Vector3(-20, 0, 0), 0.2, 2], ["primo", "e", 0.4, 0.0, 2], ["hoja_m", Vector3(0, 0, 26), 0.1, 2]]],
			}
		&"perforadora_mordedora": # avanza renglón por renglón: un paso, un golpecito de resorte, otro paso
			return {
				"idle": [2.4, Salon._par("resorte_*", Vector3(0, 0, 3), 0.0, 2) + Salon._par("ceja_*", Vector3(0, 0, 8), 0.3, 1) + [["brazo_p", Vector3(5, 0, 0), 0.0, 2], ["luz_i", "e", 0.1, 0.0, 2], ["luz_d", "e", 0.1, 0.2, 2], ["lengua_p", Vector3(6, 0, 0), 0.4, 2], ["redondel_1", Vector3(10, 0, 0), 0.2, 1]]],
				"walk": [0.8, Salon._fila("pata_*", 3, Vector3(20, 0, 0), 0.33) + Salon._fila("cana_*", 3, Vector3(0, 0, 12), 0.4) + [["brazo_p", Vector3(8, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 3], ["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["lengua_p", Vector3(12, 0, 0), 0.2, 2], ["redondel_2", "p", Vector3(0, 0.05, 0), 0.1, 2]]],
				"run": [0.46, Salon._fila("pata_*", 3, Vector3(34, 0, 0), 0.33) + Salon._fila("cana_*", 3, Vector3(0, 0, 20), 0.4) + [["brazo_p", Vector3(14, 0, 0), 0.0, 2], ["cuerpo", Vector3(5, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 3], ["lengua_p", Vector3(26, 0, 0), 0.2, 2], ["redondel_0", "p", Vector3(0, 0.1, 0), 0.1, 2], ["redondel_4", "p", Vector3(0, 0.1, 0), 0.3, 2]]],
			}
		&"remolino_podas": # gira en tres pisos a distinta velocidad, y las ramas largas se quedan atrás
			return {
				"idle": [2.4, Salon._par("brazo_*", Vector3(0, 0, 14), 0.1, 1) + [["giro_a", Vector3(0, 150, 0), 0.0, 1], ["giro_b", Vector3(0, -110, 0), 0.0, 1], ["giro_c", Vector3(0, 80, 0), 0.0, 1], ["aro_w", Vector3(0, 90, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.2, 1], ["aro_v", "e", 0.08, 0.0, 2]]],
				"walk": [1.0, Salon._par("brazo_*", Vector3(20, 0, 18), 0.1, 1) + [["giro_a", Vector3(0, 160, 0), 0.0, 1], ["giro_b", Vector3(0, -130, 0), 0.0, 1], ["giro_c", Vector3(0, 100, 0), 0.0, 1], ["cuerpo", Vector3(6, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.2, 1], ["aro_w", Vector3(0, 120, 0), 0.0, 1]]],
				"run": [0.54, Salon._par("brazo_*", Vector3(40, 0, 24), 0.1, 1) + [["giro_a", Vector3(0, 170, 0), 0.0, 1], ["giro_b", Vector3(0, -150, 0), 0.0, 1], ["giro_c", Vector3(0, 130, 0), 0.0, 1], ["cuerpo", Vector3(16, 0, 12), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.2, 1], ["aro_w", Vector3(0, 150, 0), 0.0, 1]]],
			}
	return {}

## En segundos reales: el golpe cae justo cuando se llena la marca (0,5 s el de cerca y 1 s el de las marcas que caminan).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"chancha_alcancia": # baja el hocico, embiste y se sacude como quien vacía los bolsillos
			o["attack_a"] = [1.7 , [[0.0, {}], [0.26, {"cuerpo": Vector3(-8, 0, 0), "cabeza": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0, 0.2), "pata_i0": Vector3(30, 0, 0)}], [0.5, Salon._am({"cuerpo": Vector3(10, 0, 0), "cabeza": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.45), "pata_*0": Vector3(-24, 0, 0), "pata_*1": Vector3(-30, 0, 0)})], [0.72, {"cuerpo": Vector3(0, 0, 14), "p:cuerpo": Vector3(0, 0.05, -0.3), "p:moneda": Vector3(0, 0.2, 0)}], [0.9, {"cuerpo": Vector3(0, 0, -14), "p:cuerpo": Vector3(0, 0.05, -0.2), "p:moneda": Vector3(0, -0.02, 0)}], [1.1, Salon._am({"cuerpo": Vector3(0, 0, 10), "p:moneda": Vector3(0, 0.14, 0), "oreja_*": Vector3(0, 0, 30)})], [1.7 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(-20, 0, 0), "pata_*0": Vector3(30, 0, 0), "cabeza": Vector3(-20, 0, 0)})], [0.65, Salon._am({"cuerpo": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, 0.16, 0.1), "pata_*0": Vector3(50, 0, 0), "p:moneda": Vector3(0, 0.2, 0)})], [1.0, Salon._am({"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "pata_*0": Vector3(-10, 0, 30), "pata_*1": Vector3(0, 0, 30), "e:moneda": Vector3(0.05, 0.05, 0.05), "cabeza": Vector3(20, 0, 0)})], [1.5, {"cuerpo": Vector3(6, 0, 8), "e:moneda": Vector3(0.05, 0.05, 0.05), "cabeza": Vector3(0, 30, 0)}], [2.1, {"cuerpo": Vector3(4, 0, -8), "e:moneda": Vector3(0.05, 0.05, 0.05), "cabeza": Vector3(0, -30, 0)}], [2.7, {"e:moneda": Vector3(1.2, 1.2, 1.2), "cabeza": Vector3(-10, 0, 0)}], [3.3 , {}]]]
		&"quena_enroscada": # sube y baja la cabeza como dedos sobre los agujeros, nota por nota
			o["attack_a"] = [1.8 , [[0.0, {}], [0.25, {"cuerpo": Vector3(20, 0, 0), "cuello": Vector3(20, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [0.5, {"cuerpo": Vector3(-20, 8, 0), "cuello": Vector3(-24, 0, 0), "cabeza": Vector3(20, 0, 0)}], [0.62, {"cuerpo": Vector3(-8, -10, 0), "cuello": Vector3(-4, 0, 0)}], [0.74, {"cuerpo": Vector3(-22, -8, 0), "cuello": Vector3(-26, 0, 0), "cabeza": Vector3(20, 0, 0)}], [0.86, {"cuerpo": Vector3(-8, 10, 0), "cuello": Vector3(-4, 0, 0)}], [0.98, {"cuerpo": Vector3(-26, 6, 0), "cuello": Vector3(-28, 0, 0), "cabeza": Vector3(22, 0, 0)}], [1.12, {"cuerpo": Vector3(-34, 0, 0), "cuello": Vector3(-30, 0, 0), "cabeza": Vector3(30, 0, 0)}], [1.4, {"cuerpo": Vector3(8, 0, 0), "lengueta": Vector3(-20, 0, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"cuerpo": Vector3(14, 0, 0), "cuello": Vector3(14, 0, 0), "cabeza": Vector3(-14, 0, 0), "tramo_0": Vector3(10, 0, 0)}], [0.75, {"cuerpo": Vector3(20, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:boca": Vector3(1.2, 1.2, 1.2)}], [1.0, {"cuerpo": Vector3(-26, 0, 0), "cuello": Vector3(-20, 0, 0), "cabeza": Vector3(34, 0, 0), "e:boca": Vector3(1.5, 1.5, 1.5), "p:lengueta": Vector3(0, 0, -0.1)}], [1.4, {"cuerpo": Vector3(-24, 0, 8), "cabeza": Vector3(34, 0, 0), "e:nota_0": Vector3(1.6, 1.6, 1.6), "e:nota_1": Vector3(1.6, 1.6, 1.6)}], [1.8, {"cuerpo": Vector3(-24, 0, -8), "cabeza": Vector3(34, 0, 0), "e:nota_2": Vector3(1.6, 1.6, 1.6), "e:nota_3": Vector3(1.6, 1.6, 1.6)}], [2.2, {"cuerpo": Vector3(-20, 0, 6), "cabeza": Vector3(30, 0, 0), "e:nota_4": Vector3(1.6, 1.6, 1.6), "e:nota_5": Vector3(1.6, 1.6, 1.6)}], [2.8, {"cuerpo": Vector3(10, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [3.5 , {}]]]
		&"horma_ratonera": # el capitán gira el timón, y la horma da la vuelta entera inclinada
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, {"cuerpo": Vector3(0, -30, -10), "capitan": Vector3(0, 0, 20), "timon": Vector3(0, 0, 40)}], [0.5, {"cuerpo": Vector3(0, 60, 20), "horma": Vector3(-90, 0, 0), "capitan": Vector3(0, 0, -20), "timon": Vector3(0, 0, -60)}], [0.7, {"cuerpo": Vector3(0, 150, 26), "horma": Vector3(-190, 0, 0), "capitan": Vector3(0, 0, -26), "timon": Vector3(0, 0, -60)}], [0.9, {"cuerpo": Vector3(0, 240, 26), "horma": Vector3(-290, 0, 0), "capitan": Vector3(0, 0, -26), "timon": Vector3(0, 0, -60)}], [1.1, {"cuerpo": Vector3(0, 330, 16), "horma": Vector3(-360, 0, 0), "capitan": Vector3(0, 0, -16)}], [1.4, {"cuerpo": Vector3(0, 360, 0), "horma": Vector3(-360, 0, 0), "gorra": Vector3(-20, 0, 0)}], [1.69, {"cuerpo": Vector3(0, 360, 0), "horma": Vector3(-360, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.35, {"capitan": Vector3(0, 40, 0), "bracito_d": Vector3(80, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [0.7, {"capitan": Vector3(0, -40, 0), "bracito_i": Vector3(80, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:ojal_0": Vector3(1.4, 1, 1.4), "e:ojal_3": Vector3(1.4, 1, 1.4)}], [1.0, Salon._am({"capitan": Vector3(-20, 0, 0), "bracito_*": Vector3(120, 0, 20), "p:capitan": Vector3(0, 0.14, 0), "e:pozo_i0": Vector3(1.5, 1.5, 1.5), "e:pozo_d0": Vector3(1.5, 1.5, 1.5), "cuerpo": Vector3(0, 0, 8)})], [1.5, Salon._am({"cuerpo": Vector3(0, 0, -8), "bracito_*": Vector3(60, 0, 0), "e:pozo_i2": Vector3(1.5, 1.5, 1.5), "e:pozo_d2": Vector3(1.5, 1.5, 1.5), "e:ojal_5": Vector3(1.4, 1, 1.4)})], [2.1, {"cuerpo": Vector3(0, 0, 6), "e:pozo_i4": Vector3(1.5, 1.5, 1.5), "e:pozo_d4": Vector3(1.5, 1.5, 1.5), "capitan": Vector3(0, 40, 0)}], [2.8, {"capitan": Vector3(10, 0, 0), "cabeza": Vector3(20, 0, 0)}], [3.4 , {}]]]
		&"tucan_podador": # abre las dos hojas a más no poder, cierra, abre a la mitad y corta
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, Salon._am({"cabeza": Vector3(-10, 0, 0), "hoja_alta": Vector3(44, 0, 0), "hoja_baja": Vector3(-34, 0, 0), "mango_*": Vector3(0, 0, -40), "ala_*": Vector3(0, 0, 30)})], [0.5, Salon._am({"cabeza": Vector3(10, 0, 0), "cuerpo": Vector3(20, 0, 0), "hoja_alta": Vector3(20, 0, 0), "hoja_baja": Vector3(-16, 0, 0), "mango_*": Vector3(0, 0, -16), "p:cuerpo": Vector3(0, 0, -0.2)})], [0.66, Salon._am({"hoja_alta": Vector3(30, 0, 0), "hoja_baja": Vector3(-26, 0, 0), "mango_*": Vector3(0, 0, -26), "cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)})], [0.8, {"hoja_alta": Vector3(8, 0, 0), "hoja_baja": Vector3(-6, 0, 0), "cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0, -0.34)}], [1.06, {"hoja_alta": Vector3(-4, 0, 0), "hoja_baja": Vector3(8, 0, 0), "cuerpo": Vector3(28, 0, 0), "p:cuerpo": Vector3(0, 0, -0.38), "cabeza": Vector3(8, 0, 0)}], [1.35, {"cabeza": Vector3(-16, 0, 0), "hoja_alta": Vector3(6, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.35, {"cabeza": Vector3(0, 50, 0), "hoja_alta": Vector3(30, 0, 0), "hoja_baja": Vector3(-24, 0, 0)}], [0.5, {"cabeza": Vector3(0, 50, 0), "hoja_alta": Vector3(-2, 0, 0), "hoja_baja": Vector3(4, 0, 0)}], [0.75, {"cabeza": Vector3(0, -50, 0), "hoja_alta": Vector3(30, 0, 0), "hoja_baja": Vector3(-24, 0, 0)}], [1.0, Salon._am({"cabeza": Vector3(-24, 0, 0), "cuerpo": Vector3(-16, 0, 0), "hoja_alta": Vector3(-2, 0, 0), "hoja_baja": Vector3(4, 0, 0), "ala_*": Vector3(0, 0, 90)})], [1.5, Salon._am({"cabeza": Vector3(30, 0, 0), "cuerpo": Vector3(16, 0, 0), "hoja_alta": Vector3(36, 0, 0), "hoja_baja": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 40)})], [1.8, {"cabeza": Vector3(30, 0, 0), "cuerpo": Vector3(16, 0, 0), "hoja_alta": Vector3(-2, 0, 0), "hoja_baja": Vector3(4, 0, 0)}], [2.2, {"cabeza": Vector3(30, 20, 0), "hoja_alta": Vector3(36, 0, 0), "hoja_baja": Vector3(-30, 0, 0)}], [2.5, {"cabeza": Vector3(30, 20, 0), "hoja_alta": Vector3(-2, 0, 0), "hoja_baja": Vector3(4, 0, 0)}], [3.3 , {}]]]
		&"picaflor_sacabocado": # tres pinchazos cortos, casi sin moverse, y se aparta para ver caer el pedazo
			o["attack_a"] = [1.4 , [[0.0, {}], [0.3, {"p:cuerpo": Vector3(0, 0.1, 0.3), "cuerpo": Vector3(10, 0, 0), "torre": Vector3(0, 72, 0)}], [0.5, Salon._am({"p:cuerpo": Vector3(0.1, -0.5, -0.6), "cuerpo": Vector3(-24, -14, 0), "ala_*": Vector3(0, 0, 40)})], [0.56, Salon._am({"p:cuerpo": Vector3(0, -0.4, -0.4), "cuerpo": Vector3(-10, 0, 0), "ala_*": Vector3(0, 0, -30)})], [0.62, Salon._am({"p:cuerpo": Vector3(-0.1, -0.5, -0.6), "cuerpo": Vector3(-24, 14, 0), "ala_*": Vector3(0, 0, 40)})], [0.68, Salon._am({"p:cuerpo": Vector3(0, -0.4, -0.4), "cuerpo": Vector3(-10, 0, 0), "ala_*": Vector3(0, 0, -30)})], [0.74, Salon._am({"p:cuerpo": Vector3(0, -0.5, -0.75), "cuerpo": Vector3(-24, 0, 0), "ala_*": Vector3(0, 0, 40)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, 0.2, 0.3), "cuerpo": Vector3(14, 0, 0), "cabeza": Vector3(20, 0, 0), "torre": Vector3(0, 144, 0), "ala_*": Vector3(0, 0, -30)})], [1.12, Salon._am({"p:cuerpo": Vector3(0, 0.15, 0.3), "e:redondel_1": Vector3(1.8, 1.8, 1.8), "e:redondel_4": Vector3(1.8, 1.8, 1.8), "ala_*": Vector3(0, 0, 40)})], [1.4 , {}]]]
			o["attack_b"] = [3.2 , [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "ala_*": Vector3(0, 0, 46)})], [0.6, Salon._am({"p:cuerpo": Vector3(0, 0.5, 0), "cuerpo": Vector3(0, 90, 0), "ala_*": Vector3(0, 0, -30), "torre": Vector3(0, 72, 0)})], [0.8, Salon._am({"cuerpo": Vector3(0, 180, 0), "p:cuerpo": Vector3(0, 0.6, 0), "ala_*": Vector3(0, 0, 46)})], [1.0, Salon._am({"cuerpo": Vector3(-30, 270, 0), "p:cuerpo": Vector3(0, 0.5, 0), "e:redondel_0": Vector3(2, 2, 2), "e:redondel_2": Vector3(2, 2, 2), "ala_*": Vector3(0, 0, -30)})], [1.4, Salon._am({"cuerpo": Vector3(-30, 360, 0), "p:cuerpo": Vector3(0.2, 0.4, 0), "e:redondel_3": Vector3(2, 2, 2), "e:redondel_5": Vector3(2, 2, 2), "ala_*": Vector3(0, 0, 46)})], [1.9, Salon._am({"cuerpo": Vector3(-30, 360, 0), "p:cuerpo": Vector3(-0.2, 0.4, 0), "torre": Vector3(0, 144, 0), "ala_*": Vector3(0, 0, -30)})], [2.4, Salon._am({"cuerpo": Vector3(-30, 360, 0), "p:cuerpo": Vector3(0.1, 0.3, 0), "torre": Vector3(0, 216, 0), "ala_*": Vector3(0, 0, 46)})], [2.9, Salon._am({"cuerpo": Vector3(0, 360, 0), "ala_*": Vector3(0, 0, -30)})], [3.19, {"cuerpo": Vector3(0, 360, 0)}], [3.2 , {}]]]
		&"brocal_errante": # se inclina para mostrar el fondo, chupa, y tira todo para adelante
			o["attack_a"] = [2.1 , [[0.0, {}], [0.28, {"cuerpo": Vector3(-14, 0, 0), "e:aro_luz": Vector3(0.8, 1, 0.8), "soga_a": Vector3(-20, 0, 0)}], [0.5, Salon._am({"cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0), "e:aro_luz": Vector3(1.04, 3, 1.04), "torno": Vector3(-120, 0, 0), "ceja_*": Vector3(0, 0, -20)})], [0.8, Salon._am({"cuerpo": Vector3(-20, 0, 0), "pata_*0": Vector3(20, 0, 0), "torno": Vector3(-240, 0, 0), "soga_a": Vector3(-30, 0, 0)})], [1.05, Salon._am({"cuerpo": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.2), "pata_*1": Vector3(-30, 0, 0), "soga_a": Vector3(70, 0, 0), "balde": Vector3(30, 0, 0), "torno": Vector3(0, 0, 0)})], [1.5, {"cuerpo": Vector3(-4, 0, 0), "soga_a": Vector3(-20, 0, 0)}], [2.1 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.4, {"soga_a": Vector3(40, 0, 0), "torno": Vector3(-90, 0, 0), "cuerpo": Vector3(-6, 0, 0)}], [0.75, {"soga_a": Vector3(-40, 0, 0), "torno": Vector3(-180, 0, 0), "cuerpo": Vector3(8, 0, 0)}], [1.0, {"soga_a": Vector3(110, 0, 0), "balde": Vector3(40, 0, 0), "torno": Vector3(-300, 0, 0), "cuerpo": Vector3(-12, 0, 0)}], [1.5, Salon._am({"cuerpo": Vector3(0, 0, 6), "soga_a": Vector3(20, 0, 0), "e:aro_luz": Vector3(0.5, 1, 0.5), "ceja_*": Vector3(0, 0, 16)})], [2.1, {"cuerpo": Vector3(0, 0, -6), "e:aro_luz": Vector3(0.7, 2, 0.7)}], [2.5, Salon._am({"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "e:aro_luz": Vector3(1.06, 4, 1.06), "ceja_*": Vector3(0, 0, -20), "torno": Vector3(-420, 0, 0)})], [3.2, {"cuerpo": Vector3(-6, 0, 0), "torno": Vector3(-360, 0, 0)}], [3.89, {"torno": Vector3(-360, 0, 0)}], [3.9 , {}]]]
		&"vizcacha_cuevera": # rasguña con una mano y con la otra, como si vos fueras tierra
			o["attack_a"] = [1.5 , [[0.0, {}], [0.25, {"cuerpo": Vector3(14, -30, 0), "brazo_d": Vector3(120, 0, 30), "antebrazo_d": Vector3(20, 0, 0)}], [0.5, {"cuerpo": Vector3(-16, 34, 0), "brazo_d": Vector3(40, 0, -30), "antebrazo_d": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25), "brazo_i": Vector3(80, 0, -30)}], [0.68, {"cuerpo": Vector3(0, 30, 0), "brazo_i": Vector3(130, 0, -30), "antebrazo_i": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2)}], [0.84, {"cuerpo": Vector3(-16, -34, 0), "brazo_i": Vector3(40, 0, 30), "antebrazo_i": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [1.15, {"cabeza": Vector3(-14, 20, 0), "cola": Vector3(30, 0, 0)}], [1.5 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.25, Salon._am({"cuerpo": Vector3(-30, 0, 0), "brazo_*": Vector3(60, 0, 0), "cabeza": Vector3(20, 0, 0)})], [0.4, {"cuerpo": Vector3(-34, 0, 0), "brazo_i": Vector3(10, 0, 0), "brazo_d": Vector3(80, 0, 0), "cola": Vector3(-30, 0, 0)}], [0.55, {"cuerpo": Vector3(-34, 0, 0), "brazo_i": Vector3(80, 0, 0), "brazo_d": Vector3(10, 0, 0), "bolsa": Vector3(0, 0, 12)}], [0.7, {"cuerpo": Vector3(-36, 0, 0), "brazo_i": Vector3(10, 0, 0), "brazo_d": Vector3(80, 0, 0), "bolsa": Vector3(0, 0, -12)}], [1.0, Salon._am({"cuerpo": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, -0.2, 0), "brazo_*": Vector3(90, 0, 30), "cabeza": Vector3(30, 0, 0), "cola": Vector3(40, 0, 0)})], [1.6, {"cuerpo": Vector3(-56, 20, 0), "p:cuerpo": Vector3(0, -0.26, 0), "brazo_i": Vector3(20, 0, 0), "brazo_d": Vector3(90, 0, 0), "penacho": Vector3(0, 40, 0)}], [2.1, {"cuerpo": Vector3(-56, -20, 0), "p:cuerpo": Vector3(0, -0.26, 0), "brazo_i": Vector3(90, 0, 0), "brazo_d": Vector3(20, 0, 0), "penacho": Vector3(0, -40, 0)}], [2.7, Salon._am({"cuerpo": Vector3(16, 0, 0), "cabeza": Vector3(-10, 40, 0), "oreja_*": Vector3(0, 0, -14)})], [3.3 , {}]]]
		&"migala_tapadera": # abre la tapa de golpe para atrás y la cierra mientras se tira encima
			o["attack_a"] = [1.8 , [[0.0, {}], [0.28, {"abdomen": Vector3(-10, 0, 0), "tapa": Vector3(30, 0, 0), "cuerpo": Vector3(6, 0, 0)}], [0.5, Salon._am({"tapa": Vector3(84, 0, 0), "abdomen": Vector3(16, 0, 0), "cuerpo": Vector3(-10, 0, 0), "palpo_*": Vector3(-30, 0, 0)})], [0.72, Salon._am({"tapa": Vector3(70, 0, 0), "cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.1), "pata_*0": Vector3(0, -20, 40), "colmillo_*": Vector3(-30, 0, 0)})], [0.92, Salon._am({"tapa": Vector3(-24, 0, 0), "cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.4), "pata_*0": Vector3(0, 10, -20), "colmillo_*": Vector3(30, 0, 0), "aldaba": Vector3(60, 0, 0)})], [1.3, {"tapa": Vector3(8, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(0, 0, 6), "pata_*0": Vector3(0, -10, 30)})], [0.5, Salon._am({"cuerpo": Vector3(0, 0, -6), "pata_*0": Vector3(0, 10, -10), "aldaba": Vector3(60, 0, 0)})], [0.7, Salon._am({"pata_*0": Vector3(0, -10, 30), "pata_*1": Vector3(0, 0, 30), "aldaba": Vector3(-20, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(12, 0, 0), "pata_*0": Vector3(0, 10, -14), "pata_*1": Vector3(0, 0, -14), "tapa": Vector3(60, 0, 0), "aldaba": Vector3(60, 0, 0)})], [1.4, {"abdomen": Vector3(-14, 0, 0), "tapa": Vector3(-20, 0, 0)}], [1.7, {"tapa": Vector3(50, 0, 0), "abdomen": Vector3(6, 0, 0)}], [2.0, {"tapa": Vector3(-20, 0, 0), "abdomen": Vector3(-12, 0, 0)}], [2.3, {"tapa": Vector3(50, 0, 0)}], [2.6, Salon._am({"tapa": Vector3(-20, 0, 0), "palpo_*": Vector3(20, 0, 0)})], [3.0, {"tapa": Vector3(4, 0, 0)}], [3.5 , {}]]]
		&"lamprea_flotante": # se pega de boca y retuerce el cuerpo mientras chupa
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.3), "e:labio": Vector3(0.7, 0.7, 0.7), "tramo_0": Vector3(-20, 0, 0)}], [0.5, {"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.6, -0.5), "e:labio": Vector3(1.3, 1, 1.3), "tramo_0": Vector3(24, 0, 0), "tramo_1": Vector3(20, 0, 0)}], [0.76, {"cuerpo": Vector3(-24, 0, 40), "p:cuerpo": Vector3(0, -0.6, -0.45), "e:labio": Vector3(1.1, 1.4, 1.1), "tramo_0": Vector3(24, 16, 0), "garganta": Vector3(0, 0, 60)}], [1.02, {"cuerpo": Vector3(-24, 0, -40), "p:cuerpo": Vector3(0, -0.6, -0.45), "e:labio": Vector3(0.9, 1.8, 0.9), "tramo_0": Vector3(24, -16, 0), "garganta": Vector3(0, 0, 120)}], [1.3, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.15, 0.1), "e:labio": Vector3(1.2, 1.2, 1.2)}], [1.7 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.4, {"tramo_0": Vector3(0, 30, 0), "tramo_1": Vector3(0, 30, 0), "tramo_2": Vector3(0, 30, 0), "cuerpo": Vector3(0, -20, 0), "e:labio": Vector3(0.8, 0.8, 0.8)}], [0.75, {"tramo_0": Vector3(0, -30, 0), "tramo_1": Vector3(0, -30, 0), "tramo_2": Vector3(0, -30, 0), "cuerpo": Vector3(0, 20, 0), "e:labio": Vector3(0.6, 0.6, 0.6)}], [1.0, {"cuerpo": Vector3(-16, 0, 0), "e:labio": Vector3(1.4, 2, 1.4), "p:cuerpo": Vector3(0, 0.2, -0.2), "garganta": Vector3(0, 0, 60)}], [1.5, {"cuerpo": Vector3(0, 30, 20), "tramo_3": Vector3(0, 26, 0), "e:labio": Vector3(1.1, 1.1, 1.1)}], [2.0, {"cuerpo": Vector3(0, -30, -20), "tramo_3": Vector3(0, -26, 0), "e:labio": Vector3(1.1, 1.1, 1.1), "garganta": Vector3(0, 0, 120)}], [2.6, {"cuerpo": Vector3(0, 0, 0), "e:labio": Vector3(1.3, 1.6, 1.3), "cola": Vector3(0, 40, 0)}], [3.3 , {}]]]
		&"bejin_hinchado": # se deja caer de panza, y por el apretón se le escapa el aire
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, Salon._am({"e:cuerpo": Vector3(1.12, 1.14, 1.12), "p:cuerpo": Vector3(0, 0.4, 0), "brazo_*": Vector3(0, 0, 60)})], [0.5, Salon._am({"e:cuerpo": Vector3(1.24, 0.66, 1.24), "p:cuerpo": Vector3(0, -0.14, -0.1), "brazo_*": Vector3(0, 0, 90), "parpado_*": Vector3(20, 0, 0)})], [0.72, {"e:cuerpo": Vector3(1.02, 0.96, 1.02), "p:cuerpo": Vector3(0, 0, 0)}], [0.94, Salon._am({"e:cuerpo": Vector3(0.86, 0.9, 0.86), "e:ostiolo": Vector3(1.7, 1.8, 1.7), "e:espora_1": Vector3(2.4, 2.4, 2.4), "brazo_*": Vector3(0, 0, 30)})], [1.25, {"e:cuerpo": Vector3(1.04, 1.04, 1.04)}], [1.6 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.35, Salon._am({"e:cuerpo": Vector3(1.08, 1.08, 1.08), "brazo_*": Vector3(0, 0, 40)})], [0.7, Salon._am({"e:cuerpo": Vector3(1.18, 1.2, 1.18), "e:ostiolo": Vector3(0.6, 0.8, 0.6), "brazo_*": Vector3(0, 0, 70), "parpado_*": Vector3(-20, 0, 0)})], [1.0, Salon._am({"e:cuerpo": Vector3(0.8, 0.76, 0.8), "e:ostiolo": Vector3(2, 2, 2), "e:espora_0": Vector3(2.6, 2.6, 2.6), "e:espora_1": Vector3(2.6, 2.6, 2.6), "brazo_*": Vector3(0, 0, 10)})], [1.5, {"e:cuerpo": Vector3(0.84, 0.8, 0.84), "cuerpo": Vector3(0, 0, 12), "p:espora_2": Vector3(0, 0.4, 0)}], [2.0, {"e:cuerpo": Vector3(0.9, 0.86, 0.9), "cuerpo": Vector3(0, 0, -12), "e:cria_a": Vector3(1.3, 1.3, 1.3)}], [2.4, {"e:cuerpo": Vector3(0.96, 0.94, 0.96), "e:cria_a": Vector3(0.7, 0.7, 0.7), "e:cria_b": Vector3(1.3, 1.3, 1.3), "e:cria_c": Vector3(1.4, 1.4, 1.4)}], [2.9, {"e:cuerpo": Vector3(1.06, 1.06, 1.06)}], [3.4 , {}]]]
		&"almaciguera_inquieta": # se para en las patas de atrás, cae con el cajón y riega de costado
			o["attack_a"] = [1.8 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.1), "pata_*0": Vector3(-20, 0, 20), "regadera": Vector3(0, 0, -10)})], [0.5, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.16, -0.25), "pata_*0": Vector3(20, 0, 20), "tallo_0": Vector3(-30, 0, 0), "tallo_1": Vector3(-30, 0, 0)})], [0.8, {"cuerpo": Vector3(0, 0, -14), "regadera": Vector3(50, 0, -20), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.1, {"cuerpo": Vector3(0, 20, -14), "regadera": Vector3(70, 0, -20)}], [1.4, {"cuerpo": Vector3(0, 0, 4), "regadera": Vector3(-10, 0, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.35, {"cuerpo": Vector3(0, 0, 10), "tallo_0": Vector3(0, 0, 20), "tallo_1": Vector3(0, 0, 20)}], [0.7, {"cuerpo": Vector3(0, 0, -10), "tallo_2": Vector3(0, 0, -20), "tallo_3": Vector3(0, 0, -20)}], [1.0, {"cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "e:hoyo_0": Vector3(1.3, 1.4, 1.3), "e:hoyo_1": Vector3(1.3, 1.4, 1.3), "e:hoyo_2": Vector3(1.3, 1.4, 1.3), "rotulo": Vector3(-30, 0, 0)}], [1.4, {"p:cuerpo": Vector3(0, -0.12, 0), "e:hoyo_0": Vector3(0.3, 0.3, 0.3), "e:hoyo_1": Vector3(0.3, 0.3, 0.3)}], [1.8, {"p:cuerpo": Vector3(0, -0.04, 0), "cuerpo": Vector3(4, 0, 0), "e:hoyo_2": Vector3(0.3, 0.3, 0.3), "e:hoyo_3": Vector3(0.3, 0.3, 0.3)}], [2.2, {"p:cuerpo": Vector3(0, -0.12, 0), "e:hoyo_4": Vector3(0.3, 0.3, 0.3), "e:hoyo_5": Vector3(0.3, 0.3, 0.3)}], [2.8, {"cuerpo": Vector3(-6, 0, 0), "e:hoyo_1": Vector3(1.2, 1.2, 1.2), "e:hoyo_4": Vector3(1.2, 1.2, 1.2), "rotulo": Vector3(16, 0, 0)}], [3.6 , {}]]]
		&"jardinero_sin_cara": # azadonazo de arriba, tirón al costado y un pinchazo con la otra mano
			o["attack_a"] = [1.9 , [[0.0, {}], [0.28, {"torso": Vector3(-14, 14, 0), "brazo_d": Vector3(150, 0, 10), "antebrazo_d": Vector3(30, 0, 0), "cabeza": Vector3(10, 0, 0)}], [0.5, {"torso": Vector3(28, -6, 0), "brazo_d": Vector3(56, 0, 0), "antebrazo_d": Vector3(-10, 0, 0), "pata_i0": Vector3(30, 0, 0), "cana_i0": Vector3(-20, 0, 0)}], [0.78, {"torso": Vector3(20, 50, 0), "brazo_d": Vector3(60, 0, 50), "antebrazo_d": Vector3(-10, 0, 0), "pata_i0": Vector3(20, 0, 0)}], [1.1, {"torso": Vector3(26, 20, 0), "brazo_i": Vector3(96, 0, 10), "antebrazo_i": Vector3(-20, 0, 0), "brazo_d": Vector3(20, 0, 30)}], [1.45, {"torso": Vector3(2, 0, 0), "brazo_i": Vector3(10, 0, 0), "p:semilla": Vector3(0.06, 0, 0)}], [1.9 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.35, {"torso": Vector3(8, 30, 0), "brazo_i": Vector3(40, 0, -20), "antebrazo_i": Vector3(70, 0, 0), "cabeza": Vector3(24, 20, 0)}], [0.7, {"torso": Vector3(4, 50, 0), "brazo_i": Vector3(70, 0, -40), "antebrazo_i": Vector3(20, 0, 0)}], [1.0, {"torso": Vector3(10, -40, 0), "brazo_i": Vector3(96, 0, 30), "antebrazo_i": Vector3(0, 0, 0), "cabeza": Vector3(10, -20, 0), "e:semilla": Vector3(1.7, 1.7, 1.7)}], [1.4, {"torso": Vector3(10, -10, 0), "brazo_i": Vector3(70, 0, -20), "antebrazo_i": Vector3(40, 0, 0)}], [1.7, {"torso": Vector3(10, -46, 0), "brazo_i": Vector3(96, 0, 30)}], [2.2, Salon._am({"torso": Vector3(0, 0, 0), "brazo_*": Vector3(30, 0, 20), "cabeza": Vector3(-20, 0, 0), "e:bordado": Vector3(1.3, 1.3, 1.3)})], [2.8, {"torso": Vector3(0, 0, 0), "cabeza": Vector3(26, 0, 0), "vacio": Vector3(0, 0, 60)}], [3.6 , {}]]]
		&"hortelana_mayor": # levanta el plantador con las dos manos y lo clava hasta el estribo
			o["attack_a"] = [2.4 , [[0.0, {}], [0.3, Salon._am({"torso": Vector3(-14, 0, 0), "brazo_*": Vector3(130, 0, -10), "antebrazo_*": Vector3(30, 0, 0), "plantador": Vector3(-20, 0, 0), "cabeza": Vector3(-14, 0, 0)})], [0.5, Salon._am({"torso": Vector3(26, 0, 0), "brazo_*": Vector3(60, 0, -10), "antebrazo_*": Vector3(-10, 0, 0), "plantador": Vector3(36, 0, 0), "cabeza": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0)})], [0.86, Salon._am({"torso": Vector3(22, 0, 0), "brazo_*": Vector3(60, 0, -10), "plantador": Vector3(36, 0, 14), "pata_i0": Vector3(40, 0, 0)})], [1.22, Salon._am({"torso": Vector3(24, 0, 0), "brazo_*": Vector3(58, 0, -10), "plantador": Vector3(36, 0, -14), "pata_i0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "e:brocal_p": Vector3(1.3, 1.3, 1.3)})], [1.7, {"torso": Vector3(-4, 0, 0), "brazo_d": Vector3(70, 0, 0), "plantador": Vector3(0, 0, 0), "brazo_i": Vector3(10, 0, 0)}], [2.4 , {}]]]
			o["attack_b"] = [4.2 , [[0.0, {}], [0.4, {"torso": Vector3(4, 24, 0), "brazo_d": Vector3(70, 0, -30), "cabeza": Vector3(20, 20, 0), "brazo_i": Vector3(50, 0, 0)}], [0.75, {"torso": Vector3(0, 40, 0), "brazo_d": Vector3(60, 0, 20), "antebrazo_d": Vector3(30, 0, 0), "e:semilla_0": Vector3(0.1, 0.1, 0.1)}], [1.0, {"torso": Vector3(6, -40, 0), "brazo_d": Vector3(100, 0, 30), "antebrazo_d": Vector3(-10, 0, 0), "cabeza": Vector3(0, -20, 0), "e:semilla_0": Vector3(0.1, 0.1, 0.1), "e:semilla_1": Vector3(0.1, 0.1, 0.1)}], [1.6, Salon._am({"torso": Vector3(0, 0, 0), "brazo_*": Vector3(60, 0, 40), "e:brocal_p": Vector3(1.1, 1.1, 1.1), "brote_p": Vector3(-10, 0, 0), "cabeza": Vector3(-10, 0, 0)})], [2.3, Salon._am({"torso": Vector3(-4, 0, 0), "brazo_*": Vector3(90, 0, 50), "e:brocal_p": Vector3(1.25, 1.25, 1.25), "e:brote_p": Vector3(1.3, 1.6, 1.3)})], [3.0, Salon._am({"torso": Vector3(-10, 0, 0), "brazo_*": Vector3(130, 0, 40), "e:brocal_p": Vector3(1.45, 1.45, 1.45), "e:brote_p": Vector3(1.5, 2.1, 1.5), "cabeza": Vector3(-24, 0, 0)})], [3.4, Salon._am({"torso": Vector3(18, 0, 0), "brazo_*": Vector3(40, 0, 10), "cabeza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0)})], [4.2 , {}]]]
		&"nepente_goloso": # tira la tapa atrás, muerde, y se le vuelca el jugo por los costados
			o["attack_a"] = [1.7 , [[0.0, {}], [0.26, Salon._am({"tapa": Vector3(50, 0, 0), "cuerpo": Vector3(18, 0, 0), "zarcillo_a_*0": Vector3(0, 0, 40)})], [0.5, Salon._am({"tapa": Vector3(-44, 0, 0), "cuerpo": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.3), "zarcillo_a_*0": Vector3(50, 0, -20)})], [0.72, {"tapa": Vector3(-30, 0, 0), "cuerpo": Vector3(-44, 0, 14), "p:cuerpo": Vector3(0, -0.02, -0.3), "e:jugo": Vector3(1.4, 3, 1.4)}], [0.92, {"tapa": Vector3(-20, 0, 0), "cuerpo": Vector3(-44, 0, -14), "p:cuerpo": Vector3(0, -0.02, -0.3), "e:jugo": Vector3(1.4, 3, 1.4)}], [1.3, Salon._am({"tapa": Vector3(20, 0, 0), "cuerpo": Vector3(8, 0, 0), "zarcillo_b_*0": Vector3(0, 0, 30)})], [1.7 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.35, {"tapa": Vector3(40, 0, 0), "cuerpo": Vector3(10, 0, 0)}], [0.7, Salon._am({"tapa": Vector3(60, 0, 0), "cuerpo": Vector3(14, 0, 0), "e:jugo": Vector3(1.3, 1.6, 1.3), "zarcillo_a_*0": Vector3(0, 0, 50), "zarcillo_a_*1": Vector3(0, 0, 50)})], [1.0, Salon._am({"tapa": Vector3(-46, 0, 0), "cuerpo": Vector3(-20, 0, 0), "e:cuerpo": Vector3(1.06, 0.94, 1.06), "zarcillo_a_*0": Vector3(0, 0, -20)})], [1.6, {"tapa": Vector3(-40, 0, 0), "e:cuerpo": Vector3(0.94, 1.08, 0.94)}], [2.1, {"tapa": Vector3(36, 0, 0), "e:cuerpo": Vector3(1.1, 0.92, 1.1), "e:garganta": Vector3(1.1, 1, 1.1)}], [2.6, {"tapa": Vector3(50, 0, 0), "e:cuerpo": Vector3(0.95, 1.08, 0.95), "e:labio_n": Vector3(1.14, 1.4, 1.14)}], [3.0, {"tapa": Vector3(-40, 0, 0), "e:cuerpo": Vector3(1.05, 0.97, 1.05)}], [3.5 , {}]]]
		&"floripondio_ronco": # hamaca la campana a un lado, al otro, y la baja en el medio
			o["attack_a"] = [2.0 , [[0.0, {}], [0.28, {"tronco": Vector3(0, 0, -24), "caida": Vector3(0, 0, -30), "campana": Vector3(0, 0, -20)}], [0.5, {"tronco": Vector3(-20, 30, 26), "caida": Vector3(0, 0, 34), "campana": Vector3(0, 0, 30), "pistilo": Vector3(40, 0, 0)}], [0.8, {"tronco": Vector3(-20, -34, -26), "caida": Vector3(0, 0, -34), "campana": Vector3(0, 0, -30), "pistilo": Vector3(-40, 0, 0)}], [1.1, {"tronco": Vector3(-40, 0, 0), "curva": Vector3(-14, 0, 0), "caida": Vector3(16, 0, 0), "e:campana": Vector3(1.15, 1.05, 1.15), "p:cuerpo": Vector3(0, -0.04, 0)}], [1.55, {"tronco": Vector3(8, 0, 0), "campana": Vector3(-10, 0, 0), "pistilo": Vector3(20, 0, 0)}], [2.0 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, Salon._am({"e:cuerpo": Vector3(1.08, 1.1, 1.08), "e:bostezo": Vector3(2.4, 2.6, 1.4), "parpado_*": Vector3(24, 0, 0)})], [0.75, {"e:cuerpo": Vector3(1.12, 1.16, 1.12), "e:bostezo": Vector3(3, 3.4, 1.6), "tronco": Vector3(10, 0, 0), "campana": Vector3(-20, 0, 0)}], [1.0, {"e:cuerpo": Vector3(0.92, 0.88, 0.92), "e:bostezo": Vector3(0.4, 0.4, 0.6), "tronco": Vector3(-16, 0, 0), "e:campana": Vector3(1.25, 1.1, 1.25), "e:badajo": Vector3(2.4, 2.4, 2.4)}], [1.6, {"tronco": Vector3(-10, 40, 0), "campana": Vector3(0, 0, 14), "e:badajo": Vector3(1.6, 1.6, 1.6)}], [2.2, Salon._am({"tronco": Vector3(-10, -40, 0), "campana": Vector3(0, 0, -14), "parpado_*": Vector3(24, 0, 0)})], [2.8, {"e:cuerpo": Vector3(1.06, 1.06, 1.06), "e:bostezo": Vector3(2, 2.2, 1.4), "tronco": Vector3(6, 0, 0)}], [3.7 , {}]]]
		&"bicho_canuto": # se planta de cabeza y revolea la casa por arriba y por el costado
			o["attack_a"] = [1.8 , [[0.0, {}], [0.28, {"cuerpo": Vector3(-10, -20, 0), "canuto": Vector3(10, 0, 0)}], [0.5, Salon._am({"cuerpo": Vector3(0, 50, -10), "canuto": Vector3(-6, 30, 0), "mandibula_*": Vector3(0, -20, 0)})], [0.68, {"cuerpo": Vector3(0, 120, -14), "canuto": Vector3(-10, 40, 0)}], [0.86, {"cuerpo": Vector3(0, 190, -14), "canuto": Vector3(-14, 30, 0), "p:cuerpo": Vector3(0, 0.08, -0.2)}], [1.05, {"cuerpo": Vector3(0, 230, 0), "canuto": Vector3(-20, -20, 0)}], [1.4, {"cuerpo": Vector3(0, 330, 0), "canuto": Vector3(0, -20, 0)}], [1.79, {"cuerpo": Vector3(0, 360, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(10, 0, 0), "canuto": Vector3(-14, 0, 0), "mandibula_*": Vector3(0, -20, 0)})], [0.7, {"cuerpo": Vector3(20, 0, 0), "canuto": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0)}], [1.0, {"cuerpo": Vector3(-20, 0, 0), "canuto": Vector3(20, -30, 0), "p:canuto": Vector3(0, 0.1, 0), "hojita_a": Vector3(-40, 0, 0)}], [1.4, {"cuerpo": Vector3(-6, 0, 0), "canuto": Vector3(20, 30, 0), "p:canuto": Vector3(0, 0.1, 0), "hojita_b": Vector3(-40, 0, 0)}], [1.9, {"cuerpo": Vector3(-14, 0, 0), "canuto": Vector3(30, 0, 0), "p:canuto": Vector3(0, 0.14, 0), "e:aro_can": Vector3(1.4, 2, 1.4)}], [2.4, Salon._am({"cuerpo": Vector3(6, 0, 0), "canuto": Vector3(-10, 0, 0), "mandibula_*": Vector3(0, 20, 0)})], [3.0, {"cabeza": Vector3(-14, 30, 0)}], [3.5 , {}]]]
		&"carpintero_taladro": # apoya la punta, da manija y empuja con todo el cuerpo
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(-14, 0, 0), "cabeza": Vector3(-10, 0, 0), "manija_*": Vector3(-40, 0, 0), "ala_*": Vector3(0, 0, 30)})], [0.5, Salon._am({"cuerpo": Vector3(18, 0, 0), "cabeza": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "barreno": Vector3(0, 0, 180), "manija_*": Vector3(30, 0, 0)})], [0.63, Salon._am({"cuerpo": Vector3(18, 0, 3), "cabeza": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.27), "barreno": Vector3(0, 0, 360), "manija_*": Vector3(-30, 0, 0)})], [0.76, Salon._am({"cuerpo": Vector3(20, 0, -3), "cabeza": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.34), "barreno": Vector3(0, 0, 540), "manija_*": Vector3(30, 0, 0)})], [0.9, Salon._am({"cuerpo": Vector3(20, 0, 3), "cabeza": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.41), "barreno": Vector3(0, 0, 720), "manija_*": Vector3(-30, 0, 0)})], [1.03, {"cuerpo": Vector3(24, 0, 0), "cabeza": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0, -0.5), "barreno": Vector3(0, 0, 900)}], [1.4, Salon._am({"cuerpo": Vector3(-6, 0, 0), "barreno": Vector3(0, 0, 1000), "ala_*": Vector3(0, 0, 30)})], [1.69, {"barreno": Vector3(0, 0, 1080)}], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, {"cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(-16, 0, 0), "barreno": Vector3(0, 0, 180)}], [0.7, Salon._am({"cabeza": Vector3(-34, 0, 0), "cuerpo": Vector3(-24, 0, 0), "ala_*": Vector3(0, 0, 70), "barreno": Vector3(0, 0, 540)})], [1.0, Salon._am({"cabeza": Vector3(50, 0, 0), "cuerpo": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, 30), "barreno": Vector3(0, 0, 900), "p:cuerpo": Vector3(0, -0.1, -0.1)})], [1.5, Salon._am({"cabeza": Vector3(54, 0, 0), "cuerpo": Vector3(30, 30, 0), "p:cuerpo": Vector3(0, -0.14, -0.1), "barreno": Vector3(0, 0, 1440), "manija_*": Vector3(40, 0, 0)})], [2.0, Salon._am({"cabeza": Vector3(54, 0, 0), "cuerpo": Vector3(30, -30, 0), "p:cuerpo": Vector3(0, -0.14, -0.1), "barreno": Vector3(0, 0, 1980), "manija_*": Vector3(-40, 0, 0), "e:viruta_0": Vector3(1.8, 1.8, 1.8), "e:viruta_3": Vector3(1.8, 1.8, 1.8)})], [2.5, {"cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-8, 0, 0), "barreno": Vector3(0, 0, 2160), "cresta_0": Vector3(30, 0, 0)}], [3.39, {"barreno": Vector3(0, 0, 2160)}], [3.4 , {}]]]
		&"manzana_agusanada": # muerde el primo, muerde la sobrina, y el del sombrero se tira de cabeza
			o["attack_a"] = [1.7 , [[0.0, {}], [0.26, {"cuerpo": Vector3(0, 30, 0), "gusano_0": Vector3(20, 0, 0), "gusano_1": Vector3(10, 0, 0)}], [0.5, {"cuerpo": Vector3(6, 60, 0), "p:primo": Vector3(0, 0, -0.24), "e:primo": Vector3(1.5, 1.5, 1.5)}], [0.72, {"cuerpo": Vector3(20, 10, 0), "p:sobrina": Vector3(0, 0, -0.26), "e:sobrina": Vector3(1.7, 1.7, 1.7), "gusano_0": Vector3(30, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [0.94, {"cuerpo": Vector3(14, -50, 0), "gusano_0": Vector3(-20, 0, 0), "gusano_1": Vector3(-26, 0, 0), "gusano_2": Vector3(20, 0, 0), "gusano_3": Vector3(20, 0, 0), "cabeza": Vector3(10, 0, 0), "galera": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [1.3, {"cuerpo": Vector3(0, -10, 0), "gusano_0": Vector3(14, 0, 0), "galera": Vector3(-16, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.35, {"gusano_0": Vector3(20, 0, 0), "gusano_1": Vector3(20, 0, 0), "cabeza": Vector3(0, 40, 0)}], [0.7, {"gusano_0": Vector3(30, 0, 0), "gusano_1": Vector3(20, 0, 0), "cabeza": Vector3(0, -40, 0), "galera": Vector3(0, 0, 20), "cuerpo": Vector3(-8, 0, 0)}], [1.0, {"cuerpo": Vector3(20, 0, 0), "gusano_0": Vector3(-40, 0, 0), "gusano_1": Vector3(-40, 0, 0), "gusano_2": Vector3(-20, 0, 0), "e:gusano_3": Vector3(0.6, 0.6, 0.6), "p:cuerpo": Vector3(0, -0.05, 0)}], [1.4, {"cuerpo": Vector3(0, 0, 10), "e:gusano_0": Vector3(0.1, 0.1, 0.1), "e:primo": Vector3(1.8, 1.8, 1.8)}], [1.8, {"cuerpo": Vector3(0, 0, -10), "e:gusano_0": Vector3(0.1, 0.1, 0.1), "e:primo": Vector3(0.4, 0.4, 0.4), "e:sobrina": Vector3(1.9, 1.9, 1.9)}], [2.3, {"cuerpo": Vector3(0, 0, 6), "e:gusano_0": Vector3(0.1, 0.1, 0.1), "e:sobrina": Vector3(0.4, 0.4, 0.4)}], [2.8, {"e:gusano_0": Vector3(1, 1, 1), "gusano_0": Vector3(24, 0, 0), "cabeza": Vector3(0, 0, 20), "galera": Vector3(0, 0, -20)}], [3.4 , {}]]]
		&"perforadora_mordedora": # dos golpes de palanca, el segundo un renglón más adelante
			o["attack_a"] = [1.5 , [[0.0, {}], [0.28, Salon._am({"brazo_p": Vector3(30, 0, 0), "cuerpo": Vector3(8, 0, 0), "ceja_*": Vector3(0, 0, -20)})], [0.5, Salon._am({"brazo_p": Vector3(-15, 0, 0), "cuerpo": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.1), "e:resorte_*": Vector3(1.2, 0.5, 1.2)})], [0.72, Salon._am({"brazo_p": Vector3(34, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0.04, -0.24), "e:resorte_*": Vector3(0.9, 1.3, 0.9)})], [0.92, Salon._am({"brazo_p": Vector3(-15, 0, 0), "cuerpo": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.4), "e:resorte_*": Vector3(1.2, 0.5, 1.2), "p:redondel_3": Vector3(0, 0.12, 0)})], [1.2, {"brazo_p": Vector3(8, 0, 0), "lengua_p": Vector3(-14, 0, 0)}], [1.5 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, {"brazo_p": Vector3(20, 0, 0), "lengua_p": Vector3(-10, 0, 0)}], [0.6, {"brazo_p": Vector3(-10, 0, 0), "lengua_p": Vector3(20, 0, 0)}], [0.8, Salon._am({"brazo_p": Vector3(36, 0, 0), "cuerpo": Vector3(12, 0, 0), "pata_*0": Vector3(-14, 0, 0)})], [1.0, Salon._am({"brazo_p": Vector3(-16, 0, 0), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0), "e:resorte_*": Vector3(1.3, 0.4, 1.3), "e:luz_*": Vector3(1.6, 1.6, 1.6)})], [1.5, {"brazo_p": Vector3(34, 0, 0), "cuerpo": Vector3(8, 45, 0), "p:cuerpo": Vector3(0, 0.08, 0)}], [1.95, Salon._am({"brazo_p": Vector3(-16, 90, 0), "cuerpo": Vector3(-6, 90, 0), "p:cuerpo": Vector3(0, -0.08, 0), "e:resorte_*": Vector3(1.3, 0.4, 1.3), "e:luz_*": Vector3(1.6, 1.6, 1.6)})], [2.5, {"brazo_p": Vector3(10, 0, 0), "cuerpo": Vector3(0, 30, 0), "p:redondel_0": Vector3(0, 0.2, 0), "p:redondel_5": Vector3(0, 0.2, 0)}], [3.0, Salon._am({"ceja_*": Vector3(0, 0, 14)})], [3.4 , {}]]]
		&"remolino_podas": # se afina, y al girar se abre cada vez más ancho
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"e:giro_b": Vector3(0.7, 1.2, 0.7), "e:giro_c": Vector3(0.7, 1.2, 0.7), "cuerpo": Vector3(0, -60, 0), "brazo_*": Vector3(0, 0, -50)})], [0.5, Salon._am({"cuerpo": Vector3(0, 60, 0), "e:giro_a": Vector3(1.5, 1, 1.5), "brazo_*": Vector3(0, 0, 30)})], [0.7, Salon._am({"cuerpo": Vector3(0, 180, 6), "e:giro_a": Vector3(1.3, 1, 1.3), "e:giro_b": Vector3(1.3, 1, 1.3), "brazo_*": Vector3(0, 0, 40)})], [0.9, Salon._am({"cuerpo": Vector3(0, 300, 8), "e:giro_b": Vector3(1.4, 1, 1.4), "e:giro_c": Vector3(1.2, 1, 1.2), "brazo_*": Vector3(0, 0, 46)})], [1.1, Salon._am({"cuerpo": Vector3(0, 420, 8), "e:giro_c": Vector3(1.45, 1, 1.45), "e:giro_b": Vector3(1.4, 1, 1.4), "brazo_*": Vector3(0, 0, 50)})], [1.4, {"cuerpo": Vector3(0, 600, 0), "e:giro_c": Vector3(1.1, 1, 1.1)}], [1.69, {"cuerpo": Vector3(0, 720, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.35, {"e:giro_a": Vector3(0.6, 1.2, 0.6), "e:giro_b": Vector3(0.6, 1.2, 0.6), "cuerpo": Vector3(0, -90, 0)}], [0.7, {"e:giro_c": Vector3(0.6, 1.3, 0.6), "e:giro_b": Vector3(0.6, 1.3, 0.6), "cuerpo": Vector3(0, -180, 0), "p:cuerpo": Vector3(0, 0.3, 0), "e:aro_v": Vector3(0.6, 0.6, 0.6)}], [1.0, Salon._am({"e:giro_a": Vector3(1.6, 0.8, 1.6), "e:giro_b": Vector3(1.5, 0.8, 1.5), "e:giro_c": Vector3(1.5, 0.8, 1.5), "cuerpo": Vector3(0, 0, 0), "brazo_*": Vector3(0, 0, 60), "p:cuerpo": Vector3(0, 0.1, 0)})], [1.6, Salon._am({"e:giro_b": Vector3(1.3, 1, 1.3), "e:giro_c": Vector3(1.4, 1, 1.4), "cuerpo": Vector3(0, 120, 0), "brazo_*": Vector3(0, 0, 40), "e:aro_v": Vector3(1.3, 1.3, 1.3)})], [2.3, Salon._am({"e:giro_b": Vector3(0.8, 1.1, 0.8), "e:giro_c": Vector3(0.7, 1.2, 0.7), "cuerpo": Vector3(0, 240, 0), "brazo_*": Vector3(0, 0, -50), "e:aro_v": Vector3(1.6, 1.6, 1.6)})], [2.9, {"e:giro_c": Vector3(1.1, 1, 1.1), "cuerpo": Vector3(0, 360, 0), "e:aro_v": Vector3(0.8, 0.8, 0.8)}], [3.59, {"cuerpo": Vector3(0, 360, 0)}], [3.6 , {}]]]
	return _comunes(o, "cuerpo", cae, echa)

extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Batán de la Niebla (Marjal de los Ecos): herramientas de tejer, bichos de taller y prendas que se
## llenaron de recuerdos ajenos. Cada prenda guarda lo que le pasó a quien la usó; estas lo guardaron tanto que se levantaron.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"fieltro_rojo": ["tela", "a8342c", 0.95, 2.4, 1.0, 0.0], "fieltro_gris": ["tela", "777a7c", 0.95, 2.4, 1.0, 0.0],
	"fieltro_crudo": ["tela", "cdbd9c", 0.95, 2.2, 1.0, 0.0], "fieltro_negro": ["tela", "24222a", 0.95, 2.4, 1.0, 0.0],
	"fieltro_pardo": ["tela", "6b4c35", 0.95, 2.4, 1.0, 0.0], "fieltro_verde": ["tela", "4f6b43", 0.95, 2.4, 1.0, 0.0],
	"fieltro_azul": ["tela", "2f4676", 0.95, 2.4, 1.0, 0.0], "fieltro_rosa": ["tela", "c98a86", 0.95, 2.4, 1.0, 0.0],
	"luto": ["tela", "16141a", 0.95, 2.0, 1.0, 0.0], "encaje": ["tela", "2c2733", 0.95, 5.0, 0.6, 0.0],
	"sabana": ["tela", "e6e2d6", 0.9, 2.0, 1.0, 0.0], "arpillera": ["tela", "9a8059", 1.0, 5.0, 1.0, 0.0],
	"lana": ["pelaje", "e4dcc8", 0.95, 2.6, 1.0, 0.0], "lana_gris": ["pelaje", "8f8c88", 0.95, 2.6, 1.0, 0.0],
	"lana_parda": ["pelaje", "8a6a4c", 0.95, 2.6, 1.0, 0.0], "vaho": ["pelaje", "e9f0f2", 0.9, 2.0, 0.55, 0.0],
	"hilo": ["paja", "d8caa2", 0.85, 5.0, 1.0, 0.0], "hilo_rojo": ["paja", "c2333c", 0.8, 5.0, 1.0, 0.0],
	"hilo_azul": ["paja", "3f62a8", 0.8, 5.0, 1.0, 0.0], "hilo_sombra": ["paja", "2a2438", 0.9, 5.0, 1.0, 0.0],
	"hilo_nieve": ["paja", "dfe9ee", 0.85, 5.0, 1.0, 0.0], "estopa": ["paja", "a99468", 1.0, 3.0, 1.0, 0.0],
	"cana": ["paja", "9aa060", 0.7, 2.0, 1.0, 0.0], "cordel": ["paja", "8c6f48", 0.95, 4.0, 1.0, 0.0],
	"pino": ["madera_tabla", "b08a58", 0.75, 2.0, 1.0, 0.0], "boj": ["madera_tabla", "cda568", 0.35, 1.8, 1.0, 0.0],
	"roble": ["madera_tabla", "6e4a2e", 0.6, 2.0, 1.0, 0.0], "mojada": ["madera_viga", "46382c", 0.35, 2.0, 1.0, 0.0],
	"viga": ["madera_viga", "5c4230", 0.8, 2.0, 1.0, 0.0], "hierro": ["hierro", "3a3d42", 0.5, 2.6, 1.0, 0.8],
	"acero": ["hierro", "aeb5bc", 0.2, 2.6, 1.0, 0.95], "oxido": ["hierro", "80492f", 0.85, 2.4, 1.0, 0.4],
	"laton": ["bronce", "cfa850", 0.25, 1.8, 1.0, 0.95], "bronce": ["bronce", "8d6a38", 0.4, 1.8, 1.0, 0.9],
	"hueso": ["hueso", "ded6c2", 0.5, 2.2, 1.0, 0.0], "nacar": ["marmol_aguja", "e9e4e6", 0.12, 1.4, 1.0, 0.1],
	"cuero": ["cuero", "7a4b2e", 0.6, 2.4, 1.0, 0.0], "cuero_negro": ["cuero", "211c1b", 0.45, 2.4, 1.0, 0.0],
	"jabon": ["cera", "d9c98f", 0.3, 1.4, 1.0, 0.0], "jabon_gastado": ["cera", "eee4bd", 0.15, 1.4, 1.0, 0.0],
	"espuma": ["cristal", "eef7fb", 0.05, 1.4, 0.45, 0.0], "agua": ["cristal", "6fb2c8", 0.03, 1.2, 0.5, 0.0],
	"agua_honda": ["cristal", "2f6f8c", 0.05, 1.2, 0.72, 0.0], "azulete": ["revoque", "2b45c4", 0.9, 1.6, 1.0, 0.0],
	"sapo": ["piel_bicho", "5f7350", 0.45, 2.0, 1.0, 0.0], "sapo_azul": ["piel_bicho", "3b56b0", 0.4, 2.0, 1.0, 0.0],
	"panza": ["piel_bicho", "c9c39a", 0.4, 2.2, 1.0, 0.0], "lengua": ["piel_bicho", "3a3fb8", 0.15, 2.0, 1.0, 0.0],
	"helada": ["piel_bicho", "8f6a86", 0.5, 1.8, 1.0, 0.0], "morada": ["piel_bicho", "6b2c5c", 0.35, 1.6, 1.0, 0.0],
	"rostro": ["piel_bicho", "c9a58c", 0.6, 2.2, 1.0, 0.0], "una": ["colmillo", "4d4256", 0.3, 2.0, 1.0, 0.0],
	"quitina": ["piel_bicho", "5a3524", 0.25, 2.2, 1.0, 0.2], "pluma": ["plumas", "273a63", 0.6, 2.0, 1.0, 0.0],
	"pluma_clara": ["plumas", "d9cdb4", 0.8, 2.0, 1.0, 0.0], "musgo": ["musgo", "56703c", 1.0, 2.0, 1.0, 0.0],
	"piedra": ["piedra_partida", "7d7a74", 0.9, 1.6, 1.0, 0.0], "nieve": ["nieve", "eef3f7", 0.8, 1.6, 1.0, 0.0],
	"papel": ["revoque", "e6dcc0", 0.9, 1.2, 1.0, 0.0], "hueco": ["roca", "08070b", 1.0, 1.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe0a0", 4.0], "ojo_frio": ["bcd8ff", 4.0], "ojo_verde": ["8dfda3", 3.4], "recuerdo": ["bcffef", 2.6],
	"brasa": ["ff8a3c", 3.0], "sangre": ["ff4a52", 2.2], "azul": ["6f86ff", 2.4], "corona": ["eafff6", 4.5]}
const POR_AIRE: Array[StringName] = [&"golondrina_nudo"]
const RASTREROS: Array[StringName] = [&"alfiletero_erizo", &"cordero_vaho", &"estopa_blanda", &"lanzadera_rota", &"ovillo_fatuo",
	&"rata_jabon", &"sapo_azulete", &"sombrero_fieltro", &"tijereta_lana"]

static var _arcon: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _arcon.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_arcon[especie] = l
	return _arcon[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "batan_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"alfiletero_erizo": _alfiletero(l)
		&"bobina_mellada": _bobina(l)
		&"cordero_vaho": _cordero(l)
		&"costurero_flaco": _costurero(l)
		&"devanadora_madre": _devanadora(l)
		&"esquila_larga": _esquila(l)
		&"estopa_blanda": _estopa(l)
		&"golondrina_nudo": _golondrina(l)
		&"huso_espiral": _huso(l)
		&"lanzadera_rota": _lanzadera(l)
		&"lavandera_agua": _lavandera(l)
		&"leva_de_molino": _leva(l)
		&"manton_viuda": _manton(l)
		&"mazo_tierno": _mazo(l)
		&"ovillo_fatuo": _ovillo(l)
		&"rata_jabon": _rata(l)
		&"sabanon": _sabanon(l)
		&"sapo_azulete": _sapo(l)
		&"sombrero_fieltro": _sombrero(l)
		&"tijereta_lana": _tijereta(l)

## La corona de los élites, que cada cuerpo lleva en su lugar.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Tomate de costura con patas de dedal. Los alfileres no tienen cabeza: tienen una perla al medio y punta para los dos lados.
## Atrás arrastra la frutilla de esmeril donde las agujas iban a afilarse.
static func _alfiletero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.4, 0.64], "fieltro_rojo", NULO, NULO, Vector3(1, 1, 1.15))
	for k in 3:
		_q(l, "costura_%d" % k, "cuerpo", NULO, Vector3(0, 60 * k, 0), "toro", [0.4, 0.43], "hilo", NULO, Vector3(90, 0, 0), Vector3(1.05, 1, 0.77))
	for k in 5:
		_q(l, "hoja_%d" % k, "cuerpo", Vector3(0, 0.31, 0.04), Vector3(-72, 72 * k, 0), "prisma", [0.13, 0.26, 0.03], "fieltro_verde", Vector3(0, 0.12, 0))
	for k in 11:
		_q(l, "alfiler_%d" % k, "cuerpo", Vector3(0, 0.02, 0.05), Vector3(-34 - 9 * (k % 4), 40 + 31 * k, 0), "cono", [0.012, 0.001, 0.4, 5], "acero", Vector3(0, 0.5, 0))
		_q(l, "perla_%d" % k, "alfiler_%d" % k, Vector3(0, 0.44, 0), NULO, "esfera", [0.03], ["nacar", "hilo_azul", "laton", "fieltro_rosa"][k % 4])
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.06, -0.4), NULO, "cono", [0.2, 0.05, 0.34, 14], "fieltro_crudo", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0, -0.28), NULO, "esfera", [0.05], "cuero_negro")
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.09, -0.08), NULO, "esfera", [0.035], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.14, 0.13, 0.03), Vector3(0, 0, -20), "cono", [0.06, 0.05, 0.03, 12], "fieltro_rosa", Vector3(0, 0.04, 0), Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.24, -0.22 + 0.46 * k), Vector3(0, 0, 8), 0.12, 0.06, 0.06, "fieltro_crudo")
		_q(l, "dedal_*%d" % k, "pata_*%d" % k, Vector3(0, -0.18, 0), Vector3(0, 0, -8), "cono", [0.085, 0.06, 0.14, 12], "laton")
	_q(l, "hebra", "cuerpo", Vector3(0, -0.04, 0.44), Vector3(34, 0, 0), "cono", [0.012, 0.012, 0.24, 5], "hilo", Vector3(0, -0.12, 0))
	_q(l, "frutilla", "hebra", Vector3(0, -0.28, 0), NULO, "cono", [0.02, 0.09, 0.16, 10], "fieltro_rojo")
	_q(l, "cabito", "frutilla", Vector3(0, 0.08, 0), NULO, "cono", [0.1, 0.03, 0.03, 6], "fieltro_verde")
	_aro(l, "cuerpo", Vector3(0, 0.62, 0), 0.2)


## Carrete de telar que anda parado sobre sus dos tapas y rema con dos ganchos. A una tapa le falta un bocado; ahí se trabó
## el hilo que nadie pudo cortar, y la media tijera que lo intentó le quedó clavada en el lomo.
static func _bobina(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.12, 0.12, 1.1, 12], "boj", NULO, Vector3(0, 0, 90))
	_q(l, "hilado", "eje", NULO, NULO, "cono", [0.36, 0.36, 0.66, 20], "hilo_azul", NULO, Vector3(0, 0, 90))
	for k in 5:
		_q(l, "vuelta_%d" % k, "hilado", Vector3(-0.26 + 0.13 * k, 0, 0), Vector3(0, 0, 4 - 2 * k), "toro", [0.33, 0.41], "hilo_azul" if k % 2 == 0 else "hilo_nieve", NULO, Vector3(0, 0, 90))
	_q(l, "tapa_d", "eje", Vector3(0.42, 0, 0), NULO, "cono", [0.6, 0.6, 0.12, 24], "roble", NULO, Vector3(0, 0, 90))
	_q(l, "tapa_i", "eje", Vector3(-0.42, 0, 0), NULO, "cono", [0.42, 0.42, 0.12, 24], "roble", NULO, Vector3(0, 0, 90))
	for k in 9: # el borde de la tapa rota: a los diez gajos les falta uno, arriba y adelante
		_q(l, "gajo_%d" % k, "tapa_i", NULO, Vector3(-72 - 36 * k, 0, 0), "caja", [0.12, 0.22, 0.38], "roble", Vector3(0, 0.49, 0))
	_q(l, "maza_*", "eje", Vector3(0.52, 0, 0), NULO, "cono", [0.16, 0.1, 0.12, 14], "laton", NULO, Vector3(0, 0, -90))
	_q(l, "boca", "hilado", Vector3(0, -0.08, -0.36), NULO, "caja", [0.4, 0.05, 0.1], "hueco")
	_q(l, "ojo_*", "hilado", Vector3(0.12, 0.12, -0.36), NULO, "esfera", [0.06], "ojo")
	_q(l, "brazo_*", "maza_*", Vector3(0.08, 0, 0), Vector3(48, 0, 12), "cono", [0.03, 0.04, 0.5, 8], "hierro", Vector3(0, -0.25, 0))
	_q(l, "gancho_*", "brazo_*", Vector3(0, -0.5, 0), Vector3(-60, 0, -12), "cono", [0.012, 0.03, 0.3, 8], "hierro", Vector3(0, -0.15, 0))
	_q(l, "media_tijera", "hilado", Vector3(0.1, 0.3, 0.14), Vector3(24, 0, -14), "caja", [0.05, 0.4, 0.015], "acero", Vector3(0, 0.18, 0))
	_q(l, "ojal_tijera", "media_tijera", Vector3(0, 0.42, 0), NULO, "toro", [0.05, 0.08], "oxido", NULO, Vector3(90, 0, 0))
	for k in 4:
		_q(l, "hebra_%d" % k, "tapa_i" if k == 0 else "hebra_%d" % (k - 1), Vector3(0, 0.42, -0.3) if k == 0 else Vector3(0, 0, 0.3), Vector3([6, 24, 26, -34][k], 0, 0), "cono", [0.014, 0.014, 0.32, 5], "sangre", Vector3(0, 0, 0.15), Vector3(90, 0, 0))
	_aro(l, "eje", Vector3(0, 0.75, 0), 0.22)


## Cordero de vapor de lavadero con un corazón tibio adentro. En el lomo le quedó hundida la mano del último que lo abrazó.
static func _cordero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0), NULO, "esfera", [0.26, 0.46], "lana", NULO, NULO, Vector3(1, 1, 1.4))
	_q(l, "calor", "cuerpo", Vector3(0, 0.02, -0.06), NULO, "esfera", [0.12], "brasa")
	for k in 9:
		var a := TAU * k / 9.0
		_q(l, "rulo_%d" % k, "cuerpo", Vector3(sin(a) * 0.2, 0.06 + 0.08 * cos(k * 2.0), cos(a) * 0.32), NULO, "esfera", [0.17 + 0.02 * (k % 3)], "vaho")
	_q(l, "palma", "cuerpo", Vector3(0, 0.27, 0.05), Vector3(0, 14, 0), "caja", [0.12, 0.05, 0.13], "fieltro_rosa")
	for k in 4:
		_q(l, "dedo_%d" % k, "palma", Vector3(-0.045 + 0.03 * k, 0, -0.06), Vector3(0, 12 - 8 * k, 0), "capsula", [0.014, 0.12], "fieltro_rosa", Vector3(0, 0, -0.05), Vector3(90, 0, 0))
	for k in 3:
		_q(l, "vapor_%d" % k, "cuerpo", Vector3(0.05 * (k - 1), 0.28 + 0.13 * k, 0.22 + 0.09 * k), NULO, "esfera", [0.13 - 0.03 * k], "vaho")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.34), Vector3(-20, 0, 0), "esfera", [0.15], "lana")
	_q(l, "bufanda", "cuello", Vector3(0, 0.02, -0.03), Vector3(-30, 0, 0), "toro", [0.1, 0.18], "fieltro_rojo")
	_q(l, "punta_bufanda", "bufanda", Vector3(0.12, 0, 0.04), Vector3(20, 0, 12), "caja", [0.09, 0.28, 0.03], "fieltro_rojo", Vector3(0, -0.13, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.1, -0.1), Vector3(26, 0, 0), "capsula", [0.09, 0.3], "fieltro_negro", Vector3(0, 0, -0.08), Vector3(90, 0, 0))
	_q(l, "flequillo", "cabeza", Vector3(0, 0.08, 0.02), NULO, "esfera", [0.09], "vaho")
	_q(l, "oreja_*", "cabeza", Vector3(0.08, 0.04, 0.02), Vector3(0, 0, -70), "capsula", [0.03, 0.2], "fieltro_negro", Vector3(0, 0.09, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.03, -0.13), NULO, "esfera", [0.026], "ojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.13, -0.14, -0.22 + 0.42 * k), NULO, 0.36, 0.045, 0.03, "fieltro_negro")
		_q(l, "pezuna_*%d" % k, "pata_*%d" % k, Vector3(0, -0.4, 0), NULO, "cono", [0.05, 0.035, 0.12, 8], "cuero_negro")
	_aro(l, "cabeza", Vector3(0, 0.24, 0), 0.1)


## Caja de costura con zancos de regla. Tiene las bandejas a dieta: tres botones contados y una cinta métrica por lengua.
static func _costurero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.06, 0), NULO, "caja", [0.3, 0.08, 0.18], "roble")
	for lado: float in [-1.0, 1.0]:
		var c := "i" if lado < 0.0 else "d"
		_pz(l, "muslo_" + c, "cadera", Vector3(0.12 * lado, -0.02, 0), NULO, "caja", [0.07, 0.52, 0.03], "boj", Vector3(0, -0.25, 0))
		_pz(l, "pierna_" + c, "muslo_" + c, Vector3(0, -0.5, 0), NULO, "caja", [0.06, 0.48, 0.03], "boj", Vector3(0, -0.24, 0))
		_pz(l, "rodilla_" + c, "pierna_" + c, NULO, NULO, "cono", [0.045, 0.045, 0.08, 10], "laton", NULO, Vector3(90, 0, 0))
		_pz(l, "pie_" + c, "pierna_" + c, Vector3(0, -0.48, 0), NULO, "caja", [0.09, 0.06, 0.24], "roble", Vector3(0, -0.02, -0.05))
	_q(l, "torso", "cadera", Vector3(0, 0.06, 0), NULO, "caja", [0.56, 0.3, 0.36], "pino", Vector3(0, 0.15, 0))
	_q(l, "zocalo", "torso", Vector3(0, 0.03, 0), NULO, "caja", [0.6, 0.06, 0.4], "roble")
	_q(l, "forro", "torso", Vector3(0, 0.29, 0), NULO, "caja", [0.5, 0.03, 0.3], "fieltro_rojo")
	for k in 3:
		_q(l, "boton_%d" % k, "forro", Vector3(-0.14 + 0.14 * k, 0.025, -0.04 + 0.06 * (k % 2)), NULO, "cono", [0.045, 0.045, 0.02, 12], ["nacar", "hilo_azul", "laton"][k])
	for k in 2: # las bandejas que se abren en escalera
		_q(l, "bisagra_*%d" % k, "torso", Vector3(0.27, 0.12 + 0.14 * k, 0), Vector3(0, 0, 18), "caja", [0.03, 0.26, 0.06], "laton", Vector3(0, 0.12, 0))
		_q(l, "bandeja_*%d" % k, "bisagra_*%d" % k, Vector3(0, 0.24, 0), Vector3(0, 0, -18), "caja", [0.24, 0.08, 0.32], "pino", Vector3(0.06 + 0.06 * k, 0, 0))
	_q(l, "tapa", "torso", Vector3(0, 0.32, 0.18), Vector3(38, 0, 0), "caja", [0.56, 0.1, 0.36], "pino", Vector3(0, 0.05, -0.18))
	_q(l, "asa", "tapa", Vector3(0, 0.1, -0.18), NULO, "toro", [0.09, 0.12], "laton", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "diente_%d" % k, "tapa", Vector3(-0.2 + 0.1 * k, 0, -0.34), NULO, "cono", [0.004, 0.018, 0.13, 5], "acero", Vector3(0, -0.05, 0))
	_q(l, "ojo_*", "torso", Vector3(0.13, 0.18, -0.18), NULO, "cono", [0.07, 0.07, 0.04, 14], "nacar", NULO, Vector3(90, 0, 0))
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.02), NULO, "esfera", [0.028], "ojo")
	for k in 3:
		_q(l, "cinta_%d" % k, "torso" if k == 0 else "cinta_%d" % (k - 1), Vector3(0, 0.29, -0.18) if k == 0 else Vector3(0, -0.2, 0), Vector3([14, 6, -10][k], 0, 0), "caja", [0.07, 0.21, 0.012], "papel" if k % 2 == 0 else "jabon", Vector3(0, -0.1, 0))
	_q(l, "brazo_*", "torso", Vector3(0.31, 0.1, -0.06), Vector3(12, 0, 16), "cono", [0.02, 0.026, 0.42, 8], "hueso", Vector3(0, -0.21, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(46, 0, -10), "cono", [0.012, 0.02, 0.42, 8], "hueso", Vector3(0, -0.21, 0))
	_q(l, "ganchillo_*", "antebrazo_*", Vector3(0, -0.42, 0), Vector3(120, 0, 0), "cono", [0.004, 0.014, 0.09, 6], "acero", Vector3(0, -0.04, 0))
	_aro(l, "tapa", Vector3(0, 0.3, -0.18), 0.16)


## La devanadora grande del pueblo, con cara de madera y pañuelo. En los brazos lleva los inviernos que faltan, enrollados, y
## abajo le cuelgan las madejas chicas, que duermen con gorro.
static func _devanadora(l: Array) -> void:
	_q(l, "poste", "raiz", Vector3(0, 0.34, 0), NULO, "cono", [0.09, 0.07, 1.4, 12], "roble", Vector3(0, 0.64, 0))
	for k in 3:
		_tramo(l, "pata_%d" % k, "poste", Vector3(0, 0.04, 0), Vector3(58, 120 * k, 0), 0.62, 0.07, 0.05, "roble")
		_q(l, "taco_%d" % k, "pata_%d" % k, Vector3(0, -0.6, 0), NULO, "esfera", [0.08], "laton")
	_q(l, "copa", "poste", Vector3(0, 0.62, 0), NULO, "cono", [0.16, 0.2, 0.12, 14], "boj")
	for k in 6:
		_q(l, "aspa_%d" % k, "copa", NULO, Vector3(18, 60 * k, 0), "caja", [0.06, 0.03, 0.7], "boj", Vector3(0, 0, -0.35))
		_q(l, "clavija_%d" % k, "aspa_%d" % k, Vector3(0, 0, -0.68), Vector3(-18, 0, 0), "cono", [0.03, 0.02, 0.34, 8], "roble", Vector3(0, 0.1, 0))
	for k in 4:
		_q(l, "invierno_%d" % k, "copa", Vector3(0, 0.12 + 0.085 * k, 0), Vector3(2 - k, 40 * k, 0), "toro", [0.42 + 0.02 * (k % 2), 0.62 - 0.01 * k], ["hilo_nieve", "lana_gris", "hilo_azul", "lana"][k])
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_q(l, "madeja_%d" % k, "copa", Vector3(sin(a) * 0.42, -0.06, cos(a) * 0.42), Vector3(0, rad_to_deg(a), 0), "capsula", [0.09, 0.3], ["lana", "fieltro_rosa", "hilo_azul", "lana_parda"][k], Vector3(0, -0.2, 0))
		_q(l, "gorro_%d" % k, "madeja_%d" % k, Vector3(0, -0.04, 0), NULO, "cono", [0.1, 0.02, 0.14, 10], "fieltro_rojo")
	_q(l, "torso", "poste", Vector3(0, 1.2, 0), NULO, "cono", [0.24, 0.16, 0.36, 14], "fieltro_pardo", Vector3(0, 0.12, 0))
	_q(l, "toca", "torso", Vector3(0, 0.26, 0), NULO, "toro", [0.13, 0.25], "lana_gris")
	_q(l, "cabeza", "torso", Vector3(0, 0.44, -0.02), NULO, "esfera", [0.17, 0.42], "boj")
	_q(l, "panuelo", "cabeza", Vector3(0, 0.05, 0.03), NULO, "esfera", [0.2, 0.44], "fieltro_azul")
	_q(l, "cara", "cabeza", Vector3(0, -0.01, -0.12), NULO, "esfera", [0.12, 0.3], "boj")
	_q(l, "nudo", "cabeza", Vector3(0, -0.2, -0.12), NULO, "prisma", [0.16, 0.12, 0.05], "fieltro_azul")
	_q(l, "parpado_*", "cara", Vector3(0.055, 0.03, -0.1), Vector3(0, 0, -10), "caja", [0.06, 0.02, 0.03], "ojo_verde")
	_q(l, "brazo_*", "torso", Vector3(0.18, 0.2, -0.04), Vector3(38, 0, 34), "cono", [0.045, 0.06, 0.5, 10], "fieltro_pardo", Vector3(0, -0.25, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.5, 0), Vector3(50, 0, -60), "cono", [0.035, 0.045, 0.42, 10], "boj", Vector3(0, -0.21, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.45, 0), NULO, "esfera", [0.07, 0.16], "boj")
	_aro(l, "cabeza", Vector3(0, 0.34, 0), 0.17)


## Cencerro de medio metro que caminó hasta perder a la oveja: le quedaron la correa, un mechón del cogote y las patas.
static func _esquila(l: Array) -> void:
	_q(l, "campana", "raiz", Vector3(0, 0.66, 0), NULO, "cono", [0.34, 0.2, 0.84, 4], "bronce", Vector3(0, 0.42, 0), Vector3(0, 45, 0))
	_q(l, "labio", "campana", Vector3(0, 0.02, 0), NULO, "cono", [0.37, 0.35, 0.07, 4], "laton", NULO, Vector3(0, 45, 0))
	_q(l, "faja", "campana", Vector3(0, 0.44, 0), NULO, "cono", [0.29, 0.28, 0.06, 4], "oxido", NULO, Vector3(0, 45, 0))
	_q(l, "remache_*", "faja", Vector3(0.12, 0, -0.2), NULO, "esfera", [0.03], "laton")
	_q(l, "hombro", "campana", Vector3(0, 0.84, 0), NULO, "cono", [0.2, 0.1, 0.1, 4], "bronce", Vector3(0, 0.05, 0), Vector3(0, 45, 0))
	_q(l, "asa", "hombro", Vector3(0, 0.12, 0), NULO, "toro", [0.07, 0.12], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "correa", "asa", Vector3(0, 0.06, 0), Vector3(8, 0, 0), "toro", [0.24, 0.3], "cuero", Vector3(0, 0.22, 0), Vector3(90, 0, 0), Vector3(1, 1.8, 1.1))
	_q(l, "hebilla", "correa", Vector3(0.27, 0.26, 0), Vector3(0, 0, 6), "caja", [0.05, 0.14, 0.13], "laton")
	_q(l, "lengueta", "correa", Vector3(0.29, 0.3, 0), Vector3(0, 0, 22), "caja", [0.03, 0.26, 0.08], "cuero", Vector3(0, 0.12, 0))
	for k in 5:
		_q(l, "mechon_%d" % k, "correa", Vector3(-0.2 + 0.1 * k, 0.5 - 0.05 * absi(k - 2), 0), Vector3(0, 0, 24 - 12 * k), "esfera", [0.09 - 0.01 * (k % 2)], "lana")
	_q(l, "ranura", "campana", Vector3(0, 0.6, -0.2), Vector3(-10, 0, 0), "caja", [0.24, 0.08, 0.08], "hueco")
	_q(l, "ojo_*", "ranura", Vector3(0.06, 0, -0.03), NULO, "esfera", [0.032], "ojo")
	_q(l, "grieta", "campana", Vector3(0.1, 0.16, -0.28), Vector3(-10, 0, 14), "caja", [0.02, 0.24, 0.03], "recuerdo")
	_q(l, "badajo", "campana", Vector3(0, 0.3, 0), NULO, "cono", [0.02, 0.02, 0.42, 6], "cuero", Vector3(0, -0.2, 0))
	_q(l, "bola", "badajo", Vector3(0, -0.44, 0), NULO, "esfera", [0.09, 0.2], "hueso")
	for lado: float in [-1.0, 1.0]:
		var c := "i" if lado < 0.0 else "d"
		_pz(l, "muslo_" + c, "campana", Vector3(0.17 * lado, 0.04, 0.02), NULO, "cono", [0.05, 0.09, 0.34, 10], "lana", Vector3(0, -0.15, 0))
		_pz(l, "pierna_" + c, "muslo_" + c, Vector3(0, -0.32, 0), NULO, "cono", [0.03, 0.04, 0.32, 8], "fieltro_negro", Vector3(0, -0.15, 0))
		_pz(l, "pezuna_" + c, "pierna_" + c, Vector3(0, -0.32, 0), NULO, "cono", [0.06, 0.04, 0.12, 8], "cuero_negro", Vector3(0, 0, -0.02))
	_aro(l, "correa", Vector3(0, 0.72, 0), 0.16)


## Fardo de estopa que se escapó del depósito. Lleva puestos los puños que se fue comiendo, cada uno con un nombre bordado.
static func _estopa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, 0.06), NULO, "esfera", [0.44, 0.8], "estopa", NULO, NULO, Vector3(1, 1, 1.25))
	_q(l, "joroba", "cuerpo", Vector3(0, 0.26, 0.16), NULO, "esfera", [0.34, 0.5], "arpillera")
	for k in 2:
		_q(l, "cincha_%d" % k, "cuerpo", Vector3(0, 0, 0.02 + 0.3 * k), Vector3(8 - 10 * k, 0, 0), "toro", [0.4 - 0.05 * k, 0.45 - 0.04 * k], "cordel", NULO, Vector3(90, 0, 0))
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_q(l, "fleco_%d" % k, "cuerpo", Vector3(sin(a) * 0.38, -0.12, cos(a) * 0.48), Vector3(-26, rad_to_deg(a) + 180.0, 0), "cono", [0.02, 0.09, 0.34, 6], "estopa" if k % 2 == 0 else "hilo", Vector3(0, -0.14, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.08, -0.46), NULO, "esfera", [0.26, 0.44], "estopa")
	_q(l, "boca", "cabeza", Vector3(0, -0.06, -0.2), NULO, "esfera", [0.15, 0.14], "hueco", NULO, NULO, Vector3(1.1, 1, 0.6))
	for k in 6:
		_q(l, "aguja_%d" % k, "boca", Vector3(-0.1 + 0.04 * k, 0.05, -0.07), Vector3(8, 0, 4 * (k - 2)), "cono", [0.002, 0.01, 0.12, 4], "acero", Vector3(0, -0.05, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.11, 0.1, -0.2), NULO, "esfera", [0.04], "ojo_frio")
	_q(l, "brazo_*", "cuerpo", Vector3(0.34, 0.02, -0.26), Vector3(56, 0, 30), "cono", [0.07, 0.11, 0.4, 8], "estopa", Vector3(0, -0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(-34, 0, -24), "cono", [0.05, 0.07, 0.26, 8], "hilo", Vector3(0, -0.12, 0))
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.12, 0), NULO, "cono", [0.11, 0.09, 0.12, 14], "sabana")
	_q(l, "nombre_*", "puno_*", Vector3(0, 0, -0.1), Vector3(0, 0, 4), "caja", [0.1, 0.025, 0.02], "sangre")
	for k in 4: # los puños ya comidos, asomando del lomo
		_q(l, "puno_viejo_%d" % k, "joroba", Vector3(-0.2 + 0.13 * k, 0.2 - 0.05 * absi(k - 1), -0.12 + 0.12 * (k % 2)), Vector3(-20 + 24 * k, 30 * k, 40 - 26 * k), "cono", [0.07, 0.09, 0.15, 12], ["sabana", "fieltro_azul", "fieltro_rosa", "sabana"][k], Vector3(0, 0.05, 0))
		_q(l, "bordado_%d" % k, "puno_viejo_%d" % k, Vector3(0, 0.06, -0.08), NULO, "caja", [0.08, 0.02, 0.02], ["sangre", "ojo", "azul", "ojo_verde"][k])
	_aro(l, "joroba", Vector3(0, 0.44, 0), 0.18)


## Golondrina hecha de un solo cordel: nudos por cuerpo, cintas por alas y dos cabos por cola. Trae el nido puesto en la panza.
static func _golondrina(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, 0), Vector3(8, 0, 0), "capsula", [0.15, 0.6], "pluma", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "nudo_%d" % k, "cuerpo", Vector3(0, 0, -0.18 + 0.18 * k), Vector3(12 - 16 * k, 14 * (k - 1), 0), "toro", [0.12, 0.19], "cordel", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.06, -0.16), NULO, "esfera", [0.13, 0.22], "pluma_clara")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.08, -0.38), Vector3(-8, 0, 0), "esfera", [0.13], "pluma")
	_q(l, "garganta", "cabeza", Vector3(0, -0.05, -0.05), NULO, "esfera", [0.09], "fieltro_rojo")
	_q(l, "pico_arriba", "cabeza", Vector3(0, 0.01, -0.11), NULO, "cono", [0.045, 0.004, 0.18, 6], "cuero_negro", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "pico_abajo", "cabeza", Vector3(0, -0.025, -0.11), Vector3(-10, 0, 0), "cono", [0.035, 0.004, 0.15, 6], "cuero_negro", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "lazada", "pico_arriba", Vector3(0, -0.1, -0.13), NULO, "toro", [0.07, 0.1], "hilo_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.05, -0.05), NULO, "esfera", [0.028], "ojo")
	_q(l, "ala_*", "cuerpo", Vector3(0.12, 0.06, -0.1), Vector3(0, -12, 10), "caja", [0.46, 0.025, 0.26], "pluma", Vector3(0.23, 0, 0.04))
	_q(l, "punta_*", "ala_*", Vector3(0.46, 0, 0), Vector3(0, -26, -8), "caja", [0.46, 0.02, 0.17], "fieltro_azul", Vector3(0.22, 0, 0.03))
	for k in 3:
		_q(l, "cinta_*%d" % k, "ala_*" if k == 0 else "punta_*", Vector3(0.3 - 0.06 * k, -0.005, 0.14), Vector3(0, -14 - 12 * k, 0), "caja", [0.1, 0.015, 0.36 - 0.05 * k], "pluma_clara" if k == 1 else "pluma", Vector3(0, 0, 0.14))
	for k in 3:
		_q(l, "cola_*%d" % k, "cuerpo" if k == 0 else "cola_*%d" % (k - 1), Vector3(0.05, 0, 0.3) if k == 0 else Vector3(0, 0, 0.26), Vector3(4, 14 if k == 0 else 4, 0), "cono", [0.03 - 0.006 * k, 0.036 - 0.006 * k, 0.28, 7], "cordel", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "remate_*", "cola_*2", Vector3(0, 0, 0.28), NULO, "esfera", [0.045], "hilo_rojo")
	_q(l, "nido", "cuerpo", Vector3(0, -0.28, 0.1), Vector3(-8, 0, 0), "cono", [0.1, 0.2, 0.15, 14], "estopa")
	_q(l, "borde_nido", "nido", Vector3(0, 0.07, 0), NULO, "toro", [0.15, 0.23], "cordel")
	for k in 3:
		_q(l, "huevo_%d" % k, "nido", Vector3(sin(k * 2.1) * 0.08, 0.08, cos(k * 2.1) * 0.08), NULO, "esfera", [0.05, 0.13], ["nacar", "recuerdo", "nacar"][k])
	_aro(l, "cabeza", Vector3(0, 0.22, 0), 0.11)


## Huso que se quedó sin lana y siguió con la sombra del tejedor: la tiene enrollada en el palo y lo que falta le sale del pie,
## acostado en el piso con brazos y cabeza.
static func _huso(l: Array) -> void:
	_q(l, "sombra", "raiz", Vector3(0, 0.015, 0.1), NULO, "esfera", [0.24, 0.03], "hilo_sombra", Vector3(0, 0, 0.35), NULO, Vector3(1, 1, 1.7))
	_q(l, "sombra_cabeza", "sombra", Vector3(0, 0, 0.86), NULO, "esfera", [0.17, 0.03], "hilo_sombra")
	_q(l, "sombra_brazo_*", "sombra", Vector3(0.18, 0, 0.6), Vector3(0, 40, 0), "caja", [0.09, 0.02, 0.5], "hilo_sombra", Vector3(0, 0, 0.22))
	_q(l, "sombra_mano_*", "sombra_brazo_*", Vector3(0, 0, 0.48), NULO, "esfera", [0.08, 0.03], "hilo_sombra")
	_q(l, "vara", "raiz", Vector3(0, 0.0, 0), NULO, "cono", [0.012, 0.05, 0.9, 10], "boj", Vector3(0, 0.45, 0))
	_q(l, "volante", "vara", Vector3(0, 0.46, 0), NULO, "cono", [0.3, 0.34, 0.1, 22], "piedra")
	_q(l, "canto", "volante", Vector3(0, 0.01, 0), NULO, "toro", [0.31, 0.37], "laton")
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "muesca_%d" % k, "volante", Vector3(sin(a) * 0.22, 0.05, cos(a) * 0.22), Vector3(0, rad_to_deg(a), 0), "caja", [0.03, 0.02, 0.14], "recuerdo")
	_q(l, "vara_alta", "vara", Vector3(0, 0.88, 0), NULO, "cono", [0.05, 0.025, 0.96, 10], "boj", Vector3(0, 0.46, 0))
	_q(l, "panza", "vara", Vector3(0, 0.78, 0), NULO, "cono", [0.1, 0.27, 0.36, 18], "hilo_sombra")
	_q(l, "panza_alta", "panza", Vector3(0, 0.36, 0), NULO, "cono", [0.27, 0.06, 0.38, 18], "hilo_sombra")
	for k in 6:
		_q(l, "espira_%d" % k, "panza", Vector3(0, -0.08 + 0.1 * k, 0), Vector3(10, 60 * k, 0), "toro", [[0.17, 0.23, 0.25, 0.22, 0.17, 0.11][k], [0.21, 0.27, 0.29, 0.26, 0.21, 0.15][k]], "hilo_azul" if k % 2 == 0 else "hilo_sombra")
	_q(l, "ojo_*", "panza", Vector3(0.1, 0.18, -0.25), Vector3(0, 0, 16), "esfera", [0.05, 0.07], "ojo_frio")
	_q(l, "gancho", "vara_alta", Vector3(0, 0.98, 0), NULO, "toro", [0.05, 0.08], "laton", NULO, Vector3(90, 0, 0))
	for lado: float in [-1.0, 1.0]: # dos brazos de sombra que todavía hilan
		var c := "i" if lado < 0.0 else "d"
		_pz(l, "brazo_" + c, "panza_alta", Vector3(0.18 * lado, -0.06, -0.04), Vector3(20, 0, 48 * lado), "cono", [0.03, 0.05, 0.44, 8], "hilo_sombra", Vector3(0, -0.22, 0))
		_pz(l, "antebrazo_" + c, "brazo_" + c, Vector3(0, -0.44, 0), Vector3(70, 0, -40 * lado), "cono", [0.012, 0.03, 0.44, 8], "hilo_sombra", Vector3(0, -0.22, 0))
	_q(l, "hebra_tensa", "gancho", Vector3(0, 0.02, 0), Vector3(168, 0, 12), "cono", [0.006, 0.008, 0.4, 4], "recuerdo", Vector3(0, -0.2, 0))
	_aro(l, "vara_alta", Vector3(0, 0.76, 0), 0.14)


## Lanzadera partida al medio: las dos mitades siguen cosidas por la trama y caminan sobre cañas del bañado. En la ventana le
## queda media canilla y del tajo le brotan astillas y juncos.
static func _lanzadera(l: Array) -> void:
	_q(l, "proa", "raiz", Vector3(0, 0.5, -0.1), NULO, "caja", [0.34, 0.2, 0.5], "boj", Vector3(0, 0, -0.27))
	_q(l, "punta", "proa", Vector3(0, 0, -0.52), NULO, "cono", [0.17, 0.02, 0.4, 14], "acero", Vector3(0, 0, -0.19), Vector3(-90, 0, 0), Vector3(1, 1, 0.62))
	_q(l, "quijada", "proa", Vector3(0, -0.1, -0.2), Vector3(-4, 0, 0), "caja", [0.24, 0.05, 0.6], "roble", Vector3(0, -0.03, -0.24))
	for k in 4:
		_q(l, "diente_*%d" % k, "quijada", Vector3(0.1, 0.0, -0.18 - 0.1 * k), NULO, "cono", [0.016, 0.002, 0.1, 4], "cana", Vector3(0, 0.03, 0))
	_q(l, "ojo_*", "proa", Vector3(0.175, 0.05, -0.32), NULO, "esfera", [0.04], "ojo_verde")
	_q(l, "ventana", "proa", Vector3(0, 0.1, -0.24), NULO, "caja", [0.18, 0.03, 0.34], "hueco")
	_q(l, "canilla", "ventana", Vector3(0, 0.03, 0), NULO, "cono", [0.06, 0.04, 0.3, 10], "hilo_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "popa", "proa", Vector3(0, 0, 0.18), NULO, "caja", [0.34, 0.2, 0.46], "boj", Vector3(0, 0, 0.23))
	_q(l, "cola", "popa", Vector3(0, 0, 0.46), Vector3(6, 0, 0), "cono", [0.16, 0.03, 0.34, 14], "acero", Vector3(0, 0, 0.16), Vector3(90, 0, 0), Vector3(1, 1, 0.62))
	for k in 5: # la trama que no deja que se separen
		_q(l, "trama_%d" % k, "proa", Vector3(-0.13 + 0.065 * k, 0.05 - 0.05 * (k % 2), 0.08), Vector3(0, 8 * (k - 2), 0), "cono", [0.01, 0.01, 0.26, 4], "sangre", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "astilla_%d" % k, "proa", Vector3(-0.1 + 0.1 * k, 0.04 - 0.05 * (k % 2), 0.0), Vector3(-80 + 8 * k, 0, 0), "prisma", [0.05, 0.13, 0.03], "boj", Vector3(0, -0.02, 0))
		_q(l, "junco_%d" % k, "popa", Vector3(-0.1 + 0.1 * k, 0.09, 0.1 + 0.1 * (k % 2)), Vector3(18 + 10 * k, 0, 14 - 14 * k), "cono", [0.016, 0.006, 0.42 + 0.06 * (k % 2), 5], "cana", Vector3(0, 0.2, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "proa" if k < 2 else "popa", Vector3(0.16, -0.04, -0.4 + 0.34 * k if k < 2 else 0.3), Vector3(0, 24 - 24 * k, 118), 0.36, 0.03, 0.024, "cana")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.36, 0), Vector3(0, 0, -106), 0.62, 0.024, 0.008, "cana")
	_aro(l, "proa", Vector3(0, 0.28, -0.1), 0.14)


## Mujer de agua de la cintura para abajo, con las mangas arremangadas y dedos que no terminan nunca de escurrirse. En una mano la
## paleta de golpear, en la otra la sábana retorcida.
static func _lavandera(l: Array) -> void:
	for k in 4:
		_q(l, "falda_%d" % k, "raiz" if k == 0 else "falda_%d" % (k - 1), Vector3(0, 0.0 if k == 0 else 0.24, 0), NULO, "cono", [0.52 - 0.09 * k, 0.38 - 0.06 * k, 0.28, 18], "agua_honda" if k % 2 == 0 else "agua", Vector3(0, 0.14, 0))
	for k in 5:
		_q(l, "onda_%d" % k, "raiz", Vector3(sin(k * 1.26) * 0.46, 0.03, cos(k * 1.26) * 0.46), NULO, "esfera", [0.14 - 0.015 * (k % 3), 0.1], "espuma")
	_q(l, "torso", "falda_3", Vector3(0, 0.24, 0), NULO, "cono", [0.19, 0.25, 0.46, 14], "fieltro_azul", Vector3(0, 0.2, 0))
	_q(l, "delantal", "torso", Vector3(0, 0.24, -0.19), Vector3(-6, 0, 0), "caja", [0.3, 0.62, 0.03], "sabana", Vector3(0, -0.22, 0))
	_q(l, "faja", "torso", Vector3(0, 0.02, 0), NULO, "toro", [0.18, 0.23], "hilo_rojo")
	_q(l, "cuello", "torso", Vector3(0, 0.42, 0), NULO, "cono", [0.07, 0.06, 0.12, 10], "agua_honda", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.01), NULO, "esfera", [0.13, 0.32], "agua_honda")
	_q(l, "panuelo", "cabeza", Vector3(0, 0.05, 0.03), Vector3(12, 0, 0), "esfera", [0.155, 0.32], "sabana")
	_q(l, "nudo", "panuelo", Vector3(0, -0.06, 0.15), Vector3(30, 0, 0), "prisma", [0.18, 0.2, 0.03], "sabana", Vector3(0, -0.08, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.05, 0.0, -0.12), NULO, "esfera", [0.025], "ojo_frio")
	_q(l, "manga_*", "torso", Vector3(0.26, 0.34, 0), Vector3(14, 0, 22), "cono", [0.1, 0.09, 0.26, 12], "sabana", Vector3(0, -0.12, 0))
	_q(l, "brazo_*", "manga_*", Vector3(0, -0.24, 0), Vector3(30, 0, -14), "cono", [0.04, 0.06, 0.42, 10], "agua_honda", Vector3(0, -0.2, 0))
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.42, 0), NULO, "esfera", [0.06, 0.12], "agua_honda")
	for k in 4:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.045 + 0.03 * k, -0.04, 0), Vector3(8 * (k % 2), 0, -9 + 6 * k), "cono", [0.004, 0.017, 0.4 + 0.05 * (k % 3), 6], "agua", Vector3(0, -0.2, 0))
	_q(l, "paleta", "mano_d", Vector3(0, -0.04, -0.04), Vector3(76, 0, 0), "cono", [0.025, 0.025, 0.36, 8], "roble", Vector3(0, -0.14, 0))
	_q(l, "pala", "paleta", Vector3(0, -0.3, 0), NULO, "caja", [0.22, 0.44, 0.06], "mojada", Vector3(0, -0.22, 0))
	for k in 3:
		_q(l, "trapo_%d" % k, "mano_i" if k == 0 else "trapo_%d" % (k - 1), Vector3(0, -0.05 if k == 0 else -0.19, 0), Vector3(-30 if k == 0 else 6, 40, 0), "prisma", [0.13, 0.22, 0.09], "sabana", Vector3(0, -0.1, 0), Vector3(180 * (k % 2), 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.27, 0), 0.13)


## Leva del árbol del batán que salió a buscar el río: cadera de eje, dos excéntricas por piernas y un pedazo de rueda de agua por
## pecho. Las venas azules son lo que alcanzó a encontrar.
static func _leva(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.78, 0), NULO, "cono", [0.15, 0.15, 1.0, 14], "viga", NULO, Vector3(0, 0, 90))
	for lado: float in [-1.0, 1.0]:
		var c := "i" if lado < 0.0 else "d"
		_pz(l, "zuncho_" + c, "cadera", Vector3(0.5 * lado, 0, 0), NULO, "cono", [0.18, 0.18, 0.08, 16], "hierro", NULO, Vector3(0, 0, 90))
		_pz(l, "muslo_" + c, "cadera", Vector3(0.3 * lado, 0, 0), NULO, "cono", [0.3, 0.3, 0.2, 20], "roble", Vector3(0, -0.06, 0), Vector3(0, 0, 90))
		_pz(l, "pierna_" + c, "muslo_" + c, Vector3(0, -0.24, 0), NULO, "prisma", [0.46, 0.5, 0.2], "roble", Vector3(0, -0.18, 0), Vector3(180, 90, 0))
		_pz(l, "taco_" + c, "pierna_" + c, Vector3(0, -0.42, 0), NULO, "caja", [0.24, 0.24, 0.24], "hierro")
		_pz(l, "vena_" + c, "muslo_" + c, Vector3(0.11 * lado, -0.1, 0), Vector3(18, 0, 0), "caja", [0.02, 0.4, 0.04], "azul")
	_q(l, "torso", "cadera", Vector3(0, 0.2, 0), NULO, "cono", [0.22, 0.26, 0.24, 12], "viga", Vector3(0, 0.06, 0))
	_q(l, "rueda", "torso", Vector3(0, 0.52, 0.04), NULO, "toro", [0.36, 0.46], "mojada", NULO, Vector3(90, 0, 0), Vector3(1, 2.2, 1))
	for k in 8:
		_q(l, "paleta_%d" % k, "rueda", NULO, Vector3(0, 0, 45 * k), "caja", [0.26, 0.05, 0.3], "roble", Vector3(0.5, 0, 0))
	for k in 4:
		_q(l, "rayo_%d" % k, "rueda", NULO, Vector3(0, 0, 45 * k), "caja", [0.8, 0.06, 0.06], "viga")
	_q(l, "cubo", "rueda", NULO, NULO, "cono", [0.17, 0.15, 0.36, 16], "hierro", NULO, Vector3(-90, 0, 0))
	_q(l, "ojo", "cubo", Vector3(0, 0, -0.19), NULO, "esfera", [0.1, 0.2], "azul")
	_q(l, "parpado", "cubo", Vector3(0, 0, -0.18), NULO, "toro", [0.09, 0.15], "laton", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "musgo_%d" % k, "rueda", Vector3(-0.32 + 0.3 * k, 0.36 - 0.1 * absi(k - 1), 0.02), NULO, "esfera", [0.12, 0.12], "musgo")
	_q(l, "brazo_*", "torso", Vector3(0.28, 0.1, 0), Vector3(16, 0, 24), "caja", [0.13, 0.46, 0.15], "viga", Vector3(0, -0.2, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(30, 0, -20), "caja", [0.15, 0.36, 0.17], "roble", Vector3(0, -0.17, 0))
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.38, 0), NULO, "caja", [0.2, 0.12, 0.22], "hierro")
	_aro(l, "rueda", Vector3(0, 0.66, 0), 0.2)


## Mantón negro parado solo, con el hueco de la señora adentro. Las flores rojas del bordado son lo único que mira; en la espalda
## lleva la almohada de tantas siestas y en el broche, el retrato de él.
static func _manton(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.44, 0.34, 0.6, 20], "luto", Vector3(0, 0.02, 0))
	_q(l, "torso", "cuerpo", Vector3(0, 0.3, 0), NULO, "cono", [0.36, 0.27, 0.62, 18], "luto", Vector3(0, 0.28, 0))
	_q(l, "hueco", "torso", Vector3(0, 0.3, -0.16), Vector3(-6, 0, 0), "caja", [0.13, 0.7, 0.24], "hueco", Vector3(0, -0.08, 0))
	_q(l, "capucha", "torso", Vector3(0, 0.62, 0.02), NULO, "esfera", [0.25, 0.56], "luto", Vector3(0, 0.08, 0))
	_q(l, "sin_cara", "capucha", Vector3(0, 0.05, -0.13), NULO, "esfera", [0.16, 0.38], "hueco")
	_q(l, "ojo_*", "sin_cara", Vector3(0.055, 0.02, -0.14), NULO, "esfera", [0.026], "ojo_frio")
	_q(l, "puntilla", "capucha", Vector3(0, 0.08, -0.1), Vector3(-6, 0, 0), "toro", [0.18, 0.26], "encaje", NULO, Vector3(90, 0, 0), Vector3(0.9, 1, 1.3))
	_q(l, "ala_*", "torso", Vector3(0.24, 0.5, 0), Vector3(10, 0, -52), "caja", [0.5, 0.5, 0.05], "luto", Vector3(0.22, -0.18, 0))
	_q(l, "punta_*", "ala_*", Vector3(0.46, -0.06, 0), Vector3(20, 20, 10), "prisma", [0.42, 0.4, 0.04], "luto", Vector3(0.14, -0.14, 0), Vector3(0, 0, 180))
	for k in 3:
		_q(l, "flor_*%d" % k, "ala_*", Vector3(0.12 + 0.14 * k, -0.12 - 0.1 * (k % 2), -0.03), Vector3(0, 0, 30 * k), "esfera", [0.055, 0.03], "sangre", NULO, Vector3(90, 0, 0))
		_q(l, "fleco_*%d" % k, "punta_*", Vector3(0.0 + 0.12 * k, -0.24, 0), Vector3(0, 0, 40), "cono", [0.006, 0.016, 0.3, 5], "hilo_sombra", Vector3(0, -0.14, 0))
	for k in 10:
		var a := TAU * k / 10.0
		_q(l, "borla_%d" % k, "cuerpo", Vector3(sin(a) * 0.42, -0.26, cos(a) * 0.42), Vector3(0, rad_to_deg(a), 0), "cono", [0.045, 0.03, 0.36, 6], "hilo_sombra" if k % 2 == 0 else "luto", Vector3(0, -0.16, 0))
	_q(l, "broche", "torso", Vector3(0, 0.46, -0.27), Vector3(-8, 0, 0), "cono", [0.08, 0.08, 0.03, 16], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "retrato", "broche", Vector3(0, 0, -0.02), NULO, "esfera", [0.055, 0.02], "recuerdo", NULO, Vector3(90, 0, 0))
	_q(l, "almohada", "torso", Vector3(0, 0.24, 0.3), Vector3(8, 0, 6), "caja", [0.46, 0.34, 0.16], "sabana")
	_aro(l, "capucha", Vector3(0, 0.46, 0), 0.17)


## Martinete que camina: un portal de vigas en cuatro patas y, colgado del medio, un mazo gordo de fieltro. En la cara del mazo
## quedaron aplastados los relojes de las horas felices.
static func _mazo(l: Array) -> void:
	_q(l, "portal", "raiz", Vector3(0, 1.34, 0.12), NULO, "caja", [1.1, 0.18, 0.22], "viga")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "portal", Vector3(0.46, -0.04, -0.06 + 0.14 * k), Vector3(26 - 52 * k, 0, 8), 0.74, 0.09, 0.08, "viga")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.72, 0), Vector3(-20 + 40 * k, 0, -8), 0.6, 0.08, 0.07, "roble")
		_q(l, "zapata_*%d" % k, "cana_*%d" % k, Vector3(0, -0.6, 0), Vector3(-6 + 12 * k, 0, 0), "caja", [0.2, 0.1, 0.26], "hierro")
	_q(l, "herraje_*", "portal", Vector3(0.36, 0, 0), NULO, "caja", [0.08, 0.22, 0.26], "hierro")
	_q(l, "perno", "portal", Vector3(0, 0.0, -0.12), NULO, "cono", [0.1, 0.1, 0.34, 14], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "brazo", "perno", Vector3(0, 0, -0.1), Vector3(38, 0, 0), "caja", [0.12, 0.8, 0.12], "boj", Vector3(0, -0.36, 0))
	_q(l, "cola", "perno", Vector3(0, 0.04, 0.1), Vector3(28, 0, 0), "caja", [0.1, 0.1, 0.62], "boj", Vector3(0, 0, 0.3))
	_q(l, "contrapeso", "cola", Vector3(0, -0.06, 0.6), NULO, "caja", [0.24, 0.2, 0.18], "piedra")
	_q(l, "maza", "brazo", Vector3(0, -0.72, 0), Vector3(-38, 0, 0), "cono", [0.3, 0.3, 0.78, 20], "fieltro_rosa", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "costura_%d" % k, "maza", Vector3(0, 0, -0.24 + 0.24 * k), NULO, "toro", [0.29, 0.325], "hilo_rojo" if k == 1 else "cordel", NULO, Vector3(90, 0, 0))
	_q(l, "cara", "maza", Vector3(0, 0, -0.4), NULO, "cono", [0.29, 0.26, 0.06, 20], "fieltro_crudo", NULO, Vector3(-90, 0, 0))
	for k in 3: # las horas aplastadas
		var a := TAU * k / 3.0
		_q(l, "reloj_%d" % k, "cara", Vector3(sin(a) * 0.15, cos(a) * 0.15 - 0.02, -0.03), Vector3(0, 0, 40 * k), "cono", [0.08, 0.08, 0.025, 14], "nacar" if k != 1 else "laton", NULO, Vector3(90, 0, 0))
		_q(l, "manecilla_%d" % k, "reloj_%d" % k, Vector3(0, 0, -0.02), Vector3(0, 0, 50 - 70 * k), "caja", [0.012, 0.09, 0.01], "hueco", Vector3(0, 0.03, 0))
	_q(l, "ojo_*", "maza", Vector3(0.15, 0.24, -0.26), NULO, "esfera", [0.055], "ojo")
	_q(l, "parche", "maza", Vector3(0.2, 0.2, 0.16), Vector3(0, 0, -45), "caja", [0.2, 0.05, 0.2], "fieltro_azul")
	_aro(l, "portal", Vector3(0, 0.3, 0), 0.22)


## Ovillo a medio deshacer con una luz mala adentro. Rueda sobre dos agujas de tejer y deja el cabo tirado por donde pasó.
static func _ovillo(l: Array) -> void:
	_q(l, "andar", "raiz", Vector3(0, 0.5, 0))
	_q(l, "bola", "andar", NULO, NULO, "esfera", [0.36], "lana_parda")
	_q(l, "brasa", "bola", Vector3(0, 0.05, -0.16), NULO, "esfera", [0.23], "brasa")
	for k in 9:
		_q(l, "vuelta_%d" % k, "bola", NULO, Vector3(23 * k, 41 * k, 67 * k), "toro", [0.35, 0.4 + 0.012 * (k % 3)], ["hilo_rojo", "hilo", "hilo_rojo", "estopa"][k % 4])
	_q(l, "ojo_*", "bola", Vector3(0.12, 0.1, -0.36), NULO, "esfera", [0.05, 0.13], "ojo")
	_q(l, "boca", "bola", Vector3(0, -0.07, -0.385), Vector3(0, 0, 4), "caja", [0.2, 0.03, 0.04], "brasa")
	for lado: float in [-1.0, 1.0]:
		var c := "i" if lado < 0.0 else "d"
		_pz(l, "aguja_" + c, "andar", Vector3(0.24 * lado, 0.14, 0.04), Vector3(0, 0, 24 * lado), "cono", [0.008, 0.02, 0.78, 6], "hueso", Vector3(0, -0.28, 0))
		_pz(l, "tope_" + c, "aguja_" + c, Vector3(0, 0.12, 0), NULO, "esfera", [0.045], "laton")
	_q(l, "llama_0", "andar", Vector3(0, 0.36, 0.02), NULO, "cono", [0.12, 0.04, 0.22, 9], "brasa", Vector3(0, 0.1, 0))
	_q(l, "llama_1", "llama_0", Vector3(0, 0.2, 0), NULO, "cono", [0.07, 0.01, 0.22, 8], "ojo", Vector3(0, 0.1, 0))
	_q(l, "llama_2", "llama_1", Vector3(0.02, 0.2, 0), NULO, "esfera", [0.03], "ojo")
	for k in 6:
		_q(l, "cabo_%d" % k, "andar" if k == 0 else "cabo_%d" % (k - 1), Vector3(0.05, -0.28, 0.24) if k == 0 else Vector3(0, 0, 0.19), Vector3([-26, 14, 8, 2, 0, 0][k], 24 * sin(k * 1.8), 0), "cono", [0.018, 0.018, 0.21, 5], "hilo_rojo", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_aro(l, "andar", Vector3(0, 0.62, 0), 0.18)


## Rata tallada en un pan de jabón, gastada de tanto frotar: en el lomo todavía se lee medio sello. La cola es la soga de colgarla.
static func _rata(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, 0), Vector3(-4, 0, 0), "caja", [0.38, 0.32, 0.66], "jabon", Vector3(0, 0, 0.04))
	_q(l, "lomo", "cuerpo", Vector3(0, 0.12, 0.08), NULO, "esfera", [0.2, 0.26], "jabon_gastado", NULO, NULO, Vector3(1, 1, 1.7))
	_q(l, "anca_*", "cuerpo", Vector3(0.15, -0.02, 0.22), NULO, "esfera", [0.16, 0.34], "jabon_gastado")
	_q(l, "sello", "lomo", Vector3(0, 0.12, -0.02), Vector3(0, 10, 0), "caja", [0.2, 0.03, 0.13], "jabon")
	for k in 3:
		_q(l, "letra_%d" % k, "sello", Vector3(-0.06 + 0.055 * k, 0.015, 0), Vector3(0, 20 * k, 0), "caja", [0.012, 0.02, 0.08], "fieltro_pardo")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.06, -0.3), Vector3(6, 0, 0), "cono", [0.17, 0.05, 0.36, 12], "jabon", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "nariz", "cabeza", Vector3(0, 0, -0.33), NULO, "esfera", [0.04], "fieltro_rosa")
	_q(l, "paletas", "cabeza", Vector3(0, -0.05, -0.27), Vector3(10, 0, 0), "caja", [0.06, 0.1, 0.02], "nacar", Vector3(0, -0.04, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.13, 0.02), Vector3(0, -20, -18), "cono", [0.1, 0.09, 0.025, 14], "jabon_gastado", Vector3(0, 0.06, 0), Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.07, -0.12), NULO, "esfera", [0.032], "azul")
	for k in 2:
		_q(l, "bigote_*%d" % k, "cabeza", Vector3(0.05, -0.01, -0.28), Vector3(0, 10 - 24 * k, 84 + 14 * k), "cono", [0.002, 0.005, 0.22, 4], "acero", Vector3(0, -0.11, 0))
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.14, -0.12, -0.2 + 0.46 * k), Vector3(8 - 14 * k, 0, 12), 0.18, 0.05, 0.035, "jabon")
		_q(l, "mano_*%d" % k, "pata_*%d" % k, Vector3(0, -0.18, 0), Vector3(-8 + 14 * k, 0, -12), "caja", [0.08, 0.035, 0.13], "jabon_gastado", Vector3(0, 0, -0.03))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.04, 0.38) if k == 0 else Vector3(0, 0, 0.18), Vector3([-14, 10, 12, -4][k], 0, 0), "cono", [0.03, 0.03, 0.2, 6], "cordel", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_q(l, "lazo", "cola_3", Vector3(0, 0, 0.26), NULO, "toro", [0.06, 0.1], "cordel")
	for k in 6:
		_q(l, "pompa_%d" % k, "cuerpo", Vector3(sin(k * 2.3) * 0.17, 0.2 + 0.05 * (k % 3), 0.3 - 0.09 * k), NULO, "esfera", [0.05 + 0.02 * (k % 3)], "espuma")
	_aro(l, "cabeza", Vector3(0, 0.3, 0), 0.12)


## Sabañón: puro pie hinchado y dedos morados. Se abriga hasta la nariz, tiene nieve vieja en los hombros y un brasero apagado
## colgando de la cintura, que no piensa prender.
static func _sabanon(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.72, 0.04), NULO, "esfera", [0.38, 0.5], "fieltro_pardo")
	_q(l, "muslo_*", "cadera", Vector3(0.22, -0.06, 0), NULO, "cono", [0.17, 0.2, 0.32, 12], "fieltro_gris", Vector3(0, -0.13, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.28, 0), NULO, "cono", [0.2, 0.16, 0.26, 12], "sabana", Vector3(0, -0.11, 0))
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.28, -0.08), NULO, "esfera", [0.23, 0.24], "helada", Vector3(0, 0.02, -0.02), NULO, Vector3(1, 1, 1.35))
	for k in 4:
		_q(l, "dedo_*%d" % k, "pie_*", Vector3(-0.15 + 0.1 * k, -0.01, -0.3 + 0.03 * k), NULO, "esfera", [0.085 - 0.012 * k, 0.16], "morada")
	_q(l, "torso", "cadera", Vector3(0, 0.18, 0), Vector3(-12, 0, 0), "esfera", [0.48, 0.9], "fieltro_pardo", Vector3(0, 0.28, 0.02))
	for k in 3:
		_q(l, "venda_%d" % k, "torso", Vector3(0, 0.08 + 0.2 * k, 0.02), Vector3(6 - 8 * k, 0, 10 - 9 * k), "toro", [0.4 - 0.02 * k, 0.49 - 0.02 * absi(k - 1)], ["sabana", "fieltro_gris", "sabana"][k])
	_q(l, "nieve_*", "torso", Vector3(0.32, 0.6, 0.04), Vector3(0, 0, -24), "esfera", [0.19, 0.12], "nieve")
	_q(l, "bufanda", "torso", Vector3(0, 0.66, -0.12), Vector3(-10, 0, 0), "toro", [0.15, 0.31], "lana_gris")
	_q(l, "cabeza", "torso", Vector3(0, 0.78, -0.18), Vector3(12, 0, 0), "esfera", [0.18, 0.34], "helada")
	_q(l, "gorro", "cabeza", Vector3(0, 0.08, 0.02), Vector3(-10, 0, 0), "cono", [0.2, 0.09, 0.26, 14], "fieltro_azul", Vector3(0, 0.1, 0))
	_q(l, "pompon", "gorro", Vector3(0, 0.26, 0), NULO, "esfera", [0.08], "nieve")
	_q(l, "nariz", "cabeza", Vector3(0, -0.02, -0.18), NULO, "esfera", [0.055], "morada")
	_q(l, "ojo_*", "cabeza", Vector3(0.07, 0.04, -0.16), NULO, "esfera", [0.026], "ojo_frio")
	_q(l, "brazo_*", "torso", Vector3(0.46, 0.48, -0.04), Vector3(16, 0, 14), "cono", [0.13, 0.17, 0.4, 12], "fieltro_pardo", Vector3(0, -0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(34, 0, -8), "cono", [0.16, 0.12, 0.34, 12], "sabana", Vector3(0, -0.16, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.38, 0), NULO, "esfera", [0.18, 0.28], "helada")
	for k in 3:
		_q(l, "falange_*%d" % k, "mano_*", Vector3(-0.1 + 0.1 * k, -0.1, -0.05), Vector3(20, 0, -10 + 10 * k), "capsula", [0.055, 0.2], "morada", Vector3(0, -0.08, 0))
	_q(l, "brasero", "cadera", Vector3(0.0, -0.02, 0.4), NULO, "cono", [0.1, 0.18, 0.14, 12], "hierro")
	_aro(l, "gorro", Vector3(0, 0.38, 0), 0.15)


## Sapo que se durmió sobre la muñequita de azulete y amaneció teñido. La sigue llevando atada al lomo; hasta las moscas que lo
## rondan le salieron azules.
static func _sapo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.38, 0.06), Vector3(16, 0, 0), "esfera", [0.46, 0.68], "sapo", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "papada", "cuerpo", Vector3(0, -0.1, -0.22), NULO, "esfera", [0.32, 0.4], "panza")
	for k in 5:
		_q(l, "mancha_%d" % k, "cuerpo", Vector3(sin(k * 2.2) * 0.26, 0.22, 0.1 + cos(k * 2.2) * 0.26), NULO, "esfera", [0.13 - 0.015 * (k % 3), 0.16], "sapo_azul")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.12, -0.38), Vector3(-14, 0, 0), "esfera", [0.32, 0.34], "sapo", Vector3(0, 0.02, -0.04), NULO, Vector3(1.15, 1, 1))
	_q(l, "quijada", "cabeza", Vector3(0, -0.06, 0.02), NULO, "esfera", [0.31, 0.16], "panza", Vector3(0, -0.02, -0.08), NULO, Vector3(1.15, 1, 1))
	_q(l, "lengua", "cabeza", Vector3(0, -0.05, -0.14), Vector3(4, 0, 0), "capsula", [0.07, 0.36], "lengua", Vector3(0, 0, -0.06), Vector3(90, 0, 0), Vector3(1, 1, 0.5))
	_q(l, "parpado_*", "cabeza", Vector3(0.2, 0.17, -0.06), NULO, "esfera", [0.1], "sapo_azul")
	_q(l, "ojo_*", "parpado_*", Vector3(0.03, 0.02, -0.06), NULO, "esfera", [0.065], "ojo")
	_q(l, "muneca", "cuerpo", Vector3(0, 0.32, 0.2), Vector3(14, 0, 0), "esfera", [0.2, 0.34], "sabana", Vector3(0, 0.12, 0))
	_q(l, "azul", "muneca", Vector3(0, 0.05, 0), NULO, "esfera", [0.215, 0.22], "azulete")
	_q(l, "atado", "muneca", Vector3(0, 0.29, 0), NULO, "toro", [0.05, 0.09], "cordel")
	_q(l, "orejas_trapo", "muneca", Vector3(0, 0.36, 0), NULO, "cono", [0.04, 0.12, 0.13, 7], "sabana")
	_q(l, "cincha", "cuerpo", Vector3(0, 0, 0.18), Vector3(-10, 0, 0), "toro", [0.42, 0.46], "cordel", NULO, Vector3(90, 0, 0), Vector3(1, 1, 0.77))
	_q(l, "brazo_*", "cuerpo", Vector3(0.32, -0.08, -0.24), Vector3(-6, 0, 24), "cono", [0.07, 0.1, 0.3, 10], "sapo", Vector3(0, -0.13, 0))
	_q(l, "palma_*", "brazo_*", Vector3(0, -0.27, 0), Vector3(-10, 14, -24), "esfera", [0.13, 0.07], "sapo_azul", Vector3(0, 0, -0.06))
	_q(l, "muslo_*", "cuerpo", Vector3(0.36, -0.1, 0.26), Vector3(-16, 0, 10), "esfera", [0.2, 0.36], "sapo", NULO, NULO, Vector3(0.8, 1, 1.4))
	_q(l, "pierna_*", "muslo_*", Vector3(0.05, -0.14, 0.12), Vector3(0, -12, -10), "capsula", [0.07, 0.44], "sapo", Vector3(0, 0, -0.1), Vector3(90, 0, 0))
	_q(l, "aleta_*", "pierna_*", Vector3(0.02, -0.05, -0.28), NULO, "prisma", [0.26, 0.24, 0.04], "sapo_azul", Vector3(0, 0, 0.0), Vector3(90, 0, 0))
	_q(l, "ronda", "cuerpo", Vector3(0, 0.62, 0.04), Vector3(-16, 0, 0))
	for k in 4:
		var a := TAU * k / 4.0
		_q(l, "mosca_%d" % k, "ronda", Vector3(sin(a) * 0.42, 0.06 * (k % 2), cos(a) * 0.42), Vector3(0, rad_to_deg(a), 0), "esfera", [0.035, 0.05], "azul")
		_q(l, "alita_%d" % k, "mosca_%d" % k, Vector3(0, 0.03, 0), NULO, "caja", [0.13, 0.006, 0.05], "espuma")
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.18)


## Sombrero de ala ancha que camina en puntas de alfiler. Abajo del ala no hay cabeza: hay ojos, y las ideas que se fue tragando
## asoman prendidas de la cinta.
static func _sombrero(l: Array) -> void:
	_q(l, "copa", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.36, 0.3, 0.46, 20], "fieltro_gris", Vector3(0, 0.24, 0))
	_q(l, "corona_copa", "copa", Vector3(0, 0.46, 0), NULO, "esfera", [0.3, 0.2], "fieltro_gris")
	_q(l, "hendidura", "copa", Vector3(0, 0.54, 0), NULO, "caja", [0.1, 0.05, 0.4], "fieltro_negro")
	_q(l, "cinta", "copa", Vector3(0, 0.08, 0), NULO, "cono", [0.375, 0.365, 0.12, 20], "fieltro_rojo")
	_q(l, "mono", "cinta", Vector3(0.36, 0, -0.04), Vector3(0, 0, 0), "prisma", [0.06, 0.2, 0.22], "fieltro_rojo", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "ala_%d" % k, "copa", Vector3(0, 0.02, 0), Vector3(-7 + 5 * (k % 2), 45 * k, 0), "caja", [0.44, 0.045, 0.4], "fieltro_gris", Vector3(0, 0, -0.5))
	_q(l, "ala", "copa", NULO, NULO, "cono", [0.56, 0.5, 0.05, 24], "fieltro_gris")
	_q(l, "hondo", "copa", Vector3(0, -0.03, 0), NULO, "cono", [0.28, 0.34, 0.07, 18], "hueco")
	for k in 5:
		var a := TAU * k / 5.0
		_q(l, "ojo_%d" % k, "hondo", Vector3(-sin(a) * 0.23, -0.05, -cos(a) * 0.23), NULO, "esfera", [0.045 if k > 0 else 0.07], "ojo_frio")
	_q(l, "pluma", "cinta", Vector3(-0.34, 0.02, 0.04), Vector3(24, 0, 16), "prisma", [0.12, 0.56, 0.02], "pluma", Vector3(0, 0.24, 0))
	_q(l, "canon", "pluma", NULO, NULO, "cono", [0.01, 0.006, 0.5, 5], "hueso", Vector3(0, 0.22, 0))
	for k in 3: # las ideas ajenas, en papelitos
		_q(l, "idea_%d" % k, "cinta", Vector3(-0.16 + 0.16 * k, 0.04, -0.35 + 0.03 * absi(k - 1)), Vector3(-12, 14 - 14 * k, 16 * (k - 1)), "caja", [0.09, 0.15, 0.01], "papel", Vector3(0, 0.05, 0))
		_q(l, "renglon_%d" % k, "idea_%d" % k, Vector3(0, 0.06, -0.008), NULO, "caja", [0.06, 0.016, 0.008], "recuerdo")
	for k in 2:
		_q(l, "pata_*%d" % k, "copa", Vector3(0.2, -0.02, -0.16 + 0.34 * k), Vector3(14 - 28 * k, 0, 16), "cono", [0.002, 0.014, 0.66, 6], "acero", Vector3(0, -0.31, 0))
		_q(l, "perla_*%d" % k, "pata_*%d" % k, Vector3(0, -0.12, 0), NULO, "esfera", [0.04], "nacar" if k == 0 else "laton")
	_aro(l, "copa", Vector3(0, 0.74, 0), 0.2)


## Tijereta que cría vellón. La pinza de la cola es una tijera de esquilar entera, con el muelle y las dos hojas, y siempre la
## lleva arqueada por encima del lomo.
static func _tijereta(l: Array) -> void:
	_q(l, "torax", "raiz", Vector3(0, 0.34, 0), NULO, "capsula", [0.17, 0.5], "quitina", NULO, Vector3(90, 0, 0), Vector3(1.1, 1, 0.8))
	_q(l, "elitro_*", "torax", Vector3(0.08, 0.1, 0.02), Vector3(0, 6, -14), "esfera", [0.13, 0.12], "quitina", NULO, NULO, Vector3(0.9, 1, 1.7))
	_q(l, "cabeza", "torax", Vector3(0, 0.03, -0.27), Vector3(-8, 0, 0), "esfera", [0.15, 0.22], "quitina", Vector3(0, 0, -0.08))
	_q(l, "mandibula_*", "cabeza", Vector3(0.05, -0.04, -0.19), Vector3(0, 14, 0), "cono", [0.03, 0.003, 0.15, 6], "cuero_negro", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.11, 0.05, -0.13), NULO, "esfera", [0.035], "ojo_verde")
	_q(l, "antena_*", "cabeza", Vector3(0.05, 0.07, -0.17), Vector3(-52, -22, 0), "cono", [0.012, 0.008, 0.3, 5], "quitina", Vector3(0, 0.14, 0))
	_q(l, "borla_*", "antena_*", Vector3(0, 0.3, 0), NULO, "esfera", [0.035], "lana")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "torax", Vector3(0.14, -0.02, -0.16 + 0.17 * k), Vector3(0, 30 - 30 * k, 112), 0.24, 0.035, 0.025, "quitina")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.24, 0), Vector3(0, 0, -98), 0.42, 0.025, 0.008, "quitina")
	for k in 4: # el abdomen lanudo, que sube y se curva para adelante
		_q(l, "abdomen_%d" % k, "torax" if k == 0 else "abdomen_%d" % (k - 1), Vector3(0, 0.03, 0.24) if k == 0 else Vector3(0, 0, 0.2), Vector3(-26 if k == 0 else -34, 0, 0), "esfera", [0.2 - 0.02 * k, 0.32 - 0.03 * k], "lana", Vector3(0, 0, 0.1))
		_q(l, "rulo_*%d" % k, "abdomen_%d" % k, Vector3(0.1, 0.09, 0.1), NULO, "esfera", [0.1 - 0.012 * k], "lana" if k % 2 == 0 else "lana_gris")
	_q(l, "muelle", "abdomen_3", Vector3(0, 0, 0.24), Vector3(-20, 0, 0), "toro", [0.08, 0.12], "hierro", Vector3(0, 0, 0.06), NULO, Vector3(1.1, 1.4, 1))
	_q(l, "hoja_*", "muelle", Vector3(0.09, 0, 0.12), Vector3(0, 10, 0), "caja", [0.035, 0.07, 0.24], "oxido", Vector3(0, 0, 0.1))
	_q(l, "filo_*", "hoja_*", Vector3(0, 0, 0.2), Vector3(0, -14, 0), "prisma", [0.09, 0.42, 0.025], "acero", Vector3(0, 0, 0.2), Vector3(90, 0, 0))
	_aro(l, "torax", Vector3(0, 0.34, -0.1), 0.15)


# --- Cómo respiran, caminan y corren ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"alfiletero_erizo": # pasitos de dedal; los alfileres tiemblan y la frutilla se arrastra
			var puas := func(a: float) -> Array: return [["alfiler_0", Vector3(a, 0, 0), 0, 2], ["alfiler_3", Vector3(a, 0, 0), 0.3, 2], ["alfiler_6", Vector3(a, 0, 0), 0.6, 2], ["alfiler_9", Vector3(a, 0, 0), 0.8, 2]]
			return {"idle": [3.0, [["cuerpo", "e", 0.04, 0, 1], ["cabeza", Vector3(7, 12, 0), 0.2, 1], ["hocico", "e", 0.25, 0, 3], ["hebra", Vector3(4, 0, 6), 0, 1]] + puas.call(3.0)],
				"walk": [0.9, _pasos(2, Vector3(28, 0, 0)) + [["cuerpo", Vector3(0, 5, 5), 0.25, 1], ["cabeza", Vector3(5, 0, 0), 0, 2], ["hebra", Vector3(8, 0, 20), 0.4, 1]] + puas.call(5.0)],
				"run": [0.45, _pasos(2, Vector3(42, 0, 0)) + [["cuerpo", Vector3(6, 0, 7), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0, 1], ["cabeza", Vector3(-8, 0, 0), 0, 2], ["hebra", Vector3(20, 0, 34), 0.4, 1]] + puas.call(9.0)]}
		&"bobina_mellada": # rema con los ganchos y las tapas acompañan medio giro
			return {"idle": [3.4, [["eje", Vector3(7, 0, 0), 0, 1], ["brazo_i", Vector3(-7, 0, 3), 0.1, 1], ["brazo_d", Vector3(-7, 0, -3), 0.1, 1], ["hebra_1", Vector3(6, 10, 0), 0.2, 1], ["hebra_2", Vector3(6, 14, 0), 0.4, 1], ["media_tijera", Vector3(0, 0, 4), 0, 2]]],
				"walk": [1.4, [["eje", Vector3(26, 0, 0), 0, 1], ["raiz", Vector3(0, 6, 0), 0.25, 1], ["brazo_i", Vector3(28, 0, 0), 0.35, 1], ["brazo_d", Vector3(28, 0, 0), 0.65, 1], ["gancho_i", Vector3(-28, 0, 0), 0.4, 1], ["gancho_d", Vector3(-28, 0, 0), 0.7, 1], ["raiz", "p", Vector3(0, 0.05, 0), 0, 1]] + _onda("hebra_%d", 4, Vector3(0, 16, 0), 0.15)],
				"run": [0.8, [["eje", Vector3(48, 0, 0), 0, 1], ["raiz", Vector3(0, 9, 3), 0.25, 1], ["brazo_i", Vector3(50, 0, 0), 0.4, 1], ["brazo_d", Vector3(50, 0, 0), 0.6, 1], ["gancho_i", Vector3(-46, 0, 0), 0.45, 1], ["gancho_d", Vector3(-46, 0, 0), 0.65, 1], ["raiz", "p", Vector3(0, 0.08, 0), 0, 1]] + _onda("hebra_%d", 4, Vector3(0, 26, 0), 0.15)]}
		&"cordero_vaho": # da saltitos y a cada uno se le desarma un poco el vapor
			var humo := func(a: float) -> Array: return [["rulo_0", "e", a, 0, 1], ["rulo_3", "e", a, 0.3, 1], ["rulo_6", "e", a, 0.6, 1], ["vapor_0", "p", Vector3(0.03, a * 0.4, 0), 0, 1], ["vapor_1", "p", Vector3(-0.04, a * 0.6, 0), 0.2, 1], ["vapor_2", "e", a * 2.0, 0.4, 1]]
			return {"idle": [3.6, [["calor", "e", 0.3, 0, 2], ["cuello", Vector3(6, 0, 0), 0, 1], ["cabeza", Vector3(6, 10, 0), 0.2, 1], ["oreja_i", Vector3(0, 0, 14), 0, 2], ["oreja_d", Vector3(0, 0, -14), 0.1, 2]] + humo.call(0.12)],
				"walk": [1.1, _pasos(2, Vector3(24, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0, 1], ["cuello", Vector3(8, 0, 0), 0.1, 2], ["punta_bufanda", Vector3(24, 0, 0), 0.3, 1]] + humo.call(0.18)],
				"run": [0.55, [["pata_i0", Vector3(44, 0, 0), 0, 1], ["pata_d0", Vector3(44, 0, 0), 0.06, 1], ["pata_i1", Vector3(44, 0, 0), 0.5, 1], ["pata_d1", Vector3(44, 0, 0), 0.56, 1], ["cuerpo", Vector3(10, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0, 1], ["cuello", Vector3(-14, 0, 0), 0.2, 1], ["punta_bufanda", Vector3(50, 0, 0), 0.3, 1]] + humo.call(0.3)]}
		&"costurero_flaco": # zancos largos: la caja se bambolea y las bandejas suenan
			var cajones := func(a: float) -> Array: return [["bisagra_i0", Vector3(0, 0, a), 0, 1], ["bisagra_d0", Vector3(0, 0, -a), 0, 1], ["bisagra_i1", Vector3(0, 0, -a), 0.2, 1], ["bisagra_d1", Vector3(0, 0, a), 0.2, 1]]
			return {"idle": [3.8, [["tapa", Vector3(8, 0, 0), 0, 1], ["torso", Vector3(2, 0, 2), 0.2, 1], ["cinta_1", Vector3(8, 0, 8), 0.3, 1], ["ganchillo_i", Vector3(20, 0, 0), 0, 3], ["brazo_d", Vector3(6, 0, 0), 0.4, 1]] + cajones.call(4.0)],
				"walk": [1.5, _bipedo(26, 30) + [["torso", Vector3(3, 8, 6), 0.25, 1], ["tapa", Vector3(10, 0, 0), 0, 2], ["cinta_0", Vector3(12, 0, 0), 0.2, 1], ["cinta_1", Vector3(16, 0, 0), 0.35, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0, 1]] + cajones.call(7.0)],
				"run": [0.85, _bipedo(40, 50) + [["torso", Vector3(6, 12, 9), 0.25, 1], ["cadera", "p", Vector3(0, 0.08, 0), 0, 1], ["tapa", Vector3(22, 0, 0), 0, 2], ["cinta_0", Vector3(-20, 0, 0), 0.2, 1], ["cinta_2", Vector3(28, 0, 0), 0.4, 1], ["brazo_i", Vector3(34, 0, 10), 0.5, 1], ["brazo_d", Vector3(34, 0, -10), 0, 1]] + cajones.call(12.0)]}
		&"devanadora_madre": # la copa va y viene como quien hamaca, y las madejas dormidas la siguen tarde
			var cunas := func(a: float) -> Array: return [["madeja_0", Vector3(a, 0, 0), 0.1, 1], ["madeja_1", Vector3(a, 0, 0), 0.3, 1], ["madeja_2", Vector3(a, 0, 0), 0.5, 1], ["madeja_3", Vector3(a, 0, 0), 0.7, 1]]
			return {"idle": [5.0, [["copa", Vector3(0, 16, 0), 0, 1], ["torso", Vector3(3, -6, 2), 0.1, 1], ["cabeza", Vector3(8, 0, 6), 0.2, 1], ["brazo_i", Vector3(8, 0, 0), 0, 1], ["brazo_d", Vector3(8, 0, 0), 0.5, 1]] + cunas.call(8.0)],
				"walk": [1.8, [["pata_0", Vector3(10, 0, 0), 0, 1], ["pata_1", Vector3(10, 0, 0), 0.33, 1], ["pata_2", Vector3(10, 0, 0), 0.66, 1], ["poste", Vector3(2, 0, 2), 0.2, 1], ["copa", Vector3(0, 40, 0), 0, 1], ["cabeza", Vector3(4, 0, 5), 0.4, 1], ["brazo_i", Vector3(12, 0, 6), 0.5, 1], ["brazo_d", Vector3(12, 0, -6), 0, 1]] + cunas.call(16.0)],
				"run": [1.0, [["pata_0", Vector3(14, 0, 0), 0, 1], ["pata_1", Vector3(14, 0, 0), 0.33, 1], ["pata_2", Vector3(14, 0, 0), 0.66, 1], ["poste", "p", Vector3(0, 0.05, 0), 0, 3], ["poste", Vector3(-3, 0, 3), 0.2, 1], ["copa", Vector3(0, 80, 0), 0, 1], ["copa", "p", Vector3(0, 0.05, 0), 0, 1], ["brazo_i", Vector3(20, 0, 14), 0.5, 1], ["brazo_d", Vector3(20, 0, -14), 0, 1]] + cunas.call(30.0)]}
		&"esquila_larga": # el badajo siempre llega medio paso después
			return {"idle": [3.2, [["campana", Vector3(3, 0, 4), 0, 1], ["badajo", Vector3(8, 0, 14), 0.2, 1], ["correa", Vector3(4, 0, 0), 0.3, 1], ["grieta", "e", 0.4, 0, 2]]],
				"walk": [1.2, _bipedo(30, 26) + [["campana", Vector3(4, 0, 9), 0.25, 1], ["badajo", Vector3(22, 0, 12), 0.45, 1], ["correa", Vector3(10, 0, 0), 0.4, 1], ["mechon_2", "e", 0.15, 0, 2]]],
				"run": [0.7, _bipedo(46, 44) + [["campana", Vector3(9, 0, 14), 0.25, 1], ["campana", "p", Vector3(0, 0.08, 0), 0, 1], ["badajo", Vector3(44, 0, 24), 0.45, 1], ["correa", Vector3(20, 0, 0), 0.4, 1], ["lengueta", Vector3(0, 0, 30), 0, 2]]]}
		&"estopa_blanda": # se arrastra: estira los puños, los clava y trae el fardo
			return {"idle": [4.0, [["cuerpo", "e", 0.07, 0, 1], ["joroba", "e", 0.05, 0.3, 1], ["cabeza", Vector3(6, 14, 0), 0.2, 1], ["boca", "e", 0.2, 0.5, 1], ["puno_viejo_0", Vector3(0, 0, 10), 0, 1], ["puno_viejo_2", Vector3(10, 0, 0), 0.4, 1]] + _onda("fleco_%d", 8, Vector3(8, 0, 0), 0.12)],
				"walk": [1.6, [["brazo_i", Vector3(28, 0, 0), 0, 1], ["brazo_d", Vector3(28, 0, 0), 0.5, 1], ["antebrazo_i", Vector3(-20, 0, 0), 0.2, 1], ["antebrazo_d", Vector3(-20, 0, 0), 0.7, 1], ["cuerpo", Vector3(2, 8, 0), 0, 1], ["cuerpo", "e", 0.05, 0.3, 2], ["cabeza", Vector3(0, -8, 0), 0, 1]] + _onda("fleco_%d", 8, Vector3(16, 0, 0), 0.12)],
				"run": [0.9, [["brazo_i", Vector3(44, 0, 0), 0, 1], ["brazo_d", Vector3(44, 0, 0), 0.1, 1], ["antebrazo_i", Vector3(-34, 0, 0), 0.2, 1], ["antebrazo_d", Vector3(-34, 0, 0), 0.3, 1], ["cuerpo", Vector3(9, 0, 0), 0.4, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0, 1], ["joroba", "e", 0.14, 0.2, 1]] + _onda("fleco_%d", 8, Vector3(28, 0, 0), 0.12)]}
		&"golondrina_nudo": # planea y corrige; la cola de cordel marca el viento
			return {"idle": [1.6, [["cuerpo", "p", Vector3(0.05, 0.1, 0), 0, 1], ["ala_i", Vector3(0, 0, -24), 0, 2], ["ala_d", Vector3(0, 0, 24), 0, 2], ["punta_i", Vector3(0, 0, -16), 0.85, 2], ["punta_d", Vector3(0, 0, 16), 0.85, 2], ["cabeza", Vector3(0, 18, 0), 0, 1], ["lazada", Vector3(0, 0, 14), 0, 1], ["cola_i1", Vector3(6, 6, 0), 0.2, 1], ["cola_d1", Vector3(6, -6, 0), 0.2, 1]]],
				"walk": [1.2, [["cuerpo", Vector3(4, 0, 12), 0, 1], ["cuerpo", "p", Vector3(0.1, 0.06, 0), 0.25, 1], ["ala_i", Vector3(0, 0, -30), 0, 2], ["ala_d", Vector3(0, 0, 30), 0, 2], ["punta_i", Vector3(0, 0, -22), 0.85, 2], ["punta_d", Vector3(0, 0, 22), 0.85, 2], ["cola_i1", Vector3(0, 12, 0), 0.3, 1], ["cola_d1", Vector3(0, 12, 0), 0.3, 1]]],
				"run": [0.8, [["cuerpo", Vector3(9, 0, 20), 0, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0, 1], ["ala_i", Vector3(0, 10, -44), 0, 2], ["ala_d", Vector3(0, -10, 44), 0, 2], ["punta_i", Vector3(0, 0, -30), 0.85, 2], ["punta_d", Vector3(0, 0, 30), 0.85, 2], ["cola_i0", Vector3(8, 0, 0), 0.2, 1], ["cola_d0", Vector3(8, 0, 0), 0.2, 1], ["cola_i2", Vector3(0, 24, 0), 0.4, 1], ["cola_d2", Vector3(0, 24, 0), 0.4, 1]]]}
		&"huso_espiral": # baila sobre la punta: la vara dibuja un cono y la sombra del piso copia tarde
			return {"idle": [2.4, [["vara", Vector3(5, 0, 0), 0, 1], ["vara", Vector3(0, 0, 5), 0.25, 1], ["volante", Vector3(0, 60, 0), 0, 1], ["panza", Vector3(0, -24, 0), 0.1, 1], ["sombra_brazo_i", Vector3(0, 14, 0), 0.4, 1], ["sombra_brazo_d", Vector3(0, 14, 0), 0.6, 1], ["brazo_i", Vector3(10, 0, 0), 0, 1], ["brazo_d", Vector3(10, 0, 0), 0.5, 1]]],
				"walk": [1.2, [["vara", Vector3(9, 0, 0), 0, 1], ["vara", Vector3(0, 0, 9), 0.25, 1], ["volante", Vector3(0, 100, 0), 0, 1], ["panza", Vector3(0, -40, 0), 0.1, 1], ["sombra", Vector3(0, 14, 0), 0.3, 1], ["sombra_brazo_i", Vector3(0, 26, 0), 0.5, 1], ["sombra_brazo_d", Vector3(0, 26, 0), 0, 1], ["hebra_tensa", Vector3(0, 0, 30), 0, 1]]],
				"run": [0.6, [["vara", Vector3(14, 0, 0), 0, 1], ["vara", Vector3(0, 0, 14), 0.25, 1], ["volante", Vector3(0, 130, 0), 0, 1], ["sombra", Vector3(0, 24, 0), 0.3, 1], ["sombra_brazo_i", Vector3(0, 44, 0), 0.5, 1], ["sombra_brazo_d", Vector3(0, 44, 0), 0, 1], ["brazo_i", Vector3(30, 0, 0), 0, 1], ["brazo_d", Vector3(30, 0, 0), 0.5, 1], ["hebra_tensa", Vector3(0, 0, 60), 0, 1]]]}
		&"lanzadera_rota": # las dos mitades caminan a destiempo y la trama las junta de un tirón
			return {"idle": [2.8, [["popa", Vector3(3, 6, 0), 0, 1], ["popa", "p", Vector3(0, 0, 0.03), 0.2, 1], ["quijada", Vector3(-6, 0, 0), 0, 2], ["canilla", Vector3(0, 0, 40), 0, 1], ["junco_0", Vector3(6, 0, 4), 0.1, 1], ["junco_2", Vector3(6, 0, -4), 0.5, 1]]],
				"walk": [0.8, _pasos(3, Vector3(0, 20, 6)) + [["proa", Vector3(0, 4, 3), 0, 1], ["popa", Vector3(0, -10, 0), 0.2, 1], ["popa", "p", Vector3(0, 0, 0.05), 0.3, 2], ["canilla", Vector3(0, 0, 80), 0, 1], ["junco_1", Vector3(10, 0, 0), 0.2, 2]]],
				"run": [0.42, _pasos(3, Vector3(0, 32, 9)) + [["proa", Vector3(4, 6, 0), 0, 1], ["popa", Vector3(-6, -16, 0), 0.2, 1], ["popa", "p", Vector3(0, 0, 0.09), 0.3, 1], ["canilla", Vector3(0, 0, 130), 0, 1], ["junco_0", Vector3(20, 0, 0), 0.2, 1], ["junco_2", Vector3(20, 0, 0), 0.4, 1]]]}
		&"lavandera_agua": # la falda corre como arroyo; los dedos gotean solos
			var correntada := func(a: float) -> Array: return [["falda_1", Vector3(a * 0.4, a, 0), 0, 1], ["falda_2", Vector3(0, -a, a * 0.4), 0.2, 1], ["falda_3", Vector3(a * 0.3, 0, 0), 0.4, 1], ["onda_0", "e", 0.3, 0, 1], ["onda_2", "e", 0.3, 0.4, 1], ["onda_4", "e", 0.3, 0.7, 1]]
			return {"idle": [3.4, [["torso", Vector3(5, 0, 2), 0, 1], ["cabeza", Vector3(8, 0, 0), 0.2, 1], ["trapo_1", Vector3(0, 40, 0), 0, 1], ["trapo_2", Vector3(0, 50, 0), 0.1, 1], ["brazo_i", Vector3(10, 0, 0), 0, 1], ["dedo_i1", "e", 0.12, 0, 2], ["dedo_d2", "e", 0.12, 0.5, 2]] + correntada.call(6.0)],
				"walk": [1.6, [["torso", Vector3(4, 10, 3), 0, 1], ["manga_i", Vector3(16, 0, 0), 0, 1], ["manga_d", Vector3(12, 0, 0), 0.5, 1], ["trapo_0", Vector3(16, 0, 0), 0.3, 1], ["delantal", Vector3(6, 0, 0), 0.2, 2], ["raiz", "p", Vector3(0, 0.03, 0), 0, 1]] + correntada.call(12.0)],
				"run": [0.9, [["torso", Vector3(-8, 14, 0), 0, 1], ["manga_i", Vector3(34, 0, 0), 0, 1], ["manga_d", Vector3(26, 0, 0), 0.5, 1], ["trapo_0", Vector3(34, 0, 10), 0.3, 1], ["delantal", Vector3(12, 0, 0), 0.2, 2], ["falda_0", "e", 0.12, 0, 2], ["raiz", "p", Vector3(0, 0.06, 0), 0, 1]] + correntada.call(20.0)]}
		&"leva_de_molino": # cada pierna es una excéntrica: el cuerpo sube y cae de golpe
			return {"idle": [3.0, [["rueda", Vector3(0, 0, 14), 0, 1], ["ojo", "e", 0.25, 0, 2], ["vena_i", "e", 0.3, 0, 1], ["vena_d", "e", 0.3, 0.5, 1], ["torso", Vector3(2, 0, 0), 0, 1]]],
				"walk": [1.3, [["muslo_i", Vector3(30, 0, 0), 0, 1], ["muslo_d", Vector3(30, 0, 0), 0.5, 1], ["pierna_i", Vector3(-16, 0, 0), 0.2, 1], ["pierna_d", Vector3(-16, 0, 0), 0.7, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["cadera", Vector3(0, 0, 5), 0.25, 1], ["rueda", Vector3(0, 0, 50), 0, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["brazo_d", Vector3(18, 0, 0), 0, 1]]],
				"run": [0.7, [["muslo_i", Vector3(50, 0, 0), 0, 1], ["muslo_d", Vector3(50, 0, 0), 0.5, 1], ["pierna_i", Vector3(-30, 0, 0), 0.2, 1], ["pierna_d", Vector3(-30, 0, 0), 0.7, 1], ["cadera", "p", Vector3(0, 0.14, 0), 0, 1], ["cadera", Vector3(-4, 0, 8), 0.25, 1], ["rueda", Vector3(0, 0, 100), 0, 1], ["brazo_i", Vector3(34, 0, 0), 0.5, 1], ["brazo_d", Vector3(34, 0, 0), 0, 1]]]}
		&"manton_viuda": # no pisa: barre. Las borlas ondulan en ronda y las alas se cierran de frío
			return {"idle": [4.6, [["ala_i", Vector3(0, 10, 6), 0, 1], ["ala_d", Vector3(0, -10, -6), 0, 1], ["capucha", Vector3(8, 0, 6), 0.2, 1], ["torso", Vector3(4, 0, 0), 0, 1], ["retrato", "e", 0.3, 0, 1]] + _onda("borla_%d", 10, Vector3(7, 0, 0), 0.1)],
				"walk": [2.0, [["cuerpo", "p", Vector3(0.04, 0.03, 0), 0, 1], ["torso", Vector3(-5, 8, 4), 0.2, 1], ["ala_i", Vector3(14, 0, 8), 0, 1], ["ala_d", Vector3(14, 0, -8), 0.3, 1], ["punta_i", Vector3(16, 0, 0), 0.2, 1], ["punta_d", Vector3(16, 0, 0), 0.5, 1]] + _onda("borla_%d", 10, Vector3(15, 0, 4), 0.1)],
				"run": [1.0, [["cuerpo", "p", Vector3(0, 0.06, 0), 0, 1], ["cuerpo", Vector3(-8, 0, 0), 0.1, 1], ["ala_i", Vector3(24, 0, 22), 0, 1], ["ala_d", Vector3(24, 0, -22), 0, 1], ["punta_i", Vector3(30, 0, 0), 0.2, 1], ["punta_d", Vector3(30, 0, 0), 0.2, 1], ["capucha", Vector3(-10, 0, 0), 0, 2]] + _onda("borla_%d", 10, Vector3(28, 0, 6), 0.1)]}
		&"mazo_tierno": # el portal camina y el mazo hace de péndulo
			return {"idle": [3.2, [["brazo", Vector3(9, 0, 0), 0, 1], ["cola", Vector3(9, 0, 0), 0, 1], ["maza", Vector3(-6, 0, 0), 0.1, 1], ["maza", "e", 0.05, 0, 1], ["manecilla_0", Vector3(0, 0, 60), 0, 1], ["manecilla_2", Vector3(0, 0, -80), 0.2, 1]]],
				"walk": [1.4, _pasos(2, Vector3(15, 0, 0)) + [["portal", Vector3(0, 0, 3), 0.25, 1], ["brazo", Vector3(20, 0, 5), 0.1, 1], ["cola", Vector3(20, 0, 0), 0.1, 1], ["maza", Vector3(-12, 0, 0), 0.2, 1]]],
				"run": [0.8, _pasos(2, Vector3(26, 0, 0)) + [["portal", Vector3(3, 0, 4), 0.25, 1], ["portal", "p", Vector3(0, 0.07, 0), 0, 1], ["brazo", Vector3(36, 0, 10), 0.1, 1], ["cola", Vector3(36, 0, 0), 0.1, 1], ["maza", Vector3(-22, 0, 0), 0.2, 1], ["contrapeso", Vector3(20, 0, 0), 0.3, 1]]]}
		&"ovillo_fatuo": # rueda a los tumbos entre las dos agujas, con el cabo haciendo eses
			return {"idle": [2.6, [["bola", Vector3(6, 12, 0), 0, 1], ["bola", Vector3(0, 0, 8), 0.25, 1], ["brasa", "e", 0.25, 0, 3], ["llama_0", Vector3(8, 0, 10), 0, 2], ["llama_1", Vector3(10, 0, 14), 0.2, 2], ["llama_0", "e", 0.2, 0.1, 3]]],
				"walk": [1.0, [["bola", Vector3(30, 0, 0), 0, 1], ["bola", Vector3(0, 0, 20), 0.25, 1], ["andar", "p", Vector3(0.05, 0.05, 0), 0, 1], ["aguja_i", Vector3(34, 0, 0), 0.5, 1], ["aguja_d", Vector3(34, 0, 0), 0, 1], ["llama_0", Vector3(-14, 0, 12), 0, 1], ["llama_1", Vector3(-14, 0, 16), 0.2, 1]] + _onda("cabo_%d", 6, Vector3(0, 18, 0), 0.16)],
				"run": [0.5, [["bola", Vector3(56, 0, 0), 0, 1], ["bola", Vector3(0, 0, 32), 0.25, 1], ["andar", "p", Vector3(0.06, 0.12, 0), 0, 1], ["aguja_i", Vector3(46, 0, 0), 0.5, 1], ["aguja_d", Vector3(46, 0, 0), 0, 1], ["llama_0", Vector3(26, 0, 0), 0.5, 1], ["llama_1", "e", 0.5, 0, 2]] + _onda("cabo_%d", 6, Vector3(0, 30, 0), 0.16)]}
		&"rata_jabon": # patina: las patas van más rápido que el cuerpo
			return {"idle": [2.0, [["cabeza", Vector3(8, 14, 0), 0, 1], ["nariz", "e", 0.3, 0, 4], ["bigote_i0", Vector3(0, 8, 0), 0, 4], ["bigote_d0", Vector3(0, 8, 0), 0.5, 4], ["pompa_1", "e", 0.5, 0, 1], ["pompa_4", "e", 0.5, 0.5, 1], ["cola_1", Vector3(0, 12, 0), 0.2, 1]]],
				"walk": [0.7, _pasos(2, Vector3(30, 0, 0)) + [["cuerpo", Vector3(0, 7, 3), 0.25, 1], ["cabeza", Vector3(0, -8, 0), 0.25, 1], ["pompa_0", "p", Vector3(0.03, 0.05, 0), 0, 1], ["pompa_3", "p", Vector3(-0.03, 0.06, 0), 0.4, 1]] + _onda("cola_%d", 4, Vector3(0, 14, 0), 0.15)],
				"run": [0.55, _pasos(2, Vector3(48, 0, 0)) + [["cuerpo", Vector3(4, 18, 9), 0.25, 1], ["cuerpo", "p", Vector3(0.09, 0.02, 0), 0, 1], ["cabeza", Vector3(0, -20, 0), 0.25, 1], ["pompa_2", "e", 0.8, 0, 2], ["pompa_5", "e", 0.8, 0.5, 2]] + _onda("cola_%d", 4, Vector3(0, 26, 0), 0.15)]}
		&"sabanon": # camina sobre los talones para no apoyar los dedos
			return {"idle": [3.6, [["torso", Vector3(4, 0, 0), 0, 1], ["torso", "e", 0.04, 0, 1], ["cabeza", Vector3(0, 0, 8), 0.1, 2], ["antebrazo_i", Vector3(10, 0, 8), 0, 4], ["antebrazo_d", Vector3(10, 0, -8), 0.5, 4], ["dedo_i0", "e", 0.16, 0, 1], ["dedo_d1", "e", 0.16, 0.4, 1], ["pompon", Vector3(0, 0, 10), 0, 2]]],
				"walk": [1.7, _bipedo(20, 12) + [["pie_i", Vector3(11, 0, 0), 0.2, 1], ["pie_d", Vector3(11, 0, 0), 0.7, 1], ["cadera", Vector3(0, 0, 5), 0.25, 1], ["cadera", "p", Vector3(0, 0.04, 0), 0, 1], ["torso", Vector3(3, 7, -4), 0.25, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0, 1], ["brasero", Vector3(14, 0, 0), 0.3, 1]]],
				"run": [1.0, _bipedo(32, 20) + [["pie_i", Vector3(26, 0, 0), 0.2, 1], ["pie_d", Vector3(26, 0, 0), 0.7, 1], ["cadera", Vector3(0, 0, 11), 0.25, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["torso", Vector3(6, 10, -8), 0.25, 1], ["brazo_i", Vector3(30, 0, 12), 0.5, 1], ["brazo_d", Vector3(30, 0, -12), 0, 1], ["brasero", Vector3(30, 0, 10), 0.3, 1]]]}
		&"sapo_azulete": # espera inflando la papada y viaja a los saltos
			return {"idle": [2.8, [["papada", "e", 0.22, 0, 1], ["parpado_i", "e", -0.12, 0, 2], ["parpado_d", "e", -0.12, 0, 2], ["ronda", Vector3(6, 90, 0), 0, 1], ["muneca", Vector3(0, 0, 5), 0.2, 1]]],
				"walk": [1.3, [["cuerpo", "p", Vector3(0, 0.1, 0), 0, 1], ["cuerpo", Vector3(8, 0, 0), 0.2, 2], ["muslo_i", Vector3(-16, 0, 0), 0, 2], ["muslo_d", Vector3(-16, 0, 0), 0, 2], ["pierna_i", Vector3(12, 0, 0), 0.1, 2], ["pierna_d", Vector3(12, 0, 0), 0.1, 2], ["brazo_i", Vector3(16, 0, 0), 0, 1], ["brazo_d", Vector3(16, 0, 0), 0.5, 1], ["ronda", Vector3(8, 90, 0), 0, 1], ["muneca", Vector3(12, 0, 0), 0.3, 2]]],
				"run": [0.8, [["cuerpo", "p", Vector3(0, 0.34, 0), 0, 1], ["cuerpo", Vector3(16, 0, 0), 0.2, 2], ["muslo_i", Vector3(-34, 0, 0), 0, 2], ["muslo_d", Vector3(-34, 0, 0), 0, 2], ["pierna_i", Vector3(26, 0, 0), 0.1, 2], ["pierna_d", Vector3(26, 0, 0), 0.1, 2], ["brazo_i", Vector3(34, 0, 0), 0.1, 2], ["brazo_d", Vector3(34, 0, 0), 0.1, 2], ["ronda", Vector3(14, 90, 0), 0, 1], ["muneca", Vector3(26, 0, 0), 0.3, 2]]]}
		&"sombrero_fieltro": # el ala aletea en ronda, como una medusa parada en alfileres
			return {"idle": [3.4, [["copa", Vector3(3, 0, 4), 0, 1], ["hondo", Vector3(0, 40, 0), 0, 1], ["pluma", Vector3(0, 0, 8), 0.2, 1], ["idea_1", Vector3(8, 0, 0), 0, 2], ["corona_copa", "e", 0.1, 0, 1]] + _onda("ala_%d", 8, Vector3(5, 0, 0), 0.125)],
				"walk": [1.0, _pasos(2, Vector3(22, 0, 0)) + [["copa", Vector3(4, 8, 6), 0.25, 1], ["copa", "p", Vector3(0, 0.04, 0), 0, 1], ["pluma", Vector3(12, 0, 0), 0.2, 1]] + _onda("ala_%d", 8, Vector3(11, 0, 0), 0.125)],
				"run": [0.5, _pasos(2, Vector3(38, 0, 0)) + [["copa", Vector3(-9, 0, 9), 0.25, 1], ["copa", "p", Vector3(0, 0.1, 0), 0, 1], ["pluma", Vector3(26, 0, 0), 0.2, 1], ["idea_0", Vector3(24, 0, 0), 0, 2], ["idea_2", Vector3(24, 0, 0), 0.5, 2]] + _onda("ala_%d", 8, Vector3(20, 0, 0), 0.125)]}
		&"tijereta_lana": # seis patas de trípode y la tijera que chasquea al ritmo
			return {"idle": [2.4, [["antena_i", Vector3(14, 10, 0), 0, 1], ["antena_d", Vector3(14, 10, 0), 0.4, 1], ["hoja_i", Vector3(0, -8, 0), 0, 2], ["hoja_d", Vector3(0, 8, 0), 0, 2], ["abdomen_1", Vector3(5, 0, 0), 0, 1], ["abdomen_3", Vector3(6, 8, 0), 0.2, 1]]],
				"walk": [0.8, _pasos(3, Vector3(0, 20, 7)) + [["torax", Vector3(0, 4, 3), 0, 1], ["cabeza", Vector3(0, -8, 0), 0, 1], ["abdomen_0", Vector3(0, 8, 0), 0.2, 1], ["abdomen_2", Vector3(6, 0, 0), 0.3, 2], ["hoja_i", Vector3(0, -14, 0), 0, 1], ["hoja_d", Vector3(0, 14, 0), 0, 1]]],
				"run": [0.42, _pasos(3, Vector3(0, 32, 9)) + [["torax", Vector3(3, 6, 5), 0, 1], ["abdomen_0", Vector3(8, 10, 0), 0.2, 1], ["abdomen_2", Vector3(12, 0, 0), 0.3, 1], ["antena_i", Vector3(20, 0, 0), 0, 1], ["antena_d", Vector3(20, 0, 0), 0.5, 1], ["hoja_i", Vector3(0, -24, 0), 0, 1], ["hoja_d", Vector3(0, 24, 0), 0, 1]]]}
	return {}


# --- Golpes: attack_a de cerca, attack_b el que devuelve los pasos ---
## La clave de 1.0 es la que pega: el motor estira la preparación para que caiga justo.

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"alfiletero_erizo": # se hace bola y eriza todo / se planta y dispara los alfileres para los dos lados
			hit = "cuerpo"
			var erizo := {"cabeza": Vector3(-30, 0, 0), "p:cabeza": Vector3(0, -0.04, 0.14), "p:cuerpo": Vector3(0, 0.1, 0), "cuerpo": Vector3(-14, 0, 0)}
			var salva := {"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0), "cabeza": Vector3(14, 0, 0)}
			for k in 11:
				erizo["e:alfiler_%d" % k] = Vector3(1.6, 1.35, 1.6)
				salva["alfiler_%d" % k] = Vector3(14 if k % 2 == 0 else -14, 0, 0)
				salva["p:alfiler_%d" % k] = Vector3(0, 0.16, 0)
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0.06), "cabeza": Vector3(16, 0, 0)}], [1.0, erizo], [1.4, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(0, 0, 9), "cabeza": Vector3(-14, 0, 0)}], [0.8, {"cuerpo": Vector3(0, 0, -9)}], [1.0, salva], [1.7, {"p:cuerpo": Vector3(0, -0.03, 0)}], [2.4, {}]]]
		&"bobina_mellada": # da una vuelta sobre una tapa / engancha la hebra y la tensa con todo el cuerpo
			hit = "eje"
			o["attack_a"] = [1.6, [[0.0, {}], [0.6, {"raiz": Vector3(0, 40, 0), "eje": Vector3(0, 0, 14), "p:raiz": Vector3(0, 0.08, 0)}], [1.0, {"raiz": Vector3(0, -90, 0), "eje": Vector3(0, 0, -10), "p:raiz": Vector3(0, 0.08, 0), "brazo_i": Vector3(20, 0, -50), "brazo_d": Vector3(20, 0, 50)}], [1.3, {"raiz": Vector3(0, -210, 0), "brazo_i": Vector3(10, 0, -40), "brazo_d": Vector3(10, 0, 40), "p:raiz": Vector3(0, 0.05, 0)}], [1.6, {"raiz": Vector3(0, -360, 0)}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"eje": Vector3(-30, 0, 0), "brazo_i": Vector3(50, 0, -10), "brazo_d": Vector3(50, 0, 10), "gancho_i": Vector3(-30, 0, 0), "gancho_d": Vector3(-30, 0, 0)}], [1.0, {"eje": Vector3(34, 0, 0), "brazo_i": Vector3(-20, 0, 0), "brazo_d": Vector3(-20, 0, 0), "hebra_0": Vector3(10, 30, 0), "hebra_1": Vector3(0, 30, 0), "e:hebra_0": Vector3(1.5, 1.5, 1.1)}], [1.9, {"eje": Vector3(46, 0, 0), "brazo_i": Vector3(-34, 0, 0), "brazo_d": Vector3(-34, 0, 0), "hebra_0": Vector3(-20, 0, 0), "hebra_1": Vector3(-20, 0, 0), "e:hebra_0": Vector3(1.6, 1.6, 1.2)}], [2.6, {}]]]
		&"cordero_vaho": # agacha la frente y topa / bala para arriba y el vapor se le va en corderos
			hit = "cuerpo"
			var suelta := {"cuello": Vector3(40, 0, 0), "cabeza": Vector3(-14, 0, 0), "e:calor": Vector3(1.7, 1.7, 1.7), "oreja_i": Vector3(0, 0, -30), "oreja_d": Vector3(0, 0, 30)}
			for k in 9:
				suelta["e:rulo_%d" % k] = Vector3(1.35, 1.35, 1.35) if k % 2 == 0 else Vector3(0.7, 0.7, 0.7)
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.12), "cuello": Vector3(-44, 0, 0), "cabeza": Vector3(-26, 0, 0), "pata_i1": Vector3(-20, 0, 0)}], [1.0, {"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.3), "cuello": Vector3(-34, 0, 0), "cabeza": Vector3(-20, 0, 0), "pata_i0": Vector3(34, 0, 0), "pata_d0": Vector3(34, 0, 0), "pata_i1": Vector3(-34, 0, 0), "pata_d1": Vector3(-34, 0, 0), "e:vapor_0": Vector3(1.8, 1.8, 1.8)}], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.7, {"cuello": Vector3(-20, 0, 0), "e:cuerpo": Vector3(1.1, 1.1, 1.1)}], [1.0, suelta], [1.7, {"cuello": Vector3(30, 0, 0), "e:calor": Vector3(1.3, 1.3, 1.3)}], [2.4, {}]]]
		&"costurero_flaco": # se dobla y muerde con la tapa / abre todas las bandejas y las cierra de un golpe
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"torso": Vector3(16, 0, 0), "tapa": Vector3(40, 0, 0), "cadera": Vector3(6, 0, 0)}], [1.0, {"torso": Vector3(-52, 0, 0), "tapa": Vector3(-34, 0, 0), "cinta_0": Vector3(40, 0, 0), "muslo_d": Vector3(20, 0, 0), "pierna_d": Vector3(-14, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.7, {"tapa": Vector3(30, 0, 0), "bisagra_i0": Vector3(0, 0, 50), "bisagra_d0": Vector3(0, 0, -50), "bisagra_i1": Vector3(0, 0, 34), "bisagra_d1": Vector3(0, 0, -34), "brazo_i": Vector3(60, 0, -30), "brazo_d": Vector3(60, 0, 30)}], [1.0, {"tapa": Vector3(-36, 0, 0), "bisagra_i0": Vector3(0, 0, -16), "bisagra_d0": Vector3(0, 0, 16), "bisagra_i1": Vector3(0, 0, -16), "bisagra_d1": Vector3(0, 0, 16), "torso": Vector3(-8, 0, 0), "p:cadera": Vector3(0, 0.06, 0)}], [1.6, {"tapa": Vector3(26, 0, 0), "bisagra_i0": Vector3(0, 0, 40), "bisagra_d0": Vector3(0, 0, -40)}], [1.9, {"tapa": Vector3(-36, 0, 0)}], [2.7, {}]]]
		&"devanadora_madre": # hamaca los brazos / junta las manos y la copa enrolla todo de un tirón
			o["attack_a"] = [1.8, [[0.0, {}], [0.65, {"poste": Vector3(9, 0, 0), "brazo_i": Vector3(50, 0, 10), "brazo_d": Vector3(50, 0, -10), "cabeza": Vector3(-10, 0, 0)}], [1.0, {"poste": Vector3(-11, 0, 0), "brazo_i": Vector3(30, 0, -44), "brazo_d": Vector3(30, 0, 44), "copa": Vector3(0, 50, 0), "madeja_0": Vector3(-30, 0, 0), "madeja_2": Vector3(30, 0, 0)}], [1.4, {"poste": Vector3(7, 0, 0), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 0), "copa": Vector3(0, -30, 0)}], [1.8, {}]]]
			var ovillar := {"copa": Vector3(0, -110, 0), "torso": Vector3(-10, 0, 0), "brazo_i": Vector3(70, 0, 30), "brazo_d": Vector3(70, 0, -30), "e:invierno_1": Vector3(1.15, 1.6, 1.15), "p:invierno_3": Vector3(0, 0.1, 0)}
			for k in 6:
				ovillar["aspa_%d" % k] = Vector3(26, 0, 0)
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"copa": Vector3(0, 30, 0), "brazo_i": Vector3(80, 0, -50), "brazo_d": Vector3(80, 0, 50), "cabeza": Vector3(20, 0, 0)}], [1.0, ovillar], [1.6, {"copa": Vector3(0, -230, 0), "brazo_i": Vector3(70, 0, 24), "brazo_d": Vector3(70, 0, -24)}], [2.2, {"copa": Vector3(0, -330, 0), "cabeza": Vector3(-14, 0, 0)}], [3.0, {"copa": Vector3(0, -360, 0)}]]]
		&"esquila_larga": # salta y cae de boca / se hamaca y el badajo pega de los dos lados
			hit = "campana"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"p:campana": Vector3(0, 0.34, 0), "campana": Vector3(14, 0, 0), "muslo_i": Vector3(30, 0, 0), "muslo_d": Vector3(30, 0, 0), "pierna_i": Vector3(-60, 0, 0), "pierna_d": Vector3(-60, 0, 0)}], [1.0, {"p:campana": Vector3(0, -0.14, -0.2), "campana": Vector3(-34, 0, 0), "muslo_i": Vector3(70, 0, 0), "muslo_d": Vector3(70, 0, 0), "pierna_i": Vector3(-60, 0, 0), "pierna_d": Vector3(-60, 0, 0), "badajo": Vector3(-20, 0, 0), "correa": Vector3(-20, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.65, {"campana": Vector3(0, 0, 22), "badajo": Vector3(0, 0, 20)}], [1.0, {"campana": Vector3(0, 0, -24), "badajo": Vector3(0, 0, -34), "e:grieta": Vector3(3, 1.3, 1.5), "correa": Vector3(0, 0, 16)}], [1.4, {"campana": Vector3(0, 0, 20), "badajo": Vector3(0, 0, 30)}], [1.8, {"campana": Vector3(0, 0, -14), "badajo": Vector3(0, 0, -22)}], [2.6, {}]]]
		&"estopa_blanda": # larga los flecos como látigos / escribe en el piso con el puño bordado
			hit = "cuerpo"
			var latigo := {"cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.14), "e:boca": Vector3(1.4, 1.8, 1), "brazo_i": Vector3(40, 0, 30), "brazo_d": Vector3(40, 0, -30)}
			for k in 8:
				latigo["fleco_%d" % k] = Vector3(-50, 0, 0)
				latigo["e:fleco_%d" % k] = Vector3(0.8, 1.7, 0.8)
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"cuerpo": Vector3(10, 0, 0), "e:cuerpo": Vector3(1.08, 0.88, 1.08), "cabeza": Vector3(14, 0, 0)}], [1.0, latigo], [1.5, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"cuerpo": Vector3(12, 0, 0), "brazo_d": Vector3(60, 0, 20), "antebrazo_d": Vector3(20, 0, 0), "cabeza": Vector3(10, -14, 0)}], [1.0, {"cuerpo": Vector3(-6, 0, 0), "brazo_d": Vector3(10, 0, -20), "antebrazo_d": Vector3(20, 0, 0), "e:nombre_d": Vector3(1.6, 2.5, 2)}], [1.35, {"brazo_d": Vector3(14, 30, 10), "cabeza": Vector3(0, 14, 0)}], [1.7, {"brazo_d": Vector3(10, -30, -24), "cabeza": Vector3(0, -14, 0)}], [2.1, {"brazo_d": Vector3(20, 20, 0)}], [2.8, {}]]]
		&"golondrina_nudo": # dos picotazos en ocho / sube, abre la lazada y suelta la bandada
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.55, {"cuerpo": Vector3(24, 20, 20), "p:cuerpo": Vector3(0.12, 0.2, 0.1), "ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40)}], [1.0, {"cuerpo": Vector3(-34, -18, -24), "p:cuerpo": Vector3(-0.1, -0.4, -0.34), "ala_i": Vector3(0, 40, 20), "ala_d": Vector3(0, -40, -20), "lazada": Vector3(0, 0, 60)}], [1.2, {"cuerpo": Vector3(-24, 18, 24), "p:cuerpo": Vector3(0.1, -0.3, -0.3), "ala_i": Vector3(0, 30, 10), "ala_d": Vector3(0, -30, -10)}], [1.4, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.35, {"ala_i": Vector3(0, 0, -44), "ala_d": Vector3(0, 0, 44), "p:cuerpo": Vector3(0, 0.12, 0)}], [0.65, {"ala_i": Vector3(0, 0, 24), "ala_d": Vector3(0, 0, -24), "p:cuerpo": Vector3(0, 0.3, 0)}], [1.0, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.36, 0), "ala_i": Vector3(0, -20, -50), "ala_d": Vector3(0, 20, 50), "e:lazada": Vector3(2.4, 2.4, 2), "e:huevo_1": Vector3(1.8, 1.8, 1.8), "cola_i0": Vector3(0, 30, 0), "cola_d0": Vector3(0, -30, 0)}], [1.7, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0), "ala_i": Vector3(0, 0, 14), "ala_d": Vector3(0, 0, -14)}], [2.4, {}]]]
		&"huso_espiral": # se inclina y barre en trompo / se frena, y la sombra del piso se para sola
			hit = "vara"
			o["attack_a"] = [1.6, [[0.0, {}], [0.55, {"vara": Vector3(14, 0, 10), "volante": Vector3(0, 80, 0), "panza": Vector3(0, 40, 0)}], [1.0, {"vara": Vector3(-26, -70, 0), "volante": Vector3(0, -40, 0), "panza": Vector3(0, -60, 0), "brazo_i": Vector3(30, 0, -40), "brazo_d": Vector3(30, 0, 40)}], [1.3, {"vara": Vector3(-20, -200, 0), "volante": Vector3(0, -160, 0), "panza": Vector3(0, -180, 0), "brazo_i": Vector3(30, 0, -40), "brazo_d": Vector3(30, 0, 40)}], [1.6, {"vara": Vector3(0, -330, 0), "volante": Vector3(0, -240, 0), "panza": Vector3(0, -300, 0)}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"vara": Vector3(8, 0, 0), "brazo_i": Vector3(60, 0, 0), "brazo_d": Vector3(60, 0, 0), "volante": Vector3(0, 60, 0)}], [1.0, {"sombra": Vector3(-64, 0, 0), "p:sombra": Vector3(0, 0.06, -0.2), "sombra_brazo_i": Vector3(0, 60, 0), "sombra_brazo_d": Vector3(0, -60, 0), "e:sombra": Vector3(1.3, 3, 1.1), "vara": Vector3(-6, 0, 0), "brazo_i": Vector3(90, 0, -20), "brazo_d": Vector3(90, 0, 20)}], [2.1, {"sombra": Vector3(-50, 20, 0), "p:sombra": Vector3(0, 0.05, -0.1), "sombra_brazo_i": Vector3(0, 30, 0), "sombra_brazo_d": Vector3(0, -30, 0), "brazo_i": Vector3(80, 0, 10), "brazo_d": Vector3(80, 0, -10)}], [3.0, {}]]]
		&"lanzadera_rota": # pasa de largo con la proa y vuelve / clava las cañas y tironea la trama
			hit = "proa"
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"p:proa": Vector3(0, -0.08, 0.2), "p:popa": Vector3(0, 0, -0.08), "quijada": Vector3(-20, 0, 0)}], [1.0, {"p:proa": Vector3(0, 0.02, -0.5), "p:popa": Vector3(0, 0, 0.28), "quijada": Vector3(4, 0, 0), "pata_i0": Vector3(0, -30, 0), "pata_d0": Vector3(0, 30, 0), "pata_i1": Vector3(0, -30, 0), "pata_d1": Vector3(0, 30, 0), "canilla": Vector3(0, 0, 140)}], [1.3, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.65, {"proa": Vector3(16, 0, 0), "popa": Vector3(-20, 0, 0), "junco_0": Vector3(-20, 0, 0), "junco_1": Vector3(-20, 0, 0), "junco_2": Vector3(-20, 0, 0)}], [1.0, {"proa": Vector3(-10, 14, 0), "popa": Vector3(10, -34, 0), "p:popa": Vector3(0, 0, 0.16), "e:trama_1": Vector3(2, 1.6, 2), "e:trama_3": Vector3(2, 1.6, 2), "junco_0": Vector3(30, 0, 0), "junco_2": Vector3(30, 0, 0)}], [1.4, {"proa": Vector3(-8, -14, 0), "popa": Vector3(10, 34, 0), "p:popa": Vector3(0, 0, 0.1), "canilla": Vector3(0, 0, 100)}], [1.8, {"proa": Vector3(-6, 10, 0), "popa": Vector3(8, -24, 0)}], [2.6, {}]]]
		&"lavandera_agua": # paletazo de orilla / estruja la sábana con las dos manos
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"torso": Vector3(10, -20, 0), "manga_d": Vector3(110, 0, 10), "brazo_d": Vector3(10, 0, 0), "paleta": Vector3(-20, 0, 0)}], [1.0, {"torso": Vector3(-28, 10, 0), "manga_d": Vector3(20, 0, -10), "brazo_d": Vector3(10, 0, 0), "paleta": Vector3(-14, 0, 0), "e:onda_0": Vector3(1.8, 2, 1.8), "e:onda_1": Vector3(1.8, 2, 1.8), "delantal": Vector3(-10, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"torso": Vector3(8, 24, 0), "manga_i": Vector3(50, 0, 24), "manga_d": Vector3(50, 0, -24), "trapo_0": Vector3(30, 0, 0), "cabeza": Vector3(-14, 0, 0)}], [1.0, {"torso": Vector3(-12, -30, 0), "manga_i": Vector3(56, 0, 34), "manga_d": Vector3(56, 0, -34), "trapo_0": Vector3(30, 70, 0), "trapo_1": Vector3(0, 90, 0), "trapo_2": Vector3(0, 90, 0), "falda_1": Vector3(0, 40, 0), "falda_3": Vector3(0, -40, 0)}], [1.6, {"torso": Vector3(-8, 30, 0), "manga_i": Vector3(56, 0, 34), "manga_d": Vector3(56, 0, -34), "trapo_1": Vector3(0, -40, 0), "trapo_2": Vector3(0, -40, 0), "falda_1": Vector3(0, -40, 0), "falda_3": Vector3(0, 40, 0)}], [2.8, {}]]]
		&"leva_de_molino": # la excéntrica lo sube y cae dos veces / la rueda gira medio pecho y lo da vuelta
			o["attack_a"] = [1.7, [[0.0, {}], [0.7, {"p:cadera": Vector3(0, 0.3, 0), "muslo_i": Vector3(40, 0, 0), "muslo_d": Vector3(-30, 0, 0), "brazo_i": Vector3(120, 0, 0), "brazo_d": Vector3(120, 0, 0), "torso": Vector3(10, 0, 0)}], [1.0, {"p:cadera": Vector3(0, -0.02, -0.1), "brazo_i": Vector3(40, 0, 10), "brazo_d": Vector3(40, 0, -10), "torso": Vector3(-20, 0, 0)}], [1.25, {"p:cadera": Vector3(0, 0.12, -0.1), "brazo_i": Vector3(90, 0, 10), "brazo_d": Vector3(40, 0, -10), "torso": Vector3(-8, 14, 0)}], [1.45, {"brazo_i": Vector3(36, 0, 0), "torso": Vector3(-20, -10, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"rueda": Vector3(0, 0, 70), "torso": Vector3(6, 0, 0), "e:ojo": Vector3(1.3, 1.3, 1.3), "brazo_i": Vector3(20, 0, -50), "brazo_d": Vector3(20, 0, 50)}], [1.0, {"rueda": Vector3(0, 0, -60), "torso": Vector3(-14, 0, 0), "e:ojo": Vector3(1.6, 1.6, 1.6), "brazo_i": Vector3(70, 0, 0), "brazo_d": Vector3(70, 0, 0), "e:vena_i": Vector3(1.5, 1.2, 2), "e:vena_d": Vector3(1.5, 1.2, 2)}], [1.5, {"rueda": Vector3(0, 0, -190), "torso": Vector3(4, 0, 0)}], [2.0, {"rueda": Vector3(0, 0, -300)}], [2.6, {"rueda": Vector3(0, 0, -360)}]]]
		&"manton_viuda": # cierra las alas en un abrazo / las abre y se deja caer sobre el recuerdo
			o["attack_a"] = [1.8, [[0.0, {}], [0.7, {"ala_i": Vector3(0, -30, -40), "ala_d": Vector3(0, 30, 40), "torso": Vector3(8, 0, 0)}], [1.0, {"ala_i": Vector3(20, -60, 10), "ala_d": Vector3(20, 60, -10), "punta_i": Vector3(0, -50, 0), "punta_d": Vector3(0, 50, 0), "torso": Vector3(-16, 0, 0), "capucha": Vector3(-14, 0, 0)}], [1.4, {"ala_i": Vector3(20, -84, 14), "ala_d": Vector3(20, 84, -14), "punta_i": Vector3(0, -60, 0), "punta_d": Vector3(0, 60, 0), "torso": Vector3(-20, 0, 0), "capucha": Vector3(-24, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"p:cuerpo": Vector3(0, 0.16, 0), "ala_i": Vector3(0, 0, -60), "ala_d": Vector3(0, 0, 60), "e:retrato": Vector3(1.6, 1.6, 1.6)}], [1.0, {"p:cuerpo": Vector3(0, 0.3, 0), "ala_i": Vector3(-30, 0, -100), "ala_d": Vector3(-30, 0, 100), "punta_i": Vector3(0, 0, -30), "punta_d": Vector3(0, 0, 30), "capucha": Vector3(20, 0, 0), "e:retrato": Vector3(2.4, 2.4, 2.4)}], [2.2, {"p:cuerpo": Vector3(0, 0.02, 0), "ala_i": Vector3(10, 0, 20), "ala_d": Vector3(10, 0, -20), "torso": Vector3(-20, 0, 0), "capucha": Vector3(-24, 0, 0)}], [3.0, {}]]]
		&"mazo_tierno": # levanta el mazo entero y lo suelta / martillea de memoria y pega dos de más
			hit = "portal"
			o["attack_a"] = [1.8, [[0.0, {}], [0.75, {"brazo": Vector3(76, 0, 0), "cola": Vector3(50, 0, 0), "maza": Vector3(-40, 0, 0), "portal": Vector3(6, 0, 0)}], [1.0, {"brazo": Vector3(-24, 0, 0), "cola": Vector3(-20, 0, 0), "maza": Vector3(-60, 0, 0), "e:maza": Vector3(1.2, 1.2, 0.8), "portal": Vector3(-5, 0, 0), "manecilla_0": Vector3(0, 0, 120)}], [1.3, {"brazo": Vector3(-14, 0, 0), "maza": Vector3(-60, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"brazo": Vector3(50, 0, 0), "cola": Vector3(40, 0, 0), "maza": Vector3(-30, 0, 0)}], [1.0, {"brazo": Vector3(-14, 0, 0), "cola": Vector3(-10, 0, 0), "maza": Vector3(-20, 0, 0)}], [1.3, {"brazo": Vector3(40, 0, 0), "cola": Vector3(30, 0, 0)}], [1.6, {"brazo": Vector3(-14, 0, 0), "cola": Vector3(-10, 0, 0)}], [1.9, {"brazo": Vector3(40, 0, 0), "cola": Vector3(30, 0, 0)}], [2.2, {"brazo": Vector3(-14, 0, 0)}], [2.7, {"brazo": Vector3(60, 0, 0), "cola": Vector3(44, 0, 0)}], [3.2, {}]]]
		&"ovillo_fatuo": # se desenrolla en vuelta de ascuas / escupe la chispa que corre por el cabo
			hit = "bola"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"bola": Vector3(0, 60, 14), "e:brasa": Vector3(1.2, 1.2, 1.2)}], [1.0, {"bola": Vector3(0, -80, -14), "e:brasa": Vector3(1.5, 1.5, 1.5), "aguja_i": Vector3(0, 0, -50), "aguja_d": Vector3(0, 0, 50), "p:andar": Vector3(0, 0.1, 0)}], [1.25, {"bola": Vector3(0, -220, -8), "aguja_i": Vector3(0, 0, -40), "aguja_d": Vector3(0, 0, 40), "p:andar": Vector3(0, 0.08, 0)}], [1.5, {"bola": Vector3(0, -360, 0)}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.7, {"bola": Vector3(26, 0, 0), "e:brasa": Vector3(1.3, 1.3, 1.3), "e:llama_0": Vector3(0.6, 0.5, 0.6)}], [1.0, {"bola": Vector3(-30, 0, 0), "e:brasa": Vector3(1.6, 1.6, 1.6), "e:llama_0": Vector3(1.8, 2.4, 1.8), "e:boca": Vector3(1.2, 4, 1.4), "cabo_0": Vector3(-20, 0, 0)}], [1.7, {"bola": Vector3(-14, 0, 0), "e:llama_0": Vector3(1.3, 1.6, 1.3), "cabo_1": Vector3(0, 40, 0), "cabo_3": Vector3(0, -40, 0)}], [2.4, {}]]]
		&"rata_jabon": # se deja patinar en zigzag / frota el lomo y suelta las pompas
			hit = "cuerpo"
			var inflar := {"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.03, 0), "cabeza": Vector3(-20, 0, 0)}
			for k in 6:
				inflar["e:pompa_%d" % k] = Vector3(2.6, 2.6, 2.6)
				inflar["p:pompa_%d" % k] = Vector3(0, 0.12 + 0.04 * (k % 3), 0)
			o["attack_a"] = [1.3, [[0.0, {}], [0.5, {"cuerpo": Vector3(0, 24, 0), "p:cuerpo": Vector3(0, -0.03, 0.12), "cabeza": Vector3(0, -20, 0)}], [1.0, {"cuerpo": Vector3(0, -34, 10), "p:cuerpo": Vector3(0.1, 0, -0.34), "cabeza": Vector3(0, 24, 0), "cola_0": Vector3(0, 30, 0), "cola_1": Vector3(0, 30, 0), "pata_i1": Vector3(-40, 0, 0), "pata_d1": Vector3(-40, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 0, 12), "cabeza": Vector3(0, 0, -10)}], [0.7, {"cuerpo": Vector3(0, 0, -12), "cabeza": Vector3(0, 0, 10)}], [1.0, inflar], [1.6, {"cuerpo": Vector3(6, 0, 0), "cola_1": Vector3(-20, 0, 0)}], [2.4, {}]]]
		&"sabanon": # talonazo hacia atrás / levanta el pie entero y lo planta con los dedos abiertos
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"muslo_d": Vector3(54, 0, 0), "pierna_d": Vector3(-20, 0, 0), "torso": Vector3(16, 0, 0), "brazo_i": Vector3(0, 0, -40), "brazo_d": Vector3(0, 0, 40)}], [1.0, {"muslo_d": Vector3(-36, 0, 0), "pierna_d": Vector3(-20, 0, 0), "pie_d": Vector3(30, 0, 0), "torso": Vector3(-20, 0, 0), "brazo_i": Vector3(-30, 0, -20), "brazo_d": Vector3(-30, 0, 20)}], [1.6, {}]]]
			var pisa := {"muslo_i": Vector3(20, 0, 0), "torso": Vector3(-16, 0, 0), "brazo_i": Vector3(40, 0, -10), "brazo_d": Vector3(40, 0, 10)}
			for k in 4:
				pisa["e:dedo_i%d" % k] = Vector3(1.5, 1.2, 1.5)
				pisa["p:dedo_i%d" % k] = Vector3(0.03 * (1.5 - k), 0, -0.05)
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"muslo_i": Vector3(70, 0, 0), "pierna_i": Vector3(-30, 0, 0), "torso": Vector3(18, 0, 0), "brazo_i": Vector3(100, 0, -20), "brazo_d": Vector3(100, 0, 20)}], [1.0, pisa], [1.8, {"muslo_i": Vector3(12, 0, 0), "torso": Vector3(-10, 0, 0), "antebrazo_i": Vector3(20, 0, 0), "antebrazo_d": Vector3(20, 0, 0)}], [2.6, {}]]]
		&"sapo_azulete": # lengüetazo / exprime la muñequita y escupe la tintura
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"cuerpo": Vector3(8, 0, 0), "quijada": Vector3(-8, 0, 0), "e:papada": Vector3(1.2, 1.2, 1.2)}], [1.0, {"cuerpo": Vector3(-8, 0, 0), "cabeza": Vector3(14, 0, 0), "quijada": Vector3(-26, 0, 0), "e:lengua": Vector3(1, 1, 5.5), "p:cuerpo": Vector3(0, 0, -0.08)}], [1.15, {"quijada": Vector3(-20, 0, 0), "e:lengua": Vector3(1, 1, 3), "cabeza": Vector3(8, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(14, 0, 0), "e:papada": Vector3(1.5, 1.4, 1.4), "e:muneca": Vector3(1.2, 1.2, 1.2), "ronda": Vector3(0, 80, 0)}], [1.0, {"cuerpo": Vector3(24, 0, 0), "cabeza": Vector3(6, 0, 0), "quijada": Vector3(-34, 0, 0), "e:papada": Vector3(0.8, 0.8, 0.8), "e:muneca": Vector3(1.3, 0.6, 1.3), "p:ronda": Vector3(0, 0.2, 0), "ronda": Vector3(0, 0, 0)}], [1.7, {"cuerpo": Vector3(10, 0, 0), "quijada": Vector3(-14, 0, 0), "ronda": Vector3(0, -90, 0)}], [2.6, {}]]]
		&"sombrero_fieltro": # cae de visera / se da vuelta como un truco y muestra la copa vacía
			hit = "copa"
			var visera := {"copa": Vector3(-30, 0, 0), "p:copa": Vector3(0, -0.03, -0.16), "pluma": Vector3(30, 0, 0), "pata_i0": Vector3(40, 0, 0), "pata_d0": Vector3(40, 0, 0)}
			var abierto := {"copa": Vector3(40, 0, 0), "p:copa": Vector3(0, 0.3, 0.1), "hondo": Vector3(0, 90, 0), "e:hondo": Vector3(1.2, 1, 1.2), "idea_0": Vector3(-50, 0, 0), "idea_1": Vector3(-60, 0, 0), "idea_2": Vector3(-50, 0, 0)}
			for k in 8:
				visera["ala_%d" % k] = Vector3(-24, 0, 0)
				abierto["ala_%d" % k] = Vector3(24, 0, 0)
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"copa": Vector3(22, 0, 0), "p:copa": Vector3(0, 0.12, 0.08)}], [1.0, visera], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"copa": Vector3(0, 60, 0), "p:copa": Vector3(0, 0.08, 0)}], [1.0, abierto], [1.5, {"copa": Vector3(20, 120, 0), "p:copa": Vector3(0, 0.2, 0), "hondo": Vector3(0, 200, 0)}], [2.1, {"copa": Vector3(10, 250, 0), "p:copa": Vector3(0, 0.12, 0), "hondo": Vector3(0, 320, 0)}], [2.8, {"copa": Vector3(0, 360, 0), "hondo": Vector3(0, 360, 0)}]]]
		&"tijereta_lana": # la tijera pasa por encima y pellizca / abre las hojas de par en par y corta el camino
			hit = "torax"
			var pellizco := {"torax": Vector3(-6, 0, 0), "cabeza": Vector3(16, 0, 0), "hoja_i": Vector3(0, -10, 0), "hoja_d": Vector3(0, 10, 0)}
			var corte := {"torax": Vector3(6, 0, 0), "hoja_i": Vector3(0, 40, 0), "hoja_d": Vector3(0, -40, 0), "antena_i": Vector3(-20, 0, 0), "antena_d": Vector3(-20, 0, 0)}
			for k in 4:
				pellizco["abdomen_%d" % k] = Vector3(-26, 0, 0)
				corte["abdomen_%d" % k] = Vector3(-14, 0, 0)
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"abdomen_0": Vector3(12, 0, 0), "abdomen_2": Vector3(16, 0, 0), "hoja_i": Vector3(0, 34, 0), "hoja_d": Vector3(0, -34, 0)}], [1.0, pellizco], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.7, {"abdomen_0": Vector3(0, 20, 0), "hoja_i": Vector3(0, 20, 0), "hoja_d": Vector3(0, -20, 0)}], [1.0, corte], [1.4, {"abdomen_1": Vector3(-14, 0, 0), "abdomen_3": Vector3(-14, 0, 0), "hoja_i": Vector3(0, 14, 0), "hoja_d": Vector3(0, -14, 0)}], [1.8, {"abdomen_1": Vector3(-14, 0, 0), "hoja_i": Vector3(0, -12, 0), "hoja_d": Vector3(0, 12, 0)}], [2.4, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

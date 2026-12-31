extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Los veinte bichos de Punta de Rieles (Ciudad de las Agujas). La Línea Cero pasa cada noche sin frenar y en cada vuelta se le cae
## algo: lo que cae al costado de la vía aprende a caminar. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"hierro": ["hierro", "43474c", 0.5, 2.4, 1.0, 0.85], "herrumbre": ["hierro", "8c4c2c", 0.85, 2.6, 1.0, 0.35],
	"acero": ["hierro", "b4bdc4", 0.25, 2.4, 1.0, 0.9], "laton": ["bronce", "d6a548", 0.3, 2.0, 1.0, 0.9],
	"verde": ["hierro", "2f6b50", 0.4, 1.8, 1.0, 0.2], "crema": ["hierro", "efe2bc", 0.4, 1.8, 1.0, 0.1],
	"rojo": ["hierro", "b43a30", 0.4, 2.0, 1.0, 0.2], "azul": ["hierro", "2f5486", 0.4, 2.0, 1.0, 0.2],
	"blanco": ["hierro", "eceae2", 0.45, 2.0, 1.0, 0.1], "amarillo": ["hierro", "e6b22e", 0.4, 2.0, 1.0, 0.1],
	"roble": ["madera_viga", "74502f", 0.75, 2.0, 1.0, 0.0], "pino": ["madera_tabla", "c0935a", 0.7, 2.0, 1.0, 0.0],
	"creosota": ["madera_viga", "3d322a", 0.9, 2.0, 1.0, 0.0], "veta": ["madera_tabla", "a88256", 0.8, 2.6, 1.0, 0.0],
	"piedra": ["piedra_partida", "9a958c", 0.95, 2.0, 1.0, 0.0], "arena": ["arena_cristal", "e2c98e", 0.95, 2.2, 1.0, 0.0],
	"vidrio": ["cristal", "a8d4dc", 0.08, 1.4, 0.55, 0.0], "hueco": ["tela", "0d0e12", 1.0, 2.0, 1.0, 0.0],
	"goma": ["cuero", "22211f", 0.7, 2.4, 1.0, 0.0], "cuero": ["cuero", "84532f", 0.55, 2.2, 1.0, 0.0],
	"cuero_rojo": ["cuero", "9c3a34", 0.55, 2.2, 1.0, 0.0], "cuero_verde": ["cuero", "4c6a48", 0.55, 2.2, 1.0, 0.0],
	"zorro": ["pelaje", "c8682a", 0.9, 2.6, 1.0, 0.0], "zorro_claro": ["pelaje", "f2e2c8", 0.9, 2.6, 1.0, 0.0],
	"lana": ["pelaje", "d8d0c0", 1.0, 1.6, 1.0, 0.0], "mono": ["pelaje", "6a4a34", 0.9, 2.6, 1.0, 0.0],
	"cara": ["cuero", "d2a282", 0.6, 2.4, 1.0, 0.0], "cuerno": ["colmillo", "dccba2", 0.4, 2.2, 1.0, 0.0],
	"pluma": ["plumas", "eeeae0", 0.85, 2.2, 1.0, 0.0], "pluma_osc": ["plumas", "2e3440", 0.8, 2.2, 1.0, 0.0],
	"pavo": ["plumas", "4a3a34", 0.8, 2.4, 1.0, 0.0], "moco": ["piel_bicho", "d23c3c", 0.4, 3.0, 1.0, 0.0],
	"pico": ["colmillo", "e8943a", 0.35, 2.4, 1.0, 0.0], "bolsa": ["cuero", "e8b070", 0.5, 2.0, 1.0, 0.0],
	"rosa": ["tela", "e8a8a8", 0.9, 2.4, 1.0, 0.0], "celeste": ["tela", "9cc8dc", 0.9, 2.4, 1.0, 0.0],
	"papel": ["tela", "f0e2b4", 0.9, 2.4, 1.0, 0.0], "tinta": ["tela", "23283a", 0.8, 2.0, 1.0, 0.0],
	"pano": ["tela", "2c3a58", 0.9, 2.2, 1.0, 0.0], "gorro": ["tela", "7a88b8", 0.95, 2.4, 1.0, 0.0],
	"rino": ["piel_bicho", "6e6a68", 0.75, 1.8, 1.0, 0.0], "elefante": ["piel_bicho", "8a8480", 0.8, 1.6, 1.0, 0.0],
	"escama": ["piel_bicho", "4c5e3c", 0.5, 2.0, 1.0, 0.0], "panza": ["piel_bicho", "b8ac7c", 0.6, 2.0, 1.0, 0.0],
	"grillo": ["piel_bicho", "2c3a30", 0.25, 2.4, 1.0, 0.0], "mantis": ["piel_bicho", "5c8a6a", 0.3, 2.4, 1.0, 0.0],
	"diente": ["colmillo", "f2ead2", 0.3, 3.0, 1.0, 0.0], "lengua": ["piel_bicho", "c04a5a", 0.35, 2.4, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe27a", 4.0], "ojo_rojo": ["ff4a3c", 3.8], "ojo_verde": ["5cf09a", 3.4], "ventana": ["ffd48a", 1.5], "chispa": ["9cd8ff", 4.2],
	"corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"pelicano_equipaje"]
const RASTREROS: Array[StringName] = [&"durmiente_sonambulo", &"vibora_cambio", &"bicho_bolita", &"riel_encabritado", &"yacare_pinza", &"zorra_manivela"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "rieles_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"zorra_manivela": _zorra(l)
		&"durmiente_sonambulo": _durmiente(l)
		&"vibora_cambio": _vibora(l)
		&"carnero_tope": _carnero(l)
		&"ciguena_trole": _ciguena(l)
		&"mantis_pantografo": _mantis(l)
		&"pavo_boletos": _pavo(l)
		&"inspector_linterna": _inspector(l)
		&"semaforo_zancudo": _semaforo(l)
		&"rino_quitapiedras": _rino(l)
		&"tranvia_cachorro": _cachorro(l)
		&"bicho_bolita": _bolita(l)
		&"grillo_timbre": _grillo(l)
		&"banco_espera": _banco(l)
		&"elefante_arenero": _elefante(l)
		&"riel_encabritado": _encabritado(l)
		&"mono_pasamanos": _mono(l)
		&"pelicano_equipaje": _pelicano(l)
		&"jirafa_barrera": _jirafa(l)
		&"yacare_pinza": _yacare(l)

## Una rueda de tranvía en `n`: llanta, pestaña y rayos, para que se vea girar.
static func _rueda(l: Array, n: String, p: String, at: Vector3, r: float, mat := "hierro") -> void:
	_q(l, n, p, at, NULO, "cono", [r, r, 0.09, 18], mat, NULO, Vector3(0, 0, 90))
	_q(l, n + "_borde", n, Vector3(0.0, 0, 0), NULO, "toro", [r * 0.72, r * 1.0], "acero", NULO, Vector3(0, 0, 90), Vector3(1, 0.9, 1))
	_q(l, n + "_rayo", n, NULO, NULO, "caja", [0.12, r * 1.5, 0.07], "herrumbre")
	_q(l, n + "_rayo2", n, NULO, NULO, "caja", [0.12, 0.07, r * 1.5], "herrumbre")

## Zorra, de las dos clases: la de cuatro ruedas que se empuja a mano, y la otra. Se da manija sola y no llega nunca.
static func _zorra(l: Array) -> void:
	_q(l, "chasis", "raiz", Vector3(0, 0.46, 0), NULO, "caja", [0.96, 0.12, 1.5], "roble")
	_q(l, "larguero_*", "chasis", Vector3(0.4, -0.1, 0), NULO, "caja", [0.1, 0.12, 1.62], "hierro")
	for k in 2:
		_q(l, "eje_%d" % k, "chasis", Vector3(0, -0.18, -0.48 + 0.96 * k), NULO, "cono", [0.035, 0.035, 1.1, 8], "acero", NULO, Vector3(0, 0, 90))
		_rueda(l, "rueda_*%d" % k, "chasis", Vector3(0.53, -0.18, -0.48 + 0.96 * k), 0.28)
	for k in 3:
		_q(l, "tablon_%d" % k, "chasis", Vector3(0, 0.07, -0.46 + 0.46 * k), Vector3(0, 2.0 - 2.0 * k, 0), "caja", [1.02, 0.05, 0.4], "pino")
	_q(l, "torre", "chasis", Vector3(0, 0.08, 0.12), NULO, "prisma", [0.5, 0.86, 0.3], "hierro", Vector3(0, 0.42, 0))
	_q(l, "balancin", "torre", Vector3(0, 0.8, 0), Vector3(10, 0, 0), "caja", [0.09, 0.09, 1.3], "herrumbre")
	_q(l, "perno", "balancin", NULO, NULO, "cono", [0.08, 0.08, 0.24, 10], "laton", NULO, Vector3(0, 0, 90))
	for k in 2:
		_q(l, "manija_%d" % k, "balancin", Vector3(0, 0.02, -0.62 + 1.24 * k), NULO, "cono", [0.035, 0.035, 0.66, 8], "roble", NULO, Vector3(0, 0, 90))
	_q(l, "biela", "torre", Vector3(0.16, 0.1, -0.02), Vector3(-14, 0, 0), "caja", [0.05, 0.6, 0.05], "acero", Vector3(0, 0.3, 0))
	_q(l, "pecho", "chasis", Vector3(0, 0.34, -0.56), Vector3(14, 0, 0), "esfera", [0.3, 0.6], "zorro", NULO, NULO, Vector3(0.95, 1, 1.15))
	_q(l, "pechera", "pecho", Vector3(0, -0.04, -0.2), NULO, "esfera", [0.2, 0.42], "zorro_claro")
	_q(l, "cuello", "pecho", Vector3(0, 0.2, -0.12), Vector3(-24, 0, 0), "cono", [0.2, 0.14, 0.36, 12], "zorro", Vector3(0, 0.12, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.34, -0.02), Vector3(20, 0, 0), "esfera", [0.21, 0.36], "zorro", NULO, NULO, Vector3(1.05, 1, 1))
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.14), NULO, "cono", [0.12, 0.035, 0.34, 10], "zorro_claro", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.01, -0.31), NULO, "esfera", [0.045], "goma")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.11, -0.12), Vector3(-6, 0, 0), "caja", [0.1, 0.035, 0.24], "zorro_claro", Vector3(0, 0, -0.1))
	_q(l, "mejilla_*", "cabeza", Vector3(0.15, -0.06, -0.02), Vector3(0, 0, -36), "cono", [0.09, 0.01, 0.2, 7], "zorro_claro", Vector3(0.04, 0, 0), Vector3(0, 0, -90))
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.13, 0.0), Vector3(0, 0, -16), "prisma", [0.15, 0.24, 0.06], "zorro", Vector3(0, 0.09, 0))
	_q(l, "punta_*", "oreja_*", Vector3(0, 0.16, 0), NULO, "prisma", [0.075, 0.12, 0.07], "goma")
	_q(l, "ojo_*", "cabeza", Vector3(0.095, 0.03, -0.17), Vector3(0, 0, 14), "caja", [0.075, 0.03, 0.04], "ojo")
	_tramo(l, "pata_*0", "pecho", Vector3(0.2, -0.1, -0.12), Vector3(22, 0, 4), 0.34, 0.09, 0.06, "zorro")
	_q(l, "guante_*", "pata_*0", Vector3(0, -0.34, 0), NULO, "esfera", [0.08, 0.12], "goma")
	_q(l, "cola_0", "chasis", Vector3(0, 0.12, 0.64), Vector3(38, 0, 0), "cono", [0.07, 0.15, 0.36, 10], "zorro", Vector3(0, 0.16, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.32, 0), Vector3(-18, 0, 0), "cono", [0.15, 0.17, 0.32, 10], "zorro", Vector3(0, 0.14, 0))
	_q(l, "cola_2", "cola_1", Vector3(0, 0.28, 0), Vector3(-24, 0, 0), "cono", [0.17, 0.01, 0.4, 10], "zorro_claro", Vector3(0, 0.18, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.33, 0), 0.15)


## Un durmiente de quebracho con gorro de dormir. Cuando pasa el tranvía se levanta, camina hasta la otra vía y se acuesta de nuevo.
static func _durmiente(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "caja", [0.62, 1.7, 0.36], "creosota", Vector3(0, 0.6, 0))
	for k in 3:
		_q(l, "veta_%d" % k, "cuerpo", Vector3(-0.18 + 0.18 * k, 0.4 + 0.1 * k, -0.18), Vector3(0, 0, 2.0 * k - 2.0), "caja", [0.05, 1.0 + 0.2 * (k % 2), 0.02], "veta")
	_q(l, "corte", "cuerpo", Vector3(0, 1.45, 0), NULO, "caja", [0.58, 0.03, 0.32], "veta")
	_q(l, "zuncho_0", "cuerpo", Vector3(0, -0.06, 0), NULO, "caja", [0.68, 0.09, 0.42], "herrumbre")
	_q(l, "zuncho_1", "cuerpo", Vector3(0, 1.3, 0), NULO, "caja", [0.68, 0.09, 0.42], "herrumbre")
	_q(l, "placa_*", "cuerpo", Vector3(0.31, 0.62, 0), NULO, "caja", [0.05, 0.36, 0.3], "hierro")
	for k in 2:
		_q(l, "clavo_*%d" % k, "placa_*", Vector3(0.03, -0.1 + 0.2 * k, -0.07 + 0.14 * k), Vector3(0, 0, 90), "cono", [0.03, 0.045, 0.1, 7], "acero", Vector3(0, -0.02, 0))
	_q(l, "parpado_*", "cuerpo", Vector3(0.14, 0.98, -0.19), Vector3(-10, 0, 0), "caja", [0.2, 0.1, 0.07], "veta")
	_q(l, "ojo_*", "cuerpo", Vector3(0.14, 0.92, -0.185), NULO, "caja", [0.14, 0.03, 0.05], "ojo")
	_q(l, "boca", "cuerpo", Vector3(0, 0.62, -0.18), NULO, "esfera", [0.11, 0.2], "hueco", NULO, NULO, Vector3(1.1, 1, 0.3))
	_q(l, "labio", "boca", Vector3(0, -0.1, -0.02), NULO, "caja", [0.24, 0.05, 0.06], "veta")
	_q(l, "gorro_0", "cuerpo", Vector3(0, 1.43, 0), Vector3(0, 0, 8), "cono", [0.34, 0.24, 0.26, 12], "gorro", Vector3(0, 0.12, 0), NULO, Vector3(1, 1, 0.75))
	_q(l, "vuelta", "gorro_0", Vector3(0, 0.02, 0), NULO, "toro", [0.27, 0.38], "blanco", NULO, NULO, Vector3(1, 1, 0.75))
	_q(l, "gorro_1", "gorro_0", Vector3(0, 0.23, 0), Vector3(0, 0, 40), "cono", [0.23, 0.13, 0.3, 10], "gorro", Vector3(0, 0.13, 0), NULO, Vector3(1, 1, 0.8))
	_q(l, "gorro_2", "gorro_1", Vector3(0, 0.26, 0), Vector3(0, 0, 56), "cono", [0.13, 0.04, 0.32, 9], "gorro", Vector3(0, 0.14, 0))
	_q(l, "pompon", "gorro_2", Vector3(0, 0.32, 0), NULO, "esfera", [0.09], "blanco")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.33, 0.96, -0.02), Vector3(76, 0, 8), 0.42, 0.07, 0.055, "veta")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.4, 0), Vector3(8, 0, 0), 0.36, 0.055, 0.045, "veta")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.38, 0), NULO, "caja", [0.11, 0.12, 0.05], "creosota")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.17, -0.22, 0), NULO, 0.34, 0.11, 0.08, "creosota")
	_q(l, "pantufla_*", "pata_*0", Vector3(0, -0.34, -0.06), NULO, "esfera", [0.12, 0.12], "gorro", NULO, NULO, Vector3(0.9, 1, 1.6))
	_q(l, "borla_*", "pantufla_*", Vector3(0, 0.05, -0.13), NULO, "esfera", [0.045], "blanco")
	Salon._corona(l, "gorro_0", Vector3(0, 0.5, 0), 0.2)


## La víbora de los cambios: el cuerpo es de riel y la lengua, de agujas. Donde se tira a dormir, alguien descarrila.
static func _vibora(l: Array) -> void:
	_q(l, "cuello_0", "raiz", Vector3(0, 0.13, -0.1), Vector3(-34, 0, 0), "cono", [0.15, 0.13, 0.44, 10], "hierro", Vector3(0, 0.18, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.38, 0), Vector3(14, 0, 0), "cono", [0.13, 0.12, 0.42, 10], "acero", Vector3(0, 0.18, 0))
	_q(l, "cuello_2", "cuello_1", Vector3(0, 0.37, 0), Vector3(12, 0, 0), "cono", [0.12, 0.12, 0.36, 10], "hierro", Vector3(0, 0.15, 0))
	_q(l, "collar", "cuello_2", Vector3(0, 0.12, 0), NULO, "toro", [0.1, 0.17], "rojo")
	_q(l, "cabeza", "cuello_2", Vector3(0, 0.34, -0.04), Vector3(4, 0, 0), "esfera", [0.2, 0.24], "hierro", Vector3(0, 0, -0.08), NULO, Vector3(1.05, 1, 1.5))
	_q(l, "ceja_*", "cabeza", Vector3(0.12, 0.09, -0.14), Vector3(0, 0, -20), "caja", [0.12, 0.05, 0.26], "herrumbre")
	_q(l, "ojo_*", "cabeza", Vector3(0.15, 0.04, -0.2), NULO, "esfera", [0.05], "ojo_verde")
	_q(l, "colmillo_*", "cabeza", Vector3(0.08, -0.05, -0.3), Vector3(10, 0, 0), "cono", [0.008, 0.028, 0.18, 7], "diente", Vector3(0, -0.08, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.09, -0.02), Vector3(-14, 0, 0), "caja", [0.2, 0.05, 0.34], "herrumbre", Vector3(0, 0, -0.15))
	_q(l, "lengua", "cabeza", Vector3(0, -0.07, -0.2), NULO, "caja", [0.05, 0.025, 0.3], "acero", Vector3(0, 0, -0.14))
	_q(l, "aguja_*", "lengua", Vector3(0.0, 0, -0.27), Vector3(0, -22, 0), "caja", [0.035, 0.03, 0.34], "acero", Vector3(0, 0, -0.16))
	_q(l, "farol_poste", "cabeza", Vector3(0, 0.1, 0.02), Vector3(6, 0, 0), "cono", [0.025, 0.025, 0.3, 7], "hierro", Vector3(0, 0.14, 0))
	_q(l, "farol", "farol_poste", Vector3(0, 0.32, 0), NULO, "caja", [0.16, 0.16, 0.16], "hierro")
	_q(l, "luz_verde", "farol", Vector3(0, 0, -0.075), NULO, "cono", [0.05, 0.05, 0.05, 10], "ojo_verde", NULO, Vector3(90, 0, 0))
	_q(l, "luz_roja", "farol", Vector3(0.075, 0, 0), NULO, "cono", [0.05, 0.05, 0.05, 10], "ojo_rojo", NULO, Vector3(0, 0, 90))
	for k in 6: # riel: hongo, alma y patín
		_q(l, "cola_%d" % k, "raiz" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.13, -0.06) if k == 0 else Vector3(0, 0, 0.36), Vector3(0, -30.0 if k % 4 < 2 else 34.0, 0), "caja", [0.13 - 0.012 * k, 0.09, 0.4], "acero", Vector3(0, 0.06, 0.18))
		_q(l, "patin_%d" % k, "cola_%d" % k, Vector3(0, -0.06, 0.18), NULO, "caja", [0.25 - 0.02 * k, 0.14, 0.36], "herrumbre")
	_q(l, "contrapeso", "cola_5", Vector3(0, 0.04, 0.36), Vector3(-30, 0, 0), "cono", [0.12, 0.12, 0.2, 14], "rojo", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.5, 0.02), 0.13)


## Los carneros de la playa de maniobras. Les sacaron los cuernos para ponerles topes, y les quedaron las ganas.
static func _carnero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0.08), NULO, "esfera", [0.44, 0.8], "lana", NULO, NULO, Vector3(0.95, 1, 1.45))
	for k in 4:
		_q(l, "rulo_*%d" % k, "cuerpo", Vector3(0.28, 0.2 - 0.12 * (k % 2), -0.42 + 0.28 * k), NULO, "esfera", [0.17, 0.3], "lana")
	_q(l, "grupa", "cuerpo", Vector3(0, 0.08, 0.5), NULO, "esfera", [0.27, 0.46], "lana")
	_q(l, "cola", "grupa", Vector3(0, 0.06, 0.22), Vector3(40, 0, 0), "esfera", [0.09, 0.22], "lana", Vector3(0, -0.06, 0.02))
	_q(l, "arnes", "cuerpo", Vector3(0, 0, -0.18), NULO, "toro", [0.41, 0.5], "cuero", NULO, Vector3(90, 0, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.48), Vector3(-52, 0, 0), "cono", [0.27, 0.19, 0.42, 12], "lana", Vector3(0, 0.16, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.36, -0.02), Vector3(40, 0, 0), "esfera", [0.2, 0.36], "cuerno", Vector3(0, 0, -0.06), NULO, Vector3(0.9, 1, 1.3))
	_q(l, "hocico", "cabeza", Vector3(0, -0.1, -0.28), Vector3(-16, 0, 0), "caja", [0.2, 0.17, 0.22], "goma")
	_q(l, "ojo_*", "cabeza", Vector3(0.155, 0.02, -0.18), NULO, "esfera", [0.045], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.17, 0.02, 0.02), Vector3(0, 0, -20), "esfera", [0.06, 0.24], "lana", Vector3(0.09, 0, 0), Vector3(0, 0, 90))
	_q(l, "yugo", "cabeza", Vector3(0, 0.17, -0.1), NULO, "caja", [0.82, 0.13, 0.13], "rojo")
	_q(l, "resorte_*", "yugo", Vector3(0.33, 0, -0.06), NULO, "cono", [0.07, 0.07, 0.3, 10], "acero", Vector3(0, 0, -0.14), Vector3(90, 0, 0))
	for k in 2:
		_q(l, "espira_*%d" % k, "resorte_*", Vector3(0, 0, -0.08 - 0.1 * k), NULO, "toro", [0.06, 0.1], "herrumbre", NULO, Vector3(90, 0, 0))
	_q(l, "tope_*", "resorte_*", Vector3(0, 0, -0.29), NULO, "cono", [0.19, 0.16, 0.07, 18], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "cara_tope_*", "tope_*", Vector3(0, 0, -0.03), NULO, "esfera", [0.15, 0.08], "acero", NULO, Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.23, -0.2, -0.36 + 0.78 * k), Vector3(4 - 8 * k, 0, 0), 0.36, 0.11, 0.07, "lana")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.34, 0), Vector3(-4 + 8 * k, 0, 0), 0.27, 0.06, 0.05, "goma")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.26, -0.02), NULO, "caja", [0.13, 0.1, 0.17], "hierro")
	Salon._corona(l, "cabeza", Vector3(0, 0.42, -0.04), 0.16)


## Cigüeña de línea aérea. Lleva el trole en la espalda, enganchado a un cable que ya no está, y no trae chicos: trae corriente.
static func _ciguena(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.32, 0.05), Vector3(8, 0, 0), "esfera", [0.29, 0.52], "pluma", NULO, NULO, Vector3(0.95, 1, 1.6))
	_q(l, "cola", "cuerpo", Vector3(0, 0.02, 0.4), Vector3(-14, 0, 0), "prisma", [0.34, 0.4, 0.07], "pluma_osc", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.24, 0.1, -0.12), Vector3(0, 0, -10), "caja", [0.07, 0.36, 0.66], "pluma", Vector3(0.03, -0.12, 0.2))
	for k in 3:
		_q(l, "remera_*%d" % k, "ala_*", Vector3(0.035, -0.24 + 0.07 * k, 0.5), Vector3(8 * k, 0, 0), "caja", [0.05, 0.075, 0.42], "pluma_osc", Vector3(0, 0, 0.1))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.12, -0.36), Vector3(-30, 0, 0), "cono", [0.12, 0.075, 0.38, 10], "pluma", Vector3(0, 0.16, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.34, 0), Vector3(30, 0, 0), "cono", [0.075, 0.065, 0.38, 10], "pluma", Vector3(0, 0.16, 0))
	_q(l, "aislador", "cuello_1", Vector3(0, 0.1, 0), NULO, "toro", [0.05, 0.12], "blanco")
	_q(l, "cabeza", "cuello_1", Vector3(0, 0.38, -0.02), Vector3(-12, 0, 0), "esfera", [0.12, 0.22], "pluma", NULO, NULO, Vector3(0.95, 1, 1.15))
	_q(l, "pico", "cabeza", Vector3(0, 0.01, -0.1), NULO, "cono", [0.045, 0.01, 0.62, 8], "rojo", Vector3(0, 0, -0.29), Vector3(-90, 0, 0))
	_q(l, "pico_bajo", "cabeza", Vector3(0, -0.035, -0.08), Vector3(-3, 0, 0), "cono", [0.035, 0.008, 0.56, 8], "rojo", Vector3(0, 0, -0.27), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.03, -0.07), NULO, "esfera", [0.032], "chispa")
	_q(l, "base_trole", "cuerpo", Vector3(0, 0.24, 0.08), NULO, "caja", [0.2, 0.12, 0.26], "hierro")
	_q(l, "resorte", "base_trole", Vector3(0, 0.08, -0.08), Vector3(-30, 0, 0), "cono", [0.035, 0.035, 0.2, 8], "acero", Vector3(0, 0.06, 0))
	_q(l, "trole", "base_trole", Vector3(0, 0.06, 0.02), Vector3(48, 0, 0), "cono", [0.035, 0.02, 1.25, 8], "herrumbre", Vector3(0, 0.6, 0))
	_q(l, "horquilla", "trole", Vector3(0, 1.2, 0), Vector3(-48, 0, 0), "caja", [0.14, 0.1, 0.06], "laton")
	_q(l, "ruedita", "horquilla", Vector3(0, 0.08, 0), NULO, "toro", [0.03, 0.085], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "chispa", "ruedita", Vector3(0, 0.09, 0), NULO, "esfera", [0.05], "chispa")
	_q(l, "soga", "trole", Vector3(0, 1.05, 0.02), Vector3(-44, 0, 0), "cono", [0.012, 0.012, 0.7, 6], "papel", Vector3(0, -0.34, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.12, -0.2, 0.04), Vector3(-6, 0, 0), 0.52, 0.06, 0.035, "rojo")
	_q(l, "rodilla_*", "pata_*0", Vector3(0, -0.52, 0), NULO, "esfera", [0.05], "laton")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.52, 0), Vector3(-2, 0, 0), 0.58, 0.035, 0.03, "rojo")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.565, -0.02), Vector3(0, -34 + 34 * k, 0), "caja", [0.04, 0.035, 0.24], "rojo", Vector3(0, 0, -0.1))
	Salon._corona(l, "cabeza", Vector3(0, 0.24, 0), 0.12)


## Una mantis con pantógrafo por brazos. Reza estirando los rombos hasta el cable, y el cable nunca la escucha.
static func _mantis(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.92, 0.12), Vector3(6, 0, 0), "esfera", [0.19, 0.4], "mantis", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "abdomen_0", "cuerpo", Vector3(0, 0.02, 0.18), Vector3(6, 0, 0), "esfera", [0.2, 0.36], "mantis", Vector3(0, 0, 0.24), NULO, Vector3(1, 1, 1.6))
	_q(l, "abdomen_1", "abdomen_0", Vector3(0, 0, 0.5), Vector3(12, 0, 0), "cono", [0.15, 0.03, 0.44, 10], "mantis", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "elitro_*", "cuerpo", Vector3(0.09, 0.17, 0.02), Vector3(4, 6, -16), "caja", [0.2, 0.03, 0.98], "verde", Vector3(0.02, 0, 0.44))
	_q(l, "filete_*", "elitro_*", Vector3(0.02, 0.018, 0.44), NULO, "caja", [0.04, 0.01, 0.9], "crema")
	_q(l, "torax", "cuerpo", Vector3(0, 0.06, -0.16), Vector3(-26, 0, 0), "cono", [0.13, 0.08, 0.62, 10], "mantis", Vector3(0, 0.26, 0))
	_q(l, "cabeza", "torax", Vector3(0, 0.6, -0.03), Vector3(22, 0, 0), "prisma", [0.4, 0.26, 0.17], "mantis", NULO, Vector3(0, 0, 180))
	_q(l, "ojo_*", "cabeza", Vector3(0.17, 0.08, -0.03), NULO, "esfera", [0.085, 0.15], "ojo_verde")
	_q(l, "palpo_*", "cabeza", Vector3(0.03, -0.12, -0.05), Vector3(14, 0, 8), "cono", [0.008, 0.02, 0.12, 6], "acero", Vector3(0, -0.04, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.06, 0.11, -0.04), Vector3(-26, 0, -18), "cono", [0.014, 0.004, 0.5, 6], "laton", Vector3(0, 0.24, 0))
	_tramo(l, "brazo_*", "torax", Vector3(0.1, 0.42, -0.05), Vector3(74, -14, 0), 0.44, 0.05, 0.04, "hierro")
	_q(l, "codo_*", "brazo_*", Vector3(0, -0.43, 0), NULO, "cono", [0.055, 0.055, 0.12, 10], "laton", NULO, Vector3(0, 0, 90))
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.43, 0), Vector3(96, 0, 0), 0.5, 0.045, 0.035, "hierro")
	_q(l, "cruz_*", "antebrazo_*", Vector3(0, -0.26, 0), Vector3(48, 0, 0), "caja", [0.03, 0.44, 0.04], "acero")
	_q(l, "patin_*", "antebrazo_*", Vector3(0, -0.5, 0), Vector3(-110, 0, 0), "caja", [0.07, 0.62, 0.05], "acero", Vector3(0, -0.2, 0))
	for k in 3:
		_q(l, "diente_*%d" % k, "patin_*", Vector3(0, -0.02 - 0.16 * k, 0.02), Vector3(20, 0, 0), "cono", [0.025, 0.004, 0.13, 6], "laton", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	Salon._zanca(l, 0, Vector3(0.12, -0.04, -0.1), 34, 34, 0.56, 1.37, 0.035, "mantis")
	Salon._zanca(l, 1, Vector3(0.12, -0.04, 0.16), -42, 34, 0.56, 1.37, 0.035, "mantis")
	Salon._corona(l, "cabeza", Vector3(0, 0.36, 0), 0.14)


## Pavo real de boletería. En la cola lleva un talonario entero, y ningún boleto dice hasta dónde.
static func _pavo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.78, 0), Vector3(10, 0, 0), "esfera", [0.32, 0.58], "pavo", NULO, NULO, Vector3(0.95, 1, 1.35))
	_q(l, "buche", "cuerpo", Vector3(0, 0.06, -0.26), NULO, "esfera", [0.22, 0.44], "azul")
	_q(l, "ala_*", "cuerpo", Vector3(0.27, 0.06, -0.12), Vector3(0, 6, -8), "esfera", [0.2, 0.36], "pavo", Vector3(0.02, -0.06, 0.16), NULO, Vector3(0.4, 1, 1.6))
	_q(l, "cuello", "buche", Vector3(0, 0.1, -0.06), Vector3(-8, 0, 0), "cono", [0.13, 0.07, 0.5, 10], "azul", Vector3(0, 0.24, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.52, -0.02), Vector3(4, 0, 0), "esfera", [0.115, 0.2], "azul")
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.09), Vector3(-10, 0, 0), "cono", [0.045, 0.006, 0.19, 7], "pico", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "moco", "cabeza", Vector3(0, -0.06, -0.09), Vector3(8, 0, 0), "cono", [0.035, 0.02, 0.2, 7], "moco", Vector3(0, -0.08, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.085, 0.025, -0.05), NULO, "esfera", [0.028], "ojo")
	_q(l, "gorra", "cabeza", Vector3(0, 0.09, 0), Vector3(-6, 0, 0), "cono", [0.11, 0.135, 0.09, 14], "pano", Vector3(0, 0.03, 0))
	_q(l, "visera", "gorra", Vector3(0, 0.0, -0.1), Vector3(-12, 0, 0), "caja", [0.17, 0.02, 0.1], "goma", Vector3(0, 0, -0.03))
	_q(l, "chapa", "gorra", Vector3(0, 0.045, -0.12), NULO, "caja", [0.07, 0.05, 0.02], "laton")
	_q(l, "abanico", "cuerpo", Vector3(0, 0.12, 0.34), Vector3(-6, 0, 0), "esfera", [0.13, 0.2], "pavo")
	for k in 9: # el talonario, abierto en rueda
		var g := -72.0 + 18.0 * k
		_q(l, "boleto_%d" % k, "abanico", Vector3(0, 0, 0.0 + 0.012 * (k % 2)), Vector3(0, 0, g), "caja", [0.2, 0.9, 0.018], ["rosa", "papel", "celeste"][k % 3], Vector3(0, 0.55, 0))
		_q(l, "numero_%d" % k, "boleto_%d" % k, Vector3(0, 0.78, -0.014), NULO, "caja", [0.12, 0.07, 0.012], "tinta")
	for k in 4:
		_q(l, "picado_%d" % k, "boleto_%d" % (1 + 2 * k), Vector3(0, 0.6, -0.012), NULO, "cono", [0.035, 0.035, 0.014, 10], "hueco", NULO, Vector3(90, 0, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.13, -0.2, 0.0), Vector3(0, 0, 0), 0.26, 0.085, 0.05, "pavo")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.24, 0), Vector3(-10, 0, 0), 0.33, 0.03, 0.025, "pico")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.315, 0), Vector3(0, -30 + 30 * k, 0), "caja", [0.035, 0.03, 0.2], "pico", Vector3(0, 0, -0.08))
	Salon._corona(l, "gorra", Vector3(0, 0.2, 0), 0.12)


## El uniforme del último inspector. Adentro no hay nadie: hay una linterna, y la linterna quiere ver los boletos.
static func _inspector(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.94, 0), NULO, "caja", [0.4, 0.16, 0.26], "pano")
	_q(l, "saco", "cadera", Vector3(0, 0.02, 0), Vector3(-3, 0, 0), "cono", [0.3, 0.22, 0.78, 12], "pano", Vector3(0, 0.3, 0), NULO, Vector3(1, 1, 0.72))
	_q(l, "faldon", "cadera", Vector3(0, -0.02, 0.06), Vector3(6, 0, 0), "cono", [0.36, 0.27, 0.42, 12], "pano", Vector3(0, -0.14, 0), NULO, Vector3(1, 1, 0.7))
	for k in 3:
		_q(l, "boton_%d" % k, "saco", Vector3(0, 0.12 + 0.18 * k, -0.205 + 0.014 * k), NULO, "esfera", [0.03], "laton")
	_q(l, "bandolera", "saco", Vector3(0, 0.3, 0), Vector3(0, 0, 38), "toro", [0.27, 0.32], "cuero", NULO, Vector3(90, 0, 0), Vector3(0.95, 0.7, 1.05))
	_q(l, "cartera", "cadera", Vector3(-0.32, -0.02, -0.02), Vector3(0, 0, -6), "caja", [0.12, 0.26, 0.28], "cuero")
	_q(l, "rollo", "cartera", Vector3(-0.01, 0.13, 0), NULO, "cono", [0.07, 0.07, 0.1, 12], "rosa", Vector3(0, 0.02, 0), Vector3(90, 0, 0))
	_q(l, "tira", "rollo", Vector3(-0.07, 0, 0), Vector3(0, 0, -8), "caja", [0.012, 0.42, 0.08], "rosa", Vector3(0, -0.2, 0))
	_q(l, "cuello", "saco", Vector3(0, 0.67, 0), NULO, "toro", [0.09, 0.16], "pano", NULO, NULO, Vector3(1, 1.4, 1))
	_q(l, "cabeza", "saco", Vector3(0, 0.82, 0), NULO, "cono", [0.13, 0.15, 0.24, 14], "hierro")
	_q(l, "pescuezo", "cabeza", Vector3(0, -0.14, 0), NULO, "cono", [0.05, 0.05, 0.14, 8], "herrumbre")
	_q(l, "lente", "cabeza", Vector3(0, 0, -0.11), NULO, "cono", [0.1, 0.12, 0.1, 16], "laton", NULO, Vector3(-90, 0, 0))
	_q(l, "ojo_unico", "lente", Vector3(0, 0, -0.05), NULO, "esfera", [0.085, 0.06], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "gorra", "cabeza", Vector3(0, 0.12, 0), Vector3(-5, 0, 0), "cono", [0.16, 0.2, 0.12, 16], "pano", Vector3(0, 0.05, 0))
	_q(l, "visera", "gorra", Vector3(0, 0.0, -0.15), Vector3(-14, 0, 0), "caja", [0.26, 0.022, 0.15], "goma", Vector3(0, 0, -0.05))
	_q(l, "chapa", "gorra", Vector3(0, 0.055, -0.185), NULO, "caja", [0.1, 0.07, 0.03], "laton")
	_q(l, "charretera_*", "saco", Vector3(0.2, 0.63, 0), Vector3(0, 0, -16), "caja", [0.2, 0.05, 0.18], "laton")
	_tramo(l, "brazo_*", "saco", Vector3(0.23, 0.58, 0), Vector3(10, 0, 14), 0.38, 0.09, 0.075, "pano")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(48, 0, -8), 0.34, 0.075, 0.065, "pano")
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "esfera", [0.07, 0.14], "blanco")
	_q(l, "asa", "guante_d", Vector3(0, -0.05, 0), Vector3(-58, 0, 0), "toro", [0.06, 0.085], "hierro", Vector3(0, -0.06, 0), Vector3(90, 0, 0))
	_q(l, "farol", "asa", Vector3(0, -0.24, 0), NULO, "cono", [0.1, 0.085, 0.2, 10], "ventana")
	_q(l, "farol_base", "farol", Vector3(0, -0.12, 0), NULO, "cono", [0.12, 0.12, 0.05, 10], "hierro")
	_q(l, "farol_tapa", "farol", Vector3(0, 0.12, 0), NULO, "cono", [0.12, 0.05, 0.08, 10], "hierro")
	_q(l, "pinza", "guante_i", Vector3(0, -0.06, -0.02), Vector3(-50, 0, 0), "caja", [0.03, 0.26, 0.05], "acero", Vector3(0, -0.1, 0.02))
	_q(l, "pinza_b", "pinza", Vector3(0, 0, -0.03), Vector3(16, 0, 0), "caja", [0.03, 0.26, 0.04], "acero", Vector3(0, -0.1, 0))
	_tramo(l, "pata_*0", "cadera", Vector3(0.12, -0.06, 0), Vector3(2, 0, 0), 0.44, 0.1, 0.08, "pano")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.42, 0), Vector3(-4, 0, 0), 0.4, 0.08, 0.07, "pano")
	_q(l, "zapato_*", "cana_*0", Vector3(0, -0.4, -0.05), Vector3(2, 0, 0), "caja", [0.13, 0.12, 0.28], "goma")
	Salon._corona(l, "gorra", Vector3(0, 0.28, 0), 0.15)


## Un semáforo de brazos que aprendió a usar las patas. Da paso con uno y lo niega con el otro.
static func _semaforo(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.34, 0), NULO, "caja", [0.42, 0.14, 0.3], "hierro")
	_q(l, "mastil", "cadera", Vector3(0, 0.04, 0), NULO, "caja", [0.17, 1.24, 0.17], "blanco", Vector3(0, 0.6, 0))
	for k in 3:
		_q(l, "franja_%d" % k, "mastil", Vector3(0, 0.16 + 0.32 * k, 0), NULO, "caja", [0.185, 0.14, 0.185], "rojo")
	_q(l, "escalerita", "mastil", Vector3(0, 0.55, 0.13), NULO, "caja", [0.05, 1.06, 0.03], "hierro")
	for k in 4:
		_q(l, "peldano_%d" % k, "escalerita", Vector3(0, -0.4 + 0.26 * k, 0.0), NULO, "caja", [0.24, 0.03, 0.03], "hierro")
	_q(l, "capirote", "mastil", Vector3(0, 1.23, 0), NULO, "cono", [0.17, 0.02, 0.28, 8], "hierro", Vector3(0, 0.12, 0))
	_q(l, "bola", "capirote", Vector3(0, 0.27, 0), NULO, "esfera", [0.05], "laton")
	_q(l, "caja_luces", "mastil", Vector3(0, 0.98, -0.13), NULO, "caja", [0.24, 0.42, 0.14], "goma")
	_q(l, "ojo_alto", "caja_luces", Vector3(0, 0.1, -0.07), NULO, "cono", [0.075, 0.075, 0.05, 14], "ojo_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_bajo", "caja_luces", Vector3(0, -0.1, -0.07), NULO, "cono", [0.075, 0.075, 0.05, 14], "ojo_verde", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "visera_%d" % k, "caja_luces", Vector3(0, 0.19 - 0.2 * k, -0.1), Vector3(-12, 0, 0), "caja", [0.18, 0.02, 0.14], "goma")
	_q(l, "brazo_*", "mastil", Vector3(0.1, 0.72, -0.05), Vector3(0, 0, 0), "caja", [0.82, 0.18, 0.04], "rojo", Vector3(0.42, 0, 0))
	_q(l, "banda_*", "brazo_*", Vector3(0.64, 0, 0), NULO, "caja", [0.1, 0.185, 0.05], "blanco")
	_q(l, "muesca_*", "brazo_*", Vector3(0.84, 0, 0), NULO, "prisma", [0.18, 0.1, 0.042], "rojo", Vector3(0.02, 0, 0), Vector3(0, 0, -90))
	_q(l, "disco_*", "brazo_*", Vector3(-0.0, 0, -0.03), NULO, "cono", [0.1, 0.1, 0.04, 12], "laton", NULO, Vector3(90, 0, 0))
	_tramo(l, "pata_*0", "cadera", Vector3(0.17, -0.04, -0.06), Vector3(12, 0, 8), 0.68, 0.055, 0.045, "blanco")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.66, 0), Vector3(-20, 0, -6), 0.66, 0.045, 0.035, "hierro")
	_q(l, "zapata_*0", "cana_*0", Vector3(0, -0.645, -0.03), Vector3(8, 0, -2), "caja", [0.16, 0.06, 0.24], "hierro")
	_q(l, "rotula_*", "pata_*0", Vector3(0, -0.67, 0), NULO, "esfera", [0.065], "laton")
	_q(l, "tirante", "cadera", Vector3(0, -0.02, 0.1), Vector3(-10, 0, 0), "cono", [0.02, 0.02, 0.66, 6], "acero", Vector3(0, -0.32, 0))
	_q(l, "pesa", "tirante", Vector3(0, -0.66, 0), NULO, "cono", [0.1, 0.1, 0.2, 14], "herrumbre")
	Salon._corona(l, "capirote", Vector3(0, 0.42, 0), 0.13)


## Un rinoceronte con el quitapiedras puesto. Le dijeron que despejara la vía y nadie le dijo hasta dónde.
static func _rino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.02, 0.1), NULO, "esfera", [0.56, 0.98], "rino", NULO, NULO, Vector3(0.95, 1, 1.5))
	_q(l, "giba", "cuerpo", Vector3(0, 0.24, -0.42), NULO, "esfera", [0.44, 0.62], "rino")
	_q(l, "placa_0", "cuerpo", Vector3(0, 0.06, -0.12), Vector3(4, 0, 0), "toro", [0.5, 0.6], "herrumbre", NULO, Vector3(90, 0, 0), Vector3(0.98, 1.4, 0.92))
	_q(l, "placa_1", "cuerpo", Vector3(0, 0.03, 0.36), Vector3(-6, 0, 0), "toro", [0.44, 0.54], "herrumbre", NULO, Vector3(90, 0, 0), Vector3(1, 1.4, 0.94))
	for k in 3:
		_q(l, "remache_*%d" % k, "placa_0", Vector3(0.52 * cos(deg_to_rad(70.0 - 35.0 * k)), 0.5 * sin(deg_to_rad(70.0 - 35.0 * k)), -0.03), NULO, "esfera", [0.045], "acero")
	_q(l, "cola", "cuerpo", Vector3(0, 0.12, 0.78), Vector3(-22, 0, 0), "cono", [0.02, 0.05, 0.46, 7], "rino", Vector3(0, -0.2, 0))
	_q(l, "penacho", "cola", Vector3(0, -0.42, 0), NULO, "cono", [0.01, 0.05, 0.14, 6], "goma", Vector3(0, -0.03, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.02, -0.62), Vector3(-70, 0, 0), "cono", [0.4, 0.29, 0.36, 12], "rino", Vector3(0, 0.12, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.32, -0.02), Vector3(58, 0, 0), "esfera", [0.27, 0.46], "rino", Vector3(0, 0, -0.14), NULO, Vector3(0.95, 1, 1.5))
	_q(l, "cuerno", "cabeza", Vector3(0, 0.12, -0.42), Vector3(-16, 0, 0), "cono", [0.09, 0.012, 0.44, 9], "cuerno", Vector3(0, 0.18, 0))
	_q(l, "cuerno_chico", "cabeza", Vector3(0, 0.18, -0.2), Vector3(-6, 0, 0), "cono", [0.07, 0.012, 0.22, 9], "cuerno", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.21, 0.07, -0.26), NULO, "esfera", [0.045], "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.17, 0.18, 0.08), Vector3(0, 0, -24), "cono", [0.07, 0.03, 0.2, 8], "rino", Vector3(0, 0.08, 0))
	_q(l, "bastidor", "cabeza", Vector3(0, -0.2, -0.4), NULO, "caja", [0.42, 0.1, 0.2], "hierro")
	_q(l, "reja_*", "bastidor", Vector3(0.0, -0.02, -0.3), Vector3(-14, 34, 0), "caja", [0.06, 0.4, 0.72], "rojo", Vector3(0.0, -0.06, 0.36))
	for k in 3:
		_q(l, "barrote_*%d" % k, "reja_*", Vector3(0.035, -0.06, 0.14 + 0.2 * k), NULO, "caja", [0.03, 0.42, 0.05], "acero")
	_q(l, "quilla", "bastidor", Vector3(0, -0.08, -0.3), Vector3(-14, 0, 0), "caja", [0.07, 0.44, 0.08], "acero")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.31, -0.24, -0.42 + 0.88 * k), Vector3(3 - 6 * k, 0, 0), 0.44, 0.2, 0.15, "rino")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.4, 0), Vector3(-3 + 6 * k, 0, 0), 0.3, 0.155, 0.14, "rino")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.32, -0.02), NULO, "cono", [0.18, 0.15, 0.12, 12], "hierro")
	Salon._corona(l, "giba", Vector3(0, 0.44, 0), 0.24)


## Un tranvía recién nacido, de un solo cuarto de largo. No sabe para dónde queda la vía y sigue a cualquiera que camine derecho.
static func _cachorro(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 0.76, 0), NULO, "caja", [0.86, 0.5, 1.5], "verde")
	_q(l, "cintura", "caja", Vector3(0, 0.27, 0), NULO, "caja", [0.9, 0.07, 1.54], "laton")
	_q(l, "ventanal", "caja", Vector3(0, 0.46, 0.02), NULO, "caja", [0.78, 0.36, 1.32], "crema")
	for k in 3:
		_q(l, "ventana_*%d" % k, "ventanal", Vector3(0.395, 0.0, -0.42 + 0.42 * k), NULO, "caja", [0.03, 0.25, 0.3], "ventana")
	_q(l, "techo", "ventanal", Vector3(0, 0.23, 0), NULO, "caja", [0.92, 0.1, 1.56], "crema")
	_q(l, "lucera", "techo", Vector3(0, 0.09, 0), NULO, "caja", [0.46, 0.12, 1.1], "verde")
	_q(l, "trole", "lucera", Vector3(0, 0.06, 0.1), Vector3(56, 0, 0), "cono", [0.03, 0.018, 0.8, 7], "hierro", Vector3(0, 0.38, 0))
	_q(l, "ruedita", "trole", Vector3(0, 0.78, 0), NULO, "toro", [0.03, 0.08], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "frente", "caja", Vector3(0, 0.12, -0.76), Vector3(0, 0, 0), "esfera", [0.42, 0.72], "crema", NULO, NULO, Vector3(0.98, 1, 0.42))
	_q(l, "ojo_*", "frente", Vector3(0.2, 0.1, -0.14), NULO, "cono", [0.12, 0.12, 0.08, 16], "ventana", NULO, Vector3(90, 0, 0))
	_q(l, "pupila_*", "ojo_*", Vector3(-0.02, -0.01, -0.045), NULO, "esfera", [0.055, 0.03], "goma", NULO, Vector3(90, 0, 0))
	_q(l, "ceja_*", "ojo_*", Vector3(0, 0.14, -0.01), Vector3(0, 0, -12), "caja", [0.22, 0.045, 0.06], "verde")
	_q(l, "trompa", "frente", Vector3(0, -0.06, -0.18), NULO, "esfera", [0.06], "laton")
	_q(l, "paragolpe", "caja", Vector3(0, -0.2, -0.86), NULO, "caja", [0.74, 0.12, 0.14], "hierro")
	_q(l, "lengua", "frente", Vector3(0.06, -0.2, -0.14), Vector3(24, 0, 0), "caja", [0.15, 0.03, 0.24], "lengua", Vector3(0, 0, -0.08))
	_q(l, "campanita", "techo", Vector3(0, 0.05, -0.66), NULO, "cono", [0.09, 0.04, 0.11, 12], "laton", Vector3(0, 0.05, 0))
	_q(l, "cartel", "techo", Vector3(0, 0.12, -0.74), Vector3(6, 0, 0), "caja", [0.44, 0.16, 0.05], "blanco")
	for k in 2:
		_rueda(l, "rueda_*%d" % k, "caja", Vector3(0.36, -0.49, -0.44 + 0.88 * k), 0.27)
	_q(l, "bogie", "caja", Vector3(0, -0.34, 0), NULO, "caja", [0.62, 0.22, 1.3], "goma")
	_q(l, "cola_0", "caja", Vector3(0, 0.1, 0.75), Vector3(52, 0, 0), "cono", [0.03, 0.03, 0.26, 7], "goma", Vector3(0, 0.12, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.24, 0), Vector3(-30, 0, 0), "cono", [0.03, 0.025, 0.22, 7], "goma", Vector3(0, 0.1, 0))
	_q(l, "luz_cola", "cola_1", Vector3(0, 0.22, 0), NULO, "esfera", [0.055], "ojo_rojo")
	Salon._corona(l, "lucera", Vector3(0, 0.24, -0.3), 0.2)


## Bicho bolita con chapas de coche viejo. Cuando se cierra queda una rueda sin tranvía, y se va rodando a buscarlo.
static func _bolita(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.36, 0.56], "goma", NULO, NULO, Vector3(1.0, 1, 1.4))
	for k in 5: # las chapas: cada una gira con la siguiente cuando se cierra
		var h := 0.46 - 0.035 * absf(k - 1.5)
		_q(l, "chapa_%d" % k, "cuerpo" if k == 0 else "chapa_%d" % (k - 1), Vector3(0, 0.0, -0.42) if k == 0 else Vector3(0, 0, 0.23), NULO, "cono", [h, h, 0.25, 16], ["verde", "crema", "verde", "crema", "verde"][k], NULO, Vector3(90, 0, 0), Vector3(1.05, 1, 0.92))
		_q(l, "ribete_%d" % k, "chapa_%d" % k, Vector3(0, 0, 0.11), NULO, "toro", [h - 0.03, h + 0.03], "laton", NULO, Vector3(90, 0, 0), Vector3(1.05, 0.6, 0.92))
	for k in 3:
		_q(l, "ventanita_*%d" % k, "chapa_%d" % (k + 1), Vector3(0.405, 0.19, 0), Vector3(0, 0, 25), "caja", [0.05, 0.16, 0.14], "ventana")
	_q(l, "colita", "chapa_4", Vector3(0, -0.05, 0.12), NULO, "esfera", [0.3, 0.5], "verde", NULO, NULO, Vector3(1, 1, 0.6))
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.02, -0.56), NULO, "esfera", [0.27, 0.42], "goma", NULO, NULO, Vector3(1, 1, 0.8))
	_q(l, "frente", "cabeza", Vector3(0, 0.1, -0.02), Vector3(-10, 0, 0), "esfera", [0.29, 0.3], "crema", NULO, NULO, Vector3(1, 1, 0.8))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, -0.0, -0.19), NULO, "cono", [0.055, 0.055, 0.06, 12], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "antena_*0", "cabeza", Vector3(0.12, 0.13, -0.16), Vector3(-44, 0, -22), "cono", [0.02, 0.015, 0.26, 6], "hierro", Vector3(0, 0.12, 0))
	_q(l, "antena_*1", "antena_*0", Vector3(0, 0.25, 0), Vector3(-50, 0, 0), "cono", [0.015, 0.006, 0.24, 6], "hierro", Vector3(0, 0.11, 0))
	for k in 5:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.16, -0.38 + 0.19 * k), Vector3(0, 0, 14), 0.35, 0.05, 0.02, "hierro")
	Salon._corona(l, "frente", Vector3(0, 0.36, 0.1), 0.18)


## El grillo del timbre. Vive en el cordón que se tira para bajar, y lo toca aunque nadie baje.
static func _grillo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), Vector3(8, 0, 0), "esfera", [0.26, 0.46], "grillo", NULO, NULO, Vector3(1, 1, 1.7))
	_q(l, "collar", "cuerpo", Vector3(0, 0.03, -0.26), NULO, "cono", [0.24, 0.27, 0.2, 14], "verde", NULO, Vector3(-90, 0, 0))
	_q(l, "elitro_*", "cuerpo", Vector3(0.12, 0.17, -0.14), Vector3(6, 4, -24), "caja", [0.24, 0.035, 0.8], "laton", Vector3(0.02, 0, 0.36))
	for k in 3:
		_q(l, "nervio_*%d" % k, "elitro_*", Vector3(0.02, 0.022, 0.14 + 0.22 * k), Vector3(0, 24, 0), "caja", [0.22, 0.014, 0.03], "herrumbre")
	_q(l, "timbre", "cuerpo", Vector3(0, 0.3, 0.02), NULO, "esfera", [0.24, 0.3], "acero", NULO, NULO, Vector3(1, 1, 1))
	_q(l, "base_timbre", "timbre", Vector3(0, -0.07, 0), NULO, "cono", [0.26, 0.24, 0.07, 18], "roble")
	_q(l, "boton", "timbre", Vector3(0, 0.15, 0), NULO, "cono", [0.055, 0.05, 0.08, 10], "rojo")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.46), Vector3(-6, 0, 0), "esfera", [0.2, 0.42], "grillo", NULO, NULO, Vector3(1.05, 1, 0.9))
	_q(l, "ojo_*", "cabeza", Vector3(0.15, 0.06, -0.09), NULO, "esfera", [0.07, 0.12], "ojo")
	_q(l, "mandibula_*", "cabeza", Vector3(0.07, -0.17, -0.1), Vector3(12, 0, 10), "cono", [0.012, 0.04, 0.16, 7], "laton", Vector3(0, -0.06, 0))
	_q(l, "antena_*0", "cabeza", Vector3(0.08, 0.17, -0.09), Vector3(-34, 0, -20), "cono", [0.016, 0.012, 0.42, 6], "hierro", Vector3(0, 0.2, 0))
	_q(l, "antena_*1", "antena_*0", Vector3(0, 0.41, 0), Vector3(62, 0, 0), "cono", [0.012, 0.004, 0.5, 6], "hierro", Vector3(0, 0.24, 0))
	_q(l, "cordon", "cuerpo", Vector3(0, 0.04, 0.4), Vector3(30, 0, 0), "cono", [0.02, 0.02, 0.36, 7], "cuero_rojo", Vector3(0, -0.16, 0.0))
	_q(l, "borla", "cordon", Vector3(0, -0.34, 0), NULO, "cono", [0.05, 0.02, 0.12, 8], "cuero_rojo", Vector3(0, -0.03, 0))
	for k in 2:
		Salon._zanca(l, k, Vector3(0.17, -0.12, -0.24 + 0.24 * k), 40 - 46 * k, 62, 0.3, 0.68, 0.035, "grillo")
	_q(l, "muslo_*", "cuerpo", Vector3(0.22, 0.0, 0.18), Vector3(-34, 0, -14), "cono", [0.1, 0.045, 0.66, 9], "grillo", Vector3(0, 0.3, 0))
	_q(l, "tibia_*", "muslo_*", Vector3(0, 0.62, 0), Vector3(-4, 0, 14), "cono", [0.02, 0.035, 1.06, 8], "verde", Vector3(0, -0.52, 0))
	Salon._corona(l, "timbre", Vector3(0, 0.3, 0), 0.18)


## Un banco de andén. Esperó tanto que se le hicieron patas, y ahora sale a buscar a quién sentar.
static func _banco(l: Array) -> void:
	_q(l, "asiento", "raiz", Vector3(0, 0.64, 0), NULO, "caja", [1.9, 0.07, 0.17], "verde", Vector3(0, 0, -0.2))
	for k in 2:
		_q(l, "liston_%d" % k, "asiento", Vector3(0, 0.01 * k, 0.0 + 0.2 * k), NULO, "caja", [1.9, 0.07, 0.17], "verde")
	_q(l, "travesano_*", "asiento", Vector3(0.7, -0.05, 0), NULO, "caja", [0.09, 0.07, 0.62], "hierro")
	_q(l, "respaldo", "asiento", Vector3(0, 0.02, 0.29), Vector3(12, 0, 0), "caja", [0.09, 0.78, 0.05], "hierro", Vector3(0, 0.36, 0))
	for k in 3:
		_q(l, "tabla_%d" % k, "respaldo", Vector3(0, 0.22 + 0.22 * k, -0.04), Vector3(0, 0, 1.5 - 1.5 * k), "caja", [1.9, 0.17, 0.05], "verde")
	_q(l, "montante_*", "respaldo", Vector3(0.7, 0.36, 0), NULO, "caja", [0.09, 0.78, 0.05], "hierro")
	_q(l, "brazo_*", "asiento", Vector3(0.93, 0.26, -0.02), NULO, "caja", [0.09, 0.06, 0.6], "roble")
	_q(l, "voluta_*", "brazo_*", Vector3(0, -0.06, -0.3), NULO, "toro", [0.04, 0.1], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "soporte_*", "brazo_*", Vector3(0, -0.14, 0.06), NULO, "caja", [0.05, 0.26, 0.05], "hierro")
	_q(l, "ojo_*", "tabla_1", Vector3(0.3, 0.02, -0.03), Vector3(0, 0, 8), "caja", [0.24, 0.06, 0.03], "ojo")
	_q(l, "boca", "asiento", Vector3(0, -0.06, -0.24), NULO, "caja", [1.1, 0.1, 0.06], "hueco")
	for k in 6:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.44 + 0.176 * k, 0.03, -0.03), NULO, "prisma", [0.13, 0.12, 0.04], "acero", Vector3(0, -0.02, 0), Vector3(0, 0, 180))
	_q(l, "diario", "asiento", Vector3(-0.56, 0.06, -0.06), Vector3(0, 22, 0), "caja", [0.32, 0.03, 0.42], "papel")
	_q(l, "titular", "diario", Vector3(0, 0.018, -0.12), NULO, "caja", [0.26, 0.01, 0.07], "tinta")
	_q(l, "sombrero", "asiento", Vector3(0.5, 0.04, 0.0), Vector3(0, 0, 4), "cono", [0.2, 0.2, 0.03, 16], "pano", Vector3(0, 0.02, 0))
	_q(l, "copa", "sombrero", Vector3(0, 0.1, 0), NULO, "cono", [0.13, 0.11, 0.15, 14], "pano")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "asiento", Vector3(0.74, -0.06, -0.22 + 0.44 * k), Vector3(14 - 28 * k, 0, 10), 0.3, 0.06, 0.05, "hierro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.28, 0), Vector3(-24 + 48 * k, 0, -10), 0.27, 0.05, 0.035, "hierro")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.26, -0.03), Vector3(10 - 20 * k, 0, 0), "esfera", [0.075, 0.1], "laton", NULO, NULO, Vector3(1, 1, 1.4))
	Salon._corona(l, "respaldo", Vector3(0, 0.98, 0), 0.24)


## Elefante arenero: lleva la arena que se tira en los rieles para que las ruedas no patinen. Se la tira a cualquiera, por las dudas.
static func _elefante(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.3, 0.14), NULO, "esfera", [0.62, 1.16], "elefante", NULO, NULO, Vector3(0.98, 1, 1.35))
	_q(l, "manta", "cuerpo", Vector3(0, 0.12, 0.02), NULO, "cono", [0.65, 0.6, 0.62, 16], "cuero_rojo", NULO, Vector3(90, 0, 0), Vector3(1, 1, 0.84))
	_q(l, "tolva", "cuerpo", Vector3(0, 0.58, 0.02), NULO, "cono", [0.24, 0.46, 0.5, 4], "herrumbre", Vector3(0, 0.22, 0), Vector3(0, 45, 0))
	_q(l, "arena", "tolva", Vector3(0, 0.46, 0), NULO, "cono", [0.4, 0.04, 0.24, 12], "arena", Vector3(0, 0.08, 0))
	_q(l, "pala", "tolva", Vector3(0.16, 0.5, 0.1), Vector3(-18, 0, -24), "cono", [0.022, 0.022, 0.62, 7], "pino", Vector3(0, 0.2, 0))
	_q(l, "cano_*", "tolva", Vector3(0.24, 0.04, 0), Vector3(0, 0, 28), "cono", [0.06, 0.06, 0.8, 9], "hierro", Vector3(0.05, -0.3, 0))
	_q(l, "cola", "cuerpo", Vector3(0, 0.16, 0.8), Vector3(-16, 0, 0), "cono", [0.02, 0.055, 0.62, 7], "elefante", Vector3(0, -0.28, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.3, -0.84), NULO, "esfera", [0.4, 0.78], "elefante", NULO, NULO, Vector3(0.95, 1, 0.95))
	_q(l, "frontal", "cabeza", Vector3(0, 0.18, -0.2), NULO, "esfera", [0.2, 0.32], "elefante")
	_q(l, "ojo_*", "cabeza", Vector3(0.31, 0.04, -0.23), NULO, "esfera", [0.045], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.32, 0.1, 0.08), Vector3(0, -28, -6), "esfera", [0.36, 0.72], "elefante", Vector3(0.28, -0.06, 0), NULO, Vector3(1, 1, 0.14))
	_q(l, "forro_*", "oreja_*", Vector3(0.28, -0.07, -0.03), NULO, "esfera", [0.28, 0.54], "rosa", NULO, NULO, Vector3(1, 1, 0.13))
	_q(l, "colmillo_*", "cabeza", Vector3(0.18, -0.2, -0.26), Vector3(52, -6, 0), "cono", [0.012, 0.055, 0.46, 9], "cuerno", Vector3(0, -0.2, 0))
	for k in 4: # la trompa termina en boca de arenero
		_q(l, "trompa_%d" % k, "cabeza" if k == 0 else "trompa_%d" % (k - 1), Vector3(0, -0.08, -0.32) if k == 0 else Vector3(0, -0.29, 0), Vector3([26, -12, 10, 26][k], 0, 0), "cono", [0.135 - 0.02 * k, 0.16 - 0.022 * k, 0.32, 11], "elefante", Vector3(0, -0.15, 0))
	_q(l, "boquilla", "trompa_3", Vector3(0, -0.31, 0), NULO, "cono", [0.12, 0.07, 0.12, 12], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.36, -0.28, -0.46 + 0.92 * k), NULO, 0.52, 0.24, 0.18, "elefante")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.48, 0), NULO, 0.46, 0.185, 0.17, "elefante")
		_q(l, "zapata_*%d" % k, "cana_*%d" % k, Vector3(0, -0.47, 0), NULO, "cono", [0.21, 0.19, 0.14, 14], "hierro")
	Salon._corona(l, "cabeza", Vector3(0, 0.6, 0), 0.24)


## Un riel de doce metros que no quiso que lo clavaran. Corcovea como potro y tiene los clavos guardados, todos torcidos.
static func _encabritado(l: Array) -> void:
	for k in 8: # el lomo de riel, en arco: patín, alma y hongo
		var g: float = [0, 26, 22, 4, -26, -34, -22, 18][k]
		_q(l, "lomo_%d" % k, "raiz" if k == 0 else "lomo_%d" % (k - 1), Vector3(0, 0.1, 0.98) if k == 0 else Vector3(0, 0, -0.36), Vector3(g, 0, 0), "caja", [0.3, 0.06, 0.4], "herrumbre", Vector3(0, -0.07, -0.18))
		_q(l, "alma_%d" % k, "lomo_%d" % k, Vector3(0, 0.03, -0.18), NULO, "caja", [0.08, 0.18, 0.39], "herrumbre")
		_q(l, "hongo_%d" % k, "lomo_%d" % k, Vector3(0, 0.14, -0.18), NULO, "caja", [0.17, 0.09, 0.4], "acero")
	for k in 4:
		_q(l, "clavo_*%d" % k, "lomo_%d" % (1 + k), Vector3(0.13, -0.05, -0.18), Vector3(0, 0, -30 + 16 * k), "cono", [0.03, 0.012, 0.3, 7], "hierro", Vector3(0, 0.12, 0))
	for k in 5: # la crin: eclisas y bulones
		_q(l, "crin_%d" % k, "lomo_%d" % (2 + k), Vector3(0, 0.18, -0.12), Vector3(24, 0, 0), "prisma", [0.05, 0.28, 0.12], "rojo", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "lomo_7", Vector3(0, 0.04, -0.4), Vector3(-6, 0, 0), "caja", [0.26, 0.3, 0.4], "hierro", Vector3(0, 0, -0.14))
	_q(l, "quijada", "cabeza", Vector3(0, -0.14, 0.0), Vector3(-10, 0, 0), "caja", [0.2, 0.07, 0.38], "herrumbre", Vector3(0, -0.02, -0.15))
	_q(l, "ollar_*", "cabeza", Vector3(0.08, 0.02, -0.34), NULO, "cono", [0.035, 0.035, 0.03, 9], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.08, -0.12), NULO, "esfera", [0.045], "chispa")
	_q(l, "oreja_*", "cabeza", Vector3(0.09, 0.14, 0.02), Vector3(10, 0, -14), "prisma", [0.09, 0.2, 0.05], "acero", Vector3(0, 0.08, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.38, -0.06), 0.15)


## El mono de los pasamanos. Va colgado hasta cuando camina: los brazos le llegan al piso y las manos no se le abren.
static func _mono(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.66, 0.1), NULO, "esfera", [0.24, 0.38], "mono")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-26, 0, 0), "esfera", [0.29, 0.7], "mono", Vector3(0, 0.26, 0), NULO, Vector3(1.05, 1, 0.85))
	_q(l, "panza", "torso", Vector3(0, 0.2, -0.13), NULO, "esfera", [0.2, 0.46], "cara", NULO, NULO, Vector3(1, 1, 0.75))
	_q(l, "chaleco_*", "torso", Vector3(0.19, 0.26, -0.03), Vector3(0, 0, 4), "caja", [0.2, 0.5, 0.42], "cuero_verde")
	_q(l, "cabeza", "torso", Vector3(0, 0.62, -0.06), Vector3(26, 0, 0), "esfera", [0.2, 0.38], "mono", Vector3(0, 0.08, 0))
	_q(l, "cara", "cabeza", Vector3(0, 0.05, -0.13), NULO, "esfera", [0.15, 0.27], "cara", NULO, NULO, Vector3(1, 1, 0.65))
	_q(l, "hocico", "cara", Vector3(0, -0.06, -0.07), NULO, "esfera", [0.1, 0.14], "cara")
	_q(l, "boca", "hocico", Vector3(0, -0.02, -0.07), NULO, "caja", [0.12, 0.018, 0.05], "hueco")
	_q(l, "ojo_*", "cara", Vector3(0.06, 0.05, -0.08), NULO, "esfera", [0.032], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.19, 0.09, 0), NULO, "esfera", [0.08, 0.15], "cara", NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "gorra", "cabeza", Vector3(0, 0.24, 0), Vector3(-6, 0, 8), "cono", [0.15, 0.17, 0.09, 14], "cuero_verde", Vector3(0, 0.01, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.28, 0.46, -0.02), Vector3(46, 0, 12), 0.5, 0.09, 0.07, "mono")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.48, 0), Vector3(-8, 0, -10), 0.46, 0.07, 0.06, "mono")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.45, 0), NULO, "esfera", [0.08, 0.13], "cara")
	_q(l, "aro_*", "mano_*", Vector3(0, -0.04, -0.1), Vector3(-14, 0, 0), "toro", [0.08, 0.13], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "correa_*", "aro_*", Vector3(0, 0.12, 0), Vector3(-20, 0, 0), "caja", [0.05, 0.34, 0.02], "cuero", Vector3(0, 0.15, 0))
	_tramo(l, "pata_*0", "cadera", Vector3(0.14, -0.06, 0), Vector3(24, 0, 12), 0.32, 0.11, 0.08, "mono")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.3, 0), Vector3(-36, 0, -10), 0.29, 0.08, 0.06, "mono")
	_q(l, "pie_*", "cana_*0", Vector3(0, -0.285, -0.06), Vector3(12, 0, 0), "esfera", [0.08, 0.09], "cara", NULO, NULO, Vector3(1, 1, 1.8))
	for k in 4:
		_q(l, "cola_%d" % k, "cadera" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.02, 0.2) if k == 0 else Vector3(0, 0.26, 0), Vector3([76, -30, -34, -46][k], 0, 0), "cono", [0.045 - 0.006 * k, 0.04 - 0.006 * k, 0.28, 8], "mono", Vector3(0, 0.13, 0))
	Salon._corona(l, "gorra", Vector3(0, 0.2, 0), 0.15)


## Pelícano de equipajes. En la bolsa del pico entran cuatro valijas y un baúl, y ninguna es de él.
static func _pelicano(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.24, 0), Vector3(14, 0, 0), "esfera", [0.34, 0.6], "pluma", NULO, NULO, Vector3(1, 1, 1.45))
	_q(l, "cola", "cuerpo", Vector3(0, 0.0, 0.46), Vector3(-8, 0, 0), "prisma", [0.4, 0.36, 0.06], "pluma", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.24, 0.16, -0.06), Vector3(0, 0, 14), "caja", [0.66, 0.07, 0.52], "pluma", Vector3(0.32, 0, 0.04))
	_q(l, "punta_*", "ala_*", Vector3(0.62, 0, 0.04), Vector3(0, -10, -16), "caja", [0.62, 0.055, 0.42], "pluma_osc", Vector3(0.28, 0, 0.03))
	for k in 3:
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0.56, 0, -0.1 + 0.15 * k), Vector3(0, -10 - 8 * k, 0), "caja", [0.32, 0.035, 0.11], "pluma_osc", Vector3(0.1, 0, 0))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.14, -0.4), Vector3(-18, 0, 0), "cono", [0.13, 0.09, 0.32, 10], "pluma", Vector3(0, 0.12, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.27, 0), Vector3(20, 0, 0), "cono", [0.09, 0.08, 0.28, 10], "pluma", Vector3(0, 0.11, 0))
	_q(l, "cabeza", "cuello_1", Vector3(0, 0.27, -0.03), Vector3(-6, 0, 0), "esfera", [0.14, 0.25], "pluma", NULO, NULO, Vector3(0.95, 1, 1.2))
	_q(l, "ojo_*", "cabeza", Vector3(0.115, 0.04, -0.07), NULO, "esfera", [0.034], "ojo")
	_q(l, "gorra", "cabeza", Vector3(0, 0.11, 0.01), Vector3(-6, 0, 0), "cono", [0.12, 0.13, 0.08, 14], "cuero_rojo", Vector3(0, 0.02, 0))
	_q(l, "pico", "cabeza", Vector3(0, 0.02, -0.12), NULO, "caja", [0.17, 0.05, 0.72], "pico", Vector3(0, 0, -0.34))
	_q(l, "gancho", "pico", Vector3(0, -0.01, -0.7), Vector3(20, 0, 0), "cono", [0.01, 0.045, 0.12, 7], "moco", Vector3(0, -0.04, 0))
	_q(l, "bolsa", "cabeza", Vector3(0, -0.04, -0.1), Vector3(-10, 0, 0), "esfera", [0.2, 0.42], "bolsa", Vector3(0, -0.12, -0.32), NULO, Vector3(0.8, 1, 1.7))
	_q(l, "valija", "bolsa", Vector3(0, 0.04, -0.34), Vector3(0, 0, 8), "caja", [0.2, 0.26, 0.42], "cuero")
	_q(l, "manija", "valija", Vector3(0, 0.14, 0), NULO, "toro", [0.04, 0.06], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "correaje", "cuerpo", Vector3(0, -0.02, 0.05), NULO, "toro", [0.31, 0.37], "cuero", NULO, Vector3(90, 0, 0))
	_q(l, "baul", "cuerpo", Vector3(0, -0.42, 0.05), Vector3(-14, 0, 0), "caja", [0.44, 0.28, 0.5], "cuero_verde")
	_q(l, "zuncho_*", "baul", Vector3(0.14, 0, 0), NULO, "caja", [0.04, 0.3, 0.52], "laton")
	_q(l, "etiqueta", "baul", Vector3(0.02, 0.0, -0.26), Vector3(0, 0, 10), "caja", [0.14, 0.1, 0.02], "papel")
	_q(l, "pata_*0", "cuerpo", Vector3(0.18, -0.24, 0.16), Vector3(-36, 0, 6), "cono", [0.03, 0.04, 0.3, 7], "pico", Vector3(0, -0.13, 0))
	_q(l, "palma_*", "pata_*0", Vector3(0, -0.28, -0.03), Vector3(34, 0, 0), "prisma", [0.2, 0.22, 0.03], "pico", Vector3(0, 0, -0.03), Vector3(90, 0, 0))
	Salon._corona(l, "gorra", Vector3(0, 0.2, 0), 0.13)


## La jirafa del paso a nivel. El cuello es la barrera: lo baja cuando viene el tren, y también cuando le parece.
static func _jirafa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.34, 0.16), Vector3(8, 0, 0), "esfera", [0.36, 0.66], "blanco", NULO, NULO, Vector3(0.95, 1, 1.5))
	for k in 4:
		_q(l, "mancha_*%d" % k, "cuerpo", Vector3(0.26 - 0.03 * (k % 2), 0.13 - 0.16 * (k % 2), -0.3 + 0.2 * k), Vector3(0, 0, 30), "caja", [0.13, 0.17, 0.16], "rojo")
	_q(l, "caja_motor", "cuerpo", Vector3(0, 0.24, 0.24), Vector3(-8, 0, 0), "caja", [0.32, 0.3, 0.38], "hierro")
	_q(l, "contrapeso", "caja_motor", Vector3(0, 0.2, 0.18), NULO, "cono", [0.13, 0.13, 0.34, 14], "herrumbre", NULO, Vector3(0, 0, 90))
	_q(l, "cola", "cuerpo", Vector3(0, 0.1, 0.5), Vector3(-14, 0, 0), "cono", [0.02, 0.035, 0.5, 7], "goma", Vector3(0, -0.23, 0))
	_q(l, "gozne", "cuerpo", Vector3(0, 0.16, -0.38), NULO, "cono", [0.13, 0.13, 0.36, 14], "laton", NULO, Vector3(0, 0, 90))
	for k in 5: # la barrera, a franjas
		_q(l, "cuello_%d" % k, "gozne" if k == 0 else "cuello_%d" % (k - 1), Vector3(0, 0.04, 0) if k == 0 else Vector3(0, 0.3, 0), Vector3(-16 if k == 0 else 2, 0, 0), "caja", [0.17 - 0.012 * k, 0.32, 0.15 - 0.01 * k], "blanco" if k % 2 == 0 else "rojo", Vector3(0, 0.15, 0))
	for k in 2:
		_q(l, "reflector_%d" % k, "cuello_%d" % (1 + 2 * k), Vector3(0, 0.15, -0.07), NULO, "cono", [0.05, 0.05, 0.04, 12], "ojo_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello_4", Vector3(0, 0.32, -0.04), Vector3(4, 0, 0), "caja", [0.2, 0.18, 0.34], "blanco", Vector3(0, 0, -0.07))
	_q(l, "hocico", "cabeza", Vector3(0, -0.03, -0.24), Vector3(-8, 0, 0), "caja", [0.16, 0.13, 0.18], "goma", Vector3(0, 0, -0.04))
	_q(l, "ojo_*", "cabeza", Vector3(0.105, 0.03, -0.08), NULO, "esfera", [0.036], "ojo")
	_q(l, "cuernito_*", "cabeza", Vector3(0.05, 0.08, 0.03), Vector3(6, 0, -8), "cono", [0.02, 0.018, 0.14, 7], "hierro", Vector3(0, 0.06, 0))
	_q(l, "luz_*", "cuernito_*", Vector3(0, 0.15, 0), NULO, "esfera", [0.036], "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.05, 0.06), Vector3(0, 0, 14), "esfera", [0.045, 0.2], "blanco", Vector3(0.08, 0, 0), Vector3(0, 0, 90))
	_q(l, "campana", "gozne", Vector3(0.0, -0.12, -0.14), NULO, "cono", [0.1, 0.05, 0.13, 12], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.21, -0.2, -0.38 + 0.74 * k), Vector3(-4 - 8 * k, 0, 2), 0.56, 0.095, 0.065, "blanco" if k == 0 else "rojo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.54, 0), Vector3(-4 + 6 * k, 0, 0), 0.5, 0.06, 0.05, "rojo" if k == 0 else "blanco")
		_q(l, "casco_*%d" % k, "cana_*%d" % k, Vector3(0, -0.49, -0.01), Vector3(0, 0, 0), "caja", [0.13, 0.11, 0.17], "hierro")
	Salon._corona(l, "cabeza", Vector3(0, 0.34, 0), 0.13)


## Yacaré de playa de maniobras. La boca es la pinza de cargar rieles: seis hombres para abrirla y ninguno para cerrarla.
static func _yacare(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.4, 0.1), NULO, "esfera", [0.4, 0.5], "escama", NULO, NULO, Vector3(1, 1, 1.7))
	_q(l, "panza", "cuerpo", Vector3(0, -0.06, 0), NULO, "esfera", [0.36, 0.42], "panza", NULO, NULO, Vector3(1, 1, 1.7))
	for k in 4:
		_q(l, "placa_*%d" % k, "cuerpo", Vector3(0.13, 0.2, -0.4 + 0.27 * k), Vector3(0, 0, -14), "prisma", [0.13, 0.13, 0.2], "herrumbre", Vector3(0, 0.03, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.03, -0.56), NULO, "esfera", [0.29, 0.4], "escama")
	_q(l, "cabeza", "cuello", Vector3(0, 0.05, -0.14), Vector3(4, 0, 0), "caja", [0.42, 0.18, 0.34], "escama", Vector3(0, 0, -0.1))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.12, -0.06), NULO, "esfera", [0.075], "escama")
	_q(l, "pupila_*", "ojo_*", Vector3(0.035, 0.02, -0.05), NULO, "caja", [0.05, 0.07, 0.04], "ojo_verde")
	_q(l, "pinza_alta", "cabeza", Vector3(0, 0.03, -0.24), Vector3(12, 0, 0), "caja", [0.32, 0.09, 0.8], "hierro", Vector3(0, 0, -0.38))
	_q(l, "una_alta", "pinza_alta", Vector3(0, -0.02, -0.76), Vector3(16, 0, 0), "prisma", [0.3, 0.24, 0.09], "acero", Vector3(0, -0.08, 0), Vector3(0, 0, 180))
	_q(l, "pinza_baja", "cabeza", Vector3(0, -0.09, -0.2), Vector3(-6, 0, 0), "caja", [0.3, 0.08, 0.78], "herrumbre", Vector3(0, 0, -0.36))
	_q(l, "una_baja", "pinza_baja", Vector3(0, 0.02, -0.72), NULO, "prisma", [0.26, 0.18, 0.08], "acero", Vector3(0, 0.07, 0))
	for k in 3:
		_q(l, "diente_*%d" % k, "pinza_alta", Vector3(0.14, -0.05, -0.18 - 0.2 * k), NULO, "cono", [0.006, 0.035, 0.13, 7], "diente", Vector3(0, -0.05, 0))
	_q(l, "bulon", "cabeza", Vector3(0, -0.02, -0.2), NULO, "cono", [0.07, 0.07, 0.48, 12], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "resorte", "cabeza", Vector3(0, 0.12, -0.18), Vector3(-62, 0, 0), "cono", [0.045, 0.045, 0.34, 9], "acero", Vector3(0, 0.14, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.0, 0.56) if k == 0 else Vector3(0, 0, 0.38), Vector3([4, 2, -2, -2][k], [6, -10, 14, 14][k], 0), "cono", [0.27 - 0.06 * k, 0.21 - 0.06 * k, 0.44, 9], "escama", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
		_q(l, "sierra_%d" % k, "cola_%d" % k, Vector3(0, 0.2 - 0.05 * k, 0.18), NULO, "prisma", [0.05, 0.17, 0.2], "herrumbre")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.31, -0.04, -0.4 + 0.8 * k), Vector3(0, 0, 52), 0.3, 0.12, 0.08, "escama")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.28, 0), Vector3(0, 0, -50), 0.19, 0.08, 0.06, "escama")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.17, -0.05), NULO, "caja", [0.18, 0.05, 0.24], "hierro")
	Salon._corona(l, "cabeza", Vector3(0, 0.34, 0), 0.18)


# --- Andares ---

## Las ruedas de un costado y del otro van para adelante y para atrás juntas.
static func _rodar(pares: int, v: float, veces := 1) -> Array:
	var o := []
	for k in pares:
		for c: String in ["i", "d"]:
			o.append(["rueda_%s%d" % [c, k], Vector3(v, 0, 0), 0.0, veces])
	return o

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"zorra_manivela": # avanza a tirones: cada bombazo de la manivela es un empujón
			var bombea := func(a: float, veces: int) -> Array:
				return [["balancin", Vector3(a, 0, 0), 0.0, veces], ["biela", Vector3(-a * 0.5, 0, 0), 0.0, veces], ["cola_0", Vector3(6, a * 0.7, 0), 0.1, 1], ["cola_1", Vector3(4, a * 0.7, 0), 0.24, 1], ["cola_2", Vector3(4, a * 0.6, 0), 0.38, 1]]
			return {
				"idle": [2.6, bombea.call(9.0, 1) + Salon._par("oreja_*", Vector3(0, 0, 12), 0.1, 3) + [["cabeza", Vector3(4, 16, 6), 0.0, 1], ["cuello", Vector3(4, 0, 0), 0.3, 1], ["mandibula", Vector3(-8, 0, 0), 0.0, 4]]],
				"walk": [1.1, bombea.call(22.0, 1) + _rodar(2, 110.0) + [["chasis", "p", Vector3(0, 0.02, 0.07), 0.0, 1], ["chasis", Vector3(1.5, 0, 0), 0.25, 2], ["cuello", Vector3(8, 0, 0), 0.0, 1], ["pecho", Vector3(5, 0, 0), 0.5, 1]] + Salon._par("pata_*0", Vector3(20, 0, 0), 0.0)],
				"run": [0.6, bombea.call(30.0, 1) + _rodar(2, 150.0) + [["chasis", "p", Vector3(0, 0.05, 0.12), 0.0, 1], ["chasis", Vector3(3, 0, 1.5), 0.25, 1], ["cuello", Vector3(14, 0, 0), 0.0, 1], ["mandibula", Vector3(-14, 0, 0), 0.0, 1]] + Salon._par("oreja_*", Vector3(20, 0, 0), 0.0) + Salon._par("pata_*0", Vector3(34, 0, 0), 0.0)],
			}
		&"durmiente_sonambulo": # brazos adelante, se hamaca de un pie al otro y el gorro llega tarde
			var gorro := func(a: float) -> Array:
				return [["gorro_1", Vector3(a * 0.4, 0, a), 0.15, 1], ["gorro_2", Vector3(a * 0.4, 0, a * 1.3), 0.3, 1]]
			return {
				"idle": [4.0, gorro.call(8.0) + [["cuerpo", Vector3(5, 0, 3), 0.0, 1], ["boca", "e", 0.5, 0.0, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1]] + Salon._par("brazo_*", Vector3(6, 0, 0), 0.1) + Salon._par("parpado_*", Vector3(8, 0, 0), 0.0)],
				"walk": [1.8, gorro.call(16.0) + [["cuerpo", Vector3(3, 6, 8), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.03, 0), 0.0, 2], ["pata_i0", Vector3(24, 0, 0), 0.0, 1], ["pata_d0", Vector3(24, 0, 0), 0.5, 1]] + Salon._par("brazo_*", Vector3(8, 0, 0), 0.0, 1, 0.5)],
				"run": [0.8, gorro.call(26.0) + [["cuerpo", Vector3(-6, 8, 12), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.09, 0), 0.0, 2], ["pata_i0", Vector3(38, 0, 0), 0.0, 1], ["pata_d0", Vector3(38, 0, 0), 0.5, 1], ["boca", "e", 0.4, 0.0, 2]] + Salon._par("brazo_*", Vector3(14, 0, 4), 0.0, 1, 0.5)],
			}
		&"vibora_cambio": # repta en ángulos, como riel; el farol de la cabeza cambia de cara y la lengua tantea
			var repta := func(a: float, t: float) -> Array:
				return _onda("cola_%d", 6, Vector3(0, a, 0), t) + [["aguja_i", Vector3(0, 10, 0), 0.0, 3], ["aguja_d", Vector3(0, -10, 0), 0.0, 3]]
			return {
				"idle": [3.0, repta.call(8.0, 0.12) + [["cuello_0", Vector3(4, 6, 0), 0.0, 1], ["cuello_1", Vector3(5, 8, 0), 0.15, 1], ["cuello_2", Vector3(4, 8, 0), 0.3, 1], ["farol", Vector3(0, 80, 0), 0.0, 1], ["lengua", "p", Vector3(0, 0, 0.08), 0.0, 3], ["mandibula", Vector3(-5, 0, 0), 0.0, 3]]],
				"walk": [1.2, repta.call(24.0, 0.16) + [["cuello_0", Vector3(6, 14, 0), 0.0, 1], ["cuello_2", Vector3(0, -14, 0), 0.0, 1], ["farol", Vector3(0, 40, 0), 0.0, 1], ["lengua", "p", Vector3(0, 0, 0.08), 0.0, 2]]],
				"run": [0.6, repta.call(34.0, 0.18) + [["cuello_0", Vector3(-10, 18, 0), 0.0, 1], ["cuello_1", Vector3(8, 0, 0), 0.0, 2], ["cuello_2", Vector3(0, -18, 0), 0.0, 1], ["mandibula", Vector3(-12, 0, 0), 0.0, 1]]],
			}
		&"carnero_tope": # camina midiendo la embestida: los topes se hunden en cada paso
			var muelle := func(a: float, veces: int) -> Array:
				return [["tope_i", "p", Vector3(0, 0, a), 0.0, veces], ["tope_d", "p", Vector3(0, 0, a), 0.5, veces]]
			return {
				"idle": [2.8, muelle.call(0.03, 2) + [["cuello", Vector3(5, 5, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1], ["cola", Vector3(0, 0, 26), 0.0, 4], ["pata_d0", Vector3(12, 0, 0), 0.0, 2], ["cana_d0", Vector3(-18, 0, 0), 0.0, 2]] + Salon._par("oreja_*", Vector3(0, 0, 14), 0.0, 2)],
				"walk": [1.1, muelle.call(0.05, 2) + _pasos(2, Vector3(24, 0, 0)) + Salon._canas(2, Vector3(-22, 0, 0)) + [["cuello", Vector3(7, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["grupa", Vector3(0, 0, 8), 0.0, 1], ["cola", Vector3(0, 0, 20), 0.0, 2]]],
				"run": [0.55, muelle.call(0.07, 2) + _pasos(2, Vector3(40, 0, 0)) + Salon._canas(2, Vector3(-36, 0, 0)) + [["cuello", Vector3(-10, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(6, 0, 0), 0.25, 1]]],
			}
		&"ciguena_trole": # levanta cada pata como para no pisar un durmiente; el trole busca el cable
			var trole := func(a: float) -> Array:
				return [["trole", Vector3(a, 0, a * 0.8), 0.0, 1], ["horquilla", Vector3(-a, 0, 0), 0.1, 1], ["soga", Vector3(a, 0, a), 0.25, 1], ["chispa", "e", 1.1, 0.0, 3]]
			return {
				"idle": [3.4, trole.call(7.0) + [["cuello_0", Vector3(6, 0, 0), 0.0, 1], ["cuello_1", Vector3(-8, 8, 0), 0.1, 1], ["cabeza", Vector3(4, 18, 0), 0.0, 1], ["pico_bajo", Vector3(-6, 0, 0), 0.0, 6], ["pata_i0", Vector3(20, 0, 0), 0.0, 1], ["cana_i0", Vector3(-34, 0, 0), 0.0, 1]] + Salon._par("ala_*", Vector3(0, 0, 4), 0.0)],
				"walk": [1.5, trole.call(10.0) + _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-34, 0, 0)) + [["cuello_0", Vector3(-10, 0, 0), 0.0, 2], ["cuello_1", Vector3(10, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.7, trole.call(18.0) + _pasos(1, Vector3(44, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 34), 0.0, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(-6, 0, 0), 0.0, 1], ["cuello_0", Vector3(-12, 0, 0), 0.0, 2]]],
			}
		&"mantis_pantografo": # se hamaca como hoja, y los brazos se pliegan y se estiran sin apuro
			var pliega := func(a: float) -> Array:
				return Salon._par("brazo_*", Vector3(-a, 0, 0), 0.0) + Salon._par("antebrazo_*", Vector3(a * 1.6, 0, 0), 0.0) + Salon._par("cruz_*", Vector3(-a * 1.4, 0, 0), 0.0) + Salon._par("patin_*", Vector3(-a, 0, 0), 0.0)
			return {
				"idle": [3.2, pliega.call(8.0) + [["cuerpo", "p", Vector3(0.05, 0.03, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 4), 0.0, 1], ["cabeza", Vector3(0, 34, 10), 0.0, 1], ["abdomen_0", Vector3(6, 0, 0), 0.2, 1]] + Salon._par("antena_*", Vector3(10, 0, 8), 0.0, 2, 0.3)],
				"walk": [1.6, pliega.call(12.0) + _pasos(2, Vector3(0, 18, 0)) + Salon._canas(2, Vector3(0, 0, 9)) + [["cuerpo", "p", Vector3(0.04, 0.05, 0), 0.0, 2], ["torax", Vector3(6, 0, 0), 0.0, 2], ["cabeza", Vector3(0, 20, 0), 0.0, 1]]],
				"run": [0.7, pliega.call(18.0) + _pasos(2, Vector3(0, 28, 0)) + Salon._canas(2, Vector3(0, 0, 14)) + [["cuerpo", "p", Vector3(0.05, 0.1, 0), 0.0, 2], ["torax", Vector3(-12, 0, 0), 0.0, 1]] + Salon._par("elitro_*", Vector3(10, 0, -14), 0.0, 4)],
			}
		&"pavo_boletos": # abre y cierra el talonario; al correr lo arrastra cerrado
			var rueda := func(a: float, veces: int) -> Array:
				var o := []
				for k in 9:
					o.append(["boleto_%d" % k, Vector3(0, 0, (k - 4) * a), 0.0, veces])
				return o
			return {
				"idle": [3.0, rueda.call(1.6, 1) + [["abanico", Vector3(4, 0, 5), 0.0, 1], ["cuello", Vector3(6, 0, 0), 0.0, 1], ["cabeza", Vector3(0, 24, 0), 0.0, 1], ["moco", Vector3(0, 0, 18), 0.2, 2], ["buche", "e", 0.12, 0.0, 1]]],
				"walk": [1.0, rueda.call(-2.4, 1) + _pasos(1, Vector3(28, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + [["cuello", Vector3(-16, 0, 0), 0.0, 2], ["cabeza", Vector3(14, 0, 0), 0.0, 2], ["moco", Vector3(14, 0, 12), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.5, rueda.call(-5.0, 1) + _pasos(1, Vector3(46, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + [["abanico", Vector3(30, 0, 0), 0.0, 1], ["cuello", Vector3(-24, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2]] + Salon._par("ala_*", Vector3(0, 0, 30), 0.0, 2)],
			}
		&"inspector_linterna": # camina por un pasillo que se mueve: se agarra de asientos que no están
			var cuelga := func(a: float) -> Array:
				return [["asa", Vector3(a, 0, a * 0.5), 0.2, 1], ["cartera", Vector3(0, 0, -a * 0.4), 0.3, 1], ["tira", Vector3(a, 0, a * 0.3), 0.45, 1], ["faldon", Vector3(a * 0.3, 0, 0), 0.4, 1]]
			return {
				"idle": [3.0, cuelga.call(9.0) + [["cabeza", Vector3(8, 40, 0), 0.0, 1], ["pinza_b", Vector3(14, 0, 0), 0.0, 4], ["saco", Vector3(2, 0, 3), 0.0, 1], ["antebrazo_i", Vector3(16, 0, 0), 0.0, 1], ["antebrazo_d", Vector3(8, 0, 0), 0.5, 1]]],
				"walk": [1.2, cuelga.call(18.0) + _pasos(1, Vector3(24, 0, 0)) + Salon._canas(1, Vector3(-22, 0, 0)) + [["cadera", "p", Vector3(0.05, 0.03, 0), 0.0, 1], ["saco", Vector3(0, 5, 7), 0.0, 1], ["cabeza", Vector3(0, 26, -6), 0.0, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["brazo_d", Vector3(12, 0, 0), 0.0, 1], ["pinza_b", Vector3(14, 0, 0), 0.0, 2]]],
				"run": [0.66, cuelga.call(30.0) + _pasos(1, Vector3(40, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + [["cadera", "p", Vector3(0, 0.07, 0), 0.0, 2], ["saco", Vector3(-10, 8, 4), 0.0, 1], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0.0, 1], ["pinza_b", Vector3(20, 0, 0), 0.0, 3]]],
			}
		&"semaforo_zancudo": # los brazos dan señales que no coinciden; la pesa va como péndulo
			var senas := func(a: float, b: float) -> Array:
				return [["brazo_d", Vector3(0, 0, a), 0.0, 1], ["brazo_i", Vector3(0, 0, a), 0.3, 1], ["tirante", Vector3(b, 0, b), 0.0, 1]]
			return {
				"idle": [3.6, senas.call(30.0, 8.0) + [["mastil", Vector3(2, 6, 2), 0.0, 1], ["ojo_alto", "e", 0.5, 0.0, 2], ["ojo_bajo", "e", 0.5, 0.5, 2]]],
				"walk": [1.4, senas.call(22.0, 18.0) + _pasos(1, Vector3(26, 0, 0)) + Salon._canas(1, Vector3(-24, 0, 0)) + [["cadera", "p", Vector3(0.06, 0.05, 0), 0.0, 2], ["mastil", Vector3(3, 0, -6), 0.0, 1]]],
				"run": [0.66, senas.call(44.0, 30.0) + _pasos(1, Vector3(42, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + [["cadera", "p", Vector3(0.05, 0.12, 0), 0.0, 2], ["mastil", Vector3(-10, 0, -8), 0.0, 1]]],
			}
		&"rino_quitapiedras": # pesado: la giba baja un tiempo después que la pata, y rasca el piso con la reja
			return {
				"idle": [3.2, [["cuello", Vector3(6, 6, 0), 0.0, 1], ["giba", "e", 0.06, 0.0, 1], ["cola", Vector3(0, 0, 30), 0.0, 3], ["bastidor", Vector3(0, 0, 3), 0.0, 4], ["pata_d0", Vector3(16, 0, 0), 0.0, 2], ["cana_d0", Vector3(-26, 0, 0), 0.0, 2]] + Salon._par("oreja_*", Vector3(0, 30, 0), 0.0, 3, 0.4)],
				"walk": [1.5, _pasos(2, Vector3(20, 0, 0)) + Salon._canas(2, Vector3(-18, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.035, 0), 0.0, 2], ["cuerpo", Vector3(1.5, 0, 3), 0.0, 1], ["giba", "p", Vector3(0, 0.04, 0), 0.3, 2], ["cuello", Vector3(7, 0, 0), 0.0, 2], ["cola", Vector3(14, 0, 16), 0.0, 2]]],
				"run": [0.66, _pasos(2, Vector3(36, 0, 0)) + Salon._canas(2, Vector3(-32, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(5, 0, 0), 0.25, 1], ["giba", "p", Vector3(0, 0.07, 0), 0.4, 1], ["cuello", Vector3(-8, 0, 0), 0.0, 1], ["cola", Vector3(-50, 0, 0), 0.0, 1]] + Salon._par("oreja_*", Vector3(-24, 0, 0), 0.0)],
			}
		&"tranvia_cachorro": # mueve la cola y con la cola se le mueve la caja entera
			var contento := func(a: float, veces: int) -> Array:
				return [["cola_0", Vector3(0, 0, a), 0.0, veces], ["cola_1", Vector3(0, 0, a), 0.12, veces], ["caja", Vector3(0, a * 0.16, a * 0.07), 0.0, veces], ["trole", Vector3(a * 0.2, 0, a * 0.25), 0.2, veces], ["campanita", Vector3(0, 0, a * 0.8), 0.1, veces]]
			return {
				"idle": [1.8, contento.call(34.0, 3) + [["lengua", Vector3(12, 0, 0), 0.0, 4], ["ceja_i", Vector3(0, 0, 10), 0.0, 1], ["ceja_d", Vector3(0, 0, 10), 0.0, 1], ["pupila_i", "p", Vector3(0.03, 0, 0), 0.0, 1], ["pupila_d", "p", Vector3(0.03, 0, 0), 0.0, 1]]],
				"walk": [0.9, contento.call(30.0, 1) + _rodar(2, 120.0) + [["caja", "p", Vector3(0, 0.05, 0), 0.0, 2], ["caja", Vector3(2.5, 0, 0), 0.25, 2], ["lengua", Vector3(16, 10, 0), 0.0, 2]]],
				"run": [0.5, contento.call(44.0, 1) + _rodar(2, 150.0) + [["caja", "p", Vector3(0, 0.14, 0), 0.0, 1], ["caja", Vector3(6, 0, 0), 0.25, 1], ["lengua", Vector3(28, 20, 0), 0.0, 1]]],
			}
		&"bicho_bolita": # las chapas se corren una sobre otra como fuelle; las patas van en ola
			var fuelle := func(a: float) -> Array:
				return _onda("chapa_%d", 5, Vector3(a, 0, 0), 0.12)
			return {
				"idle": [2.8, fuelle.call(3.0) + Salon._fila("pata_*", 5, Vector3(6, 0, 0), 0.1) + Salon._par("antena_*0", Vector3(14, 0, 10), 0.0, 2, 0.3) + [["cabeza", Vector3(6, 12, 0), 0.0, 1]]],
				"walk": [0.8, fuelle.call(5.0) + Salon._fila("pata_*", 5, Vector3(24, 0, 0), 0.2) + Salon._par("antena_*0", Vector3(10, 0, 8), 0.0, 1, 0.5) + [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 4]]],
				"run": [0.4, fuelle.call(9.0) + Salon._fila("pata_*", 5, Vector3(30, 0, 0), 0.2) + [["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 2], ["cuerpo", Vector3(4, 0, 4), 0.0, 1], ["frente", Vector3(-10, 0, 0), 0.0, 1]]],
			}
		&"grillo_timbre": # quieto, frota las alas contra el timbre; anda a saltitos y la borla queda atrás
			return {
				"idle": [2.2, Salon._par("elitro_*", Vector3(0, 9, -10), 0.0, 6) + Salon._par("antena_*0", Vector3(12, 0, 12), 0.0, 1, 0.4) + Salon._par("mandibula_*", Vector3(0, 0, 10), 0.0, 4) + [["boton", "p", Vector3(0, 0.02, 0), 0.0, 6], ["cordon", Vector3(14, 0, 10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [0.8, Salon._par("muslo_*", Vector3(14, 0, 0), 0.0) + Salon._par("tibia_*", Vector3(-20, 0, 0), 0.0) + _pasos(2, Vector3(0, 20, 0)) + Salon._canas(2, Vector3(0, 0, 10)) + Salon._par("antena_*0", Vector3(12, 0, 0), 0.2) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 1], ["cordon", Vector3(24, 0, 0), 0.3, 1]]],
				"run": [0.6, Salon._par("muslo_*", Vector3(34, 0, 0), 0.0) + Salon._par("tibia_*", Vector3(-44, 0, 0), 0.0) + _pasos(2, Vector3(0, 28, 0)) + Salon._par("elitro_*", Vector3(-20, 0, 20), 0.0, 1) + [["cuerpo", "p", Vector3(0, 0.36, 0), 0.0, 1], ["cuerpo", Vector3(10, 0, 0), 0.25, 1], ["cordon", Vector3(40, 0, 0), 0.3, 1]]],
			}
		&"banco_espera": # se acomoda, cruza una pata, mira el reloj que no tiene; andando castañetea
			return {
				"idle": [3.4, [["respaldo", Vector3(4, 0, 0), 0.0, 1], ["asiento", "p", Vector3(0.02, 0.012, 0), 0.0, 1], ["sombrero", Vector3(0, 0, 9), 0.0, 1], ["diario", Vector3(0, 10, 0), 0.2, 1], ["boca", "e", 0.3, 0.0, 1], ["pata_d0", Vector3(0, 0, -14), 0.0, 1], ["cana_d0", Vector3(16, 0, 0), 0.0, 3]]],
				"walk": [1.1, _pasos(2, Vector3(24, 0, 0)) + Salon._canas(2, Vector3(-20, 0, 0)) + [["asiento", "p", Vector3(0, 0.03, 0), 0.0, 2], ["asiento", Vector3(0, 3, 4), 0.0, 1], ["respaldo", Vector3(5, 0, 0), 0.0, 2], ["boca", "e", 0.5, 0.0, 4], ["sombrero", "p", Vector3(0, 0.05, 0), 0.2, 2]]],
				"run": [0.55, _pasos(2, Vector3(38, 0, 0)) + Salon._canas(2, Vector3(-34, 0, 0)) + [["asiento", "p", Vector3(0, 0.1, 0), 0.0, 1], ["asiento", Vector3(6, 0, 5), 0.25, 1], ["respaldo", Vector3(10, 0, 0), 0.0, 1], ["boca", "e", 0.8, 0.0, 2], ["sombrero", "p", Vector3(0, 0.12, 0), 0.2, 1], ["diario", "p", Vector3(0, 0.1, 0), 0.4, 1]]],
			}
		&"elefante_arenero": # cada paso le corre la arena de la tolva; la trompa va barriendo adelante
			var trompa := func(a: float, veces: int) -> Array:
				return _onda("trompa_%d", 4, Vector3(a * 0.5, 0, a), 0.14 * veces)
			return {
				"idle": [3.8, trompa.call(9.0, 1) + Salon._par("oreja_*", Vector3(0, 22, 0), 0.0, 2) + [["cuerpo", "p", Vector3(0.03, 0.012, 0), 0.0, 1], ["cabeza", Vector3(4, 8, 0), 0.0, 1], ["cola", Vector3(0, 0, 24), 0.0, 2], ["arena", "e", 0.1, 0.0, 1]]],
				"walk": [1.8, trompa.call(13.0, 1) + _pasos(2, Vector3(18, 0, 0)) + Salon._canas(2, Vector3(-18, 0, 0)) + Salon._par("oreja_*", Vector3(0, 14, 0), 0.0) + [["cuerpo", "p", Vector3(0.05, 0.03, 0), 0.0, 1], ["cuerpo", Vector3(1, 0, 3), 0.0, 1], ["arena", Vector3(6, 0, 6), 0.2, 1], ["pala", Vector3(8, 0, 6), 0.3, 1], ["cola", Vector3(10, 0, 14), 0.0, 1]]],
				"run": [0.8, trompa.call(8.0, 1) + _pasos(2, Vector3(30, 0, 0)) + Salon._canas(2, Vector3(-28, 0, 0)) + Salon._par("oreja_*", Vector3(0, 34, 0), 0.0) + [["trompa_0", Vector3(24, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["cabeza", Vector3(8, 0, 0), 0.0, 2], ["pala", Vector3(16, 0, 10), 0.2, 2], ["arena", "e", 0.2, 0.0, 2]]],
			}
		&"riel_encabritado": # la onda le corre de la cola a la cabeza, con el ruido y todo
			return {
				"idle": [2.8, _onda("lomo_%d", 8, Vector3(3.5, 2, 0), 0.1) + [["cabeza", Vector3(8, 14, 0), 0.0, 1], ["quijada", Vector3(-8, 0, 0), 0.0, 4]] + Salon._par("oreja_*", Vector3(20, 0, 0), 0.0, 3, 0.4)],
				"walk": [0.9, _onda("lomo_%d", 8, Vector3(9, 0, 0), 0.16) + _onda("crin_%d", 5, Vector3(0, 0, 14), 0.2) + [["cabeza", Vector3(12, 0, 0), 0.0, 1], ["lomo_0", "p", Vector3(0, 0.05, 0), 0.0, 1]]],
				"run": [0.5, _onda("lomo_%d", 8, Vector3(10, 0, 0), 0.18) + _onda("crin_%d", 5, Vector3(0, 0, 24), 0.2) + [["cabeza", Vector3(-16, 0, 0), 0.0, 1], ["lomo_0", "p", Vector3(0, 0.22, 0), 0.0, 1], ["quijada", Vector3(-16, 0, 0), 0.0, 1]]],
			}
		&"mono_pasamanos": # avanza con los brazos, de a dos manos, y las patas llegan después
			var cola := func(a: float) -> Array:
				return _onda("cola_%d", 4, Vector3(a * 0.4, 0, a), 0.14)
			return {
				"idle": [2.6, cola.call(12.0) + [["torso", Vector3(4, 0, 6), 0.0, 1], ["cabeza", Vector3(0, 26, 10), 0.0, 1], ["brazo_d", Vector3(26, 0, 0), 0.0, 1], ["correa_i", Vector3(16, 0, 10), 0.0, 2], ["correa_d", Vector3(16, 0, 10), 0.3, 2], ["hocico", "e", 0.15, 0.0, 3]]],
				"walk": [1.0, cola.call(16.0) + Salon._par("brazo_*", Vector3(34, 0, 0), 0.0, 1, 0.5) + Salon._par("antebrazo_*", Vector3(-14, 0, 0), 0.25, 1, 0.5) + _pasos(1, Vector3(20, 0, 0)) + Salon._canas(1, Vector3(-20, 0, 0)) + [["torso", Vector3(6, 8, 8), 0.0, 1], ["cadera", "p", Vector3(0.04, 0.05, 0), 0.0, 2]]],
				"run": [0.6, cola.call(24.0) + Salon._par("brazo_*", Vector3(50, 0, 0), 0.0) + Salon._par("pata_*0", Vector3(-40, 0, 0), 0.0) + Salon._par("cana_*0", Vector3(24, 0, 0), 0.0) + [["torso", Vector3(-18, 0, 0), 0.0, 1], ["cadera", "p", Vector3(0, 0.24, 0), 0.0, 1], ["cabeza", Vector3(14, 0, 0), 0.0, 1]]],
			}
		&"pelicano_equipaje": # vuela con el peso puesto: cada aletazo levanta y la bolsa vuelve a bajar
			var carga := func(a: float) -> Array:
				return [["bolsa", Vector3(a, 0, a * 0.6), 0.25, 1], ["valija", Vector3(0, 0, a), 0.4, 1], ["baul", Vector3(a * 0.8, 0, a * 0.6), 0.3, 1], ["manija", Vector3(a * 2.0, 0, 0), 0.4, 1]]
			return {
				"idle": [1.6, carga.call(6.0) + Salon._par("ala_*", Vector3(0, 0, 26), 0.0) + Salon._par("punta_*", Vector3(0, 0, 24), 0.82) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuello_0", Vector3(6, 0, 0), 0.0, 1], ["cabeza", Vector3(0, 16, 0), 0.0, 1]]],
				"walk": [1.1, carga.call(9.0) + Salon._par("ala_*", Vector3(0, 0, 34), 0.0) + Salon._par("punta_*", Vector3(0, 0, 32), 0.82) + [["cuerpo", "p", Vector3(0.05, 0.16, 0), 0.0, 1], ["cuerpo", Vector3(4, 0, 4), 0.0, 1], ["cuello_0", Vector3(-8, 0, 0), 0.0, 1]] + Salon._par("pata_*0", Vector3(16, 0, 0), 0.0, 1, 0.5)],
				"run": [0.6, carga.call(14.0) + Salon._par("ala_*", Vector3(0, 0, 44), 0.0) + Salon._par("punta_*", Vector3(0, 0, 40), 0.82) + [["cuerpo", "p", Vector3(0, 0.22, 0), 0.0, 1], ["cuerpo", Vector3(-10, 0, 6), 0.0, 1], ["cuello_0", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"jirafa_barrera": # las luces se turnan y el cuello amaga con bajar
			var luces := [["luz_i", "e", 1.0, 0.0, 3], ["luz_d", "e", 1.0, 0.5, 3], ["reflector_0", "e", 0.5, 0.0, 3], ["reflector_1", "e", 0.5, 0.5, 3]]
			return {
				"idle": [3.2, luces + _onda("cuello_%d", 5, Vector3(2.5, 0, 1.5), 0.08) + [["gozne", Vector3(-6, 0, 0), 0.0, 1], ["cabeza", Vector3(0, 20, 0), 0.0, 1], ["cola", Vector3(0, 0, 22), 0.0, 2], ["campana", Vector3(0, 0, 14), 0.0, 6]] + Salon._par("oreja_*", Vector3(0, 0, 18), 0.0, 3)],
				"walk": [1.5, luces + _onda("cuello_%d", 5, Vector3(4, 0, 0), 0.1) + _pasos(2, Vector3(22, 0, 0)) + Salon._canas(2, Vector3(-20, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cola", Vector3(12, 0, 12), 0.0, 1], ["campana", Vector3(0, 0, 18), 0.0, 4]]],
				"run": [0.75, luces + _onda("cuello_%d", 5, Vector3(7, 0, 0), 0.1) + _pasos(2, Vector3(36, 0, 0)) + Salon._canas(2, Vector3(-32, 0, 0)) + [["gozne", Vector3(-14, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(5, 0, 0), 0.25, 1], ["cola", Vector3(-40, 0, 0), 0.0, 1]]],
			}
		&"yacare_pinza": # nada en seco: la cola empuja y la panza no se despega
			var cola := func(a: float, t: float) -> Array:
				return _onda("cola_%d", 4, Vector3(0, a, 0), t)
			return {
				"idle": [3.6, cola.call(6.0, 0.12) + [["pinza_alta", Vector3(6, 0, 0), 0.0, 1], ["pinza_baja", Vector3(-4, 0, 0), 0.0, 1], ["resorte", "e", 0.12, 0.0, 1], ["cuerpo", "p", Vector3(0, 0.01, 0), 0.0, 1]] + Salon._par("pupila_*", Vector3(0, 14, 0), 0.0, 1)],
				"walk": [1.2, cola.call(14.0, 0.16) + _pasos(2, Vector3(22, 0, 10)) + Salon._canas(2, Vector3(0, 0, -8)) + [["cuerpo", Vector3(0, 7, 0), 0.0, 1], ["cuello", Vector3(0, -8, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 2]]],
				"run": [0.6, cola.call(22.0, 0.18) + _pasos(2, Vector3(34, 0, 14)) + Salon._canas(2, Vector3(0, 0, -12)) + [["cuerpo", Vector3(0, 10, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["pinza_alta", Vector3(12, 0, 0), 0.0, 1]]],
			}
	return {}


# --- Golpes: el gesto cae cuando cae el ataque (los tiempos de cada uno están en via.gd) ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "cuerpo"
	match id:
		&"zorra_manivela": # bombea: un golpe para adelante, otro para atrás, y el de adelante otra vez
			hit = "chasis"
			o["attack_a"] = [1.8, [[0.0, {}], [0.28, Salon._am({"p:chasis": Vector3(0, 0.02, 0.22), "balancin": Vector3(24, 0, 0), "biela": Vector3(-12, 0, 0), "cuello": Vector3(20, 0, 0), "rueda_*0": Vector3(60, 0, 0), "rueda_*1": Vector3(60, 0, 0)})], [0.5, Salon._am({"p:chasis": Vector3(0, 0, -0.5), "balancin": Vector3(-26, 0, 0), "biela": Vector3(12, 0, 0), "cuello": Vector3(-24, 0, 0), "mandibula": Vector3(-24, 0, 0), "rueda_*0": Vector3(-70, 0, 0), "rueda_*1": Vector3(-70, 0, 0)})], [0.85, Salon._am({"p:chasis": Vector3(0, 0, 0.45), "balancin": Vector3(26, 0, 0), "biela": Vector3(-12, 0, 0), "cola_0": Vector3(-40, 0, 0), "cola_1": Vector3(-30, 0, 0), "cabeza": Vector3(0, 70, 0), "rueda_*0": Vector3(60, 0, 0), "rueda_*1": Vector3(60, 0, 0)})], [1.2, Salon._am({"p:chasis": Vector3(0, 0, -0.6), "balancin": Vector3(-30, 0, 0), "biela": Vector3(14, 0, 0), "cuello": Vector3(-30, 0, 0), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(20, 0, 0), "rueda_*0": Vector3(-70, 0, 0), "rueda_*1": Vector3(-70, 0, 0)})], [1.8, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.35, {"balancin": Vector3(26, 0, 0), "biela": Vector3(-12, 0, 0), "cuello": Vector3(16, 0, 0)}], [0.65, {"balancin": Vector3(-26, 0, 0), "biela": Vector3(12, 0, 0), "cuello": Vector3(-10, 0, 0)}], [0.95, Salon._am({"balancin": Vector3(26, 0, 0), "biela": Vector3(-12, 0, 0), "cuello": Vector3(34, 0, 0), "mandibula": Vector3(-36, 0, 0), "oreja_*": Vector3(-30, 0, 0)})], [1.4, {"cuello": Vector3(8, 0, 0), "cabeza": Vector3(0, 54, 0), "balancin": Vector3(-20, 0, 0)}], [2.1, {"cuello": Vector3(8, 0, 0), "cabeza": Vector3(0, -54, 0), "balancin": Vector3(20, 0, 0)}], [2.8, {"cuello": Vector3(8, 0, 0), "cabeza": Vector3(0, 54, 0), "balancin": Vector3(-20, 0, 0), "mandibula": Vector3(-16, 0, 0)}], [3.6, {}]]]
		&"durmiente_sonambulo": # se le cae la cabeza de sueño y todavía dormido se da vuelta para el otro lado
			o["attack_a"] = [1.85, [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(16, 0, 0), "brazo_*": Vector3(-30, 0, 0), "gorro_1": Vector3(-30, 0, 0), "e:boca": Vector3(1.5, 1.8, 1)})], [0.55, Salon._am({"cuerpo": Vector3(-64, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2), "pata_*0": Vector3(56, 0, 0), "brazo_*": Vector3(50, 0, 0), "gorro_1": Vector3(40, 0, 0), "gorro_2": Vector3(30, 0, 0)})], [0.85, Salon._am({"cuerpo": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2), "pata_*0": Vector3(52, 0, 0), "brazo_*": Vector3(50, 0, 0)})], [1.15, Salon._am({"cuerpo": Vector3(-52, 0, -62), "p:cuerpo": Vector3(0.35, 0.1, -0.2), "pata_*0": Vector3(40, 0, 0), "brazo_*": Vector3(20, 0, 40), "gorro_1": Vector3(0, 0, -30)})], [1.85, {}]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.5, Salon._am({"cuerpo": Vector3(12, 0, 8), "e:boca": Vector3(1.8, 2.4, 1), "brazo_*": Vector3(30, 0, 0)})], [0.95, Salon._am({"cuerpo": Vector3(-10, 0, 0), "brazo_*": Vector3(-14, 0, 0), "parpado_*": Vector3(-14, 0, 0), "gorro_1": Vector3(30, 0, 0)})], [1.4, {"cuerpo": Vector3(0, 0, 14), "p:cuerpo": Vector3(-0.2, 0.06, 0), "pata_d0": Vector3(0, 0, 18), "gorro_1": Vector3(0, 0, -24)}], [2.05, {"cuerpo": Vector3(0, 0, -14), "p:cuerpo": Vector3(0.2, 0.06, 0), "pata_i0": Vector3(0, 0, -18), "gorro_1": Vector3(0, 0, 24)}], [2.7, {"cuerpo": Vector3(0, 0, 14), "p:cuerpo": Vector3(-0.2, 0.06, 0), "pata_d0": Vector3(0, 0, 18), "gorro_1": Vector3(0, 0, -24), "e:boca": Vector3(1.6, 2.0, 1)}], [3.7, {}]]]
		&"vibora_cambio": # las dos agujas de la boca pican abiertas, se juntan y pican al medio
			hit = "cuello_0"
			o["attack_a"] = [1.75, [[0.0, {}], [0.32, {"cuello_0": Vector3(24, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(-30, 0, 0), "aguja_i": Vector3(0, 26, 0), "aguja_d": Vector3(0, -26, 0), "mandibula": Vector3(-30, 0, 0)}], [0.5, {"cuello_0": Vector3(-42, 0, 0), "cuello_1": Vector3(-16, 0, 0), "cuello_2": Vector3(20, 0, 0), "cabeza": Vector3(16, 0, 0), "aguja_i": Vector3(0, 40, 0), "aguja_d": Vector3(0, -40, 0), "p:lengua": Vector3(0, 0, -0.1)}], [0.75, {"cuello_0": Vector3(4, 0, 0), "cuello_1": Vector3(10, 0, 0), "cuello_2": Vector3(-14, 0, 0), "mandibula": Vector3(-34, 0, 0)}], [0.95, {"cuello_0": Vector3(-42, 0, 0), "cuello_1": Vector3(-14, 0, 0), "cuello_2": Vector3(26, 0, 0), "cabeza": Vector3(14, 0, 0), "aguja_i": Vector3(0, -8, 0), "aguja_d": Vector3(0, 8, 0), "p:lengua": Vector3(0, 0, -0.25)}], [1.75, {}]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.45, {"cuello_0": Vector3(14, 30, 0), "cuello_2": Vector3(0, -20, 0), "farol": Vector3(0, 90, 0), "contrapeso": Vector3(0, 0, 40)}], [0.95, {"cuello_0": Vector3(-6, -34, 0), "cuello_2": Vector3(0, 20, 0), "farol": Vector3(0, -40, 0), "mandibula": Vector3(-26, 0, 0), "contrapeso": Vector3(0, 0, -50)}], [1.7, {"cuello_0": Vector3(-6, -28, 0), "cabeza": Vector3(0, 0, 14), "farol": Vector3(0, -40, 0), "contrapeso": Vector3(0, 0, -50)}], [2.0, {"cuello_0": Vector3(-6, 34, 0), "cuello_2": Vector3(0, -20, 0), "farol": Vector3(0, 90, 0), "mandibula": Vector3(-26, 0, 0), "contrapeso": Vector3(0, 0, 50)}], [2.8, {"cuello_0": Vector3(-6, 28, 0), "cabeza": Vector3(0, 0, -14), "farol": Vector3(0, 90, 0), "contrapeso": Vector3(0, 0, 50)}], [3.7, {}]]]
		&"carnero_tope": # un cabezazo con los dos topes; los resortes lo devuelven y con el envión pisa
			o["attack_a"] = [1.85, [[0.0, {}], [0.35, Salon._am({"p:cuerpo": Vector3(0, -0.02, 0.3), "cuello": Vector3(-26, 0, 0), "cabeza": Vector3(-10, 0, 0), "pata_*0": Vector3(24, 0, 0), "pata_*1": Vector3(20, 0, 0)})], [0.55, Salon._am({"p:cuerpo": Vector3(0, 0.05, -0.55), "cuello": Vector3(-34, 0, 0), "p:tope_*": Vector3(0, 0, 0.12), "pata_*0": Vector3(-26, 0, 0), "pata_*1": Vector3(-36, 0, 0)})], [0.85, Salon._am({"p:cuerpo": Vector3(0, 0.2, 0.05), "cuerpo": Vector3(26, 0, 0), "cuello": Vector3(20, 0, 0), "pata_*0": Vector3(50, 0, 0), "cana_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(-24, 0, 0)})], [1.2, Salon._am({"p:cuerpo": Vector3(0, 0, -0.25), "cuerpo": Vector3(-6, 0, 0), "cuello": Vector3(-12, 0, 0), "pata_*0": Vector3(6, 0, 0), "pata_*1": Vector3(-6, 0, 0)})], [1.85, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.4, {"cuello": Vector3(-20, 0, 0), "pata_d0": Vector3(34, 0, 0), "cana_d0": Vector3(-50, 0, 0)}], [0.7, {"cuello": Vector3(-24, 0, 0), "pata_d0": Vector3(-18, 0, 0), "p:cuerpo": Vector3(0, 0, 0.1)}], [1.0, Salon._am({"cuello": Vector3(30, 0, 0), "p:tope_*": Vector3(0, 0, -0.06), "oreja_*": Vector3(0, 0, -20), "cuerpo": Vector3(5, 0, 0)})], [1.55, {"cuello": Vector3(10, 0, 0), "cabeza": Vector3(0, 30, 0)}], [1.95, Salon._am({"cuello": Vector3(-36, 0, 0), "p:tope_*": Vector3(0, 0, 0.14), "p:cuerpo": Vector3(0, 0, -0.2)})], [2.4, Salon._am({"cuello": Vector3(10, 0, 0), "p:tope_*": Vector3(0, 0, -0.05), "cabeza": Vector3(0, 0, 16)})], [3.4, {}]]]
		&"ciguena_trole": # clava el pico lejos y lo trae arrastrando, con la chispa volviendo por el piso
			o["attack_a"] = [1.8, [[0.0, {}], [0.28, Salon._am({"cuello_0": Vector3(36, 0, 0), "cuello_1": Vector3(20, 0, 0), "cabeza": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 24)})], [0.45, Salon._am({"cuerpo": Vector3(-24, 0, 0), "pata_*0": Vector3(24, 0, 0), "cuello_0": Vector3(-54, 0, 0), "cuello_1": Vector3(-24, 0, 0), "cabeza": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, 50), "trole": Vector3(-20, 0, 0)})], [1.05, Salon._am({"cuerpo": Vector3(-8, 0, 0), "pata_*0": Vector3(8, 0, 0), "cuello_0": Vector3(-40, 0, 0), "cuello_1": Vector3(16, 0, 0), "cabeza": Vector3(-26, 0, 0), "ala_*": Vector3(0, 0, 14), "e:chispa": Vector3(2, 2, 2)})], [1.8, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.5, Salon._am({"cuerpo": Vector3(12, 0, 0), "pata_*0": Vector3(-12, 0, 0), "trole": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 20)})], [1.0, Salon._am({"cuerpo": Vector3(6, 0, 0), "pata_*0": Vector3(-6, 0, 0), "trole": Vector3(24, 0, 0), "horquilla": Vector3(-20, 0, 0), "e:chispa": Vector3(3, 3, 3), "ala_*": Vector3(0, 0, 60), "cuello_0": Vector3(24, 0, 0)})], [1.9, Salon._am({"trole": Vector3(24, 0, 16), "e:chispa": Vector3(1.6, 1.6, 1.6), "ala_*": Vector3(0, 0, 54), "cuello_0": Vector3(24, 0, 0), "cabeza": Vector3(0, 0, 20)})], [2.05, Salon._am({"cuerpo": Vector3(-14, 0, 0), "pata_*0": Vector3(14, 0, 0), "trole": Vector3(-34, 0, 0), "e:chispa": Vector3(4, 4, 4), "ala_*": Vector3(0, 0, -10), "cuello_0": Vector3(-30, 0, 0), "pico_bajo": Vector3(-24, 0, 0)})], [3.4, {}]]]
		&"mantis_pantografo": # los brazos se abren en rombo y se cierran de golpe en la punta
			o["attack_a"] = [1.85, [[0.0, {}], [0.3, Salon._am({"torax": Vector3(24, 0, 0), "brazo_*": Vector3(-30, 0, 0), "antebrazo_*": Vector3(40, 0, 0)})], [0.5, Salon._am({"torax": Vector3(-14, 0, 0), "brazo_*": Vector3(40, 0, 44), "antebrazo_*": Vector3(-20, 0, -20), "elitro_*": Vector3(14, 0, -24)})], [0.75, Salon._am({"torax": Vector3(-20, 0, 0), "brazo_*": Vector3(50, 0, 26), "antebrazo_*": Vector3(-46, 0, -46), "cruz_*": Vector3(20, 0, 0)})], [1.2, Salon._am({"torax": Vector3(-28, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25), "brazo_*": Vector3(60, 0, -14), "antebrazo_*": Vector3(-64, 0, 0), "cruz_*": Vector3(30, 0, 0), "cabeza": Vector3(20, 0, 0)})], [1.85, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.55, Salon._am({"torax": Vector3(30, 0, 0), "brazo_*": Vector3(30, 0, 50), "antebrazo_*": Vector3(-30, 0, 0), "elitro_*": Vector3(20, 0, -40), "cabeza": Vector3(-20, 0, 0)})], [0.95, Salon._am({"torax": Vector3(16, 0, 0), "brazo_*": Vector3(40, 0, -30), "antebrazo_*": Vector3(-40, 0, 0), "elitro_*": Vector3(20, 0, -40)})], [1.6, {"torax": Vector3(10, 24, 0), "brazo_i": Vector3(50, 0, 20), "brazo_d": Vector3(10, 0, 0), "cabeza": Vector3(0, 40, 0)}], [2.2, {"torax": Vector3(10, -24, 0), "brazo_d": Vector3(50, 0, -20), "brazo_i": Vector3(10, 0, 0), "cabeza": Vector3(0, -40, 0)}], [3.4, {}]]]
		&"pavo_boletos": # pica cinco veces en semicírculo, de izquierda a derecha, sin perder la cuenta
			o["attack_a"] = [1.55, [[0.0, {}], [0.25, {"cuello": Vector3(24, 40, 0), "cabeza": Vector3(-16, 0, 0), "abanico": Vector3(-8, 0, 0)}], [0.4, {"cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-74, 46, 0), "cabeza": Vector3(20, 0, 0)}], [0.47, {"cuello": Vector3(-40, 34, 0)}], [0.54, {"cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-78, 22, 0), "cabeza": Vector3(20, 0, 0)}], [0.61, {"cuello": Vector3(-40, 10, 0)}], [0.68, {"cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-80, 0, 0), "cabeza": Vector3(20, 0, 0)}], [0.75, {"cuello": Vector3(-40, -10, 0)}], [0.82, {"cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-78, -22, 0), "cabeza": Vector3(20, 0, 0)}], [0.89, {"cuello": Vector3(-40, -34, 0)}], [0.96, {"cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-74, -46, 0), "cabeza": Vector3(20, 0, 0)}], [1.55, {}]]]
			var cerrado := {"abanico": Vector3(34, 0, 0), "cuello": Vector3(-20, 0, 0)}
			for k in 9:
				cerrado["boleto_%d" % k] = Vector3(0, 0, (k - 4) * -15.0)
			o["attack_b"] = [3.5, [[0.0, {}], [0.55, Salon._am(cerrado)], [0.95, Salon._am({"abanico": Vector3(-14, 0, 0), "cuello": Vector3(20, 0, 0), "ala_*": Vector3(0, 0, 50), "e:abanico": Vector3(1.15, 1.15, 1)})], [1.45, {"abanico": Vector3(-14, 0, 24), "cabeza": Vector3(0, 40, 0)}], [2.0, {"abanico": Vector3(-14, 0, -24), "cabeza": Vector3(0, 0, 0), "cuello": Vector3(12, 0, 0)}], [2.6, {"abanico": Vector3(-14, 0, 12), "cabeza": Vector3(0, -40, 0)}], [3.5, {}]]]
		&"inspector_linterna": # tres linternazos de revés, un paso adelante en cada uno
			hit = "cadera"
			o["attack_a"] = [1.8, [[0.0, {}], [0.3, {"saco": Vector3(4, -40, 0), "brazo_d": Vector3(20, 0, 60), "antebrazo_d": Vector3(-20, 0, 0)}], [0.5, {"p:cadera": Vector3(0, 0, -0.15), "saco": Vector3(-10, 44, 0), "brazo_d": Vector3(54, 0, -20), "antebrazo_d": Vector3(-30, 0, 0), "asa": Vector3(-20, 0, 40), "pata_d0": Vector3(20, 0, 0), "pata_i0": Vector3(-16, 0, 0)}], [0.77, {"p:cadera": Vector3(0, 0, -0.35), "saco": Vector3(-14, -44, 0), "brazo_d": Vector3(60, 0, 40), "antebrazo_d": Vector3(-34, 0, 0), "asa": Vector3(-20, 0, -40), "pata_i0": Vector3(24, 0, 0), "pata_d0": Vector3(-20, 0, 0)}], [1.04, {"p:cadera": Vector3(0, -0.02, -0.55), "saco": Vector3(-20, 50, 0), "brazo_d": Vector3(72, 0, -20), "antebrazo_d": Vector3(-40, 0, 0), "asa": Vector3(-30, 0, 40), "pata_d0": Vector3(28, 0, 0), "pata_i0": Vector3(-26, 0, 0), "faldon": Vector3(16, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.5, {"saco": Vector3(6, 0, 0), "brazo_i": Vector3(60, 0, 0), "antebrazo_i": Vector3(30, 0, 0), "cabeza": Vector3(-20, -30, 0), "pinza_b": Vector3(20, 0, 0)}], [1.0, {"saco": Vector3(8, 0, 0), "brazo_d": Vector3(130, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "asa": Vector3(-60, 0, 0), "e:farol": Vector3(1.3, 1.3, 1.3)}], [1.35, {"saco": Vector3(8, 12, 0), "brazo_d": Vector3(130, 0, 24), "antebrazo_d": Vector3(-30, 0, 0), "asa": Vector3(-60, 0, 30)}], [1.75, {"saco": Vector3(8, -12, 0), "brazo_d": Vector3(130, 0, -14), "antebrazo_d": Vector3(-30, 0, 0), "asa": Vector3(-60, 0, -30)}], [2.3, {"saco": Vector3(-4, 0, 0), "brazo_d": Vector3(40, 0, 0), "cabeza": Vector3(16, 0, 0)}], [2.75, {"saco": Vector3(12, 0, 0), "brazo_d": Vector3(140, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "asa": Vector3(-70, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:farol": Vector3(1.6, 1.6, 1.6)}], [3.8, {}]]]
		&"semaforo_zancudo": # un brazo a la derecha, el otro a la izquierda, y lo que queda, de punta
			hit = "cadera"
			o["attack_a"] = [1.95, [[0.0, {}], [0.35, {"brazo_d": Vector3(0, 0, 70), "brazo_i": Vector3(0, 0, -20), "mastil": Vector3(0, 0, 8)}], [0.55, {"brazo_d": Vector3(0, 0, -74), "mastil": Vector3(-14, 0, -18), "tirante": Vector3(0, 0, 24)}], [0.85, {"brazo_d": Vector3(0, 0, -60), "brazo_i": Vector3(0, 0, -70), "mastil": Vector3(-6, 0, 6)}], [1.05, {"brazo_d": Vector3(0, 0, -40), "brazo_i": Vector3(0, 0, 74), "mastil": Vector3(-14, 0, 18), "tirante": Vector3(0, 0, -24)}], [1.5, Salon._am({"p:cadera": Vector3(0, -0.12, -0.15), "brazo_*": Vector3(0, 70, 0), "mastil": Vector3(-46, 0, 0), "pata_*0": Vector3(26, 0, 0), "cana_*0": Vector3(-26, 0, 0)})], [1.95, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.5, {"brazo_d": Vector3(0, 0, 80), "brazo_i": Vector3(0, 0, -80), "mastil": Vector3(6, 0, 0), "e:ojo_alto": Vector3(1.4, 1.4, 1.4)}], [1.0, {"brazo_d": Vector3(0, 0, 0), "brazo_i": Vector3(0, 0, -80), "mastil": Vector3(0, 30, 0), "e:ojo_bajo": Vector3(1.6, 1.6, 1.6)}], [1.9, {"brazo_d": Vector3(0, 0, -10), "brazo_i": Vector3(0, 0, -80), "mastil": Vector3(0, 30, 0), "e:ojo_bajo": Vector3(1.6, 1.6, 1.6)}], [2.2, {"brazo_d": Vector3(0, 0, 80), "brazo_i": Vector3(0, 0, 0), "mastil": Vector3(0, -30, 0), "e:ojo_alto": Vector3(1.6, 1.6, 1.6)}], [3.0, {"brazo_d": Vector3(0, 0, 80), "brazo_i": Vector3(0, 0, 10), "mastil": Vector3(0, -30, 0)}], [3.8, {}]]]
		&"rino_quitapiedras": # mete la cuña abajo y camina tres pasos levantando lo que encuentra
			o["attack_a"] = [1.95, [[0.0, {}], [0.4, Salon._am({"p:cuerpo": Vector3(0, 0, 0.25), "cuello": Vector3(-14, 0, 0), "bastidor": Vector3(-6, 0, 0), "pata_*0": Vector3(18, 0, 0), "pata_*1": Vector3(18, 0, 0)})], [0.6, {"p:cuerpo": Vector3(0, 0, -0.2), "cuello": Vector3(-10, 0, 0), "pata_i0": Vector3(26, 0, 0), "pata_d0": Vector3(-20, 0, 0), "pata_i1": Vector3(-20, 0, 0), "pata_d1": Vector3(20, 0, 0)}], [0.73, {"p:cuerpo": Vector3(0, 0, -0.45), "cuello": Vector3(4, 0, 0), "pata_i0": Vector3(-20, 0, 0), "pata_d0": Vector3(26, 0, 0), "pata_i1": Vector3(20, 0, 0), "pata_d1": Vector3(-20, 0, 0)}], [0.86, {"p:cuerpo": Vector3(0, 0.02, -0.7), "cuello": Vector3(26, 0, 0), "cabeza": Vector3(14, 0, 0), "pata_i0": Vector3(24, 0, 0), "pata_d0": Vector3(-20, 0, 0), "giba": Vector3(-10, 0, 0)}], [1.95, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.35, {"cuello": Vector3(-10, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_d0": Vector3(-40, 0, 0)}], [0.7, Salon._am({"cuerpo": Vector3(9, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0), "cuello": Vector3(28, 0, 0), "pata_*0": Vector3(24, 0, 0), "cana_*0": Vector3(-46, 0, 0), "pata_*1": Vector3(-9, 0, 0)})], [1.0, {"cuerpo": Vector3(-3, 0, 0), "cuello": Vector3(-8, 0, 0), "p:giba": Vector3(0, -0.06, 0)}], [1.4, {"cuello": Vector3(0, 20, 0), "cabeza": Vector3(0, 0, 14)}], [1.7, {"cuello": Vector3(0, -20, 0), "cabeza": Vector3(0, 0, -14)}], [2.0, {"cuello": Vector3(0, 20, 0), "cabeza": Vector3(0, 0, 14)}], [2.3, {"cuello": Vector3(16, -20, 0), "cabeza": Vector3(10, 0, -14)}], [3.4, {}]]]
		&"tranvia_cachorro": # salta con las cuatro ruedas, cae sentado y da el coletazo de contento
			hit = "caja"
			o["attack_a"] = [1.8, [[0.0, {}], [0.2, Salon._am({"p:caja": Vector3(0, 0.0, 0.1), "e:ventanal": Vector3(1.04, 0.85, 1), "ceja_*": Vector3(0, 0, 16), "lengua": Vector3(-20, 0, 0)})], [0.36, Salon._am({"p:caja": Vector3(0, 0.6, -0.4), "caja": Vector3(16, 0, 0), "rueda_*0": Vector3(-70, 0, 0), "rueda_*1": Vector3(70, 0, 0), "lengua": Vector3(40, 0, 0)})], [0.5, Salon._am({"p:caja": Vector3(0, 0.02, -0.7), "e:ventanal": Vector3(1.06, 0.8, 1.02), "ceja_*": Vector3(0, 0, -16)})], [1.0, {"p:caja": Vector3(0, 0, -0.4), "caja": Vector3(0, -24, 0), "cola_0": Vector3(30, 0, 70), "cola_1": Vector3(0, 0, 40)}], [1.2, {"p:caja": Vector3(0, 0, -0.2), "caja": Vector3(0, 24, 0), "cola_0": Vector3(30, 0, -70), "cola_1": Vector3(0, 0, -40)}], [1.8, {}]]]
			o["attack_b"] = [3.9, [[0.0, {}], [0.4, {"caja": Vector3(4, 0, 0), "campanita": Vector3(0, 0, 50), "cola_0": Vector3(0, 0, 50), "trole": Vector3(-20, 0, 0)}], [0.7, {"caja": Vector3(4, 0, 0), "campanita": Vector3(0, 0, -50), "cola_0": Vector3(0, 0, -50)}], [0.95, {"p:caja": Vector3(0, 0.08, 0), "caja": Vector3(8, 0, 0), "campanita": Vector3(0, 0, 50), "lengua": Vector3(30, 0, 0)}], [1.45, {"caja": Vector3(0, 100, 0), "cola_0": Vector3(0, 0, 50)}], [1.95, {"caja": Vector3(0, 200, 0), "cola_0": Vector3(0, 0, -50)}], [2.45, {"caja": Vector3(0, 300, 0), "cola_0": Vector3(0, 0, 50)}], [2.8, {"caja": Vector3(0, 360, 4), "p:caja": Vector3(0, 0.05, 0), "lengua": Vector3(34, 0, 0)}], [3.9, {"caja": Vector3(0, 360, 0)}]]]
		&"bicho_bolita": # se cierra, sale rodando por la derecha y vuelve de espaldas por la izquierda
			var ovillo := func(d: Dictionary) -> Dictionary:
				d.merge(Salon._am({"cabeza": Vector3(-50, 0, 0), "p:cabeza": Vector3(0, -0.12, 0.2), "chapa_3": Vector3(-24, 0, 0), "chapa_4": Vector3(-34, 0, 0)}))
				for k in 5:
					d.merge(Salon._am({"pata_*%d" % k: Vector3(0, 0, -44)}))
				return d
			o["attack_a"] = [1.8, [[0.0, {}], [0.3, ovillo.call({"p:cuerpo": Vector3(0, 0.05, 0.2)})], [0.5, ovillo.call({"p:cuerpo": Vector3(0.4, 0.26, -0.4), "cuerpo": Vector3(-110, 0, 0)})], [0.68, ovillo.call({"p:cuerpo": Vector3(0.6, 0.26, -1.3), "cuerpo": Vector3(-230, 0, 0)})], [0.86, ovillo.call({"p:cuerpo": Vector3(0, 0.26, -1.7), "cuerpo": Vector3(-300, 0, 0)})], [1.05, ovillo.call({"p:cuerpo": Vector3(-0.6, 0.26, -1.3), "cuerpo": Vector3(-230, 0, 0)})], [1.25, ovillo.call({"p:cuerpo": Vector3(-0.4, 0.26, -0.4), "cuerpo": Vector3(-110, 0, 0)})], [1.45, ovillo.call({"p:cuerpo": Vector3(0, 0.05, 0)})], [1.8, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0.05, 0), "cuerpo": Vector3(12, 0, 0), "antena_*0": Vector3(-30, 0, 0)})], [0.95, ovillo.call({"p:cuerpo": Vector3(0, 0.07, 0)})], [1.3, ovillo.call({"p:cuerpo": Vector3(0, 0.07, 0), "cuerpo": Vector3(0, 120, 0)})], [1.65, ovillo.call({"p:cuerpo": Vector3(0, 0.07, 0), "cuerpo": Vector3(0, 240, 0)})], [2.0, ovillo.call({"p:cuerpo": Vector3(0, 0.07, 0), "cuerpo": Vector3(0, 360, 0)})], [2.3, ovillo.call({"p:cuerpo": Vector3(0, 0.07, 0), "cuerpo": Vector3(0, 480, 0)})], [2.6, ovillo.call({"p:cuerpo": Vector3(0, 0.07, 0), "cuerpo": Vector3(0, 600, 0)})], [2.95, Salon._am({"p:cuerpo": Vector3(0, 0.25, 0), "cuerpo": Vector3(14, 720, 0), "antena_*0": Vector3(30, 0, 20)})], [3.8, {"cuerpo": Vector3(0, 720, 0)}]]]
		&"grillo_timbre": # din con el botón, don con las patas abiertas, din otra vez
			o["attack_a"] = [1.8, [[0.0, {}], [0.2, Salon._am({"elitro_*": Vector3(-24, 0, 20), "p:cuerpo": Vector3(0, -0.06, 0), "muslo_*": Vector3(-6, 0, 0), "tibia_*": Vector3(14, 0, 0)})], [0.4, Salon._am({"p:boton": Vector3(0, -0.05, 0), "e:timbre": Vector3(1.25, 0.85, 1.25), "elitro_*": Vector3(4, 0, -6)})], [0.62, Salon._am({"elitro_*": Vector3(-30, 0, 30), "p:cuerpo": Vector3(0, 0.14, 0), "antena_*0": Vector3(-30, 0, 0)})], [0.85, Salon._am({"elitro_*": Vector3(-10, 30, -40), "e:timbre": Vector3(1.1, 1.3, 1.1), "p:cuerpo": Vector3(0, -0.04, 0), "antena_*0": Vector3(20, 0, 40), "mandibula_*": Vector3(0, 0, 24)})], [1.1, Salon._am({"elitro_*": Vector3(-24, 0, 20)})], [1.35, Salon._am({"p:boton": Vector3(0, -0.05, 0), "e:timbre": Vector3(1.25, 0.85, 1.25), "elitro_*": Vector3(4, 0, -6)})], [1.8, {}]]]
			var frena := Salon._am({"e:timbre": Vector3(1.3, 0.9, 1.3), "p:boton": Vector3(0, -0.05, 0), "elitro_*": Vector3(-10, 20, -30), "cuerpo": Vector3(-6, 0, 0)})
			var arranca := Salon._am({"cuerpo": Vector3(12, 0, 0), "cordon": Vector3(50, 0, 0), "elitro_*": Vector3(-20, 0, 14), "antena_*0": Vector3(-26, 0, 0)})
			o["attack_b"] = [3.9, [[0.0, {}], [0.6, Salon._am({"cordon": Vector3(-30, 0, 0), "cuerpo": Vector3(8, 0, 0), "cabeza": Vector3(0, 40, 0)})], [0.95, arranca], [1.55, frena], [1.85, arranca], [2.3, frena], [2.65, arranca], [3.1, frena], [3.9, {}]]]
		&"banco_espera": # se corre, ofrece, y cierra el respaldo contra los que se sentaron mal
			hit = "asiento"
			o["attack_a"] = [1.9, [[0.0, {}], [0.3, {"p:asiento": Vector3(0.18, 0, 0), "asiento": Vector3(0, 0, -4), "respaldo": Vector3(10, 0, 0)}], [0.55, {"p:asiento": Vector3(-0.18, 0.02, 0), "asiento": Vector3(0, 0, 4), "respaldo": Vector3(24, 0, 0), "sombrero": Vector3(0, 0, -16)}], [0.9, Salon._am({"p:asiento": Vector3(0, 0.2, -0.3), "asiento": Vector3(18, 0, 0), "respaldo": Vector3(34, 0, 0), "pata_*0": Vector3(24, 0, 0), "e:boca": Vector3(1, 1.8, 1)})], [1.1, Salon._am({"p:asiento": Vector3(0, 0.02, -0.55), "asiento": Vector3(-6, 0, 0), "respaldo": Vector3(-74, 0, 0), "pata_*0": Vector3(6, 0, 0), "pata_*1": Vector3(6, 0, 0)})], [1.9, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.5, {"asiento": Vector3(0, 0, 5), "p:asiento": Vector3(0, 0.05, 0), "diario": Vector3(0, 40, 0)}], [1.0, {"asiento": Vector3(0, 0, -5), "p:asiento": Vector3(0, 0.05, 0), "respaldo": Vector3(16, 0, 0), "e:boca": Vector3(1, 1.6, 1)}], [1.45, {"respaldo": Vector3(8, 0, 0), "ojo_i": Vector3(0, 0, 10), "ojo_d": Vector3(0, 0, -10)}], [2.35, Salon._am({"p:asiento": Vector3(0, 0.0, 0), "respaldo": Vector3(20, 0, 0), "e:ojo_*": Vector3(1, 0.3, 1)})], [2.75, Salon._am({"p:asiento": Vector3(0, 0.34, 0), "asiento": Vector3(0, 0, 10), "respaldo": Vector3(-20, 0, 0), "pata_*0": Vector3(-10, 0, 0), "pata_*1": Vector3(10, 0, 0), "p:sombrero": Vector3(0, 0.25, 0), "e:ojo_*": Vector3(1.2, 1.8, 1), "e:boca": Vector3(1.1, 2, 1)})], [3.8, {}]]]
		&"elefante_arenero": # toma aire, estira la trompa y sopla de menor a mayor
			o["attack_a"] = [1.95, [[0.0, {}], [0.38, Salon._am({"cabeza": Vector3(16, 0, 0), "trompa_0": Vector3(-30, 0, 0), "trompa_1": Vector3(-34, 0, 0), "trompa_2": Vector3(-40, 0, 0), "e:trompa_0": Vector3(1.2, 1, 1.2), "oreja_*": Vector3(0, 30, 0)})], [0.6, Salon._am({"cabeza": Vector3(4, 0, 0), "trompa_0": Vector3(42, 0, 0), "trompa_1": Vector3(20, 0, 0), "trompa_2": Vector3(-10, 0, 0), "trompa_3": Vector3(-20, 0, 0), "e:trompa_2": Vector3(1.2, 1, 1.2), "oreja_*": Vector3(0, -26, 0)})], [0.92, Salon._am({"cabeza": Vector3(10, 0, 0), "trompa_0": Vector3(56, 0, 0), "trompa_1": Vector3(20, 0, 0), "trompa_2": Vector3(-14, 0, 0), "trompa_3": Vector3(-26, 0, 0), "e:boquilla": Vector3(1.8, 1.2, 1.8), "oreja_*": Vector3(0, -36, 0), "e:arena": Vector3(0.8, 0.6, 0.8)})], [1.95, {}]]]
			o["attack_b"] = [3.9, [[0.0, {}], [0.5, Salon._am({"cuerpo": Vector3(7, 0, 0), "p:cuerpo": Vector3(0, 0.04, 0), "pata_*0": Vector3(24, 0, 0), "cana_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(-7, 0, 0), "trompa_0": Vector3(50, 0, 0), "trompa_1": Vector3(30, 0, 0), "trompa_2": Vector3(30, 0, 0), "oreja_*": Vector3(0, 30, 0)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, -0.01, 0), "cabeza": Vector3(-10, 0, 0), "oreja_*": Vector3(0, -30, 0), "pala": Vector3(-20, 0, 30), "arena": Vector3(12, 0, 0)})], [1.5, {"trompa_0": Vector3(20, 0, 30), "trompa_1": Vector3(0, 0, 26), "trompa_2": Vector3(0, 0, 20), "cabeza": Vector3(0, 16, 0)}], [2.2, {"trompa_0": Vector3(20, 0, -30), "trompa_1": Vector3(0, 0, -26), "trompa_2": Vector3(0, 0, -20), "cabeza": Vector3(0, -16, 0)}], [2.8, {"trompa_0": Vector3(20, 0, 20), "trompa_1": Vector3(0, 0, 16), "cabeza": Vector3(0, 8, 0), "arena": Vector3(-8, 0, 0)}], [3.9, {}]]]
		&"riel_encabritado": # se para de manos, cae de punta y barre el piso como aguja de reloj
			hit = "lomo_0"
			o["attack_a"] = [1.9, [[0.0, {}], [0.32, {"lomo_1": Vector3(12, 0, 0), "lomo_2": Vector3(14, 0, 0), "lomo_3": Vector3(14, 0, 0), "lomo_4": Vector3(10, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [0.5, {"p:lomo_0": Vector3(0, 0.1, -0.3), "lomo_1": Vector3(-14, 0, 0), "lomo_2": Vector3(-6, 0, 0), "lomo_4": Vector3(12, 0, 0), "lomo_5": Vector3(20, 0, 0), "lomo_6": Vector3(12, 0, 0), "quijada": Vector3(-24, 0, 0)}], [0.88, {"p:lomo_0": Vector3(0, 0.05, -0.2), "lomo_0": Vector3(0, 30, 0), "lomo_1": Vector3(-12, 0, 0), "lomo_4": Vector3(10, 0, 0), "lomo_3": Vector3(0, 10, 0), "lomo_5": Vector3(6, 10, 0), "cabeza": Vector3(0, 0, 14)}], [1.26, {"p:lomo_0": Vector3(0, 0.05, -0.2), "lomo_0": Vector3(0, -34, 0), "lomo_1": Vector3(-12, 0, 0), "lomo_4": Vector3(10, 0, 0), "lomo_3": Vector3(0, -10, 0), "lomo_5": Vector3(6, -10, 0), "cabeza": Vector3(0, 0, -14)}], [1.9, {}]]]
			var alta := {"lomo_1": Vector3(12, 0, 0), "lomo_2": Vector3(8, 0, 0), "lomo_5": Vector3(-10, 0, 0), "cabeza": Vector3(10, 0, 0)}
			var baja := {"p:lomo_0": Vector3(0, 0.08, 0), "lomo_1": Vector3(-14, 0, 0), "lomo_4": Vector3(14, 0, 0), "lomo_5": Vector3(14, 0, 0), "quijada": Vector3(-20, 0, 0)}
			o["attack_b"] = [3.6, [[0.0, {}], [0.4, baja], [0.95, alta], [1.4, baja], [1.75, alta], [2.15, baja], [2.5, alta], [2.8, baja], [3.6, {}]]]
		&"mono_pasamanos": # se cuelga de sus propios brazos y gira con los dos puños abiertos
			hit = "cadera"
			var aspa := func(g: float) -> Dictionary:
				return Salon._am({"p:cadera": Vector3(0, 0.1, 0), "cadera": Vector3(0, g, 0), "torso": Vector3(26, 0, 0), "cabeza": Vector3(-20, 0, 0), "brazo_*": Vector3(-46, 0, 76), "antebrazo_*": Vector3(8, 0, 0), "correa_*": Vector3(0, 0, 40), "pata_*0": Vector3(0, 0, 20), "cola_0": Vector3(-20, 0, 0)})
			o["attack_a"] = [1.75, [[0.0, {}], [0.28, Salon._am({"cadera": Vector3(0, -40, 0), "torso": Vector3(20, 0, 0), "brazo_*": Vector3(-30, 0, 40)})], [0.45, aspa.call(20.0)], [0.62, aspa.call(110.0)], [0.79, aspa.call(200.0)], [0.96, aspa.call(290.0)], [1.13, aspa.call(380.0)], [1.75, {"cadera": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.45, Salon._am({"p:cadera": Vector3(0, -0.06, 0), "torso": Vector3(-14, 0, 0), "brazo_*": Vector3(-30, 0, 0), "pata_*0": Vector3(20, 0, 0), "cana_*0": Vector3(-20, 0, 0)})], [0.9, Salon._am({"torso": Vector3(26, 0, 0), "brazo_*": Vector3(104, 0, 10), "antebrazo_*": Vector3(-10, 0, 0), "cabeza": Vector3(10, 0, 0)})], [1.4, {"p:cadera": Vector3(-0.2, 0.3, 0), "torso": Vector3(26, 0, 20), "brazo_i": Vector3(130, 0, 0), "brazo_d": Vector3(30, 0, 20), "pata_d0": Vector3(0, 0, 40)}], [1.9, {"p:cadera": Vector3(0.2, 0.3, 0), "torso": Vector3(26, 0, -20), "brazo_d": Vector3(130, 0, 0), "brazo_i": Vector3(30, 0, -20), "pata_i0": Vector3(0, 0, -40)}], [2.4, {"p:cadera": Vector3(-0.1, 0.3, 0), "torso": Vector3(26, 0, 20), "brazo_i": Vector3(130, 0, 0), "brazo_d": Vector3(30, 0, 20), "pata_d0": Vector3(0, 0, 40)}], [3.6, {}]]]
		&"pelicano_equipaje": # cierra el pico con las valijas adentro, y sacude hasta que se vuelan
			o["attack_a"] = [1.85, [[0.0, {}], [0.32, Salon._am({"p:cuerpo": Vector3(0, 0.25, 0.1), "cuello_0": Vector3(30, 0, 0), "bolsa": Vector3(-34, 0, 0), "ala_*": Vector3(0, 0, 44), "punta_*": Vector3(0, 0, 20)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, -0.25, -0.35), "cuerpo": Vector3(-20, 0, 0), "cuello_0": Vector3(-40, 0, 0), "cabeza": Vector3(10, 0, 0), "bolsa": Vector3(6, 0, 0), "ala_*": Vector3(0, 0, -20), "punta_*": Vector3(0, 0, -20)})], [0.8, Salon._am({"p:cuerpo": Vector3(0, 0, -0.1), "cuello_0": Vector3(0, 40, 0), "bolsa": Vector3(-20, 0, 20), "ala_*": Vector3(0, 0, 30)})], [1.1, Salon._am({"p:cuerpo": Vector3(0, 0.05, 0), "cuello_0": Vector3(10, -40, 0), "bolsa": Vector3(-40, 0, -20), "valija": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, -20), "baul": Vector3(20, 0, 0)})], [1.85, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.45, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "ala_*": Vector3(0, 0, 50), "punta_*": Vector3(0, 0, 24), "baul": Vector3(20, 0, 0)})], [0.95, Salon._am({"p:cuerpo": Vector3(0, 0.1, 0), "cuerpo": Vector3(10, 0, 0), "ala_*": Vector3(0, 0, -30), "punta_*": Vector3(0, 0, -20), "bolsa": Vector3(-44, 0, 0), "cuello_0": Vector3(20, 0, 0)})], [1.4, Salon._am({"cuerpo": Vector3(0, 0, 26), "ala_*": Vector3(0, 0, 30), "baul": Vector3(0, 0, -34), "bolsa": Vector3(-20, 0, 30)})], [1.7, Salon._am({"cuerpo": Vector3(0, 0, -26), "ala_*": Vector3(0, 0, -20), "baul": Vector3(0, 0, 34), "bolsa": Vector3(-20, 0, -30)})], [2.0, Salon._am({"cuerpo": Vector3(0, 0, 26), "ala_*": Vector3(0, 0, 30), "baul": Vector3(0, 0, -34), "valija": Vector3(20, 0, 0)})], [2.6, Salon._am({"p:cuerpo": Vector3(0, 0.2, 0), "ala_*": Vector3(0, 0, 40), "cabeza": Vector3(-20, 30, 0)})], [3.6, {}]]]
		&"jirafa_barrera": # baja el cuello de costado, derecho y duro como barrera
			o["attack_a"] = [1.95, [[0.0, {}], [0.4, Salon._am({"gozne": Vector3(16, 0, 24), "cabeza": Vector3(20, 0, 0), "e:reflector_0": Vector3(1.5, 1.5, 1.5), "campana": Vector3(0, 0, 40)})], [0.6, {"cuerpo": Vector3(-3, 0, 0), "gozne": Vector3(-58, 0, 34), "campana": Vector3(0, 0, -40)}], [0.86, {"cuerpo": Vector3(-5, 0, 0), "gozne": Vector3(-86, 0, -30), "cabeza": Vector3(30, 0, 0), "e:reflector_1": Vector3(1.5, 1.5, 1.5)}], [1.3, {"gozne": Vector3(-66, 0, -24), "cabeza": Vector3(20, 0, 0)}], [1.95, {}]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.35, {"gozne": Vector3(10, 0, 0), "campana": Vector3(0, 0, 50), "e:luz_i": Vector3(2, 2, 2), "e:reflector_0": Vector3(1.6, 1.6, 1.6)}], [0.65, {"gozne": Vector3(10, 0, 0), "campana": Vector3(0, 0, -50), "e:luz_d": Vector3(2, 2, 2), "e:reflector_1": Vector3(1.6, 1.6, 1.6)}], [1.0, {"gozne": Vector3(-20, 0, 0), "campana": Vector3(0, 0, 50), "e:luz_i": Vector3(2, 2, 2), "e:reflector_0": Vector3(1.6, 1.6, 1.6)}], [1.35, {"cuerpo": Vector3(-4, 0, 0), "gozne": Vector3(-78, 0, 0), "cabeza": Vector3(40, 0, 0)}], [2.0, {"cuerpo": Vector3(-4, 0, 0), "gozne": Vector3(-74, 0, 0), "cabeza": Vector3(40, 50, 0)}], [2.7, {"cuerpo": Vector3(-4, 0, 0), "gozne": Vector3(-74, 0, 0), "cabeza": Vector3(40, -50, 0)}], [3.7, {}]]]
		&"yacare_pinza": # muerde y gira tres veces sobre el lomo, como si el riel fuera un carpincho
			o["attack_a"] = [1.95, [[0.0, {}], [0.32, Salon._am({"p:cuerpo": Vector3(0, 0.02, 0.2), "pinza_alta": Vector3(38, 0, 0), "pinza_baja": Vector3(-6, 0, 0), "cabeza": Vector3(8, 0, 0), "cola_0": Vector3(0, 20, 0)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0.03, -0.55), "pinza_alta": Vector3(-14, 0, 0), "pinza_baja": Vector3(4, 0, 0), "e:resorte": Vector3(1, 0.6, 1), "cola_0": Vector3(0, -14, 0)})], [0.7, Salon._am({"p:cuerpo": Vector3(0, 0.12, -0.55), "cuerpo": Vector3(0, 0, 90), "pinza_alta": Vector3(-14, 0, 0), "pata_*0": Vector3(0, 0, -40), "pata_*1": Vector3(0, 0, -40)})], [0.88, Salon._am({"p:cuerpo": Vector3(0, 0.16, -0.55), "cuerpo": Vector3(0, 0, 180), "pinza_alta": Vector3(-14, 0, 0), "pata_*0": Vector3(0, 0, -40), "pata_*1": Vector3(0, 0, -40)})], [1.06, Salon._am({"p:cuerpo": Vector3(0, 0.12, -0.5), "cuerpo": Vector3(0, 0, 270), "pinza_alta": Vector3(-14, 0, 0), "pata_*0": Vector3(0, 0, -40), "pata_*1": Vector3(0, 0, -40)})], [1.28, {"p:cuerpo": Vector3(0, 0.02, -0.4), "cuerpo": Vector3(0, 0, 360), "pinza_alta": Vector3(-10, 0, 0)}], [1.95, {"cuerpo": Vector3(0, 0, 360)}]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.5, {"cabeza": Vector3(14, 0, 0), "pinza_alta": Vector3(20, 0, 0), "cola_0": Vector3(0, 24, 0), "cola_1": Vector3(0, 20, 0)}], [1.0, {"cabeza": Vector3(16, 0, 0), "pinza_alta": Vector3(46, 0, 0), "pinza_baja": Vector3(-14, 0, 0), "cola_0": Vector3(0, -24, 0), "cola_1": Vector3(0, -20, 0), "e:resorte": Vector3(1, 1.4, 1)}], [2.2, {"cabeza": Vector3(16, 0, 0), "pinza_alta": Vector3(50, 0, 0), "pinza_baja": Vector3(-16, 0, 0), "cola_0": Vector3(0, 24, 0), "cola_1": Vector3(0, 20, 0), "e:resorte": Vector3(1, 1.4, 1)}], [2.55, {"p:cuerpo": Vector3(0, 0.03, -0.3), "pinza_alta": Vector3(-14, 0, 0), "pinza_baja": Vector3(4, 0, 0), "cola_0": Vector3(8, 0, 0), "e:resorte": Vector3(1, 0.6, 1)}], [2.8, {"p:cuerpo": Vector3(0, 0.02, -0.2), "cabeza": Vector3(0, 14, 0), "pinza_alta": Vector3(-12, 0, 0)}], [3.7, {}]]]
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

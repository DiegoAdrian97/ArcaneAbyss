extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Mirador de las Lentes (Cordillera de Cristal): lo que la Gran Lente miró y quedó adentro,
## y los bichos del cerro que se hicieron de vidrio de tanto vivir al lado. El armado, las mallas y las animaciones vienen
## de la Vidriera y de la Costra; acá están sus materiales, sus recetas, sus andares y sus golpes, uno por especie.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"cuarzo": ["cristal", "e6f2ff", 0.05, 1.4, 0.7, 0.0], "humo": ["cristal", "6a6478", 0.1, 1.4, 0.62, 0.0],
	"aurora": ["cristal", "5fe3b8", 0.05, 1.6, 0.55, 0.0], "lila": ["cristal", "b58cf0", 0.06, 1.6, 0.6, 0.0],
	"ambar_vidrio": ["cristal", "e8a64a", 0.06, 1.6, 0.6, 0.0], "azul_vidrio": ["cristal", "5a8fd8", 0.06, 1.6, 0.6, 0.0],
	"vacio": ["cristal", "2a2238", 0.1, 1.4, 0.3, 0.0], "esmerilado": ["cristal", "d8e2ea", 0.5, 1.6, 0.85, 0.0],
	"laton": ["bronce", "c99a4a", 0.25, 2.0, 1.0, 0.85], "dorado": ["bronce", "e0b45a", 0.2, 2.0, 1.0, 0.9],
	"marco": ["madera_viga", "2a2420", 0.5, 3.0, 1.0, 0.0], "mango": ["madera_tabla", "7a5234", 0.6, 2.4, 1.0, 0.0],
	"escarcha": ["hielo", "d8ecf7", 0.2, 2.0, 0.85, 0.0], "hielo": ["hielo", "a6d2e8", 0.08, 1.6, 0.78, 0.0],
	"pelo": ["pelaje", "dfe6ea", 0.8, 2.5, 1.0, 0.0], "pelo_zorro": ["pelaje", "c9d6e0", 0.7, 2.5, 1.0, 0.0],
	"pluma": ["plumas", "cfd9e0", 0.5, 2.2, 1.0, 0.0], "pluma_gris": ["plumas", "8c98a4", 0.6, 2.2, 1.0, 0.0],
	"tela": ["tela", "8c7a68", 0.85, 3.0, 1.0, 0.0], "tela_blanca": ["tela", "e4e0d6", 0.85, 3.0, 1.0, 0.0],
	"tela_azul": ["tela", "3c4f72", 0.9, 3.0, 1.0, 0.0], "cuero": ["cuero", "6a4530", 0.65, 2.6, 1.0, 0.0],
	"piedra": ["piedra_partida", "8f96a0", 0.7, 2.4, 1.0, 0.0], "roca": ["roca_helada", "6e7a86", 0.7, 2.0, 1.0, 0.0],
	"hierro": ["hierro", "3a3c42", 0.4, 4.0, 1.0, 0.8], "acero": ["hierro", "a9b2ba", 0.25, 3.0, 1.0, 0.9],
	"concha": ["hueso", "e6dccb", 0.4, 2.6, 1.0, 0.0], "pie_babosa": ["piel_bicho", "9fb4c2", 0.25, 2.4, 1.0, 0.0],
	"asta": ["hueso", "cbb892", 0.5, 3.0, 1.0, 0.0], "nieve": ["nieve", "e9f1f7", 0.9, 1.6, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"luz": ["e8fbff", 3.2], "verde": ["6dffc4", 3.0], "violeta": ["c79bff", 3.0], "ambar": ["ffc46a", 2.6],
	"corona": ["e2f6ff", 4.5]}
const POR_AIRE: Array[StringName] = [&"polilla_aurora", &"reflejo_tardio", &"halo_errante", &"aurora_caida", &"velo_pulidor"]
const RASTREROS: Array[StringName] = [&"lupa_andante", &"prisma_reptante", &"muela_suelta", &"zorro_facetado", &"ciervo_vitral",
	&"gota_lente", &"caracol_espiral", &"marco_vacio"]

static var _talladas: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _talladas.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_talladas[especie] = l
	return _talladas[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "lentes_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"copia_tallador": _tallador(l)
		&"copia_nino": _nino(l)
		&"lupa_andante": _lupa(l)
		&"prisma_reptante": _prisma(l)
		&"anteojo_largo": _anteojo(l)
		&"polilla_aurora": _polilla(l)
		&"cuarzo_bruto": _cuarzo(l)
		&"muela_suelta": _muela(l)
		&"buril_saltarin": _buril(l)
		&"reflejo_tardio": _reflejo(l)
		&"zorro_facetado": _zorrito(l)
		&"ciervo_vitral": _ciervo(l)
		&"halo_errante": _halo(l)
		&"ojo_buey": _ojo_buey(l)
		&"aurora_caida": _aurora(l)
		&"gota_lente": _gota(l)
		&"caracol_espiral": _caracol(l)
		&"garza_escarcha": _garza(l)
		&"velo_pulidor": _velo(l)
		&"marco_vacio": _marco(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)

## Una lente de verdad: aro de latón y el vidrio adentro, de cara adonde apunte `rot` (de fábrica mira hacia adelante).
static func _lente(l: Array, n: String, p: String, at: Vector3, r: float, rot := Vector3(90, 0, 0), vidrio := "cuarzo") -> void:
	_q(l, n, p, at, rot, "toro", [r * 0.82, r], "laton")
	_q(l, n + "_vidrio", n, NULO, NULO, "cono", [r * 0.84, r * 0.84, r * 0.12, 16], vidrio)

## Astillas de cuarzo clavadas en una pieza, apuntando para afuera.
static func _astillas(l: Array, n: String, p: String, cuantas: int, r: float, alto: float, largo: float, mat := "cuarzo") -> void:
	for k in cuantas:
		var a := k * 2.4
		_q(l, "%s_%d" % [n, k], p, Vector3(sin(a) * r, alto * (0.2 + 0.6 * float(k % 3) / 2.0), cos(a) * r), Vector3(cos(a) * 40.0, 0, -sin(a) * 40.0),
			"cono", [0.045, 0.004, largo * (0.7 + 0.15 * (k % 3)), 5], mat, Vector3(0, largo * 0.35, 0))


## Copia del tallador: un hombre de cuarzo con el delantal puesto, puliendo con una mano vacía una lente que no termina nunca.
static func _tallador(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.95, 0), NULO, "esfera", [0.17, 0.26], "cuarzo", NULO, NULO, Vector3(1.3, 1, 1))
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), NULO, "cono", [0.19, 0.27, 0.56, 8], "cuarzo", Vector3(0, 0.28, 0))
	_q(l, "delantal", "torso", Vector3(0, 0.1, -0.21), Vector3(-4, 0, 0), "caja", [0.42, 0.74, 0.03], "tela", Vector3(0, -0.12, 0))
	_q(l, "bolsillo", "delantal", Vector3(0, -0.24, -0.02), NULO, "caja", [0.22, 0.13, 0.02], "cuero")
	_q(l, "trapo", "bolsillo", Vector3(0.06, 0.06, 0), Vector3(0, 0, 18), "caja", [0.07, 0.14, 0.02], "tela_blanca")
	_q(l, "tira", "torso", Vector3(0, 0.5, 0), NULO, "toro", [0.17, 0.2], "cuero")
	for k in 4:
		_q(l, "grieta_%d" % k, "torso", Vector3(-0.12 + 0.08 * k, 0.12 + 0.07 * (k % 2), -0.17), Vector3(0, 0, -30 + 20 * k), "caja", [0.012, 0.2, 0.01], "violeta")
	_astillas(l, "faceta", "torso", 5, 0.2, 0.5, 0.18, "humo")
	_q(l, "cuello", "torso", Vector3(0, 0.56, 0), NULO, "cono", [0.075, 0.065, 0.1, 8], "cuarzo", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.1, 0), NULO, "esfera", [0.14, 0.3], "cuarzo", Vector3(0, 0.13, 0), NULO, Vector3(0.95, 1, 1.05))
	_q(l, "pelo", "cabeza", Vector3(0, 0.22, 0.03), NULO, "esfera", [0.15, 0.17], "humo", NULO, NULO, Vector3(1, 0.7, 1.05))
	_q(l, "nariz", "cabeza", Vector3(0, 0.12, -0.14), Vector3(-90, 0, 0), "prisma", [0.05, 0.08, 0.04], "cuarzo")
	_q(l, "ojo_*", "cabeza", Vector3(0.055, 0.15, -0.12), NULO, "esfera", [0.02], "luz")
	_lente(l, "monoculo", "cabeza", Vector3(0.055, 0.15, -0.14), 0.045)
	_q(l, "cadenita", "monoculo", Vector3(0.04, -0.06, 0), Vector3(0, 0, 20), "cono", [0.004, 0.004, 0.14, 4], "laton", Vector3(0, -0.07, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.3, 0.5, 0), Vector3(0, 0, 8), 0.32, 0.065, 0.045, "cuarzo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.32, 0), Vector3(-24, 0, 0), 0.3, 0.045, 0.035, "cuarzo")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "esfera", [0.05, 0.1], "cuarzo", NULO, NULO, Vector3(0.8, 1, 1))
	_q(l, "manga_*", "brazo_*", Vector3(0, -0.04, 0), NULO, "cono", [0.085, 0.075, 0.14, 8], "tela_azul")
	_lente(l, "lente_mano", "mano_i", Vector3(0, -0.06, -0.04), 0.08, Vector3(70, 0, 0), "esmerilado")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.05, 0), NULO, 0.45, 0.085, 0.06, "cuarzo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.45, 0), NULO, 0.42, 0.06, 0.045, "cuarzo")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.44, -0.04), NULO, "caja", [0.09, 0.06, 0.21], "cuero")
	_aro(l, "cabeza", Vector3(0, 0.36, 0), 0.14)


## Copia del niño: chiquito, cabezón, con antiparras de dos lentes y las trenzas de vidrio que le hizo la madre.
static func _nino(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.12, 0.18], "cuarzo", NULO, NULO, Vector3(1.2, 1, 1))
	_q(l, "torso", "cadera", Vector3(0, 0.06, 0), NULO, "cono", [0.13, 0.15, 0.3, 8], "cuarzo", Vector3(0, 0.15, 0))
	_q(l, "remera", "torso", Vector3(0, 0.12, 0), NULO, "cono", [0.145, 0.16, 0.24, 10], "tela_azul", Vector3(0, 0.02, 0))
	_q(l, "bufanda", "torso", Vector3(0, 0.28, 0), NULO, "toro", [0.08, 0.13], "tela")
	_q(l, "punta_bufanda", "bufanda", Vector3(0.06, -0.02, 0.1), Vector3(-30, 0, 10), "caja", [0.06, 0.2, 0.02], "tela", Vector3(0, -0.1, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.32, 0), NULO, "esfera", [0.17, 0.34], "cuarzo", Vector3(0, 0.15, 0))
	_q(l, "flequillo", "cabeza", Vector3(0, 0.26, -0.04), NULO, "esfera", [0.17, 0.16], "humo", NULO, NULO, Vector3(1, 0.7, 1))
	_q(l, "trenza_*", "cabeza", Vector3(0.15, 0.16, 0.06), Vector3(0, 0, 30), "cono", [0.04, 0.02, 0.24, 6], "humo", Vector3(0, -0.12, 0))
	_q(l, "mono_*", "trenza_*", Vector3(0, -0.24, 0), NULO, "esfera", [0.035], "aurora")
	_lente(l, "antiparra_*", "cabeza", Vector3(0.065, 0.16, -0.15), 0.055)
	_q(l, "pupila_*", "antiparra_*", Vector3(0, 0.01, 0), NULO, "esfera", [0.02], "luz")
	_q(l, "elastico", "cabeza", Vector3(0, 0.16, 0), NULO, "toro", [0.165, 0.18], "cuero")
	_q(l, "boca", "cabeza", Vector3(0, 0.06, -0.16), NULO, "caja", [0.05, 0.015, 0.01], "violeta")
	_tramo(l, "brazo_*", "torso", Vector3(0.18, 0.27, 0), Vector3(0, 0, 14), 0.2, 0.045, 0.035, "cuarzo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.2, 0), Vector3(-16, 0, 0), 0.18, 0.035, 0.03, "cuarzo")
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.2, 0), NULO, "esfera", [0.04], "cuarzo")
	_q(l, "trompo", "puno_d", Vector3(0, -0.06, -0.03), Vector3(180, 0, 0), "cono", [0.05, 0.005, 0.08, 10], "ambar_vidrio", Vector3(0, 0.04, 0))
	_tramo(l, "muslo_*", "cadera", Vector3(0.07, -0.03, 0), NULO, 0.24, 0.06, 0.045, "cuarzo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.24, 0), NULO, 0.22, 0.045, 0.035, "cuarzo")
	_q(l, "bota_*", "pierna_*", Vector3(0, -0.23, -0.02), NULO, "caja", [0.08, 0.07, 0.14], "cuero")
	_aro(l, "cabeza", Vector3(0, 0.38, 0), 0.12)


## Lupa andante: la lupa grande del taller, con el mango hecho columna y cuatro patas de compás. Donde mira, quema.
static func _lupa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "esfera", [0.12, 0.2], "laton")
	_q(l, "mango", "cuerpo", Vector3(0, 0.05, 0), NULO, "cono", [0.07, 0.055, 0.6, 10], "mango", Vector3(0, 0.3, 0))
	for k in 3:
		_q(l, "virola_%d" % k, "mango", Vector3(0, 0.08 + 0.2 * k, 0), NULO, "toro", [0.055, 0.08], "laton")
	_lente(l, "anillo", "mango", Vector3(0, 1.08, 0), 0.5)
	for k in 10:
		var a := TAU * k / 10.0
		_q(l, "remache_%d" % k, "anillo", Vector3(cos(a) * 0.46, 0.04, sin(a) * 0.46), NULO, "esfera", [0.025], "dorado")
	_q(l, "pupila", "anillo", Vector3(0, -0.03, 0), NULO, "cono", [0.12, 0.12, 0.02, 14], "ambar")
	_q(l, "brillo", "anillo", Vector3(-0.18, -0.05, -0.18), NULO, "esfera", [0.05, 0.03], "luz")
	_q(l, "cuello", "mango", Vector3(0, 0.6, 0), NULO, "cono", [0.09, 0.12, 0.08, 10], "laton", Vector3(0, 0.04, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.08, 0, -0.08 + 0.16 * k), Vector3(-30 + 60 * k, 0, 42), 0.4, 0.035, 0.03, "laton")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.4, 0), Vector3(30 - 60 * k, 0, -70), 0.48, 0.03, 0.012, "acero")
		_q(l, "rodilla_*%d" % k, "cana_*%d" % k, NULO, NULO, "esfera", [0.04], "dorado")
	_aro(l, "anillo", Vector3(0, 0.05, 0), 0.56)


## Prisma reptante: una lagartija de prismas encastrados. Al moverse descompone la luz en el lomo, de rojo a violeta.
static func _prisma(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.3, 0), NULO, "prisma", [0.34, 0.24, 0.6], "cuarzo")
	_q(l, "panza", "cuerpo", Vector3(0, -0.12, 0), NULO, "caja", [0.3, 0.04, 0.56], "esmerilado")
	var colores := ["ambar_vidrio", "aurora", "azul_vidrio", "lila", "ambar_vidrio", "aurora"]
	for k in 6:
		_q(l, "cresta_%d" % k, "cuerpo", Vector3(0, 0.12, -0.25 + 0.1 * k), Vector3(0, 0, 0), "prisma", [0.06, 0.14 + 0.03 * (k % 2), 0.05], colores[k], Vector3(0, 0.07, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.02, -0.3), Vector3(-6, 0, 0), "prisma", [0.24, 0.17, 0.16], "cuarzo", Vector3(0, 0, -0.08))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.18), NULO, "prisma", [0.2, 0.13, 0.22], "cuarzo", Vector3(0, 0, -0.1))
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.22), Vector3(-90, 0, 0), "cono", [0.07, 0.02, 0.12, 4], "cuarzo", Vector3(0, 0.06, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.03, -0.12), NULO, "esfera", [0.026], "luz")
	_q(l, "lengua", "hocico", Vector3(0, 0.12, -0.01), Vector3(90, 0, 0), "caja", [0.012, 0.1, 0.004], "violeta", Vector3(0, 0.05, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0, 0.3) if k == 0 else Vector3(0, 0, 0.16), NULO,
			"prisma", [0.2 - 0.04 * k, 0.15 - 0.03 * k, 0.17], colores[k + 1], Vector3(0, 0, 0.08))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.16, -0.06, -0.2 + 0.4 * k), Vector3(0, 0, 60), 0.16, 0.04, 0.03, "cuarzo")
		_q(l, "mano_*%d" % k, "pata_*%d" % k, Vector3(0, -0.17, 0), Vector3(0, 0, -60), "prisma", [0.08, 0.03, 0.1], "humo")
	_aro(l, "cabeza", Vector3(0, 0.18, -0.05), 0.1)


## Anteojo largo: un catalejo con capa. Tres tubos de latón que se estiran y, adelante, el vidrio que ve venir de lejos.
static func _anteojo(l: Array) -> void:
	_q(l, "tunica", "raiz", Vector3(0, 0.72, 0), NULO, "cono", [0.42, 0.2, 1.1, 14], "tela_azul", Vector3(0, -0.15, 0))
	_q(l, "ruedo", "tunica", Vector3(0, -0.7, 0), NULO, "toro", [0.38, 0.44], "dorado")
	for k in 6:
		_q(l, "estrella_%d" % k, "tunica", Vector3(sin(k * 1.05) * 0.3, -0.35 + 0.1 * (k % 3), cos(k * 1.05) * 0.3), NULO, "esfera", [0.022], "luz")
	_q(l, "esclavina", "tunica", Vector3(0, 0.32, 0), NULO, "cono", [0.3, 0.12, 0.22, 12], "tela_azul", Vector3(0, 0.05, 0))
	_q(l, "capucha", "tunica", Vector3(0, 0.46, 0.04), NULO, "esfera", [0.17, 0.3], "tela_azul", NULO, NULO, Vector3(1, 1, 1.1))
	_q(l, "tubo_0", "capucha", Vector3(0, 0.0, -0.08), Vector3(90, 0, 0), "cono", [0.11, 0.11, 0.34, 14], "laton", Vector3(0, 0.12, 0))
	_q(l, "tubo_1", "tubo_0", Vector3(0, 0.3, 0), NULO, "cono", [0.085, 0.085, 0.32, 14], "laton", Vector3(0, 0.12, 0))
	_q(l, "tubo_2", "tubo_1", Vector3(0, 0.28, 0), NULO, "cono", [0.065, 0.065, 0.3, 14], "dorado", Vector3(0, 0.12, 0))
	for k in 3:
		_q(l, "anillo_%d" % k, "tubo_%d" % k, Vector3(0, 0.28 - 0.02 * k, 0), NULO, "toro", [0.11 - 0.023 * k, 0.13 - 0.023 * k], "hierro")
	_q(l, "objetivo", "tubo_2", Vector3(0, 0.3, 0), NULO, "cono", [0.075, 0.075, 0.03, 16], "azul_vidrio")
	_q(l, "luz_objetivo", "objetivo", Vector3(0, 0.02, 0), NULO, "cono", [0.04, 0.04, 0.01, 12], "luz")
	_q(l, "ocular", "tubo_0", Vector3(0, -0.06, 0), NULO, "cono", [0.07, 0.1, 0.08, 12], "hierro")
	_tramo(l, "manga_*", "tunica", Vector3(0.24, 0.3, 0), Vector3(60, 0, 20), 0.36, 0.09, 0.075, "tela_azul")
	_q(l, "mano_*", "manga_*", Vector3(0, -0.38, 0), NULO, "esfera", [0.05, 0.09], "esmerilado")
	_q(l, "brujula", "tunica", Vector3(0.14, 0.05, -0.36), Vector3(80, 0, 0), "cono", [0.06, 0.06, 0.02, 12], "dorado")
	_aro(l, "capucha", Vector3(0, 0.24, 0.04), 0.14)


## Polilla de aurora: grande como un perro, con alas que copian la aurora. El polvo que larga queda brillando un rato.
static func _polilla(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.55, 0), Vector3(-10, 0, 0), "capsula", [0.11, 0.42], "pelo", NULO, Vector3(90, 0, 0))
	_q(l, "abdomen", "cuerpo", Vector3(0, -0.02, 0.24), Vector3(14, 0, 0), "capsula", [0.09, 0.32], "pelo", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	for k in 4:
		_q(l, "anillo_%d" % k, "abdomen", Vector3(0, 0, 0.02 + 0.06 * k), Vector3(90, 0, 0), "toro", [0.07, 0.095 - 0.008 * k], "pluma_gris")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.01, -0.22), NULO, "esfera", [0.08, 0.15], "pelo")
	_q(l, "ojo_*", "cabeza", Vector3(0.06, 0.01, -0.03), NULO, "esfera", [0.04], "verde")
	_q(l, "antena_*", "cabeza", Vector3(0.03, 0.06, -0.04), Vector3(-40, 0, -24), "cono", [0.01, 0.004, 0.24, 4], "pelo", Vector3(0, 0.12, 0))
	for k in 4:
		_q(l, "pluma_*%d" % k, "antena_*", Vector3(0, 0.06 + 0.05 * k, 0), Vector3(0, 0, -50), "caja", [0.07 - 0.01 * k, 0.012, 0.004], "pelo", Vector3(0.03, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.08, 0.06, -0.06), Vector3(0, 10, 0), "caja", [0.7, 0.012, 0.46], "aurora", Vector3(0.36, 0, 0.05))
	_q(l, "punta_*", "ala_*", Vector3(0.68, 0, 0.05), NULO, "caja", [0.24, 0.01, 0.32], "lila", Vector3(0.1, 0, 0.04))
	_q(l, "ojo_ala_*", "ala_*", Vector3(0.38, 0.012, 0.05), NULO, "cono", [0.07, 0.07, 0.005, 12], "verde")
	_q(l, "alita_*", "cuerpo", Vector3(0.07, 0.03, 0.12), Vector3(0, -20, 0), "caja", [0.42, 0.01, 0.3], "lila", Vector3(0.2, 0, 0.1))
	for k in 3:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.06, -0.08, -0.1 + 0.1 * k), Vector3(10, 0, 40), "cono", [0.012, 0.006, 0.22, 4], "pelo", Vector3(0, -0.11, 0))
	_aro(l, "cabeza", Vector3(0, 0.14, 0), 0.08)


## Cuarzo bruto: un pedazo de la cantera que se levantó con los brazos que encontró. Las vetas le brillan cuando se enoja.
static func _cuarzo(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.82, 0), NULO, "caja", [0.6, 0.32, 0.42], "roca")
	_q(l, "torso", "cadera", Vector3(0, 0.15, 0), Vector3(8, 0, 0), "caja", [0.9, 0.78, 0.6], "roca", Vector3(0, 0.39, 0))
	_q(l, "pecho", "torso", Vector3(0, 0.45, -0.26), Vector3(-10, 0, 0), "prisma", [0.6, 0.45, 0.22], "cuarzo")
	_astillas(l, "veta", "torso", 9, 0.38, 0.78, 0.6)
	for k in 3:
		_q(l, "brillo_%d" % k, "torso", Vector3(-0.25 + 0.25 * k, 0.3 + 0.12 * (k % 2), -0.31), Vector3(0, 0, 30 * (k - 1)), "caja", [0.03, 0.3, 0.01], "luz")
	_q(l, "cabeza", "torso", Vector3(0, 0.74, -0.18), NULO, "caja", [0.3, 0.24, 0.28], "piedra", Vector3(0, 0.08, 0))
	_q(l, "ceja", "cabeza", Vector3(0, 0.16, -0.12), Vector3(14, 0, 0), "caja", [0.34, 0.08, 0.12], "roca")
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.08, -0.15), NULO, "esfera", [0.03], "luz")
	_tramo(l, "brazo_*", "torso", Vector3(0.52, 0.62, 0), Vector3(0, 0, 10), 0.5, 0.16, 0.13, "roca")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.5, 0), Vector3(-18, 0, 0), 0.48, 0.14, 0.12, "roca")
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.52, 0), NULO, "prisma", [0.3, 0.32, 0.3], "cuarzo", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	_astillas(l, "nudillo_*", "puno_*", 3, 0.1, -0.2, 0.2)
	_tramo(l, "muslo_*", "cadera", Vector3(0.2, -0.1, 0), NULO, 0.38, 0.15, 0.13, "roca")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.38, 0), NULO, 0.32, 0.13, 0.15, "roca")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.34, -0.06), NULO, "caja", [0.26, 0.12, 0.36], "piedra")
	_aro(l, "cabeza", Vector3(0, 0.36, 0), 0.18)


## Muela suelta: una piedra de pulir que se zafó del eje y rueda sola, con las manijas todavía puestas. Echa chispas al frenar.
static func _muela(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0))
	_q(l, "rueda", "cuerpo", NULO, Vector3(0, 0, 90), "cono", [0.6, 0.6, 0.3, 20], "piedra")
	for k in 3:
		_q(l, "surco_%d" % k, "rueda", Vector3(0, -0.1 + 0.1 * k, 0), NULO, "toro", [0.56, 0.62], "roca")
	_q(l, "eje", "cuerpo", NULO, Vector3(0, 0, 90), "cono", [0.06, 0.06, 0.62, 8], "hierro")
	for s: float in [-1.0, 1.0]:
		var c := "i" if s < 0.0 else "d"
		_q(l, "cubo_" + c, "cuerpo", Vector3(s * 0.31, 0, 0), Vector3(0, 0, 90), "cono", [0.12, 0.08, 0.06, 10], "hierro")
		_q(l, "manija_" + c, "cuerpo", Vector3(s * 0.34, 0, 0), Vector3(0, 0, 0), "caja", [0.04, 0.34, 0.04], "hierro", Vector3(0, -0.17, 0))
		_q(l, "puno_" + c, "manija_" + c, Vector3(s * 0.08, -0.34, 0), Vector3(0, 0, 90), "cono", [0.035, 0.035, 0.16, 8], "mango")
	_q(l, "ojo_*", "cuerpo", Vector3(0.155, 0.18, -0.5), NULO, "esfera", [0.04], "ambar")
	_q(l, "boca", "cuerpo", Vector3(0, -0.05, -0.58), NULO, "caja", [0.2, 0.03, 0.03], "ambar")
	for k in 5:
		_q(l, "chispa_%d" % k, "cuerpo", Vector3(-0.2 + 0.1 * k, -0.55, 0.25 + 0.05 * (k % 2)), NULO, "esfera", [0.02], "ambar")
	_aro(l, "cuerpo", Vector3(0, 0.75, 0), 0.16)


## Buril saltarín: la herramienta de grabar, con el pomo por cabeza. Salta sobre la punta y escribe donde cae.
static func _buril(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.12, 0))
	_q(l, "punta", "cuerpo", NULO, Vector3(180, 0, 0), "cono", [0.04, 0.003, 0.18, 4], "acero", Vector3(0, -0.09, 0))
	_q(l, "vastago", "cuerpo", Vector3(0, 0.0, 0), Vector3(-12, 0, 0), "caja", [0.06, 0.62, 0.05], "acero", Vector3(0, 0.31, 0))
	_q(l, "virola", "vastago", Vector3(0, 0.6, 0), NULO, "cono", [0.06, 0.07, 0.08, 10], "laton", Vector3(0, 0.04, 0))
	_q(l, "mango", "virola", Vector3(0, 0.08, 0), NULO, "cono", [0.07, 0.11, 0.2, 10], "mango", Vector3(0, 0.1, 0))
	_q(l, "pomo", "mango", Vector3(0, 0.2, 0), NULO, "esfera", [0.16, 0.24], "mango", Vector3(0, 0.08, 0), NULO, Vector3(1, 0.8, 1.15))
	_q(l, "corte", "pomo", Vector3(0, 0.08, 0.16), NULO, "caja", [0.3, 0.12, 0.04], "mango")
	_q(l, "ojo_*", "pomo", Vector3(0.07, 0.1, -0.15), NULO, "esfera", [0.03], "luz")
	_q(l, "ceja_*", "pomo", Vector3(0.07, 0.15, -0.15), Vector3(0, 0, -16), "caja", [0.06, 0.015, 0.02], "hierro")
	_tramo(l, "brazo_*", "virola", Vector3(0.07, 0.02, 0), Vector3(0, 0, 50), 0.16, 0.02, 0.015, "acero")
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.17, 0), NULO, "esfera", [0.025], "acero")
	_q(l, "viruta_0", "cuerpo", Vector3(0.08, -0.08, 0.04), Vector3(0, 0, 40), "toro", [0.02, 0.035], "laton")
	_q(l, "viruta_1", "cuerpo", Vector3(-0.07, -0.08, -0.03), Vector3(60, 0, 0), "toro", [0.018, 0.032], "laton")
	_aro(l, "pomo", Vector3(0, 0.24, 0), 0.12)


## Reflejo tardío: un espejo ovalado con alguien adentro que se mueve un segundo después que vos. A veces sale.
static func _reflejo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.3, 0))
	_q(l, "marco", "cuerpo", NULO, Vector3(90, 0, 0), "toro", [0.42, 0.5], "dorado", NULO, NULO, Vector3(1, 1, 1.6))
	_q(l, "espejo", "marco", Vector3(0, 0.01, 0), NULO, "cono", [0.43, 0.43, 0.02, 20], "humo", NULO, NULO, Vector3(1, 1, 1.6))
	for k in 4:
		_q(l, "voluta_%d" % k, "marco", Vector3(0.3 * (1 if k % 2 == 0 else -1), 0, 0.75 * (1 if k < 2 else -1)), Vector3(0, 30 * k, 0), "toro", [0.04, 0.08], "dorado")
	_q(l, "copete", "cuerpo", Vector3(0, 0.82, 0), NULO, "prisma", [0.24, 0.16, 0.06], "dorado")
	_q(l, "figura", "cuerpo", Vector3(0, -0.1, 0.06), NULO, "capsula", [0.13, 0.6], "esmerilado")
	_q(l, "cabeza", "figura", Vector3(0, 0.44, 0), NULO, "esfera", [0.1, 0.2], "esmerilado")
	_q(l, "ojo_*", "cabeza", Vector3(0.035, 0.02, -0.08), NULO, "esfera", [0.016], "violeta")
	_q(l, "mano_*", "cuerpo", Vector3(0.48, -0.1, -0.04), NULO, "esfera", [0.06, 0.12], "esmerilado", NULO, NULO, Vector3(0.7, 1, 0.5))
	for k in 3:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.02 + 0.02 * k, 0.07, 0), Vector3(0, 0, -10 + 10 * k), "capsula", [0.012, 0.07], "esmerilado", Vector3(0, 0.03, 0))
	for k in 4:
		_q(l, "astilla_%d" % k, "cuerpo", Vector3(-0.2 + 0.14 * k, -0.95 - 0.06 * (k % 2), 0), Vector3(0, 40 * k, 20), "prisma", [0.05, 0.1, 0.01], "cuarzo")
	_aro(l, "cuerpo", Vector3(0, 1.0, 0), 0.14)


## Zorro facetado: el zorro del cerro, pero tallado. Las facetas del lomo le cambian de color según de dónde lo mirás.
static func _zorrito(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "capsula", [0.15, 0.62], "pelo_zorro", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.04, -0.22), NULO, "esfera", [0.15, 0.3], "tela_blanca")
	for k in 5:
		_q(l, "faceta_%d" % k, "cuerpo", Vector3(0.05 * (k % 2 * 2 - 1), 0.12, -0.18 + 0.09 * k), Vector3(0, 30 * k, 15), "prisma", [0.1, 0.07, 0.08], "aurora" if k % 2 == 0 else "lila")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.28), Vector3(-30, 0, 0), "cono", [0.1, 0.075, 0.2, 10], "pelo_zorro", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, 0), Vector3(30, 0, 0), "prisma", [0.18, 0.14, 0.16], "pelo_zorro")
	_q(l, "hocico", "cabeza", Vector3(0, -0.03, -0.08), NULO, "cono", [0.06, 0.02, 0.18, 6], "cuarzo", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0, -0.18), NULO, "esfera", [0.022], "hierro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.06, -0.05), NULO, "caja", [0.07, 0.025, 0.14], "pelo_zorro", Vector3(0, 0, -0.07))
	_q(l, "ojo_*", "cabeza", Vector3(0.055, 0.02, -0.06), NULO, "esfera", [0.022], "verde")
	_q(l, "oreja_*", "cabeza", Vector3(0.06, 0.08, 0.02), Vector3(0, 0, -14), "prisma", [0.08, 0.14, 0.03], "cuarzo", Vector3(0, 0.07, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.05, 0.32) if k == 0 else Vector3(0, 0, 0.15), Vector3(-40, 0, 0) if k == 0 else Vector3(14, 0, 0),
			"esfera", [0.08 + 0.015 * k, 0.24], "pelo_zorro" if k < 3 else "tela_blanca", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.1, -0.08, -0.2 + 0.42 * k), NULO, 0.22, 0.05, 0.04, "pelo_zorro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.22, 0), NULO, 0.2, 0.035, 0.025, "cuarzo")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.21, -0.02), NULO, "caja", [0.05, 0.03, 0.08], "hierro")
	_aro(l, "cabeza", Vector3(0, 0.16, 0), 0.1)


## Ciervo de vitral: entre las astas le crecieron vidrios de colores, como una ventana de capilla. Brama con luz.
static func _ciervo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.0, 0), NULO, "capsula", [0.24, 0.95], "pelo", NULO, Vector3(90, 0, 0))
	_q(l, "grupa", "cuerpo", Vector3(0, 0.02, 0.3), NULO, "esfera", [0.25, 0.46], "pelo")
	_q(l, "cola", "grupa", Vector3(0, 0.1, 0.22), Vector3(-30, 0, 0), "cono", [0.05, 0.01, 0.14, 6], "tela_blanca", Vector3(0, 0.07, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.14, -0.38), Vector3(-30, 0, 0), "cono", [0.15, 0.1, 0.5, 10], "pelo", Vector3(0, 0.25, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.5, 0), Vector3(30, 0, 0), "esfera", [0.11, 0.22], "pelo", NULO, NULO, Vector3(0.9, 1, 1.2))
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.1), NULO, "cono", [0.08, 0.05, 0.2, 8], "pelo", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0, -0.2), NULO, "esfera", [0.03], "hierro")
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.03, -0.05), NULO, "esfera", [0.026], "luz")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.06, 0.04), Vector3(0, 0, -60), "prisma", [0.06, 0.16, 0.02], "pelo", Vector3(0, 0.08, 0))
	var vidrios := ["aurora", "lila", "ambar_vidrio", "azul_vidrio"]
	_q(l, "asta_*", "cabeza", Vector3(0.05, 0.1, 0.02), Vector3(10, 0, -28), "cono", [0.028, 0.018, 0.5, 6], "asta", Vector3(0, 0.25, 0))
	for k in 3:
		_q(l, "rama_*%d" % k, "asta_*", Vector3(0, 0.15 + 0.15 * k, 0), Vector3(-40, 0, 20), "cono", [0.018, 0.006, 0.24, 5], "asta", Vector3(0, 0.12, 0))
		_q(l, "vidrio_*%d" % k, "asta_*", Vector3(0.0, 0.17 + 0.15 * k, -0.07), Vector3(-20, 0, 0), "caja", [0.012, 0.12, 0.12], vidrios[k], NULO)
	_q(l, "vidrio_alto", "cabeza", Vector3(0, 0.42, 0.02), NULO, "caja", [0.3, 0.16, 0.012], vidrios[3])
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.14, -0.14, -0.32 + 0.62 * k), NULO, 0.42, 0.07, 0.05, "pelo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.42, 0), NULO, 0.42, 0.04, 0.03, "cuarzo")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.43, -0.01), NULO, "cono", [0.045, 0.035, 0.07, 6], "hierro")
	_aro(l, "cabeza", Vector3(0, 0.62, 0), 0.14)


## Halo errante: un anillo de luz de los que bajan con la aurora, con seis lentes chicas dando vueltas y un ojo en el medio.
static func _halo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, 0))
	_q(l, "halo", "cuerpo", NULO, Vector3(-80, 0, 0), "toro", [0.5, 0.58], "verde")
	_q(l, "aro", "halo", NULO, NULO, "toro", [0.4, 0.44], "laton")
	_q(l, "nucleo", "cuerpo", NULO, NULO, "esfera", [0.16, 0.32], "cuarzo")
	_q(l, "pupila", "nucleo", Vector3(0, 0, -0.13), NULO, "esfera", [0.06], "luz")
	_q(l, "iris", "pupila", Vector3(0, 0, 0.02), Vector3(90, 0, 0), "toro", [0.06, 0.09], "aurora")
	for k in 6:
		var a := TAU * k / 6.0
		_lente(l, "satelite_%d" % k, "halo", Vector3(cos(a) * 0.54, 0, sin(a) * 0.54), 0.07, Vector3(0, -rad_to_deg(a), 90), "aurora" if k % 2 == 0 else "lila")
	for k in 5:
		_q(l, "cinta_%d" % k, "cuerpo", Vector3(-0.2 + 0.1 * k, -0.2, 0.02 * k), Vector3(0, 0, -8 + 4 * k), "caja", [0.04, 0.6, 0.005], "aurora" if k % 2 == 0 else "lila", Vector3(0, -0.3, 0))
	_aro(l, "cuerpo", Vector3(0, 0.62, 0), 0.12)


## Ojo de buey: la ventana redonda de una casa que la avalancha se llevó. Le crecieron patas de piedra y no piensa volver.
static func _ojo_buey(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.62, 0), NULO, "caja", [0.5, 0.2, 0.34], "piedra")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), NULO, "caja", [0.56, 0.4, 0.36], "piedra", Vector3(0, 0.2, 0))
	_q(l, "marco", "torso", Vector3(0, 0.85, 0), Vector3(90, 0, 0), "toro", [0.45, 0.6], "hierro")
	_q(l, "cristal", "marco", NULO, NULO, "cono", [0.47, 0.47, 0.1, 20], "esmerilado")
	_q(l, "pupila", "cristal", Vector3(0, -0.06, 0), NULO, "cono", [0.14, 0.14, 0.02, 14], "luz")
	_q(l, "cruz_0", "cristal", Vector3(0, -0.05, 0), NULO, "caja", [0.9, 0.02, 0.04], "hierro")
	_q(l, "cruz_1", "cristal", Vector3(0, -0.05, 0), NULO, "caja", [0.04, 0.02, 0.9], "hierro")
	for k in 12:
		var a := TAU * k / 12.0
		_q(l, "bulon_%d" % k, "marco", Vector3(cos(a) * 0.53, -0.06, sin(a) * 0.53), NULO, "esfera", [0.035], "acero")
	_q(l, "bisagra", "marco", Vector3(0.6, 0, 0), NULO, "cono", [0.05, 0.05, 0.2, 8], "hierro")
	_q(l, "escarcha", "marco", Vector3(-0.2, -0.07, 0.3), NULO, "esfera", [0.12, 0.08], "nieve")
	_tramo(l, "brazo_*", "torso", Vector3(0.36, 0.34, 0), Vector3(0, 0, 20), 0.4, 0.08, 0.06, "hierro")
	_q(l, "puno_*", "brazo_*", Vector3(0, -0.42, 0), NULO, "caja", [0.14, 0.14, 0.14], "piedra")
	_tramo(l, "muslo_*", "cadera", Vector3(0.16, -0.05, 0), NULO, 0.3, 0.1, 0.09, "piedra")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.3, 0), NULO, 0.26, 0.09, 0.11, "piedra")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.28, -0.04), NULO, "caja", [0.2, 0.08, 0.28], "roca")
	_aro(l, "marco", Vector3(0, 0, -0.75), 0.14)


## Aurora caída: un pedazo de aurora que bajó demasiado y se enredó en una máscara de hielo. Cuelga de su propia corona.
static func _aurora(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 2.0, 0))
	_q(l, "corona_luz", "cuerpo", NULO, NULO, "toro", [0.3, 0.36], "verde")
	_q(l, "mascara", "cuerpo", Vector3(0, -0.12, -0.28), NULO, "esfera", [0.16, 0.3], "hielo", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "ojo_*", "mascara", Vector3(0.055, 0.03, -0.05), NULO, "caja", [0.05, 0.016, 0.01], "violeta")
	_q(l, "boca", "mascara", Vector3(0, -0.07, -0.05), NULO, "caja", [0.04, 0.025, 0.01], "verde")
	for k in 6:
		var a := TAU * k / 6.0
		var mat := "aurora" if k % 2 == 0 else "lila"
		_q(l, "cinta_%d_0" % k, "cuerpo", Vector3(cos(a) * 0.3, 0, sin(a) * 0.3), Vector3(0, -rad_to_deg(a), 0), "caja", [0.18, 0.7, 0.008], mat, Vector3(0, -0.35, 0))
		_q(l, "cinta_%d_1" % k, "cinta_%d_0" % k, Vector3(0, -0.7, 0), NULO, "caja", [0.15, 0.6, 0.008], mat, Vector3(0, -0.3, 0))
		_q(l, "flecos_%d" % k, "cinta_%d_1" % k, Vector3(0, -0.6, 0), NULO, "esfera", [0.04], "verde" if k % 2 == 0 else "violeta")
	for k in 4:
		_q(l, "chispa_%d" % k, "corona_luz", Vector3(cos(k * 1.57) * 0.33, 0.06, sin(k * 1.57) * 0.33), NULO, "cono", [0.03, 0.003, 0.14, 4], "luz", Vector3(0, 0.07, 0))
	_aro(l, "cuerpo", Vector3(0, 0.22, 0), 0.14)


## Gota de lente: una gota del Ojo que se paró y se quedó redonda, haciendo de lupa. Adentro se le ve lo que tragó.
static func _gota(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.3, 0), NULO, "esfera", [0.3, 0.52], "hielo")
	_q(l, "punta", "cuerpo", Vector3(0, 0.2, 0.02), NULO, "cono", [0.2, 0.01, 0.3, 14], "hielo", Vector3(0, 0.15, 0))
	_q(l, "panza", "cuerpo", Vector3(0, -0.2, 0), NULO, "cono", [0.26, 0.28, 0.04, 16], "esmerilado")
	_q(l, "burbuja", "cuerpo", Vector3(0.06, -0.04, 0.05), NULO, "esfera", [0.08], "azul_vidrio")
	_q(l, "pescadito", "cuerpo", Vector3(-0.08, -0.06, 0.02), Vector3(0, 40, 0), "capsula", [0.025, 0.1], "ambar_vidrio", NULO, Vector3(0, 0, 90))
	_q(l, "ojo_*", "cuerpo", Vector3(0.09, 0.08, -0.25), NULO, "esfera", [0.04], "hierro")
	_q(l, "brillo_*", "ojo_*", Vector3(0.01, 0.015, -0.03), NULO, "esfera", [0.012], "luz")
	_q(l, "brillo", "cuerpo", Vector3(-0.12, 0.14, -0.18), NULO, "esfera", [0.05, 0.03], "luz")
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "gotita_%d" % k, "cuerpo", Vector3(cos(a) * 0.24, -0.24, sin(a) * 0.24), NULO, "esfera", [0.04], "hielo")
	_q(l, "pie_*", "cuerpo", Vector3(0.12, -0.27, -0.05), NULO, "esfera", [0.07, 0.06], "hielo")
	_aro(l, "punta", Vector3(0, 0.34, 0), 0.08)


## Caracol espiral: la concha es una lente enrollada sobre sí misma. Lo que mira por los cuernos, lo ve en espiral.
static func _caracol(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.16, 0))
	_q(l, "pie", "cuerpo", NULO, NULO, "capsula", [0.16, 0.95], "pie_babosa", NULO, Vector3(90, 0, 0), Vector3(1.1, 0.7, 1))
	_q(l, "baba", "pie", Vector3(0, -0.12, 0.1), NULO, "caja", [0.3, 0.01, 0.8], "esmerilado")
	_q(l, "concha", "cuerpo", Vector3(0, 0.32, 0.12), Vector3(0, 0, 90))
	for k in 5:
		var r := 0.32 - 0.055 * k
		_q(l, "vuelta_%d" % k, "concha", Vector3(0.03 * k, -0.06 * k, 0.02 * k), NULO, "toro", [r * 0.45, r], "cuarzo" if k % 2 == 0 else "laton")
	_q(l, "ombligo", "concha", Vector3(0.16, -0.3, 0.1), NULO, "esfera", [0.06], "violeta")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.08, -0.44), NULO, "esfera", [0.12, 0.2], "pie_babosa")
	_q(l, "boca", "cabeza", Vector3(0, -0.04, -0.1), NULO, "caja", [0.08, 0.015, 0.01], "hierro")
	for c: String in ["i", "d"]:
		var s := -1.0 if c == "i" else 1.0
		_q(l, "cuerno_%s0" % c, "cabeza", Vector3(s * 0.05, 0.08, 0), Vector3(-10, 0, -s * 20), "cono", [0.025, 0.018, 0.16, 6], "pie_babosa", Vector3(0, 0.08, 0))
		_q(l, "cuerno_%s1" % c, "cuerno_%s0" % c, Vector3(0, 0.16, 0), Vector3(-10, 0, 0), "cono", [0.018, 0.014, 0.14, 6], "pie_babosa", Vector3(0, 0.07, 0))
		_lente(l, "lente_" + c, "cuerno_%s1" % c, Vector3(0, 0.16, 0), 0.035, Vector3(90, 0, 0), "aurora")
	_aro(l, "concha", Vector3(0.3, 0, 0), 0.12)


## Garza de escarcha: pesca en el Ojo desde antes que hubiera pueblo. Tiene el pico de hielo y pica con la luz del agua.
static func _garza(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.0, 0))
	_q(l, "cuerpo", "cadera", Vector3(0, 0.15, 0), Vector3(-20, 0, 0), "esfera", [0.2, 0.52], "pluma", NULO, NULO, Vector3(0.85, 1, 1.3))
	_q(l, "ala_*", "cuerpo", Vector3(0.15, 0.04, 0.05), Vector3(0, 0, -6), "caja", [0.05, 0.3, 0.55], "pluma_gris", Vector3(0, -0.02, 0.08))
	_q(l, "remera_*", "ala_*", Vector3(0, -0.06, 0.32), Vector3(20, 0, 0), "caja", [0.03, 0.2, 0.3], "pluma_gris", Vector3(0, 0, 0.12))
	_q(l, "cola", "cuerpo", Vector3(0, -0.05, 0.3), Vector3(30, 0, 0), "caja", [0.18, 0.03, 0.24], "pluma", Vector3(0, 0, 0.1))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.15, -0.2), Vector3(-30, 0, 0), "cono", [0.07, 0.055, 0.28, 8], "pluma", Vector3(0, 0.14, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.28, 0), Vector3(50, 0, 0), "cono", [0.055, 0.045, 0.26, 8], "pluma", Vector3(0, 0.13, 0))
	_q(l, "cuello_2", "cuello_1", Vector3(0, 0.26, 0), Vector3(-40, 0, 0), "cono", [0.045, 0.04, 0.2, 8], "pluma", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello_2", Vector3(0, 0.22, 0), Vector3(20, 0, 0), "esfera", [0.07, 0.13], "pluma", NULO, NULO, Vector3(0.9, 1, 1.2))
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.06), NULO, "cono", [0.035, 0.003, 0.34, 6], "escarcha", Vector3(0, 0, -0.17), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.05, 0.02, -0.03), NULO, "esfera", [0.018], "luz")
	for k in 3:
		_q(l, "penacho_%d" % k, "cabeza", Vector3(0, 0.04, 0.05), Vector3(60 + 10 * k, 0, -10 + 10 * k), "cono", [0.008, 0.002, 0.24, 4], "escarcha", Vector3(0, 0.12, 0))
	_tramo(l, "muslo_*", "cadera", Vector3(0.08, 0, 0), NULO, 0.42, 0.03, 0.022, "escarcha")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.42, 0), NULO, 0.52, 0.022, 0.016, "escarcha")
	for k in 3:
		_q(l, "dedo_*%d" % k, "pierna_*", Vector3(0, -0.53, 0), Vector3(90, (k - 1) * 30, 0), "cono", [0.012, 0.004, 0.14, 4], "escarcha", Vector3(0, 0.07, 0))
	_aro(l, "cabeza", Vector3(0, 0.14, 0), 0.08)


## Velo de pulir: el paño con que se lustraban las lentes grandes. Quedó con la forma de quien lo usaba y sigue frotando.
static func _velo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.45, 0))
	_q(l, "capa", "cuerpo", NULO, NULO, "cono", [0.5, 0.14, 1.1, 14], "tela_blanca", Vector3(0, -0.5, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.12, 0), NULO, "esfera", [0.18, 0.32], "tela_blanca")
	_q(l, "hueco_*", "cabeza", Vector3(0.06, 0.03, -0.16), NULO, "esfera", [0.035, 0.05], "luz")
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_q(l, "punta_%d" % k, "capa", Vector3(cos(a) * 0.42, -1.0, sin(a) * 0.42), Vector3(sin(a) * 20.0, 0, -cos(a) * 20.0), "caja", [0.2, 0.36, 0.01], "tela_blanca", Vector3(0, -0.18, 0))
	for k in 6:
		_q(l, "pliegue_%d" % k, "capa", Vector3(sin(k * 1.05) * 0.3, -0.6, cos(k * 1.05) * 0.3), Vector3(0, rad_to_deg(k * 1.05), 0), "caja", [0.02, 0.9, 0.03], "tela", Vector3(0, -0.1, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.22, -0.12, 0), Vector3(20, 0, 30), "cono", [0.09, 0.05, 0.5, 8], "tela_blanca", Vector3(0, -0.25, 0))
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.52, 0), NULO, "esfera", [0.07, 0.12], "tela_blanca", NULO, NULO, Vector3(1, 0.7, 1))
	_q(l, "lustre", "mano_d", Vector3(0, -0.05, -0.04), Vector3(0, 0, 10), "caja", [0.2, 0.02, 0.16], "tela_azul")
	_q(l, "gota_lustre", "mano_i", Vector3(0, -0.06, 0), NULO, "esfera", [0.03], "ambar")
	_aro(l, "cabeza", Vector3(0, 0.22, 0), 0.12)


## Marco vacío: el cuadro de alguien del pueblo que se quedó sin la persona adentro. Camina como un atril buscando a quién copiar.
static func _marco(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.15, 0), Vector3(-8, 0, 0))
	for q: Array in [["lado_i", Vector3(-0.42, 0, 0), [0.1, 1.2, 0.08]], ["lado_d", Vector3(0.42, 0, 0), [0.1, 1.2, 0.08]],
			["arriba", Vector3(0, 0.55, 0), [0.94, 0.1, 0.08]], ["abajo", Vector3(0, -0.55, 0), [0.94, 0.1, 0.08]]]:
		_q(l, q[0], "cuerpo", q[1], NULO, "caja", q[2], "marco")
	for k in 4:
		_q(l, "esquina_%d" % k, "cuerpo", Vector3(0.42 * (1 if k % 2 == 0 else -1), 0.55 * (1 if k < 2 else -1), -0.04), Vector3(0, 0, 45), "caja", [0.13, 0.13, 0.03], "dorado")
	_q(l, "vacio", "cuerpo", NULO, NULO, "caja", [0.76, 1.0, 0.01], "vacio")
	_q(l, "silueta", "vacio", Vector3(0, 0.05, 0.01), NULO, "capsula", [0.14, 0.6], "violeta", NULO, NULO, Vector3(1, 1, 0.05))
	_q(l, "cordel", "arriba", Vector3(0, 0.05, 0.04), NULO, "cono", [0.006, 0.006, 0.4, 4], "cuero", Vector3(0, 0.12, 0), Vector3(0, 0, 60))
	_q(l, "clavo", "arriba", Vector3(0, 0.24, 0.04), NULO, "esfera", [0.025], "hierro")
	_q(l, "chapita", "abajo", Vector3(0, 0, -0.05), NULO, "caja", [0.22, 0.06, 0.01], "dorado")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "abajo", Vector3(0.3, -0.04, 0.05 + 0.3 * k), Vector3(-10 + 30 * k, 0, 8), 0.6, 0.03, 0.022, "marco")
	_aro(l, "arriba", Vector3(0, 0.3, 0), 0.14)


# --- Cómo andan ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"copia_tallador":
			var anda := func(giro: float, brio: float) -> Array:
				return _bipedo(giro, giro * 1.2) + [["brazo_i", Vector3(giro * 0.4, 0, 0), 0.5, 1], ["brazo_d", Vector3(giro * 0.8, 0, 0), 0.0, 1],
					["cadera", "p", Vector3(0, brio, 0), 0.0, 2], ["torso", Vector3(0, giro * 0.2, 0), 0.0, 1], ["delantal", Vector3(giro * 0.3, 0, 0), 0.25, 2]]
			return {
				"idle": [2.4, [["antebrazo_d", Vector3(18, 0, 16), 0.0, 2], ["antebrazo_i", Vector3(4, 0, 0), 0.0, 1], ["mano_d", Vector3(0, 30, 0), 0.0, 2],
					["cabeza", Vector3(10, 6, 0), 0.0, 1], ["torso", Vector3(3, 0, 0), 0.0, 1]]],
				"walk": [1.1, anda.call(24.0, 0.03)], "run": [0.65, anda.call(42.0, 0.07)],
			}
		&"copia_nino":
			var salta := func(giro: float, alto: float) -> Array:
				return _bipedo(giro, giro) + [["brazo_i", Vector3(giro * 1.2, 0, 10), 0.5, 1], ["brazo_d", Vector3(giro * 1.2, 0, -10), 0.0, 1],
					["cadera", "p", Vector3(0, alto, 0), 0.0, 2], ["trenza_i", Vector3(0, 0, 24), 0.0, 2], ["trenza_d", Vector3(0, 0, 24), 0.1, 2], ["punta_bufanda", Vector3(20, 0, 0), 0.0, 2]]
			return {
				"idle": [1.8, [["cadera", Vector3(0, 0, 6), 0.0, 1], ["cabeza", Vector3(0, 0, -10), 0.0, 1], ["trenza_i", Vector3(0, 0, 14), 0.0, 1], ["trenza_d", Vector3(0, 0, 14), 0.0, 1],
					["antebrazo_d", Vector3(30, 0, 0), 0.0, 2], ["trompo", Vector3(0, 90, 0), 0.0, 4]]],
				"walk": [0.75, salta.call(34.0, 0.06)], "run": [0.45, salta.call(52.0, 0.12)],
			}
		&"lupa_andante":
			var camina := func(giro: float) -> Array:
				return [["pata_i0", Vector3(0, giro, 0), 0.0, 1], ["pata_d1", Vector3(0, giro, 0), 0.0, 1], ["pata_d0", Vector3(0, giro, 0), 0.5, 1], ["pata_i1", Vector3(0, giro, 0), 0.5, 1],
					["cana_i0", Vector3(0, 0, giro * 0.6), 0.25, 1], ["cana_d1", Vector3(0, 0, -giro * 0.6), 0.25, 1], ["cana_d0", Vector3(0, 0, -giro * 0.6), 0.75, 1], ["cana_i1", Vector3(0, 0, giro * 0.6), 0.75, 1],
					["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["mango", Vector3(giro * 0.2, 0, 0), 0.0, 2]]
			return {
				"idle": [3.0, [["mango", Vector3(4, 0, 6), 0.0, 1], ["anillo", Vector3(0, 0, 24), 0.0, 1], ["pupila", "e", 0.3, 0.0, 2], ["brillo", "e", 0.6, 0.3, 1]]],
				"walk": [1.0, camina.call(26.0)], "run": [0.55, camina.call(40.0)],
			}
		&"prisma_reptante":
			var repta := func(giro: float) -> Array:
				return _pasos(2, Vector3(0, giro, giro * 0.6)) + [["cuerpo", Vector3(0, giro * 0.4, 0), 0.0, 1], ["cuello", Vector3(0, -giro * 0.4, 0), 0.0, 1]] + _onda("cola_%d", 4, Vector3(0, giro * 0.6, 0), 0.12)
			return {
				"idle": [2.6, [["cabeza", Vector3(6, 14, 0), 0.0, 1], ["lengua", "e", 0.6, 0.0, 4]] + _onda("cola_%d", 4, Vector3(0, 8, 0), 0.15) + _onda("cresta_%d", 6, Vector3(0, 0, 8), 0.1)],
				"walk": [0.9, repta.call(26.0)], "run": [0.5, repta.call(40.0)],
			}
		&"anteojo_largo":
			var flota := func(brio: float) -> Array:
				return [["tunica", Vector3(brio * 8, 0, 4), 0.0, 1], ["tunica", "p", Vector3(0, 0.04 + brio * 0.04, 0), 0.0, 2], ["ruedo", Vector3(brio * 10, 0, 6), 0.2, 1],
					["manga_i", Vector3(6, 0, 0), 0.0, 1], ["manga_d", Vector3(6, 0, 0), 0.5, 1], ["tubo_0", Vector3(4, 6, 0), 0.0, 1]]
			return {
				"idle": [3.4, flota.call(0.0) + [["tubo_0", Vector3(0, 24, 0), 0.0, 1], ["tubo_1", "p", Vector3(0, 0.04, 0), 0.0, 1], ["luz_objetivo", "e", 0.4, 0.0, 2]]],
				"walk": [1.4, flota.call(1.0)], "run": [0.8, flota.call(2.0)],
			}
		&"polilla_aurora":
			var aletea := func(cuanto: float) -> Array:
				return [["ala_i", Vector3(0, 0, cuanto), 0.0, 1], ["ala_d", Vector3(0, 0, -cuanto), 0.0, 1], ["alita_i", Vector3(0, 0, cuanto * 0.8), 0.1, 1], ["alita_d", Vector3(0, 0, -cuanto * 0.8), 0.1, 1],
					["punta_i", Vector3(0, 0, cuanto * 0.4), 0.2, 1], ["punta_d", Vector3(0, 0, -cuanto * 0.4), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.5, 1], ["abdomen", Vector3(8, 0, 0), 0.3, 1]]
			return {
				"idle": [0.7, aletea.call(36.0) + [["antena_i", Vector3(10, 0, 0), 0.0, 1], ["antena_d", Vector3(10, 0, 0), 0.2, 1], ["ojo_ala_i", "e", 0.4, 0.0, 1], ["ojo_ala_d", "e", 0.4, 0.0, 1]]],
				"walk": [0.5, aletea.call(48.0) + [["cuerpo", Vector3(-6, 0, 6), 0.0, 1]]],
				"run": [0.32, aletea.call(56.0) + [["cuerpo", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"cuarzo_bruto":
			var pisa := func(giro: float, brio: float) -> Array:
				return _bipedo(giro, giro) + [["torso", Vector3(0, giro * 0.3, giro * 0.15), 0.0, 1], ["brazo_i", Vector3(giro, 0, 0), 0.5, 1], ["brazo_d", Vector3(giro, 0, 0), 0.0, 1],
					["cadera", "p", Vector3(0, brio, 0), 0.25, 2], ["cabeza", Vector3(0, -giro * 0.2, 0), 0.0, 1]]
			return {
				"idle": [3.6, [["torso", "e", 0.03, 0.0, 1], ["cabeza", Vector3(4, 10, 0), 0.0, 1], ["brazo_i", Vector3(4, 0, 4), 0.0, 1], ["brazo_d", Vector3(4, 0, -4), 0.3, 1],
					["brillo_0", "e", 0.6, 0.0, 1], ["brillo_1", "e", 0.6, 0.33, 1], ["brillo_2", "e", 0.6, 0.66, 1]]],
				"walk": [1.6, pisa.call(16.0, 0.03)], "run": [0.95, pisa.call(26.0, 0.07)],
			}
		&"muela_suelta":
			var rueda := func(cuanto: float, alto: float) -> Array:
				return [["rueda", Vector3(cuanto, 0, 0), 0.0, 1], ["eje", Vector3(cuanto, 0, 0), 0.0, 1], ["manija_i", Vector3(cuanto * 1.4, 0, 0), 0.0, 1], ["manija_d", Vector3(cuanto * 1.4, 0, 0), 0.5, 1],
					["cuerpo", "p", Vector3(0, alto, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 4), 0.0, 1]] + _onda("chispa_%d", 5, Vector3(40, 0, 0), 0.2)
			return {
				"idle": [2.2, [["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["manija_i", Vector3(10, 0, 0), 0.0, 1], ["manija_d", Vector3(10, 0, 0), 0.5, 1], ["ojo_i", "e", 0.2, 0.0, 1], ["ojo_d", "e", 0.2, 0.0, 1]]],
				"walk": [1.0, rueda.call(60.0, 0.02)], "run": [0.5, rueda.call(90.0, 0.05)],
			}
		&"buril_saltarin":
			var brinca := func(alto: float, inclina: float) -> Array:
				return [["cuerpo", "p", Vector3(0, alto, 0), 0.0, 1], ["vastago", Vector3(inclina, 0, 0), 0.25, 1], ["pomo", "e", 0.08, 0.5, 1],
					["brazo_i", Vector3(0, 0, 30), 0.0, 1], ["brazo_d", Vector3(0, 0, -30), 0.0, 1], ["viruta_0", Vector3(0, 90, 0), 0.0, 1]]
			return {
				"idle": [1.4, brinca.call(0.05, 4.0) + [["pomo", Vector3(0, 30, 0), 0.0, 1]]],
				"walk": [0.6, brinca.call(0.3, 16.0)], "run": [0.4, brinca.call(0.5, 26.0)],
			}
		&"reflejo_tardio":
			var deriva := func(brio: float) -> Array:
				return [["cuerpo", "p", Vector3(0.04 * brio, 0.08, 0), 0.0, 1], ["cuerpo", Vector3(brio * 6, 8, 4), 0.0, 1],
					["figura", "p", Vector3(0.06, 0.04, 0), 0.25, 1], ["figura", Vector3(0, 12, 6), 0.3, 1], ["mano_i", "p", Vector3(0.05, 0.06, 0.04), 0.3, 1], ["mano_d", "p", Vector3(0.05, 0.06, 0.04), 0.6, 1]] + _onda("astilla_%d", 4, Vector3(0, 40, 0), 0.2)
			return {
				"idle": [3.0, deriva.call(0.0) + [["cabeza", Vector3(0, 30, 0), 0.4, 1]]],
				"walk": [1.6, deriva.call(1.0)], "run": [0.9, deriva.call(2.0)],
			}
		&"zorro_facetado":
			var trota := func(giro: float, alto: float) -> Array:
				return _pasos(2, Vector3(giro, 0, 0)) + [["cana_i0", Vector3(-giro * 0.7, 0, 0), 0.25, 1], ["cana_d0", Vector3(-giro * 0.7, 0, 0), 0.75, 1], ["cana_i1", Vector3(giro * 0.7, 0, 0), 0.75, 1], ["cana_d1", Vector3(giro * 0.7, 0, 0), 0.25, 1],
					["cuerpo", "p", Vector3(0, alto, 0), 0.0, 2], ["cuello", Vector3(giro * 0.2, 0, 0), 0.0, 2]] + _onda("cola_%d", 4, Vector3(6, giro * 0.5, 0), 0.12)
			return {
				"idle": [2.2, [["cabeza", Vector3(6, 20, 0), 0.0, 1], ["oreja_i", Vector3(0, 0, 14), 0.0, 3], ["oreja_d", Vector3(0, 0, -14), 0.2, 3], ["cuerpo", "e", 0.02, 0.0, 1]] + _onda("cola_%d", 4, Vector3(0, 14, 0), 0.15)],
				"walk": [0.8, trota.call(26.0, 0.02)], "run": [0.42, trota.call(48.0, 0.08)],
			}
		&"ciervo_vitral":
			var anda := func(giro: float, alto: float) -> Array:
				return _pasos(2, Vector3(giro, 0, 0)) + [["cana_i0", Vector3(-giro * 0.8, 0, 0), 0.25, 1], ["cana_d0", Vector3(-giro * 0.8, 0, 0), 0.75, 1], ["cana_i1", Vector3(giro * 0.8, 0, 0), 0.75, 1], ["cana_d1", Vector3(giro * 0.8, 0, 0), 0.25, 1],
					["cuerpo", "p", Vector3(0, alto, 0), 0.0, 2], ["cuello", Vector3(giro * 0.25, 0, 0), 0.0, 2], ["cola", Vector3(14, 0, 0), 0.0, 2]]
			return {
				"idle": [3.2, [["cuello", Vector3(8, 10, 0), 0.0, 1], ["oreja_i", Vector3(0, 0, 16), 0.0, 3], ["oreja_d", Vector3(0, 0, -16), 0.4, 3], ["vidrio_alto", "e", 0.08, 0.0, 1],
					["vidrio_i0", "e", 0.1, 0.0, 1], ["vidrio_d1", "e", 0.1, 0.5, 1]]],
				"walk": [1.1, anda.call(22.0, 0.02)], "run": [0.55, anda.call(42.0, 0.1)],
			}
		&"halo_errante":
			var gira := func(brio: float) -> Array:
				return [["halo", Vector3(0, 0, 18 + brio * 10), 0.0, 1], ["aro", Vector3(0, 90, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(-brio * 10, 0, 0), 0.0, 1],
					["nucleo", Vector3(0, 20, 0), 0.25, 1]] + _onda("satelite_%d", 6, Vector3(30, 0, 0), 0.16) + _onda("cinta_%d", 5, Vector3(10 + brio * 8, 0, 6), 0.12)
			return {"idle": [2.8, gira.call(0.0) + [["pupila", "e", 0.3, 0.0, 2]]], "walk": [1.6, gira.call(1.0)], "run": [0.9, gira.call(2.0)]}
		&"ojo_buey":
			var pisa := func(giro: float, alto: float) -> Array:
				return _bipedo(giro, giro) + [["torso", Vector3(0, giro * 0.3, 0), 0.0, 1], ["marco", Vector3(0, 0, giro * 0.2), 0.0, 1], ["brazo_i", Vector3(giro, 0, 0), 0.5, 1], ["brazo_d", Vector3(giro, 0, 0), 0.0, 1],
					["cadera", "p", Vector3(0, alto, 0), 0.25, 2]]
			return {
				"idle": [3.0, [["marco", Vector3(0, 0, 8), 0.0, 1], ["pupila", "e", 0.4, 0.0, 1], ["torso", "e", 0.02, 0.0, 1], ["brazo_i", Vector3(4, 0, 0), 0.0, 1], ["brazo_d", Vector3(4, 0, 0), 0.5, 1]]],
				"walk": [1.3, pisa.call(20.0, 0.03)], "run": [0.75, pisa.call(34.0, 0.07)],
			}
		&"aurora_caida":
			var ondea := func(cuanto: float, brio: float) -> Array:
				var o: Array = [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(-brio * 8, 0, 0), 0.0, 1], ["corona_luz", Vector3(0, 60, 0), 0.0, 1], ["mascara", Vector3(0, 8, 4), 0.3, 1]]
				for k in 6:
					o.append(["cinta_%d_0" % k, Vector3(cuanto, 0, cuanto * 0.5), k * 0.16, 1])
					o.append(["cinta_%d_1" % k, Vector3(cuanto * 1.3, 0, 0), k * 0.16 + 0.15, 1])
				return o
			return {"idle": [3.0, ondea.call(10.0, 0.0) + _onda("chispa_%d", 4, Vector3(0, 40, 0), 0.25)], "walk": [1.8, ondea.call(18.0, 1.0)], "run": [1.0, ondea.call(26.0, 2.0)]}
		&"gota_lente":
			var rebota := func(alto: float, aplasta: float) -> Array:
				return [["cuerpo", "p", Vector3(0, alto, 0), 0.0, 1], ["cuerpo", "e", aplasta, 0.5, 1], ["punta", Vector3(14, 0, 8), 0.2, 1], ["pie_i", "p", Vector3(0, 0, -0.04), 0.0, 1], ["pie_d", "p", Vector3(0, 0, -0.04), 0.5, 1],
					["pescadito", Vector3(0, 60, 0), 0.0, 1], ["burbuja", "p", Vector3(0, 0.05, 0), 0.0, 1]]
			return {"idle": [2.0, rebota.call(0.02, 0.04) + _onda("gotita_%d", 6, Vector3(0, 0, 0), 0.1)], "walk": [0.7, rebota.call(0.14, 0.12)], "run": [0.45, rebota.call(0.24, 0.18)]}
		&"caracol_espiral":
			var arrastra := func(cuanto: float) -> Array:
				return [["pie", "e", cuanto * 0.003, 0.0, 1], ["pie", "p", Vector3(0, 0, cuanto * 0.002), 0.0, 1], ["concha", Vector3(cuanto * 0.2, 0, 4), 0.25, 1], ["cabeza", Vector3(0, cuanto * 0.3, 0), 0.0, 1],
					["cuerno_i0", Vector3(10, 0, 8), 0.0, 1], ["cuerno_d0", Vector3(10, 0, -8), 0.3, 1], ["cuerno_i1", Vector3(16, 0, 0), 0.1, 1], ["cuerno_d1", Vector3(16, 0, 0), 0.4, 1]]
			return {"idle": [3.4, arrastra.call(4.0) + [["ombligo", "e", 0.4, 0.0, 1]]], "walk": [1.8, arrastra.call(16.0)], "run": [1.1, arrastra.call(26.0)]}
		&"garza_escarcha":
			var zancada := func(giro: float, alto: float) -> Array:
				return _bipedo(giro, -giro * 1.3) + [["cuerpo", Vector3(giro * 0.15, 0, 0), 0.0, 2], ["cuello_0", Vector3(giro * 0.3, 0, 0), 0.0, 2], ["cuello_1", Vector3(-giro * 0.5, 0, 0), 0.0, 2],
					["cadera", "p", Vector3(0, alto, 0), 0.25, 2], ["cola", Vector3(10, 0, 0), 0.0, 2]]
			return {
				"idle": [3.4, [["cuello_1", Vector3(10, 0, 0), 0.0, 1], ["cuello_2", Vector3(-10, 14, 0), 0.2, 1], ["cabeza", Vector3(0, 30, 0), 0.4, 1], ["muslo_d", Vector3(40, 0, 0), 0.0, 1], ["pierna_d", Vector3(-50, 0, 0), 0.0, 1]] + _onda("penacho_%d", 3, Vector3(12, 0, 0), 0.1)],
				"walk": [1.3, zancada.call(22.0, 0.03)], "run": [0.7, zancada.call(38.0, 0.08) + [["ala_i", Vector3(0, 0, 30), 0.0, 2], ["ala_d", Vector3(0, 0, -30), 0.0, 2]]],
			}
		&"velo_pulidor":
			var flota := func(brio: float) -> Array:
				return [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["capa", Vector3(brio * 8, 0, 4), 0.2, 1], ["brazo_i", Vector3(14, 0, 10), 0.0, 1], ["brazo_d", Vector3(14, 0, -10), 0.5, 1],
					["mano_d", Vector3(0, 40, 0), 0.0, 2]] + _onda("punta_%d", 4, Vector3(14 + brio * 10, 0, 0), 0.2) + _onda("pliegue_%d", 6, Vector3(0, 0, 6), 0.1)
			return {"idle": [2.8, flota.call(0.0) + [["cabeza", Vector3(0, 0, 10), 0.0, 1], ["hueco_i", "e", 0.4, 0.0, 1], ["hueco_d", "e", 0.4, 0.0, 1]]], "walk": [1.6, flota.call(1.0)], "run": [0.9, flota.call(2.0)]}
		&"marco_vacio":
			var anda := func(giro: float, alto: float) -> Array:
				return [["pata_i0", Vector3(giro, 0, 0), 0.0, 1], ["pata_d0", Vector3(giro, 0, 0), 0.5, 1], ["pata_i1", Vector3(-giro, 0, 0), 0.5, 1], ["pata_d1", Vector3(-giro, 0, 0), 0.0, 1],
					["cuerpo", Vector3(0, 0, giro * 0.2), 0.0, 1], ["cuerpo", "p", Vector3(0, alto, 0), 0.0, 2], ["cordel", Vector3(0, 0, 20), 0.0, 2]]
			return {
				"idle": [3.2, [["cuerpo", Vector3(4, 0, 3), 0.0, 1], ["silueta", "e", 0.2, 0.0, 1], ["silueta", "p", Vector3(0.1, 0.02, 0), 0.0, 1], ["cordel", Vector3(0, 0, 10), 0.0, 1]]],
				"walk": [1.2, anda.call(20.0, 0.03)], "run": [0.7, anda.call(34.0, 0.07)],
			}
	return {}


# --- Cómo pegan ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "cuerpo"
	match id:
		&"copia_tallador":
			hit = "torso"
			# Pule en redondo, dos vueltas de muñeca contra el aire, y empuja con la palma.
			o["attack_a"] = [1.3, [[0.0, {}], [0.3, {"brazo_d": Vector3(60, 0, -20), "antebrazo_d": Vector3(-30, 0, 30)}], [0.45, {"brazo_d": Vector3(70, 0, 20), "antebrazo_d": Vector3(-30, 0, -30)}],
				[0.6, {"brazo_d": Vector3(80, 0, -10), "antebrazo_d": Vector3(-10, 0, 20), "torso": Vector3(-10, -20, 0)}], [0.78, {"brazo_d": Vector3(90, 0, 0), "antebrazo_d": Vector3(0, 0, 0), "torso": Vector3(-18, 20, 0), "p:cadera": Vector3(0, 0, -0.2)}], [1.3, {}]]]
			# Levanta la lente a la altura del ojo, la talla en el aire con tres cortes y la suelta.
			o["attack_b"] = [2.2, [[0.0, {}], [0.6, {"brazo_i": Vector3(120, 0, 30), "antebrazo_i": Vector3(-60, 0, 0), "cabeza": Vector3(-10, 10, 0), "e:monoculo": Vector3(1.4, 1.4, 1.4)}],
				[0.9, {"brazo_i": Vector3(120, 0, 30), "antebrazo_i": Vector3(-60, 0, 0), "brazo_d": Vector3(100, 0, -40)}], [1.1, {"brazo_i": Vector3(120, 0, 30), "antebrazo_i": Vector3(-60, 0, 0), "brazo_d": Vector3(60, 0, 20)}],
				[1.3, {"brazo_i": Vector3(120, 0, 30), "antebrazo_i": Vector3(-60, 0, 0), "brazo_d": Vector3(110, 0, 0)}], [1.55, {"brazo_i": Vector3(70, 0, -10), "e:lente_mano": Vector3(2.2, 2.2, 2.2), "torso": Vector3(-14, 0, 0)}], [2.2, {}]]]
		&"copia_nino":
			hit = "torso"
			# Berrinche: patalea con un pie, después con el otro, y golpea el piso con los dos puños.
			o["attack_a"] = [1.2, [[0.0, {}], [0.25, {"muslo_d": Vector3(60, 0, 0), "pierna_d": Vector3(-40, 0, 0), "brazo_i": Vector3(-20, 0, 40), "brazo_d": Vector3(-20, 0, -40)}],
				[0.4, {"muslo_d": Vector3(0, 0, 0), "p:cadera": Vector3(0, -0.04, 0)}], [0.55, {"muslo_i": Vector3(60, 0, 0), "pierna_i": Vector3(-40, 0, 0)}],
				[0.75, {"muslo_i": Vector3(0, 0, 0), "torso": Vector3(30, 0, 0), "brazo_i": Vector3(140, 0, 0), "brazo_d": Vector3(140, 0, 0), "p:cadera": Vector3(0, -0.08, 0)}], [1.2, {}]]]
			# Escondida: se tapa los ojos, cuenta agachado y salta con los brazos abiertos.
			o["attack_b"] = [2.0, [[0.0, {}], [0.5, {"brazo_i": Vector3(130, 0, -20), "brazo_d": Vector3(130, 0, 20), "antebrazo_i": Vector3(-90, 0, 0), "antebrazo_d": Vector3(-90, 0, 0), "cabeza": Vector3(20, 0, 0), "p:cadera": Vector3(0, -0.18, 0)}],
				[1.2, {"brazo_i": Vector3(130, 0, -20), "brazo_d": Vector3(130, 0, 20), "antebrazo_i": Vector3(-90, 0, 0), "antebrazo_d": Vector3(-90, 0, 0), "cabeza": Vector3(20, 0, 10), "p:cadera": Vector3(0, -0.2, 0)}],
				[1.45, {"brazo_i": Vector3(0, 0, -120), "brazo_d": Vector3(0, 0, 120), "cabeza": Vector3(-20, 0, 0), "p:cadera": Vector3(0, 0.25, 0)}], [2.0, {}]]]
		&"lupa_andante":
			hit = "anillo"
			# Se inclina como quien acerca la lupa a la hoja y aprieta el foco.
			o["attack_a"] = [1.4, [[0.0, {}], [0.5, {"mango": Vector3(-30, 0, 0), "anillo": Vector3(-50, 0, 0), "e:pupila": Vector3(0.5, 0.5, 1)}], [0.75, {"mango": Vector3(-40, 0, 0), "anillo": Vector3(-60, 0, 0), "e:pupila": Vector3(0.25, 0.25, 1), "e:brillo": Vector3(2, 2, 2)}], [1.4, {}]]]
			# Se para en puntas, apunta el vidrio al sol y lo baja despacio sobre el blanco.
			o["attack_b"] = [2.4, [[0.0, {}], [0.7, {"p:cuerpo": Vector3(0, 0.2, 0), "anillo": Vector3(80, 0, 0), "cana_i0": Vector3(0, 0, 30), "cana_d0": Vector3(0, 0, -30), "cana_i1": Vector3(0, 0, 30), "cana_d1": Vector3(0, 0, -30)}],
				[1.3, {"p:cuerpo": Vector3(0, 0.2, 0), "anillo": Vector3(70, 0, 0), "e:pupila": Vector3(1.8, 1.8, 1)}], [1.8, {"p:cuerpo": Vector3(0, 0.05, 0), "anillo": Vector3(-40, 0, 0), "e:pupila": Vector3(0.4, 0.4, 1)}], [2.4, {}]]]
		&"prisma_reptante":
			# Abre la boca y barre de un lado al otro: el abanico sale de la cabeza.
			o["attack_a"] = [1.2, [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 40, 0), "cuello": Vector3(-20, 20, 0), "e:lengua": Vector3(1, 3, 1)}], [0.8, {"cuerpo": Vector3(0, -40, 0), "cuello": Vector3(-20, -20, 0), "e:lengua": Vector3(1, 3, 1)}], [1.2, {}]]]
			# Se para sobre la cola y la cresta se enciende de punta a punta antes de soltar el rayo.
			o["attack_b"] = [2.0, [[0.0, {}], [0.6, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.25, 0.1), "pata_i0": Vector3(-40, 0, 0), "pata_d0": Vector3(-40, 0, 0), "cola_0": Vector3(30, 0, 0)}],
				[1.0, {"cuerpo": Vector3(-46, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "e:cresta_0": Vector3(1.5, 1.5, 1.5), "e:cresta_2": Vector3(1.5, 1.5, 1.5), "e:cresta_4": Vector3(1.5, 1.5, 1.5)}],
				[1.25, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.1), "e:cresta_1": Vector3(1.5, 1.5, 1.5), "e:cresta_3": Vector3(1.5, 1.5, 1.5), "e:cresta_5": Vector3(1.5, 1.5, 1.5)}], [2.0, {}]]]
		&"anteojo_largo":
			hit = "tunica"
			# Recoge los tubos y los dispara de golpe, como un empujón de bronce.
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"p:tubo_1": Vector3(0, -0.22, 0), "p:tubo_2": Vector3(0, -0.2, 0), "tunica": Vector3(10, 0, 0)}], [0.6, {"p:tubo_1": Vector3(0, 0.12, 0), "p:tubo_2": Vector3(0, 0.15, 0), "tunica": Vector3(-12, 0, 0)}], [1.1, {}]]]
			# Estira el catalejo entero, lo apoya en las manos y mira tres veces, corrigiendo la puntería.
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"p:tubo_1": Vector3(0, 0.18, 0), "p:tubo_2": Vector3(0, 0.22, 0), "manga_i": Vector3(90, 0, 10), "manga_d": Vector3(90, 0, -10)}],
				[1.1, {"p:tubo_1": Vector3(0, 0.18, 0), "p:tubo_2": Vector3(0, 0.22, 0), "tubo_0": Vector3(-6, 8, 0), "e:luz_objetivo": Vector3(2, 2, 2)}], [1.6, {"p:tubo_1": Vector3(0, 0.18, 0), "p:tubo_2": Vector3(0, 0.22, 0), "tubo_0": Vector3(-4, -8, 0), "e:luz_objetivo": Vector3(2, 2, 2)}],
				[2.1, {"p:tubo_1": Vector3(0, 0.18, 0), "p:tubo_2": Vector3(0, 0.22, 0), "tubo_0": Vector3(-8, 0, 0), "e:luz_objetivo": Vector3(3, 3, 3)}], [2.6, {}]]]
		&"polilla_aurora":
			# Junta las alas adelante de un aplauso y suelta la nube de polvo.
			o["attack_a"] = [1.0, [[0.0, {}], [0.35, {"ala_i": Vector3(0, 50, -60), "ala_d": Vector3(0, -50, 60), "cuerpo": Vector3(-20, 0, 0)}], [0.5, {"ala_i": Vector3(0, -60, 20), "ala_d": Vector3(0, 60, -20), "cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.3)}], [1.0, {}]]]
			# Se abre de alas y gira despacio sobre sí misma, dejando caer las escamas.
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "p:cuerpo": Vector3(0, 0.4, 0), "e:ojo_ala_i": Vector3(2, 2, 2), "e:ojo_ala_d": Vector3(2, 2, 2)}],
				[1.4, {"ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "p:cuerpo": Vector3(0, 0.4, 0), "cuerpo": Vector3(0, 170, 0)}], [2.0, {"p:cuerpo": Vector3(0, 0.2, 0), "cuerpo": Vector3(0, 350, 0)}], [2.4, {}]]]
		&"cuarzo_bruto":
			hit = "torso"
			# Levanta los dos puños juntos por encima de la cabeza y los baja contra el suelo.
			o["attack_a"] = [1.6, [[0.0, {}], [0.7, {"brazo_i": Vector3(170, 0, 20), "brazo_d": Vector3(170, 0, -20), "antebrazo_i": Vector3(-20, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "torso": Vector3(-14, 0, 0)}],
				[0.9, {"brazo_i": Vector3(40, 0, 10), "brazo_d": Vector3(40, 0, -10), "torso": Vector3(30, 0, 0), "p:cadera": Vector3(0, -0.15, 0)}], [1.6, {}]]]
			# Abre los brazos y las vetas del pecho se encienden; después pisa fuerte con los dos pies.
			o["attack_b"] = [2.6, [[0.0, {}], [0.8, {"brazo_i": Vector3(0, 0, -100), "brazo_d": Vector3(0, 0, 100), "e:pecho": Vector3(1.3, 1.3, 1.3), "e:brillo_1": Vector3(2, 2, 2), "torso": Vector3(-16, 0, 0)}],
				[1.3, {"muslo_d": Vector3(50, 0, 0), "pierna_d": Vector3(-40, 0, 0), "brazo_i": Vector3(0, 0, -100), "brazo_d": Vector3(0, 0, 100)}], [1.5, {"p:cadera": Vector3(0, -0.12, 0), "torso": Vector3(10, 0, 0)}],
				[1.8, {"muslo_i": Vector3(50, 0, 0), "pierna_i": Vector3(-40, 0, 0)}], [2.0, {"p:cadera": Vector3(0, -0.14, 0), "torso": Vector3(16, 0, 0)}], [2.6, {}]]]
		&"muela_suelta":
			# Se ladea, gira en el lugar haciendo chispas y sale disparada.
			o["attack_a"] = [1.2, [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 0, 20), "rueda": Vector3(-120, 0, 0), "e:chispa_2": Vector3(3, 3, 3)}], [0.6, {"cuerpo": Vector3(0, 0, -10), "rueda": Vector3(-300, 0, 0), "p:cuerpo": Vector3(0, 0, -0.6)}], [1.2, {}]]]
			# Salta sobre el eje, pega contra el piso y rebota.
			o["attack_b"] = [2.0, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, -0.08, 0), "manija_i": Vector3(-60, 0, 0), "manija_d": Vector3(-60, 0, 0)}], [0.9, {"p:cuerpo": Vector3(0, 0.9, -0.4), "rueda": Vector3(-180, 0, 0)}],
				[1.15, {"p:cuerpo": Vector3(0, 0, -0.8), "rueda": Vector3(-300, 0, 0)}], [1.4, {"p:cuerpo": Vector3(0, 0.4, -1.0)}], [2.0, {}]]]
		&"buril_saltarin":
			hit = "pomo"
			# Tres pinchazos cortos: se inclina y se clava.
			o["attack_a"] = [0.9, [[0.0, {}], [0.2, {"vastago": Vector3(-50, 0, 0)}], [0.3, {"vastago": Vector3(-10, 0, 0)}], [0.45, {"vastago": Vector3(-55, 0, 0)}], [0.55, {"vastago": Vector3(-10, 0, 0)}], [0.7, {"vastago": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [0.9, {}]]]
			# Se encoge sobre la punta y salta alto, girando, para clavarse donde cae.
			o["attack_b"] = [2.0, [[0.0, {}], [0.5, {"e:pomo": Vector3(1.2, 0.7, 1.2), "p:cuerpo": Vector3(0, -0.06, 0)}], [0.9, {"p:cuerpo": Vector3(0, 1.4, -0.6), "vastago": Vector3(0, 180, 0)}], [1.2, {"p:cuerpo": Vector3(0, 0.2, -1.2), "vastago": Vector3(-20, 360, 0)}], [2.0, {}]]]
		&"reflejo_tardio":
			# El de adentro se asoma de golpe y pega con las dos manos; el marco se queda quieto.
			o["attack_a"] = [1.2, [[0.0, {}], [0.45, {"p:figura": Vector3(0, 0, 0.1)}], [0.65, {"p:figura": Vector3(0, 0, -0.6), "p:mano_i": Vector3(0.3, 0.1, -0.6), "p:mano_d": Vector3(-0.3, 0.1, -0.6)}], [1.2, {}]]]
			# El espejo da media vuelta y la figura queda del otro lado, mirando para atrás.
			o["attack_b"] = [2.4, [[0.0, {}], [0.8, {"cuerpo": Vector3(0, 90, 0)}], [1.2, {"cuerpo": Vector3(0, 180, 0), "e:espejo": Vector3(1.2, 1.2, 1.2)}], [1.7, {"cuerpo": Vector3(0, 180, 0), "p:figura": Vector3(0, 0, 0.4)}], [2.4, {}]]]
		&"zorro_facetado":
			# Muerde a un lado y al otro, cruzado.
			o["attack_a"] = [1.0, [[0.0, {}], [0.3, {"cuello": Vector3(10, 30, 0), "mandibula": Vector3(30, 0, 0)}], [0.45, {"cuello": Vector3(-20, -20, 0), "mandibula": Vector3(0, 0, 0), "p:cuerpo": Vector3(-0.1, 0, -0.2)}],
				[0.6, {"cuello": Vector3(10, -30, 0), "mandibula": Vector3(30, 0, 0)}], [0.75, {"cuello": Vector3(-20, 20, 0), "mandibula": Vector3(0, 0, 0), "p:cuerpo": Vector3(0.1, 0, -0.3)}], [1.0, {}]]]
			# Se agazapa, mueve la cola de lado a lado y sale en zigzag.
			o["attack_b"] = [2.0, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, -0.12, 0.1), "pata_i0": Vector3(-30, 0, 0), "pata_d0": Vector3(-30, 0, 0), "cola_1": Vector3(0, 40, 0)}], [0.8, {"p:cuerpo": Vector3(0, -0.12, 0.1), "cola_1": Vector3(0, -40, 0)}],
				[1.0, {"p:cuerpo": Vector3(0.3, 0.1, -0.5), "cuerpo": Vector3(0, 30, 0)}], [1.2, {"p:cuerpo": Vector3(-0.3, 0.1, -0.9), "cuerpo": Vector3(0, -30, 0)}], [2.0, {}]]]
		&"ciervo_vitral":
			# Baja la cabeza y barre con las astas, de un lado al otro.
			o["attack_a"] = [1.4, [[0.0, {}], [0.5, {"cuello": Vector3(50, 30, 0), "cabeza": Vector3(20, 0, 20)}], [0.8, {"cuello": Vector3(50, -40, 0), "cabeza": Vector3(20, 0, -20), "p:cuerpo": Vector3(0, 0, -0.2)}], [1.4, {}]]]
			# Se para de manos, brama y los vidrios de las astas se encienden antes de caer.
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.4, 0.3), "pata_i0": Vector3(70, 0, 0), "pata_d0": Vector3(60, 0, 0), "pata_i1": Vector3(30, 0, 0), "pata_d1": Vector3(30, 0, 0), "cuello": Vector3(-30, 0, 0)}],
				[1.4, {"cuerpo": Vector3(-44, 0, 0), "p:cuerpo": Vector3(0, 0.45, 0.3), "pata_i0": Vector3(80, 0, 0), "pata_d0": Vector3(50, 0, 0), "e:vidrio_alto": Vector3(2, 2, 2), "e:vidrio_i1": Vector3(1.8, 1.8, 1.8), "e:vidrio_d1": Vector3(1.8, 1.8, 1.8)}],
				[1.7, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.2), "cuello": Vector3(30, 0, 0)}], [2.6, {}]]]
		&"halo_errante":
			# Late: el anillo se agranda tres veces, cada vez más.
			o["attack_a"] = [1.2, [[0.0, {}], [0.3, {"e:halo": Vector3(1.3, 1.3, 1.3)}], [0.45, {"e:halo": Vector3(0.9, 0.9, 0.9)}], [0.65, {"e:halo": Vector3(1.6, 1.6, 1.6), "e:nucleo": Vector3(1.3, 1.3, 1.3)}], [0.8, {"e:halo": Vector3(0.9, 0.9, 0.9)}], [1.0, {"e:halo": Vector3(2.0, 2.0, 2.0)}], [1.2, {}]]]
			# Se da vuelta de canto y suelta los anillos de a uno, como monedas.
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"halo": Vector3(80, 0, 0), "p:cuerpo": Vector3(0, 0.5, 0)}], [1.0, {"halo": Vector3(80, 0, 120), "p:cuerpo": Vector3(0, 0.5, 0), "e:pupila": Vector3(2, 2, 2)}],
				[1.4, {"halo": Vector3(80, 0, 240), "p:cuerpo": Vector3(0, 0.5, 0)}], [1.8, {"halo": Vector3(80, 0, 360), "p:cuerpo": Vector3(0, 0.3, 0)}], [2.4, {}]]]
		&"ojo_buey":
			hit = "torso"
			# Empuja la ventana para adelante con los dos brazos, como quien abre de un golpe.
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"marco": Vector3(30, 0, 0), "brazo_i": Vector3(60, 0, 0), "brazo_d": Vector3(60, 0, 0), "torso": Vector3(-10, 0, 0)}], [0.8, {"marco": Vector3(-20, 0, 0), "brazo_i": Vector3(100, 0, 0), "brazo_d": Vector3(100, 0, 0), "torso": Vector3(20, 0, 0), "p:cadera": Vector3(0, 0, -0.3)}], [1.4, {}]]]
			# La pupila crece hasta llenar el vidrio y la ventana gira despacio repartiendo los rayos.
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"e:pupila": Vector3(2.6, 2.6, 1)}], [1.4, {"e:pupila": Vector3(3, 3, 1), "marco": Vector3(0, 0, 0), "cristal": Vector3(0, 90, 0)}], [2.1, {"e:pupila": Vector3(3, 3, 1), "cristal": Vector3(0, 180, 0)}], [2.8, {}]]]
		&"aurora_caida":
			# Las cintas de adelante latiguean juntas.
			o["attack_a"] = [1.2, [[0.0, {}], [0.45, {"cinta_0_0": Vector3(-60, 0, 0), "cinta_1_0": Vector3(-50, 0, 0), "cinta_5_0": Vector3(-50, 0, 0), "cinta_0_1": Vector3(-30, 0, 0)}],
				[0.65, {"cinta_0_0": Vector3(70, 0, 0), "cinta_1_0": Vector3(60, 0, 0), "cinta_5_0": Vector3(60, 0, 0), "cinta_0_1": Vector3(50, 0, 0), "cuerpo": Vector3(16, 0, 0)}], [1.2, {}]]]
			# Sube todas las cintas como una cortina y la deja caer de una vez.
			var arriba := {"p:cuerpo": Vector3(0, 0.6, 0), "e:corona_luz": Vector3(1.6, 1.6, 1.6)}
			var abajo := {"p:cuerpo": Vector3(0, -0.2, 0)}
			for k in 6:
				arriba["cinta_%d_0" % k] = Vector3(0, 0, 0) + Vector3(-110.0 * cos(TAU * k / 6.0), 0, 110.0 * sin(TAU * k / 6.0))
				abajo["cinta_%d_1" % k] = Vector3(20, 0, 0)
			o["attack_b"] = [2.6, [[0.0, {}], [1.0, arriba], [1.6, arriba], [1.85, abajo], [2.6, {}]]]
		&"gota_lente":
			# Se aplasta, salta y cae como una gota gorda.
			o["attack_a"] = [1.1, [[0.0, {}], [0.35, {"e:cuerpo": Vector3(1.3, 0.6, 1.3)}], [0.6, {"e:cuerpo": Vector3(0.8, 1.3, 0.8), "p:cuerpo": Vector3(0, 0.7, -0.6)}], [0.8, {"e:cuerpo": Vector3(1.6, 0.4, 1.6), "p:cuerpo": Vector3(0, -0.12, -1.0)}], [1.1, {}]]]
			# Tiembla y se le escapan las gotitas para todos lados.
			var sueltas := {"e:cuerpo": Vector3(1.1, 0.9, 1.1)}
			for k in 6:
				sueltas["p:gotita_%d" % k] = Vector3(cos(TAU * k / 6.0) * 0.5, 0.6, sin(TAU * k / 6.0) * 0.5)
			o["attack_b"] = [2.2, [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 0, 10)}], [0.6, {"cuerpo": Vector3(0, 0, -10)}], [0.8, {"cuerpo": Vector3(0, 0, 10)}], [1.0, {"cuerpo": Vector3(0, 0, -10), "e:cuerpo": Vector3(1.2, 0.8, 1.2)}], [1.3, sueltas], [2.2, {}]]]
		&"caracol_espiral":
			hit = "concha"
			# Golpea con la concha para adelante, como un mazo.
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"concha": Vector3(40, 0, 90), "p:concha": Vector3(0, 0.1, 0.1), "cuerno_i0": Vector3(30, 0, 0), "cuerno_d0": Vector3(30, 0, 0)}], [0.85, {"concha": Vector3(-30, 0, 90), "p:concha": Vector3(0, -0.05, -0.3)}], [1.5, {}]]]
			# Esconde los cuernos y hace girar la concha en el lugar, abriendo la espiral.
			o["attack_b"] = [2.8, [[0.0, {}], [0.5, {"e:cuerno_i0": Vector3(0.3, 0.3, 0.3), "e:cuerno_d0": Vector3(0.3, 0.3, 0.3), "e:cabeza": Vector3(0.6, 0.6, 0.6)}], [1.2, {"concha": Vector3(0, 180, 90), "e:cabeza": Vector3(0.6, 0.6, 0.6), "e:ombligo": Vector3(3, 3, 3)}],
				[1.9, {"concha": Vector3(0, 360, 90), "e:cabeza": Vector3(0.6, 0.6, 0.6)}], [2.8, {}]]]
		&"garza_escarcha":
			hit = "cuerpo"
			# Recoge el cuello en S y lo dispara de una, recto.
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"cuello_0": Vector3(-20, 0, 0), "cuello_1": Vector3(80, 0, 0), "cuello_2": Vector3(-60, 0, 0)}], [0.58, {"cuello_0": Vector3(50, 0, 0), "cuello_1": Vector3(-40, 0, 0), "cuello_2": Vector3(40, 0, 0), "cuerpo": Vector3(20, 0, 0)}], [1.1, {}]]]
			# Abre las alas, se queda en una pata y pica tres veces el agua.
			var ala := {"ala_i": Vector3(0, 0, 70), "ala_d": Vector3(0, 0, -70), "muslo_d": Vector3(50, 0, 0), "pierna_d": Vector3(-70, 0, 0)}
			var pica := ala.duplicate()
			pica.merge({"cuello_0": Vector3(70, 0, 0), "cuello_1": Vector3(-30, 0, 0), "cuerpo": Vector3(30, 0, 0)})
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, ala], [0.9, pica], [1.2, ala], [1.5, pica], [1.8, ala], [2.1, pica], [2.6, {}]]]
		&"velo_pulidor":
			hit = "capa"
			# Las dos manos de paño bajan juntas, como quien tapa una jaula.
			o["attack_a"] = [1.2, [[0.0, {}], [0.45, {"brazo_i": Vector3(150, 0, 20), "brazo_d": Vector3(150, 0, -20), "capa": Vector3(-10, 0, 0)}], [0.65, {"brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 0), "capa": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.3)}], [1.2, {}]]]
			# Se abre entero y lustra de un lado al otro, dos pasadas.
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"e:capa": Vector3(1.5, 1, 1.5), "brazo_i": Vector3(0, 0, -80), "brazo_d": Vector3(0, 0, 80)}], [1.1, {"e:capa": Vector3(1.5, 1, 1.5), "cuerpo": Vector3(0, 50, 0), "brazo_d": Vector3(80, 50, 0)}],
				[1.6, {"e:capa": Vector3(1.5, 1, 1.5), "cuerpo": Vector3(0, -50, 0), "brazo_d": Vector3(80, -50, 0)}], [2.0, {"cuerpo": Vector3(0, 40, 0), "brazo_d": Vector3(80, 50, 0)}], [2.6, {}]]]
		&"marco_vacio":
			# Se cae de cara sobre lo que tenga adelante, como un cuadro que se descuelga.
			o["attack_a"] = [1.4, [[0.0, {}], [0.5, {"cuerpo": Vector3(-20, 0, 0), "pata_i1": Vector3(-30, 0, 0), "pata_d1": Vector3(-30, 0, 0)}], [0.75, {"cuerpo": Vector3(60, 0, 0), "p:cuerpo": Vector3(0, -0.3, -0.3)}], [1.4, {}]]]
			# Sube, gira y la silueta de adentro se multiplica: tres copias salen por los costados.
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"p:cuerpo": Vector3(0, 0.4, 0), "e:silueta": Vector3(1.6, 1.6, 1)}], [1.3, {"p:cuerpo": Vector3(0, 0.4, 0), "cuerpo": Vector3(0, 120, 0), "e:silueta": Vector3(2, 2, 1)}],
				[1.9, {"p:cuerpo": Vector3(0, 0.4, 0), "cuerpo": Vector3(0, 240, 0)}], [2.6, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

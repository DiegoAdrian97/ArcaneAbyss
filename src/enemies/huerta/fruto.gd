extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas de la Huerta del Trueno (Archipiélago): herramientas, frutos y enseres que crecieron con tormenta.
## Cobre, loza, savia y lana de nube: lo que en otro lado se cosecha, acá se levantó del cantero y camina.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"cobre": ["bronce", "c0693a", 0.28, 1.8, 1.0, 0.95], "verdin": ["bronce", "5f9c86", 0.75, 2.2, 1.0, 0.35],
	"bronce": ["bronce", "94713e", 0.35, 1.8, 1.0, 0.9], "laton": ["bronce", "d9b14e", 0.2, 1.8, 1.0, 0.95],
	"hierro": ["hierro", "33383e", 0.5, 2.6, 1.0, 0.8], "acero": ["hierro", "aeb8c0", 0.22, 2.6, 1.0, 0.95],
	"oxido": ["hierro", "85482c", 0.85, 2.4, 1.0, 0.45], "zinc": ["hierro", "7f98a0", 0.4, 2.0, 1.0, 0.8],
	"esmalte": ["revoque", "2f5f8c", 0.2, 1.6, 1.0, 0.1], "mango": ["madera_viga", "8a5f38", 0.6, 2.2, 1.0, 0.0],
	"poste": ["madera_viga", "5d4432", 0.9, 1.6, 1.0, 0.0], "tabla": ["madera_tabla", "9b3a2a", 0.85, 1.6, 1.0, 0.0],
	"tabla_clara": ["madera_tabla", "c7ab7c", 0.85, 1.8, 1.0, 0.0], "teja": ["teja", "4c5a66", 0.8, 1.6, 1.0, 0.0],
	"paja": ["paja", "d8b45c", 0.95, 2.4, 1.0, 0.0], "trigo": ["paja", "e6c878", 0.9, 3.4, 1.0, 0.0],
	"arpillera": ["tela", "a98a5c", 0.95, 3.0, 1.0, 0.0], "cuero": ["cuero", "6d4328", 0.6, 2.4, 1.0, 0.0],
	"soga": ["paja", "bda070", 0.95, 5.0, 1.0, 0.0], "tela_cielo": ["tela", "5f9fd6", 0.9, 2.2, 1.0, 0.0],
	"tela_roja": ["tela", "b8392f", 0.9, 2.2, 1.0, 0.0], "tela_cruda": ["tela", "e4d8bd", 0.95, 2.4, 1.0, 0.0],
	"tela_mostaza": ["tela", "d79a2c", 0.92, 2.2, 1.0, 0.0], "tela_noche": ["tela", "232a4e", 0.92, 2.2, 1.0, 0.0],
	"tallo": ["piel_bicho", "5f8a3a", 0.55, 2.0, 1.0, 0.0], "hoja": ["plumas", "3f7a34", 0.6, 1.4, 1.0, 0.0],
	"hoja_clara": ["plumas", "86b84a", 0.6, 1.4, 1.0, 0.0], "hoja_seca": ["plumas", "a08a4a", 0.8, 1.4, 1.0, 0.0],
	"raiz": ["corteza", "7a5a3e", 0.95, 1.8, 1.0, 0.0], "raiz_clara": ["corteza_muerta", "c9b896", 0.8, 2.2, 1.0, 0.0],
	"vid": ["corteza", "54402c", 0.9, 2.4, 1.0, 0.0], "tierra": ["pasto_tierra", "5a4130", 1.0, 1.6, 1.0, 0.0],
	"rabano": ["cera", "c92c5a", 0.25, 1.4, 1.0, 0.0], "rabano_blanco": ["cera", "f1e4e2", 0.3, 1.4, 1.0, 0.0],
	"cascara": ["cera", "7fb52c", 0.4, 3.0, 1.0, 0.0], "pulpa": ["cristal", "cfe86a", 0.12, 1.8, 0.85, 0.0],
	"hollejo": ["cera", "eef0c8", 0.6, 2.0, 1.0, 0.0], "uva": ["cera", "5b2a78", 0.18, 1.6, 1.0, 0.0],
	"uva_clara": ["cera", "8c4aa0", 0.18, 1.6, 1.0, 0.0], "petalo": ["plumas", "e0527a", 0.6, 1.4, 1.0, 0.0],
	"petalo_oro": ["plumas", "f0b23a", 0.6, 1.4, 1.0, 0.0], "polen": ["cera", "f3c53c", 0.8, 3.0, 1.0, 0.0],
	"loza": ["marmol_aguja", "efe9dc", 0.15, 1.2, 1.0, 0.0], "loza_azul": ["marmol_aguja", "3f63a8", 0.15, 1.2, 1.0, 0.0],
	"te": ["cristal", "9c4a16", 0.05, 1.4, 0.88, 0.0], "agua": ["cristal", "6fb8d8", 0.05, 1.4, 0.6, 0.0],
	"hielo": ["hielo", "c4e6f2", 0.08, 1.8, 0.85, 0.0], "vidrio": ["cristal", "d6ece6", 0.04, 1.4, 0.32, 0.0],
	"nube": ["plumas", "dfe6ee", 1.0, 1.2, 1.0, 0.0], "nube_negra": ["plumas", "59647a", 1.0, 1.2, 1.0, 0.0],
	"vapor": ["plumas", "eef4f8", 1.0, 1.0, 0.45, 0.0], "ala": ["membrana", "bfe0dc", 0.25, 1.4, 0.55, 0.0],
	"pelusa": ["pelaje", "c98a3a", 0.95, 3.0, 1.0, 0.0], "pelo": ["pelaje", "8a5a34", 0.9, 2.6, 1.0, 0.0],
	"pelo_claro": ["pelaje", "e6d2ac", 0.9, 2.6, 1.0, 0.0], "colmillo": ["colmillo", "f0e6cc", 0.35, 2.0, 1.0, 0.0],
	"oruga": ["piel_bicho", "4f8f6a", 0.45, 1.8, 1.0, 0.0], "oruga_panza": ["piel_bicho", "d8d08a", 0.55, 1.8, 1.0, 0.0],
	"hueco": ["roca", "0a0b12", 1.0, 1.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe9a0", 4.0], "ojo_rayo": ["9fe4ff", 4.2], "ojo_rojo": ["ff5a3c", 3.6], "rayo": ["7fd8ff", 4.6],
	"rayo_oro": ["ffd84a", 4.4], "sol": ["ffb43a", 3.4], "brasa": ["ff7a2a", 3.2], "noche": ["8a8cff", 2.6], "corona": ["f4f0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"abeja_cobre", &"barrilete_nimbo", &"nube_semilla"]
const RASTREROS: Array[StringName] = [&"comadreja_vid", &"lima_rodante", &"oruga_siete", &"caldera_rocio", &"regadera_noche", &"racimo_ojo"]

static var _vivero: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _vivero.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_vivero[especie] = l
	return _vivero[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "huerta_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"abeja_cobre": _abeja(l)
		&"azadon_fugitivo": _azadon(l)
		&"barrilete_nimbo": _barrilete(l)
		&"caldera_rocio": _caldera(l)
		&"comadreja_vid": _comadreja(l)
		&"cucharon_cielo": _cucharon(l)
		&"espantacielo": _espanta(l)
		&"espiga_granizo": _espiga(l)
		&"granero_errante": _granero(l)
		&"lima_rodante": _lima(l)
		&"nube_semilla": _semilla(l)
		&"oruga_siete": _oruga(l)
		&"pararrayos_tuerto": _pararrayos(l)
		&"pistilo_electrico": _pistilo(l)
		&"poste_raices": _poste(l)
		&"rabanito_rayo": _rabano(l)
		&"racimo_ojo": _racimo(l)
		&"regadera_noche": _regadera(l)
		&"taza_tempestad": _taza(l)
		&"veleta_loca": _veleta(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)

## Un rayo quieto: tres trazos en zigzag que nacen en `at` y crecen hacia arriba de su articulación.
static func _chispazo(l: Array, n: String, p: String, at: Vector3, rot: Vector3, alto: float, mat := "rayo") -> void:
	var t := alto / 3.0
	_q(l, n, p, at, rot, "caja", [t * 0.22, t * 1.15, t * 0.22], mat, Vector3(t * 0.2, t * 0.5, 0), Vector3(0, 0, -24))
	_q(l, n + "_b", n, Vector3(t * 0.4, t, 0), NULO, "caja", [t * 0.18, t * 1.1, t * 0.18], mat, Vector3(-t * 0.25, t * 0.4, 0), Vector3(0, 0, 34))
	_q(l, n + "_c", n, Vector3(-t * 0.1, t * 1.8, 0), NULO, "cono", [t * 0.12, 0.004, t * 1.2, 6], mat, Vector3(t * 0.18, t * 0.5, 0), Vector3(0, 0, -20))


## Abeja de chapa: bobinas por antenas, el abdomen es una pila de anillos y el aguijón un electrodo. Lleva el polen en dos canastos.
static func _abeja(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 1.25, 0), Vector3(-8, 0, 0), "esfera", [0.24], "pelusa", NULO, NULO, Vector3(1, 0.95, 1.1))
	_q(l, "peto", "torso", Vector3(0, -0.03, -0.02), NULO, "toro", [0.17, 0.25], "cobre", NULO, Vector3(80, 0, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.02, -0.26), Vector3(10, 0, 0), "esfera", [0.17], "cobre", Vector3(0, 0, -0.08), NULO, Vector3(1.1, 1, 0.85))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.04, -0.12), Vector3(0, 0, -16), "esfera", [0.085], "ojo_rayo", NULO, NULO, Vector3(0.65, 1.35, 0.9))
	_q(l, "mandibula_*", "cabeza", Vector3(0.05, -0.12, -0.18), Vector3(-10, 0, 14), "cono", [0.012, 0.035, 0.15, 6], "hierro", Vector3(0, -0.05, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.07, 0.13, -0.12), Vector3(-34, 0, -22), "cono", [0.014, 0.01, 0.3, 6], "hierro", Vector3(0, 0.15, 0))
	_q(l, "bobina_*", "antena_*", Vector3(0, 0.18, 0), NULO, "cono", [0.035, 0.035, 0.12, 10], "cobre")
	_q(l, "borne_*", "antena_*", Vector3(0, 0.31, 0), NULO, "esfera", [0.032], "rayo")
	_q(l, "abdomen_0", "torso", Vector3(0, -0.02, 0.2), Vector3(-16, 0, 0), "esfera", [0.22], "verdin", Vector3(0, 0, 0.13), NULO, Vector3(1.05, 1, 0.85))
	_q(l, "abdomen_1", "abdomen_0", Vector3(0, 0, 0.24), Vector3(-16, 0, 0), "esfera", [0.2], "cobre", Vector3(0, 0, 0.1), NULO, Vector3(1.05, 1, 0.85))
	_q(l, "abdomen_2", "abdomen_1", Vector3(0, 0, 0.22), Vector3(-16, 0, 0), "cono", [0.17, 0.05, 0.26, 12], "verdin", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_q(l, "anillo_0", "abdomen_0", Vector3(0, 0, 0.23), NULO, "toro", [0.17, 0.225], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "anillo_1", "abdomen_1", Vector3(0, 0, 0.2), NULO, "toro", [0.14, 0.195], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "aguijon", "abdomen_2", Vector3(0, 0, 0.2), Vector3(-10, 0, 0), "cono", [0.045, 0.004, 0.34, 8], "acero", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "punta", "aguijon", Vector3(0, 0, 0.3), NULO, "esfera", [0.024], "rayo")
	_q(l, "ala_*", "torso", Vector3(0.1, 0.19, -0.04), Vector3(0, 14, 24), "esfera", [0.36], "ala", Vector3(0.36, 0, 0), NULO, Vector3(1, 0.03, 0.42))
	_q(l, "nervio_*", "ala_*", Vector3(0, 0, -0.04), NULO, "cono", [0.016, 0.006, 0.62, 6], "cobre", Vector3(0.33, 0, 0), Vector3(0, 0, -90))
	_q(l, "alita_*", "torso", Vector3(0.1, 0.17, 0.1), Vector3(0, -24, 16), "esfera", [0.24], "ala", Vector3(0.24, 0, 0), NULO, Vector3(1, 0.03, 0.46))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "torso", Vector3(0.13, -0.17, -0.12 + 0.12 * k), Vector3(18.0 - 24.0 * k, 0, 26), 0.26, 0.026, 0.016, "hierro")
		_q(l, "garfio_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-30, 0, -34), "cono", [0.006, 0.016, 0.16, 6], "cobre", Vector3(0, -0.07, 0))
	_q(l, "canasto_*", "pata_*2", Vector3(0.02, -0.2, 0), NULO, "esfera", [0.06], "polen", NULO, NULO, Vector3(0.8, 1.3, 1))
	_aro(l, "cabeza", Vector3(0, 0.28, -0.06), 0.13)


## Azadón que se escapó del surco: el cabo se rajó en dos y ahora son piernas. La hoja es la frente; la tierra, el pelo.
static func _azadon(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.88, 0), NULO, "cono", [0.075, 0.09, 0.2, 10], "mango")
	_tramo(l, "muslo_*", "cadera", Vector3(0.05, -0.04, 0), Vector3(8, 0, 9), 0.42, 0.055, 0.045, "mango")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.41, 0), Vector3(-16, 0, -5), 0.4, 0.046, 0.034, "mango")
	_q(l, "astilla_*", "pierna_*", Vector3(0, -0.38, 0), Vector3(8, 0, -4), "cono", [0.05, 0.03, 0.09, 6], "hierro", Vector3(0, -0.01, -0.02), NULO, Vector3(1, 1, 1.9))
	_q(l, "atadura", "cadera", Vector3(0, 0.05, 0), NULO, "toro", [0.07, 0.115], "soga")
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-10, 0, 0), "cono", [0.085, 0.062, 0.66, 12], "mango", Vector3(0, 0.32, 0))
	_q(l, "venda_0", "torso", Vector3(0, 0.2, 0), Vector3(8, 0, 6), "toro", [0.066, 0.1], "tela_roja")
	_q(l, "venda_1", "torso", Vector3(0, 0.26, 0), Vector3(-6, 0, -8), "toro", [0.064, 0.098], "tela_roja")
	_q(l, "panuelo", "torso", Vector3(0.02, 0.24, 0.08), Vector3(-20, 0, 10), "caja", [0.16, 0.34, 0.018], "tela_roja", Vector3(0, -0.16, 0))
	_q(l, "cuello", "torso", Vector3(0, 0.62, 0), Vector3(8, 0, 0), "cono", [0.09, 0.11, 0.16, 10], "hierro", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, 0), NULO, "caja", [0.16, 0.17, 0.2], "hierro", Vector3(0, 0.03, -0.02))
	_q(l, "hoja", "cabeza", Vector3(0, 0.05, -0.1), Vector3(24, 0, 0), "caja", [0.38, 0.04, 0.42], "oxido", Vector3(0, 0, -0.2))
	_q(l, "filo", "hoja", Vector3(0, 0, -0.41), NULO, "prisma", [0.4, 0.12, 0.035], "acero", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "remache_*", "hoja", Vector3(0.1, 0.025, -0.08), NULO, "esfera", [0.026], "laton")
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.0, -0.1), NULO, "esfera", [0.034], "ojo")
	_q(l, "terron", "cabeza", Vector3(0, 0.12, 0.03), NULO, "esfera", [0.12], "tierra", NULO, NULO, Vector3(1, 0.6, 1))
	_q(l, "brote", "terron", Vector3(0.02, 0.05, 0), Vector3(-10, 0, 8), "cono", [0.014, 0.008, 0.18, 6], "tallo", Vector3(0, 0.08, 0))
	_q(l, "hojita_*", "brote", Vector3(0, 0.15, 0), Vector3(0, 0, 34), "esfera", [0.06], "hoja_clara", Vector3(0.05, 0, 0), NULO, Vector3(1, 0.16, 0.5))
	_tramo(l, "brazo_*", "torso", Vector3(0.05, 0.52, 0), Vector3(10, 0, 40), 0.32, 0.034, 0.026, "raiz")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(40, 0, -22), 0.3, 0.028, 0.02, "raiz")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.3, 0), NULO, "esfera", [0.045], "tierra")
	for k in 3:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.025 + 0.025 * k, -0.02, 0), Vector3(16, 0, -14.0 + 14.0 * k), "cono", [0.004, 0.014, 0.11, 5], "raiz", Vector3(0, -0.05, 0))
	_chispazo(l, "eco", "torso", Vector3(0, 0.34, 0.08), Vector3(30, 0, 0), 0.26)
	_aro(l, "cabeza", Vector3(0, 0.36, 0), 0.14)


## Barrilete de papel remendado con una nube enganchada en la cruz. La cola de moños barre el piso; el hilo cuelga cortado.
static func _barrilete(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 2.05, 0), Vector3(-14, 0, 0), "cono", [0.022, 0.022, 1.5, 8], "mango", Vector3(0, -0.12, 0))
	_q(l, "travesano", "torso", Vector3(0, 0.18, 0), NULO, "cono", [0.02, 0.02, 1.26, 8], "mango", NULO, Vector3(0, 0, 90))
	_q(l, "vela", "torso", Vector3(0, 0.18, 0.015), NULO, "prisma", [1.26, 0.44, 0.016], "tela_cielo", Vector3(0, 0.22, 0))
	_q(l, "falda", "torso", Vector3(0, 0.18, 0.015), NULO, "prisma", [1.26, 1.03, 0.016], "tela_mostaza", Vector3(0, -0.515, 0), Vector3(0, 0, 180))
	_q(l, "franja_*", "falda", Vector3(0.16, -0.34, -0.012), Vector3(0, 0, -34), "caja", [0.05, 0.42, 0.012], "tela_cruda")
	_q(l, "remiendo", "torso", Vector3(-0.14, -0.2, -0.03), Vector3(0, 0, 12), "caja", [0.2, 0.18, 0.02], "tela_roja")
	_q(l, "nube_0", "torso", Vector3(0, 0.2, -0.1), NULO, "esfera", [0.24], "nube", NULO, NULO, Vector3(1.1, 0.85, 0.8))
	_q(l, "nube_1", "nube_0", Vector3(0.24, -0.03, 0.01), NULO, "esfera", [0.17], "nube_negra")
	_q(l, "nube_2", "nube_0", Vector3(-0.23, -0.05, 0.0), NULO, "esfera", [0.18], "nube")
	_q(l, "nube_3", "nube_0", Vector3(0.05, 0.17, 0.02), NULO, "esfera", [0.15], "nube")
	_q(l, "ojo_*", "nube_0", Vector3(0.085, 0.02, -0.18), Vector3(0, 0, -14), "esfera", [0.04], "ojo_rayo", NULO, NULO, Vector3(1, 1.4, 0.7))
	_q(l, "boca", "nube_0", Vector3(0, -0.09, -0.17), NULO, "caja", [0.13, 0.03, 0.03], "hueco")
	_chispazo(l, "chispa", "nube_1", Vector3(0.05, -0.1, 0), Vector3(180, 0, 0), 0.36)
	_q(l, "cola_0", "torso", Vector3(0, -0.86, 0), Vector3(-10, 0, 0), "cono", [0.01, 0.01, 0.3, 5], "soga", Vector3(0, -0.14, 0))
	for k in range(1, 5):
		_q(l, "cola_%d" % k, "cola_%d" % (k - 1), Vector3(0, -0.27, 0), Vector3(18, 0, 0), "cono", [0.01, 0.01, 0.3, 5], "soga", Vector3(0, -0.14, 0))
	for k in 4:
		_q(l, "mono_%d" % k, "cola_%d" % k, Vector3(0, -0.24, 0), Vector3(0, 30.0 * k, 0), "caja", [0.26 - 0.03 * k, 0.09, 0.02], "tela_roja" if k % 2 == 0 else "tela_cruda")
	_q(l, "hilo_0", "torso", Vector3(0, 0.0, -0.08), Vector3(34, 0, 0), "cono", [0.007, 0.007, 0.6, 5], "tela_cruda", Vector3(0, -0.3, 0))
	_q(l, "hilo_1", "hilo_0", Vector3(0, -0.58, 0), Vector3(-26, 0, 0), "cono", [0.007, 0.007, 0.5, 5], "tela_cruda", Vector3(0, -0.24, 0))
	_q(l, "llave", "hilo_1", Vector3(0, -0.5, 0), NULO, "toro", [0.035, 0.055], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "borla_*", "travesano", Vector3(0.62, 0, 0), NULO, "cono", [0.055, 0.012, 0.2, 7], "tela_roja", Vector3(0, -0.1, 0))
	_aro(l, "nube_0", Vector3(0, 0.42, 0), 0.16)


## Caldera de tren jubilada: barriga remachada, chimenea de sombrero, silbato por cresta y un manómetro de ojo. Destila niebla.
static func _caldera(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 0.92, 0), NULO, "cono", [0.42, 0.42, 1.0, 20], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "tapa", "torso", Vector3(0, 0, -0.5), NULO, "esfera", [0.4], "cobre", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "culata", "torso", Vector3(0, 0, 0.5), NULO, "esfera", [0.4], "cobre", NULO, NULO, Vector3(1, 1, 0.4))
	for k in 3:
		_q(l, "fleje_%d" % k, "torso", Vector3(0, 0, -0.36 + 0.36 * k), NULO, "toro", [0.4, 0.455], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "boca", "tapa", Vector3(0, -0.14, -0.13), NULO, "caja", [0.36, 0.16, 0.08], "hueco")
	_q(l, "puerta", "tapa", Vector3(0, -0.23, -0.17), Vector3(18, 0, 0), "caja", [0.38, 0.17, 0.035], "hierro", Vector3(0, 0.08, 0))
	for k in 3:
		_q(l, "reja_%d" % k, "puerta", Vector3(-0.11 + 0.11 * k, 0.09, -0.02), NULO, "caja", [0.03, 0.14, 0.03], "brasa")
	_q(l, "manometro", "tapa", Vector3(0, 0.15, -0.13), NULO, "cono", [0.13, 0.13, 0.08, 18], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo", "manometro", Vector3(0, 0, -0.045), NULO, "cono", [0.1, 0.1, 0.02, 16], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "aguja", "ojo", Vector3(0, 0, -0.018), Vector3(0, 0, 40), "caja", [0.018, 0.1, 0.012], "hueco", Vector3(0, 0.035, 0))
	_q(l, "chimenea", "torso", Vector3(0, 0.38, -0.24), Vector3(6, 0, 0), "cono", [0.13, 0.12, 0.38, 14], "hierro", Vector3(0, 0.17, 0))
	_q(l, "sombrero", "chimenea", Vector3(0, 0.37, 0), NULO, "cono", [0.13, 0.22, 0.14, 14], "cobre", Vector3(0, 0.03, 0))
	_q(l, "vapor_0", "sombrero", Vector3(0, 0.16, 0), NULO, "esfera", [0.18], "vapor", NULO, NULO, Vector3(1, 0.8, 1))
	_q(l, "vapor_1", "vapor_0", Vector3(0.06, 0.18, 0.06), NULO, "esfera", [0.14], "vapor")
	_q(l, "silbato", "torso", Vector3(0, 0.4, 0.14), NULO, "cono", [0.045, 0.045, 0.2, 10], "laton", Vector3(0, 0.08, 0))
	_q(l, "campanita", "silbato", Vector3(0, 0.2, 0), NULO, "cono", [0.085, 0.07, 0.17, 12], "laton", Vector3(0, 0.07, 0))
	_q(l, "palanca", "silbato", Vector3(0, 0.12, 0.05), Vector3(-30, 0, 0), "caja", [0.03, 0.03, 0.3], "hierro", Vector3(0, 0, 0.12))
	_q(l, "cano_*", "torso", Vector3(0.44, 0.06, 0), Vector3(0, 0, -6), "cono", [0.04, 0.04, 0.86, 10], "cobre", NULO, Vector3(90, 0, 0))
	_q(l, "canilla_*", "cano_*", Vector3(0, 0, -0.42), Vector3(0, 0, 6), "cono", [0.05, 0.03, 0.18, 8], "laton", Vector3(0, -0.06, 0))
	_q(l, "gota_*", "canilla_*", Vector3(0, -0.18, 0), NULO, "esfera", [0.035, 0.1], "agua")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "torso", Vector3(0.27, -0.28, -0.32 + 0.64 * k), Vector3(8.0 - 16.0 * k, 0, 12), 0.36, 0.1, 0.075, "hierro")
		_tramo(l, "zanca_*%d" % k, "pata_*%d" % k, Vector3(0, -0.35, 0), Vector3(-8.0 + 16.0 * k, 0, -12), 0.26, 0.075, 0.085, "oxido")
		_q(l, "zapata_*%d" % k, "zanca_*%d" % k, Vector3(0, -0.27, -0.03), NULO, "caja", [0.2, 0.07, 0.26], "hierro")
	_aro(l, "chimenea", Vector3(0, 0.62, 0), 0.24)


## Comadreja larguísima hecha de sarmiento: el lomo son cepas, la cola se enrosca y en el pescuezo le maduran uvas.
static func _comadreja(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 0.46, 0.1), NULO, "capsula", [0.16, 0.54], "pelo", NULO, Vector3(90, 0, 0))
	_q(l, "panza", "torso", Vector3(0, -0.06, 0), NULO, "capsula", [0.12, 0.5], "pelo_claro", NULO, Vector3(90, 0, 0))
	_q(l, "grupa", "torso", Vector3(0, 0, 0.22), NULO, "esfera", [0.18], "pelo", Vector3(0, 0, 0.06), NULO, Vector3(1, 0.95, 1.2))
	_q(l, "cuello_0", "torso", Vector3(0, 0.03, -0.22), Vector3(28, 0, 0), "capsula", [0.13, 0.4], "pelo", Vector3(0, 0, -0.12), Vector3(90, 0, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.0, -0.27), Vector3(22, 0, 0), "capsula", [0.11, 0.34], "pelo", Vector3(0, 0, -0.1), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello_1", Vector3(0, 0.0, -0.24), Vector3(-44, 0, 0), "esfera", [0.13], "pelo", Vector3(0, 0, -0.05), NULO, Vector3(1.05, 0.85, 1.2))
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.16), NULO, "cono", [0.085, 0.035, 0.18, 10], "pelo_claro", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.01, -0.16), NULO, "esfera", [0.026], "hueco")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.1), Vector3(-10, 0, 0), "caja", [0.09, 0.03, 0.18], "pelo_claro", Vector3(0, 0, -0.07))
	_q(l, "colmillo_*", "hocico", Vector3(0.028, -0.03, -0.11), NULO, "cono", [0.003, 0.012, 0.075, 6], "uva_clara", Vector3(0, -0.035, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.05, -0.12), NULO, "esfera", [0.026], "ojo_rayo")
	_q(l, "oreja_*", "cabeza", Vector3(0.08, 0.08, 0.01), Vector3(-10, 0, -30), "esfera", [0.055], "hoja", Vector3(0, 0.05, 0), NULO, Vector3(0.8, 1.3, 0.25))
	for k in 3:
		_q(l, "sarmiento_%d" % k, "torso", Vector3(0, 0.13, -0.2 + 0.2 * k), Vector3(0, 40.0 - 40.0 * k, 0), "toro", [0.13, 0.17], "vid", Vector3(0, -0.1, 0), Vector3(90, 0, 0))
		_q(l, "pampano_%d" % k, "sarmiento_%d" % k, Vector3(0.03, 0.05, 0), Vector3(-20, 60.0 * k, 0), "esfera", [0.11], "hoja" if k % 2 == 0 else "hoja_clara", Vector3(0, 0.02, 0.05), NULO, Vector3(0.8, 0.14, 1))
	for k in 4:
		_q(l, "uva_%d" % k, "cuello_0", Vector3(-0.07 + 0.046 * k, -0.13 - 0.03 * (k % 2), -0.12), NULO, "esfera", [0.042], "uva" if k % 2 == 0 else "uva_clara")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "torso", Vector3(0.1, -0.06, -0.2 + 0.48 * k), Vector3(10.0 - 22.0 * k, 0, 5), 0.22, 0.058, 0.04, "pelo")
		_tramo(l, "garra_*%d" % k, "pata_*%d" % k, Vector3(0, -0.21, 0), Vector3(-10.0 + 22.0 * k, 0, -5), 0.19, 0.04, 0.03, "vid")
		_q(l, "zarpa_*%d" % k, "garra_*%d" % k, Vector3(0, -0.17, -0.03), NULO, "esfera", [0.045], "vid", NULO, NULO, Vector3(1, 0.55, 1.5))
	_q(l, "cola_0", "grupa", Vector3(0, 0.04, 0.2), Vector3(-14, 0, 0), "cono", [0.06, 0.05, 0.28, 8], "vid", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	for k in range(1, 5):
		_q(l, "cola_%d" % k, "cola_%d" % (k - 1), Vector3(0, 0, 0.23), Vector3(-26 if k < 2 else -50, 0, 0), "cono", [0.05 - 0.008 * k, 0.042 - 0.008 * k, 0.26, 8], "vid", Vector3(0, 0, 0.11), Vector3(90, 0, 0))
	_q(l, "hoja_cola", "cola_4", Vector3(0, 0, 0.24), NULO, "esfera", [0.1], "hoja_clara", Vector3(0, 0, 0.06), NULO, Vector3(0.7, 0.12, 1.1))
	_aro(l, "cabeza", Vector3(0, 0.24, 0), 0.12)


## Cucharón de cobre con delantal: el cuenco le hace de cara y adentro se le corta la tormenta. Revuelve con un batidor.
static func _cucharon(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.78, 0), NULO, "cono", [0.17, 0.14, 0.2, 12], "tela_cruda")
	_tramo(l, "muslo_*", "cadera", Vector3(0.09, -0.06, 0), Vector3(5, 0, 5), 0.34, 0.065, 0.05, "cobre")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.33, 0), Vector3(-8, 0, -4), 0.34, 0.05, 0.04, "cobre")
	_q(l, "zueco_*", "pierna_*", Vector3(0, -0.33, -0.04), Vector3(3, 0, 0), "capsula", [0.06, 0.25], "mango", NULO, Vector3(90, 0, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-5, 0, 0), "cono", [0.13, 0.05, 0.78, 12], "cobre", Vector3(0, 0.36, 0))
	_q(l, "delantal", "torso", Vector3(0, 0.36, -0.1), Vector3(5, 0, 0), "caja", [0.3, 0.6, 0.025], "tela_cruda", Vector3(0, -0.3, 0))
	_q(l, "bolsillo", "delantal", Vector3(0, -0.34, -0.02), NULO, "caja", [0.18, 0.12, 0.02], "tela_mostaza")
	_q(l, "mancha", "delantal", Vector3(0.07, -0.16, -0.015), Vector3(90, 0, 0), "cono", [0.05, 0.05, 0.012, 9], "tela_noche")
	_q(l, "lazo", "torso", Vector3(0, 0.16, 0.12), NULO, "caja", [0.26, 0.09, 0.03], "tela_cruda")
	_q(l, "gancho", "torso", Vector3(0, 0.74, 0.02), Vector3(-6, 0, 0), "toro", [0.06, 0.1], "cobre", Vector3(0, 0.06, 0), Vector3(90, 0, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.82, -0.04), Vector3(6, 0, 0), "esfera", [0.27], "cobre", Vector3(0, 0.14, 0), NULO, Vector3(1, 0.72, 1))
	_q(l, "borde", "cabeza", Vector3(0, 0.23, 0), NULO, "toro", [0.23, 0.29], "laton")
	_q(l, "caldo", "cabeza", Vector3(0, 0.25, 0), NULO, "cono", [0.25, 0.25, 0.05, 18], "nube_negra")
	_q(l, "remolino_0", "caldo", Vector3(0.06, 0.04, 0.03), NULO, "esfera", [0.15], "nube", NULO, NULO, Vector3(1, 0.7, 1))
	_q(l, "remolino_1", "caldo", Vector3(-0.1, 0.03, -0.05), NULO, "esfera", [0.12], "nube_negra", NULO, NULO, Vector3(1, 0.8, 1))
	_chispazo(l, "hervor", "caldo", Vector3(-0.02, 0.1, 0.03), Vector3(0, 30, -8), 0.34)
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.13, -0.245), Vector3(0, 0, -10), "esfera", [0.04], "ojo", NULO, NULO, Vector3(1, 1.3, 0.6))
	_q(l, "bigote_*", "cabeza", Vector3(0.02, 0.05, -0.25), Vector3(0, 18, -14), "capsula", [0.022, 0.18], "nube", Vector3(0.08, 0, 0), Vector3(0, 0, 90))
	_tramo(l, "brazo_*", "torso", Vector3(0.05, 0.62, 0), Vector3(0, 0, 46), 0.32, 0.038, 0.032, "cobre")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(54, 0, -24), 0.3, 0.034, 0.028, "cobre")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.31, 0), NULO, "esfera", [0.055], "tela_cruda")
	_q(l, "batidor", "mano_d", Vector3(0, -0.01, 0), Vector3(-80, 0, 0), "cono", [0.02, 0.02, 0.36, 8], "mango", Vector3(0, 0.05, 0))
	for k in 3:
		_q(l, "alambre_%d" % k, "batidor", Vector3(0, 0.33, 0), Vector3(0, 60.0 * k, 0), "toro", [0.075, 0.09], "acero", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.5))
	_q(l, "repasador", "mano_i", Vector3(0, -0.03, 0), Vector3(-50, 0, 0), "caja", [0.14, 0.3, 0.02], "tela_roja", Vector3(0, -0.14, 0))
	_aro(l, "cabeza", Vector3(0, 0.6, 0), 0.18)


## Espantapájaros de una sola pata: el sombrero está lleno de retazos de cielo y en vez de cuervos espanta tormentas.
static func _espanta(l: Array) -> void:
	_q(l, "zanco", "raiz", Vector3(0, 0.82, 0), NULO, "cono", [0.04, 0.055, 0.84, 9], "poste", Vector3(0, -0.4, 0))
	_q(l, "pie", "zanco", Vector3(0, -0.78, 0), NULO, "esfera", [0.12], "tierra", NULO, NULO, Vector3(1.2, 0.4, 1.2))
	_q(l, "torso", "zanco", Vector3(0, 0.0, 0), Vector3(-3, 0, 0), "cono", [0.23, 0.29, 0.8, 14], "arpillera", Vector3(0, 0.38, 0), NULO, Vector3(1.1, 1, 0.8))
	_q(l, "faldon", "torso", Vector3(0, 0.04, 0), NULO, "cono", [0.34, 0.25, 0.4, 12], "tela_cielo", Vector3(0, -0.1, 0), NULO, Vector3(1.05, 1, 0.85))
	_q(l, "soga", "torso", Vector3(0, 0.13, 0), NULO, "toro", [0.23, 0.28], "soga", NULO, NULO, Vector3(1.08, 1, 0.84))
	for k in 3:
		_q(l, "boton_%d" % k, "torso", Vector3(0, 0.3 + 0.16 * k, -0.215 - 0.012 * k), Vector3(90, 0, 0), "cono", [0.035, 0.035, 0.025, 10], "laton")
	_q(l, "percha", "torso", Vector3(0, 0.72, 0), NULO, "cono", [0.035, 0.035, 1.5, 8], "poste", NULO, Vector3(0, 0, 90))
	_q(l, "brazo_*", "percha", Vector3(0.24, 0, 0), Vector3(0, 0, -8), "cono", [0.13, 0.17, 0.5, 10], "tela_cielo", Vector3(0.24, -0.02, 0), Vector3(0, 0, 90))
	_q(l, "puno_*", "brazo_*", Vector3(0.5, -0.02, 0), NULO, "cono", [0.03, 0.12, 0.24, 9], "paja", Vector3(0.06, 0, 0), Vector3(0, 0, 90))
	for k in 3:
		_q(l, "paja_*%d" % k, "puno_*", Vector3(0.12, 0, 0), Vector3(-30.0 + 30.0 * k, 0, -20), "cono", [0.014, 0.004, 0.3, 5], "paja", Vector3(0.12, 0, 0), Vector3(0, 0, -90))
	_q(l, "retazo_*", "brazo_*", Vector3(0.2, -0.1, 0), Vector3(0, 0, 4), "caja", [0.24, 0.42, 0.02], "tela_noche", Vector3(0, -0.2, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.84, 0), NULO, "esfera", [0.21], "arpillera", Vector3(0, 0.16, 0), NULO, Vector3(1, 1.1, 0.95))
	_q(l, "gorguera", "cabeza", Vector3(0, 0.0, 0), NULO, "cono", [0.24, 0.1, 0.14, 12], "paja")
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.19, -0.185), NULO, "cono", [0.045, 0.045, 0.03, 10], "ojo_rayo", NULO, Vector3(90, 0, 0))
	_q(l, "costura", "cabeza", Vector3(0, 0.07, -0.18), Vector3(8, 0, 0), "caja", [0.2, 0.02, 0.02], "hueco")
	for k in 3:
		_q(l, "punto_%d" % k, "costura", Vector3(-0.06 + 0.06 * k, 0, -0.008), NULO, "caja", [0.014, 0.06, 0.014], "hueco")
	_q(l, "sombrero", "cabeza", Vector3(0, 0.3, 0), Vector3(-6, 0, 5), "cono", [0.46, 0.4, 0.05, 18], "paja")
	_q(l, "copa", "sombrero", Vector3(0, 0.02, 0), NULO, "cono", [0.22, 0.15, 0.32, 14], "paja", Vector3(0, 0.15, 0))
	_q(l, "cinta", "copa", Vector3(0, 0.04, 0), NULO, "toro", [0.19, 0.235], "tela_cielo")
	_q(l, "cielo", "copa", Vector3(0, 0.31, 0), NULO, "esfera", [0.13], "tela_cielo", NULO, NULO, Vector3(1, 0.6, 1))
	_q(l, "jiron", "cielo", Vector3(0.05, 0.05, 0), Vector3(0, 0, -30), "caja", [0.12, 0.24, 0.02], "tela_cielo", Vector3(0, 0.1, 0))
	_aro(l, "copa", Vector3(0, 0.52, 0), 0.18)


## Espiga altísima que da piedras de hielo: camina sobre tres raíces y sacude la cabeza para que suene.
static func _espiga(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.49, 0), NULO, "esfera", [0.13], "raiz", NULO, NULO, Vector3(1, 0.8, 1))
	for k in 3:
		var a := TAU * k / 3.0
		_q(l, "pata_%d" % k, "cadera", Vector3(sin(a) * 0.07, -0.02, -cos(a) * 0.07), Vector3(0, -rad_to_deg(a), 0), "", [], "")
		_q(l, "anca_%d" % k, "pata_%d" % k, NULO, Vector3(62, 0, 0), "cono", [0.032, 0.05, 0.3, 7], "raiz", Vector3(0, -0.14, 0))
		_q(l, "raicilla_%d" % k, "anca_%d" % k, Vector3(0, -0.28, 0), Vector3(-52, 0, 0), "cono", [0.008, 0.034, 0.34, 7], "raiz", Vector3(0, -0.15, 0))
	_q(l, "tallo_0", "cadera", Vector3(0, 0.06, 0), Vector3(-4, 0, 0), "cono", [0.055, 0.045, 0.4, 9], "tallo", Vector3(0, 0.19, 0))
	_q(l, "torso", "tallo_0", Vector3(0, 0.37, 0), Vector3(8, 0, 0), "cono", [0.045, 0.036, 0.4, 9], "tallo", Vector3(0, 0.19, 0))
	_q(l, "nudo", "torso", Vector3(0, 0.0, 0), NULO, "toro", [0.035, 0.07], "hoja_seca")
	_q(l, "hoja_*", "tallo_0", Vector3(0.02, 0.2, 0), Vector3(0, 20, 40), "esfera", [0.26], "hoja_clara", Vector3(0.24, 0, 0), NULO, Vector3(1, 0.06, 0.26))
	_q(l, "brazo_*", "torso", Vector3(0.02, 0.24, 0), Vector3(0, -24, 24), "esfera", [0.28], "hoja_seca", Vector3(0.26, 0, 0), NULO, Vector3(1, 0.06, 0.22))
	_q(l, "carambano_*", "brazo_*", Vector3(0.48, 0, 0), Vector3(0, 0, -20), "cono", [0.004, 0.04, 0.26, 6], "hielo", Vector3(0, -0.11, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.38, 0), Vector3(-10, 0, 0), "cono", [0.1, 0.045, 0.72, 10], "trigo", Vector3(0, 0.34, 0))
	for k in 5:
		_q(l, "grano_*%d" % k, "cabeza", Vector3(0.085 - 0.009 * k, 0.09 + 0.125 * k, -0.02), Vector3(0, 0, -24), "esfera", [0.062, 0.17], "hielo", Vector3(0.01, 0.02, 0))
	for k in 3:
		_q(l, "frente_%d" % k, "cabeza", Vector3(0, 0.36 + 0.13 * k, -0.075 + 0.012 * k), Vector3(18, 0, 0), "esfera", [0.055, 0.16], "hielo")
	_q(l, "ojo_*", "cabeza", Vector3(0.042, 0.2, -0.1), NULO, "esfera", [0.032], "ojo_rayo")
	for k in 4:
		_q(l, "barba_%d" % k, "cabeza", Vector3(-0.045 + 0.03 * k, 0.66, 0.01), Vector3(6, 0, 18.0 - 12.0 * k), "cono", [0.008, 0.002, 0.42, 5], "trigo", Vector3(0, 0.2, 0))
	_aro(l, "cabeza", Vector3(0, 0.9, 0), 0.14)


## Granero que se cansó de esperar: camina en cuatro pilotes, mastica con los portones y guarda una lluvia distinta detrás de cada puerta.
static func _granero(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 1.32, 0), NULO, "caja", [1.2, 0.95, 1.3], "tabla")
	_q(l, "zocalo", "torso", Vector3(0, -0.46, 0), NULO, "caja", [1.28, 0.1, 1.38], "poste")
	_q(l, "techo", "torso", Vector3(0, 0.46, 0), NULO, "prisma", [1.5, 0.62, 1.5], "teja", Vector3(0, 0.3, 0))
	_q(l, "cumbrera", "techo", Vector3(0, 0.6, 0), NULO, "caja", [0.08, 0.08, 1.56], "poste")
	_q(l, "ventila", "techo", Vector3(0, 0.62, 0.24), NULO, "caja", [0.24, 0.24, 0.24], "tabla_clara", Vector3(0, 0.05, 0))
	_q(l, "gorro", "ventila", Vector3(0, 0.17, 0), NULO, "cono", [0.22, 0.01, 0.16, 4], "teja", Vector3(0, 0.07, 0), Vector3(0, 45, 0))
	_q(l, "boca", "torso", Vector3(0, -0.12, -0.645), NULO, "caja", [0.76, 0.66, 0.04], "hueco")
	_q(l, "porton_*", "torso", Vector3(0.4, -0.12, -0.67), Vector3(0, -34, 0), "caja", [0.4, 0.68, 0.05], "tabla_clara", Vector3(-0.2, 0, 0))
	_q(l, "cruz_*", "porton_*", Vector3(-0.2, 0, -0.035), Vector3(0, 0, 30), "caja", [0.06, 0.72, 0.025], "tabla")
	_q(l, "diente_*", "boca", Vector3(0.16, 0.27, -0.05), NULO, "cono", [0.005, 0.07, 0.18, 6], "colmillo", Vector3(0, -0.06, 0))
	_q(l, "lluvia_0", "boca", Vector3(0, -0.18, -0.03), NULO, "esfera", [0.24], "nube_negra", NULO, NULO, Vector3(1.2, 0.6, 0.4))
	_q(l, "ojo_*", "torso", Vector3(0.27, 0.56, -0.7), NULO, "caja", [0.2, 0.17, 0.1], "ojo")
	_q(l, "ceja_*", "ojo_*", Vector3(0, 0.12, -0.02), Vector3(0, 0, 14), "caja", [0.28, 0.06, 0.12], "poste")
	_q(l, "postigo_*", "torso", Vector3(0.62, 0.05, 0.02), Vector3(0, 0, 10), "caja", [0.04, 0.42, 0.5], "tabla_clara", Vector3(0, -0.2, 0))
	_q(l, "bolsa_*", "torso", Vector3(0.62, -0.28, -0.4), NULO, "esfera", [0.17], "arpillera", NULO, NULO, Vector3(0.7, 1.1, 0.9))
	_q(l, "heno", "torso", Vector3(0, -0.1, 0.68), NULO, "esfera", [0.34], "paja", NULO, NULO, Vector3(1.2, 1, 0.5))
	_q(l, "polea", "techo", Vector3(0, 0.45, -0.75), NULO, "caja", [0.08, 0.08, 0.36], "poste", Vector3(0, 0, -0.1))
	_q(l, "cadena", "polea", Vector3(0, -0.02, -0.24), NULO, "cono", [0.016, 0.016, 0.36, 6], "hierro", Vector3(0, -0.18, 0))
	_q(l, "gancho", "cadena", Vector3(0, -0.38, 0), NULO, "toro", [0.04, 0.07], "hierro", NULO, Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "torso", Vector3(0.44, -0.46, -0.46 + 0.92 * k), Vector3(5.0 - 10.0 * k, 0, 6), 0.46, 0.13, 0.11, "poste")
		_tramo(l, "pilote_*%d" % k, "pata_*%d" % k, Vector3(0, -0.45, 0), Vector3(-5.0 + 10.0 * k, 0, -6), 0.36, 0.11, 0.13, "poste")
		_q(l, "zueco_*%d" % k, "pilote_*%d" % k, Vector3(0, -0.35, -0.02), NULO, "caja", [0.3, 0.1, 0.34], "tierra")
	_aro(l, "techo", Vector3(0, 1.12, 0.24), 0.26)


## Lima que rueda sola: le falta un gajo y por ese tajo mira, muerde y larga luz. Los brotes de los costados son el eje.
static func _lima(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 0.56, 0))
	_q(l, "torso", "eje", NULO, NULO, "esfera", [0.5], "cascara", NULO, NULO, Vector3(1.08, 1, 1))
	_q(l, "corte", "torso", Vector3(0, 0.02, -0.33), NULO, "cono", [0.4, 0.4, 0.12, 20], "hollejo", NULO, Vector3(90, 0, 0))
	_q(l, "pulpa", "corte", Vector3(0, 0, -0.065), NULO, "cono", [0.35, 0.35, 0.03, 20], "pulpa", NULO, Vector3(90, 0, 0))
	for k in 6: # los tabiques del gajo, que se encienden de a uno
		_q(l, "tabique_%d" % k, "pulpa", Vector3(0, 0, -0.02), Vector3(0, 0, 60.0 * k), "caja", [0.02, 0.33, 0.02], "rayo_oro" if k % 2 == 0 else "hollejo", Vector3(0, 0.17, 0))
	_q(l, "ojo", "pulpa", Vector3(0, 0, -0.03), NULO, "esfera", [0.1], "ojo_rayo", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "pupila", "ojo", Vector3(0, 0, -0.045), NULO, "caja", [0.024, 0.12, 0.02], "hueco")
	_q(l, "surco_*", "torso", Vector3(0.2, 0, 0.0), Vector3(0, 0, -6), "toro", [0.45, 0.475], "hollejo", NULO, Vector3(0, 0, 90))
	_q(l, "pezon", "torso", Vector3(0, 0.02, 0.47), NULO, "cono", [0.14, 0.05, 0.14, 10], "cascara", Vector3(0, 0, 0.02), Vector3(90, 0, 0))
	_q(l, "maza_*", "eje", Vector3(0.52, 0, 0), NULO, "cono", [0.12, 0.09, 0.12, 10], "vid", Vector3(0.03, 0, 0), Vector3(0, 0, -90))
	_q(l, "gajito_*", "maza_*", Vector3(0.09, 0, 0), Vector3(0, 0, 10), "cono", [0.022, 0.014, 0.22, 6], "tallo", Vector3(0, 0.1, 0))
	_q(l, "hoja_*", "gajito_*", Vector3(0, 0.18, 0), Vector3(0, 0, -36), "esfera", [0.13], "hoja", Vector3(0, 0.1, 0), NULO, Vector3(0.6, 1.1, 0.12))
	_q(l, "hojita_*", "gajito_*", Vector3(0, 0.1, 0), Vector3(40, 0, 10), "esfera", [0.1], "hoja_clara", Vector3(0, 0.08, 0), NULO, Vector3(0.6, 1.1, 0.12))
	_q(l, "azahar_*", "maza_*", Vector3(0.1, 0, 0), NULO, "esfera", [0.06], "tela_cruda", NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "polen_*", "azahar_*", Vector3(0.035, 0, 0), NULO, "esfera", [0.025], "rayo_oro")
	_aro(l, "eje", Vector3(0, 0.66, 0), 0.2)


## Un frasco rajado que flota: la nube de adentro ya sacó raíces por el fondo y un brote por el corcho.
static func _semilla(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 1.02, 0), NULO, "cono", [0.21, 0.24, 0.46, 16], "vidrio")
	_q(l, "culo", "torso", Vector3(0, -0.24, 0), NULO, "cono", [0.17, 0.215, 0.06, 16], "loza_azul")
	_q(l, "cuello", "torso", Vector3(0, 0.23, 0), NULO, "cono", [0.24, 0.13, 0.12, 14], "vidrio", Vector3(0, 0.05, 0))
	_q(l, "corcho", "cuello", Vector3(0, 0.12, 0), NULO, "cono", [0.12, 0.145, 0.12, 12], "raiz_clara", Vector3(0, 0.03, 0))
	_q(l, "precinto", "cuello", Vector3(0, 0.08, 0), NULO, "toro", [0.125, 0.165], "laton")
	_q(l, "nube_0", "torso", Vector3(0, 0.0, 0), NULO, "esfera", [0.17], "nube", NULO, NULO, Vector3(1, 0.9, 1))
	_q(l, "nube_1", "nube_0", Vector3(0.08, -0.08, 0.03), NULO, "esfera", [0.11], "nube_negra")
	_q(l, "nube_2", "nube_0", Vector3(-0.08, 0.08, 0.02), NULO, "esfera", [0.1], "nube")
	_q(l, "ojo_*", "nube_0", Vector3(0.065, 0.02, -0.14), NULO, "esfera", [0.035], "ojo_rayo", NULO, NULO, Vector3(1, 1.3, 0.8))
	_q(l, "rajadura", "torso", Vector3(0.12, 0.05, -0.2), Vector3(0, -30, 0), "caja", [0.012, 0.24, 0.012], "rayo", NULO, Vector3(0, 0, 24))
	_q(l, "rajadura_b", "rajadura", Vector3(0.0, 0.0, 0), NULO, "caja", [0.012, 0.16, 0.012], "rayo", Vector3(0.05, 0.02, 0), Vector3(0, 0, -50))
	_q(l, "etiqueta", "torso", Vector3(-0.08, -0.1, -0.215), Vector3(0, 18, -6), "caja", [0.17, 0.11, 0.012], "tela_cruda")
	_q(l, "brote", "corcho", Vector3(0, 0.08, 0), Vector3(-8, 0, 6), "cono", [0.026, 0.016, 0.26, 7], "tallo", Vector3(0, 0.12, 0))
	_q(l, "cotiledon_*", "brote", Vector3(0, 0.23, 0), Vector3(0, 0, 26), "esfera", [0.15], "hoja_clara", Vector3(0.13, 0, 0), NULO, Vector3(1, 0.14, 0.6))
	_q(l, "cascarita", "brote", Vector3(0, 0.27, 0), Vector3(20, 0, 10), "esfera", [0.05], "raiz", NULO, NULO, Vector3(1, 1.5, 0.8))
	for k in 4: # las raíces que cuelgan y buscan tierra
		var a := TAU * (k + 0.5) / 4.0
		_q(l, "raicita_%d" % k, "culo", Vector3(sin(a) * 0.1, -0.02, -cos(a) * 0.1), Vector3(cos(a) * -16.0, 0, sin(a) * 16.0), "cono", [0.016, 0.03, 0.26, 7], "raiz_clara", Vector3(0, -0.12, 0))
		_q(l, "pelillo_%d" % k, "raicita_%d" % k, Vector3(0, -0.24, 0), Vector3(cos(a) * 26.0, 0, sin(a) * -26.0), "cono", [0.003, 0.016, 0.24, 6], "raiz_clara", Vector3(0, -0.11, 0))
	_q(l, "bruma", "torso", Vector3(0.1, 0.2, 0.2), NULO, "esfera", [0.12], "vapor")
	_aro(l, "brote", Vector3(0, 0.44, 0), 0.13)


## Oruga de siete anillos con un sol pintado en cada lomo. Los soles se prenden de atrás para adelante cuando se enoja.
static func _oruga(l: Array) -> void:
	_q(l, "anillo_3", "raiz", Vector3(0, 0.36, 0.1), NULO, "esfera", [0.31], "oruga", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "anillo_2", "anillo_3", Vector3(0, 0.03, -0.3), Vector3(10, 0, 0), "esfera", [0.31], "oruga", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "anillo_1", "anillo_2", Vector3(0, 0.12, -0.26), Vector3(18, 0, 0), "esfera", [0.29], "oruga", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "torso", "anillo_1", Vector3(0, 0.2, -0.18), Vector3(16, 0, 0), "esfera", [0.27], "oruga", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "anillo_4", "anillo_3", Vector3(0, 0.0, 0.32), Vector3(0, 0, 0), "esfera", [0.29], "oruga", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "anillo_5", "anillo_4", Vector3(0, -0.04, 0.3), Vector3(0, 0, 0), "esfera", [0.26], "oruga", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "anillo_6", "anillo_5", Vector3(0, -0.05, 0.27), Vector3(0, 0, 0), "esfera", [0.21], "oruga", NULO, NULO, Vector3(1.05, 1, 0.9))
	var lomos := ["torso", "anillo_1", "anillo_2", "anillo_3", "anillo_4", "anillo_5", "anillo_6"]
	var altos := [0.26, 0.28, 0.3, 0.3, 0.28, 0.25, 0.2]
	for k in 7:
		var alto: float = altos[k]
		_q(l, "sol_%d" % k, lomos[k], Vector3(0, alto, 0.02), NULO, "cono", [0.1, 0.085, 0.04, 14], "sol")
		_q(l, "rayos_%d" % k, "sol_%d" % k, Vector3(0, -0.005, 0), NULO, "toro", [0.1, 0.15], "petalo_oro")
	for k in 3:
		_q(l, "ventosa_*%d" % k, "anillo_%d" % (k + 3), Vector3(0.15, -0.2 + 0.02 * k, 0), Vector3(0, 0, 10), "cono", [0.085, 0.07, 0.17, 9], "oruga_panza", Vector3(0, -0.04 - 0.02 * k, 0))
	for k in 2:
		_q(l, "patita_*%d" % k, "torso" if k == 0 else "anillo_1", Vector3(0.16, -0.08, -0.16), Vector3(50, 0, 14), "cono", [0.01, 0.036, 0.2, 7], "oruga_panza", Vector3(0, -0.09, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.14, -0.22), Vector3(-34, 0, 0), "esfera", [0.22], "uva", Vector3(0, 0, -0.04), NULO, Vector3(1.05, 1, 0.9))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.06, -0.2), NULO, "esfera", [0.05], "ojo")
	_q(l, "mandibula_*", "cabeza", Vector3(0.07, -0.1, -0.2), Vector3(-70, 0, -18), "cono", [0.004, 0.036, 0.15, 7], "colmillo", Vector3(0, -0.06, 0))
	_q(l, "cuerno_*", "cabeza", Vector3(0.09, 0.17, -0.02), Vector3(-10, 0, -24), "cono", [0.026, 0.012, 0.24, 7], "oruga_panza", Vector3(0, 0.1, 0))
	_q(l, "brasita_*", "cuerno_*", Vector3(0, 0.23, 0), NULO, "esfera", [0.035], "sol")
	_q(l, "coleta", "anillo_6", Vector3(0, 0.1, 0.14), Vector3(50, 0, 0), "cono", [0.04, 0.004, 0.26, 7], "uva", Vector3(0, 0.1, 0))
	_aro(l, "cabeza", Vector3(0, 0.5, 0), 0.16)


## Pararrayos con un solo aislador sano por ojo: el otro quedó tapado con un parche. Anda en trípode y arrastra la bajada a tierra.
static func _pararrayos(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.92, 0), NULO, "cono", [0.13, 0.1, 0.16, 12], "hierro")
	for k in 3:
		var a := TAU * k / 3.0 + PI
		_q(l, "pata_%d" % k, "cadera", Vector3(sin(a) * 0.09, -0.04, -cos(a) * 0.09), Vector3(0, -rad_to_deg(a), 0), "esfera", [0.055], "bronce")
		_q(l, "barra_%d" % k, "pata_%d" % k, NULO, Vector3(30, 0, 0), "cono", [0.034, 0.045, 0.48, 9], "cobre", Vector3(0, -0.24, 0))
		_q(l, "espolon_%d" % k, "barra_%d" % k, Vector3(0, -0.46, 0), Vector3(-34, 0, 0), "cono", [0.012, 0.038, 0.46, 8], "acero", Vector3(0, -0.21, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-4, 0, 0), "cono", [0.07, 0.055, 0.84, 12], "cobre", Vector3(0, 0.4, 0))
	for k in 3:
		_q(l, "aislador_%d" % k, "torso", Vector3(0, 0.12 + 0.17 * k, 0), NULO, "cono", [0.17 - 0.02 * k, 0.09, 0.1, 14], "loza")
	_q(l, "grapa_*", "torso", Vector3(0.05, 0.62, 0), NULO, "caja", [0.12, 0.06, 0.09], "hierro", Vector3(0.03, 0, 0))
	_tramo(l, "brazo_*", "grapa_*", Vector3(0.08, 0, 0), Vector3(8, 0, 50), 0.36, 0.03, 0.024, "cobre")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.35, 0), Vector3(50, 0, -30), 0.34, 0.026, 0.018, "cobre")
	_q(l, "pica_*", "antebrazo_*", Vector3(0, -0.33, 0), NULO, "cono", [0.002, 0.03, 0.24, 7], "acero", Vector3(0, -0.1, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.84, 0), Vector3(4, 0, 0), "esfera", [0.17], "loza", Vector3(0, 0.12, 0), NULO, Vector3(1, 1.05, 1))
	_q(l, "casquete", "cabeza", Vector3(0, 0.23, 0), NULO, "cono", [0.17, 0.05, 0.1, 14], "cobre")
	_q(l, "ojo", "cabeza", Vector3(0.065, 0.14, -0.14), NULO, "esfera", [0.06], "ojo_rayo", NULO, NULO, Vector3(1, 1.15, 0.7))
	_q(l, "parche", "cabeza", Vector3(-0.07, 0.14, -0.145), Vector3(0, 24, 0), "cono", [0.06, 0.06, 0.03, 12], "cuero", NULO, Vector3(90, 0, 0))
	_q(l, "correa", "cabeza", Vector3(0, 0.15, 0), Vector3(0, 0, 14), "toro", [0.155, 0.18], "cuero")
	_q(l, "aguja", "casquete", Vector3(0, 0.04, 0), NULO, "cono", [0.032, 0.004, 0.66, 9], "acero", Vector3(0, 0.32, 0))
	_q(l, "bola", "aguja", Vector3(0, 0.2, 0), NULO, "esfera", [0.06], "vidrio")
	_q(l, "chispa_bola", "bola", NULO, NULO, "esfera", [0.034], "rayo")
	for k in 3:
		_q(l, "pua_%d" % k, "aguja", Vector3(0, 0.34, 0), Vector3(0, 120.0 * k, -46), "cono", [0.013, 0.003, 0.24, 6], "acero", Vector3(0, 0.11, 0))
	_q(l, "bajada_0", "cadera", Vector3(0, 0.02, 0.1), Vector3(-34, 0, 0), "cono", [0.018, 0.018, 0.42, 6], "verdin", Vector3(0, -0.2, 0))
	_q(l, "bajada_1", "bajada_0", Vector3(0, -0.4, 0), Vector3(-14, 0, 0), "cono", [0.018, 0.018, 0.4, 6], "verdin", Vector3(0, -0.19, 0))
	_q(l, "grampa", "bajada_1", Vector3(0, -0.4, 0), NULO, "caja", [0.09, 0.09, 0.05], "bronce")
	_aro(l, "casquete", Vector3(0, 0.84, 0), 0.13)


## Flor carnívora con pistilos de bronce: cinco pétalos que abren y cierran como un puño y cuatro hojas gordas por patas.
static func _pistilo(l: Array) -> void:
	_q(l, "bulbo", "raiz", Vector3(0, 0.31, 0), NULO, "esfera", [0.24], "tallo", NULO, NULO, Vector3(1, 0.9, 1))
	for k in 2:
		_q(l, "pata_*%d" % k, "bulbo", Vector3(0.14, -0.04, -0.12 + 0.24 * k), Vector3(0, 38.0 - 76.0 * k, 22), "esfera", [0.2], "hoja", Vector3(0.17, 0, 0), NULO, Vector3(1.1, 0.16, 0.6))
		_q(l, "punta_*%d" % k, "pata_*%d" % k, Vector3(0.35, 0, 0), Vector3(0, 0, -96), "esfera", [0.2], "hoja_clara", Vector3(0.17, 0, 0), NULO, Vector3(1.1, 0.14, 0.45))
	_q(l, "tallo_0", "bulbo", Vector3(0, 0.18, 0.02), Vector3(14, 0, 0), "cono", [0.1, 0.075, 0.34, 10], "tallo", Vector3(0, 0.15, 0))
	_q(l, "torso", "tallo_0", Vector3(0, 0.31, 0), Vector3(-26, 0, 0), "cono", [0.078, 0.07, 0.34, 10], "tallo", Vector3(0, 0.15, 0))
	_q(l, "espina_*", "torso", Vector3(0.06, 0.12, 0), Vector3(0, 0, -60), "cono", [0.022, 0.002, 0.13, 6], "colmillo", Vector3(0, 0.05, 0))
	_q(l, "zarcillo_*", "torso", Vector3(0.05, 0.22, 0), Vector3(20, 0, 64), "cono", [0.018, 0.026, 0.3, 7], "tallo", Vector3(0, -0.14, 0))
	_q(l, "rulo_*", "zarcillo_*", Vector3(0, -0.28, 0), Vector3(60, 0, -20), "cono", [0.006, 0.018, 0.28, 7], "hoja_clara", Vector3(0, -0.13, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.32, 0), Vector3(-36, 0, 0), "cono", [0.08, 0.2, 0.18, 14], "hoja", Vector3(0, 0.05, 0))
	_q(l, "corazon", "cabeza", Vector3(0, 0.14, 0), NULO, "esfera", [0.17], "polen", NULO, NULO, Vector3(1, 0.5, 1))
	for k in 5:
		_q(l, "petalo_%d" % k, "cabeza", Vector3(sin(TAU * k / 5.0) * 0.15, 0.11, -cos(TAU * k / 5.0) * 0.15), Vector3(0, -72.0 * k, 0), "", [], "")
		_q(l, "lamina_%d" % k, "petalo_%d" % k, NULO, Vector3(-48, 0, 0), "esfera", [0.22], "petalo", Vector3(0, 0.19, 0), NULO, Vector3(0.75, 1.1, 0.14))
		_q(l, "vena_%d" % k, "lamina_%d" % k, Vector3(0, 0.04, 0.03), NULO, "caja", [0.02, 0.26, 0.012], "petalo_oro", Vector3(0, 0.13, 0))
	for k in 3:
		var a := TAU * k / 3.0
		_q(l, "estambre_%d" % k, "corazon", Vector3(sin(a) * 0.07, 0.05, -cos(a) * 0.07), Vector3(-cos(a) * 14.0, 0, -sin(a) * 14.0), "cono", [0.014, 0.01, 0.28, 7], "bronce", Vector3(0, 0.13, 0))
		_q(l, "antera_%d" % k, "estambre_%d" % k, Vector3(0, 0.28, 0), NULO, "esfera", [0.036, 0.1], "rayo_oro")
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.06, -0.15), NULO, "esfera", [0.034], "ojo_rojo")
	_aro(l, "cabeza", Vector3(0, 0.62, 0), 0.16)


## Poste de telégrafo que volvió a echar raíces. Camina con ellas, y en la cruceta le quedaron los aisladores y un nido vacío.
static func _poste(l: Array) -> void:
	_q(l, "cepa", "raiz", Vector3(0, 0.56, 0), NULO, "cono", [0.3, 0.2, 0.34, 10], "raiz")
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		_q(l, "pata_%d" % k, "cepa", Vector3(sin(a) * 0.2, -0.04, -cos(a) * 0.2), Vector3(0, -rad_to_deg(a), 0), "", [], "")
		_q(l, "raigon_%d" % k, "pata_%d" % k, NULO, Vector3(66, 0, 0), "cono", [0.055, 0.09, 0.38, 8], "raiz", Vector3(0, -0.17, 0))
		_q(l, "raicilla_%d" % k, "raigon_%d" % k, Vector3(0, -0.35, 0), Vector3(-54, 0, 0), "cono", [0.01, 0.055, 0.42, 7], "raiz_clara", Vector3(0, -0.19, 0))
	_q(l, "tronco", "cepa", Vector3(0, 0.14, 0), NULO, "cono", [0.17, 0.15, 0.9, 12], "poste", Vector3(0, 0.44, 0))
	_q(l, "torso", "tronco", Vector3(0, 0.86, 0), NULO, "cono", [0.15, 0.12, 1.0, 12], "poste", Vector3(0, 0.48, 0))
	_q(l, "chapa", "tronco", Vector3(0, 0.6, -0.155), NULO, "caja", [0.18, 0.13, 0.02], "esmalte")
	_q(l, "zuncho_0", "tronco", Vector3(0, 0.2, 0), NULO, "toro", [0.15, 0.195], "hierro")
	_q(l, "zuncho_1", "torso", Vector3(0, 0.06, 0), NULO, "toro", [0.13, 0.175], "hierro")
	_q(l, "hueco_*", "torso", Vector3(0.07, 0.3, -0.115), NULO, "esfera", [0.05], "hueco", NULO, NULO, Vector3(1, 1.6, 0.5))
	_q(l, "ojo_*", "hueco_*", Vector3(0, 0, -0.015), NULO, "esfera", [0.028], "ojo_rayo")
	_q(l, "boca", "torso", Vector3(0, 0.12, -0.12), NULO, "caja", [0.15, 0.05, 0.05], "hueco")
	_q(l, "rama", "torso", Vector3(0.09, 0.44, 0.02), Vector3(10, 0, -52), "cono", [0.035, 0.018, 0.34, 7], "raiz", Vector3(0, 0.15, 0))
	_q(l, "follaje", "rama", Vector3(0, 0.34, 0), NULO, "esfera", [0.13], "hoja_clara", NULO, NULO, Vector3(1.1, 0.7, 1))
	_q(l, "cruceta", "torso", Vector3(0, 0.78, -0.02), Vector3(0, 0, 3), "caja", [1.5, 0.11, 0.12], "poste")
	_q(l, "brazo_*", "cruceta", Vector3(0.46, 0, 0), NULO, "caja", [0.05, 0.05, 0.16], "hierro")
	for k in 2:
		_q(l, "aislador_*%d" % k, "cruceta", Vector3(0.4 + 0.27 * k, 0.12, 0), NULO, "cono", [0.075, 0.045, 0.15, 12], "loza_azul")
	_q(l, "borne_*", "aislador_*1", Vector3(0, 0.1, 0), NULO, "esfera", [0.04], "rayo")
	_q(l, "cable_*", "brazo_*", Vector3(0.2, -0.05, 0), Vector3(0, 0, 8), "cono", [0.012, 0.012, 0.62, 6], "verdin", Vector3(0, -0.3, 0))
	_q(l, "cabo_*", "cable_*", Vector3(0, -0.6, 0), Vector3(20, 0, -20), "cono", [0.004, 0.018, 0.3, 6], "cobre", Vector3(0, -0.13, 0))
	_q(l, "nido", "torso", Vector3(0, 0.99, 0), NULO, "toro", [0.1, 0.2], "paja")
	_aro(l, "nido", Vector3(0, 0.3, 0), 0.16)


## Rábano petiso y colérico: dos raíces por piernas, cachetes de pulpa y un penacho de hojas que se eriza cuando junta carga.
static func _rabano(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.36, 0), NULO, "cono", [0.1, 0.19, 0.16, 14], "rabano_blanco")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.02, 0), Vector3(10, 0, 10), 0.17, 0.05, 0.036, "rabano_blanco")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.16, 0), Vector3(-18, 0, -8), 0.18, 0.038, 0.022, "raiz_clara")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.17, -0.04), NULO, "esfera", [0.055], "raiz_clara", NULO, NULO, Vector3(0.9, 0.5, 1.6))
	_q(l, "torso", "cadera", Vector3(0, 0.04, 0), NULO, "esfera", [0.29], "rabano", Vector3(0, 0.22, 0), NULO, Vector3(1, 0.98, 0.95))
	_q(l, "cachete_*", "torso", Vector3(0.15, 0.14, -0.2), NULO, "esfera", [0.075], "rabano_blanco", NULO, NULO, Vector3(1, 0.8, 0.6))
	_q(l, "ojo_*", "torso", Vector3(0.1, 0.28, -0.25), Vector3(0, 0, 12), "esfera", [0.05], "ojo", NULO, NULO, Vector3(1, 1.25, 0.6))
	_q(l, "ceja_*", "torso", Vector3(0.1, 0.36, -0.235), Vector3(16, 0, 22), "capsula", [0.018, 0.13], "hoja", NULO, Vector3(0, 0, 90))
	_q(l, "boca", "torso", Vector3(0, 0.12, -0.262), NULO, "esfera", [0.06], "hueco", NULO, NULO, Vector3(1.3, 0.7, 0.4))
	_q(l, "diente", "boca", Vector3(0.02, 0.03, -0.02), NULO, "caja", [0.04, 0.035, 0.02], "colmillo")
	_q(l, "brazo_*", "torso", Vector3(0.25, 0.2, 0), Vector3(20, 0, 46), "cono", [0.022, 0.04, 0.24, 8], "rabano", Vector3(0, -0.1, 0))
	_q(l, "puno_*", "brazo_*", Vector3(0, -0.24, 0), NULO, "esfera", [0.055], "rabano_blanco")
	_q(l, "pelo_raiz_*", "cadera", Vector3(0.1, -0.02, 0.12), Vector3(-30, 0, 20), "cono", [0.002, 0.012, 0.18, 5], "raiz_clara", Vector3(0, -0.08, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.48, 0), NULO, "cono", [0.1, 0.07, 0.08, 12], "tallo")
	for k in 5: # el penacho: una hoja al medio y cuatro en corona
		var a := TAU * k / 4.0
		var cae := 0.0 if k == 4 else 26.0
		_q(l, "penca_%d" % k, "cabeza", Vector3(0, 0.02, 0), Vector3(-cos(a) * cae, 0, -sin(a) * cae), "cono", [0.026, 0.014, 0.28, 7], "rabano", Vector3(0, 0.13, 0))
		_q(l, "hoja_%d" % k, "penca_%d" % k, Vector3(0, 0.24, 0), Vector3(-cos(a) * cae * 0.6, 0, -sin(a) * cae * 0.6), "esfera", [0.13], "hoja" if k % 2 == 0 else "hoja_clara", Vector3(0, 0.12, 0), Vector3(0, rad_to_deg(a), 0), Vector3(0.75, 1.15, 0.16))
	_chispazo(l, "trueno", "cabeza", Vector3(0.05, 0.1, -0.07), Vector3(-10, 0, -16), 0.32, "rayo_oro")
	_aro(l, "cabeza", Vector3(0, 0.62, 0), 0.14)


## Racimo colgado de sus propios zarcillos: anda como una araña y en cada grano maduro hay un ojo mirando para el mismo lado.
static func _racimo(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 1.02, 0), NULO, "cono", [0.08, 0.06, 0.2, 9], "vid")
	_q(l, "cabo", "torso", Vector3(0, 0.08, 0.01), Vector3(16, 0, 10), "cono", [0.05, 0.03, 0.22, 8], "vid", Vector3(0, 0.1, 0))
	for k in 2:
		_q(l, "pata_*%d" % k, "torso", Vector3(0.05, 0.03, -0.04 + 0.08 * k), Vector3(0, 40.0 - 80.0 * k, 0), "esfera", [0.05], "vid")
		_q(l, "zarcillo_*%d" % k, "pata_*%d" % k, NULO, Vector3(0, 0, 112), "cono", [0.024, 0.036, 0.5, 8], "vid", Vector3(0, -0.24, 0))
		_q(l, "codo_*%d" % k, "zarcillo_*%d" % k, Vector3(0, -0.48, 0), Vector3(0, 0, -84), "cono", [0.018, 0.026, 0.72, 8], "tallo", Vector3(0, -0.35, 0))
		_q(l, "gancho_*%d" % k, "codo_*%d" % k, Vector3(0, -0.7, 0), Vector3(0, 0, -30), "cono", [0.003, 0.02, 0.6, 7], "tallo", Vector3(0, -0.29, 0))
	_q(l, "hoja_*", "torso", Vector3(0.03, 0.08, 0.04), Vector3(-14, 30, 16), "esfera", [0.24], "hoja", Vector3(0.2, 0, 0.03), NULO, Vector3(1, 0.1, 0.85))
	_q(l, "racimo", "torso", Vector3(0, -0.08, 0), NULO, "esfera", [0.24], "uva", Vector3(0, -0.12, 0), NULO, Vector3(1.05, 0.9, 0.95))
	_q(l, "racimo_b", "racimo", Vector3(0, -0.26, 0), NULO, "cono", [0.05, 0.2, 0.36, 10], "uva", Vector3(0, -0.12, 0))
	var granos := [[-0.17, -0.06, -0.15], [0.02, -0.03, -0.2], [0.19, -0.09, -0.13], [-0.09, -0.21, -0.2], [0.11, -0.22, -0.19], [0.0, -0.36, -0.17], [-0.12, -0.4, -0.08], [0.1, -0.42, -0.08]]
	for k in 8:
		var g: Array = granos[k]
		_q(l, "grano_%d" % k, "racimo", Vector3(g[0], g[1], g[2]), NULO, "esfera", [0.1 - 0.004 * k], "uva_clara" if k % 3 == 0 else "uva")
		if k < 6: # todos los maduros miran para adelante
			_q(l, "ojo_%d" % k, "grano_%d" % k, Vector3(0, 0.01, -0.075), NULO, "esfera", [0.05], "ojo_rayo" if k != 4 else "ojo_rojo", NULO, NULO, Vector3(1, 1, 0.6))
	_q(l, "punta", "racimo_b", Vector3(0, -0.3, 0), NULO, "esfera", [0.07], "uva_clara")
	_aro(l, "cabo", Vector3(0, 0.3, 0), 0.16)


## Regadera de vivero con aire de elefante: el pico le hace de trompa, el asa de lomo, y la roseta sopla estrellas mojadas.
static func _regadera(l: Array) -> void:
	_q(l, "torso", "raiz", Vector3(0, 0.74, 0.06), NULO, "cono", [0.36, 0.3, 0.56, 18], "zinc")
	_q(l, "base", "torso", Vector3(0, -0.27, 0), NULO, "toro", [0.31, 0.385], "hierro")
	_q(l, "boca", "torso", Vector3(0, 0.27, 0), NULO, "toro", [0.25, 0.325], "hierro")
	_q(l, "agua", "torso", Vector3(0, 0.25, 0), NULO, "cono", [0.27, 0.27, 0.04, 18], "tela_noche")
	_q(l, "media_tapa", "torso", Vector3(0, 0.29, -0.14), NULO, "caja", [0.44, 0.03, 0.26], "zinc")
	for k in 3:
		_q(l, "estrella_%d" % k, "torso", Vector3(-0.14 + 0.14 * k, 0.02 + 0.09 * (k % 2), -0.325), Vector3(0, 14.0 - 14.0 * k, 45), "caja", [0.06, 0.06, 0.03], "noche")
	_q(l, "asa_0", "torso", Vector3(0, 0.27, 0.2), Vector3(18, 0, 0), "cono", [0.032, 0.028, 0.3, 9], "hierro", Vector3(0, 0.14, 0))
	_q(l, "asa_1", "asa_0", Vector3(0, 0.29, 0), Vector3(-92, 0, 0), "cono", [0.03, 0.026, 0.42, 9], "mango", Vector3(0, 0.2, 0))
	_q(l, "asa_2", "asa_1", Vector3(0, 0.41, 0), Vector3(-80, 0, 0), "cono", [0.028, 0.026, 0.32, 9], "hierro", Vector3(0, 0.14, 0))
	_q(l, "cuello", "torso", Vector3(0, -0.06, -0.28), Vector3(-52, 0, 0), "cono", [0.12, 0.08, 0.3, 12], "zinc", Vector3(0, 0.12, 0))
	_q(l, "trompa_0", "cuello", Vector3(0, 0.26, 0), Vector3(14, 0, 0), "cono", [0.08, 0.062, 0.26, 12], "zinc", Vector3(0, 0.11, 0))
	_q(l, "trompa_1", "trompa_0", Vector3(0, 0.23, 0), Vector3(12, 0, 0), "cono", [0.062, 0.052, 0.24, 12], "zinc", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "trompa_1", Vector3(0, 0.22, 0), Vector3(-30, 0, 0), "cono", [0.055, 0.17, 0.16, 14], "laton", Vector3(0, 0.06, 0))
	_q(l, "roseta", "cabeza", Vector3(0, 0.14, 0), NULO, "cono", [0.165, 0.15, 0.03, 14], "cobre")
	for k in 4:
		_q(l, "agujero_%d" % k, "roseta", Vector3(sin(TAU * k / 4.0) * 0.08, 0.014, cos(TAU * k / 4.0) * 0.08), NULO, "esfera", [0.022], "noche")
	_q(l, "oreja_*", "torso", Vector3(0.28, 0.12, -0.14), Vector3(0, -30, -14), "esfera", [0.2], "hoja", Vector3(0.15, 0, 0), NULO, Vector3(0.9, 1.1, 0.14))
	_q(l, "ojo_*", "torso", Vector3(0.16, 0.14, -0.265), NULO, "esfera", [0.042], "ojo")
	_q(l, "remache_*", "cuello", Vector3(0.09, 0.03, -0.02), NULO, "esfera", [0.026], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "torso", Vector3(0.21, -0.22, -0.18 + 0.36 * k), Vector3(5.0 - 10.0 * k, 0, 8), 0.28, 0.075, 0.06, "zinc")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.27, 0), Vector3(-5.0 + 10.0 * k, 0, -8), 0.2, 0.06, 0.065, "hierro")
		_q(l, "suela_*%d" % k, "cana_*%d" % k, Vector3(0, -0.21, -0.01), NULO, "cono", [0.095, 0.08, 0.06, 10], "cuero")
	_q(l, "gotera", "roseta", Vector3(0.03, 0.07, 0), NULO, "esfera", [0.03, 0.1], "agua")
	_aro(l, "torso", Vector3(0, 0.86, 0), 0.18)


## Taza volcánica: el té da vueltas solo, el vapor le armó hombros y cara, y corre sobre tres cucharitas clavadas en el plato.
static func _taza(l: Array) -> void:
	_q(l, "plato", "raiz", Vector3(0, 0.34, 0), NULO, "cono", [0.26, 0.5, 0.08, 22], "loza")
	_q(l, "filete", "plato", Vector3(0, 0.04, 0), NULO, "toro", [0.46, 0.51], "loza_azul")
	for k in 3:
		var a := TAU * k / 3.0
		_q(l, "pata_%d" % k, "plato", Vector3(sin(a) * 0.3, -0.02, -cos(a) * 0.3), Vector3(0, -rad_to_deg(a), 0), "", [], "")
		_q(l, "cucharita_%d" % k, "pata_%d" % k, NULO, Vector3(20, 0, 0), "cono", [0.02, 0.024, 0.3, 7], "laton", Vector3(0, -0.13, 0))
		_q(l, "pala_%d" % k, "cucharita_%d" % k, Vector3(0, -0.28, 0), Vector3(-20, 0, 0), "esfera", [0.075], "laton", NULO, NULO, Vector3(0.8, 0.4, 1.3))
	_q(l, "taza", "plato", Vector3(0, 0.04, 0), NULO, "cono", [0.2, 0.36, 0.44, 22], "loza", Vector3(0, 0.22, 0))
	_q(l, "guarda", "taza", Vector3(0, 0.3, 0), NULO, "toro", [0.29, 0.345], "loza_azul")
	_q(l, "borde", "taza", Vector3(0, 0.44, 0), NULO, "toro", [0.32, 0.38], "laton")
	_q(l, "asa", "taza", Vector3(0.36, 0.24, 0), Vector3(0, 0, -8), "toro", [0.09, 0.145], "loza", Vector3(0.05, 0, 0), Vector3(90, 0, 0))
	_q(l, "cachado", "taza", Vector3(-0.14, 0.38, -0.31), Vector3(0, 22, 0), "prisma", [0.12, 0.1, 0.03], "tierra", NULO, Vector3(0, 0, 180))
	_q(l, "te", "taza", Vector3(0, 0.42, 0), NULO, "cono", [0.32, 0.33, 0.04, 22], "te")
	_q(l, "espiral_0", "te", Vector3(0, 0.03, 0), Vector3(6, 0, 4), "toro", [0.18, 0.27], "nube_negra")
	_q(l, "espiral_1", "espiral_0", Vector3(0.02, 0.08, 0), Vector3(-10, 0, 4), "toro", [0.12, 0.23], "nube")
	_q(l, "torso", "espiral_1", Vector3(0, 0.06, 0), NULO, "cono", [0.14, 0.23, 0.34, 14], "nube_negra", Vector3(0, 0.13, 0))
	_q(l, "hombro_*", "torso", Vector3(0.2, 0.26, 0), NULO, "esfera", [0.13], "nube")
	_q(l, "brazo_*", "hombro_*", Vector3(0.05, -0.02, 0), Vector3(24, 0, 34), "cono", [0.045, 0.09, 0.32, 9], "nube_negra", Vector3(0, -0.14, 0))
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.32, 0), NULO, "esfera", [0.08], "nube")
	_q(l, "cabeza", "torso", Vector3(0, 0.34, -0.02), NULO, "esfera", [0.18], "nube", Vector3(0, 0.1, 0), NULO, Vector3(1.05, 0.95, 1))
	_q(l, "ojo_*", "cabeza", Vector3(0.07, 0.12, -0.155), Vector3(0, 0, -16), "esfera", [0.036], "ojo", NULO, NULO, Vector3(1.3, 0.8, 0.8))
	_q(l, "boca", "cabeza", Vector3(0, 0.03, -0.155), NULO, "caja", [0.09, 0.026, 0.05], "hueco")
	_q(l, "voluta_*", "cabeza", Vector3(0.11, 0.2, 0.02), Vector3(0, 0, -20), "cono", [0.07, 0.01, 0.24, 8], "vapor", Vector3(0, 0.09, 0))
	_chispazo(l, "rayito", "torso", Vector3(0.06, 0.04, -0.17), Vector3(0, 0, -20), 0.28)
	_q(l, "saquito", "taza", Vector3(-0.2, 0.44, 0.3), Vector3(-10, 0, 0), "cono", [0.005, 0.005, 0.26, 5], "tela_cruda", Vector3(0, -0.12, 0.02))
	_q(l, "etiqueta", "saquito", Vector3(0, -0.27, 0.02), NULO, "caja", [0.1, 0.11, 0.012], "tela_roja")
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.15)


## Veleta que perdió el norte: el gallo gira en la punta, las cuatro letras le hacen de brazos y salta sobre un resorte de colchón.
static func _veleta(l: Array) -> void:
	_q(l, "taco", "raiz", Vector3(0, 0.06, 0), NULO, "esfera", [0.12], "hierro", NULO, NULO, Vector3(1.2, 0.5, 1.2))
	for k in 4: # el resorte: cada espira cuelga de la de abajo, así se estira y se aplasta
		_q(l, "resorte_%d" % k, "taco" if k == 0 else "resorte_%d" % (k - 1), Vector3(0, 0.058, 0), Vector3(0, 0, 9 if k % 2 == 0 else -9), "toro", [0.1 - 0.008 * k, 0.145 - 0.008 * k], "acero")
	_q(l, "eje", "resorte_3", Vector3(0, 0.04, 0), NULO, "cono", [0.045, 0.034, 0.92, 10], "hierro", Vector3(0, 0.44, 0))
	_q(l, "bocha", "eje", Vector3(0, 0.2, 0), NULO, "esfera", [0.1], "cobre")
	_q(l, "cruz", "eje", Vector3(0, 0.46, 0), NULO, "esfera", [0.07], "laton")
	for k in 4:
		_q(l, "aspa_%d" % k, "cruz", NULO, Vector3(0, 90.0 * k, 0), "cono", [0.018, 0.018, 0.56, 7], "hierro", Vector3(0, 0, -0.28), Vector3(90, 0, 0))
	# N, E, S y O hechas con planchuela
	_q(l, "norte_*", "aspa_0", Vector3(0.05, 0.0, -0.6), NULO, "caja", [0.026, 0.2, 0.026], "laton")
	_q(l, "norte_c", "aspa_0", Vector3(0, 0.0, -0.6), NULO, "caja", [0.024, 0.21, 0.024], "laton", NULO, Vector3(0, 0, 28))
	_q(l, "oeste", "aspa_1", Vector3(0, 0.08, -0.56), NULO, "toro", [0.06, 0.1], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "sur", "aspa_2", Vector3(0, 0, -0.6), NULO, "caja", [0.13, 0.026, 0.026], "laton", NULO, Vector3(0, 0, 36))
	for k in 2:
		_q(l, "sur_%d" % k, "sur", Vector3(0, -0.06 + 0.12 * k, 0), NULO, "caja", [0.13, 0.03, 0.026], "laton")
	_q(l, "este", "aspa_3", Vector3(-0.05, 0, -0.6), NULO, "caja", [0.026, 0.2, 0.026], "laton")
	for k in 3:
		_q(l, "este_%d" % k, "este", Vector3(0.05, -0.085 + 0.085 * k, 0), NULO, "caja", [0.1, 0.026, 0.026], "laton")
	_q(l, "torso", "eje", Vector3(0, 0.9, 0), NULO, "cono", [0.05, 0.05, 0.1, 10], "laton")
	_q(l, "flecha", "torso", Vector3(0, 0.06, 0), NULO, "cono", [0.02, 0.02, 1.1, 8], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "punta", "flecha", Vector3(0, 0, -0.62), NULO, "cono", [0.09, 0.003, 0.24, 4], "acero", NULO, Vector3(-90, 0, 0), Vector3(0.4, 1, 1))
	_q(l, "gallo", "flecha", Vector3(0, 0.24, 0.02), NULO, "esfera", [0.24], "verdin", NULO, NULO, Vector3(0.3, 0.85, 1.05))
	_q(l, "pata_*", "gallo", Vector3(0.03, -0.18, 0), NULO, "cono", [0.014, 0.018, 0.12, 6], "laton", NULO)
	_q(l, "ala_*", "gallo", Vector3(0.07, 0.03, 0.02), Vector3(0, 0, -10), "esfera", [0.16], "cobre", Vector3(0, 0, 0.03), NULO, Vector3(0.16, 0.7, 1.1))
	_q(l, "cabeza", "gallo", Vector3(0, 0.16, -0.18), Vector3(-6, 0, 0), "cono", [0.1, 0.07, 0.28, 10], "verdin", Vector3(0, 0.08, 0), NULO, Vector3(0.5, 1, 1))
	_q(l, "pico", "cabeza", Vector3(0, 0.16, -0.06), NULO, "cono", [0.045, 0.003, 0.17, 6], "laton", Vector3(0, 0, -0.06), Vector3(-90, 0, 0), Vector3(0.6, 1, 1))
	_q(l, "ojo_*", "cabeza", Vector3(0.036, 0.17, -0.02), NULO, "esfera", [0.026], "ojo_rojo")
	for k in 3:
		_q(l, "cresta_%d" % k, "cabeza", Vector3(0, 0.23, -0.05 + 0.05 * k), Vector3(14.0 * k - 6.0, 0, 0), "caja", [0.02, 0.12, 0.05], "tela_roja", Vector3(0, 0.03, 0))
		_q(l, "cola_%d" % k, "gallo", Vector3(0, 0.08, 0.18), Vector3(76.0 - 30.0 * k, 0, 0), "caja", [0.022, 0.42 - 0.05 * k, 0.09], "cobre" if k % 2 == 0 else "verdin", Vector3(0, 0.18, 0))
	_aro(l, "cabeza", Vector3(0, 0.44, 0), 0.13)


# --- Andares: cada una se mueve según con qué toca el suelo ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"abeja_cobre": # zumba en ochos; las alas no paran nunca
			var vuela := func(a: float, n: int) -> Array: return [["ala_i", Vector3(0, 0, -a), 0, n], ["ala_d", Vector3(0, 0, a), 0, n], ["alita_i", Vector3(0, 0, -a), 0.2, n], ["alita_d", Vector3(0, 0, a), 0.2, n], ["abdomen_1", Vector3(8, 0, 0), 0.2, 1], ["abdomen_2", Vector3(10, 0, 0), 0.35, 1]]
			return {"idle": [1.4, vuela.call(34.0, 6) + [["torso", "p", Vector3(0.1, 0.08, 0), 0, 1], ["torso", Vector3(0, 8, 4), 0.2, 1], ["cabeza", Vector3(0, 18, 0), 0.4, 1], ["antena_i", Vector3(10, 0, 0), 0, 2], ["antena_d", Vector3(10, 0, 0), 0.5, 2]]],
				"walk": [0.8, vuela.call(38.0, 7) + [["torso", "p", Vector3(0.12, 0.1, 0.05), 0, 1], ["torso", Vector3(0, 6, 10), 0.25, 1], ["pata_i2", Vector3(16, 0, 0), 0, 1], ["pata_d2", Vector3(16, 0, 0), 0.3, 1]]],
				"run": [0.6, vuela.call(44.0, 5) + [["torso", "p", Vector3(0.05, 0.06, 0.06), 0, 1], ["torso", Vector3(-10, 0, 6), 0, 1], ["abdomen_0", Vector3(-12, 0, 0), 0.2, 1], ["antena_i", Vector3(24, 0, 0), 0, 1], ["antena_d", Vector3(24, 0, 0), 0, 1]]]}
		&"azadon_fugitivo": # zancadas de palo, sin rodilla casi, y la hoja que lo tira para adelante
			return {"idle": [2.8, [["torso", Vector3(4, 0, 2), 0, 1], ["cuello", Vector3(6, 14, 0), 0.3, 1], ["brazo_i", Vector3(8, 0, 4), 0, 1], ["brazo_d", Vector3(8, 0, 4), 0.4, 1], ["brote", Vector3(8, 0, 8), 0.2, 1], ["panuelo", Vector3(8, 0, 0), 0.1, 1], ["eco", "e", 0.5, 0, 3]]],
				"walk": [1.0, _bipedo(30, 10) + [["torso", Vector3(0, 10, 4), 0, 1], ["cuello", Vector3(10, 0, 0), 0.1, 2], ["brazo_i", Vector3(26, 0, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0, 1], ["panuelo", Vector3(12, 0, 6), 0.2, 1], ["eco", "e", 0.5, 0, 2]]],
				"run": [0.56, _bipedo(46, 20) + [["torso", Vector3(-6, 14, 0), 0, 1], ["cuello", Vector3(18, 0, 0), 0.1, 2], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["brazo_i", Vector3(50, 0, 0), 0.5, 1], ["brazo_d", Vector3(50, 0, 0), 0, 1], ["panuelo", Vector3(30, 0, 8), 0.2, 1], ["brote", Vector3(24, 0, 0), 0, 1]]]}
		&"barrilete_nimbo": # cabecea con el viento, y la cola siempre llega tarde
			return {"idle": [3.4, _onda("cola_%d", 5, Vector3(14, 0, 12), 0.16) + [["torso", "p", Vector3(0.12, 0.14, 0), 0, 1], ["torso", Vector3(6, 8, 8), 0.2, 1], ["nube_0", "e", 0.08, 0, 1], ["hilo_0", Vector3(10, 0, 10), 0.3, 1], ["hilo_1", Vector3(14, 0, 12), 0.5, 1]]],
				"walk": [1.6, _onda("cola_%d", 5, Vector3(18, 0, 18), 0.18) + [["torso", "p", Vector3(0.2, 0.12, 0), 0, 1], ["torso", Vector3(4, 12, 16), 0.1, 1], ["hilo_0", Vector3(18, 0, 10), 0.3, 1], ["borla_i", Vector3(20, 0, 10), 0.1, 2], ["borla_d", Vector3(20, 0, 10), 0.4, 2]]],
				"run": [0.8, _onda("cola_%d", 5, Vector3(24, 0, 10), 0.2) + [["torso", "p", Vector3(0.08, 0.16, 0.06), 0, 1], ["torso", Vector3(-12, 0, 12), 0, 1], ["hilo_0", Vector3(30, 0, 0), 0.2, 1], ["borla_i", Vector3(34, 0, 0), 0, 2], ["borla_d", Vector3(34, 0, 0), 0.2, 2], ["chispa", "e", 0.6, 0, 3]]]}
		&"caldera_rocio": # paso de locomotora: cada pisada larga una bocanada
			return {"idle": [2.6, [["torso", "e", 0.03, 0, 1], ["vapor_0", "e", 0.35, 0, 1], ["vapor_0", "p", Vector3(0, 0.1, 0), 0, 1], ["vapor_1", "e", 0.6, 0.3, 1], ["aguja", Vector3(0, 0, 40), 0.2, 2], ["puerta", Vector3(8, 0, 0), 0, 1], ["gota_i", "p", Vector3(0, 0.05, 0), 0, 2], ["gota_d", "p", Vector3(0, 0.05, 0), 0.4, 2]]],
				"walk": [1.2, _pasos(2, Vector3(20, 0, 0)) + [["torso", Vector3(0, 0, 4), 0.25, 1], ["torso", "p", Vector3(0, 0.03, 0), 0, 2], ["chimenea", Vector3(5, 0, 0), 0.1, 2], ["vapor_0", "e", 0.6, 0, 2], ["vapor_1", "e", 0.8, 0.3, 2], ["puerta", Vector3(12, 0, 0), 0, 2], ["palanca", Vector3(16, 0, 0), 0, 2]]],
				"run": [0.66, _pasos(2, Vector3(32, 0, 0)) + [["torso", Vector3(5, 0, 3), 0.25, 1], ["torso", "p", Vector3(0, 0.07, 0), 0, 1], ["chimenea", Vector3(10, 0, 0), 0.1, 1], ["vapor_0", "e", 1.0, 0, 1], ["vapor_1", "e", 1.2, 0.3, 1], ["puerta", Vector3(24, 0, 0), 0, 1], ["campanita", Vector3(0, 0, 14), 0, 1]]]}
		&"comadreja_vid": # repta con el lomo; en carrera se arquea y salta
			return {"idle": [2.4, _onda("cola_%d", 5, Vector3(8, 12, 0), 0.15) + [["cuello_0", Vector3(6, 10, 0), 0, 1], ["cabeza", Vector3(6, 20, 8), 0.3, 1], ["oreja_i", Vector3(0, 0, 14), 0, 3], ["oreja_d", Vector3(0, 0, 14), 0.2, 3], ["panza", "e", 0.06, 0, 2]]],
				"walk": [0.8, _pasos(2, Vector3(28, 0, 0)) + _onda("cola_%d", 5, Vector3(0, 16, 0), 0.18) + [["torso", Vector3(0, 8, 0), 0.1, 1], ["cuello_0", Vector3(0, -14, 0), 0.1, 1], ["cuello_1", Vector3(4, 12, 0), 0.3, 1], ["grupa", Vector3(0, -10, 0), 0.1, 1]]],
				"run": [0.46, [["pata_i0", Vector3(46, 0, 0), 0, 1], ["pata_d0", Vector3(46, 0, 0), 0.08, 1], ["pata_i1", Vector3(46, 0, 0), 0.5, 1], ["pata_d1", Vector3(46, 0, 0), 0.58, 1], ["torso", Vector3(14, 0, 0), 0.25, 1], ["torso", "p", Vector3(0, 0.12, 0), 0, 1], ["cuello_0", Vector3(-18, 0, 0), 0.25, 1], ["cuello_1", Vector3(12, 0, 0), 0.25, 1], ["cabeza", Vector3(10, 0, 0), 0.4, 1]] + _onda("cola_%d", 5, Vector3(16, 0, 0), 0.15)]}
		&"cucharon_cielo": # camina con la cabeza quieta para no volcar, y no deja de revolver
			var bate := func(a: float, n: int) -> Array: return [["mano_d", Vector3(a, 0, 0), 0, n], ["mano_d", Vector3(0, 0, a), 0.25, n], ["remolino_0", "p", Vector3(0.05, 0.02, 0.05), 0, n], ["remolino_1", "p", Vector3(0.05, 0.02, 0.05), 0.5, n], ["hervor", "e", 0.6, 0, n]]
			return {"idle": [2.4, bate.call(14.0, 2) + [["torso", Vector3(2, 6, 0), 0, 1], ["cabeza", Vector3(3, 0, 4), 0.2, 1], ["antebrazo_i", Vector3(8, 0, 0), 0, 1], ["repasador", Vector3(8, 0, 4), 0.2, 1], ["bigote_i", Vector3(0, 0, 8), 0, 2], ["bigote_d", Vector3(0, 0, 8), 0, 2]]],
				"walk": [1.0, _bipedo(26, 22) + bate.call(18.0, 2) + [["torso", Vector3(0, 6, 5), 0, 1], ["cabeza", Vector3(0, -6, -5), 0, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["delantal", Vector3(10, 0, 0), 0.1, 2], ["repasador", Vector3(18, 0, 6), 0.2, 1]]],
				"run": [0.6, _bipedo(40, 40) + bate.call(26.0, 2) + [["torso", Vector3(-8, 8, 0), 0, 1], ["cabeza", Vector3(8, -8, 0), 0, 1], ["cadera", "p", Vector3(0, 0.06, 0), 0, 2], ["brazo_i", Vector3(36, 0, 0), 0.5, 1], ["delantal", Vector3(22, 0, 0), 0.1, 1], ["repasador", Vector3(40, 0, 10), 0.2, 1]]]}
		&"espantacielo": # una pata sola: salta, y en el aire abre los brazos
			var salta := func(alto: float, a: float) -> Array: return [["zanco", "p", Vector3(0, alto, 0), 0, 0.5], ["zanco", Vector3(a * 0.4, 0, a * 0.3), 0, 1], ["torso", Vector3(-a * 0.4, 0, 0), 0.2, 1], ["brazo_i", Vector3(0, 0, -a), 0, 1], ["brazo_d", Vector3(0, 0, a), 0, 1], ["cabeza", Vector3(a * 0.5, 0, 0), 0.3, 1], ["sombrero", Vector3(-a * 0.3, 0, 0), 0.4, 1], ["retazo_i", Vector3(a, 0, 0), 0.3, 1], ["retazo_d", Vector3(a, 0, 0), 0.4, 1], ["faldon", "e", 0.1, 0.2, 1]]
			return {"idle": [3.8, [["zanco", Vector3(0, 0, 4), 0, 1], ["torso", Vector3(2, 6, -3), 0.2, 1], ["cabeza", Vector3(4, 22, 6), 0.4, 1], ["brazo_i", Vector3(6, 0, 5), 0, 1], ["brazo_d", Vector3(6, 0, 5), 0.5, 1], ["retazo_i", Vector3(12, 0, 0), 0, 2], ["retazo_d", Vector3(12, 0, 0), 0.3, 2], ["jiron", Vector3(0, 0, 16), 0, 2]]],
				"walk": [0.9, salta.call(0.18, 18.0)], "run": [0.52, salta.call(0.3, 30.0)]}
		&"espiga_granizo": # tres raíces que tantean, y arriba la caña que se dobla con cada paso
			return {"idle": [3.0, [["tallo_0", Vector3(3, 0, 4), 0, 1], ["torso", Vector3(4, 0, 6), 0.15, 1], ["cabeza", Vector3(6, 0, 9), 0.3, 1], ["hoja_i", Vector3(0, 0, 8), 0.1, 1], ["hoja_d", Vector3(0, 0, 8), 0.4, 1], ["brazo_i", Vector3(0, 0, 8), 0, 1], ["brazo_d", Vector3(0, 0, 8), 0.5, 1]]],
				"walk": [1.2, _onda("anca_%d", 3, Vector3(20, 0, 0), 0.33) + _onda("pata_%d", 3, Vector3(0, 16, 0), 0.33) + [["tallo_0", Vector3(0, 0, 5), 0, 1], ["torso", Vector3(5, 0, 7), 0.2, 1], ["cabeza", Vector3(8, 0, 10), 0.35, 1], ["brazo_i", Vector3(0, 0, 14), 0, 1], ["brazo_d", Vector3(0, 0, 14), 0.5, 1]]],
				"run": [0.66, _onda("anca_%d", 3, Vector3(32, 0, 0), 0.33) + _onda("pata_%d", 3, Vector3(0, 24, 0), 0.33) + [["cadera", "p", Vector3(0, 0.05, 0), 0, 3], ["tallo_0", Vector3(-6, 0, 6), 0, 1], ["torso", Vector3(-8, 0, 8), 0.2, 1], ["cabeza", Vector3(16, 0, 14), 0.3, 1], ["brazo_i", Vector3(0, 0, 26), 0, 1], ["brazo_d", Vector3(0, 0, 26), 0.5, 1]]]}
		&"granero_errante": # se hamaca de pata en pata y los portones baten solos
			var bate := func(a: float, n: int) -> Array: return [["porton_i", Vector3(0, a, 0), 0, n], ["porton_d", Vector3(0, -a, 0), 0.1, n], ["postigo_i", Vector3(0, 0, -a), 0.2, n], ["postigo_d", Vector3(0, 0, a), 0.3, n], ["cadena", Vector3(a, 0, a * 0.6), 0.2, n], ["lluvia_0", "e", 0.15, 0, n]]
			return {"idle": [4.0, bate.call(7.0, 1) + [["torso", Vector3(1, 0, 1.5), 0, 1], ["ceja_i", Vector3(0, 0, 8), 0.4, 1], ["ceja_d", Vector3(0, 0, 8), 0.4, 1], ["heno", "e", 0.06, 0, 1]]],
				"walk": [1.7, _pasos(2, Vector3(17, 0, 0)) + bate.call(12.0, 2) + [["torso", Vector3(0, 0, 4), 0.25, 1], ["torso", "p", Vector3(0.06, 0.03, 0), 0.25, 1], ["ventila", Vector3(0, 0, -5), 0.3, 1]]],
				"run": [0.95, _pasos(2, Vector3(27, 0, 0)) + bate.call(24.0, 1) + [["torso", Vector3(4, 0, 3), 0.25, 1], ["torso", "p", Vector3(0, 0.08, 0), 0, 1], ["bolsa_i", Vector3(16, 0, 0), 0, 1], ["bolsa_d", Vector3(16, 0, 0), 0.2, 1], ["ventila", Vector3(8, 0, 0), 0.3, 1]]]}
		&"lima_rodante": # rueda sobre los dos brotes: el tajo sube y baja, y en carrera cabecea casi entero
			return {"idle": [2.6, [["eje", Vector3(0, 10, 0), 0, 1], ["torso", Vector3(12, 0, 0), 0.2, 1], ["pupila", "p", Vector3(0.03, 0, 0), 0.3, 1], ["pulpa", "e", 0.05, 0, 2], ["gajito_i", Vector3(10, 0, 6), 0, 1], ["gajito_d", Vector3(10, 0, 6), 0.4, 1]]],
				"walk": [1.1, [["torso", Vector3(70, 0, 0), 0, 1], ["eje", Vector3(0, 0, 5), 0.25, 1], ["eje", "p", Vector3(0.05, 0.02, 0), 0.25, 1], ["maza_i", Vector3(-30, 0, 0), 0, 1], ["maza_d", Vector3(-30, 0, 0), 0, 1], ["gajito_i", Vector3(16, 0, 8), 0.2, 1], ["gajito_d", Vector3(16, 0, 8), 0.3, 1]]],
				"run": [0.6, [["torso", Vector3(130, 0, 0), 0, 1], ["eje", "p", Vector3(0, 0.12, 0), 0, 1], ["eje", Vector3(0, 0, 8), 0.25, 1], ["maza_i", Vector3(-60, 0, 0), 0, 1], ["maza_d", Vector3(-60, 0, 0), 0, 1], ["hoja_i", Vector3(20, 0, 0), 0, 2], ["hoja_d", Vector3(20, 0, 0), 0, 2]]]}
		&"nube_semilla": # flota a los tirones, como un frasco que alguien sacude por dentro
			var bulle := func(n: int) -> Array: return [["nube_0", "p", Vector3(0.03, 0.05, 0), 0, n], ["nube_1", "e", 0.25, 0.2, n], ["nube_2", "e", 0.25, 0.6, n], ["bruma", "e", 0.6, 0, n]] + _onda("raicita_%d", 4, Vector3(18, 0, 14), 0.25) + _onda("pelillo_%d", 4, Vector3(20, 0, 18), 0.25)
			return {"idle": [2.6, bulle.call(1) + [["torso", "p", Vector3(0.04, 0.1, 0), 0, 1], ["torso", Vector3(5, 10, 5), 0.2, 1], ["cotiledon_i", Vector3(0, 0, 14), 0, 2], ["cotiledon_d", Vector3(0, 0, 14), 0, 2]]],
				"walk": [1.1, bulle.call(2) + [["torso", "p", Vector3(0.06, 0.14, 0.04), 0, 1], ["torso", Vector3(12, 0, 8), 0.2, 1], ["brote", Vector3(16, 0, 0), 0.3, 1], ["cotiledon_i", Vector3(0, 0, 24), 0, 2], ["cotiledon_d", Vector3(0, 0, 24), 0, 2]]],
				"run": [0.6, bulle.call(1) + [["torso", "p", Vector3(0, 0.12, 0), 0, 1], ["torso", Vector3(-22, 0, 10), 0.1, 1], ["brote", Vector3(30, 0, 0), 0.3, 1], ["cotiledon_i", Vector3(0, 0, 40), 0, 2], ["cotiledon_d", Vector3(0, 0, 40), 0, 2]]]}
		&"oruga_siete": # la onda va de la cola a la cabeza, y los soles la acompañan
			var repta := func(alto: float, giro: float, brilla: float) -> Array:
				var o := [["cabeza", Vector3(giro, giro * 1.5, 0), 0.2, 1], ["torso", Vector3(giro, 0, 0), 0.1, 1], ["coleta", Vector3(giro * 2.0, 0, 0), 0.6, 1]]
				for k in 6:
					o.append(["anillo_%d" % (k + 1), Vector3(giro, 0, 0), k * 0.16, 1])
				for k in 7:
					o.append(["sol_%d" % k, "e", brilla, k * 0.14, 1])
				o.append(["anillo_3", "p", Vector3(0, alto, 0), 0, 1])
				return o
			return {"idle": [3.2, repta.call(0.02, 3.0, 0.2) + [["mandibula_i", Vector3(0, 14, 0), 0, 3], ["mandibula_d", Vector3(0, 14, 0), 0, 3]]],
				"walk": [1.3, repta.call(0.05, 8.0, 0.35)], "run": [0.7, repta.call(0.13, 9.0, 0.5) + [["cuerno_i", Vector3(16, 0, 0), 0, 2], ["cuerno_d", Vector3(16, 0, 0), 0.2, 2]]]}
		&"pararrayos_tuerto": # compás de tres puntas: clava una, gira sobre esa y arrastra el cable
			return {"idle": [3.2, [["cabeza", Vector3(0, 34, 0), 0, 1], ["aguja", Vector3(2, 0, 3), 0.2, 2], ["chispa_bola", "e", 1.2, 0, 4], ["brazo_i", Vector3(8, 0, 4), 0, 1], ["brazo_d", Vector3(8, 0, 4), 0.5, 1], ["bajada_1", Vector3(8, 0, 0), 0.3, 1]]],
				"walk": [1.1, _onda("barra_%d", 3, Vector3(16, 0, 0), 0.33) + _onda("pata_%d", 3, Vector3(0, 18, 0), 0.33) + [["cadera", Vector3(0, 12, 4), 0, 1], ["cabeza", Vector3(0, -12, 0), 0, 1], ["aguja", Vector3(5, 0, 5), 0.2, 1], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0, 1], ["bajada_0", Vector3(8, 0, 14), 0.3, 1], ["chispa_bola", "e", 1.0, 0, 3]]],
				"run": [0.62, _onda("barra_%d", 3, Vector3(26, 0, 0), 0.33) + _onda("pata_%d", 3, Vector3(0, 28, 0), 0.33) + [["cadera", Vector3(-6, 20, 0), 0, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 3], ["cabeza", Vector3(6, -20, 0), 0, 1], ["aguja", Vector3(10, 0, 0), 0.2, 1], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(40, 0, 0), 0, 1], ["bajada_0", Vector3(10, 0, 24), 0.3, 1], ["chispa_bola", "e", 1.4, 0, 3]]]}
		&"pistilo_electrico": # gatea con las hojas; los pétalos respiran
			var respira := func(a: float, n: int) -> Array:
				var o := []
				for k in 5:
					o.append(["lamina_%d" % k, Vector3(a, 0, 0), k * 0.08, n])
				for k in 3:
					o.append(["estambre_%d" % k, Vector3(a * 0.5, 0, a * 0.5), k * 0.33, n])
				return o
			return {"idle": [2.8, respira.call(9.0, 1) + [["torso", Vector3(5, 8, 4), 0, 1], ["cabeza", Vector3(5, 0, 6), 0.3, 1], ["rulo_i", Vector3(14, 0, 0), 0, 1], ["rulo_d", Vector3(14, 0, 0), 0.4, 1]]],
				"walk": [1.0, _pasos(2, Vector3(0, 22, 9)) + respira.call(8.0, 1) + [["bulbo", Vector3(0, 0, 5), 0.25, 1], ["torso", Vector3(7, 0, -7), 0.3, 1], ["zarcillo_i", Vector3(16, 0, 0), 0, 1], ["zarcillo_d", Vector3(16, 0, 0), 0.5, 1]]],
				"run": [0.55, _pasos(2, Vector3(0, 34, 14)) + respira.call(14.0, 1) + [["bulbo", "p", Vector3(0, 0.06, 0), 0, 2], ["tallo_0", Vector3(-10, 0, 0), 0, 1], ["torso", Vector3(12, 0, 0), 0.3, 1], ["zarcillo_i", Vector3(34, 0, 0), 0, 1], ["zarcillo_d", Vector3(34, 0, 0), 0.5, 1]]]}
		&"poste_raices": # seis raíces en ronda, lentísimas, y arriba los cables que se balancean
			var cuelga := func(a: float) -> Array: return [["cable_i", Vector3(a, 0, a), 0.2, 1], ["cable_d", Vector3(a, 0, a), 0.5, 1], ["cabo_i", Vector3(a * 1.4, 0, 0), 0.4, 1], ["cabo_d", Vector3(a * 1.4, 0, 0), 0.7, 1], ["borne_i", "e", 0.8, 0, 3], ["borne_d", "e", 0.8, 0.5, 3]]
			return {"idle": [4.2, cuelga.call(6.0) + [["tronco", Vector3(1, 0, 1.5), 0, 1], ["torso", Vector3(1.5, 6, 2), 0.2, 1], ["rama", Vector3(0, 0, 6), 0.3, 1], ["follaje", "e", 0.08, 0, 1]]],
				"walk": [1.8, _onda("raigon_%d", 6, Vector3(15, 0, 0), 0.5) + _onda("pata_%d", 6, Vector3(0, 10, 0), 0.5) + cuelga.call(14.0) + [["tronco", Vector3(2, 0, 4), 0.1, 1], ["torso", Vector3(2, 0, 4), 0.25, 1], ["cruceta", Vector3(0, 0, -5), 0.3, 1]]],
				"run": [1.0, _onda("raigon_%d", 6, Vector3(20, 0, 0), 0.5) + _onda("pata_%d", 6, Vector3(0, 18, 0), 0.5) + cuelga.call(28.0) + [["cepa", "p", Vector3(0, 0.05, 0), 0, 2], ["tronco", Vector3(-7, 0, 3), 0.1, 1], ["torso", Vector3(6, 0, 4), 0.25, 1], ["rama", Vector3(12, 0, 12), 0.3, 1]]]}
		&"rabanito_rayo": # pasitos furiosos con todo el cuerpo rebotando
			var eriza := func(a: float, n: int) -> Array: return _onda("penca_%d", 5, Vector3(a, 0, a), 0.2) + [["trueno", "e", 0.7, 0, n]]
			return {"idle": [1.8, eriza.call(6.0, 3) + [["torso", "e", 0.05, 0, 1], ["torso", Vector3(0, 10, 3), 0.2, 1], ["brazo_i", Vector3(10, 0, 0), 0, 2], ["brazo_d", Vector3(10, 0, 0), 0.5, 2], ["ceja_i", Vector3(0, 0, 10), 0, 1], ["ceja_d", Vector3(0, 0, 10), 0, 1]]],
				"walk": [0.6, _bipedo(34, 30) + eriza.call(12.0, 2) + [["torso", Vector3(0, 8, 9), 0, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["brazo_i", Vector3(30, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0, 1]]],
				"run": [0.36, _bipedo(52, 46) + eriza.call(20.0, 1) + [["torso", Vector3(-10, 0, 10), 0, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["brazo_i", Vector3(24, 0, 60), 0.5, 1], ["brazo_d", Vector3(24, 0, 60), 0, 1]]]}
		&"racimo_ojo": # el cuerpo cuelga y se hamaca; los zarcillos caminan como patas de araña
			var parpadea := func(n: int) -> Array:
				var o := []
				for k in 6:
					o.append(["ojo_%d" % k, "e", -0.35, k * 0.17, n])
				return o
			return {"idle": [3.0, parpadea.call(1) + [["racimo", Vector3(4, 12, 5), 0, 1], ["racimo_b", Vector3(5, 0, 6), 0.2, 1], ["hoja_i", Vector3(0, 0, 8), 0, 1], ["hoja_d", Vector3(0, 0, 8), 0.4, 1], ["torso", "p", Vector3(0, 0.03, 0), 0, 1]]],
				"walk": [0.9, _pasos(2, Vector3(0, 20, 7)) + parpadea.call(1) + [["racimo", Vector3(12, 0, 8), 0.2, 1], ["racimo_b", Vector3(10, 0, 8), 0.4, 1], ["torso", "p", Vector3(0, 0.03, 0), 0, 2], ["hoja_i", Vector3(0, 0, 12), 0, 1], ["hoja_d", Vector3(0, 0, 12), 0.4, 1]]],
				"run": [0.5, _pasos(2, Vector3(0, 32, 11)) + [["racimo", Vector3(24, 0, 8), 0.2, 1], ["racimo_b", Vector3(18, 0, 8), 0.4, 1], ["torso", "p", Vector3(0, 0.06, 0), 0, 2], ["torso", Vector3(-8, 0, 0), 0, 1], ["hoja_i", Vector3(0, 0, 22), 0, 1], ["hoja_d", Vector3(0, 0, 22), 0.4, 1]]]}
		&"regadera_noche": # de elefante chico: la trompa busca plantas y el agua se le mueve adentro
			return {"idle": [3.4, [["cuello", Vector3(6, 12, 0), 0, 1], ["trompa_0", Vector3(8, 8, 0), 0.15, 1], ["trompa_1", Vector3(12, 8, 0), 0.3, 1], ["cabeza", Vector3(10, 0, 0), 0.45, 1], ["oreja_i", Vector3(0, 20, 0), 0, 2], ["oreja_d", Vector3(0, 20, 0), 0.1, 2], ["agua", Vector3(3, 0, 3), 0, 1], ["gotera", "p", Vector3(0, 0.06, 0), 0, 2]]],
				"walk": [1.2, _pasos(2, Vector3(24, 0, 0)) + [["torso", Vector3(3, 0, 4), 0.25, 1], ["cuello", Vector3(8, 6, 0), 0.1, 1], ["trompa_0", Vector3(6, 10, 0), 0.25, 1], ["trompa_1", Vector3(8, 12, 0), 0.4, 1], ["oreja_i", Vector3(0, 24, 0), 0, 1], ["oreja_d", Vector3(0, 24, 0), 0.1, 1], ["agua", Vector3(5, 0, 5), 0, 1]]],
				"run": [0.62, _pasos(2, Vector3(38, 0, 0)) + [["torso", Vector3(6, 0, 3), 0.25, 1], ["torso", "p", Vector3(0, 0.08, 0), 0, 1], ["cuello", Vector3(-14, 0, 0), 0.1, 1], ["trompa_0", Vector3(14, 0, 0), 0.25, 1], ["trompa_1", Vector3(18, 0, 0), 0.4, 1], ["oreja_i", Vector3(0, 40, 0), 0, 1], ["oreja_d", Vector3(0, 40, 0), 0, 1], ["asa_0", Vector3(8, 0, 0), 0, 1]]]}
		&"taza_tempestad": # corre en puntas de cucharita, y el del vapor se agarra para no volcarse
			var gira := func(a: float, n: int) -> Array: return [["espiral_0", Vector3(0, a, 0), 0, n], ["espiral_1", Vector3(0, -a, 0), 0.2, n], ["voluta_i", Vector3(0, 0, 14), 0, n], ["voluta_d", Vector3(0, 0, 14), 0.3, n], ["rayito", "e", 0.7, 0, n + 1]]
			return {"idle": [2.8, gira.call(26.0, 1) + [["torso", Vector3(4, 0, 6), 0, 1], ["cabeza", Vector3(4, 20, 0), 0.3, 1], ["taza", Vector3(0, 0, 2), 0.2, 1], ["etiqueta", Vector3(0, 0, 14), 0, 1], ["brazo_i", Vector3(10, 0, 6), 0, 1], ["brazo_d", Vector3(10, 0, 6), 0.5, 1]]],
				"walk": [0.9, _onda("cucharita_%d", 3, Vector3(24, 0, 0), 0.33) + gira.call(30.0, 1) + [["plato", Vector3(0, 0, 5), 0, 1], ["taza", Vector3(0, 0, -7), 0.1, 1], ["torso", Vector3(6, 0, 10), 0.3, 1], ["brazo_i", Vector3(18, 0, 10), 0, 1], ["brazo_d", Vector3(18, 0, 10), 0.5, 1], ["saquito", Vector3(10, 0, 0), 0.2, 1]]],
				"run": [0.5, _onda("cucharita_%d", 3, Vector3(38, 0, 0), 0.33) + gira.call(36.0, 1) + [["plato", Vector3(-6, 0, 6), 0, 1], ["plato", "p", Vector3(0, 0.05, 0), 0, 3], ["taza", Vector3(8, 0, -8), 0.1, 1], ["torso", Vector3(20, 0, 8), 0.3, 1], ["brazo_i", Vector3(30, 0, 20), 0, 1], ["brazo_d", Vector3(30, 0, 20), 0, 1], ["saquito", Vector3(24, 0, 0), 0.2, 1]]]}
		&"veleta_loca": # a los resortes; las letras y el gallo nunca giran para el mismo lado
			var resorte := func(giro: float, alto: float) -> Array:
				var o := [["cruz", Vector3(0, giro, 0), 0, 1], ["torso", Vector3(0, -giro, 0), 0.25, 1], ["taco", "p", Vector3(0, alto, 0), 0, 0.5]]
				for k in 4:
					o.append(["resorte_%d" % k, Vector3(giro * 0.08, 0, giro * 0.1), 0.12 * k, 1])
				return o
			return {"idle": [3.6, resorte.call(50.0, 0.0) + [["eje", Vector3(2, 0, 3), 0, 1], ["ala_i", Vector3(0, 0, 10), 0, 2], ["ala_d", Vector3(0, 0, 10), 0, 2], ["cabeza", Vector3(8, 0, 0), 0.3, 2]]],
				"walk": [0.9, resorte.call(60.0, 0.16) + [["eje", Vector3(8, 0, 5), 0.2, 1], ["ala_i", Vector3(0, 0, 24), 0, 1], ["ala_d", Vector3(0, 0, 24), 0, 1], ["cabeza", Vector3(12, 0, 0), 0.2, 1]]],
				"run": [0.52, resorte.call(75.0, 0.3) + [["eje", Vector3(12, 0, 6), 0.2, 1], ["ala_i", Vector3(0, 0, 44), 0, 2], ["ala_d", Vector3(0, 0, 44), 0, 2], ["cabeza", Vector3(20, 0, 0), 0.2, 1]]]}
	return {}


# --- Golpes: attack_a de cerca, attack_b el circuito. El impacto cae en el segundo 1.0 ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"abeja_cobre": # se arquea y pica dos veces / se planta en el aire y las bobinas zumban
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"torso": Vector3(24, 0, 0), "p:torso": Vector3(0, 0.25, 0.2), "abdomen_0": Vector3(24, 0, 0), "abdomen_1": Vector3(20, 0, 0)}], [1.0, {"torso": Vector3(40, 0, 0), "p:torso": Vector3(0, -0.25, -0.6), "abdomen_0": Vector3(50, 0, 0), "abdomen_1": Vector3(44, 0, 0), "abdomen_2": Vector3(36, 0, 0)}], [1.25, {"torso": Vector3(20, 0, 10), "p:torso": Vector3(0.2, 0.1, 0)}], [1.6, {"torso": Vector3(40, 0, -8), "p:torso": Vector3(0, -0.25, -0.55), "abdomen_0": Vector3(50, 0, 0), "abdomen_1": Vector3(44, 0, 0), "abdomen_2": Vector3(36, 0, 0)}], [1.9, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.5, {"p:torso": Vector3(0, 0.4, 0), "antena_i": Vector3(40, 0, 20), "antena_d": Vector3(40, 0, -20), "ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40)}], [1.0, {"p:torso": Vector3(0, 0.5, 0), "antena_i": Vector3(-20, 0, -20), "antena_d": Vector3(-20, 0, 20), "ala_i": Vector3(0, 0, 24), "ala_d": Vector3(0, 0, -24), "e:borne_i": Vector3(2.4, 2.4, 2.4), "e:borne_d": Vector3(2.4, 2.4, 2.4)}],
				[1.6, {"p:torso": Vector3(0, 0.45, 0), "torso": Vector3(0, 60, 0), "ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40), "e:borne_i": Vector3(1.8, 1.8, 1.8), "e:borne_d": Vector3(1.8, 1.8, 1.8)}], [2.2, {"p:torso": Vector3(0, 0.3, 0), "torso": Vector3(0, -40, 0), "ala_i": Vector3(0, 0, 24), "ala_d": Vector3(0, 0, -24)}], [2.8, {}]]]
		&"azadon_fugitivo": # la cabeza baja como azadonazo / camina en el lugar y siembra a los costados
			o["attack_a"] = [1.8, [[0.0, {}], [0.65, {"torso": Vector3(34, 0, 0), "cuello": Vector3(30, 0, 0), "brazo_i": Vector3(-30, 0, 0), "brazo_d": Vector3(-30, 0, 0)}], [1.0, {"cadera": Vector3(-20, 0, 0), "p:cadera": Vector3(0, -0.1, 0), "torso": Vector3(-64, 0, 0), "cuello": Vector3(-40, 0, 0), "muslo_i": Vector3(40, 0, 0), "muslo_d": Vector3(-10, 0, 0)}], [1.4, {"torso": Vector3(-30, 0, 0), "cuello": Vector3(34, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.5, {"torso": Vector3(10, -40, 0), "brazo_d": Vector3(-30, 0, 30), "antebrazo_d": Vector3(20, 0, 0)}], [1.0, {"torso": Vector3(-22, 40, 0), "brazo_d": Vector3(70, 0, 20), "mano_d": Vector3(40, 0, 0), "e:eco": Vector3(1.8, 1.8, 1.8)}], [1.5, {"torso": Vector3(-22, -40, 0), "brazo_i": Vector3(70, 0, -20), "mano_i": Vector3(40, 0, 0)}], [2.0, {"torso": Vector3(-22, 40, 0), "brazo_d": Vector3(70, 0, 20), "e:eco": Vector3(1.8, 1.8, 1.8)}], [2.8, {}]]]
		&"barrilete_nimbo": # se cruza de ala con la cola de látigo / tironea del hilo a un lado y al otro
			var tira := func(s: float) -> Dictionary: return {"torso": Vector3(-14, 24.0 * s, 26.0 * s), "hilo_0": Vector3(44, 0, 40.0 * s), "hilo_1": Vector3(26, 0, 20.0 * s), "e:chispa": Vector3(1.8, 1.8, 1.8), "cola_1": Vector3(0, 0, -20.0 * s)}
			var latigo := {"torso": Vector3(-30, -50, -40), "p:torso": Vector3(-0.3, -0.3, -0.4)}
			for k in 5:
				latigo["cola_%d" % k] = Vector3(26, 0, -14)
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, {"torso": Vector3(20, 50, 40), "p:torso": Vector3(0.3, 0.3, 0.2), "cola_0": Vector3(-10, 0, 10)}], [1.0, {"torso": Vector3(-20, -20, -30), "p:torso": Vector3(-0.1, -0.2, -0.3), "cola_0": Vector3(-20, 0, 20)}], [1.45, latigo], [1.8, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.55, {"torso": Vector3(24, 0, 0), "p:torso": Vector3(0, 0.35, 0.2), "e:nube_0": Vector3(1.25, 1.25, 1.25)}], [1.0, tira.call(1.0)], [1.5, tira.call(-1.0)], [2.0, tira.call(1.0)], [2.4, tira.call(-0.6)], [2.9, {}]]]
		&"caldera_rocio": # se agacha y purga las canillas / el silbato, y la tapa que salta
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"p:torso": Vector3(0, 0.05, 0), "torso": Vector3(4, 0, 0), "e:torso": Vector3(1.04, 1.04, 1.04), "puerta": Vector3(20, 0, 0)}], [1.0, {"torso": Vector3(-6, 0, 0), "canilla_i": Vector3(-50, 0, 0), "canilla_d": Vector3(-50, 0, 0), "e:gota_i": Vector3(3, 3, 3), "e:gota_d": Vector3(3, 3, 3), "aguja": Vector3(0, 0, -90), "puerta": Vector3(-40, 0, 0)}], [1.55, {"torso": Vector3(4, 0, 0), "e:vapor_0": Vector3(2.4, 1.6, 2.4), "e:vapor_1": Vector3(2, 2, 2), "aguja": Vector3(0, 0, 20)}], [1.9, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.5, {"palanca": Vector3(-24, 0, 0), "torso": Vector3(-5, 0, 0), "aguja": Vector3(0, 0, -60)}], [1.0, {"palanca": Vector3(34, 0, 0), "p:campanita": Vector3(0, 0.12, 0), "torso": Vector3(8, 0, 0), "p:sombrero": Vector3(0, 0.22, 0), "e:vapor_0": Vector3(2.6, 2.2, 2.6), "aguja": Vector3(0, 0, -140)}], [1.7, {"palanca": Vector3(34, 0, 0), "p:campanita": Vector3(0, 0.06, 0), "torso": Vector3(3, 0, 3), "p:sombrero": Vector3(0, 0.1, 0), "e:vapor_1": Vector3(2.6, 2.2, 2.6), "aguja": Vector3(0, 0, -40)}], [2.8, {}]]]
		&"comadreja_vid": # salto al cuello y coletazo / clava las patas y la cola golpea como tutor
			var enrosca := {"torso": Vector3(12, 0, 0), "cuello_0": Vector3(24, 0, 0), "cabeza": Vector3(-20, 0, 0)}
			var golpea := {"torso": Vector3(-8, 0, 0), "cuello_0": Vector3(-16, 0, 0), "mandibula": Vector3(-30, 0, 0)}
			for k in range(1, 5):
				enrosca["cola_%d" % k] = Vector3(-34, 0, 0)
				golpea["cola_%d" % k] = Vector3(44, 0, 0)
			o["attack_a"] = [1.8, [[0.0, {}], [0.55, {"p:torso": Vector3(0, -0.05, 0.25), "torso": Vector3(-8, 0, 0), "cuello_0": Vector3(24, 0, 0), "cuello_1": Vector3(20, 0, 0), "cabeza": Vector3(-30, 0, 0)}], [1.0, {"p:torso": Vector3(0, 0.22, -0.5), "torso": Vector3(16, 0, 0), "cuello_0": Vector3(-26, 0, 0), "cuello_1": Vector3(-22, 0, 0), "cabeza": Vector3(34, 0, 0), "mandibula": Vector3(-46, 0, 0), "pata_i0": Vector3(60, 0, 0), "pata_d0": Vector3(60, 0, 0), "pata_i1": Vector3(-50, 0, 0), "pata_d1": Vector3(-50, 0, 0)}],
				[1.45, {"torso": Vector3(0, 60, 0), "cola_0": Vector3(-30, 30, 0), "cola_1": Vector3(0, 30, 0), "cola_2": Vector3(-30, 24, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.6, enrosca], [1.0, golpea], [1.5, enrosca], [1.9, golpea], [2.9, {}]]]
		&"cucharon_cielo": # tres tercios de vuelta con el batidor / vuelca la cabeza y revuelve el piso
			o["attack_a"] = [2.1, [[0.0, {}], [0.6, {"torso": Vector3(0, -50, 0), "brazo_d": Vector3(20, 0, 40), "antebrazo_d": Vector3(-30, 0, 0)}], [1.0, {"torso": Vector3(-12, 30, 0), "brazo_d": Vector3(50, 0, 10), "antebrazo_d": Vector3(20, 0, 0)}], [1.35, {"torso": Vector3(-12, 130, 0), "brazo_d": Vector3(40, 0, 30)}], [1.7, {"torso": Vector3(-8, 230, 0), "brazo_d": Vector3(40, 0, 30)}], [2.1, {"torso": Vector3(0, 360, 0)}]]]
			var caldo := func(s: float) -> Dictionary: return {"torso": Vector3(-30, 24.0 * s, 0), "cabeza": Vector3(-34, 0, 20.0 * s), "brazo_d": Vector3(60, 0, 20.0 * s), "e:hervor": Vector3(1.8, 1.8, 1.8), "e:remolino_0": Vector3(1.4, 1.4, 1.4)}
			o["attack_b"] = [3.1, [[0.0, {}], [0.55, {"torso": Vector3(14, 0, 0), "cabeza": Vector3(14, 0, 0), "brazo_d": Vector3(120, 0, 0), "brazo_i": Vector3(120, 0, 0)}], [1.0, caldo.call(1.0)], [1.45, caldo.call(-1.0)], [1.9, caldo.call(1.0)], [2.4, caldo.call(-0.6)], [3.1, {}]]]
		&"espantacielo": # un brazo y el otro con el mismo envión / brazos al cielo y después en cruz torcida
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"torso": Vector3(0, 70, 0), "zanco": Vector3(0, 0, -8), "cabeza": Vector3(0, -40, 0)}], [1.0, {"torso": Vector3(-6, -70, 0), "zanco": Vector3(-6, 0, 8), "brazo_d": Vector3(0, 0, -20), "retazo_d": Vector3(60, 0, 0), "cabeza": Vector3(0, 40, 0)}], [1.5, {"torso": Vector3(-6, -215, 0), "brazo_i": Vector3(0, 0, 20), "retazo_i": Vector3(60, 0, 0)}], [1.9, {"torso": Vector3(0, -360, 0)}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.6, {"brazo_i": Vector3(0, 0, -60), "brazo_d": Vector3(0, 0, 60), "cabeza": Vector3(26, 0, 0), "sombrero": Vector3(20, 0, 0), "e:cielo": Vector3(1.6, 1.6, 1.6)}], [1.0, {"p:zanco": Vector3(0, -0.04, 0), "torso": Vector3(-14, 0, 0), "brazo_i": Vector3(0, 0, 12), "brazo_d": Vector3(0, 0, -12), "cabeza": Vector3(-20, 0, 0), "sombrero": Vector3(-20, 0, 0), "e:cielo": Vector3(2.2, 2.2, 2.2)}], [1.8, {"torso": Vector3(-8, 45, 0), "percha": Vector3(0, 0, 40), "e:cielo": Vector3(2, 2, 2)}], [2.3, {"torso": Vector3(-8, 45, 0), "percha": Vector3(0, 0, 40)}], [2.9, {}]]]
		&"espiga_granizo": # sacude la cabeza como plumero / se dobla para atrás y suelta el grano
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"tallo_0": Vector3(16, 0, 0), "torso": Vector3(28, 0, 0), "cabeza": Vector3(34, 0, 0)}], [1.0, {"tallo_0": Vector3(-24, 0, 0), "torso": Vector3(-40, 0, 0), "cabeza": Vector3(-50, 0, 0), "brazo_i": Vector3(0, 30, -20), "brazo_d": Vector3(0, -30, 20)}], [1.5, {"tallo_0": Vector3(6, 0, 0), "cabeza": Vector3(10, 0, 24), "p:cadera": Vector3(0, -0.06, 0)}], [1.9, {}]]]
			var suelta := {"tallo_0": Vector3(-10, 0, 0), "torso": Vector3(-20, 0, 0), "cabeza": Vector3(-30, 0, 0), "brazo_i": Vector3(0, 0, 60), "brazo_d": Vector3(0, 0, -60)}
			for k in 5:
				suelta["e:grano_i%d" % k] = Vector3(0.3, 0.3, 0.3)
				suelta["e:grano_d%d" % k] = Vector3(0.3, 0.3, 0.3)
			o["attack_b"] = [3.0, [[0.0, {}], [0.65, {"torso": Vector3(24, 0, 0), "cabeza": Vector3(30, 0, 0), "brazo_i": Vector3(0, 0, -50), "brazo_d": Vector3(0, 0, 50)}], [1.0, suelta], [1.6, {"torso": Vector3(4, 0, 14), "cabeza": Vector3(4, 0, 20), "brazo_i": Vector3(0, 0, 30), "brazo_d": Vector3(0, 0, -30)}], [2.3, {"torso": Vector3(4, 0, -14), "cabeza": Vector3(4, 0, -20)}], [3.0, {}]]]
		&"granero_errante": # abre los portones, muerde y los cierra de un golpe / levanta los postigos y larga
			o["attack_a"] = [2.1, [[0.0, {}], [0.65, {"torso": Vector3(7, 0, 0), "p:torso": Vector3(0, 0, 0.16), "porton_i": Vector3(0, -80, 0), "porton_d": Vector3(0, 80, 0), "ceja_i": Vector3(0, 0, -20), "ceja_d": Vector3(0, 0, 20)}], [1.0, {"torso": Vector3(-9, 0, 0), "p:torso": Vector3(0, -0.04, -0.3), "porton_i": Vector3(0, 34, 0), "porton_d": Vector3(0, -34, 0), "cadena": Vector3(50, 0, 0)}], [1.6, {"porton_i": Vector3(0, -110, 0), "porton_d": Vector3(0, 110, 0), "ventila": Vector3(10, 0, 0)}], [2.1, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.6, {"torso": Vector3(8, 0, 0), "postigo_i": Vector3(0, 0, -60), "postigo_d": Vector3(0, 0, 60)}], [1.0, {"torso": Vector3(-6, 0, 0), "porton_i": Vector3(0, -90, 0), "porton_d": Vector3(0, 90, 0), "e:lluvia_0": Vector3(1.5, 1.3, 2.6), "postigo_i": Vector3(0, 0, -90), "postigo_d": Vector3(0, 0, 90)}], [1.8, {"torso": Vector3(-6, 0, 5), "porton_i": Vector3(0, -60, 0), "porton_d": Vector3(0, 60, 0), "e:lluvia_0": Vector3(1.3, 1.6, 2.2), "p:gorro": Vector3(0, 0.14, 0)}], [2.9, {}]]]
		&"lima_rodante": # toma envión y pasa rodando / gira como trompo y larga la cáscara
			hit = "eje"
			o["attack_a"] = [2.0, [[0.0, {}], [0.55, {"p:eje": Vector3(0, 0, 0.25), "torso": Vector3(50, 0, 0)}], [0.8, {"p:eje": Vector3(0, 0.12, -0.3), "torso": Vector3(-80, 0, 0)}], [1.0, {"p:eje": Vector3(0, 0, -0.7), "torso": Vector3(-200, 0, 0)}], [1.35, {"p:eje": Vector3(0, 0, -0.7), "eje": Vector3(0, 0, 14), "torso": Vector3(-240, 0, 0)}], [1.6, {"p:eje": Vector3(0, 0.08, -0.2), "torso": Vector3(-300, 0, 0)}], [2.0, {"torso": Vector3(-360, 0, 0)}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.5, {"p:eje": Vector3(0, 0.25, 0), "eje": Vector3(0, 40, 0)}], [1.0, {"p:eje": Vector3(0, 0.4, 0), "eje": Vector3(0, -80, 14), "e:pulpa": Vector3(1.15, 1.15, 1.6), "hoja_i": Vector3(0, 0, 30), "hoja_d": Vector3(0, 0, 30)}], [1.5, {"p:eje": Vector3(0, 0.36, 0), "eje": Vector3(0, -200, -10), "e:pulpa": Vector3(1.1, 1.1, 1.4)}], [2.1, {"p:eje": Vector3(0, -0.03, 0), "eje": Vector3(0, -300, 0)}], [2.9, {"eje": Vector3(0, -360, 0)}]]]
		&"nube_semilla": # las raicitas tiran dos latigazos / la nube empuja, el brote crece y se abre
			var tantea := {"torso": Vector3(40, 0, 0), "p:torso": Vector3(0, -0.15, -0.35)}
			for k in 4:
				tantea["raicita_%d" % k] = Vector3(30, 0, 0)
				tantea["e:raicita_%d" % k] = Vector3(1, 1.7, 1)
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"torso": Vector3(-30, 0, 0), "p:torso": Vector3(0, 0.2, 0.2)}], [1.0, tantea], [1.3, {"torso": Vector3(-10, 20, 0), "p:torso": Vector3(0, 0.1, 0)}], [1.6, tantea], [1.9, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.6, {"e:nube_0": Vector3(0.7, 0.7, 0.7), "e:brote": Vector3(0.7, 0.6, 0.7), "p:torso": Vector3(0, -0.15, 0), "cotiledon_i": Vector3(0, 0, -50), "cotiledon_d": Vector3(0, 0, 50)}], [1.0, {"p:torso": Vector3(0, 0.3, 0), "e:nube_0": Vector3(1.3, 1.3, 1.3), "p:corcho": Vector3(0, 0.08, 0), "e:brote": Vector3(1.5, 1.9, 1.5), "cotiledon_i": Vector3(0, 0, 24), "cotiledon_d": Vector3(0, 0, -24)}], [1.7, {"p:torso": Vector3(0, 0.24, 0), "torso": Vector3(-14, 0, 0), "e:brote": Vector3(1.7, 2.1, 1.7), "cotiledon_i": Vector3(0, 0, 40), "cotiledon_d": Vector3(0, 0, -40)}], [2.7, {}]]]
		&"oruga_siete": # tres bocados que avanzan / se levanta y enciende los siete soles
			var bocado := func(z: float) -> Dictionary: return {"p:anillo_3": Vector3(0, 0, z), "anillo_1": Vector3(-18, 0, 0), "torso": Vector3(-20, 0, 0), "cabeza": Vector3(10, 0, 0), "mandibula_i": Vector3(0, 40, 0), "mandibula_d": Vector3(0, -40, 0)}
			o["attack_a"] = [2.0, [[0.0, {}], [0.6, {"anillo_2": Vector3(14, 0, 0), "anillo_1": Vector3(20, 0, 0), "torso": Vector3(16, 0, 0), "mandibula_i": Vector3(0, -40, 0), "mandibula_d": Vector3(0, 40, 0)}], [1.0, bocado.call(-0.1)], [1.14, {"p:anillo_3": Vector3(0, 0.04, -0.2), "anillo_1": Vector3(10, 0, 0)}], [1.28, bocado.call(-0.3)], [1.42, {"p:anillo_3": Vector3(0, 0.04, -0.4), "anillo_1": Vector3(10, 0, 0)}], [1.56, bocado.call(-0.5)], [2.0, {}]]]
			var alza := {"anillo_2": Vector3(20, 0, 0), "anillo_1": Vector3(26, 0, 0), "torso": Vector3(16, 0, 0), "cabeza": Vector3(20, 0, 0)}
			var arde := {"anillo_2": Vector3(12, 0, 0), "anillo_1": Vector3(14, 0, 0), "cabeza": Vector3(-20, 0, 0), "mandibula_i": Vector3(0, -40, 0), "mandibula_d": Vector3(0, 40, 0)}
			var fijos := {"anillo_2": Vector3(14, 0, 0), "anillo_1": Vector3(20, 0, 0)}
			for k in 7:
				alza["e:sol_%d" % k] = Vector3(1.3, 1.3, 1.3) if k > 3 else Vector3.ONE
				arde["e:sol_%d" % k] = Vector3(1.7, 2.4, 1.7)
				fijos["e:sol_%d" % k] = Vector3(1.4, 1.8, 1.4)
			o["attack_b"] = [3.4, [[0.0, {}], [0.6, alza], [1.0, arde], [2.2, fijos], [2.8, arde], [3.4, {}]]]
		&"pararrayos_tuerto": # una pica y la otra, cruzadas / llama al rayo con la aguja y clava la tierra
			o["attack_a"] = [1.7, [[0.0, {}], [0.6, {"torso": Vector3(8, 0, 0), "brazo_i": Vector3(-40, 0, -20), "brazo_d": Vector3(-40, 0, 20), "antebrazo_i": Vector3(40, 0, 0), "antebrazo_d": Vector3(40, 0, 0)}], [1.0, {"torso": Vector3(-20, -30, 0), "brazo_i": Vector3(70, 0, 50), "antebrazo_i": Vector3(-30, 0, 0), "brazo_d": Vector3(-20, 0, 20)}], [1.3, {"torso": Vector3(-20, 30, 0), "brazo_d": Vector3(70, 0, -50), "antebrazo_d": Vector3(-30, 0, 0), "brazo_i": Vector3(10, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [3.1, [[0.0, {}], [0.6, {"brazo_i": Vector3(120, 0, -20), "brazo_d": Vector3(120, 0, 20), "cabeza": Vector3(14, 0, 0), "e:chispa_bola": Vector3(2, 2, 2)}], [1.0, {"brazo_i": Vector3(140, 0, -10), "brazo_d": Vector3(140, 0, 10), "e:chispa_bola": Vector3(3, 3, 3), "p:cadera": Vector3(0, 0.05, 0)}], [2.2, {"brazo_i": Vector3(150, 0, 0), "brazo_d": Vector3(150, 0, 0), "e:chispa_bola": Vector3(3.6, 3.6, 3.6)}], [2.6, {"torso": Vector3(-24, 0, 0), "brazo_i": Vector3(30, 0, 0), "brazo_d": Vector3(30, 0, 0), "bajada_0": Vector3(-20, 0, 0), "e:chispa_bola": Vector3(0.5, 0.5, 0.5)}], [3.1, {}]]]
		&"pistilo_electrico": # los pétalos barren y se cierran / se abre del todo y los estambres se estiran
			var abre := {"torso": Vector3(-10, 80, 0), "cabeza": Vector3(30, 0, 0)}
			var cierra := {"torso": Vector3(-34, 0, 0), "cabeza": Vector3(-20, 0, 0)}
			var florece := {"torso": Vector3(16, 0, 0), "cabeza": Vector3(34, 0, 0), "e:corazon": Vector3(1.3, 1.6, 1.3)}
			var brilla := {"torso": Vector3(20, 0, 0), "cabeza": Vector3(34, 0, 0), "e:corazon": Vector3(1.3, 1.6, 1.3)}
			for k in 5:
				abre["lamina_%d" % k] = Vector3(-40, 0, 0)
				cierra["lamina_%d" % k] = Vector3(60, 0, 0)
				florece["lamina_%d" % k] = Vector3(-54, 0, 0)
				brilla["lamina_%d" % k] = Vector3(10, 0, 0)
			for k in 3:
				florece["e:estambre_%d" % k] = Vector3(1.4, 1.8, 1.4)
				brilla["e:estambre_%d" % k] = Vector3(1.6, 2.1, 1.6)
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"torso": Vector3(20, -60, 0), "bulbo": Vector3(0, 0, 6)}], [1.0, abre], [1.5, cierra], [1.9, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, cierra], [1.0, florece], [1.7, brilla], [2.2, florece], [2.8, {}]]]
		&"poste_raices": # se deja caer entero / hunde las raíces y tironea por abajo de la tierra
			var tumba := {"tronco": Vector3(-50, 0, 0), "torso": Vector3(-36, 0, 0), "cable_i": Vector3(60, 0, 0), "cable_d": Vector3(60, 0, 0), "follaje": Vector3(-30, 0, 0)}
			var ladea: Dictionary = tumba.duplicate()
			ladea["cruceta"] = Vector3(0, 0, 16)
			var hunde := {"p:cepa": Vector3(0, -0.12, 0), "tronco": Vector3(-6, 0, 0)}
			var tironea := {"p:cepa": Vector3(0, -0.02, 0), "tronco": Vector3(10, 0, 0), "torso": Vector3(8, 0, 0), "e:borne_i": Vector3(2, 2, 2), "e:borne_d": Vector3(2, 2, 2)}
			for k in 6:
				hunde["raigon_%d" % k] = Vector3(-22, 0, 0)
				tironea["raigon_%d" % k] = Vector3(16, 0, 0)
				tironea["raicilla_%d" % k] = Vector3(-14, 0, 0)
			o["attack_a"] = [2.2, [[0.0, {}], [0.75, {"tronco": Vector3(12, 0, 0), "torso": Vector3(10, 0, 0), "cable_i": Vector3(-20, 0, 0), "cable_d": Vector3(-20, 0, 0)}], [1.0, tumba], [1.4, ladea], [2.2, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.6, {"tronco": Vector3(5, 0, 0), "cable_i": Vector3(0, 0, -30), "cable_d": Vector3(0, 0, 30)}], [1.0, hunde], [1.6, tironea], [2.0, hunde], [2.4, tironea], [2.9, {}]]]
		&"rabanito_rayo": # cabezazo y sacudida de hojas / aspira hondo y estornuda para adelante
			var eriza := {"torso": Vector3(20, 0, 0), "e:torso": Vector3(1.18, 1.12, 1.18), "e:trueno": Vector3(2, 2, 2)}
			var estornuda := {"torso": Vector3(-44, 0, 0), "e:torso": Vector3(0.9, 1.0, 0.95), "p:cadera": Vector3(0, -0.02, 0.1), "brazo_i": Vector3(-60, 0, 0), "brazo_d": Vector3(-60, 0, 0), "e:boca": Vector3(1.8, 2, 1.2)}
			for k in 5:
				eriza["penca_%d" % k] = Vector3(24, 0, 0)
				estornuda["penca_%d" % k] = Vector3(-50, 0, 0)
			o["attack_a"] = [1.8, [[0.0, {}], [0.55, {"p:cadera": Vector3(0, -0.02, 0.2), "torso": Vector3(24, 0, 0), "brazo_i": Vector3(-40, 0, 0), "brazo_d": Vector3(-40, 0, 0)}], [1.0, {"p:cadera": Vector3(0, 0.12, -0.45), "torso": Vector3(-70, 0, 0), "muslo_i": Vector3(-30, 0, 0), "muslo_d": Vector3(-30, 0, 0)}], [1.25, {"torso": Vector3(0, 60, 0), "cabeza": Vector3(-30, 0, 0)}], [1.5, {"torso": Vector3(0, -60, 0), "cabeza": Vector3(30, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.5, [[0.0, {}], [0.45, {"torso": Vector3(12, 0, 0), "e:torso": Vector3(1.08, 1.05, 1.08)}], [0.85, eriza], [1.0, estornuda], [1.4, estornuda], [2.5, {}]]]
		&"racimo_ojo": # cabecea adelante, izquierda, derecha / se estira y los ojos se abren de a uno
			o["attack_a"] = [2.1, [[0.0, {}], [0.6, {"racimo": Vector3(-34, 0, 0), "p:torso": Vector3(0, 0.06, 0.1)}], [1.0, {"racimo": Vector3(46, 0, 0), "racimo_b": Vector3(20, 0, 0), "torso": Vector3(-8, 0, 0)}], [1.38, {"racimo": Vector3(30, 50, 0), "racimo_b": Vector3(20, 0, 0)}], [1.76, {"racimo": Vector3(30, -50, 0), "racimo_b": Vector3(20, 0, 0)}], [2.1, {}]]]
			var pares: Array = [[0.6, {"p:torso": Vector3(0, 0.12, 0), "racimo": Vector3(10, 0, 0)}]]
			for k in 4:
				var d := {"p:torso": Vector3(0, 0.12, 0), "racimo": Vector3(20, -40.0 + 80.0 * (k % 2), 0), "hoja_i": Vector3(0, 0, -30), "hoja_d": Vector3(0, 0, 30)}
				for j in k + 3:
					d["e:ojo_%d" % j] = Vector3(1.6, 1.6, 1.4)
				pares.append([1.0 + 0.5 * k, d])
			o["attack_b"] = [3.2, [[0.0, {}]] + pares + [[3.2, {}]]]
		&"regadera_noche": # baja la trompa y riega / la levanta y va goteando mientras camina en el lugar
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"torso": Vector3(8, 0, 0), "cuello": Vector3(30, 0, 0), "trompa_0": Vector3(24, 0, 0), "trompa_1": Vector3(24, 0, 0), "oreja_i": Vector3(0, -30, 0), "oreja_d": Vector3(0, 30, 0)}], [1.0, {"torso": Vector3(-14, 0, 0), "cuello": Vector3(-34, 0, 0), "trompa_0": Vector3(-14, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:gotera": Vector3(3, 3, 3)}], [1.4, {"torso": Vector3(-14, 0, 0), "cuello": Vector3(-34, 24, 0), "trompa_1": Vector3(0, 20, 0), "e:gotera": Vector3(3, 3, 3)}], [1.9, {}]]]
			var riega := func(s: float) -> Dictionary: return {"torso": Vector3(-8, 0, 4.0 * s), "cuello": Vector3(10, 34.0 * s, 0), "trompa_0": Vector3(10, 20.0 * s, 0), "cabeza": Vector3(-50, 0, 0), "e:gotera": Vector3(2.4, 3, 2.4), "pata_i0": Vector3(20.0 * s, 0, 0), "pata_d0": Vector3(-20.0 * s, 0, 0)}
			o["attack_b"] = [3.4, [[0.0, {}], [0.6, {"torso": Vector3(8, 0, 0), "cuello": Vector3(34, 0, 0), "trompa_0": Vector3(20, 0, 0), "trompa_1": Vector3(20, 0, 0)}], [1.0, riega.call(1.0)], [1.45, riega.call(-1.0)], [1.9, riega.call(1.0)], [2.35, riega.call(-1.0)], [2.8, {"torso": Vector3(6, 0, 0), "cuello": Vector3(20, 0, 0)}], [3.4, {}]]]
		&"taza_tempestad": # aspira con los brazos abiertos y vuelca / gira la taza entera con el té afuera
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"torso": Vector3(20, 0, 0), "brazo_i": Vector3(0, 0, -70), "brazo_d": Vector3(0, 0, 70), "e:boca": Vector3(1.6, 3, 1)}], [1.0, {"torso": Vector3(-24, 0, 0), "brazo_i": Vector3(50, 0, 30), "brazo_d": Vector3(50, 0, -30), "e:torso": Vector3(1.25, 1.1, 1.25), "e:boca": Vector3(2, 4, 1)}], [1.6, {"taza": Vector3(-24, 0, 0), "torso": Vector3(-34, 0, 0), "brazo_i": Vector3(90, 0, 0), "brazo_d": Vector3(90, 0, 0), "p:plato": Vector3(0, -0.04, 0)}], [1.9, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.55, {"taza": Vector3(0, 60, 0), "brazo_i": Vector3(0, 0, -40), "brazo_d": Vector3(0, 0, 40)}], [1.0, {"taza": Vector3(0, -60, 10), "e:espiral_0": Vector3(1.6, 1.2, 1.6), "brazo_i": Vector3(0, 0, -90), "brazo_d": Vector3(0, 0, 90)}], [1.5, {"taza": Vector3(0, -180, -10), "e:espiral_0": Vector3(1.8, 1.4, 1.8), "brazo_i": Vector3(0, 0, -90), "brazo_d": Vector3(0, 0, 90)}], [2.1, {"taza": Vector3(0, -300, 10), "e:espiral_0": Vector3(1.6, 1.2, 1.6), "torso": Vector3(-20, 0, 0)}], [2.9, {"taza": Vector3(0, -360, 0)}]]]
		&"veleta_loca": # pica de punta y termina de través / el gallo busca los cuatro vientos y las letras lo siguen
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, {"eje": Vector3(20, 0, 0), "cabeza": Vector3(20, 0, 0), "ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40)}], [1.0, {"eje": Vector3(-44, 0, 0), "torso": Vector3(-20, 0, 0), "cabeza": Vector3(-30, 0, 0), "resorte_1": Vector3(-10, 0, 0)}], [1.5, {"eje": Vector3(-20, 0, 0), "torso": Vector3(0, 100, 0), "cruz": Vector3(0, -60, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.1, [[0.0, {}], [0.5, {"p:taco": Vector3(0, 0.25, 0), "torso": Vector3(0, 60, 0), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [1.0, {"torso": Vector3(0, 0, 0), "cruz": Vector3(0, 40, 0), "e:flecha": Vector3(1.15, 1.15, 1.15), "eje": Vector3(-8, 0, 0)}], [1.45, {"torso": Vector3(0, -90, 0), "cruz": Vector3(0, 80, 0), "e:flecha": Vector3(1.15, 1.15, 1.15), "eje": Vector3(0, 0, -8)}], [1.9, {"torso": Vector3(0, -180, 0), "cruz": Vector3(0, 120, 0), "e:flecha": Vector3(1.15, 1.15, 1.15), "eje": Vector3(8, 0, 0)}], [2.35, {"torso": Vector3(0, -270, 0), "cruz": Vector3(0, 60, 0), "e:flecha": Vector3(1.15, 1.15, 1.15), "eje": Vector3(0, 0, 8)}], [3.1, {"torso": Vector3(0, -360, 0)}]]]
	# Al morir: lo que vuela se cae, lo que anda a cuatro patas o rueda queda de costado y lo que anda derecho va de espaldas.
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

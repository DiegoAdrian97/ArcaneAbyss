extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Pozo de los Minutos (Desierto de Cristal): los enseres de una aldea que sacó tiempo en balde.
## Cada minuto que alguien vendió se quedó a vivir en lo que tenía a mano: el asa, el toldo, la jarra, la soga, la moneda.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"adobe": ["revoque", "c99a6a", 0.95, 1.6, 1.0, 0.0], "terracota": ["barro", "b5623a", 0.8, 1.8, 1.0, 0.0],
	"terracota_honda": ["barro", "7a3d26", 0.85, 2.2, 1.0, 0.0], "ocre": ["barro", "d6922e", 0.75, 1.8, 1.0, 0.0],
	"engobe": ["revoque", "f0e2c4", 0.7, 1.6, 1.0, 0.0], "vidriado": ["cera", "1f8f8c", 0.12, 1.4, 1.0, 0.1],
	"vidriado_azul": ["cera", "25509e", 0.12, 1.4, 1.0, 0.1], "loza": ["revoque", "f3efe6", 0.25, 1.2, 1.0, 0.0],
	"arena": ["arena_cristal", "e3c187", 0.95, 2.4, 1.0, 0.0], "piedra": ["roca", "9b8d80", 0.9, 1.8, 1.0, 0.0],
	"piedra_uva": ["marmol_aguja", "6d4a78", 0.35, 1.6, 1.0, 0.0], "piedra_verde": ["marmol_aguja", "8ea36a", 0.4, 1.6, 1.0, 0.0],
	"palo": ["madera_viga", "8a6240", 0.85, 2.0, 1.0, 0.0], "tabla": ["madera_tabla", "a9764a", 0.75, 1.6, 1.0, 0.0],
	"ebano": ["madera_tabla", "3b2519", 0.4, 1.8, 1.0, 0.0], "cana": ["paja", "cfae63", 0.7, 3.0, 1.0, 0.0],
	"mimbre": ["paja", "b98a4a", 0.9, 4.0, 1.0, 0.0], "soga": ["paja", "d8bf8a", 0.95, 6.0, 1.0, 0.0],
	"hoja": ["plumas", "5f7a38", 0.8, 2.0, 1.0, 0.0], "sarmiento": ["corteza", "6b4a30", 0.95, 3.0, 1.0, 0.0],
	"cobre": ["bronce", "b8683a", 0.3, 1.8, 1.0, 0.9], "cobre_verde": ["bronce", "5f9a80", 0.7, 2.0, 1.0, 0.4],
	"laton": ["bronce", "d8ad4e", 0.2, 1.8, 1.0, 0.95], "oro": ["oro", "eabf4a", 0.22, 1.6, 1.0, 1.0],
	"hierro": ["hierro", "3a3b40", 0.5, 2.6, 1.0, 0.8], "acero": ["hierro", "aab2ba", 0.22, 2.6, 1.0, 0.95],
	"rojo": ["tela", "b03426", 0.9, 2.4, 1.0, 0.0], "crudo": ["tela", "eadbb8", 0.95, 2.4, 1.0, 0.0],
	"indigo": ["tela", "2b3f7d", 0.9, 2.4, 1.0, 0.0], "azafran": ["tela", "e09a28", 0.9, 2.4, 1.0, 0.0],
	"vino": ["tela", "6a2038", 0.88, 2.4, 1.0, 0.0], "verde": ["tela", "3d6a56", 0.9, 2.4, 1.0, 0.0],
	"velo": ["tela", "f2ead8", 0.95, 3.0, 0.6, 0.0], "cuero": ["cuero", "8a5534", 0.65, 2.4, 1.0, 0.0],
	"cuero_oscuro": ["cuero", "3d2a20", 0.5, 2.4, 1.0, 0.0], "odre": ["cuero", "6d3b26", 0.4, 1.8, 1.0, 0.0],
	"piel": ["piel_bicho", "a8744e", 0.5, 2.0, 1.0, 0.0], "escama": ["piel_bicho", "6f9478", 0.4, 2.6, 1.0, 0.0],
	"escama_ocre": ["piel_bicho", "c48a46", 0.45, 2.6, 1.0, 0.0], "vientre": ["piel_bicho", "ead6a6", 0.5, 2.4, 1.0, 0.0],
	"quitina": ["piel_bicho", "d6912c", 0.25, 2.4, 1.0, 0.1], "quitina_negra": ["piel_bicho", "2a2220", 0.22, 2.4, 1.0, 0.2],
	"pluma": ["plumas", "a8622a", 0.85, 2.0, 1.0, 0.0], "marfil": ["colmillo", "efe3c6", 0.35, 1.8, 1.0, 0.0],
	"ala": ["membrana", "cfeef0", 0.2, 1.6, 0.5, 0.0], "vidrio": ["cristal", "c8f0ee", 0.05, 1.4, 0.35, 0.0],
	"agua": ["cristal", "3aa6b8", 0.05, 1.4, 0.72, 0.0], "polvo": ["cristal", "4f7fe0", 0.3, 2.4, 0.55, 0.0],
	"hueco": ["roca", "0b0908", 1.0, 1.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe08a", 4.0], "ojo_agua": ["6ffff0", 4.0], "ojo_rojo": ["ff5a34", 3.6], "sol": ["ffb640", 4.2],
	"instante": ["fff2b8", 3.6], "gota": ["58f2e6", 2.8], "azul": ["6f9bff", 3.2], "corona": ["fff0c0", 4.5]}
const POR_AIRE: Array[StringName] = [&"avispa_aljibe", &"polvo_azul"]
const RASTREROS: Array[StringName] = [&"acordeon_duna", &"alacran_grifo", &"alfombra_larga", &"escudilla_tiempo", &"iguana_jarro",
	&"mirlo_ocre", &"torno_solar"]

static var _enseres: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _enseres.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_enseres[especie] = l
	return _enseres[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "pozo_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"abanico_sed": _abanico(l)
		&"acordeon_duna": _acordeon(l)
		&"alacran_grifo": _grifo(l)
		&"alfombra_larga": _alfombra(l)
		&"avispa_aljibe": _avispa(l)
		&"baldista": _balde(l)
		&"cuerda_danza": _cuerda(l)
		&"custodia_siesta": _custodia(l)
		&"escriba_duna": _escriba(l)
		&"escudilla_tiempo": _escudilla(l)
		&"iguana_jarro": _iguana(l)
		&"lagarto_clepsidra": _clepsidra(l)
		&"mirlo_ocre": _mirlo(l)
		&"moneda_ultima": _moneda(l)
		&"pesador_ayer": _pesador(l)
		&"polvo_azul": _polvo(l)
		&"rey_instante": _rey(l)
		&"toldo_plegado": _toldo(l)
		&"torno_solar": _torno(l)
		&"uva_piedra": _racimo(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Un abanico de feria del alto de una persona, parado sobre su clavillo. En el país lleva pintada una boca con la lengua afuera
## y dos odres vacíos que nadie volvió a llenar.
static func _abanico(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.82, 0), NULO, "cono", [0.16, 0.16, 0.2, 16], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "clavillo", "cadera", Vector3(0, 0, -0.12), NULO, "esfera", [0.08], "gota")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.08, 0), Vector3(8, 0, 6), 0.38, 0.06, 0.05, "ebano")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.37, 0), Vector3(-14, 0, -6), 0.34, 0.05, 0.035, "ebano")
	_q(l, "zueco_*", "pierna_*", Vector3(0, -0.34, -0.05), Vector3(6, 0, 0), "caja", [0.13, 0.07, 0.28], "tabla")
	_q(l, "taco_*", "zueco_*", Vector3(0, -0.02, 0.09), NULO, "caja", [0.12, 0.05, 0.05], "ebano")
	_q(l, "abierto", "cadera", Vector3(0, 0.04, 0), Vector3(-6, 0, 0))
	for k in 9:
		_q(l, "varilla_%d" % k, "abierto", Vector3(0, 0, 0.012 * (k - 4)), Vector3(0, 0, 68 - 17 * k), "caja", [0.05, 1.24, 0.022], "ebano" if k % 8 == 0 else "cana", Vector3(0, 0.6, 0))
		_q(l, "borla_%d" % k, "varilla_%d" % k, Vector3(0, 1.24, 0), NULO, "prisma", [0.12, 0.16, 0.03], "laton" if k % 2 == 0 else "gota", Vector3(0, 0.05, 0))
	for k in 8:
		_q(l, "pais_%d" % k, "varilla_%d" % k, Vector3(0, 0.36, -0.002), Vector3(0, 0, -8.5), "prisma", [0.38, 0.86, 0.02], "rojo" if k % 2 == 0 else "crudo", Vector3(0, 0.42, 0), Vector3(180, 0, 0))
	_q(l, "boca", "varilla_4", Vector3(0, 0.6, -0.04), NULO, "esfera", [0.2, 0.16], "hueco", NULO, NULO, Vector3(1, 1, 0.24))
	_q(l, "lengua", "boca", Vector3(0, -0.02, -0.03), Vector3(20, 0, 0), "capsula", [0.06, 0.3], "vino", Vector3(0, -0.12, 0))
	_q(l, "ojo_*", "varilla_4", Vector3(0.17, 0.84, -0.05), Vector3(0, 0, -14), "esfera", [0.07, 0.1], "ojo_agua")
	_q(l, "ceja_*", "ojo_*", Vector3(0, 0.09, -0.01), Vector3(0, 0, 18), "caja", [0.18, 0.03, 0.03], "ebano")
	_q(l, "correa_*", "cadera", Vector3(0.13, 0.02, 0.05), Vector3(0, 0, 12), "cono", [0.014, 0.014, 0.3, 6], "cuero", Vector3(0, -0.15, 0))
	_q(l, "odre_*", "correa_*", Vector3(0, -0.3, 0), NULO, "capsula", [0.075, 0.26], "odre", Vector3(0, -0.1, 0), NULO, Vector3(1, 1, 0.6))
	_aro(l, "abierto", Vector3(0, 1.5, 0), 0.2)


## Dos cajas de caoba con un fuelle en el medio y cuatro patas de camello. La fila de teclas le quedó de dentadura.
static func _acordeon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO)
	_q(l, "anca", "cuerpo", Vector3(0, 0, 0.42), NULO, "caja", [0.66, 0.74, 0.24], "ebano")
	_q(l, "pecho", "cuerpo", Vector3(0, 0, -0.42), NULO, "caja", [0.66, 0.74, 0.24], "ebano")
	for k in 6:
		_q(l, "pliegue_%d" % k, "cuerpo", Vector3(0, 0, -0.27 + 0.108 * k), NULO, "caja", [0.62 if k % 2 == 0 else 0.52, 0.7 if k % 2 == 0 else 0.6, 0.1], "rojo" if k % 2 == 0 else "cuero_oscuro", NULO)
	for k in 5:
		_q(l, "lomo_%d" % k, "cuerpo", Vector3(0, 0.35, -0.22 + 0.108 * k), Vector3(0, 45, 0), "caja", [0.09, 0.05, 0.09], "laton")
	for k in 2:
		var z := "pecho" if k == 0 else "anca"
		_tramo(l, "pata_*%d" % k, z, Vector3(0.24, -0.32, 0), Vector3(6 - 12 * k, 0, 4), 0.2, 0.09, 0.06, "cuero")
		_q(l, "pezuna_*%d" % k, "pata_*%d" % k, Vector3(0, -0.23, -0.03), Vector3(-6 + 12 * k, 0, -4), "caja", [0.17, 0.12, 0.22], "cuero_oscuro")
		_q(l, "esquina_*%d" % k, z, Vector3(0.31, 0.35, -0.1 if k == 0 else 0.1), NULO, "esfera", [0.055], "laton")
	_q(l, "teclado", "pecho", Vector3(0, -0.12, -0.13), Vector3(-10, 0, 0), "caja", [0.58, 0.24, 0.05], "ebano")
	for k in 7:
		_q(l, "tecla_%d" % k, "teclado", Vector3(-0.234 + 0.078 * k, 0.02, -0.03), Vector3(6, 0, 0), "caja", [0.068, 0.2, 0.04], "marfil", Vector3(0, -0.05, 0))
	for k in 5:
		_q(l, "sostenida_%d" % k, "teclado", Vector3(-0.195 + 0.078 * (k + (1 if k > 1 else 0)), 0.07, -0.055), NULO, "caja", [0.036, 0.11, 0.04], "hueco")
	_q(l, "ojo_*", "pecho", Vector3(0.17, 0.2, -0.13), NULO, "cono", [0.085, 0.085, 0.05, 16], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.03), NULO, "esfera", [0.05], "ojo")
	_q(l, "rejilla", "pecho", Vector3(0, 0.2, -0.125), NULO, "caja", [0.14, 0.2, 0.03], "laton")
	_q(l, "correa_*", "anca", Vector3(0.2, 0.37, 0.02), NULO, "toro", [0.13, 0.17], "cuero", NULO, Vector3(90, 0, 0))
	_q(l, "cola", "anca", Vector3(0, 0.12, 0.12), Vector3(-34, 0, 0), "cono", [0.03, 0.016, 0.42, 7], "cuero", Vector3(0, -0.21, 0))
	_q(l, "borla", "cola", Vector3(0, -0.44, 0), NULO, "cono", [0.06, 0.02, 0.14, 8], "azafran")
	_q(l, "montura", "cuerpo", Vector3(0, 0.37, 0.42), Vector3(6, 0, 0), "caja", [0.5, 0.05, 0.3], "azafran")
	_aro(l, "pecho", Vector3(0, 0.58, 0), 0.2)


## Alacrán de fontanero: el caparazón es una llave de paso, las pinzas son dos llaves inglesas y la cola, un caño que gotea.
static func _grifo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.42, 0), NULO, "esfera", [0.34, 0.36], "cobre", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "brida_0", "cuerpo", Vector3(0, 0, -0.34), NULO, "cono", [0.25, 0.25, 0.07, 18], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "brida_1", "cuerpo", Vector3(0, 0, 0.36), NULO, "cono", [0.23, 0.23, 0.07, 18], "laton", NULO, Vector3(90, 0, 0))
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "tuerca_%d" % k, "brida_0", Vector3(cos(a) * 0.19, sin(a) * 0.19, -0.045), NULO, "cono", [0.032, 0.032, 0.04, 6], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "vastago", "cuerpo", Vector3(0, 0.16, 0), NULO, "cono", [0.07, 0.05, 0.2, 10], "laton", Vector3(0, 0.08, 0))
	_q(l, "volante", "vastago", Vector3(0, 0.2, 0), NULO, "toro", [0.17, 0.22], "rojo")
	for k in 3:
		_q(l, "rayo_%d" % k, "volante", NULO, Vector3(0, 60 * k, 0), "caja", [0.38, 0.03, 0.04], "rojo")
	_q(l, "cabeza", "brida_0", Vector3(0, -0.02, -0.05), Vector3(-6, 0, 0), "cono", [0.17, 0.1, 0.2, 12], "cobre_verde", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.07, -0.13), NULO, "esfera", [0.04], "ojo_agua")
	_q(l, "quelicero_*", "cabeza", Vector3(0.05, -0.03, -0.17), Vector3(12, 8, 0), "cono", [0.03, 0.008, 0.12, 6], "acero", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.26, 0.0, -0.22 + 0.22 * k), Vector3(8 - 8 * k, 0, 112), 0.3, 0.045, 0.035, "cobre")
		_tramo(l, "tibia_*%d" % k, "pata_*%d" % k, Vector3(0, -0.29, 0), Vector3(0, 0, -100), 0.53, 0.035, 0.012, "hierro")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.2, 0.0, -0.34), Vector3(70, 0, 40), 0.34, 0.05, 0.045, "cobre")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.33, 0), Vector3(10, 0, -62), 0.26, 0.05, 0.05, "hierro")
	_q(l, "llave_*", "antebrazo_*", Vector3(0, -0.28, 0), NULO, "caja", [0.2, 0.12, 0.08], "acero")
	_q(l, "quijada_*", "llave_*", Vector3(0.075, -0.05, 0), NULO, "caja", [0.05, 0.2, 0.07], "acero", Vector3(0, -0.08, 0))
	_q(l, "moleta_*", "llave_*", Vector3(-0.07, -0.05, 0), Vector3(0, 0, 8), "caja", [0.05, 0.16, 0.07], "rojo", Vector3(0, -0.06, 0))
	_tramo(l, "cola_0", "brida_1", Vector3(0, 0.04, 0.02), Vector3(-116, 0, 0), 0.36, 0.09, 0.08, "cobre")
	_tramo(l, "cola_1", "cola_0", Vector3(0, -0.35, 0), Vector3(-44, 0, 0), 0.34, 0.08, 0.075, "cobre_verde")
	_tramo(l, "cola_2", "cola_1", Vector3(0, -0.33, 0), Vector3(-44, 0, 0), 0.34, 0.075, 0.07, "cobre")
	_tramo(l, "cola_3", "cola_2", Vector3(0, -0.33, 0), Vector3(-50, 0, 0), 0.32, 0.07, 0.065, "cobre_verde")
	for k in 3:
		_q(l, "codo_%d" % k, "cola_%d" % (k + 1), NULO, NULO, "esfera", [0.1], "laton")
	_q(l, "canilla", "cola_3", Vector3(0, -0.34, 0), Vector3(-60, 0, 0), "cono", [0.06, 0.09, 0.2, 10], "laton", Vector3(0, -0.06, 0))
	_q(l, "palanca", "canilla", Vector3(0, 0.02, 0.08), Vector3(30, 0, 0), "caja", [0.2, 0.035, 0.05], "rojo")
	_q(l, "gota", "canilla", Vector3(0, -0.22, 0), NULO, "esfera", [0.05, 0.15], "gota")
	_aro(l, "vastago", Vector3(0, 0.36, 0), 0.18)


## Una alfombra de caravana que se cansó de que la pisen: anda erguida como una cobra, con el rollo de cabeza, y nadie le vio la otra punta.
static func _alfombra(l: Array) -> void:
	_q(l, "tramo_0", "raiz", Vector3(0, 0.09, -0.1), Vector3(-20, 0, 0), "caja", [0.84, 0.05, 0.5], "vino", Vector3(0, 0, 0.2))
	_q(l, "tramo_1", "tramo_0", Vector3(0, 0, 0.42), Vector3(34, 0, 0), "caja", [0.84, 0.05, 0.42], "vino", Vector3(0, 0, 0.18))
	_q(l, "tramo_2", "tramo_1", Vector3(0, 0, 0.36), Vector3(-26, 0, 0), "caja", [0.84, 0.05, 0.42], "vino", Vector3(0, 0, 0.18))
	_q(l, "tramo_3", "tramo_2", Vector3(0, 0, 0.36), Vector3(24, 0, 0), "caja", [0.84, 0.05, 0.4], "vino", Vector3(0, 0, 0.17))
	_q(l, "cuello_0", "tramo_0", Vector3(0, 0, -0.02), Vector3(4, 0, 0), "caja", [0.86, 0.5, 0.05], "vino", Vector3(0, 0.22, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.44, 0), Vector3(22, 0, 0), "caja", [0.94, 0.46, 0.05], "vino", Vector3(0, 0.2, 0))
	_q(l, "cuello_2", "cuello_1", Vector3(0, 0.4, 0), Vector3(-16, 0, 0), "caja", [0.98, 0.42, 0.05], "vino", Vector3(0, 0.18, 0))
	for k in 4:
		_q(l, "guarda_*%d" % k, "tramo_%d" % k, Vector3(0.37, 0.03, 0.18), NULO, "caja", [0.07, 0.02, 0.36], "azafran")
		_q(l, "rombo_%d" % k, "tramo_%d" % k, Vector3(0, 0.03, 0.18), Vector3(0, 45, 0), "caja", [0.2, 0.02, 0.2], "indigo" if k % 2 == 0 else "azafran")
	for k in 3:
		_q(l, "orla_*%d" % k, "cuello_%d" % k, Vector3(0.38 + 0.03 * k, 0.2, -0.03), NULO, "caja", [0.07, 0.38, 0.02], "azafran")
		_q(l, "medallon_%d" % k, "cuello_%d" % k, Vector3(0, 0.2, -0.03), Vector3(0, 0, 45), "caja", [0.24, 0.24, 0.02], "indigo" if k % 2 == 1 else "crudo")
	_q(l, "rollo", "cuello_2", Vector3(0, 0.4, -0.12), NULO, "cono", [0.2, 0.2, 1.0, 18], "vino", NULO, Vector3(0, 0, 90))
	_q(l, "espiral_*", "rollo", Vector3(0.5, 0, 0), NULO, "toro", [0.08, 0.14], "azafran", NULO, Vector3(0, 0, 90))
	_q(l, "canto_*", "rollo", Vector3(0.5, 0, 0), NULO, "esfera", [0.07], "crudo")
	_q(l, "ojo_*", "rollo", Vector3(0.18, 0.04, -0.18), Vector3(0, 0, -12), "esfera", [0.06, 0.09], "ojo")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.05, 0), NULO, "caja", [0.17, 0.05, 0.09], "azafran")
	for k in 6:
		_q(l, "fleco_%d" % k, "rollo", Vector3(-0.375 + 0.15 * k, -0.15, -0.12), Vector3(8, 0, 0), "cono", [0.012, 0.028, 0.24, 6], "crudo", Vector3(0, -0.11, 0))
	for k in 5:
		_q(l, "cabo_%d" % k, "tramo_3", Vector3(-0.32 + 0.16 * k, 0, 0.36), Vector3(-74, 0, 0), "cono", [0.012, 0.03, 0.2, 6], "crudo", Vector3(0, -0.08, 0))
	_q(l, "cascabel_*", "rollo", Vector3(0.44, -0.2, -0.04), NULO, "esfera", [0.055], "laton")
	_aro(l, "rollo", Vector3(0, 0.36, 0), 0.2)


## Avispa de aljibe: el abdomen es un cántaro lleno y el aguijón, el pico por donde lo cobra. Con las patas de adelante lleva el baldecito.
static func _avispa(l: Array) -> void:
	_q(l, "torax", "raiz", Vector3(0, 1.5, 0), Vector3(-8, 0, 0), "esfera", [0.2, 0.36], "quitina_negra", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "gorguera", "torax", Vector3(0, 0.02, -0.15), NULO, "toro", [0.11, 0.2], "quitina", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "torax", Vector3(0, 0.04, -0.28), Vector3(10, 0, 0), "esfera", [0.15, 0.26], "quitina", NULO, NULO, Vector3(1.1, 1, 0.85))
	_q(l, "ojo_*", "cabeza", Vector3(0.11, 0.05, -0.06), Vector3(0, 0, -14), "esfera", [0.075, 0.19], "ojo_agua")
	_q(l, "mandibula_*", "cabeza", Vector3(0.05, -0.1, -0.09), Vector3(24, 0, -14), "cono", [0.008, 0.03, 0.13, 6], "quitina_negra", Vector3(0, -0.05, 0))
	_tramo(l, "antena_*", "cabeza", Vector3(0.06, 0.1, -0.06), Vector3(120, 0, 26), 0.3, 0.016, 0.01, "quitina_negra")
	_q(l, "nudo_*", "antena_*", Vector3(0, -0.3, 0), NULO, "esfera", [0.028], "laton")
	_q(l, "peciolo", "torax", Vector3(0, -0.02, 0.2), Vector3(24, 0, 0), "cono", [0.05, 0.07, 0.16, 8], "quitina_negra", Vector3(0, 0, 0.06), Vector3(90, 0, 0))
	_q(l, "cantaro", "peciolo", Vector3(0, 0, 0.12), Vector3(26, 0, 0), "cono", [0.11, 0.25, 0.22, 18], "terracota", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "panza", "cantaro", Vector3(0, 0, 0.32), NULO, "esfera", [0.27, 0.54], "terracota")
	_q(l, "banda_0", "cantaro", Vector3(0, 0, 0.2), NULO, "toro", [0.22, 0.27], "quitina_negra", NULO, Vector3(90, 0, 0))
	_q(l, "banda_1", "cantaro", Vector3(0, 0, 0.34), NULO, "toro", [0.24, 0.29], "vidriado", NULO, Vector3(90, 0, 0))
	_q(l, "banda_2", "cantaro", Vector3(0, 0, 0.47), NULO, "toro", [0.2, 0.25], "quitina_negra", NULO, Vector3(90, 0, 0))
	_q(l, "asa_*", "cantaro", Vector3(0.24, 0, 0.26), NULO, "toro", [0.07, 0.11], "terracota_honda", NULO, Vector3(0, 0, 0))
	_q(l, "pico", "cantaro", Vector3(0, 0, 0.56), NULO, "cono", [0.09, 0.04, 0.16, 10], "laton", Vector3(0, 0, 0.06), Vector3(90, 0, 0))
	_q(l, "aguijon", "pico", Vector3(0, 0, 0.13), NULO, "cono", [0.032, 0.003, 0.3, 8], "acero", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "gota", "aguijon", Vector3(0, -0.02, 0.27), NULO, "esfera", [0.034, 0.09], "gota")
	for k in 2:
		_q(l, "ala_*%d" % k, "torax", Vector3(0.1, 0.15, -0.04 + 0.14 * k), Vector3(0, -8 - 26 * k, 14), "esfera", [0.42 - 0.1 * k, 0.03], "ala", Vector3(0.4 - 0.1 * k, 0, 0), NULO, Vector3(1, 1, 0.36))
		_q(l, "nervio_*%d" % k, "ala_*%d" % k, Vector3(0.36 - 0.1 * k, 0.005, -0.06), Vector3(0, 6, 0), "caja", [0.68 - 0.2 * k, 0.02, 0.02], "quitina_negra")
	_q(l, "bolsa_*", "ala_*0", Vector3(0.52, -0.01, 0.02), NULO, "esfera", [0.1, 0.08], "agua")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "torax", Vector3(0.11, -0.12, -0.12 + 0.12 * k), Vector3(44 - 40 * k, 0, 26), 0.26, 0.026, 0.02, "quitina")
		_tramo(l, "tarso_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-20 + 4 * k, 0, -44 if k == 0 else -14), 0.26, 0.018, 0.008, "quitina_negra")
	_q(l, "argolla", "torax", Vector3(0, -0.5, -0.3), Vector3(8, 0, 0), "toro", [0.1, 0.125], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "baldecito", "argolla", Vector3(0, -0.02, 0), NULO, "cono", [0.08, 0.12, 0.18, 12], "tabla", Vector3(0, -0.11, 0))
	_q(l, "fleje", "baldecito", Vector3(0, -0.1, 0), NULO, "toro", [0.085, 0.115], "hierro")
	_aro(l, "cabeza", Vector3(0, 0.34, 0), 0.13)


## El balde que bajó por agua y volvió por cuenta propia: camina con la carga encima, el asa alzada como cornamenta y dos sogas por brazos.
static func _balde(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.6, 0), NULO, "cono", [0.34, 0.36, 0.1, 18], "ebano")
	_tramo(l, "muslo_*", "cadera", Vector3(0.17, -0.04, 0), Vector3(4, 0, 6), 0.26, 0.1, 0.08, "palo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.25, 0), Vector3(-6, 0, -6), 0.24, 0.085, 0.07, "soga")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.25, -0.05), Vector3(2, 0, 0), "caja", [0.19, 0.11, 0.3], "cuero_oscuro")
	_q(l, "tina", "cadera", Vector3(0, 0.04, 0), Vector3(-4, 0, 0), "cono", [0.33, 0.44, 0.84, 20], "tabla", Vector3(0, 0.42, 0))
	for k in 10:
		var a := TAU * k / 10.0
		_q(l, "duela_%d" % k, "tina", Vector3(sin(a) * 0.39, 0.44, cos(a) * 0.39), Vector3(7.5 * cos(a), rad_to_deg(a), 0), "caja", [0.13, 0.9 if k % 3 == 0 else 0.84, 0.05], "palo" if k % 2 == 0 else "tabla")
	_q(l, "zuncho_0", "tina", Vector3(0, 0.16, 0), NULO, "toro", [0.35, 0.41], "hierro")
	_q(l, "zuncho_1", "tina", Vector3(0, 0.66, 0), NULO, "toro", [0.41, 0.47], "hierro")
	_q(l, "agua", "tina", Vector3(0, 0.8, 0), NULO, "cono", [0.41, 0.41, 0.06, 20], "agua")
	_q(l, "onda", "agua", Vector3(0, 0.035, 0), NULO, "toro", [0.2, 0.24], "gota")
	_q(l, "ojal_*", "tina", Vector3(0.44, 0.78, 0), NULO, "cono", [0.08, 0.08, 0.07, 12], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "asa_*", "ojal_*", Vector3(0.02, 0, 0), Vector3(0, 0, 14), "cono", [0.04, 0.034, 0.5, 10], "hierro", Vector3(0, 0.25, 0))
	_q(l, "curva_*", "asa_*", Vector3(0, 0.49, 0), Vector3(0, 0, 62), "cono", [0.034, 0.032, 0.52, 10], "hierro", Vector3(0, 0.25, 0))
	_q(l, "agarre", "tina", Vector3(0, 1.42, 0), NULO, "cono", [0.06, 0.06, 0.36, 12], "palo", NULO, Vector3(0, 0, 90))
	_q(l, "panuelo", "agarre", Vector3(0.05, -0.04, -0.03), Vector3(6, 0, 8), "prisma", [0.18, 0.3, 0.02], "rojo", Vector3(0, -0.13, 0), Vector3(180, 0, 0))
	_q(l, "ojo_*", "tina", Vector3(0.15, 0.5, -0.4), NULO, "esfera", [0.07, 0.1], "ojo_agua")
	_q(l, "ceja_*", "ojo_*", Vector3(0, 0.08, -0.01), Vector3(0, 0, -16), "caja", [0.18, 0.05, 0.07], "ebano")
	_q(l, "boca", "tina", Vector3(0, 0.27, -0.37), Vector3(-7, 0, 0), "caja", [0.3, 0.07, 0.05], "hueco")
	_q(l, "chorro", "boca", Vector3(0.08, -0.06, -0.02), NULO, "capsula", [0.022, 0.2], "gota")
	_tramo(l, "brazo_*", "ojal_*", Vector3(0.04, -0.03, 0), Vector3(12, 0, 16), 0.4, 0.05, 0.045, "soga")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.39, 0), Vector3(26, 0, -14), 0.38, 0.048, 0.04, "soga")
	_q(l, "nudo_*", "antebrazo_*", NULO, NULO, "esfera", [0.075], "soga")
	_q(l, "garfio_*", "antebrazo_*", Vector3(0, -0.46, 0), NULO, "toro", [0.07, 0.11], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "punta_*", "garfio_*", Vector3(0, -0.02, -0.09), Vector3(-30, 0, 0), "cono", [0.025, 0.004, 0.16, 7], "acero", Vector3(0, 0.07, 0))
	_aro(l, "agarre", Vector3(0, 0.24, 0), 0.18)


## La soga del pozo, que aprendió la música antes que nadie se la tocara. Sale de su canasto y lleva la flauta atravesada, para que no la usen otros.
static func _cuerda(l: Array) -> void:
	_q(l, "canasto", "raiz", Vector3(0, 0.02, 0), NULO, "cono", [0.36, 0.44, 0.42, 18], "mimbre", Vector3(0, 0.21, 0))
	for k in 3:
		_q(l, "trama_%d" % k, "canasto", Vector3(0, 0.07 + 0.14 * k, 0), NULO, "toro", [0.35 + 0.02 * k, 0.41 + 0.025 * k], "cana" if k % 2 == 0 else "mimbre")
	_q(l, "boca", "canasto", Vector3(0, 0.42, 0), NULO, "cono", [0.4, 0.4, 0.03, 18], "hueco")
	_q(l, "tapa", "canasto", Vector3(0.1, 0.44, 0.36), Vector3(66, 14, 0), "cono", [0.42, 0.36, 0.08, 18], "mimbre", Vector3(0, 0.02, 0.11))
	_q(l, "perilla", "tapa", Vector3(0, 0.1, 0.11), NULO, "esfera", [0.06], "rojo")
	_q(l, "adujada_0", "canasto", Vector3(0, 0.47, 0), Vector3(4, 0, 3), "toro", [0.2, 0.32], "soga")
	_q(l, "adujada_1", "canasto", Vector3(0.02, 0.55, 0.01), Vector3(-5, 0, -4), "toro", [0.14, 0.25], "soga")
	for k in 8:
		_q(l, "vuelta_%d" % k, "canasto" if k == 0 else "vuelta_%d" % (k - 1), Vector3(0, 0.55, 0) if k == 0 else Vector3(0, 0.19, 0), Vector3([-20, 16, 16, 12, -10, -18, -16, -14][k], 0, [10, -14, -10, 8, 14, 6, -8, -6][k]), "capsula", [0.085 - 0.003 * k, 0.32], "soga" if k % 2 == 0 else "cana", Vector3(0, 0.1, 0))
	for k in 3:
		_q(l, "nudo_%d" % k, "vuelta_%d" % (1 + 2 * k), Vector3(0, 0.1, 0), Vector3(20, 0, 16), "toro", [0.05, 0.13], "rojo" if k == 1 else "soga")
	_q(l, "cabeza", "vuelta_7", Vector3(0, 0.24, -0.03), Vector3(14, 0, 0), "esfera", [0.17, 0.26], "soga", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "lazo_0", "cabeza", NULO, Vector3(0, 0, 58), "toro", [0.12, 0.2], "cana")
	_q(l, "lazo_1", "cabeza", NULO, Vector3(0, 0, -58), "toro", [0.12, 0.2], "cana")
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.05, -0.17), NULO, "esfera", [0.042], "ojo")
	for k in 5:
		_q(l, "hebra_%d" % k, "cabeza", Vector3(-0.08 + 0.04 * k, 0.1, 0.06), Vector3(-24 + 5 * k, 0, 30 - 15 * k), "cono", [0.018, 0.004, 0.32, 5], "soga", Vector3(0, 0.14, 0))
	_q(l, "lengua", "cabeza", Vector3(0, -0.05, -0.2), Vector3(20, 0, 0), "caja", [0.03, 0.015, 0.2], "rojo", Vector3(0, 0, -0.08))
	_q(l, "flauta", "vuelta_5", Vector3(0, 0.1, -0.04), Vector3(0, 0, 8), "cono", [0.035, 0.035, 0.86, 10], "cana", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "agujero_%d" % k, "flauta", Vector3(0.06 + 0.08 * k, 0, -0.034), NULO, "esfera", [0.014], "hueco")
	_q(l, "crotalo_*", "flauta", Vector3(0.42, -0.02, 0), Vector3(0, 0, 10), "cono", [0.1, 0.03, 0.05, 14], "laton", Vector3(0, -0.04, 0))
	_aro(l, "cabeza", Vector3(0, 0.36, 0), 0.15)


## La guardia de la siesta: una almohada con brazos bajo su propia sombrilla. Lleva cuatro párpados cerrados y el palo del toldo por alabarda.
static func _custodia(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.6, 0), NULO, "esfera", [0.4, 0.5], "indigo")
	_tramo(l, "muslo_*", "cadera", Vector3(0.2, -0.1, 0), Vector3(4, 0, 5), 0.24, 0.16, 0.13, "crudo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.22, 0), Vector3(-6, 0, -5), 0.22, 0.13, 0.1, "crudo")
	_q(l, "babucha_*", "pierna_*", Vector3(0, -0.22, -0.06), Vector3(2, 0, 0), "capsula", [0.09, 0.36], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "punta_*", "babucha_*", Vector3(0, 0.03, -0.17), Vector3(50, 0, 0), "cono", [0.05, 0.008, 0.16, 8], "rojo", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "faja", "cadera", Vector3(0, 0.14, 0), NULO, "toro", [0.3, 0.42], "azafran")
	_q(l, "llavero", "faja", Vector3(0.26, -0.06, -0.3), Vector3(0, 40, 0), "toro", [0.06, 0.08], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "llave", "llavero", Vector3(0, -0.07, 0), NULO, "caja", [0.03, 0.18, 0.02], "laton", Vector3(0, -0.07, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.16, 0), Vector3(-4, 0, 0), "caja", [0.82, 0.62, 0.5], "crudo", Vector3(0, 0.3, 0))
	_q(l, "costura_*", "torso", Vector3(0.41, 0.3, 0), NULO, "capsula", [0.06, 0.64], "indigo")
	_q(l, "ribete", "torso", Vector3(0, 0.6, 0), NULO, "capsula", [0.07, 0.86], "indigo", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "borla_%d" % k, "torso", Vector3(0.43 * (-1 if k % 2 == 0 else 1), 0.0 if k < 2 else 0.6, 0.12), NULO, "esfera", [0.07], "azafran")
	_q(l, "parche", "torso", Vector3(-0.16, 0.3, -0.26), Vector3(0, 0, 12), "caja", [0.2, 0.2, 0.02], "azafran")
	_q(l, "cabeza", "torso", Vector3(0, 0.66, -0.05), Vector3(8, 0, 0), "esfera", [0.27, 0.46], "piel", Vector3(0, 0.16, 0))
	_q(l, "gorro", "cabeza", Vector3(0, 0.27, 0.03), Vector3(-10, 0, 0), "cono", [0.25, 0.14, 0.2, 14], "indigo", Vector3(0, 0.08, 0))
	_q(l, "caida", "gorro", Vector3(0.08, 0.16, 0.02), Vector3(0, 0, -120), "cono", [0.13, 0.03, 0.4, 10], "indigo", Vector3(0, 0.18, 0))
	_q(l, "pompon", "caida", Vector3(0, 0.4, 0), NULO, "esfera", [0.07], "crudo")
	_q(l, "ojo_*0", "cabeza", Vector3(0.11, 0.18, -0.23), NULO, "esfera", [0.075], "ojo_rojo")
	_q(l, "ojo_*1", "cabeza", Vector3(0.08, 0.31, -0.18), NULO, "esfera", [0.05], "ojo_rojo")
	_q(l, "parpado_*0", "ojo_*0", Vector3(0, 0.02, 0.01), Vector3(0, 0, 0), "esfera", [0.092, 0.17], "piel", Vector3(0, -0.01, -0.012))
	_q(l, "parpado_*1", "ojo_*1", Vector3(0, 0.02, 0.01), Vector3(0, 0, 0), "esfera", [0.065, 0.12], "piel", Vector3(0, -0.01, -0.01))
	_q(l, "pestana_*", "parpado_*0", Vector3(0, -0.02, -0.095), Vector3(0, 0, 8), "caja", [0.15, 0.025, 0.03], "hueco")
	_q(l, "bigote_*", "cabeza", Vector3(0.05, 0.07, -0.25), Vector3(0, 0, 66), "cono", [0.05, 0.01, 0.26, 7], "crudo", Vector3(0, -0.11, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.42, 0.5, 0), Vector3(14, 0, 20), 0.34, 0.13, 0.11, "crudo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.33, 0), Vector3(44, 0, -14), 0.3, 0.1, 0.08, "piel")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.33, 0), NULO, "esfera", [0.1], "piel")
	_q(l, "palo", "mano_d", NULO, Vector3(-54, 0, -24), "cono", [0.035, 0.035, 1.6, 9], "tabla", Vector3(0, 0.16, 0))
	_q(l, "media_luna", "palo", Vector3(0, 0.98, 0), NULO, "toro", [0.17, 0.23], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "hoja", "palo", Vector3(0, 0.92, 0), NULO, "prisma", [0.14, 0.44, 0.03], "acero", Vector3(0, 0.2, 0))
	_q(l, "mastil", "torso", Vector3(0, 0.4, 0.27), Vector3(4, 0, 0), "cono", [0.03, 0.03, 1.3, 8], "palo", Vector3(0, 0.5, 0))
	_q(l, "sombrilla", "mastil", Vector3(0, 1.1, 0), Vector3(-8, 0, 0), "cono", [0.92, 0.06, 0.3, 12], "azafran", Vector3(0, 0.05, 0))
	for k in 6:
		_q(l, "faldon_%d" % k, "sombrilla", Vector3(sin(TAU * k / 6.0) * 0.86, -0.09, cos(TAU * k / 6.0) * 0.86), Vector3(0, 60 * k, 0), "prisma", [0.46, 0.2, 0.02], "rojo", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.62, 0), 0.16)


## Escriba con patas de ibis y pico de cálamo. No pisa: imprime. Cada planta es un sello con la huella de otro.
static func _escriba(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.06, 0), NULO, "cono", [0.17, 0.14, 0.2, 12], "crudo")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.04, 0), Vector3(30, 0, 4), 0.46, 0.07, 0.04, "crudo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.45, 0), Vector3(-52, 0, -4), 0.62, 0.032, 0.026, "cuero_oscuro")
	_q(l, "rodilla_*", "pierna_*", NULO, NULO, "esfera", [0.05], "cuero_oscuro")
	_q(l, "sello_*", "pierna_*", Vector3(0, -0.62, 0), Vector3(22, 0, 0), "caja", [0.15, 0.08, 0.32], "tabla", Vector3(0, -0.01, -0.05))
	_q(l, "suela_*", "sello_*", Vector3(0, -0.05, -0.05), NULO, "capsula", [0.05, 0.28], "indigo", NULO, Vector3(90, 0, 0), Vector3(1, 0.5, 1))
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-22, 0, 0), "esfera", [0.24, 0.56], "crudo", Vector3(0, 0.22, 0), NULO, Vector3(0.9, 1, 1.1))
	_q(l, "chal", "torso", Vector3(0, 0.34, 0), NULO, "cono", [0.29, 0.12, 0.26, 14], "indigo", Vector3(0, 0.02, 0))
	_q(l, "cola", "cadera", Vector3(0, 0.08, 0.12), Vector3(-34, 0, 0), "prisma", [0.34, 0.66, 0.05], "indigo", Vector3(0, -0.28, 0), Vector3(180, 0, 0))
	for k in 3:
		_q(l, "rollo_%d" % k, "torso", Vector3(-0.12 + 0.12 * k, 0.26 + 0.05 * (k % 2), 0.25), Vector3(0, 0, 14 - 14 * k), "cono", [0.055, 0.055, 0.5, 10], "engobe")
		_q(l, "cinta_%d" % k, "rollo_%d" % k, Vector3(0, 0.06, 0), NULO, "toro", [0.045, 0.068], "rojo")
	_tramo(l, "cuello_0", "torso", Vector3(0, 0.44, -0.02), Vector3(196, 0, 0), 0.26, 0.075, 0.06, "crudo")
	_tramo(l, "cuello_1", "cuello_0", Vector3(0, -0.25, 0), Vector3(-34, 0, 0), 0.26, 0.06, 0.05, "crudo")
	_q(l, "cabeza", "cuello_1", Vector3(0, -0.29, 0), Vector3(-130, 0, 0), "esfera", [0.12, 0.2], "crudo", NULO, NULO, Vector3(0.9, 1, 1.2))
	_q(l, "turbante", "cabeza", Vector3(0, 0.07, 0.02), Vector3(-10, 0, 0), "toro", [0.05, 0.15], "indigo")
	_q(l, "joya", "turbante", Vector3(0, 0.03, -0.13), NULO, "esfera", [0.032], "sol")
	_q(l, "ojo_*", "cabeza", Vector3(0.085, 0.01, -0.07), NULO, "esfera", [0.036], "ojo")
	_q(l, "calamo_0", "cabeza", Vector3(0, -0.02, -0.12), Vector3(-10, 0, 0), "cono", [0.04, 0.03, 0.26, 9], "cana", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "calamo_1", "calamo_0", Vector3(0, 0, -0.24), Vector3(-28, 0, 0), "cono", [0.03, 0.022, 0.24, 9], "cana", Vector3(0, 0, -0.11), Vector3(-90, 0, 0))
	_q(l, "calamo_2", "calamo_1", Vector3(0, 0, -0.22), Vector3(-26, 0, 0), "cono", [0.022, 0.003, 0.22, 8], "hueco", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.21, 0.36, 0), Vector3(34, 0, 14), 0.32, 0.055, 0.045, "indigo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(60, 0, -24), 0.3, 0.032, 0.026, "cuero_oscuro")
	for k in 3:
		_q(l, "dedo_*%d" % k, "antebrazo_*", Vector3(-0.02 + 0.02 * k, -0.29, 0), Vector3(10, 0, -16 + 16 * k), "cono", [0.004, 0.012, 0.14, 5], "cuero_oscuro", Vector3(0, -0.06, 0))
	_q(l, "bandeja", "antebrazo_i", Vector3(0.12, -0.32, -0.02), Vector3(-70, 0, 0), "caja", [0.44, 0.04, 0.32], "tabla")
	_q(l, "arena", "bandeja", Vector3(0, 0.03, 0), NULO, "caja", [0.38, 0.03, 0.26], "arena")
	_q(l, "huella_0", "bandeja", Vector3(-0.08, 0.045, 0.04), Vector3(0, 12, 0), "caja", [0.05, 0.012, 0.12], "gota")
	_q(l, "huella_1", "bandeja", Vector3(0.07, 0.045, -0.04), Vector3(0, 12, 0), "caja", [0.05, 0.012, 0.12], "gota")
	_aro(l, "cabeza", Vector3(0, 0.3, 0), 0.13)


## Una mesa ratona que sale corriendo a recibir la escudilla. Los pedazos flotan en el segundo anterior a la caída.
static func _escudilla(l: Array) -> void:
	_q(l, "mesa", "raiz", Vector3(0, 0.56, 0), NULO, "cono", [0.5, 0.5, 0.06, 22], "tabla")
	_q(l, "canto", "mesa", NULO, NULO, "toro", [0.46, 0.55], "ebano")
	_q(l, "alma", "mesa", Vector3(0, -0.08, 0), NULO, "cono", [0.3, 0.38, 0.12, 14], "ebano")
	_q(l, "mantel", "mesa", Vector3(0, 0.035, 0), Vector3(0, 45, 0), "caja", [0.62, 0.02, 0.62], "crudo")
	for k in 4:
		_q(l, "pico_%d" % k, "mesa", Vector3(sin(TAU * k / 4.0) * 0.54, 0.02, cos(TAU * k / 4.0) * 0.54), Vector3(0, 90 * k, 0), "prisma", [0.3, 0.2, 0.02], "crudo", Vector3(0, -0.09, 0), Vector3(180, 0, 0))
	_tramo(l, "pata_i0", "mesa", Vector3(-0.3, -0.06, -0.2), Vector3(10, 0, -12), 0.28, 0.06, 0.05, "palo")
	_tramo(l, "pata_d0", "mesa", Vector3(0.3, -0.06, -0.2), Vector3(10, 0, 12), 0.28, 0.06, 0.05, "palo")
	_tramo(l, "pata_x", "mesa", Vector3(0, -0.06, 0.32), Vector3(-14, 0, 0), 0.28, 0.06, 0.05, "palo")
	_tramo(l, "cana_i", "pata_i0", Vector3(0, -0.27, 0), Vector3(-18, 0, 12), 0.25, 0.05, 0.035, "palo")
	_tramo(l, "cana_d", "pata_d0", Vector3(0, -0.27, 0), Vector3(-18, 0, -12), 0.25, 0.05, 0.035, "palo")
	_tramo(l, "cana_x", "pata_x", Vector3(0, -0.27, 0), Vector3(22, 0, 0), 0.25, 0.05, 0.035, "palo")
	_q(l, "taza", "mesa", Vector3(0, 0.05, 0), NULO, "cono", [0.15, 0.13, 0.08, 16], "loza", Vector3(0, 0.03, 0))
	_q(l, "fondo", "taza", Vector3(0, 0.08, 0), NULO, "cono", [0.13, 0.26, 0.14, 16], "loza", Vector3(0, 0.06, 0))
	_q(l, "caldo", "fondo", Vector3(0, 0.13, 0), NULO, "cono", [0.23, 0.23, 0.03, 16], "agua")
	_q(l, "ojo_*", "caldo", Vector3(0.09, 0.05, -0.1), NULO, "esfera", [0.055, 0.12], "ojo_agua")
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_q(l, "casco_%d" % k, "fondo", Vector3(sin(a) * 0.25, 0.15, cos(a) * 0.25), Vector3(0, rad_to_deg(a), 0))
		_q(l, "trozo_%d" % k, "casco_%d" % k, Vector3(0, 0.02 + 0.03 * (k % 3), 0.03), Vector3(28 + 6 * (k % 2), 0, 9 - 18 * (k % 2)), "prisma", [0.27, 0.3 + 0.05 * (k % 3), 0.035], "loza" if k % 2 == 0 else "vidriado_azul", Vector3(0, 0.13, 0), Vector3(0, 0, 0 if k % 2 == 0 else 180))
	for k in 3:
		_q(l, "esquirla_%d" % k, "trozo_%d" % (k * 3), Vector3(0.04, 0.3, 0.02), Vector3(30, 50 * k, 20), "prisma", [0.09, 0.13, 0.025], "loza", Vector3(0, 0.03, 0))
	_q(l, "gota_0", "caldo", Vector3(0.12, 0.05, 0.1), NULO, "esfera", [0.04, 0.12], "gota")
	_q(l, "gota_1", "caldo", Vector3(-0.1, 0.05, 0.12), NULO, "esfera", [0.03, 0.1], "gota")
	_q(l, "cuchara", "fondo", Vector3(0.14, 0.1, 0.12), Vector3(34, 0, -38), "cono", [0.02, 0.016, 0.6, 7], "ebano", Vector3(0, 0.28, 0))
	_q(l, "pala", "cuchara", Vector3(0, 0.62, 0), NULO, "esfera", [0.08, 0.2], "ebano", NULO, NULO, Vector3(1, 1, 0.4))
	_aro(l, "fondo", Vector3(0, 0.62, 0), 0.2)


## Iguana de alfarería: el lomo es una alcuza acostada, la cresta una fila de picos y la cola, jarritos ensartados cada vez más chicos.
static func _iguana(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.46, 0), NULO, "esfera", [0.31, 0.6], "terracota", NULO, NULO, Vector3(1, 0.95, 1.6))
	_q(l, "faja_0", "cuerpo", Vector3(0, 0, -0.18), NULO, "toro", [0.25, 0.31], "engobe", NULO, Vector3(90, 0, 0))
	_q(l, "faja_1", "cuerpo", Vector3(0, 0, 0.18), NULO, "toro", [0.25, 0.31], "vidriado", NULO, Vector3(90, 0, 0))
	_q(l, "asa", "cuerpo", Vector3(0, 0.28, 0.3), Vector3(0, 0, 0), "toro", [0.08, 0.13], "terracota_honda", NULO, Vector3(0, 0, 90))
	for k in 5:
		_q(l, "cresta_%d" % k, "cuerpo", Vector3(0, [0.22, 0.26, 0.28, 0.27, 0.24][k], -0.32 + 0.12 * k), Vector3(-22 + 10 * k, 0, 0), "cono", [0.06, 0.03, 0.2 + 0.03 * (2 - absi(k - 2)), 8], "vidriado" if k % 2 == 0 else "engobe", Vector3(0, 0.08, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.42), Vector3(24, 0, 0), "cono", [0.17, 0.12, 0.3, 14], "terracota", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "borde", "cuello", Vector3(0, 0, -0.25), NULO, "toro", [0.11, 0.17], "engobe", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.01, -0.3), Vector3(-22, 0, 0), "caja", [0.24, 0.17, 0.32], "escama", Vector3(0, 0.02, -0.1))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.25), Vector3(-6, 0, 0), "cono", [0.13, 0.08, 0.18, 10], "escama", Vector3(0, 0, -0.06), Vector3(-90, 0, 0), Vector3(1, 1, 0.75))
	_q(l, "quijada", "cabeza", Vector3(0, -0.07, 0.02), Vector3(-4, 0, 0), "caja", [0.2, 0.05, 0.36], "vientre", Vector3(0, -0.01, -0.17))
	_q(l, "papada", "quijada", Vector3(0, -0.02, -0.08), Vector3(6, 0, 0), "prisma", [0.03, 0.2, 0.26], "azafran", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.12, 0.08, -0.12), NULO, "esfera", [0.05], "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.1, 0.12, -0.12), Vector3(0, 0, -14), "caja", [0.08, 0.04, 0.16], "terracota_honda")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.04, -0.28 + 0.56 * k), Vector3(10 - 20 * k, 0, 62), 0.26, 0.085, 0.06, "escama")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-10 + 20 * k, 0, -60), 0.28, 0.06, 0.045, "escama")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.27, -0.05), NULO, "caja", [0.14, 0.05, 0.2], "terracota_honda")
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.0, 0.42) if k == 0 else Vector3(0, 0, 0.21 - 0.015 * k), Vector3([14, 6, -4, -10, -12][k], 0, 0), "cono", [0.17 - 0.03 * k, 0.1 - 0.015 * k, 0.22 - 0.015 * k, 12], "terracota" if k % 2 == 0 else "engobe", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "tapon", "cola_4", Vector3(0, 0, 0.18), NULO, "esfera", [0.07], "vidriado")
	_aro(l, "cabeza", Vector3(0, 0.36, -0.05), 0.15)


## Un lagarto parado en dos patas con el vientre de vidrio. La gola le marca las doce y la arena cae mientras no se mueve.
static func _clepsidra(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.78, 0), NULO, "cono", [0.24, 0.27, 0.14, 14], "laton")
	_tramo(l, "muslo_*", "cadera", Vector3(0.2, -0.02, 0.02), Vector3(34, 0, 6), 0.38, 0.14, 0.08, "escama_ocre")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.36, 0), Vector3(-66, 0, -6), 0.34, 0.075, 0.05, "escama_ocre")
	_tramo(l, "tarso_*", "pierna_*", Vector3(0, -0.33, 0), Vector3(44, 0, 0), 0.2, 0.05, 0.045, "escama_ocre")
	for k in 3:
		_q(l, "garra_*%d" % k, "tarso_*", Vector3(0, -0.17, 0), Vector3(-12, 26 - 26 * k, 0), "cono", [0.045, 0.012, 0.24, 7], "cuero_oscuro", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "bulbo_0", "cadera", Vector3(0, 0.05, -0.02), Vector3(-10, 0, 0), "cono", [0.24, 0.06, 0.34, 16], "vidrio", Vector3(0, 0.17, 0))
	_q(l, "monton", "bulbo_0", Vector3(0, 0.01, 0), NULO, "cono", [0.2, 0.05, 0.2, 14], "arena", Vector3(0, 0.1, 0))
	_q(l, "hilo", "bulbo_0", Vector3(0, 0.3, 0), NULO, "cono", [0.012, 0.012, 0.36, 6], "sol")
	_q(l, "bulbo_1", "bulbo_0", Vector3(0, 0.33, 0), NULO, "cono", [0.06, 0.25, 0.34, 16], "vidrio", Vector3(0, 0.17, 0))
	_q(l, "carga", "bulbo_1", Vector3(0, 0.03, 0), NULO, "cono", [0.04, 0.17, 0.2, 14], "arena", Vector3(0, 0.1, 0))
	_q(l, "cintura", "bulbo_1", NULO, NULO, "toro", [0.05, 0.1], "laton")
	for k in 3:
		_q(l, "columna_%d" % k, "bulbo_0", Vector3(sin(TAU * (k + 0.5) / 3.0) * 0.25, 0.33, cos(TAU * (k + 0.5) / 3.0) * 0.25), NULO, "cono", [0.025, 0.025, 0.7, 8], "ebano")
	_q(l, "hombros", "bulbo_1", Vector3(0, 0.36, 0), NULO, "cono", [0.28, 0.24, 0.1, 16], "laton")
	_q(l, "cuello", "hombros", Vector3(0, 0.04, -0.04), Vector3(-22, 0, 0), "cono", [0.13, 0.09, 0.26, 12], "escama_ocre", Vector3(0, 0.12, 0))
	_q(l, "gola", "cuello", Vector3(0, 0.12, 0.02), Vector3(78, 0, 0), "cono", [0.36, 0.3, 0.03, 24], "crudo")
	for k in 12:
		var a := TAU * k / 12.0
		_q(l, "hora_%d" % k, "gola", Vector3(sin(a) * 0.33, 0.02, cos(a) * 0.33), Vector3(0, rad_to_deg(a), 0), "caja", [0.03, 0.05, 0.1 if k % 3 == 0 else 0.06], "sol" if k % 3 == 0 else "ebano")
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, -0.04), Vector3(16, 0, 0), "caja", [0.2, 0.17, 0.32], "escama_ocre", Vector3(0, 0.05, -0.08))
	_q(l, "hocico", "cabeza", Vector3(0, 0.03, -0.24), NULO, "cono", [0.1, 0.05, 0.2, 10], "escama_ocre", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "quijada", "cabeza", Vector3(0, -0.03, 0.0), Vector3(-5, 0, 0), "caja", [0.15, 0.04, 0.36], "vientre", Vector3(0, 0, -0.2))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.09, -0.1), NULO, "esfera", [0.042], "ojo")
	_tramo(l, "brazo_*", "hombros", Vector3(0.25, 0, -0.02), Vector3(30, 0, 14), 0.24, 0.06, 0.045, "escama_ocre")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.23, 0), Vector3(56, 0, -10), 0.22, 0.045, 0.035, "escama_ocre")
	_q(l, "zarpa_*", "antebrazo_*", Vector3(0, -0.24, 0), NULO, "cono", [0.02, 0.05, 0.14, 5], "cuero_oscuro", Vector3(0, -0.03, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cadera" if k == 0 else "cola_%d" % (k - 1), Vector3(0, -0.02, 0.2) if k == 0 else Vector3(0, 0, 0.29), Vector3([14, 6, -10, -14][k], 0, 0), "cono", [0.15 - 0.035 * k, 0.11 - 0.035 * k + (0.01 if k == 3 else 0.0), 0.32, 10], "escama_ocre", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.34, -0.06), 0.14)


## Un silbato de barro con forma de mirlo, crecido al tamaño de un ternero. Los agujeros del lomo suenan y el sol lo lleva a cuestas.
static func _mirlo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.8, 0), Vector3(10, 0, 0), "esfera", [0.38, 0.72], "ocre", NULO, NULO, Vector3(1, 1, 1.35))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.05, -0.2), NULO, "esfera", [0.31, 0.56], "engobe")
	for k in 4:
		_q(l, "agujero_%d" % k, "cuerpo", Vector3(-0.09 if k % 2 == 0 else 0.09, 0.345 - 0.02 * floori(k / 2), 0.0 + 0.16 * floori(k / 2)), Vector3(8, 0, 0), "cono", [0.045, 0.045, 0.05, 12], "hueco")
	for k in 3:
		_q(l, "greca_%d" % k, "pechera", Vector3(0, -0.12 + 0.12 * k, -0.3 + 0.02 * absi(k - 1)), Vector3(0, 0, 45), "caja", [0.09, 0.09, 0.04], "terracota_honda")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.2, -0.34), Vector3(-16, 0, 0), "cono", [0.21, 0.15, 0.26, 14], "ocre", Vector3(0, 0.1, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.12, 0), NULO, "toro", [0.15, 0.21], "vidriado")
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, 0), Vector3(8, 0, 0), "esfera", [0.2, 0.36], "ocre", Vector3(0, 0.08, -0.03))
	_q(l, "pico", "cabeza", Vector3(0, 0.08, -0.2), Vector3(2, 0, 0), "cono", [0.08, 0.015, 0.36, 8], "azafran", Vector3(0, 0, -0.14), Vector3(-90, 0, 0), Vector3(1, 1, 0.8))
	_q(l, "quijada", "cabeza", Vector3(0, 0.03, -0.18), Vector3(-6, 0, 0), "cono", [0.06, 0.012, 0.28, 8], "terracota_honda", Vector3(0, 0, -0.11), Vector3(-90, 0, 0), Vector3(1, 1, 0.6))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.13, -0.13), NULO, "esfera", [0.045], "sol")
	_q(l, "anillo_*", "ojo_*", Vector3(-0.01, 0, 0), NULO, "toro", [0.045, 0.07], "azafran", NULO, Vector3(0, 0, 70))
	for k in 3:
		_q(l, "copete_%d" % k, "cabeza", Vector3(0, 0.24, 0.02 + 0.05 * k), Vector3(28 + 16 * k, 0, 0), "cono", [0.035, 0.006, 0.22, 6], "terracota_honda", Vector3(0, 0.08, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.16, -0.28, 0.0), Vector3(12, 0, 2), 0.26, 0.08, 0.04, "ocre")
	_tramo(l, "cana_*", "pata_*0", Vector3(0, -0.25, 0), Vector3(-24, 0, -2), 0.28, 0.03, 0.026, "azafran")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*", Vector3(0, -0.27, 0), Vector3(-6, 24 - 24 * k, 0), "cono", [0.026, 0.008, 0.24, 6], "azafran", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "espolon_*", "cana_*", Vector3(0, -0.27, 0), Vector3(6, 0, 0), "cono", [0.022, 0.006, 0.16, 6], "azafran", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.34, 0.12, -0.12), Vector3(0, -6, 6), "esfera", [0.24, 0.09], "terracota_honda", Vector3(0.02, -0.08, 0.2), Vector3(0, 0, 90), Vector3(1.0, 1, 1.5))
	for k in 3:
		_q(l, "remera_*%d" % k, "ala_*", Vector3(0.05, -0.02 - 0.08 * k, 0.4 - 0.05 * k), Vector3(8 + 6 * k, 0, 0), "prisma", [0.05, 0.4, 0.13], "pluma", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	for k in 3:
		_q(l, "timon_%d" % k, "cuerpo", Vector3(-0.09 + 0.09 * k, 0.06, 0.44), Vector3(-10, 14 - 14 * k, 0), "caja", [0.12, 0.04, 0.48], "pluma" if k == 1 else "terracota_honda", Vector3(0, 0, 0.2))
	_q(l, "boquilla", "cuerpo", Vector3(0, 0.2, 0.4), Vector3(24, 0, 0), "cono", [0.07, 0.05, 0.24, 10], "engobe", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "sol", "cuerpo", Vector3(0, 0.5, 0.24), Vector3(-8, 0, 0), "cono", [0.2, 0.2, 0.04, 20], "sol", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "rayo_%d" % k, "sol", NULO, Vector3(0, 0, 45 * k), "prisma", [0.09, 0.16, 0.03], "laton", Vector3(0, 0.26, 0))
	_aro(l, "cabeza", Vector3(0, 0.5, 0), 0.15)


## La última moneda sin fecha, del tamaño de una puerta. Camina con las manos de los que la guardaron, y ninguna la quiere soltar.
static func _moneda(l: Array) -> void:
	_q(l, "disco", "raiz", Vector3(0, 1.035, 0), Vector3(4, 0, 0), "cono", [0.74, 0.74, 0.12, 36], "cobre", NULO, Vector3(90, 0, 0))
	_q(l, "reborde", "disco", NULO, NULO, "toro", [0.68, 0.8], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "campo", "disco", Vector3(0, 0, -0.065), NULO, "cono", [0.6, 0.6, 0.02, 32], "cobre_verde", NULO, Vector3(90, 0, 0))
	_q(l, "perfil", "disco", Vector3(0.02, 0.05, -0.08), NULO, "esfera", [0.27, 0.62], "cobre", NULO, NULO, Vector3(1, 1, 0.3))
	_q(l, "nariz", "perfil", Vector3(-0.24, 0.0, 0), Vector3(0, 0, 14), "prisma", [0.16, 0.2, 0.07], "cobre")
	_q(l, "labio_0", "perfil", Vector3(-0.21, -0.13, 0), NULO, "capsula", [0.03, 0.12], "cobre", NULO, Vector3(0, 0, 90))
	_q(l, "labio_1", "perfil", Vector3(-0.2, -0.18, 0), NULO, "capsula", [0.03, 0.12], "cobre", NULO, Vector3(0, 0, 90))
	_q(l, "ojo", "perfil", Vector3(-0.12, 0.07, -0.07), NULO, "esfera", [0.055, 0.08], "ojo")
	_q(l, "nuca", "perfil", Vector3(0.04, -0.3, 0), NULO, "caja", [0.24, 0.2, 0.08], "cobre")
	for k in 5:
		_q(l, "laurel_%d" % k, "perfil", Vector3(-0.14 + 0.09 * k, 0.21 + 0.05 * sin(k * 0.8), -0.05), Vector3(0, 0, 40 - 34 * k), "esfera", [0.04, 0.17], "oro", NULO, NULO, Vector3(1, 1, 0.5))
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		_q(l, "perla_%d" % k, "disco", Vector3(sin(a) * 0.52, cos(a) * 0.52, -0.075), NULO, "esfera", [0.035], "laton")
	_q(l, "fecha", "disco", Vector3(0.02, -0.44, -0.08), NULO, "caja", [0.3, 0.07, 0.02], "hueco")
	_q(l, "agujero", "disco", Vector3(0.3, 0.38, -0.02), NULO, "cono", [0.05, 0.05, 0.15, 12], "hueco", NULO, Vector3(90, 0, 0))
	_tramo(l, "muslo_*", "disco", Vector3(0.24, -0.7, 0), Vector3(-4, 0, 8), 0.24, 0.07, 0.055, "piel")
	_q(l, "palma_*", "muslo_*", Vector3(0, -0.25, 0), Vector3(0, 0, -8), "caja", [0.16, 0.1, 0.14], "piel", Vector3(0, -0.03, -0.01))
	for k in 3:
		_q(l, "dedo_*%d" % k, "palma_*", Vector3(-0.055 + 0.055 * k, -0.05, -0.06), Vector3(16, 0, 0), "capsula", [0.026, 0.18], "piel", Vector3(0, -0.02, -0.06), Vector3(80, 0, 0))
	for k in 3:
		_tramo(l, "mano_*%d" % k, "disco", Vector3([0.74, 0.7, 0.32][k], [-0.2, 0.34, 0.72][k], 0), Vector3(10, 0, [80, 124, 160][k]), 0.26, 0.05, 0.04, "piel")
		_q(l, "puno_*%d" % k, "mano_*%d" % k, Vector3(0, -0.28, 0), NULO, "caja", [0.11, 0.1, 0.06], "piel")
		_q(l, "garra_*%d" % k, "puno_*%d" % k, Vector3(0, -0.04, -0.02), Vector3(34, 0, 0), "caja", [0.1, 0.13, 0.035], "piel", Vector3(0, -0.05, 0))
	_aro(l, "disco", Vector3(0, 1.02, 0), 0.2)


## El pesador del mercado de ayer: el fiel le sale por la cabeza, los brazos son la cruz y en los platillos lleva una tarde y su vuelto.
static func _pesador(l: Array) -> void:
	_q(l, "base", "raiz", Vector3(0, 0.1, 0), NULO, "cono", [0.36, 0.26, 0.12, 18], "ebano")
	for k in 3:
		_q(l, "garra_%d" % k, "base", Vector3(sin(TAU * k / 3.0 + PI) * 0.3, -0.02, cos(TAU * k / 3.0 + PI) * 0.3), Vector3(0, 120 * k + 180, 0), "cono", [0.09, 0.03, 0.22, 7], "laton", Vector3(0, -0.02, 0.07), Vector3(90, 0, 0))
	_q(l, "toga", "base", Vector3(0, 0.05, 0), NULO, "cono", [0.34, 0.2, 0.86, 16], "verde", Vector3(0, 0.42, 0))
	for k in 5:
		_q(l, "tabla_%d" % k, "toga", Vector3(-0.2 + 0.1 * k, 0.32, -0.3 + 0.03 * absi(k - 2)), Vector3(9, 0, -4 + 2 * k), "caja", [0.05, 0.62, 0.05], "vino")
	_q(l, "cinto", "toga", Vector3(0, 0.74, 0), NULO, "toro", [0.18, 0.25], "cuero")
	_q(l, "bolsa", "cinto", Vector3(0.2, -0.1, -0.14), Vector3(0, 0, 8), "esfera", [0.09, 0.2], "cuero")
	_q(l, "torso", "toga", Vector3(0, 0.82, 0), NULO, "cono", [0.18, 0.25, 0.44, 14], "verde", Vector3(0, 0.2, 0), NULO, Vector3(1.15, 1, 0.85))
	_q(l, "collar", "torso", Vector3(0, 0.38, -0.02), Vector3(-10, 0, 0), "toro", [0.15, 0.24], "laton")
	for k in 4:
		_q(l, "ficha_%d" % k, "collar", Vector3(-0.15 + 0.1 * k, -0.03, -0.18 - 0.03 * (1 if k in [1, 2] else 0)), Vector3(10, 0, 0), "cono", [0.045, 0.045, 0.02, 10], "oro", Vector3(0, -0.04, 0), Vector3(90, 0, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.46, 0), NULO, "cono", [0.15, 0.2, 0.3, 14], "hierro", Vector3(0, 0.14, 0))
	_q(l, "tapa", "cabeza", Vector3(0, 0.31, 0), NULO, "cono", [0.21, 0.12, 0.07, 14], "hierro")
	_q(l, "argolla", "tapa", Vector3(0, 0.1, 0), NULO, "toro", [0.06, 0.1], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "sello", "cabeza", Vector3(0, 0.06, -0.165), Vector3(8, 0, 0), "cono", [0.06, 0.06, 0.02, 12], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.19, -0.165), NULO, "caja", [0.09, 0.035, 0.04], "ojo")
	_q(l, "fiel", "argolla", Vector3(0, -0.02, 0), NULO, "cono", [0.025, 0.004, 0.56, 6], "rojo", Vector3(0, 0.26, 0))
	_q(l, "cruz", "torso", Vector3(0, 0.36, 0.02), NULO, "cono", [0.045, 0.045, 1.6, 10], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "perno", "cruz", NULO, NULO, "esfera", [0.09], "laton")
	_q(l, "remate_*", "cruz", Vector3(0.8, 0, 0), NULO, "esfera", [0.07], "laton")
	for c in 2:
		var s := -1.0 if c == 0 else 1.0
		_q(l, "cadena_%d" % c, "cruz", Vector3(0.8 * s, -0.05, 0), NULO, "toro", [0.03, 0.05], "hierro", NULO, Vector3(90, 0, 0))
		for k in 3:
			var a := TAU * k / 3.0
			_q(l, "tiro_%d%d" % [c, k], "cadena_%d" % c, Vector3(0, -0.04, 0), Vector3(-27 * cos(a), 0, 27 * sin(a)), "cono", [0.01, 0.01, 0.56, 5], "hierro", Vector3(0, -0.28, 0))
		_q(l, "plato_%d" % c, "cadena_%d" % c, Vector3(0, -0.56, 0), NULO, "cono", [0.12, 0.29, 0.1, 20], "laton")
	_q(l, "arena", "plato_0", Vector3(0, 0.12, 0), NULO, "cono", [0.23, 0.02, 0.2, 14], "arena")
	_q(l, "grano", "arena", Vector3(0, 0.1, 0), NULO, "esfera", [0.035], "sol")
	_q(l, "pesa_0", "plato_1", Vector3(-0.09, 0.12, 0), NULO, "cono", [0.08, 0.06, 0.2, 10], "hierro")
	_q(l, "pesa_1", "plato_1", Vector3(0.09, 0.1, 0.05), NULO, "cono", [0.06, 0.045, 0.15, 10], "laton")
	_q(l, "pesa_2", "plato_1", Vector3(0.06, 0.08, -0.12), NULO, "cono", [0.045, 0.035, 0.11, 10], "laton")
	_aro(l, "tapa", Vector3(0, 0.46, 0), 0.15)


## Un remolino de polvo de azulejo con la relojería que se fue tragando. No tiene cara: tiene dos segundos ajenos que brillan.
static func _polvo(l: Array) -> void:
	_q(l, "nucleo", "raiz", Vector3(0, 1.25, 0), NULO, "esfera", [0.24, 0.5], "polvo")
	_q(l, "chispa", "nucleo", NULO, NULO, "esfera", [0.12], "azul")
	_q(l, "ojo_*", "nucleo", Vector3(0.1, 0.05, -0.2), Vector3(0, 0, -18), "esfera", [0.05, 0.13], "ojo")
	for k in 6:
		_q(l, "giro_%d" % k, "nucleo", Vector3(0.05 * sin(k * 1.7), 0.42 - 0.2 * k, 0.05 * cos(k * 1.7)), Vector3(8 * sin(k * 2.1), 0, 8 * cos(k * 1.3)), "toro", [[0.42, 0.34, 0.3, 0.24, 0.12, 0.08][k], [0.6, 0.5, 0.45, 0.36, 0.3, 0.18][k]], "polvo")
	_q(l, "puntera", "giro_5", Vector3(0, -0.02, 0), NULO, "cono", [0.02, 0.14, 0.4, 10], "polvo", Vector3(0, -0.18, 0))
	for k in 8:
		var a := TAU * k / 8.0
		_q(l, "orbita_%d" % k, "giro_%d" % (k % 4), NULO, Vector3(0, rad_to_deg(a) + 20 * (k % 4), 0))
		_q(l, "terron_%d" % k, "orbita_%d" % k, Vector3([0.52, 0.43, 0.38, 0.31][k % 4], 0.04, 0), Vector3(25 * k, 40 * k, 0), "caja", [0.14, 0.11, 0.12], "vidriado_azul" if k % 2 == 0 else "loza")
	for k in 3:
		_q(l, "rueda_%d" % k, "giro_%d" % k, Vector3([-0.46, 0.44, 0.05][k], [0.08, 0.05, 0.06][k], [-0.16, -0.12, 0.38][k]), Vector3(20 * k, 30 - 40 * k, 14), "toro", [0.08, 0.13], "laton", NULO, Vector3(90, 0, 0))
		_q(l, "cruceta_%d" % k, "rueda_%d" % k, NULO, NULO, "caja", [0.22, 0.03, 0.025], "laton")
		_q(l, "eje_%d" % k, "rueda_%d" % k, NULO, NULO, "caja", [0.03, 0.22, 0.025], "laton")
	_q(l, "horario", "nucleo", Vector3(0, 0.02, -0.26), Vector3(0, 0, 40), "prisma", [0.07, 0.38, 0.02], "oro", Vector3(0, 0.17, 0))
	_q(l, "minutero", "nucleo", Vector3(0, 0.02, -0.28), Vector3(0, 0, -76), "prisma", [0.05, 0.56, 0.02], "oro", Vector3(0, 0.26, 0))
	_q(l, "pinon", "nucleo", Vector3(0, 0.02, -0.27), NULO, "cono", [0.05, 0.05, 0.06, 10], "laton", NULO, Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "giro_1", Vector3(0.38, 0, 0), Vector3(20, 0, 60), 0.36, 0.1, 0.06, "polvo")
	_tramo(l, "dedos_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(40, 0, -30), 0.3, 0.08, 0.01, "polvo")
	_q(l, "bruma", "giro_0", Vector3(0, 0.1, 0), NULO, "esfera", [0.36, 0.34], "polvo", NULO, NULO, Vector3(1, 1, 1))
	_aro(l, "giro_0", Vector3(0, 0.42, 0), 0.2)


## Rey de lo que dura un latido: chico, viejo y con todas las coronas puestas a la vez. Reina de espaldas a su propio reloj.
static func _rey(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.7, 0), NULO, "cono", [0.22, 0.2, 0.2, 12], "vino")
	_tramo(l, "muslo_*", "cadera", Vector3(0.11, -0.08, 0), Vector3(4, 0, 4), 0.3, 0.08, 0.06, "crudo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.29, 0), Vector3(-6, 0, -4), 0.28, 0.06, 0.045, "crudo")
	_q(l, "escarpin_*", "pierna_*", Vector3(0, -0.27, -0.05), Vector3(2, 0, 0), "caja", [0.12, 0.09, 0.28], "oro")
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-4, 0, 0), "cono", [0.19, 0.27, 0.52, 14], "vino", Vector3(0, 0.25, 0), NULO, Vector3(1.1, 1, 0.8))
	_q(l, "peto", "torso", Vector3(0, 0.26, -0.18), Vector3(-6, 0, 0), "cono", [0.05, 0.13, 0.18, 14], "vidrio", Vector3(0, 0.09, 0))
	_q(l, "peto_bajo", "torso", Vector3(0, 0.26, -0.18), Vector3(-6, 0, 0), "cono", [0.13, 0.05, 0.18, 14], "vidrio", Vector3(0, -0.09, 0))
	_q(l, "latido", "torso", Vector3(0, 0.26, -0.18), NULO, "esfera", [0.045, 0.26], "instante")
	_q(l, "manto", "torso", Vector3(0, 0.5, 0.1), Vector3(-12, 0, 0), "cono", [0.62, 0.24, 1.18, 18], "rojo", Vector3(0, -0.56, 0.08), NULO, Vector3(1, 1, 0.5))
	for k in 3:
		_q(l, "armino_%d" % k, "manto", Vector3(-0.4 + 0.4 * k, -1.08, 0.3 - 0.08 * absi(k - 1)), NULO, "capsula", [0.08, 0.46], "crudo", NULO, Vector3(0, 0, 90))
	_q(l, "gorguera", "torso", Vector3(0, 0.52, 0), NULO, "toro", [0.12, 0.3], "crudo")
	_q(l, "esfera", "torso", Vector3(0, 0.62, 0.26), Vector3(4, 0, 0), "cono", [0.62, 0.62, 0.05, 32], "engobe", NULO, Vector3(90, 0, 0))
	_q(l, "bisel", "esfera", NULO, NULO, "toro", [0.58, 0.68], "oro", NULO, Vector3(90, 0, 0))
	for k in 12:
		var a := TAU * k / 12.0
		_q(l, "marca_%d" % k, "esfera", Vector3(sin(a) * 0.5, cos(a) * 0.5, -0.035), Vector3(0, 0, -rad_to_deg(a)), "caja", [0.035, 0.15 if k % 3 == 0 else 0.09, 0.02], "ebano")
	_q(l, "horario", "esfera", Vector3(0, 0, -0.045), Vector3(0, 0, 50), "prisma", [0.09, 0.42, 0.02], "hierro", Vector3(0, 0.19, 0))
	_q(l, "minutero", "esfera", Vector3(0, 0, -0.06), Vector3(0, 0, -62), "prisma", [0.07, 0.6, 0.02], "hierro", Vector3(0, 0.28, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.6, -0.03), Vector3(4, 0, 0), "esfera", [0.17, 0.36], "marfil", Vector3(0, 0.13, 0))
	_q(l, "barba", "cabeza", Vector3(0, 0.05, -0.12), Vector3(12, 0, 0), "cono", [0.02, 0.12, 0.38, 9], "crudo", Vector3(0, -0.14, -0.01), NULO, Vector3(1, 1, 0.6))
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.15, -0.155), NULO, "esfera", [0.036], "instante")
	_q(l, "ceja_*", "cabeza", Vector3(0.07, 0.2, -0.155), Vector3(0, 0, -20), "caja", [0.1, 0.03, 0.04], "crudo")
	for k in 4:
		_q(l, "corona_%d" % k, "cabeza" if k == 0 else "corona_%d" % (k - 1), Vector3(0, 0.27, 0) if k == 0 else Vector3(0.015 * (1 - 2 * (k % 2)), 0.13, 0), Vector3(-5 + 6 * (k % 2), 0, 7 - 13 * (k % 2)), "cono", [0.17 - 0.02 * k, 0.19 - 0.02 * k, 0.1, 12], "oro" if k % 2 == 0 else "laton", Vector3(0, 0.04, 0))
	for k in 5:
		var a := TAU * k / 5.0
		_q(l, "punta_%d" % k, "corona_3", Vector3(sin(a) * 0.115, 0.08, cos(a) * 0.115), Vector3(0, rad_to_deg(a), 0), "prisma", [0.09, 0.14, 0.025], "oro", Vector3(0, 0.06, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.28, 0.44, 0), Vector3(12, 0, 22), 0.28, 0.1, 0.12, "vino")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.26, 0), Vector3(50, 0, -20), 0.24, 0.06, 0.045, "marfil")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.26, 0), NULO, "esfera", [0.06], "marfil")
	_q(l, "cetro", "mano_d", NULO, Vector3(-66, 0, 4), "cono", [0.025, 0.025, 1.0, 8], "oro", Vector3(0, 0.26, 0))
	_q(l, "flecha", "cetro", Vector3(0, 0.76, 0), NULO, "prisma", [0.22, 0.32, 0.03], "oro", Vector3(0, 0.12, 0))
	_q(l, "anillo", "cetro", Vector3(0, 0.62, 0), NULO, "toro", [0.07, 0.1], "oro", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "repuesto_%d" % k, "cadera", Vector3(-0.13 + 0.26 * k, 0.02, -0.2), Vector3(70, 0, 10 - 20 * k), "toro", [0.05, 0.08], "laton", Vector3(0, 0, 0))
	_aro(l, "corona_3", Vector3(0, 0.36, 0), 0.17)


## El toldo del último puesto, plegado con la plaza adentro. Camina en sus cuatro palos y cuando se abre es de noche.
static func _toldo(l: Array) -> void:
	_q(l, "viga", "raiz", Vector3(0, 1.72, 0), NULO, "cono", [0.05, 0.05, 1.1, 10], "palo", NULO, Vector3(0, 0, 90))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "viga", Vector3(0.44, -0.02, -0.03 + 0.06 * k), Vector3(14 - 28 * k, 0, 7), 0.9, 0.04, 0.036, "palo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.89, 0), Vector3(-6 + 12 * k, 0, -2), 0.84, 0.036, 0.026, "tabla")
		_q(l, "regaton_*%d" % k, "cana_*%d" % k, Vector3(0, -0.8, 0), NULO, "cono", [0.02, 0.05, 0.1, 8], "hierro")
		_q(l, "atadura_*%d" % k, "cana_*%d" % k, NULO, NULO, "toro", [0.03, 0.06], "soga")
	for k in 7:
		_q(l, "doblez_%d" % k, "viga", Vector3(-0.42 + 0.14 * k, 0.03, 0), Vector3(0, 0, -6 + 2 * k), "prisma", [0.17, 1.16 - 0.07 * absi(k - 3), 0.44], "rojo" if k % 2 == 0 else "crudo", Vector3(0, -0.52, 0), Vector3(180, 0, 0))
	_q(l, "sombra", "viga", Vector3(0, -0.1, 0), NULO, "caja", [0.76, 0.7, 0.3], "hueco", Vector3(0, -0.3, 0))
	_q(l, "ojo_*", "viga", Vector3(0.14, -0.32, -0.235), Vector3(0, 0, -10), "esfera", [0.055, 0.15], "sol")
	for k in 6:
		_q(l, "fleco_%d" % k, "viga", Vector3(-0.4 + 0.16 * k, -0.03, -0.12), Vector3(-10, 0, 0), "prisma", [0.17, 0.2, 0.02], "azafran" if k % 2 == 0 else "rojo", Vector3(0, -0.08, -0.03), Vector3(180, 0, 0))
	_q(l, "faldon", "viga", Vector3(0, 0.04, -0.02), Vector3(-18, 0, 0), "caja", [0.96, 0.04, 0.3], "rojo", Vector3(0, 0, -0.12))
	_q(l, "caida", "viga", Vector3(0, 0.04, 0.02), Vector3(28, 0, 0), "caja", [0.96, 0.04, 0.42], "crudo", Vector3(0, 0, 0.18))
	_q(l, "remate_*", "viga", Vector3(0.56, 0, 0), NULO, "esfera", [0.08], "laton")
	_q(l, "viento_*", "remate_*", Vector3(0.02, -0.02, 0), Vector3(16, 0, 18), "cono", [0.012, 0.012, 0.8, 5], "soga", Vector3(0, -0.4, 0))
	_q(l, "estaca_*", "viento_*", Vector3(0, -0.84, 0), Vector3(-12, 0, 0), "cono", [0.004, 0.04, 0.26, 7], "hierro", Vector3(0, -0.05, 0))
	_q(l, "farolito", "viga", Vector3(0, -0.74, -0.24), NULO, "esfera", [0.07, 0.18], "sol")
	_q(l, "cadenita", "farolito", Vector3(0, 0.12, 0.02), NULO, "cono", [0.01, 0.01, 0.24, 5], "hierro")
	_aro(l, "viga", Vector3(0, 0.34, 0), 0.22)


## Torno de pozo con caballete propio: enrolla luz porque la soga se gastó. Las dos manivelas le hacen de puños.
static func _torno(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 0.95, 0), NULO, "cono", [0.05, 0.05, 1.36, 10], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "tambor", "eje", NULO, NULO, "cono", [0.25, 0.25, 0.7, 18], "palo", NULO, Vector3(0, 0, 90))
	for k in 6:
		_q(l, "luz_%d" % k, "tambor", Vector3(-0.25 + 0.1 * k, 0, 0), Vector3(0, 0, 4), "toro", [0.23, 0.3], "sol" if k % 2 == 0 else "laton", NULO, Vector3(0, 0, 90))
	_q(l, "tapa_*", "tambor", Vector3(0.36, 0, 0), NULO, "cono", [0.34, 0.34, 0.05, 18], "ebano", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "clavo_*%d" % k, "tapa_*", Vector3(0.03, sin(TAU * k / 4.0) * 0.26, cos(TAU * k / 4.0) * 0.26), NULO, "esfera", [0.035], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "eje", Vector3(0.48, 0.02, 0), Vector3(26 - 52 * k, 0, 6), 0.52, 0.055, 0.05, "palo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.5, 0), Vector3(-14 + 28 * k, 0, -4), 0.48, 0.05, 0.04, "palo")
		_q(l, "zapata_*%d" % k, "cana_*%d" % k, Vector3(0, -0.46, 0), Vector3(-12 + 24 * k, 0, 0), "caja", [0.14, 0.07, 0.2], "hierro")
	_q(l, "caballete_*", "eje", Vector3(0.48, 0, 0), NULO, "cono", [0.1, 0.1, 0.09, 12], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "manivela_*", "eje", Vector3(0.67, 0, 0), Vector3(20, 0, 0), "caja", [0.05, 0.44, 0.07], "hierro", Vector3(0, -0.18, 0))
	_q(l, "puno_*", "manivela_*", Vector3(0.09, -0.38, 0), NULO, "capsula", [0.05, 0.24], "tabla", NULO, Vector3(0, 0, 90))
	_q(l, "cabo", "tambor", Vector3(0.06, -0.1, -0.24), Vector3(10, 0, 0), "cono", [0.026, 0.026, 0.42, 7], "sol", Vector3(0, -0.2, 0))
	_q(l, "gancho", "cabo", Vector3(0, -0.46, 0), NULO, "toro", [0.045, 0.075], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "disco", "eje", Vector3(0, 0.52, 0.06), Vector3(-6, 0, 0), "cono", [0.26, 0.26, 0.05, 24], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "horqueta_*", "eje", Vector3(0.3, 0.02, 0.05), Vector3(0, 0, 20), "caja", [0.05, 0.56, 0.05], "hierro", Vector3(0, 0.26, 0))
	_q(l, "cara", "disco", Vector3(0, 0, -0.03), NULO, "cono", [0.19, 0.19, 0.03, 20], "sol", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cara", Vector3(0.07, 0.04, -0.02), NULO, "caja", [0.07, 0.025, 0.02], "hueco")
	_q(l, "sonrisa", "cara", Vector3(0, -0.07, -0.02), NULO, "caja", [0.14, 0.025, 0.02], "hueco")
	for k in 7:
		_q(l, "rayo_%d" % k, "disco", NULO, Vector3(0, 0, -90 + 30 * k), "prisma", [0.1, 0.2, 0.03], "laton" if k % 2 == 0 else "cobre", Vector3(0, 0.34, 0))
	_aro(l, "disco", Vector3(0, 0.62, 0), 0.18)


## El racimo que nadie vendimió: uvas de piedra colgadas de un sarmiento que aprendió a caminar con las raíces.
static func _racimo(l: Array) -> void:
	_q(l, "cepa", "raiz", Vector3(0, 0.44, 0.04), NULO, "cono", [0.16, 0.12, 0.3, 9], "sarmiento")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cepa", Vector3(0.1, -0.06, -0.08 + 0.16 * k), Vector3(26 - 52 * k, 0, 38), 0.3, 0.075, 0.05, "sarmiento")
		_tramo(l, "raiz_*%d" % k, "pata_*%d" % k, Vector3(0, -0.28, 0), Vector3(-16 + 32 * k, 0, -34), 0.18, 0.05, 0.02, "sarmiento")
	_q(l, "tallo_0", "cepa", Vector3(0, 0.12, 0.06), Vector3(12, 0, 0), "cono", [0.1, 0.075, 0.72, 9], "sarmiento", Vector3(0, 0.34, 0))
	_q(l, "tallo_1", "tallo_0", Vector3(0, 0.68, 0), Vector3(-14, 0, 6), "cono", [0.08, 0.06, 0.56, 9], "sarmiento", Vector3(0, 0.26, 0))
	_q(l, "racimo", "tallo_1", Vector3(0, 0.34, -0.04), Vector3(0, 0, -4))
	for f in 4:
		var n: int = [5, 5, 4, 2][f]
		for k in n:
			var a := TAU * (k + 0.5 * (f % 2)) / n + PI
			var r: float = [0.27, 0.26, 0.18, 0.09][f]
			_q(l, "uva_%d%d" % [f, k], "racimo", Vector3(sin(a) * r, 0.04 - 0.24 * f, cos(a) * r - 0.02), Vector3(20 * k, 40 * k, 0), "esfera", [0.185 - 0.012 * f], "piedra_uva" if (f + k) % 3 != 0 else "piedra_verde")
	_q(l, "mirada_*", "racimo", Vector3(0.1, -0.05, -0.45), Vector3(0, 0, -14), "esfera", [0.055, 0.09], "ojo_rojo")
	_q(l, "boca", "racimo", Vector3(0, -0.26, -0.42), NULO, "caja", [0.22, 0.06, 0.06], "hueco")
	for k in 4:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.075 + 0.05 * k, 0.03, -0.02), NULO, "cono", [0.004, 0.022, 0.07, 5], "piedra", Vector3(0, -0.02, 0))
	_q(l, "zarcillo", "tallo_1", Vector3(0.05, 0.5, 0), Vector3(0, 0, -40), "toro", [0.06, 0.085], "hoja", Vector3(0.0, 0.08, 0), Vector3(90, 0, 0))
	for k in 5:
		var a := TAU * k / 5.0
		_q(l, "hoja_%d" % k, "tallo_1", Vector3(0, 0.5, 0), Vector3(0, rad_to_deg(a), 0))
		_q(l, "lamina_%d" % k, "hoja_%d" % k, Vector3(0, 0.02, 0.02), Vector3(16, 0, 0), "prisma", [0.36, 0.44, 0.025], "hoja", Vector3(0, 0, 0.2), Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "tallo_1", Vector3(0.04, 0.32, 0.04), Vector3(20, 0, 72), 0.52, 0.045, 0.035, "sarmiento")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.5, 0), Vector3(30, 0, -50), 0.46, 0.036, 0.028, "sarmiento")
	_q(l, "mazo_*", "antebrazo_*", Vector3(0, -0.52, 0), NULO, "esfera", [0.14], "piedra_uva")
	_q(l, "satelite_*", "mazo_*", Vector3(0.1, -0.08, -0.04), NULO, "esfera", [0.09], "piedra_verde")
	_aro(l, "tallo_1", Vector3(0, 0.74, 0), 0.2)


# --- Andares ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"abanico_sed": # se abre y se cierra para darse aire; ninguna varilla llega junta con la otra
			var abre := func(a: float) -> Array: return [["varilla_0", Vector3(0, 0, -a), 0, 1], ["varilla_1", Vector3(0, 0, -a * 0.75), 0.03, 1], ["varilla_2", Vector3(0, 0, -a * 0.5), 0.06, 1], ["varilla_3", Vector3(0, 0, -a * 0.25), 0.09, 1], ["varilla_5", Vector3(0, 0, a * 0.25), 0.09, 1], ["varilla_6", Vector3(0, 0, a * 0.5), 0.06, 1], ["varilla_7", Vector3(0, 0, a * 0.75), 0.03, 1], ["varilla_8", Vector3(0, 0, a), 0, 1]]
			return {"idle": [2.8, abre.call(7.0) + [["abierto", Vector3(5, 0, 2), 0.2, 1], ["lengua", Vector3(10, 0, 6), 0, 2], ["odre_i", Vector3(0, 0, 6), 0, 1], ["odre_d", Vector3(0, 0, 6), 0.4, 1]]],
				"walk": [1.1, _bipedo(24, 18) + abre.call(5.0) + [["abierto", Vector3(5, 10, 3), 0.25, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["correa_i", Vector3(18, 0, 0), 0.3, 1], ["correa_d", Vector3(18, 0, 0), 0.8, 1], ["lengua", Vector3(16, 0, 0), 0, 2]]],
				"run": [0.6, _bipedo(38, 34) + abre.call(16.0) + [["abierto", Vector3(12, 0, 5), 0.25, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["correa_i", Vector3(36, 0, 10), 0.3, 1], ["correa_d", Vector3(36, 0, -10), 0.8, 1], ["lengua", Vector3(30, 0, 10), 0, 1]]]}
		&"acordeon_duna": # avanza por respiración: estira la mitad de adelante y se trae la de atrás
			var aire := func(a: float, n: int) -> Array: return [["pecho", "p", Vector3(0, 0, a), 0, n], ["anca", "p", Vector3(0, 0, -a), 0, n], ["pliegue_0", "p", Vector3(0, 0, a * 0.8), 0, n], ["pliegue_1", "p", Vector3(0, 0, a * 0.48), 0, n], ["pliegue_2", "p", Vector3(0, 0, a * 0.16), 0, n], ["pliegue_3", "p", Vector3(0, 0, -a * 0.16), 0, n], ["pliegue_4", "p", Vector3(0, 0, -a * 0.48), 0, n], ["pliegue_5", "p", Vector3(0, 0, -a * 0.8), 0, n]]
			return {"idle": [3.4, aire.call(0.025, 1) + [["cola", Vector3(8, 0, 14), 0, 1], ["tecla_1", Vector3(-8, 0, 0), 0, 2], ["tecla_4", Vector3(-8, 0, 0), 0.4, 2], ["pecho", Vector3(3, 6, 0), 0.2, 1]]],
				"walk": [1.3, _pasos(2, Vector3(24, 0, 0)) + aire.call(0.05, 1) + [["cuerpo", Vector3(0, 0, 5), 0.25, 1], ["cola", Vector3(8, 0, 18), 0.2, 1]]],
				"run": [0.7, _pasos(2, Vector3(36, 0, 0)) + aire.call(0.09, 1) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0, 1], ["cuerpo", Vector3(7, 0, 4), 0.25, 1], ["cola", Vector3(24, 0, 10), 0.2, 1], ["teclado", Vector3(6, 0, 0), 0, 2]]]}
		&"alacran_grifo": # la cola cuelga con el peso de la gota y las patas teclean de a tres
			return {"idle": [2.8, [["cola_0", Vector3(4, 5, 0), 0, 1], ["cola_2", Vector3(5, 0, 5), 0.2, 1], ["cola_3", Vector3(6, 0, 0), 0.35, 1], ["gota", "e", 0.9, 0, 1], ["volante", Vector3(0, 30, 0), 0, 1], ["antebrazo_i", Vector3(8, 0, 6), 0, 1], ["antebrazo_d", Vector3(8, 0, 6), 0.5, 1], ["moleta_i", Vector3(0, 0, 12), 0, 2], ["moleta_d", Vector3(0, 0, 12), 0.3, 2]]],
				"walk": [0.95, _pasos(3, Vector3(0, 16, 8)) + [["cuerpo", Vector3(0, 0, 3), 0.25, 1], ["cola_0", Vector3(4, 8, 0), 0.2, 1], ["cola_3", Vector3(8, 0, 4), 0.4, 1], ["gota", Vector3(20, 0, 0), 0.5, 1], ["brazo_i", Vector3(6, 0, 0), 0, 1], ["brazo_d", Vector3(6, 0, 0), 0.5, 1]]],
				"run": [0.5, _pasos(3, Vector3(0, 26, 9)) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0, 1], ["cuerpo", Vector3(4, 0, 4), 0.25, 1], ["cola_0", Vector3(9, 12, 0), 0.2, 1], ["cola_1", Vector3(6, 0, 0), 0.3, 1], ["cola_3", Vector3(14, 0, 6), 0.4, 1], ["volante", Vector3(0, 70, 0), 0, 1]]]}
		&"alfombra_larga": # repta en olas; el rollo se desenrolla un cuarto y se arrepiente
			var ola := func(a: float) -> Array: return [["tramo_1", Vector3(a, 0, 0), 0, 1], ["tramo_2", Vector3(a * 1.6, 0, 0), 0.5, 1], ["tramo_3", Vector3(a * 1.2, 0, 0), 0, 1]]
			return {"idle": [3.6, [["cuello_0", Vector3(4, 5, 0), 0, 1], ["cuello_1", Vector3(5, 6, 0), 0.15, 1], ["cuello_2", Vector3(6, 6, 0), 0.3, 1], ["rollo", Vector3(14, 0, 3), 0.4, 1], ["fleco_1", Vector3(10, 0, 0), 0, 1], ["fleco_4", Vector3(10, 0, 0), 0.4, 1], ["tramo_3", Vector3(5, 0, 0), 0.5, 1]]],
				"walk": [1.2, ola.call(9.0) + [["cuello_0", Vector3(8, 0, 0), 0.3, 1], ["cuello_1", Vector3(6, 5, 0), 0.45, 1], ["cuello_2", Vector3(8, 5, 0), 0.6, 1], ["rollo", Vector3(18, 0, 4), 0.7, 1], ["raiz", "p", Vector3(0, 0.05, 0), 0, 1]]],
				"run": [0.65, ola.call(15.0) + [["cuello_0", Vector3(13, 0, 0), 0.3, 1], ["cuello_1", Vector3(10, 0, 4), 0.45, 1], ["cuello_2", Vector3(12, 0, 4), 0.6, 1], ["rollo", Vector3(30, 0, 6), 0.7, 1], ["raiz", "p", Vector3(0, 0.1, 0), 0, 1], ["fleco_0", Vector3(24, 0, 0), 0, 1], ["fleco_3", Vector3(24, 0, 0), 0.3, 1], ["fleco_5", Vector3(24, 0, 0), 0.6, 1]]]}
		&"avispa_aljibe": # el cántaro pesa: cuelga, se hamaca y tira para abajo entre aleteo y aleteo
			var zumba := func(a: float, n: int) -> Array: return [["ala_i0", Vector3(0, 0, -a), 0, n], ["ala_d0", Vector3(0, 0, a), 0, n], ["ala_i1", Vector3(0, 0, -a * 0.8), 0.15, n], ["ala_d1", Vector3(0, 0, a * 0.8), 0.15, n]]
			return {"idle": [2.0, zumba.call(24.0, 12) + [["torax", "p", Vector3(0.03, 0.09, 0), 0, 1], ["peciolo", Vector3(9, 5, 0), 0.2, 1], ["gota", "e", 0.8, 0, 1], ["argolla", Vector3(8, 0, 8), 0.3, 1], ["antena_i", Vector3(10, 0, 0), 0, 2], ["antena_d", Vector3(10, 0, 0), 0.4, 2]]],
				"walk": [1.0, zumba.call(30.0, 7) + [["torax", "p", Vector3(0.06, 0.1, 0), 0, 1], ["torax", Vector3(5, 6, 8), 0.25, 1], ["peciolo", Vector3(12, 0, 0), 0.35, 1], ["argolla", Vector3(20, 0, 0), 0.4, 1], ["pata_i2", Vector3(10, 0, 0), 0, 1], ["pata_d2", Vector3(10, 0, 0), 0.5, 1]]],
				"run": [0.55, zumba.call(36.0, 5) + [["torax", "p", Vector3(0.1, 0.13, 0), 0, 1], ["torax", Vector3(8, 6, 14), 0.25, 1], ["peciolo", Vector3(18, 0, 0), 0.35, 1], ["argolla", Vector3(38, 0, 0), 0.4, 1], ["cabeza", Vector3(10, 0, 0), 0.6, 1]]]}
		&"baldista": # se bambolea para no volcar; el agua llega siempre medio paso tarde
			return {"idle": [3.2, [["tina", Vector3(2, 0, 3), 0, 1], ["agua", Vector3(4, 0, 5), 0.3, 1], ["onda", "e", 0.6, 0, 1], ["brazo_i", Vector3(6, 0, 4), 0.2, 1], ["brazo_d", Vector3(6, 0, 4), 0.7, 1], ["panuelo", Vector3(12, 0, 8), 0, 1], ["chorro", "e", 0.5, 0, 2]]],
				"walk": [1.2, _bipedo(22, 14) + [["tina", Vector3(3, 0, 8), 0.25, 1], ["agua", Vector3(4, 0, 9), 0.5, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["brazo_i", Vector3(24, 0, 0), 0.5, 1], ["brazo_d", Vector3(24, 0, 0), 0, 1], ["antebrazo_i", Vector3(12, 0, 0), 0.6, 1], ["antebrazo_d", Vector3(12, 0, 0), 0.1, 1], ["panuelo", Vector3(18, 0, 10), 0.3, 1]]],
				"run": [0.7, _bipedo(34, 26) + [["tina", Vector3(6, 0, 12), 0.25, 1], ["agua", Vector3(8, 0, 10), 0.5, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["brazo_i", Vector3(50, 0, 0), 0.5, 1], ["brazo_d", Vector3(50, 0, 0), 0, 1], ["antebrazo_i", Vector3(24, 0, 0), 0.6, 1], ["antebrazo_d", Vector3(24, 0, 0), 0.1, 1], ["panuelo", Vector3(40, 0, 14), 0.3, 1]]]}
		&"cuerda_danza": # el canasto salta y la soga termina la frase por su cuenta
			return {"idle": [4.0, _onda("vuelta_%d", 8, Vector3(3, 0, 6), 0.09) + [["cabeza", Vector3(6, 16, 0), 0.2, 1], ["lengua", "p", Vector3(0, 0, 0.05), 0, 4], ["flauta", Vector3(0, 0, 6), 0.3, 1], ["crotalo_i", Vector3(0, 0, 12), 0, 2], ["crotalo_d", Vector3(0, 0, 12), 0.5, 2]]],
				"walk": [1.0, _onda("vuelta_%d", 8, Vector3(4, 0, 7), 0.1) + [["canasto", "p", Vector3(0, 0.1, 0), 0, 1], ["canasto", Vector3(5, 0, 4), 0.25, 1], ["tapa", Vector3(10, 0, 0), 0.4, 1], ["cabeza", Vector3(8, 0, 6), 0.3, 1], ["crotalo_i", Vector3(0, 0, 22), 0, 2], ["crotalo_d", Vector3(0, 0, 22), 0.5, 2]]],
				"run": [0.55, _onda("vuelta_%d", 8, Vector3(8, 0, 5), 0.1) + [["canasto", "p", Vector3(0, 0.2, 0), 0, 1], ["canasto", Vector3(6, 0, 4), 0.25, 1], ["tapa", Vector3(14, 0, 0), 0.4, 1], ["hebra_1", Vector3(24, 0, 0), 0, 1], ["hebra_3", Vector3(24, 0, 0), 0.4, 1], ["crotalo_i", Vector3(0, 0, 34), 0, 2], ["crotalo_d", Vector3(0, 0, 34), 0.5, 2]]]}
		&"custodia_siesta": # ronca de pie; cada tanto levanta un solo párpado
			return {"idle": [4.8, [["torso", "e", 0.05, 0, 1], ["torso", Vector3(3, 0, 0), 0, 1], ["cabeza", Vector3(9, 0, 5), 0.15, 1], ["parpado_d0", "p", Vector3(0, 0.05, 0), 0, 1], ["bigote_i", Vector3(0, 0, 8), 0, 2], ["bigote_d", Vector3(0, 0, 8), 0, 2], ["sombrilla", Vector3(2, 8, 2), 0, 1], ["caida", Vector3(0, 0, 8), 0.3, 1]]],
				"walk": [1.5, _bipedo(20, 14) + [["torso", Vector3(2, 5, 6), 0.25, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["cabeza", Vector3(7, 0, 7), 0.4, 1], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(7, 0, 0), 0, 1], ["sombrilla", Vector3(3, 12, 4), 0.2, 1], ["llavero", Vector3(20, 0, 14), 0.3, 1]]],
				"run": [0.85, _bipedo(32, 26) + [["torso", Vector3(5, 7, 9), 0.25, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["cabeza", Vector3(9, 0, 6), 0.4, 1], ["brazo_i", Vector3(38, 0, 0), 0.5, 1], ["brazo_d", Vector3(12, 0, 0), 0, 1], ["sombrilla", Vector3(9, 24, 6), 0.2, 1], ["caida", Vector3(0, 0, 24), 0.4, 1], ["llavero", Vector3(40, 0, 20), 0.3, 1]]]}
		&"escriba_duna": # camina como garza y al apoyar se asegura de que la huella quede entera
			return {"idle": [3.8, [["cuello_0", Vector3(6, 0, 3), 0, 1], ["cuello_1", Vector3(-8, 0, 0), 0.1, 1], ["cabeza", Vector3(8, 14, 0), 0.25, 1], ["calamo_1", Vector3(6, 0, 0), 0, 3], ["antebrazo_d", Vector3(16, 10, 0), 0, 2], ["huella_0", "e", 0.6, 0, 1], ["huella_1", "e", 0.6, 0.5, 1], ["cola", Vector3(6, 0, 0), 0, 1]]],
				"walk": [1.5, _bipedo(26, 30) + [["cadera", "p", Vector3(0, 0.04, 0), 0, 1], ["sello_i", Vector3(12, 0, 0), 0.6, 1], ["sello_d", Vector3(12, 0, 0), 0.1, 1], ["cuello_0", Vector3(12, 0, 0), 0, 2], ["cuello_1", Vector3(-12, 0, 0), 0, 2], ["cola", Vector3(10, 0, 5), 0.3, 1], ["brazo_d", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.75, _bipedo(42, 40) + [["cadera", "p", Vector3(0, 0.1, 0), 0, 1], ["sello_i", Vector3(20, 0, 0), 0.6, 1], ["sello_d", Vector3(20, 0, 0), 0.1, 1], ["torso", Vector3(7, 0, 0), 0.25, 2], ["cuello_0", Vector3(16, 0, 0), 0, 2], ["cola", Vector3(24, 0, 8), 0.3, 1], ["brazo_d", Vector3(30, 0, 0), 0.5, 1]]]}
		&"escudilla_tiempo": # la mesa corre y la loza la espera flotando
			var flota := func(a: float) -> Array: return [["trozo_0", "p", Vector3(0, a, 0), 0, 1], ["trozo_1", "p", Vector3(0, a, 0), 0.12, 1], ["trozo_2", "p", Vector3(0, a, 0), 0.25, 1], ["trozo_3", "p", Vector3(0, a, 0), 0.37, 1], ["trozo_4", "p", Vector3(0, a, 0), 0.5, 1], ["trozo_5", "p", Vector3(0, a, 0), 0.62, 1], ["trozo_6", "p", Vector3(0, a, 0), 0.75, 1], ["trozo_7", "p", Vector3(0, a, 0), 0.87, 1]]
			return {"idle": [3.0, flota.call(0.07) + [["cuchara", Vector3(6, 20, 0), 0, 1], ["gota_0", "p", Vector3(0, 0.16, 0), 0, 1], ["gota_1", "p", Vector3(0, 0.12, 0), 0.4, 1], ["caldo", Vector3(3, 0, 3), 0, 1]]],
				"walk": [0.8, flota.call(0.09) + [["pata_i0", Vector3(24, 0, 0), 0, 1], ["pata_d0", Vector3(24, 0, 0), 0.33, 1], ["pata_x", Vector3(24, 0, 0), 0.66, 1], ["mesa", Vector3(4, 0, 5), 0, 1], ["taza", Vector3(5, 0, 6), 0.3, 1], ["pico_0", Vector3(12, 0, 0), 0, 1], ["pico_2", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.42, flota.call(0.14) + [["pata_i0", Vector3(38, 0, 0), 0, 1], ["pata_d0", Vector3(38, 0, 0), 0.1, 1], ["pata_x", Vector3(38, 0, 0), 0.55, 1], ["mesa", "p", Vector3(0, 0.12, 0), 0, 1], ["mesa", Vector3(8, 0, 0), 0.25, 1], ["taza", Vector3(10, 0, 4), 0.4, 1], ["cuchara", Vector3(16, 0, 10), 0, 1]]]}
		&"iguana_jarro": # la carga no se derrama: el cuerpo ondula y el lomo va derecho
			return {"idle": [3.6, _onda("cola_%d", 5, Vector3(2, 9, 0), 0.12) + [["cuello", Vector3(6, 5, 0), 0, 1], ["cabeza", Vector3(4, 0, 6), 0.2, 1], ["papada", "e", 0.5, 0, 2], ["quijada", Vector3(-5, 0, 0), 0, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0, 1]]],
				"walk": [1.0, _pasos(2, Vector3(0, 24, 8)) + _onda("cola_%d", 5, Vector3(0, 13, 0), 0.12) + [["cuerpo", Vector3(0, 6, 0), 0.25, 1], ["cuello", Vector3(0, -9, 0), 0.25, 1], ["cabeza", Vector3(4, 0, 0), 0, 2]]],
				"run": [0.5, _pasos(2, Vector3(0, 34, 10)) + _onda("cola_%d", 5, Vector3(3, 17, 0), 0.12) + [["cuerpo", Vector3(0, 11, 3), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0, 1], ["cuello", Vector3(5, -14, 0), 0.25, 1], ["papada", Vector3(0, 0, 24), 0, 1]]]}
		&"lagarto_clepsidra": # quieto pierde arena; corriendo la vuelve a juntar arriba
			return {"idle": [3.6, _onda("cola_%d", 4, Vector3(0, 9, 0), 0.12) + [["monton", "e", 0.25, 0, 1], ["carga", "e", 0.25, 0.5, 1], ["cuello", Vector3(5, 10, 0), 0, 1], ["gola", "e", 0.08, 0, 2], ["quijada", Vector3(-6, 0, 0), 0, 1], ["antebrazo_i", Vector3(10, 0, 0), 0, 1], ["antebrazo_d", Vector3(10, 0, 0), 0.4, 1]]],
				"walk": [1.1, _bipedo(26, 22) + _onda("cola_%d", 4, Vector3(0, 12, 0), 0.12) + [["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["bulbo_0", Vector3(3, 5, 4), 0.25, 1], ["cuello", Vector3(7, 0, 0), 0, 2], ["brazo_i", Vector3(12, 0, 0), 0.5, 1], ["brazo_d", Vector3(12, 0, 0), 0, 1]]],
				"run": [0.55, _bipedo(42, 38) + _onda("cola_%d", 4, Vector3(5, 10, 0), 0.12) + [["cadera", "p", Vector3(0, 0.09, 0), 0, 1], ["bulbo_0", Vector3(5, 8, 5), 0.25, 1], ["cuello", Vector3(10, 0, 0), 0, 2], ["gola", Vector3(12, 0, 0), 0.2, 2], ["brazo_i", Vector3(26, 0, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0, 1]]]}
		&"mirlo_ocre": # picotea el aire y el sol del lomo da un diente por paso
			return {"idle": [3.0, [["cabeza", Vector3(6, 26, 0), 0, 1], ["quijada", Vector3(-10, 0, 0), 0, 2], ["sol", Vector3(0, 0, 45), 0, 1], ["timon_1", Vector3(8, 0, 0), 0, 1], ["cuerpo", Vector3(3, 0, 0), 0.2, 1], ["copete_0", Vector3(12, 0, 0), 0, 2], ["copete_1", Vector3(12, 0, 0), 0.1, 2]]],
				"walk": [0.9, _pasos(1, Vector3(23, 0, 0)) + [["cana_i", Vector3(-13, 0, 0), 0.25, 1], ["cana_d", Vector3(-13, 0, 0), 0.75, 1], ["cuello", Vector3(14, 0, 0), 0, 2], ["cabeza", Vector3(-10, 0, 0), 0, 2], ["cuerpo", Vector3(3, 0, 5), 0.25, 1], ["sol", Vector3(0, 0, 45), 0, 1]]],
				"run": [0.46, _pasos(1, Vector3(44, 0, 0)) + [["cana_i", Vector3(-30, 0, 0), 0.25, 1], ["cana_d", Vector3(-30, 0, 0), 0.75, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0, 1], ["cuerpo", Vector3(6, 0, 6), 0.25, 1], ["ala_i", Vector3(0, 0, -34), 0, 1], ["ala_d", Vector3(0, 0, 34), 0, 1], ["cuello", Vector3(18, 0, 0), 0, 2], ["timon_1", Vector3(14, 0, 0), 0, 1]]]}
		&"moneda_ultima": # se tambalea como moneda que está por caer y las manos la enderezan
			var manos := func(a: float) -> Array: return [["mano_i0", Vector3(0, 0, a), 0, 1], ["mano_d0", Vector3(0, 0, a), 0.5, 1], ["mano_i1", Vector3(a, 0, 0), 0.2, 1], ["mano_d1", Vector3(a, 0, 0), 0.7, 1], ["mano_i2", Vector3(0, 0, a), 0.4, 1], ["mano_d2", Vector3(0, 0, a), 0.9, 1]]
			return {"idle": [3.0, manos.call(9.0) + [["disco", Vector3(4, 8, 0), 0, 1], ["garra_i0", Vector3(20, 0, 0), 0, 1], ["garra_d1", Vector3(20, 0, 0), 0.4, 1], ["ojo", "e", 0.3, 0, 1]]],
				"walk": [0.9, manos.call(14.0) + [["muslo_i", Vector3(26, 0, 0), 0, 1], ["muslo_d", Vector3(26, 0, 0), 0.5, 1], ["disco", Vector3(3, 0, 7), 0.25, 1], ["disco", "p", Vector3(0, 0.04, 0), 0, 1]]],
				"run": [0.45, manos.call(26.0) + [["muslo_i", Vector3(42, 0, 0), 0, 1], ["muslo_d", Vector3(42, 0, 0), 0.5, 1], ["disco", Vector3(8, 14, 13), 0.25, 1], ["disco", "p", Vector3(0, 0.09, 0), 0, 1]]]}
		&"pesador_ayer": # gira la base de a un tercio y los platillos discuten el paso
			var platos := func(a: float) -> Array: return [["cruz", Vector3(0, 0, a * 0.45), 0, 1], ["cadena_0", Vector3(a, 0, a * 0.4), 0.2, 1], ["cadena_1", Vector3(a, 0, a * 0.4), 0.7, 1], ["fiel", Vector3(0, 0, a), 0.1, 1]]
			return {"idle": [3.8, platos.call(9.0) + [["torso", Vector3(2, 6, 0), 0, 1], ["cabeza", Vector3(0, 10, 0), 0.3, 1], ["grano", "p", Vector3(0, 0.12, 0), 0, 1]]],
				"walk": [1.2, platos.call(16.0) + [["base", Vector3(0, 14, 4), 0, 1], ["base", "p", Vector3(0, 0.05, 0), 0, 1], ["torso", Vector3(4, -10, 0), 0, 1], ["bolsa", Vector3(12, 0, 8), 0.2, 1]]],
				"run": [0.65, platos.call(28.0) + [["base", Vector3(5, 22, 6), 0, 1], ["base", "p", Vector3(0, 0.12, 0), 0, 1], ["torso", Vector3(8, -16, 0), 0, 1], ["cabeza", Vector3(0, 0, 8), 0.3, 1], ["bolsa", Vector3(26, 0, 14), 0.2, 1]]]}
		&"polvo_azul": # cada anillo gira a su hora y las agujas robadas no se ponen de acuerdo
			return {"idle": [4.0, [["nucleo", "p", Vector3(0.04, 0.1, 0.04), 0, 1], ["giro_0", Vector3(5, 60, 0), 0, 1], ["giro_1", Vector3(0, -70, 5), 0.1, 1], ["giro_2", Vector3(5, 80, 0), 0.2, 1], ["giro_3", Vector3(0, -80, 5), 0.3, 1], ["horario", Vector3(0, 0, 60), 0, 1], ["minutero", Vector3(0, 0, 80), 0.3, 2], ["chispa", "e", 0.5, 0, 2]]],
				"walk": [1.4, [["nucleo", "p", Vector3(0.1, 0.12, 0), 0, 1], ["nucleo", Vector3(6, 0, 7), 0.25, 1], ["giro_0", Vector3(0, 80, 6), 0, 1], ["giro_1", Vector3(6, -80, 0), 0, 1], ["giro_3", Vector3(8, 80, 0), 0, 1], ["giro_5", "p", Vector3(0.12, 0, 0.12), 0, 1], ["brazo_i", Vector3(16, 0, 0), 0, 1], ["brazo_d", Vector3(16, 0, 0), 0.5, 1], ["minutero", Vector3(0, 0, 80), 0, 1]]],
				"run": [0.7, [["nucleo", "p", Vector3(0.16, 0.16, 0), 0, 1], ["nucleo", Vector3(10, 0, 12), 0.25, 1], ["giro_0", Vector3(0, 85, 10), 0, 1], ["giro_1", Vector3(10, -85, 0), 0, 1], ["giro_2", Vector3(0, 85, 10), 0.2, 1], ["giro_5", "p", Vector3(0.2, 0, 0.2), 0, 1], ["brazo_i", Vector3(34, 0, 0), 0, 1], ["brazo_d", Vector3(34, 0, 0), 0, 1], ["rueda_0", Vector3(0, 0, 80), 0, 1]]]}
		&"rey_instante": # la torre de coronas se cae a cada paso y nunca termina de caerse
			var torre := func(a: float) -> Array: return [["corona_0", Vector3(0, 0, a), 0, 1], ["corona_1", Vector3(a * 0.6, 0, a), 0.1, 1], ["corona_2", Vector3(0, 0, a), 0.2, 1], ["corona_3", Vector3(a * 0.6, 0, a), 0.3, 1]]
			return {"idle": [3.0, torre.call(3.0) + [["latido", "e", 0.6, 0, 3], ["horario", Vector3(0, 0, 20), 0, 1], ["minutero", Vector3(0, 0, 60), 0, 1], ["cabeza", Vector3(4, 12, 0), 0.2, 1], ["barba", Vector3(5, 0, 4), 0.3, 1], ["antebrazo_i", Vector3(10, 0, 0), 0, 1], ["manto", Vector3(2, 0, 2), 0, 1]]],
				"walk": [1.3, _bipedo(24, 20) + torre.call(5.0) + [["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["torso", Vector3(2, 6, 3), 0.25, 1], ["manto", Vector3(6, 0, 5), 0.4, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["cetro", Vector3(8, 0, 0), 0, 1], ["minutero", Vector3(0, 0, 60), 0, 1]]],
				"run": [0.7, _bipedo(38, 36) + torre.call(8.0) + [["cadera", "p", Vector3(0, 0.07, 0), 0, 1], ["torso", Vector3(5, 9, 4), 0.25, 1], ["manto", Vector3(12, 0, 6), 0.4, 1], ["brazo_i", Vector3(38, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0, 1], ["barba", Vector3(20, 0, 8), 0.3, 1], ["esfera", Vector3(0, 0, 14), 0, 1]]]}
		&"toldo_plegado": # zancos de carpa: los dobleces respiran la plaza que llevan adentro
			var tela := func(a: float) -> Array: return [["doblez_0", Vector3(a, 0, 0), 0, 1], ["doblez_1", Vector3(-a, 0, 0), 0.05, 1], ["doblez_2", Vector3(a, 0, 0), 0.1, 1], ["doblez_3", Vector3(-a, 0, 0), 0.15, 1], ["doblez_4", Vector3(a, 0, 0), 0.2, 1], ["doblez_5", Vector3(-a, 0, 0), 0.25, 1], ["doblez_6", Vector3(a, 0, 0), 0.3, 1]]
			return {"idle": [4.2, tela.call(4.0) + [["viga", "p", Vector3(0, 0.02, 0), 0, 1], ["faldon", Vector3(8, 0, 0), 0, 1], ["caida", Vector3(6, 0, 0), 0.3, 1], ["viento_i", Vector3(8, 0, 6), 0, 1], ["viento_d", Vector3(8, 0, 6), 0.5, 1], ["farolito", "e", 0.3, 0, 2]]],
				"walk": [1.4, _pasos(2, Vector3(17, 0, 0)) + tela.call(8.0) + [["viga", Vector3(3, 0, 4), 0.25, 1], ["cana_i0", Vector3(-10, 0, 0), 0.2, 1], ["cana_d0", Vector3(-10, 0, 0), 0.7, 1], ["viento_i", Vector3(20, 0, 8), 0.2, 1], ["viento_d", Vector3(20, 0, 8), 0.7, 1], ["faldon", Vector3(10, 0, 0), 0, 1]]],
				"run": [0.75, _pasos(2, Vector3(27, 0, 0)) + tela.call(14.0) + [["viga", "p", Vector3(0, 0.08, 0), 0, 1], ["viga", Vector3(6, 0, 6), 0.25, 1], ["viento_i", Vector3(44, 0, 14), 0.2, 1], ["viento_d", Vector3(44, 0, 14), 0.7, 1], ["faldon", Vector3(20, 0, 0), 0, 1], ["caida", Vector3(20, 0, 0), 0.3, 1]]]}
		&"torno_solar": # da manija para caminar: una vuelta, cuatro pasos
			return {"idle": [3.2, [["tambor", Vector3(14, 0, 0), 0, 1], ["manivela_i", Vector3(24, 0, 0), 0.1, 1], ["manivela_d", Vector3(24, 0, 0), 0.1, 1], ["disco", Vector3(4, 0, 8), 0, 1], ["cabo", Vector3(12, 0, 6), 0.3, 1], ["cara", "e", 0.12, 0, 2]]],
				"walk": [1.1, _pasos(2, Vector3(20, 0, 0)) + [["cana_i0", Vector3(-10, 0, 0), 0.2, 1], ["cana_d0", Vector3(-10, 0, 0), 0.7, 1], ["tambor", Vector3(40, 0, 0), 0, 1], ["manivela_i", Vector3(70, 0, 0), 0, 1], ["manivela_d", Vector3(70, 0, 0), 0.5, 1], ["disco", Vector3(5, 0, 6), 0.25, 1], ["cabo", Vector3(20, 0, 0), 0.4, 1]]],
				"run": [0.55, _pasos(2, Vector3(32, 0, 0)) + [["eje", "p", Vector3(0, 0.08, 0), 0, 1], ["eje", Vector3(0, 0, 5), 0.25, 1], ["tambor", Vector3(70, 0, 0), 0, 1], ["manivela_i", Vector3(84, 0, 0), 0, 1], ["manivela_d", Vector3(84, 0, 0), 0.5, 1], ["disco", Vector3(8, 0, 14), 0.25, 1], ["cabo", Vector3(44, 0, 10), 0.4, 1]]]}
		&"uva_piedra": # cada uva pesa por su lado; las raíces tantean antes de apoyar
			var uvas := func(a: float) -> Array: return [["uva_00", Vector3(0, 0, a), 0, 1], ["racimo", Vector3(a, 0, a * 0.8), 0.2, 1], ["uva_20", "p", Vector3(0, 0, 0.012), 0, 2], ["uva_31", "p", Vector3(0.012, 0, 0), 0, 2]]
			return {"idle": [3.8, uvas.call(3.0) + [["tallo_0", Vector3(2, 0, 2), 0, 1], ["hoja_0", Vector3(6, 0, 0), 0, 1], ["hoja_2", Vector3(6, 0, 0), 0.3, 1], ["hoja_3", Vector3(6, 0, 0), 0.6, 1], ["zarcillo", Vector3(0, 0, 14), 0, 1], ["antebrazo_i", Vector3(10, 0, 0), 0, 1], ["antebrazo_d", Vector3(10, 0, 0), 0.5, 1]]],
				"walk": [1.2, _pasos(2, Vector3(20, 0, 10)) + uvas.call(6.0) + [["tallo_0", Vector3(4, 0, 6), 0.25, 1], ["cepa", "p", Vector3(0, 0.03, 0), 0, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0, 1]]],
				"run": [0.65, _pasos(2, Vector3(32, 0, 12)) + uvas.call(10.0) + [["tallo_0", Vector3(8, 0, 9), 0.25, 1], ["cepa", "p", Vector3(0, 0.08, 0), 0, 1], ["brazo_i", Vector3(34, 0, 0), 0.5, 1], ["brazo_d", Vector3(34, 0, 0), 0, 1], ["antebrazo_i", Vector3(20, 0, 0), 0.6, 1], ["antebrazo_d", Vector3(20, 0, 0), 0.1, 1]]]}
	return {}


# --- Golpes ---

## Los gestos propios. El golpe cae siempre en el segundo 1.0: el motor estira el gesto hasta que dura lo que dura la preparación.
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"abanico_sed": # se cierra de golpe sobre el que tiene enfrente / se abre varilla por varilla
			hit = "abierto"
			var cierra := {"abierto": Vector3(-52, 0, 0), "cadera": Vector3(-6, 0, 0), "muslo_i": Vector3(20, 0, 0)}
			var abre := {"abierto": Vector3(-24, 0, 0), "lengua": Vector3(40, 0, 0)}
			for k in 9:
				cierra["varilla_%d" % k] = Vector3(0, 0, 14.0 * (k - 4))
				abre["varilla_%d" % k] = Vector3(0, 0, -3.0 * (k - 4))
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"abierto": Vector3(20, 0, 0), "cadera": Vector3(4, 0, 0)}], [1.0, cierra], [1.2, cierra], [1.5, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"abierto": Vector3(14, -60, 0), "e:boca": Vector3(1.4, 1.8, 1)}], [1.0, abre], [1.5, {"abierto": Vector3(-24, 46, 0), "lengua": Vector3(60, 0, 0)}], [2.1, {"abierto": Vector3(-20, -40, 0), "lengua": Vector3(60, 0, 0)}], [2.8, {}]]]
		&"acordeon_duna": # baja el teclado como un martinete / se estira entero y sopla
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.1), "teclado": Vector3(30, 0, 0)}], [1.0, {"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.02, -0.12), "teclado": Vector3(-24, 0, 0), "p:teclado": Vector3(0, -0.06, -0.12)}], [1.2, {"cuerpo": Vector3(-6, 0, 0), "teclado": Vector3(10, 0, 0)}], [1.5, {}]]]
			var lleno := {"p:pecho": Vector3(0, 0.04, -0.3), "p:anca": Vector3(0, 0, 0.3), "pecho": Vector3(12, 0, 0)}
			var vacio := {"p:pecho": Vector3(0, 0, 0.06), "p:anca": Vector3(0, 0, -0.06), "pecho": Vector3(-14, 0, 0), "cola": Vector3(-60, 0, 0)}
			for k in 6:
				lleno["p:pliegue_%d" % k] = Vector3(0, 0, 0.12 * k - 0.3)
				lleno["e:pliegue_%d" % k] = Vector3(1.12, 1.1, 1.9)
				vacio["p:pliegue_%d" % k] = Vector3(0, 0, 0.05 - 0.02 * k)
			o["attack_b"] = [2.8, [[0.0, {}], [0.75, lleno], [1.0, vacio], [1.5, lleno], [2.0, vacio], [2.8, {}]]]
		&"alacran_grifo": # la gota cae por encima de la cabeza / se afirma y la cola barre a chorro
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.65, {"cola_0": Vector3(-20, 0, 0), "cola_1": Vector3(10, 0, 0), "cola_3": Vector3(20, 0, 0), "cuerpo": Vector3(6, 0, 0), "e:gota": Vector3(2.2, 1.6, 2.2)}], [1.0, {"cola_0": Vector3(-30, 0, 0), "cola_1": Vector3(-28, 0, 0), "cola_2": Vector3(-14, 0, 0), "cola_3": Vector3(10, 0, 0), "cuerpo": Vector3(-6, 0, 0), "p:gota": Vector3(0, -0.2, 0)}], [1.4, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.4, {"volante": Vector3(0, 120, 0), "brazo_i": Vector3(0, 0, 24), "brazo_d": Vector3(0, 0, 24)}], [0.75, {"volante": Vector3(0, 240, 0), "cola_0": Vector3(-10, -40, 0), "cola_3": Vector3(16, 0, 0), "e:gota": Vector3(1.8, 1.8, 1.8)}], [1.0, {"volante": Vector3(0, 360, 0), "cola_0": Vector3(-16, -40, 0), "cola_3": Vector3(26, 0, 0), "e:gota": Vector3(1.4, 3.4, 1.4)}],
				[2.2, {"volante": Vector3(0, 360, 0), "cola_0": Vector3(-16, 50, 0), "cola_3": Vector3(26, 0, 0), "e:gota": Vector3(1.4, 3.4, 1.4)}], [3.0, {"volante": Vector3(0, 360, 0)}]]]
		&"alfombra_larga": # pega el tirón y deja caer el rollo / se desenrolla para adelante, legua tras legua
			hit = "cuello_1"
			o["attack_a"] = [1.6, [[0.0, {}], [0.6, {"cuello_0": Vector3(24, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(16, 0, 0), "rollo": Vector3(90, 0, 0)}], [1.0, {"cuello_0": Vector3(-26, 0, 0), "cuello_1": Vector3(-28, 0, 0), "cuello_2": Vector3(-12, 0, 0), "rollo": Vector3(-40, 0, 0), "tramo_1": Vector3(-8, 0, 0)}], [1.2, {"cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-30, 0, 0), "cuello_2": Vector3(-20, 0, 0), "rollo": Vector3(-60, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"cuello_0": Vector3(14, 0, 0), "cuello_1": Vector3(10, 0, 0), "rollo": Vector3(120, 0, 0), "tramo_2": Vector3(-14, 0, 0), "tramo_3": Vector3(14, 0, 0)}], [1.0, {"cuello_0": Vector3(-34, 0, 0), "cuello_1": Vector3(-20, 0, 0), "rollo": Vector3(0, 0, 0)}], [1.6, {"cuello_0": Vector3(-36, 24, 0), "cuello_1": Vector3(-22, 0, 0), "rollo": Vector3(-120, 0, 0)}], [2.2, {"cuello_0": Vector3(-34, -24, 0), "cuello_1": Vector3(-20, 0, 0), "rollo": Vector3(-240, 0, 0)}], [3.0, {"rollo": Vector3(-360, 0, 0)}]]]
		&"avispa_aljibe": # clava, pasa de largo y clava al volver / sacude el cántaro y suelta doce gotas
			hit = "torax"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"p:torax": Vector3(0, 0.3, 0.2), "torax": Vector3(24, 0, 0), "peciolo": Vector3(20, 0, 0), "argolla": Vector3(-30, 0, 0)}], [1.0, {"p:torax": Vector3(0, -0.1, -0.35), "torax": Vector3(16, 0, 0), "peciolo": Vector3(70, 0, 0), "cantaro": Vector3(24, 0, 0), "argolla": Vector3(40, 0, 0)}], [1.2, {"p:torax": Vector3(0, 0.1, -0.2), "torax": Vector3(0, 70, 0), "peciolo": Vector3(50, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"p:torax": Vector3(0, 0.36, 0), "cantaro": Vector3(-30, 0, 0), "e:panza": Vector3(1.2, 1.2, 1.2), "argolla": Vector3(-50, 0, 0)}], [1.0, {"p:torax": Vector3(0, 0.2, 0), "cantaro": Vector3(40, 0, 0), "e:panza": Vector3(0.85, 0.85, 1.1), "argolla": Vector3(94, 0, 0), "baldecito": Vector3(40, 0, 0)}], [1.6, {"torax": Vector3(0, 0, 24), "cantaro": Vector3(20, 0, 0), "argolla": Vector3(60, 0, 0)}], [2.1, {"torax": Vector3(0, 0, -24), "cantaro": Vector3(20, 0, 0)}], [2.8, {}]]]
		&"baldista": # le baja el asa por la cabeza / gira los brazos como noria y va volcando
			hit = "tina"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"tina": Vector3(14, 0, 0), "asa_i": Vector3(30, 0, 0), "asa_d": Vector3(30, 0, 0), "p:agarre": Vector3(0, -0.1, 0.4), "agarre": Vector3(30, 0, 0), "brazo_i": Vector3(-30, 0, 0), "brazo_d": Vector3(-30, 0, 0)}], [1.0, {"tina": Vector3(-20, 0, 0), "asa_i": Vector3(-86, 0, 0), "asa_d": Vector3(-86, 0, 0), "p:agarre": Vector3(0, -0.62, -0.64), "agarre": Vector3(-86, 0, 0), "agua": Vector3(-8, 0, 0)}], [1.2, {"tina": Vector3(-16, 0, 0), "asa_i": Vector3(-78, 0, 0), "asa_d": Vector3(-78, 0, 0), "p:agarre": Vector3(0, -0.55, -0.64), "agarre": Vector3(-78, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"tina": Vector3(12, 0, 0), "brazo_i": Vector3(110, 0, 0), "brazo_d": Vector3(-60, 0, 0), "e:agua": Vector3(1, 3, 1)}], [1.0, {"tina": Vector3(-34, 0, 0), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(60, 0, 0), "agua": Vector3(-14, 0, 0), "e:chorro": Vector3(3, 3, 3)}], [1.6, {"tina": Vector3(-14, 0, 26), "brazo_i": Vector3(-60, 0, 0), "brazo_d": Vector3(130, 0, 0)}], [2.2, {"tina": Vector3(-14, 0, -26), "brazo_i": Vector3(60, 0, 0), "brazo_d": Vector3(20, 0, 0)}], [3.0, {}]]]
		&"cuerda_danza": # se enlaza sobre sí misma y aprieta / toca la flauta y ondula hasta el piso
			hit = "vuelta_2"
			var recoge := {"cabeza": Vector3(-20, 0, 0)}
			var lanza := {"cabeza": Vector3(20, 0, 0), "lazo_0": Vector3(0, 0, 30), "lazo_1": Vector3(0, 0, -30)}
			var ola_a := {"cabeza": Vector3(0, 40, 0), "flauta": Vector3(0, 30, 20)}
			var ola_b := {"cabeza": Vector3(0, -40, 0), "flauta": Vector3(0, -30, -20)}
			for k in 8:
				recoge["vuelta_%d" % k] = Vector3(12.0 if k < 4 else -20.0, 0, 0)
				lanza["vuelta_%d" % k] = Vector3(-9.0 if k < 4 else -15.0, 0, 0)
				ola_a["vuelta_%d" % k] = Vector3(-7, 0, 22.0 * sin(k * 1.1))
				ola_b["vuelta_%d" % k] = Vector3(-7, 0, -22.0 * sin(k * 1.1))
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, recoge], [1.0, lanza], [1.2, lanza], [1.5, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, recoge], [1.0, ola_a], [1.5, ola_b], [2.0, ola_a], [2.4, ola_b], [3.0, {}]]]
		&"custodia_siesta": # apoya la alabarda y cierra los ojos / levanta los cuatro párpados
			o["attack_a"] = [1.7, [[0.0, {}], [0.7, {"torso": Vector3(10, -16, 0), "brazo_d": Vector3(56, 0, 10), "antebrazo_d": Vector3(30, 0, 0), "brazo_i": Vector3(40, 0, -40), "p:parpado_i0": Vector3(0, 0.08, 0), "p:parpado_d0": Vector3(0, 0.08, 0)}], [1.0, {"torso": Vector3(-16, 10, 0), "brazo_d": Vector3(20, 0, -10), "antebrazo_d": Vector3(-20, 0, 0), "palo": Vector3(-46, 0, 0), "brazo_i": Vector3(70, 0, 10), "cabeza": Vector3(-14, 0, 0)}], [1.3, {"torso": Vector3(-14, 8, 0), "brazo_d": Vector3(18, 0, -10), "antebrazo_d": Vector3(-20, 0, 0), "palo": Vector3(-42, 0, 0), "brazo_i": Vector3(60, 0, 10)}], [1.7, {}]]]
			var despierta := {"torso": Vector3(8, 0, 0), "cabeza": Vector3(6, 0, 0), "p:cabeza": Vector3(0, 0.05, 0), "sombrilla": Vector3(0, 100, 0), "brazo_i": Vector3(10, 0, 40), "p:parpado_i0": Vector3(0, 0.1, 0), "p:parpado_d0": Vector3(0, 0.1, 0), "p:parpado_i1": Vector3(0, 0.07, 0), "p:parpado_d1": Vector3(0, 0.07, 0), "e:ojo_i0": Vector3(1.3, 1.3, 1.1), "e:ojo_d0": Vector3(1.3, 1.3, 1.1)}
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"torso": Vector3(-6, 0, 0), "cabeza": Vector3(-24, 0, 10), "brazo_d": Vector3(10, 0, 0)}], [1.0, despierta], [2.2, {"torso": Vector3(6, 0, 0), "cabeza": Vector3(4, 30, 0), "sombrilla": Vector3(0, 230, 0), "brazo_i": Vector3(10, 0, 30), "p:parpado_i0": Vector3(0, 0.1, 0), "p:parpado_d0": Vector3(0, 0.1, 0)}], [3.0, {"sombrilla": Vector3(0, 360, 0)}]]]
		&"escriba_duna": # da el paso que ibas a dar vos / moja el cálamo y firma el piso
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"cadera": Vector3(6, 0, 0), "muslo_d": Vector3(50, 0, 0), "pierna_d": Vector3(-30, 0, 0), "cuello_0": Vector3(14, 0, 0)}], [1.0, {"cadera": Vector3(-8, 0, 0), "p:cadera": Vector3(0, -0.06, -0.3), "muslo_d": Vector3(24, 0, 0), "pierna_d": Vector3(4, 0, 0), "muslo_i": Vector3(-26, 0, 0), "pierna_i": Vector3(6, 0, 0), "cuello_0": Vector3(-16, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.4, {"antebrazo_i": Vector3(20, 0, 0), "cuello_0": Vector3(-20, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [0.7, {"cuello_0": Vector3(26, 0, 0), "cabeza": Vector3(10, -20, 0), "brazo_d": Vector3(60, 0, 30)}], [1.0, {"torso": Vector3(-34, 0, 0), "cuello_0": Vector3(-50, 0, 0), "cabeza": Vector3(-36, 0, 0), "calamo_1": Vector3(20, 0, 0), "brazo_d": Vector3(-30, 0, 30), "cola": Vector3(30, 0, 0)}], [1.4, {"torso": Vector3(-34, 24, 0), "cuello_0": Vector3(-50, 0, 0), "cabeza": Vector3(-36, 20, 0)}], [1.9, {"torso": Vector3(-34, -24, 0), "cuello_0": Vector3(-50, 0, 0), "cabeza": Vector3(-36, -20, 0)}], [2.6, {}]]]
		&"escudilla_tiempo": # se pone la taza de sombrero y golpea con el borde / estalla y se arrepiente
			hit = "mesa"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"p:taza": Vector3(0, 0.34, 0), "taza": Vector3(40, 0, 0), "mesa": Vector3(-6, 0, 0)}], [1.0, {"p:taza": Vector3(0, 0.02, -0.2), "taza": Vector3(-70, 0, 0), "mesa": Vector3(-14, 0, 0), "p:mesa": Vector3(0, -0.02, -0.12)}], [1.4, {}]]]
			var rota := {"p:mesa": Vector3(0, -0.02, 0), "p:cuchara": Vector3(0.2, 0.4, 0.2), "e:caldo": Vector3(1.5, 2, 1.5)}
			var junta := {"p:mesa": Vector3(0, 0.05, 0), "cuchara": Vector3(0, 90, 0)}
			for k in 8:
				rota["p:trozo_%d" % k] = Vector3(0, 0.16 + 0.05 * (k % 3), 0.62)
				rota["trozo_%d" % k] = Vector3(80, 0, 40)
				junta["p:trozo_%d" % k] = Vector3(0, -0.02, -0.04)
				junta["trozo_%d" % k] = Vector3(-26, 0, 0)
			o["attack_b"] = [2.8, [[0.0, {}], [0.75, rota], [1.0, rota], [1.9, junta], [2.2, junta], [2.8, {}]]]
		&"iguana_jarro": # inclina el cuello y sirve / gira en el lugar y la cola gotea la vuelta entera
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(8, 0, 0), "cuello": Vector3(34, 0, 0), "cabeza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.02, 0.1)}], [1.0, {"cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-20, 0, 0), "cabeza": Vector3(-16, 0, 0), "quijada": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, 0.03, -0.16), "e:papada": Vector3(1, 1.6, 1.3)}], [1.4, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(0, -40, 0), "cola_0": Vector3(8, -26, 0), "cola_1": Vector3(0, -20, 0), "cola_2": Vector3(0, -20, 0), "cuello": Vector3(0, 40, 0)}], [1.0, {"cuerpo": Vector3(0, 90, 0), "cola_0": Vector3(8, 24, 0), "cola_1": Vector3(0, 20, 0), "cola_2": Vector3(0, 20, 0)}], [1.3, {"cuerpo": Vector3(0, 220, 0), "cola_0": Vector3(8, 24, 0), "cola_1": Vector3(0, 20, 0)}], [1.7, {"cuerpo": Vector3(0, 350, 0), "cola_0": Vector3(4, 14, 0)}], [2.6, {"cuerpo": Vector3(0, 360, 0)}]]]
		&"lagarto_clepsidra": # muerde, espera a que caiga la arena y muerde de nuevo / se da vuelta el vientre
			hit = "bulbo_0"
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"bulbo_0": Vector3(14, 0, 0), "cuello": Vector3(24, 0, 0), "brazo_i": Vector3(-20, 0, 0), "brazo_d": Vector3(-20, 0, 0)}], [1.0, {"bulbo_0": Vector3(-16, 0, 0), "cuello": Vector3(-26, 0, 0), "quijada": Vector3(-30, 0, 0), "cola_0": Vector3(12, 0, 0), "muslo_d": Vector3(14, 0, 0)}], [1.35, {"bulbo_0": Vector3(12, 0, 0), "cuello": Vector3(30, 0, 0), "e:monton": Vector3(1.05, 1.4, 1.05), "e:carga": Vector3(0.6, 0.5, 0.6)}], [1.6, {"bulbo_0": Vector3(-24, 0, 0), "cuello": Vector3(-30, 0, 0), "quijada": Vector3(-36, 0, 0)}], [1.9, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"bulbo_0": Vector3(10, -40, 0), "brazo_i": Vector3(0, 0, 60), "brazo_d": Vector3(0, 0, 60), "e:gola": Vector3(1.2, 1, 1.2)}], [1.0, {"bulbo_0": Vector3(0, 60, 0), "brazo_i": Vector3(0, 0, 80), "brazo_d": Vector3(0, 0, 80), "gola": Vector3(0, 60, 0), "e:gola": Vector3(1.4, 1, 1.4), "cola_0": Vector3(0, -30, 0)}], [1.6, {"bulbo_0": Vector3(0, -40, 0), "gola": Vector3(0, 150, 0), "e:gola": Vector3(1.3, 1, 1.3), "cola_0": Vector3(0, 30, 0)}], [2.1, {"bulbo_0": Vector3(0, 40, 0), "gola": Vector3(0, 240, 0), "e:gola": Vector3(1.3, 1, 1.3)}], [2.8, {"gola": Vector3(0, 360, 0)}]]]
		&"mirlo_ocre": # chifla abriendo el pico en ve / alza el sol y lo hace correr por el cielo
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(12, 0, 0), "cuello": Vector3(24, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30)}], [1.0, {"cuerpo": Vector3(-14, 0, 0), "cuello": Vector3(-30, 0, 0), "cabeza": Vector3(10, 0, 0), "quijada": Vector3(-34, 0, 0), "ala_i": Vector3(0, 0, -60), "ala_d": Vector3(0, 0, 60)}], [1.4, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"cuerpo": Vector3(16, 0, 0), "cuello": Vector3(26, 0, 0), "p:sol": Vector3(0, 0.3, 0), "e:sol": Vector3(1.3, 1.3, 1)}], [1.0, {"cuerpo": Vector3(10, 0, 0), "cuello": Vector3(30, 0, 0), "quijada": Vector3(-30, 0, 0), "p:sol": Vector3(-0.4, 0.4, 0), "e:sol": Vector3(1.5, 1.5, 1), "sol": Vector3(0, 0, 60), "ala_i": Vector3(0, 0, -80), "ala_d": Vector3(0, 0, 80)}], [1.7, {"cuerpo": Vector3(10, 0, 0), "cuello": Vector3(30, 0, 0), "quijada": Vector3(-20, 0, 0), "p:sol": Vector3(0, 0.55, 0), "e:sol": Vector3(1.5, 1.5, 1), "sol": Vector3(0, 0, 180)}], [2.3, {"cuello": Vector3(10, 0, 0), "p:sol": Vector3(0.4, 0.4, 0), "sol": Vector3(0, 0, 300)}], [3.0, {"sol": Vector3(0, 0, 360)}]]]
		&"moneda_ultima": # se pone de canto y se deja caer para un lado / gira sobre el canto hasta quedarse sin fuerza
			hit = "disco"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"disco": Vector3(14, 80, 0), "p:disco": Vector3(0, 0.2, 0.1)}], [1.0, {"disco": Vector3(-6, 80, -16), "p:disco": Vector3(0, -0.02, -0.4), "mano_i0": Vector3(0, 0, 30), "mano_d0": Vector3(0, 0, 30)}], [1.3, {"disco": Vector3(-20, 30, 0), "p:disco": Vector3(0, 0, -0.2)}], [1.6, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.4, {"disco": Vector3(0, 100, 0), "p:disco": Vector3(0, 0.1, 0)}], [0.7, {"disco": Vector3(0, 220, 0), "p:disco": Vector3(0, 0.2, 0)}], [1.0, {"disco": Vector3(0, 360, 6), "p:disco": Vector3(0, 0.04, 0)}], [1.5, {"disco": Vector3(8, 480, 0), "p:disco": Vector3(0, 0.04, 0)}], [2.0, {"disco": Vector3(8, 600, 0), "p:disco": Vector3(0, 0.02, 0)}], [2.6, {"disco": Vector3(-14, 700, 0)}], [3.0, {"disco": Vector3(0, 720, 0)}]]]
		&"pesador_ayer": # descarga un platillo y después el otro / la cruz oscila cada vez más rápido
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"torso": Vector3(6, 24, 0), "cruz": Vector3(0, 0, 26), "cadena_0": Vector3(30, 0, 0), "cadena_1": Vector3(-20, 0, 0)}], [1.0, {"torso": Vector3(-14, -40, 0), "cruz": Vector3(0, 0, -20), "cadena_1": Vector3(50, 0, 0), "fiel": Vector3(0, 0, -40)}], [1.3, {"torso": Vector3(-12, 40, 0), "cruz": Vector3(0, 0, 20), "cadena_0": Vector3(50, 0, 0), "fiel": Vector3(0, 0, 40)}], [1.6, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"torso": Vector3(8, 0, 0), "p:torso": Vector3(0, 0.1, 0), "cruz": Vector3(0, 0, 30), "fiel": Vector3(0, 0, 50)}], [1.0, {"torso": Vector3(-6, 0, 0), "cruz": Vector3(0, 0, -34), "fiel": Vector3(0, 0, -50), "cadena_0": Vector3(0, 0, 34), "cadena_1": Vector3(0, 0, 34)}], [1.6, {"cruz": Vector3(0, 0, 30), "fiel": Vector3(0, 0, 46), "cadena_0": Vector3(0, 0, -30), "cadena_1": Vector3(0, 0, -30)}], [2.1, {"cruz": Vector3(0, 0, -24), "fiel": Vector3(0, 0, -36), "cadena_0": Vector3(0, 0, 24), "cadena_1": Vector3(0, 0, 24)}], [2.5, {"cruz": Vector3(0, 0, 16), "fiel": Vector3(-60, 0, 0)}], [3.2, {}]]]
		&"polvo_azul": # se aprieta y revienta en motas / se hamaca entero, colgado de un péndulo que no está
			hit = "nucleo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.65, {"e:nucleo": Vector3(0.7, 0.7, 0.7), "giro_0": Vector3(0, 100, 0), "giro_1": Vector3(0, -100, 0), "brazo_i": Vector3(0, 0, -30), "brazo_d": Vector3(0, 0, -30)}], [1.0, {"e:nucleo": Vector3(1.35, 1.25, 1.35), "giro_0": Vector3(0, 220, 0), "giro_1": Vector3(0, -220, 0), "brazo_i": Vector3(0, 0, 40), "brazo_d": Vector3(0, 0, 40), "minutero": Vector3(0, 0, -120)}], [1.4, {"giro_0": Vector3(0, 360, 0), "giro_1": Vector3(0, -360, 0)}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"p:nucleo": Vector3(-0.3, 0.25, 0), "nucleo": Vector3(0, 0, 40), "horario": Vector3(0, 0, -40), "minutero": Vector3(0, 0, 76)}], [1.0, {"p:nucleo": Vector3(0, 0, -0.1), "nucleo": Vector3(0, 0, 0), "brazo_i": Vector3(50, 0, 0), "brazo_d": Vector3(50, 0, 0), "e:chispa": Vector3(1.8, 1.8, 1.8)}], [1.4, {"p:nucleo": Vector3(0.3, 0.25, 0), "nucleo": Vector3(0, 0, -40)}], [1.9, {"p:nucleo": Vector3(-0.3, 0.2, 0), "nucleo": Vector3(0, 0, 36)}], [2.4, {"p:nucleo": Vector3(0.25, 0.15, 0), "nucleo": Vector3(0, 0, -28)}], [3.0, {}]]]
		&"rey_instante": # clava el cetro donde estabas hace un momento / da cuerda a su esfera y la deja correr
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"torso": Vector3(8, -28, 0), "brazo_d": Vector3(-20, 0, 20), "antebrazo_d": Vector3(60, 0, 0), "muslo_d": Vector3(-14, 0, 0)}], [1.0, {"torso": Vector3(-16, 26, 0), "brazo_d": Vector3(60, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "cetro": Vector3(-50, 0, 0), "muslo_i": Vector3(26, 0, 0), "pierna_i": Vector3(-20, 0, 0), "corona_1": Vector3(0, 0, 14)}], [1.4, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"torso": Vector3(8, 0, 0), "brazo_i": Vector3(120, 0, 10), "brazo_d": Vector3(70, 0, 20), "horario": Vector3(0, 0, 60), "minutero": Vector3(0, 0, 120), "p:esfera": Vector3(0, 0.12, 0)}], [1.0, {"torso": Vector3(-4, 0, 0), "brazo_i": Vector3(60, 0, 50), "brazo_d": Vector3(60, 0, 50), "horario": Vector3(0, 0, 0), "minutero": Vector3(0, 0, 0), "p:esfera": Vector3(0, 0.3, 0), "e:esfera": Vector3(1.3, 1.3, 1), "e:latido": Vector3(2.4, 1.4, 2.4)}],
				[1.8, {"brazo_i": Vector3(60, 0, 50), "brazo_d": Vector3(60, 0, 50), "horario": Vector3(0, 0, -60), "minutero": Vector3(0, 0, -130), "p:esfera": Vector3(0, 0.3, 0), "e:esfera": Vector3(1.3, 1.3, 1)}], [2.5, {"brazo_i": Vector3(30, 0, 30), "brazo_d": Vector3(30, 0, 30), "horario": Vector3(0, 0, -100), "minutero": Vector3(0, 0, -260), "p:esfera": Vector3(0, 0.2, 0)}], [3.2, {"minutero": Vector3(0, 0, -360)}]]]
		&"toldo_plegado": # cierra los pliegues de afuera para adentro / se abre y le hace la noche a la calle
			hit = "viga"
			var corto := {"viga": Vector3(-14, 0, 0), "faldon": Vector3(-30, 0, 0)}
			var noche := {"p:viga": Vector3(0, 0.1, 0), "faldon": Vector3(24, 0, 0), "e:faldon": Vector3(1.3, 1, 3.4), "caida": Vector3(-22, 0, 0), "e:caida": Vector3(1.3, 1, 2.6), "e:ojo_i": Vector3(1.6, 0.6, 1), "e:ojo_d": Vector3(1.6, 0.6, 1), "e:farolito": Vector3(1.8, 1.8, 1.8), "viento_i": Vector3(0, 0, 40), "viento_d": Vector3(0, 0, 40)}
			for k in 7:
				corto["doblez_%d" % k] = Vector3(46 - 6 * k, 0, 0)
				noche["doblez_%d" % k] = Vector3(0, 0, 13.0 * (k - 3))
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"viga": Vector3(8, 0, 0), "doblez_1": Vector3(-24, 0, 0), "doblez_3": Vector3(-24, 0, 0), "doblez_5": Vector3(-24, 0, 0), "faldon": Vector3(30, 0, 0)}], [1.0, corto], [1.5, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"p:viga": Vector3(0, -0.08, 0), "faldon": Vector3(-40, 0, 0), "caida": Vector3(30, 0, 0)}], [1.0, noche], [2.3, noche], [3.0, {}]]]
		&"torno_solar": # una vuelta de manivela al rojo / suelta la soga de luz, la engancha y recoge
			hit = "eje"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"manivela_i": Vector3(-100, 0, 0), "manivela_d": Vector3(-100, 0, 0), "eje": Vector3(0, 0, 0), "disco": Vector3(10, 0, 0)}], [0.8, {"manivela_i": Vector3(0, 0, 0), "manivela_d": Vector3(0, 0, 0), "tambor": Vector3(60, 0, 0)}], [1.0, {"manivela_i": Vector3(120, 0, 0), "manivela_d": Vector3(120, 0, 0), "tambor": Vector3(140, 0, 0), "p:eje": Vector3(0, -0.02, -0.12), "disco": Vector3(-14, 0, 0)}], [1.2, {"manivela_i": Vector3(260, 0, 0), "manivela_d": Vector3(260, 0, 0), "tambor": Vector3(280, 0, 0)}], [1.5, {"manivela_i": Vector3(360, 0, 0), "manivela_d": Vector3(360, 0, 0), "tambor": Vector3(360, 0, 0)}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"p:eje": Vector3(0, 0.04, 0.12), "disco": Vector3(16, 0, 0), "cabo": Vector3(-50, 0, 0), "e:cara": Vector3(1.3, 1.3, 1)}], [1.0, {"p:eje": Vector3(0, 0, -0.1), "disco": Vector3(-10, 0, 0), "cabo": Vector3(80, 0, 0), "e:cabo": Vector3(1, 2.4, 1)}], [1.5, {"e:cabo": Vector3(1, 0.3, 1), "tambor": Vector3(-120, 0, 0), "manivela_i": Vector3(-120, 0, 0), "manivela_d": Vector3(-120, 0, 0)}], [2.1, {"e:cara": Vector3(1.5, 1.5, 1), "e:cabo": Vector3(1, 0.3, 1), "tambor": Vector3(-240, 0, 0), "manivela_i": Vector3(-240, 0, 0), "manivela_d": Vector3(-240, 0, 0)}], [3.0, {"tambor": Vector3(-360, 0, 0), "manivela_i": Vector3(-360, 0, 0), "manivela_d": Vector3(-360, 0, 0)}]]]
		&"uva_piedra": # se sienta de golpe con todo el racimo / revolea los mazos como piedras de molino
			hit = "tallo_0"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"p:cepa": Vector3(0, 0.3, 0), "brazo_i": Vector3(0, 0, 60), "brazo_d": Vector3(0, 0, 60), "racimo": Vector3(10, 0, 0)}], [1.0, {"p:cepa": Vector3(0, -0.06, 0), "tallo_0": Vector3(-12, 0, 0), "p:racimo": Vector3(0, -0.16, 0), "e:racimo": Vector3(1.12, 0.86, 1.12), "brazo_i": Vector3(0, 0, -30), "brazo_d": Vector3(0, 0, -30)}], [1.2, {"tallo_0": Vector3(-6, 0, 0), "p:racimo": Vector3(0, -0.08, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"tallo_0": Vector3(0, -50, 0), "brazo_i": Vector3(0, 0, 30), "brazo_d": Vector3(0, 0, 30), "antebrazo_i": Vector3(-20, 0, 40), "antebrazo_d": Vector3(-20, 0, 40)}], [1.0, {"tallo_0": Vector3(0, 70, 0), "brazo_i": Vector3(0, 0, 34), "brazo_d": Vector3(0, 0, 34), "antebrazo_i": Vector3(-20, 0, 50), "antebrazo_d": Vector3(-20, 0, 50)}], [1.5, {"tallo_0": Vector3(0, 200, 0), "brazo_i": Vector3(0, 0, 34), "brazo_d": Vector3(0, 0, 34), "antebrazo_i": Vector3(-20, 0, 50), "antebrazo_d": Vector3(-20, 0, 50)}], [2.0, {"tallo_0": Vector3(0, 310, 0), "brazo_i": Vector3(0, 0, 20), "brazo_d": Vector3(0, 0, 20)}], [3.2, {"tallo_0": Vector3(0, 360, 0)}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

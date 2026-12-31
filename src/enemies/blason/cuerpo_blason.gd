extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Castillo sin Blasón (Valle de Ceniza): las figuras que vivían en los escudos hasta que la
## condesa los hizo picar. Esmalte sobre piedra: el cuerpo de un color, las uñas y la lengua de otro, como manda la heráldica.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"gules": ["marmol_aguja", "a81f2a", 0.24, 1.3, 1.0, 0.1], "azur": ["marmol_aguja", "24509c", 0.22, 1.3, 1.0, 0.1],
	"sinople": ["marmol_aguja", "2a7446", 0.26, 1.3, 1.0, 0.1], "sable": ["marmol_aguja", "26242c", 0.2, 1.3, 1.0, 0.15],
	"purpura": ["marmol_aguja", "6c2c78", 0.24, 1.3, 1.0, 0.1], "blanco": ["marmol_aguja", "ece6d8", 0.3, 1.3, 1.0, 0.0],
	"pelo_gules": ["pelaje", "9c2a26", 0.85, 2.6, 1.0, 0.0], "pelo_sable": ["pelaje", "2c2830", 0.85, 2.6, 1.0, 0.0],
	"pelo_plata": ["pelaje", "d8d6d2", 0.85, 2.6, 1.0, 0.0], "pelo_oro": ["pelaje", "c88f34", 0.85, 2.6, 1.0, 0.0],
	"pelo_pardo": ["pelaje", "6a4630", 0.9, 2.6, 1.0, 0.0], "pluma_azur": ["plumas", "2f5a9e", 0.75, 2.2, 1.0, 0.0],
	"pluma_sable": ["plumas", "2a2730", 0.65, 2.2, 1.0, 0.0], "pluma_oro": ["plumas", "d09c3c", 0.75, 2.2, 1.0, 0.0],
	"pluma_plata": ["plumas", "e2e0da", 0.8, 2.2, 1.0, 0.0], "pluma_gules": ["plumas", "a8322e", 0.75, 2.2, 1.0, 0.0],
	"escama_azur": ["piel_bicho", "2f6fa6", 0.25, 3.4, 1.0, 0.2], "escama_sinople": ["piel_bicho", "357a48", 0.28, 3.4, 1.0, 0.2],
	"escama_plata": ["piel_bicho", "b8c4c8", 0.22, 3.4, 1.0, 0.35], "vientre": ["piel_bicho", "d8c48a", 0.45, 2.6, 1.0, 0.0],
	"ala_gules": ["membrana", "8a2a2c", 0.5, 1.8, 0.9, 0.0], "oro": ["oro", "e2b246", 0.22, 1.8, 1.0, 0.95],
	"plata": ["hierro", "cdd2d8", 0.18, 2.4, 1.0, 0.95], "hierro": ["hierro", "484a50", 0.45, 2.6, 1.0, 0.85],
	"sillar": ["piedra_sillar", "a4967e", 0.9, 1.5, 1.0, 0.0], "picado": ["piedra_partida", "8c8070", 0.95, 2.4, 1.0, 0.0],
	"tallada": ["piedra_tallada", "b6aa94", 0.85, 1.6, 1.0, 0.0], "teja": ["teja", "8a4636", 0.85, 1.8, 1.0, 0.0],
	"tronco": ["corteza", "6e543a", 0.9, 1.8, 1.0, 0.0], "raiz_viva": ["corteza", "8a6c4a", 0.9, 2.4, 1.0, 0.0],
	"hoja": ["musgo", "4c8a44", 0.85, 1.8, 1.0, 0.0], "tela_gules": ["tela", "a02830", 0.92, 2.2, 1.0, 0.0],
	"tela_azur": ["tela", "2c4e8c", 0.92, 2.2, 1.0, 0.0], "tela_oro": ["tela", "cca048", 0.85, 2.2, 1.0, 0.0],
	"tela_plata": ["tela", "d8d4ca", 0.9, 2.2, 1.0, 0.0], "cuero": ["cuero", "5c3a28", 0.6, 2.6, 1.0, 0.0],
	"colmillo": ["colmillo", "efe4c8", 0.35, 2.6, 1.0, 0.0], "piel": ["piel_bicho", "c49a84", 0.6, 2.4, 1.0, 0.0],
	"hueco": ["tela", "0e0d12", 1.0, 2.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe6a0", 4.0], "ojo_azul": ["9cd0ff", 4.0], "ojo_rojo": ["ff5236", 3.8], "llama": ["ff8a2c", 3.2],
	"lengua": ["ff4a40", 1.2], "sol": ["ffc858", 2.2], "luna": ["dfe8ff", 1.8], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"aguila_bicefala", &"delfin_ondeado", &"brazo_armado", &"yelmo_lambrequin", &"sol_figurado", &"mirleta_sembrada"]
const RASTREROS: Array[StringName] = [&"grifo_tenante", &"unicornio_barda", &"jabali_defensa", &"bicha_coronada", &"cisne_cadena",
	&"creciente_volteado", &"pantera_jironada", &"guiverno_anudado"]

static var _armorial: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _armorial.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_armorial[especie] = l
	return _armorial[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "blason_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"leon_rampante": _leon(l)
		&"grifo_tenante": _grifo(l)
		&"unicornio_barda": _unicornio(l)
		&"aguila_bicefala": _aguila(l)
		&"jabali_defensa": _jabali(l)
		&"oso_collarin": _oso(l)
		&"delfin_ondeado": _delfin(l)
		&"arbol_arrancado": _arbol(l)
		&"bicha_coronada": _bicha(l)
		&"torre_donjonada": _torre(l)
		&"brazo_armado": _brazo(l)
		&"yelmo_lambrequin": _yelmo(l)
		&"cisne_cadena": _cisne(l)
		&"sol_figurado": _sol(l)
		&"creciente_volteado": _creciente(l)
		&"avestruz_herradura": _avestruz(l)
		&"mirleta_sembrada": _mirleta(l)
		&"lis_errante": _lis(l)
		&"pantera_jironada": _pantera(l)
		&"guiverno_anudado": _guiverno(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)

## Un par de patas de dos tramos con sus uñas de otro esmalte. `k` 0 = adelante, 1 = atrás.
static func _patas(l: Array, k: int, at: Vector3, alto: float, r: float, mat: String, una: String, dedos := 3) -> void:
	var quiebre := 10.0 if k == 0 else -18.0
	_tramo(l, "pata_*%d" % k, "cuerpo", at, Vector3(quiebre, 0, 0), alto * 0.54, r, r * 0.7, mat)
	_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -alto * 0.5, 0), Vector3(-quiebre * 1.6, 0, 0), alto * 0.5, r * 0.68, r * 0.46, mat)
	_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -alto * 0.48, -r * 0.4), Vector3(quiebre * 0.6, 0, 0), "caja", [r * 1.5, r * 0.7, r * 2.0], mat)
	for d in dedos:
		_q(l, "una_*%d%d" % [k, d], "pie_*%d" % k, Vector3((d - (dedos - 1) * 0.5) * r * 0.5, 0, -r * 0.95), Vector3(-100, 0, 0), "cono", [r * 0.2, 0.004, r * 0.8, 5], una, Vector3(0, r * 0.3, 0))

## Corona de puntas con su aro, apoyada en `padre`.
static func _coronel(l: Array, padre: String, at: Vector3, r: float, puntas: int) -> void:
	_q(l, "coronel", padre, at, NULO, "cono", [r, r * 1.08, r * 0.7, 12], "oro")
	for k in puntas:
		var a := TAU * k / puntas
		_q(l, "punta_corona_%d" % k, "coronel", Vector3(cos(a) * r * 0.98, r * 0.3, sin(a) * r * 0.98), NULO, "cono", [r * 0.24, 0.006, r * 0.9, 4], "oro", Vector3(0, r * 0.4, 0))
		if k % 2 == 0:
			_q(l, "perla_%d" % k, "punta_corona_%d" % k, Vector3(0, r * 0.86, 0), NULO, "esfera", [r * 0.14], "blanco")


## El león del cuartel primero. Se para en una pata porque así lo pintaron, y en quinientos años nadie le dijo que podía bajar la otra.
static func _leon(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.92, 0.04), NULO, "esfera", [0.26, 0.46], "pelo_gules")
	_tramo(l, "muslo_*", "cadera", Vector3(0.17, -0.04, 0), Vector3(24, 0, 0), 0.48, 0.16, 0.1, "pelo_gules")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.45, 0), Vector3(-44, 0, 0), 0.42, 0.095, 0.06, "pelo_gules")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.41, -0.06), Vector3(20, 0, 0), "caja", [0.18, 0.1, 0.3], "pelo_gules")
	for k in 3:
		_q(l, "una_*%d" % k, "pie_*", Vector3(-0.055 + 0.055 * k, -0.01, -0.14), Vector3(-100, 0, 0), "cono", [0.026, 0.004, 0.11, 5], "azur", Vector3(0, 0.04, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.14, 0), Vector3(-8, 0, 0), "capsula", [0.24, 0.86], "pelo_gules", Vector3(0, 0.32, 0))
	_q(l, "pecho", "torso", Vector3(0, 0.5, -0.05), NULO, "esfera", [0.29, 0.52], "gules")
	_q(l, "ombligo", "torso", Vector3(0, 0.22, -0.2), NULO, "esfera", [0.12, 0.34], "tela_oro", NULO, NULO, Vector3(1, 1, 0.5))
	for k in 7: # la melena, en mechones de oro como llamas
		var a := deg_to_rad(-120.0 + 40.0 * k)
		_q(l, "mechon_%d" % k, "torso", Vector3(sin(a) * 0.2, 0.74 + cos(a) * 0.05, 0.02 + absf(sin(a)) * 0.04), Vector3(16, 0, -rad_to_deg(a) * 0.8), "cono", [0.13, 0.015, 0.36, 7], "pelo_oro", Vector3(0, 0.1, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.24, 0.62, -0.04), Vector3(66, 0, 16), 0.42, 0.11, 0.08, "pelo_gules")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.4, 0), Vector3(38, 0, 0), 0.36, 0.078, 0.055, "pelo_gules")
	_q(l, "zarpa_*", "antebrazo_*", Vector3(0, -0.38, 0), NULO, "esfera", [0.1, 0.16], "pelo_gules")
	for k in 4:
		_q(l, "garra_*%d" % k, "zarpa_*", Vector3(-0.06 + 0.04 * k, -0.05, -0.05), Vector3(160, 0, 0), "cono", [0.024, 0.003, 0.14, 5], "azur", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "torso", Vector3(0, 0.88, -0.08), Vector3(8, 0, 0), "esfera", [0.21, 0.4], "pelo_oro", Vector3(0, 0.08, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0.06, -0.18), NULO, "caja", [0.18, 0.13, 0.2], "gules", Vector3(0, 0, -0.03))
	_q(l, "nariz", "hocico", Vector3(0, 0.05, -0.13), NULO, "prisma", [0.09, 0.06, 0.05], "sable", NULO, Vector3(0, 0, 180))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.02, -0.12), Vector3(-22, 0, 0), "caja", [0.15, 0.06, 0.2], "gules", Vector3(0, -0.02, -0.08))
	_q(l, "lengua", "mandibula", Vector3(0, 0.02, -0.12), Vector3(12, 0, 0), "prisma", [0.06, 0.24, 0.02], "azur", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "colmillo_*", "hocico", Vector3(0.05, -0.06, -0.1), NULO, "cono", [0.004, 0.018, 0.08, 5], "colmillo", Vector3(0, -0.03, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.13, -0.175), NULO, "esfera", [0.034], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.14, 0.22, 0.02), Vector3(0, 0, -24), "esfera", [0.07, 0.12], "pelo_gules")
	_q(l, "cola_0", "cadera", Vector3(0, 0.04, 0.22), Vector3(-50, 0, 0), "cono", [0.045, 0.04, 0.3, 8], "pelo_gules", Vector3(0, -0.14, 0), NULO)
	for k in range(1, 5):
		_q(l, "cola_%d" % k, "cola_%d" % (k - 1), Vector3(0, -0.28, 0), Vector3(-34, 0, 0), "cono", [0.036, 0.04, 0.3, 8], "pelo_gules", Vector3(0, -0.14, 0))
	_q(l, "borla", "cola_4", Vector3(0, -0.3, 0), NULO, "esfera", [0.09, 0.26], "pelo_oro", Vector3(0, -0.06, 0))
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.2)


## Tenía el escudo por un costado, de tenante. Sin escudo que tener, tiene lo que encuentra. No lo suelta.
static func _grifo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.13, 0), Vector3(6, 0, 0), "capsula", [0.3, 1.3], "pelo_oro", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.04, -0.42), NULO, "esfera", [0.36, 0.72], "pluma_azur")
	_patas(l, 1, Vector3(0.2, -0.1, 0.58), 0.98, 0.15, "pelo_oro", "gules")
	# adelante, patas de águila
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.22, -0.12, -0.4), Vector3(8, 0, 0), 0.52, 0.13, 0.07, "pluma_azur")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.5, 0), Vector3(-14, 0, 0), 0.42, 0.055, 0.045, "gules")
	for d in 3:
		_q(l, "garra_*%d" % d, "cana_*0", Vector3(-0.05 + 0.05 * d, -0.42, -0.02), Vector3(-96, 24 - 24 * d, 0), "cono", [0.035, 0.006, 0.26, 6], "gules", Vector3(0, 0.1, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.22, -0.56), Vector3(-22, 0, 0), "cono", [0.24, 0.15, 0.56, 10], "pluma_azur", Vector3(0, 0.24, 0))
	for k in 5:
		_q(l, "gola_%d" % k, "cuello", Vector3(-0.16 + 0.08 * k, 0.3 - 0.04 * absf(k - 2.0), -0.13), Vector3(-160, 0, 12 * (k - 2)), "cono", [0.06, 0.01, 0.22, 5], "pluma_plata", Vector3(0, 0.08, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.54, -0.04), Vector3(20, 0, 0), "esfera", [0.18, 0.32], "pluma_azur", Vector3(0, 0.06, 0))
	_q(l, "pico", "cabeza", Vector3(0, 0.07, -0.13), Vector3(-104, 0, 0), "cono", [0.085, 0.012, 0.28, 8], "gules", Vector3(0, 0.12, 0))
	_q(l, "gancho", "pico", Vector3(0, 0.24, 0), Vector3(-76, 0, 0), "cono", [0.03, 0.004, 0.12, 6], "gules", Vector3(0, 0.04, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, 0.0, -0.13), Vector3(-90, 0, 0), "cono", [0.055, 0.01, 0.18, 6], "gules", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.12, 0.11, -0.09), NULO, "esfera", [0.036], "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.11, 0.155, -0.11), Vector3(0, 0, 22), "caja", [0.12, 0.03, 0.09], "pluma_plata")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.18, 0.03), Vector3(18, 0, -16), "cono", [0.05, 0.006, 0.24, 5], "pelo_oro", Vector3(0, 0.1, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.24, 0.2, -0.26), Vector3(26, 0, -34), "cono", [0.09, 0.05, 0.78, 8], "pluma_azur", Vector3(0, 0.37, 0))
	_q(l, "punta_*", "ala_*", Vector3(0, 0.74, 0), Vector3(-18, 0, 30), "cono", [0.055, 0.02, 0.6, 8], "pluma_azur", Vector3(0, 0.28, 0))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, 0.2 + 0.24 * k, 0.03), Vector3(100, 0, 0), "caja", [0.05, 0.62 - 0.05 * k, 0.24], "pluma_plata" if k == 1 else "pluma_azur", Vector3(0, 0.28, 0))
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0, 0.12 + 0.19 * k, 0.02), Vector3(92 - 22 * k, 0, 0), "caja", [0.04, 0.56, 0.18], "pluma_azur" if k == 1 else "pluma_oro", Vector3(0, 0.25, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.06, 0.78), Vector3(64, 0, 0), "cono", [0.045, 0.035, 0.44, 7], "pelo_oro", Vector3(0, 0.2, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.42, 0), Vector3(-46, 0, 0), "cono", [0.036, 0.03, 0.4, 7], "pelo_oro", Vector3(0, 0.18, 0))
	_q(l, "borla", "cola_1", Vector3(0, 0.4, 0), NULO, "esfera", [0.08, 0.24], "gules")
	_aro(l, "cabeza", Vector3(0, 0.38, 0), 0.18)


## Lo bardaron para una boda que fue guerra. Lleva puesta la gualdrapa de las dos cosas.
static func _unicornio(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.3, 0), NULO, "capsula", [0.31, 1.42], "pelo_plata", NULO, Vector3(90, 0, 0))
	for k in 2:
		var z := -0.46 + 0.96 * k
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.14, z), Vector3(6 - 16 * k, 0, 0), 0.62, 0.14, 0.075, "pelo_plata")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.6, 0), Vector3(-10 + 24 * k, 0, 0), 0.46, 0.07, 0.055, "pelo_plata")
		_q(l, "cerneja_*%d" % k, "cana_*%d" % k, Vector3(0, -0.4, 0), NULO, "cono", [0.12, 0.05, 0.16, 8], "pelo_oro")
		_q(l, "casco_*%d" % k, "cana_*%d" % k, Vector3(0, -0.48, -0.01), Vector3(4 - 8 * k, 0, 0), "cono", [0.09, 0.07, 0.11, 8], "azur")
	_q(l, "gualdrapa", "cuerpo", Vector3(0, 0.0, 0.26), NULO, "cono", [0.42, 0.335, 0.74, 14], "tela_azur", Vector3(0, -0.04, 0), NULO, Vector3(0.96, 1, 1.5))
	_q(l, "ruedo", "gualdrapa", Vector3(0, -0.4, 0), NULO, "toro", [0.39, 0.44], "tela_oro", NULO, NULO, Vector3(0.96, 1, 1.5))
	for k in 3: # tres escuditos picados: nadie sabe qué decían
		_q(l, "escudete_*%d" % k, "gualdrapa", Vector3(0.36, -0.08, -0.36 + 0.34 * k), Vector3(0, 0, 7), "caja", [0.05, 0.22, 0.18], "picado")
	_q(l, "petral", "cuerpo", Vector3(0, -0.02, -0.62), NULO, "esfera", [0.37, 0.66], "plata", NULO, NULO, Vector3(0.95, 1, 0.72))
	_q(l, "umbo", "petral", Vector3(0, 0.0, -0.27), Vector3(-90, 0, 0), "cono", [0.09, 0.01, 0.16, 8], "oro", Vector3(0, 0.05, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.18, -0.6), Vector3(-34, 0, 0), "cono", [0.23, 0.13, 0.78, 10], "pelo_plata", Vector3(0, 0.34, 0))
	for k in 3:
		_q(l, "lama_%d" % k, "cuello", Vector3(0, 0.16 + 0.2 * k, 0.015), Vector3(8, 0, 0), "cono", [0.235 - 0.03 * k, 0.2 - 0.03 * k, 0.2, 10], "plata")
		_q(l, "crin_%d" % k, "cuello", Vector3(0.03 * (k - 1), 0.24 + 0.2 * k, 0.17 - 0.02 * k), Vector3(128, 0, 10 * (k - 1)), "cono", [0.08, 0.01, 0.36, 5], "pelo_oro", Vector3(0, 0.12, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.74, -0.02), Vector3(6, 0, 0), "capsula", [0.13, 0.56], "pelo_plata", Vector3(0, 0.0, -0.18), Vector3(74, 0, 0))
	_q(l, "testera", "cabeza", Vector3(0, 0.1, -0.12), Vector3(-16, 0, 0), "caja", [0.17, 0.07, 0.42], "plata", Vector3(0, 0, -0.04))
	_q(l, "belfo", "cabeza", Vector3(0, -0.07, -0.42), NULO, "esfera", [0.1, 0.17], "tela_plata")
	_q(l, "barba", "belfo", Vector3(0, -0.05, 0.03), Vector3(170, 0, 0), "cono", [0.05, 0.006, 0.24, 5], "pelo_oro", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.115, 0.05, -0.12), NULO, "esfera", [0.034], "ojo_azul")
	_q(l, "oreja_*", "cabeza", Vector3(0.08, 0.1, 0.05), Vector3(10, 0, -14), "cono", [0.042, 0.006, 0.18, 5], "pelo_plata", Vector3(0, 0.08, 0))
	_q(l, "cuerno", "testera", Vector3(0, 0.03, 0.04), Vector3(-34, 0, 0), "cono", [0.055, 0.005, 1.15, 8], "blanco", Vector3(0, 0.56, 0))
	for k in 4:
		_q(l, "espiral_%d" % k, "cuerno", Vector3(0, 0.12 + 0.22 * k, 0), Vector3(16, 0, 10), "toro", [0.036 - 0.007 * k, 0.062 - 0.009 * k], "oro")
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.12, 0.96), Vector3(40, 0, 0), "cono", [0.05, 0.09, 0.36, 7], "pelo_oro", Vector3(0, -0.12, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, -0.28, 0), Vector3(-26, 0, 0), "cono", [0.012, 0.09, 0.6, 7], "pelo_oro", Vector3(0, -0.26, 0))
	_aro(l, "cabeza", Vector3(0, 0.44, 0.1), 0.2)


## Dos cabezas para vigilar dos fronteras. Hace años que solo discuten.
static func _aguila(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.75, 0), Vector3(-14, 0, 0), "esfera", [0.3, 0.86], "pluma_sable")
	_q(l, "escuson", "cuerpo", Vector3(0, 0.02, -0.26), Vector3(4, 0, 0), "caja", [0.3, 0.36, 0.08], "picado")
	_q(l, "marco_escuson", "cuerpo", Vector3(0, 0.02, -0.235), Vector3(4, 0, 0), "caja", [0.36, 0.42, 0.07], "oro")
	for k in 3:
		_q(l, "picadura_%d" % k, "escuson", Vector3(-0.08 + 0.08 * k, 0.07 - 0.07 * k, -0.04), Vector3(0, 0, 32 + 40 * k), "caja", [0.1, 0.025, 0.02], "hueco")
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.15, -0.3, 0.02), Vector3(14, 0, 10), 0.3, 0.12, 0.06, "pluma_sable")
	_tramo(l, "tarso_*", "muslo_*", Vector3(0, -0.28, 0), Vector3(-10, 0, -6), 0.24, 0.04, 0.034, "oro")
	for d in 4:
		_q(l, "garra_*%d" % d, "tarso_*", Vector3(0, -0.23, 0), Vector3(-108 if d < 3 else 108, 40 - 40 * d if d < 3 else 0, 0), "cono", [0.034, 0.005, 0.24, 5], "gules", Vector3(0, 0.09, 0))
	for k in 5: # la cola, abierta en abanico
		_q(l, "timon_%d" % k, "cuerpo", Vector3(0.035 * (k - 2), -0.34, 0.12), Vector3(-24, 0, 14 * (k - 2)), "caja", [0.11, 0.56, 0.03], "pluma_oro" if k % 2 == 1 else "pluma_sable", Vector3(0, -0.24, 0))
	_q(l, "cuello_*", "cuerpo", Vector3(0.11, 0.32, -0.03), Vector3(0, 0, -28), "cono", [0.13, 0.08, 0.44, 9], "pluma_sable", Vector3(0, 0.17, 0))
	_q(l, "cabeza_*", "cuello_*", Vector3(0, 0.4, 0), Vector3(0, -34, 28), "esfera", [0.12, 0.22], "pluma_sable", Vector3(0, 0.03, -0.02))
	_q(l, "pico_*", "cabeza_*", Vector3(0, 0.03, -0.12), Vector3(-104, 0, 0), "cono", [0.055, 0.006, 0.22, 7], "oro", Vector3(0, 0.09, 0))
	_q(l, "lengua_*", "cabeza_*", Vector3(0, -0.02, -0.12), Vector3(-80, 0, 0), "cono", [0.02, 0.004, 0.2, 4], "lengua", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "cabeza_*", Vector3(0.075, 0.07, -0.085), NULO, "esfera", [0.026], "ojo_rojo")
	_q(l, "cresta_*", "cabeza_*", Vector3(0, 0.1, 0.05), Vector3(40, 0, 0), "cono", [0.05, 0.006, 0.2, 5], "pluma_oro", Vector3(0, 0.08, 0))
	_coronel(l, "cuerpo", Vector3(0, 0.94, -0.03), 0.13, 6)
	_q(l, "cinta_*", "coronel", Vector3(0.08, -0.05, 0.02), Vector3(0, 0, 16), "caja", [0.05, 0.56, 0.015], "tela_azur", Vector3(0, -0.26, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.22, 0.2, 0.04), Vector3(0, 0, -66), "cono", [0.1, 0.055, 0.7, 8], "pluma_sable", Vector3(0, 0.33, 0))
	_q(l, "punta_*", "ala_*", Vector3(0, 0.66, 0), Vector3(0, 0, 40), "cono", [0.06, 0.02, 0.62, 8], "pluma_sable", Vector3(0, 0.29, 0))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, 0.16 + 0.22 * k, 0.01), Vector3(0, 0, -102), "caja", [0.17, 0.56 + 0.06 * k, 0.03], "pluma_oro" if k == 1 else "pluma_sable", Vector3(0, 0.26, 0))
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0, 0.14 + 0.2 * k, 0.01), Vector3(0, 0, -96 + 24 * k), "caja", [0.13, 0.6, 0.03], "pluma_sable" if k == 1 else "pluma_oro", Vector3(0, 0.27, 0))
	_aro(l, "cuerpo", Vector3(0, 1.3, -0.03), 0.2)


## En el escudo mostraba un solo colmillo, porque iba de perfil. Está muy contento de tener el otro.
static func _jabali(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.77, 0), NULO, "capsula", [0.36, 1.24], "pelo_sable", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	_q(l, "giba", "cuerpo", Vector3(0, 0.12, -0.26), NULO, "esfera", [0.38, 0.7], "pelo_sable")
	_patas(l, 0, Vector3(0.22, -0.16, -0.36), 0.58, 0.12, "pelo_sable", "plata", 2)
	_patas(l, 1, Vector3(0.22, -0.14, 0.42), 0.6, 0.13, "pelo_sable", "plata", 2)
	for k in 7:
		_q(l, "cerda_%d" % k, "cuerpo", Vector3(0, 0.38 - 0.016 * absf(k - 1.0) * k, -0.52 + 0.17 * k), Vector3(22, 0, 0), "prisma", [0.05, 0.3 - 0.02 * k, 0.16], "plata" if k % 2 == 0 else "pelo_gules", Vector3(0, 0.09, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.6), Vector3(-10, 0, 0), "cono", [0.3, 0.17, 0.5, 10], "pelo_sable", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "jeta", "cabeza", Vector3(0, -0.02, -0.38), NULO, "cono", [0.15, 0.125, 0.18, 10], "sable", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "disco", "jeta", Vector3(0, 0.0, -0.15), NULO, "cono", [0.115, 0.115, 0.04, 10], "gules", NULO, Vector3(90, 0, 0))
	_q(l, "narina_*", "disco", Vector3(0.045, 0.0, -0.02), NULO, "esfera", [0.024], "hueco")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.13, -0.22), Vector3(-6, 0, 0), "caja", [0.2, 0.09, 0.34], "sable", Vector3(0, 0, -0.1))
	_q(l, "defensa_*", "mandibula", Vector3(0.1, 0.03, -0.2), Vector3(-26, 0, -34), "cono", [0.04, 0.026, 0.24, 7], "colmillo", Vector3(0, 0.1, 0))
	_q(l, "punta_*", "defensa_*", Vector3(0, 0.21, 0), Vector3(30, 0, 36), "cono", [0.026, 0.003, 0.24, 7], "colmillo", Vector3(0, 0.1, 0))
	_q(l, "anillo_*", "defensa_*", Vector3(0, 0.08, 0), NULO, "toro", [0.026, 0.05], "oro")
	_q(l, "ojo_*", "cabeza", Vector3(0.16, 0.13, -0.16), NULO, "esfera", [0.032], "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.18, 0.2, 0.06), Vector3(14, 0, -30), "prisma", [0.15, 0.22, 0.05], "pelo_sable", Vector3(0, 0.08, 0))
	_q(l, "cheuron_*", "cuerpo", Vector3(0.18, 0.31, 0.32), Vector3(0, 34, -38), "caja", [0.42, 0.05, 0.12], "oro")
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.12, 0.72), Vector3(60, 0, 0), "cono", [0.03, 0.02, 0.24, 6], "pelo_sable", Vector3(0, 0.1, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.22, 0), Vector3(-70, 0, 40), "cono", [0.02, 0.05, 0.16, 6], "pelo_gules", Vector3(0, 0.06, 0))
	_aro(l, "cabeza", Vector3(0, 0.48, 0), 0.2)


## Le pusieron collar en el escudo para que se supiera que tenía dueño. La cadena sigue, del otro lado no hay nadie.
static func _oso(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.86, 0), NULO, "esfera", [0.42, 0.74], "pelo_pardo")
	_tramo(l, "muslo_*", "cadera", Vector3(0.24, -0.1, 0), Vector3(14, 0, 4), 0.42, 0.2, 0.15, "pelo_pardo")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.38, 0), Vector3(-20, 0, -4), 0.34, 0.15, 0.11, "pelo_pardo")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.33, -0.09), Vector3(6, 0, 0), "caja", [0.24, 0.12, 0.42], "pelo_pardo")
	for k in 3:
		_q(l, "una_*%d" % k, "pie_*", Vector3(-0.08 + 0.08 * k, -0.01, -0.2), Vector3(-96, 0, 0), "cono", [0.026, 0.004, 0.12, 5], "sinople", Vector3(0, 0.04, 0))
	_q(l, "torso", "cadera", Vector3(0, 0.26, 0), Vector3(-10, 0, 0), "capsula", [0.42, 1.14], "pelo_pardo", Vector3(0, 0.3, 0))
	_q(l, "vientre", "torso", Vector3(0, 0.14, -0.22), NULO, "esfera", [0.3, 0.64], "pelo_oro", NULO, NULO, Vector3(1, 1, 0.74))
	_tramo(l, "brazo_*", "torso", Vector3(0.38, 0.56, -0.04), Vector3(30, 0, 22), 0.52, 0.17, 0.13, "pelo_pardo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.48, 0), Vector3(40, 0, -16), 0.46, 0.13, 0.1, "pelo_pardo")
	_q(l, "zarpa_*", "antebrazo_*", Vector3(0, -0.48, 0), NULO, "esfera", [0.15, 0.24], "pelo_pardo")
	for k in 4:
		_q(l, "garra_*%d" % k, "zarpa_*", Vector3(-0.09 + 0.06 * k, -0.06, -0.08), Vector3(152, 0, 0), "cono", [0.028, 0.003, 0.2, 5], "sinople", Vector3(0, 0.07, 0))
	_q(l, "collar", "torso", Vector3(0, 0.82, -0.05), Vector3(-8, 0, 0), "cono", [0.36, 0.31, 0.16, 14], "oro")
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		_q(l, "pua_%d" % k, "collar", Vector3(cos(a) * 0.32, 0, sin(a) * 0.32), Vector3(0, -rad_to_deg(a), -90), "cono", [0.04, 0.005, 0.16, 6], "plata", Vector3(0, 0.06, 0))
	_q(l, "cadena_0", "collar", Vector3(0, -0.06, -0.33), Vector3(6, 0, 0), "toro", [0.05, 0.085], "hierro", Vector3(0, -0.06, 0), Vector3(90, 0, 0))
	for k in range(1, 5):
		_q(l, "cadena_%d" % k, "cadena_%d" % (k - 1), Vector3(0, -0.125, 0), NULO, "toro", [0.05, 0.085], "hierro", Vector3(0, -0.06, 0), Vector3(90, 90 * (k % 2), 0))
	_q(l, "cabeza", "torso", Vector3(0, 1.0, -0.1), Vector3(12, 0, 0), "esfera", [0.27, 0.48], "pelo_pardo", Vector3(0, 0.06, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.24), NULO, "cono", [0.13, 0.1, 0.24, 9], "pelo_oro", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.05, -0.17), NULO, "esfera", [0.05, 0.07], "sable")
	_q(l, "bozal", "hocico", Vector3(0, 0, -0.03), Vector3(90, 0, 0), "toro", [0.11, 0.145], "cuero")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.09, -0.18), Vector3(-10, 0, 0), "caja", [0.15, 0.06, 0.22], "pelo_pardo", Vector3(0, 0, -0.06))
	_q(l, "ojo_*", "cabeza", Vector3(0.11, 0.12, -0.215), NULO, "esfera", [0.03], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.19, 0.25, 0.02), NULO, "esfera", [0.09, 0.16], "pelo_pardo")
	_aro(l, "cabeza", Vector3(0, 0.48, 0), 0.24)


## El que lo pintó no había visto el mar. Le puso cejas, barba y cara de enojado, y ahora el delfín está enojado.
static func _delfin(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.4, 0), Vector3(10, 0, 0), "esfera", [0.34, 0.76], "escama_azur", NULO, NULO, Vector3(0.86, 1, 1.2))
	_q(l, "panza", "cuerpo", Vector3(0, -0.12, -0.04), NULO, "esfera", [0.29, 0.58], "vientre", NULO, NULO, Vector3(0.86, 1, 1.24))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.06, -0.3), Vector3(-6, 0, 0), "esfera", [0.31, 0.56], "escama_azur", Vector3(0, 0, -0.06))
	_q(l, "frente", "cabeza", Vector3(0, 0.18, -0.14), NULO, "esfera", [0.19, 0.3], "escama_azur")
	_q(l, "morro", "cabeza", Vector3(0, -0.02, -0.3), Vector3(-80, 0, 0), "cono", [0.15, 0.07, 0.34, 9], "gules", Vector3(0, 0.1, 0))
	_q(l, "rulo", "morro", Vector3(0, 0.28, 0.03), Vector3(0, 0, 90), "cono", [0.07, 0.07, 0.17, 9], "gules")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.15, -0.24), Vector3(-108, 0, 0), "cono", [0.12, 0.05, 0.3, 9], "gules", Vector3(0, 0.1, 0))
	for k in 3:
		_q(l, "diente_*%d" % k, "mandibula", Vector3(0.07 - 0.012 * k, 0.05 + 0.07 * k, 0.04), Vector3(70, 0, 0), "cono", [0.018, 0.003, 0.08, 4], "blanco", Vector3(0, 0.03, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.215, 0.1, -0.2), NULO, "esfera", [0.062], "blanco")
	_q(l, "pupila_*", "ojo_*", Vector3(0.035, 0, -0.04), NULO, "esfera", [0.034], "ojo_rojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.2, 0.2, -0.21), Vector3(0, 20, 24), "prisma", [0.2, 0.09, 0.08], "oro")
	for k in 3:
		_q(l, "agalla_*%d" % k, "cabeza", Vector3(0.24 - 0.01 * k, -0.06, 0.02 + 0.07 * k), Vector3(28, 0, -20), "prisma", [0.05, 0.3, 0.1], "gules", Vector3(0, 0.02, 0))
	_q(l, "aleta_*", "cuerpo", Vector3(0.26, -0.12, 0.04), Vector3(30, 0, -112), "prisma", [0.28, 0.46, 0.04], "gules", Vector3(0, 0.18, 0))
	_q(l, "dorsal", "cuerpo", Vector3(0, 0.32, 0.06), Vector3(26, 0, 0), "prisma", [0.05, 0.36, 0.44], "gules", Vector3(0, 0.12, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.06, 0.34), Vector3(48, 0, 0), "cono", [0.27, 0.2, 0.42, 10], "escama_azur", Vector3(0, 0.15, 0))
	for k in range(1, 4):
		_q(l, "cola_%d" % k, "cola_%d" % (k - 1), Vector3(0, 0.3, 0), Vector3(-30, 0, 0), "cono", [0.25 - 0.055 * k, 0.19 - 0.05 * k, 0.38, 10], "escama_azur", Vector3(0, 0.14, 0))
		_q(l, "cresta_%d" % k, "cola_%d" % k, Vector3(0, 0.14, 0.2 - 0.05 * k), Vector3(74, 0, 0), "prisma", [0.04, 0.22, 0.24], "gules", Vector3(0, 0.05, 0))
	for k in 3:
		_q(l, "abanico_%d" % k, "cola_3", Vector3(0, 0.28, 0), Vector3(0, 0, 40 * (k - 1)), "prisma", [0.2, 0.4, 0.04], "gules" if k != 1 else "oro", Vector3(0, 0.16, 0), Vector3(180, 0, 0))
	for k in 3:
		_q(l, "ola_%d" % k, "raiz", Vector3(-0.34 + 0.34 * k, 0.5 + 0.05 * (k % 2), 0.05), Vector3(90, 0, 0), "toro", [0.13, 0.19], "blanco" if k == 1 else "azur")
	_aro(l, "cabeza", Vector3(0, 0.52, 0), 0.2)


## "Un árbol arrancado", decía el papel. Arrancado se dice cuando se le ven las raíces. Con las raíces afuera se puede caminar.
static func _arbol(l: Array) -> void:
	_q(l, "tronco", "raiz", Vector3(0, 0.72, 0), NULO, "cono", [0.3, 0.2, 1.3, 10], "tronco", Vector3(0, 0.55, 0))
	for k in 3:
		var a := deg_to_rad(90.0 + 120.0 * k)
		_q(l, "nudo_%d" % k, "tronco", Vector3(cos(a) * 0.22, 0.3 + 0.24 * k, sin(a) * 0.22), NULO, "esfera", [0.09, 0.16], "raiz_viva")
	for k in 3: # tres pares de raíces: pata_i0 … pata_d2
		var a := 50.0 - 62.0 * k
		_q(l, "pata_*%d" % k, "tronco", Vector3(0.16, 0.0, -0.15 + 0.15 * k), Vector3(0, a, -46), "cono", [0.07, 0.12, 0.6, 7], "raiz_viva", Vector3(0, -0.24, 0), NULO)
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.5, 0), Vector3(0, 0, 40), "cono", [0.015, 0.068, 0.44, 7], "raiz_viva", Vector3(0, -0.17, 0))
		_q(l, "raicilla_*%d" % k, "pata_*%d" % k, Vector3(0, -0.34, 0), Vector3(36, 0, 24), "cono", [0.008, 0.04, 0.34, 5], "raiz_viva", Vector3(0, -0.15, 0))
	_q(l, "cara", "tronco", Vector3(0, 0.62, -0.2), NULO, "caja", [0.3, 0.36, 0.1], "picado", Vector3(0, 0, 0.0))
	_q(l, "ceja_*", "cara", Vector3(0.08, 0.11, -0.05), Vector3(0, 0, 18), "caja", [0.15, 0.05, 0.06], "tronco")
	_q(l, "ojo_*", "cara", Vector3(0.075, 0.05, -0.05), NULO, "esfera", [0.034], "ojo")
	_q(l, "mandibula", "cara", Vector3(0, -0.12, -0.03), NULO, "caja", [0.22, 0.08, 0.09], "tronco")
	_tramo(l, "brazo_*", "tronco", Vector3(0.2, 0.86, 0), Vector3(16, 0, 62), 0.56, 0.09, 0.06, "tronco")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.54, 0), Vector3(24, 0, -46), 0.5, 0.058, 0.035, "tronco")
	for k in 3:
		_q(l, "ramita_*%d" % k, "antebrazo_*", Vector3(0, -0.47, 0), Vector3(-26 + 26 * k, 0, 14 * (k - 1)), "cono", [0.006, 0.026, 0.28, 5], "raiz_viva", Vector3(0, -0.12, 0))
	_q(l, "copa", "tronco", Vector3(0, 1.18, 0), NULO, "esfera", [0.46, 0.72], "hoja", Vector3(0, 0.2, 0))
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		_q(l, "mata_%d" % k, "copa", Vector3(cos(a) * 0.36, 0.1 + 0.08 * (k % 2), sin(a) * 0.36), NULO, "esfera", [0.27, 0.46], "hoja")
		_q(l, "bellota_%d" % k, "mata_%d" % k, Vector3(cos(a) * 0.2, -0.13, sin(a) * 0.2), NULO, "esfera", [0.07, 0.17], "oro")
	_q(l, "brote", "copa", Vector3(0, 0.46, 0), NULO, "esfera", [0.3, 0.44], "hoja")
	_aro(l, "brote", Vector3(0, 0.34, 0), 0.24)


## La bicha del escudo de los yernos. Tiene corona desde antes que la casa tuviera condes, y lo recuerda en cada conversación.
static func _bicha(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.2, 0.2), NULO, "toro", [0.28, 0.62], "escama_sinople", NULO, NULO, Vector3(1, 1.1, 1))
	_q(l, "rosca_1", "cuerpo", Vector3(0.03, 0.24, 0), Vector3(3, 0, 4), "toro", [0.2, 0.48], "escama_plata")
	_q(l, "rosca_2", "rosca_1", Vector3(-0.03, 0.2, -0.02), Vector3(-4, 0, -5), "toro", [0.12, 0.36], "escama_sinople")
	_q(l, "cuello_0", "rosca_2", Vector3(0, 0.02, 0.1), Vector3(16, 0, 0), "cono", [0.17, 0.155, 0.4, 10], "escama_plata", Vector3(0, 0.18, 0))
	for k in range(1, 5):
		_q(l, "cuello_%d" % k, "cuello_%d" % (k - 1), Vector3(0, 0.34, 0), Vector3([-34, -12, 14, -30][k - 1], 0, 0), "cono", [0.165 - 0.012 * k, 0.15 - 0.01 * k, 0.4, 10], "escama_sinople" if k % 2 == 1 else "escama_plata", Vector3(0, 0.17, 0))
		_q(l, "panza_%d" % k, "cuello_%d" % k, Vector3(0, 0.17, -0.07), NULO, "caja", [0.17, 0.32, 0.14], "vientre")
	_q(l, "cabeza", "cuello_4", Vector3(0, 0.34, -0.02), Vector3(36, 0, 0), "esfera", [0.19, 0.28], "escama_sinople", Vector3(0, 0.02, -0.06), NULO, Vector3(1, 1, 1.4))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.26), NULO, "caja", [0.22, 0.12, 0.24], "escama_sinople", Vector3(0, 0, -0.04))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.12), Vector3(-20, 0, 0), "caja", [0.2, 0.06, 0.36], "escama_plata", Vector3(0, 0, -0.12))
	_q(l, "colmillo_*", "hocico", Vector3(0.07, -0.05, -0.12), Vector3(-10, 0, 0), "cono", [0.004, 0.022, 0.16, 6], "colmillo", Vector3(0, -0.07, 0))
	_q(l, "lengua", "mandibula", Vector3(0, 0.04, -0.26), Vector3(14, 0, 0), "caja", [0.035, 0.012, 0.3], "gules", Vector3(0, 0, -0.12))
	_q(l, "horquilla_*", "lengua", Vector3(0.012, 0, -0.26), Vector3(0, -24, 0), "caja", [0.018, 0.01, 0.14], "gules", Vector3(0, 0, -0.06))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.07, -0.18), NULO, "esfera", [0.036], "ojo_rojo")
	_q(l, "membrana_*", "cuello_4", Vector3(0.1, 0.2, 0.02), Vector3(0, 14, -56), "prisma", [0.42, 0.34, 0.03], "purpura", Vector3(0, 0.12, 0))
	_coronel(l, "cabeza", Vector3(0, 0.17, -0.02), 0.13, 6)
	_q(l, "cola_0", "cuerpo", Vector3(0.4, -0.04, 0.3), Vector3(82, 40, 0), "cono", [0.12, 0.08, 0.5, 8], "escama_plata", Vector3(0, 0.2, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.42, 0), Vector3(-10, 0, 40), "cono", [0.08, 0.035, 0.46, 8], "escama_sinople", Vector3(0, 0.2, 0))
	_q(l, "cola_2", "cola_1", Vector3(0, 0.4, 0), Vector3(-30, 0, 30), "cono", [0.036, 0.006, 0.36, 8], "escama_plata", Vector3(0, 0.16, 0))
	_aro(l, "coronel", Vector3(0, 0.26, 0), 0.18)


## Una torre con tres torres encima, sobre patas de león. Adentro vive el portero, que es del tamaño de una llave.
static func _torre(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.54, 0), NULO, "cono", [0.62, 0.52, 1.3, 14], "sillar", Vector3(0, 0.6, 0))
	_q(l, "zocalo", "cuerpo", Vector3(0, 0.02, 0), NULO, "cono", [0.7, 0.62, 0.22, 14], "tallada")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.38, -0.02, -0.34 + 0.68 * k), Vector3(8 - 16 * k, 0, 10), 0.42, 0.17, 0.12, "pelo_gules")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.43, -0.07), Vector3(-8 + 16 * k, 0, -10), "caja", [0.3, 0.16, 0.4], "pelo_gules")
		for d in 3:
			_q(l, "una_*%d%d" % [k, d], "pie_*%d" % k, Vector3(-0.09 + 0.09 * d, -0.02, -0.19), Vector3(-98, 0, 0), "cono", [0.034, 0.004, 0.15, 5], "azur", Vector3(0, 0.05, 0))
	_q(l, "cordon", "cuerpo", Vector3(0, 1.22, 0), NULO, "cono", [0.6, 0.64, 0.16, 14], "tallada")
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_q(l, "merlon_%d" % k, "cordon", Vector3(cos(a) * 0.54, 0.16, sin(a) * 0.54), Vector3(0, -rad_to_deg(a), 0), "caja", [0.16, 0.22, 0.24], "sillar")
	_q(l, "portal", "cuerpo", Vector3(0, 0.36, -0.57), Vector3(4, 0, 0), "caja", [0.42, 0.62, 0.12], "tallada")
	_q(l, "boca", "portal", Vector3(0, -0.04, -0.045), NULO, "caja", [0.3, 0.5, 0.06], "hueco")
	_q(l, "reja", "portal", Vector3(0, 0.18, -0.09), NULO, "caja", [0.32, 0.04, 0.03], "hierro")
	for k in 4:
		_q(l, "barrote_%d" % k, "reja", Vector3(-0.12 + 0.08 * k, 0, 0), NULO, "cono", [0.006, 0.016, 0.3, 5], "hierro", Vector3(0, -0.13, 0))
	_q(l, "ojo_*", "cuerpo", Vector3(0.22, 0.88, -0.5), Vector3(4, -22, 0), "caja", [0.09, 0.26, 0.08], "ojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.22, 1.05, -0.51), Vector3(4, -22, 14), "caja", [0.22, 0.07, 0.12], "tallada")
	for k in 3: # las tres torrecillas: la del medio, más alta
		var m := 1.0 if k == 1 else 0.0
		_q(l, "torrecilla_%d" % k, "cordon", Vector3(-0.32 + 0.32 * k, 0.04, 0.12 - 0.1 * m), NULO, "cono", [0.17 + 0.05 * m, 0.15 + 0.05 * m, 0.7 + 0.36 * m, 10], "sillar", Vector3(0, 0.33 + 0.18 * m, 0))
		_q(l, "alero_%d" % k, "torrecilla_%d" % k, Vector3(0, 0.68 + 0.36 * m, 0), NULO, "cono", [0.23 + 0.06 * m, 0.02, 0.4 + 0.08 * m, 10], "teja", Vector3(0, 0.18, 0))
		_q(l, "saetera_%d" % k, "torrecilla_%d" % k, Vector3(0, 0.46 + 0.36 * m, -0.15 - 0.05 * m), NULO, "caja", [0.05, 0.2, 0.04], "ojo")
	_q(l, "asta", "alero_1", Vector3(0, 0.38, 0), NULO, "cono", [0.016, 0.012, 0.5, 6], "hierro", Vector3(0, 0.22, 0))
	_q(l, "bandera", "asta", Vector3(0, 0.36, 0), NULO, "caja", [0.02, 0.2, 0.4], "tela_plata", Vector3(0, 0, 0.2))
	_aro(l, "asta", Vector3(0, 0.56, 0), 0.16)


## Un brazo derecho, armado, que sale de una nube. La nube era de pintura y el resto del caballero no lo pintó nadie.
static func _brazo(l: Array) -> void:
	_q(l, "nube", "raiz", Vector3(0.1, 1.85, 0.3), NULO, "esfera", [0.3, 0.42], "blanco")
	for k in 5:
		var a := TAU * k / 5.0
		_q(l, "voluta_%d" % k, "nube", Vector3(cos(a) * 0.28, sin(a) * 0.13, 0.05), NULO, "esfera", [0.18, 0.28], "azur" if k % 2 == 0 else "blanco")
	_q(l, "hombro", "nube", Vector3(0, -0.02, -0.22), Vector3(40, 0, 0), "esfera", [0.21, 0.36], "plata")
	for k in 2:
		_q(l, "lama_%d" % k, "hombro", Vector3(0, -0.1 - 0.08 * k, 0), NULO, "cono", [0.2 - 0.02 * k, 0.17 - 0.02 * k, 0.12, 12], "plata")
	_tramo(l, "brazo", "hombro", Vector3(0, -0.1, 0), NULO, 0.52, 0.13, 0.11, "plata")
	_q(l, "codo", "brazo", Vector3(0, -0.52, 0), Vector3(62, 0, 0), "esfera", [0.135, 0.26], "oro")
	_q(l, "aleta_codo", "codo", Vector3(0.12, 0, 0.02), Vector3(0, 0, -90), "cono", [0.14, 0.02, 0.1, 10], "plata")
	_tramo(l, "antebrazo", "codo", Vector3(0, -0.04, 0), NULO, 0.5, 0.115, 0.08, "plata")
	_q(l, "canto", "antebrazo", Vector3(0, -0.24, -0.09), NULO, "caja", [0.03, 0.4, 0.05], "oro")
	_q(l, "puno_malla", "antebrazo", Vector3(0, -0.46, 0), NULO, "cono", [0.085, 0.13, 0.14, 12], "hierro")
	_q(l, "mano", "antebrazo", Vector3(0, -0.58, 0), Vector3(-14, 0, 0), "caja", [0.15, 0.17, 0.12], "plata")
	for k in 4:
		_q(l, "dedo_%d" % k, "mano", Vector3(-0.055 + 0.037 * k, -0.07, -0.06), Vector3(60, 0, 0), "caja", [0.034, 0.12, 0.045], "plata", Vector3(0, -0.04, 0))
	_q(l, "pulgar", "mano", Vector3(-0.085, -0.02, -0.03), Vector3(40, 0, 24), "caja", [0.04, 0.13, 0.045], "plata", Vector3(0, -0.04, 0))
	_q(l, "espada", "mano", Vector3(0, -0.075, -0.07), Vector3(0, 70, -30), "cono", [0.025, 0.025, 0.3, 8], "cuero", NULO, Vector3(0, 0, 90))
	_q(l, "pomo", "espada", Vector3(-0.18, 0, 0), NULO, "esfera", [0.05], "oro")
	_q(l, "gavilan", "espada", Vector3(0.16, 0, 0), NULO, "caja", [0.05, 0.07, 0.42], "oro")
	_q(l, "hoja", "espada", Vector3(0.18, 0, 0), NULO, "caja", [1.2, 0.022, 0.1], "plata", Vector3(0.6, 0, 0))
	_q(l, "canal", "hoja", Vector3(0.5, 0, 0), NULO, "caja", [0.9, 0.028, 0.03], "sable")
	_q(l, "punta", "hoja", Vector3(1.2, 0, 0), Vector3(0, 0, -90), "prisma", [0.022, 0.18, 0.1], "plata", Vector3(0, 0.09, 0), Vector3(0, 0, 0))
	_q(l, "ojo_*", "hombro", Vector3(0.07, 0.08, -0.17), NULO, "esfera", [0.026], "ojo_azul")
	for k in 3: # la manga rota, que ondea
		_q(l, "manga_%d" % k, "hombro", Vector3(-0.1 + 0.1 * k, 0.02, 0.13), Vector3(-30, 0, 12 * (k - 1)), "caja", [0.12, 0.4 + 0.07 * k, 0.02], "tela_gules", Vector3(0, -0.18, 0))
		_q(l, "fleco_%d" % k, "manga_%d" % k, Vector3(0, -0.32 - 0.07 * k, 0), Vector3(-24, 0, 0), "caja", [0.1, 0.26, 0.018], "tela_oro", Vector3(0, -0.11, 0))
	for k in 3:
		_q(l, "bruma_%d" % k, "raiz", Vector3(0.1 + 0.16 * (k - 1), 1.6 - 0.12 * k, 0.34), NULO, "esfera", [0.15 - 0.02 * k, 0.24], "blanco")
	_aro(l, "nube", Vector3(0, 0.42, 0), 0.24)


## El yelmo iba arriba del escudo con sus trapos al viento. No hay cabeza adentro. Tampoco hay viento.
static func _yelmo(l: Array) -> void:
	_q(l, "casco", "raiz", Vector3(0, 1.45, 0), NULO, "esfera", [0.32, 0.6], "plata", Vector3(0, 0.08, 0))
	_q(l, "gola", "casco", Vector3(0, -0.24, 0.02), NULO, "cono", [0.4, 0.27, 0.26, 14], "plata")
	_q(l, "ribete", "gola", Vector3(0, -0.12, 0), NULO, "toro", [0.36, 0.42], "oro")
	_q(l, "vacio", "casco", Vector3(0, 0.02, -0.17), NULO, "caja", [0.36, 0.24, 0.24], "hueco")
	_q(l, "ojo_*", "vacio", Vector3(0.09, 0.03, -0.125), NULO, "esfera", [0.04], "ojo_azul")
	_q(l, "visera", "casco", Vector3(0, 0.12, -0.06), NULO, "caja", [0.44, 0.05, 0.28], "oro", Vector3(0, 0.03, -0.14))
	for k in 5: # la reja de los nobles: cinco varas de oro
		_q(l, "vara_%d" % k, "visera", Vector3(-0.17 + 0.085 * k, 0.01, -0.27 + 0.02 * absf(k - 2.0)), Vector3(4, 0, 0), "cono", [0.016, 0.016, 0.34, 6], "oro", Vector3(0, -0.15, 0))
	_q(l, "barbote", "casco", Vector3(0, -0.16, -0.2), NULO, "caja", [0.42, 0.12, 0.2], "plata")
	_q(l, "burelete", "casco", Vector3(0, 0.3, 0), NULO, "toro", [0.17, 0.27], "tela_plata")
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "lazada_%d" % k, "burelete", Vector3(cos(a) * 0.22, 0, sin(a) * 0.22), Vector3(0, -rad_to_deg(a), 24), "toro", [0.035, 0.075], "tela_gules", NULO, Vector3(90, 0, 0))
	_q(l, "cimera", "burelete", Vector3(0, 0.04, 0), NULO, "cono", [0.13, 0.06, 0.3, 8], "gules", Vector3(0, 0.12, 0))
	for k in 5:
		_q(l, "airon_%d" % k, "cimera", Vector3(0, 0.24, 0), Vector3(12, 0, 24 * (k - 2)), "caja", [0.09, 0.56 - 0.06 * absf(k - 2.0), 0.025], "pluma_gules" if k % 2 == 0 else "pluma_plata", Vector3(0, 0.24, 0))
	for k in 3: # los lambrequines: tres hojas de trapo por lado, cada una con su rulo
		_q(l, "trapo_*%d" % k, "casco", Vector3(0.24, 0.22 - 0.05 * k, 0.1), Vector3(0, 0, 96 - 30 * k), "caja", [0.2, 0.46 + 0.08 * k, 0.03], "tela_gules" if k != 1 else "tela_plata", Vector3(0, -0.2, 0))
		_q(l, "rizo_*%d" % k, "trapo_*%d" % k, Vector3(0, -0.42 - 0.08 * k, 0), Vector3(0, 0, 58), "caja", [0.15, 0.34, 0.028], "tela_plata" if k != 1 else "tela_gules", Vector3(0, -0.14, 0))
		_q(l, "rulo_*%d" % k, "rizo_*%d" % k, Vector3(0, -0.3, 0), Vector3(0, 0, 70), "caja", [0.1, 0.22, 0.026], "tela_oro", Vector3(0, -0.09, 0))
	for k in 3:
		_q(l, "cola_%d" % k, "casco" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.12, 0.26) if k == 0 else Vector3(0, -0.36, 0), Vector3(-34, 0, 0) if k == 0 else Vector3(14, 0, 0), "caja", [0.34 - 0.07 * k, 0.4, 0.03], "tela_gules" if k != 1 else "tela_plata", Vector3(0, -0.18, 0))
	_aro(l, "cimera", Vector3(0, 0.9, 0), 0.2)


## Un cisne encadenado al agua que no estaba. Arrastra la cadena, y la cadena arrastra lo que agarra.
static func _cisne(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), Vector3(8, 0, 0), "esfera", [0.42, 0.72], "pluma_plata", NULO, NULO, Vector3(0.9, 1, 1.45))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.06, -0.4), NULO, "esfera", [0.3, 0.56], "pluma_plata")
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.2, -0.24, 0.06), Vector3(12, 0, 0), 0.18, 0.09, 0.05, "pluma_plata")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.16, 0), Vector3(-20, 0, 0), 0.2, 0.034, 0.03, "sable")
	_q(l, "palma_*", "pierna_*", Vector3(0, -0.2, -0.08), NULO, "prisma", [0.24, 0.28, 0.03], "sable", NULO, Vector3(-90, 0, 0))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.16, -0.5), Vector3(-30, 0, 0), "cono", [0.14, 0.11, 0.36, 10], "pluma_plata", Vector3(0, 0.14, 0))
	for k in range(1, 5):
		_q(l, "cuello_%d" % k, "cuello_%d" % (k - 1), Vector3(0, 0.28, 0), Vector3([34, 26, -44, -52][k - 1], 0, 0), "cono", [0.11 - 0.01 * k, 0.1 - 0.01 * k, 0.32, 10], "pluma_plata", Vector3(0, 0.13, 0))
	_q(l, "gorguera", "cuello_1", Vector3(0, 0.0, 0), NULO, "cono", [0.17, 0.14, 0.1, 12], "oro")
	for k in 6:
		var a := TAU * k / 6.0
		_q(l, "flor_%d" % k, "gorguera", Vector3(cos(a) * 0.14, 0.04, sin(a) * 0.14), Vector3(0, -rad_to_deg(a), -24), "cono", [0.035, 0.006, 0.13, 4], "oro", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello_4", Vector3(0, 0.28, 0), Vector3(48, 0, 0), "esfera", [0.12, 0.2], "pluma_plata", Vector3(0, 0.02, -0.04), NULO, Vector3(1, 1, 1.25))
	_q(l, "antifaz", "cabeza", Vector3(0, 0.02, -0.14), NULO, "caja", [0.15, 0.08, 0.1], "sable")
	_q(l, "pico", "antifaz", Vector3(0, 0.0, -0.04), Vector3(-94, 0, 0), "cono", [0.05, 0.03, 0.22, 8], "gules", Vector3(0, 0.1, 0))
	_q(l, "mandibula", "antifaz", Vector3(0, -0.035, -0.03), Vector3(-86, 0, 0), "cono", [0.036, 0.02, 0.18, 8], "gules", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.05, -0.11), NULO, "esfera", [0.024], "ojo")
	_q(l, "ala_*", "cuerpo", Vector3(0.32, 0.16, -0.22), Vector3(58, 0, -16), "cono", [0.09, 0.05, 0.66, 8], "pluma_plata", Vector3(0, 0.3, 0))
	for k in 4:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, 0.12 + 0.15 * k, 0.02), Vector3(58 - 6 * k, 0, 0), "caja", [0.04, 0.5, 0.17], "pluma_plata" if k != 2 else "pluma_azur", Vector3(0, 0.22, 0))
	for k in 3:
		_q(l, "timon_%d" % k, "cuerpo", Vector3(0.07 * (k - 1), 0.1, 0.5), Vector3(66, 0, 16 * (k - 1)), "caja", [0.13, 0.36, 0.03], "pluma_plata", Vector3(0, 0.15, 0))
	_q(l, "cadena_0", "gorguera", Vector3(0, -0.02, 0.15), Vector3(-44, 0, 0), "toro", [0.045, 0.075], "oro", Vector3(0, -0.055, 0), Vector3(90, 0, 0))
	for k in range(1, 9):
		_q(l, "cadena_%d" % k, "cadena_%d" % (k - 1), Vector3(0, -0.115, 0), Vector3(-9 if k < 6 else 14, 0, 0), "toro", [0.045, 0.075], "oro", Vector3(0, -0.055, 0), Vector3(90, 90 * (k % 2), 0))
	_aro(l, "cabeza", Vector3(0, 0.3, 0), 0.15)


## El sol del jefe del escudo: cara de señor, ocho rayos derechos y ocho torcidos. Sale cuando quiere.
static func _sol(l: Array) -> void:
	_q(l, "disco", "raiz", Vector3(0, 1.6, 0), NULO, "cono", [0.46, 0.46, 0.16, 20], "oro", NULO, Vector3(90, 0, 0))
	_q(l, "cara", "disco", Vector3(0, 0, -0.03), NULO, "esfera", [0.4, 0.8], "sol", NULO, NULO, Vector3(1, 1, 0.46))
	_q(l, "nariz", "cara", Vector3(0, -0.01, -0.18), Vector3(6, 0, 0), "prisma", [0.11, 0.22, 0.1], "oro")
	_q(l, "ojo_*", "cara", Vector3(0.14, 0.09, -0.15), NULO, "esfera", [0.062, 0.08], "blanco")
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.045), NULO, "esfera", [0.028], "sable")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.035, -0.01), Vector3(0, 0, 10), "caja", [0.15, 0.04, 0.11], "oro")
	_q(l, "mejilla_*", "cara", Vector3(0.2, -0.09, -0.1), NULO, "esfera", [0.1, 0.18], "gules", NULO, NULO, Vector3(1, 1, 0.6))
	_q(l, "bigote_*", "cara", Vector3(0.06, -0.13, -0.165), Vector3(0, -14, 72), "cono", [0.04, 0.006, 0.22, 6], "oro", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	_q(l, "mandibula", "cara", Vector3(0, -0.21, -0.12), NULO, "caja", [0.17, 0.05, 0.08], "gules")
	_q(l, "corazon_sol", "disco", Vector3(0, 0, 0.1), NULO, "cono", [0.3, 0.38, 0.08, 16], "picado", NULO, Vector3(90, 0, 0))
	for k in 8:
		var a := 45.0 * k
		var r := deg_to_rad(a)
		_q(l, "rayo_%d" % k, "disco", Vector3(sin(r) * 0.44, cos(r) * 0.44, 0), Vector3(0, 0, -a), "cono", [0.1, 0.006, 0.44, 4], "oro", Vector3(0, 0.2, 0))
		var t := deg_to_rad(a + 22.5)
		_q(l, "onda_%d" % k, "disco", Vector3(sin(t) * 0.44, cos(t) * 0.44, 0), Vector3(0, 0, -a - 22.5 + 16.0), "cono", [0.07, 0.05, 0.2, 5], "llama", Vector3(0, 0.08, 0))
		_q(l, "lengua_%d" % k, "onda_%d" % k, Vector3(0, 0.17, 0), Vector3(0, 0, -34), "cono", [0.052, 0.005, 0.24, 5], "llama", Vector3(0, 0.1, 0))
	_aro(l, "disco", Vector3(0, 1.0, 0), 0.22)


## Una luna acostada que se hamaca sobre el lomo. Cuando se da vuelta camina con las puntas, y ahí conviene correrse.
static func _creciente(l: Array) -> void:
	_q(l, "luna", "raiz", Vector3(0, 1.0, 0))
	for k in 9: # el gajo entero, en nueve dovelas que se afinan hacia los cuernos
		var a := -100.0 + 25.0 * k
		var r := deg_to_rad(a)
		var g := 0.4 * cos(r * 0.78) + 0.06
		_q(l, "gajo_%d" % k, "luna", Vector3(sin(r) * 0.72, -cos(r) * 0.72, 0), Vector3(0, 0, a), "caja", [0.38, g, 0.2 + g * 0.3], "plata" if k % 2 == 0 else "blanco")
		if k > 0 and k < 8:
			_q(l, "filete_%d" % k, "gajo_%d" % k, Vector3(0, -g * 0.5, 0), NULO, "caja", [0.36, 0.06, 0.26 + g * 0.3], "oro")
	for s: String in ["i", "d"]:
		var lado := -1.0 if s == "i" else 1.0
		_q(l, "cuerno_%s" % s, "gajo_%d" % (0 if s == "i" else 8), Vector3(0.17 * lado, 0.0, 0), Vector3(0, 0, 100 * -lado), "cono", [0.09, 0.006, 0.44, 6], "plata", Vector3(0, 0.18, 0))
		_q(l, "virola_%s" % s, "cuerno_%s" % s, Vector3(0, 0.02, 0), NULO, "toro", [0.07, 0.11], "oro")
	_q(l, "cara", "luna", Vector3(0, -0.5, -0.02), NULO, "esfera", [0.26, 0.44], "luna", NULO, NULO, Vector3(1, 1, 0.8))
	_q(l, "nariz", "cara", Vector3(0, -0.02, -0.2), Vector3(-14, 0, 0), "cono", [0.045, 0.02, 0.22, 6], "blanco", Vector3(0, 0, -0.03), Vector3(-70, 0, 0))
	_q(l, "parpado_*", "cara", Vector3(0.1, 0.05, -0.17), Vector3(0, 0, -10), "caja", [0.13, 0.05, 0.07], "azur")
	_q(l, "ojo_*", "cara", Vector3(0.1, 0.005, -0.175), NULO, "esfera", [0.04], "ojo_azul")
	_q(l, "mandibula", "cara", Vector3(0, -0.13, -0.14), NULO, "caja", [0.14, 0.035, 0.07], "gules")
	_q(l, "estrella", "luna", Vector3(0, 0.12, 0), NULO, "esfera", [0.08], "luna")
	for k in 5:
		var a := 72.0 * k
		_q(l, "punta_%d" % k, "estrella", Vector3(sin(deg_to_rad(a)) * 0.05, cos(deg_to_rad(a)) * 0.05, 0), Vector3(0, 0, -a), "cono", [0.05, 0.005, 0.22, 4], "oro", Vector3(0, 0.1, 0))
	_aro(l, "estrella", Vector3(0, 0.4, 0), 0.2)


## Se pinta con una herradura en el pico, porque decían que digería el hierro. No lo digiere. Lo tira.
static func _avestruz(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.22, 0.06), Vector3(6, 0, 0), "esfera", [0.4, 0.68], "pluma_sable", NULO, NULO, Vector3(0.9, 1, 1.3))
	_tramo(l, "muslo_*", "cadera", Vector3(0.18, -0.16, 0), Vector3(26, 0, 0), 0.46, 0.15, 0.07, "piel")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.44, 0), Vector3(-46, 0, 0), 0.66, 0.06, 0.045, "piel")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.66, -0.06), Vector3(14, 0, 0), "caja", [0.09, 0.07, 0.3], "piel")
	_q(l, "una_*", "pie_*", Vector3(0, 0, -0.14), Vector3(-98, 0, 0), "cono", [0.04, 0.005, 0.18, 5], "gules", Vector3(0, 0.06, 0))
	_q(l, "dedo_*", "pie_*", Vector3(0.05, 0, -0.04), Vector3(0, -34, 0), "caja", [0.05, 0.05, 0.18], "piel", Vector3(0, 0, -0.06))
	for k in 4: # el plumón del lomo
		_q(l, "plumon_%d" % k, "cadera", Vector3(0.16 * (-1 if k % 2 == 0 else 1), 0.24, -0.16 + 0.26 * (k / 2)), NULO, "esfera", [0.2, 0.3], "pluma_sable")
	for k in 5:
		_q(l, "penacho_%d" % k, "cadera", Vector3(0.07 * (k - 2), 0.14, 0.42), Vector3(46, 0, 20 * (k - 2)), "cono", [0.07, 0.09, 0.4, 6], "pluma_plata", Vector3(0, 0.16, 0))
		_q(l, "voluta_%d" % k, "penacho_%d" % k, Vector3(0, 0.36, 0), Vector3(60, 0, 0), "cono", [0.09, 0.015, 0.22, 6], "pluma_plata", Vector3(0, 0.08, 0))
	_q(l, "ala_*", "cadera", Vector3(0.33, 0.12, -0.16), Vector3(108, 0, -10), "cono", [0.12, 0.07, 0.46, 7], "pluma_sable", Vector3(0, 0.2, 0))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, 0.22 + 0.1 * k, 0.03), Vector3(34 - 14 * k, 0, 0), "caja", [0.04, 0.36, 0.14], "pluma_plata", Vector3(0, 0.15, 0))
	_q(l, "cuello_0", "cadera", Vector3(0, 0.14, -0.42), Vector3(-20, 0, 0), "cono", [0.12, 0.07, 0.42, 9], "piel", Vector3(0, 0.17, 0))
	for k in range(1, 4):
		_q(l, "cuello_%d" % k, "cuello_%d" % (k - 1), Vector3(0, 0.34, 0), Vector3([16, 8, -10][k - 1], 0, 0), "cono", [0.068 - 0.004 * k, 0.064 - 0.004 * k, 0.38, 9], "piel", Vector3(0, 0.16, 0))
	_q(l, "corbata", "cuello_0", Vector3(0, 0.1, 0), NULO, "cono", [0.17, 0.1, 0.18, 10], "pluma_plata")
	_q(l, "cabeza", "cuello_3", Vector3(0, 0.36, -0.02), Vector3(6, 0, 0), "esfera", [0.12, 0.2], "piel", NULO, NULO, Vector3(1, 1, 1.3))
	for k in 3:
		_q(l, "pelo_%d" % k, "cabeza", Vector3(0.03 * (k - 1), 0.08, 0.03), Vector3(20, 0, -20 * (k - 1)), "cono", [0.014, 0.003, 0.16, 4], "sable", Vector3(0, 0.07, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.03, -0.07), NULO, "esfera", [0.036], "ojo")
	_q(l, "pico", "cabeza", Vector3(0, 0.0, -0.13), NULO, "caja", [0.12, 0.04, 0.18], "oro", Vector3(0, 0, -0.05))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.04, -0.12), Vector3(-10, 0, 0), "caja", [0.11, 0.03, 0.17], "oro", Vector3(0, 0, -0.05))
	_q(l, "herradura", "pico", Vector3(0, -0.02, -0.1))
	for k in 7: # abierta para abajo
		var a := deg_to_rad(-120.0 + 40.0 * k)
		_q(l, "hierro_%d" % k, "herradura", Vector3(sin(a) * 0.16, -0.14 + cos(a) * 0.18, 0), Vector3(0, 0, -rad_to_deg(a)), "caja", [0.14, 0.06, 0.03], "hierro")
	_aro(l, "cabeza", Vector3(0, 0.32, 0), 0.16)


## La mirleta es la golondrina que se pinta sin patas, para los hijos que no heredan dónde posarse. No se posa.
static func _mirleta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, 0), Vector3(-6, 0, 0), "esfera", [0.17, 0.3], "azur", NULO, NULO, Vector3(1, 1, 1.7))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.03, -0.1), NULO, "esfera", [0.15, 0.26], "blanco", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "munon_*", "cuerpo", Vector3(0.07, -0.13, 0.04), Vector3(160, 0, -10), "cono", [0.06, 0.012, 0.13, 6], "pluma_oro", Vector3(0, 0.03, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.08, -0.25), Vector3(6, 0, 0), "esfera", [0.125, 0.23], "azur")
	_q(l, "antifaz", "cabeza", Vector3(0, 0.015, -0.075), NULO, "caja", [0.22, 0.055, 0.09], "sable")
	_q(l, "pico", "cabeza", Vector3(0, -0.005, -0.11), Vector3(-92, 0, 0), "cono", [0.035, 0.004, 0.15, 6], "oro", Vector3(0, 0.06, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.03, -0.1), Vector3(-84, 0, 0), "cono", [0.024, 0.004, 0.11, 6], "gules", Vector3(0, 0.045, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.085, 0.03, -0.085), NULO, "esfera", [0.022], "ojo")
	_q(l, "cresta", "cabeza", Vector3(0, 0.1, 0.03), Vector3(50, 0, 0), "cono", [0.04, 0.005, 0.16, 5], "pluma_oro", Vector3(0, 0.06, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.12, 0.07, -0.05), Vector3(0, 12, -80), "cono", [0.055, 0.03, 0.4, 7], "pluma_azur", Vector3(0, 0.18, 0))
	_q(l, "punta_*", "ala_*", Vector3(0, 0.37, 0), Vector3(34, 0, 10), "cono", [0.03, 0.006, 0.5, 6], "pluma_azur", Vector3(0, 0.23, 0))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, 0.08 + 0.12 * k, 0.02), Vector3(80 - 8 * k, 0, 0), "caja", [0.02, 0.3 + 0.03 * k, 0.13], "pluma_azur" if k != 1 else "pluma_oro", Vector3(0, 0.13, 0))
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0, 0.08 + 0.13 * k, 0.01), Vector3(56 - 14 * k, 0, 0), "caja", [0.016, 0.26, 0.09], "pluma_plata" if k == 1 else "pluma_azur", Vector3(0, 0.11, 0))
	_q(l, "horquilla_*", "cuerpo", Vector3(0.03, 0.02, 0.24), Vector3(88, -16, 0), "cono", [0.05, 0.006, 0.52, 5], "pluma_azur", Vector3(0, 0.24, 0))
	_q(l, "banda", "cuerpo", Vector3(0, 0.01, 0.04), Vector3(90, 0, 0), "toro", [0.13, 0.175], "oro")
	_aro(l, "cabeza", Vector3(0, 0.25, 0), 0.12)


## Tres pétalos y un nudo. Los reyes la usaban para firmar; esta aprendió a firmar sola, y firma con lo que tiene enfrente.
static func _lis(l: Array) -> void:
	_q(l, "nudo", "raiz", Vector3(0, 0.86, 0), NULO, "cono", [0.2, 0.2, 0.16, 12], "oro", NULO, NULO, Vector3(1.5, 1, 1))
	_q(l, "gema", "nudo", Vector3(0, 0, -0.2), NULO, "esfera", [0.07], "gules")
	for k in 3: # abajo del nudo, las tres puntas en las que camina
		var c: String = ["pie_i", "pie_m", "pie_d"][k]
		_q(l, c, "nudo", Vector3(0.16 * (k - 1), -0.05, 0.08 if k == 1 else -0.02), Vector3(-10 if k == 1 else 6, 0, 22 * (k - 1)), "cono", [0.075, 0.13, 0.5, 8], "azur" if k != 1 else "oro", Vector3(0, -0.22, 0))
		_q(l, "punta_%d" % k, c, Vector3(0, -0.44, 0), Vector3(0, 0, -30 * (k - 1)), "cono", [0.02, 0.078, 0.38, 8], "azur" if k != 1 else "oro", Vector3(0, -0.15, 0))
	_q(l, "torso", "nudo", Vector3(0, 0.07, 0), NULO, "cono", [0.13, 0.27, 0.56, 10], "azur", Vector3(0, 0.26, 0), NULO, Vector3(1, 1, 0.62))
	_q(l, "petalo", "torso", Vector3(0, 0.52, 0), NULO, "cono", [0.27, 0.01, 0.72, 10], "azur", Vector3(0, 0.34, 0), NULO, Vector3(1, 1, 0.62))
	_q(l, "nervio", "torso", Vector3(0, 0.1, -0.13), Vector3(-6, 0, 0), "caja", [0.04, 0.62, 0.05], "oro", Vector3(0, 0.3, 0))
	_q(l, "ojo_*", "torso", Vector3(0.1, 0.46, -0.15), NULO, "esfera", [0.036], "ojo")
	_q(l, "ceja_*", "torso", Vector3(0.1, 0.53, -0.15), Vector3(0, 0, 16), "caja", [0.13, 0.03, 0.06], "oro")
	_tramo(l, "brazo_*", "nudo", Vector3(0.18, 0.04, 0), Vector3(0, 0, 158), 0.5, 0.09, 0.13, "azur")
	_q(l, "hoja_*", "brazo_*", Vector3(0, -0.48, 0), Vector3(0, 0, -62), "cono", [0.1, 0.13, 0.42, 9], "azur", Vector3(0, -0.18, 0))
	_q(l, "rulo_*", "hoja_*", Vector3(0, -0.37, 0), Vector3(0, 0, -72), "cono", [0.045, 0.1, 0.34, 9], "azur", Vector3(0, -0.14, 0))
	_q(l, "gancho_*", "rulo_*", Vector3(0, -0.29, 0), Vector3(0, 0, -60), "cono", [0.006, 0.046, 0.24, 8], "oro", Vector3(0, -0.1, 0))
	_q(l, "ribete_*", "hoja_*", Vector3(0, -0.02, 0), NULO, "toro", [0.1, 0.15], "oro")
	for k in 3:
		_q(l, "estambre_*%d" % k, "nudo", Vector3(0.12 + 0.05 * k, 0.05, -0.05), Vector3(-14, 0, -24 - 13 * k), "cono", [0.014, 0.01, 0.42 - 0.05 * k, 5], "oro", Vector3(0, 0.2, 0))
		_q(l, "antera_*%d" % k, "estambre_*%d" % k, Vector3(0, 0.41 - 0.05 * k, 0), NULO, "esfera", [0.035, 0.08], "gules")
	_aro(l, "petalo", Vector3(0, 0.82, 0), 0.2)


## La pantera de los escudos echa fuego por la boca y por las orejas, y tiene lunares de todos los esmaltes. Es la que más come.
static func _pantera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.92, 0), NULO, "capsula", [0.25, 1.3], "pelo_plata", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.0, -0.4), NULO, "esfera", [0.29, 0.54], "pelo_plata")
	_patas(l, 0, Vector3(0.18, -0.1, -0.44), 0.8, 0.105, "pelo_plata", "gules")
	_patas(l, 1, Vector3(0.18, -0.08, 0.48), 0.84, 0.13, "pelo_plata", "gules")
	var tintas := ["gules", "azur", "sinople", "purpura", "sable", "oro"]
	for k in 6: # los lunares, uno de cada esmalte por flanco
		_q(l, "lunar_*%d" % k, "cuerpo", Vector3(0.215, 0.09 - 0.12 * (k % 2), -0.46 + 0.19 * k), NULO, "esfera", [0.075, 0.13], tintas[k], NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.56), Vector3(-42, 0, 0), "cono", [0.2, 0.14, 0.4, 10], "pelo_plata", Vector3(0, 0.15, 0))
	_q(l, "gargantilla", "cuello", Vector3(0, 0.12, 0), NULO, "toro", [0.15, 0.2], "oro")
	_q(l, "cabeza", "cuello", Vector3(0, 0.36, -0.02), Vector3(40, 0, 0), "esfera", [0.18, 0.32], "pelo_plata", Vector3(0, 0.03, -0.02))
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.17), NULO, "caja", [0.15, 0.1, 0.16], "pelo_plata", Vector3(0, 0, -0.03))
	_q(l, "nariz", "hocico", Vector3(0, 0.03, -0.11), NULO, "esfera", [0.04, 0.05], "gules")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.09, -0.12), Vector3(-28, 0, 0), "caja", [0.13, 0.05, 0.19], "pelo_plata", Vector3(0, 0, -0.07))
	_q(l, "colmillo_*", "hocico", Vector3(0.05, -0.04, -0.09), NULO, "cono", [0.004, 0.018, 0.09, 5], "colmillo", Vector3(0, -0.035, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.085, 0.07, -0.145), NULO, "esfera", [0.032], "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.15, 0.0), Vector3(0, 0, -22), "cono", [0.07, 0.04, 0.13, 7], "pelo_plata", Vector3(0, 0.05, 0))
	_q(l, "fuego_*", "oreja_*", Vector3(0, 0.1, 0), Vector3(20, 0, -14), "cono", [0.05, 0.006, 0.28, 6], "llama", Vector3(0, 0.12, 0))
	_q(l, "chispa_*", "fuego_*", Vector3(0, 0.14, 0.02), Vector3(34, 0, 0), "cono", [0.03, 0.004, 0.2, 5], "lengua", Vector3(0, 0.08, 0))
	_q(l, "aliento", "mandibula", Vector3(0, 0.05, -0.14), Vector3(-76, 0, 0), "cono", [0.05, 0.008, 0.26, 7], "llama", Vector3(0, 0.1, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.08, 0.76), Vector3(70, 0, 0), "cono", [0.055, 0.05, 0.38, 8], "pelo_plata", Vector3(0, 0.17, 0))
	for k in range(1, 4):
		_q(l, "cola_%d" % k, "cola_%d" % (k - 1), Vector3(0, 0.34, 0), Vector3(-34, 0, 0), "cono", [0.054 - 0.006 * k, 0.05 - 0.006 * k, 0.38, 8], "pelo_plata" if k % 2 == 0 else tintas[k], Vector3(0, 0.17, 0))
	_aro(l, "cabeza", Vector3(0, 0.44, 0), 0.18)


## Dos patas, dos alas y la cola con un nudo. El nudo lo hizo el pintor, para que no se fuera. Se fue con nudo y todo.
static func _guiverno(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.09, 0), Vector3(12, 0, 0), "capsula", [0.3, 1.24], "escama_sinople", NULO, Vector3(90, 0, 0))
	_q(l, "panza", "cuerpo", Vector3(0, -0.1, -0.1), NULO, "capsula", [0.24, 1.0], "vientre", NULO, Vector3(90, 0, 0))
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.24, -0.08, 0.12), Vector3(20, 0, 6), 0.52, 0.17, 0.09, "escama_sinople")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.5, 0), Vector3(-44, 0, -4), 0.52, 0.08, 0.055, "escama_sinople")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.51, -0.05), Vector3(12, 0, 0), "caja", [0.2, 0.09, 0.26], "escama_sinople")
	for k in 3:
		_q(l, "una_*%d" % k, "pie_*", Vector3(-0.07 + 0.07 * k, 0, -0.12), Vector3(-98, 0, 0), "cono", [0.032, 0.004, 0.18, 5], "gules", Vector3(0, 0.06, 0))
	for k in 5:
		_q(l, "espina_%d" % k, "cuerpo", Vector3(0, 0.28, -0.44 + 0.23 * k), Vector3(26, 0, 0), "prisma", [0.05, 0.24, 0.15], "gules", Vector3(0, 0.07, 0))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.1, -0.56), Vector3(-46, 0, 0), "cono", [0.22, 0.16, 0.44, 10], "escama_sinople", Vector3(0, 0.17, 0))
	for k in range(1, 3):
		_q(l, "cuello_%d" % k, "cuello_%d" % (k - 1), Vector3(0, 0.35, 0), Vector3(22, 0, 0), "cono", [0.165 - 0.02 * k, 0.15 - 0.02 * k, 0.4, 10], "escama_sinople", Vector3(0, 0.16, 0))
		_q(l, "puas_%d" % k, "cuello_%d" % k, Vector3(0, 0.16, 0.12), Vector3(50, 0, 0), "prisma", [0.04, 0.18, 0.14], "gules", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello_2", Vector3(0, 0.36, 0), Vector3(-14, 0, 0), "esfera", [0.17, 0.3], "escama_sinople", Vector3(0, 0.02, -0.04), NULO, Vector3(1, 1, 1.2))
	_q(l, "hocico", "cabeza", Vector3(0, 0.02, -0.2), NULO, "caja", [0.17, 0.1, 0.3], "escama_sinople", Vector3(0, 0, -0.07))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.13), Vector3(-24, 0, 0), "caja", [0.14, 0.05, 0.32], "escama_sinople", Vector3(0, 0, -0.12))
	_q(l, "lengua", "mandibula", Vector3(0, 0.03, -0.18), Vector3(16, 0, 0), "prisma", [0.07, 0.34, 0.02], "gules", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "colmillo_*", "hocico", Vector3(0.06, -0.04, -0.17), NULO, "cono", [0.004, 0.02, 0.1, 5], "colmillo", Vector3(0, -0.04, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.125, 0.08, -0.12), NULO, "esfera", [0.034], "ojo")
	_q(l, "cuerno_*", "cabeza", Vector3(0.09, 0.12, 0.08), Vector3(52, 0, -14), "cono", [0.045, 0.005, 0.34, 7], "gules", Vector3(0, 0.15, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.24, 0.16, -0.26), Vector3(14, 0, -44), "cono", [0.07, 0.045, 0.82, 8], "escama_sinople", Vector3(0, 0.38, 0))
	_q(l, "punta_*", "ala_*", Vector3(0, 0.78, 0), Vector3(-10, 0, -46), "cono", [0.045, 0.014, 0.9, 7], "escama_sinople", Vector3(0, 0.42, 0))
	for k in 3:
		_q(l, "varilla_*%d" % k, "ala_*", Vector3(0, 0.78, 0), Vector3(104 + 20 * k, 0, -16 + 18 * k), "cono", [0.024, 0.008, 0.86 - 0.1 * k, 6], "escama_sinople", Vector3(0, 0.4, 0))
		_q(l, "tela_*%d" % k, "varilla_*%d" % k, Vector3(0, 0.06, 0), NULO, "prisma", [0.44, 0.74 - 0.09 * k, 0.012], "ala_gules", Vector3(0, 0.34, 0), Vector3(180, 90, 0))
	_q(l, "garfio_*", "ala_*", Vector3(0, 0.8, -0.02), Vector3(-50, 0, 0), "cono", [0.04, 0.004, 0.2, 5], "gules", Vector3(0, 0.08, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.0, 0.62), Vector3(98, 0, 0), "cono", [0.22, 0.15, 0.54, 10], "escama_sinople", Vector3(0, 0.2, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0.44, 0), Vector3(-14, 0, 0), "cono", [0.15, 0.1, 0.5, 10], "escama_sinople", Vector3(0, 0.2, 0))
	_q(l, "lazo_0", "cola_1", Vector3(0, 0.46, 0), Vector3(20, 0, 34), "toro", [0.1, 0.24], "escama_sinople")
	_q(l, "lazo_1", "cola_1", Vector3(0.05, 0.56, 0.02), Vector3(74, 20, 0), "toro", [0.09, 0.22], "escama_plata")
	_q(l, "cola_2", "cola_1", Vector3(0, 0.66, 0), Vector3(-34, 0, 0), "cono", [0.085, 0.045, 0.48, 9], "escama_sinople", Vector3(0, 0.2, 0))
	_q(l, "cola_3", "cola_2", Vector3(0, 0.42, 0), Vector3(-34, 0, 0), "cono", [0.046, 0.026, 0.4, 8], "escama_sinople", Vector3(0, 0.18, 0))
	_q(l, "aguijon", "cola_3", Vector3(0, 0.36, 0), NULO, "cono", [0.1, 0.006, 0.34, 4], "gules", Vector3(0, 0.15, 0))
	_aro(l, "cabeza", Vector3(0, 0.4, 0), 0.2)


# --- Andares ---

## Un aleteo: el ala y su punta, que llega tarde. `eje` es el giro del ala derecha; la izquierda va espejada.
static func _aleteo(eje: Vector3, veces: int, punta := 0.8) -> Array:
	var otro := Vector3(eje.x, -eje.y, -eje.z)
	return [["ala_d", eje, 0.0, veces], ["ala_i", otro, 0.0, veces], ["punta_d", eje * punta, 0.16, veces], ["punta_i", otro * punta, 0.16, veces]]

## Las canas acompañan a sus patas con un cuarto de paso de atraso.
static func _canas(giro: float) -> Array:
	return [["cana_i0", Vector3(giro, 0, 0), 0.25, 1], ["cana_d0", Vector3(giro, 0, 0), 0.75, 1], ["cana_i1", Vector3(giro, 0, 0), 0.75, 1], ["cana_d1", Vector3(giro, 0, 0), 0.25, 1]]

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"leon_rampante": # a los saltitos, con las dos manos en alto: bajarlas sería otro escudo
			var colea := func(a: float) -> Array:
				return _onda("cola_%d", 5, Vector3(a, 0, a * 1.4), 0.12) + [["mechon_1", Vector3(5, 0, 5), 0.0, 1], ["mechon_4", Vector3(5, 0, 5), 0.5, 1]]
			return {
				"idle": [2.8, colea.call(5.0) + [["torso", Vector3(3, 6, 2), 0.0, 1], ["brazo_i", Vector3(10, 0, 0), 0.0, 1], ["brazo_d", Vector3(10, 0, 0), 0.4, 1], ["cabeza", Vector3(4, 14, 0), 0.2, 1], ["mandibula", Vector3(6, 0, 0), 0.0, 2]]],
				"walk": [1.1, colea.call(8.0) + _bipedo(20, 24) + [["cadera", "p", Vector3(0, 0.09, 0), 0.0, 1], ["torso", Vector3(4, 10, 0), 0.0, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0.0, 1]]],
				"run": [0.62, colea.call(12.0) + _bipedo(36, 34) + [["cadera", "p", Vector3(0, 0.2, 0), 0.0, 1], ["torso", Vector3(-9, 8, 0), 0.0, 1], ["brazo_i", Vector3(30, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0.0, 1], ["mandibula", Vector3(10, 0, 0), 0.0, 1]]],
			}
		&"grifo_tenante": # paso de desfile: levanta las de adelante mucho más de lo necesario
			return {
				"idle": [3.0, _aleteo(Vector3(4, 0, 6), 1) + [["cuello", Vector3(4, 10, 0), 0.0, 1], ["cabeza", Vector3(0, 18, 8), 0.3, 1], ["cola_0", Vector3(6, 0, 18), 0.0, 1], ["cola_1", Vector3(10, 0, 22), 0.2, 1], ["mandibula", Vector3(8, 0, 0), 0.0, 2]]],
				"walk": [1.3, _pasos(2, Vector3(20, 0, 0)) + _canas(12.0) + _aleteo(Vector3(5, 0, 8), 1) + [["cuello", Vector3(8, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cola_0", Vector3(0, 0, 22), 0.0, 1]]],
				"run": [0.7, _pasos(2, Vector3(38, 0, 0)) + _canas(20.0) + _aleteo(Vector3(10, 0, 34), 1) + [["cuerpo", Vector3(7, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.16, 0), 0.0, 1], ["cuello", Vector3(-9, 0, 0), 0.0, 1], ["cola_1", Vector3(20, 0, 0), 0.0, 1]]],
			}
		&"unicornio_barda": # trote corto de justa; al galope baja la testuz y el cuerno queda en ristre
			var tela := func(a: float) -> Array:
				return [["gualdrapa", Vector3(a, 0, a * 0.8), 0.1, 1], ["crin_0", Vector3(a * 2.0, 0, 0), 0.0, 1], ["crin_1", Vector3(a * 2.0, 0, 0), 0.2, 1], ["crin_2", Vector3(a * 2.0, 0, 0), 0.4, 1], ["cola_0", Vector3(a * 2.0, 0, a * 2.0), 0.0, 1], ["cola_1", Vector3(a * 3.0, 0, a * 2.0), 0.2, 1]]
			return {
				"idle": [3.4, tela.call(1.5) + [["cuello", Vector3(5, 5, 0), 0.0, 1], ["cabeza", Vector3(6, 0, 0), 0.3, 1], ["oreja_i", Vector3(14, 0, 8), 0.0, 3], ["oreja_d", Vector3(14, 0, -8), 0.5, 2], ["pata_i0", Vector3(8, 0, 0), 0.0, 1]]],
				"walk": [1.2, tela.call(2.5) + _pasos(2, Vector3(20, 0, 0)) + _canas(18.0) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuello", Vector3(7, 0, 0), 0.0, 2]]],
				"run": [0.56, tela.call(4.0) + _pasos(2, Vector3(38, 0, 0)) + _canas(30.0) + [["cuerpo", Vector3(6, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.15, 0), 0.0, 1], ["cuello", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"aguila_bicefala": # cada cabeza mira para su lado y las dos se corrigen
			var pelea := func(a: float) -> Array:
				return [["cuello_i", Vector3(a, a * 1.4, 0), 0.0, 1], ["cuello_d", Vector3(a, a * 1.4, 0), 0.5, 1], ["cabeza_i", Vector3(a, 20, 0), 0.2, 1], ["cabeza_d", Vector3(a, 20, 0), 0.7, 1], ["cinta_i", Vector3(12, 0, 8), 0.1, 1], ["cinta_d", Vector3(12, 0, -8), 0.3, 1]]
			return {
				"idle": [1.5, pelea.call(8.0) + _aleteo(Vector3(0, 0, 26), 1) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.25, 1], ["muslo_i", Vector3(8, 0, 0), 0.0, 1], ["muslo_d", Vector3(8, 0, 0), 0.5, 1]]],
				"walk": [1.1, pelea.call(6.0) + _aleteo(Vector3(8, 0, 34), 1) + [["cuerpo", "p", Vector3(0, 0.2, 0), 0.25, 1], ["cuerpo", Vector3(4, 0, 5), 0.0, 1]]],
				"run": [0.66, pelea.call(4.0) + _aleteo(Vector3(16, 0, 44), 1) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.25, 1], ["cuerpo", Vector3(-12, 0, 0), 0.0, 1], ["timon_0", Vector3(0, 0, 8), 0.0, 1], ["timon_4", Vector3(0, 0, 8), 0.5, 1]]],
			}
		&"jabali_defensa": # hociquea, se rasca una defensa con la otra y arranca de golpe
			var eriza := func(a: float) -> Array:
				return _onda("cerda_%d", 7, Vector3(a, 0, 0), 0.08) + [["cola_0", Vector3(0, 0, 30), 0.0, 2], ["oreja_i", Vector3(12, 0, 0), 0.0, 2], ["oreja_d", Vector3(12, 0, 0), 0.3, 2]]
			return {
				"idle": [2.6, eriza.call(6.0) + [["cabeza", Vector3(9, 12, 0), 0.0, 1], ["mandibula", Vector3(0, 7, 0), 0.0, 3], ["pata_d0", Vector3(14, 0, 0), 0.0, 2]]],
				"walk": [0.9, eriza.call(8.0) + _pasos(2, Vector3(22, 0, 0)) + _canas(12.0) + [["cuerpo", Vector3(0, 0, 4), 0.0, 1], ["cabeza", Vector3(8, 6, 0), 0.0, 2]]],
				"run": [0.4, eriza.call(16.0) + _pasos(2, Vector3(40, 0, 0)) + _canas(22.0) + [["cuerpo", Vector3(9, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 1], ["cabeza", Vector3(-8, 0, 0), 0.0, 1]]],
			}
		&"oso_collarin": # la cadena marca el paso: cada eslabón llega después
			var tintinea := func(a: float) -> Array:
				return _onda("cadena_%d", 5, Vector3(a, 0, a * 1.5), 0.1)
			return {
				"idle": [3.4, tintinea.call(5.0) + [["torso", Vector3(2, 5, 4), 0.0, 1], ["cabeza", Vector3(6, 14, 0), 0.2, 1], ["mandibula", Vector3(8, 0, 0), 0.0, 1], ["brazo_i", Vector3(6, 0, 4), 0.0, 1], ["brazo_d", Vector3(6, 0, -4), 0.0, 1]]],
				"walk": [1.5, tintinea.call(9.0) + _bipedo(18, 14) + [["cadera", Vector3(0, 7, 7), 0.0, 1], ["cadera", "p", Vector3(0, 0.05, 0), 0.0, 2], ["torso", Vector3(3, -5, -5), 0.0, 1], ["brazo_i", Vector3(14, 0, 0), 0.5, 1], ["brazo_d", Vector3(14, 0, 0), 0.0, 1]]],
				"run": [0.86, tintinea.call(16.0) + _bipedo(30, 24) + [["cadera", Vector3(0, 9, 8), 0.0, 1], ["cadera", "p", Vector3(0, 0.09, 0), 0.0, 2], ["torso", Vector3(-10, 0, 0), 0.0, 2], ["brazo_i", Vector3(32, 0, 12), 0.5, 1], ["brazo_d", Vector3(32, 0, -12), 0.0, 1]]],
			}
		&"delfin_ondeado": # nada en el aire sobre tres olas pintadas que van con él
			var nada := func(a: float, alto: float) -> Array:
				return _onda("cola_%d", 4, Vector3(a, 0, 0), 0.14) + [["cuerpo", Vector3(a * 0.7, 0, 0), 0.5, 1], ["cuerpo", "p", Vector3(0, alto, 0), 0.25, 1], ["aleta_i", Vector3(18, 0, 14), 0.0, 1], ["aleta_d", Vector3(18, 0, -14), 0.0, 1],
					["ola_0", "p", Vector3(0, 0.14, 0), 0.0, 1], ["ola_1", "p", Vector3(0, 0.14, 0), 0.33, 1], ["ola_2", "p", Vector3(0, 0.14, 0), 0.66, 1], ["ola_0", Vector3(0, 0, 30), 0.0, 1], ["ola_2", Vector3(0, 0, 30), 0.5, 1]]
			return {
				"idle": [2.4, nada.call(8.0, 0.16) + [["mandibula", Vector3(12, 0, 0), 0.0, 1], ["ceja_i", Vector3(0, 0, 8), 0.0, 2], ["ceja_d", Vector3(0, 0, -8), 0.0, 2]]],
				"walk": [1.4, nada.call(14.0, 0.24)],
				"run": [0.7, nada.call(20.0, 0.3) + [["cabeza", Vector3(8, 0, 0), 0.5, 1]]],
			}
		&"arbol_arrancado": # tres pares de raíces, una después de la otra, como quien camina con zancos
			var hojas := func(a: float) -> Array:
				return _onda("mata_%d", 5, Vector3(a, 0, a), 0.17) + [["copa", Vector3(a * 0.5, a, a * 0.5), 0.1, 1], ["brote", Vector3(a, 0, a), 0.3, 1]]
			return {
				"idle": [4.0, hojas.call(4.0) + [["tronco", Vector3(1.5, 3, 1.5), 0.0, 1], ["brazo_i", Vector3(6, 0, 5), 0.0, 1], ["brazo_d", Vector3(6, 0, -5), 0.4, 1], ["mandibula", Vector3(8, 0, 0), 0.0, 1], ["ceja_i", Vector3(0, 0, 6), 0.0, 1]]],
				"walk": [1.8, hojas.call(6.0) + _pasos(3, Vector3(0, 16, 12)) + [["tronco", Vector3(3, 5, 4), 0.0, 1], ["tronco", "p", Vector3(0, 0.05, 0), 0.0, 2], ["brazo_i", Vector3(14, 0, 0), 0.5, 1], ["brazo_d", Vector3(14, 0, 0), 0.0, 1]]],
				"run": [0.9, hojas.call(10.0) + _pasos(3, Vector3(0, 26, 18)) + [["tronco", Vector3(-6, 8, 5), 0.0, 1], ["tronco", "p", Vector3(0, 0.09, 0), 0.0, 2], ["brazo_i", Vector3(26, 0, 12), 0.5, 1], ["brazo_d", Vector3(26, 0, -12), 0.0, 1]]],
			}
		&"bicha_coronada": # las roscas giran una contra otra y el cuello se queda quieto, que es de buena familia
			var enrosca := func(a: float) -> Array:
				return [["cuerpo", Vector3(0, a, 0), 0.0, 1], ["rosca_1", Vector3(2, a * 1.6, 3), 0.25, 1], ["rosca_2", Vector3(3, a * -2.2, 3), 0.4, 1], ["cola_0", Vector3(0, 0, a), 0.0, 1], ["cola_1", Vector3(0, 0, a * 1.4), 0.15, 1], ["cola_2", Vector3(0, 0, a * 2.0), 0.3, 1], ["lengua", Vector3(18, 0, 0), 0.0, 4]]
			return {
				"idle": [3.0, enrosca.call(8.0) + _onda("cuello_%d", 5, Vector3(4, 0, 5), 0.14) + [["cabeza", Vector3(4, 14, 0), 0.0, 1]]],
				"walk": [1.4, enrosca.call(16.0) + _onda("cuello_%d", 5, Vector3(5, 0, 8), 0.14) + [["cuerpo", "p", Vector3(0.08, 0, 0.05), 0.0, 1]]],
				"run": [0.7, enrosca.call(26.0) + _onda("cuello_%d", 5, Vector3(7, 0, 6), 0.14) + [["cuerpo", "p", Vector3(0.12, 0.02, 0.08), 0.0, 1], ["membrana_i", Vector3(0, 0, 14), 0.0, 1], ["membrana_d", Vector3(0, 0, -14), 0.0, 1]]],
			}
		&"torre_donjonada": # camina como un mueble que mudan entre cuatro
			var mudanza := func(a: float) -> Array:
				return [["cuerpo", Vector3(a * 0.4, 0, a), 0.0, 1], ["torrecilla_0", Vector3(0, 0, a * 0.8), 0.2, 1], ["torrecilla_1", Vector3(a * 0.6, 0, a), 0.35, 1], ["torrecilla_2", Vector3(0, 0, a * 0.8), 0.5, 1], ["bandera", Vector3(0, 26, 0), 0.0, 2]]
			return {
				"idle": [3.8, mudanza.call(1.2) + [["reja", "p", Vector3(0, 0.05, 0), 0.0, 1], ["ceja_i", Vector3(0, 0, 6), 0.0, 1], ["ceja_d", Vector3(0, 0, -6), 0.0, 1]]],
				"walk": [1.8, mudanza.call(4.0) + _pasos(2, Vector3(20, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
				"run": [1.0, mudanza.call(6.0) + _pasos(2, Vector3(32, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["reja", "p", Vector3(0, 0.12, 0), 0.0, 2]]],
			}
		&"brazo_armado": # saluda, mide, corrige la guardia: esgrima sin esgrimista
			var trapo := func(a: float) -> Array:
				return _onda("manga_%d", 3, Vector3(a, 0, 4), 0.2) + _onda("fleco_%d", 3, Vector3(a * 1.4, 0, 6), 0.2) + _onda("bruma_%d", 3, Vector3(0, 40, 0), 0.3) + [["bruma_0", "p", Vector3(0.06, 0.05, 0), 0.0, 1], ["bruma_1", "p", Vector3(-0.06, 0.05, 0), 0.4, 1]]
			return {
				"idle": [2.8, trapo.call(9.0) + [["nube", "p", Vector3(0, 0.12, 0), 0.0, 1], ["codo", Vector3(10, 0, 8), 0.0, 1], ["mano", Vector3(0, 16, 12), 0.3, 1], ["hombro", Vector3(4, 8, 0), 0.0, 1]]],
				"walk": [1.4, trapo.call(14.0) + [["nube", "p", Vector3(0.05, 0.14, 0), 0.0, 1], ["hombro", Vector3(10, 0, 0), 0.0, 1], ["codo", Vector3(14, 0, 0), 0.4, 1]]],
				"run": [0.8, trapo.call(20.0) + [["nube", "p", Vector3(0, 0.1, 0), 0.0, 2], ["nube", Vector3(-8, 0, 6), 0.0, 1], ["hombro", Vector3(-12, 0, 0), 0.0, 1], ["mano", Vector3(0, 0, 16), 0.0, 1]]],
			}
		&"yelmo_lambrequin": # flota porque los trapos reman
			var rema := func(a: float, veces: int) -> Array:
				var o := _onda("cola_%d", 3, Vector3(a, 0, 5), 0.16)
				for k in 3:
					for c: String in ["i", "d"]:
						var s := -1.0 if c == "i" else 1.0
						o.append(["trapo_%s%d" % [c, k], Vector3(0, a * 0.6 * s, a * s), k * 0.12, veces])
						o.append(["rizo_%s%d" % [c, k], Vector3(0, 0, a * 1.2 * s), k * 0.12 + 0.18, veces])
				return o
			return {
				"idle": [2.8, rema.call(9.0, 1) + [["casco", "p", Vector3(0, 0.14, 0), 0.0, 1], ["casco", Vector3(3, 16, 4), 0.0, 1], ["visera", Vector3(5, 0, 0), 0.0, 2], ["airon_0", Vector3(0, 0, 6), 0.0, 1], ["airon_4", Vector3(0, 0, 6), 0.5, 1]]],
				"walk": [1.5, rema.call(16.0, 1) + [["casco", "p", Vector3(0, 0.18, 0), 0.0, 1], ["casco", Vector3(-5, 0, 6), 0.0, 1]]],
				"run": [0.8, rema.call(24.0, 1) + [["casco", "p", Vector3(0, 0.14, 0), 0.0, 1], ["casco", Vector3(-14, 0, 0), 0.0, 1], ["cimera", Vector3(14, 0, 0), 0.2, 1]]],
			}
		&"cisne_cadena": # en tierra es torpe y lo sabe
			var arrastra := func(a: float) -> Array:
				return _onda("cadena_%d", 9, Vector3(a * 0.5, 0, a), 0.09)
			return {
				"idle": [3.2, arrastra.call(3.0) + _onda("cuello_%d", 5, Vector3(3, 3, 0), 0.12) + [["cabeza", Vector3(4, 12, 0), 0.0, 1], ["ala_i", Vector3(4, 0, 3), 0.0, 1], ["ala_d", Vector3(4, 0, -3), 0.0, 1], ["timon_0", Vector3(0, 0, 10), 0.0, 2], ["timon_2", Vector3(0, 0, 10), 0.5, 2]]],
				"walk": [1.0, arrastra.call(6.0) + _bipedo(24, 18) + [["cuerpo", Vector3(0, 6, 9), 0.0, 1], ["cuello_0", Vector3(6, 0, 0), 0.0, 2], ["cuello_3", Vector3(8, 0, 0), 0.2, 2]]],
				"run": [0.54, arrastra.call(10.0) + _bipedo(38, 26) + [["cuerpo", Vector3(5, 0, 10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["ala_i", Vector3(-20, 0, 34), 0.0, 2], ["ala_d", Vector3(-20, 0, -34), 0.0, 2], ["cuello_0", Vector3(-10, 0, 0), 0.0, 1]]],
			}
		&"sol_figurado": # los rayos derechos giran para un lado; los torcidos laten
			var arde := func(a: float) -> Array:
				var o := []
				for k in 8:
					o.append(["rayo_%d" % k, "p", Vector3(sin(TAU * k / 8.0) * a, cos(TAU * k / 8.0) * a, 0), 0.0, 2])
					o.append(["lengua_%d" % k, Vector3(0, 0, 24), k * 0.125, 2])
				return o
			return {
				"idle": [3.0, arde.call(0.03) + [["disco", "p", Vector3(0, 0.12, 0), 0.0, 1], ["disco", Vector3(0, 8, 6), 0.0, 1], ["parpado_i", Vector3(8, 0, 0), 0.0, 1], ["parpado_d", Vector3(8, 0, 0), 0.0, 1], ["mandibula", "p", Vector3(0, -0.03, 0), 0.0, 1]]],
				"walk": [1.6, arde.call(0.05) + [["disco", "p", Vector3(0, 0.16, 0), 0.0, 1], ["disco", Vector3(0, 0, 22), 0.0, 1], ["cara", Vector3(0, 0, -20), 0.0, 1]]],
				"run": [0.9, arde.call(0.08) + [["disco", "p", Vector3(0, 0.12, 0), 0.0, 1], ["disco", Vector3(-10, 0, 40), 0.0, 1], ["cara", Vector3(0, 0, -36), 0.0, 1]]],
			}
		&"creciente_volteado": # se hamaca y avanza lo que se hamaca
			var mece := func(a: float) -> Array:
				return [["luna", Vector3(0, 0, a), 0.0, 1], ["cara", Vector3(0, 0, a * -0.8), 0.0, 1], ["estrella", Vector3(0, 0, a * -2.0), 0.1, 1], ["estrella", "p", Vector3(0, 0.1, 0), 0.2, 1]]
			return {
				"idle": [3.0, mece.call(7.0) + [["parpado_i", Vector3(10, 0, 0), 0.0, 1], ["parpado_d", Vector3(10, 0, 0), 0.0, 1], ["nariz", Vector3(4, 0, 0), 0.0, 2]]],
				"walk": [1.4, mece.call(18.0) + [["luna", Vector3(0, 12, 0), 0.25, 1], ["luna", "p", Vector3(0, 0.05, 0), 0.0, 1]]],
				"run": [0.75, mece.call(28.0) + [["luna", Vector3(0, 16, 0), 0.25, 1], ["luna", "p", Vector3(0, 0.12, 0), 0.0, 1], ["mandibula", "p", Vector3(0, -0.03, 0), 0.0, 1]]],
			}
		&"avestruz_herradura": # la cabeza queda quieta en el aire y el resto corre abajo
			var cabecea := func(a: float) -> Array:
				return [["cuello_0", Vector3(a, 0, 0), 0.0, 2], ["cuello_2", Vector3(-a, 0, 0), 0.0, 2], ["cabeza", Vector3(a * 0.4, 0, 0), 0.5, 2], ["herradura", Vector3(0, 0, a), 0.1, 2]] + _onda("penacho_%d", 5, Vector3(a * 0.6, 0, 4), 0.1)
			return {
				"idle": [3.0, cabecea.call(4.0) + [["cuello_1", Vector3(0, 22, 0), 0.0, 1], ["cabeza", Vector3(0, 24, 8), 0.2, 1], ["pierna_i", Vector3(-10, 0, 0), 0.0, 1]]],
				"walk": [1.0, cabecea.call(9.0) + _bipedo(26, 28) + [["cadera", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cadera", Vector3(0, 5, 3), 0.0, 1]]],
				"run": [0.44, cabecea.call(12.0) + _bipedo(46, 40) + [["cadera", "p", Vector3(0, 0.12, 0), 0.0, 2], ["ala_i", Vector3(-26, 0, 24), 0.0, 1], ["ala_d", Vector3(-26, 0, -24), 0.0, 1]]],
			}
		&"mirleta_sembrada": # aleteo de vencejo: tres golpes y planea
			return {
				"idle": [0.9, _aleteo(Vector3(0, 0, 36), 3, 0.6) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cabeza", Vector3(0, 14, 10), 0.0, 1], ["horquilla_i", Vector3(0, 0, 8), 0.0, 1], ["horquilla_d", Vector3(0, 0, -8), 0.0, 1]]],
				"walk": [0.8, _aleteo(Vector3(8, 0, 42), 2, 0.7) + [["cuerpo", Vector3(6, 0, 14), 0.0, 1], ["cuerpo", "p", Vector3(0.1, 0.16, 0), 0.0, 1]]],
				"run": [0.6, _aleteo(Vector3(14, 10, 30), 2, 0.9) + [["cuerpo", Vector3(8, 0, 34), 0.0, 1], ["cuerpo", "p", Vector3(0.18, 0.1, 0), 0.0, 1], ["horquilla_i", Vector3(0, 0, 14), 0.0, 1], ["horquilla_d", Vector3(0, 0, -14), 0.0, 1]]],
			}
		&"lis_errante": # gira sobre la punta del medio y apoya las otras de a una
			var florece := func(a: float) -> Array:
				return [["brazo_i", Vector3(0, 0, a), 0.0, 1], ["brazo_d", Vector3(0, 0, -a), 0.0, 1], ["rulo_i", Vector3(0, 0, a * 1.4), 0.2, 1], ["rulo_d", Vector3(0, 0, a * -1.4), 0.2, 1], ["petalo", Vector3(a * 0.4, 0, a * 0.4), 0.1, 1],
					["estambre_i1", Vector3(a, 0, 0), 0.0, 1], ["estambre_d1", Vector3(a, 0, 0), 0.5, 1]]
			return {
				"idle": [3.2, florece.call(5.0) + [["torso", Vector3(3, 0, 3), 0.0, 1], ["nudo", Vector3(0, 9, 0), 0.0, 1]]],
				"walk": [1.2, florece.call(9.0) + [["nudo", Vector3(4, 24, 5), 0.0, 1], ["nudo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["pie_i", Vector3(20, 0, 0), 0.0, 1], ["pie_d", Vector3(20, 0, 0), 0.5, 1], ["pie_m", Vector3(10, 0, 0), 0.25, 2]]],
				"run": [0.7, florece.call(15.0) + [["nudo", Vector3(-7, 40, 7), 0.0, 1], ["nudo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["pie_i", Vector3(34, 0, 0), 0.0, 1], ["pie_d", Vector3(34, 0, 0), 0.5, 1], ["pie_m", Vector3(20, 0, 0), 0.25, 2]]],
			}
		&"pantera_jironada": # agazapada: el lomo va parejo y todo lo demás se mueve
			var quema := func(a: float) -> Array:
				return _onda("cola_%d", 4, Vector3(6, 0, a), 0.14) + [["fuego_i", Vector3(14, 0, 10), 0.0, 3], ["fuego_d", Vector3(14, 0, 10), 0.4, 3], ["fuego_i", "e", 0.3, 0.0, 3], ["fuego_d", "e", 0.3, 0.5, 3], ["aliento", "e", 0.5, 0.0, 2]]
			return {
				"idle": [2.6, quema.call(14.0) + [["cabeza", Vector3(3, 20, 0), 0.0, 1], ["cuello", Vector3(4, 0, 0), 0.0, 1], ["mandibula", Vector3(7, 0, 0), 0.0, 1]]],
				"walk": [1.1, quema.call(18.0) + _pasos(2, Vector3(24, 0, 0)) + _canas(20.0) + [["cuello", Vector3(5, 0, 0), 0.0, 2], ["cuerpo", Vector3(0, 5, 0), 0.0, 1]]],
				"run": [0.46, quema.call(10.0) + _pasos(2, Vector3(46, 0, 0)) + _canas(32.0) + [["cuerpo", Vector3(10, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuello", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"guiverno_anudado": # paso de gallo viejo; el nudo de la cola llega siempre después que él
			var nudo := func(a: float) -> Array:
				return [["cola_0", Vector3(5, 0, a), 0.0, 1], ["cola_1", Vector3(5, 0, a), 0.15, 1], ["cola_2", Vector3(6, 0, a * 1.5), 0.3, 1], ["cola_3", Vector3(6, 0, a * 1.8), 0.4, 1], ["lazo_0", Vector3(0, a, 0), 0.2, 1], ["lengua", Vector3(16, 0, 0), 0.0, 3]]
			return {
				"idle": [3.4, nudo.call(8.0) + _aleteo(Vector3(3, 0, 7), 1, 0.7) + _onda("cuello_%d", 3, Vector3(4, 8, 0), 0.15) + [["cabeza", Vector3(4, 12, 0), 0.3, 1], ["mandibula", Vector3(8, 0, 0), 0.0, 1]]],
				"walk": [1.3, nudo.call(12.0) + _bipedo(24, 22) + _aleteo(Vector3(5, 0, 10), 1, 0.7) + [["cuerpo", Vector3(3, 4, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cuello_0", Vector3(9, 0, 0), 0.0, 2]]],
				"run": [0.72, nudo.call(16.0) + _bipedo(38, 32) + _aleteo(Vector3(8, 0, 30), 1, 0.8) + [["cuerpo", Vector3(-6, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["cuello_0", Vector3(-10, 0, 0), 0.0, 1]]],
			}
	return {}


# --- Ataques ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"leon_rampante": # izquierda, derecha y las dos juntas / parte el campo con los brazos abiertos
			o["attack_a"] = [1.7, [[0.0, {}], [0.5, {"torso": Vector3(8, 24, 0), "brazo_i": Vector3(60, 0, -20)}], [0.65, {"torso": Vector3(-14, -20, 0), "brazo_i": Vector3(-30, 0, 20), "brazo_d": Vector3(60, 0, 20)}], [0.9, {"torso": Vector3(-14, 22, 0), "brazo_d": Vector3(-30, 0, -20), "brazo_i": Vector3(50, 0, 0)}], [1.15, {"torso": Vector3(-30, 0, 0), "brazo_d": Vector3(-34, 0, 0), "brazo_i": Vector3(-34, 0, 0), "mandibula": Vector3(-20, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.7, {"torso": Vector3(18, 0, 0), "brazo_i": Vector3(50, 0, 10), "brazo_d": Vector3(50, 0, -10), "cabeza": Vector3(14, 0, 0), "p:cadera": Vector3(0, 0.06, 0)}], [1.0, {"torso": Vector3(-12, 0, 0), "brazo_i": Vector3(10, 0, -70), "brazo_d": Vector3(10, 0, 70), "mandibula": Vector3(-26, 0, 0), "cabeza": Vector3(16, 0, 0)}],
				[1.9, {"torso": Vector3(-6, 30, 0), "brazo_i": Vector3(10, 0, -70), "brazo_d": Vector3(10, 0, 70), "mandibula": Vector3(-20, 0, 0)}], [2.9, {}]]]
		&"grifo_tenante": # picotazo y coz / se alza de manos y planta el cuartel
			hit = "cuerpo"
			o["attack_a"] = [1.6, [[0.0, {}], [0.45, {"cuello": Vector3(34, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [0.6, {"cuello": Vector3(-46, 0, 0), "cabeza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25), "mandibula": Vector3(-20, 0, 0)}], [1.0, {"cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.1), "pata_i1": Vector3(-70, 0, 0), "pata_d1": Vector3(-70, 0, 0), "cana_i1": Vector3(-20, 0, 0), "cana_d1": Vector3(-20, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"cuerpo": Vector3(36, 0, 0), "p:cuerpo": Vector3(0, 0.34, 0.1), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(70, 0, 0), "pata_i1": Vector3(-30, 0, 0), "pata_d1": Vector3(-30, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30)}], [1.0, {"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.1), "ala_i": Vector3(0, 0, 40), "ala_d": Vector3(0, 0, -40), "cuello": Vector3(-10, 0, 0)}],
				[2.0, {"ala_i": Vector3(0, 0, 30), "ala_d": Vector3(0, 0, -30), "cuello": Vector3(10, 30, 0)}], [3.0, {}]]]
		&"unicornio_barda": # una estocada para arriba y el barrido / apunta el cuerno y abre la calle
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.45, {"cuello": Vector3(-46, 0, 0), "cabeza": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0.2)}], [0.6, {"cuello": Vector3(-20, 0, 0), "cabeza": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.5)}], [0.95, {"cuello": Vector3(-20, 44, 0), "cabeza": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [1.5, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.65, {"cuerpo": Vector3(28, 0, 0), "p:cuerpo": Vector3(0, 0.36, 0.1), "pata_i0": Vector3(60, 0, 0), "pata_d0": Vector3(44, 0, 0), "cana_i0": Vector3(-60, 0, 0), "cana_d0": Vector3(-60, 0, 0), "pata_i1": Vector3(-26, 0, 0), "pata_d1": Vector3(-26, 0, 0)}], [1.0, {"cuello": Vector3(-44, 0, 0), "cabeza": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, -0.02, -0.4)}],
				[1.9, {"cuello": Vector3(-40, 0, 0), "cabeza": Vector3(-30, 0, 0), "pata_i0": Vector3(24, 0, 0)}], [2.7, {}]]]
		&"aguila_bicefala": # picotean las dos a la vez, una a cada lado / cruza las alas
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.4, {"cuerpo": Vector3(24, 0, 0), "cuello_i": Vector3(30, 0, 0), "cuello_d": Vector3(30, 0, 0)}], [0.55, {"cuerpo": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, -0.5, -0.5), "cuello_i": Vector3(-40, 0, -16), "cuello_d": Vector3(-40, 0, 16), "ala_i": Vector3(0, 40, 0), "ala_d": Vector3(0, -40, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"p:cuerpo": Vector3(0, 0.6, 0.2), "cuerpo": Vector3(20, 0, 0), "ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40)}], [1.0, {"p:cuerpo": Vector3(0, -0.2, 0), "cuerpo": Vector3(-10, 0, 0), "ala_i": Vector3(0, 80, 30), "ala_d": Vector3(0, -80, -30), "cuello_i": Vector3(-20, 0, 0), "cuello_d": Vector3(-20, 0, 0)}],
				[1.7, {"ala_i": Vector3(0, 60, 20), "ala_d": Vector3(0, -60, -20), "cuello_i": Vector3(0, 40, 0), "cuello_d": Vector3(0, 40, 0)}], [2.8, {}]]]
		&"jabali_defensa": # un navajazo para cada lado / hociquea el piso y salen los cheurones
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.35, {"cabeza": Vector3(-20, -34, 0), "cuerpo": Vector3(0, 0, 8)}], [0.5, {"cabeza": Vector3(26, 34, 0), "cuerpo": Vector3(0, 14, -8), "p:cuerpo": Vector3(0, 0, -0.35)}], [0.8, {"cabeza": Vector3(26, -40, 0), "cuerpo": Vector3(0, -14, 8), "p:cuerpo": Vector3(0, 0, -0.35)}], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.3, {"pata_d0": Vector3(-40, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [0.55, {"pata_d0": Vector3(30, 0, 0), "cabeza": Vector3(-24, 0, 0)}], [0.7, {"pata_d0": Vector3(-40, 0, 0), "cabeza": Vector3(-30, 0, 0)}], [0.9, {"cabeza": Vector3(44, 0, 0), "cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.3)}],
				[1.5, {"cabeza": Vector3(30, 0, 0), "mandibula": Vector3(-14, 0, 0)}], [2.4, {}]]]
		&"oso_collarin": # abraza / arrastra la cadena en redondo y deja el cuadro
			o["attack_a"] = [1.7, [[0.0, {}], [0.55, {"torso": Vector3(12, 0, 0), "brazo_i": Vector3(40, 0, -64), "brazo_d": Vector3(40, 0, 64)}], [0.75, {"torso": Vector3(-20, 0, 0), "brazo_i": Vector3(50, 0, 30), "brazo_d": Vector3(50, 0, -30), "p:cadera": Vector3(0, 0, -0.2)}], [1.1, {"torso": Vector3(-26, 0, 0), "brazo_i": Vector3(40, 0, 44), "brazo_d": Vector3(40, 0, -44), "cabeza": Vector3(16, 0, 0), "mandibula": Vector3(-16, 0, 0), "p:cadera": Vector3(0, 0, -0.2)}], [1.7, {}]]]
			o["attack_b"] = [3.1, [[0.0, {}], [0.7, {"torso": Vector3(6, -56, 0), "cadena_0": Vector3(40, 0, -30), "brazo_d": Vector3(60, 0, 40)}], [1.05, {"torso": Vector3(-20, 50, 0), "cadena_0": Vector3(60, 0, 50), "cadena_1": Vector3(20, 0, 10), "brazo_d": Vector3(40, 0, -30), "brazo_i": Vector3(30, 0, -40)}],
				[1.9, {"torso": Vector3(-34, 0, 0), "brazo_d": Vector3(20, 0, 0), "brazo_i": Vector3(20, 0, 0), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(-20, 0, 0)}], [3.1, {}]]]
		&"delfin_ondeado": # vuelta entera con la cola por delante / canta la ola
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.45, {"cuerpo": Vector3(0, -60, 0), "cola_0": Vector3(0, 0, 40), "cola_1": Vector3(0, 0, 30)}], [0.6, {"cuerpo": Vector3(0, 70, 0), "p:cuerpo": Vector3(0, -0.3, -0.2), "cola_0": Vector3(0, 0, -44), "cola_1": Vector3(0, 0, -34), "cola_2": Vector3(0, 0, -30)}], [0.85, {"cuerpo": Vector3(0, 180, 0), "p:cuerpo": Vector3(0, -0.2, 0)}], [1.1, {"cuerpo": Vector3(0, 290, 0)}], [1.4, {"cuerpo": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.4, 0.2), "cola_1": Vector3(-20, 0, 0)}], [1.0, {"cuerpo": Vector3(-36, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.3), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(-30, 0, 0), "p:ola_1": Vector3(0, 0.4, 0)}],
				[1.7, {"cuerpo": Vector3(30, 0, 0), "mandibula": Vector3(-20, 0, 0), "p:ola_0": Vector3(0, 0.4, 0)}], [2.3, {"cuerpo": Vector3(-24, 0, 0), "mandibula": Vector3(-30, 0, 0), "p:ola_2": Vector3(0, 0.4, 0)}], [3.0, {}]]]
		&"arbol_arrancado": # clava los brazos y salen raíces / levanta la copa y la deja caer entera
			hit = "tronco"
			o["attack_a"] = [1.8, [[0.0, {}], [0.5, {"tronco": Vector3(10, 0, 0), "brazo_i": Vector3(90, 0, -20), "brazo_d": Vector3(90, 0, 20)}], [0.7, {"tronco": Vector3(-18, 0, 0), "brazo_i": Vector3(20, 0, 40), "brazo_d": Vector3(20, 0, -40), "antebrazo_i": Vector3(-20, 0, 20), "antebrazo_d": Vector3(-20, 0, -20)}], [1.2, {"tronco": Vector3(-16, 0, 0), "brazo_i": Vector3(26, 0, 40), "brazo_d": Vector3(26, 0, -40), "mandibula": Vector3(-16, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.75, {"tronco": Vector3(14, 0, 0), "brazo_i": Vector3(0, 0, -80), "brazo_d": Vector3(0, 0, 80), "p:copa": Vector3(0, 0.12, 0), "p:tronco": Vector3(0, 0.05, 0)}], [1.1, {"tronco": Vector3(-22, 0, 0), "brazo_i": Vector3(40, 0, -20), "brazo_d": Vector3(40, 0, 20), "p:copa": Vector3(0, -0.08, 0), "e:copa": Vector3(1.12, 0.9, 1.12)}],
				[1.7, {"tronco": Vector3(-10, 16, 0), "brazo_i": Vector3(60, 0, -50), "brazo_d": Vector3(20, 0, 20)}], [2.3, {"tronco": Vector3(-10, -16, 0), "brazo_d": Vector3(60, 0, 50), "brazo_i": Vector3(20, 0, -20)}], [3.4, {}]]]
		&"bicha_coronada": # un latigazo en redondo / se yergue, abre la capucha y raya el campo
			hit = "cuello_1"
			o["attack_a"] = [1.5, [[0.0, {}], [0.5, {"cuerpo": Vector3(0, -70, 0), "cola_0": Vector3(-20, 0, -30), "cuello_0": Vector3(14, 0, 0)}], [0.65, {"cuerpo": Vector3(0, 60, 0), "cola_0": Vector3(-20, 0, 30), "cola_1": Vector3(0, 0, -40)}], [0.9, {"cuerpo": Vector3(0, 180, 0), "cola_1": Vector3(0, 0, -40)}], [1.15, {"cuerpo": Vector3(0, 290, 0)}], [1.5, {"cuerpo": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.7, {"cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(20, 0, 0), "membrana_i": Vector3(0, 0, -30), "membrana_d": Vector3(0, 0, 30), "e:membrana_i": Vector3(1.4, 1.4, 1.0), "e:membrana_d": Vector3(1.4, 1.4, 1.0)}], [1.0, {"cuello_0": Vector3(-24, 0, 0), "cuello_1": Vector3(-24, 0, 0), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(-30, 0, 0), "e:membrana_i": Vector3(1.4, 1.4, 1.0), "e:membrana_d": Vector3(1.4, 1.4, 1.0)}],
				[1.9, {"cuello_0": Vector3(-10, 0, 14), "cuello_2": Vector3(0, 0, -20), "mandibula": Vector3(-20, 0, 0), "cabeza": Vector3(0, 30, 0)}], [2.9, {}]]]
		&"torre_donjonada": # baja la reja de golpe / salta en el lugar y llueven ladrillos
			hit = "cuerpo"
			o["attack_a"] = [1.7, [[0.0, {}], [0.55, {"cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.1), "p:reja": Vector3(0, 0.14, 0)}], [0.75, {"cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.35), "p:reja": Vector3(0, -0.12, 0), "ceja_i": Vector3(0, 0, -14), "ceja_d": Vector3(0, 0, 14)}], [1.7, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"e:cuerpo": Vector3(1.06, 0.88, 1.06), "p:cuerpo": Vector3(0, -0.06, 0)}], [0.9, {"p:cuerpo": Vector3(0, 0.4, 0), "p:torrecilla_1": Vector3(0, 0.25, 0), "p:torrecilla_0": Vector3(0, 0.15, 0), "p:torrecilla_2": Vector3(0, 0.15, 0)}], [1.1, {"p:cuerpo": Vector3(0, -0.04, 0), "e:cuerpo": Vector3(1.05, 0.92, 1.05)}],
				[1.7, {"torrecilla_0": Vector3(0, 0, 10), "torrecilla_2": Vector3(0, 0, -10), "p:torrecilla_1": Vector3(0, 0.2, 0)}], [3.2, {}]]]
		&"brazo_armado": # tajo y revés / tres golpes de escuela: banda, barra y palo
			hit = "hombro"
			o["attack_a"] = [1.4, [[0.0, {}], [0.4, {"hombro": Vector3(20, 60, 0), "codo": Vector3(-20, 0, 0)}], [0.55, {"hombro": Vector3(-6, -50, 0), "codo": Vector3(-40, 0, 0), "p:nube": Vector3(0, -0.2, -0.4)}], [0.9, {"hombro": Vector3(-6, 70, 0), "codo": Vector3(-44, 0, 0), "mano": Vector3(0, 0, 40), "p:nube": Vector3(0, -0.2, -0.5)}], [1.4, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.6, {"hombro": Vector3(90, 0, -30), "codo": Vector3(20, 0, 0), "p:nube": Vector3(0, 0.2, 0.1)}], [0.9, {"hombro": Vector3(-10, 0, 30), "codo": Vector3(-40, 0, 0), "p:nube": Vector3(0, -0.2, -0.3)}], [1.3, {"hombro": Vector3(90, 0, 30), "codo": Vector3(20, 0, 0)}], [1.6, {"hombro": Vector3(-10, 0, -30), "codo": Vector3(-40, 0, 0), "p:nube": Vector3(0, -0.2, -0.3)}],
				[2.1, {"hombro": Vector3(100, 0, 0), "codo": Vector3(20, 0, 0), "p:nube": Vector3(0, 0.3, 0.1)}], [2.4, {"hombro": Vector3(-20, 0, 0), "codo": Vector3(-44, 0, 0), "p:nube": Vector3(0, -0.4, -0.4)}], [3.4, {}]]]
		&"yelmo_lambrequin": # topetazo de cimera / gira y suelta los trapos
			hit = "casco"
			o["attack_a"] = [1.5, [[0.0, {}], [0.5, {"casco": Vector3(34, 0, 0), "p:casco": Vector3(0, 0.3, 0.3)}], [0.65, {"casco": Vector3(-76, 0, 0), "p:casco": Vector3(0, -0.5, -0.7), "cimera": Vector3(-20, 0, 0)}], [1.0, {"casco": Vector3(-60, 0, 0), "p:casco": Vector3(0, -0.4, -0.6)}], [1.5, {}]]]
			var abre := {"trapo_i0": Vector3(0, 0, -20), "trapo_d0": Vector3(0, 0, 20), "trapo_i1": Vector3(0, 0, -26), "trapo_d1": Vector3(0, 0, 26), "trapo_i2": Vector3(0, 0, -34), "trapo_d2": Vector3(0, 0, 34), "rizo_i0": Vector3(0, 0, 50), "rizo_d0": Vector3(0, 0, -50)}
			o["attack_b"] = [3.3, [[0.0, {}], [0.6, {"casco": Vector3(10, -80, 0), "p:casco": Vector3(0, 0.2, 0)}], [1.0, abre.merged({"casco": Vector3(0, 50, 0)})], [1.5, abre.merged({"casco": Vector3(0, 180, 0)})], [2.0, abre.merged({"casco": Vector3(0, 310, 0)})], [2.6, {"casco": Vector3(8, 360, 0)}], [3.3, {"casco": Vector3(0, 360, 0)}]]]
		&"cisne_cadena": # abre las alas de un golpe / tira la cadena con el cuello
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.4, {"cuerpo": Vector3(14, 0, 0), "ala_i": Vector3(20, 0, 10), "ala_d": Vector3(20, 0, -10), "cuello_0": Vector3(20, 0, 0)}], [0.55, {"cuerpo": Vector3(-6, 0, 0), "ala_i": Vector3(-40, 0, 80), "ala_d": Vector3(-40, 0, -80), "cuello_0": Vector3(-20, 0, 0), "mandibula": Vector3(-30, 0, 0)}], [0.9, {"ala_i": Vector3(-40, 0, 60), "ala_d": Vector3(-40, 0, -60), "mandibula": Vector3(-20, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.7, {"cuello_0": Vector3(40, 0, 0), "cuello_1": Vector3(10, 0, 0), "cadena_0": Vector3(-30, 0, 40), "cadena_3": Vector3(0, 0, 30)}], [1.0, {"cuello_0": Vector3(-34, 0, 0), "cuello_1": Vector3(-20, 0, 0), "cadena_0": Vector3(60, 0, 0), "cadena_3": Vector3(30, 0, 0), "cuerpo": Vector3(-8, 0, 0)}],
				[1.8, {"cuello_0": Vector3(-20, 34, 0), "cadena_0": Vector3(30, 0, 40)}], [2.5, {"cuello_0": Vector3(26, 0, 0), "cuerpo": Vector3(10, 0, 0), "ala_i": Vector3(-20, 0, 40), "ala_d": Vector3(-20, 0, -40)}], [3.4, {}]]]
		&"sol_figurado": # baja y se hincha / gira como rueda y señala con los rayos
			hit = "disco"
			o["attack_a"] = [1.7, [[0.0, {}], [0.5, {"p:disco": Vector3(0, 0.4, 0.1), "e:disco": Vector3(0.84, 0.84, 0.84)}], [0.7, {"p:disco": Vector3(0, -0.4, -0.1), "e:disco": Vector3(1.24, 1.24, 1.24), "p:mandibula": Vector3(0, -0.05, 0)}], [1.0, {"p:disco": Vector3(0, -0.4, 0), "e:disco": Vector3(1.32, 1.32, 1.32), "p:mandibula": Vector3(0, -0.05, 0)}], [1.7, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.35, {"disco": Vector3(0, 0, 120)}], [0.7, {"disco": Vector3(0, 0, 240)}], [1.0, {"disco": Vector3(0, 0, 360), "e:disco": Vector3(1.2, 1.2, 1.2), "parpado_i": Vector3(-20, 0, 0), "parpado_d": Vector3(-20, 0, 0)}], [1.9, {"disco": Vector3(0, 0, 382.5), "e:disco": Vector3(1.14, 1.14, 1.14)}], [3.0, {"disco": Vector3(0, 0, 360)}]]]
		&"creciente_volteado": # cae con una punta y después con la otra / da la vuelta entera y rueda por la orla
			hit = "luna"
			o["attack_a"] = [1.7, [[0.0, {}], [0.45, {"luna": Vector3(0, 0, -34), "p:luna": Vector3(0, 0.16, 0.1)}], [0.65, {"luna": Vector3(-14, 0, 50), "p:luna": Vector3(0, 0.05, -0.3)}], [1.0, {"luna": Vector3(-14, 0, -50), "p:luna": Vector3(0, 0.05, -0.3)}], [1.7, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.6, {"luna": Vector3(0, 0, -40), "p:luna": Vector3(0, 0.05, 0)}], [1.0, {"luna": Vector3(0, 0, 90), "p:luna": Vector3(0, 0.3, 0)}], [1.5, {"luna": Vector3(0, 0, 180), "p:luna": Vector3(0, 0.3, 0)}], [2.0, {"luna": Vector3(0, 0, 270), "p:luna": Vector3(0, 0.3, 0)}], [2.5, {"luna": Vector3(0, 0, 360)}], [3.0, {"luna": Vector3(0, 0, 384)}], [3.6, {"luna": Vector3(0, 0, 360)}]]]
		&"avestruz_herradura": # dos patadas bajas / revolea la herradura y la suelta
			hit = "cadera"
			o["attack_a"] = [1.4, [[0.0, {}], [0.4, {"cadera": Vector3(16, 0, 0), "muslo_d": Vector3(50, 0, 0), "pierna_d": Vector3(-50, 0, 0)}], [0.55, {"cadera": Vector3(20, 0, 0), "muslo_d": Vector3(50, 0, 0), "pierna_d": Vector3(40, 0, 0), "p:cadera": Vector3(0, 0, -0.2)}], [0.75, {"cadera": Vector3(16, 0, 0), "muslo_i": Vector3(50, 0, 0), "pierna_i": Vector3(-50, 0, 0), "p:cadera": Vector3(0, 0.05, -0.2)}], [0.9, {"cadera": Vector3(20, 0, 0), "muslo_i": Vector3(50, 0, 0), "pierna_i": Vector3(40, 0, 0), "p:cadera": Vector3(0, 0, -0.3)}], [1.4, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.35, {"cuello_1": Vector3(20, 60, 0), "herradura": Vector3(0, 0, 90)}], [0.7, {"cuello_1": Vector3(26, -60, 0), "herradura": Vector3(0, 0, 210)}], [1.0, {"cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-10, 0, 0), "cabeza": Vector3(16, 0, 0), "mandibula": Vector3(-30, 0, 0), "e:herradura": Vector3(0.05, 0.05, 0.05), "herradura": Vector3(0, 0, 330)}],
				[1.8, {"cuello_0": Vector3(10, 0, 0), "mandibula": Vector3(-20, 0, 0), "e:herradura": Vector3(0.05, 0.05, 0.05), "herradura": Vector3(0, 0, 360)}], [2.9, {"herradura": Vector3(0, 0, 360)}]]]
		&"mirleta_sembrada": # pasa rasante y vuelve / sube, cierra las alas y siembra
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.35, {"p:cuerpo": Vector3(0, 0.4, 0.4), "cuerpo": Vector3(24, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30)}], [0.5, {"p:cuerpo": Vector3(0, -0.5, -0.9), "cuerpo": Vector3(-20, 0, 0), "ala_i": Vector3(60, 0, 20), "ala_d": Vector3(60, 0, -20)}], [0.8, {"p:cuerpo": Vector3(0, -0.4, 0.5), "cuerpo": Vector3(0, 0, 60)}], [1.2, {}]]]
			o["attack_b"] = [2.5, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, 1.0, 0), "cuerpo": Vector3(40, 0, 0), "ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40)}], [0.85, {"p:cuerpo": Vector3(0, 0.5, 0), "cuerpo": Vector3(-40, 0, 0), "ala_i": Vector3(70, 0, 30), "ala_d": Vector3(70, 0, -30), "mandibula": Vector3(-20, 0, 0)}], [1.5, {"p:cuerpo": Vector3(0, 0.6, 0), "cuerpo": Vector3(0, 40, 0)}], [2.5, {}]]]
		&"lis_errante": # abre los tres pétalos de un tirón / se dibuja a sí misma en el suelo
			hit = "nudo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.45, {"nudo": Vector3(10, 0, 0), "brazo_i": Vector3(0, 0, 34), "brazo_d": Vector3(0, 0, -34), "e:petalo": Vector3(0.8, 0.8, 0.8)}], [0.6, {"nudo": Vector3(-24, 0, 0), "brazo_i": Vector3(0, 0, -44), "brazo_d": Vector3(0, 0, 44), "e:petalo": Vector3(1.15, 1.3, 1.15), "p:nudo": Vector3(0, 0, -0.2)}], [1.4, {}]]]
			o["attack_b"] = [3.1, [[0.0, {}], [0.65, {"nudo": Vector3(0, -80, 0), "p:nudo": Vector3(0, 0.1, 0), "brazo_i": Vector3(0, 0, 30), "brazo_d": Vector3(0, 0, -30)}], [1.0, {"nudo": Vector3(-12, 0, 0), "e:petalo": Vector3(1.1, 1.4, 1.1)}], [1.6, {"nudo": Vector3(0, 0, 0), "brazo_i": Vector3(0, 0, -50), "brazo_d": Vector3(0, 0, 50), "rulo_i": Vector3(0, 0, -50), "rulo_d": Vector3(0, 0, 50)}],
				[2.2, {"nudo": Vector3(0, 90, 0), "e:gema": Vector3(1.8, 1.8, 1.8)}], [3.1, {}]]]
		&"pantera_jironada": # zarpazo y dos chorros de las orejas / gira escupiendo fuego en gajos
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.4, {"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.15), "pata_d0": Vector3(60, 0, 20), "oreja_i": Vector3(0, 0, -20), "oreja_d": Vector3(0, 0, 20)}], [0.55, {"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.4), "pata_d0": Vector3(30, 0, -34), "mandibula": Vector3(-20, 0, 0)}], [0.85, {"p:cuerpo": Vector3(0, 0.02, -0.3), "cabeza": Vector3(-20, 0, 0), "oreja_i": Vector3(0, 0, 50), "oreja_d": Vector3(0, 0, -50), "e:fuego_i": Vector3(2.0, 3.4, 2.0), "e:fuego_d": Vector3(2.0, 3.4, 2.0)}], [1.5, {}]]]
			var llama := {"mandibula": Vector3(-26, 0, 0), "e:aliento": Vector3(2.6, 4.0, 2.6), "e:fuego_i": Vector3(1.8, 2.6, 1.8), "e:fuego_d": Vector3(1.8, 2.6, 1.8)}
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"cuello": Vector3(34, 0, 0), "cuerpo": Vector3(8, 0, 0), "e:pecho": Vector3(1.2, 1.2, 1.2)}], [1.0, llama.merged({"cuello": Vector3(-20, -60, 0)})], [1.5, llama.merged({"cuello": Vector3(-20, 60, 0)})], [2.0, llama.merged({"cuello": Vector3(-20, -40, 0)})], [3.0, {}]]]
		&"guiverno_anudado": # la cola pasa por arriba de la cabeza y clava / abre las alas y el nudo se dibuja
			hit = "cuerpo"
			o["attack_a"] = [1.8, [[0.0, {}], [0.55, {"cuerpo": Vector3(-14, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-40, 0, 0), "cola_2": Vector3(-20, 0, 0)}], [0.75, {"cuerpo": Vector3(-22, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.3), "cola_0": Vector3(-86, 0, 0), "cola_1": Vector3(-54, 0, 0), "cola_2": Vector3(-34, 0, 0), "cola_3": Vector3(-20, 0, 0), "cuello_0": Vector3(-16, 0, 0)}], [1.1, {"cuerpo": Vector3(-20, 0, 0), "cola_0": Vector3(-70, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-20, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.75, {"cuerpo": Vector3(22, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.1), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "punta_i": Vector3(0, 0, -20), "punta_d": Vector3(0, 0, 20), "cola_0": Vector3(20, 0, 0)}], [1.1, {"cuerpo": Vector3(-14, 0, 0), "ala_i": Vector3(0, 40, 30), "ala_d": Vector3(0, -40, -30), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(0, 0, 44)}],
				[1.8, {"cola_0": Vector3(0, 0, -44), "cola_1": Vector3(0, 0, -30), "lazo_0": Vector3(0, 90, 0), "ala_i": Vector3(0, 20, 20), "ala_d": Vector3(0, -20, -20)}], [2.5, {"cola_0": Vector3(0, 0, 44), "cola_1": Vector3(0, 0, 30), "lazo_0": Vector3(0, 180, 0)}], [3.1, {"cuerpo": Vector3(-20, 0, 0), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(-30, 0, 0), "lazo_0": Vector3(0, 90, 0)}], [3.8, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

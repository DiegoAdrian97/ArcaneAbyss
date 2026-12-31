extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Los veinte bienes del Alcázar Repartido (Archipiélago Celestial). El partidor los dejó en mitades justas y cada mitad salió a
## buscar la que le falta. Todo lo cortado muestra la cara del corte. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"tiza": ["nieve", "f4ecc0", 0.95, 2.4, 1.0, 0.0], "corte": ["madera_tabla", "ecd2a0", 0.7, 2.0, 1.0, 0.0],
	"corte_piedra": ["piedra_tallada", "eee4cc", 0.8, 2.2, 1.0, 0.0], "acero": ["hierro", "a9b4bc", 0.28, 2.4, 1.0, 0.9],
	"hierro": ["hierro", "4c5054", 0.5, 2.4, 1.0, 0.85], "herrumbre": ["hierro", "8a4f30", 0.85, 2.6, 1.0, 0.35],
	"laton": ["bronce", "d0a350", 0.3, 2.0, 1.0, 0.9], "roble": ["madera_viga", "7c5534", 0.7, 2.0, 1.0, 0.0],
	"pino": ["madera_tabla", "c2945a", 0.7, 2.0, 1.0, 0.0], "gris": ["madera_viga", "77736a", 0.9, 2.2, 1.0, 0.0],
	"verde": ["madera_tabla", "4c7a62", 0.55, 2.0, 1.0, 0.0], "celeste": ["madera_tabla", "6fa3bd", 0.55, 2.0, 1.0, 0.0],
	"amarillo": ["madera_tabla", "e8bc3c", 0.5, 2.4, 1.0, 0.0], "piedra": ["piedra_sillar", "a49d8c", 0.9, 1.6, 1.0, 0.0],
	"liquen": ["musgo", "88984c", 1.0, 2.0, 1.0, 0.0], "bizcocho": ["barro", "d29a54", 0.95, 2.6, 1.0, 0.0],
	"crema": ["nieve", "fdeade", 0.5, 1.8, 1.0, 0.0], "guinda": ["cristal", "c21a34", 0.08, 1.4, 1.0, 0.0],
	"loza": ["marmol_aguja", "f2efe6", 0.14, 1.2, 1.0, 0.0], "papel": ["tela", "efe4c4", 0.9, 1.6, 1.0, 0.0],
	"tinta": ["tela", "1c2742", 0.8, 2.0, 1.0, 0.0], "lacre": ["cera", "ad2230", 0.35, 2.0, 1.0, 0.0],
	"rojo": ["tela", "a8343c", 0.9, 2.2, 1.0, 0.0], "azul": ["tela", "34598c", 0.9, 2.2, 1.0, 0.0],
	"cutis": ["tela", "e6ddc8", 0.95, 2.4, 1.0, 0.0], "raya": ["tela", "7d8fb0", 0.95, 2.4, 1.0, 0.0],
	"soga": ["paja", "c6a468", 1.0, 3.0, 1.0, 0.0], "cuero": ["cuero", "8c5a34", 0.6, 2.2, 1.0, 0.0],
	"guante": ["cuero", "b8743c", 0.5, 2.0, 1.0, 0.0], "cuerno": ["colmillo", "e9ddbc", 0.35, 2.4, 1.0, 0.0],
	"buey": ["pelaje", "ac683a", 0.9, 2.4, 1.0, 0.0], "perro": ["pelaje", "d9ba7c", 0.9, 2.6, 1.0, 0.0],
	"mancha": ["pelaje", "6b4630", 0.9, 2.6, 1.0, 0.0], "caballo": ["pelaje", "7a808c", 0.8, 2.4, 1.0, 0.0],
	"crin": ["pelaje", "2b2726", 0.9, 3.0, 1.0, 0.0], "hocico": ["cuero", "3a2c2a", 0.45, 2.2, 1.0, 0.0],
	"hormiga": ["piel_bicho", "93351e", 0.22, 2.6, 1.0, 0.0], "hormiga_osc": ["piel_bicho", "431a14", 0.25, 2.6, 1.0, 0.0],
	"pluma": ["plumas", "ecdfc8", 0.85, 2.2, 1.0, 0.0], "pluma_roja": ["plumas", "b8502c", 0.85, 2.2, 1.0, 0.0],
	"cresta": ["piel_bicho", "d6303a", 0.4, 3.0, 1.0, 0.0], "pata": ["cuero", "e2a63a", 0.5, 2.4, 1.0, 0.0],
	"pelusa": ["pelaje", "544662", 0.9, 2.8, 1.0, 0.0], "lona": ["membrana", "3b3350", 0.6, 1.8, 1.0, 0.0],
	"hueco": ["tela", "0c0d11", 1.0, 2.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe27a", 4.0], "ojo_rojo": ["ff5a5a", 3.8], "ojo_azul": ["8ad4ff", 3.8], "raya_viva": ["ffe88a", 1.6], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"grulla_escritura", &"murcielago_paraguas"]
const RASTREROS: Array[StringName] = [&"metro_plegable", &"ciempies_tablones", &"colchon_dividido", &"hormiga_mudanza", &"torta_repartida", &"mojon_caminante"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "reparto_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"media_armadura": _armadura(l)
		&"puerta_sin_llave": _puerta(l)
		&"llave_sin_puerta": _llave(l)
		&"torta_repartida": _torta(l)
		&"metro_plegable": _metro(l)
		&"balanza_zancuda": _balanza(l)
		&"carreta_coja": _carreta(l)
		&"escalera_huerfana": _escalera(l)
		&"ciempies_tablones": _ciempies_puente(l)
		&"mojon_caminante": _mojon(l)
		&"alambrado_errante": _alambrado(l)
		&"grulla_escritura": _grulla(l)
		&"colchon_dividido": _colchon(l)
		&"buey_yugo": _buey(l)
		&"hormiga_mudanza": _hormiga(l)
		&"guante_zurdo": _guante(l)
		&"perro_tironeado": _perro(l)
		&"caballo_carretilla": _caballo(l)
		&"murcielago_paraguas": _murcielago(l)
		&"gallina_inventario": _gallina(l)


## Le tocó la mitad derecha a uno y la izquierda a otra. La derecha aprendió a pelear a la pata coja; de la otra no se sabe nada.
static func _armadura(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0.06, 0.98, 0), NULO, "caja", [0.2, 0.16, 0.26], "hierro", Vector3(0.05, 0, 0))
	_tramo(l, "muslo", "cadera", Vector3(0.1, -0.05, 0), Vector3(6, 0, 4), 0.46, 0.11, 0.08, "acero")
	_q(l, "rodillera", "muslo", Vector3(0, -0.45, -0.05), NULO, "esfera", [0.1, 0.18], "laton")
	_tramo(l, "pierna", "muslo", Vector3(0, -0.45, 0), Vector3(-10, 0, -4), 0.42, 0.095, 0.065, "acero")
	_q(l, "escarpe", "pierna", Vector3(0, -0.42, -0.06), Vector3(4, 0, 0), "caja", [0.15, 0.1, 0.34], "hierro")
	_q(l, "puntera", "escarpe", Vector3(0, 0, -0.2), Vector3(-90, 0, 0), "cono", [0.075, 0.02, 0.14, 6], "hierro")
	_q(l, "torso", "cadera", Vector3(-0.06, 0.08, 0), Vector3(-4, 0, -3), "cono", [0.32, 0.46, 0.6, 14], "acero", Vector3(0.12, 0.3, 0), NULO, Vector3(0.52, 1, 0.62))
	_q(l, "corte_peto", "torso", Vector3(-0.1, 0.3, 0), NULO, "caja", [0.03, 0.62, 0.5], "tiza")
	_q(l, "vacio", "corte_peto", Vector3(-0.012, 0.01, 0), NULO, "caja", [0.03, 0.52, 0.38], "hueco")
	_q(l, "blason", "torso", Vector3(0.13, 0.34, -0.26), Vector3(0, -8, 0), "caja", [0.2, 0.28, 0.04], "rojo")
	for k in 3: # las faldetas de este lado
		_q(l, "faldeta_%d" % k, "cadera", Vector3(0.1, -0.06, -0.13 + 0.13 * k), Vector3(10 - 10 * k, 0, 14), "caja", [0.05, 0.26, 0.13], "acero", Vector3(0.05, -0.12, 0))
	_q(l, "gorjal", "torso", Vector3(0.03, 0.62, 0), NULO, "toro", [0.1, 0.17], "laton", NULO, NULO, Vector3(0.8, 1, 0.9))
	_q(l, "cabeza", "torso", Vector3(0.0, 0.66, 0), NULO, "esfera", [0.2, 0.46], "acero", Vector3(0.06, 0.17, 0), NULO, Vector3(0.62, 1, 1))
	_q(l, "corte_yelmo", "cabeza", Vector3(-0.06, 0.17, 0), NULO, "caja", [0.025, 0.42, 0.34], "tiza")
	_q(l, "sesera", "corte_yelmo", Vector3(-0.01, 0, 0), NULO, "caja", [0.025, 0.32, 0.24], "hueco")
	_q(l, "visera", "cabeza", Vector3(0.05, 0.16, -0.17), Vector3(8, 0, 0), "prisma", [0.2, 0.2, 0.14], "hierro", NULO, Vector3(-90, 0, 0))
	_q(l, "ojo", "cabeza", Vector3(0.08, 0.22, -0.17), NULO, "caja", [0.1, 0.035, 0.06], "ojo")
	for k in 3:
		_q(l, "penacho_%d" % k, "cabeza" if k == 0 else "penacho_%d" % (k - 1), Vector3(0.03, 0.38, 0.02) if k == 0 else Vector3(0, 0.16, 0), Vector3(18 + 14 * k, 0, 0), "cono", [0.06, 0.035 if k < 2 else 0.005, 0.18, 7], "rojo", Vector3(0, 0.08, 0))
	_q(l, "hombrera", "torso", Vector3(0.36, 0.54, 0), Vector3(0, 0, -20), "esfera", [0.18, 0.26], "laton")
	_tramo(l, "brazo", "hombrera", Vector3(0.05, -0.04, 0), Vector3(16, 0, 26), 0.36, 0.09, 0.07, "acero")
	_tramo(l, "antebrazo", "brazo", Vector3(0, -0.35, 0), Vector3(58, 0, -8), 0.32, 0.085, 0.06, "acero")
	_q(l, "manopla", "antebrazo", Vector3(0, -0.36, 0), NULO, "caja", [0.13, 0.14, 0.13], "hierro")
	_q(l, "espada", "manopla", Vector3(0, -0.02, -0.04), Vector3(-66, 0, 0), "caja", [0.08, 0.98, 0.025], "acero", Vector3(0, 0.58, 0))
	_q(l, "gavilan", "espada", Vector3(0.05, 0.1, 0), NULO, "caja", [0.2, 0.05, 0.05], "laton")
	_q(l, "filo_partido", "espada", Vector3(-0.045, 0.58, 0), NULO, "caja", [0.012, 0.96, 0.03], "tiza")
	_q(l, "muleta", "torso", Vector3(-0.14, 0.42, 0), Vector3(4, 0, -9), "cono", [0.035, 0.045, 1.5, 7], "roble", Vector3(0, -0.72, 0))
	_q(l, "apoyo", "muleta", Vector3(0, 0.05, 0), NULO, "caja", [0.09, 0.08, 0.34], "cuero")
	_q(l, "regaton", "muleta", Vector3(0, -1.44, 0), NULO, "cono", [0.05, 0.05, 0.08, 8], "hierro")
	Salon._corona(l, "cabeza", Vector3(0.04, 0.56, 0), 0.16)


## La puerta quedó de un lado de la raya y la llave del otro. Lleva cuarenta años abriéndose sola, para no perder la costumbre.
static func _puerta(l: Array) -> void:
	_q(l, "marco", "raiz", Vector3(0, 2.26, 0), NULO, "caja", [1.34, 0.18, 0.26], "roble")
	_q(l, "dintel", "marco", Vector3(0, 0.16, 0), NULO, "prisma", [1.46, 0.3, 0.24], "piedra", Vector3(0, 0.05, 0))
	_q(l, "clave_arco", "dintel", Vector3(0, 0.05, -0.12), NULO, "caja", [0.18, 0.26, 0.08], "corte_piedra")
	for c: String in ["i", "d"]: # las jambas son las piernas: se doblan por la mitad
		var s := -1.0 if c == "i" else 1.0
		_tramo(l, "pata_%s0" % c, "marco", Vector3(0.58 * s, -0.05, 0), Vector3(0, 0, 0), 1.12, 0.13, 0.12, "roble")
		_q(l, "bisagra_%s" % c, "pata_%s0" % c, Vector3(0, -1.1, 0), NULO, "cono", [0.1, 0.1, 0.16, 8], "laton", NULO, Vector3(0, 0, 90))
		_tramo(l, "cana_%s0" % c, "pata_%s0" % c, Vector3(0, -1.1, 0), NULO, 1.02, 0.12, 0.11, "roble")
		_q(l, "umbral_%s" % c, "cana_%s0" % c, Vector3(0, -1.04, -0.06), NULO, "caja", [0.26, 0.12, 0.4], "piedra")
	_q(l, "hoja", "marco", Vector3(-0.44, -0.12, -0.02), Vector3(0, 24, 0), "caja", [0.9, 1.72, 0.09], "verde", Vector3(0.45, -0.88, 0))
	for k in 2:
		_q(l, "panel_%d" % k, "hoja", Vector3(0.45, -0.44 - 0.86 * k, -0.05), NULO, "caja", [0.6, 0.62, 0.05], "celeste")
		_q(l, "zuncho_%d" % k, "hoja", Vector3(0.24, -0.14 - 1.46 * k, -0.055), NULO, "caja", [0.5, 0.08, 0.03], "hierro")
	_q(l, "chapa", "hoja", Vector3(0.8, -0.92, -0.06), NULO, "caja", [0.13, 0.28, 0.04], "laton")
	_q(l, "ojo_cerradura", "chapa", Vector3(0, 0.03, -0.02), NULO, "esfera", [0.034], "ojo_rojo")
	_q(l, "ojo_bajo", "chapa", Vector3(0, -0.05, -0.02), NULO, "caja", [0.03, 0.1, 0.03], "ojo_rojo")
	_q(l, "picaporte", "hoja", Vector3(0.79, -0.72, -0.08), Vector3(0, 0, -8), "cono", [0.022, 0.03, 0.22, 7], "laton", Vector3(-0.08, 0, -0.03), Vector3(0, 0, 90))
	_q(l, "llamador", "hoja", Vector3(0.45, -0.3, -0.09), Vector3(10, 0, 0), "toro", [0.07, 0.11], "hierro", Vector3(0, -0.09, 0), Vector3(90, 0, 0))
	_q(l, "oscuridad", "marco", Vector3(0, -1.0, 0.09), NULO, "caja", [1.0, 1.84, 0.04], "hueco")
	_q(l, "ojo_*", "oscuridad", Vector3(0.14, 0.5, -0.03), Vector3(0, 0, -14), "caja", [0.13, 0.05, 0.03], "ojo")
	_q(l, "felpudo", "oscuridad", Vector3(0, -0.92, -0.06), Vector3(26, 0, 0), "caja", [0.62, 0.05, 0.4], "soga", Vector3(0, 0, -0.18))
	_q(l, "numero", "marco", Vector3(0, 0, -0.14), NULO, "caja", [0.2, 0.13, 0.03], "loza")
	_q(l, "media_cifra", "numero", Vector3(0.03, 0, -0.012), NULO, "caja", [0.03, 0.09, 0.02], "tinta")
	_q(l, "farolito", "marco", Vector3(0.62, 0.0, -0.2), NULO, "cono", [0.06, 0.09, 0.18, 6], "raya_viva", Vector3(0, -0.12, 0))
	_q(l, "brazo_farol", "marco", Vector3(0.62, 0.02, -0.17), NULO, "caja", [0.03, 0.03, 0.16], "hierro")
	Salon._corona(l, "dintel", Vector3(0, 0.34, 0), 0.24)


## Una llave de portón, de las de antes. Le tocó al heredero que no tenía puerta, y se fue saltando a ver qué abre.
static func _llave(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.05, 0), NULO, "cono", [0.1, 0.12, 0.1, 10], "hierro")
	_q(l, "paleton", "pie", Vector3(0, 0.05, 0), Vector3(2, 0, 0), "cono", [0.07, 0.07, 0.6, 10], "laton", Vector3(0, 0.3, 0))
	_q(l, "guarda", "paleton", Vector3(0.2, 0.3, 0), NULO, "caja", [0.32, 0.5, 0.07], "laton")
	for k in 3: # los dientes, para adelante, que es por donde muerde
		_q(l, "diente_%d" % k, "guarda", Vector3(0.2, 0.18 - 0.18 * k, 0), NULO, "caja", [0.13, 0.09 if k != 1 else 0.13, 0.07], "laton")
	_q(l, "muesca", "guarda", Vector3(0.02, 0, -0.03), NULO, "caja", [0.05, 0.26, 0.05], "hueco")
	_q(l, "cana_baja", "paleton", Vector3(0, 0.6, 0), Vector3(-5, 0, 0), "cono", [0.06, 0.055, 0.5, 10], "laton", Vector3(0, 0.24, 0))
	_q(l, "aro_cana", "cana_baja", Vector3(0, 0.04, 0), NULO, "toro", [0.05, 0.1], "herrumbre")
	_q(l, "cana_alta", "cana_baja", Vector3(0, 0.48, 0), Vector3(8, 0, 0), "cono", [0.06, 0.07, 0.42, 10], "laton", Vector3(0, 0.2, 0))
	_q(l, "aro_cuello", "cana_alta", Vector3(0, 0.38, 0), NULO, "toro", [0.06, 0.12], "herrumbre")
	_q(l, "cabeza", "cana_alta", Vector3(0, 0.4, 0), Vector3(-5, 0, 0), "toro", [0.2, 0.3], "laton", Vector3(0, 0.26, 0), Vector3(90, 0, 0))
	_q(l, "trebol_*", "cabeza", Vector3(0.3, 0.3, 0), NULO, "toro", [0.08, 0.15], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "trebol_alto", "cabeza", Vector3(0, 0.58, 0), NULO, "toro", [0.08, 0.15], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.3, -0.04), NULO, "esfera", [0.055], "ojo")
	_q(l, "puente_ojos", "cabeza", Vector3(0, 0.3, 0), NULO, "caja", [0.44, 0.045, 0.04], "laton")
	_q(l, "ceja_*", "ojo_*", Vector3(0, 0.07, -0.02), Vector3(0, 0, -20), "caja", [0.12, 0.025, 0.04], "herrumbre")
	_q(l, "brazo_*", "cana_alta", Vector3(0.05, 0.3, 0), Vector3(14, 0, 34), "cono", [0.02, 0.028, 0.4, 6], "hierro", Vector3(0, -0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.37, 0), Vector3(48, 0, -20), "cono", [0.018, 0.022, 0.34, 6], "hierro", Vector3(0, -0.15, 0))
	_q(l, "llavin_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "toro", [0.04, 0.07], "acero", Vector3(0, -0.05, 0), Vector3(90, 0, 0))
	_q(l, "cana_llavin_*", "llavin_*", Vector3(0, -0.1, 0), NULO, "caja", [0.03, 0.2, 0.03], "acero", Vector3(0, -0.09, 0))
	_q(l, "paleta_llavin_*", "cana_llavin_*", Vector3(0.04, -0.14, 0), NULO, "caja", [0.07, 0.07, 0.025], "acero")
	_q(l, "etiqueta", "cana_baja", Vector3(0, 0.38, -0.08), Vector3(-10, 0, 6), "caja", [0.2, 0.3, 0.015], "papel", Vector3(0, -0.17, 0))
	_q(l, "letra", "etiqueta", Vector3(0, -0.18, -0.01), NULO, "caja", [0.13, 0.04, 0.01], "tinta")
	_q(l, "pregunta", "etiqueta", Vector3(0, -0.1, -0.01), Vector3(0, 0, 4), "caja", [0.09, 0.03, 0.01], "lacre")
	Salon._corona(l, "cabeza", Vector3(0, 0.84, 0), 0.16)


## La del cumpleaños ochenta. Ocho porciones justas y una discusión: la octava se la comió alguien, y la torta quiere saber quién.
static func _torta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.7, 0.78, 0.06, 20], "loza")
	_q(l, "puntilla", "cuerpo", Vector3(0, -0.01, 0), NULO, "toro", [0.72, 0.8], "loza")
	_q(l, "columna", "cuerpo", Vector3(0, -0.12, 0), NULO, "cono", [0.16, 0.1, 0.24, 10], "loza")
	for k in 3: # tres patitas por lado, de tenedor
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.36, -0.03, -0.34 + 0.34 * k), Vector3(12 - 12 * k, 0, 16), "cono", [0.022, 0.03, 0.4, 6], "acero", Vector3(0, -0.19, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.38, 0), Vector3(-6 + 6 * k, 0, -14), "caja", [0.13, 0.05, 0.03], "acero")
		for j in 3:
			_q(l, "puas_*%d%d" % [k, j], "cana_*%d" % k, Vector3(-0.05 + 0.05 * j, 0, 0), NULO, "cono", [0.004, 0.013, 0.2, 5], "acero", Vector3(0, -0.1, 0))
	for k in 7: # siete porciones; el hueco mira para adelante
		var g := 45.0 * (k + 1)
		_q(l, "porcion_%d" % k, "cuerpo", Vector3(0, 0.03, 0), Vector3(0, g, 0), "prisma", [0.5, 0.62, 0.36], "bizcocho", Vector3(0, 0.18, -0.33), Vector3(90, 0, 0))
		_q(l, "crema_%d" % k, "porcion_%d" % k, Vector3(0, 0.38, -0.33), NULO, "prisma", [0.53, 0.65, 0.05], "crema", NULO, Vector3(90, 0, 0))
		_q(l, "relleno_%d" % k, "porcion_%d" % k, Vector3(0, 0.17, -0.34), NULO, "prisma", [0.53, 0.65, 0.05], "guinda", NULO, Vector3(90, 0, 0))
		_q(l, "guinda_%d" % k, "crema_%d" % k, Vector3(0, 0.07, -0.18), NULO, "esfera", [0.055], "guinda")
	_q(l, "miga", "cuerpo", Vector3(0, 0.2, -0.04), NULO, "cono", [0.18, 0.18, 0.34, 8], "bizcocho")
	_q(l, "ojo_*", "miga", Vector3(0.075, 0.06, -0.16), NULO, "esfera", [0.05], "ojo")
	_q(l, "boca", "miga", Vector3(0, -0.07, -0.17), NULO, "caja", [0.16, 0.05, 0.05], "guinda")
	_q(l, "vela", "cuerpo", Vector3(0, 0.44, 0), Vector3(0, 0, 6), "cono", [0.035, 0.035, 0.3, 8], "rojo", Vector3(0, 0.12, 0))
	_q(l, "llama", "vela", Vector3(0, 0.27, 0), NULO, "cono", [0.03, 0.002, 0.13, 6], "raya_viva", Vector3(0, 0.05, 0))
	_q(l, "pala", "cuerpo", Vector3(0.5, 0.42, 0.24), Vector3(-30, 30, -30), "caja", [0.05, 0.5, 0.03], "roble", Vector3(0, 0.22, 0))
	_q(l, "hoja_pala", "pala", Vector3(0, 0.44, 0), NULO, "prisma", [0.22, 0.36, 0.02], "acero", Vector3(0, 0.16, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.95, 0), 0.22)


## El metro del partidor. Midió todo lo que había y ahora no puede parar: mide el pasto, mide el viento, te mide a vos.
static func _metro(l: Array) -> void:
	_q(l, "tramo_0", "raiz", Vector3(0, 0.12, 0.98), Vector3(0, 24, 0), "caja", [0.05, 0.2, 0.62], "amarillo", Vector3(0, 0, -0.29))
	for k in range(1, 6): # los de atrás se arrastran en zigzag; los de adelante se levantan
		var alza: float = [0, 0, 0, 62, 26, -56][k]
		var giro: float = [0, -48, 48, -24, 0, 0][k]
		_q(l, "tramo_%d" % k, "tramo_%d" % (k - 1), Vector3(0.0, 0, -0.56), Vector3(alza, giro, 0), "caja", [0.05, 0.2, 0.62], "amarillo", Vector3(0.05 if k % 2 == 1 else 0.0, 0, -0.27))
	for k in 6:
		_q(l, "perno_%d" % k, "tramo_%d" % k, Vector3(0.03, 0, 0), NULO, "cono", [0.06, 0.06, 0.14, 10], "laton", NULO, Vector3(0, 0, 90))
		var x := 0.05 if k % 2 == 1 else 0.0
		_q(l, "marca_%d" % k, "tramo_%d" % k, Vector3(x, 0.05, -0.2), NULO, "caja", [0.058, 0.09, 0.014], "tinta")
		_q(l, "marquita_%d" % k, "tramo_%d" % k, Vector3(x, 0.06, -0.38), NULO, "caja", [0.058, 0.06, 0.012], "tinta")
	_q(l, "cabeza", "tramo_5", Vector3(0.03, 0.0, -0.56), Vector3(-4, 0, 0), "caja", [0.2, 0.24, 0.34], "laton", Vector3(0, 0, -0.13))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.13, 0.0), Vector3(-16, 0, 0), "caja", [0.17, 0.05, 0.38], "laton", Vector3(0, 0, -0.18))
	_q(l, "colmillo_*", "cabeza", Vector3(0.07, -0.1, -0.28), NULO, "cono", [0.004, 0.02, 0.13, 5], "acero", Vector3(0, -0.06, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.05, -0.18), NULO, "esfera", [0.045], "ojo")
	_q(l, "lengua", "cabeza", Vector3(0, -0.07, -0.26), Vector3(-8, 0, 0), "caja", [0.045, 0.012, 0.5], "tiza", Vector3(0, 0, -0.22))
	_q(l, "numero_lengua", "lengua", Vector3(0, 0.008, -0.38), NULO, "caja", [0.03, 0.01, 0.05], "lacre")
	_q(l, "cola", "tramo_0", Vector3(0, 0, 0.02), NULO, "cono", [0.09, 0.02, 0.24, 6], "laton", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "lapiz", "cabeza", Vector3(0.12, 0.13, 0.0), Vector3(-80, 8, 0), "cono", [0.02, 0.02, 0.3, 6], "rojo", Vector3(0, 0.05, 0))
	_q(l, "mina", "lapiz", Vector3(0, 0.2, 0), NULO, "cono", [0.02, 0.002, 0.07, 6], "corte", Vector3(0, 0.03, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.28, -0.1), 0.15)


## La balanza del partidor, con patas de garza. Pesa cada cosa dos veces y siempre le da lo mismo, que es lo que la tiene mal.
static func _balanza(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.16, 0.04), Vector3(8, 0, 0), "esfera", [0.24, 0.44], "laton", NULO, Vector3(80, 0, 0), Vector3(1, 1, 1.0))
	_q(l, "faja", "cuerpo", Vector3(0, 0, -0.02), Vector3(80, 0, 0), "toro", [0.21, 0.27], "herrumbre")
	_q(l, "cola", "cuerpo", Vector3(0, 0.04, 0.2), Vector3(64, 0, 0), "caja", [0.2, 0.36, 0.03], "laton", Vector3(0, 0.18, 0))
	_q(l, "pluma_*", "cola", Vector3(0.09, 0.02, 0.01), Vector3(0, 0, -18), "caja", [0.1, 0.34, 0.025], "herrumbre", Vector3(0, 0.17, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.11, -0.14, 0.02), Vector3(-26, 0, 3), 0.52, 0.045, 0.03, "pata")
	_q(l, "corva_*", "pata_*0", Vector3(0, -0.5, 0), NULO, "esfera", [0.05], "pata")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.5, 0), Vector3(36, 0, -3), 0.56, 0.032, 0.024, "pata")
	for j in 3:
		_q(l, "dedo_*%d" % j, "cana_*0", Vector3(0, -0.54, 0), Vector3(-104, -32 + 32 * j, 0), "cono", [0.02, 0.006, 0.24, 6], "pata", Vector3(0, 0.11, 0))
	_q(l, "fiel", "cuerpo", Vector3(0, 0.12, -0.06), Vector3(-8, 0, 0), "cono", [0.06, 0.04, 0.82, 10], "laton", Vector3(0, 0.4, 0))
	_q(l, "esfera_fiel", "fiel", Vector3(0, 0.56, -0.05), NULO, "cono", [0.13, 0.13, 0.04, 16], "loza", NULO, Vector3(90, 0, 0))
	_q(l, "aguja", "esfera_fiel", Vector3(0, -0.02, -0.03), NULO, "caja", [0.018, 0.14, 0.012], "lacre", Vector3(0, 0.05, 0))
	_q(l, "cruz", "fiel", Vector3(0, 0.82, 0), NULO, "caja", [1.36, 0.06, 0.06], "laton")
	_q(l, "voluta_*", "cruz", Vector3(0.66, 0.05, 0), NULO, "toro", [0.04, 0.08], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "tirante_*", "cruz", Vector3(0.66, -0.02, 0), NULO, "cono", [0.012, 0.012, 0.4, 5], "hierro", Vector3(0, -0.2, 0))
	for j in 3:
		_q(l, "hilo_*%d" % j, "tirante_*", Vector3(0, -0.38, 0), Vector3(0, 120 * j, 0), "caja", [0.01, 0.34, 0.01], "hierro", Vector3(0, -0.15, -0.1), Vector3(33, 0, 0))
	_q(l, "platillo_*", "tirante_*", Vector3(0, -0.7, 0), NULO, "cono", [0.12, 0.27, 0.08, 16], "laton")
	_q(l, "pesa_grande", "platillo_d", Vector3(0, 0.12, 0), NULO, "cono", [0.1, 0.08, 0.18, 10], "hierro")
	_q(l, "perilla", "pesa_grande", Vector3(0, 0.12, 0), NULO, "esfera", [0.045], "hierro")
	_q(l, "media_manzana", "platillo_i", Vector3(0, 0.1, 0), NULO, "esfera", [0.11], "guinda", NULO, NULO, Vector3(0.55, 1, 1))
	_q(l, "cara_manzana", "media_manzana", Vector3(0.05, 0, 0), NULO, "cono", [0.09, 0.09, 0.02, 12], "crema", NULO, Vector3(0, 0, 90))
	_q(l, "cabeza", "fiel", Vector3(0, 0.9, 0), NULO, "esfera", [0.12, 0.26], "laton", Vector3(0, 0.06, 0))
	_q(l, "pico", "cabeza", Vector3(0, 0.04, -0.09), Vector3(-98, 0, 0), "cono", [0.045, 0.004, 0.46, 7], "herrumbre", Vector3(0, 0.22, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.09, -0.05), NULO, "esfera", [0.036], "ojo")
	Salon._corona(l, "cabeza", Vector3(0, 0.28, 0), 0.13)


## Media carreta, con una rueda y la mitad del toldo. Anda en círculos desde el reparto y jura que va derecho.
static func _carreta(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 0.84, 0), Vector3(0, 0, 3), "caja", [0.72, 0.1, 1.5], "roble")
	_q(l, "corte_piso", "caja", Vector3(-0.37, 0, 0), NULO, "caja", [0.03, 0.12, 1.5], "corte")
	_q(l, "baranda", "caja", Vector3(0.34, 0.24, 0), Vector3(0, 0, -8), "caja", [0.05, 0.4, 1.5], "verde")
	_q(l, "frente", "caja", Vector3(0.0, 0.24, -0.72), NULO, "caja", [0.7, 0.42, 0.06], "verde")
	_q(l, "fondo", "caja", Vector3(0.0, 0.2, 0.72), Vector3(12, 0, 0), "caja", [0.7, 0.36, 0.05], "verde")
	for k in 3: # medios arcos y medio toldo
		_q(l, "arco_%d" % k, "caja", Vector3(0.36, 0.42, -0.6 + 0.6 * k), Vector3(0, 0, 14), "cono", [0.025, 0.02, 0.62, 6], "gris", Vector3(0, 0.3, 0))
		_q(l, "arco_alto_%d" % k, "arco_%d" % k, Vector3(0, 0.6, 0), Vector3(0, 0, 52), "cono", [0.02, 0.018, 0.56, 6], "gris", Vector3(0, 0.27, 0))
	_q(l, "toldo", "caja", Vector3(0.38, 0.42, 0), Vector3(0, 0, 14), "caja", [0.03, 0.62, 1.42], "cutis", Vector3(0.03, 0.31, 0))
	_q(l, "toldo_alto", "toldo", Vector3(0.03, 0.62, 0), Vector3(0, 0, 52), "caja", [0.03, 0.58, 1.42], "cutis", Vector3(0, 0.28, 0))
	_q(l, "jiron", "toldo_alto", Vector3(0, 0.56, 0.2), Vector3(0, 0, 60), "caja", [0.02, 0.36, 0.5], "cutis", Vector3(0, 0.16, 0))
	_q(l, "eje", "caja", Vector3(0.36, -0.28, 0.12), NULO, "cono", [0.05, 0.05, 0.3, 8], "hierro", Vector3(0.05, 0, 0), Vector3(0, 0, 90))
	_q(l, "soporte", "caja", Vector3(0.28, -0.14, 0.12), NULO, "caja", [0.12, 0.3, 0.2], "roble")
	_q(l, "rueda", "eje", Vector3(0.18, 0, 0), Vector3(0, 0, -3), "toro", [0.44, 0.54], "roble", NULO, Vector3(0, 0, 90))
	_q(l, "llanta", "rueda", NULO, NULO, "toro", [0.52, 0.56], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "maza", "rueda", NULO, NULO, "cono", [0.12, 0.09, 0.2, 10], "laton", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "rayo_%d" % k, "rueda", NULO, Vector3(45 * k, 0, 0), "caja", [0.05, 0.94, 0.06], "roble")
	_tramo(l, "pata_i0", "caja", Vector3(-0.28, -0.04, 0.12), Vector3(8, 0, -4), 0.42, 0.06, 0.05, "gris")
	_tramo(l, "cana_i0", "pata_i0", Vector3(0, -0.41, 0), Vector3(-14, 0, 1), 0.38, 0.055, 0.045, "gris")
	_q(l, "taco", "cana_i0", Vector3(0, -0.37, 0), Vector3(6, 0, 0), "cono", [0.1, 0.06, 0.08, 8], "cuero")
	_q(l, "lanza", "caja", Vector3(-0.1, -0.02, -0.74), Vector3(-8, 0, 0), "cono", [0.045, 0.035, 0.9, 8], "roble", Vector3(0, 0, -0.42), Vector3(90, 0, 0))
	_q(l, "dentadura", "frente", Vector3(0, -0.04, -0.05), NULO, "caja", [0.5, 0.12, 0.05], "hueco")
	for k in 4:
		_q(l, "diente_%d" % k, "dentadura", Vector3(-0.18 + 0.12 * k, 0.03, -0.02), NULO, "prisma", [0.09, 0.09, 0.04], "corte", NULO, Vector3(0, 0, 180))
	_q(l, "ojo_a", "frente", Vector3(-0.17, 0.12, -0.05), NULO, "esfera", [0.07], "ojo")
	_q(l, "ojo_b", "frente", Vector3(0.17, 0.12, -0.05), NULO, "esfera", [0.05], "ojo")
	_q(l, "farol", "arco_0", Vector3(0.02, 0.4, -0.1), Vector3(0, 0, -14), "cono", [0.05, 0.08, 0.18, 6], "raya_viva", Vector3(0, -0.12, 0))
	Salon._corona(l, "frente", Vector3(0, 0.4, 0.1), 0.2)


## Le quedaron las patas y ningún lugar a donde subir. Se abre, se cierra y de paso avanza.
static func _escalera(l: Array) -> void:
	_q(l, "tope", "raiz", Vector3(0, 2.22, 0), NULO, "caja", [0.52, 0.07, 0.34], "roble")
	_q(l, "bisagra", "tope", Vector3(0, -0.07, 0), NULO, "cono", [0.05, 0.05, 0.56, 8], "hierro", NULO, Vector3(0, 0, 90))
	for k in 2: # dos hojas: adelante y atrás
		var s := -1.0 if k == 0 else 1.0
		var h := "hoja_%d" % k
		_q(l, h, "tope", Vector3(0, -0.06, 0.05 * s), Vector3(-15.0 * s, 0, 0))
		for c: float in [-1.0, 1.0]:
			_q(l, "larguero_%d%s" % [k, "i" if c < 0.0 else "d"], h, Vector3(0.25 * c, 0, 0), Vector3(0, 0, 3.0 * c), "caja", [0.07, 2.2, 0.08], "pino" if k == 0 else "gris", Vector3(0, -1.08, 0))
			_q(l, "taco_%d%s" % [k, "i" if c < 0.0 else "d"], "larguero_%d%s" % [k, "i" if c < 0.0 else "d"], Vector3(0, -2.16, 0), Vector3(15.0 * s, 0, 0), "caja", [0.11, 0.07, 0.15], "cuero")
		for j in 5:
			if k == 1 and j == 3:
				continue # al de atrás le falta un peldaño
			_q(l, "peldano_%d%d" % [k, j], h, Vector3(0, -0.34 - 0.4 * j, 0), NULO, "caja", [0.52 + 0.045 * j, 0.05, 0.16 if k == 0 else 0.07], "corte" if k == 0 else "gris")
	_q(l, "cuerda", "tope", Vector3(0.3, -1.25, 0), NULO, "cono", [0.015, 0.015, 0.8, 5], "soga", NULO, Vector3(90, 0, 0))
	_q(l, "balde", "tope", Vector3(0, 0.03, 0), NULO, "cono", [0.13, 0.17, 0.28, 12], "acero", Vector3(0, 0.14, 0))
	_q(l, "pintura", "balde", Vector3(0, 0.28, 0), NULO, "cono", [0.155, 0.155, 0.02, 12], "tiza")
	_q(l, "chorreado", "balde", Vector3(0.05, 0.18, -0.15), Vector3(-8, 0, 0), "caja", [0.08, 0.2, 0.02], "tiza")
	_q(l, "asa", "balde", Vector3(0, 0.27, 0), Vector3(50, 0, 0), "toro", [0.15, 0.17], "hierro", NULO, Vector3(90, 0, 0), Vector3(1, 0.8, 1))
	_q(l, "ojo_*", "balde", Vector3(0.07, 0.14, -0.14), NULO, "esfera", [0.045], "ojo_azul")
	_q(l, "brocha", "tope", Vector3(0.24, 0.04, 0), Vector3(0, 0, -34), "caja", [0.05, 0.4, 0.04], "roble", Vector3(0, 0.18, 0))
	_q(l, "virola", "brocha", Vector3(0, 0.4, 0), NULO, "caja", [0.16, 0.08, 0.06], "acero")
	_q(l, "cerda", "virola", Vector3(0, 0.1, 0), NULO, "caja", [0.15, 0.14, 0.05], "tiza")
	_q(l, "trapo", "tope", Vector3(-0.26, -0.02, 0), Vector3(0, 0, -6), "caja", [0.03, 0.42, 0.24], "rojo", Vector3(0, -0.2, 0))
	Salon._corona(l, "balde", Vector3(0, 0.42, 0), 0.18)


## Un puente al que le sacaron las dos orillas. Mientras busca otras, camina con lo que tiene: tablones y muchas patas.
static func _ciempies_puente(l: Array) -> void:
	_q(l, "anillo_0", "raiz", Vector3(0, 0.46, -0.98), NULO, "caja", [0.96, 0.08, 0.34], "gris")
	for k in range(1, 7):
		_q(l, "anillo_%d" % k, "anillo_%d" % (k - 1), Vector3(0, 0, 0.36), Vector3(0, 0, 0), "caja", [0.96 - 0.03 * k, 0.08, 0.32], ["pino", "gris", "roble"][k % 3])
	for k in 7:
		_q(l, "viga_%d" % k, "anillo_%d" % k, Vector3(0, -0.09, 0), NULO, "caja", [0.3, 0.12, 0.38], "roble")
		_q(l, "clavo_*%d" % k, "anillo_%d" % k, Vector3(0.38 - 0.012 * k, 0.05, 0), NULO, "cono", [0.03, 0.02, 0.03, 6], "hierro")
		_q(l, "pata_*%d" % k, "anillo_%d" % k, Vector3(0.3, -0.06, 0), Vector3(0, 0, 40), "cono", [0.03, 0.045, 0.3, 6], "gris", Vector3(0, -0.13, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.27, 0), Vector3(0, 0, -34), "cono", [0.014, 0.03, 0.22, 6], "gris", Vector3(0, -0.09, 0))
	for k in 4: # los postes de la baranda, con la soga floja
		_q(l, "poste_*%d" % k, "anillo_%d" % (k * 2), Vector3(0.43, 0.02, 0), Vector3(0, 0, -5), "cono", [0.03, 0.024, 0.42, 6], "roble", Vector3(0, 0.2, 0))
		if k < 3:
			_q(l, "soga_*%d" % k, "poste_*%d" % k, Vector3(0, 0.36, 0), Vector3(-94, 0, 0), "cono", [0.016, 0.016, 0.74, 5], "soga", Vector3(0, -0.36, 0))
	_q(l, "cabeza", "anillo_0", Vector3(0, 0.02, -0.18), Vector3(6, 0, 0), "caja", [0.62, 0.24, 0.36], "roble", Vector3(0, 0, -0.18))
	_q(l, "corte_cabeza", "cabeza", Vector3(0, 0, -0.37), NULO, "caja", [0.6, 0.22, 0.03], "corte")
	_q(l, "anillado", "corte_cabeza", Vector3(0.0, 0, -0.012), NULO, "toro", [0.05, 0.08], "roble", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.2, 0.13, -0.24), NULO, "esfera", [0.055], "ojo")
	_q(l, "mandibula_*", "cabeza", Vector3(0.22, -0.06, -0.36), Vector3(0, -8, 0), "cono", [0.045, 0.006, 0.36, 6], "hierro", Vector3(-0.03, 0, -0.17), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.14, 0.12, -0.3), Vector3(-48, -18, 0), "cono", [0.016, 0.006, 0.5, 5], "soga", Vector3(0, 0.24, 0))
	_q(l, "cartel", "poste_d1", Vector3(0, 0.44, 0), Vector3(0, 0, 9), "caja", [0.04, 0.2, 0.34], "amarillo", Vector3(0, 0.08, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.34, -0.12), 0.18)


## Se plantó para decir hasta dónde llega cada uno. De noche se corre un metro, y a la mañana jura que siempre estuvo ahí.
static func _mojon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.3, 0), NULO, "caja", [0.86, 0.34, 0.78], "piedra", Vector3(0, 0.17, 0))
	_q(l, "tronco", "cuerpo", Vector3(0, 0.33, 0), NULO, "cono", [0.44, 0.34, 0.92, 4], "piedra", Vector3(0, 0.45, 0), Vector3(0, 45, 0), Vector3(1.15, 1, 1))
	_q(l, "cabeza", "tronco", Vector3(0, 0.88, 0), Vector3(0, 0, 3), "cono", [0.38, 0.02, 0.36, 4], "corte_piedra", Vector3(0, 0.18, 0), Vector3(0, 45, 0), Vector3(1.15, 1, 1))
	for c: String in ["i", "d"]: # una letra por cara: de este lado mío, de aquel lado tuyo
		var s := -1.0 if c == "i" else 1.0
		_q(l, "placa_%s" % c, "tronco", Vector3(0.33 * s, 0.42, 0), Vector3(0, 0, 6 * s), "caja", [0.05, 0.46, 0.4], "loza" if c == "i" else "corte_piedra")
		_q(l, "letra_%s" % c, "placa_%s" % c, Vector3(0.03 * s, 0, 0), NULO, "caja", [0.02, 0.28, 0.07], "tinta" if c == "i" else "lacre")
	_q(l, "cara", "tronco", Vector3(0, 0.36, -0.29), Vector3(6, 0, 0), "caja", [0.44, 0.56, 0.08], "corte_piedra")
	_q(l, "nariz", "cara", Vector3(0, 0.0, -0.06), NULO, "prisma", [0.13, 0.26, 0.14], "piedra")
	_q(l, "ojo_*", "cara", Vector3(0.12, 0.1, -0.05), NULO, "caja", [0.1, 0.07, 0.04], "ojo")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.05, -0.02), Vector3(0, 0, -10), "caja", [0.15, 0.06, 0.08], "piedra")
	_q(l, "boca", "cara", Vector3(0, -0.19, -0.04), NULO, "caja", [0.28, 0.05, 0.04], "hueco")
	_q(l, "raya", "tronco", Vector3(0, 0.9, 0), NULO, "caja", [0.04, 0.03, 0.62], "raya_viva")
	for k in 4: # el musgo, que crece sin fijarse de quién es la piedra
		_q(l, "musgo_%d" % k, "cuerpo" if k < 2 else "tronco", [Vector3(-0.3, 0.32, -0.2), Vector3(0.34, 0.3, 0.2), Vector3(-0.2, 0.72, 0.2), Vector3(0.24, 0.12, 0.26)][k], NULO, "esfera", [0.15, 0.12], "liquen")
	for k in 2: # patas de escarabajo, cortas, cortas
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.34, 0.04, -0.24 + 0.46 * k), Vector3(0, 0, 14), "cono", [0.09, 0.12, 0.2, 6], "piedra", Vector3(0, -0.08, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.18, 0), Vector3(0, 0, -14), "cono", [0.12, 0.09, 0.18, 6], "corte_piedra", Vector3(0, -0.07, -0.02))
	_q(l, "brazo_*", "tronco", Vector3(0.36, 0.7, -0.04), Vector3(10, 0, 26), "cono", [0.08, 0.1, 0.4, 6], "piedra", Vector3(0, -0.17, 0))
	_q(l, "puno_*", "brazo_*", Vector3(0, -0.42, 0), NULO, "caja", [0.24, 0.24, 0.24], "corte_piedra")
	_q(l, "terron", "cuerpo", Vector3(0, -0.02, 0), NULO, "cono", [0.26, 0.4, 0.14, 8], "liquen")
	Salon._corona(l, "cabeza", Vector3(0, 0.5, 0), 0.2)


## Tres postes y cuatro hilos de púa. Lo pusieron para que nadie cruce y ahora cruza él, que es lo peor que puede hacer un alambrado.
static func _alambrado(l: Array) -> void:
	_q(l, "poste_1", "raiz", Vector3(0, 0.74, 0), NULO, "cono", [0.1, 0.08, 1.2, 7], "gris", Vector3(0, 0.3, 0))
	_q(l, "tapa_1", "poste_1", Vector3(0, 0.9, 0), NULO, "cono", [0.12, 0.02, 0.16, 7], "corte", Vector3(0, 0.07, 0))
	_q(l, "poste_*", "poste_1", Vector3(0.74, 0, 0.1), Vector3(0, -16, -5), "cono", [0.09, 0.07, 1.06, 7], "gris", Vector3(0, 0.22, 0))
	_q(l, "tapa_*", "poste_*", Vector3(0, 0.74, 0), NULO, "cono", [0.1, 0.02, 0.14, 7], "corte", Vector3(0, 0.06, 0))
	for n: String in ["1", "i", "d"]: # cada poste, dos patas de raíz
		for j in 2:
			var z := -1.0 if j == 0 else 1.0
			_tramo(l, "raiz_%s%d" % [n, j], "poste_%s" % n, Vector3(0, -0.24, 0.03 * z), Vector3(-24 * z, 0, 0), 0.3, 0.065, 0.045, "gris")
			_tramo(l, "una_%s%d" % [n, j], "raiz_%s%d" % [n, j], Vector3(0, -0.29, 0), Vector3(30 * z, 0, 0), 0.24, 0.045, 0.015, "corte")
	for k in 4:
		_q(l, "hilo_*%d" % k, "poste_1", Vector3(0.05, -0.12 + 0.24 * k, -0.02), Vector3(0, -8, -2 + 2 * (k % 2)), "caja", [0.72, 0.02, 0.02], "herrumbre", Vector3(0.36, 0, 0))
		for j in 2:
			_q(l, "pua_*%d%d" % [k, j], "hilo_*%d" % k, Vector3(0.2 + 0.3 * j, 0, 0), Vector3(0, 0, 45), "caja", [0.12, 0.014, 0.014], "acero")
			_q(l, "puac_*%d%d" % [k, j], "hilo_*%d" % k, Vector3(0.2 + 0.3 * j, 0, 0), Vector3(0, 0, -45), "caja", [0.12, 0.014, 0.014], "acero")
	_q(l, "ojo_*", "poste_1", Vector3(0.04, 0.68, -0.08), NULO, "esfera", [0.04], "ojo_rojo")
	_q(l, "cartel", "poste_1", Vector3(0, 0.32, -0.11), Vector3(0, 0, -5), "caja", [0.46, 0.3, 0.03], "loza")
	_q(l, "renglon_0", "cartel", Vector3(0, 0.06, -0.02), NULO, "caja", [0.34, 0.05, 0.01], "lacre")
	_q(l, "renglon_1", "cartel", Vector3(-0.05, -0.05, -0.02), NULO, "caja", [0.22, 0.04, 0.01], "lacre")
	_q(l, "trapo", "hilo_i3", Vector3(-0.46, 0, 0), NULO, "caja", [0.16, 0.3, 0.015], "azul", Vector3(0, -0.14, 0))
	_q(l, "nudo", "poste_d", Vector3(0, 0.44, 0), NULO, "toro", [0.07, 0.12], "herrumbre")
	Salon._corona(l, "poste_1", Vector3(0, 1.16, 0), 0.17)


## La escritura, por cuadruplicado. A una copia le dio vergüenza lo que decía, se dobló en grulla y salió por la ventana.
static func _grulla(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.32, 0), NULO, "prisma", [0.36, 0.34, 0.86], "papel", NULO, Vector3(0, 0, 180))
	_q(l, "lomo", "cuerpo", Vector3(0, 0.14, 0), NULO, "prisma", [0.38, 0.18, 0.8], "papel")
	_q(l, "pliegue", "cuerpo", Vector3(0, -0.1, 0), NULO, "caja", [0.012, 0.26, 0.9], "tinta")
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.02, 0.36), Vector3(28, 0, 0), "prisma", [0.2, 0.62, 0.05], "papel", Vector3(0, 0, 0.28), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.5), Vector3(-34, 0, 0), "prisma", [0.13, 0.42, 0.04], "papel", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.04, -0.34), Vector3(-34, 0, 0), "cono", [0.12, 0.07, 0.5, 4], "papel", Vector3(0, 0.22, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.44, 0), Vector3(12, 0, 0), "cono", [0.07, 0.05, 0.4, 4], "papel", Vector3(0, 0.18, 0))
	_q(l, "cabeza", "cuello_1", Vector3(0, 0.36, 0), Vector3(-66, 0, 0), "cono", [0.09, 0.005, 0.44, 4], "papel", Vector3(0, 0.16, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.05, 0.05, 0.03), NULO, "esfera", [0.032], "ojo")
	_q(l, "sello", "cuello_0", Vector3(0, 0.1, -0.1), Vector3(76, 0, 0), "cono", [0.1, 0.1, 0.03, 14], "lacre")
	_q(l, "cinta_*", "sello", Vector3(0.03, -0.01, -0.06), Vector3(0, 8, 0), "caja", [0.05, 0.012, 0.32], "rojo", Vector3(0, 0, -0.15))
	_q(l, "ala_*", "cuerpo", Vector3(0.1, 0.08, 0), Vector3(0, 0, 20), "caja", [0.62, 0.018, 0.6], "papel", Vector3(0.3, 0, 0))
	_q(l, "punta_*", "ala_*", Vector3(0.6, 0, 0), Vector3(0, 0, -16), "prisma", [0.6, 0.62, 0.016], "papel", Vector3(0.28, 0, 0), Vector3(90, 0, -90))
	for k in 4: # lo que dice, que del otro lado se lee al revés
		_q(l, "texto_*%d" % k, "ala_*", Vector3(0.3, 0.012, -0.2 + 0.13 * k), NULO, "caja", [0.44 - 0.12 * (k % 2), 0.006, 0.03], "tinta")
	_q(l, "firma_*", "punta_*", Vector3(0.2, 0.012, 0.0), Vector3(0, 24, 0), "caja", [0.24, 0.006, 0.02], "lacre")
	_q(l, "borde_*", "ala_*", Vector3(0.3, 0, -0.3), NULO, "caja", [0.62, 0.022, 0.02], "tiza")
	_q(l, "patita_*", "cuerpo", Vector3(0.06, -0.12, 0.12), Vector3(30, 0, 4), "caja", [0.018, 0.34, 0.018], "tinta", Vector3(0, -0.15, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.1, 0.24), 0.12)


## El colchón de los abuelos, cortado al medio por orden de escribano. Avanza doblándose, y ronca de los dos lados.
static func _colchon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.94, 0), Vector3(0, 0, 0), "cono", [0.13, 0.13, 1.16, 10], "raya", NULO, Vector3(0, 0, 90)) # la costura del medio, que es la que sube
	for k in 2:
		var s := -1.0 if k == 0 else 1.0
		var m := "medio_%d" % k
		_q(l, m, "cuerpo", Vector3(0, 0, 0.02 * s), Vector3(48.0 * s, 0, 0), "caja", [1.2, 0.26, 0.98], "cutis", Vector3(0, 0, 0.47 * s))
		for j in 4: # las rayas del cutí
			_q(l, "raya_%d%d" % [k, j], m, Vector3(-0.42 + 0.28 * j, 0, 0.47 * s), NULO, "caja", [0.1, 0.275, 0.985], "raya")
		for j in 3:
			_q(l, "capiton_%d%d" % [k, j], m, Vector3(-0.28 + 0.28 * j, 0.14, 0.46 * s), NULO, "esfera", [0.04, 0.05], "rojo")
		_q(l, "ribete_%d" % k, m, Vector3(0, 0, 0.95 * s), NULO, "caja", [1.24, 0.3, 0.05], "corte")
		_q(l, "lana_%d" % k, m, Vector3(0.2 * s, -0.1, 0.98 * s), NULO, "esfera", [0.16, 0.2], "crema")
		_q(l, "resorte_%d" % k, m, Vector3(-0.32 * s, 0.13, 0.7 * s), Vector3(0, 0, 14 * s), "toro", [0.06, 0.08], "acero", Vector3(0, 0.05, 0))
		_q(l, "resorte_alto_%d" % k, "resorte_%d" % k, Vector3(0.01, 0.07, 0), Vector3(6, 0, 0), "toro", [0.05, 0.08], "acero", Vector3(0, 0.0, 0))
	_q(l, "almohada", "medio_0", Vector3(0, 0.22, -0.62), Vector3(-10, 0, 0), "esfera", [0.36, 0.26], "crema", NULO, NULO, Vector3(1.4, 1, 0.8))
	_q(l, "cabeza", "almohada", Vector3(0, 0.06, -0.24), Vector3(46, 0, 0), "esfera", [0.2, 0.34], "cutis")
	_q(l, "gorro", "cabeza", Vector3(0, 0.12, 0.05), Vector3(24, 0, 10), "cono", [0.17, 0.04, 0.34, 10], "azul", Vector3(0, 0.14, 0))
	_q(l, "borla", "gorro", Vector3(0, 0.32, 0), NULO, "esfera", [0.06], "crema")
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.02, -0.17), Vector3(0, 0, 8), "caja", [0.09, 0.03, 0.04], "ojo_azul")
	_q(l, "ojera_*", "ojo_*", Vector3(0, -0.035, 0), NULO, "caja", [0.1, 0.03, 0.03], "raya")
	_q(l, "boca", "cabeza", Vector3(0, -0.1, -0.15), NULO, "esfera", [0.05, 0.08], "hueco")
	_q(l, "frazada", "medio_1", Vector3(0.05, 0.15, 0.36), Vector3(0, 6, 0), "caja", [1.0, 0.05, 0.6], "rojo")
	_q(l, "cajon_*", "medio_1", Vector3(0.6, -0.06, 0.4), NULO, "caja", [0.04, 0.14, 0.7], "corte")
	Salon._corona(l, "cabeza", Vector3(0, 0.62, 0.1), 0.18)


## Tiraba con el hermano. En el reparto fueron a islas distintas y a él le dejaron el yugo entero, con el lugar vacío al lado.
static func _buey(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.06, 0.1), NULO, "esfera", [0.44, 1.46], "buey", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.0))
	_q(l, "cruz", "cuerpo", Vector3(0, 0.24, -0.38), NULO, "esfera", [0.34, 0.5], "buey")
	_q(l, "anca", "cuerpo", Vector3(0, 0.06, 0.5), NULO, "esfera", [0.4, 0.72], "buey")
	_q(l, "mancha", "cuerpo", Vector3(0.2, 0.2, 0.14), NULO, "esfera", [0.27, 0.4], "crema")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.26, -0.2, -0.46 + 0.98 * k), Vector3(4 - 10 * k, 0, 2), 0.46, 0.15, 0.09, "buey")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.45, 0), Vector3(-4 + 10 * k, 0, -2), 0.32, 0.085, 0.065, "buey")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.34, -0.03), NULO, "cono", [0.11, 0.08, 0.13, 8], "hocico")
	_q(l, "cuello", "cruz", Vector3(0, -0.04, -0.24), Vector3(-70, 0, 0), "cono", [0.27, 0.2, 0.48, 11], "buey", Vector3(0, 0.2, 0))
	_q(l, "papada", "cuello", Vector3(0, 0.16, -0.18), Vector3(10, 0, 0), "caja", [0.08, 0.44, 0.24], "buey")
	_q(l, "cabeza", "cuello", Vector3(0, 0.44, 0.0), Vector3(46, 0, 0), "caja", [0.32, 0.34, 0.34], "buey", Vector3(0, 0, -0.08))
	_q(l, "hocico", "cabeza", Vector3(0, -0.08, -0.26), Vector3(6, 0, 0), "caja", [0.26, 0.24, 0.28], "hocico", Vector3(0, 0, -0.08))
	_q(l, "argolla", "hocico", Vector3(0, -0.08, -0.22), Vector3(20, 0, 0), "toro", [0.045, 0.065], "laton", Vector3(0, -0.04, 0), Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.165, 0.05, -0.14), NULO, "esfera", [0.045], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.17, 0.08, 0.04), Vector3(0, 0, -100), "cono", [0.07, 0.02, 0.24, 7], "buey", Vector3(0, 0.1, 0), NULO, Vector3(1, 1, 0.5))
	_q(l, "asta_*", "cabeza", Vector3(0.12, 0.16, 0), Vector3(-12, 0, -76), "cono", [0.06, 0.045, 0.3, 8], "cuerno", Vector3(0, 0.13, 0))
	_q(l, "piton_*", "asta_*", Vector3(0, 0.27, 0), Vector3(-24, 0, 56), "cono", [0.045, 0.005, 0.32, 8], "cuerno", Vector3(0, 0.14, 0))
	_q(l, "yugo", "cruz", Vector3(-0.52, 0.26, -0.26), Vector3(0, 0, -5), "caja", [1.9, 0.16, 0.16], "roble") # el largo sobra para el lado del hermano
	_q(l, "melena", "yugo", Vector3(0.52, -0.08, 0), NULO, "caja", [0.4, 0.08, 0.26], "cuero")
	_q(l, "gamella", "yugo", Vector3(-0.56, -0.05, 0), NULO, "toro", [0.2, 0.25], "roble", Vector3(0, -0.2, 0), Vector3(90, 0, 0))
	_q(l, "gamella_suya", "yugo", Vector3(0.52, -0.05, 0), NULO, "toro", [0.26, 0.31], "roble", Vector3(0, -0.22, 0), Vector3(90, 0, 0))
	_q(l, "cencerro", "gamella", Vector3(0, -0.42, 0), NULO, "cono", [0.09, 0.05, 0.16, 8], "laton", Vector3(0, -0.06, 0))
	_q(l, "flor", "gamella", Vector3(0, -0.02, -0.06), NULO, "esfera", [0.08, 0.08], "guinda")
	for k in 2:
		_q(l, "cola_%d" % k, "anca" if k == 0 else "cola_0", Vector3(0, 0.16, 0.34) if k == 0 else Vector3(0, -0.4, 0), Vector3(-16 + 22 * k, 0, 0), "cono", [0.025, 0.035, 0.44, 6], "buey", Vector3(0, -0.2, 0))
	_q(l, "borla", "cola_1", Vector3(0, -0.42, 0), NULO, "esfera", [0.06, 0.2], "crin")
	_q(l, "corte_yugo", "yugo", Vector3(-0.96, 0, 0), NULO, "caja", [0.02, 0.15, 0.15], "corte")
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0), 0.2)


## Hace la mudanza sola: lleva una silla, media mesa y un velador. No sabe a cuál de las cuatro casas van.
static func _hormiga(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0), NULO, "esfera", [0.2, 0.52], "hormiga", NULO, Vector3(90, 0, 0))
	_q(l, "cintura", "cuerpo", Vector3(0, 0.0, 0.26), NULO, "esfera", [0.09, 0.16], "hormiga_osc")
	_q(l, "abdomen", "cintura", Vector3(0, 0.04, 0.04), Vector3(16, 0, 0), "esfera", [0.29, 0.78], "hormiga", Vector3(0, 0, 0.36), Vector3(90, 0, 0))
	for k in 3:
		_q(l, "faja_%d" % k, "abdomen", Vector3(0, 0, 0.18 + 0.17 * k), Vector3(90, 0, 0), "toro", [0.2 + 0.03 * (k % 2), 0.27 + 0.03 * (k % 2)], "hormiga_osc")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.05, -0.26), Vector3(10, 0, 0), "esfera", [0.22, 0.42], "hormiga", Vector3(0, 0, -0.14), Vector3(76, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.17, 0.06, -0.18), NULO, "esfera", [0.055, 0.13], "ojo")
	_q(l, "mandibula_*", "cabeza", Vector3(0.1, -0.08, -0.3), Vector3(0, 20, 0), "cono", [0.05, 0.006, 0.3, 6], "hormiga_osc", Vector3(0, 0, -0.13), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.07, 0.12, -0.2), Vector3(-26, 0, -26), "cono", [0.018, 0.014, 0.3, 5], "hormiga_osc", Vector3(0, 0.14, 0))
	_q(l, "antenilla_*", "antena_*", Vector3(0, 0.28, 0), Vector3(-62, 0, 0), "cono", [0.014, 0.022, 0.3, 5], "hormiga_osc", Vector3(0, 0.13, 0))
	for k in 3:
		Salon._zanca(l, k, Vector3(0.15, 0.0, -0.18 + 0.18 * k), 34.0 - 34.0 * k, 52.0, 0.4, 0.86, 0.042, "hormiga_osc")
	_q(l, "albarda", "cuerpo", Vector3(0, 0.2, 0.04), NULO, "caja", [0.5, 0.06, 0.56], "cuero")
	_q(l, "media_mesa", "albarda", Vector3(0, 0.08, 0.04), Vector3(0, 0, 4), "caja", [0.66, 0.07, 0.96], "roble")
	_q(l, "corte_mesa", "media_mesa", Vector3(-0.34, 0, 0), NULO, "caja", [0.02, 0.08, 0.96], "corte")
	for k in 2:
		_q(l, "pata_mesa_%d" % k, "media_mesa", Vector3(0.27, 0.03, -0.4 + 0.8 * k), Vector3(0, 0, 0), "caja", [0.06, 0.52, 0.06], "roble", Vector3(0, 0.26, 0))
	_q(l, "silla", "media_mesa", Vector3(-0.08, 0.06, 0.06), Vector3(0, 14, -4), "caja", [0.4, 0.06, 0.4], "celeste", Vector3(0, 0.26, 0))
	_q(l, "respaldo", "silla", Vector3(0, 0.26, 0.18), Vector3(8, 0, 0), "caja", [0.38, 0.5, 0.04], "celeste", Vector3(0, 0.26, 0))
	for k in 4:
		_q(l, "pata_silla_%d" % k, "silla", Vector3(-0.17 + 0.34 * (k % 2), 0.12, -0.17 + 0.34 * floori(k / 2.0)), NULO, "caja", [0.04, 0.26, 0.04], "celeste")
	_q(l, "velador", "silla", Vector3(0, 0.29, -0.02), Vector3(0, 0, 6), "cono", [0.07, 0.05, 0.22, 8], "loza", Vector3(0, 0.11, 0))
	_q(l, "pantalla", "velador", Vector3(0, 0.22, 0), Vector3(0, 0, 8), "cono", [0.17, 0.1, 0.2, 12], "raya_viva", Vector3(0, 0.09, 0))
	_q(l, "soga", "albarda", Vector3(0, 0.16, 0), NULO, "toro", [0.36, 0.39], "soga", NULO, Vector3(90, 0, 0), Vector3(1.1, 1, 0.62))
	Salon._corona(l, "pantalla", Vector3(0, 0.4, 0), 0.16)


## Un guante de gigante, el zurdo. Anda sobre los dedos y aplaude solo, que no suena a nada.
static func _guante(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.12, 0.1), Vector3(-14, 0, 0), "caja", [0.86, 0.34, 0.86], "guante")
	_q(l, "dorso", "cuerpo", Vector3(0, 0.1, 0), NULO, "esfera", [0.44, 0.34], "guante", NULO, NULO, Vector3(1.0, 1, 1.0))
	for k in 3:
		_q(l, "costura_%d" % k, "cuerpo", Vector3(-0.2 + 0.2 * k, 0.19, -0.2), Vector3(-8, 0, 0), "caja", [0.03, 0.14, 0.48], "tiza")
	for k in 4: # los cuatro dedos, que hacen de patas
		var n: String = ["pata_i0", "pata_d0", "pata_i1", "pata_d1"][k]
		var x: float = [-0.34, 0.34, -0.12, 0.12][k]
		_tramo(l, n, "cuerpo", Vector3(x, -0.02, -0.4), Vector3(52 if k > 1 else 40, 0, 10 * signf(x)), 0.5, 0.13, 0.12, "guante")
		_q(l, "nudillo_%d" % k, n, Vector3(0, -0.02, 0), NULO, "esfera", [0.145], "guante")
		_tramo(l, n.replace("pata", "cana"), n, Vector3(0, -0.48, 0), Vector3(-34 if k > 1 else -26, 0, -10 * signf(x)), 0.44 if k > 1 else 0.36, 0.12, 0.11, "guante")
		_q(l, "yema_%d" % k, n.replace("pata", "cana"), Vector3(0, -0.4 if k > 1 else -0.32, 0), NULO, "esfera", [0.115, 0.26], "cuero")
		_q(l, "unia_%d" % k, "yema_%d" % k, Vector3(0, -0.02, -0.1), NULO, "caja", [0.11, 0.12, 0.04], "tiza")
	_tramo(l, "pulgar", "cuerpo", Vector3(0.42, -0.02, 0.12), Vector3(20, 0, 50), 0.4, 0.15, 0.13, "guante")
	_tramo(l, "pulgar_1", "pulgar", Vector3(0, -0.38, 0), Vector3(14, 0, -46), 0.38, 0.13, 0.1, "guante")
	_q(l, "yema_pulgar", "pulgar_1", Vector3(0, -0.36, 0), NULO, "esfera", [0.105, 0.24], "cuero")
	_q(l, "muneca", "cuerpo", Vector3(0, 0.08, 0.4), Vector3(-32, 0, 0), "cono", [0.32, 0.42, 0.6, 14], "guante", Vector3(0, 0.0, 0.26), Vector3(90, 0, 0), Vector3(1, 1, 0.7))
	_q(l, "vuelta_puno", "muneca", Vector3(0, 0, 0.52), Vector3(90, 0, 0), "toro", [0.33, 0.46], "rojo", NULO, NULO, Vector3(1, 1, 0.7))
	_q(l, "adentro", "muneca", Vector3(0, 0, 0.55), Vector3(90, 0, 0), "cono", [0.34, 0.34, 0.03, 14], "hueco", NULO, NULO, Vector3(1, 1, 0.7))
	_q(l, "ojo_*", "adentro", Vector3(0.12, 0.03, 0.02), NULO, "esfera", [0.07], "ojo")
	_q(l, "boton", "muneca", Vector3(0.0, 0.29, 0.24), NULO, "cono", [0.07, 0.07, 0.04, 10], "laton")
	_q(l, "etiqueta", "vuelta_puno", Vector3(0.3, 0.0, -0.2), Vector3(-60, 0, -10), "caja", [0.2, 0.32, 0.012], "papel", Vector3(0, -0.14, 0))
	_q(l, "flecha", "etiqueta", Vector3(0, -0.15, -0.01), NULO, "caja", [0.12, 0.03, 0.01], "lacre")
	_q(l, "ojo_palma_*", "cuerpo", Vector3(0.14, 0.12, -0.42), NULO, "esfera", [0.05], "ojo")
	Salon._corona(l, "dorso", Vector3(0, 0.36, 0), 0.24)


## Dos hermanos lo querían y ninguno soltó. Quedó con una cabeza de cada lado y un acordeón en el medio, y se quiere mucho.
static func _perro(l: Array) -> void:
	_q(l, "medio", "raiz", Vector3(0, 0.78, 0), NULO, "cono", [0.17, 0.17, 0.3, 12], "cutis", NULO, Vector3(90, 0, 0))
	for k in 5: # la panza estirada
		_q(l, "fuelle_%d" % k, "medio", Vector3(0, 0, -0.24 + 0.12 * k), Vector3(90, 0, 0), "toro", [0.13, 0.2 + 0.02 * (k % 2)], "rojo" if k % 2 == 0 else "cutis")
	for k in 2:
		var s := -1.0 if k == 0 else 1.0 # el 0 mira para adelante; el 1, para atrás
		var p := "pecho_%d" % k
		_q(l, p, "medio", Vector3(0, 0.02, 0.28 * s), Vector3(-5.0 * s, 0, 0), "esfera", [0.27, 0.66], "perro" if k == 0 else "mancha", Vector3(0, 0, 0.18 * s), Vector3(90, 0, 0))
		_q(l, "collar_%d" % k, p, Vector3(0, 0.12, 0.42 * s), Vector3(62.0 * s, 0, 0), "toro", [0.15, 0.2], "azul" if k == 0 else "rojo")
		for c: float in [-1.0, 1.0]:
			var n := "%s%d" % ["i" if c < 0.0 else "d", k]
			_tramo(l, "pata_" + n, p, Vector3(0.16 * c, -0.1, 0.26 * s), Vector3(-10.0 * s, 0, 3.0 * c), 0.36, 0.1, 0.065, "perro" if k == 0 else "mancha")
			_tramo(l, "cana_" + n, "pata_" + n, Vector3(0, -0.35, 0), Vector3(16.0 * s, 0, -3.0 * c), 0.3, 0.065, 0.05, "perro" if k == 0 else "mancha")
			_q(l, "zarpa_" + n, "cana_" + n, Vector3(0, -0.3, 0.05 * s), NULO, "caja", [0.13, 0.08, 0.2], "crema")
			_q(l, "ojo_" + n, p, Vector3(0.09 * c, 0.42, 0.72 * s), NULO, "esfera", [0.042], "ojo")
		_q(l, "cuello_%d" % k, p, Vector3(0, 0.08, 0.36 * s), Vector3(44.0 * s, 0, 0), "cono", [0.18, 0.13, 0.34, 10], "perro" if k == 0 else "mancha", Vector3(0, 0.14, 0))
		_q(l, "cabeza_%d" % k, "cuello_%d" % k, Vector3(0, 0.3, 0), Vector3(-38.0 * s, 0, 0), "esfera", [0.18, 0.34], "perro" if k == 0 else "mancha", Vector3(0, 0.03, 0.04 * s))
		_q(l, "trompa_%d" % k, "cabeza_%d" % k, Vector3(0, -0.02, 0.16 * s), NULO, "caja", [0.15, 0.12, 0.26], "crema", Vector3(0, 0, 0.08 * s))
		_q(l, "trufa_%d" % k, "trompa_%d" % k, Vector3(0, 0.05, 0.21 * s), NULO, "esfera", [0.045], "hocico")
		_q(l, "mandibula_%d" % k, "cabeza_%d" % k, Vector3(0, -0.09, 0.12 * s), Vector3(12.0 * s, 0, 0), "caja", [0.12, 0.05, 0.24], "crema", Vector3(0, 0, 0.09 * s))
		_q(l, "lengua_%d" % k, "mandibula_%d" % k, Vector3(0, 0.03, 0.2 * s), Vector3(30.0 * s, 0, 0), "caja", [0.07, 0.02, 0.16], "cresta", Vector3(0, 0, 0.06 * s))
		_q(l, "oreja_%di" % k, "cabeza_%d" % k, Vector3(-0.13, 0.13, 0), Vector3(0, 0, -16), "caja", [0.06, 0.26, 0.15], "mancha" if k == 0 else "perro", Vector3(0, -0.1, 0))
		_q(l, "oreja_%dd" % k, "cabeza_%d" % k, Vector3(0.13, 0.13, 0), Vector3(0, 0, 16), "caja", [0.06, 0.26, 0.15], "mancha" if k == 0 else "perro", Vector3(0, -0.1, 0))
		_q(l, "soga_%d" % k, "collar_%d" % k, Vector3(0, 0, 0), Vector3(20.0 * s, 0, 0), "cono", [0.022, 0.022, 0.3, 6], "soga", Vector3(0.1, -0.16, 0))
	Salon._corona(l, "medio", Vector3(0, 0.6, 0), 0.22)


## De la mitad para adelante le tocó a Sabina; de la mitad para atrás hubo que resolverlo con lo que había en el galpón.
static func _caballo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.12, -0.12), Vector3(-6, 0, 0), "esfera", [0.36, 1.0], "caballo", NULO, Vector3(90, 0, 0))
	_q(l, "cincha", "cuerpo", Vector3(0, 0, 0.26), Vector3(90, 0, 0), "toro", [0.28, 0.35], "cuero")
	_q(l, "corte", "cuerpo", Vector3(0, 0, 0.34), Vector3(90, 0, 0), "cono", [0.28, 0.28, 0.05, 16], "corte")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.19, -0.2, -0.24), Vector3(6, 0, 2), 0.46, 0.12, 0.07, "caballo")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.45, 0), Vector3(-2, 0, -2), 0.42, 0.065, 0.055, "caballo")
	_q(l, "casco_*", "cana_*0", Vector3(0, -0.41, -0.02), Vector3(2, 0, 0), "cono", [0.1, 0.07, 0.12, 8], "hocico")
	_q(l, "cernejas_*", "cana_*0", Vector3(0, -0.33, 0), NULO, "cono", [0.1, 0.06, 0.12, 8], "crin")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.34), Vector3(-34, 0, 0), "cono", [0.23, 0.14, 0.66, 11], "caballo", Vector3(0, 0.28, 0))
	for k in 4:
		_q(l, "crin_%d" % k, "cuello", Vector3(0, 0.08 + 0.16 * k, 0.17 - 0.02 * k), Vector3(24, 0, 0), "caja", [0.05, 0.22, 0.15], "crin")
	_q(l, "cabeza", "cuello", Vector3(0, 0.6, 0), Vector3(-66, 0, 0), "cono", [0.15, 0.09, 0.52, 9], "caballo", Vector3(0, 0.2, 0))
	_q(l, "belfo", "cabeza", Vector3(0, 0.44, 0), NULO, "esfera", [0.105, 0.18], "hocico")
	_q(l, "mandibula", "cabeza", Vector3(0, 0.12, -0.08), Vector3(-10, 0, 0), "cono", [0.08, 0.05, 0.3, 7], "caballo", Vector3(0, 0.14, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.08, 0.03), NULO, "esfera", [0.042], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.07, -0.02, 0.13), Vector3(66, 0, -10), "cono", [0.045, 0.004, 0.18, 6], "caballo", Vector3(0, 0.08, 0))
	_q(l, "bozal", "cabeza", Vector3(0, 0.3, 0), NULO, "toro", [0.09, 0.13], "rojo")
	_q(l, "vara_*", "cuerpo", Vector3(0.3, -0.02, -0.02), Vector3(4, 0, 0), "caja", [0.06, 0.07, 1.5], "roble", Vector3(0, 0, 0.72))
	_q(l, "batea", "cuerpo", Vector3(0, -0.12, 0.92), Vector3(6, 0, 0), "prisma", [0.86, 0.46, 0.94], "verde", NULO, Vector3(0, 0, 180))
	_q(l, "borde_batea", "batea", Vector3(0, 0.22, 0), NULO, "caja", [0.9, 0.06, 0.98], "roble")
	_q(l, "carga", "batea", Vector3(0, 0.25, 0), NULO, "esfera", [0.36, 0.34], "soga", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "eje", "batea", Vector3(0, -0.38, 0.3), NULO, "cono", [0.035, 0.035, 0.34, 8], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "horquilla_*", "eje", Vector3(0.14, 0.2, 0), NULO, "caja", [0.04, 0.5, 0.06], "hierro")
	_q(l, "rueda", "eje", NULO, NULO, "toro", [0.25, 0.34], "roble", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "rayo_%d" % k, "rueda", NULO, Vector3(60 * k, 0, 0), "caja", [0.04, 0.56, 0.05], "roble")
	_q(l, "cola", "batea", Vector3(0, 0.16, 0.5), Vector3(-24, 0, 0), "cono", [0.03, 0.08, 0.6, 7], "crin", Vector3(0, -0.28, 0.02))
	Salon._corona(l, "cabeza", Vector3(0, -0.02, 0.36), 0.16)


## Al paraguas grande lo partieron en dos, y a cada heredero le llovió la otra mitad. Esta aprendió a colgarse.
static func _murcielago(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.34, 0), Vector3(-14, 0, 0), "esfera", [0.2, 0.54], "pelusa")
	_q(l, "panza", "cuerpo", Vector3(0, -0.04, -0.08), NULO, "esfera", [0.16, 0.4], "crema")
	_q(l, "contera", "cuerpo", Vector3(0, 0.22, 0.08), Vector3(10, 0, 0), "cono", [0.03, 0.01, 0.62, 7], "acero", Vector3(0, 0.3, 0))
	_q(l, "baston", "cuerpo", Vector3(0, -0.24, 0.04), Vector3(8, 0, 0), "cono", [0.028, 0.028, 0.52, 7], "roble", Vector3(0, -0.24, 0))
	_q(l, "curva_0", "baston", Vector3(0, -0.5, 0), Vector3(0, 0, 0), "toro", [0.08, 0.13], "roble", Vector3(0.1, 0, 0), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.26, -0.08), Vector3(10, 0, 0), "esfera", [0.18, 0.34], "pelusa", Vector3(0, 0.06, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0.02, -0.16), NULO, "esfera", [0.075, 0.11], "hocico")
	_q(l, "oreja_*", "cabeza", Vector3(0.11, 0.16, 0.02), Vector3(0, 0, -20), "cono", [0.09, 0.01, 0.34, 7], "pelusa", Vector3(0, 0.14, 0), NULO, Vector3(1, 1, 0.45))
	_q(l, "oido_*", "oreja_*", Vector3(0, 0.1, -0.03), NULO, "cono", [0.055, 0.005, 0.22, 6], "cresta", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "ojo_*", "cabeza", Vector3(0.08, 0.09, -0.15), NULO, "esfera", [0.042], "ojo_rojo")
	_q(l, "colmillo_*", "hocico", Vector3(0.035, -0.04, -0.03), NULO, "cono", [0.003, 0.014, 0.09, 5], "cuerno", Vector3(0, -0.04, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.12, 0.16, 0.02), Vector3(0, 0, 14), "cono", [0.02, 0.016, 0.6, 6], "acero", Vector3(0.3, 0, 0), Vector3(0, 0, -90))
	_q(l, "punta_*", "ala_*", Vector3(0.6, 0, 0), Vector3(0, 0, -32), "cono", [0.016, 0.008, 0.56, 6], "acero", Vector3(0.27, 0, 0), Vector3(0, 0, -90))
	for k in 3: # las varillas y sus gajos de tela, hacia abajo
		_q(l, "varilla_*%d" % k, "ala_*", Vector3(0.12 + 0.22 * k, 0, 0), Vector3(0, 0, 6 + 8 * k), "cono", [0.007, 0.012, 0.56, 5], "acero", Vector3(0, -0.28, 0))
		_q(l, "gajo_*%d" % k, "ala_*", Vector3(0.12 + 0.2 * k, -0.01, 0.01), Vector3(0, 0, 8 * k), "prisma", [0.3, 0.54, 0.02], "lona" if k != 1 else "rojo", Vector3(0.0, -0.26, 0), Vector3(0, 0, 180))
	_q(l, "vela_*", "punta_*", Vector3(0.02, -0.01, 0.01), NULO, "prisma", [0.46, 0.44, 0.02], "lona", Vector3(0.22, -0.2, 0), Vector3(0, 0, 180))
	_q(l, "remiendo", "ala_d", Vector3(0.28, -0.2, -0.02), Vector3(0, 0, 20), "caja", [0.14, 0.14, 0.02], "amarillo")
	_q(l, "garra_*", "punta_*", Vector3(0, 0.02, 0), Vector3(-20, 0, 0), "cono", [0.016, 0.003, 0.14, 5], "cuerno", Vector3(0, 0.06, 0))
	_q(l, "patita_*", "cuerpo", Vector3(0.07, -0.24, 0), Vector3(14, 0, 6), "cono", [0.01, 0.02, 0.18, 5], "hocico", Vector3(0, -0.08, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.5, 0), 0.15)


## Contó los bienes del Alcázar para el reparto y le sobró un huevo. Desde entonces no duerme: los cuenta, los vuelve a contar.
static func _gallina(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0.04), Vector3(10, 0, 0), "esfera", [0.4, 0.94], "pluma", NULO, Vector3(84, 0, 0))
	_q(l, "buche", "cuerpo", Vector3(0, 0.02, -0.3), NULO, "esfera", [0.28, 0.5], "pluma")
	for k in 5: # la cola, cinco plumas y una es de escribir
		_q(l, "cola_%d" % k, "cuerpo", Vector3(0, 0.14, 0.36), Vector3(38 + 4 * absi(k - 2), 0, -26 + 13 * k), "cono", [0.05, 0.09, 0.52, 6], "pluma_roja" if k % 2 == 0 else "pluma", Vector3(0, 0.24, 0), NULO, Vector3(1, 1, 0.4))
	_q(l, "ala_*", "cuerpo", Vector3(0.36, 0.08, -0.06), Vector3(4, 0, 10), "esfera", [0.13, 0.62], "pluma_roja", Vector3(0, -0.06, 0.12), Vector3(76, 0, 0), Vector3(0.7, 1, 1.5))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.16, -0.26, 0.02), Vector3(-14, 0, 2), 0.32, 0.12, 0.05, "pluma")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.31, 0), Vector3(8, 0, -2), 0.4, 0.035, 0.03, "pata")
	for j in 3:
		_q(l, "dedo_*%d" % j, "cana_*0", Vector3(0, -0.37, 0), Vector3(-96, -34 + 34 * j, 0), "cono", [0.026, 0.006, 0.24, 6], "pata", Vector3(0, 0.1, 0))
	_q(l, "espolon_*", "cana_*0", Vector3(0, -0.35, 0.02), Vector3(98, 0, 0), "cono", [0.022, 0.004, 0.13, 5], "pata", Vector3(0, 0.05, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.34), Vector3(-26, 0, 0), "cono", [0.2, 0.11, 0.46, 10], "pluma", Vector3(0, 0.2, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.42, 0), Vector3(16, 0, 0), "esfera", [0.15, 0.3], "pluma", Vector3(0, 0.05, 0))
	_q(l, "pico", "cabeza", Vector3(0, 0.05, -0.12), Vector3(-100, 0, 0), "cono", [0.055, 0.004, 0.2, 6], "pata", Vector3(0, 0.08, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, 0.0, -0.11), Vector3(-104, 0, 0), "cono", [0.04, 0.004, 0.13, 6], "pata", Vector3(0, 0.05, 0))
	_q(l, "barbilla_*", "cabeza", Vector3(0.03, -0.05, -0.12), NULO, "esfera", [0.04, 0.13], "cresta", Vector3(0, -0.03, 0))
	for k in 3:
		_q(l, "cresta_%d" % k, "cabeza", Vector3(0, 0.2, -0.07 + 0.07 * k), NULO, "esfera", [0.05, 0.13], "cresta")
	_q(l, "lente_*", "cabeza", Vector3(0.095, 0.08, -0.11), Vector3(0, -34, 0), "toro", [0.045, 0.062], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "lente_*", Vector3(0, 0, 0.01), NULO, "esfera", [0.036], "ojo")
	_q(l, "lapiz", "cabeza", Vector3(0.14, 0.1, 0.04), Vector3(-74, 0, 0), "cono", [0.018, 0.018, 0.3, 6], "amarillo")
	_q(l, "abaco", "cuerpo", Vector3(0, 0.42, 0.06), Vector3(-6, 0, 0), "caja", [0.62, 0.05, 0.08], "roble")
	_q(l, "travesano", "abaco", Vector3(0, 0.4, 0), NULO, "caja", [0.62, 0.05, 0.08], "roble")
	_q(l, "montante_*", "abaco", Vector3(0.29, 0.2, 0), NULO, "caja", [0.05, 0.42, 0.08], "roble")
	for k in 3:
		_q(l, "alambre_%d" % k, "abaco", Vector3(0, 0.1 + 0.1 * k, 0), NULO, "cono", [0.008, 0.008, 0.56, 5], "acero", NULO, Vector3(0, 0, 90))
		_q(l, "cuentas_%d" % k, "alambre_%d" % k, Vector3([-0.12, 0.1, 0.0][k], 0, 0), NULO, "capsula", [0.042, 0.24 - 0.04 * k], ["guinda", "azul", "amarillo"][k], NULO, Vector3(0, 0, 90))
	_q(l, "nido", "cuerpo", Vector3(0, 0.36, 0.05), NULO, "cono", [0.26, 0.32, 0.12, 12], "soga")
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0), 0.14)


# --- Andares ---

## Cada bien anda como puede con la mitad que le tocó.
static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"media_armadura": # muleta, pierna, muleta, pierna; el lado que falta también hace fuerza
			var cuelga := func(a: float) -> Array:
				return _onda("faldeta_%d", 3, Vector3(a, 0, a * 0.6), 0.15) + _onda("penacho_%d", 3, Vector3(a * 0.8, 0, 0), 0.12) + [["visera", Vector3(a * 0.4, 0, 0), 0.0, 2]]
			return {
				"idle": [2.8, cuelga.call(5.0) + [["torso", Vector3(2, 6, 4), 0.0, 1], ["muleta", Vector3(-2, 0, -4), 0.0, 1], ["cabeza", Vector3(4, 16, 0), 0.3, 1], ["espada", Vector3(6, 0, 0), 0.0, 1]]],
				"walk": [1.1, cuelga.call(12.0) + [["muslo", Vector3(24, 0, 0), 0.0, 1], ["pierna", Vector3(-14, 0, 0), 0.3, 1], ["muleta", Vector3(20, 0, 0), 0.5, 1], ["cadera", "p", Vector3(0, 0.05, 0), 0.0, 2], ["torso", Vector3(0, 6, 7), 0.0, 1], ["antebrazo", Vector3(10, 0, 0), 0.1, 1]]],
				"run": [0.56, cuelga.call(22.0) + [["muslo", Vector3(38, 0, 0), 0.0, 1], ["pierna", Vector3(-26, 0, 0), 0.3, 1], ["muleta", Vector3(34, 0, 0), 0.5, 1], ["cadera", "p", Vector3(0, 0.14, 0), 0.0, 2], ["torso", Vector3(-8, 10, 9), 0.0, 1], ["brazo", Vector3(18, 0, 0), 0.5, 1]]],
			}
		&"puerta_sin_llave": # de costado, una jamba por vez, y la hoja que nunca termina de cerrar
			var golpetea := func(a: float) -> Array:
				return [["hoja", Vector3(0, a, 0), 0.0, 1], ["llamador", Vector3(a * 1.6, 0, 0), 0.0, 3], ["picaporte", Vector3(0, 0, a), 0.0, 2], ["farolito", Vector3(a, 0, a), 0.2, 1]]
			return {
				"idle": [3.2, golpetea.call(7.0) + [["marco", Vector3(0, 0, 1.5), 0.0, 1], ["oscuridad", "e", 0.05, 0.0, 1]]],
				"walk": [1.0, golpetea.call(12.0) + [["pata_i0", Vector3(12, 0, 12), 0.0, 1], ["pata_d0", Vector3(12, 0, 12), 0.5, 1], ["cana_i0", Vector3(0, 0, -9), 0.2, 1], ["cana_d0", Vector3(0, 0, -9), 0.7, 1], ["marco", Vector3(0, 6, 6), 0.0, 1], ["marco", "p", Vector3(0, 0.05, 0), 0.0, 2], ["felpudo", Vector3(14, 0, 0), 0.0, 2]]],
				"run": [0.5, golpetea.call(24.0) + [["pata_i0", Vector3(24, 0, 14), 0.0, 1], ["pata_d0", Vector3(24, 0, 14), 0.5, 1], ["marco", Vector3(-6, 9, 8), 0.0, 1], ["marco", "p", Vector3(0, 0.1, 0), 0.0, 2], ["felpudo", Vector3(28, 0, 0), 0.0, 2]]],
			}
		&"llave_sin_puerta": # a los saltos sobre el pie, y gira en el aire por si ahí hubiera cerradura
			var prueba := func(a: float) -> Array:
				return Salon._par("brazo_*", Vector3(a, 0, a * 1.4), 0.0, 1, 0.5) + Salon._par("antebrazo_*", Vector3(a, 0, 0), 0.2, 1, 0.5) + Salon._par("ceja_*", Vector3(0, 0, a * 0.6), 0.0, 2) + [["etiqueta", Vector3(a, 0, a * 1.5), 0.2, 2]]
			return {
				"idle": [2.2, prueba.call(10.0) + [["cana_baja", Vector3(0, 24, 0), 0.0, 1], ["cabeza", Vector3(6, -18, 5), 0.0, 1]]],
				"walk": [0.72, prueba.call(16.0) + [["pie", "p", Vector3(0, 0.24, 0), 0.0, 1], ["pie", Vector3(6, 22, 4), 0.0, 1], ["cana_alta", Vector3(7, 0, 0), 0.3, 1]]],
				"run": [0.4, prueba.call(28.0) + [["pie", "p", Vector3(0, 0.42, 0), 0.0, 1], ["pie", Vector3(12, 40, 6), 0.0, 1], ["cana_alta", Vector3(11, 0, 0), 0.3, 1], ["cabeza", Vector3(9, 0, 0), 0.5, 1]]],
			}
		&"torta_repartida": # pasitos de tenedor sin derramar la crema; la llama siempre para el otro lado
			var flamea := func(a: float) -> Array:
				return [["llama", Vector3(a * 2.0, 0, a), 0.0, 3], ["llama", "e", 0.3, 0.0, 2], ["vela", Vector3(a * 0.4, 0, a * 0.4), 0.2, 1]] + _onda("guinda_%d", 7, Vector3(0, a, 0), 0.14)
			return {
				"idle": [2.4, flamea.call(9.0) + [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1], ["miga", Vector3(0, 20, 0), 0.0, 1], ["pala", Vector3(10, 0, 0), 0.0, 1]]],
				"walk": [0.6, flamea.call(12.0) + _pasos(3, Vector3(18, 0, 4)) + [["cuerpo", Vector3(1.5, 0, 2.5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]] + _onda("porcion_%d", 7, Vector3(2, 0, 0), 0.14)],
				"run": [0.32, flamea.call(24.0) + _pasos(3, Vector3(30, 0, 5)) + [["cuerpo", Vector3(3, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2]] + _onda("porcion_%d", 7, Vector3(5, 0, 0), 0.14)],
			}
		&"metro_plegable": # se pliega y se estira: avanza de a medio metro, siempre medio metro
			var mide := func(a: float) -> Array:
				return [["tramo_1", Vector3(0, a, 0), 0.0, 1], ["tramo_2", Vector3(0, -a * 2.0, 0), 0.0, 1], ["tramo_3", Vector3(0, a, 0), 0.0, 1], ["lengua", Vector3(a * 0.4, a * 0.6, 0), 0.0, 3], ["mandibula", Vector3(-8, 0, 0), 0.0, 2]]
			return {
				"idle": [2.6, mide.call(5.0) + [["tramo_4", Vector3(6, 0, 0), 0.0, 1], ["tramo_5", Vector3(-8, 8, 0), 0.0, 1], ["cabeza", Vector3(0, 14, 6), 0.2, 1]]],
				"walk": [0.9, mide.call(20.0) + [["tramo_4", Vector3(8, 0, 0), 0.25, 1], ["cabeza", Vector3(8, 0, 0), 0.5, 1], ["cola", Vector3(0, 20, 0), 0.0, 1]]],
				"run": [0.44, mide.call(30.0) + [["tramo_3", Vector3(-10, 0, 0), 0.0, 1], ["tramo_4", Vector3(12, 0, 0), 0.25, 1], ["cabeza", Vector3(12, 0, 0), 0.5, 1], ["cola", Vector3(0, 34, 0), 0.0, 1]]],
			}
		&"balanza_zancuda": # zancada larga y los platillos discutiendo cuál pesa más
			var pesa := func(a: float) -> Array:
				return [["cruz", Vector3(0, 0, a), 0.0, 1], ["aguja", Vector3(0, 0, -a * 2.0), 0.1, 1]] + Salon._par("tirante_*", Vector3(a * 0.6, 0, 0), 0.0, 1, 0.5) + [["platillo_d", Vector3(0, 0, -a), 0.0, 1], ["platillo_i", Vector3(0, 0, -a), 0.0, 1]]
			return {
				"idle": [3.4, pesa.call(9.0) + [["cabeza", Vector3(8, 24, 0), 0.0, 1], ["pico", Vector3(4, 0, 0), 0.0, 3], ["cola", Vector3(8, 0, 0), 0.0, 2]]],
				"walk": [1.2, pesa.call(13.0) + _pasos(1, Vector3(24, 0, 0)) + Salon._par("cana_*0", Vector3(-18, 0, 0), 0.25, 1, 0.5) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cabeza", "p", Vector3(0, 0, 0.08), 0.0, 2]]],
				"run": [0.58, pesa.call(20.0) + _pasos(1, Vector3(38, 0, 0)) + Salon._par("cana_*0", Vector3(-30, 0, 0), 0.25, 1, 0.5) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cuerpo", Vector3(-6, 0, 3), 0.0, 1], ["cabeza", "p", Vector3(0, 0, 0.12), 0.0, 2]]],
			}
		&"carreta_coja": # una rueda rueda y la pata de palo renquea: tranco, giro, tranco, giro
			var cruje := func(a: float) -> Array:
				return [["toldo_alto", Vector3(0, 0, a), 0.0, 1], ["jiron", Vector3(0, 0, a * 3.0), 0.2, 1], ["farol", Vector3(a * 2.0, 0, a * 2.0), 0.1, 2], ["dentadura", "p", Vector3(0, -0.02, 0), 0.0, 3], ["lanza", Vector3(a * 0.5, a, 0), 0.0, 1]]
			return {
				"idle": [3.0, cruje.call(3.0) + [["caja", Vector3(1, 0, 2), 0.0, 1], ["rueda", Vector3(6, 0, 0), 0.0, 1]]],
				"walk": [1.1, cruje.call(6.0) + [["rueda", Vector3(70, 0, 0), 0.0, 1], ["pata_i0", Vector3(26, 0, 0), 0.0, 1], ["cana_i0", Vector3(-16, 0, 0), 0.3, 1], ["caja", Vector3(2, 4, 6), 0.25, 1], ["caja", "p", Vector3(0, 0.05, 0), 0.0, 1]]],
				"run": [0.5, cruje.call(11.0) + [["rueda", Vector3(85, 0, 0), 0.0, 1], ["pata_i0", Vector3(42, 0, 0), 0.0, 1], ["cana_i0", Vector3(-28, 0, 0), 0.3, 1], ["caja", Vector3(4, 7, 9), 0.25, 1], ["caja", "p", Vector3(0, 0.12, 0), 0.0, 1]]],
			}
		&"escalera_huerfana": # abre y cierra el compás; el balde, siempre derecho
			var lleva := func(a: float) -> Array:
				return [["balde", Vector3(a, 0, a), 0.2, 1], ["asa", Vector3(a * 3.0, 0, 0), 0.0, 2], ["brocha", Vector3(0, 0, a * 2.0), 0.0, 2], ["trapo", Vector3(a * 1.6, 0, a), 0.1, 1]]
			return {
				"idle": [2.8, lleva.call(3.0) + [["tope", Vector3(0, 5, 0), 0.0, 1], ["hoja_1", Vector3(2, 0, 0), 0.0, 1]]],
				"walk": [1.2, lleva.call(6.0) + [["hoja_0", Vector3(11, 0, 0), 0.0, 1], ["hoja_1", Vector3(-11, 0, 0), 0.0, 1], ["tope", "p", Vector3(0, 0.05, 0), 0.0, 2], ["tope", Vector3(0, 5, 3), 0.0, 1]]],
				"run": [0.56, lleva.call(12.0) + [["hoja_0", Vector3(19, 0, 0), 0.0, 1], ["hoja_1", Vector3(-19, 0, 0), 0.0, 1], ["tope", "p", Vector3(0, 0.14, 0), 0.0, 2], ["tope", Vector3(-4, 8, 6), 0.0, 1]]],
			}
		&"ciempies_tablones": # los tablones suben y bajan como si alguien estuviera cruzando
			var cruza := func(a: float) -> Array:
				return _onda("anillo_%d", 7, Vector3(a, a * 0.8, 0), 0.16) + Salon._fila("poste_*", 4, Vector3(0, 0, a * 1.5), 0.2) + Salon._par("antena_*", Vector3(a * 2.0, a, 0), 0.0, 2, 0.3)
			return {
				"idle": [2.6, cruza.call(2.0) + Salon._par("mandibula_*", Vector3(0, 12, 0), 0.0, 2) + [["cabeza", Vector3(4, 14, 0), 0.0, 1], ["cartel", Vector3(6, 0, 4), 0.0, 2]]],
				"walk": [1.0, cruza.call(3.5) + Salon._fila("pata_*", 7, Vector3(16, 0, 8), 0.14) + Salon._fila("cana_*", 7, Vector3(0, 0, 9), 0.14)],
				"run": [0.5, cruza.call(5.0) + Salon._fila("pata_*", 7, Vector3(28, 0, 10), 0.14) + Salon._fila("cana_*", 7, Vector3(0, 0, 12), 0.14) + [["cartel", Vector3(18, 0, 10), 0.0, 2]]],
			}
		&"mojon_caminante": # se fija si lo miran, da cuatro pasitos y se hace el plantado
			return {
				"idle": [4.0, [["cara", Vector3(0, 10, 0), 0.0, 1], ["ojo_i", "p", Vector3(0.02, 0, 0), 0.0, 1], ["ojo_d", "p", Vector3(0.02, 0, 0), 0.0, 1], ["parpado_i", "p", Vector3(0, -0.02, 0), 0.0, 2], ["parpado_d", "p", Vector3(0, -0.02, 0), 0.0, 2], ["raya", "e", 0.2, 0.0, 1]]],
				"walk": [0.62, _pasos(2, Vector3(24, 0, 4)) + Salon._canas(2, Vector3(10, 0, 0)) + [["cuerpo", Vector3(0, 0, 7), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["tronco", Vector3(4, 0, -4), 0.1, 1]] + Salon._par("brazo_*", Vector3(20, 0, 6), 0.0, 1, 0.5)],
				"run": [0.32, _pasos(2, Vector3(38, 0, 6)) + Salon._canas(2, Vector3(16, 0, 0)) + [["cuerpo", Vector3(-6, 0, 11), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cabeza", Vector3(8, 0, 0), 0.2, 2]] + Salon._par("brazo_*", Vector3(44, 0, 10), 0.0, 1, 0.5)],
			}
		&"alambrado_errante": # primero el poste del medio, después los dos de la punta: así se corre un lindero sin que se note
			var vibra := func(a: float) -> Array:
				return Salon._fila("hilo_*", 4, Vector3(0, a * 0.6, a), 0.2) + [["trapo", Vector3(a * 6.0, 0, a * 2.0), 0.0, 1], ["cartel", Vector3(0, 0, a * 1.5), 0.0, 1]]
			return {
				"idle": [2.4, vibra.call(1.5) + Salon._par("poste_*", Vector3(3, 0, 2), 0.0, 1, 0.5)],
				"walk": [1.1, vibra.call(2.5) + [["poste_1", "p", Vector3(0, 0.05, 0.05), 0.0, 1], ["raiz_10", Vector3(26, 0, 0), 0.0, 1], ["raiz_11", Vector3(26, 0, 0), 0.5, 1]] + Salon._par("poste_*", Vector3(12, 0, 0), 0.5) + Salon._par("raiz_*0", Vector3(22, 0, 0), 0.5) + Salon._par("raiz_*1", Vector3(22, 0, 0), 0.0)],
				"run": [0.52, vibra.call(4.5) + [["poste_1", "p", Vector3(0, 0.12, 0.08), 0.0, 1], ["raiz_10", Vector3(40, 0, 0), 0.0, 1], ["raiz_11", Vector3(40, 0, 0), 0.5, 1]] + Salon._par("poste_*", Vector3(18, 0, 4), 0.5) + Salon._par("raiz_*0", Vector3(36, 0, 0), 0.5) + Salon._par("raiz_*1", Vector3(36, 0, 0), 0.0)],
			}
		&"grulla_escritura": # aletea en seco, con dobleces: la punta del ala siempre llega tarde
			var aletea := func(a: float) -> Array:
				return Salon._par("ala_*", Vector3(0, 0, a), 0.0) + Salon._par("punta_*", Vector3(0, 0, a * 0.9), 0.82) + Salon._par("cinta_*", Vector3(a * 0.4, a * 0.4, 0), 0.2, 2) + [["cola_0", Vector3(a * 0.4, 0, 0), 0.3, 1], ["cola_1", Vector3(a * 0.6, 0, 0), 0.4, 1]]
			return {
				"idle": [1.6, aletea.call(16.0) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.25, 1], ["cuello_0", Vector3(6, 0, 0), 0.0, 1], ["cabeza", Vector3(6, 0, 12), 0.1, 1]]],
				"walk": [0.9, aletea.call(28.0) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.25, 1], ["cuerpo", Vector3(5, 0, 0), 0.0, 1], ["cuello_0", Vector3(9, 0, 0), 0.5, 1]]],
				"run": [0.46, aletea.call(38.0) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.25, 1], ["cuerpo", Vector3(-6, 0, 6), 0.0, 1], ["cuello_0", Vector3(-12, 0, 0), 0.5, 1]]],
			}
		&"colchon_dividido": # se dobla, se estira, se dobla: oruga de dos plazas, y respira dormido
			var ronca := func(a: float) -> Array:
				return [["almohada", "e", a * 0.02, 0.0, 1], ["boca", "e", 0.5, 0.0, 1], ["gorro", Vector3(a, 0, a), 0.2, 1], ["resorte_0", Vector3(a, 0, a), 0.0, 3], ["resorte_1", Vector3(a, 0, a), 0.4, 3], ["frazada", Vector3(a * 0.3, 0, 0), 0.0, 1]]
			return {
				"idle": [3.6, ronca.call(6.0) + [["medio_0", "e", 0.05, 0.0, 1], ["medio_1", "e", 0.05, 0.5, 1], ["cabeza", Vector3(0, 0, 9), 0.0, 1]]],
				"walk": [1.2, ronca.call(9.0) + [["medio_0", Vector3(-15, 0, 0), 0.0, 1], ["medio_1", Vector3(15, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cabeza", Vector3(12, 0, 0), 0.5, 1]]],
				"run": [0.56, ronca.call(16.0) + [["medio_0", Vector3(-22, 0, 0), 0.0, 1], ["medio_1", Vector3(22, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.26, 0), 0.0, 1], ["cuerpo", Vector3(8, 0, 0), 0.25, 1]]],
			}
		&"buey_yugo": # tranco lento y torcido: el yugo pesa del lado del que no está
			var rumia := func(a: float) -> Array:
				return [["hocico", Vector3(a * 0.5, 0, a), 0.0, 2], ["papada", Vector3(0, 0, a * 2.0), 0.1, 1], ["cola_0", Vector3(0, 0, a * 3.0), 0.0, 1], ["cola_1", Vector3(0, 0, a * 4.0), 0.2, 1], ["cencerro", Vector3(a * 4.0, 0, a * 3.0), 0.1, 2], ["gamella", Vector3(a * 1.5, 0, 0), 0.0, 1]] + Salon._par("oreja_*", Vector3(0, 0, a * 2.0), 0.0, 3)
			return {
				"idle": [3.4, rumia.call(4.0) + [["cuello", Vector3(4, 0, 0), 0.0, 1], ["cabeza", Vector3(0, 0, 10), 0.2, 1], ["cuerpo", "e", 0.03, 0.0, 1]]],
				"walk": [1.5, rumia.call(5.0) + _pasos(2, Vector3(18, 0, 0)) + Salon._canas(2, Vector3(-14, 0, 0)) + [["cuerpo", Vector3(1, 2, 4), 0.0, 1], ["cuello", Vector3(6, 0, 0), 0.0, 2], ["yugo", Vector3(0, 0, 4), 0.2, 1]]],
				"run": [0.62, rumia.call(8.0) + Salon._par("pata_*0", Vector3(32, 0, 0), 0.0) + Salon._par("pata_*1", Vector3(32, 0, 0), 0.45) + Salon._par("cana_*0", Vector3(-22, 0, 0), 0.25) + Salon._par("cana_*1", Vector3(-22, 0, 0), 0.7) + [["cuerpo", Vector3(6, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuello", Vector3(-10, 0, 0), 0.3, 1], ["yugo", Vector3(0, 0, 8), 0.2, 1]]],
			}
		&"hormiga_mudanza": # rápida y prolija de abajo; de arriba, todo se está por caer
			var carga := func(a: float) -> Array:
				return [["albarda", Vector3(a * 0.5, 0, a), 0.0, 1], ["silla", Vector3(a * 0.6, 0, -a), 0.1, 1], ["velador", Vector3(a, 0, a * 2.0), 0.2, 1], ["pantalla", Vector3(a, 0, a * 1.5), 0.3, 1]] + Salon._par("antena_*", Vector3(a * 3.0, a, 0), 0.0, 2, 0.3) + Salon._par("antenilla_*", Vector3(a * 3.0, 0, 0), 0.2, 2, 0.3)
			return {
				"idle": [2.2, carga.call(3.0) + Salon._par("mandibula_*", Vector3(0, 14, 0), 0.0, 2) + [["abdomen", Vector3(4, 0, 0), 0.0, 1], ["cabeza", Vector3(6, 14, 0), 0.0, 1]]],
				"walk": [0.6, carga.call(5.0) + _pasos(3, Vector3(0, 20, 6)) + Salon._canas(3, Vector3(0, 0, 9)) + [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2], ["abdomen", Vector3(3, 4, 0), 0.0, 1]]],
				"run": [0.3, carga.call(9.0) + _pasos(3, Vector3(0, 30, 9)) + Salon._canas(3, Vector3(0, 0, 13)) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["abdomen", Vector3(8, 6, 0), 0.0, 1]]],
			}
		&"guante_zurdo": # tamborilea: índice, medio, anular, meñique
			var tamborilea := func(a: float) -> Array:
				return [["pata_i0", Vector3(a, 0, 0), 0.0, 1], ["pata_i1", Vector3(a, 0, 0), 0.25, 1], ["pata_d1", Vector3(a, 0, 0), 0.5, 1], ["pata_d0", Vector3(a, 0, 0), 0.75, 1], ["cana_i0", Vector3(-a * 0.7, 0, 0), 0.2, 1], ["cana_i1", Vector3(-a * 0.7, 0, 0), 0.45, 1], ["cana_d1", Vector3(-a * 0.7, 0, 0), 0.7, 1], ["cana_d0", Vector3(-a * 0.7, 0, 0), 0.95, 1]]
			return {
				"idle": [1.8, tamborilea.call(9.0) + [["muneca", Vector3(6, 8, 0), 0.0, 1], ["pulgar", Vector3(0, 0, 14), 0.0, 1], ["etiqueta", Vector3(12, 0, 6), 0.0, 1]]],
				"walk": [0.9, tamborilea.call(24.0) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["muneca", Vector3(8, 0, 6), 0.2, 1], ["pulgar", Vector3(20, 0, 0), 0.0, 1], ["etiqueta", Vector3(20, 0, 10), 0.1, 1]]],
				"run": [0.46, tamborilea.call(36.0) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(5, 0, 5), 0.0, 1], ["muneca", Vector3(16, 0, 0), 0.2, 1], ["pulgar", Vector3(30, 0, 10), 0.0, 1], ["etiqueta", Vector3(36, 0, 14), 0.1, 1]]],
			}
		&"perro_tironeado": # cada mitad tira para su casa; el fuelle se estira y afloja
			var tira := func(a: float) -> Array:
				return [["pecho_0", "p", Vector3(0, 0, a * 0.01), 0.0, 1], ["pecho_1", "p", Vector3(0, 0, -a * 0.01), 0.0, 1], ["lengua_0", Vector3(a * 2.0, 0, 0), 0.0, 3], ["lengua_1", Vector3(a * 2.0, 0, 0), 0.4, 3], ["oreja_0i", Vector3(a, 0, a * 2.0), 0.0, 1], ["oreja_0d", Vector3(a, 0, -a * 2.0), 0.0, 1], ["oreja_1i", Vector3(a, 0, a * 2.0), 0.5, 1], ["oreja_1d", Vector3(a, 0, -a * 2.0), 0.5, 1]] + _onda("fuelle_%d", 5, Vector3(0, 0, a), 0.1)
			return {
				"idle": [1.8, tira.call(5.0) + [["cuello_0", Vector3(6, 10, 0), 0.0, 1], ["cuello_1", Vector3(6, 10, 0), 0.5, 1], ["cabeza_1", Vector3(0, 0, 14), 0.2, 1]]],
				"walk": [0.8, tira.call(8.0) + _pasos(2, Vector3(24, 0, 0)) + Salon._canas(2, Vector3(12, 0, 0)) + [["medio", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuello_1", Vector3(12, 0, 0), 0.0, 2]]],
				"run": [0.42, tira.call(12.0) + Salon._par("pata_*0", Vector3(38, 0, 0), 0.0) + Salon._par("pata_*1", Vector3(38, 0, 0), 0.5) + Salon._par("cana_*0", Vector3(20, 0, 0), 0.25) + Salon._par("cana_*1", Vector3(20, 0, 0), 0.75) + [["medio", "p", Vector3(0, 0.12, 0), 0.0, 2], ["medio", Vector3(7, 0, 0), 0.0, 1]]],
			}
		&"caballo_carretilla": # dos patas al paso, una rueda atrás, y todo el orgullo en el cuello
			var relincha := func(a: float) -> Array:
				return _onda("crin_%d", 4, Vector3(0, 0, a * 1.5), 0.12) + Salon._par("oreja_*", Vector3(a, 0, a), 0.0, 2, 0.3) + [["mandibula", Vector3(-a * 0.6, 0, 0), 0.0, 2], ["cola", Vector3(0, 0, a * 2.0), 0.0, 1], ["carga", Vector3(0, 0, a * 0.3), 0.1, 2]]
			return {
				"idle": [3.0, relincha.call(6.0) + [["cuello", Vector3(6, 0, 0), 0.0, 1], ["cabeza", Vector3(6, 0, 8), 0.2, 1], ["pata_d0", Vector3(8, 0, 0), 0.0, 1], ["cana_d0", Vector3(-10, 0, 0), 0.0, 1]]],
				"walk": [1.0, relincha.call(8.0) + _pasos(1, Vector3(26, 0, 0)) + Salon._par("cana_*0", Vector3(-20, 0, 0), 0.25, 1, 0.5) + [["rueda", Vector3(70, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuello", Vector3(9, 0, 0), 0.0, 2]]],
				"run": [0.48, relincha.call(14.0) + _pasos(1, Vector3(44, 0, 0)) + Salon._par("cana_*0", Vector3(-34, 0, 0), 0.25, 1, 0.5) + [["rueda", Vector3(85, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(3, 0, 3), 0.0, 1], ["cuello", Vector3(14, 0, 0), 0.1, 2]]],
			}
		&"murcielago_paraguas": # se abre de golpe, cae despacio, se abre de golpe
			var abre := func(a: float) -> Array:
				return Salon._par("ala_*", Vector3(0, 0, a), 0.0) + Salon._par("punta_*", Vector3(0, 0, a * 0.8), 0.85) + Salon._fila("gajo_*", 3, Vector3(a * 0.5, 0, 0), 0.12) + Salon._par("vela_*", Vector3(a * 0.6, 0, 0), 0.3) + Salon._par("oreja_*", Vector3(0, 0, a * 0.3), 0.0, 3)
			return {
				"idle": [1.4, abre.call(18.0) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.25, 1], ["cabeza", Vector3(0, 22, 0), 0.0, 1], ["baston", Vector3(8, 0, 4), 0.2, 1]]],
				"walk": [0.8, abre.call(28.0) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.25, 1], ["cuerpo", Vector3(-6, 0, 5), 0.0, 1], ["baston", Vector3(14, 0, 0), 0.2, 1]]],
				"run": [0.4, abre.call(40.0) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.25, 1], ["cuerpo", Vector3(-14, 0, 9), 0.0, 1], ["baston", Vector3(26, 0, 0), 0.2, 1]]],
			}
		&"gallina_inventario": # cabeza, pata, cabeza, pata; las cuentas corren solas por el alambre
			var cuenta := func(a: float) -> Array:
				return [["cuentas_0", "p", Vector3(a * 0.012, 0, 0), 0.0, 1], ["cuentas_1", "p", Vector3(a * 0.012, 0, 0), 0.3, 2], ["cuentas_2", "p", Vector3(a * 0.012, 0, 0), 0.6, 1], ["barbilla_i", Vector3(a * 2.0, 0, 0), 0.0, 2], ["barbilla_d", Vector3(a * 2.0, 0, 0), 0.0, 2]] + _onda("cola_%d", 5, Vector3(a, 0, 0), 0.1)
			return {
				"idle": [1.6, cuenta.call(8.0) + [["cuello", Vector3(8, 0, 0), 0.0, 2], ["cabeza", Vector3(0, 30, 0), 0.0, 1], ["mandibula", Vector3(12, 0, 0), 0.0, 3]] + Salon._par("ala_*", Vector3(0, 0, 6), 0.0)],
				"walk": [0.7, cuenta.call(10.0) + _pasos(1, Vector3(28, 0, 0)) + Salon._par("cana_*0", Vector3(-20, 0, 0), 0.25, 1, 0.5) + [["cuello", "p", Vector3(0, 0, 0.09), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.34, cuenta.call(16.0) + _pasos(1, Vector3(44, 0, 0)) + Salon._par("cana_*0", Vector3(-30, 0, 0), 0.25, 1, 0.5) + Salon._par("ala_*", Vector3(0, 0, 40), 0.0, 2) + [["cuello", "p", Vector3(0, 0, 0.12), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 6), 0.0, 1]]],
			}
	return {}


# --- Golpes ---

## Tiempos en segundos: el segundo cuadro largo cae justo con el "windup" del .tres, que es cuando sale el daño (mitad.gd).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "cuerpo"
	match id:
		&"media_armadura": # estocada apoyada en la muleta / clava la espada y extiende el brazo que no tiene
			hit = "torso"
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, {"torso": Vector3(10, 34, 0), "brazo": Vector3(-50, 0, 10), "antebrazo": Vector3(40, 0, 0), "muslo": Vector3(-10, 0, 0)}], [0.5, {"torso": Vector3(-20, -30, 0), "brazo": Vector3(60, 0, -10), "antebrazo": Vector3(-44, 0, 0), "espada": Vector3(-20, 0, 0), "p:cadera": Vector3(0, -0.05, -0.3), "muslo": Vector3(24, 0, 0), "muleta": Vector3(-26, 0, 0)}], [1.0, {"torso": Vector3(-14, -20, 6), "brazo": Vector3(50, 0, -10), "antebrazo": Vector3(-40, 0, 0), "p:cadera": Vector3(0, -0.04, -0.25), "muslo": Vector3(20, 0, 0), "muleta": Vector3(-22, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.6, {"brazo": Vector3(100, 0, 0), "antebrazo": Vector3(20, 0, 0), "torso": Vector3(8, 0, 0), "visera": Vector3(-30, 0, 0)}], [0.9, {"brazo": Vector3(40, 0, 0), "antebrazo": Vector3(-20, 0, 0), "espada": Vector3(-70, 0, 0), "torso": Vector3(-12, 0, -8)}], [1.6, {"torso": Vector3(-4, 40, -10), "brazo": Vector3(40, 0, 30), "cabeza": Vector3(0, 40, 0)}], [2.3, {"torso": Vector3(-16, -30, 0), "brazo": Vector3(70, 0, 0), "p:cadera": Vector3(0, 0, -0.2), "muslo": Vector3(16, 0, 0)}], [3.4, {}]]]
		&"puerta_sin_llave": # un portazo con toda la hoja / se planta, tres golpes de llamador y cierra
			hit = "marco"
			o["attack_a"] = [1.8, [[0.0, {}], [0.4, {"hoja": Vector3(0, -70, 0), "marco": Vector3(0, 26, 0), "oscuridad": Vector3(0, 0, 0)}], [0.55, {"hoja": Vector3(0, 30, 0), "marco": Vector3(-6, -24, 0), "llamador": Vector3(60, 0, 0), "p:marco": Vector3(0, 0, -0.1)}], [0.95, {"hoja": Vector3(0, -40, 0), "marco": Vector3(0, -10, 0)}], [1.8, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.6, {"p:marco": Vector3(0, 0.12, 0), "hoja": Vector3(0, -80, 0), "marco": Vector3(6, 0, 0), "pata_i0": Vector3(0, 0, -16), "pata_d0": Vector3(0, 0, 16)}], [0.9, {"p:marco": Vector3(0, -0.02, 0), "llamador": Vector3(50, 0, 0), "hoja": Vector3(0, -84, 0)}], [1.5, {"hoja": Vector3(0, 10, 0), "llamador": Vector3(-20, 0, 0), "marco": Vector3(-4, 0, 0)}], [1.9, {"hoja": Vector3(0, -70, 0)}], [2.3, {"hoja": Vector3(0, 12, 0), "llamador": Vector3(40, 0, 0), "marco": Vector3(-4, 0, 3)}], [2.7, {"hoja": Vector3(0, -80, 0)}], [3.1, {"hoja": Vector3(0, 16, 0), "marco": Vector3(-8, 0, 0), "e:oscuridad": Vector3(1.1, 1.1, 1.0)}], [4.0, {}]]]
		&"llave_sin_puerta": # se acuesta y gira de a cuarto de vuelta / se clava de punta en el suelo, prueba y abre
			hit = "pie"
			o["attack_a"] = [1.9, [[0.0, {}], [0.3, Salon._am({"p:pie": Vector3(0, 0.3, 0), "cana_baja": Vector3(-20, 0, 0), "brazo_*": Vector3(0, 0, 50)})], [0.45, {"cana_baja": Vector3(-34, 45, 0), "p:pie": Vector3(0, 0, 0)}], [0.75, {"cana_baja": Vector3(-34, 90, 0)}], [1.05, {"cana_baja": Vector3(-34, 180, 0)}], [1.35, {"cana_baja": Vector3(-34, 270, 0)}], [1.9, {"cana_baja": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.7, Salon._am({"p:pie": Vector3(0, 0.7, 0), "cabeza": Vector3(-14, 0, 0), "brazo_*": Vector3(120, 0, 0)})], [1.0, Salon._am({"p:pie": Vector3(0, -0.12, 0), "cabeza": Vector3(16, 0, 0), "brazo_*": Vector3(20, 0, 60)})], [1.6, {"p:pie": Vector3(0, -0.12, 0), "cana_alta": Vector3(0, 80, 0), "etiqueta": Vector3(0, 0, 40)}], [2.2, {"p:pie": Vector3(0, -0.12, 0), "cana_alta": Vector3(0, -30, 0)}], [2.5, Salon._am({"p:pie": Vector3(0, 0.3, 0), "brazo_*": Vector3(0, 0, 90), "ceja_*": Vector3(0, 0, 30)})], [3.6, {}]]]
		&"torta_repartida": # muerde con el hueco / baja la pala y reparte de a dos
			o["attack_a"] = [1.5, [[0.0, {}], [0.36, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0.16), "porcion_0": Vector3(0, 12, 0), "porcion_6": Vector3(0, -12, 0)}], [0.5, {"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.34), "porcion_0": Vector3(0, -16, 0), "porcion_6": Vector3(0, 16, 0)}], [0.85, {"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.2)}], [1.5, {}]]]
			o["attack_b"] = [4.2, [[0.0, {}], [0.7, {"pala": Vector3(60, 0, 0), "p:pala": Vector3(-0.2, 0.3, 0), "e:llama": Vector3(1.8, 2.2, 1.8)}], [1.0, {"pala": Vector3(-60, 0, 0), "cuerpo": Vector3(0, 0, 6), "p:porcion_0": Vector3(0, 0.12, 0), "p:porcion_4": Vector3(0, 0.12, 0)}], [1.7, {"cuerpo": Vector3(0, 60, -6), "p:porcion_1": Vector3(0, 0.12, 0), "p:porcion_5": Vector3(0, 0.12, 0)}], [2.4, {"cuerpo": Vector3(0, 130, 6), "p:porcion_2": Vector3(0, 0.12, 0), "p:porcion_6": Vector3(0, 0.12, 0)}], [3.1, {"cuerpo": Vector3(0, 60, 0), "pala": Vector3(30, 0, 0)}], [4.2, {}]]]
		&"metro_plegable": # tres tramos, tres quiebres / saca la lengua, mide, vuelve a medir
			hit = "tramo_3"
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, {"tramo_3": Vector3(10, 30, 0), "tramo_4": Vector3(30, 0, 0), "tramo_5": Vector3(-50, 0, 0)}], [0.5, {"tramo_3": Vector3(-30, -30, 0), "tramo_4": Vector3(-24, 0, 0), "tramo_5": Vector3(26, 0, 0), "mandibula": Vector3(-20, 0, 0)}], [0.75, {"tramo_3": Vector3(-34, 24, 0), "tramo_4": Vector3(-18, 0, 0), "tramo_5": Vector3(20, 0, 0)}], [1.0, {"tramo_3": Vector3(-36, -20, 0), "tramo_4": Vector3(-20, 0, 0), "tramo_5": Vector3(28, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.6, {"tramo_4": Vector3(20, 0, 0), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(-26, 0, 0), "e:lengua": Vector3(1, 1, 1.8)}], [0.9, {"tramo_3": Vector3(-16, 0, 0), "cabeza": Vector3(-10, 0, 0), "e:lengua": Vector3(1.4, 1, 3.2), "mandibula": Vector3(-30, 0, 0)}], [1.8, {"tramo_3": Vector3(0, 60, 0), "cabeza": Vector3(0, 30, 0), "e:lengua": Vector3(1.2, 1, 2.0)}], [2.4, {"tramo_3": Vector3(-20, -40, 0), "e:lengua": Vector3(1.4, 1, 3.2), "mandibula": Vector3(-30, 0, 0)}], [3.6, {}]]]
		&"balanza_zancuda": # un platillazo por lado / carga uno, carga el otro, y los iguala de un golpe
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, {"cruz": Vector3(0, 0, -30), "cuerpo": Vector3(0, 0, -8), "platillo_d": Vector3(0, 0, 26)}], [0.5, {"cruz": Vector3(0, 0, 34), "cuerpo": Vector3(-8, 0, 8), "platillo_i": Vector3(0, 0, -20)}], [0.9, {"cruz": Vector3(0, 0, 30), "cuerpo": Vector3(-6, 0, 6)}], [1.05, {"cruz": Vector3(0, 0, -34), "cuerpo": Vector3(-8, 0, -8), "platillo_d": Vector3(0, 0, 20)}], [1.7, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.65, {"cruz": Vector3(0, 0, 26), "cabeza": Vector3(-10, 40, 0), "p:cuerpo": Vector3(0, -0.06, 0)}], [0.95, {"cruz": Vector3(0, 0, 36), "aguja": Vector3(0, 0, -60), "cabeza": Vector3(10, 30, 0)}], [1.9, {"cruz": Vector3(0, 0, -36), "aguja": Vector3(0, 0, 60), "cabeza": Vector3(10, -30, 0)}], [2.6, {"cruz": Vector3(0, 0, -30), "aguja": Vector3(0, 0, 40)}], [2.9, {"cruz": Vector3(0, 0, 0), "cuerpo": Vector3(-10, 0, 0), "pico": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0)}], [4.0, {}]]]
		&"carreta_coja": # carga torcida para el lado de la pata / levanta la rueda, la suelta y la espera de vuelta
			hit = "caja"
			o["attack_a"] = [1.9, [[0.0, {}], [0.45, {"caja": Vector3(8, 10, 0), "p:caja": Vector3(0, 0.04, 0.24), "lanza": Vector3(20, 0, 0), "rueda": Vector3(-40, 0, 0)}], [0.6, {"caja": Vector3(-6, -6, -6), "p:caja": Vector3(0, 0.03, -0.3), "lanza": Vector3(-10, 0, 0), "rueda": Vector3(70, 0, 0), "pata_i0": Vector3(36, 0, 0)}], [1.0, {"caja": Vector3(-3, -24, 4), "p:caja": Vector3(0.1, 0.02, -0.3), "rueda": Vector3(140, 0, 0), "pata_i0": Vector3(-20, 0, 0)}], [1.9, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.6, {"caja": Vector3(0, 0, 20), "p:caja": Vector3(0, 0.1, 0), "rueda": Vector3(90, 0, 0)}], [0.9, {"caja": Vector3(0, 0, -10), "p:rueda": Vector3(0.5, 0.1, -0.2), "rueda": Vector3(200, 0, 0), "toldo_alto": Vector3(0, 0, 20)}], [1.8, {"caja": Vector3(-6, 0, -14), "p:rueda": Vector3(0.2, 0.0, 0), "rueda": Vector3(300, 0, 0), "lanza": Vector3(16, 0, 0)}], [2.5, {"caja": Vector3(-8, 0, 0), "p:caja": Vector3(0, 0, -0.3), "rueda": Vector3(400, 0, 0), "lanza": Vector3(-10, 0, 0)}], [3.6, {"rueda": Vector3(360, 0, 0)}]]]
		&"escalera_huerfana": # se tira peldaño por peldaño / abre las dos hojas en cruz y las deja caer
			hit = "tope"
			o["attack_a"] = [1.8, [[0.0, {}], [0.4, {"hoja_0": Vector3(-14, 0, 0), "hoja_1": Vector3(14, 0, 0), "p:tope": Vector3(0, 0.05, 0.1), "balde": Vector3(16, 0, 0)}], [0.55, {"hoja_0": Vector3(40, 0, 0), "tope": Vector3(-14, 0, 0), "p:tope": Vector3(0, -0.02, -0.25), "balde": Vector3(-20, 0, 0)}], [1.05, {"hoja_0": Vector3(30, 0, 0), "tope": Vector3(-10, 0, 0), "p:tope": Vector3(0, -0.01, -0.2), "brocha": Vector3(0, 0, -30)}], [1.8, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.7, {"p:tope": Vector3(0, 0.4, 0), "hoja_0": Vector3(-10, 0, 0), "hoja_1": Vector3(10, 0, 0), "trapo": Vector3(0, 0, -50)}], [1.0, {"p:tope": Vector3(0, -0.14, 0), "hoja_0": Vector3(16, 0, 0), "hoja_1": Vector3(-16, 0, 0), "balde": Vector3(0, 0, 20)}], [1.7, {"tope": Vector3(0, 50, 0), "balde": Vector3(0, 0, -20)}], [2.3, {"tope": Vector3(-8, -20, 0), "p:tope": Vector3(0, -0.1, -0.1), "hoja_0": Vector3(14, 0, 0), "hoja_1": Vector3(-12, 0, 0)}], [3.6, {}]]]
		&"ciempies_tablones": # latiguea los tablones hacia adelante / se arquea como puente y cae
			hit = "anillo_3"
			o["attack_a"] = [1.8, [[0.0, {}], [0.4, Salon._am({"cabeza": Vector3(30, 0, 0), "p:anillo_0": Vector3(0, 0.12, 0), "anillo_1": Vector3(3, 0, 0), "mandibula_*": Vector3(0, -30, 0)})], [0.55, Salon._am({"cabeza": Vector3(-14, 0, 0), "anillo_1": Vector3(-5, 0, 0), "anillo_2": Vector3(6, 0, 0), "mandibula_*": Vector3(0, 26, 0)})], [0.85, {"anillo_2": Vector3(-6, 0, 0), "anillo_3": Vector3(8, 0, 0), "anillo_4": Vector3(-6, 0, 0)}], [1.15, {"anillo_4": Vector3(6, 0, 0), "anillo_5": Vector3(-7, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.7, Salon._am({"p:anillo_0": Vector3(0, 0.3, 0), "anillo_1": Vector3(-7, 0, 0), "anillo_2": Vector3(-7, 0, 0), "anillo_3": Vector3(-7, 0, 0), "anillo_4": Vector3(-7, 0, 0), "antena_*": Vector3(30, 0, 0)})], [1.0, Salon._am({"p:anillo_0": Vector3(0, 0, 0), "cabeza": Vector3(-12, 0, 0), "mandibula_*": Vector3(0, 24, 0)})], [1.9, {"cartel": Vector3(30, 0, 0), "anillo_1": Vector3(0, 12, 0), "anillo_3": Vector3(0, -12, 0)}], [2.7, {"cabeza": Vector3(20, 0, 0), "anillo_1": Vector3(6, 0, 0)}], [3.8, {}]]]
		&"mojon_caminante": # salta y se planta / señala el lindero con los dos puños y elige de quién es
			o["attack_a"] = [1.9, [[0.0, {}], [0.45, Salon._am({"p:cuerpo": Vector3(0, 0.55, 0), "tronco": Vector3(8, 0, 0), "brazo_*": Vector3(130, 0, 0)})], [0.6, Salon._am({"p:cuerpo": Vector3(0, -0.1, -0.1), "tronco": Vector3(-10, 0, 0), "brazo_*": Vector3(40, 0, 30), "cabeza": Vector3(8, 0, 0)})], [1.1, Salon._am({"p:cuerpo": Vector3(0, -0.08, -0.1), "brazo_*": Vector3(20, 0, 0)})], [1.9, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.65, Salon._am({"brazo_*": Vector3(0, 0, 100), "tronco": Vector3(6, 0, 0)})], [0.95, Salon._am({"brazo_*": Vector3(80, 30, 0), "tronco": Vector3(-8, 0, 0), "e:raya": Vector3(3, 2, 1.4)})], [1.8, {"tronco": Vector3(0, 0, 16), "brazo_i": Vector3(0, 0, -100), "cara": Vector3(0, -20, 0)}], [2.7, {"tronco": Vector3(0, 0, -16), "brazo_d": Vector3(0, 0, 100), "cara": Vector3(0, 20, 0), "e:raya": Vector3(3, 2, 1.4)}], [4.0, {}]]]
		&"alambrado_errante": # estira los hilos y los suelta / se abre en ronda y cierra la tranquera
			hit = "poste_1"
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, Salon._am({"poste_*": Vector3(0, 40, 0), "poste_1": Vector3(6, 0, 0), "hilo_*1": Vector3(0, 12, 0)})], [0.5, Salon._am({"poste_*": Vector3(0, -34, 0), "poste_1": Vector3(-10, 0, 0), "p:poste_1": Vector3(0, 0.02, -0.2), "hilo_*0": Vector3(0, -14, 0), "hilo_*2": Vector3(0, -14, 0)})], [0.95, Salon._am({"poste_*": Vector3(0, -20, 0), "p:poste_1": Vector3(0, 0.01, -0.1)})], [1.7, {}]]]
			o["attack_b"] = [4.2, [[0.0, {}], [0.7, Salon._am({"p:poste_1": Vector3(0, 0.3, 0), "poste_*": Vector3(-20, 0, 20)})], [1.0, Salon._am({"p:poste_1": Vector3(0, -0.05, 0), "poste_*": Vector3(0, 0, -6), "trapo": Vector3(0, 0, 50)})], [2.0, Salon._am({"poste_1": Vector3(0, 50, 0), "hilo_*3": Vector3(0, 0, 8)})], [3.1, Salon._am({"poste_1": Vector3(-6, 0, 0), "poste_*": Vector3(0, -44, 0), "p:poste_*": Vector3(-0.1, 0, -0.1)})], [4.2, {}]]]
		&"grulla_escritura": # pica con el pico y pega con el ala / se pliega entera cuatro veces
			o["attack_a"] = [1.6, [[0.0, {}], [0.36, Salon._am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.2), "ala_*": Vector3(0, 0, 40), "cuello_0": Vector3(24, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.4, -0.4), "ala_*": Vector3(0, 0, -36), "cuello_0": Vector3(-34, 0, 0), "cabeza": Vector3(-20, 0, 0)})], [0.85, Salon._am({"cuerpo": Vector3(-6, 0, 24), "p:cuerpo": Vector3(0, -0.2, -0.3), "ala_*": Vector3(0, 30, -10)})], [1.6, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.6, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "ala_*": Vector3(0, 0, 60), "punta_*": Vector3(0, 0, 60)})], [0.9, Salon._am({"p:cuerpo": Vector3(0, 0.1, 0), "ala_*": Vector3(0, 0, -20), "punta_*": Vector3(0, 0, -20), "cola_0": Vector3(-30, 0, 0)})], [1.5, Salon._am({"cuerpo": Vector3(0, 45, 0), "ala_*": Vector3(0, 0, 56)})], [2.1, Salon._am({"cuerpo": Vector3(0, 90, 0), "ala_*": Vector3(0, 0, -30), "cuello_0": Vector3(60, 0, 0)})], [2.7, Salon._am({"cuerpo": Vector3(0, 135, 0), "ala_*": Vector3(0, 0, 56), "cuello_1": Vector3(40, 0, 0)})], [3.3, Salon._am({"cuerpo": Vector3(0, 60, 0), "ala_*": Vector3(0, 0, -24)})], [4.0, {}]]]
		&"colchon_dividido": # se cierra como un sánguche / tres saltos de resorte
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, {"medio_0": Vector3(44, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "cabeza": Vector3(20, 0, 0)}], [0.5, {"medio_0": Vector3(-8, 0, 0), "medio_1": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.2), "cabeza": Vector3(-20, 0, 0)}], [0.95, {"medio_0": Vector3(-26, 0, 0), "medio_1": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.12, -0.1)}], [1.7, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.65, {"medio_0": Vector3(-24, 0, 0), "medio_1": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0.9, 0), "gorro": Vector3(-30, 0, 0)}], [0.9, {"medio_0": Vector3(20, 0, 0), "medio_1": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.4, 0)}], [1.25, {"p:cuerpo": Vector3(0, 0.8, 0), "medio_0": Vector3(-20, 0, 0), "medio_1": Vector3(20, 0, 0)}], [1.6, {"medio_0": Vector3(20, 0, 0), "medio_1": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.4, 0)}], [1.95, {"p:cuerpo": Vector3(0, 1.0, 0), "cuerpo": Vector3(0, 40, 0), "medio_0": Vector3(-20, 0, 0), "medio_1": Vector3(20, 0, 0)}], [2.3, {"medio_0": Vector3(26, 0, 0), "medio_1": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, -0.46, 0)}], [4.0, {}]]]
		&"buey_yugo": # carga y revolea el lado vacío / baja la cabeza y ara de ida y de vuelta
			o["attack_a"] = [2.0, [[0.0, {}], [0.48, {"cuerpo": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0, 0.25), "cuello": Vector3(-30, 0, 0), "cabeza": Vector3(-20, 0, 0), "pata_d0": Vector3(30, 0, 0)}], [0.65, {"cuerpo": Vector3(-5, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "cuello": Vector3(-40, 0, 0), "cabeza": Vector3(30, 0, 0), "yugo": Vector3(0, 0, 6)}], [1.1, {"cuerpo": Vector3(0, -26, 0), "yugo": Vector3(0, -30, 10), "gamella": Vector3(-50, 0, 0), "cuello": Vector3(-20, -20, 0)}], [2.0, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.75, {"cuello": Vector3(20, 0, 0), "cuerpo": Vector3(8, 0, 0), "pata_i0": Vector3(30, 0, 0), "cana_i0": Vector3(-40, 0, 0)}], [1.05, {"cuello": Vector3(-54, 0, 0), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(-6, 0, 0), "yugo": Vector3(0, 0, -8)}], [1.8, {"cuello": Vector3(-50, 20, 0), "p:cuerpo": Vector3(0, 0, -0.3), "cola_0": Vector3(0, 0, 40)}], [2.6, {"cuello": Vector3(-50, -20, 0), "p:cuerpo": Vector3(0, 0, 0.1), "cola_0": Vector3(0, 0, -40)}], [3.2, {"cuello": Vector3(10, 0, 0), "cabeza": Vector3(10, 0, 0)}], [4.0, {}]]]
		&"hormiga_mudanza": # apoya los muebles de golpe / levanta las antenas y llama a la fila
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, Salon._am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.1), "albarda": Vector3(16, 0, 0), "mandibula_*": Vector3(0, -30, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.25), "albarda": Vector3(-30, 0, 0), "silla": Vector3(-20, 0, 0), "mandibula_*": Vector3(0, 24, 0)})], [1.0, {"cuerpo": Vector3(8, 0, 0), "albarda": Vector3(20, 0, 0), "abdomen": Vector3(-14, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.65, Salon._am({"cuerpo": Vector3(22, 0, 0), "p:cuerpo": Vector3(0, 0.14, 0), "antena_*": Vector3(40, 0, 20), "pata_*0": Vector3(0, 0, 40)})], [0.95, Salon._am({"cuerpo": Vector3(-6, 0, 0), "antena_*": Vector3(-50, 0, 0), "cabeza": Vector3(-10, 0, 0)})], [1.7, Salon._am({"abdomen": Vector3(-30, 0, 0), "antena_*": Vector3(30, 0, 0)})], [2.5, Salon._am({"abdomen": Vector3(20, 0, 0), "antena_*": Vector3(-40, 0, 0), "velador": Vector3(0, 0, 30)})], [3.8, {}]]]
		&"guante_zurdo": # un aplauso de una mano / entrelaza los dedos con los que no están
			o["attack_a"] = [1.7, [[0.0, {}], [0.36, {"cuerpo": Vector3(0, 40, 24), "p:cuerpo": Vector3(0.1, 0.16, 0), "pulgar": Vector3(0, 0, 40)}], [0.5, {"cuerpo": Vector3(0, -40, -20), "p:cuerpo": Vector3(-0.1, 0.12, -0.2), "pulgar": Vector3(0, 0, -30)}], [0.95, {"cuerpo": Vector3(-8, 10, 0), "p:cuerpo": Vector3(0, 0.02, -0.3), "pulgar": Vector3(30, 0, -30)}], [1.7, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.7, {"cuerpo": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.2), "pata_i0": Vector3(30, 0, 0), "pata_i1": Vector3(30, 0, 0), "pata_d1": Vector3(30, 0, 0), "pata_d0": Vector3(30, 0, 0)}], [1.0, {"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2), "pata_i0": Vector3(0, 0, -12), "pata_d0": Vector3(0, 0, 12), "cana_i1": Vector3(20, 0, 0)}], [1.9, {"p:cuerpo": Vector3(0, 0.1, 0), "muneca": Vector3(30, 0, 0), "pata_i1": Vector3(24, 0, 0), "pata_d0": Vector3(24, 0, 0)}], [2.6, {"cuerpo": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0.0, -0.1), "cana_i0": Vector3(-20, 0, 0), "cana_d0": Vector3(-20, 0, 0), "pulgar": Vector3(0, 0, -30)}], [3.8, {}]]]
		&"perro_tironeado": # muerde adelante, muerde atrás / se estira hasta que algo ceda
			hit = "medio"
			o["attack_a"] = [1.6, [[0.0, {}], [0.32, {"cuello_0": Vector3(24, 0, 0), "mandibula_0": Vector3(-30, 0, 0), "p:medio": Vector3(0, 0, 0.12)}], [0.45, {"cuello_0": Vector3(-24, 0, 0), "mandibula_0": Vector3(14, 0, 0), "p:pecho_0": Vector3(0, 0, -0.25)}], [0.8, {"cuello_1": Vector3(24, 0, 0), "mandibula_1": Vector3(-14, 0, 0), "p:pecho_1": Vector3(0, 0, 0.25)}], [1.1, {"cuello_0": Vector3(0, 40, 0), "cuello_1": Vector3(0, 40, 0), "medio": Vector3(0, 14, 0)}], [1.6, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.65, {"p:pecho_0": Vector3(0, 0, 0.12), "p:pecho_1": Vector3(0, 0, -0.12), "cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(-20, 0, 0)}], [0.95, {"p:pecho_0": Vector3(0, -0.04, -0.36), "p:pecho_1": Vector3(0, -0.04, 0.36), "cuello_0": Vector3(-14, 0, 0), "cuello_1": Vector3(14, 0, 0), "e:medio": Vector3(0.85, 0.85, 1.2)}], [1.9, {"p:pecho_0": Vector3(0, 0, 0.05), "p:pecho_1": Vector3(0, 0, -0.05), "cabeza_0": Vector3(0, 0, 30)}], [2.8, {"p:pecho_0": Vector3(0, -0.04, -0.4), "p:pecho_1": Vector3(0, -0.04, 0.4), "e:medio": Vector3(0.8, 0.8, 1.3), "mandibula_0": Vector3(-30, 0, 0)}], [4.0, {}]]]
		&"caballo_carretilla": # corcovea: rueda atrás, cascos adelante / da la vuelta con la carga y la descarga
			o["attack_a"] = [1.9, [[0.0, {}], [0.45, Salon._am({"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "pata_*0": Vector3(60, 0, 0), "cana_*0": Vector3(-70, 0, 0)})], [0.6, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, 0.04, -0.2), "pata_*0": Vector3(10, 0, 0), "cuello": Vector3(-16, 0, 0), "carga": Vector3(-20, 0, 0)})], [1.0, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0), "cola": Vector3(40, 0, 0), "rueda": Vector3(-80, 0, 0)}], [1.9, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.65, {"cuello": Vector3(20, 0, 0), "cuerpo": Vector3(0, 24, 0), "pata_d0": Vector3(30, 0, 0), "cana_d0": Vector3(-50, 0, 0)}], [0.95, {"cuerpo": Vector3(0, -30, 6), "cuello": Vector3(-10, -20, 0), "rueda": Vector3(90, 0, 0)}], [1.7, {"cuerpo": Vector3(0, 30, -6), "cuello": Vector3(-10, 20, 0), "rueda": Vector3(180, 0, 0)}], [2.5, {"cuerpo": Vector3(-10, 0, 0), "batea": Vector3(-30, 0, 0), "p:carga": Vector3(0, 0.3, -0.2), "cuello": Vector3(-20, 0, 0), "rueda": Vector3(270, 0, 0)}], [4.0, {"rueda": Vector3(360, 0, 0)}]]]
		&"murcielago_paraguas": # clava la contera y se abre / vuelca el paraguas de un lado, después del otro
			o["attack_a"] = [1.6, [[0.0, {}], [0.36, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.2), "ala_*": Vector3(0, 0, -60), "punta_*": Vector3(0, 0, -40)})], [0.5, Salon._am({"cuerpo": Vector3(-76, 0, 0), "p:cuerpo": Vector3(0, -0.3, -0.4), "ala_*": Vector3(0, 0, -64), "punta_*": Vector3(0, 0, -30)})], [0.9, Salon._am({"cuerpo": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.3), "ala_*": Vector3(0, 0, 24), "punta_*": Vector3(0, 0, 30)})], [1.6, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.65, Salon._am({"p:cuerpo": Vector3(0, 0.5, 0), "ala_*": Vector3(0, 0, 40)})], [0.95, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "cuerpo": Vector3(0, 0, 40), "ala_*": Vector3(0, 0, 10)})], [1.8, Salon._am({"p:cuerpo": Vector3(0, 0.5, 0), "ala_*": Vector3(0, 0, 40)})], [2.2, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "cuerpo": Vector3(0, 0, -40), "ala_*": Vector3(0, 0, 10)})], [3.8, {}]]]
		&"gallina_inventario": # pica, pica, pica: tres renglones / corre las cuentas, suma y subraya
			o["attack_a"] = [1.6, [[0.0, {}], [0.28, {"cuello": Vector3(30, 0, 0), "cabeza": Vector3(20, 0, 0)}], [0.4, {"cuello": Vector3(-64, 14, 0), "cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-14, 0, 0)}], [0.6, {"cuello": Vector3(0, 0, 0)}], [0.75, {"cuello": Vector3(-64, -14, 0), "cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-14, 0, 0)}], [0.95, {"cuello": Vector3(6, 0, 0)}], [1.1, {"cuello": Vector3(-70, 0, 0), "cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-18, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [4.4, [[0.0, {}], [0.6, Salon._am({"cabeza": Vector3(40, 0, 0), "ala_*": Vector3(0, 0, 70), "p:cuentas_0": Vector3(0.3, 0, 0), "p:cuentas_2": Vector3(-0.14, 0, 0)})], [0.9, {"cabeza": Vector3(-10, 30, 0), "p:cuentas_0": Vector3(0.0, 0, 0), "abaco": Vector3(0, 0, 8)}], [1.5, {"cabeza": Vector3(-10, -30, 0), "p:cuentas_1": Vector3(-0.2, 0, 0), "abaco": Vector3(0, 0, -8)}], [2.1, {"cabeza": Vector3(-10, 30, 0), "p:cuentas_2": Vector3(0.14, 0, 0), "abaco": Vector3(0, 0, 8)}], [2.7, {"cabeza": Vector3(-10, -30, 0), "abaco": Vector3(0, 0, -8)}], [3.5, Salon._am({"cuello": Vector3(-50, 0, 0), "cuerpo": Vector3(-10, 0, 0), "ala_*": Vector3(0, 0, 80)})], [4.4, {}]]]
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

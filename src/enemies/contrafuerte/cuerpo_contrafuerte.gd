extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Contrafuerte (Cumbres Eternas): lo que la montaña escupe por las rajaduras cuando la empujan
## de los dos lados. Piedra de cantera, herramienta de puntalero y rancho de cuartel, todo apretado hasta que se movió solo.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"sillar": ["piedra_sillar", "8f8c86", 0.9, 1.4, 1.0, 0.0], "granito": ["piedra_tallada", "646a72", 0.85, 1.6, 1.0, 0.0],
	"rustica": ["piedra_rustica", "7d7468", 0.95, 1.8, 1.0, 0.0], "escombro": ["piedra_partida", "8a8074", 0.95, 2.2, 1.0, 0.0],
	"canto": ["roca", "9a958c", 0.6, 1.8, 1.0, 0.0], "marmol": ["marmol_aguja", "dcd8ce", 0.4, 1.4, 1.0, 0.0],
	"marmol_sucio": ["marmol_aguja", "a39d8e", 0.7, 1.8, 1.0, 0.0], "junta": ["roca", "2a2a2e", 1.0, 2.0, 1.0, 0.0],
	"nieve": ["nieve", "e9f1f7", 0.9, 1.6, 1.0, 0.0], "hielo": ["hielo", "a6d2e8", 0.08, 1.6, 0.78, 0.0],
	"escarcha": ["roca_helada", "bcd4e2", 0.45, 2.2, 1.0, 0.0], "congelado": ["cuero", "8fa3b2", 0.4, 2.6, 1.0, 0.0],
	"viga": ["madera_viga", "6a4c34", 0.85, 2.0, 1.0, 0.0], "tabla": ["madera_tabla", "94724e", 0.8, 2.0, 1.0, 0.0],
	"tabla_roja": ["madera_tabla", "8e3630", 0.8, 2.0, 1.0, 0.0], "tabla_blanca": ["madera_tabla", "d2ccc0", 0.85, 2.0, 1.0, 0.0],
	"hierro": ["hierro", "3b3e43", 0.5, 2.8, 1.0, 0.8], "acero": ["hierro", "a4abb2", 0.25, 2.8, 1.0, 0.95],
	"oxido": ["hierro", "7c4a30", 0.8, 2.6, 1.0, 0.5], "bronce": ["bronce", "a87c40", 0.35, 1.8, 1.0, 0.9],
	"laton": ["bronce", "d0a850", 0.22, 1.8, 1.0, 0.95], "bronce_verde": ["bronce", "5f8a72", 0.7, 2.2, 1.0, 0.4],
	"cuero": ["cuero", "6d4630", 0.65, 2.6, 1.0, 0.0], "cuero_negro": ["cuero", "26211f", 0.45, 2.6, 1.0, 0.0],
	"parche": ["cuero", "dcc8a2", 0.7, 2.0, 1.0, 0.0], "soga": ["paja", "b89a64", 0.9, 4.0, 1.0, 0.0],
	"pano_azul": ["tela", "2e4760", 0.92, 2.4, 1.0, 0.0], "pano_rojo": ["tela", "9c2c2e", 0.92, 2.4, 1.0, 0.0],
	"pano_gris": ["tela", "696b70", 0.92, 2.4, 1.0, 0.0], "forro": ["tela", "15161a", 1.0, 2.0, 1.0, 0.0],
	"lana": ["pelaje", "cfc4ac", 0.95, 3.2, 1.0, 0.0], "pelo_gris": ["pelaje", "6f6f74", 0.9, 2.6, 1.0, 0.0],
	"pelo_mula": ["pelaje", "4e3d30", 0.9, 2.6, 1.0, 0.0], "pluma_roja": ["plumas", "a2452a", 0.8, 2.4, 1.0, 0.0],
	"pluma_negra": ["plumas", "1f2c2c", 0.55, 2.4, 1.0, 0.0], "pluma_oro": ["plumas", "cf9438", 0.75, 2.4, 1.0, 0.0],
	"cresta": ["piel_bicho", "c02c28", 0.5, 3.0, 1.0, 0.0], "carne": ["piel_bicho", "a8907c", 0.35, 2.4, 1.0, 0.0],
	"carne_oscura": ["piel_bicho", "6e5a4e", 0.4, 2.4, 1.0, 0.0], "caparazon": ["piel_bicho", "8a7458", 0.55, 2.0, 1.0, 0.0],
	"quitina": ["piel_bicho", "2c3238", 0.25, 2.6, 1.0, 0.2], "quitina_lomo": ["piel_bicho", "4a5a5c", 0.22, 2.2, 1.0, 0.3],
	"membrana": ["membrana", "6a5a62", 0.5, 2.0, 0.82, 0.0], "hueso": ["hueso", "ddd4c0", 0.6, 2.6, 1.0, 0.0],
	"pico": ["colmillo", "c8a050", 0.4, 3.0, 1.0, 0.0], "vidrio": ["cristal", "cfe6c8", 0.05, 1.6, 0.45, 0.0],
	"carbon": ["corteza_muerta", "231f1e", 0.9, 3.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe2a0", 4.0], "ojo_frio": ["b8e4ff", 4.0], "ojo_rojo": ["ff4a30", 3.6], "brasa": ["ff7a2a", 3.0],
	"caldo": ["e8b040", 1.4], "farol": ["ffc870", 3.4], "burbuja": ["b8ff9a", 1.6], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"gargola_desague", &"plomada_viva", &"estandarte_jirones", &"murcielago_cerrojo"]
const RASTREROS: Array[StringName] = [&"gato_tornillo", &"caracol_garita", &"mula_canto", &"ballesta_zancuda", &"ariete_escarabajo",
	&"gallo_diana", &"marmita_brava", &"botas_huerfanas", &"quirquincho_canon"]

static var _cantera: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _cantera.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_cantera[especie] = l
	return _cantera[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "contrafuerte_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"hombro_cantera": _hombro(l)
		&"gato_tornillo": _gato(l)
		&"arco_andante": _arco(l)
		&"gargola_desague": _gargola(l)
		&"caracol_garita": _caracol(l)
		&"mula_canto": _mula(l)
		&"plomada_viva": _plomada(l)
		&"ballesta_zancuda": _ballesta(l)
		&"tambor_ordenes": _tambor(l)
		&"mariscal_pedestal": _mariscal(l)
		&"ariete_escarabajo": _ariete(l)
		&"centinela_perdido": _centinela(l)
		&"gallo_diana": _gallo(l)
		&"marmita_brava": _marmita(l)
		&"empujador_hondo": _empujador(l)
		&"botas_huerfanas": _botas(l)
		&"andamio_suelto": _andamio(l)
		&"quirquincho_canon": _quirquincho(l)
		&"estandarte_jirones": _estandarte(l)
		&"murcielago_cerrojo": _murcielago(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Un bloque que nunca llegó al muro. Tiene un solo hombro que sirve, y es del tamaño de una puerta.
static func _hombro(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.0, 0), NULO, "caja", [0.8, 0.42, 0.55], "granito")
	_q(l, "muslo_*", "cadera", Vector3(0.28, -0.1, 0), NULO, "caja", [0.34, 0.46, 0.42], "sillar", Vector3(0, -0.2, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.42, 0), NULO, "caja", [0.3, 0.44, 0.36], "granito", Vector3(0, -0.19, 0))
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.41, -0.07), NULO, "caja", [0.42, 0.14, 0.58], "sillar")
	_q(l, "torso", "cadera", Vector3(0, 0.18, 0), Vector3(-14, 0, 0), "caja", [1.1, 0.92, 0.76], "sillar", Vector3(0, 0.44, 0))
	for k in 2:
		_q(l, "junta_%d" % k, "torso", Vector3(0, 0.28 + 0.32 * k, 0), NULO, "caja", [1.12, 0.03, 0.78], "junta")
		_q(l, "llaga_%d" % k, "torso", Vector3(-0.2 + 0.4 * k, 0.44 + 0.32 * k, 0), NULO, "caja", [0.03, 0.3, 0.78], "junta")
	_q(l, "hombro", "torso", Vector3(0.6, 0.72, 0), Vector3(0, 0, -10), "caja", [0.95, 0.85, 1.0], "granito", Vector3(0.14, 0.12, 0))
	_q(l, "canto_hombro", "hombro", Vector3(0.14, 0.62, 0), NULO, "prisma", [0.95, 0.18, 1.0], "granito")
	_q(l, "nieve_hombro", "hombro", Vector3(0.1, 0.68, 0.06), Vector3(0, 8, 4), "esfera", [0.4, 0.16], "nieve")
	for k in 3:
		_q(l, "grapa_%d" % k, "hombro", Vector3(0.14, 0.36 - 0.24 * k, -0.51), Vector3(0, 0, 90 * (k % 2)), "caja", [0.32, 0.06, 0.05], "oxido")
	_q(l, "hombrera", "torso", Vector3(-0.6, 0.68, 0), Vector3(0, 0, 8), "caja", [0.42, 0.42, 0.52], "sillar")
	_tramo(l, "brazo_d", "torso", Vector3(0.78, 0.42, 0), Vector3(6, 0, 6), 0.62, 0.22, 0.17, "sillar")
	_q(l, "antebrazo_d", "brazo_d", Vector3(0, -0.58, 0), Vector3(-10, 0, -6), "caja", [0.38, 0.6, 0.42], "granito", Vector3(0, -0.25, 0))
	_q(l, "puno_d", "antebrazo_d", Vector3(0, -0.62, -0.04), NULO, "caja", [0.52, 0.36, 0.54], "sillar")
	_tramo(l, "brazo_i", "torso", Vector3(-0.68, 0.56, 0), Vector3(4, 0, -8), 0.52, 0.13, 0.1, "granito")
	_q(l, "antebrazo_i", "brazo_i", Vector3(0, -0.5, 0), Vector3(16, 0, 8), "caja", [0.24, 0.5, 0.26], "sillar", Vector3(0, -0.22, 0))
	_q(l, "puno_i", "antebrazo_i", Vector3(0, -0.52, 0), NULO, "caja", [0.3, 0.24, 0.32], "granito")
	_q(l, "cabeza", "torso", Vector3(-0.12, 0.88, -0.22), Vector3(10, 0, 0), "caja", [0.36, 0.34, 0.38], "sillar", Vector3(0, 0.14, 0))
	_q(l, "ceja", "cabeza", Vector3(0, 0.24, -0.2), Vector3(0, 0, 4), "caja", [0.42, 0.09, 0.1], "granito")
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.155, -0.19), NULO, "esfera", [0.036], "ojo")
	_q(l, "mandibula", "cabeza", Vector3(0, 0.0, -0.06), NULO, "caja", [0.4, 0.13, 0.36], "granito", Vector3(0, -0.02, -0.04))
	_q(l, "puntal", "torso", Vector3(-0.05, 0.44, 0.47), Vector3(0, 0, 38), "caja", [0.19, 1.7, 0.19], "viga")
	for k in 2:
		_q(l, "zuncho_%d" % k, "puntal", Vector3(0, -0.6 + 1.2 * k, 0), NULO, "caja", [0.23, 0.1, 0.23], "hierro")
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.2)


## Los puntaleros le dicen gato a la máquina que levanta. Ésta se lo creyó: duerme encima de lo que tenga que levantar.
static func _gato(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.52, 0), NULO, "capsula", [0.19, 0.86], "hierro", NULO, Vector3(90, 0, 0))
	for k in 4:
		_q(l, "aro_%d" % k, "cuerpo", Vector3(0, 0, -0.27 + 0.18 * k), Vector3(90, 0, 0), "toro", [0.17, 0.215], "acero" if k % 2 == 0 else "bronce")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.13, -0.06, -0.28 + 0.56 * k), NULO, 0.42, 0.06, 0.035, "acero")
		_q(l, "zarpa_*%d" % k, "pata_*%d" % k, Vector3(0, -0.425, -0.03), NULO, "caja", [0.1, 0.06, 0.16], "hierro")
	_q(l, "caja_tornillo", "cuerpo", Vector3(0, 0.18, 0.04), NULO, "cono", [0.13, 0.1, 0.16, 10], "bronce")
	_q(l, "tornillo", "cuerpo", Vector3(0, 0.22, 0.04), NULO, "cono", [0.055, 0.055, 0.34, 10], "acero", Vector3(0, 0.1, 0))
	for k in 4:
		_q(l, "filete_%d" % k, "tornillo", Vector3(0, 0.04 + 0.06 * k, 0), Vector3(6, 0, 0), "toro", [0.045, 0.075], "acero")
	_q(l, "plato", "tornillo", Vector3(0, 0.29, 0), NULO, "caja", [0.4, 0.05, 0.4], "hierro")
	for k in 4:
		_q(l, "diente_%d" % k, "plato", Vector3(0.17 * (-1 if k < 2 else 1), 0.05, 0.17 * (-1 if k % 2 == 0 else 1)), NULO, "cono", [0.03, 0.005, 0.07, 4], "acero")
	_q(l, "manija", "caja_tornillo", Vector3(0.12, 0, 0), NULO, "cono", [0.02, 0.02, 0.18, 6], "acero", Vector3(0.09, 0, 0), Vector3(0, 0, 90))
	_q(l, "puno_manija", "manija", Vector3(0.18, 0.07, 0), NULO, "capsula", [0.028, 0.16], "tabla_roja")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.1, -0.38), Vector3(-34, 0, 0), "cono", [0.12, 0.1, 0.22, 10], "bronce", Vector3(0, 0.08, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.02), Vector3(34, 0, 0), "esfera", [0.17, 0.3], "hierro", Vector3(0, 0.04, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.13), NULO, "esfera", [0.08, 0.1], "acero")
	_q(l, "nariz", "hocico", Vector3(0, 0.03, -0.075), NULO, "prisma", [0.04, 0.03, 0.03], "cresta", NULO, Vector3(0, 0, 180))
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.15, 0.02), Vector3(0, 0, -14), "prisma", [0.11, 0.17, 0.05], "acero", Vector3(0, 0.06, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.08, -0.135), NULO, "esfera", [0.036, 0.06], "ojo")
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.032), NULO, "caja", [0.01, 0.05, 0.012], "forro")
	for k in 2:
		_q(l, "bigote_*%d" % k, "hocico", Vector3(0.05, 0.0, -0.04), Vector3(0, 12, -6 + 14 * k), "cono", [0.006, 0.002, 0.24, 4], "acero", Vector3(0.12, 0, 0), Vector3(0, 0, -90))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.06, 0.4), Vector3(52, 0, 0), "cono", [0.045, 0.04, 0.2, 8], "acero", Vector3(0, 0.09, 0))
	for k in range(1, 5):
		_q(l, "cola_%d" % k, "cola_%d" % (k - 1), Vector3(0, 0.18, 0), Vector3(-16, 0, 0), "cono", [0.042 - 0.004 * k, 0.038 - 0.004 * k, 0.2, 8], "acero" if k % 2 == 0 else "bronce", Vector3(0, 0.09, 0))
	_q(l, "tuerca", "cola_4", Vector3(0, 0.2, 0), NULO, "cono", [0.06, 0.06, 0.07, 6], "bronce")
	_aro(l, "plato", Vector3(0, 0.12, 0), 0.16)


## Era la puerta de una capilla. La capilla se cayó y al arco nadie le avisó que ya podía dejar de sostener.
static func _arco(l: Array) -> void:
	_q(l, "arco", "raiz", Vector3(0, 1.72, 0))
	for k in 7:
		var ang := -78.0 + 26.0 * k
		if k != 3:
			_q(l, "dovela_%d" % k, "arco", Vector3(sin(deg_to_rad(ang)) * 0.86, cos(deg_to_rad(ang)) * 0.86, 0), Vector3(0, 0, -ang), "caja", [0.43, 0.42, 0.54], "sillar" if k % 2 == 0 else "granito")
	_q(l, "clave", "arco", Vector3(0, 0.88, 0), NULO, "caja", [0.46, 0.62, 0.66], "marmol_sucio")
	_q(l, "ceja_*", "clave", Vector3(0.11, 0.13, -0.34), Vector3(0, 0, -14), "caja", [0.18, 0.06, 0.08], "granito")
	_q(l, "ojo_*", "clave", Vector3(0.1, 0.05, -0.335), NULO, "esfera", [0.042], "ojo")
	_q(l, "nariz", "clave", Vector3(0, -0.02, -0.36), NULO, "prisma", [0.1, 0.2, 0.1], "marmol_sucio")
	_q(l, "boca", "clave", Vector3(0, -0.19, -0.33), Vector3(0, 0, 3), "caja", [0.26, 0.06, 0.03], "junta")
	_q(l, "mandibula", "clave", Vector3(0, -0.3, -0.04), NULO, "caja", [0.38, 0.12, 0.58], "granito")
	_q(l, "cornisa", "arco", Vector3(0, 1.24, 0), NULO, "caja", [1.3, 0.12, 0.62], "granito")
	_q(l, "nieve_cornisa", "cornisa", Vector3(0, 0.09, 0), NULO, "caja", [1.2, 0.09, 0.54], "nieve")
	_q(l, "cruz", "cornisa", Vector3(0, 0.05, 0), Vector3(0, 0, 9), "caja", [0.08, 0.5, 0.08], "oxido", Vector3(0, 0.25, 0))
	_q(l, "travesano", "cruz", Vector3(0, 0.34, 0), NULO, "caja", [0.3, 0.07, 0.07], "oxido")
	_q(l, "pata_*", "arco", Vector3(0.86, 0.0, 0), NULO, "caja", [0.68, 0.14, 0.68], "marmol_sucio", Vector3(0, 0.0, 0))
	for k in 4:
		_q(l, "tambor_*%d" % k, "pata_*", Vector3(0.012 * (-1 if k % 2 == 0 else 1), -0.26 - 0.38 * k, 0), Vector3(0, 6 * k - 8, 0), "caja", [0.5, 0.375, 0.54], "sillar" if k % 2 == 0 else "granito")
	_q(l, "zocalo_*", "pata_*", Vector3(0, -1.645, 0), NULO, "caja", [0.66, 0.15, 0.7], "marmol_sucio")
	for k in 3:
		_q(l, "carambano_%d" % k, "arco", Vector3(-0.3 + 0.3 * k, 0.62 + (0.0 if k == 1 else -0.03), 0.12 * (k - 1)), NULO, "cono", [0.004, 0.035, 0.3, 6], "hielo", Vector3(0, -0.12, 0))
	_q(l, "cadena", "arco", Vector3(0, 0.56, 0), NULO, "cono", [0.02, 0.02, 0.4, 6], "hierro", Vector3(0, -0.2, 0))
	_q(l, "farol", "cadena", Vector3(0, -0.4, 0), NULO, "caja", [0.2, 0.26, 0.2], "farol", Vector3(0, -0.13, 0))
	_q(l, "techo_farol", "farol", Vector3(0, 0.02, 0), NULO, "cono", [0.17, 0.04, 0.09, 4], "hierro", NULO, Vector3(0, 45, 0))
	_q(l, "piso_farol", "farol", Vector3(0, -0.27, 0), NULO, "caja", [0.24, 0.04, 0.24], "hierro")
	_aro(l, "cruz", Vector3(0, 0.6, 0), 0.22)


## Desaguaba el techo de la fortaleza y tragó todo lo que llovió en cien inviernos. Todavía no terminó de escupir.
static func _gargola(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.55, 0), Vector3(-12, 0, 0), "capsula", [0.25, 0.95], "granito", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.02, -0.28), NULO, "esfera", [0.3, 0.52], "granito")
	for k in 4:
		_q(l, "espina_%d" % k, "cuerpo", Vector3(0, 0.24, -0.3 + 0.2 * k), Vector3(20, 0, 0), "prisma", [0.06, 0.16, 0.14], "rustica", Vector3(0, 0.04, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.46), Vector3(-20, 0, 0), "cono", [0.2, 0.15, 0.36, 10], "granito", Vector3(0, 0.0, -0.14), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.32), Vector3(30, 0, 0), "esfera", [0.21, 0.36], "granito", Vector3(0, 0.03, -0.06))
	_q(l, "labio", "cabeza", Vector3(0, 0.0, -0.24), NULO, "caja", [0.26, 0.08, 0.2], "rustica")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.12), Vector3(-18, 0, 0), "caja", [0.24, 0.07, 0.28], "rustica", Vector3(0, -0.03, -0.1))
	_q(l, "cano", "cabeza", Vector3(0, -0.05, -0.2), NULO, "cono", [0.07, 0.07, 0.3, 10], "oxido", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "chorro", "cano", Vector3(0, -0.03, -0.24), NULO, "cono", [0.006, 0.05, 0.42, 7], "hielo", Vector3(0, -0.18, 0))
	_q(l, "colmillo_*", "mandibula", Vector3(0.09, 0.02, -0.2), NULO, "cono", [0.022, 0.004, 0.09, 5], "hueso", Vector3(0, 0.04, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.1, -0.2), NULO, "esfera", [0.034], "ojo_frio")
	_q(l, "ceja_*", "cabeza", Vector3(0.1, 0.16, -0.2), Vector3(0, 0, 20), "caja", [0.14, 0.05, 0.1], "rustica")
	_q(l, "cuerno_*", "cabeza", Vector3(0.12, 0.16, 0.0), Vector3(34, 0, -22), "cono", [0.05, 0.008, 0.32, 7], "rustica", Vector3(0, 0.14, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.19, 0.08, 0.0), Vector3(20, 0, -70), "prisma", [0.1, 0.22, 0.04], "granito", Vector3(0, 0.08, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.18, 0.12, -0.12), Vector3(0, -6, 14), "caja", [0.74, 0.07, 0.4], "rustica", Vector3(0.36, 0, 0.06))
	_q(l, "punta_*", "ala_*", Vector3(0.7, 0, 0), Vector3(0, -16, -20), "caja", [0.66, 0.055, 0.34], "granito", Vector3(0.32, 0, 0.08))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0.16 + 0.24 * k, -0.01, 0.24), Vector3(0, -8 * k, 0), "caja", [0.2, 0.045, 0.34], "granito", Vector3(0, 0, 0.14))
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0.12 + 0.2 * k, -0.01, 0.22), Vector3(0, -14 * k, 0), "caja", [0.17, 0.04, 0.32], "rustica", Vector3(0, 0, 0.13))
	_tramo(l, "pata_*", "cuerpo", Vector3(0.15, -0.14, 0.24), Vector3(-30, 0, 6), 0.34, 0.09, 0.055, "granito")
	for k in 3:
		_q(l, "garra_*%d" % k, "pata_*", Vector3(0, -0.33, 0), Vector3(-24, 0, 26 * (k - 1)), "cono", [0.005, 0.026, 0.15, 5], "hueso", Vector3(0, -0.06, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.0, 0.46), Vector3(-14, 0, 0), "cono", [0.11, 0.07, 0.36, 8], "granito", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.32), Vector3(-18, 0, 0), "cono", [0.07, 0.04, 0.34, 8], "granito", Vector3(0, 0, 0.15), Vector3(90, 0, 0))
	_q(l, "punta_cola", "cola_1", Vector3(0, 0, 0.3), NULO, "prisma", [0.2, 0.24, 0.05], "rustica", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.42, 0.04), 0.19)


## Hizo guardia adentro de una garita tantos años que se le pegó. Avanza un paso por turno y nunca llega tarde.
static func _caracol(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.17, 0), NULO, "esfera", [0.4, 0.34], "carne", NULO, NULO, Vector3(1, 1, 2.1))
	for k in 5:
		_q(l, "pliegue_%d" % k, "cuerpo", Vector3(0, -0.04, -0.6 + 0.3 * k), NULO, "esfera", [0.4 - 0.03 * absi(k - 2), 0.24], "carne_oscura", NULO, NULO, Vector3(1.08, 1, 0.42))
	_q(l, "cola", "cuerpo", Vector3(0, -0.06, 0.72), NULO, "cono", [0.2, 0.02, 0.5, 9], "carne", Vector3(0, 0, 0.2), Vector3(90, 0, 0), Vector3(1, 1, 0.5))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.6), Vector3(-24, 0, 0), "cono", [0.25, 0.17, 0.62, 12], "carne", Vector3(0, 0.26, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.56, 0), Vector3(20, 0, 0), "esfera", [0.21, 0.36], "carne", Vector3(0, 0.02, -0.05))
	_q(l, "boca", "cabeza", Vector3(0, -0.07, -0.23), NULO, "caja", [0.17, 0.035, 0.05], "forro")
	_q(l, "labio_*", "cabeza", Vector3(0.09, -0.08, -0.2), NULO, "esfera", [0.05], "carne_oscura")
	_q(l, "cuerno_*", "cabeza", Vector3(0.1, 0.14, -0.06), Vector3(-10, 0, -20), "cono", [0.045, 0.028, 0.44, 8], "carne", Vector3(0, 0.2, 0))
	_q(l, "globo_*", "cuerno_*", Vector3(0, 0.44, 0), NULO, "esfera", [0.075], "marmol")
	_q(l, "ojo_*", "globo_*", Vector3(0, 0, -0.06), NULO, "esfera", [0.032], "ojo")
	_q(l, "quepis", "cabeza", Vector3(0, 0.17, 0.02), Vector3(-6, 0, 0), "cono", [0.17, 0.16, 0.14, 14], "pano_azul", Vector3(0, 0.05, 0))
	_q(l, "visera", "quepis", Vector3(0, 0.0, -0.16), Vector3(-14, 0, 0), "caja", [0.24, 0.02, 0.14], "cuero_negro")
	_q(l, "garita", "cuerpo", Vector3(0, 0.12, 0.16), Vector3(7, 0, 0), "caja", [0.86, 0.12, 0.86], "viga", Vector3(0, 0.0, 0))
	_q(l, "fondo", "garita", Vector3(0, 0.7, 0.38), NULO, "caja", [0.82, 1.36, 0.06], "tabla")
	for k in 4:
		_q(l, "franja_*%d" % k, "garita", Vector3(0.39, 0.2 + 0.34 * k, 0), NULO, "caja", [0.06, 0.335, 0.8], "tabla_roja" if k % 2 == 0 else "tabla_blanca")
	_q(l, "jamba_*", "garita", Vector3(0.34, 0.7, -0.39), NULO, "caja", [0.16, 1.36, 0.06], "tabla_blanca")
	_q(l, "dintel", "garita", Vector3(0, 1.28, -0.39), NULO, "caja", [0.56, 0.2, 0.06], "tabla_roja")
	_q(l, "adentro", "garita", Vector3(0, 0.65, 0.3), NULO, "caja", [0.72, 1.2, 0.04], "forro")
	_q(l, "farol", "garita", Vector3(0, 1.02, -0.05), NULO, "esfera", [0.08], "farol")
	_q(l, "alambre", "farol", Vector3(0, 0.2, 0), NULO, "cono", [0.008, 0.008, 0.32, 4], "hierro")
	_q(l, "techo", "garita", Vector3(0, 1.56, 0), NULO, "prisma", [1.1, 0.4, 1.02], "viga")
	_q(l, "nieve_techo", "techo", Vector3(0, 0.06, 0), NULO, "prisma", [0.94, 0.36, 0.86], "nieve")
	_q(l, "asta", "techo", Vector3(0, 0.18, 0.3), NULO, "cono", [0.02, 0.015, 0.46, 6], "hierro", Vector3(0, 0.2, 0))
	_q(l, "bandera", "asta", Vector3(0, 0.34, 0), NULO, "caja", [0.02, 0.18, 0.3], "pano_rojo", Vector3(0, 0, 0.15))
	_aro(l, "asta", Vector3(0, 0.52, 0), 0.16)


## Cargó cantos toda la vida. Cuando se murió, los cantos siguieron el camino solos, en el orden en que iban.
static func _mula(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.02, 0), NULO, "esfera", [0.36, 0.66], "canto", NULO, NULO, Vector3(1, 1, 1.5))
	_q(l, "grupa", "cuerpo", Vector3(0, 0.04, 0.42), NULO, "esfera", [0.34, 0.6], "canto")
	_q(l, "pecho", "cuerpo", Vector3(0, -0.02, -0.42), NULO, "esfera", [0.32, 0.6], "granito")
	for k in 2:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.14, -0.42 + 0.86 * k), NULO, "esfera", [0.14, 0.46], "canto", Vector3(0, -0.12, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.34, 0), NULO, "capsula", [0.075, 0.44], "granito", Vector3(0, -0.17, 0))
		_q(l, "casco_*%d" % k, "cana_*%d" % k, Vector3(0, -0.46, -0.01), NULO, "cono", [0.12, 0.09, 0.14, 9], "hierro")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.6), Vector3(-38, 0, 0), "capsula", [0.17, 0.7], "canto", Vector3(0, 0.26, 0))
	for k in 5:
		_q(l, "crin_%d" % k, "cuello", Vector3(0, 0.02 + 0.13 * k, 0.17), Vector3(24, 0, 0), "prisma", [0.06, 0.17, 0.1], "pelo_mula")
	_q(l, "cabeza", "cuello", Vector3(0, 0.56, -0.02), Vector3(16, 0, 0), "capsula", [0.15, 0.62], "canto", Vector3(0, 0.0, -0.17), Vector3(74, 0, 0))
	_q(l, "hocico", "cabeza", Vector3(0, -0.07, -0.42), NULO, "esfera", [0.13, 0.22], "granito")
	_q(l, "ollar_*", "hocico", Vector3(0.05, 0.03, -0.11), NULO, "esfera", [0.022], "forro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.13, -0.14), NULO, "caja", [0.14, 0.07, 0.34], "granito", Vector3(0, -0.02, -0.12))
	_q(l, "ojo_*", "cabeza", Vector3(0.125, 0.05, -0.16), NULO, "esfera", [0.034], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.08, 0.1, 0.06), Vector3(16, 0, -16), "cono", [0.05, 0.012, 0.38, 7], "canto", Vector3(0, 0.17, 0))
	_q(l, "cabezada", "cabeza", Vector3(0, -0.03, -0.24), Vector3(74, 0, 0), "toro", [0.125, 0.165], "cuero")
	_q(l, "manta", "cuerpo", Vector3(0, 0.2, 0.06), NULO, "esfera", [0.38, 0.34], "pano_azul", NULO, NULO, Vector3(1.02, 1, 1.05))
	_q(l, "silla", "cuerpo", Vector3(0, 0.36, 0.06), NULO, "caja", [0.36, 0.1, 0.5], "viga")
	_q(l, "alforja_*", "cuerpo", Vector3(0.44, 0.16, 0.06), Vector3(0, 0, 8), "cono", [0.19, 0.25, 0.44, 12], "soga", Vector3(0, -0.16, 0))
	_q(l, "borde_*", "alforja_*", Vector3(0, 0.06, 0), NULO, "toro", [0.2, 0.28], "cuero")
	for k in 4:
		_q(l, "piedra_*%d" % k, "alforja_*", Vector3(0.12 * cos(k * 1.7), 0.09 + 0.03 * (k % 2), 0.12 * sin(k * 1.7)), Vector3(20 * k, 40 * k, 0), "esfera", [0.11, 0.17], "canto" if k % 2 == 0 else "escombro")
	_q(l, "cincha", "cuerpo", Vector3(0, -0.02, 0.06), Vector3(90, 0, 0), "toro", [0.34, 0.385], "cuero")
	_q(l, "cola", "cuerpo", Vector3(0, 0.16, 0.76), Vector3(16, 0, 0), "cono", [0.03, 0.05, 0.4, 7], "soga", Vector3(0, -0.18, 0))
	_q(l, "borla", "cola", Vector3(0, -0.4, 0), NULO, "esfera", [0.08, 0.26], "pelo_mula", Vector3(0, -0.08, 0))
	_aro(l, "cabeza", Vector3(0, 0.36, 0), 0.2)


## La mano que sostenía el hilo aflojó hace mucho. La plomada sigue diciendo dónde queda abajo, y lo dice con golpes.
static func _plomada(l: Array) -> void:
	_q(l, "mano", "raiz", Vector3(0, 2.3, 0), Vector3(-14, 0, 0), "caja", [0.3, 0.12, 0.34], "bronce_verde")
	_q(l, "muneca", "mano", Vector3(0, 0.04, 0.2), Vector3(24, 0, 0), "cono", [0.11, 0.14, 0.26, 10], "bronce_verde", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "puno_camisa", "muneca", Vector3(0, 0, 0.22), NULO, "cono", [0.17, 0.13, 0.12, 12], "pano_azul", NULO, Vector3(90, 0, 0))
	for k in 4:
		_q(l, "dedo_%d" % k, "mano", Vector3(-0.12 + 0.08 * k, 0, -0.16), Vector3(-26, 0, 0), "capsula", [0.035, 0.2], "bronce_verde", Vector3(0, 0, -0.08), Vector3(90, 0, 0))
		_q(l, "falange_%d" % k, "dedo_%d" % k, Vector3(0, 0, -0.17), Vector3(-58, 0, 0), "capsula", [0.03, 0.18], "bronce_verde", Vector3(0, 0, -0.07), Vector3(90, 0, 0))
	_q(l, "pulgar", "mano", Vector3(0.15, -0.04, -0.04), Vector3(-30, 40, 0), "capsula", [0.04, 0.24], "bronce_verde", Vector3(0, 0, -0.1), Vector3(90, 0, 0))
	_q(l, "hilo", "mano", Vector3(0, -0.04, -0.2), Vector3(14, 0, 0), "cono", [0.016, 0.016, 0.78, 6], "soga", Vector3(0, -0.39, 0))
	for k in 3:
		_q(l, "nudo_%d" % k, "hilo", Vector3(0, -0.2 - 0.2 * k, 0), NULO, "esfera", [0.034], "pano_rojo")
	_q(l, "plomo", "hilo", Vector3(0, -0.78, 0), NULO, "cono", [0.26, 0.12, 0.2, 18], "laton", Vector3(0, -0.12, 0))
	_q(l, "argolla", "plomo", Vector3(0, 0.02, 0), Vector3(90, 0, 0), "toro", [0.04, 0.075], "acero")
	_q(l, "panza", "plomo", Vector3(0, -0.34, 0), NULO, "cono", [0.24, 0.26, 0.24, 18], "laton")
	_q(l, "cono_plomo", "plomo", Vector3(0, -0.62, 0), NULO, "cono", [0.03, 0.24, 0.34, 18], "laton")
	_q(l, "punta", "plomo", Vector3(0, -0.86, 0), NULO, "cono", [0.002, 0.03, 0.16, 8], "acero")
	for k in 3:
		_q(l, "marca_%d" % k, "plomo", Vector3(0, -0.2 - 0.14 * k, 0), NULO, "toro", [0.24, 0.275], "bronce")
	_q(l, "globo", "plomo", Vector3(0, -0.34, -0.17), NULO, "esfera", [0.13], "marmol")
	_q(l, "ojo", "globo", Vector3(0, 0, -0.08), NULO, "esfera", [0.075], "ojo_rojo")
	_q(l, "parpado", "globo", Vector3(0, 0.02, 0.0), Vector3(24, 0, 0), "esfera", [0.145, 0.15], "bronce", Vector3(0, 0.07, 0))
	for k in 3:
		_q(l, "orbita_%d" % k, "raiz", Vector3(0, 1.15 + 0.12 * k, 0), Vector3(0, 120 * k, 0))
		_q(l, "nivel_%d" % k, "orbita_%d" % k, Vector3(0, 0, -0.62), Vector3(0, 0, 90), "capsula", [0.045, 0.34], "vidrio")
		_q(l, "burbuja_%d" % k, "nivel_%d" % k, Vector3(0, 0, -0.02), NULO, "esfera", [0.026, 0.07], "burbuja")
		_q(l, "tapon_%d" % k, "nivel_%d" % k, Vector3(0, 0.16, 0), NULO, "cono", [0.052, 0.052, 0.05, 8], "laton")
		_q(l, "tope_%d" % k, "nivel_%d" % k, Vector3(0, -0.16, 0), NULO, "cono", [0.052, 0.052, 0.05, 8], "laton")
	_aro(l, "mano", Vector3(0, 0.24, 0), 0.2)


## Le sacaron el ballestero y le dejaron las patas. Descubrió que apuntar solo es más fácil: nadie la apura.
static func _ballesta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, 0), NULO, "caja", [0.17, 0.16, 1.24], "viga")
	_q(l, "canal", "cuerpo", Vector3(0, 0.09, -0.1), NULO, "caja", [0.07, 0.03, 1.02], "acero")
	_q(l, "culata", "cuerpo", Vector3(0, -0.05, 0.66), Vector3(10, 0, 0), "caja", [0.13, 0.26, 0.26], "viga")
	_q(l, "cantonera", "culata", Vector3(0, 0, 0.14), NULO, "caja", [0.15, 0.28, 0.04], "bronce")
	_q(l, "puente", "cuerpo", Vector3(0, 0.0, -0.58), NULO, "caja", [0.26, 0.2, 0.14], "hierro")
	_q(l, "estribo", "puente", Vector3(0, 0, -0.14), Vector3(0, 0, 0), "toro", [0.08, 0.115], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "pala_*", "puente", Vector3(0.1, 0.02, 0), Vector3(0, -20, 0), "caja", [0.44, 0.09, 0.06], "acero", Vector3(0.22, 0, 0))
	_q(l, "punta_*", "pala_*", Vector3(0.42, 0, 0), Vector3(0, -24, 0), "caja", [0.36, 0.07, 0.05], "acero", Vector3(0.16, 0, 0))
	_q(l, "nuez", "cuerpo", Vector3(0, 0.12, 0.2), NULO, "cono", [0.05, 0.05, 0.1, 10], "hueso", NULO, Vector3(0, 0, 90))
	_q(l, "cuerda_*", "nuez", Vector3(0, 0, 0), Vector3(0, 40, 0), "cono", [0.012, 0.012, 0.92, 5], "soga", Vector3(0.46, 0, 0), Vector3(0, 0, 90))
	_q(l, "virote", "cuerpo", Vector3(0, 0.13, -0.18), NULO, "cono", [0.02, 0.02, 0.74, 6], "tabla", NULO, Vector3(90, 0, 0))
	_q(l, "hierro_virote", "virote", Vector3(0, 0, -0.42), NULO, "cono", [0.045, 0.002, 0.16, 4], "acero", NULO, Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "pluma_%d" % k, "virote", Vector3(0, 0, 0.3), Vector3(0, 0, 120 * k), "caja", [0.01, 0.07, 0.14], "pano_rojo", Vector3(0, 0.05, 0))
	_q(l, "torno", "cuerpo", Vector3(0, 0.02, 0.46), NULO, "cono", [0.07, 0.07, 0.36, 10], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "manivela_*", "torno", Vector3(0.2, 0, 0), NULO, "caja", [0.03, 0.26, 0.05], "hierro", Vector3(0, 0.1, 0))
	_q(l, "mira", "cuerpo", Vector3(0, 0.12, -0.36), NULO, "cono", [0.03, 0.03, 0.2, 6], "hierro", Vector3(0, 0.08, 0))
	_q(l, "anteojo", "mira", Vector3(0, 0.24, 0), NULO, "toro", [0.075, 0.11], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo", "anteojo", Vector3(0, 0, 0), NULO, "esfera", [0.07, 0.14], "ojo_rojo", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "parpado", "anteojo", Vector3(0, 0.07, -0.02), Vector3(-18, 0, 0), "caja", [0.2, 0.04, 0.1], "bronce")
	_q(l, "carcaj", "cuerpo", Vector3(0, -0.2, 0.2), Vector3(70, 0, 0), "cono", [0.09, 0.11, 0.5, 9], "cuero")
	for k in 4:
		_q(l, "reserva_%d" % k, "carcaj", Vector3(0.045 * (-1 if k < 2 else 1), 0.3, 0.045 * (-1 if k % 2 == 0 else 1)), NULO, "cono", [0.014, 0.014, 0.22, 5], "tabla")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.07, -0.04, -0.38), Vector3(14, 0, 42), 0.8, 0.06, 0.045, "viga")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.78, 0), Vector3(-14, 0, -54), 0.74, 0.045, 0.02, "acero")
	_q(l, "rodilla_*0", "cana_*0", NULO, NULO, "esfera", [0.07], "bronce")
	_tramo(l, "pata_t", "cuerpo", Vector3(0, -0.04, 0.5), Vector3(-42, 0, 0), 0.8, 0.06, 0.045, "viga")
	_tramo(l, "cana_t", "pata_t", Vector3(0, -0.78, 0), Vector3(54, 0, 0), 0.74, 0.045, 0.02, "acero")
	_q(l, "rodilla_t", "cana_t", NULO, NULO, "esfera", [0.07], "bronce")
	_aro(l, "anteojo", Vector3(0, 0.22, 0), 0.13)


## Da órdenes que nadie entiende y todos obedecen, él primero. Los palillos son de un hueso que prefiere no mencionar.
static func _tambor(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.82, 0), Vector3(-6, 0, 0), "cono", [0.44, 0.44, 0.66, 20], "pano_azul")
	_q(l, "aro_bajo", "cuerpo", Vector3(0, -0.31, 0), NULO, "cono", [0.48, 0.48, 0.09, 20], "tabla_roja")
	_q(l, "aro_alto", "cuerpo", Vector3(0, 0.31, 0), NULO, "cono", [0.48, 0.48, 0.09, 20], "tabla_roja")
	_q(l, "parche", "cuerpo", Vector3(0, 0.35, 0), NULO, "cono", [0.45, 0.45, 0.03, 20], "parche")
	for k in 12:
		var a := TAU * k / 12.0
		_q(l, "tirante_%d" % k, "cuerpo", Vector3(sin(a) * 0.455, 0, cos(a) * 0.455), Vector3(0, rad_to_deg(a), 0), "caja", [0.018, 0.58, 0.018], "soga", NULO, Vector3(0, 0, 18 if k % 2 == 0 else -18))
	_q(l, "escudo", "cuerpo", Vector3(0, 0.0, -0.44), NULO, "caja", [0.46, 0.42, 0.05], "laton")
	_q(l, "ojo_*", "escudo", Vector3(0.11, 0.08, -0.03), NULO, "esfera", [0.05, 0.08], "ojo")
	_q(l, "ceja_*", "escudo", Vector3(0.11, 0.15, -0.035), Vector3(0, 0, 16), "caja", [0.15, 0.035, 0.03], "hierro")
	_q(l, "bigote_*", "escudo", Vector3(0.02, -0.03, -0.045), Vector3(0, 0, -12), "cono", [0.045, 0.008, 0.22, 7], "pelo_gris", Vector3(0.1, 0, 0), Vector3(0, 0, -90))
	_q(l, "boca", "escudo", Vector3(0, -0.11, -0.03), NULO, "caja", [0.18, 0.05, 0.02], "forro")
	_q(l, "charretera_*", "cuerpo", Vector3(0.48, 0.2, 0), NULO, "esfera", [0.12, 0.14], "laton")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.52, 0.18, 0), Vector3(20, 0, 22), 0.34, 0.075, 0.06, "pano_azul")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.33, 0), Vector3(106, 0, -10), 0.32, 0.06, 0.05, "pano_azul")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.34, 0), NULO, "esfera", [0.07], "lana")
	_q(l, "palo_*", "mano_*", Vector3(0, -0.02, 0), Vector3(-76, 0, -18), "cono", [0.022, 0.016, 0.46, 7], "hueso", Vector3(0, -0.2, 0))
	_q(l, "bolita_*", "palo_*", Vector3(0, -0.44, 0), NULO, "esfera", [0.045], "hueso")
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.18, -0.33, 0), Vector3(6, 0, 0), 0.24, 0.1, 0.08, "pano_gris")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.22, 0), NULO, 0.2, 0.08, 0.07, "cuero_negro")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.215, -0.06), NULO, "caja", [0.15, 0.09, 0.28], "cuero_negro")
	_q(l, "morrion", "cuerpo", Vector3(0, 0.38, 0.1), Vector3(8, 0, 6), "cono", [0.15, 0.17, 0.3, 14], "cuero_negro", Vector3(0, 0.14, 0))
	_q(l, "penacho", "morrion", Vector3(0, 0.28, -0.12), Vector3(-10, 0, 0), "esfera", [0.06, 0.26], "pluma_roja", Vector3(0, 0.12, 0))
	_q(l, "chapa", "morrion", Vector3(0, 0.14, -0.155), NULO, "caja", [0.12, 0.12, 0.03], "laton")
	_aro(l, "morrion", Vector3(0, 0.5, 0), 0.17)


## Media estatua de un mariscal que nunca pisó el norte. Como no tiene piernas, avanza a saltos con pedestal y todo.
static func _mariscal(l: Array) -> void:
	_q(l, "base", "raiz", NULO, NULO, "caja", [0.98, 0.16, 0.98], "granito", Vector3(0, 0.08, 0))
	_q(l, "dado", "base", Vector3(0, 0.16, 0), NULO, "caja", [0.78, 0.62, 0.78], "marmol_sucio", Vector3(0, 0.31, 0))
	_q(l, "cornisa", "dado", Vector3(0, 0.62, 0), NULO, "caja", [0.92, 0.12, 0.92], "granito", Vector3(0, 0.06, 0))
	_q(l, "placa", "dado", Vector3(0, 0.33, -0.4), NULO, "caja", [0.5, 0.3, 0.03], "laton")
	for k in 3:
		_q(l, "letra_%d" % k, "placa", Vector3(0, 0.08 - 0.08 * k, -0.018), NULO, "caja", [0.38 - 0.09 * (k % 2), 0.022, 0.01], "junta")
	_q(l, "grieta", "dado", Vector3(0.27, 0.3, -0.395), Vector3(0, 0, 24), "caja", [0.02, 0.5, 0.01], "junta")
	_q(l, "torso", "cornisa", Vector3(0, 0.12, 0), NULO, "cono", [0.38, 0.32, 0.56, 14], "marmol", Vector3(0, 0.28, 0), NULO, Vector3(1.15, 1, 0.78))
	_q(l, "banda", "torso", Vector3(0, 0.32, 0), Vector3(0, 0, 44), "caja", [0.13, 0.86, 0.64], "pano_rojo")
	_q(l, "hombros", "torso", Vector3(0, 0.56, 0), NULO, "esfera", [0.4, 0.34], "marmol", NULO, NULO, Vector3(1.15, 1, 0.75))
	_q(l, "charretera_*", "hombros", Vector3(0.42, 0.06, 0), Vector3(0, 0, -12), "esfera", [0.16, 0.13], "laton")
	for k in 3:
		_q(l, "fleco_*%d" % k, "charretera_*", Vector3(0.1, -0.06, -0.09 + 0.09 * k), Vector3(0, 0, 10), "caja", [0.035, 0.12, 0.05], "laton", Vector3(0, -0.04, 0))
		_q(l, "medalla_%d" % k, "torso", Vector3(-0.22 + 0.11 * k, 0.4, -0.27), Vector3(-6, 0, 0), "cono", [0.045, 0.045, 0.025, 10], "laton", NULO, Vector3(90, 0, 0))
	_tramo(l, "brazo_d", "hombros", Vector3(0.42, 0, 0), Vector3(20, 0, 16), 0.4, 0.13, 0.1, "marmol")
	_tramo(l, "antebrazo_d", "brazo_d", Vector3(0, -0.38, 0), Vector3(70, 0, -8), 0.36, 0.1, 0.08, "marmol")
	_q(l, "mano_d", "antebrazo_d", Vector3(0, -0.38, 0), NULO, "caja", [0.13, 0.14, 0.13], "marmol")
	_q(l, "sable", "mano_d", Vector3(0, -0.02, -0.02), Vector3(-10, 0, 0), "caja", [0.05, 0.16, 0.05], "cuero_negro")
	_q(l, "guarda", "sable", Vector3(0, 0.0, -0.08), NULO, "toro", [0.06, 0.09], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "hoja", "sable", Vector3(0, 0, -0.08), Vector3(6, 0, 0), "caja", [0.025, 0.09, 0.62], "acero", Vector3(0, 0, -0.33))
	_q(l, "punta_hoja", "hoja", Vector3(0, 0.0, -0.64), Vector3(9, 0, 0), "prisma", [0.09, 0.42, 0.024], "acero", Vector3(0, 0, -0.2), Vector3(0, -90, 90))
	_tramo(l, "brazo_i", "hombros", Vector3(-0.42, 0, 0), Vector3(-24, 0, -30), 0.36, 0.13, 0.1, "marmol")
	_tramo(l, "antebrazo_i", "brazo_i", Vector3(0, -0.34, 0), Vector3(50, 0, 78), 0.32, 0.1, 0.08, "marmol")
	_q(l, "cuello", "hombros", Vector3(0, 0.14, 0), NULO, "cono", [0.14, 0.12, 0.16, 10], "marmol", Vector3(0, 0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.14, -0.02), NULO, "esfera", [0.18, 0.44], "marmol", Vector3(0, 0.16, 0))
	_q(l, "nariz", "cabeza", Vector3(0, 0.15, -0.18), NULO, "prisma", [0.06, 0.13, 0.08], "marmol")
	_q(l, "ojo_*", "cabeza", Vector3(0.07, 0.2, -0.155), NULO, "esfera", [0.03], "ojo_frio")
	_q(l, "bigote_*", "cabeza", Vector3(0.015, 0.075, -0.17), Vector3(0, -14, -16), "cono", [0.045, 0.006, 0.22, 7], "marmol_sucio", Vector3(0.1, 0, 0), Vector3(0, 0, -90))
	_q(l, "bicornio", "cabeza", Vector3(0, 0.36, 0), Vector3(-4, 0, 0), "esfera", [0.36, 0.3], "marmol_sucio", NULO, NULO, Vector3(1, 1, 0.46))
	_q(l, "escarapela", "bicornio", Vector3(0, 0.06, -0.155), NULO, "cono", [0.06, 0.06, 0.02, 12], "pano_rojo", NULO, Vector3(90, 0, 0))
	_q(l, "paloma", "bicornio", Vector3(-0.14, 0.17, 0), Vector3(0, 40, 0), "esfera", [0.075, 0.12], "pelo_gris", NULO, NULO, Vector3(0.8, 1, 1.4))
	_q(l, "cabeza_paloma", "paloma", Vector3(0, 0.08, -0.08), NULO, "esfera", [0.04], "pelo_gris")
	_aro(l, "bicornio", Vector3(0, 0.34, 0), 0.2)


## La Contraguardia guardaba los arietes acostados. Uno se despertó con seis patas y no volvió a dejarse cargar.
static func _ariete(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.555, 0), NULO, "esfera", [0.52, 0.6], "quitina", NULO, NULO, Vector3(1, 1, 1.42))
	_q(l, "elitro_*", "cuerpo", Vector3(0.02, 0.1, 0.1), Vector3(0, 0, -6), "esfera", [0.42, 0.62], "quitina_lomo", Vector3(0.22, 0, 0.06), NULO, Vector3(0.75, 1, 1.5))
	for k in 3:
		_q(l, "nervio_*%d" % k, "elitro_*", Vector3(0.14 + 0.1 * k, 0.28 - 0.07 * k, 0.08), Vector3(0, 0, -20 - 14 * k), "caja", [0.03, 0.04, 0.9 - 0.14 * k], "bronce")
	_q(l, "sutura", "cuerpo", Vector3(0, 0.36, 0.14), NULO, "caja", [0.04, 0.1, 1.02], "bronce")
	_q(l, "torax", "cuerpo", Vector3(0, 0.04, -0.6), NULO, "esfera", [0.42, 0.56], "quitina", NULO, NULO, Vector3(1, 1, 0.7))
	_q(l, "collar", "torax", Vector3(0, 0, -0.18), Vector3(90, 0, 0), "toro", [0.27, 0.35], "bronce")
	_q(l, "ariete", "torax", Vector3(0, 0.12, -0.14), Vector3(-4, 0, 0), "cono", [0.15, 0.17, 0.92, 12], "viga", Vector3(0, 0, -0.42), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "zuncho_%d" % k, "ariete", Vector3(0, 0, -0.2 - 0.24 * k), Vector3(90, 0, 0), "toro", [0.145, 0.195], "hierro")
	_q(l, "testa", "ariete", Vector3(0, 0, -0.96), NULO, "caja", [0.34, 0.34, 0.24], "hierro")
	_q(l, "frente", "testa", Vector3(0, 0, -0.14), NULO, "cono", [0.17, 0.09, 0.12, 8], "acero", NULO, Vector3(-90, 0, 0))
	_q(l, "cuerno_*", "testa", Vector3(0.17, 0.08, 0.02), Vector3(0, 0, -50), "cono", [0.06, 0.03, 0.2, 7], "bronce", Vector3(0, 0.08, 0))
	_q(l, "rulo_*", "cuerno_*", Vector3(0, 0.17, 0), Vector3(0, 0, 100), "cono", [0.032, 0.006, 0.2, 7], "bronce", Vector3(0, 0.08, 0))
	_q(l, "cabeza", "torax", Vector3(0, -0.14, -0.24), NULO, "esfera", [0.2, 0.26], "quitina")
	_q(l, "ojo_*", "cabeza", Vector3(0.15, 0.05, -0.1), NULO, "esfera", [0.05], "ojo_rojo")
	_q(l, "mandibula_*", "cabeza", Vector3(0.08, -0.05, -0.15), Vector3(0, 14, 0), "cono", [0.045, 0.008, 0.22, 6], "hueso", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_tramo(l, "antena_*", "cabeza", Vector3(0.1, 0.08, -0.12), Vector3(80, -30, 0), 0.34, 0.014, 0.008, "quitina")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.38, -0.08, -0.46 + 0.42 * k), Vector3(0, 30 - 30 * k, 104), 0.44, 0.075, 0.055, "quitina")
		_tramo(l, "tibia_*%d" % k, "pata_*%d" % k, Vector3(0, -0.43, 0), Vector3(0, 0, -86), 0.6, 0.055, 0.02, "quitina_lomo")
		_q(l, "espolon_*%d" % k, "tibia_*%d" % k, Vector3(0.03, -0.2, 0), Vector3(0, 0, -120), "cono", [0.02, 0.003, 0.12, 5], "hueso", Vector3(0, 0.05, 0))
	for k in 2:
		_q(l, "manija_*%d" % k, "cuerpo", Vector3(0.44, 0.22, -0.16 + 0.5 * k), Vector3(0, 0, 50), "toro", [0.07, 0.1], "hierro", NULO, Vector3(90, 0, 0))
	_aro(l, "torax", Vector3(0, 0.62, 0), 0.24)


## Le dijeron «ya te relevan». Se congeló parado, con la vela prendida, y sigue pidiéndole la contraseña al viento.
static func _centinela(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.92, 0), NULO, "caja", [0.34, 0.2, 0.24], "pano_gris")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.04, 0), NULO, 0.44, 0.105, 0.085, "pano_gris")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.42, 0), NULO, 0.4, 0.09, 0.075, "cuero_negro")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.41, -0.05), NULO, "caja", [0.14, 0.1, 0.3], "cuero_negro")
	_q(l, "escarcha_*", "pierna_*", Vector3(0, -0.24, 0), NULO, "cono", [0.13, 0.08, 0.3, 7], "escarcha")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(4, 0, 0), "cono", [0.2, 0.25, 0.56, 12], "pano_azul", Vector3(0, 0.27, 0), NULO, Vector3(1, 1, 0.72))
	_q(l, "correa", "torso", Vector3(0, 0.3, 0), Vector3(0, 0, -38), "caja", [0.07, 0.62, 0.38], "cuero")
	_q(l, "hebilla", "correa", Vector3(0, 0, -0.195), NULO, "caja", [0.09, 0.09, 0.02], "laton")
	_q(l, "capote", "torso", Vector3(0, 0.53, 0.04), Vector3(-5, 0, 0), "cono", [0.42, 0.23, 0.96, 12], "pano_gris", Vector3(0, -0.46, 0.06), NULO, Vector3(1, 1, 0.66))
	_q(l, "vuelo", "capote", Vector3(0, -0.88, 0.2), NULO, "cono", [0.4, 0.36, 0.34, 10], "congelado", Vector3(0, -0.1, -0.1), NULO, Vector3(1, 1, 0.6))
	for k in 5:
		_q(l, "carambano_%d" % k, "vuelo", Vector3(-0.3 + 0.15 * k, -0.22, 0.02 * absi(k - 2)), NULO, "cono", [0.004, 0.026, 0.2 - 0.03 * (k % 2), 5], "hielo", Vector3(0, -0.08, 0))
	_q(l, "hombro_*", "torso", Vector3(0.25, 0.5, 0), NULO, "esfera", [0.12, 0.18], "nieve")
	_tramo(l, "brazo_*", "torso", Vector3(0.26, 0.48, 0), Vector3(14, 0, 8), 0.34, 0.08, 0.065, "pano_azul")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.32, 0), Vector3(64, 0, -10), 0.3, 0.065, 0.055, "pano_azul")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "esfera", [0.06], "congelado")
	_q(l, "asta", "mano_d", Vector3(0, 0, 0), Vector3(-82, 0, 2), "cono", [0.024, 0.024, 2.1, 7], "viga", Vector3(0, 0.1, 0))
	_q(l, "moharra", "asta", Vector3(0, 1.14, 0), NULO, "prisma", [0.09, 0.36, 0.03], "acero", Vector3(0, 0.16, 0))
	_q(l, "hacha", "asta", Vector3(0, 1.02, -0.04), NULO, "caja", [0.03, 0.32, 0.24], "acero", Vector3(0, 0, -0.12))
	_q(l, "filo", "hacha", Vector3(0, 0, -0.24), NULO, "prisma", [0.42, 0.08, 0.03], "acero", NULO, Vector3(0, -90, 90))
	_q(l, "gancho", "asta", Vector3(0, 1.04, 0.04), Vector3(64, 0, 0), "cono", [0.032, 0.005, 0.26, 6], "acero", Vector3(0, 0.12, 0))
	_q(l, "cordon", "asta", Vector3(0, 0.86, 0), NULO, "cono", [0.055, 0.03, 0.16, 8], "pano_rojo")
	_q(l, "farol", "mano_i", Vector3(0, -0.16, -0.02), Vector3(-76, 0, 0), "caja", [0.13, 0.18, 0.13], "farol")
	_q(l, "tapa_farol", "farol", Vector3(0, 0.12, 0), NULO, "cono", [0.11, 0.02, 0.08, 6], "hierro")
	_q(l, "cabeza", "torso", Vector3(0, 0.62, 0), Vector3(-4, 0, 0), "esfera", [0.13, 0.31], "congelado", Vector3(0, 0.12, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.05, 0.14, -0.115), NULO, "esfera", [0.024], "ojo_frio")
	_q(l, "barba", "cabeza", Vector3(0, 0.02, -0.09), Vector3(-8, 0, 0), "cono", [0.02, 0.1, 0.26, 8], "hielo", Vector3(0, -0.08, 0))
	_q(l, "bufanda", "cabeza", Vector3(0, -0.02, 0), NULO, "toro", [0.09, 0.17], "pano_rojo")
	_q(l, "casco", "cabeza", Vector3(0, 0.2, 0), NULO, "esfera", [0.165, 0.24], "hierro", Vector3(0, 0.02, 0))
	_q(l, "ala_casco", "casco", Vector3(0, -0.02, 0), NULO, "cono", [0.23, 0.16, 0.05, 16], "hierro")
	_q(l, "nieve_casco", "casco", Vector3(0, 0.12, 0), NULO, "esfera", [0.1, 0.08], "nieve")
	_aro(l, "casco", Vector3(0, 0.3, 0), 0.17)


## Se tragó la corneta una mañana en que el corneta no quiso levantarse. Desde entonces amanece cuando él dice.
static func _gallo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0), Vector3(-14, 0, 0), "esfera", [0.34, 0.6], "pluma_roja", NULO, NULO, Vector3(0.92, 1, 1.32))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.04, -0.26), NULO, "esfera", [0.29, 0.56], "pluma_oro")
	_q(l, "ala_*", "cuerpo", Vector3(0.27, 0.1, -0.06), Vector3(4, 0, -8), "esfera", [0.24, 0.4], "pluma_negra", Vector3(0.02, -0.06, 0.12), NULO, Vector3(0.3, 1, 1.4))
	for k in 3:
		_q(l, "remera_*%d" % k, "ala_*", Vector3(0.05, -0.02 - 0.07 * k, 0.32), Vector3(-10 - 8 * k, 0, 0), "caja", [0.03, 0.09, 0.32], "pluma_oro" if k == 1 else "pluma_negra", Vector3(0, 0, 0.12))
	for k in 6:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(0.05 * (k % 2) - 0.025, 0.16, 0.38), Vector3(12 + 13 * k, 14 * (1 if k % 2 == 0 else -1), 0), "caja", [0.045, 0.62 - 0.04 * k, 0.12], "pluma_negra" if k % 2 == 0 else "bronce_verde", Vector3(0, 0.28, 0))
		_q(l, "punta_cola_%d" % k, "cola_%d" % k, Vector3(0, 0.56 - 0.04 * k, 0), Vector3(42, 0, 0), "caja", [0.04, 0.3, 0.1], "pluma_negra" if k % 2 == 0 else "bronce_verde", Vector3(0, 0.13, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.16, -0.36), Vector3(2, 0, 0), "cono", [0.22, 0.11, 0.5, 12], "pluma_oro", Vector3(0, 0.22, 0))
	for k in 3:
		_q(l, "vuelta_%d" % k, "cuello", Vector3(0, 0.12 + 0.11 * k, -0.02), Vector3(18, 0, 0), "toro", [0.17 - 0.03 * k, 0.215 - 0.03 * k], "laton")
	_q(l, "cabeza", "cuello", Vector3(0, 0.48, -0.02), Vector3(12, 0, 0), "esfera", [0.13, 0.27], "pluma_oro", Vector3(0, 0.05, 0))
	_q(l, "corneta", "cabeza", Vector3(0, 0.03, -0.1), NULO, "cono", [0.045, 0.06, 0.2, 12], "laton", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "campana", "corneta", Vector3(0, 0, -0.17), NULO, "cono", [0.06, 0.2, 0.2, 16], "laton", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "garganta", "campana", Vector3(0, 0, -0.194), NULO, "cono", [0.17, 0.17, 0.01, 14], "forro", NULO, Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.09, -0.05), NULO, "esfera", [0.036], "ojo_rojo")
	for k in 4:
		_q(l, "cresta_%d" % k, "cabeza", Vector3(0, 0.17 - 0.012 * k * k, -0.09 + 0.07 * k), Vector3(8 * k, 0, 0), "prisma", [0.09, 0.15, 0.035], "cresta", Vector3(0, 0.05, 0), Vector3(0, 90, 0))
	_q(l, "barbilla_*", "cabeza", Vector3(0.035, -0.06, -0.09), NULO, "esfera", [0.04, 0.15], "cresta", Vector3(0, -0.05, 0))
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.14, -0.2, 0.02), Vector3(8, 0, 0), 0.28, 0.12, 0.05, "pluma_roja")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.26, 0), Vector3(12, 0, 0), 0.4, 0.034, 0.028, "pico")
	for k in 3:
		_q(l, "dedo_*%d" % k, "pierna_*", Vector3(0, -0.39, 0), Vector3(-6, 28 * (k - 1), 0), "cono", [0.028, 0.008, 0.2, 5], "pico", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "espolon_*", "pierna_*", Vector3(0, -0.24, 0.03), Vector3(58, 0, 0), "cono", [0.026, 0.002, 0.24, 6], "acero", Vector3(0, 0.1, 0))
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.16)


## Ciento doce inviernos hirviendo la misma sopa. A la décima quiso salir; a la número cien aprendió a caminar.
static func _marmita(l: Array) -> void:
	_q(l, "olla", "raiz", Vector3(0, 0.69, 0), NULO, "esfera", [0.52, 0.86], "hierro")
	_q(l, "borde", "olla", Vector3(0, 0.36, 0), NULO, "cono", [0.42, 0.48, 0.14, 20], "hierro")
	_q(l, "labio_olla", "olla", Vector3(0, 0.42, 0), NULO, "toro", [0.4, 0.51], "oxido")
	_q(l, "sopa", "olla", Vector3(0, 0.44, 0), NULO, "cono", [0.42, 0.42, 0.03, 20], "caldo")
	for k in 4:
		_q(l, "burbuja_%d" % k, "sopa", Vector3(0.22 * cos(k * 1.9), 0.02, 0.22 * sin(k * 1.9)), NULO, "esfera", [0.06 + 0.02 * (k % 2)], "caldo")
	_q(l, "hueso_sopa", "sopa", Vector3(0.12, 0.06, 0.14), Vector3(30, 40, 60), "capsula", [0.035, 0.36], "hueso")
	_q(l, "zanahoria", "sopa", Vector3(-0.16, 0.04, 0.16), Vector3(0, 20, 118), "cono", [0.05, 0.01, 0.24, 7], "pluma_oro")
	_q(l, "tapa", "olla", Vector3(0, 0.46, 0.4), Vector3(38, 0, 0), "cono", [0.46, 0.12, 0.14, 18], "oxido", Vector3(0, 0.05, -0.36))
	_q(l, "perilla", "tapa", Vector3(0, 0.16, -0.36), NULO, "esfera", [0.07], "tabla_roja")
	_q(l, "ojo_*", "olla", Vector3(0.17, 0.14, -0.46), NULO, "esfera", [0.07, 0.1], "brasa")
	_q(l, "remache_*", "olla", Vector3(0.36, 0.2, -0.35), NULO, "esfera", [0.04], "acero")
	_q(l, "boca", "olla", Vector3(0, -0.08, -0.47), Vector3(10, 0, 0), "caja", [0.46, 0.09, 0.08], "forro")
	for k in 4:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.165 + 0.11 * k, 0.03 if k % 2 == 0 else -0.03, -0.03), NULO, "caja", [0.055, 0.05, 0.04], "acero")
	_q(l, "asa_*", "olla", Vector3(0.52, 0.18, 0), Vector3(0, 0, 14), "toro", [0.08, 0.125], "oxido", NULO, Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "olla", Vector3(0.3, -0.24, -0.26 + 0.52 * k), Vector3(12 - 24 * k, 0, 14), 0.38, 0.1, 0.06, "hierro")
		_q(l, "garra_*%d" % k, "pata_*%d" % k, Vector3(0, -0.41, -0.05), Vector3(-12 + 24 * k, 0, -14), "caja", [0.18, 0.1, 0.26], "oxido")
	_tramo(l, "cola_0", "olla", Vector3(0, 0.1, 0.5), Vector3(-116, 0, 0), 0.42, 0.045, 0.04, "tabla")
	_tramo(l, "cola_1", "cola_0", Vector3(0, -0.4, 0), Vector3(-52, 0, 0), 0.42, 0.04, 0.035, "tabla")
	_q(l, "cucharon", "cola_1", Vector3(0, -0.46, 0), Vector3(180, 0, 0), "cono", [0.1, 0.18, 0.15, 14], "acero", Vector3(0, 0.06, 0))
	_q(l, "sorbo", "cucharon", Vector3(0, 0.12, 0), NULO, "cono", [0.16, 0.16, 0.025, 14], "caldo")
	for k in 3:
		_q(l, "ascua_%d" % k, "olla", Vector3(-0.16 + 0.16 * k, -0.42, 0.06 * (k % 2)), NULO, "esfera", [0.075, 0.1], "brasa" if k == 1 else "carbon")
	_aro(l, "olla", Vector3(0, 0.9, 0), 0.26)


## Un pedazo de la cara de adentro de la montaña. Empujó tanto que se le quedaron las manos marcadas, y después la cara.
static func _empujador(l: Array) -> void:
	_q(l, "losa", "raiz", Vector3(0, 1.275, 0), Vector3(-8, 0, 0), "caja", [1.5, 1.9, 0.42], "rustica")
	for k in 3:
		_q(l, "hilada_%d" % k, "losa", Vector3(0, -0.58 + 0.56 * k, 0), NULO, "caja", [1.52, 0.035, 0.44], "junta")
	for k in 4:
		_q(l, "colgajo_%d" % k, "losa", Vector3(-0.6 + 0.4 * k, 0.98, 0.02), Vector3(6, 0, 14 * (k % 2) - 7), "caja", [0.38, 0.3 + 0.12 * (k % 2), 0.36], "sillar" if k % 2 == 0 else "rustica")
	_q(l, "cara", "losa", Vector3(0, 0.38, -0.23), NULO, "esfera", [0.4, 0.86], "granito", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "cuenca_*", "cara", Vector3(0.15, 0.1, -0.12), NULO, "esfera", [0.1, 0.13], "junta", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "ojo_*", "cuenca_*", Vector3(0, 0, -0.04), NULO, "esfera", [0.035], "ojo_frio")
	_q(l, "ceja_*", "cara", Vector3(0.15, 0.22, -0.13), Vector3(0, 0, 18), "caja", [0.25, 0.07, 0.1], "granito")
	_q(l, "nariz", "cara", Vector3(0, 0.0, -0.17), NULO, "prisma", [0.13, 0.26, 0.13], "granito")
	_q(l, "boca", "cara", Vector3(0, -0.23, -0.11), NULO, "esfera", [0.13, 0.13], "junta", NULO, NULO, Vector3(1, 1, 0.4))
	_tramo(l, "brazo_*", "losa", Vector3(0.78, 0.34, -0.06), Vector3(34, 0, 14), 0.62, 0.2, 0.17, "sillar")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.6, 0), Vector3(44, 0, -16), 0.6, 0.18, 0.16, "granito")
	_q(l, "palma_*", "antebrazo_*", Vector3(0, -0.64, 0), Vector3(-6, 0, 0), "caja", [0.46, 0.18, 0.48], "sillar")
	for k in 4:
		_q(l, "dedo_*%d" % k, "palma_*", Vector3(-0.165 + 0.11 * k, -0.05, -0.24), Vector3(6, 0, 0), "caja", [0.1, 0.14, 0.3], "granito", Vector3(0, 0, -0.13))
	_q(l, "pulgar_*", "palma_*", Vector3(-0.24, -0.04, 0.02), Vector3(0, 40, 0), "caja", [0.12, 0.13, 0.28], "granito", Vector3(0, 0, -0.12))
	_tramo(l, "muslo_*", "losa", Vector3(0.38, -0.84, 0.04), Vector3(8, 0, 0), 0.28, 0.21, 0.19, "sillar")
	_q(l, "pie_*", "muslo_*", Vector3(0, -0.35, -0.06), NULO, "caja", [0.46, 0.18, 0.62], "granito")
	for k in 3:
		_q(l, "raiz_%d" % k, "losa", Vector3(-0.5 + 0.5 * k, -0.2 * (k % 2), 0.24), Vector3(0, 0, 24 - 24 * k), "cono", [0.02, 0.07, 0.8, 6], "carbon", Vector3(0, -0.2, 0))
		_q(l, "marca_%d" % k, "losa", Vector3(-0.58 + 0.12 * k, -0.42, -0.215), NULO, "caja", [0.03, 0.26, 0.02], "marmol")
	_q(l, "marca_3", "losa", Vector3(-0.46, -0.42, -0.218), Vector3(0, 0, 62), "caja", [0.03, 0.44, 0.02], "marmol")
	_aro(l, "losa", Vector3(0, 1.42, 0), 0.3)


## El reglamento decía que las botas no abandonan el puesto. Los pies, en cambio, no estaban mencionados.
static func _botas(l: Array) -> void:
	_q(l, "bota_*", "raiz", Vector3(0.2, 0.14, 0), NULO, "caja", [0.26, 0.16, 0.6], "cuero_negro", Vector3(0, 0.02, -0.06))
	_q(l, "suela_*", "bota_*", Vector3(0, -0.1, -0.06), NULO, "caja", [0.3, 0.07, 0.66], "cuero")
	_q(l, "taco_*", "bota_*", Vector3(0, -0.105, 0.2), NULO, "caja", [0.27, 0.07, 0.18], "hierro")
	_q(l, "puntera_*", "bota_*", Vector3(0, 0.0, -0.34), NULO, "esfera", [0.145, 0.25], "cuero_negro", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "labio_*", "puntera_*", Vector3(0, -0.055, -0.1), NULO, "caja", [0.2, 0.05, 0.13], "forro")
	for k in 3:
		_q(l, "clavo_*%d" % k, "labio_*", Vector3(-0.06 + 0.06 * k, 0.02, -0.065), NULO, "cono", [0.004, 0.017, 0.06, 5], "acero")
	_q(l, "cana_*", "bota_*", Vector3(0, 0.06, 0.1), Vector3(4, 0, 0), "cono", [0.15, 0.17, 0.66, 14], "cuero_negro", Vector3(0, 0.32, 0))
	_q(l, "vuelta_*", "cana_*", Vector3(0, 0.6, 0), NULO, "cono", [0.18, 0.2, 0.17, 14], "cuero")
	_q(l, "adentro_*", "cana_*", Vector3(0, 0.655, 0), NULO, "cono", [0.17, 0.17, 0.07, 14], "forro")
	_q(l, "ojo_*", "adentro_*", Vector3(0, 0.05, -0.06), NULO, "esfera", [0.045], "ojo_frio")
	_q(l, "media_*", "cana_*", Vector3(0, 0.66, 0.06), Vector3(24, 0, 0), "capsula", [0.1, 0.36], "lana", Vector3(0, 0.02, 0))
	for k in 4:
		_q(l, "cordon_*%d" % k, "cana_*", Vector3(0, 0.08 + 0.12 * k, -0.15), Vector3(0, 0, 14 if k % 2 == 0 else -14), "caja", [0.17, 0.022, 0.03], "soga")
		_q(l, "ojal_*%d" % k, "cana_*", Vector3(0.08, 0.08 + 0.12 * k, -0.14), NULO, "esfera", [0.018], "laton")
	_q(l, "mono_*", "cana_*", Vector3(0.0, 0.02, -0.17), Vector3(20, 0, 60), "cono", [0.014, 0.008, 0.2, 5], "soga", Vector3(0, 0.1, 0))
	_q(l, "tirador_*", "cana_*", Vector3(0, 0.56, 0.18), NULO, "caja", [0.05, 0.14, 0.03], "pano_rojo")
	_q(l, "espuela_*", "bota_*", Vector3(0, 0.02, 0.26), NULO, "caja", [0.05, 0.05, 0.12], "laton", Vector3(0, 0, 0.04))
	_q(l, "rueda_*", "espuela_*", Vector3(0, 0, 0.13), NULO, "cono", [0.07, 0.07, 0.02, 6], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "nieve_*", "puntera_*", Vector3(0, 0.12, 0.0), NULO, "esfera", [0.1, 0.06], "nieve")
	_aro(l, "cana_d", Vector3(-0.2, 1.1, 0), 0.2)


## Lo armaron contra un muro que ya no está. Sin nada que lo sostenga, sostiene su propia opinión.
static func _andamio(l: Array) -> void:
	_q(l, "marco", "raiz", Vector3(0, 1.05, 0))
	_q(l, "piso_bajo", "marco", Vector3(0, 0.0, 0), NULO, "caja", [1.24, 0.07, 0.72], "tabla")
	_q(l, "piso_alto", "marco", Vector3(0, 1.0, 0), Vector3(0, 0, 3), "caja", [1.3, 0.07, 0.76], "tabla")
	for k in 2:
		_q(l, "parante_*%d" % k, "marco", Vector3(0.55, 0.0, -0.3 + 0.6 * k), NULO, "cono", [0.05, 0.045, 1.36, 8], "viga", Vector3(0, 0.62, 0))
		_tramo(l, "pata_*%d" % k, "marco", Vector3(0.55, -0.04, -0.3 + 0.6 * k), Vector3(0, 0, 4), 0.52, 0.055, 0.05, "viga")
		_q(l, "atadura_*%d" % k, "pata_*%d" % k, NULO, NULO, "esfera", [0.085, 0.12], "soga")
		_tramo(l, "zanco_*%d" % k, "pata_*%d" % k, Vector3(0, -0.5, 0), Vector3(0, 0, -4), 0.48, 0.05, 0.04, "viga")
		_q(l, "calce_*%d" % k, "zanco_*%d" % k, Vector3(0, -0.47, 0), NULO, "caja", [0.2, 0.07, 0.2], "tabla")
		_q(l, "nudo_*%d" % k, "marco", Vector3(0.55, 1.0, -0.3 + 0.6 * k), NULO, "esfera", [0.085, 0.13], "soga")
	_q(l, "cruz_a", "marco", Vector3(0, 0.5, -0.35), Vector3(0, 0, 47), "cono", [0.03, 0.03, 1.46, 6], "viga")
	_q(l, "cruz_b", "marco", Vector3(0, 0.5, 0.35), Vector3(0, 0, -47), "cono", [0.03, 0.03, 1.46, 6], "viga")
	_q(l, "cara", "marco", Vector3(0, 0.62, -0.42), Vector3(0, 0, -5), "caja", [0.52, 0.42, 0.05], "tabla_blanca")
	_q(l, "ojo_*", "cara", Vector3(0.12, 0.06, -0.035), NULO, "esfera", [0.05], "ojo")
	_q(l, "boca", "cara", Vector3(0.02, -0.11, -0.03), Vector3(0, 0, 8), "caja", [0.28, 0.04, 0.02], "junta")
	for k in 3:
		_q(l, "clavo_%d" % k, "boca", Vector3(-0.09 + 0.09 * k, 0, -0.01), NULO, "cono", [0.012, 0.012, 0.09, 5], "oxido")
	_q(l, "brazo_d", "marco", Vector3(0.64, 0.86, -0.1), Vector3(-20, 0, -10), "caja", [0.05, 0.05, 0.05], "soga")
	_q(l, "tablon", "brazo_d", Vector3(0, 0, 0), Vector3(-30, 0, 0), "caja", [0.24, 0.06, 1.5], "tabla", Vector3(0.04, 0, -0.4))
	_q(l, "punta_tablon", "tablon", Vector3(0.04, 0, -1.16), NULO, "caja", [0.26, 0.09, 0.06], "hierro")
	_q(l, "escalera", "marco", Vector3(-0.68, 0.1, 0.0), Vector3(0, 0, 8))
	_q(l, "larguero_a", "escalera", Vector3(0, 0.35, -0.17), NULO, "caja", [0.05, 1.5, 0.05], "viga")
	_q(l, "larguero_b", "escalera", Vector3(0, 0.35, 0.17), NULO, "caja", [0.05, 1.5, 0.05], "viga")
	for k in 5:
		_q(l, "peldano_%d" % k, "escalera", Vector3(0, -0.25 + 0.3 * k, 0), NULO, "cono", [0.022, 0.022, 0.34, 6], "tabla", NULO, Vector3(90, 0, 0))
	_q(l, "roldana", "piso_alto", Vector3(0.74, 0.0, 0.1), NULO, "cono", [0.1, 0.1, 0.06, 12], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "soga", "roldana", Vector3(0.02, -0.06, 0), NULO, "cono", [0.014, 0.014, 0.5, 5], "soga", Vector3(0, -0.25, 0))
	_q(l, "balde", "soga", Vector3(0, -0.5, 0), NULO, "cono", [0.1, 0.13, 0.2, 12], "tabla", Vector3(0, -0.1, 0))
	_q(l, "mezcla", "balde", Vector3(0, -0.01, 0), NULO, "cono", [0.12, 0.12, 0.02, 12], "escombro")
	_q(l, "ladrillos", "piso_alto", Vector3(-0.3, 0.12, 0.05), Vector3(0, 14, 0), "caja", [0.4, 0.17, 0.3], "escombro")
	_aro(l, "piso_alto", Vector3(0, 0.6, 0), 0.26)


## Hacía la cueva adentro del cañón porque era tibio. El día que lo dispararon salió, dio la vuelta y se lo llevó puesto.
static func _quirquincho(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.42, 0), NULO, "esfera", [0.36, 0.6], "carne_oscura", NULO, NULO, Vector3(1, 1, 1.34))
	for k in 6:
		_q(l, "banda_%d" % k, "cuerpo", Vector3(0, 0.05, -0.34 + 0.14 * k), Vector3(-10 + 4 * k, 0, 0), "esfera", [0.41 - 0.022 * absi(k - 2), 0.68 - 0.045 * absi(k - 2)], "caparazon" if k % 2 == 0 else "bronce", NULO, NULO, Vector3(1, 1, 0.24))
	for k in 5:
		_q(l, "pelo_*%d" % k, "cuerpo", Vector3(0.34, -0.12, -0.3 + 0.15 * k), Vector3(0, 0, -128), "cono", [0.02, 0.003, 0.14, 4], "lana", Vector3(0, 0.05, 0))
	_q(l, "curena", "cuerpo", Vector3(0, 0.36, 0.08), NULO, "caja", [0.3, 0.12, 0.42], "viga")
	_q(l, "canon", "curena", Vector3(0, 0.14, 0.06), Vector3(8, 0, 0), "cono", [0.16, 0.115, 0.92, 16], "bronce", Vector3(0, 0, -0.24), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "anillo_%d" % k, "canon", Vector3(0, 0, 0.12 - 0.32 * k), Vector3(90, 0, 0), "toro", [0.13 - 0.012 * k, 0.185 - 0.015 * k], "laton")
	_q(l, "boca", "canon", Vector3(0, 0, -0.7), NULO, "cono", [0.12, 0.165, 0.1, 16], "bronce", NULO, Vector3(-90, 0, 0))
	_q(l, "anima", "boca", Vector3(0, 0, -0.052), NULO, "cono", [0.1, 0.1, 0.01, 14], "forro", NULO, Vector3(-90, 0, 0))
	_q(l, "culata", "canon", Vector3(0, 0, 0.24), NULO, "esfera", [0.12], "bronce")
	_q(l, "mecha", "canon", Vector3(0, 0.15, 0.1), Vector3(20, 0, 0), "cono", [0.012, 0.012, 0.15, 5], "soga", Vector3(0, 0.07, 0))
	_q(l, "chispa", "mecha", Vector3(0, 0.15, 0), NULO, "esfera", [0.032], "brasa")
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.04, -0.46), Vector3(10, 0, 0), "cono", [0.17, 0.05, 0.38, 10], "caparazon", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "escudo", "cabeza", Vector3(0, 0.1, -0.06), Vector3(14, 0, 0), "esfera", [0.15, 0.1], "bronce", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "nariz", "cabeza", Vector3(0, 0, -0.34), NULO, "esfera", [0.045], "cresta")
	_q(l, "ojo_*", "cabeza", Vector3(0.105, 0.05, -0.1), NULO, "esfera", [0.032], "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.12, 0.04), Vector3(20, 0, -24), "capsula", [0.045, 0.22], "carne", Vector3(0, 0.08, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.22, -0.14, -0.26 + 0.52 * k), Vector3(0, 0, 6), 0.24, 0.085, 0.06, "carne_oscura")
		for j in 3:
			_q(l, "una_*%d%d" % [k, j], "pata_*%d" % k, Vector3(-0.035 + 0.035 * j, -0.245, -0.03), NULO, "cono", [0.02, 0.004, 0.12, 5], "hueso", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, -0.06, 0.44), Vector3(-10, 0, 0), "cono", [0.085, 0.055, 0.26, 8], "caparazon", Vector3(0, 0, 0.11), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.22), Vector3(-10, 0, 0), "cono", [0.055, 0.03, 0.24, 8], "bronce", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "cola_2", "cola_1", Vector3(0, 0, 0.2), Vector3(16, 0, 0), "cono", [0.03, 0.006, 0.24, 8], "caparazon", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_aro(l, "canon", Vector3(0, 0.4, 0), 0.18)


## La bandera del pelotón de adentro. No quedó nadie que la lleve, así que se lleva sola, y todavía carga al frente.
static func _estandarte(l: Array) -> void:
	_q(l, "asta", "raiz", Vector3(0, 1.45, 0), Vector3(-6, 0, 0), "cono", [0.035, 0.03, 2.3, 8], "viga")
	_q(l, "regaton", "asta", Vector3(0, -1.2, 0), NULO, "cono", [0.004, 0.045, 0.16, 6], "hierro")
	_q(l, "moharra", "asta", Vector3(0, 1.16, 0), NULO, "cono", [0.05, 0.06, 0.08, 8], "laton")
	_q(l, "hoja_lanza", "moharra", Vector3(0, 0.04, 0), NULO, "prisma", [0.17, 0.42, 0.035], "acero", Vector3(0, 0.2, 0))
	_q(l, "ala_lanza_*", "moharra", Vector3(0.04, 0.02, 0), Vector3(0, 0, -64), "cono", [0.025, 0.004, 0.2, 6], "laton", Vector3(0, 0.09, 0))
	_q(l, "travesano", "asta", Vector3(0, 0.96, -0.05), NULO, "cono", [0.028, 0.028, 1.24, 8], "viga", NULO, Vector3(0, 0, 90))
	_q(l, "perilla_*", "travesano", Vector3(0.64, 0, 0), NULO, "esfera", [0.055], "laton")
	_q(l, "borla_*", "travesano", Vector3(0.58, -0.02, 0), NULO, "cono", [0.05, 0.015, 0.24, 8], "pluma_oro", Vector3(0, -0.12, 0))
	for k in 5:
		var x := -0.44 + 0.22 * k
		_q(l, "tira_%d" % k, "travesano", Vector3(x, -0.02, 0), NULO, "caja", [0.215, 0.44, 0.022], "pano_rojo" if k % 2 == 0 else "pano_azul", Vector3(0, -0.22, 0))
		_q(l, "medio_%d" % k, "tira_%d" % k, Vector3(0, -0.43, 0), NULO, "caja", [0.205, 0.42, 0.02], "pano_rojo" if k % 2 == 0 else "pano_azul", Vector3(0, -0.2, 0))
		_q(l, "jiron_%d" % k, "medio_%d" % k, Vector3(0, -0.4, 0), NULO, "prisma", [0.19, 0.4 - 0.09 * (k % 3), 0.018], "pano_rojo" if k % 2 == 0 else "pano_azul", Vector3(0, -0.17 + 0.045 * (k % 3), 0), Vector3(180, 0, 0))
	_q(l, "mascara", "travesano", Vector3(0, -0.4, -0.06), NULO, "esfera", [0.24, 0.5], "laton", NULO, NULO, Vector3(1, 1, 0.34))
	_q(l, "cuenca_*", "mascara", Vector3(0.085, 0.05, -0.07), Vector3(0, 0, 10), "esfera", [0.055, 0.07], "forro", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "ojo_*", "cuenca_*", Vector3(0, 0, -0.022), NULO, "esfera", [0.022], "ojo_rojo")
	_q(l, "boca", "mascara", Vector3(0, -0.12, -0.068), NULO, "caja", [0.14, 0.03, 0.02], "forro")
	for k in 7:
		_q(l, "rayo_%d" % k, "mascara", Vector3(sin(deg_to_rad(-90 + 30 * k)) * 0.24, cos(deg_to_rad(-90 + 30 * k)) * 0.25, 0.01), Vector3(0, 0, 90 - 30 * k), "cono", [0.032, 0.003, 0.18, 5], "laton", Vector3(0, 0.07, 0))
	_q(l, "guante_*", "asta", Vector3(0.02, -0.1, -0.05), Vector3(0, 0, -20), "caja", [0.13, 0.12, 0.13], "cuero_negro", Vector3(0.02, 0, 0))
	_q(l, "bocamanga_*", "guante_*", Vector3(0.1, 0, 0), NULO, "cono", [0.07, 0.11, 0.16, 10], "pano_azul", Vector3(0.04, 0, 0), Vector3(0, 0, -90))
	_aro(l, "moharra", Vector3(0, 0.56, 0), 0.16)


## Cerraba el calabozo de la Contraguardia. Cuando se fueron todos se llevó las llaves, y ahora duerme colgado de sí mismo.
static func _murcielago(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.7, 0), Vector3(-10, 0, 0), "caja", [0.44, 0.46, 0.2], "laton")
	_q(l, "panza", "cuerpo", Vector3(0, -0.23, 0), NULO, "cono", [0.22, 0.22, 0.2, 16], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "chapa", "cuerpo", Vector3(0, -0.12, -0.11), NULO, "caja", [0.3, 0.32, 0.02], "hierro")
	_q(l, "ojo_cerradura", "chapa", Vector3(0, 0.03, -0.012), NULO, "cono", [0.055, 0.055, 0.01, 12], "forro", NULO, Vector3(90, 0, 0))
	_q(l, "ranura", "chapa", Vector3(0, -0.06, -0.012), NULO, "prisma", [0.09, 0.15, 0.01], "forro")
	for k in 4:
		_q(l, "remache_%d" % k, "chapa", Vector3(0.12 * (-1 if k < 2 else 1), 0.13 * (-1 if k % 2 == 0 else 1), -0.012), NULO, "esfera", [0.018], "acero")
	_q(l, "arco", "cuerpo", Vector3(0, 0.22, 0.02))
	_q(l, "grillete_*", "arco", Vector3(0.15, 0.1, 0), NULO, "cono", [0.036, 0.036, 0.24, 8], "acero")
	_q(l, "curva", "arco", Vector3(0, 0.2, 0), NULO, "toro", [0.115, 0.187], "acero", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.27, -0.1), NULO, "esfera", [0.15, 0.27], "pelo_gris", Vector3(0, 0.04, -0.02))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.15), NULO, "esfera", [0.07, 0.09], "carne")
	_q(l, "hoja_nariz", "hocico", Vector3(0, 0.05, -0.03), Vector3(-10, 0, 0), "prisma", [0.08, 0.11, 0.03], "carne")
	_q(l, "colmillo_*", "hocico", Vector3(0.03, -0.045, -0.03), NULO, "cono", [0.003, 0.012, 0.07, 5], "hueso", Vector3(0, -0.02, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.07, -0.13), NULO, "esfera", [0.03], "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.09, 0.12, 0), Vector3(0, 0, -18), "prisma", [0.15, 0.34, 0.04], "pelo_gris", Vector3(0, 0.14, 0))
	_q(l, "pabellon_*", "oreja_*", Vector3(0, 0.12, -0.022), NULO, "prisma", [0.09, 0.24, 0.01], "carne")
	_q(l, "ala_*", "cuerpo", Vector3(0.22, 0.14, 0.02), Vector3(0, 0, 12), "cono", [0.03, 0.022, 0.5, 7], "acero", Vector3(0.25, 0, 0), Vector3(0, 0, -90))
	_q(l, "membrana_*", "ala_*", Vector3(0.02, -0.02, 0.02), NULO, "caja", [0.5, 0.46, 0.014], "membrana", Vector3(0.24, -0.22, 0))
	_q(l, "punta_*", "ala_*", Vector3(0.5, 0, 0), Vector3(0, -10, -26), "cono", [0.022, 0.008, 0.62, 7], "acero", Vector3(0.31, 0, 0), Vector3(0, 0, -90))
	_q(l, "vela_*", "punta_*", Vector3(0, -0.02, 0.02), NULO, "caja", [0.3, 0.42, 0.012], "membrana", Vector3(0.15, -0.2, 0))
	_q(l, "vela_punta_*", "punta_*", Vector3(0.3, -0.02, 0.02), NULO, "prisma", [0.42, 0.3, 0.012], "membrana", Vector3(0.06, -0.14, 0), Vector3(0, 0, 180))
	_q(l, "garfio_*", "ala_*", Vector3(0.5, 0.03, 0), Vector3(0, 0, 10), "cono", [0.02, 0.003, 0.14, 5], "hueso", Vector3(0, 0.06, 0))
	_q(l, "llave_*", "cuerpo", Vector3(0.11, -0.4, 0), Vector3(10, 0, 6), "cono", [0.024, 0.024, 0.38, 7], "bronce", Vector3(0, -0.17, 0))
	_q(l, "anilla_*", "llave_*", Vector3(0, 0.03, 0), NULO, "toro", [0.035, 0.065], "bronce", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "guarda_*%d" % k, "llave_*", Vector3(0, -0.22 - 0.06 * k, -0.04), NULO, "caja", [0.03, 0.035, 0.1 - 0.02 * (k % 2)], "bronce")
	_q(l, "cadena", "cuerpo", Vector3(0, -0.36, 0.08), Vector3(-10, 0, 0), "cono", [0.02, 0.026, 0.34, 6], "hierro", Vector3(0, -0.16, 0))
	_q(l, "bola", "cadena", Vector3(0, -0.38, 0), NULO, "esfera", [0.09], "hierro")
	_aro(l, "arco", Vector3(0, 0.62, 0), 0.17)


# --- Andares: cada uno camina como puede ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"hombro_cantera": # va de costado, con el hombro por delante, y apoya cada pie como quien cierra una puerta
			return {
				"idle": [3.4, [["torso", Vector3(2, 3, 2), 0.0, 1], ["hombro", Vector3(0, 0, 4), 0.2, 1], ["cabeza", Vector3(4, 16, 0), 0.4, 1], ["mandibula", Vector3(5, 0, 0), 0.0, 2], ["antebrazo_d", Vector3(6, 0, 0), 0.5, 1]]],
				"walk": [1.7, _bipedo(20, 12) + [["cadera", Vector3(0, 8, 5), 0.0, 1], ["cadera", "p", Vector3(0.04, 0.06, 0), 0.0, 2], ["torso", Vector3(3, -5, 0), 0.25, 1], ["brazo_d", Vector3(10, 0, 0), 0.0, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1]]],
				"run": [1.0, _bipedo(30, 22) + [["cadera", Vector3(0, 12, 6), 0.0, 1], ["cadera", "p", Vector3(0, 0.1, 0), 0.0, 2], ["torso", Vector3(-8, 14, 0), 0.0, 1], ["hombro", Vector3(-8, 0, -6), 0.0, 2], ["brazo_i", Vector3(36, 0, 0), 0.5, 1]]],
			}
		&"gato_tornillo": # con cada paso el tornillo sube y baja un filete
			var sube := func(cuanto: float, veces: int) -> Array:
				return [["tornillo", "p", Vector3(0, cuanto, 0), 0.0, veces], ["tornillo", Vector3(0, 60, 0), 0.0, veces]] + _onda("cola_%d", 5, Vector3(5, 0, 14), 0.12)
			return {
				"idle": [2.6, sube.call(0.05, 1) + [["cabeza", Vector3(4, 16, 0), 0.2, 1], ["oreja_i", Vector3(0, 0, 10), 0.0, 4], ["manija", Vector3(40, 0, 0), 0.0, 1]]],
				"walk": [1.0, sube.call(0.08, 2) + _pasos(2, Vector3(26, 0, 0)) + [["cuerpo", Vector3(0, 5, 3), 0.0, 1], ["cuello", Vector3(6, 0, 0), 0.0, 2]]],
				"run": [0.48, sube.call(0.14, 1) + _pasos(2, Vector3(46, 0, 0)) + [["cuerpo", Vector3(10, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 1], ["cuello", Vector3(-12, 0, 0), 0.0, 1]]],
			}
		&"arco_andante": # se hamaca de una pata a la otra; el farol siempre llega tarde
			var hamaca := func(cuanto: float, alto: float) -> Array:
				return [["arco", Vector3(0, cuanto * 1.4, cuanto), 0.0, 1], ["arco", "p", Vector3(0, alto, 0), 0.0, 1], ["cadena", Vector3(cuanto * 0.8, 0, cuanto * -2.6), 0.2, 1],
					["pata_i", Vector3(cuanto * 1.7, 0, 0), 0.0, 1], ["pata_d", Vector3(cuanto * 1.7, 0, 0), 0.5, 1]]
			return {
				"idle": [3.2, [["clave", Vector3(3, 5, 0), 0.0, 1], ["mandibula", Vector3(5, 0, 0), 0.0, 2], ["cadena", Vector3(6, 0, 9), 0.0, 1], ["cruz", Vector3(0, 0, 3), 0.0, 1], ["dovela_1", "p", Vector3(0, 0.02, 0), 0.0, 1], ["dovela_5", "p", Vector3(0, 0.02, 0), 0.5, 1]]],
				"walk": [1.5, hamaca.call(6.0, 0.13) + [["clave", Vector3(0, -6, 0), 0.0, 1]]],
				"run": [0.85, hamaca.call(10.0, 0.21) + [["clave", Vector3(-8, 0, 0), 0.0, 2], ["mandibula", Vector3(12, 0, 0), 0.0, 2]]],
			}
		&"gargola_desague": # vuela porque nadie le explicó lo que pesa
			var bate := func(a: float, veces: int) -> Array:
				return [["ala_i", Vector3(0, 0, a), 0.0, veces], ["ala_d", Vector3(0, 0, -a), 0.0, veces], ["punta_i", Vector3(0, 0, a * 0.8), 0.16, veces], ["punta_d", Vector3(0, 0, -a * 0.8), 0.16, veces],
					["cola_0", Vector3(10, 8, 0), 0.1, 1], ["cola_1", Vector3(12, 12, 0), 0.25, 1]]
			return {
				"idle": [1.6, bate.call(30.0, 1) + [["cuerpo", "p", Vector3(0, 0.22, 0), 0.25, 1], ["mandibula", Vector3(-10, 0, 0), 0.0, 1], ["pata_i", Vector3(12, 0, 0), 0.0, 1], ["pata_d", Vector3(12, 0, 0), 0.5, 1]]],
				"walk": [1.3, bate.call(36.0, 1) + [["cuerpo", "p", Vector3(0.04, 0.26, 0), 0.25, 1], ["cuerpo", Vector3(-6, 0, 5), 0.0, 1]]],
				"run": [0.8, bate.call(46.0, 1) + [["cuerpo", "p", Vector3(0, 0.2, 0), 0.25, 1], ["cuerpo", Vector3(-14, 0, 0), 0.0, 1], ["cuello", Vector3(12, 0, 0), 0.0, 1]]],
			}
		&"caracol_garita": # el pie avanza por olas y la garita se bambolea arriba
			var repta := func(a: float, veces: int) -> Array:
				var o := [["garita", Vector3(2, 0, a * 40.0), 0.0, 1], ["farol", Vector3(8, 0, 12), 0.2, 1], ["bandera", Vector3(0, 24, 0), 0.0, 2], ["cuerno_i", Vector3(8, 0, 10), 0.0, 1], ["cuerno_d", Vector3(8, 0, 10), 0.4, 1]]
				for k in 5:
					o.append(["pliegue_%d" % k, "e", a, k * 0.2, veces])
				return o
			return {
				"idle": [3.6, repta.call(0.05, 1) + [["cabeza", Vector3(5, 18, 0), 0.0, 1]]],
				"walk": [1.6, repta.call(0.14, 1) + [["cuello", Vector3(8, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.02, 0.08), 0.0, 1], ["cola", Vector3(0, 12, 0), 0.0, 1]]],
				"run": [0.8, repta.call(0.24, 1) + [["cuello", Vector3(14, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0.16), 0.0, 1], ["quepis", "p", Vector3(0, 0.05, 0), 0.2, 1]]],
			}
		&"mula_canto": # paso de recua: las alforjas mandan
			var carga := func(a: float) -> Array:
				return [["alforja_i", Vector3(a, 0, a), 0.0, 1], ["alforja_d", Vector3(a, 0, a), 0.5, 1], ["oreja_i", Vector3(16, 0, 8), 0.0, 3], ["oreja_d", Vector3(16, 0, -8), 0.35, 3], ["cola", Vector3(0, 0, 24), 0.0, 2]]
			return {
				"idle": [3.0, carga.call(2.0) + [["cuello", Vector3(8, 0, 0), 0.0, 1], ["cabeza", Vector3(0, 12, 0), 0.0, 1], ["mandibula", Vector3(0, 8, 0), 0.0, 5], ["pata_d1", Vector3(-10, 0, 0), 0.0, 1]]],
				"walk": [1.2, carga.call(7.0) + _pasos(2, Vector3(20, 0, 0)) + [["cana_i0", Vector3(-16, 0, 0), 0.25, 1], ["cana_d0", Vector3(-16, 0, 0), 0.75, 1], ["cuello", Vector3(9, 0, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 3), 0.0, 1]]],
				"run": [0.62, carga.call(14.0) + _pasos(2, Vector3(36, 0, 0)) + [["cana_i1", Vector3(-26, 0, 0), 0.25, 1], ["cana_d1", Vector3(-26, 0, 0), 0.75, 1], ["cuerpo", Vector3(6, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1]]],
			}
		&"plomada_viva": # la mano va quieta; lo que va y viene es el plomo
			var mide := func(ancho: float, fondo: float) -> Array:
				return [["hilo", Vector3(fondo, 0, ancho), 0.0, 1], ["plomo", Vector3(0, 40, ancho * -0.5), 0.25, 1], ["parpado", Vector3(18, 0, 0), 0.0, 3], ["orbita_0", Vector3(0, 60, 0), 0.0, 1], ["orbita_1", Vector3(0, 60, 0), 0.33, 1],
					["orbita_2", Vector3(0, 60, 0), 0.66, 1], ["burbuja_0", "p", Vector3(0, 0.08, 0), 0.0, 2], ["burbuja_1", "p", Vector3(0, 0.08, 0), 0.3, 2]]
			return {
				"idle": [3.0, mide.call(12.0, 0.0) + [["mano", "p", Vector3(0, 0.05, 0), 0.0, 1]]],
				"walk": [1.9, mide.call(18.0, 8.0) + [["mano", Vector3(-6, 0, 0), 0.0, 1], ["mano", "p", Vector3(0, 0.08, 0), 0.0, 1]]],
				"run": [1.1, mide.call(8.0, 26.0) + [["mano", Vector3(-12, 0, 0), 0.0, 1], ["mano", "p", Vector3(0, 0.12, 0), 0.0, 1]]],
			}
		&"ballesta_zancuda": # tres patas, tres tiempos: siempre hay dos apoyadas
			var tres := func(a: float) -> Array:
				return [["pata_i0", Vector3(a, 0, 0), 0.0, 1], ["pata_d0", Vector3(a, 0, 0), 0.33, 1], ["pata_t", Vector3(a, 0, 0), 0.66, 1], ["cana_i0", Vector3(-a * 0.7, 0, 0), 0.2, 1], ["cana_d0", Vector3(-a * 0.7, 0, 0), 0.53, 1], ["cana_t", Vector3(-a * 0.7, 0, 0), 0.86, 1]]
			return {
				"idle": [2.8, [["cuerpo", Vector3(3, 12, 0), 0.0, 1], ["parpado", Vector3(24, 0, 0), 0.0, 3], ["manivela_i", Vector3(20, 0, 0), 0.0, 1], ["manivela_d", Vector3(20, 0, 0), 0.0, 1], ["punta_i", Vector3(0, 4, 0), 0.0, 2], ["punta_d", Vector3(0, -4, 0), 0.0, 2]]],
				"walk": [1.1, tres.call(14.0) + [["cuerpo", Vector3(0, 4, 4), 0.0, 1], ["cuerpo", "p", Vector3(0.02, 0.05, 0), 0.0, 3], ["carcaj", Vector3(8, 0, 0), 0.0, 3]]],
				"run": [0.6, tres.call(24.0) + [["cuerpo", Vector3(4, 0, 7), 0.0, 1], ["cuerpo", "p", Vector3(0.03, 0.1, 0), 0.0, 3]]],
			}
		&"tambor_ordenes": # paso de desfile: la rodilla bien arriba y un palo por pie
			var toca := func(a: float, veces: int) -> Array:
				return [["antebrazo_i", Vector3(a, 0, 0), 0.0, veces], ["antebrazo_d", Vector3(a, 0, 0), 0.5, veces], ["palo_i", Vector3(a * 0.6, 0, 0), 0.1, veces], ["palo_d", Vector3(a * 0.6, 0, 0), 0.6, veces], ["parche", "p", Vector3(0, 0.014, 0), 0.0, veces]]
			return {
				"idle": [2.0, toca.call(10.0, 2) + [["morrion", Vector3(0, 8, 4), 0.0, 1], ["bigote_i", Vector3(0, 0, 8), 0.0, 2], ["bigote_d", Vector3(0, 0, -8), 0.0, 2]]],
				"walk": [1.0, toca.call(16.0, 1) + _bipedo(44, 10) + [["cuerpo", Vector3(0, 5, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["penacho", Vector3(12, 0, 0), 0.0, 2]]],
				"run": [0.6, toca.call(26.0, 2) + _bipedo(58, 24) + [["cuerpo", Vector3(-6, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["penacho", Vector3(24, 0, 0), 0.0, 2]]],
			}
		&"mariscal_pedestal": # salta con el pedestal, cae, y recién ahí se acomoda el resto
			var salta := func(alto: float) -> Array:
				return [["base", "p", Vector3(0, alto, 0), 0.0, 1], ["base", Vector3(alto * -30.0, 0, 0), 0.0, 1], ["torso", Vector3(alto * 34.0, 0, 0), 0.15, 1], ["cabeza", Vector3(alto * -30.0, 0, 0), 0.3, 1], ["paloma", "p", Vector3(0, alto * 0.8, 0), 0.12, 1]]
			return {
				"idle": [3.4, [["torso", Vector3(1, 5, 0), 0.0, 1], ["cabeza", Vector3(0, 14, 0), 0.1, 1], ["antebrazo_d", Vector3(5, 0, 0), 0.0, 1], ["cabeza_paloma", "p", Vector3(0, 0.0, 0.03), 0.0, 4], ["paloma", Vector3(0, 30, 0), 0.0, 1]]],
				"walk": [1.1, salta.call(0.2)],
				"run": [0.66, salta.call(0.42) + [["brazo_d", Vector3(26, 0, 0), 0.0, 1]]],
			}
		&"ariete_escarabajo": # seis patas para mover una sola idea
			return {
				"idle": [2.4, [["ariete", Vector3(3, 6, 0), 0.0, 1], ["antena_i", Vector3(14, 0, 10), 0.0, 3], ["antena_d", Vector3(14, 0, -10), 0.4, 3], ["mandibula_i", Vector3(0, 12, 0), 0.0, 2], ["mandibula_d", Vector3(0, -12, 0), 0.0, 2], ["elitro_i", Vector3(0, 0, 4), 0.0, 1], ["elitro_d", Vector3(0, 0, -4), 0.0, 1]]],
				"walk": [1.0, _pasos(3, Vector3(0, 18, 6)) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["ariete", Vector3(4, 0, 0), 0.0, 2], ["torax", Vector3(0, 4, 0), 0.0, 1]]],
				"run": [0.46, _pasos(3, Vector3(0, 30, 10)) + [["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["ariete", Vector3(-6, 0, 0), 0.0, 1], ["elitro_i", Vector3(0, 0, -14), 0.0, 4], ["elitro_d", Vector3(0, 0, 14), 0.0, 4]]],
			}
		&"centinela_perdido": # rodillas congeladas: camina de una pieza y mira a los dos lados antes de cada paso
			return {
				"idle": [4.0, [["cabeza", Vector3(0, 34, 0), 0.0, 1], ["torso", Vector3(1, 0, 1), 0.0, 3], ["farol", Vector3(10, 0, 8), 0.0, 2], ["capote", Vector3(3, 0, 2), 0.0, 1]]],
				"walk": [1.5, [["muslo_i", Vector3(22, 0, 0), 0.0, 1], ["muslo_d", Vector3(22, 0, 0), 0.5, 1], ["cadera", Vector3(0, 8, 5), 0.0, 1], ["cadera", "p", Vector3(0.03, 0.04, 0), 0.0, 2], ["cabeza", Vector3(0, 22, 0), 0.25, 1], ["farol", Vector3(20, 0, 0), 0.1, 2], ["capote", Vector3(6, 0, 3), 0.0, 2]]],
				"run": [0.8, [["muslo_i", Vector3(36, 0, 0), 0.0, 1], ["muslo_d", Vector3(36, 0, 0), 0.5, 1], ["cadera", Vector3(-6, 10, 8), 0.0, 1], ["cadera", "p", Vector3(0.05, 0.08, 0), 0.0, 2], ["brazo_i", Vector3(30, 0, 0), 0.5, 1], ["farol", Vector3(40, 0, 0), 0.1, 2], ["capote", Vector3(16, 0, 0), 0.0, 2]]],
			}
		&"gallo_diana": # el cuello se queda quieto en el aire y el cuerpo lo alcanza
			var picotea := func(a: float, veces: int) -> Array:
				var o := [["cuello", "p", Vector3(0, 0, a), 0.0, veces], ["barbilla_i", Vector3(14, 0, 0), 0.1, veces], ["barbilla_d", Vector3(14, 0, 0), 0.2, veces]]
				for k in 6:
					o.append(["cola_%d" % k, Vector3(5, 0, 3), k * 0.08, 1])
				return o
			return {
				"idle": [2.2, picotea.call(0.03, 1) + [["cabeza", Vector3(0, 30, 0), 0.0, 1], ["pecho", "e", 0.08, 0.0, 1], ["muslo_d", Vector3(10, 0, 0), 0.0, 1]]],
				"walk": [0.9, picotea.call(0.08, 2) + _bipedo(34, 26) + [["cuerpo", Vector3(0, 0, 5), 0.0, 1]]],
				"run": [0.42, picotea.call(0.05, 2) + _bipedo(54, 36) + [["cuerpo", Vector3(-8, 0, 6), 0.0, 1], ["ala_i", Vector3(0, 0, -34), 0.0, 2], ["ala_d", Vector3(0, 0, 34), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
		&"marmita_brava": # patas cortas, panza llena: todo lo que hace lo hace volcándose un poco
			var hierve := [["tapa", Vector3(-6, 0, 0), 0.0, 3]]
			for k in 4:
				hierve.append(["burbuja_%d" % k, "p", Vector3(0, 0.07, 0), k * 0.23, 1])
				hierve.append(["burbuja_%d" % k, "e", 0.8, k * 0.23, 2])
			return {
				"idle": [2.4, hierve + [["cola_0", Vector3(6, 12, 0), 0.0, 1], ["cola_1", Vector3(10, 0, 0), 0.2, 1], ["boca", "e", 0.2, 0.0, 1]]],
				"walk": [0.9, hierve + _pasos(2, Vector3(26, 0, 0)) + [["olla", Vector3(0, 5, 7), 0.0, 1], ["sopa", Vector3(0, 0, -6), 0.1, 1], ["cola_0", Vector3(0, 16, 0), 0.0, 1]]],
				"run": [0.5, hierve + _pasos(2, Vector3(42, 0, 0)) + [["olla", Vector3(5, 0, 10), 0.0, 1], ["olla", "p", Vector3(0, 0.08, 0), 0.0, 2], ["sopa", Vector3(5, 0, -9), 0.1, 1], ["tapa", Vector3(-22, 0, 0), 0.0, 2]]],
			}
		&"empujador_hondo": # adelanta una mano, después la otra, y el cuerpo va detrás como un mueble
			return {
				"idle": [3.6, [["losa", Vector3(2, 0, 1), 0.0, 1], ["palma_i", Vector3(10, 0, 0), 0.0, 1], ["palma_d", Vector3(10, 0, 0), 0.4, 1], ["boca", "e", 0.6, 0.0, 1], ["ceja_i", Vector3(0, 0, 6), 0.0, 1], ["ceja_d", Vector3(0, 0, -6), 0.0, 1]]],
				"walk": [1.8, [["brazo_i", Vector3(26, 0, 0), 0.0, 1], ["brazo_d", Vector3(26, 0, 0), 0.5, 1], ["antebrazo_i", Vector3(-18, 0, 0), 0.1, 1], ["antebrazo_d", Vector3(-18, 0, 0), 0.6, 1], ["muslo_i", Vector3(14, 0, 0), 0.5, 1], ["muslo_d", Vector3(14, 0, 0), 0.0, 1], ["losa", Vector3(0, 9, 5), 0.0, 1], ["losa", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
				"run": [1.0, [["brazo_i", Vector3(44, 0, 0), 0.0, 1], ["brazo_d", Vector3(44, 0, 0), 0.0, 1], ["muslo_i", Vector3(26, 0, 0), 0.5, 1], ["muslo_d", Vector3(26, 0, 0), 0.5, 1], ["losa", Vector3(-8, 0, 0), 0.0, 1], ["losa", "p", Vector3(0, 0.14, 0), 0.0, 1], ["boca", "e", 0.9, 0.0, 1]]],
			}
		&"botas_huerfanas": # no hay piernas en el medio, así que cada una cuida su paso
			var anda := func(alto: float, largo: float, gira: float) -> Array:
				return [["bota_i", "p", Vector3(0, 0, largo), 0.0, 1], ["bota_d", "p", Vector3(0, 0, largo), 0.5, 1], ["bota_i", Vector3(gira, 0, 0), 0.0, 1], ["bota_d", Vector3(gira, 0, 0), 0.5, 1], ["cana_i", "p", Vector3(0, alto, 0), 0.0, 1], ["cana_d", "p", Vector3(0, alto, 0), 0.5, 1],
					["media_i", Vector3(16, 0, 0), 0.2, 1], ["media_d", Vector3(16, 0, 0), 0.7, 1], ["rueda_i", Vector3(120, 0, 0), 0.0, 1], ["rueda_d", Vector3(120, 0, 0), 0.5, 1]]
			return {
				"idle": [2.6, [["puntera_i", Vector3(16, 0, 0), 0.0, 3], ["cana_i", Vector3(3, 6, 0), 0.0, 1], ["cana_d", Vector3(3, -6, 0), 0.5, 1], ["media_i", Vector3(8, 0, 4), 0.0, 1], ["media_d", Vector3(8, 0, 4), 0.4, 1]]],
				"walk": [0.9, anda.call(0.05, 0.26, 8.0)],
				"run": [0.44, anda.call(0.1, 0.42, 13.0) + [["raiz", "p", Vector3(0, 0.12, 0), 0.0, 2]]],
			}
		&"andamio_suelto": # cruje primero y se mueve después; el piso de arriba nunca se entera a tiempo
			var cruje := func(a: float) -> Array:
				return [["marco", Vector3(0, a, a * 0.6), 0.0, 1], ["piso_alto", Vector3(0, a * -0.7, a * -0.8), 0.15, 1], ["cara", Vector3(0, 0, a), 0.3, 1], ["soga", Vector3(a * 1.5, 0, a * 3.0), 0.2, 1], ["escalera", Vector3(a, 0, a * 0.5), 0.1, 1]]
			return {
				"idle": [3.2, cruje.call(2.0) + [["tablon", Vector3(4, 0, 0), 0.0, 1], ["boca", Vector3(0, 0, 8), 0.0, 2]]],
				"walk": [1.4, cruje.call(5.0) + _pasos(2, Vector3(18, 0, 0)) + [["zanco_i0", Vector3(-14, 0, 0), 0.25, 1], ["zanco_d0", Vector3(-14, 0, 0), 0.75, 1], ["marco", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
				"run": [0.75, cruje.call(9.0) + _pasos(2, Vector3(32, 0, 0)) + [["zanco_i1", Vector3(-22, 0, 0), 0.25, 1], ["zanco_d1", Vector3(-22, 0, 0), 0.75, 1], ["marco", "p", Vector3(0, 0.08, 0), 0.0, 2], ["ladrillos", "p", Vector3(0, 0.07, 0), 0.0, 2]]],
			}
		&"quirquincho_canon": # patitas rapidísimas, cañón imperturbable
			var trota := func(a: float) -> Array:
				return _pasos(2, Vector3(a, 0, 0)) + _onda("cola_%d", 3, Vector3(0, 12, 0), 0.15) + [["oreja_i", Vector3(12, 0, 0), 0.0, 3], ["oreja_d", Vector3(12, 0, 0), 0.3, 3], ["chispa", "e", 0.8, 0.0, 4]]
			return {
				"idle": [2.0, trota.call(0.0) + [["cabeza", Vector3(8, 14, 0), 0.0, 1], ["nariz", "e", 0.4, 0.0, 4], ["canon", Vector3(3, 10, 0), 0.0, 1]]],
				"walk": [0.6, trota.call(30.0) + [["cuerpo", Vector3(0, 0, 4), 0.0, 1], ["canon", Vector3(0, 0, -4), 0.0, 1]]],
				"run": [0.32, trota.call(50.0) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 1], ["cuerpo", Vector3(6, 0, 0), 0.0, 1], ["canon", Vector3(-6, 0, 0), 0.0, 1]]],
			}
		&"estandarte_jirones": # el viento lo trae, aunque no haya viento
			var flamea := func(a: float) -> Array:
				return _onda("tira_%d", 5, Vector3(a, 0, 0), 0.14) + _onda("medio_%d", 5, Vector3(a * 1.3, 0, 0), 0.14) + _onda("jiron_%d", 5, Vector3(a * 1.8, 0, a * 0.5), 0.14) + [["borla_i", Vector3(20, 0, 10), 0.0, 1], ["borla_d", Vector3(20, 0, 10), 0.3, 1]]
			return {
				"idle": [2.6, flamea.call(8.0) + [["asta", "p", Vector3(0, 0.1, 0), 0.0, 1], ["mascara", Vector3(0, 12, 6), 0.0, 1]]],
				"walk": [1.6, flamea.call(13.0) + [["asta", "p", Vector3(0.05, 0.12, 0), 0.0, 1], ["asta", Vector3(-5, 0, 5), 0.0, 1]]],
				"run": [0.9, flamea.call(24.0) + [["asta", Vector3(-10, 0, 0), 0.0, 1], ["asta", "p", Vector3(0, 0.16, 0), 0.0, 1]]],
			}
		&"murcielago_cerrojo": # un candado no debería volar: por eso aletea el doble
			var vuela := func(a: float, veces: int) -> Array:
				return [["ala_i", Vector3(0, 0, a), 0.0, veces], ["ala_d", Vector3(0, 0, -a), 0.0, veces], ["punta_i", Vector3(0, 0, a * -0.9), 0.0, veces], ["punta_d", Vector3(0, 0, a * 0.9), 0.0, veces], ["cuerpo", "p", Vector3(0.05, 0.16, 0), 0.1, 1],
					["llave_i", Vector3(18, 0, 10), 0.0, 2], ["llave_d", Vector3(18, 0, 10), 0.4, 2], ["cadena", Vector3(20, 0, 14), 0.2, 1]]
			return {
				"idle": [1.2, vuela.call(38.0, 4) + [["oreja_i", Vector3(0, 0, 10), 0.0, 3], ["oreja_d", Vector3(0, 0, -10), 0.4, 3], ["cabeza", Vector3(0, 20, 0), 0.0, 1]]],
				"walk": [0.9, vuela.call(44.0, 3) + [["cuerpo", Vector3(-6, 0, 12), 0.0, 1]]],
				"run": [0.6, vuela.call(52.0, 3) + [["cuerpo", Vector3(-16, 0, 8), 0.0, 1]]],
			}
	return {}


# --- Golpes: el gesto que avisa el ataque. La clave más fuerte cae cuando termina el windup de data. ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"hombro_cantera": # carga con el hombro / clava el hombro en el piso y empuja
			o["attack_a"] = [1.7, [[0.0, {}], [0.7, {"cadera": Vector3(0, -34, 0), "torso": Vector3(10, -24, 0), "p:cadera": Vector3(0, -0.06, 0.3)}], [0.92, {"cadera": Vector3(0, 30, 0), "torso": Vector3(-24, 26, 0), "p:cadera": Vector3(0, -0.04, -0.55), "muslo_i": Vector3(34, 0, 0), "muslo_d": Vector3(-26, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.8, {"torso": Vector3(24, 0, 0), "brazo_d": Vector3(120, 0, 0), "brazo_i": Vector3(120, 0, 0)}], [1.2, {"torso": Vector3(-46, 16, 0), "p:cadera": Vector3(0, -0.18, -0.1), "muslo_i": Vector3(40, 0, 0), "muslo_d": Vector3(40, 0, 0), "pierna_i": Vector3(-50, 0, 0), "pierna_d": Vector3(-50, 0, 0)}],
				[2.0, {"torso": Vector3(-50, 16, 0), "p:cadera": Vector3(0, -0.18, -0.4), "muslo_i": Vector3(46, 0, 0), "muslo_d": Vector3(20, 0, 0), "pierna_i": Vector3(-50, 0, 0), "pierna_d": Vector3(-50, 0, 0)}], [2.8, {}]]]
		&"gato_tornillo": # dos zarpazos cruzados / gira la manija y el tornillo sube hasta que salta
			hit = "cuerpo"
			o["attack_a"] = [1.1, [[0.0, {}], [0.4, {"cuerpo": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.1), "pata_i0": Vector3(90, 0, -30), "pata_d0": Vector3(70, 0, 30)}], [0.55, {"cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25), "pata_i0": Vector3(40, 0, 40)}], [0.7, {"cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25), "pata_d0": Vector3(40, 0, -40)}], [1.1, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.32, {"tornillo": Vector3(0, 120, 0), "p:tornillo": Vector3(0, 0.12, 0), "manija": Vector3(120, 0, 0)}], [0.64, {"tornillo": Vector3(0, 240, 0), "p:tornillo": Vector3(0, 0.24, 0), "manija": Vector3(240, 0, 0)}], [0.95, {"tornillo": Vector3(0, 358, 0), "p:tornillo": Vector3(0, 0.34, 0), "manija": Vector3(358, 0, 0), "cola_0": Vector3(-30, 0, 0), "cuello": Vector3(16, 0, 0)}],
				[1.15, {"tornillo": Vector3(0, 358, 0), "p:tornillo": Vector3(0, -0.02, 0), "manija": Vector3(358, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0), "e:cuerpo": Vector3(1.1, 0.88, 1.06)}], [2.2, {"tornillo": Vector3(0, 358, 0), "manija": Vector3(358, 0, 0)}]]]
		&"arco_andante": # te pasa por encima, pata y pata / se planta y la clave baja como un sello
			hit = "arco"
			o["attack_a"] = [1.8, [[0.0, {}], [0.75, {"arco": Vector3(8, 24, 10), "p:arco": Vector3(0, 0.21, 0.2), "pata_d": Vector3(38, 0, 0)}], [0.95, {"arco": Vector3(-6, 26, -4), "p:arco": Vector3(0, 0.1, -0.5), "pata_d": Vector3(10, 0, 0)}], [1.25, {"arco": Vector3(-6, -26, 4), "p:arco": Vector3(0, 0.1, -0.8), "pata_i": Vector3(10, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.8, {"p:clave": Vector3(0, 0.45, 0), "p:cornisa": Vector3(0, 0.42, 0), "ceja_i": Vector3(0, 0, -14), "ceja_d": Vector3(0, 0, 14)}], [1.1, {"p:clave": Vector3(0, -0.12, 0), "p:arco": Vector3(0, -0.05, 0), "cadena": Vector3(50, 0, 0), "mandibula": Vector3(-20, 0, 0)}],
				[1.6, {"arco": Vector3(-7, 0, 0), "cadena": Vector3(-40, 0, 0)}], [2.6, {}]]]
		&"gargola_desague": # se deja caer / se cuelga en el aire y vomita la gota
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.5, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.6, 0.3), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [0.7, {"cuerpo": Vector3(-46, 0, 0), "p:cuerpo": Vector3(0, -0.25, -0.6), "ala_i": Vector3(0, 60, 20), "ala_d": Vector3(0, -60, -20)}], [1.3, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"cuerpo": Vector3(40, 0, 0), "cuello": Vector3(30, 0, 0), "e:pecho": Vector3(1.3, 1.3, 1.3), "mandibula": Vector3(10, 0, 0)}], [1.15, {"cuerpo": Vector3(10, 0, 0), "cuello": Vector3(-46, 0, 0), "cabeza": Vector3(-20, 0, 0), "mandibula": Vector3(-34, 0, 0), "e:chorro": Vector3(1.6, 2.6, 1.6)}],
				[1.9, {"cuerpo": Vector3(12, 0, 0), "cuello": Vector3(-46, 0, 0), "cabeza": Vector3(-24, 0, 0), "mandibula": Vector3(-34, 0, 0), "e:chorro": Vector3(1.3, 1.8, 1.3)}], [2.6, {}]]]
		&"caracol_garita": # estira el cuello y escupe / se mete en la garita y la hace girar
			hit = "cuello"
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"cuello": Vector3(34, 0, 0), "cuerno_i": Vector3(40, 0, 0), "cuerno_d": Vector3(40, 0, 0), "e:cuello": Vector3(1.15, 0.8, 1.15)}], [0.85, {"cuello": Vector3(-40, 0, 0), "cabeza": Vector3(20, 0, 0), "e:cuello": Vector3(0.88, 1.35, 0.88), "e:boca": Vector3(1.5, 3.0, 1.5)}], [1.5, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.6, {"e:cuello": Vector3(0.6, 0.35, 0.6), "p:cuello": Vector3(0, -0.02, 0.36), "p:garita": Vector3(0, -0.06, -0.1)}], [1.2, {"e:cuello": Vector3(0.6, 0.35, 0.6), "p:cuello": Vector3(0, -0.02, 0.36), "garita": Vector3(0, 120, 0)}],
				[1.8, {"e:cuello": Vector3(0.6, 0.35, 0.6), "p:cuello": Vector3(0, -0.02, 0.36), "garita": Vector3(0, 240, 0)}], [2.4, {"garita": Vector3(0, 350, 8), "e:cuello": Vector3(0.9, 0.9, 0.9)}], [3.0, {"garita": Vector3(0, 359, 0)}]]]
		&"mula_canto": # se ladea y vuelca una alforja / patea para atrás y llama a las piedras
			hit = "cuerpo"
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, {"cuerpo": Vector3(0, 0, -14), "alforja_d": Vector3(0, 0, 26), "cuello": Vector3(0, 0, 14)}], [0.85, {"cuerpo": Vector3(0, 0, 20), "alforja_d": Vector3(0, 0, -50), "alforja_i": Vector3(0, 0, 60), "p:cuerpo": Vector3(0.12, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.8, {"cuerpo": Vector3(-22, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0), "pata_i1": Vector3(-60, 0, 0), "pata_d1": Vector3(-60, 0, 0), "cana_i1": Vector3(-30, 0, 0), "cana_d1": Vector3(-30, 0, 0), "cuello": Vector3(-20, 0, 0)}],
				[1.15, {"cuello": Vector3(40, 0, 0), "mandibula": Vector3(-30, 0, 0), "oreja_i": Vector3(50, 0, 0), "oreja_d": Vector3(50, 0, 0)}], [1.9, {"cuello": Vector3(44, 0, 0), "mandibula": Vector3(-34, 0, 0), "oreja_i": Vector3(50, 0, 0), "oreja_d": Vector3(50, 0, 0)}], [2.6, {}]]]
		&"plomada_viva": # abre los dedos y lo suelta / lo hace oscilar cada vez más corto
			hit = "plomo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.7, {"p:mano": Vector3(0, 0.5, 0), "mano": Vector3(20, 0, 0), "parpado": Vector3(-40, 0, 0)}], [0.88, {"p:mano": Vector3(0, -0.24, 0), "dedo_0": Vector3(50, 0, 0), "dedo_1": Vector3(56, 0, 0), "dedo_2": Vector3(56, 0, 0), "dedo_3": Vector3(50, 0, 0), "e:hilo": Vector3(0.9, 1.12, 0.9)}], [1.5, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.9, {"hilo": Vector3(0, 0, 62), "parpado": Vector3(-30, 0, 0)}], [1.45, {"hilo": Vector3(0, 0, -54)}], [2.0, {"hilo": Vector3(0, 0, 38)}], [2.55, {"hilo": Vector3(0, 0, -20)}], [3.1, {"p:mano": Vector3(0, 0.3, 0)}], [3.3, {"p:mano": Vector3(0, -0.24, 0)}], [3.8, {}]]]
		&"ballesta_zancuda": # se levanta y clava las tres patas / da manivela y tira tres veces
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.55, {"p:cuerpo": Vector3(0, 0.34, 0.1), "pata_i0": Vector3(30, 0, -20), "pata_d0": Vector3(30, 0, 20), "pata_t": Vector3(-30, 0, 0)}], [0.75, {"p:cuerpo": Vector3(0, -0.12, -0.35), "cuerpo": Vector3(-14, 0, 0), "pata_i0": Vector3(34, 0, 0), "pata_d0": Vector3(34, 0, 0)}], [1.0, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [1.4, {}]]]
			var tiro := {"cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0.02, 0.14), "pala_i": Vector3(0, 12, 0), "pala_d": Vector3(0, -12, 0)}
			o["attack_b"] = [2.9, [[0.0, {}], [0.27, {"manivela_i": Vector3(120, 0, 0), "manivela_d": Vector3(120, 0, 0)}], [0.54, {"manivela_i": Vector3(240, 0, 0), "manivela_d": Vector3(240, 0, 0)}],
				[0.8, {"manivela_i": Vector3(359, 0, 0), "manivela_d": Vector3(359, 0, 0), "pala_i": Vector3(0, -14, 0), "pala_d": Vector3(0, 14, 0), "parpado": Vector3(20, 0, 0)}], [1.1, {}],
				[1.18, tiro], [1.5, {}], [1.78, tiro], [2.1, {}], [2.38, tiro], [2.9, {}]]]
		&"tambor_ordenes": # cuatro palillazos / levanta los dos palos y marca el compás con todo el cuerpo
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.45, {"cuerpo": Vector3(10, 0, 0), "brazo_i": Vector3(80, 0, 0), "brazo_d": Vector3(80, 0, 0)}], [0.6, {"cuerpo": Vector3(-14, 0, 0), "brazo_i": Vector3(80, 0, 0), "brazo_d": Vector3(20, 0, 0)}], [0.76, {"cuerpo": Vector3(-14, 0, 0), "brazo_i": Vector3(20, 0, 0), "brazo_d": Vector3(80, 0, 0)}],
				[0.9, {"cuerpo": Vector3(-14, 0, 0), "brazo_i": Vector3(80, 0, 0), "brazo_d": Vector3(20, 0, 0)}], [1.0, {"cuerpo": Vector3(-14, 0, 0), "brazo_i": Vector3(20, 0, 0), "brazo_d": Vector3(70, 0, 0)}], [1.4, {}]]]
			var arriba := {"brazo_i": Vector3(130, 0, -20), "brazo_d": Vector3(130, 0, 20), "cuerpo": Vector3(12, 0, 0)}
			var pega := {"brazo_i": Vector3(10, 0, 0), "brazo_d": Vector3(10, 0, 0), "e:cuerpo": Vector3(1.14, 0.84, 1.14), "p:cuerpo": Vector3(0, -0.05, 0), "p:morrion": Vector3(0, 0.12, 0)}
			o["attack_b"] = [3.0, [[0.0, {}], [0.8, arriba], [1.1, pega], [1.3, arriba], [1.5, pega], [2.0, arriba], [2.4, pega], [3.0, {}]]]
		&"mariscal_pedestal": # el sable va de hombro a hombro / señala un frente, otro y otro
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"torso": Vector3(0, -50, 0), "brazo_d": Vector3(60, 0, 60)}], [0.8, {"torso": Vector3(-8, 56, 0), "brazo_d": Vector3(64, 0, 10), "antebrazo_d": Vector3(-40, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"brazo_d": Vector3(150, 0, 0), "cabeza": Vector3(16, 0, 0)}], [1.0, {"torso": Vector3(0, 70, 0), "brazo_d": Vector3(60, 0, 0)}], [1.2, {"torso": Vector3(-6, 0, 0), "brazo_d": Vector3(60, 0, 0), "p:base": Vector3(0, 0.25, 0)}], [1.5, {"torso": Vector3(0, -70, 0), "brazo_d": Vector3(60, 0, 0)}], [2.8, {}]]]
		&"ariete_escarabajo": # retrocede y topa / clava el ariete en el piso
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"p:cuerpo": Vector3(0, -0.04, 0.4), "p:ariete": Vector3(0, 0, 0.2)}], [0.76, {"p:cuerpo": Vector3(0, 0, -0.6), "p:ariete": Vector3(0, 0, -0.16), "elitro_i": Vector3(0, 0, -34), "elitro_d": Vector3(0, 0, 34)}], [1.3, {}]]]
			o["attack_b"] = [2.3, [[0.0, {}], [0.85, {"cuerpo": Vector3(28, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "pata_i0": Vector3(0, 0, -30), "pata_d0": Vector3(0, 0, 30), "mandibula_i": Vector3(0, 30, 0), "mandibula_d": Vector3(0, -30, 0)}], [1.1, {"cuerpo": Vector3(-12, 0, 0), "ariete": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.2)}],
				[1.6, {"cuerpo": Vector3(-12, 0, 0), "ariete": Vector3(-16, 0, 0), "elitro_i": Vector3(0, 0, -50), "elitro_d": Vector3(0, 0, 50)}], [2.3, {}]]]
		&"centinela_perdido": # la alabarda va y vuelve con el garfio / golpea el piso y presenta armas
			o["attack_a"] = [1.7, [[0.0, {}], [0.6, {"torso": Vector3(8, -30, 0), "brazo_d": Vector3(-30, 0, 0), "asta": Vector3(-20, 0, 0)}], [0.8, {"torso": Vector3(-14, 24, 0), "brazo_d": Vector3(30, 0, 0), "asta": Vector3(-14, 0, 0), "p:asta": Vector3(0, 0, -0.7)}], [1.2, {"torso": Vector3(6, -20, 0), "brazo_d": Vector3(-10, 0, 0), "asta": Vector3(-14, 0, 90)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"brazo_d": Vector3(40, 0, 0), "p:asta": Vector3(0, 0.3, 0), "cabeza": Vector3(10, 0, 0)}], [1.15, {"brazo_d": Vector3(10, 0, 0), "torso": Vector3(-6, 0, 0), "brazo_i": Vector3(110, 0, 0), "cabeza": Vector3(0, -40, 0)}],
				[1.8, {"brazo_i": Vector3(110, 0, 0), "cabeza": Vector3(0, 40, 0), "cadera": Vector3(0, 30, 0)}], [2.8, {}]]]
		&"gallo_diana": # salta con los espolones / estira el cuello y toca diana
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.45, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "muslo_i": Vector3(50, 0, 0), "muslo_d": Vector3(30, 0, 0), "ala_i": Vector3(0, 0, -80), "ala_d": Vector3(0, 0, 80)}], [0.6, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.4, -0.3), "muslo_i": Vector3(90, 0, 0), "pierna_i": Vector3(20, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30)}],
				[0.76, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.3, -0.4), "muslo_d": Vector3(90, 0, 0), "pierna_d": Vector3(20, 0, 0), "ala_i": Vector3(0, 0, -90), "ala_d": Vector3(0, 0, 90)}], [1.2, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.6, {"cuello": Vector3(-30, 0, 0), "e:pecho": Vector3(1.25, 1.2, 1.25), "ala_i": Vector3(0, 0, -20), "ala_d": Vector3(0, 0, 20)}], [1.15, {"cuerpo": Vector3(18, 0, 0), "cuello": Vector3(16, 0, 0), "cabeza": Vector3(24, 0, 0), "e:campana": Vector3(1.35, 1.35, 1.35), "ala_i": Vector3(0, 0, -100), "ala_d": Vector3(0, 0, 100)}],
				[2.2, {"cuerpo": Vector3(20, 0, 0), "cuello": Vector3(18, 0, 0), "cabeza": Vector3(20, 0, 0), "e:campana": Vector3(1.25, 1.25, 1.25), "ala_i": Vector3(0, 0, -90), "ala_d": Vector3(0, 0, 90)}], [2.9, {}]]]
		&"marmita_brava": # el cucharón pasa por arriba y sirve / hierve hasta que levanta la tapa
			hit = "olla"
			o["attack_a"] = [1.5, [[0.0, {}], [0.6, {"cola_0": Vector3(-30, 0, 0), "cola_1": Vector3(20, 0, 0), "olla": Vector3(8, 0, 0)}], [0.82, {"cola_0": Vector3(-110, 0, 0), "cola_1": Vector3(30, 0, 0), "olla": Vector3(-14, 0, 0)}], [1.1, {"cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(20, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.5, {"e:olla": Vector3(1.06, 0.94, 1.06), "tapa": Vector3(-20, 0, 0)}], [0.8, {"e:olla": Vector3(0.94, 1.08, 0.94), "tapa": Vector3(-34, 0, 0)}], [1.15, {"e:olla": Vector3(1.12, 0.88, 1.12), "tapa": Vector3(60, 0, 0), "p:sopa": Vector3(0, 0.12, 0), "e:sopa": Vector3(1, 6, 1)}],
				[2.0, {"olla": Vector3(0, 0, 8), "tapa": Vector3(50, 0, 0), "p:sopa": Vector3(0, 0.06, 0)}], [3.0, {}]]]
		&"empujador_hondo": # se deja caer de frente / apoya las dos manos y empuja contra nada
			hit = "losa"
			o["attack_a"] = [1.9, [[0.0, {}], [0.75, {"losa": Vector3(18, 0, 0), "brazo_i": Vector3(100, 0, -20), "brazo_d": Vector3(100, 0, 20), "e:boca": Vector3(1.4, 1.8, 1)}], [0.98, {"losa": Vector3(-58, 0, 0), "p:losa": Vector3(0, -0.3, -0.3), "muslo_i": Vector3(56, 0, 0), "muslo_d": Vector3(56, 0, 0), "brazo_i": Vector3(60, 0, -30), "brazo_d": Vector3(60, 0, 30)}], [1.9, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.8, {"losa": Vector3(12, 0, 0), "p:losa": Vector3(0, 0, 0.2), "brazo_i": Vector3(10, 0, 0), "brazo_d": Vector3(10, 0, 0), "antebrazo_i": Vector3(50, 0, 0), "antebrazo_d": Vector3(50, 0, 0)}], [1.15, {"losa": Vector3(-20, 0, 0), "p:losa": Vector3(0, -0.02, -0.4), "brazo_i": Vector3(56, 0, 0), "brazo_d": Vector3(56, 0, 0), "antebrazo_i": Vector3(-30, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "palma_i": Vector3(80, 0, 0), "palma_d": Vector3(80, 0, 0)}],
				[2.2, {"losa": Vector3(-24, 0, 3), "p:losa": Vector3(0, -0.02, -0.5), "brazo_i": Vector3(56, 0, 0), "brazo_d": Vector3(56, 0, 0), "antebrazo_i": Vector3(-30, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "palma_i": Vector3(80, 0, 0), "palma_d": Vector3(80, 0, 0), "e:boca": Vector3(1.6, 2.2, 1)}], [3.0, {}]]]
		&"botas_huerfanas": # zapateo / taconazo de firmes y a marchar
			hit = "raiz"
			o["attack_a"] = [1.3, [[0.0, {}], [0.4, {"p:bota_i": Vector3(0, 0.5, 0), "bota_i": Vector3(20, 0, 0)}], [0.5, {"p:bota_d": Vector3(0, 0.5, 0), "bota_d": Vector3(20, 0, 0)}], [0.6, {"p:bota_i": Vector3(0, 0.45, -0.1), "bota_i": Vector3(20, 0, 0)}], [0.7, {"p:bota_d": Vector3(0, 0.45, -0.1), "bota_d": Vector3(20, 0, 0)}], [0.85, {"p:bota_i": Vector3(0, 0.5, 0), "p:bota_d": Vector3(0, 0.5, 0)}], [0.95, {}], [1.3, {}]]]
			o["attack_b"] = [2.5, [[0.0, {}], [0.35, {"bota_i": Vector3(0, -30, 0), "bota_d": Vector3(0, 30, 0)}], [0.5, {"p:bota_i": Vector3(0.05, 0, 0), "p:bota_d": Vector3(-0.05, 0, 0)}], [0.8, {"p:bota_i": Vector3(0, 0.6, 0), "bota_i": Vector3(30, 0, 0)}], [1.0, {}], [1.2, {"p:bota_d": Vector3(0, 0.6, 0), "bota_d": Vector3(30, 0, 0)}], [1.4, {}], [1.6, {"p:bota_i": Vector3(0, 0.6, 0), "bota_i": Vector3(30, 0, 0)}], [1.8, {}], [2.0, {"p:bota_d": Vector3(0, 0.6, 0), "bota_d": Vector3(30, 0, 0)}], [2.5, {}]]]
		&"andamio_suelto": # la tabla cae atravesada / voltea la escalera hacia adelante
			hit = "marco"
			o["attack_a"] = [1.7, [[0.0, {}], [0.7, {"brazo_d": Vector3(96, 0, 0), "marco": Vector3(6, -10, 0)}], [0.9, {"brazo_d": Vector3(-16, 0, 0), "tablon": Vector3(0, 60, 0), "marco": Vector3(-8, 14, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"p:escalera": Vector3(0.1, 0.5, -0.3), "escalera": Vector3(20, 0, -8), "marco": Vector3(4, 0, 0)}], [1.15, {"p:escalera": Vector3(0.6, 0.0, -1.0), "escalera": Vector3(-84, 0, -8), "marco": Vector3(-10, 0, 0), "boca": Vector3(0, 0, -16)}], [1.9, {"p:escalera": Vector3(0.6, 0.0, -1.0), "escalera": Vector3(-84, 0, -8), "marco": Vector3(-6, 0, 0)}], [2.8, {}]]]
		&"quirquincho_canon": # se hace bolita y rueda / levanta la boca, chispa y retroceso
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.45, {"cabeza": Vector3(-70, 0, 0), "p:cabeza": Vector3(0, -0.02, 0.14), "cola_0": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.15)}], [0.57, {"cuerpo": Vector3(-120, 0, 0), "p:cuerpo": Vector3(0, 0.4, -0.2), "cabeza": Vector3(-70, 0, 0), "p:cabeza": Vector3(0, -0.02, 0.14)}],
				[0.7, {"cuerpo": Vector3(-240, 0, 0), "p:cuerpo": Vector3(0, 0.55, -0.4), "cabeza": Vector3(-70, 0, 0), "p:cabeza": Vector3(0, -0.02, 0.14)}], [0.84, {"cuerpo": Vector3(-359, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.5)}], [1.3, {"cuerpo": Vector3(-360, 0, 0)}]]]
			o["attack_b"] = [2.3, [[0.0, {}], [0.6, {"canon": Vector3(38, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [1.0, {"canon": Vector3(44, 0, 0), "cabeza": Vector3(-34, 0, 0), "e:chispa": Vector3(3, 3, 3), "oreja_i": Vector3(60, 0, 0), "oreja_d": Vector3(60, 0, 0)}], [1.12, {"canon": Vector3(50, 0, 0), "p:canon": Vector3(0, -0.04, 0.26), "p:cuerpo": Vector3(0, -0.06, 0.3), "e:cuerpo": Vector3(1.1, 0.85, 1.05)}], [2.3, {}]]]
		&"estandarte_jirones": # tres lanzazos / se acuesta en el aire y el paño se tiende entero
			hit = "asta"
			o["attack_a"] = [1.4, [[0.0, {}], [0.5, {"asta": Vector3(-30, 24, 0), "p:asta": Vector3(0, 0.1, 0.4)}], [0.64, {"asta": Vector3(-72, 24, 0), "p:asta": Vector3(0, 0.0, -0.5)}], [0.78, {"asta": Vector3(-50, -24, 0), "p:asta": Vector3(0, 0, 0.1)}], [0.9, {"asta": Vector3(-72, -24, 0), "p:asta": Vector3(0, 0, -0.5)}], [1.05, {"asta": Vector3(-76, 0, 0), "p:asta": Vector3(0, 0, -0.8)}], [1.4, {}]]]
			var tendido := {"asta": Vector3(-60, 0, 0), "p:asta": Vector3(0, 0.6, -0.5)}
			for k in 5:
				tendido["tira_%d" % k] = Vector3(-50, 0, 0)
				tendido["medio_%d" % k] = Vector3(24, 0, 0)
			o["attack_b"] = [2.8, [[0.0, {}], [0.8, {"asta": Vector3(24, 0, 0), "p:asta": Vector3(0, 0.7, 0.3), "e:mascara": Vector3(1.2, 1.2, 1.2)}], [1.2, tendido], [2.0, tendido], [2.8, {}]]]
		&"murcielago_cerrojo": # sacude el manojo / se envuelve, se abre y grita
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.45, {"cuerpo": Vector3(34, 0, 0), "llave_i": Vector3(-40, 0, 0), "llave_d": Vector3(-40, 0, 0), "cadena": Vector3(-30, 0, 0)}], [0.6, {"cuerpo": Vector3(20, 0, 30), "llave_i": Vector3(80, 0, -20), "llave_d": Vector3(80, 0, 20), "cadena": Vector3(70, 0, 0)}], [0.76, {"cuerpo": Vector3(20, 0, -30), "llave_i": Vector3(80, 0, 30), "llave_d": Vector3(80, 0, -30)}], [1.2, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.7, {"ala_i": Vector3(0, 70, 0), "ala_d": Vector3(0, -70, 0), "punta_i": Vector3(0, 70, 0), "punta_d": Vector3(0, -70, 0), "cabeza": Vector3(-30, 0, 0), "e:oreja_i": Vector3(0.7, 0.7, 0.7), "e:oreja_d": Vector3(0.7, 0.7, 0.7)}],
				[1.1, {"ala_i": Vector3(0, 0, -34), "ala_d": Vector3(0, 0, 34), "cabeza": Vector3(20, 0, 0), "e:oreja_i": Vector3(1.4, 1.4, 1.2), "e:oreja_d": Vector3(1.4, 1.4, 1.2), "p:arco": Vector3(0, 0.14, 0)}], [2.0, {"ala_i": Vector3(0, 0, -20), "ala_d": Vector3(0, 0, 20), "cabeza": Vector3(16, 0, 0), "e:oreja_i": Vector3(1.3, 1.3, 1.2), "e:oreja_d": Vector3(1.3, 1.3, 1.2), "p:arco": Vector3(0, 0.14, 0)}], [2.7, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

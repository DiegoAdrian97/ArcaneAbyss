extends "res://src/enemies/vidriera/cuerpo_vidriera.gd"
## Cuerpos de las criaturas de la Costra Negra (Tierras Calcinadas): los vaciados que la fundición de abajo sacó sin que
## nadie se los pidiera, y los bichos que se criaron en su ceniza. El armado, las mallas y las animaciones vienen de la
## Vidriera; acá están solo sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const TINTES := {
	"basalto": ["roca_volcanica", "4a4542", 0.8, 2.0, 1.0, 0.0], "costra": ["roca_volcanica", "6e5648", 0.85, 2.6, 1.0, 0.0],
	"escoria": ["roca_volcanica", "84563c", 0.7, 3.2, 1.0, 0.0],
	"hierro_viejo": ["hierro", "6b5a4c", 0.6, 3.0, 1.0, 0.7], "hierro_negro": ["hierro", "34302d", 0.45, 3.0, 1.0, 0.85],
	"acero": ["hierro", "a2a6ac", 0.25, 3.0, 1.0, 0.95], "cobre": ["bronce", "a85a38", 0.35, 2.0, 1.0, 0.9],
	"refractario": ["ladrillo_oscuro", "a06a50", 0.85, 1.6, 1.0, 0.0], "arena_molde": ["grava", "8c7a64", 0.95, 3.0, 1.0, 0.0],
	"cuero_fuelle": ["cuero", "7c4630", 0.7, 2.5, 1.0, 0.0], "madera_quemada": ["madera_viga", "40322a", 0.9, 2.2, 1.0, 0.0],
	"carbon": ["corteza_muerta", "2e2a28", 0.9, 2.6, 1.0, 0.0], "ceniza": ["ceniza", "9a948e", 0.95, 2.5, 1.0, 0.0],
	"pelo_tizne": ["pelaje", "3a3432", 0.9, 2.5, 1.0, 0.0], "pelo_rojo": ["pelaje", "8f4628", 0.85, 2.5, 1.0, 0.0],
	"pluma_ceniza": ["plumas", "7a7370", 0.8, 2.4, 1.0, 0.0], "pellejo": ["cuero", "b06c56", 0.6, 3.0, 1.0, 0.0],
	"piel_salamandra": ["piel_bicho", "3c302a", 0.35, 2.6, 1.0, 0.0], "vientre": ["piel_bicho", "c8702e", 0.4, 3.0, 1.0, 0.0],
	"quitina": ["piel_bicho", "56342a", 0.3, 2.8, 1.0, 0.0], "quitina_roja": ["piel_bicho", "9a3c26", 0.28, 2.8, 1.0, 0.0],
	"colmillo": ["colmillo", "d6c6a8", 0.4, 3.0, 1.0, 0.0], "obsidiana": ["obsidiana", "2a2630", 0.1, 1.8, 1.0, 0.0],
	"piedra_muela": ["piedra_partida", "958c7e", 0.85, 3.0, 1.0, 0.0],
	"velo": ["tela", "5a5558", 0.9, 2.0, 0.6, 0.0], "tul": ["tela", "9a9498", 0.9, 2.5, 0.42, 0.0],
	"membrana": ["membrana", "d06a34", 0.4, 2.0, 0.6, 0.0], "vidrio_escoria": ["obsidiana", "6a3826", 0.12, 1.6, 0.7, 0.0],
	"iman_rojo": ["hierro", "a8332a", 0.4, 3.0, 1.0, 0.5], "iman_azul": ["hierro", "2f5a9a", 0.4, 3.0, 1.0, 0.5],
}
## clave -> [color, energía]
const ASCUAS := {"lava": ["ff6a1a", 4.0], "lava_clara": ["ffb040", 4.5], "brasa": ["ff3c14", 2.6], "ojo": ["ffd24a", 4.0],
	"ojo_rojo": ["ff2a1a", 3.5], "soplete": ["6ab8ff", 5.0], "chispa": ["fff0c0", 4.0]}
const ELITE := {"nombre": "elite", "oculta": true}
const VUELAN: Array[StringName] = [&"buitre_ceniza", &"medusa_escoria", &"imantado"]
const BAJOS: Array[StringName] = [&"vagoneta_hambrienta", &"pulga_ascua", &"salamandra_mecha", &"zorro_tizne", &"tortuga_costra",
	&"arana_clavera", &"cigarra_fragua", &"ciempies_eslabon", &"topo_basalto"]
const NULO := Vector3.ZERO

static var _hornada: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _hornada.has(especie):
		var l: Array = []
		_vaciar(especie, l)
		_hornada[especie] = l
	return _hornada[especie]

func _pintura(key: String) -> Material:
	return _material(key, ASCUAS, TINTES, "calcinada_")

func _andares() -> Dictionary:
	return _marchas(especie)

func _golpes() -> Dictionary:
	return _gestos(especie)

## Para gestos escritos en segundos reales, con el golpe donde vence el aviso. El enemigo estira cada animación según su
## `windup`, así que acá se compensa: sin esto, los avisos cortos pegarían con el cuerpo antes de tiempo.
func _al_aviso(gestos: Dictionary) -> Dictionary:
	var ficha := load("res://data/enemy/%s.tres" % especie) as EnemyDefinition
	for ataque: Dictionary in ficha.attacks:
		var gesto: Array = gestos[String(ataque.anim)]
		var aviso := EnemyAttacks.windup(ataque)
		var claves: Array = []
		for k: Array in gesto[1]:
			claves.append([float(k[0]) / aviso, k[1]])
		gestos[String(ataque.anim)] = [float(gesto[0]) / aviso, claves]
	return gestos


# --- Piezas ---

## Como _pz, pero un nombre con * sale dos veces, espejado: _i a la izquierda y _d a la derecha.
static func _q(l: Array, n: String, p: String, at: Vector3, rot := NULO, m := "", s := [], mat := "", off := NULO, mrot := NULO,
		esc := Vector3.ONE) -> void:
	if not n.contains("*"):
		_pz(l, n, p, at, rot, m, s, mat, off, mrot, esc)
		return
	for lado: float in [-1.0, 1.0]:
		var c := "i" if lado < 0.0 else "d"
		_pz(l, n.replace("*", c), p.replace("*", c), Vector3(at.x * lado, at.y, at.z), Vector3(rot.x, rot.y * lado, rot.z * lado), m, s, mat,
			Vector3(off.x * lado, off.y, off.z), Vector3(mrot.x, mrot.y * lado, mrot.z * lado), esc)


## Un tramo de pata o de brazo: cuelga de su articulación y se afina de `r0` a `r1`.
static func _tramo(l: Array, n: String, p: String, at: Vector3, rot: Vector3, largo: float, r0: float, r1: float, mat: String) -> void:
	_q(l, n, p, at, rot, "cono", [r1, r0, largo, 10], mat, Vector3(0, -largo * 0.5, 0))


static func _vaciar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"yunquero": _yunquero(l)
		&"vagoneta_hambrienta": _vagoneta(l)
		&"crisolero": _crisolero(l)
		&"pulga_ascua": _pulga(l)
		&"moldero": _moldero(l)
		&"fuelle_vivo": _fuelle(l)
		&"imantado": _imantado(l)
		&"salamandra_mecha": _salamandra(l)
		&"buitre_ceniza": _buitre(l)
		&"tenazon": _tenazon(l)
		&"esmeril_loco": _esmeril(l)
		&"zorro_tizne": _zorro(l)
		&"tortuga_costra": _tortuga(l)
		&"carbonizado": _carbonizado(l)
		&"arana_clavera": _arana(l)
		&"medusa_escoria": _medusa(l)
		&"cigarra_fragua": _cigarra(l)
		&"novia_hollin": _novia(l)
		&"ciempies_eslabon": _ciempies(l)
		&"topo_basalto": _topo(l)


## Tocón de fragua que echó piernas: el yunque que tenía encima le quedó de cabeza, con el cuerno para adelante.
static func _yunquero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.78, 0), NULO, "caja", [0.62, 0.2, 0.42], "hierro_viejo")
	_tramo(l, "muslo_*", "cadera", Vector3(0.2, -0.06, 0), NULO, 0.36, 0.17, 0.15, "hierro_negro")
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.36, 0), NULO, "caja", [0.3, 0.34, 0.42], "basalto", Vector3(0, -0.17, -0.04))
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), NULO, "cono", [0.38, 0.46, 0.72, 14], "madera_quemada", Vector3(0, 0.36, 0))
	_q(l, "aro_0", "torso", Vector3(0, 0.14, 0), NULO, "toro", [0.36, 0.43], "hierro_negro")
	_q(l, "aro_1", "torso", Vector3(0, 0.58, 0), NULO, "toro", [0.4, 0.49], "hierro_negro")
	_q(l, "grieta", "torso", Vector3(0, 0.36, -0.4), Vector3(-6, 0, 8), "caja", [0.07, 0.34, 0.06], "lava")
	_q(l, "grieta_b", "torso", Vector3(-0.2, 0.32, -0.36), Vector3(-6, 28, -14), "caja", [0.05, 0.2, 0.05], "brasa")
	_q(l, "cuello", "torso", Vector3(0, 0.72, 0), NULO, "caja", [0.44, 0.12, 0.34], "hierro_negro", Vector3(0, 0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, 0), NULO, "caja", [0.3, 0.16, 0.32], "hierro_viejo", Vector3(0, 0.08, 0))
	_q(l, "mesa", "cabeza", Vector3(0, 0.16, 0), NULO, "caja", [0.42, 0.2, 0.62], "acero", Vector3(0, 0.1, 0.04))
	_q(l, "cuerno", "mesa", Vector3(0, 0.11, -0.27), NULO, "cono", [0.15, 0.02, 0.44, 14], "acero", Vector3(0, 0, -0.22), Vector3(-90, 0, 0))
	_q(l, "talon", "mesa", Vector3(0, 0.13, 0.35), NULO, "caja", [0.3, 0.12, 0.22], "acero", Vector3(0, 0, 0.08))
	_q(l, "ojo_*", "cabeza", Vector3(0.09, 0.09, -0.17), NULO, "esfera", [0.045], "ojo")
	_q(l, "hombro_*", "torso", Vector3(0.5, 0.6, 0), Vector3(0, 0, 14), "esfera", [0.2], "hierro_viejo")
	_tramo(l, "brazo_*", "hombro_*", Vector3(0.04, -0.06, 0), NULO, 0.42, 0.13, 0.11, "hierro_negro")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(30, 0, 0), 0.36, 0.12, 0.15, "cobre")
	_q(l, "mazo_*", "antebrazo_*", Vector3(0, -0.42, 0), NULO, "caja", [0.28, 0.26, 0.46], "acero")
	_q(l, "cincho_*", "mazo_*", NULO, NULO, "caja", [0.3, 0.28, 0.1], "cobre")
	_pz(l, "corona", "mesa", Vector3(0, 0.26, 0.04), NULO, "toro", [0.15, 0.2], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Vagoneta de mineral que volvió sola de la galería: la chapa de adelante cae como mandíbula y adentro sigue prendida.
static func _vagoneta(l: Array) -> void:
	_q(l, "chasis", "raiz", Vector3(0, 0.34, 0), NULO, "caja", [0.8, 0.12, 1.2], "hierro_negro")
	for k in 2:
		_q(l, "rueda_*%d" % k, "chasis", Vector3(0.46, -0.08, -0.38 + 0.76 * k), NULO, "cono", [0.24, 0.24, 0.09, 18], "hierro_viejo", NULO, Vector3(0, 0, 90))
		_q(l, "maza_*%d" % k, "rueda_*%d" % k, Vector3(0.05, 0, 0), NULO, "esfera", [0.07], "cobre")
		_q(l, "rayo_*%d" % k, "rueda_*%d" % k, Vector3(0.05, 0, 0), NULO, "caja", [0.03, 0.4, 0.05], "hierro_negro")
	_q(l, "tina", "chasis", Vector3(0, 0.06, 0), NULO, "caja", [0.76, 0.05, 1.12], "hierro_viejo")
	_q(l, "pared_*", "tina", Vector3(0.38, 0, 0), Vector3(0, 0, -12), "caja", [0.05, 0.6, 1.16], "hierro_viejo", Vector3(0, 0.3, 0))
	_q(l, "fleje_*", "pared_*", Vector3(0.03, 0.3, 0), NULO, "caja", [0.05, 0.08, 1.18], "cobre")
	_q(l, "fondo", "tina", Vector3(0, 0, 0.56), Vector3(12, 0, 0), "caja", [0.94, 0.6, 0.05], "hierro_viejo", Vector3(0, 0.3, 0))
	_q(l, "mandibula", "tina", Vector3(0, 0, -0.56), Vector3(-24, 0, 0), "caja", [0.9, 0.46, 0.06], "hierro_negro", Vector3(0, 0.23, 0))
	_q(l, "tapa", "tina", Vector3(0, 0.62, 0.6), Vector3(10, 0, 0), "caja", [1.02, 0.06, 1.3], "hierro_negro", Vector3(0, 0.03, -0.62))
	for k in 6:
		_q(l, "colmillo_%d" % k, "mandibula", Vector3(-0.375 + 0.15 * k, 0.44, 0), NULO, "cono", [0.05, 0.005, 0.18, 5], "colmillo", Vector3(0, 0.09, 0))
		_q(l, "diente_%d" % k, "tapa", Vector3(-0.375 + 0.15 * k, 0, -1.22), NULO, "cono", [0.05, 0.005, 0.18, 5], "colmillo", Vector3(0, -0.09, 0), Vector3(180, 0, 0))
	_q(l, "brasas", "tina", Vector3(0, 0.22, 0), NULO, "esfera", [0.36, 0.42], "lava", NULO, NULO, Vector3(1, 1, 1.35))
	for k in 5:
		_q(l, "carbon_%d" % k, "brasas", Vector3(sin(k * 2.4) * 0.2, 0.18, cos(k * 2.4) * 0.3), Vector3(30 * k, 50 * k, 0), "caja", [0.16, 0.13, 0.15], "carbon")
	_q(l, "lengua", "tina", Vector3(0, 0.12, -0.4), Vector3(8, 0, 0), "capsula", [0.09, 0.5], "brasa", Vector3(0, 0, -0.12), Vector3(90, 0, 0))
	_q(l, "farol_*", "tapa", Vector3(0.3, 0.12, -1.1), NULO, "cono", [0.11, 0.08, 0.16, 12], "cobre", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "farol_*", Vector3(0, 0, -0.06), NULO, "esfera", [0.08], "ojo")
	_q(l, "enganche", "chasis", Vector3(0, 0.02, 0.68), NULO, "toro", [0.07, 0.12], "hierro_negro")
	_pz(l, "corona", "tapa", Vector3(0, 0.1, -0.5), NULO, "toro", [0.2, 0.26], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Crisol de barro refractario que camina en tres patas de trípode, siempre a punto de volcarse.
static func _crisolero(l: Array) -> void:
	_q(l, "olla", "raiz", Vector3(0, 1.08, 0), NULO, "cono", [0.34, 0.52, 0.7, 18], "refractario", Vector3(0, 0.2, 0))
	_q(l, "panza", "olla", Vector3(0, -0.14, 0), NULO, "esfera", [0.35, 0.46], "refractario")
	_q(l, "zuncho", "olla", Vector3(0, 0.0, 0), NULO, "toro", [0.37, 0.45], "hierro_negro")
	_q(l, "labio", "olla", Vector3(0, 0.55, 0), NULO, "toro", [0.45, 0.57], "refractario")
	_q(l, "metal", "olla", Vector3(0, 0.54, 0), NULO, "cono", [0.48, 0.48, 0.05, 18], "lava")
	for k in 4:
		_q(l, "burbuja_%d" % k, "metal", Vector3(sin(k * 1.9) * 0.27, 0.03, cos(k * 1.9) * 0.27), NULO, "esfera", [0.05 + 0.02 * (k % 3)], "lava_clara")
	_q(l, "vertedor", "olla", Vector3(0, 0.5, -0.52), Vector3(-24, 0, 0), "caja", [0.24, 0.08, 0.26], "refractario")
	_q(l, "hilo", "vertedor", Vector3(0, 0.05, 0), NULO, "caja", [0.13, 0.04, 0.3], "lava")
	for k in 3:
		var rumbo := 35.0 + 125.0 * k
		_q(l, "chorreada_%d" % k, "olla", NULO, Vector3(0, rumbo, 0), "capsula", [0.045, 0.24 + 0.08 * k], "lava", Vector3(0, 0.36 - 0.05 * k, -0.49 + 0.02 * k), Vector3(14, 0, 0))
		var r := deg_to_rad(60.0 + 120.0 * k)
		_tramo(l, "pata_%d" % k, "olla", Vector3(-sin(r) * 0.3, -0.16, -cos(r) * 0.3), Vector3(28, 60 + 120 * k, 0), 0.5, 0.09, 0.07, "hierro_negro")
		_tramo(l, "cana_%d" % k, "pata_%d" % k, Vector3(0, -0.5, 0), Vector3(-44, 0, 0), 0.48, 0.07, 0.05, "hierro_viejo")
		_q(l, "una_%d" % k, "cana_%d" % k, Vector3(0, -0.46, 0), Vector3(16, 0, 0), "caja", [0.16, 0.06, 0.24], "hierro_negro", Vector3(0, 0, -0.05))
	_q(l, "asa_*", "olla", Vector3(0.56, 0.22, 0), NULO, "toro", [0.09, 0.15], "hierro_negro", NULO, Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "asa_*", Vector3(0.1, -0.08, 0), Vector3(34, 0, 16), 0.38, 0.06, 0.05, "hierro_viejo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(56, 0, -10), 0.34, 0.05, 0.06, "hierro_viejo")
	_q(l, "cuchara_*", "antebrazo_*", Vector3(0, -0.4, 0), NULO, "cono", [0.13, 0.08, 0.14, 12], "cobre")
	_q(l, "ojo_*", "olla", Vector3(0.15, 0.24, -0.45), NULO, "esfera", [0.06], "ojo")
	_q(l, "boca", "olla", Vector3(0, 0.05, -0.41), NULO, "caja", [0.26, 0.06, 0.08], "lava")
	_pz(l, "corona", "olla", Vector3(0, 0.74, 0), NULO, "toro", [0.24, 0.3], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Pulga del tamaño de un perro: chata de costado, llena de brasa, con las patas de atrás dobladas como un resorte.
static func _pulga(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), Vector3(8, 0, 0), "esfera", [0.28, 0.58], "quitina_roja", NULO, NULO, Vector3(0.62, 1, 1.25))
	for k in 4:
		_q(l, "placa_%d" % k, "cuerpo", Vector3(0, 0.03, -0.2 + 0.14 * k), Vector3(-12, 0, 0), "esfera", [0.27 + 0.02 * (k % 3), 0.6], "quitina", NULO, NULO, Vector3(0.66, 1, 0.24))
		_q(l, "espina_%d" % k, "cuerpo", Vector3(0, 0.27, -0.16 + 0.14 * k), Vector3(42, 0, 0), "cono", [0.03, 0.003, 0.16, 5], "hierro_negro", Vector3(0, 0.07, 0))
	_q(l, "abdomen", "cuerpo", Vector3(0, 0.02, 0.32), Vector3(14, 0, 0), "esfera", [0.24, 0.5], "brasa", Vector3(0, 0, 0.06), NULO, Vector3(0.58, 1, 1))
	_q(l, "anillo_a", "abdomen", Vector3(0, 0, 0.08), NULO, "esfera", [0.26, 0.54], "quitina", NULO, NULO, Vector3(0.6, 1, 0.2))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.36), Vector3(-14, 0, 0), "esfera", [0.17, 0.32], "quitina_roja", Vector3(0, -0.02, -0.04), NULO, Vector3(0.7, 1, 1))
	_tramo(l, "trompa", "cabeza", Vector3(0, -0.13, -0.1), Vector3(24, 0, 0), 0.24, 0.035, 0.008, "hierro_negro")
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.05, -0.1), NULO, "esfera", [0.042], "ojo")
	_q(l, "antena_*", "cabeza", Vector3(0.05, 0.1, -0.1), Vector3(-38, 0, -16), "cono", [0.012, 0.004, 0.24, 5], "quitina", Vector3(0, 0.12, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.13, -0.14, -0.24 + 0.2 * k), Vector3(14 - 24 * k, 0, 34), 0.2, 0.04, 0.03, "quitina")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.2, 0), Vector3(0, 0, -42), 0.2, 0.03, 0.01, "hierro_negro")
	_tramo(l, "muslo_*", "cuerpo", Vector3(0.17, 0.0, 0.18), Vector3(-128, 0, 0), 0.4, 0.1, 0.05, "quitina_roja")
	_tramo(l, "tibia_*", "muslo_*", Vector3(0, -0.4, 0), Vector3(150, 0, 0), 0.6, 0.05, 0.03, "quitina")
	_tramo(l, "tarso_*", "tibia_*", Vector3(0, -0.6, 0), Vector3(-84, 0, 0), 0.24, 0.03, 0.012, "hierro_negro")
	_pz(l, "corona", "cuerpo", Vector3(0, 0.44, -0.1), NULO, "toro", [0.12, 0.16], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Caja de moldeo de dos mitades: la de adelante es una puerta con bisagra, y adentro hay alguien a medio colar.
static func _moldero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.86, 0), NULO, "caja", [0.5, 0.16, 0.3], "hierro_viejo")
	_q(l, "muslo_*", "cadera", Vector3(0.15, -0.06, 0), NULO, "caja", [0.18, 0.4, 0.22], "arena_molde", Vector3(0, -0.2, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.4, 0), NULO, "caja", [0.22, 0.38, 0.3], "hierro_viejo", Vector3(0, -0.19, -0.02))
	_q(l, "torso", "cadera", Vector3(0, 0.08, 0), NULO, "caja", [0.78, 0.84, 0.16], "arena_molde", Vector3(0, 0.42, 0.1))
	_q(l, "marco_atras", "torso", Vector3(0, 0.42, 0.19), NULO, "caja", [0.84, 0.9, 0.05], "hierro_viejo")
	_q(l, "colada", "torso", Vector3(0, 0.34, 0.0), NULO, "capsula", [0.13, 0.58], "lava")
	_q(l, "colada_cabeza", "torso", Vector3(0, 0.71, 0.0), NULO, "esfera", [0.1], "lava_clara")
	_q(l, "colada_brazo_*", "torso", Vector3(0.12, 0.52, 0.0), Vector3(0, 0, 38), "capsula", [0.05, 0.36], "lava", Vector3(0, -0.14, 0))
	_q(l, "puerta", "torso", Vector3(-0.39, 0, -0.08), NULO, "caja", [0.78, 0.84, 0.1], "arena_molde", Vector3(0.39, 0.42, 0))
	_q(l, "marco_bisagra", "puerta", Vector3(0, 0.42, 0), NULO, "caja", [0.06, 0.9, 0.14], "hierro_viejo")
	_q(l, "marco_filo", "puerta", Vector3(0.78, 0.42, 0), NULO, "caja", [0.06, 0.9, 0.14], "hierro_viejo")
	_q(l, "marco_arriba", "puerta", Vector3(0.39, 0.86, 0), NULO, "caja", [0.84, 0.06, 0.14], "hierro_viejo")
	_q(l, "marco_abajo", "puerta", Vector3(0.39, 0.0, 0), NULO, "caja", [0.84, 0.06, 0.14], "hierro_viejo")
	_q(l, "sello", "puerta", Vector3(0.39, 0.34, -0.05), NULO, "capsula", [0.1, 0.44], "brasa", NULO, NULO, Vector3(1, 1, 0.2))
	_q(l, "sello_cabeza", "puerta", Vector3(0.39, 0.67, -0.05), NULO, "esfera", [0.085], "brasa", NULO, NULO, Vector3(1, 1, 0.24))
	for k in 2:
		_q(l, "cierre_%d" % k, "puerta", Vector3(0.79, 0.2 + 0.44 * k, 0.04), NULO, "caja", [0.1, 0.1, 0.24], "cobre")
	_q(l, "cabeza", "torso", Vector3(0, 0.86, 0.04), NULO, "caja", [0.34, 0.32, 0.34], "arena_molde", Vector3(0, 0.16, 0))
	_q(l, "faja", "cabeza", Vector3(0, 0.06, 0), NULO, "caja", [0.38, 0.06, 0.38], "hierro_viejo")
	_q(l, "embudo", "cabeza", Vector3(0, 0.32, 0), NULO, "cono", [0.07, 0.18, 0.2, 14], "hierro_negro", Vector3(0, 0.1, 0))
	_q(l, "metal", "embudo", Vector3(0, 0.19, 0), NULO, "cono", [0.16, 0.16, 0.03, 14], "lava")
	_q(l, "ojo", "cabeza", Vector3(0, 0.18, -0.17), NULO, "caja", [0.22, 0.05, 0.03], "ojo")
	_q(l, "hombro_*", "torso", Vector3(0.5, 0.7, 0.04), NULO, "caja", [0.2, 0.24, 0.28], "hierro_viejo")
	_q(l, "brazo_*", "hombro_*", Vector3(0.02, -0.1, 0), Vector3(0, 0, 6), "caja", [0.14, 0.36, 0.16], "arena_molde", Vector3(0, -0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(20, 0, 0), "caja", [0.18, 0.34, 0.2], "hierro_viejo", Vector3(0, -0.17, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.4, 0), NULO, "caja", [0.2, 0.14, 0.24], "lava")
	_pz(l, "corona", "embudo", Vector3(0, 0.3, 0), NULO, "toro", [0.17, 0.22], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Fuelle de fragua en cuatro patas: las tablas se abren y se cierran solas, y la tobera es la cara.
static func _fuelle(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.84, 0), NULO, "caja", [0.66, 0.06, 0.96], "madera_quemada", Vector3(0, -0.16, 0.04))
	_q(l, "bolsa", "cuerpo", Vector3(0, -0.12, -0.42), Vector3(-9, 0, 0), "caja", [0.5, 0.2, 0.84], "cuero_fuelle", Vector3(0, 0.08, 0.44))
	for k in 4:
		_q(l, "pliegue_%d" % k, "cuerpo", Vector3(0, -0.11 + 0.02 * k, -0.42), Vector3(-4 - 4.5 * k, 0, 0), "caja", [0.62, 0.03, 0.9], "cuero_fuelle", Vector3(0, 0.02, 0.46))
	_q(l, "tabla", "cuerpo", Vector3(0, -0.02, -0.42), Vector3(-22, 0, 0), "caja", [0.68, 0.06, 0.98], "madera_quemada", Vector3(0, 0.03, 0.47))
	_q(l, "valvula", "tabla", Vector3(0, 0.08, 0.55), NULO, "cono", [0.12, 0.09, 0.06, 14], "cobre")
	_q(l, "herraje_*", "tabla", Vector3(0.24, 0.07, 0.45), NULO, "caja", [0.05, 0.03, 0.94], "hierro_negro")
	_q(l, "mango_arriba", "tabla", Vector3(0, 0.03, 0.94), NULO, "caja", [0.12, 0.06, 0.34], "madera_quemada", Vector3(0, 0, 0.14))
	_q(l, "mango_abajo", "cuerpo", Vector3(0, -0.16, 0.5), Vector3(8, 0, 0), "caja", [0.12, 0.06, 0.34], "madera_quemada", Vector3(0, 0, 0.14))
	_q(l, "cuello", "cuerpo", Vector3(0, -0.08, -0.5), NULO, "caja", [0.4, 0.28, 0.18], "hierro_viejo")
	_q(l, "tobera", "cuello", Vector3(0, -0.02, -0.08), Vector3(-6, 0, 0), "cono", [0.15, 0.05, 0.44, 14], "cobre", Vector3(0, 0, -0.22), Vector3(-90, 0, 0))
	_q(l, "boca", "tobera", Vector3(0, 0, -0.44), NULO, "esfera", [0.055], "lava_clara")
	_q(l, "anillo", "tobera", Vector3(0, 0, -0.38), NULO, "toro", [0.05, 0.09], "hierro_negro", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cuello", Vector3(0.13, 0.15, -0.06), NULO, "esfera", [0.055], "ojo")
	_q(l, "ceja_*", "cuello", Vector3(0.13, 0.21, -0.06), Vector3(0, 0, -18), "caja", [0.14, 0.03, 0.12], "hierro_negro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.26, -0.18, -0.3 + 0.62 * k), Vector3(0, 0, 14), 0.3, 0.08, 0.06, "hierro_negro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.3, 0), Vector3(0, 0, -16), 0.3, 0.05, 0.06, "hierro_viejo")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.31, 0), NULO, "caja", [0.14, 0.08, 0.2], "hierro_negro", Vector3(0, 0, -0.03))
	_pz(l, "corona", "cuello", Vector3(0, 0.34, 0), NULO, "toro", [0.13, 0.17], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Bola de chatarra que flota entre dos imanes de herradura, uno rojo y uno azul, con la viruta girándole alrededor.
static func _imantado(l: Array) -> void:
	_q(l, "nucleo", "raiz", Vector3(0, 1.25, 0), NULO, "esfera", [0.25], "hierro_negro")
	for k in 9:
		var y := -0.8 + 0.2 * k
		var r := sqrt(1.0 - y * y) * 0.24
		_q(l, "chatarra_%d" % k, "nucleo", Vector3(sin(k * 2.4) * r, y * 0.24, absf(cos(k * 2.4)) * r), Vector3(47 * k, 83 * k, 29 * k), "caja", [0.2, 0.07, 0.13], ["hierro_viejo", "acero", "cobre"][k % 3])
	_q(l, "ojo", "nucleo", Vector3(0, 0.02, -0.22), NULO, "esfera", [0.1], "ojo")
	_q(l, "parpado", "nucleo", Vector3(0, 0.02, -0.23), NULO, "toro", [0.09, 0.15], "cobre", NULO, Vector3(90, 0, 0))
	for lado: float in [-1.0, 1.0]:
		var c := "i" if lado < 0.0 else "d"
		var pintura := "iman_rojo" if lado < 0.0 else "iman_azul"
		_pz(l, "iman_" + c, "nucleo", Vector3(0.62 * lado, 0.1, -0.05), Vector3(0, 0, -16 * lado), "toro", [0.12, 0.26], pintura, Vector3(0, 0.12, 0), Vector3(90, 0, 0))
		for b in 2:
			var x := -0.19 + 0.38 * b
			_pz(l, "rama_%s%d" % [c, b], "iman_" + c, Vector3(x, 0.1, 0), NULO, "caja", [0.14, 0.34, 0.14], pintura, Vector3(0, -0.17, 0))
			_pz(l, "polo_%s%d" % [c, b], "rama_%s%d" % [c, b], Vector3(0, -0.39, 0), NULO, "caja", [0.15, 0.12, 0.15], "acero")
	_q(l, "orbita", "nucleo", NULO, Vector3(10, 0, 8))
	for k in 10:
		var a := TAU * k / 10.0
		_q(l, "viruta_%d" % k, "orbita", Vector3(sin(a) * 0.42, 0.05 * sin(a * 3.0), cos(a) * 0.42), Vector3(70 * k, 40 * k, 0), "cono", [0.025, 0.004, 0.14, 4], "acero")
	for k in 4:
		_q(l, "eslabon_%d" % k, "nucleo" if k == 0 else "eslabon_%d" % (k - 1), Vector3(0, -0.3 if k == 0 else -0.13, 0), Vector3(0, 90, 0), "toro", [0.035, 0.06], "hierro_negro", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.5))
	_q(l, "plomada", "eslabon_3", Vector3(0, -0.1, 0), NULO, "cono", [0.01, 0.09, 0.2, 10], "cobre", Vector3(0, -0.1, 0))
	_pz(l, "corona", "nucleo", Vector3(0, 0.42, 0), NULO, "toro", [0.18, 0.23], "chispa", NULO, NULO, Vector3.ONE, ELITE)


## Salamandra negra con manchas de lava; la cola termina en una mecha que nunca se le apaga.
static func _salamandra(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, 0), NULO, "capsula", [0.2, 0.94], "piel_salamandra", NULO, Vector3(90, 0, 0), Vector3(1.1, 1, 0.9))
	_q(l, "panza", "cuerpo", Vector3(0, -0.07, 0), NULO, "capsula", [0.16, 0.8], "vientre", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "mancha_%d" % k, "cuerpo", Vector3(0.09 * (1 if k % 2 == 0 else -1), 0.14, -0.34 + 0.14 * k), NULO, "esfera", [0.07 + 0.015 * (k % 3)], "lava", NULO, NULO, Vector3(1, 0.5, 1.2))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.02, -0.42), Vector3(8, 0, 0), "capsula", [0.16, 0.36], "piel_salamandra", Vector3(0, 0, -0.08), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.03, -0.24), Vector3(-6, 0, 0), "esfera", [0.2, 0.24], "piel_salamandra", Vector3(0, 0.02, -0.12), NULO, Vector3(1.1, 1, 1.25))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.02), NULO, "esfera", [0.19, 0.1], "vientre", Vector3(0, 0, -0.12), NULO, Vector3(1.05, 1, 1.2))
	_q(l, "garganta", "cabeza", Vector3(0, -0.03, -0.2), NULO, "esfera", [0.1, 0.06], "lava_clara")
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.12, -0.16), NULO, "esfera", [0.055], "ojo")
	for k in 3:
		_q(l, "branquia_*%d" % k, "cabeza", Vector3(0.18, 0.04, 0.0 + 0.05 * k), Vector3(24 + 10 * k, 0, -34 - 26 * k), "cono", [0.035, 0.008, 0.28, 6], "vientre", Vector3(0, 0.14, 0))
		_q(l, "fleco_*%d" % k, "branquia_*%d" % k, Vector3(0, 0.27, 0), NULO, "esfera", [0.035], "brasa")
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0, 0.42 if k == 0 else 0.22), Vector3(-3 - 4 * (k % 3), 0, 0), "capsula", [0.16 - 0.026 * k, 0.4 - 0.03 * k], "piel_salamandra", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "mecha", "cola_4", Vector3(0, 0, 0.26), Vector3(-30, 0, 0), "cono", [0.035, 0.025, 0.26, 7], "ceniza", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "llama", "mecha", Vector3(0, 0.02, 0.24), NULO, "cono", [0.09, 0.0, 0.32, 9], "lava_clara", Vector3(0, 0.12, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.04, -0.28 + 0.56 * k), Vector3(0, 24 - 48 * k, 62), 0.24, 0.07, 0.05, "piel_salamandra")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.24, 0), Vector3(0, 0, -62), 0.17, 0.05, 0.04, "piel_salamandra")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.17, 0), NULO, "esfera", [0.08, 0.05], "vientre", Vector3(0, 0, -0.04), NULO, Vector3(1, 1, 1.4))
	_pz(l, "corona", "cabeza", Vector3(0, 0.26, -0.08), NULO, "toro", [0.1, 0.14], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Buitre de cuello pelado con las plumas cargadas de ceniza y un costal colgado que va soltando brasa.
static func _buitre(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.45, 0), Vector3(12, 0, 0), "capsula", [0.2, 0.7], "pluma_ceniza", NULO, Vector3(90, 0, 0))
	_q(l, "golilla", "cuerpo", Vector3(0, 0.07, -0.32), Vector3(-30, 0, 0), "toro", [0.06, 0.2], "ceniza")
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.07, -0.32), Vector3(-40, 0, 0), "cono", [0.075, 0.06, 0.26, 10], "pellejo", Vector3(0, 0.13, 0))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.26, 0), Vector3(-58, 0, 0), "cono", [0.06, 0.055, 0.18, 10], "pellejo", Vector3(0, 0.08, 0))
	_q(l, "cabeza", "cuello_1", Vector3(0, 0.2, 0), NULO, "esfera", [0.1], "pellejo", NULO, NULO, Vector3(0.85, 1.3, 0.9))
	_q(l, "pico", "cabeza", Vector3(0, 0.1, 0.01), Vector3(-6, 0, 0), "cono", [0.055, 0.025, 0.18, 8], "colmillo", Vector3(0, 0.08, 0))
	_q(l, "gancho", "pico", Vector3(0, 0.17, 0), Vector3(-70, 0, 0), "cono", [0.028, 0.003, 0.09, 6], "colmillo", Vector3(0, 0.03, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.05, 0.04), NULO, "esfera", [0.028], "ojo_rojo")
	_q(l, "cresta", "cabeza", Vector3(0, -0.04, 0.09), Vector3(30, 0, 0), "prisma", [0.05, 0.16, 0.1], "brasa")
	_q(l, "ala_*", "cuerpo", Vector3(0.14, 0.1, -0.08), Vector3(0, 0, -8), "caja", [0.54, 0.06, 0.4], "pluma_ceniza", Vector3(0.27, 0, 0.04))
	_q(l, "punta_*", "ala_*", Vector3(0.54, 0, 0), Vector3(0, 8, 12), "caja", [0.46, 0.04, 0.32], "pluma_ceniza", Vector3(0.23, 0, 0.04))
	_q(l, "filo_*", "ala_*", Vector3(0.27, -0.01, 0.25), NULO, "caja", [0.5, 0.025, 0.05], "brasa")
	for k in 5:
		_q(l, "pluma_*%d" % k, "punta_*", Vector3(0.1 + 0.09 * k, -0.005, 0.12), Vector3(0, 8 + 13 * k, 0), "caja", [0.075, 0.02, 0.42], "pluma_ceniza", Vector3(0, 0, 0.2))
		_q(l, "remera_%d" % k, "cuerpo", Vector3(-0.1 + 0.05 * k, 0.02, 0.32), Vector3(4, -20 + 10 * k, 0), "caja", [0.08, 0.02, 0.44], "pluma_ceniza", Vector3(0, 0, 0.2))
	_tramo(l, "pata_*", "cuerpo", Vector3(0.1, -0.16, 0.1), Vector3(-24, 0, 0), 0.24, 0.045, 0.025, "pellejo")
	for k in 3:
		_q(l, "garra_*%d" % k, "pata_*", Vector3(0, -0.24, 0), Vector3(-104, -28 + 28 * k, 0), "cono", [0.02, 0.004, 0.13, 5], "obsidiana", Vector3(0, 0.06, 0))
	_q(l, "costal", "cuerpo", Vector3(0, -0.26, -0.1), NULO, "esfera", [0.13, 0.3], "cuero_fuelle")
	_q(l, "boca_costal", "costal", Vector3(0, -0.13, 0), NULO, "esfera", [0.05], "brasa")
	_pz(l, "corona", "cuerpo", Vector3(0, 0.34, -0.1), NULO, "toro", [0.16, 0.2], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Tenaza de fragua que camina sobre los mangos; entre las quijadas aprieta un lingote al rojo.
static func _tenazon(l: Array) -> void:
	_q(l, "perno", "raiz", Vector3(0, 1.4, 0), NULO, "cono", [0.14, 0.14, 0.32, 14], "cobre", NULO, Vector3(90, 0, 0))
	_q(l, "ojo", "perno", Vector3(0, 0, -0.17), NULO, "esfera", [0.09], "ojo")
	_q(l, "aro_ojo", "perno", Vector3(0, 0, -0.17), NULO, "toro", [0.09, 0.15], "hierro_negro", NULO, Vector3(90, 0, 0))
	_tramo(l, "muslo_*", "perno", Vector3(0.02, 0, 0.03), Vector3(0, 0, 20), 0.7, 0.08, 0.055, "hierro_negro")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.7, 0), Vector3(0, 0, -16), 0.66, 0.055, 0.065, "hierro_viejo")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.66, 0), Vector3(0, 0, -4), "caja", [0.16, 0.08, 0.36], "hierro_negro", Vector3(0, 0, -0.07))
	_q(l, "rodillera_*", "pierna_*", Vector3(0, 0, -0.03), NULO, "esfera", [0.08], "cobre")
	_q(l, "quijada_*", "perno", Vector3(0.03, 0.04, 0), Vector3(0, 0, -24), "caja", [0.12, 0.5, 0.16], "acero", Vector3(0, 0.25, 0))
	_q(l, "punta_*", "quijada_*", Vector3(0, 0.48, 0), Vector3(0, 0, 40), "caja", [0.13, 0.46, 0.18], "acero", Vector3(0, 0.22, 0))
	_q(l, "caliente_*", "punta_*", Vector3(0, 0.4, 0), NULO, "caja", [0.14, 0.12, 0.19], "brasa")
	for k in 3:
		_q(l, "diente_*%d" % k, "punta_*", Vector3(-0.05, 0.08 + 0.12 * k, 0), Vector3(0, 0, 90), "cono", [0.045, 0.005, 0.1, 4], "hierro_viejo", Vector3(0, 0.05, 0))
	_q(l, "lingote", "perno", Vector3(0, 0.68, 0), Vector3(0, 20, 0), "caja", [0.15, 0.34, 0.15], "lava")
	_tramo(l, "brazo_*", "muslo_*", Vector3(0.04, -0.14, -0.04), Vector3(46, 0, 34), 0.34, 0.045, 0.035, "hierro_viejo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(50, 0, -30), 0.3, 0.035, 0.04, "hierro_viejo")
	_q(l, "gancho_*", "antebrazo_*", Vector3(0, -0.34, 0), NULO, "toro", [0.04, 0.08], "acero", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "eslabon_%d" % k, "perno" if k == 0 else "eslabon_%d" % (k - 1), Vector3(0, -0.16 if k == 0 else -0.12, 0), Vector3(0, 90, 0), "toro", [0.035, 0.06], "hierro_negro", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.4))
	_pz(l, "corona", "perno", Vector3(0, 1.0, 0), NULO, "toro", [0.12, 0.17], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Piedra de afilar en su caballete, girando sin que nadie pise el pedal y echando chispas contra el suelo.
static func _esmeril(l: Array) -> void:
	_q(l, "marco", "raiz", Vector3(0, 0.76, 0), NULO, "caja", [0.62, 0.1, 0.1], "madera_quemada", Vector3(0, 0, 0.48))
	_q(l, "larguero_*", "marco", Vector3(0.27, 0, 0), NULO, "caja", [0.09, 0.11, 1.08], "madera_quemada")
	_q(l, "soporte_*", "marco", Vector3(0.27, 0.05, 0), NULO, "caja", [0.1, 0.32, 0.16], "hierro_viejo", Vector3(0, 0.16, 0))
	_q(l, "rueda", "marco", Vector3(0, 0.3, 0), NULO, "cono", [0.55, 0.55, 0.2, 28], "piedra_muela", NULO, Vector3(0, 0, 90))
	_q(l, "filo", "rueda", NULO, NULO, "toro", [0.51, 0.58], "brasa", NULO, Vector3(0, 0, 90))
	_q(l, "eje", "rueda", NULO, NULO, "cono", [0.05, 0.05, 0.74, 10], "acero", NULO, Vector3(0, 0, 90))
	for k in 5:
		_q(l, "melladura_%d" % k, "rueda", NULO, Vector3(72 * k, 0, 0), "caja", [0.22, 0.12, 0.09], "hierro_negro", Vector3(0, 0.38, 0))
	_q(l, "manivela_*", "rueda", Vector3(0.39, 0, 0), Vector3(90, 0, 0), "caja", [0.05, 0.3, 0.06], "hierro_viejo", Vector3(0, 0.14, 0))
	_q(l, "puno_*", "manivela_*", Vector3(0.07, 0.27, 0), NULO, "cono", [0.04, 0.04, 0.16, 8], "madera_quemada", NULO, Vector3(0, 0, 90))
	for k in 2:
		var d := 1.0 if k == 0 else -1.0
		_tramo(l, "pata_*%d" % k, "marco", Vector3(0.27, -0.02, -0.42 + 0.84 * k), Vector3(12 * d, 0, 10), 0.38, 0.07, 0.06, "madera_quemada")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.38, 0), Vector3(-14 * d, 0, -10), 0.36, 0.055, 0.03, "hierro_viejo")
	_q(l, "frente", "marco", Vector3(0, 0.03, -0.54), NULO, "caja", [0.64, 0.22, 0.12], "hierro_viejo")
	_q(l, "ojo_*", "frente", Vector3(0.2, 0.05, -0.07), NULO, "esfera", [0.06], "ojo")
	for k in 5:
		_q(l, "diente_%d" % k, "frente", Vector3(-0.2 + 0.1 * k, -0.1, -0.02), NULO, "cono", [0.045, 0.004, 0.14, 4], "acero", Vector3(0, -0.06, 0), Vector3(180, 0, 0))
	_q(l, "batea", "marco", Vector3(0, -0.24, 0), NULO, "caja", [0.4, 0.14, 0.62], "hierro_negro")
	_q(l, "ascua", "batea", Vector3(0, 0.06, 0), NULO, "caja", [0.34, 0.04, 0.54], "lava")
	_pz(l, "corona", "marco", Vector3(0, 0.98, 0), NULO, "toro", [0.18, 0.23], "chispa", NULO, NULO, Vector3.ONE, ELITE)


## Zorro flaco, negro de tizne; las patas y la punta de la cola le arden sin quemarlo.
static func _zorro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.52, 0), NULO, "capsula", [0.15, 0.7], "pelo_tizne", NULO, Vector3(90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.02, -0.24), NULO, "esfera", [0.17, 0.36], "pelo_rojo")
	_q(l, "anca", "cuerpo", Vector3(0, 0.01, 0.24), NULO, "esfera", [0.165, 0.34], "pelo_tizne")
	for k in 4:
		_q(l, "crin_%d" % k, "cuerpo", Vector3(0, 0.13, -0.26 + 0.15 * k), Vector3(28, 0, 0), "prisma", [0.05, 0.12, 0.13], "ceniza", Vector3(0, 0.04, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.32), Vector3(-42, 0, 0), "cono", [0.12, 0.085, 0.24, 12], "pelo_tizne", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, 0), Vector3(36, 0, 0), "esfera", [0.12, 0.22], "pelo_tizne", NULO, NULO, Vector3(1.05, 1, 1.1))
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.08), NULO, "cono", [0.075, 0.03, 0.22, 10], "pelo_rojo", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.01, -0.21), NULO, "esfera", [0.025], "obsidiana")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.06, -0.06), NULO, "cono", [0.05, 0.02, 0.17, 8], "pelo_tizne", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "colmillo_*", "hocico", Vector3(0.025, -0.03, -0.14), NULO, "cono", [0.012, 0.001, 0.06, 4], "colmillo", Vector3(0, -0.02, 0), Vector3(180, 0, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.075, 0.08, 0.02), Vector3(6, 0, -14), "prisma", [0.1, 0.22, 0.04], "pelo_tizne", Vector3(0, 0.09, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.03, -0.1), NULO, "esfera", [0.024], "ojo")
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.04, 0.34) if k == 0 else Vector3(0, 0, 0.18), Vector3([28, -10, -16, -14][k], 0, 0), "capsula", [[0.05, 0.08, 0.1, 0.07][k], 0.28], "brasa" if k == 3 else "pelo_tizne", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.09, -0.06, -0.25 + 0.5 * k), Vector3(-6 + 16 * k, 0, 0), 0.23, 0.07, 0.04, "pelo_tizne")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.23, 0), Vector3(8 - 22 * k, 0, 0), 0.2, 0.038, 0.03, "pelo_tizne")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.19, 0), NULO, "esfera", [0.045, 0.07], "brasa", Vector3(0, 0, -0.02), NULO, Vector3(1, 1, 1.35))
	_pz(l, "corona", "cabeza", Vector3(0, 0.3, 0), NULO, "toro", [0.08, 0.11], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Tortuga con un volcán por caparazón: la costra se le abre en gajos y el cráter hierve cuando se enoja.
static func _tortuga(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.7, 0.44], "costra")
	_q(l, "caparazon", "cuerpo", Vector3(0, 0.06, 0.04), NULO, "cono", [0.88, 0.32, 0.62, 9], "costra", Vector3(0, 0.3, 0))
	_q(l, "crater", "caparazon", Vector3(0, 0.6, 0), NULO, "toro", [0.22, 0.38], "basalto")
	_q(l, "lava", "caparazon", Vector3(0, 0.62, 0), NULO, "cono", [0.26, 0.26, 0.05, 16], "lava")
	for k in 9:
		_q(l, "placa_%d" % k, "caparazon", NULO, Vector3(0, 40 * k, 0), "caja", [0.52, 0.14, 0.2], "basalto", Vector3(0, 0.02, -0.82), Vector3(14, 0, 0))
	for k in 5:
		_q(l, "grieta_%d" % k, "caparazon", NULO, Vector3(0, 20 + 72 * k, 0), "caja", [0.06, 0.6, 0.05], "lava", Vector3(0, 0.32, -0.565), Vector3(42, 0, 0))
		_q(l, "costron_%d" % k, "caparazon", NULO, Vector3(0, 56 + 72 * k, 0), "caja", [0.3, 0.3, 0.1], "escoria", Vector3(0, 0.26, -0.62), Vector3(42, 0, 10))
	_q(l, "cuello", "cuerpo", Vector3(0, -0.02, -0.6), Vector3(10, 0, 0), "capsula", [0.15, 0.5], "piel_salamandra", Vector3(0, 0, -0.1), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.03, -0.32), Vector3(-10, 0, 0), "esfera", [0.2, 0.3], "costra", Vector3(0, 0, -0.08), NULO, Vector3(1, 1, 1.25))
	_q(l, "pico", "cabeza", Vector3(0, 0.0, -0.28), Vector3(-30, 0, 0), "cono", [0.12, 0.02, 0.18, 8], "colmillo", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.1, -0.02), NULO, "caja", [0.22, 0.06, 0.3], "piel_salamandra", Vector3(0, 0, -0.13))
	_q(l, "ojo_*", "cabeza", Vector3(0.15, 0.06, -0.18), NULO, "esfera", [0.045], "ojo")
	_q(l, "cuerno_*", "cabeza", Vector3(0.1, 0.12, 0), Vector3(40, 0, -20), "cono", [0.05, 0.005, 0.2, 6], "obsidiana", Vector3(0, 0.08, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.52, -0.08, -0.42 + 0.84 * k), Vector3(0, 0, 18), 0.4, 0.17, 0.19, "piel_salamandra")
		for u in 3:
			_q(l, "una_*%d%d" % [k, u], "pata_*%d" % k, Vector3(-0.1 + 0.1 * u, -0.38, -0.17), NULO, "cono", [0.04, 0.005, 0.1, 5], "obsidiana", Vector3(0, 0, -0.03), Vector3(-90, 0, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, -0.06, 0.68), Vector3(12, 0, 0), "cono", [0.12, 0.06, 0.3, 8], "piel_salamandra", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.28), Vector3(6, 0, 0), "esfera", [0.1], "basalto", Vector3(0, 0, 0.05))
	_pz(l, "corona", "caparazon", Vector3(0, 0.78, 0), NULO, "toro", [0.28, 0.34], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Lo que quedó de un fundidor que se cayó a la veta: carbón con forma de persona, agrietado y todavía caliente adentro.
static func _carbonizado(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.92, 0), NULO, "capsula", [0.13, 0.32], "carbon", NULO, Vector3(0, 0, 90))
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.04, 0), Vector3(6, 0, 3), 0.44, 0.1, 0.07, "carbon")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.44, 0), Vector3(-12, 0, -3), 0.42, 0.065, 0.045, "carbon")
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.42, 0), Vector3(6, 0, 0), "caja", [0.1, 0.06, 0.24], "carbon", Vector3(0, 0, -0.06))
	_q(l, "rodilla_*", "pierna_*", Vector3(0, 0, -0.04), NULO, "esfera", [0.05], "brasa")
	_q(l, "torso", "cadera", Vector3(0, 0.06, 0), Vector3(-14, 0, 4), "cono", [0.13, 0.21, 0.52, 9], "carbon", Vector3(0, 0.26, 0), NULO, Vector3(1.1, 1, 0.8))
	for k in 4:
		_q(l, "costilla_%d" % k, "torso", Vector3(0, 0.14 + 0.1 * k, -0.01), Vector3(8, 0, 6 - 4 * k), "toro", [0.1 + 0.012 * k, 0.15 + 0.014 * k], "lava" if k == 2 else "carbon")
	_q(l, "corazon", "torso", Vector3(-0.05, 0.34, -0.14), NULO, "esfera", [0.07], "lava_clara")
	_q(l, "cuello", "torso", Vector3(0, 0.5, -0.02), Vector3(-10, 0, 0), "cono", [0.06, 0.05, 0.14, 8], "carbon", Vector3(0, 0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, 0), Vector3(16, 0, 8), "esfera", [0.12, 0.29], "carbon", Vector3(0, 0.12, -0.01), NULO, Vector3(0.95, 1, 1.05))
	_q(l, "boca", "cabeza", Vector3(0, 0.05, -0.1), NULO, "esfera", [0.045, 0.12], "lava")
	_q(l, "ojo_*", "cabeza", Vector3(0.045, 0.15, -0.11), NULO, "esfera", [0.022], "lava_clara")
	for k in 5:
		_q(l, "astilla_%d" % k, "torso", Vector3(sin(k * 1.3 - 2.6) * 0.18, 0.32 + 0.05 * (k % 3), 0.1), Vector3(56 + 6 * k, 0, -24 + 12 * k), "prisma", [0.06, 0.26 + 0.04 * (k % 2), 0.05], "carbon", Vector3(0, 0.1, 0))
	_q(l, "hombro_*", "torso", Vector3(0.22, 0.46, 0), Vector3(12, 0, 10), "esfera", [0.085], "carbon")
	_tramo(l, "brazo_*", "hombro_*", Vector3(0.01, -0.03, 0), Vector3(6, 0, 0), 0.34, 0.06, 0.045, "carbon")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(34, 0, -4), 0.32, 0.045, 0.035, "carbon")
	for k in 4:
		_tramo(l, "dedo_*%d" % k, "antebrazo_*", Vector3(-0.03 + 0.02 * k, -0.31, 0), Vector3(10, 0, -12 + 8 * k), 0.15, 0.014, 0.004, "brasa")
	_pz(l, "corona", "cabeza", Vector3(0, 0.34, 0), NULO, "toro", [0.1, 0.14], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Araña hecha con el cajón de clavos: ocho clavos de vía por patas y el abdomen de acerico, todo pinchado.
static func _arana(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0), NULO, "esfera", [0.24, 0.3], "hierro_viejo", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "abdomen", "cuerpo", Vector3(0, 0.08, 0.24), Vector3(-10, 0, 0), "esfera", [0.34, 0.6], "cuero_fuelle", Vector3(0, 0.04, 0.26), NULO, Vector3(1, 1, 1.1))
	_q(l, "costura", "abdomen", Vector3(0, 0.04, 0.26), NULO, "toro", [0.32, 0.37], "hierro_negro", NULO, Vector3(0, 0, 90))
	for k in 11:
		var alto := 0.28 + 0.06 * k
		var a := k * 2.4
		_q(l, "clavo_%d" % k, "abdomen", Vector3(0, 0.04, 0.26), Vector3(rad_to_deg(acos(minf(alto, 0.96))), rad_to_deg(a), 0), "cono", [0.016, 0.02, 0.28, 6], "acero", Vector3(0, 0.4, 0))
		_q(l, "cabeza_clavo_%d" % k, "clavo_%d" % k, Vector3(0, 0.55, 0), NULO, "cono", [0.05, 0.05, 0.025, 8], "hierro_negro")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.0, -0.24), NULO, "caja", [0.24, 0.2, 0.18], "hierro_negro", Vector3(0, 0, -0.04))
	_q(l, "ojo_*0", "cabeza", Vector3(0.06, 0.04, -0.14), NULO, "esfera", [0.036], "ojo_rojo")
	_q(l, "ojo_*1", "cabeza", Vector3(0.1, 0.09, -0.1), NULO, "esfera", [0.024], "ojo_rojo")
	_q(l, "quelicero_*", "cabeza", Vector3(0.06, -0.08, -0.12), Vector3(20, 0, -8), "cono", [0.004, 0.035, 0.22, 6], "acero", Vector3(0, -0.1, 0))
	for k in 4:
		var yaw := 42.0 - 28.0 * k
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, 0.02, -0.15 + 0.1 * k), Vector3(0, yaw, 126), 0.44, 0.028, 0.028, "hierro_viejo")
		_q(l, "nudo_*%d" % k, "pata_*%d" % k, Vector3(0, -0.44, 0), NULO, "cono", [0.07, 0.07, 0.04, 10], "hierro_negro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.44, 0), Vector3(0, 0, -112), 0.88, 0.03, 0.004, "acero")
	_pz(l, "corona", "cuerpo", Vector3(0, 0.3, -0.06), NULO, "toro", [0.13, 0.18], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Gota de escoria vidriada que nunca terminó de caer: flota como una medusa y arrastra hilos de metal.
static func _medusa(l: Array) -> void:
	_q(l, "campana", "raiz", Vector3(0, 1.5, 0), NULO, "esfera", [0.46, 0.66], "vidrio_escoria")
	_q(l, "nucleo", "campana", Vector3(0, 0.02, 0), NULO, "esfera", [0.19, 0.3], "lava")
	_q(l, "borde", "campana", Vector3(0, -0.12, 0), NULO, "toro", [0.36, 0.48], "escoria")
	for k in 7:
		_q(l, "verruga_%d" % k, "campana", Vector3(sin(k * 2.4) * 0.3, 0.2 - 0.03 * (k % 3), cos(k * 2.4) * 0.3), Vector3(20 * k, 40 * k, 0), "caja", [0.13, 0.11, 0.12], "escoria")
	_q(l, "ojo_*", "campana", Vector3(0.16, 0.02, -0.42), NULO, "esfera", [0.045], "ojo")
	for k in 7:
		var a := TAU * k / 7.0
		_q(l, "hilo_%da" % k, "campana", Vector3(sin(a) * 0.36, -0.14, cos(a) * 0.36), Vector3(cos(a) * -8.0, 0, sin(a) * 8.0), "cono", [0.03, 0.045, 0.4, 7], "escoria", Vector3(0, -0.2, 0))
		_q(l, "hilo_%db" % k, "hilo_%da" % k, Vector3(0, -0.4, 0), NULO, "cono", [0.015, 0.03, 0.34 + 0.06 * (k % 3), 7], "vidrio_escoria", Vector3(0, -0.17, 0))
		_q(l, "gota_%d" % k, "hilo_%db" % k, Vector3(0, -0.36 - 0.05 * (k % 3), 0), NULO, "esfera", [0.045], "lava_clara")
	for k in 3:
		var b := TAU * k / 3.0
		_q(l, "brazo_%d" % k, "campana", Vector3(sin(b) * 0.13, -0.16, cos(b) * 0.13), NULO, "caja", [0.14, 0.62, 0.03], "membrana", Vector3(0, -0.3, 0), Vector3(0, 60 * k, 0))
	_pz(l, "corona", "campana", Vector3(0, 0.46, 0), NULO, "toro", [0.2, 0.25], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Cigarra con dos garrafas de gas al lomo y un pico de soplete donde iría la trompa.
static func _cigarra(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0), Vector3(6, 0, 0), "capsula", [0.2, 0.62], "quitina", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "anillo_%d" % k, "cuerpo", Vector3(0, -0.02, 0.18 + 0.1 * k), NULO, "esfera", [0.21 - 0.028 * k, 0.4 - 0.055 * k], "quitina_roja" if k % 2 == 0 else "quitina", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.34), NULO, "caja", [0.36, 0.2, 0.18], "quitina", Vector3(0, 0, -0.02))
	_q(l, "ojo_*", "cabeza", Vector3(0.2, 0.05, -0.04), NULO, "esfera", [0.09], "ojo_rojo")
	for k in 3:
		_q(l, "ocelo_%d" % k, "cabeza", Vector3(-0.05 + 0.05 * k, 0.1, -0.08), NULO, "esfera", [0.02], "ojo")
	_q(l, "soplete", "cabeza", Vector3(0, -0.05, -0.1), Vector3(-6, 0, 0), "cono", [0.065, 0.04, 0.28, 12], "cobre", Vector3(0, 0, -0.13), Vector3(-90, 0, 0))
	_q(l, "boquilla", "soplete", Vector3(0, 0, -0.27), NULO, "toro", [0.03, 0.055], "acero", NULO, Vector3(90, 0, 0))
	_q(l, "llama", "soplete", Vector3(0, 0, -0.28), NULO, "cono", [0.035, 0.0, 0.2, 9], "soplete", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "garrafa_*", "cuerpo", Vector3(0.12, 0.22, 0.04), NULO, "capsula", [0.1, 0.48], "cobre", NULO, Vector3(90, 0, 0))
	_q(l, "valvula_*", "garrafa_*", Vector3(0, 0, -0.26), NULO, "cono", [0.04, 0.03, 0.08, 8], "acero", NULO, Vector3(90, 0, 0))
	_q(l, "fleje", "cuerpo", Vector3(0, 0.22, 0.04), NULO, "caja", [0.44, 0.04, 0.07], "hierro_negro", Vector3(0, 0.09, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.16, 0.16, -0.1), Vector3(4, 14, -34), "caja", [0.34, 0.012, 0.98], "membrana", Vector3(0.12, 0, 0.44))
	_q(l, "nervio_*", "ala_*", Vector3(-0.03, 0.01, 0.44), NULO, "caja", [0.025, 0.02, 0.98], "quitina_roja")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.14, -0.1, -0.22 + 0.2 * k), Vector3(0, 34 - 34 * k, 106), 0.26, 0.04, 0.03, "quitina")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.26, 0), Vector3(0, 0, -88), 0.56, 0.03, 0.008, "quitina_roja")
	_pz(l, "corona", "cabeza", Vector3(0, 0.26, 0), NULO, "toro", [0.12, 0.16], "soplete", NULO, NULO, Vector3.ONE, ELITE)


## La que esperaba al fundidor que no volvió: vestido de humo, velo de hollín y un ramo de brasas que no suelta.
static func _novia(l: Array) -> void:
	_q(l, "falda", "raiz", Vector3(0, 0.16, 0), NULO, "cono", [0.52, 0.17, 0.96, 18], "velo", Vector3(0, 0.48, 0))
	_q(l, "enagua", "falda", Vector3(0, 0.04, 0), NULO, "cono", [0.42, 0.14, 0.84, 14], "ceniza", Vector3(0, 0.44, 0))
	for k in 9:
		_q(l, "jiron_%d" % k, "falda", NULO, Vector3(0, 40 * k, 0), "prisma", [0.3, 0.5, 0.02], "velo", Vector3(0, 0.1, -0.5), Vector3(158, 0, 0))
	_q(l, "cola", "falda", Vector3(0, 0.3, 0.3), Vector3(34, 0, 0), "caja", [0.5, 0.02, 0.9], "tul", Vector3(0, 0, 0.42))
	_q(l, "torso", "falda", Vector3(0, 0.94, 0), Vector3(-4, 0, 0), "cono", [0.14, 0.18, 0.4, 12], "ceniza", Vector3(0, 0.2, 0), NULO, Vector3(1.1, 1, 0.8))
	_q(l, "corse", "torso", Vector3(0, 0.12, 0), NULO, "cono", [0.16, 0.18, 0.22, 12], "velo", Vector3(0, 0.02, 0), NULO, Vector3(1.1, 1, 0.85))
	for k in 4:
		_q(l, "boton_%d" % k, "torso", Vector3(0, 0.06 + 0.08 * k, -0.15), NULO, "esfera", [0.016], "brasa")
	_q(l, "cuello", "torso", Vector3(0, 0.4, 0), NULO, "cono", [0.05, 0.045, 0.12, 9], "ceniza", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.1, 0), Vector3(-10, 0, 6), "esfera", [0.12, 0.3], "ceniza", Vector3(0, 0.13, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.045, 0.14, -0.105), NULO, "esfera", [0.024], "lava_clara")
	_q(l, "lagrima_*", "cabeza", Vector3(0.048, 0.07, -0.108), NULO, "capsula", [0.01, 0.12], "brasa")
	_q(l, "velo", "cabeza", Vector3(0, 0.28, 0.02), Vector3(10, 0, 0), "cono", [0.36, 0.1, 0.8, 16], "tul", Vector3(0, -0.36, 0.04))
	_q(l, "tiara", "cabeza", Vector3(0, 0.24, 0), NULO, "toro", [0.1, 0.13], "hierro_negro")
	for k in 5:
		_q(l, "flor_%d" % k, "tiara", Vector3(-0.1 + 0.05 * k, 0.02 + 0.03 * (1 if k == 2 else 0), -0.12 + 0.02 * absi(k - 2)), NULO, "esfera", [0.025], "brasa")
	_tramo(l, "brazo_*", "torso", Vector3(0.18, 0.36, 0), Vector3(24, 0, 12), 0.34, 0.045, 0.035, "ceniza")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(62, 0, -50), 0.3, 0.035, 0.025, "ceniza")
	_q(l, "manga_*", "antebrazo_*", Vector3(0, -0.16, 0), NULO, "cono", [0.11, 0.05, 0.22, 10], "tul")
	_q(l, "ramo", "torso", Vector3(0, 0.12, -0.34), Vector3(-24, 0, 0), "cono", [0.02, 0.09, 0.24, 9], "carbon", Vector3(0, 0.06, 0))
	for k in 6:
		_q(l, "brasa_%d" % k, "ramo", Vector3(sin(k * 1.05) * 0.07, 0.2 + 0.02 * (k % 2), cos(k * 1.05) * 0.07), NULO, "esfera", [0.045], "lava" if k % 2 == 0 else "brasa")
	_pz(l, "corona", "cabeza", Vector3(0, 0.44, 0), NULO, "toro", [0.14, 0.18], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Cadena de grúa que aprendió a caminar: cada eslabón tiene su par de patas y adentro le corre metal.
static func _ciempies(l: Array) -> void:
	_q(l, "ancla", "raiz", Vector3(0, 0.36, 0), NULO, "esfera", [0.13], "lava")
	for k in 7:
		var padre := "ancla" if k == 0 else "seg_%d" % (k - 1)
		_q(l, "seg_%d" % k, padre, Vector3(0, 0, 0.14 if k == 0 else 0.24), NULO, "toro", [0.1, 0.19 - 0.008 * k], "hierro_viejo" if k % 2 == 0 else "hierro_negro", NULO, Vector3(0, 0, 0 if k % 2 == 0 else 90), Vector3(1, 1.2, 1.35))
		_q(l, "vena_%d" % k, "seg_%d" % k, NULO, NULO, "esfera", [0.08 - 0.005 * k], "lava")
		_tramo(l, "pata_*%d" % k, "seg_%d" % k, Vector3(0.12, 0, 0), Vector3(0, 12 - 6 * k, 74), 0.22, 0.032, 0.024, "hierro_negro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.22, 0), Vector3(0, 0, -62), 0.3, 0.024, 0.005, "acero")
	_q(l, "cuello_0", "ancla", Vector3(0, 0.02, -0.12), Vector3(38, 0, 0), "toro", [0.1, 0.19], "hierro_viejo", Vector3(0, 0, -0.1), NULO, Vector3(1, 1.2, 1.35))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0, -0.24), Vector3(16, 0, 0), "toro", [0.1, 0.185], "hierro_negro", Vector3(0, 0, -0.1), Vector3(0, 0, 90), Vector3(1.35, 1.2, 1))
	_q(l, "cabeza", "cuello_1", Vector3(0, 0, -0.26), Vector3(-50, 0, 0), "caja", [0.3, 0.2, 0.28], "hierro_viejo", Vector3(0, 0, -0.08))
	_q(l, "visera", "cabeza", Vector3(0, 0.1, -0.1), Vector3(-10, 0, 0), "caja", [0.36, 0.04, 0.32], "cobre")
	_q(l, "ojo_*", "cabeza", Vector3(0.1, 0.02, -0.23), NULO, "esfera", [0.042], "ojo_rojo")
	_q(l, "gancho_*", "cabeza", Vector3(0.12, -0.06, -0.2), Vector3(0, -30, 0), "cono", [0.045, 0.03, 0.22, 7], "acero", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "punta_*", "gancho_*", Vector3(0, 0, -0.2), Vector3(0, 76, 0), "cono", [0.03, 0.003, 0.18, 7], "acero", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.08, 0.12, -0.16), Vector3(-46, 0, -20), "cono", [0.014, 0.005, 0.36, 5], "hierro_negro", Vector3(0, 0.18, 0))
	for k in 2:
		_tramo(l, "manita_*%d" % k, "cuello_%d" % k, Vector3(0.12, -0.04, -0.1), Vector3(40, 0, 50), 0.2, 0.026, 0.006, "acero")
	_q(l, "gancho_cola", "seg_6", Vector3(0, 0.02, 0.22), Vector3(-50, 0, 0), "toro", [0.07, 0.13], "acero", Vector3(0, 0, 0.08), Vector3(0, 0, 90))
	_pz(l, "corona", "cabeza", Vector3(0, 0.26, -0.06), NULO, "toro", [0.12, 0.16], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


## Topo de hocico estrellado, con placas de basalto en el lomo y unas palas de obsidiana que abren la costra.
static func _topo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), Vector3(4, 0, 0), "capsula", [0.36, 1.06], "pelo_tizne", NULO, Vector3(90, 0, 0), Vector3(1.1, 1, 0.95))
	for k in 5:
		_q(l, "placa_%d" % k, "cuerpo", Vector3(0, 0.26, -0.36 + 0.18 * k), Vector3(18, 0, 0), "caja", [0.56 - 0.07 * absi(k - 2), 0.12, 0.24], "basalto")
		_q(l, "junta_%d" % k, "cuerpo", Vector3(0, 0.25, -0.27 + 0.18 * k), NULO, "caja", [0.44 - 0.06 * absi(k - 2), 0.12, 0.03], "lava")
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.04, -0.44), Vector3(-4, 0, 0), "cono", [0.29, 0.11, 0.44, 14], "pelo_tizne", Vector3(0, 0, -0.2), Vector3(-90, 0, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0, -0.42), NULO, "esfera", [0.09], "lava")
	for k in 10:
		_q(l, "rayo_%d" % k, "hocico", NULO, Vector3(0, 0, 36 * k), "cono", [0.035, 0.012, 0.19, 6], "pellejo", Vector3(0, 0.12, -0.05), Vector3(-26, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.12, -0.2), NULO, "esfera", [0.022], "ojo")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.12, -0.12), NULO, "caja", [0.14, 0.05, 0.26], "pellejo", Vector3(0, 0, -0.1))
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.32, -0.08, -0.3), Vector3(28, 0, 46), 0.28, 0.14, 0.12, "pelo_tizne")
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.28, 0), Vector3(-28, 14, -46), "caja", [0.3, 0.1, 0.26], "pellejo", Vector3(0, -0.02, -0.08))
	for k in 4:
		_q(l, "una_*%d" % k, "mano_*", Vector3(-0.12 + 0.08 * k, -0.02, -0.2), Vector3(-10, 10 - 7 * k, 0), "cono", [0.045, 0.005, 0.32, 5], "obsidiana", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_tramo(l, "pata_*", "cuerpo", Vector3(0.24, -0.16, 0.36), Vector3(0, 0, 14), 0.24, 0.12, 0.09, "pelo_tizne")
	_q(l, "pie_*", "pata_*", Vector3(0, -0.27, 0), NULO, "caja", [0.18, 0.07, 0.28], "pellejo", Vector3(0, 0, -0.05))
	_q(l, "cola", "cuerpo", Vector3(0, -0.04, 0.5), Vector3(20, 0, 0), "cono", [0.06, 0.015, 0.32, 7], "pellejo", Vector3(0, 0, 0.15), Vector3(90, 0, 0))
	_pz(l, "corona", "cabeza", Vector3(0, 0.34, -0.06), NULO, "toro", [0.13, 0.17], "lava_clara", NULO, NULO, Vector3.ONE, ELITE)


# --- Animaciones ---

## Paso de dos piernas: muslo_* y pierna_*.
static func _bipedo(giro: float, dobla: float) -> Array:
	return [["muslo_i", Vector3(giro, 0, 0), 0.0, 1], ["muslo_d", Vector3(giro, 0, 0), 0.5, 1],
		["pierna_i", Vector3(-dobla, 0, 0), 0.25, 1], ["pierna_d", Vector3(-dobla, 0, 0), 0.75, 1]]

## Paso de `pares` de patas (pata_i0, pata_d0…): cada una va al revés que la de enfrente y que la de al lado.
static func _pasos(pares: int, giro: Vector3) -> Array:
	var o := []
	for k in pares:
		for c: String in ["i", "d"]:
			var espejo := -1.0 if c == "i" else 1.0
			o.append(["pata_%s%d" % [c, k], Vector3(giro.x, giro.y * espejo, giro.z * espejo), 0.0 if (k % 2 == 0) == (c == "i") else 0.5, 1])
	return o

## Una cadena de articulaciones que ondula: nombre_0, nombre_1…
static func _onda(nombre: String, n: int, giro: Vector3, atraso: float) -> Array:
	var o := []
	for k in n:
		o.append([nombre % k, giro, k * atraso, 1])
	return o


static func _marchas(id: StringName) -> Dictionary:
	match id:
		&"yunquero":
			return {
				"idle": [2.8, [["torso", Vector3(3, 0, 3), 0.0, 1], ["cabeza", Vector3(5, 10, 0), 0.3, 1], ["brazo_i", Vector3(6, 0, 0), 0.0, 1], ["brazo_d", Vector3(6, 0, 0), 0.5, 1], ["grieta", "e", 0.2, 0.0, 2]]],
				"walk": [1.4, _bipedo(22, 16) + [["torso", Vector3(3, 6, 6), 0.0, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["brazo_d", Vector3(18, 0, 0), 0.0, 1], ["cadera", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
				"run": [0.9, _bipedo(34, 26) + [["torso", Vector3(-6, 8, 8), 0.0, 1], ["cabeza", Vector3(-10, 0, 0), 0.0, 2], ["brazo_i", Vector3(34, 0, 0), 0.5, 1], ["brazo_d", Vector3(34, 0, 0), 0.0, 1], ["cadera", "p", Vector3(0, 0.08, 0), 0.0, 2]]],
			}
		&"vagoneta_hambrienta":
			return {
				"idle": [2.2, [["mandibula", Vector3(-8, 0, 0), 0.0, 1], ["tapa", Vector3(4, 0, 0), 0.0, 1], ["brasas", "e", 0.12, 0.0, 2], ["lengua", Vector3(6, 10, 0), 0.0, 1], ["chasis", "p", Vector3(0, 0, 0.03), 0.0, 1]]],
				"walk": [1.0, _ruedas(1) + [["tapa", Vector3(6, 0, 0), 0.0, 2], ["mandibula", Vector3(-6, 0, 0), 0.5, 2], ["chasis", Vector3(1.5, 0, 2), 0.0, 2], ["chasis", "p", Vector3(0, 0.02, 0), 0.0, 4]]],
				"run": [0.6, _ruedas(2) + [["tapa", Vector3(14, 0, 0), 0.0, 1], ["mandibula", Vector3(-18, 0, 0), 0.0, 1], ["lengua", Vector3(16, 20, 0), 0.0, 1], ["chasis", "p", Vector3(0, 0.05, 0), 0.0, 3]]],
			}
		&"crisolero":
			var hierve := []
			for k in 4:
				hierve.append(["burbuja_%d" % k, "e", 0.7, k * 0.25, 2])
			return {
				"idle": [2.6, hierve + [["olla", Vector3(3, 6, 4), 0.0, 1], ["brazo_i", Vector3(8, 0, 0), 0.0, 1], ["brazo_d", Vector3(8, 0, 0), 0.5, 1]]],
				"walk": [1.1, hierve + _onda("pata_%d", 3, Vector3(16, 0, 0), 0.33) + [["olla", Vector3(6, 0, 7), 0.0, 1], ["olla", "p", Vector3(0.03, 0.05, 0), 0.0, 3]]],
				"run": [0.7, hierve + _onda("pata_%d", 3, Vector3(26, 0, 0), 0.33) + [["olla", Vector3(9, 0, 12), 0.0, 1], ["olla", "p", Vector3(0.05, 0.09, 0), 0.0, 3]]],
			}
		&"pulga_ascua":
			var salto := func(alto: float) -> Array:
				return [["cuerpo", "p", Vector3(0, alto, 0), 0.0, 1], ["cuerpo", Vector3(12, 0, 0), 0.0, 2], ["muslo_i", Vector3(-24, 0, 0), 0.0, 2], ["muslo_d", Vector3(-24, 0, 0), 0.0, 2],
					["tibia_i", Vector3(30, 0, 0), 0.0, 2], ["tibia_d", Vector3(30, 0, 0), 0.0, 2]]
			return {
				"idle": [1.4, [["abdomen", "e", 0.14, 0.0, 2], ["cabeza", Vector3(8, 12, 0), 0.0, 1], ["antena_i", Vector3(12, 0, 8), 0.0, 3], ["antena_d", Vector3(12, 0, -8), 0.3, 3], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2]]],
				"walk": [0.9, salto.call(0.22) + _pasos(2, Vector3(20, 0, 0))],
				"run": [0.6, salto.call(0.5) + _pasos(2, Vector3(34, 0, 0))],
			}
		&"moldero":
			return {
				"idle": [3.2, [["puerta", Vector3(0, 8, 0), 0.0, 1], ["torso", Vector3(2, 3, 2), 0.0, 1], ["cabeza", Vector3(0, 14, 0), 0.2, 1], ["colada", "e", 0.12, 0.0, 2]]],
				"walk": [1.3, _bipedo(20, 14) + [["puerta", Vector3(0, 14, 0), 0.0, 2], ["torso", Vector3(0, 8, 3), 0.0, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0.0, 1], ["cadera", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
				"run": [0.85, _bipedo(32, 24) + [["puerta", Vector3(0, 26, 0), 0.0, 2], ["torso", Vector3(-6, 10, 4), 0.0, 1], ["brazo_i", Vector3(30, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0.0, 1], ["cadera", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"fuelle_vivo":
			var sopla := func(cuanto: float, veces: int) -> Array:
				var o := [["tabla", Vector3(cuanto, 0, 0), 0.0, veces], ["bolsa", "e", 0.12, 0.0, veces], ["boca", "e", 0.6, 0.25, veces]]
				for k in 4:
					o.append(["pliegue_%d" % k, Vector3(cuanto * (0.2 + 0.2 * k), 0, 0), 0.0, veces])
				return o
			return {
				"idle": [3.0, sopla.call(9.0, 1) + [["cuello", Vector3(4, 12, 0), 0.0, 1]]],
				"walk": [1.1, sopla.call(7.0, 2) + _pasos(2, Vector3(24, 0, 0)) + [["cuerpo", "p", Vector3(0.02, 0.04, 0), 0.0, 2]]],
				"run": [0.65, sopla.call(10.0, 1) + _pasos(2, Vector3(38, 0, 0)) + [["cuerpo", Vector3(8, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1]]],
			}
		&"imantado":
			var flota := [["iman_i", "p", Vector3(0.05, 0.1, 0), 0.0, 1], ["iman_d", "p", Vector3(0.05, 0.1, 0), 0.5, 1], ["orbita", Vector3(20, 0, 20), 0.0, 1]] + _onda("eslabon_%d", 4, Vector3(0, 0, 12), 0.12)
			return {
				"idle": [2.4, flota + [["nucleo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["nucleo", Vector3(4, 14, 0), 0.0, 1]]],
				"walk": [1.4, flota + [["nucleo", "p", Vector3(0.05, 0.12, 0), 0.0, 1], ["nucleo", Vector3(-10, 0, 8), 0.0, 1]]],
				"run": [0.9, flota + [["nucleo", "p", Vector3(0, 0.16, 0), 0.0, 1], ["nucleo", Vector3(-18, 0, 12), 0.0, 1], ["iman_i", Vector3(20, 0, 10), 0.0, 1], ["iman_d", Vector3(20, 0, -10), 0.5, 1]]],
			}
		&"salamandra_mecha":
			var arde := _onda("cola_%d", 5, Vector3(0, 12, 0), 0.12) + [["llama", "e", 0.4, 0.0, 3]]
			return {
				"idle": [2.6, arde + [["cabeza", Vector3(4, 12, 0), 0.0, 1], ["mandibula", Vector3(-5, 0, 0), 0.0, 3], ["cuerpo", "p", Vector3(0, 0.012, 0), 0.0, 1]]],
				"walk": [1.0, arde + _pasos(2, Vector3(0, 30, 0)) + [["cuerpo", Vector3(0, 9, 0), 0.0, 1], ["cabeza", Vector3(0, -9, 0), 0.0, 1]]],
				"run": [0.5, arde + _pasos(2, Vector3(0, 46, 0)) + [["cuerpo", Vector3(0, 15, 0), 0.0, 1], ["cabeza", Vector3(0, -14, 0), 0.0, 1]]],
			}
		&"buitre_ceniza":
			var aletea := func(a: float, veces: int) -> Array:
				return [["ala_i", Vector3(0, 0, a), 0.0, veces], ["ala_d", Vector3(0, 0, -a), 0.0, veces], ["punta_i", Vector3(0, 0, a * 0.7), 0.12, veces], ["punta_d", Vector3(0, 0, -a * 0.7), 0.12, veces],
					["costal", Vector3(14, 0, 10), 0.0, 1]]
			return {
				"idle": [1.8, aletea.call(26.0, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuello_0", Vector3(8, 0, 10), 0.0, 1], ["cabeza", Vector3(0, 0, 18), 0.2, 1]]],
				"walk": [1.2, aletea.call(32.0, 2) + [["cuerpo", "p", Vector3(0.05, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(-4, 0, 6), 0.0, 1]]],
				"run": [0.8, aletea.call(42.0, 2) + [["cuerpo", Vector3(-14, 0, 0), 0.0, 1], ["cuello_1", Vector3(20, 0, 0), 0.0, 1]]],
			}
		&"tenazon":
			return {
				"idle": [2.4, _onda("eslabon_%d", 4, Vector3(0, 0, 8), 0.1) + [["quijada_i", Vector3(0, 0, 7), 0.0, 1], ["quijada_d", Vector3(0, 0, -7), 0.0, 1], ["perno", "p", Vector3(0, 0.02, 0), 0.0, 1], ["lingote", "e", 0.08, 0.0, 2]]],
				"walk": [1.2, _bipedo(24, 18) + [["perno", Vector3(0, 10, 6), 0.0, 1], ["perno", "p", Vector3(0, 0.05, 0), 0.0, 2], ["quijada_i", Vector3(0, 0, 8), 0.0, 2], ["quijada_d", Vector3(0, 0, -8), 0.0, 2]]],
				"run": [0.75, _bipedo(40, 32) + [["perno", Vector3(-8, 12, 6), 0.0, 1], ["perno", "p", Vector3(0, 0.08, 0), 0.0, 2], ["quijada_i", Vector3(0, 0, 16), 0.0, 2], ["quijada_d", Vector3(0, 0, -16), 0.0, 2]]],
			}
		&"esmeril_loco":
			return {
				"idle": [1.6, [["rueda", Vector3(60, 0, 0), 0.0, 1], ["marco", "p", Vector3(0.012, 0.01, 0), 0.0, 5], ["ascua", "e", 0.05, 0.0, 2]]],
				"walk": [1.0, _pasos(2, Vector3(20, 0, 0)) + [["rueda", Vector3(110, 0, 0), 0.0, 1], ["marco", Vector3(2, 0, 5), 0.0, 1], ["marco", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.6, _pasos(2, Vector3(32, 0, 0)) + [["rueda", Vector3(170, 0, 0), 0.0, 1], ["marco", Vector3(6, 0, 4), 0.0, 1], ["marco", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"zorro_tizne":
			var rabo := _onda("cola_%d", 4, Vector3(4, 14, 0), 0.12)
			return {
				"idle": [2.2, rabo + [["cabeza", Vector3(5, 18, 0), 0.0, 1], ["oreja_i", Vector3(0, 0, 12), 0.0, 3], ["oreja_d", Vector3(0, 0, -12), 0.4, 3], ["cuerpo", "p", Vector3(0, 0.012, 0), 0.0, 1]]],
				"walk": [0.9, rabo + _pasos(2, Vector3(28, 0, 0)) + [["cuello", Vector3(6, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2]]],
				"run": [0.45, rabo + _pasos(2, Vector3(48, 0, 0)) + [["cuerpo", Vector3(9, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 1], ["cuello", Vector3(-10, 0, 0), 0.0, 1]]],
			}
		&"tortuga_costra":
			return {
				"idle": [3.6, [["cuello", Vector3(8, 12, 0), 0.0, 1], ["mandibula", Vector3(6, 0, 0), 0.0, 2], ["caparazon", "e", 0.03, 0.0, 1], ["lava", "e", 0.08, 0.0, 3]]],
				"walk": [1.8, _pasos(2, Vector3(20, 0, 0)) + [["cuerpo", Vector3(0, 3, 4), 0.0, 1], ["cuello", Vector3(8, 0, 0), 0.0, 2], ["cola_0", Vector3(0, 14, 0), 0.0, 1]]],
				"run": [1.1, _pasos(2, Vector3(30, 0, 0)) + [["cuerpo", Vector3(3, 0, 6), 0.0, 1], ["cuello", Vector3(-10, 0, 0), 0.0, 2], ["lava", "e", 0.12, 0.0, 2]]],
			}
		&"carbonizado":
			return {
				"idle": [2.6, [["torso", Vector3(4, 0, 4), 0.0, 1], ["cabeza", Vector3(6, 8, 10), 0.2, 1], ["corazon", "e", 0.4, 0.0, 3], ["brazo_i", Vector3(4, 0, 4), 0.0, 1], ["brazo_d", Vector3(10, 0, 0), 0.5, 3]]],
				"walk": [1.6, _bipedo(18, 22) + [["torso", Vector3(5, 10, 8), 0.0, 1], ["cabeza", Vector3(0, 0, 12), 0.5, 1], ["brazo_i", Vector3(12, 0, 0), 0.5, 1], ["cadera", "p", Vector3(0.04, 0.02, 0), 0.0, 1]]],
				"run": [0.7, _bipedo(40, 40) + [["torso", Vector3(-10, 14, 4), 0.0, 1], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0.0, 1], ["antebrazo_i", Vector3(20, 0, 0), 0.0, 1], ["antebrazo_d", Vector3(20, 0, 0), 0.5, 1],
					["cadera", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"arana_clavera":
			return {
				"idle": [2.4, [["abdomen", Vector3(4, 0, 3), 0.0, 1], ["abdomen", "e", 0.04, 0.0, 2], ["quelicero_i", Vector3(10, 0, 6), 0.0, 3], ["quelicero_d", Vector3(10, 0, -6), 0.5, 3], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1]]],
				"walk": [0.8, _pasos(4, Vector3(0, 14, 8)) + [["abdomen", Vector3(3, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2]]],
				"run": [0.4, _pasos(4, Vector3(0, 22, 12)) + [["abdomen", Vector3(6, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
			}
		&"medusa_escoria":
			var hilos := _onda("hilo_%da", 7, Vector3(14, 0, 10), 0.14) + _onda("hilo_%db", 7, Vector3(18, 0, 14), 0.14)
			return {
				"idle": [2.8, hilos + [["campana", "p", Vector3(0, 0.12, 0), 0.0, 1], ["borde", "e", 0.12, 0.0, 1], ["nucleo", "e", 0.25, 0.3, 2]]],
				"walk": [1.8, hilos + [["campana", "p", Vector3(0, 0.18, 0), 0.0, 1], ["campana", Vector3(-10, 0, 4), 0.0, 1], ["borde", "e", 0.18, 0.0, 1]]],
				"run": [1.0, hilos + [["campana", "p", Vector3(0, 0.22, 0), 0.0, 1], ["campana", Vector3(-20, 0, 0), 0.0, 1], ["borde", "e", 0.26, 0.0, 1]]],
			}
		&"cigarra_fragua":
			return {
				"idle": [1.6, [["ala_i", Vector3(0, 0, 6), 0.0, 8], ["ala_d", Vector3(0, 0, -6), 0.0, 8], ["llama", "e", 0.5, 0.0, 4], ["cabeza", Vector3(0, 8, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 2]]],
				"walk": [0.9, _pasos(3, Vector3(0, 18, 8)) + [["llama", "e", 0.4, 0.0, 3], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2]]],
				"run": [0.5, _pasos(3, Vector3(0, 28, 12)) + [["ala_i", Vector3(0, 0, 30), 0.0, 4], ["ala_d", Vector3(0, 0, -30), 0.0, 4], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1]]],
			}
		&"novia_hollin":
			var humo := _onda("jiron_%d", 9, Vector3(12, 0, 6), 0.11)
			return {
				"idle": [3.4, humo + [["falda", "p", Vector3(0, 0.06, 0), 0.0, 1], ["cabeza", Vector3(4, 0, 6), 0.0, 1], ["velo", Vector3(4, 0, 3), 0.2, 1], ["ramo", "e", 0.08, 0.0, 2]]],
				"walk": [2.0, humo + [["falda", "p", Vector3(0.04, 0.08, 0), 0.0, 1], ["torso", Vector3(-4, 4, 3), 0.0, 1], ["cola", Vector3(6, 8, 0), 0.0, 1], ["velo", Vector3(10, 0, 0), 0.2, 1]]],
				"run": [1.0, humo + [["falda", Vector3(-12, 0, 0), 0.0, 1], ["falda", "p", Vector3(0, 0.12, 0), 0.0, 1], ["velo", Vector3(24, 0, 0), 0.1, 1], ["cola", Vector3(-14, 6, 0), 0.0, 1]]],
			}
		&"ciempies_eslabon":
			return {
				"idle": [2.0, _onda("seg_%d", 7, Vector3(0, 5, 0), 0.14) + [["cuello_0", Vector3(6, 10, 0), 0.0, 1], ["cabeza", Vector3(6, 8, 0), 0.2, 1], ["gancho_i", Vector3(0, 14, 0), 0.0, 3], ["gancho_d", Vector3(0, -14, 0), 0.0, 3]]],
				"walk": [0.9, _onda("seg_%d", 7, Vector3(0, 9, 0), 0.14) + _pasos(7, Vector3(0, 26, 0)) + [["cuello_0", Vector3(4, 12, 0), 0.0, 1]]],
				"run": [0.45, _onda("seg_%d", 7, Vector3(3, 13, 0), 0.14) + _pasos(7, Vector3(0, 38, 0)) + [["cuello_0", Vector3(-10, 10, 0), 0.0, 1], ["cabeza", Vector3(10, 0, 0), 0.0, 2]]],
			}
		&"topo_basalto":
			return {
				"idle": [2.0, [["hocico", Vector3(0, 0, 12), 0.0, 3], ["hocico", "e", 0.2, 0.0, 4], ["cabeza", Vector3(8, 14, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [1.1, [["brazo_i", Vector3(26, 0, 0), 0.0, 1], ["brazo_d", Vector3(26, 0, 0), 0.5, 1], ["pata_i", Vector3(22, 0, 0), 0.5, 1], ["pata_d", Vector3(22, 0, 0), 0.0, 1], ["cuerpo", Vector3(0, 4, 5), 0.0, 1], ["hocico", Vector3(0, 0, 14), 0.0, 2]]],
				"run": [0.6, [["brazo_i", Vector3(44, 0, 0), 0.0, 1], ["brazo_d", Vector3(44, 0, 0), 0.5, 1], ["pata_i", Vector3(34, 0, 0), 0.5, 1], ["pata_d", Vector3(34, 0, 0), 0.0, 1], ["cuerpo", Vector3(4, 6, 8), 0.0, 1],
					["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
	return {}


## Las cuatro ruedas de la vagoneta: van y vienen, que en un ciclo corto se lee como giro.
static func _ruedas(veces: int) -> Array:
	var o := []
	for n: String in ["i0", "i1", "d0", "d1"]:
		o.append(["rueda_" + n, Vector3(120, 0, 0), 0.0, veces])
	return o


static func _gestos(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"yunquero":
			o["attack_a"] = [1.6, [[0.0, {}], [0.7, {"torso": Vector3(14, 0, 0), "brazo_i": Vector3(150, 0, 0), "brazo_d": Vector3(150, 0, 0)}], [0.86, {"torso": Vector3(-28, 0, 0), "brazo_i": Vector3(50, 0, 0), "brazo_d": Vector3(50, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"cabeza": Vector3(30, 0, 0), "brazo_i": Vector3(170, 0, 20), "brazo_d": Vector3(170, 0, -20)}], [1.5, {"cabeza": Vector3(34, 0, 0), "brazo_i": Vector3(175, 0, 24), "brazo_d": Vector3(175, 0, -24), "e:grieta": Vector3(1.8, 1.3, 1.8)}],
				[1.7, {"torso": Vector3(-20, 0, 0), "brazo_i": Vector3(20, 0, 0), "brazo_d": Vector3(20, 0, 0)}], [2.4, {}]]]
		&"vagoneta_hambrienta":
			hit = "tina"
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"tapa": Vector3(40, 0, 0), "mandibula": Vector3(-46, 0, 0), "p:chasis": Vector3(0, 0, 0.25)}], [0.72, {"tapa": Vector3(-6, 0, 0), "mandibula": Vector3(16, 0, 0), "p:chasis": Vector3(0, 0, -0.45)}], [1.3, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [1.0, {"tapa": Vector3(52, 0, 0), "mandibula": Vector3(-60, 0, 0), "e:brasas": Vector3(1.2, 1.5, 1.2)}], [1.2, {"tapa": Vector3(46, 0, 0), "mandibula": Vector3(-64, 0, 0), "p:chasis": Vector3(0, 0, 0.3), "chasis": Vector3(6, 0, 0)}], [2.0, {}]]]
		&"crisolero":
			hit = "olla"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"olla": Vector3(10, 40, 0), "brazo_d": Vector3(60, 0, 40)}], [0.78, {"olla": Vector3(-10, -36, 0), "brazo_d": Vector3(80, 0, -20)}], [1.4, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.9, {"olla": Vector3(22, 0, 0), "e:metal": Vector3(1, 3, 1)}], [1.2, {"olla": Vector3(-46, 0, 0), "p:olla": Vector3(0, 0.05, -0.1)}], [1.7, {"olla": Vector3(-42, 0, 0)}], [2.2, {}]]]
		&"pulga_ascua":
			hit = "cuerpo"
			o["attack_a"] = [1.0, [[0.0, {}], [0.4, {"p:cuerpo": Vector3(0, -0.12, 0.1), "muslo_i": Vector3(-30, 0, 0), "muslo_d": Vector3(-30, 0, 0)}], [0.55, {"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.3, -0.35), "trompa": Vector3(50, 0, 0), "tibia_i": Vector3(-70, 0, 0), "tibia_d": Vector3(-70, 0, 0)}], [1.0, {}]]]
			o["attack_b"] = [1.6, [[0.0, {}], [0.7, {"p:cuerpo": Vector3(0, -0.14, 0), "e:abdomen": Vector3(1.6, 1.5, 1.6)}], [0.9, {"p:cuerpo": Vector3(0, 0.7, 0), "cuerpo": Vector3(20, 0, 0), "tibia_i": Vector3(-80, 0, 0), "tibia_d": Vector3(-80, 0, 0)}], [1.15, {"p:cuerpo": Vector3(0, -0.1, 0)}], [1.6, {}]]]
		&"moldero":
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"torso": Vector3(0, 40, 0), "brazo_d": Vector3(40, 0, 60)}], [0.72, {"torso": Vector3(-8, -46, 0), "brazo_d": Vector3(80, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.9, {"puerta": Vector3(0, 110, 0), "e:colada": Vector3(1.3, 1.1, 1.3)}], [1.4, {"puerta": Vector3(0, 118, 0), "brazo_i": Vector3(60, 0, -30), "brazo_d": Vector3(60, 0, 30), "e:colada": Vector3(1.5, 1.15, 1.5)}], [1.6, {"puerta": Vector3(0, -2, 0)}], [2.2, {}]]]
		&"fuelle_vivo":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.2)}], [0.68, {"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4)}], [1.2, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.9, {"tabla": Vector3(-34, 0, 0), "pliegue_1": Vector3(-8, 0, 0), "pliegue_2": Vector3(-15, 0, 0), "pliegue_3": Vector3(-22, 0, 0), "e:bolsa": Vector3(1.05, 2.0, 1.0), "cuello": Vector3(12, 0, 0)}],
				[1.2, {"tabla": Vector3(16, 0, 0), "e:boca": Vector3(2.4, 2.4, 2.4), "p:cuerpo": Vector3(0, 0, 0.1)}], [1.5, {"tabla": Vector3(-20, 0, 0)}], [1.8, {"tabla": Vector3(16, 0, 0), "e:boca": Vector3(2.4, 2.4, 2.4)}], [2.4, {}]]]
		&"imantado":
			hit = "nucleo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"p:iman_i": Vector3(-0.35, 0.1, 0.1), "p:iman_d": Vector3(0.35, 0.1, 0.1), "orbita": Vector3(0, 160, 0)}], [0.76, {"p:iman_i": Vector3(0.3, 0, -0.5), "p:iman_d": Vector3(-0.3, 0, -0.5), "orbita": Vector3(0, 220, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [1.0, {"iman_i": Vector3(0, 0, 90), "iman_d": Vector3(0, 0, -90), "p:nucleo": Vector3(0, 0.25, 0), "e:orbita": Vector3(1.8, 1.8, 1.8)}], [1.4, {"iman_i": Vector3(0, 0, 176), "iman_d": Vector3(0, 0, -176), "p:nucleo": Vector3(0, 0.2, 0), "e:orbita": Vector3(0.7, 0.7, 0.7)}], [2.0, {}]]]
		&"salamandra_mecha":
			hit = "cuerpo"
			o["attack_a"] = [1.0, [[0.0, {}], [0.4, {"cuello": Vector3(24, 0, 0), "mandibula": Vector3(-30, 0, 0)}], [0.55, {"cuello": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.35), "mandibula": Vector3(4, 0, 0)}], [1.0, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.8, {"cola_0": Vector3(-40, 0, 0), "cola_1": Vector3(-40, 0, 0), "cola_2": Vector3(-40, 0, 0), "e:llama": Vector3(2.2, 2.6, 2.2)}], [1.1, {"cola_0": Vector3(-20, 0, 0), "cola_1": Vector3(20, 0, 0), "cola_2": Vector3(10, 0, 0), "cabeza": Vector3(14, 0, 0)}], [1.9, {}]]]
		&"buitre_ceniza":
			hit = "cuerpo"
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.35, 0.2), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [0.62, {"cuerpo": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, -0.45, -0.4), "pata_i": Vector3(70, 0, 0), "pata_d": Vector3(70, 0, 0)}], [1.1, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.5, {"ala_i": Vector3(0, 0, -46), "ala_d": Vector3(0, 0, 46), "p:cuerpo": Vector3(0, 0.3, 0)}], [0.8, {"ala_i": Vector3(0, 0, 40), "ala_d": Vector3(0, 0, -40)}], [1.1, {"ala_i": Vector3(0, 0, -46), "ala_d": Vector3(0, 0, 46), "e:costal": Vector3(1.4, 1.2, 1.4), "p:cuerpo": Vector3(0, 0.4, 0)}],
				[1.4, {"ala_i": Vector3(0, 0, 40), "ala_d": Vector3(0, 0, -40), "costal": Vector3(60, 0, 0)}], [2.2, {}]]]
		&"tenazon":
			hit = "perno"
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"perno": Vector3(16, 0, 0), "quijada_i": Vector3(0, 0, 40), "quijada_d": Vector3(0, 0, -40)}], [0.76, {"perno": Vector3(-64, 0, 0), "quijada_i": Vector3(0, 0, -8), "quijada_d": Vector3(0, 0, 8), "muslo_i": Vector3(60, 0, 0), "muslo_d": Vector3(60, 0, 0)}], [1.4, {}]]]
			o["attack_b"] = [2.1, [[0.0, {}], [1.0, {"quijada_i": Vector3(0, 0, 58), "quijada_d": Vector3(0, 0, -58), "e:lingote": Vector3(1.4, 1.3, 1.4)}], [1.5, {"quijada_i": Vector3(0, 0, -10), "quijada_d": Vector3(0, 0, 10), "perno": Vector3(-14, 0, 0)}], [2.1, {}]]]
		&"esmeril_loco":
			hit = "marco"
			o["attack_a"] = [1.1, [[0.0, {}], [0.45, {"marco": Vector3(18, 0, 0), "p:marco": Vector3(0, 0.05, 0.25), "rueda": Vector3(-150, 0, 0)}], [0.62, {"marco": Vector3(-16, 0, 0), "p:marco": Vector3(0, 0, -0.5), "rueda": Vector3(-290, 0, 0)}], [1.1, {"rueda": Vector3(-360, 0, 0)}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"rueda": Vector3(-170, 0, 0), "p:marco": Vector3(0, -0.08, 0)}], [1.2, {"rueda": Vector3(-340, 0, 0), "marco": Vector3(0, 90, 0)}], [1.7, {"rueda": Vector3(-510, 0, 0), "marco": Vector3(0, 180, 0)}], [2.2, {"rueda": Vector3(-680, 0, 0), "marco": Vector3(0, 270, 0)}],
				[2.6, {"rueda": Vector3(-720, 0, 0), "marco": Vector3(0, 360, 0)}]]]
		&"zorro_tizne":
			hit = "cuerpo"
			o["attack_a"] = [0.9, [[0.0, {}], [0.35, {"p:cuerpo": Vector3(0, -0.12, 0.15), "cuello": Vector3(20, 0, 0)}], [0.5, {"p:cuerpo": Vector3(0, 0.16, -0.4), "cuerpo": Vector3(14, 0, 0), "mandibula": Vector3(-36, 0, 0), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(50, 0, 0)}], [0.9, {}]]]
			o["attack_b"] = [1.7, [[0.0, {}], [0.7, {"cuello": Vector3(60, 0, 0), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(-30, 0, 0), "cola_0": Vector3(-50, 0, 0)}], [1.2, {"cuello": Vector3(64, 0, 0), "cabeza": Vector3(24, 0, 0), "mandibula": Vector3(-34, 0, 0), "cola_0": Vector3(-56, 0, 0), "cola_1": Vector3(-20, 0, 0)}], [1.7, {}]]]
		&"tortuga_costra":
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.65, {"p:cuello": Vector3(0, 0, 0.3), "cuerpo": Vector3(6, 0, 0)}], [0.8, {"p:cuello": Vector3(0, 0.02, -0.35), "mandibula": Vector3(24, 0, 0), "cuerpo": Vector3(-6, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"p:cuello": Vector3(0, 0, 0.45), "p:cuerpo": Vector3(0, -0.2, 0), "e:lava": Vector3(1.0, 4.0, 1.0)}], [1.8, {"p:cuello": Vector3(0, 0, 0.45), "p:cuerpo": Vector3(0, -0.24, 0), "e:caparazon": Vector3(1.08, 1.14, 1.08), "e:lava": Vector3(1.1, 8.0, 1.1)}],
				[2.0, {"p:cuerpo": Vector3(0, 0.05, 0), "e:caparazon": Vector3(0.96, 0.94, 0.96)}], [3.0, {}]]]
		&"carbonizado":
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"torso": Vector3(10, 30, 0), "brazo_d": Vector3(120, 0, 40), "antebrazo_d": Vector3(30, 0, 0)}], [0.66, {"torso": Vector3(-24, -36, 0), "brazo_d": Vector3(60, 0, -30)}], [1.2, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [0.9, {"torso": Vector3(24, 0, 0), "cabeza": Vector3(24, 0, 0), "brazo_i": Vector3(30, 0, -80), "brazo_d": Vector3(30, 0, 80), "e:corazon": Vector3(2.4, 2.4, 2.4)}], [1.15, {"torso": Vector3(-30, 0, 0), "brazo_i": Vector3(90, 0, -20), "brazo_d": Vector3(90, 0, 20), "e:boca": Vector3(1.6, 1.8, 1.6)}], [2.0, {}]]]
		&"arana_clavera":
			hit = "cuerpo"
			o["attack_a"] = [1.0, [[0.0, {}], [0.4, {"cuerpo": Vector3(16, 0, 0), "pata_i0": Vector3(0, 0, -40), "pata_d0": Vector3(0, 0, 40)}], [0.55, {"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.08, -0.25), "pata_i0": Vector3(0, 0, 26), "pata_d0": Vector3(0, 0, -26)}], [1.0, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.8, {"abdomen": Vector3(-70, 0, 0), "e:abdomen": Vector3(1.15, 1.15, 1.15), "p:cuerpo": Vector3(0, -0.08, 0)}], [1.0, {"abdomen": Vector3(-96, 0, 0), "e:abdomen": Vector3(0.86, 0.86, 0.86)}], [1.8, {}]]]
		&"medusa_escoria":
			hit = "campana"
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"p:campana": Vector3(0, 0.3, 0.1), "e:borde": Vector3(0.7, 1, 0.7)}], [0.66, {"p:campana": Vector3(0, -0.35, -0.3), "campana": Vector3(-24, 0, 0), "e:borde": Vector3(1.4, 1, 1.4)}], [1.2, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.9, {"p:campana": Vector3(0, 0.35, 0), "e:nucleo": Vector3(2.0, 1.8, 2.0), "e:borde": Vector3(0.75, 1, 0.75)}], [1.1, {"p:campana": Vector3(0, 0.5, 0), "e:nucleo": Vector3(0.6, 0.6, 0.6), "e:borde": Vector3(1.35, 1, 1.35)}], [1.9, {}]]]
		&"cigarra_fragua":
			hit = "cuerpo"
			o["attack_a"] = [1.0, [[0.0, {}], [0.4, {"cuerpo": Vector3(20, 0, 0), "pata_i0": Vector3(0, 0, -50), "pata_d0": Vector3(0, 0, 50)}], [0.55, {"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3), "pata_i0": Vector3(0, 0, 30), "pata_d0": Vector3(0, 0, -30)}], [1.0, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.8, {"cuerpo": Vector3(10, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "e:llama": Vector3(1.6, 1.6, 2.4)}], [1.6, {"cuerpo": Vector3(6, 0, 0), "ala_i": Vector3(0, 0, -36), "ala_d": Vector3(0, 0, 36), "e:llama": Vector3(1.8, 1.8, 4.0)}],
				[2.6, {"cuerpo": Vector3(6, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30), "e:llama": Vector3(1.8, 1.8, 4.0)}], [3.0, {}]]]
		&"novia_hollin":
			o["attack_a"] = [1.3, [[0.0, {}], [0.55, {"brazo_d": Vector3(110, 0, 40), "antebrazo_d": Vector3(-40, 0, 40), "cabeza": Vector3(14, 0, 0)}], [0.72, {"torso": Vector3(-20, -24, 0), "brazo_d": Vector3(60, 0, -20), "antebrazo_d": Vector3(-50, 0, 40), "p:falda": Vector3(0, 0, -0.3)}], [1.3, {}]]]
			o["attack_b"] = [2.0, [[0.0, {}], [0.9, {"ramo": Vector3(20, 0, 0), "p:ramo": Vector3(0, 0.36, -0.06), "brazo_i": Vector3(50, 0, 0), "brazo_d": Vector3(50, 0, 0), "cabeza": Vector3(-16, 0, 0), "e:ramo": Vector3(1.4, 1.4, 1.4)}], [1.15, {"torso": Vector3(-14, 0, 0), "p:ramo": Vector3(0, 0.1, -0.3), "brazo_i": Vector3(70, 0, -10), "brazo_d": Vector3(70, 0, 10), "velo": Vector3(30, 0, 0)}], [2.0, {}]]]
		&"ciempies_eslabon":
			hit = "cuello_0"
			o["attack_a"] = [1.0, [[0.0, {}], [0.45, {"cuello_0": Vector3(34, 0, 0), "gancho_i": Vector3(0, 40, 0), "gancho_d": Vector3(0, -40, 0)}], [0.6, {"cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-14, 0, 0), "cabeza": Vector3(30, 0, 0), "gancho_i": Vector3(0, -20, 0), "gancho_d": Vector3(0, 20, 0), "p:ancla": Vector3(0, 0, -0.25)}], [1.0, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.8, {"cuello_0": Vector3(40, 0, 0), "cabeza": Vector3(-20, 0, 0), "seg_4": Vector3(-30, 0, 0), "seg_5": Vector3(-34, 0, 0), "seg_6": Vector3(-34, 0, 0)}], [1.1, {"cuello_0": Vector3(-20, 0, 0), "p:ancla": Vector3(0, 0, 0.35), "seg_4": Vector3(10, 0, 0)}], [1.9, {}]]]
		&"topo_basalto":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.5, {"cuerpo": Vector3(16, 0, 0), "brazo_d": Vector3(90, 0, 20)}], [0.66, {"cuerpo": Vector3(-8, 14, 0), "brazo_d": Vector3(20, 0, -20), "p:cuerpo": Vector3(0, 0, -0.25)}], [1.2, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.8, {"cuerpo": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "brazo_i": Vector3(90, 0, 0), "brazo_d": Vector3(90, 0, 0), "cabeza": Vector3(10, 0, 0)}], [1.0, {"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.1), "brazo_i": Vector3(10, 0, 0), "brazo_d": Vector3(10, 0, 0)}], [1.9, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in VUELAN else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in BAJOS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

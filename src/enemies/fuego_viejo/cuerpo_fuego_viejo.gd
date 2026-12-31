extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Las veinte criaturas de Fuego Viejo (Tierras Calcinadas): lo que ardió, lo que tenía que apagarlo y lo que nadie se animó a revisar,
## cuarenta y un años después del incendio. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"aluminio": ["hierro", "d4d4cc", 0.3, 1.6, 1.0, 0.85], "baquelita": ["cera", "2a1a16", 0.3, 1.6, 1.0, 0.0],
	"bronce": ["bronce", "c8963c", 0.3, 2.0, 1.0, 0.9], "bronce_v": ["bronce", "6c7c58", 0.5, 2.0, 1.0, 0.6],
	"cangrejo": ["piel_bicho", "d8643a", 0.35, 2.2, 1.0, 0.0], "cangrejo_o": ["piel_bicho", "8c3428", 0.35, 2.2, 1.0, 0.0],
	"carton_a": ["cera", "2c5a96", 0.8, 1.6, 1.0, 0.0], "carton_c": ["cera", "d8bc90", 0.9, 1.8, 1.0, 0.0],
	"ceniza": ["ceniza", "b8b2ac", 1.0, 1.6, 1.0, 0.0], "cera_o": ["cera", "b88c5c", 0.6, 1.6, 1.0, 0.0],
	"cera_r": ["cera", "c42a3a", 0.4, 1.6, 1.0, 0.0], "cera_v": ["cera", "f0dca2", 0.45, 1.4, 1.0, 0.0],
	"chapa": ["hierro", "a8b0b4", 0.4, 2.0, 1.0, 0.8], "cromo": ["hierro", "dce2e6", 0.18, 2.0, 1.0, 1.0],
	"cuero": ["cuero", "5c3822", 0.7, 2.2, 1.0, 0.0], "esmalte": ["cera", "2f6ea6", 0.14, 1.6, 1.0, 0.0],
	"esmalte_b": ["cera", "f2efe4", 0.16, 1.6, 1.0, 0.0], "esmalte_o": ["cera", "1e466e", 0.16, 1.6, 1.0, 0.0],
	"espuma": ["cera", "f0f4f0", 0.95, 2.0, 1.0, 0.0], "faja": ["tela", "c0342c", 0.5, 2.0, 1.0, 0.0],
	"flor": ["tela", "e0a8a8", 0.95, 1.8, 1.0, 0.0], "flor_c": ["tela", "f0dcc0", 0.95, 1.8, 1.0, 0.0],
	"fuego": ["membrana", "ff7a24", 0.3, 1.4, 0.72, 0.0], "goma": ["cuero", "24242a", 0.85, 2.0, 1.0, 0.0],
	"hierro": ["hierro", "5c5a60", 0.5, 2.4, 1.0, 0.85], "hierro_o": ["hierro", "4a3630", 0.7, 2.0, 1.0, 0.6],
	"hoja": ["cuero", "9a6a3a", 0.9, 2.4, 1.0, 0.0], "hueco": ["tela", "0c0608", 1.0, 2.0, 1.0, 0.0],
	"ladrillo": ["ladrillo_oscuro", "b06a50", 0.9, 0.9, 1.0, 0.0], "leche": ["cera", "fdf9ee", 0.25, 1.2, 1.0, 0.0],
	"lija": ["grava", "6a4a3c", 1.0, 3.0, 1.0, 0.0], "lona_m": ["tela", "ccb48a", 0.95, 2.4, 1.0, 0.0],
	"lona_r": ["tela", "a83a2e", 0.95, 2.4, 1.0, 0.0], "madera": ["madera_tabla", "b48656", 0.8, 2.0, 1.0, 0.0],
	"madera_q": ["madera_viga", "33261f", 0.95, 1.8, 1.0, 0.0], "marfil": ["colmillo", "f4e8cc", 0.35, 2.0, 1.0, 0.0],
	"negro_h": ["hierro", "26242a", 0.8, 2.4, 1.0, 0.5], "oro": ["oro", "e8b840", 0.22, 1.8, 1.0, 0.95],
	"papel_a": ["cera", "f2b632", 0.5, 1.4, 1.0, 0.0], "papel_c": ["cera", "f4ead0", 0.8, 1.6, 1.0, 0.0],
	"papel_r": ["cera", "d8344a", 0.5, 1.4, 1.0, 0.0], "papel_v": ["cera", "2f9c62", 0.5, 1.4, 1.0, 0.0],
	"pelo_b": ["pelaje", "f8f4ea", 0.95, 2.0, 1.0, 0.0], "pelo_h": ["pelaje", "cfc8be", 0.98, 2.2, 1.0, 0.0],
	"pelo_n": ["pelaje", "3a3634", 0.98, 2.2, 1.0, 0.0], "pluma_n": ["plumas", "2c2428", 0.85, 2.2, 1.0, 0.0],
	"pluma_r": ["plumas", "c4402c", 0.85, 2.2, 1.0, 0.0], "revoque_q": ["revoque", "c09a78", 0.95, 0.9, 1.0, 0.0],
	"rojo": ["hierro", "cc2c22", 0.32, 2.0, 1.0, 0.4], "rojo_v": ["hierro", "8a2820", 0.7, 2.0, 1.0, 0.3],
	"soga": ["paja", "c8a468", 0.95, 3.0, 1.0, 0.0], "tabaco": ["corteza", "6e4628", 0.95, 2.4, 1.0, 0.0],
	"teja_q": ["teja", "8a3e30", 0.9, 1.0, 1.0, 0.0], "tela_q": ["tela", "3c2a24", 1.0, 2.0, 1.0, 0.0],
	"vapor": ["membrana", "e4e0dc", 0.9, 1.0, 0.4, 0.0], "verde_v": ["madera_tabla", "4c7c60", 0.8, 2.0, 1.0, 0.0],
	"vidrio": ["membrana", "e8f4f8", 0.05, 1.0, 0.28, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffe08a", 3.4], "ojo_rojo": ["ff4a30", 3.6], "brasa": ["ff5a1c", 3.2], "llama": ["ffb23c", 3.8], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"pajaro_hacha", &"canita_voladora"]
const RASTREROS: Array[StringName] = [&"autobomba_desbocada", &"manguera_suelta", &"cadena_baldes", &"plancha_brasas", &"caldera_rinoceronte", &"toscano_olvidado", &"casa_retama"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "fuego_viejo_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"autobomba_desbocada": _autobomba(l)
		&"manguera_suelta": _manguera(l)
		&"hidrante_guardian": _hidrante(l)
		&"casco_ermitano": _casco(l)
		&"cadena_baldes": _baldes(l)
		&"plancha_brasas": _plancha(l)
		&"pava_silbadora": _pava(l)
		&"brasero_zancudo": _brasero(l)
		&"palmatoria_insomne": _palmatoria(l)
		&"toscano_olvidado": _toscano(l)
		&"fosforera_rapida": _fosforera(l)
		&"sirena_manivela": _sirena(l)
		&"pajaro_hacha": _pajaro(l)
		&"dalmata_hollin": _dalmata(l)
		&"caldera_rinoceronte": _caldera(l)
		&"cortina_encendida": _cortina(l)
		&"olla_rebalsada": _olla(l)
		&"matafuegos_hormiguero": _matafuegos(l)
		&"canita_voladora": _canita(l)
		&"casa_retama": _casa(l)

## Un par de ojos con su aro de bronce. `frente`: miran para adelante; si no, uno para cada lado.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", frente := true) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.75, r * 1.25], "bronce", NULO, Vector3(90, 0, 0) if frente else Vector3(0, 0, 90))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## Modelo del veinticuatro. Salió a la calle con la sirena puesta, no encontró el fuego y todavía lo está buscando.
static func _autobomba(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.74, 0.1), NULO, "caja", [0.72, 0.34, 1.5], "rojo")
	_q(l, "capot", "cuerpo", Vector3(0, 0.02, -0.94), NULO, "caja", [0.56, 0.36, 0.5], "rojo")
	_q(l, "lomo", "capot", Vector3(0, 0.18, 0), NULO, "cono", [0.27, 0.27, 0.48, 16], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "parrilla", "capot", Vector3(0, 0, -0.26), NULO, "caja", [0.42, 0.28, 0.04], "cromo")
	for k in 5:
		_q(l, "reja_%d" % k, "parrilla", Vector3(-0.16 + 0.08 * k, 0, -0.02), NULO, "caja", [0.03, 0.24, 0.02], "hueco")
	_q(l, "mandibula", "capot", Vector3(0, -0.2, -0.22), NULO, "caja", [0.62, 0.08, 0.22], "cromo")
	for k in 4:
		_q(l, "colmillo_%d" % k, "mandibula", Vector3(-0.24 + 0.16 * k, 0.08, -0.07), NULO, "prisma", [0.07, 0.12, 0.05], "marfil")
	_ojo(l, "capot", Vector3(0.25, 0.22, -0.18), 0.08, "ojo")
	_q(l, "cabina", "cuerpo", Vector3(0, 0.36, -0.42), NULO, "caja", [0.64, 0.4, 0.36], "rojo")
	_q(l, "vidrio", "cabina", Vector3(0, 0.04, -0.185), Vector3(-8, 0, 0), "caja", [0.54, 0.26, 0.02], "vidrio")
	_q(l, "techo", "cabina", Vector3(0, 0.22, 0), NULO, "caja", [0.7, 0.05, 0.44], "cromo")
	_q(l, "campana", "techo", Vector3(0, 0.13, -0.14), NULO, "cono", [0.11, 0.04, 0.15, 14], "bronce")
	_q(l, "badajo", "campana", Vector3(0, -0.08, 0), NULO, "esfera", [0.032], "hierro")
	_q(l, "tanque", "cuerpo", Vector3(0, 0.36, 0.3), NULO, "cono", [0.27, 0.27, 0.92, 18], "bronce", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "fleje_%d" % k, "tanque", Vector3(0, 0, -0.3 + 0.3 * k), NULO, "toro", [0.25, 0.29], "cromo", NULO, Vector3(90, 0, 0))
		_q(l, "rollo_*%d" % k, "cuerpo", Vector3(0.38, 0.02, -0.1 + 0.32 * k), Vector3(0, 0, 90), "toro", [0.07, 0.15], "lona_m")
	_q(l, "manometro", "cuerpo", Vector3(-0.372, 0.06, -0.42), Vector3(0, 0, 90), "cono", [0.09, 0.09, 0.03, 14], "esmalte_b")
	_q(l, "escalera", "cuerpo", Vector3(0, 0.68, 0.2), Vector3(-4, 0, 0), "caja", [0.28, 0.03, 0.05], "cromo")
	_q(l, "larguero_*", "escalera", Vector3(0.15, 0, 0), NULO, "caja", [0.04, 0.05, 1.5], "madera")
	for k in 7:
		_q(l, "peldano_%d" % k, "escalera", Vector3(0, 0.0, -0.66 + 0.22 * k), NULO, "caja", [0.28, 0.03, 0.03], "madera")
	for k in 2:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.36, -0.1, -0.62 + 1.12 * k), NULO, "caja", [0.08, 0.3, 0.14], "hierro", Vector3(0, -0.1, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0.09, -0.35, 0), Vector3(0, 0, 90), "cono", [0.29, 0.29, 0.13, 20], "goma")
		_q(l, "llanta_*%d" % k, "cana_*%d" % k, Vector3(0, -0.07, 0), NULO, "cono", [0.16, 0.16, 0.03, 14], "cromo")
		_q(l, "rayo_*%d" % k, "llanta_*%d" % k, Vector3(0, -0.02, 0), NULO, "caja", [0.28, 0.02, 0.05], "rojo")
		_q(l, "rayob_*%d" % k, "llanta_*%d" % k, Vector3(0, -0.02, 0), NULO, "caja", [0.05, 0.02, 0.28], "rojo")
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.04, 0.76) if k == 0 else Vector3(0, -0.21, 0), Vector3((70 if k == 0 else -13), 0, 8), "cono", [0.055, 0.06, 0.24, 10], "lona_m", Vector3(0, -0.11, 0))
	_q(l, "pico", "cola_3", Vector3(0, -0.22, 0), NULO, "cono", [0.03, 0.065, 0.16, 10], "bronce", Vector3(0, -0.06, 0))
	Salon._corona(l, "techo", Vector3(0, 0.42, 0), 0.15)


## Veinte metros de lona con presión propia. Cuando nadie la agarra de la punta se agarra ella de cualquiera.
static func _manguera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.3, 0.1), NULO, "toro", [0.2, 0.4], "lona_m")
	_q(l, "vuelta_0", "cuerpo", Vector3(0, -0.17, 0), NULO, "toro", [0.26, 0.46], "lona_m")
	_q(l, "vuelta_1", "cuerpo", Vector3(0.02, 0.16, 0.02), NULO, "toro", [0.14, 0.32], "lona_r")
	_q(l, "acople", "cuerpo", Vector3(0.34, 0.02, 0.16), Vector3(90, 30, 0), "cono", [0.11, 0.11, 0.14, 14], "bronce")
	for k in 3:
		_q(l, "oreja_%d" % k, "acople", Vector3(0.12 * sin(k * 2.1), 0, 0.12 * cos(k * 2.1)), NULO, "caja", [0.05, 0.08, 0.05], "bronce_v")
	for k in 7:
		_q(l, "cuello_%d" % k, "cuerpo" if k == 0 else "cuello_%d" % (k - 1), Vector3(0, 0.2, -0.16) if k == 0 else Vector3(0, 0.17, 0), Vector3((-34 if k == 0 else (26 if k < 3 else -12)), 0, (8 if k % 2 == 0 else -8)), "cono", [0.088 - 0.003 * k, 0.085 - 0.003 * k, 0.2, 10], ["lona_m","lona_m","lona_r"][k%3], Vector3(0, 0.085, 0))
	_q(l, "collar", "cuello_6", Vector3(0, 0.18, 0), NULO, "cono", [0.1, 0.1, 0.08, 14], "bronce")
	_q(l, "cabeza", "collar", Vector3(0, 0.05, 0), Vector3(-84, 0, 0), "cono", [0.1, 0.075, 0.26, 14], "bronce", Vector3(0, 0.12, 0))
	_q(l, "boca", "cabeza", Vector3(0, 0.26, 0), NULO, "cono", [0.075, 0.105, 0.06, 14], "bronce_v")
	_q(l, "garganta", "cabeza", Vector3(0, 0.292, 0), NULO, "cono", [0.075, 0.075, 0.01, 12], "hueco")
	_q(l, "llave", "cabeza", Vector3(0, 0.1, 0.12), Vector3(90, 0, 0), "cono", [0.03, 0.03, 0.08, 8], "hierro")
	_q(l, "manija", "llave", Vector3(0, 0.06, 0), Vector3(0, 0, 20), "caja", [0.2, 0.03, 0.04], "rojo")
	_ojo(l, "cabeza", Vector3(0.09, 0.14, 0.03), 0.036, "ojo_rojo", false)
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0.1, -0.18, 0.34) if k == 0 else Vector3(0, -0.19, 0), Vector3((98 if k == 0 else -4), 0, (-24 if k == 0 else 26)), "cono", [0.05, 0.075, 0.2, 10], "lona_m", Vector3(0, -0.09, 0))
	_q(l, "hilacha_0", "cola_2", Vector3(0.02, -0.2, 0), Vector3(0, 0, 14), "cono", [0.0, 0.012, 0.14, 5], "soga", Vector3(0, -0.05, 0))
	_q(l, "hilacha_1", "cola_2", Vector3(-0.03, -0.19, 0), Vector3(0, 0, -20), "cono", [0.0, 0.012, 0.12, 5], "soga", Vector3(0, -0.05, 0))


## Cuarenta y un años esperando que alguien lo abra. Mientras tanto muerde al que se le arrima con un perro.
static func _hidrante(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.66, 0.08), Vector3(-6, 0, 0), "cono", [0.25, 0.3, 0.7, 20], "rojo", NULO, Vector3(-90, 0, 0))
	_q(l, "panza", "cuerpo", Vector3(0, -0.12, 0.02), NULO, "esfera", [0.24, 0.44], "rojo_v", NULO, NULO, Vector3(1, 0.8, 1.3))
	_q(l, "fleje_0", "cuerpo", Vector3(0, 0, -0.32), NULO, "toro", [0.27, 0.35], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "fleje_1", "cuerpo", Vector3(0, 0, 0.32), NULO, "toro", [0.22, 0.3], "rojo", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "bulon_%d" % k, "cuerpo", Vector3(0.3 * sin(k * 0.785), 0.3 * cos(k * 0.785), -0.36), Vector3(90, 0, 0), "cono", [0.03, 0.03, 0.06, 6], "hierro")
	_q(l, "cupula", "cuerpo", Vector3(0, 0.0, -0.36), Vector3(-6, 0, 0), "esfera", [0.28, 0.52], "rojo", NULO, NULO, Vector3(1.1, 1, 0.9))
	_q(l, "tuerca", "cupula", Vector3(0, 0.28, 0), NULO, "cono", [0.07, 0.05, 0.12, 5], "bronce")
	_q(l, "hocico", "cupula", Vector3(0, -0.03, -0.24), Vector3(90, 0, 0), "cono", [0.15, 0.17, 0.14, 16], "rojo")
	_q(l, "tapa", "hocico", Vector3(0, -0.09, 0), NULO, "cono", [0.13, 0.13, 0.05, 8], "bronce")
	_q(l, "nariz", "tapa", Vector3(0, -0.05, -0.03), NULO, "cono", [0.045, 0.045, 0.05, 5], "hierro")
	_q(l, "quijada", "cupula", Vector3(0, -0.17, -0.2), Vector3(10, 0, 0), "caja", [0.34, 0.1, 0.3], "rojo_v", Vector3(0, 0, -0.06))
	_q(l, "diente_*", "quijada", Vector3(0.11, 0.09, -0.16), Vector3(0, 0, 6), "cono", [0.045, 0.004, 0.16, 7], "marfil")
	_q(l, "diente_b_*", "quijada", Vector3(0.04, 0.07, -0.18), NULO, "cono", [0.025, 0.004, 0.08, 6], "marfil")
	_q(l, "cachete_*", "cupula", Vector3(0.2, -0.12, -0.12), Vector3(0, 0, -14), "caja", [0.09, 0.24, 0.22], "rojo")
	_ojo(l, "cupula", Vector3(0.13, 0.1, -0.2), 0.045, "ojo")
	_q(l, "ceja_*", "cupula", Vector3(0.13, 0.18, -0.2), Vector3(0, 0, -22), "caja", [0.14, 0.05, 0.08], "rojo_v")
	_q(l, "boca_*", "cuerpo", Vector3(0.27, 0.06, 0.0), Vector3(0, 0, -90), "cono", [0.11, 0.1, 0.12, 14], "rojo", Vector3(0, 0.04, 0))
	_q(l, "tapon_*", "boca_*", Vector3(0, 0.11, 0), NULO, "cono", [0.1, 0.1, 0.05, 6], "bronce")
	_q(l, "cadena_*", "tapon_*", Vector3(0, 0.0, 0.09), Vector3(40, 0, 0), "toro", [0.03, 0.045], "hierro")
	_q(l, "collar", "cuerpo", Vector3(0, 0.02, -0.24), NULO, "toro", [0.3, 0.36], "cuero", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "pua_%d" % k, "collar", Vector3(0.36 * sin(k * 0.9 - 2.25), 0.36 * cos(k * 0.9 - 2.25), 0), Vector3(0, 0, -(k * 51.6 - 128.9)), "cono", [0.03, 0.002, 0.09, 6], "cromo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.22, -0.12, -0.24 + 0.46 * k), Vector3((6 - 10 * k), 0, 8), 0.26, 0.1, 0.08, "rojo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3((-4 + 10 * k), 0, -8), 0.22, 0.08, 0.07, "rojo_v")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.23, -0.03), NULO, "caja", [0.17, 0.07, 0.2], "hierro")
	_q(l, "rabo", "cuerpo", Vector3(0, 0.12, 0.4), Vector3(50, 0, 0), "cono", [0.05, 0.03, 0.14, 8], "bronce", Vector3(0, 0.06, 0))


## El casco del jefe rodó cuesta abajo la noche del incendio. Alguien chico, con muchas patas, lo encontró vacío.
static func _casco(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0.04), NULO, "esfera", [0.3, 0.4], "cangrejo", NULO, NULO, Vector3(1, 0.75, 1.1))
	_q(l, "casco", "cuerpo", Vector3(0, 0.1, 0.06), Vector3(-8, 0, 0), "esfera", [0.44, 0.76], "rojo", NULO, NULO, Vector3(1, 0.85, 1.12))
	_q(l, "ala", "casco", Vector3(0, -0.06, 0.03), NULO, "cono", [0.5, 0.44, 0.05, 24], "rojo", NULO, NULO, Vector3(1.05, 1, 1.35))
	_q(l, "filete", "casco", Vector3(0, -0.03, 0.03), NULO, "toro", [0.45, 0.49], "bronce", NULO, NULO, Vector3(1.02, 1, 1.16))
	_q(l, "cresta", "casco", Vector3(0, 0.3, 0.02), NULO, "caja", [0.06, 0.16, 0.8], "bronce")
	for k in 5:
		_q(l, "costilla_%d" % k, "casco", Vector3(0.3 * sin(k * 1.256 + 0.6), 0.17, 0.3 * cos(k * 1.256 + 0.6)), Vector3(0, k * 72 + 34, 0), "caja", [0.03, 0.05, 0.34], "rojo_v")
	_q(l, "escudo", "casco", Vector3(0, 0.16, -0.43), Vector3(-14, 0, 0), "caja", [0.26, 0.28, 0.04], "bronce")
	_q(l, "numero", "escudo", Vector3(0, 0.0, -0.025), NULO, "caja", [0.05, 0.18, 0.02], "negro_h")
	_q(l, "numero_b", "escudo", Vector3(0.06, 0.0, -0.025), NULO, "caja", [0.05, 0.18, 0.02], "negro_h")
	_q(l, "cara", "cuerpo", Vector3(0, -0.02, -0.3), NULO, "esfera", [0.16, 0.24], "cangrejo")
	_q(l, "boca_*", "cara", Vector3(0.05, -0.07, -0.12), Vector3(20, 0, 14), "prisma", [0.05, 0.12, 0.04], "cangrejo_o", NULO, Vector3(180, 0, 0))
	for k in 2:
		_q(l, "bigote_*%d" % k, "cara", Vector3(0.05 + 0.03 * k, 0.02, -0.13), Vector3(-60, -20 - 24 * k, 0), "cono", [0.012, 0.002, 0.42, 5], "cangrejo_o", Vector3(0, 0.2, 0))
	_q(l, "tallo_*", "cara", Vector3(0.08, 0.08, -0.06), Vector3(-20, 0, -14), "cono", [0.024, 0.02, 0.2, 8], "cangrejo", Vector3(0, 0.09, 0))
	_q(l, "globo_*", "tallo_*", Vector3(0, 0.21, 0), NULO, "esfera", [0.045], "ojo")
	for k in 3:
		Salon._zanca(l, k, Vector3(0.24, -0.04, -0.14 + 0.17 * k), 26 - 26 * k, 60.0, 0.22, 0.6, 0.045, "cangrejo")
	_q(l, "brazo_*", "cuerpo", Vector3(0.24, -0.02, -0.26), Vector3(70, -24, 0), "cono", [0.055, 0.08, 0.3, 10], "cangrejo", Vector3(0, -0.14, 0))
	_q(l, "pinza_*", "brazo_*", Vector3(0, -0.3, 0), Vector3(16, 10, 0), "esfera", [0.12, 0.26], "cangrejo_o", Vector3(0, -0.1, 0), NULO, Vector3(0.75, 1, 1))
	_q(l, "dedo_*", "pinza_*", Vector3(0, -0.18, -0.05), Vector3(-16, 0, 0), "prisma", [0.08, 0.22, 0.07], "cangrejo", Vector3(0, -0.09, 0), Vector3(180, 0, 0))
	_q(l, "dedob_*", "pinza_*", Vector3(0, -0.18, 0.05), Vector3(14, 0, 0), "prisma", [0.08, 0.18, 0.07], "cangrejo", Vector3(0, -0.07, 0), Vector3(180, 0, 0))
	Salon._corona(l, "casco", Vector3(0, 0.62, 0), 0.13)


## Cinco baldes se pasaron el agua de mano en mano hasta que no quedó nadie. Se siguen pasando algo, que ya no es agua.
static func _baldes(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, -0.5), NULO, "cono", [0.2, 0.27, 0.42, 18], "chapa")
	_q(l, "aro_0", "cuerpo", Vector3(0, 0.2, 0), NULO, "toro", [0.25, 0.29], "hierro")
	_q(l, "hondo_0", "cuerpo", Vector3(0, 0.19, 0), NULO, "cono", [0.24, 0.24, 0.02, 18], "brasa")
	_q(l, "asa_0", "cuerpo", Vector3(0, 0.2, 0), Vector3(-50, 0, 0), "toro", [0.26, 0.285], "hierro", NULO, Vector3(90, 0, 0))
	_ojo(l, "cuerpo", Vector3(0.11, 0.05, -0.23), 0.05, "ojo")
	_q(l, "labio", "cuerpo", Vector3(0, -0.08, -0.23), Vector3(8, 0, 0), "caja", [0.22, 0.03, 0.04], "hierro")
	for k in 4:
		_q(l, "eslabon_%d" % k, "cuerpo" if k == 0 else "eslabon_%d" % (k - 1), Vector3(0, -0.05, 0.22) if k == 0 else Vector3(0, 0, 0.34), NULO, "toro", [0.045, 0.075], "hierro", Vector3(0, 0, 0.04), Vector3(0, 0, 90))
		_q(l, "balde_%d" % k, "eslabon_%d" % k, Vector3(0, 0.02 - 0.02 * k, 0.24), NULO, "cono", [0.15 - 0.014 * k, 0.22 - 0.018 * k, 0.34 - 0.03 * k, 16], ["madera","chapa","madera","chapa"][k])
		_q(l, "aro_b_%d" % k, "balde_%d" % k, Vector3(0, 0.15 - 0.015 * k, 0), NULO, "toro", [0.2 - 0.018 * k, 0.235 - 0.018 * k], "hierro")
		_q(l, "hondo_b_%d" % k, "balde_%d" % k, Vector3(0, 0.15 - 0.015 * k, 0), NULO, "cono", [0.19 - 0.018 * k, 0.19 - 0.018 * k, 0.02, 14], ["brasa","ceniza","brasa","ceniza"][k])
		_q(l, "pata_*%d" % k, "balde_%d" % k, Vector3(0.13 - 0.012 * k, -0.14 + 0.012 * k, 0), Vector3(0, 0, 14), "cono", [0.03, 0.045, 0.18, 8], "hierro", Vector3(0, -0.07, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.15, 0), Vector3(0, 0, -14), "cono", [0.05, 0.03, 0.18 - 0.02 * k, 8], "hierro", Vector3(0, -0.07 + 0.01 * k, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.25, 0.02, 0), Vector3(30, 0, 24), "cono", [0.035, 0.045, 0.3, 8], "hierro", Vector3(0, -0.14, 0))
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.3, 0), Vector3(30, 0, 0), "cono", [0.11, 0.05, 0.13, 8], "cuero", Vector3(0, -0.05, 0))
	_q(l, "pie_*", "cuerpo", Vector3(0.11, -0.2, 0), NULO, "cono", [0.06, 0.05, 0.3, 8], "hierro", Vector3(0, -0.14, 0))


## De las de carbón, con gallo en la tapa. La dejaron parada sobre el talón y no perdonó que dudaran de ella.
static func _plancha(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0.04), NULO, "caja", [0.46, 0.1, 0.62], "negro_h")
	_q(l, "proa", "cuerpo", Vector3(0, 0, -0.31), NULO, "prisma", [0.46, 0.44, 0.1], "negro_h", Vector3(0, 0, -0.21), Vector3(-90, 0, 0))
	_q(l, "suela", "cuerpo", Vector3(0, -0.07, 0), NULO, "caja", [0.5, 0.05, 0.66], "cromo")
	_q(l, "suela_p", "suela", Vector3(0, 0, -0.33), NULO, "prisma", [0.5, 0.48, 0.05], "cromo", Vector3(0, 0, -0.23), Vector3(-90, 0, 0))
	_q(l, "caja", "cuerpo", Vector3(0, 0.17, 0.0), NULO, "caja", [0.42, 0.24, 0.58], "hierro_o")
	_q(l, "caja_p", "caja", Vector3(0, 0, -0.29), NULO, "prisma", [0.42, 0.4, 0.24], "hierro_o", Vector3(0, 0, -0.19), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "respiro_*%d" % k, "caja", Vector3(0.215, -0.05, -0.2 + 0.19 * k), NULO, "esfera", [0.045], "brasa")
		_q(l, "arco_*%d" % k, "caja", Vector3(0.212, -0.05, -0.2 + 0.19 * k), Vector3(0, 0, 90), "toro", [0.045, 0.07], "bronce")
	_q(l, "tapa", "caja", Vector3(0, 0.14, 0.24), NULO, "caja", [0.44, 0.05, 0.6], "hierro_o", Vector3(0, 0, -0.26))
	_q(l, "tapa_p", "tapa", Vector3(0, 0, -0.55), NULO, "prisma", [0.44, 0.38, 0.05], "hierro_o", Vector3(0, 0, -0.18), Vector3(-90, 0, 0))
	_q(l, "gallo", "tapa", Vector3(0, 0.05, -0.72), Vector3(-6, 0, 0), "cono", [0.05, 0.035, 0.14, 8], "bronce", Vector3(0, 0.06, 0))
	_q(l, "gallo_c", "gallo", Vector3(0, 0.17, 0), NULO, "esfera", [0.055], "bronce")
	_q(l, "cresta", "gallo_c", Vector3(0, 0.06, 0), NULO, "caja", [0.02, 0.07, 0.09], "rojo")
	_q(l, "pico", "gallo_c", Vector3(0, 0, -0.06), Vector3(-90, 0, 0), "cono", [0.022, 0.0, 0.07, 6], "bronce", Vector3(0, 0.03, 0))
	_ojo(l, "gallo_c", Vector3(0.045, 0.015, -0.02), 0.016, "ojo_rojo", false)
	_q(l, "montante_0", "tapa", Vector3(0, 0.02, -0.42), Vector3(-8, 0, 0), "cono", [0.025, 0.022, 0.28, 8], "hierro", Vector3(0, 0.13, 0))
	_q(l, "montante_1", "tapa", Vector3(0, 0.02, -0.04), Vector3(8, 0, 0), "cono", [0.025, 0.022, 0.28, 8], "hierro", Vector3(0, 0.13, 0))
	_q(l, "manija", "tapa", Vector3(0, 0.3, -0.23), Vector3(90, 0, 0), "cono", [0.05, 0.05, 0.5, 12], "madera")
	_q(l, "chimenea", "tapa", Vector3(-0.13, 0.03, -0.08), Vector3(10, 0, 0), "cono", [0.045, 0.04, 0.2, 10], "hierro_o", Vector3(0, 0.09, 0))
	_q(l, "humo_0", "chimenea", Vector3(0, 0.22, 0), NULO, "cono", [0.04, 0.0, 0.14, 8], "llama", Vector3(0, 0.05, 0))
	_q(l, "fauce", "proa", Vector3(0, 0.14, -0.36), NULO, "esfera", [0.07], "brasa", NULO, NULO, Vector3(0.5, 1, 0.8))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.19, -0.06, -0.16), Vector3(6, 0, 16), 0.22, 0.05, 0.035, "bronce")
	_tramo(l, "pata_*1", "cuerpo", Vector3(0.19, -0.06, 0.2), Vector3(-6, 0, 16), 0.22, 0.05, 0.035, "bronce")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.21, 0), Vector3(-6, 0, -16), 0.22, 0.035, 0.03, "bronce")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.21, 0), Vector3(6, 0, -16), 0.22, 0.035, 0.03, "bronce")
	for k in 2:
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.2, -0.03), NULO, "prisma", [0.1, 0.14, 0.04], "bronce_v", Vector3(0, 0, -0.03), Vector3(-90, 0, 0))
	_q(l, "talon", "cuerpo", Vector3(0, 0.12, 0.33), NULO, "caja", [0.44, 0.36, 0.05], "cromo")


## Pajarraca enlozada. Silba para avisar que hierve, y le echan la culpa de lo que hierve.
static func _pava(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.82, 0.04), NULO, "esfera", [0.34, 0.56], "esmalte")
	_q(l, "fondo", "cuerpo", Vector3(0, -0.2, 0), NULO, "cono", [0.24, 0.31, 0.12, 20], "esmalte_o")
	_q(l, "mancha_0", "cuerpo", Vector3(0.24, 0.1, -0.18), NULO, "esfera", [0.07], "negro_h", NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "mancha_1", "cuerpo", Vector3(-0.28, -0.02, 0.1), NULO, "esfera", [0.06], "negro_h", NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "boca", "cuerpo", Vector3(0, 0.26, 0), NULO, "toro", [0.15, 0.19], "esmalte_b")
	_q(l, "tapa", "cuerpo", Vector3(0, 0.27, 0.0), NULO, "esfera", [0.17, 0.16], "esmalte")
	_q(l, "perilla", "tapa", Vector3(0, 0.1, 0), NULO, "esfera", [0.045], "negro_h")
	_q(l, "vapor", "tapa", Vector3(0.0, 0.1, 0.1), Vector3(20, 0, 0), "cono", [0.05, 0.0, 0.18, 8], "vapor", Vector3(0, 0.08, 0))
	_q(l, "asa", "cuerpo", Vector3(0, 0.34, 0.0), Vector3(0, 90, 0), "toro", [0.24, 0.275], "negro_h", NULO, Vector3(90, 0, 0), Vector3(1, 1.15, 1))
	_q(l, "empu", "asa", Vector3(0, 0.3, 0), Vector3(0, 0, 90), "cono", [0.045, 0.045, 0.26, 10], "madera")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.02, -0.3), Vector3(-52, 0, 0), "cono", [0.1, 0.065, 0.34, 14], "esmalte", Vector3(0, 0.15, 0))
	_q(l, "cuello_b", "cuello", Vector3(0, 0.31, 0), Vector3(26, 0, 0), "cono", [0.066, 0.055, 0.22, 14], "esmalte", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello_b", Vector3(0, 0.22, 0), Vector3(26, 0, 0), "esfera", [0.085, 0.16], "esmalte_b")
	_q(l, "pico", "cabeza", Vector3(0, 0.0, -0.06), Vector3(-90, 0, 0), "cono", [0.06, 0.02, 0.2, 10], "bronce", Vector3(0, 0.09, 0))
	_q(l, "silbato", "pico", Vector3(0, 0.17, 0), NULO, "cono", [0.035, 0.035, 0.05, 10], "cromo")
	_ojo(l, "cabeza", Vector3(0.068, 0.03, -0.02), 0.026, "ojo", false)
	_q(l, "cresta", "cabeza", Vector3(0, 0.09, 0.01), NULO, "prisma", [0.03, 0.1, 0.12], "rojo")
	_q(l, "ala_*", "cuerpo", Vector3(0.3, 0.08, 0.04), Vector3(0, 0, 20), "cono", [0.2, 0.2, 0.03, 16], "esmalte_o", Vector3(0.04, -0.12, 0.04), Vector3(0, 0, 90))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0.06, -0.16 - 0.05 * k, 0.1 + 0.08 * k), Vector3(30 + 12 * k, 0, 0), "caja", [0.02, 0.26, 0.08], "esmalte", Vector3(0, -0.1, 0))
		_q(l, "cola_%d" % k, "cuerpo", Vector3(-0.1 + 0.1 * k, 0.08, 0.3), Vector3(52, 0, 10 - 10 * k), "caja", [0.09, 0.3, 0.02], "esmalte_o", Vector3(0, 0.14, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.13, -0.24, 0.02), Vector3(14, 0, 2), 0.3, 0.035, 0.028, "hierro")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.29, 0), Vector3(-26, 0, -2), 0.27, 0.028, 0.024, "hierro")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(-0.03 + 0.03 * k, -0.26, -0.02), Vector3(12, 24 - 24 * k, 0), "caja", [0.025, 0.025, 0.15], "hierro", Vector3(0, 0, -0.06))


## Una noche de invierno lo dejaron afuera para que se apagara. Le crecieron las patas de tanto mirar por la ventana.
static func _brasero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, 0), NULO, "cono", [0.2, 0.42, 0.26, 20], "hierro_o")
	_q(l, "borde", "cuerpo", Vector3(0, 0.13, 0), NULO, "toro", [0.38, 0.45], "bronce")
	_q(l, "brasas", "cuerpo", Vector3(0, 0.12, 0), NULO, "esfera", [0.37, 0.2], "brasa")
	for k in 7:
		_q(l, "carbon_%d" % k, "cuerpo", Vector3(0.22 * sin(k * 0.9), 0.19 + 0.03 * (k % 2), 0.22 * cos(k * 0.9)), Vector3(k * 40, k * 23, 0), "caja", [0.13, 0.1, 0.12], ["negro_h","madera_q"][k%2])
	for k in 4:
		_q(l, "llama_%d" % k, "cuerpo", Vector3(0.12 * sin(k * 1.57 + 0.4), 0.24, 0.12 * cos(k * 1.57 + 0.4)), NULO, "cono", [0.07, 0.0, 0.24 + 0.05 * (k % 2), 8], ["llama","fuego"][k%2], Vector3(0, 0.1, 0))
	_q(l, "panza", "cuerpo", Vector3(0, -0.16, 0), NULO, "esfera", [0.14, 0.2], "hierro_o")
	_q(l, "rejilla", "cuerpo", Vector3(0, -0.02, -0.31), Vector3(24, 0, 0), "caja", [0.3, 0.14, 0.03], "hueco")
	for k in 4:
		_q(l, "barrote_%d" % k, "rejilla", Vector3(-0.105 + 0.07 * k, 0, -0.02), NULO, "caja", [0.02, 0.15, 0.02], "bronce")
	_ojo(l, "rejilla", Vector3(0.08, 0.02, -0.015), 0.03, "brasa")
	_q(l, "gancho_*", "cuerpo", Vector3(0.43, 0.06, 0), NULO, "toro", [0.05, 0.075], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "badila", "gancho_d", Vector3(0, -0.06, 0), Vector3(0, 0, 8), "cono", [0.014, 0.014, 0.62, 8], "hierro", Vector3(0, -0.3, 0))
	_q(l, "pala", "badila", Vector3(0, -0.62, 0), NULO, "caja", [0.14, 0.18, 0.02], "bronce", Vector3(0, -0.07, 0))
	_q(l, "tenaza", "gancho_i", Vector3(0, -0.06, 0), Vector3(0, 0, -8), "cono", [0.012, 0.016, 0.5, 8], "hierro", Vector3(0, -0.24, 0))
	_q(l, "tenaza_b", "tenaza", Vector3(0.03, -0.06, 0), Vector3(0, 0, -6), "cono", [0.012, 0.016, 0.46, 8], "hierro", Vector3(0, -0.22, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.08, -0.16 + 0.32 * k), Vector3((12 - 24 * k), 0, 16), 0.78, 0.04, 0.03, "hierro_o")
		_q(l, "rodilla_*%d" % k, "pata_*%d" % k, Vector3(0, -0.77, 0), NULO, "esfera", [0.05], "bronce")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.77, 0), Vector3((-14 + 28 * k), 0, -20), 0.67, 0.03, 0.018, "hierro_o")
		_q(l, "unia_*%d" % k, "cana_*%d" % k, Vector3(0, -0.64, 0), Vector3(0, 0, 4), "cono", [0.035, 0.02, 0.05, 6], "bronce")


## Alguien le puso el apagador con cuidado y se fue a dormir. Ella no. Ella se quedó pensando si lo había puesto bien.
static func _palmatoria(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, 0), NULO, "cono", [0.36, 0.42, 0.08, 24], "bronce")
	_q(l, "borde", "cuerpo", Vector3(0, 0.04, 0), NULO, "toro", [0.38, 0.44], "bronce_v")
	_q(l, "asa", "cuerpo", Vector3(0, 0.05, 0.44), NULO, "toro", [0.07, 0.11], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "charco", "cuerpo", Vector3(0, 0.05, 0), NULO, "cono", [0.3, 0.24, 0.05, 18], "cera_v")
	_q(l, "vela", "cuerpo", Vector3(0, 0.06, 0), NULO, "cono", [0.15, 0.13, 0.5, 16], "cera_v", Vector3(0, 0.25, 0))
	_q(l, "vela_b", "vela", Vector3(0, 0.48, 0), NULO, "cono", [0.13, 0.115, 0.42, 16], "cera_v", Vector3(0, 0.2, 0))
	for k in 6:
		_q(l, "gota_%d" % k, "vela", Vector3(0.125 * sin(k * 1.05), 0.44 - 0.05 * (k % 3), 0.125 * cos(k * 1.05)), NULO, "cono", [0.035, 0.018, 0.26 + 0.06 * (k % 2), 8], "cera_v", Vector3(0, -0.1, 0))
	_q(l, "cara", "vela_b", Vector3(0, 0.24, -0.1), NULO, "esfera", [0.09, 0.22], "cera_v", NULO, NULO, Vector3(1.1, 1, 0.5))
	_q(l, "ojera_*", "cara", Vector3(0.05, -0.02, -0.035), Vector3(0, 0, -12), "caja", [0.07, 0.02, 0.03], "cera_o")
	_ojo(l, "cara", Vector3(0.05, 0.02, -0.04), 0.026, "ojo")
	_q(l, "boca", "cara", Vector3(0, -0.07, -0.035), NULO, "esfera", [0.028], "hueco")
	_q(l, "mecha", "vela_b", Vector3(0, 0.41, 0), Vector3(8, 0, 0), "cono", [0.012, 0.01, 0.09, 6], "negro_h", Vector3(0, 0.04, 0))
	_q(l, "llama_v", "mecha", Vector3(0, 0.09, 0), NULO, "cono", [0.055, 0.0, 0.24, 10], "llama", Vector3(0, 0.09, 0))
	_q(l, "brazo_*", "vela_b", Vector3(0.12, 0.1, 0), Vector3(0, 0, 40), "cono", [0.03, 0.045, 0.26, 8], "cera_v", Vector3(0, -0.12, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.25, 0), Vector3(50, 0, -20), "cono", [0.024, 0.03, 0.24, 8], "cera_v", Vector3(0, -0.11, 0))
	_q(l, "apagador", "antebrazo_d", Vector3(0, -0.24, 0), Vector3(-50, 0, 0), "cono", [0.13, 0.01, 0.2, 14], "bronce", Vector3(0, 0.0, -0.06))
	_q(l, "apagador_m", "apagador", Vector3(0, -0.12, -0.06), NULO, "cono", [0.014, 0.014, 0.14, 6], "bronce")
	_q(l, "fosforo", "antebrazo_i", Vector3(0, -0.24, 0), Vector3(-40, 0, 0), "cono", [0.012, 0.012, 0.26, 6], "madera", Vector3(0, 0.06, 0))
	_q(l, "cabeza_f", "fosforo", Vector3(0, 0.2, 0), NULO, "esfera", [0.026, 0.05], "brasa")
	for k in 3:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.04, -0.22 + 0.22 * k), Vector3(0, 30 - 30 * k, 20), "cono", [0.035, 0.05, 0.18, 8], "bronce_v", Vector3(0, -0.07, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.16, 0), Vector3(0, 0, -34), "cono", [0.03, 0.035, 0.18, 8], "bronce_v", Vector3(0, -0.07, 0))


## Oruga de hoja y humo. Lo aplastaron con bronca en un cenicero, y eso le dolió más que quemarse.
static func _toscano(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, -0.3), Vector3(-90, 0, 0), "cono", [0.17, 0.18, 0.34, 14], "tabaco")
	_q(l, "faja", "cuerpo", Vector3(0, 0.05, 0), NULO, "cono", [0.186, 0.186, 0.12, 16], "faja")
	_q(l, "sello", "faja", Vector3(0, 0, 0.18), NULO, "cono", [0.07, 0.07, 0.02, 12], "oro", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "anillo_%d" % k, "cuerpo" if k == 0 else "anillo_%d" % (k - 1), Vector3(0, -0.17, 0) if k == 0 else Vector3(0, -0.24, 0), Vector3(0, 0, (6 if k % 2 == 0 else -6)), "cono", [0.16 - 0.02 * k, 0.18 - 0.02 * k, 0.25, 12], ["tabaco","hoja"][k%2], Vector3(0, -0.12, 0))
		_q(l, "vena_%d" % k, "anillo_%d" % k, Vector3(0.0, -0.12, 0.16 - 0.018 * k), Vector3(0, 0, 20), "caja", [0.015, 0.24, 0.02], "hoja")
		_q(l, "pata_*%d" % k, "anillo_%d" % k, Vector3(0.12 - 0.012 * k, -0.12, -0.08), Vector3(90, 0, 26), "cono", [0.02, 0.035, 0.16, 7], "madera_q", Vector3(0, -0.07, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.14, 0), Vector3(0, 0, -26), "cono", [0.03, 0.022, 0.14 - 0.012 * k, 7], "madera_q", Vector3(0, -0.05, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.17, 0), NULO, "cono", [0.18, 0.165, 0.1, 14], "ceniza", Vector3(0, 0.05, 0))
	_q(l, "brasa_c", "cabeza", Vector3(0, 0.1, 0), NULO, "cono", [0.15, 0.12, 0.05, 14], "brasa")
	for k in 5:
		_q(l, "escama_%d" % k, "cabeza", Vector3(0.15 * sin(k * 1.256), 0.1, 0.15 * cos(k * 1.256)), Vector3(20 * cos(k * 1.256), 0, -20 * sin(k * 1.256)), "caja", [0.08, 0.1, 0.05], "ceniza")
	_ojo(l, "cabeza", Vector3(0.1, 0.07, 0.13), 0.034, "ojo_rojo", false)
	_q(l, "antena_*", "cabeza", Vector3(0.07, 0.06, 0.15), Vector3(40, 0, -24), "cono", [0.012, 0.004, 0.26, 6], "madera_q", Vector3(0, 0.12, 0))
	_q(l, "humo_*", "antena_*", Vector3(0, 0.26, 0), NULO, "esfera", [0.04], "vapor")
	_q(l, "quijada_*", "cabeza", Vector3(0.07, 0.13, -0.06), Vector3(14, 0, 18), "prisma", [0.05, 0.14, 0.04], "madera_q", Vector3(0, 0.05, 0))


## Cajita de cuarenta. Le quedan treinta y nueve, y la que falta no la prendió ella. Nadie le cree.
static func _fosforera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0.02), NULO, "caja", [0.5, 0.72, 0.24], "carton_a")
	_q(l, "etiqueta", "cuerpo", Vector3(0, 0.02, -0.125), NULO, "caja", [0.42, 0.5, 0.012], "papel_c")
	_q(l, "sol", "etiqueta", Vector3(0, 0.05, -0.01), NULO, "cono", [0.11, 0.11, 0.012, 16], "papel_r", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "rayo_%d" % k, "etiqueta", Vector3(0.16 * sin(k * 0.785), 0.05 + 0.16 * cos(k * 0.785), -0.01), Vector3(0, 0, -45 * k), "prisma", [0.04, 0.07, 0.012], "papel_r")
	_q(l, "lija_*", "cuerpo", Vector3(0.255, 0, 0), NULO, "caja", [0.014, 0.66, 0.2], "lija")
	_q(l, "cajon", "cuerpo", Vector3(0, 0.12, 0), NULO, "caja", [0.45, 0.66, 0.2], "carton_c")
	for k in 6:
		_q(l, "fosforo_%d" % k, "cajon", Vector3(-0.17 + 0.068 * k, 0.3, 0.03 - 0.05 * (k % 2)), Vector3(-4 + 8 * (k % 2), 0, -9 + 3.6 * k), "cono", [0.016, 0.016, 0.26, 6], "madera", Vector3(0, 0.12, 0))
		_q(l, "cabeza_f_%d" % k, "fosforo_%d" % k, Vector3(0, 0.26, 0), NULO, "esfera", [0.032, 0.07], ["cera_r","brasa"][1 if k == 2 else 0])
	_ojo(l, "cajon", Vector3(0.1, 0.24, -0.105), 0.042, "ojo")
	_q(l, "ceja_*", "cajon", Vector3(0.1, 0.31, -0.11), Vector3(0, 0, -16), "caja", [0.1, 0.02, 0.02], "negro_h")
	_q(l, "boca", "cajon", Vector3(0, 0.13, -0.105), NULO, "caja", [0.14, 0.03, 0.02], "hueco")
	for k in 2:
		_q(l, "brazo_*%d" % k, "cuerpo", Vector3(0.26, 0.2 - 0.22 * k, -0.02), Vector3(26, 0, 40 - 10 * k), "cono", [0.014, 0.018, 0.3, 6], "madera", Vector3(0, -0.14, 0))
		_q(l, "mano_*%d" % k, "brazo_*%d" % k, Vector3(0, -0.29, 0), Vector3(34, 0, -24), "cono", [0.014, 0.014, 0.28, 6], "madera", Vector3(0, -0.13, 0))
		_q(l, "punta_*%d" % k, "mano_*%d" % k, Vector3(0, -0.28, 0), NULO, "esfera", [0.034, 0.07], ["brasa","cera_r"][k])
	for k in 2:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.15, -0.35, -0.08 + 0.16 * k), Vector3(0, 0, 8), "cono", [0.015, 0.018, 0.16, 6], "madera", Vector3(0, -0.07, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.15, 0), Vector3(0, 0, -8), "cono", [0.018, 0.015, 0.13, 6], "madera", Vector3(0, -0.055, 0))


## La sirena vieja de la Villa. Tocó tanto esa noche que se bajó del poste para ir casa por casa.
static func _sirena(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.02, 0), NULO, "cono", [0.2, 0.2, 0.5, 18], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "bocina", "cuerpo", Vector3(0, 0, -0.26), NULO, "cono", [0.34, 0.16, 0.34, 22], "rojo", Vector3(0, 0, -0.15), Vector3(90, 0, 0))
	_q(l, "labio", "bocina", Vector3(0, 0, -0.32), NULO, "toro", [0.31, 0.36], "cromo", NULO, Vector3(90, 0, 0))
	_q(l, "hondo", "bocina", Vector3(0, 0, -0.3), NULO, "cono", [0.3, 0.3, 0.02, 20], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "rotor", "bocina", Vector3(0, 0, -0.29), NULO, "cono", [0.05, 0.05, 0.08, 10], "bronce", NULO, Vector3(90, 0, 0))
	for k in 4:
		_q(l, "aspa_%d" % k, "rotor", Vector3(0, 0, -0.02), Vector3(0, 0, 90 * k), "caja", [0.09, 0.24, 0.02], "cromo", Vector3(0, 0.14, 0))
	_ojo(l, "hondo", Vector3(0.13, 0.12, -0.03), 0.05, "ojo_rojo")
	_q(l, "reja_t", "cuerpo", Vector3(0, 0, 0.26), NULO, "cono", [0.2, 0.2, 0.03, 18], "cromo", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "ranura_%d" % k, "cuerpo", Vector3(0.2 * sin(k * 0.6 - 1.2), 0.2 * cos(k * 0.6 - 1.2), 0.06), Vector3(0, 0, -(k * 34.4 - 68.8)), "caja", [0.05, 0.02, 0.3], "hueco")
	_q(l, "eje", "cuerpo", Vector3(0.2, 0, 0.08), Vector3(0, 0, -90), "cono", [0.035, 0.035, 0.14, 10], "hierro", Vector3(0, 0.05, 0))
	_q(l, "manivela", "eje", Vector3(0, 0.12, 0), NULO, "caja", [0.36, 0.035, 0.05], "bronce", Vector3(0.15, 0, 0))
	_q(l, "puno", "manivela", Vector3(0.3, 0.03, 0), NULO, "cono", [0.035, 0.035, 0.16, 10], "madera", Vector3(0, 0.07, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, -0.2, 0), NULO, "cono", [0.09, 0.07, 0.16, 12], "hierro", Vector3(0, -0.06, 0))
	_q(l, "placa", "cuello", Vector3(0, -0.15, 0), NULO, "cono", [0.2, 0.16, 0.06, 16], "hierro")
	for k in 3:
		_q(l, "pata_%d" % k, "placa", Vector3(0.15 * sin(k * 2.094 + 3.1416), -0.02, 0.15 * cos(k * 2.094 + 3.1416)), Vector3(-18 * cos(k * 2.094 + 3.1416), 0, 18 * sin(k * 2.094 + 3.1416)), "cono", [0.03, 0.045, 0.36, 8], "madera_q", Vector3(0, -0.17, 0))
		_q(l, "cana_%d" % k, "pata_%d" % k, Vector3(0, -0.34, 0), Vector3(10 * cos(k * 2.094 + 3.1416), 0, -10 * sin(k * 2.094 + 3.1416)), "cono", [0.025, 0.03, 0.3, 8], "madera_q", Vector3(0, -0.14, 0))
		_q(l, "pie_%d" % k, "cana_%d" % k, Vector3(0, -0.28, 0), NULO, "cono", [0.07, 0.04, 0.05, 10], "goma")
	_q(l, "cartel", "cuello", Vector3(0, -0.02, -0.12), Vector3(6, 0, 0), "caja", [0.26, 0.12, 0.02], "esmalte_b")
	Salon._corona(l, "cuerpo", Vector3(0, 0.44, 0), 0.14)


## Nació hacha de bombero, para abrir puertas. Ahora vuela y las puertas le quedan chicas.
static func _pajaro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, 0.1), Vector3(-12, 0, 0), "cono", [0.055, 0.07, 0.9, 10], "madera", NULO, Vector3(-90, 0, 0))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.03, -0.12), NULO, "esfera", [0.16, 0.3], "pluma_r", NULO, NULO, Vector3(1, 1, 1.5))
	_q(l, "cinta_0", "cuerpo", Vector3(0, 0, 0.24), NULO, "cono", [0.082, 0.082, 0.12, 10], "cuero", NULO, Vector3(-90, 0, 0))
	_q(l, "cinta_1", "cuerpo", Vector3(0, 0, 0.38), NULO, "cono", [0.082, 0.082, 0.06, 10], "rojo", NULO, Vector3(-90, 0, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.36), Vector3(18, 0, 0), "cono", [0.09, 0.08, 0.24, 10], "pluma_n", Vector3(0, 0.02, -0.08), Vector3(-70, 0, 0))
	_q(l, "hoja", "cuello", Vector3(0, 0.04, -0.24), NULO, "caja", [0.07, 0.2, 0.2], "rojo")
	_q(l, "filo", "hoja", Vector3(0, -0.1, -0.02), NULO, "prisma", [0.42, 0.36, 0.05], "cromo", Vector3(0, -0.1, 0), Vector3(0, 90, 0))
	_q(l, "pico", "hoja", Vector3(0, 0.12, 0.0), NULO, "cono", [0.05, 0.004, 0.34, 6], "cromo", Vector3(0, 0.12, 0))
	_q(l, "nariz", "hoja", Vector3(0, 0.0, -0.1), Vector3(-90, 0, 0), "cono", [0.045, 0.006, 0.16, 8], "bronce", Vector3(0, 0.07, 0))
	_ojo(l, "hoja", Vector3(0.04, 0.04, -0.03), 0.028, "ojo_rojo", false)
	for k in 3:
		_q(l, "ala_*%d" % k, "cuerpo" if k == 0 else "ala_*%d" % (k - 1), Vector3(0.07, 0.06, -0.1) if k == 0 else Vector3(0.3, 0, 0.02), Vector3((0 if k == 0 else 0), (-4 if k == 0 else -12), (12 if k == 0 else -9)), "caja", [0.34, 0.025, 0.3 - 0.05 * k], ["pluma_r","pluma_r","pluma_n"][k], Vector3(0.16, 0, 0.04))
		_q(l, "remera_*%d" % k, "ala_*%d" % k, Vector3(0.2, -0.005, 0.24 - 0.03 * k), Vector3(0, 10 + 8 * k, 0), "prisma", [0.14, 0.34, 0.02], "pluma_n", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
		_q(l, "remerb_*%d" % k, "ala_*%d" % k, Vector3(0.07, -0.01, 0.22 - 0.03 * k), Vector3(0, 4 + 8 * k, 0), "prisma", [0.14, 0.28, 0.02], "pluma_r", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(-0.05 + 0.05 * k, 0.0, 0.44), Vector3(0, -14 + 14 * k, 0), "prisma", [0.09, 0.34, 0.02], ["pluma_n","pluma_r","pluma_n"][k], Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "muslo_*", "cuerpo", Vector3(0.08, -0.12, 0.02), Vector3(-40, 0, 0), "cono", [0.025, 0.05, 0.16, 8], "pluma_n", Vector3(0, -0.07, 0))
	_q(l, "garra_*", "muslo_*", Vector3(0, -0.15, 0), Vector3(50, 0, 0), "cono", [0.03, 0.02, 0.14, 6], "bronce", Vector3(0, -0.05, 0))
	_q(l, "unia_*", "garra_*", Vector3(0, -0.11, -0.02), Vector3(50, 0, 0), "prisma", [0.09, 0.12, 0.03], "cromo", Vector3(0, -0.03, 0), Vector3(180, 0, 0))


## Blanco debajo de tanto hollín. Las manchas son las partes donde alguien lo acarició.
static func _dalmata(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.68, 0.02), NULO, "esfera", [0.21, 0.36], "pelo_h", NULO, NULO, Vector3(0.9, 1, 1.95))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.02, -0.3), NULO, "esfera", [0.2, 0.4], "pelo_h", NULO, NULO, Vector3(0.95, 1, 0.9))
	_q(l, "grupa", "cuerpo", Vector3(0, 0.0, 0.3), NULO, "esfera", [0.17, 0.34], "pelo_h")
	for k in 7:
		_q(l, "mancha_%d" % k, "cuerpo", Vector3(0.17 * (1 if k % 2 == 0 else -1), 0.02 + 0.05 * (k % 3), -0.28 + 0.1 * k), NULO, "esfera", [0.055 + 0.01 * (k % 2)], "pelo_b", NULO, NULO, Vector3(0.5, 1, 1.1))
	_q(l, "cuello", "pecho", Vector3(0, 0.12, -0.08), Vector3(-34, 0, 0), "cono", [0.13, 0.1, 0.28, 12], "pelo_h", Vector3(0, 0.1, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.14, 0), NULO, "toro", [0.095, 0.135], "rojo")
	_q(l, "cencerro", "collar", Vector3(0, -0.02, -0.13), Vector3(34, 0, 0), "cono", [0.06, 0.03, 0.08, 10], "bronce", Vector3(0, -0.03, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.27, -0.02), Vector3(34, 0, 0), "esfera", [0.13, 0.24], "pelo_h", NULO, NULO, Vector3(1, 1, 1.1))
	_q(l, "hocico", "cabeza", Vector3(0, -0.03, -0.17), NULO, "cono", [0.055, 0.08, 0.2, 12], "pelo_b", Vector3(0, 0, -0.03), Vector3(90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.03, -0.13), NULO, "esfera", [0.032], "negro_h")
	_q(l, "quijada", "cabeza", Vector3(0, -0.08, -0.13), Vector3(8, 0, 0), "caja", [0.09, 0.03, 0.18], "pelo_h", Vector3(0, 0, -0.05))
	_q(l, "colmillo_*", "hocico", Vector3(0.035, -0.05, -0.09), NULO, "cono", [0.014, 0.002, 0.06, 6], "marfil", NULO, Vector3(180, 0, 0))
	_ojo(l, "cabeza", Vector3(0.06, 0.04, -0.1), 0.026, "brasa")
	_q(l, "parche", "cabeza", Vector3(0.06, 0.05, -0.05), NULO, "esfera", [0.065], "pelo_b")
	_q(l, "oreja_*", "cabeza", Vector3(0.11, 0.06, 0.02), Vector3(10, 0, 28), "prisma", [0.09, 0.17, 0.03], "pelo_b", Vector3(0, -0.07, 0), Vector3(180, 0, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.11, -0.04, -0.3), Vector3(6, 0, 2), 0.34, 0.06, 0.04, "pelo_h")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.33, 0), Vector3(-8, 0, -2), 0.3, 0.038, 0.03, "pelo_n")
	_tramo(l, "pata_*1", "cuerpo", Vector3(0.11, -0.02, 0.32), Vector3(-14, 0, 2), 0.34, 0.075, 0.045, "pelo_h")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.33, 0), Vector3(18, 0, -2), 0.32, 0.04, 0.03, "pelo_n")
	for k in 2:
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.29, -0.03), NULO, "esfera", [0.045, 0.06], "pelo_n", NULO, NULO, Vector3(1, 1, 1.4))
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.08, 0.42) if k == 0 else Vector3(0, -0.12, 0), Vector3((140 if k == 0 else 12), 0, 0), "cono", [0.022 - 0.003 * k, 0.026 - 0.003 * k, 0.14, 8], ["pelo_h","pelo_b"][k%2], Vector3(0, -0.06, 0))
		_q(l, "humo_%d" % k, "cuerpo", Vector3(-0.06 + 0.03 * k, 0.18, -0.2 + 0.12 * k), NULO, "cono", [0.03, 0.0, 0.12 + 0.03 * (k % 2), 6], ["brasa","vapor"][k%2], Vector3(0, 0.05, 0))


## La caldera de la escuela. Con la puerta abierta calentaba a cuarenta chicos, y los extraña a todos con la frente.
static func _caldera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0.1), NULO, "cono", [0.44, 0.44, 1.1, 22], "hierro_o", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "fleje_%d" % k, "cuerpo", Vector3(0, 0, -0.46 + 0.46 * k), NULO, "toro", [0.42, 0.48], "bronce", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "bulon_%d" % k, "cuerpo", Vector3(0.45 * sin(k * 0.785 + 0.39), 0.45 * cos(k * 0.785 + 0.39), -0.24), Vector3(0, 0, -(k * 45 + 22)), "cono", [0.035, 0.025, 0.05, 6], "hierro")
	_q(l, "lomo", "cuerpo", Vector3(0, 0.4, 0.1), NULO, "caja", [0.3, 0.14, 0.6], "negro_h")
	for k in 3:
		_q(l, "placa_%d" % k, "lomo", Vector3(0, 0.08, -0.2 + 0.2 * k), Vector3(-20, 0, 0), "prisma", [0.2, 0.14, 0.04], "hierro_o", Vector3(0, 0.05, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, -0.02, -0.58), NULO, "cono", [0.36, 0.4, 0.2, 18], "negro_h", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, -0.02, -0.12), Vector3(-12, 0, 0), "caja", [0.46, 0.46, 0.5], "hierro_o", Vector3(0, 0, -0.2))
	_q(l, "frente", "cabeza", Vector3(0, 0.22, -0.16), NULO, "cono", [0.22, 0.22, 0.44, 14], "hierro_o", NULO, Vector3(0, 0, 90), Vector3(1, 0.5, 1))
	_q(l, "puerta", "cabeza", Vector3(0, -0.02, -0.46), NULO, "caja", [0.36, 0.3, 0.05], "hierro")
	_q(l, "visor", "puerta", Vector3(0, 0.0, -0.02), NULO, "caja", [0.26, 0.2, 0.03], "brasa")
	for k in 4:
		_q(l, "barrote_%d" % k, "puerta", Vector3(-0.09 + 0.06 * k, 0, -0.045), NULO, "caja", [0.02, 0.22, 0.02], "hierro")
	_q(l, "bisagra", "puerta", Vector3(-0.18, 0, 0), NULO, "cono", [0.03, 0.03, 0.3, 8], "bronce")
	_q(l, "manija", "puerta", Vector3(0.15, -0.02, -0.05), Vector3(0, 0, 20), "caja", [0.03, 0.14, 0.03], "bronce")
	_q(l, "quijada", "cabeza", Vector3(0, -0.25, -0.12), Vector3(6, 0, 0), "caja", [0.38, 0.08, 0.42], "negro_h", Vector3(0, 0, -0.14))
	_q(l, "cuerno", "cabeza", Vector3(0, 0.24, -0.38), Vector3(-26, 0, 0), "cono", [0.13, 0.09, 0.42, 14], "hierro_o", Vector3(0, 0.18, 0))
	_q(l, "corona_c", "cuerno", Vector3(0, 0.39, 0), NULO, "cono", [0.12, 0.12, 0.06, 14], "bronce")
	_q(l, "humo", "cuerno", Vector3(0, 0.42, 0), NULO, "cono", [0.09, 0.02, 0.3, 10], "vapor", Vector3(0, 0.13, 0))
	_q(l, "cuernito", "cabeza", Vector3(0, 0.24, -0.12), Vector3(-14, 0, 0), "cono", [0.06, 0.01, 0.16, 10], "bronce", Vector3(0, 0.07, 0))
	_ojo(l, "cabeza", Vector3(0.24, 0.1, -0.26), 0.04, "ojo_rojo", false)
	_q(l, "oreja_*", "cabeza", Vector3(0.19, 0.26, 0.04), Vector3(0, 0, -18), "cono", [0.05, 0.02, 0.16, 8], "hierro_o", Vector3(0, 0.07, 0))
	_q(l, "valvula", "lomo", Vector3(0, 0.1, 0.26), NULO, "toro", [0.05, 0.075], "rojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.26, -0.26, -0.36 + 0.74 * k), Vector3(0, 0, 4), 0.34, 0.15, 0.12, "hierro_o")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(0, 0, -4), 0.24, 0.12, 0.13, "negro_h")
		_q(l, "unia_*%d" % k, "cana_*%d" % k, Vector3(0, -0.21, -0.1), NULO, "caja", [0.2, 0.06, 0.08], "bronce")
	_q(l, "rabo", "cuerpo", Vector3(0, 0.12, 0.56), Vector3(30, 0, 0), "cono", [0.025, 0.035, 0.4, 8], "cuero", Vector3(0, -0.18, 0))
	_q(l, "borla", "rabo", Vector3(0, -0.38, 0), NULO, "esfera", [0.05, 0.12], "negro_h")


## La del dormitorio de la nena. Esa noche salió por la ventana antes que nadie y sigue saliendo.
static func _cortina(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.95, 0), NULO, "cono", [0.03, 0.03, 1.3, 10], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "bola_*", "cuerpo", Vector3(0.68, 0, 0), NULO, "esfera", [0.055], "bronce")
	for k in 5:
		_q(l, "aro_%d" % k, "cuerpo", Vector3(-0.5 + 0.25 * k, -0.03, 0), NULO, "toro", [0.035, 0.055], "bronce", NULO, Vector3(0, 0, 90))
	for k in 5:
		_q(l, "pano_%d" % k, "cuerpo", Vector3(-0.5 + 0.25 * k, -0.06, 0), Vector3(0, (-1 if k % 2 == 0 else 1) * 16, 0), "caja", [0.27, 0.62, 0.03], ["flor","flor_c"][k%2], Vector3(0, -0.3, 0))
		_q(l, "medio_%d" % k, "pano_%d" % k, Vector3(0, -0.6, 0), Vector3(4, 0, 0), "caja", [0.26, 0.6, 0.03], ["flor","flor_c"][k%2], Vector3(0, -0.28, 0))
		_q(l, "borde_%d" % k, "medio_%d" % k, Vector3(0, -0.56, 0), Vector3(6, 0, 0), "caja", [0.25, 0.3, 0.028], "tela_q", Vector3(0, -0.13, 0))
		_q(l, "fuego_%d" % k, "borde_%d" % k, Vector3(0, -0.24, 0), NULO, "cono", [0.11, 0.0, 0.34 + 0.08 * (k % 2), 8], ["fuego","llama"][k%2], Vector3(0, 0.1, -0.02), NULO, Vector3(1, 1, 0.4))
		_q(l, "ramo_%d" % k, "pano_%d" % k, Vector3(0.03, -0.2 - 0.12 * (k % 2), -0.02), NULO, "esfera", [0.05, 0.06], "papel_r", NULO, NULO, Vector3(1, 1, 0.3))
		_q(l, "hojita_%d" % k, "pano_%d" % k, Vector3(-0.04, -0.3 - 0.1 * (k % 2), -0.02), Vector3(0, 0, 40), "caja", [0.09, 0.03, 0.01], "papel_v")
	_q(l, "galeria", "cuerpo", Vector3(0, 0.06, -0.03), NULO, "caja", [1.34, 0.14, 0.05], "flor_c")
	for k in 6:
		_q(l, "fleco_%d" % k, "galeria", Vector3(-0.55 + 0.22 * k, -0.1, 0), NULO, "prisma", [0.2, 0.1, 0.03], "flor", NULO, Vector3(180, 0, 0))
	_ojo(l, "pano_2", Vector3(0.08, -0.16, -0.03), 0.035, "ojo")
	_q(l, "boca", "pano_2", Vector3(0, -0.34, -0.02), NULO, "esfera", [0.06, 0.1], "hueco", NULO, NULO, Vector3(1, 1, 0.3))


## La leche subió y nadie la miraba. Desde entonces sube, sube, y camina sobre su propia espuma.
static func _olla(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.78, 0), NULO, "cono", [0.34, 0.36, 0.46, 24], "aluminio")
	_q(l, "borde", "cuerpo", Vector3(0, 0.23, 0), NULO, "toro", [0.35, 0.39], "aluminio")
	_q(l, "fondo", "cuerpo", Vector3(0, -0.23, 0), NULO, "cono", [0.31, 0.34, 0.06, 24], "negro_h")
	_q(l, "leche", "cuerpo", Vector3(0, 0.24, 0), NULO, "esfera", [0.34, 0.2], "leche")
	for k in 6:
		_q(l, "burbuja_%d" % k, "leche", Vector3(0.2 * sin(k * 1.05), 0.07 + 0.02 * (k % 2), 0.2 * cos(k * 1.05)), NULO, "esfera", [0.06 + 0.015 * (k % 3)], "leche")
	_q(l, "asa_*", "cuerpo", Vector3(0.38, 0.1, 0), NULO, "toro", [0.07, 0.11], "baquelita", NULO, Vector3(90, 0, 0))
	_q(l, "tapa", "cuerpo", Vector3(0, 0.36, 0.04), Vector3(-12, 0, 6), "cono", [0.38, 0.36, 0.04, 24], "aluminio")
	_q(l, "domo", "tapa", Vector3(0, 0.04, 0), NULO, "esfera", [0.3, 0.16], "aluminio")
	_q(l, "perilla", "tapa", Vector3(0, 0.14, 0), NULO, "cono", [0.03, 0.06, 0.07, 12], "baquelita")
	_ojo(l, "cuerpo", Vector3(0.13, 0.03, -0.335), 0.05, "ojo")
	_q(l, "hollin_*", "cuerpo", Vector3(0.13, -0.12, -0.31), NULO, "esfera", [0.07], "negro_h", NULO, NULO, Vector3(1, 1, 0.5))
	for k in 5:
		_q(l, "chorro_%d" % k, "cuerpo", Vector3(0.34 * sin(k * 1.256 + 0.3), 0.18, 0.34 * cos(k * 1.256 + 0.3)), NULO, "cono", [0.03, 0.055, 0.3 + 0.08 * (k % 2), 10], "leche", Vector3(0, -0.13, 0))
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.16 + 0.04 * (k % 2), -0.22, -0.2 + 0.2 * k), Vector3(14 - 14 * k, 0, 16), 0.3, 0.08, 0.06, "leche")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.28, 0), Vector3(-14 + 14 * k, 0, -14), 0.27, 0.065, 0.08, "leche")
		_q(l, "espuma_*%d" % k, "cana_*%d" % k, Vector3(0, -0.25, 0), NULO, "esfera", [0.09, 0.08], "leche")
	_q(l, "cuchara", "cuerpo", Vector3(0.2, 0.34, 0.1), Vector3(14, 0, -26), "cono", [0.02, 0.02, 0.5, 8], "madera", Vector3(0, 0.16, 0))
	_q(l, "cuenco", "cuchara", Vector3(0, 0.42, 0), NULO, "esfera", [0.07, 0.14], "madera", NULO, NULO, Vector3(1, 1, 0.5))


## Come fuego como otros comen hormigas. Venció en marzo del noventa y uno, y desde entonces le cae pesado.
static func _matafuegos(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.72, 0.1), NULO, "cono", [0.24, 0.24, 0.86, 20], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "hombros", "cuerpo", Vector3(0, 0, -0.43), NULO, "esfera", [0.24, 0.48], "rojo")
	_q(l, "cadera", "cuerpo", Vector3(0, 0, 0.43), NULO, "esfera", [0.24, 0.46], "rojo")
	_q(l, "etiqueta", "cuerpo", Vector3(0.238, 0.04, -0.04), NULO, "caja", [0.02, 0.22, 0.4], "esmalte_b")
	_q(l, "vence", "etiqueta", Vector3(0.012, 0.02, 0), NULO, "caja", [0.01, 0.05, 0.28], "negro_h")
	_q(l, "banda", "cuerpo", Vector3(0, 0, -0.24), NULO, "cono", [0.248, 0.248, 0.07, 20], "negro_h", NULO, Vector3(90, 0, 0))
	_q(l, "cuello", "hombros", Vector3(0, 0.06, -0.18), Vector3(-16, 0, 0), "cono", [0.12, 0.1, 0.26, 14], "bronce", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.26), Vector3(8, 0, 0), "cono", [0.1, 0.085, 0.24, 14], "bronce", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "manija", "cabeza", Vector3(0, 0.1, -0.06), Vector3(6, 0, 0), "caja", [0.06, 0.04, 0.34], "cromo", Vector3(0, 0, 0.06))
	_q(l, "gatillo", "cabeza", Vector3(0, 0.19, -0.04), Vector3(14, 0, 0), "caja", [0.05, 0.03, 0.32], "rojo", Vector3(0, 0, 0.06))
	_q(l, "resorte", "cabeza", Vector3(0, 0.14, 0.1), NULO, "cono", [0.02, 0.02, 0.12, 8], "cromo")
	_q(l, "seguro", "cabeza", Vector3(0.06, 0.13, -0.12), Vector3(0, 0, 20), "toro", [0.03, 0.045], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "reloj", "cabeza", Vector3(-0.1, 0.02, -0.04), Vector3(0, 0, 90), "cono", [0.05, 0.05, 0.03, 14], "esmalte_b")
	_q(l, "trompa", "cabeza", Vector3(0, -0.02, -0.2), Vector3(-14, 0, 0), "cono", [0.075, 0.055, 0.34, 12], "goma", Vector3(0, 0, -0.15), Vector3(-90, 0, 0))
	_q(l, "trompa_b", "trompa", Vector3(0, 0, -0.31), Vector3(-10, 0, 0), "cono", [0.055, 0.1, 0.32, 14], "goma", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "fauce", "trompa_b", Vector3(0, 0, -0.3), NULO, "cono", [0.085, 0.085, 0.01, 14], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "lengua", "trompa_b", Vector3(0, 0, -0.3), Vector3(8, 0, 0), "cono", [0.012, 0.018, 0.36, 8], "espuma", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.09, 0.05, -0.12), 0.03, "ojo", false)
	_q(l, "oreja_*", "cabeza", Vector3(0.08, 0.09, 0.04), Vector3(0, 0, -24), "esfera", [0.045, 0.08], "rojo_v")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.18, -0.1, -0.4), Vector3(6, 0, 6), 0.32, 0.09, 0.07, "rojo_v")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.31, 0), Vector3(-6, 0, -6), 0.28, 0.06, 0.055, "negro_h")
	_tramo(l, "pata_*1", "cuerpo", Vector3(0.18, -0.1, 0.42), Vector3(-8, 0, 6), 0.32, 0.1, 0.07, "rojo_v")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.31, 0), Vector3(8, 0, -6), 0.28, 0.06, 0.055, "negro_h")
	for k in 3:
		_q(l, "garra_*%d" % k, "cana_*0", Vector3(-0.04 + 0.04 * k, -0.18, -0.05), Vector3(-30, 0, 0), "cono", [0.022, 0.002, 0.16, 6], "cromo", Vector3(0, -0.04, -0.04), Vector3(200, 0, 0))
	for k in 6:
		_q(l, "cola_%d" % k, "cadera", Vector3(-0.1 + 0.04 * k, 0.06, 0.16), Vector3((30 - 5 * (k % 3)), -18 + 7 * k, 0), "cono", [0.05, 0.012, 0.6, 8], ["espuma","vapor"][k%2], Vector3(0, 0, 0.28), Vector3(90, 0, 0))


## Trescientas hermanas en cajones. Escucharon la fiesta de lejos y creyeron que ya había empezado.
static func _canita(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, -0.05), NULO, "cono", [0.09, 0.09, 0.5, 14], "papel_r", NULO, Vector3(-90, 0, 0))
	for k in 4:
		_q(l, "banda_%d" % k, "cuerpo", Vector3(0, 0, -0.18 + 0.12 * k), Vector3(0, 0, 30), "cono", [0.094, 0.094, 0.04, 14], ["oro","papel_a","oro","papel_v"][k], NULO, Vector3(-90, 0, 0))
	_q(l, "punta", "cuerpo", Vector3(0, 0, -0.25), NULO, "cono", [0.115, 0.004, 0.24, 14], "papel_a", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_ojo(l, "punta", Vector3(0.06, 0.03, -0.06), 0.026, "ojo", false)
	_q(l, "sonrisa", "punta", Vector3(0, -0.05, -0.08), NULO, "caja", [0.07, 0.015, 0.05], "hueco")
	_q(l, "vara", "cuerpo", Vector3(0, -0.1, 0.2), NULO, "cono", [0.014, 0.014, 1.2, 6], "madera", Vector3(0, 0, 0.28), Vector3(90, 0, 0))
	_q(l, "mecha", "cuerpo", Vector3(0, -0.02, 0.25), Vector3(20, 0, 0), "cono", [0.012, 0.01, 0.18, 6], "soga", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "chispa", "mecha", Vector3(0, 0, 0.18), NULO, "esfera", [0.05], "brasa")
	for k in 4:
		_q(l, "estela_%d" % k, "cuerpo", Vector3(0.03 * sin(k * 1.57), 0.03 * cos(k * 1.57), 0.26), Vector3(8 * cos(k * 1.57), 8 * sin(k * 1.57), 0), "cono", [0.045, 0.0, 0.34 + 0.08 * (k % 2), 8], ["llama","fuego"][k%2], Vector3(0, 0, 0.17), Vector3(90, 0, 0))
	for k in 2:
		_q(l, "ala_*%d" % k, "cuerpo", Vector3(0.08, 0.04 - 0.05 * k, 0.0 + 0.1 * k), Vector3(0, -10, (24 if k == 0 else -18)), "prisma", [0.2, 0.34, 0.012], ["papel_v","papel_c"][k], Vector3(0.16, 0, 0.02), Vector3(0, 0, -90))
		_q(l, "fleco_*%d" % k, "ala_*%d" % k, Vector3(0.2, 0, 0.08), Vector3(0, -20, 0), "caja", [0.14, 0.01, 0.03], ["papel_a","papel_r"][k])
	_q(l, "colita", "vara", Vector3(0, 0, 0.86), Vector3(10, 0, 0), "caja", [0.06, 0.01, 0.2], "papel_a", Vector3(0, 0, 0.09))
	_q(l, "colitb", "colita", Vector3(0, 0, 0.18), Vector3(10, 0, 0), "caja", [0.06, 0.01, 0.2], "papel_r", Vector3(0, 0, 0.09))


## La última casa. Cuarenta y un años ardiendo sin quemarse, porque nadie escribió que se podía apagar.
static func _casa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.55, 0.1), NULO, "caja", [1.9, 1.5, 1.7], "revoque_q")
	_q(l, "zocalo", "cuerpo", Vector3(0, -0.72, 0), NULO, "caja", [2.02, 0.2, 1.82], "ladrillo")
	for k in 2:
		_q(l, "esquina_*%d" % k, "cuerpo", Vector3(0.96, 0, -0.84 + 1.68 * k), NULO, "caja", [0.14, 1.5, 0.14], "madera_q")
	_q(l, "techo", "cuerpo", Vector3(0, 0.75, 0), NULO, "prisma", [2.3, 0.95, 2.1], "teja_q", Vector3(0, 0.47, 0))
	for k in 5:
		_q(l, "viga_*%d" % k, "techo", Vector3(0.62, 0.42, -0.88 + 0.44 * k), Vector3(0, 0, 39.5), "caja", [1.5, 0.07, 0.08], "madera_q")
		_q(l, "costillar_%d" % k, "techo", Vector3(0, 0.98, -0.88 + 0.44 * k), NULO, "caja", [0.12, 0.08, 0.1], "madera_q")
	_q(l, "puerta", "cuerpo", Vector3(-0.02, -0.32, -0.86), NULO, "caja", [0.52, 0.86, 0.08], "madera_q")
	_q(l, "picaporte", "puerta", Vector3(0.19, 0, -0.06), NULO, "esfera", [0.04], "bronce")
	_q(l, "boca", "cuerpo", Vector3(0, -0.3, -0.83), NULO, "caja", [0.62, 0.94, 0.04], "brasa")
	for k in 5:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.24 + 0.12 * k, 0.42, -0.08), NULO, "prisma", [0.1, 0.2, 0.05], "madera_q", NULO, Vector3(180, 0, 0))
	_q(l, "ventana_*", "cuerpo", Vector3(0.6, 0.2, -0.86), NULO, "caja", [0.44, 0.44, 0.05], "madera_q")
	_q(l, "pupila_*", "ventana_*", Vector3(0, 0, -0.02), NULO, "caja", [0.34, 0.34, 0.05], "brasa")
	_q(l, "cruz_*", "pupila_*", Vector3(0, 0, -0.03), NULO, "caja", [0.04, 0.36, 0.03], "madera_q")
	_q(l, "cruzb_*", "pupila_*", Vector3(0, 0, -0.03), NULO, "caja", [0.36, 0.04, 0.03], "madera_q")
	_q(l, "postigo_*", "ventana_*", Vector3(0.24, 0, -0.02), Vector3(0, -30, 0), "caja", [0.24, 0.46, 0.03], "verde_v", Vector3(0.12, 0, 0))
	_q(l, "cejon_*", "ventana_*", Vector3(0, 0.29, -0.04), Vector3(0, 0, -14), "caja", [0.56, 0.08, 0.1], "madera_q")
	_q(l, "chimenea", "techo", Vector3(0.5, 0.5, 0.34), NULO, "caja", [0.34, 0.8, 0.34], "ladrillo", Vector3(0, 0.2, 0))
	_q(l, "remate", "chimenea", Vector3(0, 0.62, 0), NULO, "caja", [0.44, 0.08, 0.44], "ladrillo")
	_q(l, "humo_0", "chimenea", Vector3(0, 0.66, 0), NULO, "cono", [0.14, 0.24, 0.4, 10], "vapor", Vector3(0, 0.18, 0))
	_q(l, "humo_1", "humo_0", Vector3(0.04, 0.4, 0.04), NULO, "cono", [0.22, 0.06, 0.5, 10], "vapor", Vector3(0, 0.22, 0))
	for k in 6:
		_q(l, "llama_%d" % k, "techo", Vector3(-0.8 + 0.32 * k, 0.4 + 0.36 * (1 - absf(k - 2.5)/2.5), -0.3 + 0.5 * (k % 2)), NULO, "cono", [0.2, 0.0, 0.7 + 0.22 * (k % 3), 8], ["llama","fuego","fuego"][k%3], Vector3(0, 0.3, 0))
		_q(l, "lengua_%d" % k, "cuerpo", Vector3(-0.8 + 0.32 * k, -0.7, -0.9), NULO, "cono", [0.09, 0.0, 0.3 + 0.1 * (k % 2), 8], ["fuego","llama"][k%2], Vector3(0, 0.14, 0))
	for k in 3:
		_q(l, "brazo_*%d" % k, "cuerpo" if k == 0 else "brazo_*%d" % (k - 1), Vector3(0.98, 0.1, -0.3) if k == 0 else Vector3(0, -0.5, 0), Vector3((24 if k == 0 else 14), 0, (38 if k == 0 else -14)), "cono", [0.09 - 0.012 * k, 0.11 - 0.012 * k, 0.54, 8], "madera_q", Vector3(0, -0.25, 0))
		_q(l, "nudo_*%d" % k, "brazo_*%d" % k, NULO, NULO, "esfera", [0.12 - 0.012 * k], "ladrillo")
	for k in 3:
		_q(l, "garra_*%d" % k, "brazo_*2", Vector3(-0.07 + 0.07 * k, -0.5, 0), Vector3(16, 0, -12 + 12 * k), "cono", [0.012, 0.04, 0.3, 6], "hierro", Vector3(0, -0.13, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.7, -0.76, -0.55 + 1.15 * k), Vector3(0, 0, 6), 0.44, 0.2, 0.16, "ladrillo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.42, 0), Vector3(0, 0, -6), 0.38, 0.17, 0.21, "ladrillo")
	_q(l, "farol", "cuerpo", Vector3(0.36, 0.12, -0.92), NULO, "caja", [0.1, 0.16, 0.1], "bronce")
	_q(l, "buzon", "cuerpo", Vector3(-0.62, -0.36, -0.9), NULO, "caja", [0.26, 0.18, 0.12], "rojo_v")
	Salon._corona(l, "techo", Vector3(0, 1.5, 0), 0.3)


# --- Movimientos ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"autobomba_desbocada": # trota sobre las cuatro ruedas, con la campana dándole a cada bache
			return {
				"idle": [1.1, _onda("cola_%d", 4, Vector3(6, 0, 8), 0.12) + [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 3], ["campana", Vector3(14, 0, 6), 0.1, 2], ["badajo", Vector3(20, 0, 0), 0.2, 2], ["mandibula", Vector3(8, 0, 0), 0.3, 1], ["escalera", Vector3(1.5, 0, 0), 0.4, 3]]],
				"walk": [0.8, _pasos(2, Vector3(18, 0, 0)) + _onda("cola_%d", 4, Vector3(8, 0, 12), 0.12) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuerpo", Vector3(2, 0, 2), 0.1, 1], ["campana", Vector3(26, 0, 12), 0.1, 2], ["badajo", Vector3(30, 0, 0), 0.25, 2], ["mandibula", Vector3(10, 0, 0), 0.2, 2], ["escalera", Vector3(3, 0, 0), 0.3, 2]]],
				"run": [0.42, _pasos(2, Vector3(30, 0, 0)) + _onda("cola_%d", 4, Vector3(12, 0, 20), 0.1) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cuerpo", Vector3(5, 0, 4), 0.1, 1], ["campana", Vector3(44, 0, 20), 0.1, 2], ["badajo", Vector3(40, 0, 0), 0.2, 2], ["mandibula", Vector3(16, 0, 0), 0.2, 2], ["escalera", Vector3(6, 0, 0), 0.3, 2]]],
			}
		&"manguera_suelta": # el rollo se desenrosca y se vuelve a enroscar, y la punta no se queda quieta ni para mirar
			return {
				"idle": [1.9, _onda("cuello_%d", 7, Vector3(5, 0, 12), 0.09) + _onda("cola_%d", 3, Vector3(0, 0, 10), 0.15) + [["vuelta_1", Vector3(0, 14, 3), 0.1, 1], ["vuelta_0", Vector3(0, -10, 0), 0.2, 1], ["cuerpo", Vector3(0, 6, 0), 0.3, 1], ["cabeza", Vector3(10, 14, 0), 0.4, 2]]],
				"walk": [0.95, _onda("cuello_%d", 7, Vector3(8, 0, 16), 0.11) + _onda("cola_%d", 3, Vector3(0, 0, 24), 0.15) + [["cuerpo", Vector3(0, 16, 4), 0.0, 1], ["vuelta_1", Vector3(0, -22, 5), 0.1, 1], ["vuelta_0", Vector3(0, 18, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cabeza", Vector3(14, 0, 0), 0.3, 2]]],
				"run": [0.5, _onda("cuello_%d", 7, Vector3(9, 0, 24), 0.1) + _onda("cola_%d", 3, Vector3(0, 0, 40), 0.12) + [["cuerpo", Vector3(8, 24, 8), 0.0, 1], ["vuelta_1", Vector3(0, -34, 8), 0.1, 1], ["vuelta_0", Vector3(0, 26, 4), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cabeza", Vector3(20, 0, 0), 0.3, 2]]],
			}
		&"hidrante_guardian": # paso corto, pecho afuera, y las tapas de los costados le tiemblan de la presión
			return {
				"idle": [2.2, Salon._par("tapon_*", Vector3(0, 10, 0), 0.1, 1) + Salon._par("cadena_*", Vector3(16, 0, 0), 0.4, 2) + [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1], ["cupula", Vector3(5, 8, 0), 0.2, 1], ["quijada", Vector3(7, 0, 0), 0.3, 2], ["rabo", Vector3(0, 0, 18), 0.2, 4], ["panza", "e", 0.05, 0.0, 1]]],
				"walk": [0.85, _pasos(2, Vector3(22, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + Salon._par("cadena_*", Vector3(26, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuerpo", Vector3(0, 4, 4), 0.0, 1], ["cupula", Vector3(-6, 0, -5), 0.2, 2], ["rabo", Vector3(0, 0, 26), 0.2, 3], ["collar", Vector3(0, 0, 5), 0.1, 1]]],
				"run": [0.45, _pasos(2, Vector3(40, 0, 0)) + Salon._canas(2, Vector3(-34, 0, 0)) + Salon._par("cadena_*", Vector3(40, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(7, 0, 4), 0.1, 1], ["cupula", Vector3(-12, 0, 0), 0.2, 2], ["quijada", Vector3(12, 0, 0), 0.3, 2], ["rabo", Vector3(14, 0, 0), 0.2, 1]]],
			}
		&"casco_ermitano": # de costado, apurado, con el casco que le baila porque le queda grande
			return {
				"idle": [2.4, Salon._par("tallo_*", Vector3(12, 0, 10), 0.0, 2) + Salon._par("dedo_*", Vector3(14, 0, 0), 0.2, 3) + Salon._par("dedob_*", Vector3(-10, 0, 0), 0.2, 3) + Salon._par("boca_*", Vector3(0, 0, 14), 0.0, 5) + Salon._fila("pata_*", 3, Vector3(0, 3, 2), 0.2) + [["casco", Vector3(2, 4, 3), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1]]],
				"walk": [0.6, Salon._fila("pata_*", 3, Vector3(0, 16, 8), 0.33) + Salon._fila("cana_*", 3, Vector3(0, 0, 12), 0.33) + Salon._par("tallo_*", Vector3(-10, 0, 0), 0.2, 2) + Salon._par("brazo_*", Vector3(6, 0, 6), 0.1, 1) + Salon._par("bigote_*0", Vector3(10, 14, 0), 0.2, 1) + [["cuerpo", "p", Vector3(0.05, 0.03, 0), 0.0, 2], ["casco", Vector3(4, 8, 6), 0.15, 1]]],
				"run": [0.32, Salon._fila("pata_*", 3, Vector3(0, 26, 14), 0.33) + Salon._fila("cana_*", 3, Vector3(0, 0, 18), 0.33) + Salon._par("tallo_*", Vector3(-24, 0, 0), 0.2, 2) + Salon._par("brazo_*", Vector3(14, 0, 10), 0.1, 1) + [["cuerpo", "p", Vector3(0.1, 0.06, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 6), 0.1, 1], ["casco", Vector3(8, 12, 10), 0.15, 1]]],
			}
		&"cadena_baldes": # el primero camina y los otros cuatro le copian el paso con un tiempo de atraso
			return {
				"idle": [2.6, _onda("eslabon_%d", 4, Vector3(0, 8, 0), 0.15) + Salon._par("brazo_*", Vector3(14, 0, 8), 0.1, 1) + _onda("balde_%d", 4, Vector3(0, 0, 5), 0.15) + [["cuerpo", Vector3(0, 10, 4), 0.0, 1], ["asa_0", Vector3(20, 0, 0), 0.2, 1]]],
				"walk": [0.9, _onda("eslabon_%d", 4, Vector3(0, 14, 0), 0.18) + _pasos(4, Vector3(16, 0, 0)) + Salon._par("pie_*", Vector3(20, 0, 0), 0.0, 1) + _onda("balde_%d", 4, Vector3(0, 0, 7), 0.18) + Salon._par("brazo_*", Vector3(20, 0, 0), 0.1, 1) + [["cuerpo", Vector3(0, 0, 8), 0.0, 1], ["asa_0", Vector3(30, 0, 0), 0.2, 2]]],
				"run": [0.48, _onda("eslabon_%d", 4, Vector3(6, 22, 0), 0.18) + _pasos(4, Vector3(30, 0, 0)) + Salon._par("pie_*", Vector3(36, 0, 0), 0.0, 1) + _onda("balde_%d", 4, Vector3(0, 0, 12), 0.18) + Salon._par("brazo_*", Vector3(36, 0, 0), 0.1, 1) + [["cuerpo", Vector3(-8, 0, 12), 0.0, 1], ["asa_0", Vector3(50, 0, 0), 0.2, 2]]],
			}
		&"plancha_brasas": # se desliza en puntas de garra y cada tanto levanta la tapa para tomar aire
			return {
				"idle": [2.3, [["tapa", Vector3(6, 0, 0), 0.0, 1], ["gallo_c", Vector3(0, 20, 0), 0.2, 2], ["fauce", "e", 0.2, 0.0, 2], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 2], ["cuerpo", Vector3(2, 0, 0), 0.3, 1]]],
				"walk": [0.7, _pasos(2, Vector3(20, 0, 0)) + Salon._canas(2, Vector3(-18, 0, 0)) + [["cuerpo", Vector3(-3, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["tapa", Vector3(8, 0, 0), 0.2, 2], ["gallo", Vector3(10, 0, 0), 0.1, 2], ["gallo_c", Vector3(0, 0, 14), 0.3, 1]]],
				"run": [0.38, _pasos(2, Vector3(38, 0, 0)) + Salon._canas(2, Vector3(-30, 0, 0)) + [["cuerpo", Vector3(-8, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["tapa", Vector3(18, 0, 0), 0.2, 2], ["gallo", Vector3(20, 0, 0), 0.1, 2]]],
			}
		&"pava_silbadora": # camina como gallina con la tapa saltándole a cada paso
			return {
				"idle": [2.1, Salon._par("ala_*", Vector3(0, 0, 6), 0.1, 1) + [["cuello", Vector3(8, 0, 6), 0.0, 1], ["cabeza", Vector3(10, 16, 0), 0.2, 2], ["tapa", "p", Vector3(0, 0.015, 0), 0.0, 6], ["cola_1", Vector3(8, 0, 0), 0.3, 1], ["vapor", "e", 0.4, 0.0, 2], ["cuerpo", Vector3(2, 0, 0), 0.2, 1]]],
				"walk": [0.75, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + [["cuello", Vector3(-14, 0, 0), 0.0, 2], ["cabeza", Vector3(14, 0, 0), 0.1, 2], ["tapa", "p", Vector3(0, 0.03, 0), 0.2, 2], ["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["cola_1", Vector3(10, 0, 0), 0.2, 2], ["asa", Vector3(4, 0, 0), 0.1, 2]]],
				"run": [0.4, _pasos(1, Vector3(52, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 26), 0.1, 2) + [["cuello", Vector3(-24, 0, 0), 0.0, 2], ["cabeza", Vector3(20, 0, 0), 0.1, 2], ["tapa", "p", Vector3(0, 0.07, 0), 0.2, 2], ["cuerpo", Vector3(-6, 0, 8), 0.0, 1], ["cola_1", Vector3(16, 0, 0), 0.2, 2]]],
			}
		&"brasero_zancudo": # zancadas largas y calladas, con la bandeja siempre derecha para que no se le caiga una brasa
			return {
				"idle": [3.0, [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1], ["cuerpo", Vector3(1, 3, 1), 0.2, 1], ["badila", Vector3(0, 0, 6), 0.1, 1], ["tenaza", Vector3(0, 0, 6), 0.3, 1], ["llama_0", "e", 0.3, 0.0, 3], ["llama_1", "e", 0.3, 0.3, 3], ["llama_2", "e", 0.3, 0.6, 3], ["brasas", "e", 0.04, 0.0, 2]]],
				"walk": [1.35, _pasos(2, Vector3(18, 0, 0)) + Salon._canas(2, Vector3(-20, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuerpo", Vector3(2, 0, 2), 0.1, 1], ["badila", Vector3(14, 0, 4), 0.2, 1], ["tenaza", Vector3(-14, 0, 4), 0.2, 1], ["llama_0", "e", 0.4, 0.0, 3], ["llama_3", "e", 0.4, 0.4, 3]]],
				"run": [0.7, _pasos(2, Vector3(34, 0, 0)) + Salon._canas(2, Vector3(-34, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(-6, 0, 3), 0.1, 1], ["badila", Vector3(30, 0, 8), 0.2, 1], ["tenaza", Vector3(-30, 0, 8), 0.2, 1], ["llama_0", "e", 0.7, 0.0, 3], ["llama_2", "e", 0.7, 0.4, 3]]],
			}
		&"palmatoria_insomne": # da pasitos en puntas y a cada rato se mira la llama para ver si sigue ahí
			return {
				"idle": [2.8, Salon._par("brazo_*", Vector3(8, 0, 6), 0.1, 1) + Salon._par("ojera_*", Vector3(0, 0, 6), 0.2, 1) + [["vela", Vector3(2, 0, 4), 0.0, 1], ["vela_b", Vector3(6, 10, 0), 0.2, 1], ["llama_v", "e", 0.25, 0.0, 4], ["antebrazo_d", Vector3(16, 0, 0), 0.3, 1], ["mecha", Vector3(0, 0, 12), 0.1, 3]]],
				"walk": [0.85, Salon._fila("pata_*", 3, Vector3(14, 0, 8), 0.33) + Salon._par("brazo_*", Vector3(14, 0, 0), 0.1, 1) + [["cuerpo", Vector3(0, 8, 3), 0.0, 1], ["vela", Vector3(5, 0, 6), 0.1, 1], ["vela_b", Vector3(5, 0, 6), 0.25, 1], ["mecha", Vector3(20, 0, 10), 0.3, 2], ["llama_v", "e", 0.35, 0.0, 3]]],
				"run": [0.45, Salon._fila("pata_*", 3, Vector3(26, 0, 12), 0.33) + Salon._par("brazo_*", Vector3(34, 0, 0), 0.1, 1) + [["cuerpo", Vector3(0, 12, 5), 0.0, 1], ["vela", Vector3(-9, 0, 9), 0.1, 1], ["vela_b", Vector3(-8, 0, 9), 0.25, 1], ["mecha", Vector3(40, 0, 0), 0.3, 1], ["llama_v", "e", 0.6, 0.0, 3], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
		&"toscano_olvidado": # se arquea y se estira, y va dejando el piso tiznado
			return {
				"idle": [2.6, _onda("anillo_%d", 5, Vector3(6, 0, 3), 0.12) + Salon._par("antena_*", Vector3(10, 0, 8), 0.2, 2) + Salon._par("quijada_*", Vector3(0, 0, 12), 0.1, 3) + [["brasa_c", "e", 0.08, 0.0, 2], ["humo_i", "e", 0.5, 0.0, 1], ["humo_d", "e", 0.5, 0.5, 1]]],
				"walk": [1.05, _onda("anillo_%d", 5, Vector3(14, 0, 3), 0.18) + _pasos(5, Vector3(0, 14, 0)) + Salon._par("antena_*", Vector3(16, 0, 10), 0.3, 1) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 1], ["cuerpo", Vector3(8, 0, 0), 0.1, 1], ["brasa_c", "e", 0.12, 0.0, 2]]],
				"run": [0.55, _onda("anillo_%d", 5, Vector3(20, 0, 4), 0.18) + _pasos(5, Vector3(0, 24, 0)) + Salon._par("antena_*", Vector3(30, 0, 14), 0.3, 1) + [["cuerpo", "p", Vector3(0, 0.11, 0), 0.0, 1], ["cuerpo", Vector3(14, 0, 0), 0.1, 1], ["brasa_c", "e", 0.2, 0.0, 2]]],
			}
		&"fosforera_rapida": # corretea en cuatro palitos y suena por dentro como una maraca
			return {
				"idle": [1.5, Salon._fila("brazo_*", 2, Vector3(10, 0, 8), 0.2) + Salon._fila("mano_*", 2, Vector3(8, 0, 10), 0.3) + Salon._par("ceja_*", Vector3(0, 0, 10), 0.1, 1) + [["cajon", Vector3(0, 0, 2), 0.0, 2], ["cajon", "p", Vector3(0, 0.02, 0), 0.0, 2], ["cabeza_f_2", "e", 0.2, 0.0, 3], ["cuerpo", Vector3(0, 5, 0), 0.2, 1]]],
				"walk": [0.5, _pasos(2, Vector3(30, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + Salon._fila("brazo_*", 2, Vector3(26, 0, 0), 0.3) + [["cuerpo", Vector3(0, 8, 6), 0.0, 1], ["cajon", "p", Vector3(0, 0.04, 0), 0.0, 2], ["fosforo_0", Vector3(0, 0, 8), 0.1, 2], ["fosforo_4", Vector3(0, 0, 8), 0.3, 2]]],
				"run": [0.26, _pasos(2, Vector3(54, 0, 0)) + Salon._canas(2, Vector3(-40, 0, 0)) + Salon._fila("brazo_*", 2, Vector3(50, 0, 0), 0.3) + [["cuerpo", Vector3(-12, 10, 9), 0.0, 1], ["cajon", "p", Vector3(0, 0.08, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["fosforo_0", Vector3(0, 0, 16), 0.1, 2], ["fosforo_4", Vector3(0, 0, 16), 0.3, 2]]],
			}
		&"sirena_manivela": # da vueltas mientras avanza, renga en tres patas, con la manija que gira y gira
			return {
				"idle": [2.0, [["manivela", Vector3(0, 30, 0), 0.0, 1], ["rotor", Vector3(0, 0, 24), 0.1, 2], ["bocina", Vector3(0, 0, 3), 0.2, 1], ["cuello", Vector3(0, 16, 0), 0.1, 1], ["cartel", Vector3(14, 0, 6), 0.2, 2], ["cuerpo", Vector3(5, 0, 0), 0.3, 1]]],
				"walk": [0.9, _onda("pata_%d", 3, Vector3(16, 0, 10), 0.33) + _onda("cana_%d", 3, Vector3(-12, 0, -8), 0.33) + [["cuello", Vector3(0, 14, 0), 0.0, 1], ["cuerpo", Vector3(6, 0, 5), 0.1, 1], ["manivela", Vector3(0, 90, 0), 0.0, 1], ["rotor", Vector3(0, 0, 60), 0.0, 2], ["cartel", Vector3(26, 0, 0), 0.2, 2], ["cuello", "p", Vector3(0, 0.04, 0), 0.0, 3]]],
				"run": [0.48, _onda("pata_%d", 3, Vector3(30, 0, 14), 0.33) + _onda("cana_%d", 3, Vector3(-24, 0, -12), 0.33) + [["cuello", Vector3(0, 24, 0), 0.0, 1], ["cuerpo", Vector3(10, 0, 8), 0.1, 1], ["manivela", Vector3(0, 170, 0), 0.0, 1], ["rotor", Vector3(0, 0, 150), 0.0, 2], ["cartel", Vector3(44, 0, 0), 0.2, 2], ["cuello", "p", Vector3(0, 0.09, 0), 0.0, 3]]],
			}
		&"pajaro_hacha": # aletea pesado, con el filo que le tira la cabeza para abajo
			return {
				"idle": [1.2, Salon._par("ala_*0", Vector3(0, 0, 34), 0.0, 1) + Salon._par("ala_*1", Vector3(0, 0, 22), 0.12, 1) + Salon._par("ala_*2", Vector3(0, 0, 18), 0.22, 1) + _onda("cola_%d", 3, Vector3(8, 6, 0), 0.1) + Salon._par("muslo_*", Vector3(10, 0, 0), 0.3, 1) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.3, 1], ["cuello", Vector3(8, 0, 0), 0.2, 1]]],
				"walk": [0.85, Salon._par("ala_*0", Vector3(0, 0, 42), 0.0, 1) + Salon._par("ala_*1", Vector3(0, 0, 28), 0.12, 1) + Salon._par("ala_*2", Vector3(0, 0, 22), 0.22, 1) + _onda("cola_%d", 3, Vector3(12, 0, 0), 0.1) + [["cuerpo", "p", Vector3(0, 0.13, 0), 0.3, 1], ["cuerpo", Vector3(-4, 0, 5), 0.1, 1], ["cuello", Vector3(10, 0, 0), 0.2, 1]]],
				"run": [0.5, Salon._par("ala_*0", Vector3(0, 0, 54), 0.0, 1) + Salon._par("ala_*1", Vector3(0, 0, 34), 0.12, 1) + Salon._par("ala_*2", Vector3(0, 0, 28), 0.22, 1) + Salon._par("muslo_*", Vector3(-30, 0, 0), 0.1, 1) + _onda("cola_%d", 3, Vector3(16, 0, 0), 0.1) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.3, 1], ["cuerpo", Vector3(-12, 0, 8), 0.1, 1], ["cuello", Vector3(-8, 0, 0), 0.2, 1]]],
			}
		&"dalmata_hollin": # trote liviano de perro contento, hasta que frena y se acuerda
			return {
				"idle": [1.9, Salon._par("oreja_*", Vector3(0, 0, 10), 0.2, 2) + [["cabeza", Vector3(8, 12, 6), 0.0, 1], ["cola_0", Vector3(0, 0, 34), 0.0, 3], ["cola_2", Vector3(0, 0, 16), 0.1, 3], ["quijada", Vector3(-8, 0, 0), 0.1, 4], ["cencerro", Vector3(12, 0, 0), 0.3, 2], ["cuerpo", Vector3(1, 0, 0), 0.2, 1], ["pecho", "e", 0.03, 0.0, 2]]],
				"walk": [0.7, _pasos(2, Vector3(26, 0, 0)) + Salon._canas(2, Vector3(-30, 0, 0)) + Salon._par("oreja_*", Vector3(14, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cuello", Vector3(-8, 0, 0), 0.2, 2], ["cola_0", Vector3(0, 0, 26), 0.0, 2], ["cencerro", Vector3(24, 0, 10), 0.2, 2]]],
				"run": [0.36, Salon._par("pata_*0", Vector3(50, 0, 0), 0.0, 1, 0.1) + Salon._par("pata_*1", Vector3(54, 0, 0), 0.5, 1, 0.1) + Salon._par("cana_*0", Vector3(-54, 0, 0), 0.25, 1, 0.1) + Salon._par("cana_*1", Vector3(-40, 0, 0), 0.75, 1, 0.1) + Salon._par("oreja_*", Vector3(44, 0, 0), 0.2, 1) + [["cuerpo", Vector3(12, 0, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.1, 1], ["cuello", Vector3(-14, 0, 0), 0.2, 1], ["cola_0", Vector3(-30, 0, 0), 0.3, 1], ["cencerro", Vector3(50, 0, 0), 0.2, 2]]],
			}
		&"caldera_rinoceronte": # cada pata cae cuando la anterior ya se arrepintió
			return {
				"idle": [3.2, Salon._par("oreja_*", Vector3(0, 0, 12), 0.1, 3) + [["cuerpo", "e", 0.018, 0.0, 1], ["puerta", Vector3(0, 6, 0), 0.2, 2], ["cabeza", Vector3(5, 6, 0), 0.2, 1], ["humo", "e", 0.4, 0.0, 2], ["quijada", Vector3(6, 0, 0), 0.4, 1], ["rabo", Vector3(0, 0, 20), 0.2, 2], ["visor", "e", 0.12, 0.0, 3]]],
				"walk": [1.3, _pasos(2, Vector3(16, 0, 0)) + Salon._canas(2, Vector3(-14, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuerpo", Vector3(0, 2, 3), 0.0, 1], ["cabeza", Vector3(-5, 0, 0), 0.2, 2], ["rabo", Vector3(0, 0, 18), 0.1, 1], ["humo", "e", 0.7, 0.0, 2], ["puerta", Vector3(0, 8, 0), 0.3, 2]]],
				"run": [0.6, _pasos(2, Vector3(34, 0, 0)) + Salon._canas(2, Vector3(-28, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(4, 0, 3), 0.0, 1], ["cabeza", Vector3(-14, 0, 0), 0.2, 2], ["rabo", Vector3(30, 0, 10), 0.1, 1], ["humo", "e", 1.4, 0.0, 2], ["puerta", Vector3(0, 18, 0), 0.3, 2]]],
			}
		&"cortina_encendida": # flota como si todavía hubiera viento, un paño atrás del otro
			return {
				"idle": [2.4, _onda("pano_%d", 5, Vector3(9, 0, 3), 0.15) + _onda("medio_%d", 5, Vector3(12, 0, 0), 0.15) + _onda("borde_%d", 5, Vector3(16, 0, 4), 0.15) + _onda("fleco_%d", 6, Vector3(14, 0, 0), 0.1) + [["cuerpo", Vector3(0, 5, 2), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.2, 1], ["fuego_1", "e", 0.4, 0.0, 3], ["fuego_3", "e", 0.4, 0.4, 3]]],
				"walk": [1.15, _onda("pano_%d", 5, Vector3(16, 0, 4), 0.18) + _onda("medio_%d", 5, Vector3(20, 0, 0), 0.18) + _onda("borde_%d", 5, Vector3(26, 0, 6), 0.18) + _onda("fleco_%d", 6, Vector3(20, 0, 0), 0.1) + [["cuerpo", Vector3(0, 12, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.2, 1], ["fuego_0", "e", 0.5, 0.0, 3], ["fuego_4", "e", 0.5, 0.4, 3]]],
				"run": [0.6, _onda("pano_%d", 5, Vector3(26, 0, 5), 0.18) + _onda("medio_%d", 5, Vector3(28, 0, 0), 0.18) + _onda("borde_%d", 5, Vector3(34, 0, 8), 0.18) + _onda("fleco_%d", 6, Vector3(30, 0, 0), 0.1) + [["cuerpo", Vector3(-10, 18, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.2, 1], ["fuego_0", "e", 0.8, 0.0, 3], ["fuego_2", "e", 0.8, 0.4, 3]]],
			}
		&"olla_rebalsada": # chapotea sobre seis chorros de leche, y la tapa va marcando el hervor
			return {
				"idle": [1.8, [["tapa", "p", Vector3(0, 0.03, 0), 0.0, 4], ["tapa", Vector3(0, 0, 5), 0.1, 3], ["burbuja_0", "e", 0.4, 0.0, 2], ["burbuja_2", "e", 0.4, 0.3, 2], ["burbuja_4", "e", 0.4, 0.6, 2], ["cuchara", Vector3(0, 30, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1], ["chorro_1", "e", 0.2, 0.2, 2]]],
				"walk": [0.8, Salon._fila("pata_*", 3, Vector3(18, 0, 6), 0.33) + Salon._fila("cana_*", 3, Vector3(-16, 0, 0), 0.33) + [["cuerpo", Vector3(0, 8, 5), 0.0, 1], ["tapa", "p", Vector3(0, 0.05, 0), 0.0, 3], ["tapa", Vector3(0, 0, 9), 0.1, 2], ["cuchara", Vector3(0, 50, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
				"run": [0.44, Salon._fila("pata_*", 3, Vector3(32, 0, 10), 0.33) + Salon._fila("cana_*", 3, Vector3(-28, 0, 0), 0.33) + [["cuerpo", Vector3(-6, 12, 9), 0.0, 1], ["tapa", "p", Vector3(0, 0.1, 0), 0.0, 3], ["tapa", Vector3(0, 0, 16), 0.1, 2], ["cuchara", Vector3(0, 80, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 2]]],
			}
		&"matafuegos_hormiguero": # camina sobre los nudillos, olfateando brasas, con la cola de espuma barriendo atrás
			return {
				"idle": [2.7, _onda("cola_%d", 6, Vector3(0, 6, 0), 0.1) + Salon._par("oreja_*", Vector3(0, 0, 14), 0.2, 2) + [["trompa", Vector3(8, 12, 0), 0.0, 1], ["trompa_b", Vector3(10, 16, 0), 0.15, 1], ["lengua", "p", Vector3(0, 0, 0.12), 0.2, 3], ["cabeza", Vector3(5, 0, 4), 0.1, 1], ["gatillo", Vector3(6, 0, 0), 0.3, 2]]],
				"walk": [0.95, _pasos(2, Vector3(22, 0, 0)) + Salon._canas(2, Vector3(-22, 0, 0)) + _onda("cola_%d", 6, Vector3(5, 10, 0), 0.08) + [["trompa", Vector3(0, 14, 0), 0.0, 1], ["trompa_b", Vector3(6, 18, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 4), 0.1, 1]]],
				"run": [0.5, _pasos(2, Vector3(38, 0, 0)) + Salon._canas(2, Vector3(-34, 0, 0)) + _onda("cola_%d", 6, Vector3(14, 8, 0), 0.08) + [["trompa", Vector3(10, 8, 0), 0.0, 2], ["trompa_b", Vector3(12, 0, 0), 0.2, 2], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["cuerpo", Vector3(6, 0, 4), 0.1, 1], ["gatillo", Vector3(12, 0, 0), 0.2, 2]]],
			}
		&"canita_voladora": # zigzaguea sobre su propia chispa, sin animarse todavía a explotar
			return {
				"idle": [1.0, Salon._fila("ala_*", 2, Vector3(0, 0, 30), 0.2) + [["cuerpo", Vector3(14, 10, 0), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.08, 0), 0.2, 2], ["chispa", "e", 0.6, 0.0, 4], ["mecha", Vector3(0, 20, 0), 0.1, 3], ["colita", Vector3(16, 20, 0), 0.2, 2], ["colitb", Vector3(16, 20, 0), 0.35, 2], ["estela_0", "e", 0.4, 0.0, 3]]],
				"walk": [0.7, Salon._fila("ala_*", 2, Vector3(0, 0, 40), 0.2) + [["cuerpo", Vector3(10, 22, 14), 0.0, 1], ["cuerpo", "p", Vector3(0.12, 0.08, 0), 0.2, 1], ["chispa", "e", 0.8, 0.0, 4], ["estela_0", "e", 0.6, 0.0, 3], ["estela_2", "e", 0.6, 0.4, 3], ["colita", Vector3(20, 30, 0), 0.2, 2], ["colitb", Vector3(20, 30, 0), 0.35, 2]]],
				"run": [0.36, Salon._fila("ala_*", 2, Vector3(0, 0, 20), 0.2) + [["cuerpo", Vector3(8, 14, 30), 0.0, 1], ["cuerpo", "p", Vector3(0.08, 0.05, 0), 0.2, 1], ["chispa", "e", 1.2, 0.0, 4], ["estela_0", "e", 1.0, 0.0, 3], ["estela_1", "e", 1.0, 0.3, 3], ["estela_2", "e", 1.0, 0.6, 3], ["colita", Vector3(10, 40, 0), 0.2, 2], ["colitb", Vector3(10, 40, 0), 0.35, 2]]],
			}
		&"casa_retama": # cada paso se le corre un poco el techo, y las ventanas siguen al que se mueve
			return {
				"idle": [4.0, Salon._par("postigo_*", Vector3(0, 14, 0), 0.3, 2) + Salon._fila("brazo_*", 3, Vector3(5, 0, 4), 0.12) + [["cuerpo", "e", 0.012, 0.0, 1], ["techo", Vector3(0, 1.5, 0), 0.1, 1], ["puerta", Vector3(0, -10, 0), 0.2, 1], ["pupila_i", "e", 0.08, 0.0, 2], ["pupila_d", "e", 0.08, 0.0, 2], ["llama_0", "e", 0.3, 0.0, 3], ["llama_3", "e", 0.3, 0.4, 3], ["humo_1", Vector3(8, 0, 8), 0.2, 1]]],
				"walk": [1.6, _pasos(2, Vector3(18, 0, 0)) + Salon._canas(2, Vector3(-16, 0, 0)) + Salon._par("postigo_*", Vector3(0, 24, 0), 0.2, 2) + Salon._fila("brazo_*", 3, Vector3(12, 0, 3), 0.12) + Salon._par("cejon_*", Vector3(0, 0, 6), 0.1, 1) + [["cuerpo", Vector3(0, 2, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["techo", Vector3(1, 2, 0), 0.2, 2], ["puerta", Vector3(0, -18, 0), 0.3, 1]]],
				"run": [0.9, _pasos(2, Vector3(30, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + Salon._par("postigo_*", Vector3(0, 40, 0), 0.2, 2) + Salon._fila("brazo_*", 3, Vector3(20, 0, 5), 0.12) + Salon._par("cejon_*", Vector3(0, 0, 10), 0.1, 1) + [["cuerpo", Vector3(-4, 3, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["techo", Vector3(2, 3, 0), 0.2, 2], ["puerta", Vector3(0, -34, 0), 0.3, 1]]],
			}
	return {}

## En segundos reales: el golpe cae justo cuando se llena la marca (0,5 s el de cerca y 1 s el de las marcas que caminan).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"autobomba_desbocada": # clava las ruedas, agacha la trompa y sale con la parrilla por delante
			o["attack_a"] = [1.5 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(-7, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0.3), "mandibula": Vector3(26, 0, 0), "campana": Vector3(-30, 0, 0), "pata_*0": Vector3(-14, 0, 0), "pata_*1": Vector3(-14, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(5, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.5), "mandibula": Vector3(-6, 0, 0), "campana": Vector3(40, 0, 0), "pata_*0": Vector3(22, 0, 0), "pata_*1": Vector3(10, 0, 0)})], [0.72, {"cuerpo": Vector3(-3, 0, 3), "p:cuerpo": Vector3(0, 0, -0.4), "campana": Vector3(-24, 0, 0)}], [1.05, {"cuerpo": Vector3(1, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15), "campana": Vector3(10, 0, 0)}], [1.5 , {}]]]
			o["attack_b"] = [3.92 , [[0.0, {}], [0.35, {"escalera": Vector3(10, 0, 0), "cuerpo": Vector3(0, -14, 0), "p:cuerpo": Vector3(0, -0.05, 0.1), "cola_0": Vector3(20, 0, 0)}], [0.75, {"escalera": Vector3(34, 0, 0), "cuerpo": Vector3(-3, -26, 0), "campana": Vector3(-30, 0, 0)}], [1.0, {"escalera": Vector3(30, 60, 0), "cuerpo": Vector3(0, 20, 3), "campana": Vector3(40, 0, 0), "cola_0": Vector3(-20, 0, 30)}], [1.64, {"escalera": Vector3(26, 190, 0), "cuerpo": Vector3(0, 10, -3), "campana": Vector3(-20, 0, 0)}], [2.27, {"escalera": Vector3(30, 330, 0), "cuerpo": Vector3(0, -20, 2), "campana": Vector3(34, 0, 0)}], [2.71, {"escalera": Vector3(8, 360, 0), "cuerpo": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0.08, -0.1), "mandibula": Vector3(24, 0, 0)}], [3.29, {"escalera": Vector3(0, 360, 0), "cuerpo": Vector3(-2, 0, 0)}], [3.91, {"escalera": Vector3(0, 360, 0)}], [3.92 , {}]]]
		&"manguera_suelta": # se tuerce toda para un costado y vuelve de un chicotazo
			o["attack_a"] = [1.45 , [[0.0, {}], [0.26, {"cuello_0": Vector3(16, 0, -30), "cuello_2": Vector3(0, 0, -28), "cuello_4": Vector3(0, 0, -24), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(0, -24, 0)}], [0.5, {"cuello_0": Vector3(-24, 0, 34), "cuello_2": Vector3(-20, 0, 30), "cuello_4": Vector3(-14, 0, 24), "cabeza": Vector3(16, 0, 0), "cuerpo": Vector3(0, 30, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [0.72, {"cuello_0": Vector3(-20, 0, 44), "cuello_2": Vector3(-16, 0, 36), "cuello_4": Vector3(-8, 0, 30), "cuerpo": Vector3(0, 38, 0)}], [1.05, {"cuello_0": Vector3(6, 0, -10), "cuello_2": Vector3(4, 0, -8), "cuerpo": Vector3(0, -6, 0)}], [1.45 , {}]]]
			o["attack_b"] = [3.79 , [[0.0, {}], [0.4, {"cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(18, 0, 0), "cuello_2": Vector3(-30, 0, 0), "cuello_4": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0), "vuelta_1": Vector3(0, 60, 0)}], [0.8, {"cuello_0": Vector3(26, 0, 14), "cuello_2": Vector3(-44, 0, 0), "cuello_4": Vector3(-40, 0, 0), "cabeza": Vector3(-30, 0, 0), "vuelta_1": Vector3(0, 120, 0), "e:cuerpo": Vector3(0.9, 1.1, 0.9)}], [1.0, {"cuello_0": Vector3(-20, 0, 0), "cuello_2": Vector3(-20, 0, 0), "cuello_4": Vector3(-10, 0, 0), "cabeza": Vector3(10, 0, 0), "vuelta_1": Vector3(0, 180, 0)}], [1.64, {"cuerpo": Vector3(0, 120, 0), "cuello_0": Vector3(-24, 0, 20), "cuello_3": Vector3(-10, 0, 24), "vuelta_1": Vector3(0, 220, 0)}], [2.33, {"cuerpo": Vector3(0, 300, 0), "cuello_0": Vector3(-24, 0, -20), "cuello_3": Vector3(-10, 0, -24), "vuelta_1": Vector3(0, 330, 0)}], [2.71, {"cuerpo": Vector3(0, 360, 0), "cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(20, 0, 0), "vuelta_1": Vector3(0, 360, 0), "e:cuerpo": Vector3(1.12, 0.86, 1.12)}], [3.29, {"cuerpo": Vector3(0, 360, 0), "vuelta_1": Vector3(0, 360, 0)}], [3.78, {"cuerpo": Vector3(0, 360, 0), "vuelta_1": Vector3(0, 360, 0)}], [3.79 , {}]]]
		&"hidrante_guardian": # abre la quijada de fierro, salta corto y cierra girando, como una llave
			o["attack_a"] = [1.4 , [[0.0, {}], [0.27, Salon._am({"cupula": Vector3(16, 0, -24), "quijada": Vector3(-34, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0.12), "pata_*1": Vector3(-16, 0, 0)})], [0.5, Salon._am({"cupula": Vector3(-10, 0, 34), "quijada": Vector3(6, 0, 0), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.4), "pata_*0": Vector3(30, 0, 0)})], [0.72, {"cupula": Vector3(-14, 0, 60), "quijada": Vector3(8, 0, 0), "cuerpo": Vector3(-8, 0, 6), "p:cuerpo": Vector3(0, 0, -0.35)}], [1.0, {"cupula": Vector3(0, 0, -10), "quijada": Vector3(-10, 0, 0)}], [1.4 , {}]]]
			o["attack_b"] = [3.67 , [[0.0, {}], [0.4, Salon._am({"e:cuerpo": Vector3(1.08, 1.08, 0.96), "cupula": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.12, 0), "pata_*0": Vector3(0, 0, 14), "pata_*1": Vector3(0, 0, 14)})], [0.8, Salon._am({"e:cuerpo": Vector3(1.14, 1.14, 0.94), "cupula": Vector3(-20, 0, 0), "tapon_*": Vector3(0, 60, 0), "p:cuerpo": Vector3(0, -0.16, 0)})], [1.0, Salon._am({"e:cuerpo": Vector3(0.94, 0.94, 1.04), "tapon_*": Vector3(0, 180, 0), "p:boca_*": Vector3(0.05, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0), "cupula": Vector3(10, 0, 0)})], [1.44, Salon._am({"cuerpo": Vector3(0, 24, 0), "tapon_*": Vector3(0, 220, 0), "quijada": Vector3(-24, 0, 0)})], [2.02, Salon._am({"cuerpo": Vector3(0, -24, 0), "tapon_*": Vector3(0, 300, 0), "quijada": Vector3(-24, 0, 0)})], [2.65, Salon._am({"cuerpo": Vector3(8, 0, 0), "tapon_*": Vector3(0, 360, 0), "quijada": Vector3(-40, 0, 0), "cupula": Vector3(16, 0, 0)})], [2.97, Salon._am({"cuerpo": Vector3(-8, 0, 0), "quijada": Vector3(0, 0, 0), "tapon_*": Vector3(0, 360, 0), "p:cuerpo": Vector3(0, 0, -0.2)})], [3.66, Salon._am({"tapon_*": Vector3(0, 360, 0)})], [3.67 , {}]]]
		&"casco_ermitano": # saluda como un jefe y baja la pinza grande
			o["attack_a"] = [1.4 , [[0.0, {}], [0.26, {"brazo_d": Vector3(90, 0, 40), "pinza_d": Vector3(40, 0, 0), "dedo_d": Vector3(-34, 0, 0), "dedob_d": Vector3(30, 0, 0), "cuerpo": Vector3(8, 0, -6), "casco": Vector3(-6, 0, 0)}], [0.5, {"brazo_d": Vector3(-10, 20, 0), "pinza_d": Vector3(-10, 0, 0), "dedo_d": Vector3(10, 0, 0), "dedob_d": Vector3(-8, 0, 0), "cuerpo": Vector3(-12, 14, 4), "p:cuerpo": Vector3(0, -0.06, -0.25)}], [0.75, {"brazo_i": Vector3(20, -30, 0), "pinza_i": Vector3(-10, 0, 0), "dedo_i": Vector3(12, 0, 0), "cuerpo": Vector3(-10, -16, -4), "p:cuerpo": Vector3(0, -0.04, -0.25), "casco": Vector3(10, 0, 0)}], [1.05, {"cuerpo": Vector3(0, 0, 0), "casco": Vector3(-4, 0, 0)}], [1.4 , {}]]]
			o["attack_b"] = [3.92 , [[0.0, {}], [0.35, Salon._am({"p:cuerpo": Vector3(0, -0.16, 0), "tallo_*": Vector3(60, 0, 0), "brazo_*": Vector3(50, 0, 0), "casco": Vector3(-10, 0, 0)})], [0.75, Salon._am({"p:cuerpo": Vector3(0, -0.34, 0), "casco": Vector3(0, 0, 0), "pata_*0": Vector3(0, 0, 30), "pata_*1": Vector3(0, 0, 30), "pata_*2": Vector3(0, 0, 30), "cana_*0": Vector3(0, 0, 30), "cana_*1": Vector3(0, 0, 30), "cana_*2": Vector3(0, 0, 30)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, -0.3, -0.1), "cuerpo": Vector3(-90, 0, 0), "pata_*0": Vector3(0, 0, 34), "pata_*1": Vector3(0, 0, 34), "pata_*2": Vector3(0, 0, 34)})], [1.64, Salon._am({"p:cuerpo": Vector3(0, -0.2, -0.1), "cuerpo": Vector3(-270, 0, 0), "pata_*0": Vector3(0, 0, 34), "pata_*1": Vector3(0, 0, 34), "pata_*2": Vector3(0, 0, 34)})], [2.14, Salon._am({"p:cuerpo": Vector3(0, -0.3, 0), "cuerpo": Vector3(-360, 0, 0), "pata_*0": Vector3(0, 0, 30), "pata_*1": Vector3(0, 0, 30), "pata_*2": Vector3(0, 0, 30)})], [2.65, Salon._am({"p:cuerpo": Vector3(0, 0.2, 0), "cuerpo": Vector3(-350, 0, 0), "casco": Vector3(-24, 0, 0), "brazo_*": Vector3(80, 0, 40)})], [2.97, Salon._am({"p:cuerpo": Vector3(0, -0.2, 0), "cuerpo": Vector3(-366, 0, 0), "casco": Vector3(6, 0, 0), "brazo_*": Vector3(0, 0, -20)})], [3.91, {"cuerpo": Vector3(-360, 0, 0)}], [3.92 , {}]]]
		&"cadena_baldes": # se vuelca de cara y tira lo que lleva
			o["attack_a"] = [1.5 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(30, 0, 0), "brazo_*": Vector3(-40, 0, 30), "asa_0": Vector3(-20, 0, 0), "eslabon_0": Vector3(-10, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-54, 0, 0), "p:cuerpo": Vector3(0, 0.12, -0.15), "brazo_*": Vector3(70, 0, 0), "asa_0": Vector3(60, 0, 0), "eslabon_0": Vector3(20, 0, 0)})], [0.75, Salon._am({"cuerpo": Vector3(-66, 0, 0), "p:cuerpo": Vector3(0, 0.14, -0.15), "brazo_*": Vector3(60, 0, 10), "balde_0": Vector3(-20, 0, 0)})], [1.1, Salon._am({"cuerpo": Vector3(6, 0, 0), "brazo_*": Vector3(0, 0, 0)})], [1.5 , {}]]]
			o["attack_b"] = [4.05 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(0, -20, 0), "eslabon_0": Vector3(0, 24, 0), "eslabon_1": Vector3(0, 24, 0), "brazo_*": Vector3(30, 0, 40)})], [0.8, {"cuerpo": Vector3(14, -30, 0), "eslabon_0": Vector3(0, 30, 0), "eslabon_1": Vector3(0, 30, 0), "eslabon_2": Vector3(0, 24, 0), "balde_3": Vector3(20, 0, 0)}], [1.0, {"cuerpo": Vector3(-20, 10, 0), "balde_3": Vector3(-24, 0, 0), "eslabon_0": Vector3(0, -10, 0)}], [1.38, {"balde_2": Vector3(-30, 0, 10), "cuerpo": Vector3(0, 20, 0), "eslabon_0": Vector3(0, -24, 0), "eslabon_1": Vector3(0, -20, 0)}], [1.83, {"balde_1": Vector3(-30, 0, -10), "cuerpo": Vector3(0, -10, 0), "eslabon_1": Vector3(0, 24, 0)}], [2.27, Salon._am({"balde_0": Vector3(-34, 0, 0), "cuerpo": Vector3(20, 0, 0), "brazo_*": Vector3(-40, 0, 30)})], [2.71, Salon._am({"cuerpo": Vector3(-50, 0, 0), "brazo_*": Vector3(80, 0, 0), "p:cuerpo": Vector3(0, 0.12, -0.1)})], [3.41, {"cuerpo": Vector3(4, 0, 0)}], [4.05 , {}]]]
		&"plancha_brasas": # se para sobre el talón y cae de plano
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(62, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.15), "tapa": Vector3(14, 0, 0), "pata_*0": Vector3(20, 0, 0), "gallo_c": Vector3(-20, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.25), "tapa": Vector3(20, 0, 0), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40)})], [0.8, Salon._am({"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.45), "tapa": Vector3(4, 0, 0), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40)})], [1.15, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2), "gallo_c": Vector3(20, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.92 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.18, 0.3), "tapa": Vector3(10, 0, 0), "pata_*0": Vector3(0, 0, 30), "pata_*1": Vector3(0, 0, 30)})], [0.8, Salon._am({"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.2, 0.45), "pata_*0": Vector3(0, 0, 36), "pata_*1": Vector3(0, 0, 36), "gallo": Vector3(-20, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.22, -0.6), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40), "gallo": Vector3(30, 0, 0)})], [1.57, {"cuerpo": Vector3(0, 90, 0), "p:cuerpo": Vector3(0, -0.16, -0.3), "tapa": Vector3(24, 0, 0)}], [2.14, Salon._am({"cuerpo": Vector3(0, 180, 0), "p:cuerpo": Vector3(0, -0.22, 0.1), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40)})], [2.65, {"cuerpo": Vector3(30, 180, 0), "p:cuerpo": Vector3(0, 0.14, 0), "tapa": Vector3(60, 0, 0), "e:fauce": Vector3(2, 2, 2)}], [2.91, {"cuerpo": Vector3(-6, 180, 0), "p:cuerpo": Vector3(0, -0.2, 0), "tapa": Vector3(-4, 0, 0)}], [3.48, {"cuerpo": Vector3(0, 360, 0)}], [3.91, {"cuerpo": Vector3(0, 360, 0)}], [3.92 , {}]]]
		&"pava_silbadora": # estira el cogote de golpe y clava el pico
			o["attack_a"] = [1.35 , [[0.0, {}], [0.26, Salon._am({"cuello": Vector3(40, 0, 0), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(12, 0, 0), "ala_*": Vector3(0, 0, 30)})], [0.5, Salon._am({"cuello": Vector3(-36, 0, 0), "cuello_b": Vector3(-10, 0, 0), "cabeza": Vector3(24, 0, 0), "cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.15), "ala_*": Vector3(0, 0, 60)})], [0.66, {"cuello": Vector3(-10, 0, 0), "cabeza": Vector3(0, 0, 0), "cuerpo": Vector3(-8, 0, 0)}], [0.8, {"cuello": Vector3(-34, 0, 0), "cabeza": Vector3(20, 0, 0), "cuerpo": Vector3(-18, 0, 0)}], [1.05, Salon._am({"cuello": Vector3(10, 0, 0), "ala_*": Vector3(0, 0, 0)})], [1.35 , {}]]]
			o["attack_b"] = [3.79 , [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(0, 0, 0), "ala_*": Vector3(0, 0, 40), "cuello": Vector3(20, 0, 0), "p:tapa": Vector3(0, 0.03, 0)})], [0.8, Salon._am({"e:cuerpo": Vector3(1.12, 1.12, 1.12), "ala_*": Vector3(0, 0, 80), "cuello": Vector3(50, 0, 0), "cabeza": Vector3(30, 0, 0), "p:tapa": Vector3(0, 0.06, 0)})], [1.0, Salon._am({"e:cuerpo": Vector3(0.95, 0.95, 0.95), "ala_*": Vector3(0, 0, 20), "cuello": Vector3(-20, 0, 0), "p:tapa": Vector3(0, 0.2, 0), "e:vapor": Vector3(3, 3, 3)})], [1.51, {"cuello": Vector3(-10, 30, 0), "cabeza": Vector3(10, 30, 0), "p:tapa": Vector3(0, 0.12, 0), "e:vapor": Vector3(2, 3, 2)}], [2.02, {"cuello": Vector3(-10, -30, 0), "cabeza": Vector3(10, -30, 0), "p:tapa": Vector3(0, 0.2, 0), "e:vapor": Vector3(3, 4, 3)}], [2.59, Salon._am({"cuello": Vector3(60, 0, 0), "e:cuerpo": Vector3(1.18, 1.12, 1.18), "ala_*": Vector3(0, 0, 90)})], [2.91, Salon._am({"cuello": Vector3(-30, 0, 0), "e:cuerpo": Vector3(0.92, 0.95, 0.92), "ala_*": Vector3(0, 0, -10), "p:tapa": Vector3(0, 0.4, 0), "tapa": Vector3(0, 0, 40), "e:vapor": Vector3(5, 6, 5)})], [3.41, {"p:tapa": Vector3(0, 0.05, 0), "cuello": Vector3(0, 0, 0)}], [3.79 , {}]]]
		&"brasero_zancudo": # descuelga la pala y echa una paletada
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, {"gancho_d": Vector3(-40, 0, 30), "badila": Vector3(30, 0, 30), "cuerpo": Vector3(0, -16, 0)}], [0.5, {"gancho_d": Vector3(70, 0, 0), "badila": Vector3(40, 0, 0), "pala": Vector3(-20, 0, 0), "cuerpo": Vector3(-10, 14, 0), "p:cuerpo": Vector3(0, -0.12, -0.1)}], [0.8, {"gancho_d": Vector3(90, 0, 0), "badila": Vector3(50, 0, 0), "pala": Vector3(20, 0, 0), "cuerpo": Vector3(-6, 24, 0)}], [1.2, {"gancho_d": Vector3(20, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [4.05 , [[0.0, {}], [0.4, {"pata_i0": Vector3(30, 0, 0), "cana_i0": Vector3(-20, 0, 0), "cuerpo": Vector3(0, 0, -4)}], [0.8, {"pata_i0": Vector3(50, 0, 0), "cana_i0": Vector3(-40, 0, 0), "cuerpo": Vector3(6, 0, -6), "p:cuerpo": Vector3(0, 0.08, 0)}], [1.0, {"pata_i0": Vector3(6, 0, 0), "cana_i0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "cuerpo": Vector3(-6, 0, 0), "e:llama_0": Vector3(1.6, 1.8, 1.6)}], [1.38, {"pata_d0": Vector3(46, 0, 0), "cana_d0": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0)}], [1.64, {"pata_d0": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "e:llama_1": Vector3(1.6, 1.8, 1.6)}], [2.02, {"pata_i0": Vector3(46, 0, 0), "cana_i0": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0)}], [2.27, {"pata_i0": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "e:llama_2": Vector3(1.6, 1.8, 1.6)}], [2.78, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, -0.25, -0.1), "e:llama_0": Vector3(2.4, 2.6, 2.4), "e:llama_3": Vector3(2.4, 2.6, 2.4)}], [3.41, {"cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0, 0)}], [4.05 , {}]]]
		&"palmatoria_insomne": # raspa el fósforo contra el borde y te lo tira a la cara
			o["attack_a"] = [1.45 , [[0.0, {}], [0.28, {"brazo_i": Vector3(-30, 0, 30), "antebrazo_i": Vector3(-40, 0, 0), "vela": Vector3(10, 0, -10), "vela_b": Vector3(8, -20, 0)}], [0.5, {"brazo_i": Vector3(110, 0, 0), "antebrazo_i": Vector3(20, 0, 0), "vela": Vector3(-12, 0, 6), "vela_b": Vector3(-14, 16, 0), "e:cabeza_f": Vector3(2.6, 2.6, 2.6)}], [0.72, {"brazo_i": Vector3(120, -30, 0), "vela": Vector3(-14, 0, 8), "vela_b": Vector3(-14, 24, 0), "e:cabeza_f": Vector3(3.4, 3.4, 3.4)}], [1.05, {"brazo_i": Vector3(20, 0, 0), "vela": Vector3(2, 0, 0), "e:llama_v": Vector3(0.6, 0.6, 0.6)}], [1.45 , {}]]]
			o["attack_b"] = [4.05 , [[0.0, {}], [0.4, {"brazo_d": Vector3(140, 0, 20), "antebrazo_d": Vector3(30, 0, 0), "vela": Vector3(6, 0, 0), "vela_b": Vector3(10, 0, 0)}], [0.8, {"brazo_d": Vector3(170, 0, 10), "antebrazo_d": Vector3(60, 0, 0), "e:llama_v": Vector3(0.5, 0.5, 0.5), "vela_b": Vector3(-6, 0, 0)}], [1.0, {"brazo_d": Vector3(120, 0, 40), "e:llama_v": Vector3(1.6, 2.2, 1.6), "vela": Vector3(-14, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [1.51, Salon._am({"cuerpo": Vector3(0, 120, 0), "vela": Vector3(-16, 0, 0), "brazo_*": Vector3(80, 0, 50)})], [2.02, Salon._am({"cuerpo": Vector3(0, 240, 0), "vela": Vector3(-16, 0, 0), "brazo_*": Vector3(80, 0, 50), "e:llama_v": Vector3(1.4, 1.8, 1.4)})], [2.52, {"cuerpo": Vector3(0, 360, 0), "vela": Vector3(20, 0, 0), "vela_b": Vector3(20, 0, 0), "e:llama_v": Vector3(0.4, 0.4, 0.4)}], [2.91, Salon._am({"cuerpo": Vector3(0, 360, 0), "vela": Vector3(-22, 0, 0), "vela_b": Vector3(-20, 0, 0), "e:llama_v": Vector3(2.6, 3.4, 2.6), "brazo_*": Vector3(110, 0, 0)})], [3.54, {"cuerpo": Vector3(0, 360, 0), "vela": Vector3(4, 0, 0)}], [4.04, {"cuerpo": Vector3(0, 360, 0)}], [4.05 , {}]]]
		&"toscano_olvidado": # levanta medio cuerpo y se aplasta contra el piso, como lo aplastaron a él
			o["attack_a"] = [1.5 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(52, 0, 0), "p:cuerpo": Vector3(0, 0.34, 0.12), "anillo_0": Vector3(-40, 0, 0), "quijada_*": Vector3(0, 0, -30), "e:brasa_c": Vector3(1.3, 1.3, 1.3)})], [0.5, {"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.2), "anillo_0": Vector3(16, 0, 0), "anillo_1": Vector3(6, 0, 0), "e:cuerpo": Vector3(1.15, 0.8, 1.1), "e:brasa_c": Vector3(0.7, 0.7, 0.7)}], [0.78, {"cuerpo": Vector3(-16, 30, 0), "p:cuerpo": Vector3(0, -0.05, -0.15), "e:cuerpo": Vector3(1.12, 0.82, 1.1)}], [0.95, {"cuerpo": Vector3(-16, -30, 0), "p:cuerpo": Vector3(0, -0.05, -0.15), "e:cuerpo": Vector3(1.12, 0.82, 1.1)}], [1.2, {"cuerpo": Vector3(4, 0, 0), "e:cuerpo": Vector3(1, 1, 1)}], [1.5 , {}]]]
			o["attack_b"] = [3.92 , [[0.0, {}], [0.4, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.05), "anillo_0": Vector3(-24, 0, 0), "e:cuerpo": Vector3(1.05, 1.05, 1.05)}], [0.8, {"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.34, 0.1), "anillo_0": Vector3(-40, 0, 0), "e:anillo_1": Vector3(1.2, 1, 1.2), "e:brasa_c": Vector3(1.5, 1.5, 1.5)}], [1.0, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.26, 0), "anillo_0": Vector3(-24, 0, 0), "e:cuerpo": Vector3(0.92, 1.05, 0.92), "e:humo_i": Vector3(3, 3, 3)}], [1.51, {"cuerpo": Vector3(40, 20, 0), "p:cuerpo": Vector3(0, 0.28, 0.05), "anillo_0": Vector3(-30, 0, 0), "e:humo_d": Vector3(3, 3, 3)}], [2.02, {"cuerpo": Vector3(40, -20, 0), "p:cuerpo": Vector3(0, 0.28, 0.05), "anillo_0": Vector3(-30, 0, 0), "e:humo_i": Vector3(4, 4, 4)}], [2.52, {"cuerpo": Vector3(56, 0, 0), "p:cuerpo": Vector3(0, 0.38, 0.12), "anillo_0": Vector3(-44, 0, 0), "e:brasa_c": Vector3(1.7, 1.7, 1.7)}], [2.84, {"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "e:brasa_c": Vector3(0.6, 0.6, 0.6), "anillo_0": Vector3(10, 0, 0)}], [3.41, {"cuerpo": Vector3(4, 0, 0)}], [3.92 , {}]]]
		&"fosforera_rapida": # se raspa sola el costado de la caja y pega con el fósforo ya prendido
			o["attack_a"] = [1.35 , [[0.0, {}], [0.25, {"brazo_d0": Vector3(-20, 0, -40), "mano_d0": Vector3(20, 0, 40), "cuerpo": Vector3(0, -20, -6)}], [0.5, {"brazo_d0": Vector3(100, 30, 0), "mano_d0": Vector3(10, 0, 0), "cuerpo": Vector3(-8, 24, 4), "e:punta_d0": Vector3(2.6, 2.6, 2.6), "p:cuerpo": Vector3(0, 0, -0.2)}], [0.68, {"brazo_i0": Vector3(100, -30, 0), "mano_i0": Vector3(10, 0, 0), "cuerpo": Vector3(-8, -20, -4), "e:punta_i0": Vector3(2.6, 2.6, 2.6)}], [0.9, {"brazo_d0": Vector3(60, 0, 30), "brazo_i0": Vector3(60, 0, -30), "cuerpo": Vector3(0, 0, 0)}], [1.35 , {}]]]
			o["attack_b"] = [3.79 , [[0.0, {}], [0.4, Salon._am({"p:cajon": Vector3(0, -0.06, 0), "cuerpo": Vector3(0, 0, 8), "brazo_*0": Vector3(-20, 0, 30)})], [0.8, Salon._am({"p:cajon": Vector3(0, -0.1, 0), "cuerpo": Vector3(10, 0, -8), "brazo_*0": Vector3(-30, 0, 20)})], [1.0, Salon._am({"p:cajon": Vector3(0, 0.3, 0), "cuerpo": Vector3(-20, 0, 0), "fosforo_0": Vector3(0, 0, 30), "fosforo_5": Vector3(0, 0, -30), "brazo_*0": Vector3(80, 0, 50)})], [1.51, {"p:cajon": Vector3(0, 0.3, 0), "cuerpo": Vector3(-20, 30, 0), "fosforo_1": Vector3(-30, 0, 20), "fosforo_4": Vector3(-30, 0, -20)}], [2.02, {"p:cajon": Vector3(0, 0.3, 0), "cuerpo": Vector3(-20, -30, 0), "fosforo_2": Vector3(-40, 0, 0), "fosforo_3": Vector3(-40, 0, 0)}], [2.59, Salon._am({"p:cajon": Vector3(0, -0.1, 0), "cuerpo": Vector3(14, 0, 0), "brazo_*0": Vector3(-30, 0, 40), "brazo_*1": Vector3(-30, 0, 40)})], [2.91, Salon._am({"p:cajon": Vector3(0, 0.42, 0), "cuerpo": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0), "brazo_*0": Vector3(120, 0, 40), "brazo_*1": Vector3(100, 0, 60), "e:cabeza_f_2": Vector3(4, 4, 4)})], [3.41, {"p:cajon": Vector3(0, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [3.79 , {}]]]
		&"sirena_manivela": # media vuelta de manija y te la encaja de costado
			o["attack_a"] = [1.45 , [[0.0, {}], [0.27, {"cuello": Vector3(0, -40, 0), "cuerpo": Vector3(0, 0, -12), "manivela": Vector3(0, -60, 0)}], [0.5, {"cuello": Vector3(0, 50, 0), "cuerpo": Vector3(-10, 0, 14), "manivela": Vector3(0, 140, 0), "p:cuello": Vector3(0, -0.03, 0), "pata_1": Vector3(20, 0, 0)}], [0.74, {"cuello": Vector3(0, 80, 0), "cuerpo": Vector3(-14, 0, 10), "manivela": Vector3(0, 260, 0)}], [1.05, {"cuello": Vector3(0, -8, 0), "manivela": Vector3(0, 360, 0)}], [1.44, {"manivela": Vector3(0, 360, 0)}], [1.45 , {}]]]
			o["attack_b"] = [4.17 , [[0.0, {}], [0.4, {"cuerpo": Vector3(20, 0, 0), "manivela": Vector3(0, 120, 0), "rotor": Vector3(0, 0, 120)}], [0.8, {"cuerpo": Vector3(36, 0, 0), "manivela": Vector3(0, 360, 0), "rotor": Vector3(0, 0, 400), "e:bocina": Vector3(1.06, 1.06, 1.06)}], [1.0, {"cuerpo": Vector3(0, 0, 0), "cuello": Vector3(0, 20, 0), "e:bocina": Vector3(1.16, 1.16, 1.1), "rotor": Vector3(0, 0, 600), "manivela": Vector3(0, 480, 0)}], [1.44, {"cuello": Vector3(0, 140, 0), "cuerpo": Vector3(0, 0, 6), "rotor": Vector3(0, 0, 900), "manivela": Vector3(0, 700, 0)}], [1.95, {"cuello": Vector3(0, 260, 0), "cuerpo": Vector3(0, 0, -6), "rotor": Vector3(0, 0, 1200), "manivela": Vector3(0, 960, 0)}], [2.52, {"cuello": Vector3(0, 360, 0), "cuerpo": Vector3(44, 0, 0), "e:bocina": Vector3(1, 1, 1), "rotor": Vector3(0, 0, 1400), "manivela": Vector3(0, 1200, 0)}], [2.91, {"cuello": Vector3(0, 360, 0), "cuerpo": Vector3(-20, 0, 0), "e:bocina": Vector3(1.3, 1.3, 1.2), "rotor": Vector3(0, 0, 1700), "manivela": Vector3(0, 1440, 0)}], [3.54, {"cuello": Vector3(0, 360, 0), "cuerpo": Vector3(0, 0, 0), "rotor": Vector3(0, 0, 1800), "manivela": Vector3(0, 1440, 0)}], [4.16, {"cuello": Vector3(0, 360, 0), "rotor": Vector3(0, 0, 1800), "manivela": Vector3(0, 1440, 0)}], [4.17 , {}]]]
		&"pajaro_hacha": # se cuelga del aire y baja el filo como quien parte leña
			o["attack_a"] = [1.5 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, 0.4, 0.2), "cuello": Vector3(40, 0, 0), "ala_*0": Vector3(0, 0, 60), "ala_*1": Vector3(0, 0, 20)})], [0.5, Salon._am({"cuerpo": Vector3(-44, 0, 0), "p:cuerpo": Vector3(0, -0.55, -0.3), "cuello": Vector3(-40, 0, 0), "ala_*0": Vector3(0, 0, 70), "ala_*1": Vector3(0, 0, -30)})], [0.75, Salon._am({"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, -0.55, -0.3), "cuello": Vector3(-30, 0, 0), "ala_*0": Vector3(0, 0, 20)})], [1.05, Salon._am({"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "cuello": Vector3(10, 0, 0), "ala_*0": Vector3(0, 0, -20)})], [1.5 , {}]]]
			o["attack_b"] = [3.92 , [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(20, 0, -20), "ala_*0": Vector3(0, 0, 50), "cuello": Vector3(20, 0, 0)})], [0.75, Salon._am({"cuerpo": Vector3(36, 0, -30), "p:cuerpo": Vector3(0, 0.35, 0.15), "ala_*0": Vector3(0, 0, 64), "cuello": Vector3(40, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(-50, 0, -20), "p:cuerpo": Vector3(0, -0.4, -0.2), "ala_*0": Vector3(0, 0, -10), "cuello": Vector3(-40, 0, 0)})], [1.44, Salon._am({"cuerpo": Vector3(20, 0, 20), "p:cuerpo": Vector3(0, 0.2, 0), "ala_*0": Vector3(0, 0, 60), "cuello": Vector3(30, 0, 0)})], [1.76, Salon._am({"cuerpo": Vector3(-50, 0, 20), "p:cuerpo": Vector3(0, -0.4, -0.2), "ala_*0": Vector3(0, 0, -10), "cuello": Vector3(-40, 0, 0)})], [2.52, Salon._am({"cuerpo": Vector3(60, 0, 0), "p:cuerpo": Vector3(0, 0.6, 0.3), "ala_*0": Vector3(0, 0, 70), "ala_*1": Vector3(0, 0, 20), "cuello": Vector3(50, 0, 0)})], [2.91, Salon._am({"cuerpo": Vector3(-64, 0, 0), "p:cuerpo": Vector3(0, -0.6, -0.3), "ala_*0": Vector3(0, 0, 60), "ala_*1": Vector3(0, 0, -30), "cuello": Vector3(-50, 0, 0)})], [3.48, Salon._am({"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, 0), "ala_*0": Vector3(0, 0, 20)})], [3.92 , {}]]]
		&"dalmata_hollin": # salto corto, tarascón y sacudida
			o["attack_a"] = [1.35 , [[0.0, {}], [0.26, Salon._am({"cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0.15), "cuello": Vector3(14, 0, 0), "quijada": Vector3(-30, 0, 0), "pata_*1": Vector3(-20, 0, 0), "cana_*1": Vector3(20, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.4), "cuello": Vector3(-20, 0, 0), "cabeza": Vector3(-10, 0, 0), "quijada": Vector3(4, 0, 0), "pata_*0": Vector3(40, 0, 0)})], [0.66, {"cabeza": Vector3(-10, 30, 20), "cuello": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35)}], [0.82, {"cabeza": Vector3(-10, -30, -20), "cuello": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35)}], [1.05, {"cabeza": Vector3(0, 0, 0), "cuello": Vector3(0, 0, 0)}], [1.35 , {}]]]
			o["attack_b"] = [3.54 , [[0.0, {}], [0.4, {"cuello": Vector3(-50, 0, 0), "cabeza": Vector3(-20, 0, 0), "cola_0": Vector3(-40, 0, 0), "cola_1": Vector3(-20, 0, 0), "cuerpo": Vector3(-4, 0, 0)}], [0.8, {"cuello": Vector3(-60, 20, 0), "cabeza": Vector3(-24, 0, 0), "cola_0": Vector3(-50, 0, 0), "pata_i0": Vector3(20, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0), "cuello": Vector3(-50, 0, 0), "pata_*1": Vector3(-30, 0, 0)})], [1.51, Salon._am({"cuerpo": Vector3(-10, 20, 0), "pata_*0": Vector3(-40, 0, 0), "pata_*1": Vector3(20, 0, 0), "cuello": Vector3(-40, 0, 0)})], [2.02, Salon._am({"cuerpo": Vector3(-10, -20, 0), "pata_*0": Vector3(30, 0, 0), "pata_*1": Vector3(-30, 0, 0), "cuello": Vector3(-40, 0, 0)})], [2.52, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.1), "cuello": Vector3(50, 0, 0), "cabeza": Vector3(30, 0, 0), "quijada": Vector3(-34, 0, 0)}], [2.78, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.05), "cuello": Vector3(54, 0, 0), "cabeza": Vector3(36, 0, 0), "quijada": Vector3(-40, 0, 0), "e:humo_0": Vector3(4, 4, 4), "e:humo_4": Vector3(4, 4, 4)}], [3.22, {"cuello": Vector3(0, 0, 0), "quijada": Vector3(0, 0, 0)}], [3.54 , {}]]]
		&"caldera_rinoceronte": # baja la chimenea y levanta todo lo que haya adelante
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, Salon._am({"cabeza": Vector3(-34, 0, 0), "cuerpo": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0.2), "pata_*0": Vector3(-10, 0, 0)})], [0.5, Salon._am({"cabeza": Vector3(30, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.45), "pata_*0": Vector3(26, 0, 0), "e:humo": Vector3(2, 2, 2)})], [0.75, Salon._am({"cabeza": Vector3(44, 0, 10), "cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.4), "pata_*0": Vector3(30, 0, 0)})], [1.15, {"cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-2, 0, 0), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.6 , {}]]]
			o["attack_b"] = [4.3 , [[0.0, {}], [0.4, {"puerta": Vector3(0, -60, 0), "cabeza": Vector3(10, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_d0": Vector3(-30, 0, 0)}], [0.8, {"puerta": Vector3(0, -100, 0), "cabeza": Vector3(16, 0, 0), "pata_d0": Vector3(-20, 0, 0), "e:humo": Vector3(2, 2.4, 2)}], [1.0, {"puerta": Vector3(0, -110, 0), "cabeza": Vector3(-10, 0, 0), "e:visor": Vector3(1.2, 1.2, 3), "p:cuerpo": Vector3(0, 0, 0.12)}], [1.64, {"cabeza": Vector3(-10, 30, 0), "puerta": Vector3(0, -100, 0), "e:visor": Vector3(1.2, 1.2, 2)}], [2.27, {"cabeza": Vector3(-10, -30, 0), "puerta": Vector3(0, -100, 0), "e:visor": Vector3(1.2, 1.2, 3)}], [2.78, Salon._am({"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.18, 0.1), "cabeza": Vector3(20, 0, 0), "pata_*0": Vector3(40, 0, 0), "puerta": Vector3(0, -60, 0)})], [3.1, {"cuerpo": Vector3(-3, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.1), "cabeza": Vector3(-14, 0, 0), "puerta": Vector3(0, 0, 0), "e:humo": Vector3(3, 4, 3)}], [3.79, {"cuerpo": Vector3(0, 0, 0)}], [4.3 , {}]]]
		&"cortina_encendida": # se cierra de un tirón y se abre con las puntas ardiendo
			o["attack_a"] = [1.5 , [[0.0, {}], [0.3, {"cuerpo": Vector3(0, -40, 0), "pano_0": Vector3(-20, 0, 20), "pano_1": Vector3(-14, 0, 10), "pano_3": Vector3(-14, 0, -10), "pano_4": Vector3(-20, 0, -20)}], [0.5, {"cuerpo": Vector3(0, 30, 0), "pano_0": Vector3(40, 0, -20), "pano_1": Vector3(46, 0, -8), "pano_2": Vector3(50, 0, 0), "pano_3": Vector3(46, 0, 8), "pano_4": Vector3(40, 0, 20), "medio_2": Vector3(20, 0, 0)}], [0.75, {"cuerpo": Vector3(0, 50, 0), "pano_0": Vector3(60, 0, -26), "pano_1": Vector3(60, 0, -10), "pano_2": Vector3(62, 0, 0), "pano_3": Vector3(60, 0, 10), "pano_4": Vector3(60, 0, 26), "medio_2": Vector3(30, 0, 0)}], [1.1, {"cuerpo": Vector3(0, 0, 0), "pano_2": Vector3(-10, 0, 0), "medio_2": Vector3(-16, 0, 0)}], [1.5 , {}]]]
			o["attack_b"] = [4.05 , [[0.0, {}], [0.4, {"pano_0": Vector3(0, 0, 14), "pano_1": Vector3(0, 0, 8), "pano_3": Vector3(0, 0, -8), "pano_4": Vector3(0, 0, -14), "p:cuerpo": Vector3(0, -0.05, 0.1)}], [0.8, {"pano_0": Vector3(-30, 0, 10), "pano_1": Vector3(-34, 0, 6), "pano_2": Vector3(-36, 0, 0), "pano_3": Vector3(-34, 0, -6), "pano_4": Vector3(-30, 0, -10), "p:cuerpo": Vector3(0, 0.1, 0.2)}], [1.0, {"pano_0": Vector3(44, 0, 0), "pano_1": Vector3(48, 0, 0), "pano_2": Vector3(50, 0, 0), "pano_3": Vector3(48, 0, 0), "pano_4": Vector3(44, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.1)}], [1.51, {"cuerpo": Vector3(0, 90, 0), "pano_0": Vector3(50, 0, -10), "pano_4": Vector3(50, 0, 10), "pano_2": Vector3(40, 0, 0)}], [2.14, {"cuerpo": Vector3(0, 270, 0), "pano_0": Vector3(50, 0, -10), "pano_4": Vector3(50, 0, 10), "pano_2": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0)}], [2.59, {"cuerpo": Vector3(0, 360, 0), "pano_0": Vector3(-40, 0, 16), "pano_2": Vector3(-44, 0, 0), "pano_4": Vector3(-40, 0, -16), "p:cuerpo": Vector3(0, 0.3, 0.1)}], [2.91, {"cuerpo": Vector3(0, 360, 0), "pano_0": Vector3(74, 0, -20), "pano_1": Vector3(76, 0, -8), "pano_2": Vector3(78, 0, 0), "pano_3": Vector3(76, 0, 8), "pano_4": Vector3(74, 0, 20), "p:cuerpo": Vector3(0, -0.05, -0.15)}], [3.54, {"cuerpo": Vector3(0, 360, 0)}], [4.04, {"cuerpo": Vector3(0, 360, 0)}], [4.05 , {}]]]
		&"olla_rebalsada": # se inclina y escupe un cucharón hirviendo
			o["attack_a"] = [1.45 , [[0.0, {}], [0.28, {"cuerpo": Vector3(16, 0, 0), "cuchara": Vector3(-30, 0, 0), "tapa": Vector3(0, 0, 10)}], [0.5, {"cuerpo": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.15), "tapa": Vector3(40, 0, 0), "p:tapa": Vector3(0, 0.12, 0.1), "cuchara": Vector3(60, 0, 0), "e:leche": Vector3(1.1, 1.6, 1.1)}], [0.75, {"cuerpo": Vector3(-34, 0, 0), "tapa": Vector3(50, 0, 0), "p:tapa": Vector3(0, 0.14, 0.12), "e:leche": Vector3(1.1, 1.9, 1.1)}], [1.1, {"cuerpo": Vector3(6, 0, 0), "tapa": Vector3(0, 0, 0), "p:tapa": Vector3(0, 0, 0), "e:leche": Vector3(1, 1, 1)}], [1.45 , {}]]]
			o["attack_b"] = [3.79 , [[0.0, {}], [0.4, {"p:tapa": Vector3(0, 0.08, 0), "e:leche": Vector3(1.05, 1.8, 1.05), "cuerpo": Vector3(0, 0, 4)}], [0.8, {"p:tapa": Vector3(0, 0.22, 0), "e:leche": Vector3(1.1, 3, 1.1), "cuerpo": Vector3(0, 0, -4), "e:cuerpo": Vector3(1.04, 1, 1.04)}], [1.0, {"p:tapa": Vector3(0, 0.34, 0), "tapa": Vector3(0, 0, 20), "e:leche": Vector3(1.2, 3.4, 1.2), "e:chorro_0": Vector3(1.6, 1.8, 1.6), "e:chorro_2": Vector3(1.6, 1.8, 1.6), "p:cuerpo": Vector3(0, -0.06, 0)}], [1.57, {"p:tapa": Vector3(0, 0.1, 0), "e:leche": Vector3(1.05, 1.4, 1.05), "cuerpo": Vector3(0, 60, 0)}], [2.08, {"cuerpo": Vector3(0, 0, 5), "e:leche": Vector3(1.1, 2.6, 1.1), "p:tapa": Vector3(0, 0.2, 0)}], [2.52, {"cuerpo": Vector3(0, 0, -5), "e:leche": Vector3(1.2, 4, 1.2), "p:tapa": Vector3(0, 0.4, 0), "e:cuerpo": Vector3(1.08, 1, 1.08)}], [2.78, {"p:tapa": Vector3(0, 0.8, 0), "tapa": Vector3(30, 0, 50), "e:leche": Vector3(1.4, 5, 1.4), "p:cuerpo": Vector3(0, -0.12, 0), "e:chorro_1": Vector3(2, 2.2, 2), "e:chorro_3": Vector3(2, 2.2, 2), "e:chorro_4": Vector3(2, 2.2, 2)}], [3.35, {"p:tapa": Vector3(0, 0.1, 0), "e:leche": Vector3(1, 1, 1)}], [3.79 , {}]]]
		&"matafuegos_hormiguero": # apunta con la trompa y larga la lengua entera
			o["attack_a"] = [1.4 , [[0.0, {}], [0.26, {"trompa": Vector3(20, 0, 0), "trompa_b": Vector3(16, 0, 0), "cabeza": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0, 0.15), "p:lengua": Vector3(0, 0, 0.2)}], [0.5, {"trompa": Vector3(4, 0, 0), "trompa_b": Vector3(2, 0, 0), "cabeza": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "e:lengua": Vector3(1.6, 1.6, 4), "gatillo": Vector3(-14, 0, 0)}], [0.72, {"trompa": Vector3(2, 24, 0), "trompa_b": Vector3(0, 16, 0), "cabeza": Vector3(-6, 0, 0), "e:lengua": Vector3(1.6, 1.6, 3.6), "gatillo": Vector3(-14, 0, 0)}], [1.0, {"trompa": Vector3(0, 0, 0), "trompa_b": Vector3(0, 0, 0), "e:lengua": Vector3(1, 1, 1)}], [1.4 , {}]]]
			o["attack_b"] = [4.05 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.16, 0.2), "pata_*0": Vector3(50, 0, 20), "cabeza": Vector3(-20, 0, 0)})], [0.8, Salon._am({"cuerpo": Vector3(54, 0, 0), "p:cuerpo": Vector3(0, 0.28, 0.3), "pata_*0": Vector3(70, 0, 40), "cabeza": Vector3(-40, 0, 0), "gatillo": Vector3(-10, 0, 0), "pata_*1": Vector3(-40, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.26, 0.3), "pata_*0": Vector3(80, 0, 50), "cabeza": Vector3(-50, -24, 0), "gatillo": Vector3(-20, 0, 0), "pata_*1": Vector3(-40, 0, 0), "e:trompa_b": Vector3(1.2, 1.2, 1.1)})], [1.64, Salon._am({"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.26, 0.3), "pata_*0": Vector3(80, 0, 50), "cabeza": Vector3(-50, 24, 0), "gatillo": Vector3(-20, 0, 0), "pata_*1": Vector3(-40, 0, 0), "e:trompa_b": Vector3(1.2, 1.2, 1.1)})], [2.14, Salon._am({"cuerpo": Vector3(52, 0, 0), "p:cuerpo": Vector3(0, 0.27, 0.3), "pata_*0": Vector3(70, 0, 30), "cabeza": Vector3(-40, 0, 0), "pata_*1": Vector3(-40, 0, 0)})], [2.65, Salon._am({"cuerpo": Vector3(66, 0, 0), "p:cuerpo": Vector3(0, 0.34, 0.3), "pata_*0": Vector3(90, 0, 50), "cabeza": Vector3(-30, 0, 0), "pata_*1": Vector3(-50, 0, 0), "e:cuerpo": Vector3(1.1, 1.1, 0.96)})], [3.03, Salon._am({"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.1), "pata_*0": Vector3(0, 0, 20), "e:cuerpo": Vector3(0.94, 0.94, 1.03), "gatillo": Vector3(-24, 0, 0)})], [3.54, {"cuerpo": Vector3(0, 0, 0)}], [4.05 , {}]]]
		&"canita_voladora": # retrocede, silba y pasa de largo como un tiro
			o["attack_a"] = [1.3 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.4), "ala_*0": Vector3(0, 0, 40), "e:chispa": Vector3(2, 2, 2)})], [0.5, Salon._am({"cuerpo": Vector3(-20, 0, 60), "p:cuerpo": Vector3(0, -0.35, -0.6), "ala_*0": Vector3(0, 0, -40), "e:estela_0": Vector3(1.6, 1.6, 2.4), "e:estela_2": Vector3(1.6, 1.6, 2.4)})], [0.7, {"cuerpo": Vector3(-10, 0, 300), "p:cuerpo": Vector3(0, -0.3, -0.5), "e:estela_0": Vector3(1.4, 1.4, 2)}], [0.9, {"cuerpo": Vector3(10, 0, 360), "p:cuerpo": Vector3(0, 0, 0)}], [1.29, {"cuerpo": Vector3(0, 0, 360)}], [1.3 , {}]]]
			o["attack_b"] = [3.67 , [[0.0, {}], [0.4, {"cuerpo": Vector3(60, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "e:chispa": Vector3(2, 2, 2)}], [0.8, Salon._am({"cuerpo": Vector3(88, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0), "e:chispa": Vector3(3, 3, 3), "ala_*0": Vector3(0, 0, 30)})], [1.0, {"cuerpo": Vector3(90, 0, 180), "p:cuerpo": Vector3(0, 0.9, 0), "e:estela_0": Vector3(1.8, 1.8, 3), "e:estela_1": Vector3(1.8, 1.8, 3), "e:estela_3": Vector3(1.8, 1.8, 3)}], [1.64, {"cuerpo": Vector3(90, 0, 540), "p:cuerpo": Vector3(0, 1.4, 0), "e:estela_0": Vector3(1.4, 1.4, 2)}], [2.27, {"cuerpo": Vector3(-70, 0, 720), "p:cuerpo": Vector3(0, 1.3, 0), "e:estela_2": Vector3(1.4, 1.4, 2)}], [2.65, Salon._am({"cuerpo": Vector3(-80, 0, 900), "p:cuerpo": Vector3(0, -0.2, 0), "e:chispa": Vector3(6, 6, 6), "ala_*0": Vector3(0, 0, 60)})], [3.03, {"cuerpo": Vector3(20, 0, 1080), "p:cuerpo": Vector3(0, 0.1, 0)}], [3.66, {"cuerpo": Vector3(0, 0, 1080)}], [3.67 , {}]]]
		&"casa_retama": # abre la puerta, y la cierra con vos en el medio
			o["attack_a"] = [2.1 , [[0.0, {}], [0.3, Salon._am({"puerta": Vector3(0, -100, 0), "cejon_*": Vector3(0, 0, 16), "brazo_*0": Vector3(-20, 0, 30), "cuerpo": Vector3(4, 0, 0)})], [0.5, Salon._am({"puerta": Vector3(0, -10, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35), "brazo_*0": Vector3(60, 0, -10), "brazo_*1": Vector3(20, 0, -10), "e:boca": Vector3(1.2, 1.1, 1)})], [0.8, Salon._am({"puerta": Vector3(0, 0, 0), "cuerpo": Vector3(-9, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.4), "brazo_*0": Vector3(70, 0, -20), "brazo_*1": Vector3(30, 0, -10)})], [1.1, Salon._am({"puerta": Vector3(0, -60, 0), "cuerpo": Vector3(0, 0, 3), "brazo_*0": Vector3(10, 0, 10), "techo": Vector3(0, 3, 0)})], [1.6, {"puerta": Vector3(0, -10, 0), "cuerpo": Vector3(0, 0, -2), "techo": Vector3(0, -2, 0)}], [2.1 , {}]]]
			o["attack_b"] = [5.06 , [[0.0, {}], [0.4, Salon._am({"techo": Vector3(6, 0, 0), "p:techo": Vector3(0, 0.1, 0), "cejon_*": Vector3(0, 0, 20), "brazo_*0": Vector3(-30, 0, 40)})], [0.8, Salon._am({"p:techo": Vector3(0, 0.3, 0), "techo": Vector3(10, 0, 0), "brazo_*0": Vector3(-40, 0, 70), "pata_d0": Vector3(26, 0, 0), "e:pupila_*": Vector3(1.2, 1.2, 1.4)})], [1.0, Salon._am({"p:techo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "cuerpo": Vector3(-4, 0, 0), "brazo_*0": Vector3(30, 0, 20), "e:llama_1": Vector3(1.5, 2, 1.5), "e:llama_4": Vector3(1.5, 2, 1.5)})], [1.64, Salon._am({"cuerpo": Vector3(0, 16, -4), "brazo_*0": Vector3(20, 0, 50), "puerta": Vector3(0, -80, 0), "e:llama_0": Vector3(1.5, 2, 1.5)})], [2.27, Salon._am({"cuerpo": Vector3(0, -16, 4), "brazo_*0": Vector3(20, 0, 50), "puerta": Vector3(0, -80, 0), "e:llama_5": Vector3(1.5, 2, 1.5)})], [2.91, Salon._am({"p:techo": Vector3(0, 0.5, 0), "techo": Vector3(14, 0, 0), "cuerpo": Vector3(6, 0, 0), "brazo_*0": Vector3(-50, 0, 90), "brazo_*1": Vector3(-20, 0, 20), "e:boca": Vector3(1.2, 1.2, 1.4)})], [3.22, Salon._am({"p:techo": Vector3(0, -0.1, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.22, -0.15), "brazo_*0": Vector3(80, 0, 0), "brazo_*1": Vector3(20, 0, -20), "puerta": Vector3(0, -120, 0), "e:llama_2": Vector3(2, 3, 2), "e:llama_3": Vector3(2, 3, 2)})], [3.92, {"techo": Vector3(0, 4, 0), "cuerpo": Vector3(0, 0, 3), "puerta": Vector3(0, -20, 0)}], [4.43, {"techo": Vector3(0, -3, 0), "cuerpo": Vector3(0, 0, -1.5)}], [5.06 , {}]]]
	return _comunes(o, "cuerpo", cae, echa)

extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Las veinte criaturas de Mañana Mejora (Cumbres Eternas): los instrumentos que miden el tiempo, las cosas que quedaron listas para salir
## apenas aclarara y el temporal mismo. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"agua": ["membrana", "5aa4d4", 0.08, 1.0, 0.5, 0.0], "amarillo": ["cera", "ecc048", 0.35, 1.6, 1.0, 0.0],
	"azul": ["cera", "2c4c84", 0.3, 1.6, 1.0, 0.0], "bicho": ["piel_bicho", "8cac3c", 0.35, 2.2, 1.0, 0.0],
	"bicho_c": ["piel_bicho", "c4c05c", 0.35, 2.2, 1.0, 0.0], "blanco": ["cera", "f4f4ee", 0.35, 1.6, 1.0, 0.0],
	"bronce": ["bronce", "d0a040", 0.3, 2.0, 1.0, 0.9], "celeste": ["cera", "5c9cc8", 0.3, 1.6, 1.0, 0.0],
	"cobre": ["bronce", "b8683a", 0.3, 2.0, 1.0, 0.9], "cromo": ["hierro", "dce2e8", 0.18, 2.0, 1.0, 1.0],
	"cuero": ["cuero", "6a4426", 0.7, 2.2, 1.0, 0.0], "globo": ["membrana", "f4ecd8", 0.25, 1.0, 0.78, 0.0],
	"goma": ["cuero", "22242a", 0.85, 2.0, 1.0, 0.0], "hielo": ["membrana", "a8dcf4", 0.08, 1.0, 0.7, 0.0],
	"hierro": ["hierro", "5c5e66", 0.55, 2.4, 1.0, 0.8], "hierro_n": ["hierro", "24242c", 0.75, 2.4, 1.0, 0.5],
	"hueco": ["tela", "08080e", 1.0, 2.0, 1.0, 0.0], "madera": ["madera_tabla", "b88c5c", 0.8, 2.0, 1.0, 0.0],
	"madera_q": ["madera_viga", "4c3424", 0.95, 1.8, 1.0, 0.0], "marfil": ["colmillo", "f4ecd4", 0.35, 2.0, 1.0, 0.0],
	"naranja": ["cera", "e8843c", 0.35, 1.6, 1.0, 0.0], "niebla": ["membrana", "c8d4e4", 0.9, 1.0, 0.35, 0.0],
	"nube": ["pelaje", "eef2f6", 1.0, 1.4, 1.0, 0.0], "nube_g": ["pelaje", "8a94a6", 1.0, 1.4, 1.0, 0.0],
	"nube_n": ["pelaje", "3c4456", 1.0, 1.4, 1.0, 0.0], "papel": ["cera", "f6f0dc", 0.85, 1.6, 1.0, 0.0],
	"papel_r": ["cera", "c8402e", 0.8, 1.6, 1.0, 0.0], "pelo_b": ["pelaje", "f6f2ea", 0.95, 2.0, 1.0, 0.0],
	"pelo_n": ["pelaje", "4a3428", 0.98, 2.2, 1.0, 0.0], "pelo_s": ["pelaje", "a8683a", 0.98, 2.2, 1.0, 0.0],
	"piel_p": ["piel_bicho", "c8584c", 0.5, 2.2, 1.0, 0.0], "pluma_b": ["plumas", "f0f0ec", 0.85, 2.2, 1.0, 0.0],
	"pluma_g": ["plumas", "7c8494", 0.85, 2.2, 1.0, 0.0], "pluma_n": ["plumas", "282c38", 0.85, 2.2, 1.0, 0.0],
	"rana": ["piel_bicho", "5ca848", 0.35, 2.2, 1.0, 0.0], "rana_c": ["piel_bicho", "c8d88c", 0.35, 2.2, 1.0, 0.0],
	"rojo": ["cera", "c83a34", 0.35, 1.6, 1.0, 0.0], "soga": ["paja", "c8a468", 0.95, 3.0, 1.0, 0.0],
	"tela_a": ["tela", "3c6ca4", 0.95, 2.4, 1.0, 0.0], "tela_b": ["tela", "f0ece0", 0.95, 2.4, 1.0, 0.0],
	"tela_n": ["tela", "24242e", 0.95, 2.2, 1.0, 0.0], "tela_o": ["tela", "a88450", 0.95, 2.4, 1.0, 0.0],
	"tela_r": ["tela", "cc3c34", 0.95, 2.4, 1.0, 0.0], "tela_y": ["tela", "e8b84c", 0.95, 2.4, 1.0, 0.0],
	"vidrio": ["membrana", "d4ecf8", 0.05, 1.0, 0.3, 0.0], "zinc": ["hierro", "a4aeb6", 0.4, 2.0, 1.0, 0.8],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffd884", 3.4], "ojo_f": ["7cc8ff", 3.6], "brasa": ["ff7a30", 3.2], "rayo": ["c8a4ff", 4.2], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"manga_hambrienta", &"globo_sonda"]
const RASTREROS: Array[StringName] = [&"rana_de_frasco", &"carpa_desarmada", &"ciempies_pararrayos", &"reposera_mordelona", &"cocodrilo_acordeon", &"topo_sinfin", &"saltamontes_esqui", &"paraguas_dado_vuelta"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "manana_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"anemometro_brincon": _anemometro(l)
		&"manga_hambrienta": _manga(l)
		&"rana_de_frasco": _rana(l)
		&"tero_pluviometro": _tero(l)
		&"paraguas_dado_vuelta": _paraguas(l)
		&"oveja_cumulo": _oveja(l)
		&"carpa_desarmada": _carpa(l)
		&"barrilito_fiel": _barrilito(l)
		&"ciempies_pararrayos": _ciempies(l)
		&"reposera_mordelona": _reposera(l)
		&"cocodrilo_acordeon": _cocodrilo(l)
		&"altavoz_pregonero": _altavoz(l)
		&"buzon_lleno": _buzon(l)
		&"saltamontes_esqui": _saltamontes(l)
		&"globo_sonda": _globo(l)
		&"topo_sinfin": _topo(l)
		&"osa_estufa": _osa(l)
		&"pavo_almanaque": _pavo(l)
		&"casilla_de_persianas": _casilla(l)
		&"temporal_clavado": _temporal(l)

## Un par de ojos con su aro de bronce. `frente`: miran para adelante; si no, uno para cada lado.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", frente := true) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.75, r * 1.25], "bronce", NULO, Vector3(90, 0, 0) if frente else Vector3(0, 0, 90))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## Mide el viento a los saltos. Anotó tantas ráfagas seguidas que se olvidó de cómo se para.
static func _anemometro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.92, 0), NULO, "cono", [0.17, 0.13, 0.34, 14], "azul")
	_q(l, "cintura", "cuerpo", Vector3(0, -0.17, 0), NULO, "toro", [0.15, 0.2], "bronce")
	_q(l, "hombrera", "cuerpo", Vector3(0, 0.17, 0), NULO, "toro", [0.1, 0.15], "bronce")
	_q(l, "cuadrante", "cuerpo", Vector3(0, -0.02, -0.16), Vector3(-8, 0, 0), "cono", [0.11, 0.11, 0.03, 16], "blanco", NULO, Vector3(90, 0, 0))
	_q(l, "aguja", "cuadrante", Vector3(0, 0, -0.025), Vector3(0, 0, 40), "caja", [0.018, 0.15, 0.012], "rojo", Vector3(0, 0.04, 0))
	for k in 5:
		_q(l, "marca_%d" % k, "cuadrante", Vector3(0.085 * sin(k * 0.8 - 1.6), 0.085 * cos(k * 0.8 - 1.6), -0.02), NULO, "caja", [0.014, 0.03, 0.01], "hierro_n")
	_ojo(l, "cuerpo", Vector3(0.08, 0.15, -0.13), 0.042, "ojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.08, 0.21, -0.14), Vector3(0, 0, -16), "caja", [0.1, 0.025, 0.03], "hierro_n")
	_q(l, "mastil", "cuerpo", Vector3(0, 0.17, 0), NULO, "cono", [0.035, 0.03, 0.3, 8], "zinc", Vector3(0, 0.15, 0))
	_q(l, "buje", "mastil", Vector3(0, 0.32, 0), NULO, "esfera", [0.065, 0.12], "bronce")
	for k in 3:
		_q(l, "aspa_%d" % k, "buje", NULO, Vector3(0, 120 * k, 0), "cono", [0.016, 0.016, 0.44, 6], "zinc", Vector3(0, 0, -0.22), Vector3(90, 0, 0))
		_q(l, "cuchara_%d" % k, "aspa_%d" % k, Vector3(0, 0, -0.47), NULO, "esfera", [0.13, 0.24], "rojo", NULO, NULO, Vector3(0.6, 1, 1))
		_q(l, "hondo_%d" % k, "cuchara_%d" % k, Vector3(0.07, 0, 0), NULO, "cono", [0.1, 0.1, 0.02, 14], "hueco", NULO, Vector3(0, 0, 90))
	_q(l, "punta", "buje", Vector3(0, 0.06, 0), NULO, "cono", [0.03, 0.004, 0.16, 6], "bronce", Vector3(0, 0.07, 0))
	_q(l, "resorte_0", "cuerpo", Vector3(0, -0.25, 0), NULO, "toro", [0.075, 0.115], "cromo")
	for k in 4:
		_q(l, "espira_%d" % k, "resorte_0" if k == 0 else "espira_%d" % (k - 1), Vector3(0, -0.12, 0) if k == 0 else Vector3(0, -0.12, 0), Vector3(0, 50, (8 if k % 2 == 0 else -8)), "toro", [0.075, 0.115], "cromo")
		_q(l, "union_%d" % k, "espira_%d" % k, Vector3(0.09, 0.06, 0), Vector3(0, 0, 18), "cono", [0.018, 0.018, 0.13, 6], "cromo")
	_q(l, "pie", "espira_3", Vector3(0, -0.1, -0.03), Vector3(0, 160, 0), "caja", [0.2, 0.07, 0.36], "goma")
	_q(l, "suela", "pie", Vector3(0, -0.045, 0), NULO, "caja", [0.24, 0.03, 0.4], "hierro_n")
	_q(l, "brazo_*", "cuerpo", Vector3(0.17, 0.06, 0), Vector3(24, 0, 34), "cono", [0.02, 0.026, 0.26, 8], "zinc", Vector3(0, -0.12, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.25, 0), Vector3(50, 0, -20), "cono", [0.018, 0.02, 0.22, 8], "zinc", Vector3(0, -0.1, 0))
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.23, 0), NULO, "esfera", [0.055, 0.1], "tela_r")
	_q(l, "cola", "cuerpo", Vector3(0, 0, 0.16), NULO, "cono", [0.02, 0.02, 0.3, 6], "zinc", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "timon", "cola", Vector3(0, 0.03, 0.3), NULO, "prisma", [0.26, 0.24, 0.02], "amarillo", NULO, Vector3(0, 90, 0))
	Salon._corona(l, "mastil", Vector3(0, 0.62, 0), 0.12)


## La manga del aeródromo, rayada, abierta de par en par. Hace años que no le entra nada que no sea viento.
static func _manga(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.45, -0.35), NULO, "toro", [0.27, 0.32], "cromo", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "cuerpo", Vector3(0, 0, 0.05), NULO, "cono", [0.26, 0.26, 0.03, 18], "hueco", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "diente_%d" % k, "cuerpo", Vector3(0.25 * sin(k * 0.785), 0.25 * cos(k * 0.785), -0.02), Vector3(0, 0, -45 * k + 180), "cono", [0.04, 0.004, 0.13, 6], "marfil", Vector3(0, 0.05, 0))
	_q(l, "labio", "cuerpo", Vector3(0, -0.3, -0.03), Vector3(20, 0, 0), "caja", [0.3, 0.05, 0.07], "rojo")
	_ojo(l, "cuerpo", Vector3(0.15, 0.34, -0.02), 0.055, "ojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.15, 0.42, -0.03), Vector3(0, 0, -20), "caja", [0.14, 0.03, 0.05], "hierro")
	for k in 6:
		_q(l, "pano_%d" % k, "cuerpo" if k == 0 else "pano_%d" % (k - 1), Vector3(0, 0, 0.02) if k == 0 else Vector3(0, 0, 0.26), Vector3((-4 if k == 0 else 3), 0, 0), "cono", [0.3 - 0.028 * k, 0.272 - 0.028 * k, 0.27, 16], ["tela_r","tela_b"][k%2], Vector3(0, 0, 0.135), Vector3(90, 0, 0))
		_q(l, "costura_%d" % k, "pano_%d" % k, Vector3(0, 0, 0.25), NULO, "toro", [0.262 - 0.028 * k, 0.284 - 0.028 * k], "tela_n", NULO, Vector3(90, 0, 0))
	for k in 5:
		_q(l, "fleco_%d" % k, "pano_5", Vector3(0.11 * sin(k * 1.256), 0.11 * cos(k * 1.256), 0.27), Vector3(-14 * cos(k * 1.256), 14 * sin(k * 1.256), 0), "caja", [0.07, 0.012, 0.3], ["tela_r","tela_b","tela_r","tela_b","tela_r"][k], Vector3(0, 0, 0.15))
	_q(l, "aleta_*", "pano_1", Vector3(0.22, 0.06, 0.1), Vector3(0, -24, 14), "prisma", [0.24, 0.34, 0.014], "tela_r", Vector3(0.15, 0, 0.04), Vector3(0, 0, -90))
	_q(l, "giratorio", "cuerpo", Vector3(0, -0.34, 0.04), NULO, "esfera", [0.05, 0.09], "bronce")
	_q(l, "mastil", "giratorio", Vector3(0, -0.04, 0), Vector3(-20, 0, 0), "cono", [0.03, 0.03, 0.5, 8], "zinc", Vector3(0, -0.24, 0))
	_q(l, "quiebre", "mastil", Vector3(0, -0.48, 0), Vector3(0, 0, 26), "cono", [0.0, 0.034, 0.14, 6], "madera", Vector3(0, -0.06, 0))
	_q(l, "brida_*", "cuerpo", Vector3(0.24, -0.18, 0.04), Vector3(0, 0, -32), "cono", [0.008, 0.008, 0.28, 5], "soga", Vector3(0, -0.13, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.62, 0.05), 0.14)


## En el frasco tenía una escalerita: si subía, buen tiempo. Hace veintitrés años que le dicen que suba.
static func _rana(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, -0.02), Vector3(10, 0, 0), "esfera", [0.24, 0.4], "rana", NULO, NULO, Vector3(1.1, 0.85, 1.2))
	_q(l, "panza", "cuerpo", Vector3(0, -0.08, -0.05), NULO, "esfera", [0.2, 0.32], "rana_c", NULO, NULO, Vector3(1.1, 0.8, 1.15))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.12, -0.24), Vector3(-10, 0, 0), "esfera", [0.2, 0.28], "rana", NULO, NULO, Vector3(1.2, 0.8, 1))
	_q(l, "quijada", "cabeza", Vector3(0, -0.06, -0.04), Vector3(4, 0, 0), "esfera", [0.18, 0.18], "rana_c", NULO, NULO, Vector3(1.25, 0.55, 1.05))
	_q(l, "labio", "cabeza", Vector3(0, -0.03, -0.2), NULO, "caja", [0.26, 0.012, 0.03], "hueco")
	_q(l, "buche", "quijada", Vector3(0, -0.06, -0.04), NULO, "esfera", [0.1, 0.16], "rana_c")
	_q(l, "globo_*", "cabeza", Vector3(0.13, 0.12, -0.05), NULO, "esfera", [0.08, 0.14], "rana")
	_ojo(l, "cabeza", Vector3(0.14, 0.14, -0.1), 0.05, "ojo")
	_q(l, "lengua", "quijada", Vector3(0, 0.02, -0.1), NULO, "caja", [0.07, 0.02, 0.16], "rojo", Vector3(0, 0, 0.04))
	_q(l, "frasco", "cuerpo", Vector3(0, 0.12, 0.2), Vector3(62, 0, 0), "cono", [0.3, 0.3, 0.56, 20], "vidrio", Vector3(0, 0.14, 0))
	_q(l, "boca_f", "frasco", Vector3(0, -0.15, 0), NULO, "toro", [0.27, 0.32], "vidrio")
	_q(l, "fondo_f", "frasco", Vector3(0, 0.43, 0), NULO, "cono", [0.3, 0.27, 0.04, 20], "vidrio")
	_q(l, "aguita", "frasco", Vector3(0, 0.3, 0), NULO, "cono", [0.27, 0.27, 0.18, 20], "agua")
	_q(l, "escalera", "frasco", Vector3(0, 0.1, 0), Vector3(0, 0, 8), "caja", [0.02, 0.02, 0.02], "madera")
	_q(l, "larguero_*", "escalera", Vector3(0.07, 0.06, 0), NULO, "caja", [0.022, 0.46, 0.022], "madera")
	for k in 5:
		_q(l, "peldano_%d" % k, "escalera", Vector3(0, -0.12 + 0.09 * k, 0), NULO, "caja", [0.14, 0.02, 0.02], "madera")
	_q(l, "etiqueta", "frasco", Vector3(0, 0.16, -0.3), Vector3(0, 0, -6), "caja", [0.2, 0.14, 0.012], "papel")
	_q(l, "trazo_0", "etiqueta", Vector3(0, 0.03, -0.01), NULO, "caja", [0.14, 0.014, 0.008], "hierro_n")
	_q(l, "trazo_1", "etiqueta", Vector3(0, -0.02, -0.01), NULO, "caja", [0.1, 0.014, 0.008], "rojo")
	_q(l, "piedrita_0", "frasco", Vector3(0.1, 0.38, 0.06), NULO, "esfera", [0.05, 0.08], "zinc")
	_q(l, "piedrita_1", "frasco", Vector3(-0.08, 0.39, -0.04), NULO, "esfera", [0.04, 0.07], "blanco")
	for k in 1:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.08, -0.18), Vector3(14, 0, 20), 0.2, 0.055, 0.04, "rana")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.18, 0), Vector3(-24, 0, -14), 0.12, 0.04, 0.03, "rana")
		_q(l, "mano_*%d" % k, "cana_*%d" % k, Vector3(0, -0.11, -0.05), Vector3(4, 0, 0), "caja", [0.14, 0.025, 0.15], "rana_c")
	_q(l, "muslo_*", "cuerpo", Vector3(0.22, -0.06, 0.14), Vector3(-58, 0, 18), "cono", [0.07, 0.09, 0.34, 10], "rana", Vector3(0, -0.14, 0))
	_q(l, "zanco_*", "muslo_*", Vector3(0, -0.3, 0), Vector3(116, 0, -14), "cono", [0.04, 0.06, 0.32, 10], "rana", Vector3(0, -0.14, 0))
	_q(l, "pie_*", "zanco_*", Vector3(0, -0.27, 0), Vector3(-62, 0, 0), "caja", [0.17, 0.025, 0.26], "rana_c", Vector3(0, -0.01, -0.08))
	Salon._corona(l, "cabeza", Vector3(0, 0.4, 0), 0.11)


## Junta en el tubo lo que llovió y lo grita a la hora de la siesta. Como siempre llueve, siempre es la hora de la siesta.
static func _tero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.02, 0.04), Vector3(-24, 0, 0), "esfera", [0.17, 0.34], "pluma_g", NULO, NULO, Vector3(1, 0.9, 1.6))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.02, -0.16), NULO, "esfera", [0.14, 0.26], "pluma_b")
	_q(l, "pechera", "pecho", Vector3(0, 0.03, -0.08), NULO, "esfera", [0.1, 0.18], "pluma_n")
	_q(l, "tubo", "cuerpo", Vector3(0, 0.12, 0.02), Vector3(24, 0, 0), "cono", [0.09, 0.09, 0.52, 16], "vidrio", Vector3(0, 0.22, 0))
	_q(l, "agua_t", "tubo", Vector3(0, 0.0, 0), NULO, "cono", [0.078, 0.078, 0.24, 16], "agua", Vector3(0, 0.1, 0))
	_q(l, "embudo", "tubo", Vector3(0, 0.48, 0), NULO, "cono", [0.08, 0.22, 0.16, 18], "cobre", Vector3(0, 0.06, 0))
	_q(l, "borde", "embudo", Vector3(0, 0.14, 0), NULO, "toro", [0.2, 0.235], "bronce")
	for k in 5:
		_q(l, "raya_%d" % k, "tubo", Vector3(0, 0.04 + 0.08 * k, -0.092), NULO, "caja", [(0.09 if k % 2 == 0 else 0.05), 0.012, 0.01], "rojo")
	_q(l, "regla", "tubo", Vector3(0.1, 0.22, 0), NULO, "caja", [0.012, 0.5, 0.05], "amarillo")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.26), Vector3(6, 0, 0), "cono", [0.06, 0.05, 0.24, 10], "pluma_b", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, -0.02), Vector3(18, 0, 0), "esfera", [0.09, 0.16], "pluma_g", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "antifaz", "cabeza", Vector3(0, 0.0, -0.06), NULO, "esfera", [0.075, 0.12], "pluma_n")
	_q(l, "copete", "cabeza", Vector3(0, 0.05, 0.07), Vector3(-54, 0, 0), "cono", [0.022, 0.002, 0.26, 6], "pluma_n", Vector3(0, 0.12, 0))
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.09), Vector3(-90, 0, 0), "cono", [0.028, 0.004, 0.2, 8], "rojo", Vector3(0, 0.09, 0))
	_ojo(l, "cabeza", Vector3(0.06, 0.03, -0.06), 0.026, "ojo", false)
	for k in 3:
		_q(l, "ala_*%d" % k, "cuerpo" if k == 0 else "ala_*%d" % (k - 1), Vector3(0.13, 0.05, -0.08) if k == 0 else Vector3(0.0, -0.02, 0.2), Vector3((0 if k == 0 else 6), (14 if k == 0 else -4), (-66 if k == 0 else 0)), "caja", [0.26 - 0.05 * k, 0.022, 0.24], ["pluma_g","pluma_n","pluma_b"][k], Vector3(0.1, 0, 0.04))
	_q(l, "espolon_*", "ala_*0", Vector3(0.24, 0, -0.08), Vector3(0, 0, -70), "cono", [0.02, 0.003, 0.12, 6], "rojo", Vector3(0, 0.05, 0))
	_q(l, "cola", "cuerpo", Vector3(0, 0.02, 0.26), Vector3(16, 0, 0), "caja", [0.16, 0.02, 0.24], "pluma_b", Vector3(0, 0, 0.1))
	_q(l, "cola_b", "cola", Vector3(0, 0.004, 0.2), NULO, "caja", [0.18, 0.02, 0.08], "pluma_n")
	for k in 1:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.08, -0.1, 0.06), Vector3(38, 0, 0), 0.46, 0.028, 0.02, "rojo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.45, 0), Vector3(-30, 0, 0), 0.47, 0.02, 0.018, "rojo")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.46, -0.04), Vector3(16, 0, 0), "caja", [0.03, 0.02, 0.18], "rojo")
		_q(l, "dedo_*%d" % k, "pie_*%d" % k, Vector3(0.035, 0, -0.01), Vector3(0, -34, 0), "caja", [0.022, 0.02, 0.15], "rojo")
		_q(l, "dedob_*%d" % k, "pie_*%d" % k, Vector3(-0.035, 0, -0.01), Vector3(0, 34, 0), "caja", [0.022, 0.02, 0.15], "rojo")
	Salon._corona(l, "tubo", Vector3(0, 0.86, 0), 0.12)


## Se dio vuelta en la primera ráfaga y aprendió a caminar con las varillas. Ya no cubre a nadie: junta.
static func _paraguas(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0), NULO, "cono", [0.34, 0.09, 0.2, 8], "tela_n")
	_q(l, "regaton", "cuerpo", Vector3(0, -0.12, 0), NULO, "cono", [0.004, 0.03, 0.16, 6], "cromo")
	for k in 8:
		_q(l, "petalo_%d" % k, "cuerpo", Vector3(0.27 * sin(k * 0.785), -0.06, 0.27 * cos(k * 0.785)), Vector3(0, 45 * k, 0), "prisma", [0.3, 0.3, 0.016], ["tela_n","tela_a"][k%2], Vector3(0, 0.12, 0.09), Vector3(34, 0, 0))
		_q(l, "varilla_%d" % k, "cuerpo", Vector3(0.1 * sin(k * 0.785), -0.04, 0.1 * cos(k * 0.785)), Vector3(62, 45 * k, 0), "cono", [0.01, 0.008, 0.42, 5], "cromo", Vector3(0, 0.2, 0))
		_q(l, "puntita_%d" % k, "varilla_%d" % k, Vector3(0, 0.41, 0), NULO, "esfera", [0.018], "bronce")
	_q(l, "charco", "cuerpo", Vector3(0, 0.07, 0), NULO, "cono", [0.22, 0.22, 0.02, 16], "agua")
	_q(l, "cana", "cuerpo", Vector3(0, 0.06, 0), Vector3(-10, 0, 0), "cono", [0.024, 0.022, 0.44, 8], "madera", Vector3(0, 0.22, 0))
	_q(l, "corredera", "cana", Vector3(0, 0.14, 0), NULO, "cono", [0.045, 0.045, 0.08, 10], "cromo")
	for k in 5:
		_q(l, "curva_%d" % k, "cana" if k == 0 else "curva_%d" % (k - 1), Vector3(0, 0.43, 0) if k == 0 else Vector3(0, 0.1, 0), Vector3((20 if k == 0 else 34), 0, 0), "cono", [0.03, 0.032, 0.12, 8], "madera_q", Vector3(0, 0.055, 0))
	_q(l, "trompa", "curva_4", Vector3(0, 0.1, 0), NULO, "cono", [0.036, 0.03, 0.06, 8], "bronce")
	_q(l, "boca", "trompa", Vector3(0, 0.036, 0), NULO, "cono", [0.026, 0.026, 0.012, 10], "hueco")
	_ojo(l, "curva_1", Vector3(0.05, 0.06, 0), 0.034, "ojo_f", false)
	_q(l, "correa", "cana", Vector3(0.02, 0.3, 0), Vector3(0, 0, -16), "caja", [0.02, 0.2, 0.03], "cuero", Vector3(0, -0.09, 0))
	_q(l, "broche", "correa", Vector3(0, -0.19, 0), NULO, "esfera", [0.02], "bronce")
	for k in 4:
		Salon._zanca(l, k, Vector3(0.2, -0.04, -0.21 + 0.14 * k), 38 - 26 * k, 52.0, 0.28, 0.62, 0.026, "cromo")
		_q(l, "taco_*%d" % k, "cana_*%d" % k, Vector3(0, 0.61, 0), NULO, "esfera", [0.03], "goma")
	_q(l, "goterita_*", "cuerpo", Vector3(0.25, -0.12, -0.16), NULO, "cono", [0.03, 0.002, 0.09, 6], "agua")
	Salon._corona(l, "cana", Vector3(0, 0.74, -0.1), 0.12)


## Se escapó del rebaño de arriba. Pasta niebla, bala bajito y tiene los cuernos cargados.
static func _oveja(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.76, 0.06), NULO, "esfera", [0.32, 0.56], "nube", NULO, NULO, Vector3(1.05, 1, 1.35))
	for k in 9:
		_q(l, "copo_%d" % k, "cuerpo", Vector3(0.27 * sin(k * 2.4), 0.1 + 0.14 * cos(k * 1.7), -0.32 + 0.08 * k), NULO, "esfera", [0.17 + 0.03 * (k % 3), 0.3], ["nube","nube","nube_g"][k%3])
	_q(l, "barriga", "cuerpo", Vector3(0, -0.17, 0), NULO, "esfera", [0.26, 0.34], "nube_g", NULO, NULO, Vector3(1, 0.8, 1.4))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.38), Vector3(30, 0, 0), "esfera", [0.15, 0.26], "nube")
	_q(l, "cabeza", "cuello", Vector3(0, 0.08, -0.14), Vector3(-20, 0, 0), "esfera", [0.12, 0.24], "tela_n", NULO, NULO, Vector3(0.85, 1, 1.25))
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.13), NULO, "esfera", [0.075, 0.12], "nube_n")
	_q(l, "boca", "hocico", Vector3(0, -0.03, -0.06), NULO, "caja", [0.07, 0.012, 0.02], "hueco")
	_q(l, "flequillo", "cabeza", Vector3(0, 0.1, -0.02), NULO, "esfera", [0.1, 0.14], "nube")
	_ojo(l, "cabeza", Vector3(0.075, 0.03, -0.1), 0.03, "ojo_f")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.04, 0.02), Vector3(0, 0, -28), "cono", [0.03, 0.012, 0.16, 8], "tela_n", Vector3(0, 0.07, 0), Vector3(0, 0, -60))
	_q(l, "cuerno_*", "cabeza", Vector3(0.08, 0.12, 0.02), Vector3(-10, 0, -40), "caja", [0.035, 0.16, 0.035], "rayo", Vector3(0, 0.07, 0))
	_q(l, "cuernob_*", "cuerno_*", Vector3(0, 0.14, 0), Vector3(0, 0, 70), "caja", [0.03, 0.13, 0.03], "rayo", Vector3(0, 0.055, 0))
	_q(l, "cuernoc_*", "cuernob_*", Vector3(0, 0.11, 0), Vector3(0, 0, -74), "cono", [0.02, 0.002, 0.16, 6], "rayo", Vector3(0, 0.07, 0))
	_q(l, "collar", "cuello", Vector3(0, -0.02, -0.06), Vector3(40, 0, 0), "toro", [0.12, 0.15], "cuero")
	_q(l, "cencerro", "collar", Vector3(0, -0.02, -0.15), Vector3(-30, 0, 0), "cono", [0.055, 0.03, 0.1, 8], "cobre", Vector3(0, -0.05, 0))
	_q(l, "rabo", "cuerpo", Vector3(0, 0.06, 0.44), NULO, "esfera", [0.1, 0.18], "nube")
	_q(l, "rabito", "rabo", Vector3(0, 0.03, 0.09), NULO, "esfera", [0.06, 0.11], "nube_g")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.16, -0.24, -0.24 + 0.46 * k), Vector3(0, 0, 4), 0.24, 0.045, 0.036, "tela_n")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.23, 0), Vector3(0, 0, -4), 0.22, 0.036, 0.03, "tela_n")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.23, -0.01), NULO, "cono", [0.045, 0.035, 0.06, 8], "hierro_n")
	for k in 4:
		_q(l, "gota_%d" % k, "barriga", Vector3(-0.15 + 0.1 * k, -0.2, -0.2 + 0.13 * k), NULO, "cono", [0.018, 0.002, 0.1, 6], "agua")
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0), 0.12)


## La carpa de la partida de búsqueda, armada para salir a la mañana siguiente. Se cansó de esperar y salió sola.
static func _carpa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.52, 0.1), NULO, "prisma", [1.1, 0.84, 1.3], "tela_o", Vector3(0, 0.18, 0))
	_q(l, "piso_c", "cuerpo", Vector3(0, -0.25, 0), NULO, "caja", [1.06, 0.05, 1.28], "goma")
	_q(l, "cumbrera", "cuerpo", Vector3(0, 0.6, 0), NULO, "cono", [0.03, 0.03, 1.44, 8], "madera", NULO, Vector3(90, 0, 0))
	_q(l, "parante", "cuerpo", Vector3(0, 0.18, -0.67), NULO, "cono", [0.026, 0.026, 0.86, 8], "madera")
	_q(l, "hondo", "cuerpo", Vector3(0, 0.1, -0.645), NULO, "prisma", [0.7, 0.62, 0.03], "hueco")
	_q(l, "solapa_*", "cuerpo", Vector3(0.02, 0.14, -0.67), Vector3(0, -14, 0), "prisma", [0.5, 0.7, 0.02], "tela_o", Vector3(0.24, -0.02, 0))
	_q(l, "ribete_*", "solapa_*", Vector3(0.0, -0.02, -0.014), NULO, "caja", [0.03, 0.62, 0.012], "rojo")
	for k in 5:
		_q(l, "diente_*%d" % k, "hondo", Vector3(0.05 + 0.055 * k, 0.18 - 0.105 * k, -0.03), Vector3(0, 0, -39), "cono", [0.026, 0.003, 0.1, 6], "zinc", NULO, Vector3(0, 0, 140))
	_q(l, "saco", "hondo", Vector3(0, -0.24, -0.1), Vector3(14, 0, 0), "cono", [0.12, 0.12, 0.4, 14], "tela_r", NULO, Vector3(90, 0, 0))
	_q(l, "vuelta_s", "saco", Vector3(0, 0, -0.2), NULO, "toro", [0.05, 0.11], "tela_y", NULO, Vector3(90, 0, 0))
	_q(l, "pupila_*", "hondo", Vector3(0.11, 0.02, -0.02), NULO, "esfera", [0.045], "ojo")
	_q(l, "farol", "cumbrera", Vector3(0, -0.12, -0.76), NULO, "cono", [0.05, 0.05, 0.1, 8], "bronce")
	_q(l, "luz_f", "farol", Vector3(0, 0, -0.0), NULO, "esfera", [0.055], "brasa")
	_q(l, "parche_0", "cuerpo", Vector3(0.37, 0.12, -0.1), Vector3(0, 0, 53), "caja", [0.24, 0.02, 0.26], "tela_a")
	_q(l, "parche_1", "cuerpo", Vector3(-0.3, 0.24, 0.3), Vector3(0, 0, -53), "caja", [0.2, 0.02, 0.18], "tela_r")
	_q(l, "nieve_0", "cuerpo", Vector3(0.16, 0.52, 0.24), Vector3(0, 0, -54), "esfera", [0.2, 0.1], "nube", NULO, NULO, Vector3(1, 1, 2))
	_q(l, "nieve_1", "cuerpo", Vector3(-0.18, 0.5, -0.12), Vector3(0, 0, 54), "esfera", [0.2, 0.1], "nube", NULO, NULO, Vector3(1, 1, 1.6))
	for k in 3:
		_q(l, "viento_*%d" % k, "cuerpo", Vector3(0.42, -0.04, -0.5 + 0.5 * k), Vector3(0, 0, 50), "cono", [0.012, 0.012, 0.42, 5], "soga", Vector3(0, -0.2, 0))
		_q(l, "pata_*%d" % k, "viento_*%d" % k, Vector3(0, -0.4, 0), Vector3(0, 0, -44), "cono", [0.012, 0.036, 0.3, 6], "madera_q", Vector3(0, -0.11, 0))
		_q(l, "cabo_*%d" % k, "pata_*%d" % k, Vector3(0, 0.05, 0), NULO, "cono", [0.044, 0.044, 0.05, 8], "zinc")
	_q(l, "mochila", "cuerpo", Vector3(0, 0.02, 0.74), Vector3(8, 0, 0), "caja", [0.44, 0.42, 0.22], "tela_a")
	_q(l, "rollo", "mochila", Vector3(0, 0.26, 0), NULO, "cono", [0.08, 0.08, 0.5, 12], "tela_y", NULO, Vector3(0, 0, 90))
	_q(l, "tacho", "mochila", Vector3(0.26, -0.06, 0), NULO, "cono", [0.07, 0.06, 0.12, 12], "cromo")
	Salon._corona(l, "cumbrera", Vector3(0, 0.34, 0), 0.2)


## Le ataron el barrilito al cuello y le dijeron «mañana salís». Es un perro. Lo sigue creyendo todas las mañanas.
static func _barrilito(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.74, 0.1), NULO, "esfera", [0.27, 0.5], "pelo_s", NULO, NULO, Vector3(1, 1, 1.55))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.03, -0.3), NULO, "esfera", [0.25, 0.46], "pelo_b", NULO, NULO, Vector3(1, 1.1, 0.9))
	_q(l, "manta", "cuerpo", Vector3(0, 0.06, 0.12), NULO, "esfera", [0.285, 0.5], "tela_r", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "cruz_a", "manta", Vector3(0, 0.25, 0), NULO, "caja", [0.06, 0.02, 0.24], "blanco")
	_q(l, "cruz_b", "manta", Vector3(0, 0.25, 0), NULO, "caja", [0.24, 0.02, 0.06], "blanco")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.16, -0.42), Vector3(24, 0, 0), "cono", [0.18, 0.15, 0.24, 12], "pelo_b", Vector3(0, 0.06, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.06), Vector3(-22, 0, 0), "esfera", [0.17, 0.3], "pelo_s", NULO, NULO, Vector3(1.05, 1, 1.05))
	_q(l, "frente", "cabeza", Vector3(0, 0.05, -0.07), NULO, "esfera", [0.09, 0.2], "pelo_b")
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.17), NULO, "esfera", [0.105, 0.18], "pelo_b", NULO, NULO, Vector3(1, 0.9, 1.2))
	_q(l, "trufa", "hocico", Vector3(0, 0.04, -0.12), NULO, "esfera", [0.04, 0.06], "hierro_n")
	_q(l, "belfo_*", "hocico", Vector3(0.07, -0.05, -0.03), Vector3(0, 0, -10), "caja", [0.05, 0.14, 0.14], "pelo_b")
	_q(l, "quijada", "hocico", Vector3(0, -0.07, 0.02), Vector3(6, 0, 0), "caja", [0.12, 0.04, 0.17], "pelo_b", Vector3(0, 0, -0.04))
	_q(l, "lengua", "quijada", Vector3(0, 0.01, -0.1), Vector3(-30, 0, 0), "caja", [0.07, 0.015, 0.14], "rojo", Vector3(0, 0, -0.05))
	_q(l, "colmillo_*", "quijada", Vector3(0.045, 0.05, -0.1), NULO, "cono", [0.014, 0.002, 0.06, 6], "marfil")
	_ojo(l, "cabeza", Vector3(0.08, 0.05, -0.14), 0.028, "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.08, 0.1, -0.14), Vector3(0, 0, 14), "caja", [0.08, 0.025, 0.04], "pelo_n")
	_q(l, "oreja_*", "cabeza", Vector3(0.15, 0.08, 0.02), Vector3(0, 0, 16), "caja", [0.05, 0.22, 0.14], "pelo_n", Vector3(0.02, -0.09, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.02, -0.02), Vector3(-14, 0, 0), "toro", [0.16, 0.2], "cuero")
	_q(l, "barril", "collar", Vector3(0, -0.16, -0.17), NULO, "cono", [0.1, 0.1, 0.28, 14], "madera", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "fleje_%d" % k, "barril", Vector3(-0.1 + 0.1 * k, 0, 0), NULO, "toro", [0.095, 0.118], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "canilla", "barril", Vector3(0.0, -0.02, -0.11), NULO, "cono", [0.018, 0.018, 0.07, 8], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "tapa_*", "barril", Vector3(0.145, 0, 0), NULO, "cono", [0.085, 0.085, 0.012, 14], "madera_q", NULO, Vector3(0, 0, 90))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.14, -0.34 + 0.68 * k), Vector3(4 - 10 * k, 0, 3), 0.32, 0.085, 0.065, "pelo_s")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.3, 0), Vector3((-2 + 12 * k), 0, -3), 0.28, 0.065, 0.06, "pelo_b")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.28, -0.03), NULO, "esfera", [0.075, 0.09], "pelo_b", NULO, NULO, Vector3(1, 1, 1.3))
	for k in 3:
		_q(l, "rabo_%d" % k, "cuerpo" if k == 0 else "rabo_%d" % (k - 1), Vector3(0, 0.12, 0.38) if k == 0 else Vector3(0, 0, 0.17), Vector3((-30 if k == 0 else 16), 0, 0), "esfera", [0.075 - 0.008 * k, 0.13], ["pelo_s","pelo_s","pelo_b"][k], Vector3(0, 0, 0.08), NULO, Vector3(1, 1, 1.7))
	_q(l, "nieve_l", "cuerpo", Vector3(0.05, 0.26, -0.12), NULO, "esfera", [0.13, 0.08], "nube")
	Salon._corona(l, "cabeza", Vector3(0, 0.42, 0.02), 0.13)


## Cada segmento espera su propio rayo. Se arrastra juntando los que cayeron en otra parte.
static func _ciempies(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, -0.55), NULO, "esfera", [0.22, 0.34], "azul", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "frente", "cuerpo", Vector3(0, 0.08, -0.1), NULO, "esfera", [0.15, 0.2], "bronce")
	_ojo(l, "cuerpo", Vector3(0.1, 0.07, -0.17), 0.045, "ojo_f")
	_q(l, "quijada_*", "cuerpo", Vector3(0.09, -0.08, -0.18), Vector3(0, 24, 0), "cono", [0.035, 0.004, 0.2, 8], "cobre", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cuerpo", Vector3(0.08, 0.16, -0.08), Vector3(-34, 0, -22), "cono", [0.012, 0.008, 0.36, 6], "cobre", Vector3(0, 0.18, 0))
	_q(l, "bolita_*", "antena_*", Vector3(0, 0.37, 0), NULO, "esfera", [0.036], "rayo")
	_q(l, "vara", "cuerpo", Vector3(0, 0.16, 0.04), NULO, "cono", [0.02, 0.014, 0.3, 8], "cobre", Vector3(0, 0.14, 0))
	_q(l, "bocha", "vara", Vector3(0, 0.3, 0), NULO, "esfera", [0.045, 0.08], "bronce")
	_q(l, "punta", "vara", Vector3(0, 0.33, 0), NULO, "cono", [0.018, 0.002, 0.18, 6], "cromo", Vector3(0, 0.09, 0))
	for k in 5:
		_q(l, "anillo_%d" % k, "cuerpo" if k == 0 else "anillo_%d" % (k - 1), Vector3(0, 0, 0.22) if k == 0 else Vector3(0, 0, 0.27), NULO, "esfera", [0.2 - 0.014 * k, 0.32 - 0.02 * k], ["zinc","azul"][k%2], Vector3(0, 0, 0.02), NULO, Vector3(1, 1, 1.1))
		_q(l, "aislador_%d" % k, "anillo_%d" % k, Vector3(0, 0.14 - 0.01 * k, 0.02), NULO, "cono", [0.07, 0.05, 0.07, 10], "blanco")
		_q(l, "varita_%d" % k, "aislador_%d" % k, Vector3(0, 0.03, 0), NULO, "cono", [0.016, 0.012, 0.26 - 0.02 * k, 8], "cobre", Vector3(0, 0.12, 0))
		_q(l, "esferita_%d" % k, "varita_%d" % k, Vector3(0, 0.25 - 0.02 * k, 0), NULO, "esfera", [0.036, 0.066], "bronce")
		_q(l, "aguja_%d" % k, "varita_%d" % k, Vector3(0, 0.28 - 0.02 * k, 0), NULO, "cono", [0.014, 0.002, 0.14, 6], "cromo", Vector3(0, 0.06, 0))
		_q(l, "pata_*%d" % k, "anillo_%d" % k, Vector3(0.14 - 0.01 * k, -0.05, 0.02), Vector3(0, 0, 48), "cono", [0.016, 0.022, 0.2, 6], "cobre", Vector3(0, -0.09, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.19, 0), Vector3(0, 0, -44), "cono", [0.006, 0.016, 0.2, 6], "cobre", Vector3(0, -0.09, 0))
	for k in 2:
		_q(l, "patita_*%d" % k, "cuerpo", Vector3(0.16, -0.06, -0.1 + 0.14 * k), Vector3(0, 0, 44), "cono", [0.018, 0.024, 0.2, 6], "cobre", Vector3(0, -0.09, 0))
		_q(l, "patitab_*%d" % k, "patita_*%d" % k, Vector3(0, -0.19, 0), Vector3(0, 0, -40), "cono", [0.006, 0.018, 0.2, 6], "cobre", Vector3(0, -0.09, 0))
	_q(l, "cable", "anillo_4", Vector3(0, 0, 0.16), Vector3(-12, 0, 0), "cono", [0.014, 0.014, 0.34, 6], "goma", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "jabalina", "cable", Vector3(0, 0, 0.33), Vector3(-20, 0, 0), "cono", [0.0, 0.03, 0.18, 6], "cobre", Vector3(0, 0, 0.08), Vector3(-90, 0, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.7, 0.04), 0.12)


## Bonifacio la trajo para la playa que iba a haber cuando aclarara. Se le cerró en los dedos a medio pueblo.
static func _reposera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0.3), NULO, "cono", [0.03, 0.03, 0.72, 10], "madera_q", NULO, Vector3(0, 0, 90))
	_q(l, "perno_*", "cuerpo", Vector3(0.37, 0, 0), NULO, "cono", [0.05, 0.05, 0.03, 10], "cromo", NULO, Vector3(0, 0, 90))
	_q(l, "asiento", "cuerpo", Vector3(0, 0.0, 0), Vector3(6, 0, 0), "caja", [0.6, 0.03, 0.06], "madera_q", Vector3(0, 0, -0.02))
	_q(l, "larguero_*", "asiento", Vector3(0.31, 0, 0), NULO, "caja", [0.05, 0.06, 1.0], "madera", Vector3(0, 0, -0.48))
	for k in 5:
		_q(l, "pano_%d" % k, "asiento", Vector3(0, -0.02, -0.12 - 0.17 * k), Vector3(-3 + k, 0, 0), "caja", [0.56, 0.02, 0.175], ["tela_a","tela_b"][k%2])
	_q(l, "travesano", "asiento", Vector3(0, 0, -0.95), NULO, "cono", [0.03, 0.03, 0.64, 8], "madera", NULO, Vector3(0, 0, 90))
	for k in 6:
		_q(l, "diente_%d" % k, "asiento", Vector3(-0.25 + 0.1 * k, 0.05, -0.95), NULO, "cono", [0.03, 0.003, 0.13, 6], "marfil")
	_q(l, "respaldo", "cuerpo", Vector3(0, 0.05, 0), Vector3(34, 0, 0), "caja", [0.6, 0.03, 0.06], "madera_q", Vector3(0, 0, -0.02))
	_q(l, "brazo_l_*", "respaldo", Vector3(0.27, 0, 0), NULO, "caja", [0.05, 0.06, 1.06], "madera", Vector3(0, 0, -0.51))
	for k in 5:
		_q(l, "lona_%d" % k, "respaldo", Vector3(0, 0.02, -0.12 - 0.18 * k), Vector3(3 - k, 0, 0), "caja", [0.5, 0.02, 0.185], ["tela_b","tela_a"][k%2])
	_q(l, "cabezal", "respaldo", Vector3(0, 0.05, -0.9), NULO, "cono", [0.075, 0.075, 0.5, 12], "tela_y", NULO, Vector3(0, 0, 90))
	_q(l, "barra", "respaldo", Vector3(0, 0, -1.02), NULO, "cono", [0.03, 0.03, 0.56, 8], "madera", NULO, Vector3(0, 0, 90))
	for k in 6:
		_q(l, "colmillo_%d" % k, "respaldo", Vector3(-0.225 + 0.09 * k, -0.06, -1.02), NULO, "cono", [0.003, 0.03, 0.14, 6], "marfil")
	_ojo(l, "respaldo", Vector3(0.17, 0.09, -0.72), 0.05, "ojo")
	_q(l, "ceja_*", "respaldo", Vector3(0.17, 0.16, -0.72), Vector3(0, 0, -20), "caja", [0.15, 0.03, 0.07], "madera_q")
	for k in 2:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.35, -0.02, -0.14 - 0.0 * k), Vector3((-40 if k == 0 else 36), 0, 0), "caja", [0.045, 0.62, 0.045], "madera", Vector3(0, -0.29, 0))
		_q(l, "taco_*%d" % k, "pata_*%d" % k, Vector3(0, -0.6, 0), Vector3((40 if k == 0 else -36), 0, 0), "caja", [0.09, 0.05, 0.12], "goma")
	_q(l, "tiras_*", "respaldo", Vector3(0.27, -0.06, -0.2), NULO, "cono", [0.01, 0.01, 0.3, 5], "soga", Vector3(0, -0.13, 0))
	_q(l, "toalla", "asiento", Vector3(-0.32, 0.03, -0.3), Vector3(0, 0, 12), "caja", [0.02, 0.34, 0.26], "tela_r", Vector3(0, -0.15, 0))
	Salon._corona(l, "respaldo", Vector3(0, 0.42, -0.5), 0.13)


## El acordeón de la fiesta de mañana. Lo dejaron afuera, se congeló a mitad de un vals y ahora termina la nota con los dientes.
static func _cocodrilo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, -0.28), NULO, "caja", [0.5, 0.36, 0.3], "rojo")
	_q(l, "teclado", "cuerpo", Vector3(0.252, 0.02, 0), NULO, "caja", [0.02, 0.3, 0.26], "blanco")
	for k in 5:
		_q(l, "tecla_%d" % k, "teclado", Vector3(0.014, -0.11 + 0.055 * k, 0.03), NULO, "caja", [0.012, 0.014, 0.18], "hierro_n")
	_q(l, "rejilla", "cuerpo", Vector3(0, 0.185, 0), NULO, "caja", [0.4, 0.02, 0.22], "bronce")
	for k in 4:
		_q(l, "calado_%d" % k, "rejilla", Vector3(-0.14 + 0.093 * k, 0.012, 0), NULO, "caja", [0.03, 0.01, 0.16], "hueco")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.04, -0.16), NULO, "caja", [0.42, 0.12, 0.5], "rojo", Vector3(0, 0.04, -0.24))
	_q(l, "morro", "cabeza", Vector3(0, 0.06, -0.5), Vector3(8, 0, 0), "caja", [0.34, 0.1, 0.34], "rojo", Vector3(0, 0, -0.14))
	_q(l, "narina_*", "morro", Vector3(0.09, 0.06, -0.26), NULO, "esfera", [0.035, 0.05], "hierro_n")
	for k in 5:
		_q(l, "dentura_*%d" % k, "cabeza", Vector3(0.17 - 0.012 * k, -0.03, -0.12 - 0.15 * k), NULO, "cono", [0.003, 0.028, 0.1, 6], "marfil")
	_q(l, "quijada", "cuerpo", Vector3(0, -0.1, -0.16), Vector3(4, 0, 0), "caja", [0.4, 0.08, 0.86], "hierro_n", Vector3(0, 0, -0.4))
	_q(l, "paladar", "quijada", Vector3(0, 0.045, -0.38), NULO, "caja", [0.3, 0.02, 0.74], "tela_r")
	for k in 4:
		_q(l, "muela_*%d" % k, "quijada", Vector3(0.16 - 0.01 * k, 0.06, -0.16 - 0.17 * k), NULO, "cono", [0.026, 0.003, 0.09, 6], "marfil")
	_ojo(l, "cabeza", Vector3(0.14, 0.16, -0.06), 0.05, "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.14, 0.22, -0.05), Vector3(0, 0, -14), "caja", [0.12, 0.04, 0.12], "rojo")
	for k in 6:
		_q(l, "fuelle_%d" % k, "cuerpo" if k == 0 else "fuelle_%d" % (k - 1), Vector3(0, 0, 0.17) if k == 0 else Vector3(0, 0, 0.085), NULO, "caja", [0.46 - 0.012 * (k % 2), 0.33, 0.05], ["tela_n","tela_r"][k%2])
		_q(l, "esquina_*%d" % k, "fuelle_%d" % k, Vector3(0.225, 0.15, 0), NULO, "caja", [0.03, 0.04, 0.06], "bronce")
	_q(l, "caja_b", "fuelle_5", Vector3(0, 0, 0.18), NULO, "caja", [0.48, 0.35, 0.26], "rojo")
	_q(l, "botonera", "caja_b", Vector3(-0.245, 0, 0), NULO, "caja", [0.012, 0.28, 0.22], "hierro_n")
	for k in 6:
		_q(l, "boton_%d" % k, "botonera", Vector3(-0.012, -0.09 + 0.09 * (k % 3), -0.05 + 0.1 * (k % 2)), NULO, "esfera", [0.02], "marfil")
	for k in 4:
		_q(l, "cola_%d" % k, "caja_b" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.02, 0.12) if k == 0 else Vector3(0, 0, 0.2), Vector3((-6 if k == 0 else 4), 0, 0), "cono", [0.13 - 0.03 * k, 0.105 - 0.03 * k, 0.22, 8], ["tela_n","rojo"][k%2], Vector3(0, 0, 0.1), Vector3(90, 0, 0))
		_q(l, "cresta_%d" % k, "cola_%d" % k, Vector3(0, 0.11 - 0.022 * k, 0.1), NULO, "prisma", [0.05, 0.09, 0.1], "bronce")
	for k in 1:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.22, -0.08, 0.0), Vector3(10, 0, 44), 0.2, 0.06, 0.05, "hierro_n")
		_q(l, "garra_*%d" % k, "pata_*%d" % k, Vector3(0, -0.18, -0.03), Vector3(-10, 0, -44), "caja", [0.14, 0.07, 0.2], "cromo")
	_tramo(l, "trasera_*", "caja_b", Vector3(0.22, -0.08, 0), Vector3(-10, 0, 44), 0.2, 0.06, 0.05, "hierro_n")
	_q(l, "garrab_*", "trasera_*", Vector3(0, -0.18, -0.03), Vector3(10, 0, -44), "caja", [0.14, 0.07, 0.2], "cromo")
	_q(l, "correa", "cuerpo", Vector3(0, 0.2, 0.05), NULO, "toro", [0.1, 0.13], "cuero", NULO, Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.5, -0.1), 0.12)


## Repite el parte por todo el cerro. Se bajó del poste para decírselo en la cara al que no lo escuchó.
static func _altavoz(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.24, 0), NULO, "cono", [0.13, 0.13, 0.34, 14], "celeste", NULO, Vector3(90, 0, 0))
	_q(l, "bocina", "cuerpo", Vector3(0, 0, -0.16), NULO, "cono", [0.36, 0.1, 0.4, 22], "celeste", Vector3(0, 0, -0.2), Vector3(90, 0, 0))
	_q(l, "labio", "bocina", Vector3(0, 0, -0.4), NULO, "toro", [0.33, 0.38], "blanco", NULO, Vector3(90, 0, 0))
	_q(l, "hondo", "bocina", Vector3(0, 0, -0.37), NULO, "cono", [0.32, 0.32, 0.02, 20], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "bala", "bocina", Vector3(0, 0, -0.24), NULO, "cono", [0.1, 0.02, 0.26, 12], "blanco", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "diente_%d" % k, "labio", Vector3(0.31 * sin(k * 0.785), 0.31 * cos(k * 0.785), -0.02), Vector3(0, 0, -45 * k + 180), "cono", [0.035, 0.003, 0.1, 6], "blanco", Vector3(0, 0.04, 0))
	_ojo(l, "bocina", Vector3(0.16, 0.36, -0.24), 0.05, "ojo")
	_q(l, "ceja_*", "bocina", Vector3(0.16, 0.43, -0.24), Vector3(0, 0, -22), "caja", [0.13, 0.03, 0.05], "hierro_n")
	_q(l, "trompeta_*", "cuerpo", Vector3(0.1, 0.04, 0.14), Vector3(0, -140, 0), "cono", [0.17, 0.05, 0.26, 16], "blanco", Vector3(0, 0, -0.13), Vector3(90, 0, 0))
	_q(l, "filo_*", "trompeta_*", Vector3(0, 0, -0.26), NULO, "toro", [0.15, 0.185], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "negro_*", "trompeta_*", Vector3(0, 0, -0.25), NULO, "cono", [0.15, 0.15, 0.012, 16], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "placa", "cuerpo", Vector3(0, 0.14, 0.02), NULO, "caja", [0.18, 0.03, 0.22], "hierro")
	_q(l, "cuello", "cuerpo", Vector3(0, -0.12, 0), NULO, "cono", [0.05, 0.05, 0.2, 10], "hierro", Vector3(0, -0.08, 0))
	_q(l, "cruceta", "cuello", Vector3(0, -0.18, 0), NULO, "cono", [0.1, 0.08, 0.1, 10], "madera_q")
	for k in 3:
		_q(l, "pata_%d" % k, "cruceta", Vector3(0.06 * sin(k * 2.094), -0.02, 0.06 * cos(k * 2.094)), Vector3(-20 * cos(k * 2.094), 0, 20 * sin(k * 2.094)), "cono", [0.03, 0.045, 0.5, 8], "madera", Vector3(0, -0.24, 0))
		_q(l, "cana_%d" % k, "pata_%d" % k, Vector3(0, -0.48, 0), Vector3(10 * cos(k * 2.094), 0, -10 * sin(k * 2.094)), "cono", [0.036, 0.03, 0.44, 8], "madera", Vector3(0, -0.21, 0))
		_q(l, "zuncho_%d" % k, "cana_%d" % k, Vector3(0, -0.02, 0), NULO, "cono", [0.045, 0.045, 0.05, 8], "hierro")
		_q(l, "trepa_%d" % k, "cana_%d" % k, Vector3(0, -0.42, 0), NULO, "cono", [0.0, 0.05, 0.08, 8], "hierro_n")
	for k in 5:
		_q(l, "cable_%d" % k, "cuerpo" if k == 0 else "cable_%d" % (k - 1), Vector3(0, -0.06, 0.16) if k == 0 else Vector3(0, -0.17, 0), Vector3((38 if k == 0 else -10), 0, (12 if k % 2 == 0 else -14)), "cono", [0.016, 0.016, 0.2, 6], "goma", Vector3(0, -0.09, 0))
	_q(l, "ficha", "cable_4", Vector3(0, -0.2, 0), NULO, "caja", [0.08, 0.08, 0.06], "hierro_n")
	_q(l, "pin_*", "ficha", Vector3(0.02, -0.06, 0), NULO, "cono", [0.01, 0.01, 0.06, 6], "cromo")
	_q(l, "pajarito", "placa", Vector3(0, 0.05, 0.02), NULO, "esfera", [0.05, 0.08], "pluma_n")
	_q(l, "pajarito_p", "pajarito", Vector3(0, 0.01, -0.06), Vector3(-90, 0, 0), "cono", [0.015, 0.002, 0.05, 5], "amarillo")
	Salon._corona(l, "placa", Vector3(0, 0.42, 0), 0.14)


## Le echaban las cartas para cuando aclarara. Está tan lleno que ya no traga: escupe.
static func _buzon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0), NULO, "caja", [0.52, 0.5, 0.44], "rojo")
	_q(l, "techo", "cuerpo", Vector3(0, 0.25, 0), NULO, "cono", [0.26, 0.26, 0.44, 20], "rojo", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1))
	_q(l, "visera", "techo", Vector3(0, 0.02, -0.25), NULO, "cono", [0.29, 0.29, 0.05, 20], "hierro_n", NULO, Vector3(90, 0, 0))
	_q(l, "frente", "cuerpo", Vector3(0, 0.02, -0.225), NULO, "caja", [0.46, 0.44, 0.02], "rojo")
	_q(l, "boca", "frente", Vector3(0, 0.1, -0.012), NULO, "caja", [0.36, 0.09, 0.02], "hueco")
	_q(l, "labio_a", "boca", Vector3(0, 0.06, -0.03), Vector3(-20, 0, 0), "caja", [0.4, 0.03, 0.08], "bronce")
	_q(l, "labio_b", "boca", Vector3(0, -0.06, -0.03), Vector3(20, 0, 0), "caja", [0.4, 0.03, 0.08], "bronce")
	for k in 5:
		_q(l, "diente_%d" % k, "labio_a", Vector3(-0.14 + 0.07 * k, -0.03, -0.02), NULO, "cono", [0.002, 0.022, 0.07, 6], "marfil")
	for k in 3:
		_q(l, "carta_%d" % k, "boca", Vector3(-0.09 + 0.09 * k, -0.01, -0.06), Vector3(-14 + 14 * k, 8 - 8 * k, -10 + 10 * k), "caja", [0.15, 0.008, 0.2], "papel", Vector3(0, 0, -0.05))
		_q(l, "lacre_%d" % k, "carta_%d" % k, Vector3(0, 0.007, -0.05), NULO, "cono", [0.022, 0.022, 0.01, 8], "rojo")
	_ojo(l, "techo", Vector3(0.13, 0.12, -0.27), 0.05, "ojo")
	_q(l, "ceja_*", "techo", Vector3(0.13, 0.2, -0.27), Vector3(0, 0, -20), "caja", [0.13, 0.03, 0.04], "hierro_n")
	_q(l, "puerta", "frente", Vector3(0, -0.13, -0.012), NULO, "caja", [0.32, 0.16, 0.02], "rojo")
	_q(l, "cerradura", "puerta", Vector3(0.11, 0, -0.014), NULO, "cono", [0.02, 0.02, 0.012, 8], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "cartelito", "puerta", Vector3(-0.04, 0, -0.013), NULO, "caja", [0.16, 0.07, 0.01], "blanco")
	_q(l, "banderita", "cuerpo", Vector3(0.275, 0.1, 0.06), NULO, "caja", [0.015, 0.34, 0.03], "blanco", Vector3(0, 0.15, 0))
	_q(l, "pano_b", "banderita", Vector3(0, 0.28, -0.09), NULO, "caja", [0.012, 0.1, 0.18], "amarillo")
	_q(l, "brazo_*", "cuerpo", Vector3(0.26, -0.04, -0.06), Vector3(20, 0, 26), "cono", [0.03, 0.036, 0.28, 8], "hierro_n", Vector3(0, -0.13, 0))
	_q(l, "puno_*", "brazo_*", Vector3(0, -0.28, 0), Vector3(40, 0, -20), "caja", [0.1, 0.12, 0.12], "papel", Vector3(0, -0.04, 0))
	_q(l, "hilo_*", "puno_*", Vector3(0, -0.04, 0), NULO, "caja", [0.106, 0.012, 0.126], "rojo")
	_q(l, "poste", "cuerpo", Vector3(0, -0.25, 0), NULO, "cono", [0.07, 0.06, 0.3, 10], "madera_q", Vector3(0, -0.14, 0))
	_q(l, "rodilla", "poste", Vector3(0, -0.3, 0), NULO, "esfera", [0.08, 0.13], "hierro")
	_q(l, "poste_b", "rodilla", NULO, NULO, "cono", [0.055, 0.06, 0.28, 10], "madera_q", Vector3(0, -0.13, 0))
	_q(l, "pata_b", "poste_b", Vector3(0, -0.27, 0), NULO, "cono", [0.19, 0.09, 0.07, 14], "hierro")
	for k in 4:
		_q(l, "garfio_%d" % k, "pata_b", Vector3(0.17 * sin(k * 1.57 + 0.785), -0.0, 0.17 * cos(k * 1.57 + 0.785)), Vector3(0, 90 * k + 45, 0), "caja", [0.06, 0.05, 0.12], "hierro_n")
	_q(l, "nieve", "cuerpo", Vector3(0, 0.48, 0.02), NULO, "esfera", [0.24, 0.14], "nube", NULO, NULO, Vector3(1, 1, 0.9))
	Salon._corona(l, "techo", Vector3(0, 0.52, 0), 0.15)


## Dos esquíes de alquiler que nadie devolvió, porque la pista abre mañana. Practican solos.
static func _saltamontes(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.66, -0.05), Vector3(-8, 0, 0), "cono", [0.1, 0.13, 0.42, 12], "bicho", NULO, Vector3(90, 0, 0))
	_q(l, "torax", "cuerpo", Vector3(0, 0.03, -0.2), NULO, "esfera", [0.15, 0.28], "bicho")
	_q(l, "cabeza", "torax", Vector3(0, 0.06, -0.15), Vector3(10, 0, 0), "esfera", [0.12, 0.26], "bicho")
	_q(l, "antiparra", "cabeza", Vector3(0, 0.05, -0.09), NULO, "caja", [0.22, 0.09, 0.06], "naranja")
	_q(l, "vincha", "cabeza", Vector3(0, 0.05, 0.0), NULO, "toro", [0.11, 0.135], "tela_n", NULO, NULO, Vector3(1, 1, 1))
	_ojo(l, "antiparra", Vector3(0.06, 0, -0.03), 0.04, "ojo_f")
	_q(l, "quijada_*", "cabeza", Vector3(0.04, -0.1, -0.06), Vector3(0, 0, -12), "cono", [0.003, 0.026, 0.1, 6], "cuero", Vector3(0, -0.04, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.05, 0.11, -0.02), Vector3(-34, 0, -20), "cono", [0.012, 0.004, 0.44, 6], "cromo", Vector3(0, 0.22, 0))
	_q(l, "gorro", "cabeza", Vector3(0, 0.12, 0.03), Vector3(-14, 0, 0), "cono", [0.115, 0.02, 0.2, 12], "tela_r", Vector3(0, 0.08, 0))
	_q(l, "pompon", "gorro", Vector3(0, 0.19, 0), NULO, "esfera", [0.05], "tela_b")
	_q(l, "bufanda", "torax", Vector3(0, 0.02, -0.06), Vector3(70, 0, 0), "toro", [0.12, 0.17], "tela_r")
	_q(l, "punta_b", "bufanda", Vector3(0.07, 0.06, 0.05), Vector3(20, 0, -20), "caja", [0.07, 0.02, 0.3], "tela_r", Vector3(0, 0, 0.13))
	for k in 4:
		_q(l, "aro_%d" % k, "cuerpo" if k == 0 else "aro_%d" % (k - 1), Vector3(0, 0, 0.2) if k == 0 else Vector3(0, -0.012, 0.12), NULO, "esfera", [0.115 - 0.02 * k, 0.2 - 0.034 * k], ["bicho","bicho_c"][k%2], Vector3(0, 0, 0.04), NULO, Vector3(1, 1, 1.1))
	_q(l, "elitro_*", "cuerpo", Vector3(0.08, 0.08, -0.08), Vector3(8, -5, 16), "caja", [0.13, 0.02, 0.62], "bicho_c", Vector3(0, 0, 0.28))
	for k in 1:
		_tramo(l, "pata_*%d" % k, "torax", Vector3(0.11, -0.08, -0.04), Vector3(24, 0, 28), 0.3, 0.026, 0.022, "bicho")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.29, 0), Vector3(-30, 0, -26), 0.3, 0.022, 0.014, "bicho")
	_q(l, "baston_*", "cana_*0", Vector3(0, -0.2, 0), Vector3(-10, 0, 0), "cono", [0.01, 0.01, 0.52, 6], "cromo", Vector3(0, -0.02, -0.02))
	_q(l, "roseta_*", "baston_*", Vector3(0, -0.2, 0), NULO, "cono", [0.05, 0.05, 0.012, 10], "hierro_n")
	_q(l, "muslo_*", "cuerpo", Vector3(0.12, 0.02, 0.12), Vector3(-140, 0, -14), "cono", [0.03, 0.075, 0.5, 8], "bicho", Vector3(0, -0.23, 0))
	_q(l, "tibia_*", "muslo_*", Vector3(0, -0.47, 0), Vector3(132, 0, 12), "cono", [0.02, 0.03, 0.86, 8], "bicho_c", Vector3(0, -0.41, 0))
	_q(l, "bota_*", "tibia_*", Vector3(0, -0.84, -0.03), Vector3(0, 0, 2), "caja", [0.12, 0.14, 0.24], "azul")
	_q(l, "esqui_*", "bota_*", Vector3(0, -0.085, -0.12), NULO, "caja", [0.12, 0.025, 1.3], "naranja")
	_q(l, "raya_*", "esqui_*", Vector3(0, 0.014, 0), NULO, "caja", [0.03, 0.006, 1.1], "blanco")
	_q(l, "espatula_*", "esqui_*", Vector3(0, 0, -0.65), Vector3(34, 0, 0), "caja", [0.12, 0.025, 0.24], "naranja", Vector3(0, 0, -0.11))
	Salon._corona(l, "cabeza", Vector3(0, 0.46, 0.04), 0.11)


## Lo soltaron para preguntar el tiempo de mañana. Bajó con la respuesta y nadie quiso leerla.
static func _globo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.95, 0), NULO, "esfera", [0.5, 1.06], "globo")
	_q(l, "boca_g", "cuerpo", Vector3(0, -0.52, 0), NULO, "cono", [0.03, 0.09, 0.14, 12], "globo")
	for k in 6:
		_q(l, "gajo_%d" % k, "cuerpo", NULO, Vector3(0, 30 * k, 0), "toro", [0.497, 0.51], "blanco", NULO, Vector3(90, 0, 0))
	_q(l, "faja", "cuerpo", Vector3(0, -0.06, 0), NULO, "toro", [0.485, 0.52], "rojo")
	_q(l, "parche", "cuerpo", Vector3(0.22, 0.2, -0.4), Vector3(-24, -28, 10), "caja", [0.15, 0.11, 0.015], "tela_a")
	_ojo(l, "cuerpo", Vector3(0.17, 0.06, -0.46), 0.07, "ojo_f")
	_q(l, "parpado_*", "cuerpo", Vector3(0.17, 0.16, -0.47), Vector3(20, 0, -16), "caja", [0.2, 0.05, 0.05], "blanco")
	_q(l, "cordel", "cuerpo", Vector3(0, -0.58, 0), NULO, "cono", [0.012, 0.012, 0.26, 5], "soga", Vector3(0, -0.12, 0))
	_q(l, "paracaidas", "cordel", Vector3(0, -0.12, 0), NULO, "cono", [0.2, 0.03, 0.12, 12], "tela_r")
	_q(l, "caja_s", "cordel", Vector3(0, -0.42, 0), NULO, "caja", [0.26, 0.24, 0.22], "madera")
	_q(l, "tapa_s", "caja_s", Vector3(0, 0.13, 0), NULO, "caja", [0.29, 0.03, 0.25], "madera_q")
	_q(l, "dial", "caja_s", Vector3(0, 0.02, -0.115), NULO, "cono", [0.075, 0.075, 0.02, 14], "blanco", NULO, Vector3(90, 0, 0))
	_q(l, "aguja", "dial", Vector3(0, 0, -0.016), Vector3(0, 0, -50), "caja", [0.012, 0.1, 0.008], "rojo", Vector3(0, 0.03, 0))
	_q(l, "luz_s", "caja_s", Vector3(0.09, -0.07, -0.112), NULO, "esfera", [0.02], "rayo")
	_q(l, "helice", "caja_s", Vector3(0, 0.17, 0), NULO, "caja", [0.4, 0.015, 0.05], "cromo")
	for k in 4:
		_q(l, "hebra_%d" % k, "caja_s", Vector3(0.1 * sin(k * 1.57 + 0.785), -0.12, 0.1 * cos(k * 1.57 + 0.785)), Vector3((8 if k % 2 == 0 else -8), 0, (6 if k < 2 else -6)), "cono", [0.01, 0.014, 0.34, 5], "soga", Vector3(0, -0.16, 0))
		_q(l, "hebrab_%d" % k, "hebra_%d" % k, Vector3(0, -0.33, 0), Vector3((-14 if k % 2 == 0 else 14), 0, 0), "cono", [0.008, 0.01, 0.3, 5], "soga", Vector3(0, -0.14, 0))
		_q(l, "plomo_%d" % k, "hebrab_%d" % k, Vector3(0, -0.3, 0), NULO, "cono", [0.02, 0.036, 0.09, 8], ["zinc","cobre"][k%2])
	_q(l, "antena", "caja_s", Vector3(-0.15, 0.02, 0.05), Vector3(0, 0, 24), "cono", [0.008, 0.006, 0.42, 5], "cromo", Vector3(0, 0.2, 0))
	_q(l, "veletita", "antena", Vector3(0, 0.4, 0), NULO, "prisma", [0.12, 0.14, 0.01], "amarillo", NULO, Vector3(0, 0, -90))
	Salon._corona(l, "cuerpo", Vector3(0, 0.78, 0), 0.18)


## Abre el camino para el ómnibus de mañana. Lo abre todas las noches, y todas las mañanas amanece tapado.
static func _topo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.42, 0.1), NULO, "esfera", [0.34, 0.6], "pelo_n", NULO, NULO, Vector3(1.05, 0.95, 1.35))
	_q(l, "lomo", "cuerpo", Vector3(0, 0.12, 0.05), NULO, "esfera", [0.3, 0.5], "hierro", NULO, NULO, Vector3(1.05, 0.9, 1.2))
	_q(l, "hombro_*", "cuerpo", Vector3(0.27, -0.04, -0.26), NULO, "esfera", [0.15, 0.26], "pelo_n")
	_q(l, "hocico", "cuerpo", Vector3(0, -0.02, -0.42), NULO, "cono", [0.2, 0.26, 0.2, 16], "pelo_n", NULO, Vector3(-90, 0, 0))
	_q(l, "aro_h", "hocico", Vector3(0, 0, -0.1), NULO, "toro", [0.19, 0.25], "amarillo", NULO, Vector3(90, 0, 0))
	_q(l, "sinfin", "hocico", Vector3(0, 0, -0.12), NULO, "cono", [0.05, 0.05, 0.62, 10], "cromo", Vector3(0, 0, -0.28), Vector3(90, 0, 0))
	for k in 6:
		_q(l, "espira_%d" % k, "sinfin", Vector3(0, 0, -0.02 - 0.1 * k), Vector3(0, 0, 60 * k), "caja", [(0.46 - 0.06 * k), 0.05, 0.045], "cromo", NULO, Vector3(0, 24, 0))
		_q(l, "espirab_%d" % k, "sinfin", Vector3(0, 0, -0.07 - 0.1 * k), Vector3(0, 0, 60 * k + 90), "caja", [(0.43 - 0.06 * k), 0.05, 0.045], "naranja", NULO, Vector3(0, 24, 0))
	_q(l, "barrena", "sinfin", Vector3(0, 0, -0.58), NULO, "cono", [0.05, 0.002, 0.18, 10], "cromo", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_ojo(l, "cuerpo", Vector3(0.15, 0.17, -0.36), 0.034, "ojo")
	_q(l, "farol", "cuerpo", Vector3(0, 0.33, -0.22), NULO, "cono", [0.07, 0.05, 0.1, 12], "amarillo", NULO, Vector3(90, 0, 0))
	_q(l, "haz", "farol", Vector3(0, 0, -0.055), NULO, "cono", [0.06, 0.06, 0.012, 12], "ojo", NULO, Vector3(90, 0, 0))
	_q(l, "chimenea", "lomo", Vector3(0.14, 0.24, 0.16), NULO, "cono", [0.035, 0.035, 0.26, 8], "hierro_n", Vector3(0, 0.1, 0))
	_q(l, "eyector", "lomo", Vector3(-0.12, 0.26, 0.0), Vector3(-20, 0, 26), "cono", [0.07, 0.05, 0.24, 10], "naranja", Vector3(0, 0.1, 0))
	_q(l, "labio_e", "eyector", Vector3(0, 0.22, 0), NULO, "toro", [0.055, 0.08], "hierro_n")
	for k in 2:
		_q(l, "pala_*%d" % k, "cuerpo", Vector3(0.3, -0.16, -0.28 + 0.5 * k), Vector3(0, (14 - 28 * k), (24 if k == 0 else 10)), "cono", [0.05, 0.07, 0.16, 8], "pelo_n", Vector3(0, -0.06, 0))
		_q(l, "mano_*%d" % k, "pala_*%d" % k, Vector3(0.02, -0.14, -0.03), Vector3(0, 0, (-24 if k == 0 else -10)), "caja", [0.2 - 0.05 * k, 0.05, 0.18], "rana_c")
		_q(l, "una_*%d" % k, "mano_*%d" % k, Vector3(0.06, -0.01, -0.12), Vector3(-90, 0, 0), "cono", [0.022, 0.003, 0.12, 6], "marfil", Vector3(0, 0.05, 0))
		_q(l, "unab_*%d" % k, "mano_*%d" % k, Vector3(-0.04, -0.01, -0.12), Vector3(-90, 0, 0), "cono", [0.022, 0.003, 0.12, 6], "marfil", Vector3(0, 0.05, 0))
	_q(l, "cola", "cuerpo", Vector3(0, -0.02, 0.42), Vector3(-16, 0, 0), "cono", [0.04, 0.014, 0.26, 8], "rana_c", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "banderin", "cola", Vector3(0, 0.06, 0.2), NULO, "cono", [0.008, 0.008, 0.34, 5], "madera", Vector3(0, 0.15, 0))
	_q(l, "trapo", "banderin", Vector3(0.0, 0.26, 0.07), NULO, "caja", [0.012, 0.1, 0.15], "tela_r")
	Salon._corona(l, "lomo", Vector3(0, 0.62, -0.1), 0.14)


## La salamandra de la sala de espera, de hierro y con patas de león. La única que cumplió: calentó todas las noches.
static func _osa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0.06), NULO, "esfera", [0.42, 1.0], "hierro_n")
	_q(l, "faja_0", "cuerpo", Vector3(0, -0.24, 0), NULO, "toro", [0.36, 0.42], "cromo")
	_q(l, "faja_1", "cuerpo", Vector3(0, 0.24, 0), NULO, "toro", [0.35, 0.41], "cromo")
	_q(l, "puerta", "cuerpo", Vector3(-0.16, -0.02, -0.4), NULO, "caja", [0.34, 0.32, 0.05], "hierro", Vector3(0.16, 0, 0))
	_q(l, "mica", "puerta", Vector3(0.16, 0.02, -0.03), NULO, "caja", [0.24, 0.18, 0.02], "brasa")
	for k in 3:
		_q(l, "reja_%d" % k, "mica", Vector3(-0.07 + 0.07 * k, 0, -0.014), NULO, "caja", [0.02, 0.19, 0.012], "hierro_n")
	_q(l, "manija", "puerta", Vector3(0.31, -0.02, -0.04), Vector3(0, 0, 90), "cono", [0.02, 0.02, 0.1, 8], "bronce")
	_q(l, "fuego_v", "cuerpo", Vector3(0, 0, -0.36), NULO, "esfera", [0.17, 0.24], "brasa")
	_q(l, "cenicero", "cuerpo", Vector3(0, -0.36, -0.3), NULO, "caja", [0.3, 0.08, 0.2], "hierro")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.56, -0.12), Vector3(6, 0, 0), "esfera", [0.21, 0.36], "hierro_n")
	_q(l, "hornalla", "cabeza", Vector3(0, 0.16, 0), NULO, "cono", [0.15, 0.13, 0.04, 16], "hierro")
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.18), NULO, "cono", [0.08, 0.1, 0.14, 12], "hierro", NULO, Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.03, -0.08), NULO, "esfera", [0.035, 0.05], "bronce")
	_q(l, "quijada", "cabeza", Vector3(0, -0.13, -0.14), Vector3(8, 0, 0), "caja", [0.16, 0.04, 0.18], "hierro", Vector3(0, 0, -0.04))
	_q(l, "colmillo_*", "quijada", Vector3(0.055, 0.05, -0.1), NULO, "cono", [0.016, 0.003, 0.08, 6], "marfil")
	_ojo(l, "cabeza", Vector3(0.09, 0.05, -0.16), 0.036, "brasa")
	_q(l, "oreja_*", "cabeza", Vector3(0.15, 0.15, 0.02), Vector3(0, 0, -20), "cono", [0.06, 0.05, 0.05, 12], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "cano", "cuerpo", Vector3(0.12, 0.46, 0.22), NULO, "cono", [0.065, 0.065, 0.5, 12], "zinc", Vector3(0, 0.22, 0))
	_q(l, "codo", "cano", Vector3(0, 0.48, 0), NULO, "esfera", [0.072, 0.13], "zinc")
	_q(l, "sombrero", "codo", Vector3(0, 0.08, 0), NULO, "cono", [0.14, 0.02, 0.1, 12], "zinc")
	_q(l, "humo_0", "sombrero", Vector3(0, 0.08, 0), NULO, "cono", [0.05, 0.1, 0.24, 8], "niebla", Vector3(0, 0.1, 0))
	_q(l, "humo_1", "humo_0", Vector3(0.02, 0.22, 0.02), NULO, "cono", [0.09, 0.02, 0.28, 8], "niebla", Vector3(0, 0.12, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.36, 0.22, -0.08), Vector3(24, 0, 26), "cono", [0.09, 0.12, 0.36, 10], "hierro_n", Vector3(0, -0.16, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(34, 0, -16), "cono", [0.1, 0.09, 0.32, 10], "hierro", Vector3(0, -0.14, 0))
	_q(l, "garron_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "esfera", [0.12, 0.2], "hierro_n")
	for k in 3:
		_q(l, "garra_*%d" % k, "garron_*", Vector3(-0.06 + 0.06 * k, -0.07, -0.05), Vector3(30, 0, 0), "cono", [0.003, 0.024, 0.13, 6], "cromo", Vector3(0, -0.05, 0))
	for k in 1:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.38, 0.02), Vector3(0, 0, 6), 0.3, 0.13, 0.11, "hierro_n")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.28, 0), Vector3(0, 0, -6), 0.24, 0.1, 0.12, "hierro")
		_q(l, "planta_*%d" % k, "cana_*%d" % k, Vector3(0, -0.25, -0.06), NULO, "caja", [0.2, 0.1, 0.3], "hierro_n")
	_q(l, "pavita", "hornalla", Vector3(0, 0.09, 0), NULO, "esfera", [0.09, 0.13], "azul")
	_q(l, "pico_p", "pavita", Vector3(0, 0.02, -0.09), Vector3(-50, 0, 0), "cono", [0.024, 0.014, 0.12, 8], "azul", Vector3(0, 0.04, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.56, 0), 0.17)


## Hojas y hojas, todas con la fecha de mañana. Las abre en abanico para que nadie pregunte qué día es hoy.
static func _pavo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.68, 0.02), Vector3(-10, 0, 0), "esfera", [0.24, 0.48], "pluma_n", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.02, -0.16), NULO, "esfera", [0.19, 0.36], "tela_r")
	_q(l, "tapa_l", "cuerpo", Vector3(0, 0.04, 0.22), Vector3(-8, 0, 0), "caja", [0.46, 0.3, 0.05], "papel_r")
	_q(l, "anilla_*", "tapa_l", Vector3(0.12, 0.17, 0), NULO, "toro", [0.03, 0.045], "cromo", NULO, Vector3(0, 0, 90))
	for k in 9:
		_q(l, "hoja_%d" % k, "tapa_l", Vector3(0.16 * sin(k * 0.35 - 1.4), 0.02 + 0.12 * cos(k * 0.35 - 1.4), 0.03 + 0.012 * (k % 3)), Vector3(-14, 0, -(20 * k - 80)), "caja", [0.24, 0.62, 0.012], "papel", Vector3(0, 0.34, 0))
		_q(l, "numero_%d" % k, "hoja_%d" % k, Vector3(0, 0.42, -0.01), NULO, "caja", [0.12, 0.16, 0.008], ["papel_r","hierro_n","hierro_n"][k%3])
		_q(l, "renglon_%d" % k, "hoja_%d" % k, Vector3(0, 0.58, -0.01), NULO, "caja", [0.18, 0.02, 0.008], "hierro_n")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.24), Vector3(8, 0, 0), "cono", [0.08, 0.055, 0.34, 10], "piel_p", Vector3(0, 0.15, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.34, -0.02), Vector3(-4, 0, 0), "esfera", [0.085, 0.16], "piel_p", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "gorrita", "cabeza", Vector3(0, 0.06, 0), NULO, "cono", [0.09, 0.08, 0.05, 12], "azul")
	_q(l, "viserita", "gorrita", Vector3(0, -0.015, -0.09), NULO, "caja", [0.14, 0.012, 0.1], "azul")
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.09), Vector3(-96, 0, 0), "cono", [0.032, 0.004, 0.12, 8], "amarillo", Vector3(0, 0.05, 0))
	_q(l, "moco", "pico", Vector3(0, 0.03, -0.04), NULO, "cono", [0.004, 0.02, 0.13, 6], "tela_r", Vector3(0, -0.05, 0))
	_q(l, "papada", "cuello", Vector3(0, 0.22, -0.07), NULO, "cono", [0.01, 0.05, 0.16, 8], "tela_r", Vector3(0, -0.03, 0))
	_ojo(l, "cabeza", Vector3(0.06, 0.02, -0.05), 0.028, "ojo", false)
	for k in 2:
		_q(l, "ala_*%d" % k, "cuerpo" if k == 0 else "ala_*%d" % (k - 1), Vector3(0.22, 0.06, -0.04) if k == 0 else Vector3(0.0, -0.06, 0.2), Vector3(0, (10 if k == 0 else -6), (-70 if k == 0 else 4)), "caja", [0.28 - 0.06 * k, 0.03, 0.3], ["pluma_n","papel"][k], Vector3(0.1, 0, 0.04))
	_q(l, "sello", "cuerpo", Vector3(0, 0.24, -0.04), Vector3(10, 0, 0), "cono", [0.06, 0.06, 0.05, 12], "bronce")
	_q(l, "mango_s", "sello", Vector3(0, 0.08, 0), NULO, "cono", [0.028, 0.036, 0.12, 8], "madera")
	for k in 1:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.1, -0.18, 0.02), Vector3(14, 0, 0), 0.26, 0.05, 0.03, "piel_p")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-14, 0, 0), 0.22, 0.026, 0.024, "amarillo")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.22, -0.05), Vector3(10, 0, 0), "caja", [0.035, 0.025, 0.2], "amarillo")
		_q(l, "dedo_*%d" % k, "pie_*%d" % k, Vector3(0.04, 0, 0.0), Vector3(0, -32, 0), "caja", [0.026, 0.022, 0.17], "amarillo")
		_q(l, "dedob_*%d" % k, "pie_*%d" % k, Vector3(-0.04, 0, 0.0), Vector3(0, 32, 0), "caja", [0.026, 0.022, 0.17], "amarillo")
	Salon._corona(l, "cabeza", Vector3(0, 0.3, 0), 0.11)


## La casilla blanca donde se guarda la temperatura verdadera. Cierra las persianas cada vez que alguien se arrima a leerla.
static func _casilla(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.4, 0), NULO, "caja", [0.66, 0.56, 0.52], "blanco")
	_q(l, "zocalo", "cuerpo", Vector3(0, -0.29, 0), NULO, "caja", [0.74, 0.05, 0.6], "blanco")
	_q(l, "techo", "cuerpo", Vector3(0, 0.31, 0), Vector3(5, 0, 0), "caja", [0.84, 0.06, 0.72], "zinc")
	_q(l, "techo_b", "techo", Vector3(0, 0.07, 0), NULO, "caja", [0.66, 0.04, 0.56], "blanco")
	_q(l, "nieve", "techo_b", Vector3(0, 0.05, 0.02), NULO, "esfera", [0.32, 0.14], "nube", NULO, NULO, Vector3(1, 1, 0.85))
	_q(l, "hondo", "cuerpo", Vector3(0, 0, -0.262), NULO, "caja", [0.56, 0.46, 0.012], "hueco")
	_q(l, "hoja_*", "cuerpo", Vector3(0.29, 0, -0.275), NULO, "caja", [0.03, 0.5, 0.03], "blanco")
	for k in 6:
		_q(l, "tablita_*%d" % k, "hoja_*", Vector3(-0.14, 0.2 - 0.08 * k, 0), Vector3(-30, 0, 0), "caja", [0.26, 0.014, 0.06], "blanco")
		_q(l, "costado_*%d" % k, "cuerpo", Vector3(0.335, 0.2 - 0.08 * k, 0), Vector3(0, 0, -30), "caja", [0.06, 0.014, 0.46], "blanco")
	_q(l, "canto_*", "hoja_*", Vector3(-0.275, 0, 0), NULO, "caja", [0.02, 0.5, 0.03], "blanco")
	_q(l, "tubito", "hondo", Vector3(0, 0.02, -0.02), NULO, "cono", [0.016, 0.016, 0.36, 8], "vidrio")
	_q(l, "mercurio", "tubito", Vector3(0, -0.06, 0), NULO, "cono", [0.01, 0.01, 0.2, 8], "rojo")
	_q(l, "gota_m", "tubito", Vector3(0, -0.19, 0), NULO, "esfera", [0.032], "rojo")
	_ojo(l, "hondo", Vector3(0.13, 0.05, -0.02), 0.055, "ojo_f")
	_q(l, "veletin", "techo_b", Vector3(0.24, 0.04, 0.18), NULO, "cono", [0.012, 0.012, 0.34, 6], "hierro", Vector3(0, 0.16, 0))
	_q(l, "flecha", "veletin", Vector3(0, 0.34, 0), NULO, "caja", [0.02, 0.02, 0.34], "hierro_n")
	_q(l, "cola_f", "flecha", Vector3(0, 0, 0.16), NULO, "prisma", [0.12, 0.14, 0.012], "rojo", NULO, Vector3(0, 90, 0))
	_q(l, "punta_f", "flecha", Vector3(0, 0, -0.2), NULO, "cono", [0.04, 0.002, 0.1, 6], "rojo", NULO, Vector3(-90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.3, -0.3, -0.2 + 0.4 * k), Vector3((6 - 12 * k), 0, 8), 0.56, 0.038, 0.032, "madera")
		_q(l, "rodilla_*%d" % k, "pata_*%d" % k, Vector3(0, -0.55, 0), NULO, "esfera", [0.045], "hierro")
		_tramo(l, "cana_*%d" % k, "rodilla_*%d" % k, NULO, Vector3((-8 + 16 * k), 0, -8), 0.52, 0.034, 0.026, "madera")
		_q(l, "taco_*%d" % k, "cana_*%d" % k, Vector3(0, -0.53, 0), NULO, "cono", [0.055, 0.04, 0.05, 8], "hierro_n")
	for k in 4:
		_q(l, "escalon_%d" % k, "cuerpo", Vector3(0, -0.42 - 0.14 * k, -0.36 - 0.03 * k), NULO, "caja", [0.34, 0.025, 0.06], "madera")
	_q(l, "baranda_*", "cuerpo", Vector3(0.18, -0.32, -0.33), Vector3(12, 0, 0), "caja", [0.03, 0.56, 0.03], "madera", Vector3(0, -0.27, 0))
	_q(l, "cuaderno", "cuerpo", Vector3(0.2, -0.24, -0.34), Vector3(14, 0, 8), "caja", [0.16, 0.2, 0.03], "papel_r", Vector3(0, -0.09, 0))
	Salon._corona(l, "techo_b", Vector3(0, 0.36, 0), 0.18)


## El temporal de aquella noche. Lo clavaron arriba del pueblo con dos palabras, y hace veintitrés años que tira para irse.
static func _temporal(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 2.35, 0.05), NULO, "esfera", [0.95, 1.7], "nube_n", NULO, NULO, Vector3(1.05, 1, 0.9))
	for k in 10:
		_q(l, "copo_%d" % k, "cuerpo", Vector3(0.82 * sin(k * 0.628), 0.1 + 0.36 * cos(k * 1.9), 0.7 * cos(k * 0.628) + 0.1), NULO, "esfera", [0.42 + 0.07 * (k % 3), 0.74], ["nube_n","nube_g","nube_n"][k%3])
	for k in 5:
		_q(l, "alto_%d" % k, "cuerpo", Vector3(-0.5 + 0.25 * k, 0.72 + 0.12 * (k % 2), 0.05 - 0.12 * (k % 2)), NULO, "esfera", [0.36 + 0.05 * (k % 2), 0.62], ["nube_g","nube"][k%2])
	_q(l, "vientre", "cuerpo", Vector3(0, -0.62, 0), NULO, "cono", [0.24, 0.62, 0.8, 16], "nube_g", Vector3(0, -0.2, 0))
	for k in 5:
		_q(l, "remolino_%d" % k, "vientre" if k == 0 else "remolino_%d" % (k - 1), Vector3(0, -0.5, 0) if k == 0 else Vector3(0.03, -0.24, 0.02), Vector3(0, 40, (5 if k % 2 == 0 else -6)), "toro", [0.3 - 0.045 * k, 0.46 - 0.06 * k], ["nube_n","nube_g"][k%2], NULO, NULO, Vector3(1, 1.4, 1))
	_q(l, "punta_t", "remolino_4", Vector3(0, -0.16, 0), NULO, "cono", [0.0, 0.16, 0.34, 10], "nube_n")
	_q(l, "barometro", "cuerpo", Vector3(0, -0.06, -0.82), Vector3(-6, 0, 0), "cono", [0.34, 0.34, 0.12, 24], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "esfera_b", "barometro", Vector3(0, 0, -0.065), NULO, "cono", [0.29, 0.29, 0.02, 24], "blanco", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "marca_%d" % k, "esfera_b", Vector3(0.24 * sin(k * 0.785), 0.24 * cos(k * 0.785), -0.014), Vector3(0, 0, -45 * k), "caja", [0.02, 0.06, 0.01], "hierro_n")
	_q(l, "aguja", "esfera_b", Vector3(0, 0, -0.03), Vector3(0, 0, 60), "prisma", [0.05, 0.26, 0.014], "rojo", Vector3(0, 0.1, 0))
	_q(l, "clavo", "esfera_b", Vector3(0, 0, -0.04), NULO, "cono", [0.05, 0.05, 0.5, 10], "hierro", Vector3(0, 0, -0.2), Vector3(90, 0, 0))
	_q(l, "cabeza_c", "clavo", Vector3(0, 0, -0.46), NULO, "cono", [0.13, 0.13, 0.07, 12], "hierro_n", NULO, Vector3(90, 0, 0))
	_q(l, "cartel_c", "clavo", Vector3(0, -0.22, -0.36), Vector3(4, 0, 3), "caja", [0.62, 0.26, 0.03], "madera")
	_q(l, "renglon_a", "cartel_c", Vector3(0, 0.05, -0.018), NULO, "caja", [0.46, 0.035, 0.006], "hierro_n")
	_q(l, "renglon_b", "cartel_c", Vector3(0, -0.04, -0.018), NULO, "caja", [0.34, 0.035, 0.006], "hierro_n")
	_ojo(l, "cuerpo", Vector3(0.36, 0.36, -0.78), 0.12, "ojo_f")
	_q(l, "ceja_*", "cuerpo", Vector3(0.36, 0.54, -0.78), Vector3(0, 0, -24), "esfera", [0.2, 0.16], "nube_n", NULO, NULO, Vector3(1.3, 1, 0.8))
	_q(l, "boca", "cuerpo", Vector3(0, -0.44, -0.76), NULO, "esfera", [0.26, 0.16], "hueco", NULO, NULO, Vector3(1.3, 1, 0.6))
	for k in 6:
		_q(l, "granizo_%d" % k, "boca", Vector3(-0.25 + 0.1 * k, 0.06, -0.1), NULO, "cono", [0.004, 0.045, 0.14, 6], "hielo")
	for k in 3:
		_q(l, "brazo_*%d" % k, "cuerpo" if k == 0 else "brazo_*%d" % (k - 1), Vector3(0.92, 0.12, -0.14) if k == 0 else Vector3(0, -0.44, 0), Vector3((28 if k == 0 else 22), 0, (46 if k == 0 else -18)), "esfera", [0.27 - 0.04 * k, 0.62], ["nube_n","nube_g","nube_n"][k], Vector3(0, -0.2, 0))
	_q(l, "puno_*", "brazo_*2", Vector3(0, -0.46, 0), NULO, "esfera", [0.26, 0.42], "nube_g")
	for k in 4:
		_q(l, "dedo_*%d" % k, "puno_*", Vector3(-0.15 + 0.1 * k, -0.12, -0.08), Vector3(24, 0, -12 + 8 * k), "cono", [0.004, 0.05, 0.34, 6], "hielo", Vector3(0, -0.14, 0))
	for k in 3:
		_q(l, "rayo_*%d" % k, "cuerpo", Vector3(0.7 - 0.2 * k, 0.86 + 0.12 * k, 0.0), Vector3(0, 0, -26 + 8 * k), "caja", [0.07, 0.34, 0.07], "rayo", Vector3(0, 0.15, 0))
		_q(l, "rayob_*%d" % k, "rayo_*%d" % k, Vector3(0, 0.31, 0), Vector3(0, 0, 56), "caja", [0.055, 0.26, 0.055], "rayo", Vector3(0, 0.11, 0))
		_q(l, "rayoc_*%d" % k, "rayob_*%d" % k, Vector3(0, 0.23, 0), Vector3(0, 0, -62), "cono", [0.045, 0.002, 0.32, 6], "rayo", Vector3(0, 0.14, 0))
	_q(l, "soga_*", "cuerpo", Vector3(0.5, -0.5, -0.5), Vector3(0, 0, 30), "cono", [0.025, 0.025, 0.7, 6], "soga", Vector3(0, -0.33, 0))
	_q(l, "estaca_*", "soga_*", Vector3(0, -0.7, 0), NULO, "cono", [0.0, 0.05, 0.3, 6], "madera_q", Vector3(0, -0.1, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 1.6, 0), 0.34)


# --- Movimientos ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"anemometro_brincon": # rebota en su único pie; las cucharas no paran nunca, ni cuando él se queda pensando
			return {
				"idle": [1.2, _onda("espira_%d", 4, Vector3(4, 0, 4), 0.1) + Salon._par("brazo_*", Vector3(0, 0, 8), 0.1, 1) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["buje", Vector3(0, 40, 0), 0.0, 1], ["aguja", Vector3(0, 0, 24), 0.2, 3], ["cola", Vector3(0, 8, 0), 0.3, 1], ["timon", Vector3(0, 0, 6), 0.4, 2]]],
				"walk": [0.7, _onda("espira_%d", 4, Vector3(10, 0, 0), 0.08) + Salon._par("brazo_*", Vector3(16, 0, 14), 0.1, 2) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.0, 2], ["cuerpo", Vector3(-6, 0, 3), 0.1, 1], ["buje", Vector3(0, 90, 0), 0.0, 1], ["pie", Vector3(14, 0, 0), 0.2, 2], ["aguja", Vector3(0, 0, 40), 0.2, 2]]],
				"run": [0.4, _onda("espira_%d", 4, Vector3(16, 0, 0), 0.08) + Salon._par("brazo_*", Vector3(30, 0, 20), 0.1, 2) + [["cuerpo", "p", Vector3(0, 0.34, 0), 0.0, 2], ["cuerpo", Vector3(-14, 0, 4), 0.1, 1], ["buje", Vector3(0, 150, 0), 0.0, 1], ["pie", Vector3(26, 0, 0), 0.2, 2], ["aguja", Vector3(0, 0, 60), 0.2, 3]]],
			}
		&"manga_hambrienta": # flamea sin viento, el mástil le cuelga de la mano que no tiene
			return {
				"idle": [1.7, _onda("pano_%d", 6, Vector3(5, 7, 0), 0.14) + _onda("fleco_%d", 5, Vector3(14, 0, 0), 0.2) + Salon._par("aleta_*", Vector3(0, 8, 10), 0.1, 1) + [["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 1], ["mastil", Vector3(8, 0, 6), 0.2, 1], ["labio", Vector3(10, 0, 0), 0.3, 2]]],
				"walk": [0.9, _onda("pano_%d", 6, Vector3(8, 12, 0), 0.14) + _onda("fleco_%d", 5, Vector3(24, 0, 0), 0.2) + Salon._par("aleta_*", Vector3(0, 14, 18), 0.1, 2) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cuerpo", Vector3(-6, 0, 6), 0.1, 1], ["mastil", Vector3(18, 0, 12), 0.2, 1]]],
				"run": [0.5, _onda("pano_%d", 6, Vector3(10, 18, 0), 0.12) + _onda("fleco_%d", 5, Vector3(36, 0, 0), 0.15) + Salon._par("aleta_*", Vector3(0, 20, 26), 0.1, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(-14, 0, 10), 0.1, 1], ["mastil", Vector3(30, 0, 14), 0.2, 1], ["labio", Vector3(20, 0, 0), 0.2, 2]]],
			}
		&"rana_de_frasco": # infla el buche como si fuera a decir algo, y el agüita del frasco se le adelanta
			return {
				"idle": [2.0, Salon._par("globo_*", Vector3(0, 0, 5), 0.1, 3) + [["buche", "e", 0.35, 0.0, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.1, 1], ["aguita", Vector3(3, 0, 4), 0.2, 2], ["cabeza", Vector3(4, 6, 0), 0.3, 1], ["escalera", Vector3(0, 0, 3), 0.4, 2]]],
				"walk": [0.8, Salon._par("muslo_*", Vector3(-34, 0, 0), 0.0, 2) + Salon._par("zanco_*", Vector3(52, 0, 0), 0.0, 2) + Salon._par("pie_*", Vector3(-24, 0, 0), 0.1, 2) + _pasos(1, Vector3(26, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.16, -0.04), 0.0, 2], ["cuerpo", Vector3(9, 0, 0), 0.1, 1], ["aguita", Vector3(8, 0, 8), 0.2, 2], ["escalera", Vector3(0, 0, 8), 0.3, 2]]],
				"run": [0.46, Salon._par("muslo_*", Vector3(-54, 0, 0), 0.0, 2) + Salon._par("zanco_*", Vector3(78, 0, 0), 0.0, 2) + Salon._par("pie_*", Vector3(-34, 0, 0), 0.1, 2) + _pasos(1, Vector3(44, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.32, -0.06), 0.0, 2], ["cuerpo", Vector3(16, 0, 0), 0.1, 1], ["aguita", Vector3(14, 0, 10), 0.2, 2], ["escalera", Vector3(0, 0, 14), 0.3, 2], ["buche", "e", 0.3, 0.2, 2]]],
			}
		&"tero_pluviometro": # tres pasitos y se planta, con el agua del tubo buscando el nivel
			return {
				"idle": [1.8, [["cuello", Vector3(6, 0, 0), 0.0, 1], ["cabeza", Vector3(4, 22, 0), 0.1, 1], ["copete", Vector3(10, 0, 0), 0.2, 2], ["agua_t", Vector3(4, 0, 4), 0.3, 1], ["cola", Vector3(6, 0, 0), 0.2, 2], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [0.7, _pasos(1, Vector3(34, 0, 0)) + Salon._canas(1, Vector3(-30, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cuello", Vector3(-14, 0, 0), 0.1, 2], ["cabeza", Vector3(12, 0, 0), 0.15, 2], ["agua_t", Vector3(6, 0, 8), 0.2, 1], ["embudo", Vector3(4, 0, 3), 0.3, 2], ["cola", Vector3(10, 0, 0), 0.2, 2]]],
				"run": [0.36, _pasos(1, Vector3(56, 0, 0)) + Salon._canas(1, Vector3(-50, 0, 0)) + _onda("ala_i%d", 3, Vector3(0, 0, 16), 0.1) + _onda("ala_d%d", 3, Vector3(0, 0, -16), 0.1) + [["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["cuello", Vector3(-22, 0, 0), 0.1, 2], ["cabeza", Vector3(18, 0, 0), 0.15, 2], ["agua_t", Vector3(8, 0, 12), 0.2, 2], ["copete", Vector3(22, 0, 0), 0.2, 2]]],
			}
		&"paraguas_dado_vuelta": # araña fina: dos varillas quietas, dos que tantean, y la tela que late
			return {
				"idle": [1.9, Salon._fila("pata_*", 4, Vector3(0, 4, 3), 0.2) + [["cuerpo", "e", 0.04, 0.0, 1], ["cana", Vector3(5, 0, 6), 0.1, 1], ["correa", Vector3(0, 0, 20), 0.3, 2], ["curva_1", Vector3(6, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1], ["charco", Vector3(4, 0, 4), 0.2, 1]]],
				"walk": [0.7, Salon._fila("pata_*", 4, Vector3(0, 18, 8), 0.27) + Salon._fila("cana_*", 4, Vector3(0, 0, 14), 0.27) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cana", Vector3(8, 0, 10), 0.1, 1], ["correa", Vector3(0, 0, 34), 0.2, 2], ["cuerpo", Vector3(3, 0, 4), 0.1, 1]]],
				"run": [0.36, Salon._fila("pata_*", 4, Vector3(0, 28, 14), 0.27) + Salon._fila("cana_*", 4, Vector3(0, 0, 20), 0.27) + [["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 2], ["cana", Vector3(-16, 0, 12), 0.1, 1], ["correa", Vector3(0, 0, 50), 0.2, 2], ["cuerpo", Vector3(-8, 0, 6), 0.1, 1]]],
			}
		&"oveja_cumulo": # rumia niebla, mullida, y cada tanto un cuerno le chispea y mira para otro lado
			return {
				"idle": [2.4, Salon._par("oreja_*", Vector3(0, 0, 16), 0.3, 3) + [["cuerpo", "e", 0.03, 0.0, 1], ["cuello", Vector3(-14, 0, 0), 0.1, 1], ["cabeza", Vector3(8, 10, 0), 0.2, 1], ["cencerro", Vector3(16, 0, 0), 0.2, 2], ["rabo", Vector3(0, 18, 0), 0.4, 4], ["hocico", Vector3(6, 0, 5), 0.1, 4]]],
				"walk": [0.85, _pasos(2, Vector3(22, 0, 0)) + Salon._canas(2, Vector3(-20, 0, 0)) + Salon._par("oreja_*", Vector3(0, 0, 12), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuello", Vector3(8, 0, 4), 0.1, 2], ["cencerro", Vector3(30, 0, 0), 0.2, 2], ["rabo", Vector3(0, 24, 0), 0.3, 3], ["cuerpo", Vector3(0, 0, 3), 0.0, 1]]],
				"run": [0.44, _pasos(2, Vector3(40, 0, 0)) + Salon._canas(2, Vector3(-36, 0, 0)) + Salon._par("oreja_*", Vector3(0, 0, 34), 0.1, 2) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["cuerpo", Vector3(9, 0, 0), 0.1, 1], ["cuello", Vector3(-14, 0, 0), 0.2, 1], ["cencerro", Vector3(50, 0, 0), 0.2, 2], ["rabo", Vector3(20, 0, 0), 0.2, 2]]],
			}
		&"carpa_desarmada": # respira por la lona; los vientos la arrastran de a un estaca por vez
			return {
				"idle": [2.6, Salon._par("solapa_*", Vector3(0, -10, 0), 0.1, 1) + Salon._fila("viento_*", 3, Vector3(0, 0, 4), 0.2) + [["cuerpo", "e", 0.03, 0.0, 1], ["farol", Vector3(12, 0, 8), 0.2, 1], ["saco", Vector3(0, 6, 0), 0.3, 1], ["mochila", Vector3(3, 0, 0), 0.4, 1], ["vuelta_s", Vector3(0, 0, 20), 0.2, 1]]],
				"walk": [0.95, Salon._fila("viento_*", 3, Vector3(20, 0, 10), 0.33) + Salon._fila("pata_*", 3, Vector3(0, 0, 14), 0.33) + Salon._par("solapa_*", Vector3(0, -16, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuerpo", Vector3(3, 0, 4), 0.1, 1], ["farol", Vector3(26, 0, 10), 0.2, 2], ["mochila", Vector3(6, 0, 0), 0.3, 2]]],
				"run": [0.52, Salon._fila("viento_*", 3, Vector3(32, 0, 16), 0.33) + Salon._fila("pata_*", 3, Vector3(0, 0, 20), 0.33) + Salon._par("solapa_*", Vector3(0, -30, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(6, 0, 6), 0.1, 1], ["farol", Vector3(44, 0, 16), 0.2, 2], ["mochila", Vector3(12, 0, 0), 0.3, 2], ["cuerpo", "e", 0.05, 0.2, 2]]],
			}
		&"barrilito_fiel": # jadea, mira la puerta que no hay y mueve la cola por las dudas
			return {
				"idle": [1.6, _onda("rabo_%d", 3, Vector3(0, 22, 0), 0.12) + Salon._par("oreja_*", Vector3(0, 0, 6), 0.3, 2) + [["quijada", Vector3(-10, 0, 0), 0.0, 3], ["lengua", Vector3(8, 0, 0), 0.1, 3], ["cabeza", Vector3(6, 8, 6), 0.2, 1], ["cuerpo", "e", 0.02, 0.0, 3], ["barril", Vector3(0, 0, 4), 0.2, 1]]],
				"walk": [0.8, _pasos(2, Vector3(24, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + Salon._par("oreja_*", Vector3(0, 0, 16), 0.2, 2) + _onda("rabo_%d", 3, Vector3(0, 28, 0), 0.12) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuello", Vector3(-8, 0, 3), 0.1, 2], ["barril", Vector3(16, 0, 8), 0.2, 2], ["quijada", Vector3(-8, 0, 0), 0.2, 2]]],
				"run": [0.42, _pasos(2, Vector3(46, 0, 0)) + Salon._canas(2, Vector3(-42, 0, 0)) + Salon._par("oreja_*", Vector3(0, 0, 40), 0.2, 2) + _onda("rabo_%d", 3, Vector3(14, 16, 0), 0.1) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["cuerpo", Vector3(9, 0, 0), 0.1, 1], ["cuello", Vector3(-12, 0, 0), 0.2, 2], ["barril", Vector3(34, 0, 12), 0.2, 2], ["lengua", Vector3(0, 30, 0), 0.3, 1]]],
			}
		&"ciempies_pararrayos": # todo el cuerpo es una onda; las varitas se inclinan para el lado de la próxima tormenta
			return {
				"idle": [1.8, _onda("anillo_%d", 5, Vector3(3, 7, 0), 0.14) + _onda("varita_%d", 5, Vector3(8, 0, 8), 0.14) + Salon._par("antena_*", Vector3(10, 0, 8), 0.1, 2) + Salon._par("quijada_*", Vector3(0, 10, 0), 0.2, 2) + [["vara", Vector3(6, 0, 4), 0.2, 1], ["cable", Vector3(0, 20, 0), 0.3, 1]]],
				"walk": [0.75, _onda("anillo_%d", 5, Vector3(0, 13, 0), 0.16) + Salon._fila("pata_*", 5, Vector3(0, 20, 10), 0.2) + Salon._fila("cana_*", 5, Vector3(0, 0, 10), 0.2) + Salon._fila("patita_*", 2, Vector3(0, 20, 10), 0.2) + Salon._par("antena_*", Vector3(14, 0, 0), 0.2, 2) + _onda("varita_%d", 5, Vector3(10, 0, 6), 0.16) + [["cuerpo", Vector3(0, 10, 0), 0.0, 1], ["cable", Vector3(0, 34, 0), 0.4, 1]]],
				"run": [0.38, _onda("anillo_%d", 5, Vector3(3, 18, 0), 0.16) + Salon._fila("pata_*", 5, Vector3(0, 32, 14), 0.2) + Salon._fila("cana_*", 5, Vector3(0, 0, 16), 0.2) + Salon._fila("patita_*", 2, Vector3(0, 32, 14), 0.2) + Salon._par("antena_*", Vector3(-20, 0, 0), 0.2, 2) + [["cuerpo", Vector3(0, 14, 0), 0.0, 1], ["cable", Vector3(0, 50, 0), 0.4, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
			}
		&"reposera_mordelona": # se despereza: el respaldo sube, baja, y las tiras cuentan los segundos
			return {
				"idle": [2.0, Salon._par("tiras_*", Vector3(16, 0, 8), 0.2, 2) + [["respaldo", Vector3(9, 0, 0), 0.0, 1], ["asiento", Vector3(-3, 0, 0), 0.0, 1], ["cabezal", Vector3(20, 0, 0), 0.1, 1], ["toalla", Vector3(0, 0, 8), 0.3, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [0.7, Salon._par("pata_*0", Vector3(26, 0, 0), 0.0, 1) + Salon._par("pata_*1", Vector3(26, 0, 0), 0.5, 1) + Salon._par("tiras_*", Vector3(30, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["respaldo", Vector3(14, 0, 0), 0.1, 2], ["asiento", Vector3(-6, 0, 0), 0.1, 2], ["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["toalla", Vector3(0, 0, 16), 0.3, 2]]],
				"run": [0.38, Salon._par("pata_*0", Vector3(42, 0, 0), 0.0, 1) + Salon._par("pata_*1", Vector3(42, 0, 0), 0.5, 1) + Salon._par("tiras_*", Vector3(50, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["respaldo", Vector3(24, 0, 0), 0.1, 2], ["asiento", Vector3(-9, 0, 0), 0.1, 2], ["cuerpo", Vector3(0, 0, 9), 0.0, 1], ["toalla", Vector3(0, 0, 30), 0.3, 2]]],
			}
		&"cocodrilo_acordeon": # el fuelle entra y sale con la respiración, un compás de tres por cuatro
			return {
				"idle": [1.8, _onda("fuelle_%d", 6, Vector3(0, 5, 2), 0.12) + _onda("cola_%d", 4, Vector3(0, 9, 0), 0.15) + [["fuelle_2", "e", 0.12, 0.0, 1], ["quijada", Vector3(-7, 0, 0), 0.1, 1], ["correa", Vector3(8, 0, 0), 0.2, 2], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [0.9, _onda("fuelle_%d", 6, Vector3(0, 7, 0), 0.14) + Salon._par("pata_*0", Vector3(20, 0, 10), 0.0, 1) + Salon._par("trasera_*", Vector3(20, 0, 10), 0.5, 1) + Salon._par("garra_*0", Vector3(-14, 0, 0), 0.1, 1) + _onda("cola_%d", 4, Vector3(0, 14, 0), 0.15) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cuerpo", Vector3(0, 8, 3), 0.1, 1], ["fuelle_2", "e", 0.2, 0.2, 2]]],
				"run": [0.46, _onda("fuelle_%d", 6, Vector3(0, 9, 0), 0.14) + Salon._par("pata_*0", Vector3(36, 0, 14), 0.0, 1) + Salon._par("trasera_*", Vector3(36, 0, 14), 0.5, 1) + Salon._par("garra_*0", Vector3(-24, 0, 0), 0.1, 1) + _onda("cola_%d", 4, Vector3(0, 22, 0), 0.13) + [["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cuerpo", Vector3(4, 11, 4), 0.1, 1], ["fuelle_2", "e", 0.35, 0.2, 2], ["quijada", Vector3(-9, 0, 0), 0.2, 2]]],
			}
		&"altavoz_pregonero": # trípode que cambia el peso de pata, con la bocina buscando a quién contarle
			return {
				"idle": [2.2, Salon._par("trompeta_*", Vector3(6, 8, 0), 0.2, 2) + _onda("cable_%d", 5, Vector3(5, 0, 8), 0.14) + [["cuerpo", Vector3(5, 16, 0), 0.0, 1], ["bala", Vector3(8, 0, 0), 0.1, 4], ["pata_0", Vector3(3, 0, 0), 0.1, 1], ["pajarito", Vector3(0, 40, 0), 0.3, 1], ["bala", "e", 0.08, 0.0, 6]]],
				"walk": [0.8, _onda("cable_%d", 5, Vector3(8, 0, 14), 0.14) + [["pata_0", Vector3(22, 0, 0), 0.0, 1], ["pata_1", Vector3(22, 0, 0), 0.33, 1], ["pata_2", Vector3(22, 0, 0), 0.66, 1], ["cana_0", Vector3(-16, 0, 0), 0.1, 1], ["cana_1", Vector3(-16, 0, 0), 0.43, 1], ["cana_2", Vector3(-16, 0, 0), 0.76, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 3], ["cuerpo", Vector3(0, 8, 5), 0.1, 1], ["pajarito", Vector3(0, 0, 20), 0.2, 2]]],
				"run": [0.42, _onda("cable_%d", 5, Vector3(14, 0, 22), 0.12) + [["pata_0", Vector3(36, 0, 0), 0.0, 1], ["pata_1", Vector3(36, 0, 0), 0.33, 1], ["pata_2", Vector3(36, 0, 0), 0.66, 1], ["cana_0", Vector3(-28, 0, 0), 0.1, 1], ["cana_1", Vector3(-28, 0, 0), 0.43, 1], ["cana_2", Vector3(-28, 0, 0), 0.76, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 3], ["cuerpo", Vector3(-10, 10, 8), 0.1, 1], ["bocina", Vector3(0, 0, 10), 0.2, 2]]],
			}
		&"buzon_lleno": # salta sobre su poste con las cartas asomando; tose y se las vuelve a tragar
			return {
				"idle": [2.1, _onda("carta_%d", 3, Vector3(8, 0, 6), 0.2) + Salon._par("brazo_*", Vector3(6, 0, 6), 0.1, 1) + [["labio_a", Vector3(8, 0, 0), 0.0, 2], ["labio_b", Vector3(-6, 0, 0), 0.0, 2], ["cuerpo", Vector3(0, 5, 2), 0.2, 1], ["banderita", Vector3(6, 0, 0), 0.3, 2], ["cuerpo", "e", 0.02, 0.0, 2]]],
				"walk": [0.75, Salon._par("brazo_*", Vector3(26, 0, 12), 0.1, 1) + _onda("carta_%d", 3, Vector3(16, 0, 8), 0.2) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["cuerpo", Vector3(-5, 0, 7), 0.1, 1], ["poste", Vector3(9, 0, -7), 0.1, 1], ["poste_b", Vector3(-14, 0, 0), 0.2, 2], ["banderita", Vector3(14, 0, 0), 0.2, 2], ["puerta", Vector3(0, 8, 0), 0.3, 2]]],
				"run": [0.42, Salon._par("brazo_*", Vector3(48, 0, 20), 0.1, 1) + _onda("carta_%d", 3, Vector3(28, 0, 10), 0.2) + [["cuerpo", "p", Vector3(0, 0.28, 0), 0.0, 2], ["cuerpo", Vector3(-12, 0, 9), 0.1, 1], ["poste", Vector3(16, 0, -9), 0.1, 1], ["poste_b", Vector3(-26, 0, 0), 0.2, 2], ["banderita", Vector3(30, 0, 0), 0.2, 2], ["puerta", Vector3(0, 18, 0), 0.3, 2]]],
			}
		&"saltamontes_esqui": # flexiona, flexiona, flexiona; las tablas no se mueven un centímetro
			return {
				"idle": [1.3, Salon._par("muslo_*", Vector3(9, 0, 0), 0.0, 1) + Salon._par("tibia_*", Vector3(-9, 0, 0), 0.0, 1) + Salon._par("antena_*", Vector3(14, 0, 8), 0.2, 1) + _onda("aro_%d", 4, Vector3(4, 0, 0), 0.12) + Salon._par("baston_*", Vector3(8, 0, 0), 0.1, 1) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 1], ["cabeza", Vector3(6, 10, 0), 0.3, 1], ["punta_b", Vector3(14, 0, 10), 0.2, 1]]],
				"walk": [0.8, _pasos(1, Vector3(34, 0, 0)) + Salon._canas(1, Vector3(-24, 0, 0)) + Salon._par("antena_*", Vector3(20, 0, 0), 0.2, 2) + [["muslo_i", Vector3(24, 0, 0), 0.0, 1], ["muslo_d", Vector3(24, 0, 0), 0.5, 1], ["tibia_i", Vector3(-14, 0, 0), 0.0, 1], ["tibia_d", Vector3(-14, 0, 0), 0.5, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuerpo", Vector3(4, 0, 5), 0.1, 1], ["punta_b", Vector3(24, 0, 14), 0.2, 2]]],
				"run": [0.42, _pasos(1, Vector3(60, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + Salon._par("antena_*", Vector3(-30, 0, 0), 0.2, 2) + _onda("aro_%d", 4, Vector3(8, 0, 0), 0.1) + [["muslo_i", Vector3(36, 0, 0), 0.0, 1], ["muslo_d", Vector3(36, 0, 0), 0.5, 1], ["tibia_i", Vector3(-20, 0, 0), 0.0, 1], ["tibia_d", Vector3(-20, 0, 0), 0.5, 1], ["cuerpo", "p", Vector3(0, 0.13, -0.04), 0.0, 2], ["cuerpo", Vector3(-9, 0, 8), 0.1, 1], ["punta_b", Vector3(40, 0, 20), 0.2, 2]]],
			}
		&"globo_sonda": # sube y baja como una medusa; la cajita le cuelga y sigue anotando
			return {
				"idle": [2.4, _onda("hebra_%d", 4, Vector3(8, 0, 8), 0.2) + _onda("hebrab_%d", 4, Vector3(10, 0, 10), 0.3) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuerpo", "e", 0.05, 0.2, 1], ["cordel", Vector3(6, 0, 8), 0.2, 1], ["caja_s", Vector3(0, 14, 0), 0.3, 1], ["helice", Vector3(0, 120, 0), 0.0, 1], ["aguja", Vector3(0, 0, 30), 0.1, 3]]],
				"walk": [1.2, _onda("hebra_%d", 4, Vector3(16, 0, 8), 0.2) + _onda("hebrab_%d", 4, Vector3(18, 0, 10), 0.3) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.0, 1], ["cuerpo", "e", 0.09, 0.2, 1], ["cuerpo", Vector3(-6, 0, 5), 0.1, 1], ["cordel", Vector3(16, 0, 8), 0.2, 1], ["helice", Vector3(0, 170, 0), 0.0, 1], ["caja_s", Vector3(0, 20, 8), 0.3, 1]]],
				"run": [0.7, _onda("hebra_%d", 4, Vector3(26, 0, 10), 0.2) + _onda("hebrab_%d", 4, Vector3(26, 0, 12), 0.3) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.0, 1], ["cuerpo", "e", 0.15, 0.2, 1], ["cuerpo", Vector3(-14, 0, 8), 0.1, 1], ["cordel", Vector3(30, 0, 10), 0.2, 1], ["helice", Vector3(0, 175, 0), 0.0, 2], ["caja_s", Vector3(0, 26, 12), 0.3, 1]]],
			}
		&"topo_sinfin": # el sinfín en punto muerto, y el motor que le mueve toda la panza
			return {
				"idle": [1.4, [["sinfin", Vector3(0, 0, 40), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.012, 0), 0.0, 6], ["cuerpo", Vector3(2, 3, 0), 0.2, 1], ["eyector", Vector3(0, 14, 0), 0.3, 1], ["chimenea", Vector3(4, 0, 4), 0.1, 6], ["cola", Vector3(0, 20, 0), 0.4, 1], ["banderin", Vector3(10, 0, 0), 0.2, 2]]],
				"walk": [0.9, Salon._par("pala_*0", Vector3(20, 0, 10), 0.0, 1) + Salon._par("pala_*1", Vector3(20, 0, 10), 0.5, 1) + Salon._par("mano_*0", Vector3(-14, 0, 0), 0.1, 1) + [["sinfin", Vector3(0, 0, 120), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuerpo", Vector3(4, 5, 4), 0.1, 1], ["eyector", Vector3(0, 24, 0), 0.3, 1], ["cola", Vector3(0, 28, 0), 0.4, 1], ["banderin", Vector3(20, 0, 0), 0.2, 2]]],
				"run": [0.46, Salon._par("pala_*0", Vector3(36, 0, 14), 0.0, 1) + Salon._par("pala_*1", Vector3(36, 0, 14), 0.5, 1) + Salon._par("mano_*0", Vector3(-24, 0, 0), 0.1, 1) + [["sinfin", Vector3(0, 0, 175), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(7, 7, 6), 0.1, 1], ["eyector", Vector3(0, 34, 0), 0.3, 1], ["cola", Vector3(0, 40, 0), 0.4, 1], ["banderin", Vector3(36, 0, 0), 0.2, 2]]],
			}
		&"osa_estufa": # se balancea como quien cuida una cuna, y el fuego le late atrás de la mica
			return {
				"idle": [2.6, Salon._par("brazo_*", Vector3(6, 0, 4), 0.2, 1) + [["cuerpo", Vector3(0, 0, 4), 0.0, 1], ["fuego_v", "e", 0.15, 0.0, 3], ["humo_0", Vector3(0, 0, 12), 0.1, 1], ["humo_1", Vector3(0, 0, 18), 0.2, 1], ["cabeza", Vector3(5, 8, 0), 0.3, 1], ["quijada", Vector3(-5, 0, 0), 0.4, 1], ["pavita", Vector3(0, 0, 8), 0.2, 4]]],
				"walk": [0.95, _pasos(1, Vector3(22, 0, 0)) + Salon._canas(1, Vector3(-18, 0, 0)) + Salon._par("antebrazo_*", Vector3(10, 0, 0), 0.2, 2) + [["cuerpo", Vector3(0, 6, 7), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0.0, 1], ["puerta", Vector3(0, 6, 0), 0.2, 2], ["pavita", Vector3(0, 0, 14), 0.2, 2], ["humo_0", Vector3(10, 0, 14), 0.1, 1]]],
				"run": [0.54, _pasos(1, Vector3(36, 0, 0)) + Salon._canas(1, Vector3(-30, 0, 0)) + Salon._par("antebrazo_*", Vector3(20, 0, 0), 0.2, 2) + [["cuerpo", Vector3(-8, 8, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(40, 0, 0), 0.0, 1], ["puerta", Vector3(0, 14, 0), 0.2, 2], ["pavita", Vector3(0, 0, 22), 0.2, 2], ["humo_0", Vector3(20, 0, 14), 0.1, 1], ["quijada", Vector3(-12, 0, 0), 0.3, 2]]],
			}
		&"pavo_almanaque": # camina inflado y se le vuelan las hojas, que son todas la misma
			return {
				"idle": [2.0, _onda("hoja_%d", 9, Vector3(5, 0, 2), 0.1) + [["cuello", Vector3(8, 0, 4), 0.0, 1], ["cabeza", Vector3(8, 14, 0), 0.1, 2], ["moco", Vector3(14, 0, 8), 0.2, 2], ["papada", Vector3(10, 0, 0), 0.2, 2], ["sello", Vector3(0, 20, 0), 0.3, 1], ["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [0.75, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + _onda("hoja_%d", 9, Vector3(9, 0, 2), 0.1) + [["cuello", Vector3(-14, 0, 0), 0.1, 2], ["cabeza", Vector3(14, 0, 0), 0.15, 2], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 5), 0.0, 1], ["moco", Vector3(24, 0, 10), 0.2, 2], ["papada", Vector3(18, 0, 0), 0.2, 2]]],
				"run": [0.4, _pasos(1, Vector3(50, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + _onda("hoja_%d", 9, Vector3(18, 0, 3), 0.1) + _onda("ala_i%d", 2, Vector3(0, 0, 20), 0.1) + _onda("ala_d%d", 2, Vector3(0, 0, -20), 0.1) + [["cuello", Vector3(-22, 0, 0), 0.1, 2], ["cabeza", Vector3(20, 0, 0), 0.15, 2], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 2], ["cuerpo", Vector3(-8, 0, 6), 0.0, 1], ["moco", Vector3(40, 0, 14), 0.2, 2]]],
			}
		&"casilla_de_persianas": # se acomoda en los zancos y espía entre las tablitas
			return {
				"idle": [2.5, Salon._par("hoja_*", Vector3(0, -8, 0), 0.2, 1) + Salon._fila("tablita_*", 6, Vector3(9, 0, 0), 0.12) + [["cuerpo", Vector3(0, 8, 2), 0.0, 1], ["veletin", Vector3(0, 50, 0), 0.1, 1], ["mercurio", "e", 0.2, 0.0, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.3, 1], ["cuaderno", Vector3(10, 0, 4), 0.2, 1]]],
				"walk": [0.95, _pasos(2, Vector3(20, 0, 0)) + Salon._canas(2, Vector3(-20, 0, 0)) + Salon._par("hoja_*", Vector3(0, -14, 0), 0.2, 2) + Salon._fila("tablita_*", 6, Vector3(14, 0, 0), 0.12) + Salon._par("baranda_*", Vector3(6, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuerpo", Vector3(0, 4, 6), 0.0, 1], ["veletin", Vector3(0, 80, 0), 0.1, 1], ["cuaderno", Vector3(22, 0, 8), 0.2, 2]]],
				"run": [0.52, _pasos(2, Vector3(34, 0, 0)) + Salon._canas(2, Vector3(-34, 0, 0)) + Salon._par("hoja_*", Vector3(0, -26, 0), 0.2, 2) + Salon._fila("tablita_*", 6, Vector3(22, 0, 0), 0.12) + Salon._par("baranda_*", Vector3(12, 0, 0), 0.2, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(-6, 6, 8), 0.0, 1], ["veletin", Vector3(0, 120, 0), 0.1, 1], ["cuaderno", Vector3(38, 0, 12), 0.2, 2]]],
			}
		&"temporal_clavado": # tira del clavo, para acá, para allá; el cartel golpea y él se queda
			return {
				"idle": [3.0, _onda("remolino_%d", 5, Vector3(0, 40, 6), 0.14) + Salon._fila("brazo_*", 3, Vector3(6, 0, 5), 0.15) + Salon._par("soga_*", Vector3(0, 0, 6), 0.3, 1) + Salon._par("rayo_*0", Vector3(0, 0, 6), 0.1, 5) + [["cuerpo", Vector3(3, 8, 3), 0.0, 1], ["aguja", Vector3(0, 0, 20), 0.1, 3], ["cartel_c", Vector3(0, 0, 7), 0.2, 2], ["cuerpo", "e", 0.02, 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.2, 1]]],
				"walk": [1.3, _onda("remolino_%d", 5, Vector3(0, 80, 9), 0.14) + Salon._fila("brazo_*", 3, Vector3(14, 0, 6), 0.15) + Salon._par("soga_*", Vector3(16, 0, 8), 0.3, 1) + Salon._par("rayo_*1", Vector3(0, 0, 8), 0.1, 4) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(-7, 6, 6), 0.1, 1], ["aguja", Vector3(0, 0, 40), 0.1, 2], ["cartel_c", Vector3(10, 0, 12), 0.2, 2]]],
				"run": [0.8, _onda("remolino_%d", 5, Vector3(0, 120, 12), 0.14) + Salon._fila("brazo_*", 3, Vector3(22, 0, 8), 0.15) + Salon._par("soga_*", Vector3(30, 0, 10), 0.3, 1) + Salon._par("rayo_*1", Vector3(0, 0, 12), 0.1, 4) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["cuerpo", Vector3(-14, 8, 8), 0.1, 1], ["aguja", Vector3(0, 0, 60), 0.1, 2], ["cartel_c", Vector3(20, 0, 18), 0.2, 2]]],
			}
	return {}

## En segundos reales: el golpe cae justo cuando se llena la marca (0,6 s el de cerca y 1 s el de los frentes).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"anemometro_brincon": # se comprime como resorte y suelta la hélice en horizontal, una vuelta completa
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, -0.22, 0.05), "e:resorte_0": Vector3(1.15, 0.7, 1.15), "buje": Vector3(0, -70, 0), "cuerpo": Vector3(10, 0, 0), "brazo_*": Vector3(0, 0, 40)})], [0.6, Salon._am({"p:cuerpo": Vector3(0, 0.06, -0.22), "buje": Vector3(24, 40, 0), "mastil": Vector3(-40, 0, 0), "cuerpo": Vector3(-12, 0, 0), "brazo_*": Vector3(0, 0, 60)})], [0.79, {"buje": Vector3(24, 160, 0), "mastil": Vector3(-44, 0, 20), "cuerpo": Vector3(-8, -14, 0), "p:cuerpo": Vector3(0, 0.1, -0.15)}], [0.93, {"buje": Vector3(24, 290, 0), "mastil": Vector3(-40, 0, -20), "cuerpo": Vector3(-8, 14, 0)}], [1.25, {"buje": Vector3(0, 360, 0), "mastil": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.85 , [[0.0, {}], [0.4, Salon._am({"p:cuerpo": Vector3(0, -0.15, 0), "aguja": Vector3(0, 0, -70), "brazo_*": Vector3(0, 0, 70), "buje": Vector3(0, 60, 0)})], [0.8, {"p:cuerpo": Vector3(0, -0.24, 0), "aguja": Vector3(0, 0, -100), "buje": Vector3(0, 170, 0), "cuerpo": Vector3(8, 0, 0)}], [1.0, Salon._am({"p:cuerpo": Vector3(0, 0.3, 0), "aguja": Vector3(0, 0, 60), "buje": Vector3(0, 300, 0), "cuerpo": Vector3(-8, 0, 0), "brazo_*": Vector3(0, 0, 110)})], [1.95, {"p:cuerpo": Vector3(0, 0.34, 0), "buje": Vector3(0, 900, 0), "cuerpo": Vector3(0, 0, 6), "aguja": Vector3(0, 0, 90)}], [2.1, Salon._am({"p:cuerpo": Vector3(0, -0.2, 0), "buje": Vector3(0, 960, 0), "cuerpo": Vector3(0, 0, 0), "brazo_*": Vector3(0, 0, 20)})], [2.5, Salon._am({"p:cuerpo": Vector3(0, 0.26, 0), "buje": Vector3(0, 1200, 0), "cuerpo": Vector3(0, 0, -6), "brazo_*": Vector3(0, 0, 100)})], [2.95, {"p:cuerpo": Vector3(0, -0.2, 0), "buje": Vector3(0, 1400, 0), "aguja": Vector3(0, 0, -40)}], [3.4, {"buje": Vector3(0, 1440, 0), "p:cuerpo": Vector3(0, 0.04, 0)}], [3.84, {"buje": Vector3(0, 1440, 0)}], [3.85 , {}]]]
		&"manga_hambrienta": # junta aire hasta ponerse dura, da el tarascón y devuelve todo de un soplido
			o["attack_a"] = [1.55 , [[0.0, {}], [0.32, {"p:cuerpo": Vector3(0, 0.12, 0.3), "cuerpo": Vector3(14, 0, 0), "e:pano_1": Vector3(1.15, 1.15, 0.9), "labio": Vector3(40, 0, 0), "mastil": Vector3(-30, 0, 0)}], [0.6, {"p:cuerpo": Vector3(0, -0.25, -0.45), "cuerpo": Vector3(-10, 0, 0), "labio": Vector3(-30, 0, 0), "e:pano_1": Vector3(0.85, 0.85, 1.1), "pano_0": Vector3(-10, 0, 0), "mastil": Vector3(30, 0, 0)}], [0.85, {"p:cuerpo": Vector3(0, -0.2, -0.1), "cuerpo": Vector3(8, 0, 0), "labio": Vector3(0, 0, 0), "e:pano_1": Vector3(1.3, 1.3, 0.9), "e:pano_3": Vector3(1.25, 1.25, 0.9)}], [1.05, {"p:cuerpo": Vector3(0, -0.15, -0.35), "cuerpo": Vector3(-6, 0, 0), "labio": Vector3(46, 0, 0), "e:pano_1": Vector3(0.8, 0.8, 1.15), "e:pano_3": Vector3(0.85, 0.85, 1.15), "mastil": Vector3(40, 0, 0)}], [1.3, {"p:cuerpo": Vector3(0, 0, -0.1), "labio": Vector3(10, 0, 0)}], [1.55 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, {"p:cuerpo": Vector3(0, 0.3, 0.2), "cuerpo": Vector3(16, 0, 0), "pano_1": Vector3(-14, 0, 0), "pano_3": Vector3(-14, 0, 0), "labio": Vector3(30, 0, 0)}], [0.8, {"p:cuerpo": Vector3(0, 0.45, 0.3), "cuerpo": Vector3(20, 0, 14), "e:pano_1": Vector3(1.2, 1.2, 1), "e:pano_3": Vector3(1.2, 1.2, 1)}], [1.0, {"p:cuerpo": Vector3(0, 0.2, -0.2), "cuerpo": Vector3(-8, 0, -8), "labio": Vector3(50, 0, 0), "e:pano_1": Vector3(0.9, 0.9, 1.1), "mastil": Vector3(50, 0, 0)}], [1.5, {"cuerpo": Vector3(-6, 14, -14), "pano_1": Vector3(0, 18, 0), "pano_3": Vector3(0, 18, 0), "labio": Vector3(44, 0, 0)}], [2.0, {"p:cuerpo": Vector3(0, -0.1, -0.3), "cuerpo": Vector3(-10, -10, 10), "pano_1": Vector3(0, -22, 0), "pano_3": Vector3(0, -22, 0), "labio": Vector3(10, 0, 0)}], [2.4, {"p:cuerpo": Vector3(0, 0.3, 0.1), "cuerpo": Vector3(12, -16, 16), "pano_1": Vector3(0, 24, 0), "labio": Vector3(50, 0, 0)}], [2.9, {"p:cuerpo": Vector3(0, -0.1, -0.3), "cuerpo": Vector3(-12, 14, -10), "pano_1": Vector3(0, -24, 0), "pano_3": Vector3(0, -20, 0), "labio": Vector3(0, 0, 0)}], [3.4, {"p:cuerpo": Vector3(0, 0.05, 0), "cuerpo": Vector3(0, 0, 0)}], [3.8 , {}]]]
		&"rana_de_frasco": # abre la boca hasta las orejas, suelta la lengua y cae de panza
			o["attack_a"] = [1.7 , [[0.0, {}], [0.3, {"p:cuerpo": Vector3(0, -0.08, 0.12), "cuerpo": Vector3(12, 0, 0), "cabeza": Vector3(16, 0, 0), "e:buche": Vector3(1.6, 1.6, 1.6), "quijada": Vector3(-10, 0, 0)}], [0.6, {"p:cuerpo": Vector3(0, 0.02, -0.12), "cabeza": Vector3(-4, 0, 0), "quijada": Vector3(-38, 0, 0), "p:lengua": Vector3(0, 0.02, -1.5), "e:lengua": Vector3(1.4, 1, 9), "e:buche": Vector3(0.7, 0.7, 0.7)}], [0.78, {"quijada": Vector3(-30, 0, 0), "p:lengua": Vector3(0, 0.02, -0.7), "e:lengua": Vector3(1.2, 1, 4)}], [0.95, Salon._am({"p:cuerpo": Vector3(0, 0.5, -0.5), "cuerpo": Vector3(18, 0, 0), "muslo_*": Vector3(-70, 0, 0), "zanco_*": Vector3(90, 0, 0), "quijada": Vector3(0, 0, 0)})], [1.12, {"p:cuerpo": Vector3(0, -0.14, -0.7), "cuerpo": Vector3(-8, 0, 0), "e:panza": Vector3(1.25, 0.75, 1.25), "aguita": Vector3(16, 0, 0)}], [1.4, {"p:cuerpo": Vector3(0, 0, -0.35), "e:panza": Vector3(1, 1, 1)}], [1.7 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.35, {"p:escalera": Vector3(0, 0.12, 0), "cabeza": Vector3(20, 0, 0), "e:buche": Vector3(1.4, 1.4, 1.4), "cuerpo": Vector3(8, 0, 0)}], [0.75, {"p:escalera": Vector3(0, 0.22, 0), "e:buche": Vector3(2, 2, 2), "cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0)}], [1.0, {"p:escalera": Vector3(0, -0.1, 0), "quijada": Vector3(-34, 0, 0), "e:buche": Vector3(0.6, 0.6, 0.6), "cuerpo": Vector3(-4, 0, 0)}], [1.6, Salon._am({"p:cuerpo": Vector3(0, 0.42, 0), "cuerpo": Vector3(10, 0, 0), "muslo_*": Vector3(-60, 0, 0), "zanco_*": Vector3(80, 0, 0), "quijada": Vector3(0, 0, 0)})], [2.0, {"p:cuerpo": Vector3(0, -0.12, 0), "e:panza": Vector3(1.2, 0.8, 1.2), "p:escalera": Vector3(0, -0.14, 0)}], [2.4, Salon._am({"p:cuerpo": Vector3(0, 0.42, 0), "muslo_*": Vector3(-60, 0, 0), "zanco_*": Vector3(80, 0, 0), "e:panza": Vector3(1, 1, 1)})], [2.75, {"p:cuerpo": Vector3(0, -0.12, 0), "e:panza": Vector3(1.2, 0.8, 1.2), "p:escalera": Vector3(0, -0.18, 0), "e:buche": Vector3(1.4, 1.4, 1.4)}], [3.3, {"p:escalera": Vector3(0, -0.05, 0), "e:buche": Vector3(1, 1, 1)}], [3.7 , {}]]]
		&"tero_pluviometro": # abre las alas, muestra los espolones y los cruza en tijera
			o["attack_a"] = [1.4 , [[0.0, {}], [0.28, {"p:cuerpo": Vector3(0, 0.12, 0.12), "cuerpo": Vector3(18, 0, 0), "ala_i0": Vector3(0, 0, 96), "ala_d0": Vector3(0, 0, -96), "cuello": Vector3(16, 0, 0), "copete": Vector3(-30, 0, 0)}], [0.6, {"p:cuerpo": Vector3(0, 0.04, -0.3), "cuerpo": Vector3(-8, -26, 0), "ala_d0": Vector3(30, 60, -40), "ala_i0": Vector3(0, 0, 80), "cabeza": Vector3(-14, 0, 0), "pata_i0": Vector3(30, 0, 0)}], [0.84, {"p:cuerpo": Vector3(0, 0.04, -0.36), "cuerpo": Vector3(-8, 28, 0), "ala_i0": Vector3(30, -60, 40), "ala_d0": Vector3(0, 0, -60), "pata_d0": Vector3(30, 0, 0)}], [1.1, {"p:cuerpo": Vector3(0, 0, -0.1), "cuerpo": Vector3(0, 0, 0), "cuello": Vector3(-6, 0, 0), "cabeza": Vector3(0, 30, 0)}], [1.4 , {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.35, {"cuello": Vector3(30, 0, 0), "cabeza": Vector3(26, 0, 0), "ala_i0": Vector3(0, 0, 50), "ala_d0": Vector3(0, 0, -50), "tubo": Vector3(10, 0, 0)}], [0.75, {"cuello": Vector3(40, 0, 0), "cabeza": Vector3(34, 0, 0), "ala_i0": Vector3(0, 0, 100), "ala_d0": Vector3(0, 0, -100), "tubo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0)}], [1.0, {"cuello": Vector3(-10, 0, 0), "cabeza": Vector3(0, 0, 0), "tubo": Vector3(-50, 0, 0), "cuerpo": Vector3(-16, 0, 0), "p:agua_t": Vector3(0, 0.2, 0)}], [1.5, {"tubo": Vector3(-20, 0, 30), "cuerpo": Vector3(0, 0, -10), "p:cuerpo": Vector3(0, 0.4, 0), "ala_i0": Vector3(0, 0, 60), "ala_d0": Vector3(0, 0, -60)}], [2.02, {"tubo": Vector3(-60, 0, 0), "cuerpo": Vector3(-18, 0, 0), "p:cuerpo": Vector3(0, 0, 0), "p:agua_t": Vector3(0, 0.18, 0)}], [2.3, {"tubo": Vector3(-20, 0, -30), "p:cuerpo": Vector3(0, 0.4, 0), "ala_i0": Vector3(0, 0, 100), "ala_d0": Vector3(0, 0, -100)}], [2.57, {"tubo": Vector3(-60, 0, 0), "cuerpo": Vector3(-18, 14, 0), "p:cuerpo": Vector3(0, 0, 0), "p:agua_t": Vector3(0, 0.1, 0)}], [2.85, {"tubo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0.45, 0), "cuerpo": Vector3(8, 0, 0)}], [3.12, {"tubo": Vector3(-64, 0, 0), "cuerpo": Vector3(-20, -12, 0), "p:cuerpo": Vector3(0, 0, 0), "cuello": Vector3(20, 0, 0)}], [3.6, {"tubo": Vector3(0, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [4.0, {}]]]
		&"paraguas_dado_vuelta": # se para sobre las patas de atrás y clava las de adelante de a una
			o["attack_a"] = [1.5 , [[0.0, {}], [0.32, Salon._am({"cuerpo": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.15), "pata_*0": Vector3(0, 30, -40), "pata_*1": Vector3(0, 24, -34), "cana": Vector3(-20, 0, 0)})], [0.6, {"cuerpo": Vector3(-6, -14, 0), "p:cuerpo": Vector3(0, -0.06, -0.25), "pata_i0": Vector3(0, 20, 30), "cana_i0": Vector3(0, 0, -20)}], [0.75, {"cuerpo": Vector3(-8, -5, 0), "pata_i1": Vector3(0, 20, 30), "pata_i0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.28)}], [0.87, {"cuerpo": Vector3(-8, 8, 0), "pata_d1": Vector3(0, -20, -30), "pata_i1": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.3)}], [1.0, {"cuerpo": Vector3(-8, 16, 0), "pata_d0": Vector3(0, -20, -30), "pata_d1": Vector3(0, 0, 0), "cana": Vector3(-30, 0, 0)}], [1.25, {"cuerpo": Vector3(0, 0, 0), "pata_d0": Vector3(0, 0, 0)}], [1.5 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, Salon._am({"e:cuerpo": Vector3(0.6, 1.5, 0.6), "p:cuerpo": Vector3(0, -0.1, 0), "cana": Vector3(0, 60, 0), "pata_*0": Vector3(0, 0, -10), "pata_*3": Vector3(0, 0, -10)})], [0.8, {"e:cuerpo": Vector3(0.45, 1.7, 0.45), "p:cuerpo": Vector3(0, -0.16, 0), "cana": Vector3(0, 140, 0)}], [1.0, {"e:cuerpo": Vector3(1.35, 0.8, 1.35), "p:cuerpo": Vector3(0, 0.25, 0), "cana": Vector3(0, 200, 0)}], [1.55, {"e:cuerpo": Vector3(1.2, 0.9, 1.2), "cuerpo": Vector3(0, 22, 0), "cana": Vector3(0, 240, 0), "p:cuerpo": Vector3(0, 0.2, 0)}], [2.0, {"e:cuerpo": Vector3(1.45, 0.6, 1.45), "cuerpo": Vector3(0, 45, 0), "p:cuerpo": Vector3(0, -0.12, 0)}], [2.4, {"e:cuerpo": Vector3(0.6, 1.4, 0.6), "cuerpo": Vector3(0, 70, 0), "p:cuerpo": Vector3(0, 0.15, 0), "cana": Vector3(0, 300, 0)}], [2.85, {"e:cuerpo": Vector3(1.45, 0.6, 1.45), "cuerpo": Vector3(0, 90, 0), "p:cuerpo": Vector3(0, -0.12, 0), "cana": Vector3(0, 360, 0)}], [3.35, {"e:cuerpo": Vector3(1, 1, 1), "cuerpo": Vector3(0, 30, 0), "cana": Vector3(0, 360, 0)}], [3.79, {"cuerpo": Vector3(0, 0, 0), "cana": Vector3(0, 360, 0)}], [3.8 , {}]]]
		&"oveja_cumulo": # escarba, baja los cuernos y embiste corto; la chispa queda en el pasto
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, {"p:cuerpo": Vector3(0, -0.04, 0.24), "cuello": Vector3(-34, 0, 0), "cabeza": Vector3(-14, 0, 0), "pata_d0": Vector3(-30, 0, 0), "cana_d0": Vector3(40, 0, 0)}], [0.6, Salon._am({"p:cuerpo": Vector3(0, 0.08, -0.5), "cuerpo": Vector3(-8, 0, 0), "cuello": Vector3(-20, 0, 0), "cabeza": Vector3(-24, 0, 0), "pata_*0": Vector3(24, 0, 0), "pata_*1": Vector3(-24, 0, 0)})], [0.75, {"p:cuerpo": Vector3(0, 0, -0.55), "cuello": Vector3(26, 0, 0), "cabeza": Vector3(20, 0, 0), "cuerpo": Vector3(5, 0, 0)}], [0.98, {"cuello": Vector3(20, 0, 24), "cabeza": Vector3(0, 0, -20), "e:cuerpo": Vector3(1.12, 1.12, 1.06), "p:cuerpo": Vector3(0, 0, -0.4)}], [1.3, {"cuello": Vector3(0, 0, 0), "e:cuerpo": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.6 , {}]]]
			o["attack_b"] = [3.75 , [[0.0, {}], [0.4, {"cuello": Vector3(30, 0, 0), "cabeza": Vector3(20, 0, 0), "e:cuerpo": Vector3(1.1, 1.1, 1.05), "p:cuerpo": Vector3(0, 0.03, 0)}], [0.8, {"cuello": Vector3(42, 0, 0), "cabeza": Vector3(26, 0, 0), "e:cuerpo": Vector3(1.22, 1.22, 1.1), "cencerro": Vector3(-40, 0, 0)}], [1.0, {"cuello": Vector3(0, 0, 0), "cabeza": Vector3(-10, 0, 0), "e:cuerpo": Vector3(0.92, 0.92, 1), "cencerro": Vector3(40, 0, 0)}], [1.6, Salon._am({"p:cuerpo": Vector3(0, 0.55, 0), "pata_*0": Vector3(40, 0, 0), "pata_*1": Vector3(-40, 0, 0), "cuello": Vector3(16, 0, 0)})], [2.0, Salon._am({"p:cuerpo": Vector3(0, -0.05, 0), "cuello": Vector3(-10, 0, 0), "pata_*0": Vector3(0, 0, 0), "pata_*1": Vector3(0, 0, 0)})], [2.22, Salon._am({"p:cuerpo": Vector3(0, 0.45, 0), "pata_*0": Vector3(40, 0, 0), "pata_*1": Vector3(-40, 0, 0)})], [2.45, Salon._am({"p:cuerpo": Vector3(0, -0.05, 0), "pata_*0": Vector3(0, 0, 0), "pata_*1": Vector3(0, 0, 0)})], [2.67, Salon._am({"p:cuerpo": Vector3(0, 0.45, 0), "pata_*0": Vector3(40, 0, 0), "pata_*1": Vector3(-40, 0, 0)})], [2.9, Salon._am({"p:cuerpo": Vector3(0, -0.05, 0), "pata_*0": Vector3(0, 0, 0), "pata_*1": Vector3(0, 0, 0), "cuello": Vector3(-16, 0, 0)})], [3.35, {"cabeza": Vector3(0, 20, 0)}], [3.75 , {}]]]
		&"carpa_desarmada": # abre las solapas de par en par y se cierra encima, cremallera y todo
			o["attack_a"] = [1.6 , [[0.0, {}], [0.32, Salon._am({"solapa_*": Vector3(0, -86, 0), "p:cuerpo": Vector3(0, 0.06, 0.2), "cuerpo": Vector3(8, 0, 0), "e:cuerpo": Vector3(1, 1.08, 1)})], [0.6, Salon._am({"solapa_*": Vector3(0, -40, 0), "p:cuerpo": Vector3(0, 0, -0.35), "cuerpo": Vector3(-6, 0, 0), "e:cuerpo": Vector3(1, 1, 1.06)})], [0.78, Salon._am({"solapa_*": Vector3(0, -10, 0), "p:cuerpo": Vector3(0, 0, -0.5), "cuerpo": Vector3(-8, 0, 0)})], [0.93, Salon._am({"solapa_*": Vector3(0, 16, 0), "p:cuerpo": Vector3(0, 0, -0.55), "e:cuerpo": Vector3(0.85, 1.05, 1.1)})], [1.25, Salon._am({"solapa_*": Vector3(0, -20, 0), "p:cuerpo": Vector3(0, 0, -0.2), "e:cuerpo": Vector3(1, 1, 1)})], [1.6 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.4, Salon._am({"e:cuerpo": Vector3(1.1, 0.7, 1.1), "p:cuerpo": Vector3(0, -0.12, 0), "farol": Vector3(40, 0, 0), "solapa_*": Vector3(0, 10, 0)})], [0.8, {"e:cuerpo": Vector3(1.2, 0.5, 1.2), "p:cuerpo": Vector3(0, -0.22, 0)}], [1.0, Salon._am({"e:cuerpo": Vector3(0.9, 1.3, 0.9), "p:cuerpo": Vector3(0, 0.12, 0), "solapa_*": Vector3(0, -70, 0), "farol": Vector3(-40, 0, 0)})], [1.6, Salon._am({"e:cuerpo": Vector3(1, 1.15, 1), "cuerpo": Vector3(0, 30, 0), "solapa_*": Vector3(0, -50, 0)})], [2.0, Salon._am({"e:cuerpo": Vector3(1.15, 0.75, 1.15), "p:cuerpo": Vector3(0, -0.1, 0), "cuerpo": Vector3(0, 45, 0), "solapa_*": Vector3(0, 10, 0)})], [2.5, Salon._am({"e:cuerpo": Vector3(0.9, 1.25, 0.9), "p:cuerpo": Vector3(0, 0.1, 0), "cuerpo": Vector3(0, 80, 0), "solapa_*": Vector3(0, -70, 0)})], [2.95, Salon._am({"e:cuerpo": Vector3(1.15, 0.75, 1.15), "p:cuerpo": Vector3(0, -0.1, 0), "cuerpo": Vector3(0, 90, 0), "solapa_*": Vector3(0, 10, 0)})], [3.5, {"e:cuerpo": Vector3(1, 1, 1), "cuerpo": Vector3(0, 20, 0)}], [3.89, {"cuerpo": Vector3(0, 0, 0)}], [3.9 , {}]]]
		&"barrilito_fiel": # pone las dos patas encima y revolea el barrilito con todo el cogote
			o["attack_a"] = [1.55 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.18, 0.12), "pata_*0": Vector3(50, 0, 0), "cana_*0": Vector3(-60, 0, 0), "quijada": Vector3(-24, 0, 0)})], [0.6, Salon._am({"cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.4), "pata_*0": Vector3(30, 0, 0), "cana_*0": Vector3(0, 0, 0), "cabeza": Vector3(-10, 0, 0)})], [0.82, {"cuello": Vector3(0, -50, 20), "cabeza": Vector3(0, -20, 20), "barril": Vector3(0, 0, 50), "p:cuerpo": Vector3(0, -0.02, -0.35)}], [1.02, {"cuello": Vector3(0, 60, -20), "cabeza": Vector3(0, 20, -20), "barril": Vector3(0, 0, -60), "cuerpo": Vector3(-4, 8, 0)}], [1.3, {"cuello": Vector3(0, 0, 0), "barril": Vector3(0, 0, 16), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.55 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, {"cuello": Vector3(-40, 0, 0), "cabeza": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0.06)}], [0.8, {"cuello": Vector3(-46, 16, 0), "cabeza": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0.1), "rabo_0": Vector3(30, 0, 0)}], [1.0, {"cuello": Vector3(36, 0, 0), "cabeza": Vector3(30, 0, 0), "quijada": Vector3(-34, 0, 0), "rabo_0": Vector3(-20, 0, 0)}], [1.6, {"cuello": Vector3(30, 0, 0), "pata_i0": Vector3(60, 0, 0), "cana_i0": Vector3(-70, 0, 0)}], [2.0, {"pata_i0": Vector3(0, 0, 0), "cana_i0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0), "cuello": Vector3(0, 0, 0), "pata_d0": Vector3(50, 0, 0)}], [2.3, {"pata_d0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.08, -0.06), "pata_i0": Vector3(50, 0, 0)}], [2.6, {"pata_i0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0), "pata_d0": Vector3(50, 0, 0)}], [2.9, {"pata_d0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.06), "quijada": Vector3(-30, 0, 0), "cuello": Vector3(20, 0, 0)}], [3.35, {"cuello": Vector3(0, 0, 0), "quijada": Vector3(-10, 0, 0)}], [3.7 , {}]]]
		&"ciempies_pararrayos": # levanta los primeros anillos, muerde y la cola se clava atrás
			o["attack_a"] = [1.55 , [[0.0, {}], [0.32, Salon._am({"cuerpo": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.2), "anillo_0": Vector3(-20, 0, 0), "anillo_1": Vector3(-12, 0, 0), "quijada_*": Vector3(0, -34, 0)})], [0.6, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.02, -0.3), "anillo_0": Vector3(8, 0, 0), "quijada_*": Vector3(0, 24, 0)})], [0.75, Salon._am({"cuerpo": Vector3(0, 0, 0), "quijada_*": Vector3(0, 10, 0), "cable": Vector3(40, 0, 0), "anillo_4": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25)})], [0.92, {"cable": Vector3(-50, 0, 0), "anillo_4": Vector3(12, 0, 0), "varita_0": Vector3(20, 0, 0), "varita_2": Vector3(20, 0, 0), "varita_4": Vector3(20, 0, 0)}], [1.25, {"cable": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.05)}], [1.55 , {}]]]
			o["attack_b"] = [4.05 , [[0.0, {}], [0.4, {"anillo_0": Vector3(0, 24, 0), "anillo_1": Vector3(0, 24, 0), "anillo_2": Vector3(0, 24, 0), "varita_0": Vector3(-20, 0, 0), "cuerpo": Vector3(0, -20, 0)}], [0.8, {"anillo_0": Vector3(0, 38, 0), "anillo_1": Vector3(0, 38, 0), "anillo_2": Vector3(0, 38, 0), "cuerpo": Vector3(14, -30, 0), "vara": Vector3(-20, 0, 0)}], [1.0, Salon._am({"vara": Vector3(20, 0, 0), "antena_*": Vector3(-40, 0, 0), "anillo_0": Vector3(0, 30, 0), "anillo_1": Vector3(0, 30, 0), "anillo_2": Vector3(0, 30, 0), "cuerpo": Vector3(0, -20, 0)})], [1.7, {"varita_0": Vector3(0, 0, 40), "e:esferita_0": Vector3(1.8, 1.8, 1.8), "cuerpo": Vector3(10, 0, 0)}], [2.0, {"varita_0": Vector3(0, 0, -20), "e:esferita_0": Vector3(1, 1, 1), "cuerpo": Vector3(-8, 0, 0), "e:bocha": Vector3(1.6, 1.6, 1.6)}], [2.3, {"varita_2": Vector3(0, 0, 40), "e:esferita_2": Vector3(2, 2, 2), "e:bocha": Vector3(1, 1, 1), "cuerpo": Vector3(10, 14, 0)}], [2.6, {"varita_2": Vector3(0, 0, -20), "e:esferita_2": Vector3(1, 1, 1), "cuerpo": Vector3(-8, 8, 0), "e:bocha": Vector3(1.6, 1.6, 1.6)}], [2.9, {"varita_4": Vector3(0, 0, 40), "e:esferita_4": Vector3(2.4, 2.4, 2.4), "cuerpo": Vector3(10, -14, 0)}], [3.2, {"varita_4": Vector3(0, 0, -20), "e:esferita_4": Vector3(1, 1, 1), "cuerpo": Vector3(-8, -8, 0), "e:bocha": Vector3(1.6, 1.6, 1.6)}], [3.65, {"e:bocha": Vector3(1, 1, 1), "cuerpo": Vector3(0, 0, 0)}], [4.05 , {}]]]
		&"reposera_mordelona": # se abre hasta quedar chata y se cierra de golpe, dos veces
			o["attack_a"] = [1.65 , [[0.0, {}], [0.32, {"respaldo": Vector3(66, 0, 0), "asiento": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0.2), "cuerpo": Vector3(8, 0, 0)}], [0.6, {"respaldo": Vector3(-32, 0, 0), "asiento": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "cuerpo": Vector3(-2, 0, 0)}], [0.85, {"respaldo": Vector3(50, 0, 0), "asiento": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0.18, -0.5), "cuerpo": Vector3(8, 0, 0)}], [1.06, {"respaldo": Vector3(-34, 0, 0), "asiento": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.85), "cuerpo": Vector3(-4, 0, 0)}], [1.35, {"respaldo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [1.65 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, Salon._am({"respaldo": Vector3(80, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0.1), "pata_*0": Vector3(14, 0, 0)})], [0.8, Salon._am({"respaldo": Vector3(112, 0, 0), "asiento": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0.14), "pata_*0": Vector3(20, 0, 0), "pata_*1": Vector3(-20, 0, 0)})], [1.0, {"respaldo": Vector3(40, 0, 0), "asiento": Vector3(20, 0, 0), "cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0)}], [1.55, {"respaldo": Vector3(90, 0, 0), "cuerpo": Vector3(0, 0, 14), "asiento": Vector3(0, 0, 0)}], [2.0, {"respaldo": Vector3(-30, 0, 0), "cuerpo": Vector3(0, 0, -4), "asiento": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.1)}], [2.45, {"respaldo": Vector3(100, 0, 0), "cuerpo": Vector3(0, 0, -14), "p:cuerpo": Vector3(0, 0.2, 0), "asiento": Vector3(-8, 0, 0)}], [2.9, {"respaldo": Vector3(-32, 0, 0), "asiento": Vector3(8, 0, 0), "cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.1)}], [3.35, {"respaldo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, 0)}], [3.8 , {}]]]
		&"cocodrilo_acordeon": # comprime el fuelle y suelta tres mordidas a compás
			o["attack_a"] = [1.85 , [[0.0, {}], [0.32, {"p:cuerpo": Vector3(0, 0.05, 0.3), "e:fuelle_0": Vector3(1, 1, 0.4), "e:fuelle_2": Vector3(1, 1, 0.4), "cabeza": Vector3(30, 0, 0), "quijada": Vector3(-24, 0, 0)}], [0.6, {"p:cuerpo": Vector3(0, 0, -0.3), "e:fuelle_0": Vector3(1, 1, 1.5), "e:fuelle_2": Vector3(1, 1, 1.5), "cabeza": Vector3(-6, 0, 0), "quijada": Vector3(4, 0, 0)}], [0.78, {"cabeza": Vector3(20, 0, 0), "quijada": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0.03, -0.35)}], [0.89, {"cabeza": Vector3(-4, 0, 0), "quijada": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0, -0.5)}], [1.02, {"cabeza": Vector3(18, 10, 0), "quijada": Vector3(-16, 0, 0)}], [1.13, {"cabeza": Vector3(-4, 0, 0), "quijada": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0, -0.7), "e:fuelle_2": Vector3(1, 1, 1.8)}], [1.5, {"p:cuerpo": Vector3(0, 0, -0.2), "e:fuelle_0": Vector3(1, 1, 1), "e:fuelle_2": Vector3(1, 1, 1)}], [1.85 , {}]]]
			o["attack_b"] = [4.1 , [[0.0, {}], [0.4, {"e:fuelle_0": Vector3(1, 1, 0.5), "e:fuelle_2": Vector3(1, 1, 0.4), "e:fuelle_4": Vector3(1, 1, 0.5), "p:cuerpo": Vector3(0, 0.04, 0.35), "cabeza": Vector3(16, 0, 0)}], [0.8, {"e:fuelle_0": Vector3(1.05, 1.05, 0.3), "e:fuelle_2": Vector3(1.05, 1.05, 0.3), "e:fuelle_4": Vector3(1.05, 1.05, 0.3), "p:cuerpo": Vector3(0, 0.05, 0.5), "cabeza": Vector3(24, 0, 0)}], [1.0, {"cabeza": Vector3(40, 0, 0), "quijada": Vector3(-30, 0, 0), "e:fuelle_0": Vector3(1, 1, 1), "e:fuelle_2": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0.05, 0.1)}], [1.75, {"cuerpo": Vector3(0, -10, 6), "cabeza": Vector3(30, 0, 0), "e:fuelle_2": Vector3(1, 1, 0.5)}], [2.0, {"cuerpo": Vector3(0, 0, 0), "e:fuelle_2": Vector3(1, 1, 1.4), "cabeza": Vector3(0, 0, 0), "quijada": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.1)}], [2.35, {"cuerpo": Vector3(0, 10, -6), "cabeza": Vector3(30, 0, 0), "quijada": Vector3(-24, 0, 0), "e:fuelle_2": Vector3(1, 1, 0.6)}], [2.6, {"cuerpo": Vector3(0, 0, 0), "e:fuelle_2": Vector3(1, 1, 1.7), "cabeza": Vector3(0, 0, 0), "quijada": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [2.95, {"cuerpo": Vector3(0, -10, 6), "cabeza": Vector3(34, 0, 0), "quijada": Vector3(-30, 0, 0), "e:fuelle_2": Vector3(1, 1, 0.6)}], [3.2, {"cuerpo": Vector3(0, 0, 0), "e:fuelle_2": Vector3(1, 1, 2), "e:fuelle_0": Vector3(1, 1, 1.5), "cabeza": Vector3(0, 0, 0), "quijada": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.5)}], [3.7, {"e:fuelle_2": Vector3(1, 1, 1), "e:fuelle_0": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0, -0.1)}], [4.1 , {}]]]
		&"altavoz_pregonero": # se echa para atrás, carraspea y acopla a un palmo de la cara
			o["attack_a"] = [1.55 , [[0.0, {}], [0.32, {"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.24), "e:bocina": Vector3(0.85, 0.85, 0.85), "bala": Vector3(0, 0, 0)}], [0.6, {"cuerpo": Vector3(-22, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.3), "e:bocina": Vector3(1.15, 1.15, 1.1)}], [0.81, {"cuerpo": Vector3(-18, 0, 8), "e:bocina": Vector3(1.28, 1.28, 1.05), "e:bala": Vector3(1.3, 1.3, 1.4), "p:cuerpo": Vector3(0, -0.05, -0.3)}], [0.97, {"cuerpo": Vector3(-20, 0, -8), "e:bocina": Vector3(1.4, 1.4, 1), "e:bala": Vector3(1.5, 1.5, 1.6)}], [1.25, {"cuerpo": Vector3(6, 0, 0), "e:bocina": Vector3(1, 1, 1), "e:bala": Vector3(1, 1, 1)}], [1.55 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(20, 0, 0), "trompeta_*": Vector3(0, 30, 0), "e:bocina": Vector3(0.9, 0.9, 0.9)})], [0.8, Salon._am({"cuerpo": Vector3(30, 0, 0), "trompeta_*": Vector3(0, 60, 0), "e:bocina": Vector3(0.8, 0.8, 0.9), "p:cuerpo": Vector3(0, -0.06, 0.1)})], [1.0, Salon._am({"cuerpo": Vector3(-14, 0, 0), "e:bocina": Vector3(1.25, 1.25, 1), "e:bala": Vector3(1.3, 1.3, 1.4), "trompeta_*": Vector3(0, 0, 0)})], [1.4, {"cuerpo": Vector3(-6, 24, 0), "bocina": Vector3(0, 0, 10)}], [2.02, {"cuerpo": Vector3(-16, -10, 0), "e:bocina": Vector3(1.4, 1.4, 1), "e:bala": Vector3(1.5, 1.5, 1.5), "p:cuerpo": Vector3(0, 0, -0.1)}], [2.3, Salon._am({"cuerpo": Vector3(20, 0, 0), "e:bocina": Vector3(0.9, 0.9, 0.9), "e:bala": Vector3(1, 1, 1), "trompeta_*": Vector3(0, 40, 0)})], [2.6, {"cuerpo": Vector3(-8, -24, 0), "e:bocina": Vector3(1.2, 1.2, 1), "bocina": Vector3(0, 0, -10)}], [2.92, Salon._am({"cuerpo": Vector3(-16, 10, 0), "e:bocina": Vector3(1.45, 1.45, 1), "e:bala": Vector3(1.5, 1.5, 1.5), "trompeta_*": Vector3(0, 0, 0)})], [3.4, {"cuerpo": Vector3(0, 0, 0), "e:bocina": Vector3(1, 1, 1), "e:bala": Vector3(1, 1, 1)}], [3.9 , {}]]]
		&"buzon_lleno": # levanta un puño de cartas, sella; levanta el otro, certifica
			o["attack_a"] = [1.6 , [[0.0, {}], [0.32, {"brazo_d": Vector3(170, 0, 20), "puno_d": Vector3(-20, 0, 0), "cuerpo": Vector3(10, -16, 0), "p:cuerpo": Vector3(0, 0.04, 0.12)}], [0.6, {"brazo_d": Vector3(44, 0, -10), "puno_d": Vector3(30, 0, 0), "cuerpo": Vector3(-20, 14, 0), "p:cuerpo": Vector3(0, -0.02, -0.4), "brazo_i": Vector3(60, 0, 0)}], [0.8, {"brazo_i": Vector3(170, 0, -20), "brazo_d": Vector3(30, 0, 0), "cuerpo": Vector3(4, 20, 0), "p:cuerpo": Vector3(0, 0.06, -0.35)}], [0.96, {"brazo_i": Vector3(44, 0, 10), "puno_i": Vector3(30, 0, 0), "cuerpo": Vector3(-20, -14, 0), "p:cuerpo": Vector3(0, -0.02, -0.45)}], [1.3, Salon._am({"brazo_*": Vector3(10, 0, 0), "cuerpo": Vector3(0, 0, 0), "labio_a": Vector3(20, 0, 0)})], [1.6 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, {"e:cuerpo": Vector3(1.08, 1.08, 1.08), "labio_a": Vector3(-14, 0, 0), "labio_b": Vector3(14, 0, 0), "cuerpo": Vector3(10, 0, 0), "banderita": Vector3(0, 0, 0)}], [0.8, Salon._am({"e:cuerpo": Vector3(1.18, 1.12, 1.2), "cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0.1), "brazo_*": Vector3(0, 0, 60)})], [1.0, {"e:cuerpo": Vector3(0.92, 0.95, 0.9), "cuerpo": Vector3(-18, 0, 0), "labio_a": Vector3(50, 0, 0), "labio_b": Vector3(-50, 0, 0), "p:carta_0": Vector3(-0.4, 0.3, -1), "p:carta_1": Vector3(0, 0.5, -1.2), "p:carta_2": Vector3(0.4, 0.3, -1)}], [1.3, Salon._am({"p:carta_0": Vector3(0, 0, 0), "p:carta_1": Vector3(0, 0, 0), "p:carta_2": Vector3(0, 0, 0), "e:cuerpo": Vector3(1, 1, 1), "brazo_*": Vector3(150, 0, 0), "cuerpo": Vector3(6, 0, 0)})], [1.75, Salon._am({"p:cuerpo": Vector3(0, 0.35, 0), "brazo_*": Vector3(175, 0, 0), "cuerpo": Vector3(10, 0, 0)})], [2.0, Salon._am({"p:cuerpo": Vector3(0, -0.05, -0.1), "brazo_*": Vector3(30, 0, 0), "cuerpo": Vector3(-20, 0, 0)})], [2.6, Salon._am({"p:cuerpo": Vector3(0, 0.35, 0), "brazo_*": Vector3(160, 0, 40), "cuerpo": Vector3(8, 30, 0)})], [2.85, Salon._am({"p:cuerpo": Vector3(0, -0.05, 0), "brazo_*": Vector3(20, 0, 50), "cuerpo": Vector3(-14, 0, 0)})], [3.35, Salon._am({"brazo_*": Vector3(0, 0, 0), "cuerpo": Vector3(0, 0, 0)})], [3.8 , {}]]]
		&"saltamontes_esqui": # apoya los bastones, se balancea y patea con las dos tablas
			o["attack_a"] = [1.6 , [[0.0, {}], [0.32, Salon._am({"p:cuerpo": Vector3(0, -0.1, 0.2), "cuerpo": Vector3(-20, 0, 0), "pata_*0": Vector3(50, 0, 0), "muslo_*": Vector3(20, 0, 0)})], [0.6, Salon._am({"p:cuerpo": Vector3(0, 0.22, -0.1), "cuerpo": Vector3(40, 0, 0), "muslo_*": Vector3(80, 0, 0), "tibia_*": Vector3(-30, 0, 0), "bota_*": Vector3(20, 0, 0), "pata_*0": Vector3(-50, 0, 0)})], [0.78, Salon._am({"p:cuerpo": Vector3(0, 0.2, -0.2), "cuerpo": Vector3(44, 0, 0), "muslo_*": Vector3(88, 0, 0), "tibia_*": Vector3(-44, 0, 0), "bota_*": Vector3(26, 0, 0)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, -0.05, -0.1), "cuerpo": Vector3(-6, 0, 0), "muslo_*": Vector3(10, 0, 0), "tibia_*": Vector3(0, 0, 0), "bota_*": Vector3(0, 0, 0), "elitro_*": Vector3(0, 0, 30)})], [1.3, Salon._am({"cuerpo": Vector3(0, 0, 0), "elitro_*": Vector3(0, 0, 0)})], [1.6 , {}]]]
			o["attack_b"] = [3.75 , [[0.0, {}], [0.4, Salon._am({"p:cuerpo": Vector3(0, -0.16, 0.1), "muslo_*": Vector3(24, 0, 0), "tibia_*": Vector3(-24, 0, 0), "cuerpo": Vector3(-14, 0, 0), "elitro_*": Vector3(20, 0, 10)})], [0.8, Salon._am({"p:cuerpo": Vector3(0, -0.24, 0.14), "muslo_*": Vector3(34, 0, 0), "tibia_*": Vector3(-34, 0, 0), "cuerpo": Vector3(-20, 0, 0), "antena_*": Vector3(-40, 0, 0)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, 1.1, 0), "muslo_*": Vector3(-20, 0, 0), "tibia_*": Vector3(20, 0, 0), "elitro_*": Vector3(30, 0, 60), "cuerpo": Vector3(20, 0, 0)})], [1.7, Salon._am({"p:cuerpo": Vector3(0, 1.3, 0), "esqui_i": Vector3(0, -28, 0), "esqui_d": Vector3(0, 28, 0), "elitro_*": Vector3(30, 0, 50), "cuerpo": Vector3(14, 0, 0)})], [2.0, Salon._am({"p:cuerpo": Vector3(0, -0.1, 0), "esqui_i": Vector3(0, -28, 0), "esqui_d": Vector3(0, 28, 0), "elitro_*": Vector3(0, 0, 0), "cuerpo": Vector3(-10, 0, 0)})], [2.4, Salon._am({"p:cuerpo": Vector3(0, 0.8, 0), "esqui_*": Vector3(0, 0, 0), "elitro_*": Vector3(30, 0, 60), "cuerpo": Vector3(10, 0, 10)})], [2.8, Salon._am({"p:cuerpo": Vector3(0, -0.1, 0), "elitro_*": Vector3(0, 0, 0), "cuerpo": Vector3(-10, 0, 0), "pata_*0": Vector3(40, 0, 0)})], [3.3, Salon._am({"cuerpo": Vector3(0, 0, 0), "pata_*0": Vector3(0, 0, 0)})], [3.75 , {}]]]
		&"globo_sonda": # baja un metro y hace péndulo con las plomadas
			o["attack_a"] = [1.55 , [[0.0, {}], [0.32, {"p:cuerpo": Vector3(0, 0.15, 0.2), "cordel": Vector3(-20, 0, -40), "caja_s": Vector3(0, 0, -20), "cuerpo": Vector3(8, 0, 0)}], [0.6, {"p:cuerpo": Vector3(0, -0.75, -0.35), "cordel": Vector3(30, 0, -20), "hebra_0": Vector3(40, 0, 0), "hebra_1": Vector3(40, 0, 0), "hebra_2": Vector3(40, 0, 0), "hebra_3": Vector3(40, 0, 0), "cuerpo": Vector3(-8, 0, 0)}], [0.8, {"p:cuerpo": Vector3(0, -0.78, -0.4), "cordel": Vector3(30, 0, 40), "caja_s": Vector3(0, 0, 24)}], [1.02, {"p:cuerpo": Vector3(0, -0.75, -0.4), "cordel": Vector3(30, 0, -40), "caja_s": Vector3(0, 0, -24), "cuerpo": Vector3(-8, 0, 6)}], [1.3, {"p:cuerpo": Vector3(0, -0.2, -0.1), "cordel": Vector3(0, 0, 10), "hebra_0": Vector3(0, 0, 0), "hebra_1": Vector3(0, 0, 0), "hebra_2": Vector3(0, 0, 0), "hebra_3": Vector3(0, 0, 0)}], [1.55 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, {"p:cuerpo": Vector3(0, 0.3, 0), "e:cuerpo": Vector3(1.1, 1.1, 1.1), "helice": Vector3(0, 120, 0), "aguja": Vector3(0, 0, -60)}], [0.8, {"p:cuerpo": Vector3(0, 0.5, 0), "e:cuerpo": Vector3(1.25, 1.25, 1.25), "helice": Vector3(0, 300, 0), "aguja": Vector3(0, 0, -120)}], [1.0, {"p:cuerpo": Vector3(0, 0.4, 0), "e:cuerpo": Vector3(0.95, 1.1, 0.95), "helice": Vector3(0, 420, 0), "e:luz_s": Vector3(2.5, 2.5, 2.5)}], [1.6, {"p:cuerpo": Vector3(0, 0.6, 0), "e:cuerpo": Vector3(1.2, 1.1, 1.2), "helice": Vector3(0, 900, 0), "caja_s": Vector3(0, 90, 0), "e:luz_s": Vector3(1, 1, 1)}], [2.0, {"p:cuerpo": Vector3(0, 0.1, 0), "e:cuerpo": Vector3(1.35, 0.8, 1.35), "helice": Vector3(0, 1100, 0), "caja_s": Vector3(0, 120, 0), "e:luz_s": Vector3(3, 3, 3)}], [2.4, {"p:cuerpo": Vector3(0, 0.5, 0), "e:cuerpo": Vector3(0.9, 1.2, 0.9), "helice": Vector3(0, 1400, 0), "caja_s": Vector3(0, 200, 0), "e:luz_s": Vector3(1, 1, 1)}], [2.9, {"p:cuerpo": Vector3(0, -0.3, 0), "e:cuerpo": Vector3(1.2, 0.85, 1.2), "helice": Vector3(0, 1700, 0), "caja_s": Vector3(0, 300, 0), "e:luz_s": Vector3(3, 3, 3)}], [3.4, {"p:cuerpo": Vector3(0, 0, 0), "e:cuerpo": Vector3(1, 1, 1), "helice": Vector3(0, 1800, 0), "caja_s": Vector3(0, 360, 0), "e:luz_s": Vector3(1, 1, 1)}], [3.79, {"helice": Vector3(0, 1800, 0), "caja_s": Vector3(0, 360, 0)}], [3.8 , {}]]]
		&"topo_sinfin": # mete la mecha derecha y tira la nieve por el costado
			o["attack_a"] = [1.6 , [[0.0, {}], [0.32, Salon._am({"sinfin": Vector3(0, 0, 160), "cuerpo": Vector3(18, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.25), "pala_*0": Vector3(-20, 0, 0)})], [0.6, Salon._am({"sinfin": Vector3(0, 0, 520), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.5), "pala_*0": Vector3(30, 0, 0)})], [0.8, {"sinfin": Vector3(0, 0, 760), "cuerpo": Vector3(-4, -10, 0), "eyector": Vector3(0, -60, 0), "p:cuerpo": Vector3(0, -0.04, -0.45)}], [0.95, {"sinfin": Vector3(0, 0, 900), "cuerpo": Vector3(0, 14, 0), "eyector": Vector3(-20, 60, 0), "e:eyector": Vector3(1.4, 1.4, 1.4)}], [1.3, {"sinfin": Vector3(0, 0, 1080), "cuerpo": Vector3(0, 0, 0), "eyector": Vector3(0, 0, 0), "e:eyector": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.59, {"sinfin": Vector3(0, 0, 1080)}], [1.6 , {}]]]
			o["attack_b"] = [4.4 , [[0.0, {}], [0.4, {"cuerpo": Vector3(22, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.2), "sinfin": Vector3(0, 0, 200), "chimenea": Vector3(0, 0, -20)}], [0.8, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.16, 0.28), "sinfin": Vector3(0, 0, 620), "pala_*0": Vector3(-34, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.12, -0.2), "sinfin": Vector3(0, 0, 900), "pala_*0": Vector3(20, 0, 0)})], [1.5, {"cuerpo": Vector3(-12, 16, 6), "sinfin": Vector3(0, 0, 1500), "eyector": Vector3(0, -60, 0), "p:cuerpo": Vector3(0, -0.14, -0.3)}], [2.0, {"cuerpo": Vector3(-12, -16, -6), "sinfin": Vector3(0, 0, 2100), "eyector": Vector3(-20, 60, 0)}], [2.35, {"cuerpo": Vector3(-12, 16, 6), "sinfin": Vector3(0, 0, 2500), "eyector": Vector3(-20, -60, 0)}], [2.7, {"cuerpo": Vector3(-12, -10, -6), "sinfin": Vector3(0, 0, 2900), "eyector": Vector3(-20, 40, 0)}], [3.1, Salon._am({"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.06, 0), "sinfin": Vector3(0, 0, 3200), "pala_*0": Vector3(-20, 0, -30)})], [3.5, Salon._am({"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.1), "sinfin": Vector3(0, 0, 3420), "pala_*0": Vector3(0, 0, 40), "pala_*1": Vector3(0, 0, 40), "e:eyector": Vector3(1.5, 1.5, 1.5)})], [3.95, {"sinfin": Vector3(0, 0, 3600), "cuerpo": Vector3(0, 0, 0), "e:eyector": Vector3(1, 1, 1)}], [4.39, {"sinfin": Vector3(0, 0, 3600)}], [4.4 , {}]]]
		&"osa_estufa": # abre los brazos, los cierra, y en el medio del abrazo se le abre la puerta
			o["attack_a"] = [1.7 , [[0.0, {}], [0.32, Salon._am({"brazo_*": Vector3(50, 0, 90), "antebrazo_*": Vector3(-20, 0, 0), "cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.18), "quijada": Vector3(-20, 0, 0)})], [0.6, Salon._am({"brazo_*": Vector3(80, 0, -24), "antebrazo_*": Vector3(20, 0, -30), "cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.4), "cabeza": Vector3(-10, 0, 0)})], [0.85, Salon._am({"puerta": Vector3(0, -60, 0), "e:fuego_v": Vector3(1.2, 1.2, 1.2), "brazo_*": Vector3(80, 0, -34), "cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.4)})], [1.1, {"puerta": Vector3(0, -120, 0), "e:fuego_v": Vector3(1.7, 1.7, 2), "cuerpo": Vector3(-16, 0, 0)}], [1.4, Salon._am({"puerta": Vector3(0, -20, 0), "e:fuego_v": Vector3(1, 1, 1), "brazo_*": Vector3(10, 0, 10), "cuerpo": Vector3(0, 0, 0)})], [1.7 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(10, 0, 0), "brazo_*": Vector3(30, 0, 60), "e:fuego_v": Vector3(1.2, 1.2, 1.2), "cabeza": Vector3(14, 0, 0)})], [0.8, Salon._am({"cuerpo": Vector3(16, 0, 0), "brazo_*": Vector3(160, 0, 30), "e:fuego_v": Vector3(1.5, 1.5, 1.5), "puerta": Vector3(0, -70, 0), "p:cuerpo": Vector3(0, 0.06, 0.05)})], [1.0, Salon._am({"cuerpo": Vector3(-12, 0, 0), "brazo_*": Vector3(40, 0, 10), "e:fuego_v": Vector3(1.9, 1.9, 1.9), "puerta": Vector3(0, -120, 0), "p:cuerpo": Vector3(0, -0.06, 0)})], [1.55, {"cuerpo": Vector3(-4, 20, 0), "cano": Vector3(0, 0, -14), "e:humo_0": Vector3(1.6, 1.6, 1.6), "brazo_d": Vector3(100, 0, 0)}], [2.0, Salon._am({"cuerpo": Vector3(-14, 0, 0), "brazo_*": Vector3(30, 0, 10), "e:humo_0": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, -0.08, -0.1), "p:pavita": Vector3(0, 0.3, 0)})], [2.5, {"cuerpo": Vector3(-4, -20, 0), "brazo_i": Vector3(100, 0, 0), "p:pavita": Vector3(0, 0.05, 0), "e:humo_0": Vector3(1.6, 1.6, 1.6)}], [2.95, Salon._am({"cuerpo": Vector3(-14, 0, 0), "brazo_*": Vector3(30, 0, 10), "p:cuerpo": Vector3(0, -0.08, -0.1), "e:humo_0": Vector3(1, 1, 1), "p:pavita": Vector3(0, 0.3, 0)})], [3.45, Salon._am({"cuerpo": Vector3(0, 0, 0), "puerta": Vector3(0, -20, 0), "e:fuego_v": Vector3(1, 1, 1), "p:pavita": Vector3(0, 0, 0), "brazo_*": Vector3(0, 0, 0)})], [3.89, {"puerta": Vector3(0, 0, 0)}], [3.9 , {}]]]
		&"pavo_almanaque": # picotea cuatro veces, sin mirar, como quien sella papeles
			o["attack_a"] = [1.6 , [[0.0, {}], [0.32, {"cuello": Vector3(34, 0, 0), "cabeza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.14), "cuerpo": Vector3(10, 0, 0), "tapa_l": Vector3(14, 0, 0)}], [0.6, {"cuello": Vector3(-60, -6, 0), "cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [0.7, {"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(10, 0, 0)}], [0.78, {"cuello": Vector3(-60, 6, 0), "cabeza": Vector3(-10, 0, 0)}], [0.85, {"cuello": Vector3(-30, 0, 0)}], [0.91, {"cuello": Vector3(-60, -6, 0), "cabeza": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35)}], [0.98, {"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(10, 0, 0)}], [1.04, {"cuello": Vector3(-62, 6, 0), "cabeza": Vector3(-10, 0, 0)}], [1.35, {"cuello": Vector3(10, 0, 0), "cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.05)}], [1.6 , {}]]]
			o["attack_b"] = [3.75 , [[0.0, {}], [0.4, {"tapa_l": Vector3(20, 0, 0), "cuello": Vector3(20, 0, 0), "ala_i0": Vector3(0, 0, 40), "ala_d0": Vector3(0, 0, -40), "e:tapa_l": Vector3(1.05, 1.05, 1)}], [0.8, {"tapa_l": Vector3(34, 0, 0), "cuello": Vector3(30, 0, 0), "e:tapa_l": Vector3(1.2, 1.2, 1), "ala_i0": Vector3(0, 0, 60), "ala_d0": Vector3(0, 0, -60), "p:sello": Vector3(0, 0.3, 0)}], [1.0, {"tapa_l": Vector3(-16, 0, 0), "cuello": Vector3(-10, 0, 0), "e:tapa_l": Vector3(1.3, 1.3, 1), "p:sello": Vector3(0, -0.02, 0), "p:cuerpo": Vector3(0, -0.05, 0)}], [1.6, {"tapa_l": Vector3(-10, 0, 24), "cuerpo": Vector3(0, 30, 0), "p:sello": Vector3(0, 0.35, 0), "e:tapa_l": Vector3(1.3, 1.3, 1)}], [2.0, {"tapa_l": Vector3(-24, 0, 0), "cuerpo": Vector3(0, 0, 0), "p:sello": Vector3(0, -0.02, 0), "p:cuerpo": Vector3(0, -0.06, 0)}], [2.4, {"tapa_l": Vector3(-10, 0, -24), "cuerpo": Vector3(0, -30, 0), "p:sello": Vector3(0, 0.35, 0), "p:cuerpo": Vector3(0, 0.05, 0)}], [2.8, {"tapa_l": Vector3(-24, 0, 0), "cuerpo": Vector3(0, 0, 0), "p:sello": Vector3(0, -0.02, 0), "p:cuerpo": Vector3(0, -0.06, 0)}], [3.3, {"tapa_l": Vector3(0, 0, 0), "e:tapa_l": Vector3(1, 1, 1), "p:sello": Vector3(0, 0, 0)}], [3.75 , {}]]]
		&"casilla_de_persianas": # una hoja, la otra, y remata con la escalerita
			o["attack_a"] = [1.7 , [[0.0, {}], [0.32, Salon._am({"hoja_*": Vector3(0, -110, 0), "cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.2)})], [0.6, {"hoja_d": Vector3(0, 20, 0), "hoja_i": Vector3(0, -110, 0), "cuerpo": Vector3(-8, -20, 0), "p:cuerpo": Vector3(0, -0.05, -0.3)}], [0.85, {"hoja_i": Vector3(0, 20, 0), "hoja_d": Vector3(0, -10, 0), "cuerpo": Vector3(-8, 20, 0), "p:cuerpo": Vector3(0, -0.05, -0.35)}], [1.0, Salon._am({"cuerpo": Vector3(20, 0, 0), "baranda_*": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.1), "hoja_*": Vector3(0, 0, 0)})], [1.15, Salon._am({"cuerpo": Vector3(-6, 0, 0), "baranda_*": Vector3(80, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35)})], [1.45, Salon._am({"baranda_*": Vector3(0, 0, 0), "cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.05)})], [1.7 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.4, Salon._am({"hoja_*": Vector3(0, -40, 0), "e:mercurio": Vector3(1, 1.5, 1), "cuerpo": Vector3(6, 0, 0), "veletin": Vector3(0, 120, 0)})], [0.8, Salon._am({"hoja_*": Vector3(0, -90, 0), "e:mercurio": Vector3(1, 2, 1), "cuerpo": Vector3(10, 0, 0), "veletin": Vector3(0, 300, 0), "p:cuerpo": Vector3(0, 0.1, 0)})], [1.0, Salon._am({"hoja_*": Vector3(0, -120, 0), "e:mercurio": Vector3(1.6, 2, 1.6), "cuerpo": Vector3(-6, 0, 0), "veletin": Vector3(0, 420, 0), "e:gota_m": Vector3(1.6, 1.6, 1.6)})], [1.6, {"veletin": Vector3(0, 800, 0), "cuerpo": Vector3(-4, 0, 8), "techo": Vector3(10, 0, 0)}], [2.0, Salon._am({"hoja_*": Vector3(0, 10, 0), "cuerpo": Vector3(-10, 0, 0), "e:mercurio": Vector3(1, 0.4, 1), "veletin": Vector3(0, 1000, 0), "techo": Vector3(0, 0, 0), "e:gota_m": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, -0.05, 0)})], [2.5, Salon._am({"hoja_*": Vector3(0, -120, 0), "cuerpo": Vector3(8, 0, -8), "e:mercurio": Vector3(1.4, 1.8, 1.4), "veletin": Vector3(0, 1200, 0), "p:cuerpo": Vector3(0, 0.12, 0)})], [2.95, Salon._am({"hoja_*": Vector3(0, 10, 0), "cuerpo": Vector3(-10, 0, 0), "e:mercurio": Vector3(1, 0.4, 1), "veletin": Vector3(0, 1400, 0), "p:cuerpo": Vector3(0, -0.05, 0)})], [3.45, Salon._am({"hoja_*": Vector3(0, 0, 0), "e:mercurio": Vector3(1, 1, 1), "veletin": Vector3(0, 1440, 0), "cuerpo": Vector3(0, 0, 0)})], [3.89, {"veletin": Vector3(0, 1440, 0)}], [3.9 , {}]]]
		&"temporal_clavado": # un puño, el otro, y lo que se le cae de los nudillos
			o["attack_a"] = [2.15 , [[0.0, {}], [0.32, {"brazo_d0": Vector3(110, 0, 50), "brazo_d1": Vector3(30, 0, 0), "cuerpo": Vector3(12, -24, 0), "p:cuerpo": Vector3(0, 0.15, 0.3)}], [0.6, {"brazo_d0": Vector3(44, 0, -10), "brazo_d1": Vector3(-10, 0, 0), "cuerpo": Vector3(-24, 18, 0), "p:cuerpo": Vector3(0, -0.5, -0.7), "brazo_i0": Vector3(60, 0, -30)}], [0.82, {"brazo_i0": Vector3(110, 0, -50), "brazo_i1": Vector3(30, 0, 0), "cuerpo": Vector3(0, 24, 0), "p:cuerpo": Vector3(0, 0, -0.4), "brazo_d0": Vector3(20, 0, 0)}], [1.0, {"brazo_i0": Vector3(44, 0, 10), "brazo_i1": Vector3(-10, 0, 0), "cuerpo": Vector3(-24, -18, 0), "p:cuerpo": Vector3(0, -0.5, -0.7)}], [1.22, Salon._am({"brazo_*0": Vector3(130, 0, 0), "cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.2, -0.2)})], [1.45, Salon._am({"brazo_*0": Vector3(30, 0, 20), "cuerpo": Vector3(-18, 0, 0), "p:cuerpo": Vector3(0, -0.5, -0.4), "e:cuerpo": Vector3(1.08, 0.94, 1.08)})], [1.8, Salon._am({"brazo_*0": Vector3(0, 0, 0), "cuerpo": Vector3(0, 0, 0), "e:cuerpo": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0, -0.1)})], [2.15 , {}]]]
			o["attack_b"] = [5.0, [[0.0, {}], [0.45, Salon._am({"cuerpo": Vector3(14, 0, 0), "brazo_*0": Vector3(60, 0, 60), "aguja": Vector3(0, 0, -60), "e:cuerpo": Vector3(1.06, 1.06, 1.06), "cartel_c": Vector3(0, 0, 20)})], [0.85, Salon._am({"cuerpo": Vector3(22, 0, 0), "brazo_*0": Vector3(90, 0, 90), "aguja": Vector3(0, 0, -120), "e:cuerpo": Vector3(1.14, 1.14, 1.14), "p:cuerpo": Vector3(0, 0.3, 0.2)})], [1.0, Salon._am({"cuerpo": Vector3(-8, 0, 0), "brazo_*0": Vector3(40, 0, 110), "aguja": Vector3(0, 0, 120), "p:cuerpo": Vector3(0, 0.1, 0), "cartel_c": Vector3(0, 0, -20), "rayo_*0": Vector3(0, 0, 14)})], [1.6, {"cuerpo": Vector3(0, 30, 0), "brazo_i0": Vector3(60, 0, -120), "brazo_d0": Vector3(60, 0, 20), "p:cuerpo": Vector3(0, 0.3, 0)}], [2.0, Salon._am({"cuerpo": Vector3(-10, -20, 0), "brazo_i0": Vector3(50, 0, 30), "brazo_d0": Vector3(50, 0, -30), "p:cuerpo": Vector3(0, -0.35, -0.2), "aguja": Vector3(0, 0, -40), "rayo_*0": Vector3(0, 0, -10)})], [2.5, Salon._am({"cuerpo": Vector3(20, 0, 0), "brazo_*0": Vector3(150, 0, 30), "p:cuerpo": Vector3(0, 0.4, 0.2), "aguja": Vector3(0, 0, 100)})], [3.0, Salon._am({"cuerpo": Vector3(-22, 0, 0), "brazo_*0": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, -0.4, -0.3), "rayo_*1": Vector3(0, 0, 20)})], [3.5, Salon._am({"cuerpo": Vector3(10, 0, 0), "brazo_*0": Vector3(70, 0, 100), "e:cuerpo": Vector3(1.15, 1.15, 1.15), "p:cuerpo": Vector3(0, 0.35, 0.1), "cartel_c": Vector3(0, 0, 24), "rayo_*1": Vector3(0, 0, 0)})], [4.0, Salon._am({"cuerpo": Vector3(-12, 0, 0), "brazo_*0": Vector3(60, 0, -30), "e:cuerpo": Vector3(0.95, 0.95, 0.95), "p:cuerpo": Vector3(0, -0.3, -0.2), "aguja": Vector3(0, 0, -90), "cartel_c": Vector3(0, 0, -10)})], [4.5, Salon._am({"cuerpo": Vector3(0, 0, 0), "brazo_*0": Vector3(0, 0, 0), "e:cuerpo": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0, 0), "aguja": Vector3(0, 0, 0)})], [5.0, {}]]]
	return _comunes(o, "cuerpo", cae, echa)

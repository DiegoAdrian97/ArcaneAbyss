extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Los veinte rezagados de La Andariega (Desierto de Cristal). La ciudad se muda un ladrillo por noche y lo que nadie quiso cargar quedó
## atrás. Un día se levantó y salió a alcanzarla. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"adobe": ["revoque", "cf9864", 0.95, 1.6, 1.0, 0.0], "agua": ["cristal", "5cc4cc", 0.03, 1.4, 0.72, 0.0],
	"ala": ["membrana", "f8e8c4", 0.15, 1.4, 0.42, 0.0], "alambre": ["hierro", "9a948c", 0.35, 2.6, 1.0, 0.9],
	"arena": ["arena_cristal", "e4be7c", 1.0, 2.0, 1.0, 0.0], "arena_clara": ["pelaje", "f0dcb4", 0.95, 2.2, 1.0, 0.0],
	"arena_pelo": ["pelaje", "d8b078", 0.95, 2.2, 1.0, 0.0], "arpillera": ["tela", "b89868", 1.0, 3.0, 1.0, 0.0],
	"azulejo": ["cera", "2f7f9c", 0.18, 1.6, 1.0, 0.0], "barro_mojado": ["barro", "7c4a2c", 0.35, 1.8, 1.0, 0.0],
	"barro_seco": ["barro", "b47c50", 1.0, 1.8, 1.0, 0.0], "bronce": ["bronce", "c8963c", 0.3, 2.0, 1.0, 0.9],
	"cactus": ["piel_bicho", "6c9a50", 0.7, 1.8, 1.0, 0.0], "cactus_osc": ["piel_bicho", "446c38", 0.7, 1.8, 1.0, 0.0],
	"cal": ["cera", "f4efe2", 0.85, 2.0, 1.0, 0.0], "cal_vieja": ["revoque", "d8cdb4", 1.0, 2.0, 1.0, 0.0],
	"camello": ["pelaje", "c08c54", 0.95, 1.8, 1.0, 0.0], "camello_claro": ["pelaje", "dcb888", 0.95, 2.0, 1.0, 0.0],
	"camello_osc": ["pelaje", "6c4a2c", 0.95, 2.0, 1.0, 0.0], "cano": ["barro", "b8623c", 0.7, 1.8, 1.0, 0.0],
	"cano_osc": ["barro", "8a452a", 0.7, 1.8, 1.0, 0.0], "cuerno": ["colmillo", "d8c49c", 0.45, 2.2, 1.0, 0.0],
	"cuero": ["cuero", "6c4428", 0.6, 2.2, 1.0, 0.0], "flor": ["cera", "f06c8c", 0.5, 2.0, 1.0, 0.0],
	"hiena": ["pelaje", "b08c60", 0.95, 2.0, 1.0, 0.0], "hiena_osc": ["pelaje", "54402c", 0.95, 2.2, 1.0, 0.0],
	"hierro": ["hierro", "4c4a48", 0.55, 2.4, 1.0, 0.85], "hilo": ["tela", "f2e2b0", 0.9, 3.0, 1.0, 0.0],
	"hormiguero": ["pelaje", "8c7660", 0.95, 1.8, 1.0, 0.0], "hormiguero_osc": ["pelaje", "443830", 0.95, 1.8, 1.0, 0.0],
	"hueco": ["tela", "120c08", 1.0, 2.0, 1.0, 0.0], "humo": ["membrana", "f4ead8", 0.9, 1.0, 0.3, 0.0],
	"indigo": ["cera", "2c3f8c", 0.45, 1.8, 1.0, 0.0], "ladrillo": ["ladrillo_oscuro", "b45c3c", 0.95, 1.4, 1.0, 0.0],
	"langosta": ["piel_bicho", "a8b048", 0.4, 2.0, 1.0, 0.0], "langosta_osc": ["piel_bicho", "6c6c2c", 0.45, 2.0, 1.0, 0.0],
	"lienzo": ["tela", "eadfc4", 0.95, 2.0, 1.0, 0.0], "lienzo_osc": ["tela", "7a6448", 0.95, 2.0, 1.0, 0.0],
	"madera_azul": ["madera_tabla", "2f6f94", 0.7, 2.0, 1.0, 0.0], "madera_osc": ["madera_viga", "5e4028", 0.8, 1.8, 1.0, 0.0],
	"madera_vieja": ["madera_tabla", "a07a50", 0.9, 2.0, 1.0, 0.0], "marmol": ["marmol_aguja", "e8dcc4", 0.4, 1.4, 1.0, 0.0],
	"mezcla": ["barro", "9c8c78", 0.5, 1.6, 1.0, 0.0], "negro": ["cuero", "1c1a18", 0.5, 2.0, 1.0, 0.0],
	"paja": ["paja", "d8b464", 0.95, 2.4, 1.0, 0.0], "piedra": ["piedra_partida", "c0a888", 0.9, 1.4, 1.0, 0.0],
	"pluma_clara": ["plumas", "f0d8b0", 0.85, 2.2, 1.0, 0.0], "pluma_gris": ["plumas", "9c948c", 0.85, 2.2, 1.0, 0.0],
	"pluma_ocre": ["plumas", "b0703c", 0.85, 2.2, 1.0, 0.0], "pluma_osc": ["plumas", "6c4024", 0.85, 2.2, 1.0, 0.0],
	"regla_madera": ["madera_tabla", "e8c47c", 0.5, 2.6, 1.0, 0.0], "regla_metal": ["hierro", "d0ccc0", 0.25, 2.2, 1.0, 0.85],
	"rosado": ["cuero", "d89a88", 0.8, 2.0, 1.0, 0.0], "soga": ["paja", "c8a468", 0.95, 3.0, 1.0, 0.0],
	"suricata": ["pelaje", "bc9464", 0.95, 2.2, 1.0, 0.0], "suricata_osc": ["pelaje", "6c4c30", 0.95, 2.2, 1.0, 0.0],
	"teja": ["teja", "c4603c", 0.85, 1.4, 1.0, 0.0], "teja_osc": ["barro", "96402a", 0.8, 2.0, 1.0, 0.0],
	"teja_viva": ["barro", "c85a34", 0.75, 2.0, 1.0, 0.0], "tela_flor": ["tela", "c86a5c", 0.9, 1.4, 1.0, 0.0],
	"tela_roja": ["tela", "b8402c", 0.9, 2.0, 1.0, 0.0], "termita": ["piel_bicho", "e4c48c", 0.4, 2.0, 1.0, 0.0],
	"termita_osc": ["piel_bicho", "9c6434", 0.4, 2.0, 1.0, 0.0], "tiza": ["cera", "f6f0dc", 1.0, 2.0, 1.0, 0.0],
	"verde": ["tela", "6c8a3c", 0.95, 2.4, 1.0, 0.0], "vidrio_verde": ["cristal", "a8e06c", 0.05, 1.6, 0.6, 0.0],
	"zorro": ["pelaje", "d49a5c", 0.95, 2.2, 1.0, 0.0], "zorro_claro": ["pelaje", "f4e0bc", 0.95, 2.2, 1.0, 0.0],
	"zorro_osc": ["pelaje", "8a5834", 0.95, 2.2, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffc45c", 3.6], "ojo_rojo": ["ff5a30", 3.6], "frio": ["7ce4ec", 3.6], "brasa": ["ff7a2c", 3.2], "brasa_blanca": ["fff0d0", 3.4], "burbuja": ["e8ffb0", 2.6], "luz_calida": ["ffcf80", 1.8], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"termita_viga"]
const RASTREROS: Array[StringName] = [&"jerbo_balde", &"fenec_teja", &"lombriz_desague", &"zaranda_hambrienta", &"batea_revuelta", &"cal_viva", &"hormiguero_rodillo", &"mecedora_dejada", &"cardon_maceta"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "andariega_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"jerbo_balde": _jerbo(l)
		&"dromedario_azotea": _dromedario(l)
		&"fenec_teja": _fenec(l)
		&"hornero_nido": _hornero(l)
		&"lombriz_desague": _lombriz(l)
		&"saltamontes_escuadra": _saltamontes(l)
		&"tero_estaca": _tero(l)
		&"muro_rezagado": _muro(l)
		&"capataz_primero": _capataz(l)
		&"peon_arena": _peon(l)
		&"zaranda_hambrienta": _zaranda(l)
		&"batea_revuelta": _batea(l)
		&"cal_viva": _cal(l)
		&"hiena_escombro": _hiena(l)
		&"suricata_nivel": _suricata(l)
		&"hormiguero_rodillo": _hormiguero(l)
		&"mecedora_dejada": _mecedora(l)
		&"fuente_cansada": _fuente(l)
		&"cardon_maceta": _cardon(l)
		&"termita_viga": _termita(l)

## Un par de ojos con su aro de bronce. `frente`: miran para adelante; si no, uno para cada lado.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", frente := true) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.75, r * 1.25], "bronce", NULO, Vector3(90, 0, 0) if frente else Vector3(0, 0, 90))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## Cargaba agua de noche, un balde por viaje. La ciudad siguió y él se quedó esperando que alguien se lo sacara del lomo.
static func _jerbo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.52, 0.04), Vector3(-16, 0, 0), "esfera", [0.24, 0.44], "arena_pelo", NULO, NULO, Vector3(0.95, 1, 1.2))
	_q(l, "pechito", "cuerpo", Vector3(0, -0.04, -0.16), NULO, "esfera", [0.17, 0.3], "arena_clara")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.2, -0.24), Vector3(16, 0, 0), "esfera", [0.17, 0.3], "arena_pelo", NULO, NULO, Vector3(1, 1, 1.12))
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.13), Vector3(-6, 0, 0), "cono", [0.08, 0.04, 0.13, 10], "arena_clara", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.01, -0.11), NULO, "esfera", [0.025, 0.04], "negro")
	_q(l, "dientes", "cabeza", Vector3(0, -0.12, -0.17), NULO, "caja", [0.045, 0.06, 0.015], "cal")
	for k in 3:
		_q(l, "bigote_*%d" % k, "hocico", Vector3(0.04, 0, -0.05), Vector3(0, -24 - 16 * k, -10 + 10 * k), "cono", [0.004, 0.002, 0.22, 5], "negro", Vector3(0.11, 0, 0), Vector3(0, 0, -90))
	_q(l, "oreja_*", "cabeza", Vector3(0.09, 0.12, 0.02), Vector3(-10, 0, -22), "prisma", [0.13, 0.44, 0.025], "arena_pelo", Vector3(0, 0.2, 0))
	_q(l, "forro_*", "oreja_*", Vector3(0, 0.19, -0.012), NULO, "prisma", [0.08, 0.32, 0.02], "rosado")
	_ojo(l, "cabeza", Vector3(0.095, 0.05, -0.1), 0.036, "ojo")
	_q(l, "balde", "cuerpo", Vector3(0, 0.24, 0.1), Vector3(24, 0, 0), "cono", [0.15, 0.2, 0.32, 14], "madera_vieja", Vector3(0, 0.14, 0))
	for k in 2:
		_q(l, "aro_balde_%d" % k, "balde", Vector3(0, 0.05 + 0.19 * k, 0), NULO, "toro", [0.155 + 0.03 * k, 0.18 + 0.03 * k], "hierro")
	_q(l, "agua", "balde", Vector3(0, 0.28, 0), NULO, "cono", [0.185, 0.185, 0.02, 14], "agua")
	_q(l, "asa", "balde", Vector3(0, 0.3, 0), Vector3(0, 0, 70), "toro", [0.17, 0.19], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "soga_a", "cuerpo", Vector3(0, 0.02, -0.02), Vector3(10, 0, 0), "toro", [0.235, 0.265], "soga", NULO, Vector3(90, 0, 0))
	_q(l, "manito_*", "cuerpo", Vector3(0.1, -0.08, -0.24), Vector3(40, 0, 4), "cono", [0.02, 0.026, 0.16, 8], "arena_pelo", Vector3(0, -0.07, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.15, -0.1, 0.08), Vector3(48, 0, 4), 0.3, 0.11, 0.06, "arena_pelo")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.29, 0), Vector3(-96, 0, -2), 0.36, 0.05, 0.032, "arena_clara")
	_q(l, "pie_*0", "cana_*0", Vector3(0, -0.35, 0), Vector3(66, 0, 0), "caja", [0.08, 0.05, 0.34], "arena_clara", Vector3(0, -0.01, -0.13))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, -0.02, 0.26) if k == 0 else Vector3(0, 0, 0.24), Vector3((24 if k == 0 else 12), 0, 0), "cono", [0.026 - 0.003 * k, 0.023 - 0.003 * k, 0.26, 8], "arena_pelo", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "plomada", "cola_3", Vector3(0, 0, 0.26), Vector3(-60, 0, 0), "cono", [0.06, 0.004, 0.16, 10], "bronce", NULO, Vector3(180, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.62, 0.02), 0.13)


## Le construyeron una azotea en la joroba para mudarla con la ropa tendida. Todavía la lleva, y nadie le bajó la ropa.
static func _dromedario(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, 0.05), NULO, "esfera", [0.42, 0.8], "camello", NULO, NULO, Vector3(0.95, 1, 1.6))
	_q(l, "panza", "cuerpo", Vector3(0, -0.12, 0.1), NULO, "esfera", [0.36, 0.56], "camello_claro", NULO, NULO, Vector3(0.95, 1, 1.5))
	_q(l, "casita", "cuerpo", Vector3(0, 0.3, 0.08), NULO, "caja", [0.66, 0.52, 0.72], "adobe")
	_q(l, "zocalo", "casita", Vector3(0, -0.2, 0), NULO, "caja", [0.7, 0.1, 0.76], "indigo")
	_q(l, "azotea", "casita", Vector3(0, 0.29, 0), NULO, "caja", [0.78, 0.06, 0.84], "cal")
	for k in 4:
		_q(l, "almena_a_%d" % k, "azotea", Vector3(-0.33 + 0.22 * k, 0.09, -0.37), NULO, "caja", [0.1, 0.13, 0.08], "cal")
		_q(l, "almena_b_%d" % k, "azotea", Vector3(-0.33 + 0.22 * k, 0.09, 0.37), NULO, "caja", [0.1, 0.13, 0.08], "cal")
	_q(l, "puerta", "casita", Vector3(0, -0.05, -0.37), NULO, "caja", [0.18, 0.32, 0.03], "madera_azul")
	_q(l, "ventana_*", "casita", Vector3(0.335, 0.06, 0.05), NULO, "caja", [0.02, 0.16, 0.18], "luz_calida")
	_q(l, "palo_*", "azotea", Vector3(0.32, 0.03, -0.1), NULO, "cono", [0.018, 0.014, 0.5, 8], "madera_vieja", Vector3(0, 0.25, 0))
	_q(l, "soga_ropa", "azotea", Vector3(0, 0.5, -0.1), NULO, "caja", [0.66, 0.012, 0.012], "soga")
	_q(l, "sabana", "soga_ropa", Vector3(-0.14, 0, 0), Vector3(4, 0, 0), "caja", [0.24, 0.32, 0.012], "lienzo", Vector3(0, -0.16, 0))
	_q(l, "camisa", "soga_ropa", Vector3(0.16, 0, 0), Vector3(-3, 0, 0), "caja", [0.2, 0.26, 0.012], "tela_roja", Vector3(0, -0.13, 0))
	_q(l, "cuello_a", "cuerpo", Vector3(0, 0.06, -0.56), Vector3(-38, 0, 0), "cono", [0.24, 0.17, 0.5, 12], "camello", Vector3(0, 0, -0.2), Vector3(-90, 0, 0))
	_q(l, "cuello_b", "cuello_a", Vector3(0, 0.02, -0.42), Vector3(86, 0, 0), "cono", [0.165, 0.13, 0.62, 12], "camello", Vector3(0, 0, -0.26), Vector3(-90, 0, 0))
	_q(l, "barba", "cuello_b", Vector3(0, -0.12, -0.3), NULO, "prisma", [0.05, 0.3, 0.3], "camello_osc", NULO, Vector3(180, 0, 0))
	_q(l, "cabeza", "cuello_b", Vector3(0, 0, -0.56), Vector3(-50, 0, 0), "esfera", [0.17, 0.32], "camello", NULO, NULO, Vector3(0.9, 1, 1.3))
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.18), NULO, "cono", [0.12, 0.1, 0.24, 10], "camello_claro", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "labio", "hocico", Vector3(0, -0.08, -0.14), Vector3(-12, 0, 0), "caja", [0.13, 0.05, 0.1], "camello_osc")
	_q(l, "penacho", "cabeza", Vector3(0, 0.15, 0.02), NULO, "esfera", [0.1, 0.12], "camello_osc")
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.12, 0.08), Vector3(0, 0, -34), "prisma", [0.07, 0.14, 0.03], "camello", Vector3(0, 0.06, 0))
	_ojo(l, "cabeza", Vector3(0.12, 0.05, -0.09), 0.03, "ojo", false)
	_q(l, "riendas", "cabeza", Vector3(0, 0, -0.13), NULO, "toro", [0.13, 0.155], "tela_roja", NULO, Vector3(90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.24, -0.16, -0.4 + 0.86 * k), Vector3(3 - 6 * k, 0, 1), 0.66, 0.16, 0.09, "camello")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.64, 0), Vector3(-6 + 12 * k, 0, -1), 0.62, 0.075, 0.06, "camello_claro")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.63, -0.04), Vector3(3 - 6 * k, 0, 0), "cono", [0.13, 0.1, 0.1, 12], "camello_osc")
	_q(l, "cola", "cuerpo", Vector3(0, 0.05, 0.66), Vector3(-14, 0, 0), "cono", [0.02, 0.035, 0.5, 8], "camello", Vector3(0, -0.24, 0))
	_q(l, "borla", "cola", Vector3(0, -0.5, 0), NULO, "esfera", [0.05, 0.14], "camello_osc")
	Salon._corona(l, "cabeza", Vector3(0, 0.42, 0.02), 0.16)


## Dormía en los techos calientes. Cuando desarmaron el barrio se llevó puestas las tejas que pudo.
static func _fenec(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, 0.04), NULO, "esfera", [0.18, 0.32], "zorro", NULO, NULO, Vector3(0.95, 1, 1.55))
	_q(l, "pecho", "cuerpo", Vector3(0, -0.02, -0.17), NULO, "esfera", [0.15, 0.28], "zorro_claro")
	for k in 4:
		for j in 3:
			_q(l, "teja_%d" % (k * 3 + j), "cuerpo", Vector3((j - 1) * 0.105, 0.15 - 0.025 * absf(j - 1.0), -0.16 + 0.12 * k), Vector3(-16, 0, -32 * (j - 1)), "cono", [0.055, 0.045, 0.17, 8], "teja_viva", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.14, -0.32), Vector3(6, 0, 0), "esfera", [0.15, 0.26], "zorro_claro")
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.11), Vector3(-6, 0, 0), "cono", [0.07, 0.026, 0.16, 10], "zorro_claro", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.01, -0.15), NULO, "esfera", [0.022, 0.036], "negro")
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.09, 0.02), Vector3(-6, -16, -24), "cono", [0.1, 0.07, 0.42, 8], "teja_viva", Vector3(0, 0.2, 0), NULO, Vector3(1, 1, 0.4))
	_q(l, "borde_*", "oreja_*", Vector3(0, 0.4, 0), NULO, "cono", [0.08, 0.075, 0.03, 8], "teja_osc", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "forro_*", "oreja_*", Vector3(0, 0.2, -0.03), NULO, "cono", [0.07, 0.045, 0.34, 8], "rosado", NULO, NULO, Vector3(1, 1, 0.3))
	_ojo(l, "cabeza", Vector3(0.065, 0.03, -0.115), 0.028, "ojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.11, -0.06, -0.18 + 0.38 * k), Vector3(6 - 12 * k, 0, 2), 0.2, 0.06, 0.038, "zorro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.19, 0), Vector3(-14 + 30 * k, 0, -2), 0.17, 0.036, 0.028, "zorro_osc")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.165, -0.03), Vector3(8 - 18 * k, 0, 0), "caja", [0.07, 0.045, 0.12], "zorro_osc")
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.05, 0.24) if k == 0 else Vector3(0, 0, 0.16), Vector3((26 if k == 0 else 10), 0, 0), "cono", [0.06 + 0.02 * k, 0.08 + 0.01 * k, 0.2, 10], "zorro", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_q(l, "punta", "cola_2", Vector3(0, 0, 0.16), NULO, "cono", [0.095, 0.015, 0.2, 10], "zorro_osc", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "caballete", "cuerpo", Vector3(0, 0.22, 0.04), Vector3(-4, 0, 0), "cono", [0.045, 0.045, 0.44, 8], "teja_osc", NULO, Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.56, 0.02), 0.12)


## Hizo el nido en un dintel, y el dintel se fue. Desde entonces hornea arriba del lomo y no se lo presta a nadie.
static func _hornero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.74, 0), Vector3(-14, 0, 0), "esfera", [0.24, 0.44], "pluma_ocre", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.05, -0.15), NULO, "esfera", [0.2, 0.36], "pluma_clara")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.24, -0.24), Vector3(14, 0, 0), "esfera", [0.155, 0.28], "pluma_ocre")
	_q(l, "ceja_*", "cabeza", Vector3(0.08, 0.06, -0.1), Vector3(0, -20, -6), "caja", [0.04, 0.02, 0.18], "pluma_clara")
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.13), Vector3(-4, 0, 0), "cono", [0.045, 0.004, 0.3, 8], "cuerno", Vector3(0, 0, -0.13), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.04, -0.13), Vector3(-12, 0, 0), "cono", [0.032, 0.004, 0.22, 8], "cuerno", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "pella", "pico", Vector3(0, -0.02, -0.27), NULO, "esfera", [0.05, 0.08], "barro_mojado")
	_ojo(l, "cabeza", Vector3(0.09, 0.05, -0.09), 0.026, "ojo")
	_q(l, "nido", "cuerpo", Vector3(0, 0.3, 0.13), Vector3(14, 0, 0), "esfera", [0.33, 0.56], "barro_seco", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "piso_nido", "nido", Vector3(0, -0.2, 0), NULO, "cono", [0.3, 0.24, 0.12, 14], "barro_mojado")
	_q(l, "boca_nido", "nido", Vector3(0.06, -0.02, -0.27), Vector3(0, 10, 0), "cono", [0.14, 0.12, 0.12, 14], "hueco", NULO, Vector3(-90, 0, 0))
	_q(l, "tabique", "nido", Vector3(-0.05, 0, -0.3), Vector3(0, -24, 0), "caja", [0.03, 0.3, 0.1], "barro_seco")
	_q(l, "brasa", "nido", Vector3(0.06, -0.08, -0.24), NULO, "esfera", [0.07], "brasa")
	for k in 5:
		_q(l, "paja_%d" % k, "nido", Vector3(0.26 * sin(k * 1.26), 0.08 + 0.05 * (k % 2), 0.26 * cos(k * 1.26)), Vector3(30 * k, 60 * k, 20), "cono", [0.008, 0.004, 0.24, 5], "paja")
	_q(l, "humito", "nido", Vector3(0, 0.32, 0.04), NULO, "esfera", [0.06, 0.14], "humo")
	_q(l, "ala_*", "cuerpo", Vector3(0.21, 0.08, -0.04), Vector3(0, 0, -12), "caja", [0.05, 0.3, 0.36], "pluma_ocre", Vector3(0.01, -0.12, 0.06))
	_q(l, "remera_*", "ala_*", Vector3(0.01, -0.2, 0.2), Vector3(24, 0, 0), "prisma", [0.24, 0.26, 0.03], "pluma_osc", NULO, Vector3(180, 90, 0))
	for k in 3:
		_q(l, "timonera_%d" % k, "cuerpo", Vector3(-0.07 + 0.07 * k, -0.02, 0.28), Vector3(16, 14 * (k - 1), 0), "caja", [0.075, 0.022, 0.34], "teja_viva", Vector3(0, 0, 0.16))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.2, 0.02), Vector3(18, 0, 2), 0.2, 0.05, 0.032, "pluma_ocre")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.19, 0), Vector3(-4, 0, -2), 0.34, 0.024, 0.02, "cuerno")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.335, 0), Vector3(4, 30 - 30 * k, 0), "cono", [0.016, 0.006, 0.17, 6], "cuerno", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.32, 0), 0.13)


## Los caños del desagüe viejo quedaron enterrados en fila. Un día la fila se cansó de esperar el agua.
static func _lombriz(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, -0.1), Vector3(30, 0, 0), "cono", [0.2, 0.2, 0.42, 14], "cano", NULO, Vector3(-90, 0, 0))
	_q(l, "boca", "cuerpo", Vector3(0, 0, -0.2), NULO, "cono", [0.2, 0.29, 0.14, 16], "cano_osc", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "labio", "boca", Vector3(0, 0, -0.12), NULO, "toro", [0.22, 0.3], "cano_osc", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "boca", Vector3(0, 0, -0.1), NULO, "cono", [0.2, 0.2, 0.03, 14], "hueco", NULO, Vector3(-90, 0, 0))
	for k in 8:
		_q(l, "diente_%d" % k, "garganta", Vector3(0.17 * sin(k * 0.785), 0.17 * cos(k * 0.785), -0.03), Vector3(0, 0, -45 * k), "prisma", [0.07, 0.13, 0.03], "cal", NULO, Vector3(180, 0, 0))
	_ojo(l, "boca", Vector3(0.17, 0.2, -0.02), 0.035, "ojo")
	_q(l, "chorro", "garganta", Vector3(0, -0.12, -0.04), Vector3(-30, 0, 0), "cono", [0.06, 0.03, 0.24, 8], "agua", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	for k in 7:
		_q(l, "tramo_%d" % k, "cuerpo" if k == 0 else "tramo_%d" % (k - 1), Vector3(0, 0, 0.2) if k == 0 else Vector3(0, 0, 0.34), Vector3([45,-75,-40,80,-40,-35,70][k], (0 if k == 0 else 16 - 32 * (k % 2)), 0), "cono", [0.185 - 0.012 * k, 0.185 - 0.012 * k, 0.36, 14], "cano", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
		_q(l, "junta_%d" % k, "tramo_%d" % k, Vector3(0, 0, 0.02), NULO, "cono", [0.225 - 0.012 * k, 0.225 - 0.012 * k, 0.09, 14], "cano_osc", NULO, Vector3(90, 0, 0))
		_q(l, "raiz_a_%d" % k, "tramo_%d" % k, Vector3(0.15 - 0.01 * k, 0.06, 0.18), Vector3(20 * k, 40, -60), "cono", [0.012, 0.003, 0.22, 5], "madera_vieja", Vector3(0, 0.1, 0))
	_q(l, "codo", "tramo_6", Vector3(0, 0, 0.34), Vector3(-40, 0, 0), "cono", [0.12, 0.09, 0.18, 12], "cano_osc", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "musgo_*", "cuerpo", Vector3(0.1, 0.16, 0.04), Vector3(0, 0, -30), "esfera", [0.09, 0.06], "verde")
	Salon._corona(l, "boca", Vector3(0, 0.42, 0.05), 0.15)


## Las escuadras del estudio de la fundadora. Medían ángulos rectos y ahora los hacen con las piernas.
static func _saltamontes(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, -0.05), Vector3(-10, 0, 0), "cono", [0.13, 0.15, 0.5, 10], "langosta", NULO, Vector3(-90, 0, 0))
	_q(l, "torax", "cuerpo", Vector3(0, 0.04, -0.2), NULO, "esfera", [0.17, 0.3], "langosta_osc", NULO, NULO, Vector3(0.95, 1, 1.2))
	_q(l, "cabeza", "torax", Vector3(0, 0.02, -0.2), Vector3(6, 0, 0), "esfera", [0.13, 0.3], "langosta", NULO, NULO, Vector3(0.9, 1, 0.95))
	_q(l, "mandibula_*", "cabeza", Vector3(0.045, -0.12, -0.06), Vector3(20, 0, -8), "prisma", [0.05, 0.1, 0.04], "langosta_osc", NULO, Vector3(180, 0, 0))
	_ojo(l, "cabeza", Vector3(0.09, 0.07, -0.06), 0.04, "ojo", false)
	for k in 6:
		_q(l, "antena_%d" % k, "cabeza", Vector3(0, 0.12, -0.05), Vector3((-40 - 9 * k), (-26 if k % 2==0 else 26), 0), "cono", [0.009, 0.004, 0.34 + 0.05 * k, 5], "bronce", Vector3(0, 0.17, 0))
	for k in 4:
		_q(l, "anillo_%d" % k, "cuerpo" if k == 0 else "anillo_%d" % (k - 1), Vector3(0, -0.01, 0.22) if k == 0 else Vector3(0, 0, 0.13), Vector3((4 if k == 0 else 5), 0, 0), "cono", [0.125 - 0.02 * k, 0.112 - 0.02 * k, 0.15, 10], "langosta", Vector3(0, 0, 0.06), Vector3(90, 0, 0))
		_q(l, "regla_%d" % k, "anillo_%d" % k, Vector3(0, 0.115 - 0.018 * k, 0.06), NULO, "caja", [0.05, 0.012, 0.02], "negro")
	_q(l, "elitro_*", "cuerpo", Vector3(0.09, 0.12, 0.05), Vector3(6, 4, -18), "prisma", [0.2, 0.72, 0.018], "regla_madera", Vector3(0, 0, 0.26), Vector3(90, 0, 0))
	for k in 5:
		_q(l, "marca_*%d" % k, "elitro_*", Vector3(0.02, 0.014, 0.02 + 0.11 * k), NULO, "caja", [0.05 + 0.03 * (k % 2), 0.008, 0.01], "negro")
	for k in 2:
		_tramo(l, "mano_*%d" % k, "torax", Vector3(0.11, -0.08, -0.1 + 0.16 * k), Vector3(10 - 30 * k, 0, 30), 0.26, 0.03, 0.022, "langosta_osc")
		_tramo(l, "codo_*%d" % k, "mano_*%d" % k, Vector3(0, -0.25, 0), Vector3(-6 + 26 * k, 0, -34), 0.34, 0.02, 0.012, "bronce")
	_q(l, "muslo_*", "cuerpo", Vector3(0.15, 0.02, 0.08), Vector3(-46, 0, 10), "prisma", [0.16, 0.66, 0.03], "regla_madera", Vector3(0, 0.28, 0), Vector3(0, 90, 0))
	_q(l, "bisagra_*", "muslo_*", Vector3(0, 0.6, 0), NULO, "cono", [0.045, 0.045, 0.06, 10], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "tibia_*", "bisagra_*", NULO, Vector3(78, 0, -8), "caja", [0.03, 1.0, 0.045], "regla_metal", Vector3(0, -0.48, 0))
	for k in 4:
		_q(l, "espina_*%d" % k, "tibia_*", Vector3(0, -0.3 - 0.16 * k, 0.03), Vector3(-60, 0, 0), "cono", [0.012, 0.002, 0.09, 5], "negro", Vector3(0, 0.04, 0))
	_q(l, "pie_*", "tibia_*", Vector3(0, -0.98, 0), Vector3(-32, 0, 0), "caja", [0.05, 0.025, 0.2], "langosta_osc", Vector3(0, 0, -0.05))
	Salon._corona(l, "cabeza", Vector3(0, 0.34, 0), 0.13)


## Clava una estaca, estira el hilo y grita si alguien lo pisa. No queda nadie del loteo, pero el lote es suyo.
static func _tero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0), Vector3(-8, 0, 0), "esfera", [0.2, 0.36], "pluma_gris", NULO, NULO, Vector3(0.95, 1, 1.5))
	_q(l, "panza", "cuerpo", Vector3(0, -0.06, 0), NULO, "esfera", [0.17, 0.28], "cal", NULO, NULO, Vector3(0.95, 1, 1.4))
	_q(l, "babero", "cuerpo", Vector3(0, 0, -0.2), NULO, "esfera", [0.155, 0.3], "negro")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.1, -0.24), Vector3(-14, 0, 0), "cono", [0.085, 0.06, 0.24, 10], "pluma_gris", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.26, -0.02), Vector3(18, 0, 0), "esfera", [0.1, 0.18], "pluma_gris", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "frente", "cabeza", Vector3(0, 0.02, -0.07), NULO, "esfera", [0.07, 0.14], "negro")
	_q(l, "copete", "cabeza", Vector3(0, 0.07, 0.07), Vector3(-52, 0, 0), "cono", [0.02, 0.003, 0.32, 6], "negro", Vector3(0, 0.15, 0))
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.1), NULO, "cono", [0.03, 0.004, 0.18, 8], "tela_roja", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.07, 0.03, -0.06), 0.022, "ojo_rojo")
	_q(l, "ala_*", "cuerpo", Vector3(0.17, 0.06, -0.08), Vector3(0, 0, -8), "caja", [0.045, 0.24, 0.5], "pluma_gris", Vector3(0.01, -0.08, 0.12))
	_q(l, "remera_*", "ala_*", Vector3(0.01, -0.1, 0.34), Vector3(8, 0, 0), "prisma", [0.2, 0.34, 0.03], "negro", Vector3(0, 0, 0.1), Vector3(90, 90, 0))
	_q(l, "espolon_*", "ala_*", Vector3(0.03, 0.02, -0.12), Vector3(-30, 0, -20), "cono", [0.02, 0.002, 0.13, 6], "tela_roja", Vector3(0, 0.05, 0))
	_q(l, "cola", "cuerpo", Vector3(0, 0, 0.28), Vector3(6, 0, 0), "caja", [0.16, 0.03, 0.26], "cal", Vector3(0, 0, 0.1))
	_q(l, "banda_cola", "cola", Vector3(0, 0.002, 0.2), NULO, "caja", [0.165, 0.034, 0.08], "negro")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.085, -0.14, 0.02), Vector3(8, 0, 1), 0.34, 0.034, 0.024, "madera_vieja")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.33, 0), Vector3(-2, 0, -1), 0.5, 0.026, 0.022, "madera_vieja")
	_q(l, "rodilla_*", "cana_*0", NULO, NULO, "toro", [0.022, 0.045], "soga")
	_q(l, "punta_*", "cana_*0", Vector3(0, -0.49, 0), NULO, "cono", [0.004, 0.026, 0.12, 8], "hierro", Vector3(0, -0.0, 0))
	_q(l, "ovillo", "cuerpo", Vector3(0, 0.2, 0.1), Vector3(0, 0, 24), "cono", [0.1, 0.1, 0.14, 14], "hilo", NULO, Vector3(0, 0, 90))
	_q(l, "tapa_*", "ovillo", Vector3(0.085, 0, 0), NULO, "cono", [0.12, 0.12, 0.018, 12], "madera_vieja", NULO, Vector3(0, 0, 90))
	_q(l, "hilo", "ovillo", Vector3(0, -0.02, 0.1), Vector3(50, 0, 0), "caja", [0.01, 0.01, 0.5], "hilo", Vector3(0, 0, 0.24))
	_q(l, "banderita", "hilo", Vector3(0, 0, 0.46), NULO, "prisma", [0.1, 0.12, 0.01], "tela_roja", NULO, Vector3(180, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.4, 0.04), 0.12)


## El pedazo de muralla que nadie quiso cargar porque estaba torcido. Caminó solo. Sigue torcido.
static func _muro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.4, 0), Vector3(0, 0, -3), "caja", [1.9, 1.5, 0.52], "ladrillo")
	_q(l, "revoque", "cuerpo", Vector3(-0.2, 0.12, -0.27), Vector3(0, 0, 2), "caja", [1.2, 0.9, 0.03], "adobe")
	_q(l, "revoque_b", "cuerpo", Vector3(0.3, -0.1, 0.27), NULO, "caja", [1.1, 1.0, 0.03], "adobe")
	for k in 6:
		_q(l, "hilera_%d" % k, "cuerpo", Vector3(0, -0.62 + 0.25 * k, 0), NULO, "caja", [1.93, 0.03, 0.55], "cal_vieja")
	for k in 4:
		_q(l, "almena_%d" % k, "cuerpo", Vector3(-0.72 + 0.48 * k, 0.92 - 0.05 * (k % 2), 0), Vector3(0, 0, 4 - 6 * (k % 3)), "caja", [0.3, 0.38 - 0.1 * (k % 2), 0.5], "ladrillo")
		_q(l, "copete_%d" % k, "almena_%d" % k, Vector3(0, 0.2 - 0.05 * (k % 2), 0), NULO, "caja", [0.34, 0.05, 0.54], "cal_vieja")
	_q(l, "aspillera_*", "cuerpo", Vector3(0.42, 0.22, -0.29), NULO, "caja", [0.14, 0.4, 0.03], "hueco")
	_ojo(l, "cuerpo", Vector3(0.42, 0.26, -0.31), 0.055, "ojo_rojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.42, 0.5, -0.3), Vector3(0, 0, -14), "caja", [0.36, 0.09, 0.1], "cal_vieja")
	_q(l, "porton", "cuerpo", Vector3(0, -0.38, -0.28), NULO, "cono", [0.32, 0.32, 0.05, 16], "madera_vieja", NULO, Vector3(-90, 0, 0))
	_q(l, "boca", "porton", Vector3(0, -0.12, -0.02), NULO, "caja", [0.5, 0.26, 0.05], "hueco")
	for k in 4:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.18 + 0.12 * k, 0.1, -0.02), NULO, "caja", [0.09, 0.13, 0.05], "ladrillo")
		_q(l, "diente_b_%d" % k, "boca", Vector3(-0.18 + 0.12 * k, -0.12, -0.02), NULO, "caja", [0.09, 0.1, 0.05], "ladrillo")
	_q(l, "puntal_*", "cuerpo", Vector3(0.97, 0.3, 0.06), Vector3(30, 0, 16), "cono", [0.07, 0.06, 1.0, 10], "madera_vieja", Vector3(0, -0.45, 0))
	_q(l, "puno_*", "puntal_*", Vector3(0, -0.95, 0), NULO, "caja", [0.34, 0.3, 0.34], "ladrillo")
	_q(l, "clavo_*", "puno_*", Vector3(0, 0, -0.18), NULO, "caja", [0.28, 0.07, 0.04], "hierro")
	_q(l, "hiedra", "cuerpo", Vector3(-0.7, 0.3, -0.3), Vector3(0, 0, 12), "caja", [0.24, 0.7, 0.05], "verde")
	_q(l, "hiedra_b", "cuerpo", Vector3(-0.5, 0.55, -0.3), Vector3(0, 0, -30), "caja", [0.18, 0.4, 0.05], "verde")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.52, -0.7, 0), Vector3(2, 0, -1), 0.42, 0.22, 0.2, "ladrillo")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.4, 0), Vector3(-2, 0, 3), 0.22, 0.2, 0.23, "adobe")
	_q(l, "zapata_*0", "cana_*0", Vector3(0, -0.2, -0.04), Vector3(0, 0, 1), "caja", [0.5, 0.14, 0.62], "ladrillo")
	Salon._corona(l, "cuerpo", Vector3(0, 1.55, 0), 0.3)


## Puso el primer ladrillo y mandó poner todos los demás. No oyó que la obra había terminado porque nadie se animó a decírselo.
static func _capataz(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.43, 0), NULO, "cono", [0.42, 0.46, 0.36, 14], "cuero")
	_q(l, "faja", "cuerpo", Vector3(0, 0.14, 0), NULO, "cono", [0.47, 0.46, 0.14, 14], "tela_roja")
	for k in 5:
		_q(l, "herramienta_%d" % k, "cuerpo", Vector3(0.44 * sin(-1.2 + 0.6 * k), -0.04, -0.44 * cos(-1.2 + 0.6 * k)), Vector3(6, (68 - 34 * k), 0), "caja", [0.05, 0.3, 0.05], "hierro")
	_q(l, "torso", "cuerpo", Vector3(0, 0.22, 0), Vector3(-8, 0, 0), "cono", [0.44, 0.66, 0.86, 14], "ladrillo", Vector3(0, 0.4, 0), NULO, Vector3(1, 1, 0.76))
	for k in 4:
		_q(l, "junta_%d" % k, "torso", Vector3(0, 0.08 + 0.2 * k, 0), NULO, "cono", [0.475 + 0.05 * k, 0.48 + 0.05 * k, 0.03, 14], "cal_vieja", NULO, NULO, Vector3(1, 1, 0.77))
	_q(l, "chaleco_*", "torso", Vector3(0.32, 0.42, -0.4), Vector3(-4, 16, -6), "caja", [0.34, 0.76, 0.05], "indigo")
	_q(l, "hombro_*", "torso", Vector3(0.66, 0.76, 0), Vector3(0, 0, -10), "esfera", [0.28, 0.46], "adobe")
	_q(l, "cuello", "torso", Vector3(0, 0.84, -0.04), NULO, "cono", [0.24, 0.2, 0.16, 12], "adobe", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.34, -0.06), Vector3(8, 0, 0), "caja", [0.5, 0.48, 0.48], "adobe")
	_q(l, "quijada", "cabeza", Vector3(0, -0.24, -0.08), Vector3(-6, 0, 0), "caja", [0.46, 0.2, 0.44], "ladrillo", Vector3(0, 0, -0.04))
	_q(l, "bigote_*", "cabeza", Vector3(0.13, -0.1, -0.27), Vector3(0, 0, -16), "caja", [0.26, 0.09, 0.08], "cal")
	_q(l, "nariz", "cabeza", Vector3(0, 0, -0.28), NULO, "prisma", [0.12, 0.2, 0.12], "ladrillo")
	_q(l, "ceja_*", "cabeza", Vector3(0.13, 0.14, -0.26), Vector3(0, 0, 12), "caja", [0.2, 0.07, 0.08], "cal")
	_ojo(l, "cabeza", Vector3(0.13, 0.06, -0.25), 0.042, "ojo_rojo")
	_q(l, "sombrero", "cabeza", Vector3(0, 0.27, 0), NULO, "cono", [0.56, 0.5, 0.06, 18], "paja")
	_q(l, "copa", "sombrero", Vector3(0, 0.12, 0), NULO, "cono", [0.3, 0.24, 0.24, 14], "paja")
	_q(l, "cinta", "sombrero", Vector3(0, 0.06, 0), NULO, "cono", [0.31, 0.3, 0.07, 14], "tela_roja")
	_tramo(l, "brazo_*", "torso", Vector3(0.82, 0.68, 0), Vector3(8, 0, 12), 0.66, 0.2, 0.16, "adobe")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.64, 0), Vector3(34, 0, -8), 0.56, 0.19, 0.15, "ladrillo")
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.62, 0), NULO, "caja", [0.32, 0.28, 0.32], "adobe")
	_q(l, "maza", "puno_d", Vector3(0, -0.04, -0.1), Vector3(-24, 0, 0), "cono", [0.05, 0.05, 1.5, 10], "madera_vieja", Vector3(0, 0, -0.3), Vector3(-90, 0, 0))
	_q(l, "bloque", "maza", Vector3(0, 0, -1.06), NULO, "caja", [0.46, 0.62, 0.42], "piedra")
	_q(l, "fleje_a", "bloque", NULO, NULO, "caja", [0.49, 0.09, 0.45], "hierro")
	_q(l, "cordel", "puno_i", Vector3(0, -0.14, 0), NULO, "cono", [0.16, 0.16, 0.2, 14], "hilo", NULO, Vector3(0, 0, 90))
	_q(l, "plomo", "cordel", Vector3(0, -0.36, 0), NULO, "cono", [0.01, 0.09, 0.24, 10], "bronce")
	_q(l, "hilo_plomo", "cordel", Vector3(0, -0.2, 0), NULO, "caja", [0.012, 0.26, 0.012], "hilo")
	_q(l, "delantal", "cuerpo", Vector3(0, -0.12, -0.4), Vector3(6, 0, 0), "caja", [0.6, 0.62, 0.05], "cuero", Vector3(0, -0.24, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.26, -0.14, 0), Vector3(4, 0, 3), 0.66, 0.26, 0.2, "lienzo_osc")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.64, 0), Vector3(-8, 0, -2), 0.5, 0.2, 0.17, "lienzo_osc")
	_q(l, "bota_*0", "cana_*0", Vector3(0, -0.52, -0.08), Vector3(4, 0, -1), "caja", [0.34, 0.24, 0.62], "cuero")
	Salon._corona(l, "sombrero", Vector3(0, 0.42, 0), 0.32)


## Alzó tantas paladas que un día el viento no supo cuál era el montón. Le quedaron el sombrero, la camisa y la costumbre.
static func _peon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0), NULO, "cono", [0.2, 0.17, 0.24, 12], "lienzo_osc")
	_q(l, "faja", "cuerpo", Vector3(0, 0.12, 0), NULO, "cono", [0.19, 0.19, 0.09, 12], "tela_roja")
	_q(l, "torso", "cuerpo", Vector3(0, 0.17, 0), Vector3(-10, 0, 0), "cono", [0.18, 0.25, 0.48, 12], "lienzo", Vector3(0, 0.22, 0), NULO, Vector3(1, 1, 0.78))
	_q(l, "hueco_pecho", "torso", Vector3(0, 0.26, -0.17), Vector3(8, 0, 0), "cono", [0.13, 0.1, 0.08, 12], "arena", NULO, Vector3(-90, 0, 0))
	_q(l, "chorrito", "hueco_pecho", Vector3(0, -0.06, -0.05), Vector3(-4, 0, 0), "cono", [0.05, 0.02, 0.3, 8], "arena", Vector3(0, -0.14, 0))
	_q(l, "panuelo", "torso", Vector3(0, 0.46, 0), NULO, "cono", [0.15, 0.11, 0.1, 12], "tela_roja")
	_q(l, "cabeza", "torso", Vector3(0, 0.58, -0.03), Vector3(10, 0, 0), "esfera", [0.15, 0.3], "arena", NULO, NULO, Vector3(1, 1, 1))
	_q(l, "cara", "cabeza", Vector3(0, -0.02, -0.1), NULO, "esfera", [0.1, 0.2], "arena_clara")
	_ojo(l, "cabeza", Vector3(0.06, 0.02, -0.15), 0.024, "ojo")
	_q(l, "sombrero", "cabeza", Vector3(0, 0.12, 0.01), Vector3(-6, 0, 4), "cono", [0.32, 0.28, 0.035, 16], "paja")
	_q(l, "copa", "sombrero", Vector3(0, 0.08, 0), NULO, "cono", [0.16, 0.12, 0.15, 12], "paja")
	_q(l, "roto", "sombrero", Vector3(0.2, 0.01, -0.16), Vector3(0, 34, 0), "caja", [0.12, 0.05, 0.1], "hueco")
	_tramo(l, "brazo_*", "torso", Vector3(0.27, 0.4, 0), Vector3(12, 0, 10), 0.32, 0.085, 0.07, "lienzo")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(40, 0, -10), 0.3, 0.062, 0.05, "arena")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.31, 0), NULO, "esfera", [0.07, 0.14], "arena")
	_q(l, "pala", "mano_d", Vector3(0, -0.02, -0.02), Vector3(-14, 0, 0), "cono", [0.022, 0.022, 1.3, 8], "madera_vieja", Vector3(0, 0, -0.18), Vector3(-90, 0, 0))
	_q(l, "hoja_pala", "pala", Vector3(0, 0, -0.8), Vector3(-6, 0, 0), "caja", [0.24, 0.03, 0.32], "hierro", Vector3(0, 0, -0.12))
	_q(l, "filo_pala", "hoja_pala", Vector3(0, 0, -0.27), NULO, "prisma", [0.24, 0.12, 0.028], "hierro", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "montoncito", "hoja_pala", Vector3(0, 0.05, -0.1), NULO, "esfera", [0.11, 0.12], "arena")
	_q(l, "mango_pala", "pala", Vector3(0, 0, 0.48), NULO, "caja", [0.16, 0.03, 0.03], "madera_vieja")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.11, -0.08, 0), Vector3(4, 0, 2), 0.4, 0.11, 0.09, "lienzo_osc")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.39, 0), Vector3(-8, 0, -1), 0.24, 0.09, 0.12, "lienzo_osc")
	_q(l, "monton_*0", "cana_*0", Vector3(0, -0.27, -0.02), NULO, "cono", [0.17, 0.09, 0.2, 12], "arena")
	Salon._corona(l, "copa", Vector3(0, 0.24, 0), 0.16)


## Colaba la arena del revoque. Dejó pasar lo fino toda la vida y ahora quiere saber qué gusto tiene lo grueso.
static func _zaranda(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.82, 0), Vector3(16, 0, 0), "caja", [0.9, 0.2, 1.24], "madera_vieja")
	_q(l, "malla", "cuerpo", Vector3(0, 0.07, 0), NULO, "caja", [0.76, 0.03, 1.08], "hueco")
	for k in 6:
		_q(l, "hilo_x_%d" % k, "malla", Vector3(0, 0.02, -0.44 + 0.176 * k), NULO, "caja", [0.78, 0.014, 0.016], "alambre")
		_q(l, "hilo_z_%d" % k, "malla", Vector3(-0.32 + 0.128 * k, 0.024, 0), NULO, "caja", [0.016, 0.014, 1.1], "alambre")
	_q(l, "liston_*", "cuerpo", Vector3(0.43, 0.08, 0), NULO, "caja", [0.08, 0.16, 1.3], "madera_osc")
	_q(l, "mandibula", "cuerpo", Vector3(0, -0.06, -0.6), Vector3(-24, 0, 0), "caja", [0.84, 0.08, 0.42], "madera_osc", Vector3(0, 0, -0.18))
	for k in 5:
		_q(l, "diente_%d" % k, "mandibula", Vector3(-0.32 + 0.16 * k, 0.05, -0.34), NULO, "cono", [0.04, 0.006, 0.17, 6], "hierro", Vector3(0, 0.07, 0))
		_q(l, "colmillo_%d" % k, "cuerpo", Vector3(-0.32 + 0.16 * k, -0.02, -0.62), Vector3(-10, 0, 0), "cono", [0.006, 0.036, 0.16, 6], "hierro", Vector3(0, -0.08, 0))
	_q(l, "lengua", "mandibula", Vector3(0, 0.05, -0.12), Vector3(6, 0, 0), "caja", [0.22, 0.03, 0.36], "tela_roja", Vector3(0, 0, -0.08))
	_q(l, "ceja_*", "cuerpo", Vector3(0.26, 0.2, -0.56), Vector3(0, 0, 12), "caja", [0.24, 0.06, 0.08], "madera_osc")
	_ojo(l, "cuerpo", Vector3(0.26, 0.14, -0.62), 0.05, "ojo_rojo")
	for k in 5:
		_q(l, "piedra_%d" % k, "malla", Vector3(-0.24 + 0.12 * k, 0.08, 0.1 + 0.09 * (k % 3)), Vector3(20 * k, 40 * k, 10 * k), "caja", [0.13, 0.1, 0.12], "piedra")
	_q(l, "arenilla", "cuerpo", Vector3(0.1, -0.12, 0.1), NULO, "cono", [0.03, 0.12, 0.26, 10], "arena", Vector3(0, -0.1, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.38, -0.06, -0.4 + 0.86 * k), Vector3(-22 + 10 * k, 0, 8), 0.42 - 0.13 * k, 0.05, 0.042, "madera_vieja")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.41 + 0.13 * k, 0), Vector3(14 - 34 * k, 0, -8), 0.42 - 0.1 * k, 0.042, 0.034, "madera_osc")
		_q(l, "pie_*%d" % k, "cana_*%d" % k, Vector3(0, -0.44 + 0.1 * k, -0.03), Vector3(-6 + 8 * k, 0, 0), "caja", [0.13, 0.06, 0.22], "hierro")
	_q(l, "mango_*", "cuerpo", Vector3(0.3, 0.04, 0.62), Vector3(-10, 0, 0), "cono", [0.03, 0.028, 0.4, 8], "madera_vieja", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.62, -0.4), 0.18)


## La mezcla del día siguiente. Nadie vino al día siguiente, y la mezcla decidió no fraguar hasta que alguien le explique.
static func _batea(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "caja", [0.86, 0.3, 1.3], "madera_vieja")
	_q(l, "costado_*", "cuerpo", Vector3(0.45, 0.08, 0), Vector3(0, 0, -16), "caja", [0.05, 0.34, 1.36], "madera_osc")
	_q(l, "testero_a", "cuerpo", Vector3(0, 0.08, -0.68), Vector3(16, 0, 0), "caja", [0.92, 0.34, 0.05], "madera_osc")
	_q(l, "testero_b", "cuerpo", Vector3(0, 0.08, 0.68), Vector3(-16, 0, 0), "caja", [0.92, 0.34, 0.05], "madera_osc")
	_q(l, "mezcla", "cuerpo", Vector3(0, 0.15, 0), NULO, "caja", [0.84, 0.1, 1.28], "mezcla")
	_q(l, "lomo_a", "mezcla", Vector3(-0.08, 0.08, 0.24), NULO, "esfera", [0.32, 0.3], "mezcla", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "lomo_b", "mezcla", Vector3(0.16, 0.05, 0.0), NULO, "esfera", [0.22, 0.2], "mezcla")
	_q(l, "cuello", "mezcla", Vector3(0, 0.08, -0.3), Vector3(-10, 0, 0), "cono", [0.24, 0.14, 0.5, 12], "mezcla", Vector3(0, 0.2, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.52, -0.04), Vector3(10, 0, 0), "esfera", [0.23, 0.38], "mezcla", NULO, NULO, Vector3(1.1, 1, 1))
	_q(l, "boca", "cabeza", Vector3(0, -0.06, -0.19), Vector3(0, 0, 4), "esfera", [0.11, 0.1], "hueco", NULO, NULO, Vector3(1.2, 1, 0.6))
	_q(l, "goteo_a", "cabeza", Vector3(0.1, -0.12, -0.18), NULO, "cono", [0.008, 0.03, 0.2, 8], "mezcla", Vector3(0, -0.07, 0))
	_q(l, "goteo_b", "cabeza", Vector3(-0.13, -0.1, -0.15), NULO, "cono", [0.008, 0.034, 0.28, 8], "mezcla", Vector3(0, -0.1, 0))
	_ojo(l, "cabeza", Vector3(0.09, 0.07, -0.18), 0.036, "ojo")
	_q(l, "piedrita", "cabeza", Vector3(0.02, 0.2, 0.02), Vector3(20, 30, 0), "caja", [0.12, 0.1, 0.1], "piedra")
	_q(l, "balde_gorro", "cabeza", Vector3(-0.03, 0.2, 0.04), Vector3(-12, 0, -14), "cono", [0.17, 0.13, 0.2, 12], "hierro", Vector3(0, 0.06, 0))
	_tramo(l, "brazo_*", "mezcla", Vector3(0.36, 0.06, -0.3), Vector3(60, 0, 30), 0.44, 0.1, 0.07, "mezcla")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(30, 0, -30), 0.4, 0.07, 0.06, "mezcla")
	_q(l, "azada", "antebrazo_d", Vector3(0, -0.36, 0), NULO, "cono", [0.022, 0.022, 0.6, 8], "madera_vieja", Vector3(0, -0.12, 0))
	_q(l, "hoja_azada", "azada", Vector3(0, -0.4, -0.02), Vector3(24, 0, 0), "caja", [0.26, 0.03, 0.22], "hierro", Vector3(0, 0, -0.1))
	_q(l, "cuchara", "antebrazo_i", Vector3(0, -0.38, 0), Vector3(10, 0, 0), "caja", [0.03, 0.16, 0.03], "madera_vieja")
	_q(l, "llana", "cuchara", Vector3(0, -0.1, 0), NULO, "prisma", [0.16, 0.3, 0.02], "hierro", Vector3(0, -0.12, 0), Vector3(180, 0, 0))
	_q(l, "rueda_*", "cuerpo", Vector3(0.5, -0.36, 0.34), NULO, "toro", [0.18, 0.25], "madera_osc", NULO, Vector3(0, 0, 90))
	_q(l, "eje", "cuerpo", Vector3(0, -0.36, 0.34), NULO, "cono", [0.03, 0.03, 1.04, 8], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "soporte_*", "cuerpo", Vector3(0.34, -0.24, 0.34), NULO, "caja", [0.06, 0.28, 0.08], "madera_vieja")
	for k in 3:
		_q(l, "rayo_*%d" % k, "rueda_*", NULO, Vector3(60 * k, 0, 0), "caja", [0.03, 0.4, 0.04], "madera_vieja")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.3, -0.12, -0.46), Vector3(-6, 0, 4), 0.3, 0.05, 0.045, "madera_vieja")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.29, 0), Vector3(10, 0, -4), 0.19, 0.045, 0.05, "mezcla")
	Salon._corona(l, "balde_gorro", Vector3(0, 0.38, 0), 0.16)


## Una bolsa que se mojó con la única lluvia del siglo. Desde entonces hierve despacio y se enoja rápido.
static func _cal(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.42, 0), NULO, "esfera", [0.42, 0.7], "cal")
	_q(l, "arpillera", "cuerpo", Vector3(0, -0.12, 0), NULO, "cono", [0.44, 0.42, 0.42, 14], "arpillera")
	_q(l, "pliegue", "cuerpo", Vector3(0, 0.1, 0), NULO, "toro", [0.36, 0.46], "arpillera", NULO, NULO, Vector3(1, 1.5, 1))
	_q(l, "costura", "cuerpo", Vector3(0.02, -0.1, -0.43), Vector3(0, 0, 4), "caja", [0.03, 0.34, 0.02], "hilo")
	for k in 3:
		_q(l, "puntada_%d" % k, "costura", Vector3(0, -0.11 + 0.11 * k, -0.01), Vector3(0, 0, 18), "caja", [0.1, 0.018, 0.018], "hilo")
	_q(l, "sello", "cuerpo", Vector3(-0.18, -0.12, -0.41), Vector3(0, 22, 0), "caja", [0.2, 0.18, 0.02], "indigo")
	_q(l, "hervor_a", "cuerpo", Vector3(-0.12, 0.3, -0.04), NULO, "esfera", [0.22, 0.34], "cal")
	_q(l, "hervor_b", "cuerpo", Vector3(0.16, 0.34, 0.1), NULO, "esfera", [0.17, 0.28], "cal")
	_q(l, "hervor_c", "cuerpo", Vector3(0.06, 0.38, -0.12), NULO, "esfera", [0.13, 0.22], "cal")
	_q(l, "grieta", "cuerpo", Vector3(0, 0.2, -0.3), Vector3(-34, 0, 0), "caja", [0.34, 0.03, 0.05], "brasa_blanca")
	_q(l, "boca", "cuerpo", Vector3(0, 0.12, -0.37), Vector3(-14, 0, 0), "esfera", [0.15, 0.12], "hueco", NULO, NULO, Vector3(1.3, 1, 0.5))
	_ojo(l, "cuerpo", Vector3(0.15, 0.27, -0.32), 0.045, "ojo_rojo")
	for k in 3:
		_q(l, "vapor_%d" % k, "hervor_a", Vector3(-0.05 + 0.16 * k, 0.24 + 0.06 * (k % 2), 0.02 * k), NULO, "esfera", [0.07 + 0.02 * (k % 2), 0.18], "humo")
	_q(l, "bracito_*", "cuerpo", Vector3(0.38, 0.06, -0.1), Vector3(34, 0, 40), "cono", [0.05, 0.11, 0.4, 10], "cal", Vector3(0, -0.17, 0))
	_q(l, "manopla_*", "bracito_*", Vector3(0, -0.38, 0), NULO, "esfera", [0.12, 0.2], "cal")
	_q(l, "gota_*", "manopla_*", Vector3(0.02, -0.1, 0), NULO, "cono", [0.01, 0.035, 0.12, 8], "cal", Vector3(0, -0.04, 0))
	_q(l, "pie_*0", "cuerpo", Vector3(0.2, -0.36, -0.06), NULO, "esfera", [0.17, 0.14], "cal")
	_q(l, "charco_cal", "cuerpo", Vector3(0, -0.39, 0.04), NULO, "cono", [0.56, 0.5, 0.05, 16], "cal")
	Salon._corona(l, "hervor_b", Vector3(-0.12, 0.42, -0.06), 0.15)


## Se ríe con ruido de cascotes. Come paredes medianeras: dice que tienen gusto a dos casas.
static func _hiena(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.8, 0), Vector3(9, 0, 0), "esfera", [0.29, 0.54], "hiena", NULO, NULO, Vector3(0.92, 1, 1.65))
	_q(l, "cruz", "cuerpo", Vector3(0, 0.14, -0.28), NULO, "esfera", [0.26, 0.44], "hiena")
	for k in 5:
		_q(l, "cascote_%d" % k, "cuerpo", Vector3(-0.02 + 0.05 * (k % 2), 0.27 - 0.015 * k, -0.38 + 0.17 * k), Vector3(14 * k, 37 * k, 18), "caja", [0.21 - 0.02 * k, 0.2 - 0.02 * k, 0.17], "ladrillo")
		_q(l, "mancha_*%d" % k, "cuerpo", Vector3(0.25, 0.03 + 0.05 * (k % 2), -0.3 + 0.15 * k), Vector3(0, 0, -10), "caja", [0.05, 0.15, 0.09], "ladrillo")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.42), Vector3(-20, 0, 0), "cono", [0.21, 0.15, 0.36, 12], "hiena", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.32), Vector3(30, 0, 0), "esfera", [0.17, 0.32], "hiena", NULO, NULO, Vector3(0.98, 1, 1.15))
	_q(l, "hocico", "cabeza", Vector3(0, -0.03, -0.16), Vector3(-4, 0, 0), "cono", [0.11, 0.075, 0.22, 10], "hiena_osc", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.03, -0.19), NULO, "esfera", [0.035, 0.06], "negro")
	_q(l, "quijada", "cabeza", Vector3(0, -0.11, -0.12), Vector3(-18, 0, 0), "caja", [0.14, 0.05, 0.26], "hiena_osc", Vector3(0, 0, -0.1))
	for k in 3:
		_q(l, "muela_*%d" % k, "quijada", Vector3(0.05, 0.04, -0.04 - 0.075 * k), NULO, "caja", [0.035, 0.06, 0.05], "cal")
		_q(l, "muela_b_*%d" % k, "hocico", Vector3(0.05, -0.08, -0.02 - 0.07 * k), NULO, "caja", [0.03, 0.05, 0.04], "cal")
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.13, 0.04), Vector3(0, 0, -20), "cono", [0.07, 0.05, 0.13, 8], "hiena_osc", Vector3(0, 0.05, 0), NULO, Vector3(1, 1, 0.5))
	_ojo(l, "cabeza", Vector3(0.09, 0.05, -0.125), 0.028, "ojo_rojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.19, -0.1, -0.34 + 0.7 * k), Vector3(10 - 20 * k, 0, 2), 0.38 - 0.05 * k, 0.11, 0.07, "hiena")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.37 + 0.05 * k, 0), Vector3(-4 + 30 * k, 0, -2), 0.36 - 0.04 * k, 0.065, 0.05, "hiena_osc")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.36 + 0.04 * k, -0.04), Vector3(4 - 2 * k, 0, 0), "caja", [0.13, 0.07, 0.2], "ladrillo")
	_q(l, "cola", "cuerpo", Vector3(0, 0.06, 0.46), Vector3(-34, 0, 0), "cono", [0.03, 0.045, 0.34, 8], "hiena", Vector3(0, -0.15, 0))
	_q(l, "escobilla", "cola", Vector3(0, -0.34, 0), NULO, "esfera", [0.06, 0.2], "hiena_osc")
	_q(l, "alambre_lomo", "cuerpo", Vector3(0.1, 0.3, 0.16), Vector3(0, 40, 60), "cono", [0.008, 0.008, 0.42, 5], "hierro")
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0.02), 0.16)


## Vigilaba que las hiladas salieran derechas. Todavía mira la burbuja antes de morder.
static func _suricata(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.17, 0.12, 0.5, 12], "suricata", NULO, NULO, Vector3(1, 1, 0.9))
	_q(l, "panza", "cuerpo", Vector3(0, -0.08, -0.06), NULO, "esfera", [0.14, 0.36], "arena_clara")
	_q(l, "hombros", "cuerpo", Vector3(0, 0.24, 0), NULO, "esfera", [0.145, 0.22], "suricata")
	for k in 3:
		_q(l, "raya_%d" % k, "cuerpo", Vector3(0, -0.06 + 0.12 * k, 0.07), NULO, "cono", [0.135 - 0.008 * k, 0.128 - 0.008 * k, 0.035, 12], "suricata_osc")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.42, -0.02), Vector3(6, 0, 0), "esfera", [0.125, 0.23], "suricata")
	_q(l, "hocico", "cabeza", Vector3(0, -0.03, -0.09), Vector3(-6, 0, 0), "cono", [0.065, 0.025, 0.14, 10], "arena_clara", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.01, -0.13), NULO, "esfera", [0.02, 0.034], "negro")
	_q(l, "antifaz_*", "cabeza", Vector3(0.055, 0.02, -0.085), NULO, "esfera", [0.045, 0.07], "negro")
	_ojo(l, "cabeza", Vector3(0.057, 0.022, -0.12), 0.02, "ojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.11, 0.05, 0.03), Vector3(0, 0, -10), "esfera", [0.035, 0.07], "suricata_osc")
	_tramo(l, "brazo_*", "hombros", Vector3(0.12, -0.02, -0.02), Vector3(58, 0, 16), 0.2, 0.04, 0.032, "suricata")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.19, 0), Vector3(34, 0, -26), 0.17, 0.03, 0.025, "suricata")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.17, 0), NULO, "esfera", [0.032, 0.06], "suricata_osc")
	_q(l, "nivel", "cuerpo", Vector3(0, 0.12, -0.36), NULO, "caja", [1.1, 0.09, 0.07], "bronce")
	_q(l, "tubo", "nivel", Vector3(0, 0.03, -0.03), NULO, "cono", [0.03, 0.03, 0.3, 10], "vidrio_verde", NULO, Vector3(0, 0, 90))
	_q(l, "burbuja", "tubo", Vector3(0, 0.01, -0.012), NULO, "esfera", [0.024], "burbuja")
	_q(l, "canto_*", "nivel", Vector3(0.54, 0, 0), NULO, "caja", [0.05, 0.11, 0.09], "hierro")
	_q(l, "visor_*", "nivel", Vector3(0.34, 0, -0.036), NULO, "cono", [0.03, 0.03, 0.02, 10], "vidrio_verde", NULO, Vector3(-90, 0, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.09, -0.22, 0.02), Vector3(26, 0, 4), 0.2, 0.07, 0.045, "suricata")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.19, 0), Vector3(-34, 0, -3), 0.18, 0.04, 0.03, "suricata_osc")
	_q(l, "pie_*0", "cana_*0", Vector3(0, -0.175, 0), Vector3(8, 0, 0), "caja", [0.07, 0.04, 0.2], "suricata_osc", Vector3(0, 0, -0.05))
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, -0.22, 0.12) if k == 0 else Vector3(0, 0, 0.17), Vector3((-24 if k == 0 else 14), 0, 0), "cono", [0.035 - 0.008 * k, 0.028 - 0.008 * k, 0.2, 8], "suricata", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "chaleco", "cuerpo", Vector3(0, 0.12, 0.01), NULO, "cono", [0.155, 0.15, 0.2, 12], "tela_roja", NULO, NULO, Vector3(1, 1, 0.92))
	Salon._corona(l, "cabeza", Vector3(0, 0.3, 0), 0.12)


## Aplanaba la calle nueva con el hocico. Las calles se mudaron y le quedó mucha arena por delante.
static func _hormiguero(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.8, 0.1), Vector3(4, 0, 0), "esfera", [0.33, 0.62], "hormiguero", NULO, NULO, Vector3(0.92, 1, 1.6))
	_q(l, "franja_*", "cuerpo", Vector3(0.24, 0.08, -0.24), Vector3(-34, 0, -14), "prisma", [0.18, 0.62, 0.05], "cal", NULO, Vector3(0, 90, 0))
	_q(l, "crin", "cuerpo", Vector3(0, 0.3, 0.06), Vector3(2, 0, 0), "prisma", [0.1, 0.2, 0.9], "hormiguero_osc")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.46), Vector3(-16, 0, 0), "cono", [0.22, 0.14, 0.32, 12], "hormiguero", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0, -0.26), Vector3(-4, 0, 0), "cono", [0.14, 0.09, 0.36, 12], "hormiguero", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "trompa", "cabeza", Vector3(0, 0, -0.3), Vector3(-14, 0, 0), "cono", [0.085, 0.055, 0.42, 10], "hormiguero_osc", Vector3(0, 0, -0.18), Vector3(-90, 0, 0))
	_q(l, "horquilla", "trompa", Vector3(0, 0, -0.4), NULO, "caja", [0.86, 0.05, 0.07], "hierro")
	_q(l, "brazo_h_*", "horquilla", Vector3(0.42, 0, 0), Vector3(8, 0, 0), "caja", [0.04, 0.06, 0.3], "hierro", Vector3(0, -0.02, -0.13))
	_q(l, "rodillo", "horquilla", Vector3(0, -0.04, -0.27), NULO, "cono", [0.22, 0.22, 0.78, 18], "piedra", NULO, Vector3(0, 0, 90))
	_q(l, "tapa_*", "rodillo", Vector3(0.4, 0, 0), NULO, "cono", [0.08, 0.08, 0.05, 10], "hierro", NULO, Vector3(0, 0, 90))
	for k in 4:
		_q(l, "grano_%d" % k, "rodillo", NULO, Vector3(90 * k + 20, 0, 0), "caja", [0.7, 0.03, 0.03], "cal_vieja", Vector3(0, 0.215, 0))
	_ojo(l, "cabeza", Vector3(0.12, 0.05, -0.06), 0.026, "ojo", false)
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.09, 0.08), Vector3(0, 0, -24), "esfera", [0.04, 0.08], "hormiguero")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.22, -0.14, -0.38 + 0.78 * k), Vector3(8 - 14 * k, 0, 2), 0.34, 0.13, 0.095, "hormiguero")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(-8 + 16 * k, 0, -2), 0.3, 0.09, 0.085, "hormiguero_osc")
		_q(l, "garras_*%d" % k, "cana_*%d" % k, Vector3(0, -0.29, -0.06), NULO, "prisma", [0.17, 0.2, 0.06], "cuerno", NULO, Vector3(-90, 0, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.04, 0.5) if k == 0 else Vector3(0, 0, 0.22), Vector3((-6 if k == 0 else -7), 0, 0), "cono", [0.1 + 0.02 * k, 0.12 + 0.02 * k, 0.26, 10], "hormiguero", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
		_q(l, "fleco_%d" % k, "cola_%d" % k, Vector3(0, -0.02, 0.1), NULO, "prisma", [0.26, 0.38, 0.05], "hormiguero_osc", Vector3(0, -0.12, 0), Vector3(180, 90, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.62, -0.3), 0.16)


## La dejaron en una vereda que ya no estaba al otro día. Se hamaca sola para no quedarse dormida.
static func _mecedora(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.54, 0), Vector3(-6, 0, 0), "caja", [0.62, 0.07, 0.6], "madera_vieja")
	_q(l, "almohadon", "cuerpo", Vector3(0, 0.07, -0.01), NULO, "caja", [0.54, 0.09, 0.52], "tela_flor")
	_q(l, "respaldo", "cuerpo", Vector3(0, 0.02, 0.28), Vector3(-10, 0, 0), "caja", [0.6, 0.06, 0.05], "madera_osc")
	_q(l, "montante_*", "respaldo", Vector3(0.27, 0.02, 0), NULO, "cono", [0.03, 0.024, 0.96, 8], "madera_vieja", Vector3(0, 0.46, 0))
	for k in 5:
		_q(l, "barrote_%d" % k, "respaldo", Vector3(-0.17 + 0.085 * k, 0.03, 0), NULO, "cono", [0.014, 0.014, 0.78, 8], "madera_vieja", Vector3(0, 0.38, 0))
	_q(l, "testera", "respaldo", Vector3(0, 0.86, 0), NULO, "caja", [0.6, 0.2, 0.05], "madera_osc")
	_q(l, "remate_*", "testera", Vector3(0.27, 0.14, 0), NULO, "esfera", [0.04, 0.09], "bronce")
	_ojo(l, "testera", Vector3(0.13, 0.02, -0.03), 0.036, "ojo")
	_q(l, "boca", "testera", Vector3(0, -0.08, -0.03), Vector3(0, 0, 3), "caja", [0.18, 0.025, 0.02], "hueco")
	_q(l, "chal", "testera", Vector3(0, 0.08, 0.01), NULO, "caja", [0.66, 0.05, 0.1], "tela_flor")
	_q(l, "chal_caida", "testera", Vector3(-0.12, 0.06, 0.05), Vector3(6, 0, 0), "caja", [0.4, 0.7, 0.02], "tela_flor", Vector3(0, -0.34, 0))
	for k in 4:
		_q(l, "fleco_%d" % k, "chal_caida", Vector3(-0.15 + 0.1 * k, -0.69, 0), NULO, "caja", [0.02, 0.12, 0.015], "hilo", Vector3(0, -0.04, 0))
	_q(l, "apoyabrazo_*", "cuerpo", Vector3(0.33, 0.28, -0.02), NULO, "caja", [0.07, 0.045, 0.6], "madera_osc")
	_q(l, "puntal_*", "cuerpo", Vector3(0.33, 0.0, -0.24), NULO, "cono", [0.022, 0.022, 0.28, 8], "madera_vieja", Vector3(0, 0.14, 0))
	_q(l, "mano_*", "apoyabrazo_*", Vector3(0, 0, -0.31), Vector3(20, 0, 0), "cono", [0.045, 0.03, 0.16, 8], "madera_osc", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.03 + 0.03 * k, -0.01, -0.13), Vector3(30, 0, 0), "cono", [0.012, 0.004, 0.12, 6], "madera_vieja", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "aguja_*", "mano_*", Vector3(0, 0.02, -0.1), Vector3(30, -24, 0), "cono", [0.01, 0.003, 0.56, 6], "hierro", Vector3(0, 0, -0.24), Vector3(-90, 0, 0))
	_q(l, "tejido", "aguja_i", Vector3(0, -0.03, -0.3), Vector3(-30, 0, 0), "caja", [0.24, 0.3, 0.02], "tela_roja", Vector3(0.1, -0.13, 0))
	_q(l, "ovillo", "cuerpo", Vector3(0.1, 0.17, -0.12), NULO, "esfera", [0.09], "hilo")
	for k in 2:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.28, -0.03, -0.24 + 0.5 * k), Vector3(6 - 10 * k, 0, 2), "cono", [0.022, 0.03, 0.46, 8], "madera_vieja", Vector3(0, -0.21, 0))
	_q(l, "travesano", "cuerpo", Vector3(0, -0.28, -0.25), NULO, "cono", [0.018, 0.018, 0.56, 8], "madera_vieja", NULO, Vector3(0, 0, 90))
	_q(l, "patin_*", "cuerpo", Vector3(0.3, -0.5, 0), Vector3(6, 0, 0), "caja", [0.055, 0.06, 0.56], "madera_osc")
	_q(l, "patin_a_*", "patin_*", Vector3(0, 0.045, -0.38), Vector3(-14, 0, 0), "caja", [0.055, 0.06, 0.34], "madera_osc")
	_q(l, "patin_b_*", "patin_*", Vector3(0, 0.055, 0.42), Vector3(16, 0, 0), "caja", [0.055, 0.06, 0.4], "madera_osc")
	Salon._corona(l, "testera", Vector3(0, 0.36, 0), 0.16)


## La fuente de una plaza de barrio. Dio agua noventa años y cuando se la pidieron una vez más se levantó y se fue.
static func _fuente(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.92, 0), NULO, "cono", [0.2, 0.3, 0.4, 16], "marmol")
	_q(l, "plato_bajo", "cuerpo", Vector3(0, 0.18, 0), NULO, "cono", [0.34, 0.66, 0.2, 20], "marmol")
	_q(l, "borde_bajo", "plato_bajo", Vector3(0, 0.1, 0), NULO, "toro", [0.58, 0.69], "azulejo", NULO, NULO, Vector3(1, 0.7, 1))
	_q(l, "agua_baja", "plato_bajo", Vector3(0, 0.085, 0), NULO, "cono", [0.6, 0.6, 0.02, 20], "agua")
	for k in 8:
		_q(l, "azulejo_%d" % k, "plato_bajo", Vector3(0.55 * sin(k * 0.785), -0.02, 0.55 * cos(k * 0.785)), Vector3(-34, 45 * k, 0), "caja", [0.16, 0.13, 0.03], "azulejo" if k%2==0 else "cal")
	_q(l, "columna", "plato_bajo", Vector3(0, 0.1, 0), NULO, "cono", [0.13, 0.1, 0.5, 14], "marmol", Vector3(0, 0.22, 0))
	_q(l, "cara", "columna", Vector3(0, 0.24, -0.1), NULO, "esfera", [0.14, 0.26], "marmol", NULO, NULO, Vector3(1, 1, 0.7))
	_ojo(l, "cara", Vector3(0.055, 0.04, -0.085), 0.024, "frio")
	_q(l, "parpado_*", "cara", Vector3(0.055, 0.075, -0.09), Vector3(0, 0, -16), "caja", [0.08, 0.025, 0.04], "marmol")
	_q(l, "barba", "cara", Vector3(0, -0.08, -0.07), Vector3(-10, 0, 0), "prisma", [0.16, 0.18, 0.05], "azulejo", NULO, Vector3(180, 0, 0))
	_q(l, "canilla", "cara", Vector3(0, -0.05, -0.1), Vector3(-10, 0, 0), "cono", [0.025, 0.03, 0.14, 8], "bronce", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "chorro", "canilla", Vector3(0, -0.03, -0.12), Vector3(20, 0, 0), "cono", [0.03, 0.018, 0.26, 8], "agua", Vector3(0, -0.11, 0))
	_q(l, "plato_alto", "columna", Vector3(0, 0.5, 0), NULO, "cono", [0.14, 0.34, 0.13, 16], "marmol")
	_q(l, "borde_alto", "plato_alto", Vector3(0, 0.06, 0), NULO, "toro", [0.3, 0.36], "azulejo", NULO, NULO, Vector3(1, 0.7, 1))
	_q(l, "agua_alta", "plato_alto", Vector3(0, 0.06, 0), NULO, "cono", [0.31, 0.31, 0.02, 16], "agua")
	_q(l, "pina", "plato_alto", Vector3(0, 0.08, 0), NULO, "esfera", [0.1, 0.24], "bronce")
	_q(l, "surtidor", "pina", Vector3(0, 0.12, 0), NULO, "cono", [0.03, 0.05, 0.22, 8], "agua", Vector3(0, 0.09, 0))
	for k in 3:
		_q(l, "caida_*%d" % k, "plato_alto", Vector3(0.3 - 0.14 * k, 0.0, -0.1 + 0.2 * (k % 2)), NULO, "cono", [0.012, 0.022, 0.4, 6], "agua", Vector3(0, -0.2, 0))
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.24, 0.06, -0.04), Vector3(10, 0, 34), 0.4, 0.08, 0.06, "marmol")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(40, 0, -34), 0.34, 0.06, 0.05, "azulejo")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.35, 0), NULO, "esfera", [0.09, 0.13], "marmol")
	_q(l, "falda", "cuerpo", Vector3(0, -0.22, 0), NULO, "cono", [0.42, 0.2, 0.26, 16], "azulejo")
	for k in 3:
		_q(l, "pata_%d" % k, "cuerpo", Vector3(0.24 * sin(k * 2.094 + 1.047), -0.3, 0.24 * cos(k * 2.094 + 1.047)), Vector3(0, 120 * k + 60, 0), "cono", [0.13, 0.1, 0.42, 10], "marmol", Vector3(0, -0.2, 0))
		_q(l, "pie_%d" % k, "pata_%d" % k, Vector3(0, -0.5, 0.03), NULO, "caja", [0.26, 0.2, 0.34], "marmol")
	_q(l, "musgo_a", "plato_bajo", Vector3(0.38, 0.02, -0.34), NULO, "esfera", [0.13, 0.1], "verde")
	Salon._corona(l, "pina", Vector3(0, 0.46, 0), 0.19)


## Lo plantaron en un tacho para poder mudarlo. Le prometieron tierra firme, y salió a buscarla.
static func _cardon(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.52, 0), NULO, "cono", [0.26, 0.36, 0.5, 14], "teja_viva")
	_q(l, "labio", "cuerpo", Vector3(0, 0.27, 0), NULO, "cono", [0.41, 0.41, 0.1, 14], "teja_osc")
	_q(l, "guarda", "cuerpo", Vector3(0, 0.02, 0), NULO, "cono", [0.325, 0.345, 0.1, 14], "indigo")
	_q(l, "tierra", "cuerpo", Vector3(0, 0.29, 0), NULO, "cono", [0.35, 0.35, 0.05, 14], "barro_seco")
	_q(l, "tallo", "tierra", Vector3(0, 0.02, 0), NULO, "cono", [0.21, 0.19, 0.78, 10], "cactus", Vector3(0, 0.38, 0))
	_q(l, "domo", "tallo", Vector3(0, 0.77, 0), NULO, "esfera", [0.19, 0.26], "cactus")
	for k in 6:
		_q(l, "nervio_%d" % k, "tallo", Vector3(0, 0.38, 0), Vector3(0, 60 * k, 0), "caja", [0.03, 0.8, 0.03], "cactus_osc", Vector3(0, 0, -0.2))
		_q(l, "puas_%d" % k, "tallo", Vector3(0.2 * sin(k * 1.05 + 0.5), 0.14 + 0.1 * (k % 5), 0.2 * cos(k * 1.05 + 0.5)), Vector3(62, 60 * k + 30, 0), "cono", [0.014, 0.001, 0.18, 5], "cuerno", Vector3(0, 0.07, 0))
		_q(l, "puas_b_%d" % k, "tallo", Vector3(0.2 * sin(k * 1.05), 0.5 + 0.08 * (k % 3), 0.2 * cos(k * 1.05)), Vector3(62, 60 * k, 0), "cono", [0.014, 0.001, 0.18, 5], "cuerno", Vector3(0, 0.07, 0))
	_ojo(l, "tallo", Vector3(0.085, 0.56, -0.175), 0.034, "ojo")
	_q(l, "boca", "tallo", Vector3(0, 0.42, -0.19), Vector3(0, 0, -4), "caja", [0.15, 0.05, 0.03], "hueco")
	_q(l, "ceja_*", "tallo", Vector3(0.085, 0.63, -0.18), Vector3(0, 0, -14), "caja", [0.12, 0.03, 0.04], "cactus_osc")
	_q(l, "codo_*", "tallo", Vector3(0.18, 0.3, 0), Vector3(0, 0, -78), "cono", [0.105, 0.1, 0.34, 10], "cactus", Vector3(0, 0.14, 0))
	_q(l, "brazo_*", "codo_*", Vector3(0, 0.32, 0), Vector3(0, 0, 74), "cono", [0.11, 0.095, 0.46, 10], "cactus", Vector3(0, 0.18, 0))
	_q(l, "puno_*", "brazo_*", Vector3(0, 0.42, 0), NULO, "esfera", [0.12, 0.2], "cactus")
	for k in 4:
		_q(l, "pincho_*%d" % k, "puno_*", Vector3(0.08 * sin(k * 1.57), 0.07, 0.08 * cos(k * 1.57)), Vector3(40, 90 * k, 0), "cono", [0.016, 0.001, 0.2, 5], "cuerno", Vector3(0, 0.08, 0))
	_q(l, "flor", "domo", Vector3(0.04, 0.12, 0), Vector3(0, 0, -14), "cono", [0.03, 0.09, 0.1, 8], "flor")
	_q(l, "petalo", "flor", Vector3(0, 0.05, 0), NULO, "cono", [0.03, 0.03, 0.03, 8], "ojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.22, -0.16 + 0.34 * k), Vector3(8 - 16 * k, 0, 10), 0.16, 0.06, 0.045, "cactus_osc")
		_q(l, "raicita_*%d" % k, "pata_*%d" % k, Vector3(0, -0.15, 0), Vector3(10 - 20 * k, 0, -10), "cono", [0.1, 0.04, 0.12, 8], "barro_seco", Vector3(0, -0.04, 0))
	Salon._corona(l, "flor", Vector3(0, 0.26, 0), 0.15)


## Se comió la viga maestra por dentro y ahora es la viga. Vuela mal, pero lo que le cae abajo no discute.
static func _termita(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.5, 0), NULO, "caja", [0.3, 0.3, 1.5], "madera_vieja")
	_q(l, "testa_a", "cuerpo", Vector3(0, 0, -0.76), NULO, "caja", [0.33, 0.33, 0.08], "madera_osc")
	_q(l, "testa_b", "cuerpo", Vector3(0, 0, 0.76), NULO, "caja", [0.33, 0.33, 0.08], "madera_osc")
	for k in 5:
		_q(l, "galeria_%d" % k, "cuerpo", Vector3(-0.08 + 0.08 * (k % 3), 0.152, -0.5 + 0.24 * k), Vector3(0, 30 * k, 0), "caja", [0.05, 0.01, 0.2], "hueco")
		_q(l, "agujero_*%d" % k, "cuerpo", Vector3(0.152, -0.06 + 0.06 * (k % 3), -0.5 + 0.24 * k), NULO, "caja", [0.01, 0.06, 0.06], "hueco")
	_q(l, "fleje", "cuerpo", NULO, NULO, "caja", [0.33, 0.33, 0.05], "hierro")
	_q(l, "torax", "cuerpo", Vector3(0, 0.02, -0.86), NULO, "esfera", [0.18, 0.3], "termita")
	_q(l, "cabeza", "torax", Vector3(0, -0.01, -0.2), Vector3(6, 0, 0), "esfera", [0.19, 0.3], "termita_osc", NULO, NULO, Vector3(0.95, 1, 1.15))
	_q(l, "mandibula_*", "cabeza", Vector3(0.09, -0.05, -0.18), Vector3(0, 18, 0), "cono", [0.045, 0.03, 0.24, 8], "negro", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "gancho_*", "mandibula_*", Vector3(0, 0, -0.21), Vector3(0, 62, 0), "cono", [0.03, 0.004, 0.2, 8], "negro", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.07, 0.1, -0.12), Vector3(-50, -20, 0), "cono", [0.012, 0.005, 0.36, 6], "termita", Vector3(0, 0.17, 0))
	_ojo(l, "cabeza", Vector3(0.14, 0.05, -0.1), 0.032, "ojo_rojo", false)
	_q(l, "ala_*", "cuerpo", Vector3(0.13, 0.17, -0.3), Vector3(0, -8, 10), "caja", [0.92, 0.01, 0.3], "ala", Vector3(0.46, 0, 0))
	_q(l, "alita_*", "cuerpo", Vector3(0.13, 0.17, 0.06), Vector3(0, -24, 8), "caja", [0.78, 0.01, 0.26], "ala", Vector3(0.39, 0, 0))
	_q(l, "nervio_*", "ala_*", Vector3(0.46, 0.008, -0.12), NULO, "caja", [0.9, 0.012, 0.02], "termita_osc")
	for k in 3:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.13, -0.12, -0.44 + 0.3 * k), Vector3(10 - 10 * k, 0, 34), "cono", [0.022, 0.026, 0.3, 6], "termita_osc", Vector3(0, -0.14, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.28, 0), Vector3(0, 0, -52), "cono", [0.008, 0.02, 0.32, 6], "termita_osc", Vector3(0, -0.15, 0))
	for k in 3:
		_q(l, "abdomen_%d" % k, "cuerpo" if k == 0 else "abdomen_%d" % (k - 1), Vector3(0, -0.02, 0.84) if k == 0 else Vector3(0, 0, 0.17), Vector3((-12 if k == 0 else -12), 0, 0), "cono", [0.15 - 0.035 * k, 0.13 - 0.035 * k, 0.2, 10], "termita", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
		_q(l, "banda_%d" % k, "abdomen_%d" % k, Vector3(0, 0, 0.05), NULO, "toro", [0.125 - 0.035 * k, 0.155 - 0.035 * k], "termita_osc", NULO, Vector3(90, 0, 0))
	_q(l, "aserrin_a", "abdomen_2", Vector3(0, -0.03, 0.14), NULO, "esfera", [0.05, 0.1], "paja")
	Salon._corona(l, "cabeza", Vector3(0, 0.36, 0), 0.15)


# --- Movimientos ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"jerbo_balde": # anda a los saltos con las dos patas juntas; el agua del balde llega siempre tarde
			return {
				"idle": [2.4, Salon._par("oreja_*", Vector3(0, 0, 10), 0.2, 2) + Salon._par("manito_*", Vector3(20, 0, 0), 0.0, 3) + _onda("cola_%d", 4, Vector3(0, 8, 0), 0.12) + [["cabeza", Vector3(0, 24, 0), 0.0, 1], ["agua", Vector3(3, 0, 3), 0.0, 1], ["balde", Vector3(0, 0, 3), 0.1, 1]]],
				"walk": [0.72, Salon._par("pata_*0", Vector3(30, 0, 0), 0.0, 1, 0.0) + Salon._par("cana_*0", Vector3(-34, 0, 0), 0.1, 1, 0.0) + _onda("cola_%d", 4, Vector3(14, 0, 0), 0.1) + Salon._par("oreja_*", Vector3(-16, 0, 0), 0.3, 1) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.1, 1], ["cuerpo", Vector3(10, 0, 0), 0.2, 1], ["balde", Vector3(-10, 0, 0), 0.35, 1], ["agua", Vector3(9, 0, 0), 0.45, 1]]],
				"run": [0.44, Salon._par("pata_*0", Vector3(46, 0, 0), 0.0, 1, 0.0) + Salon._par("cana_*0", Vector3(-52, 0, 0), 0.1, 1, 0.0) + _onda("cola_%d", 4, Vector3(20, 0, 0), 0.1) + Salon._par("oreja_*", Vector3(-34, 0, 0), 0.3, 1) + [["cuerpo", "p", Vector3(0, 0.26, 0), 0.1, 1], ["cuerpo", Vector3(18, 0, 0), 0.2, 1], ["balde", Vector3(-16, 0, 4), 0.35, 1], ["agua", Vector3(14, 0, 0), 0.45, 1]]],
			}
		&"dromedario_azotea": # camina de costado a costado, con el cuello largo y la ropa que flamea atrás
			return {
				"idle": [4.0, Salon._par("oreja_*", Vector3(0, 0, 14), 0.6, 2) + [["cuello_a", Vector3(5, 0, 0), 0.0, 1], ["cuello_b", Vector3(-4, 10, 0), 0.2, 1], ["labio", Vector3(14, 0, 0), 0.0, 3], ["sabana", Vector3(8, 0, 0), 0.1, 2], ["camisa", Vector3(-8, 0, 0), 0.2, 2], ["cola", Vector3(0, 0, 20), 0.3, 2], ["barba", Vector3(6, 0, 0), 0.4, 1]]],
				"walk": [1.7, _pasos(2, Vector3(20, 0, 0)) + Salon._canas(2, Vector3(-18, 0, 0)) + [["cuerpo", Vector3(0, 3, 7), 0.0, 1], ["cuerpo", "p", Vector3(0.07, 0.03, 0), 0.0, 2], ["cuello_a", Vector3(9, 0, 0), 0.2, 2], ["cuello_b", Vector3(-8, 0, 0), 0.25, 2], ["casita", Vector3(0, 0, -4), 0.1, 1], ["sabana", Vector3(24, 0, 0), 0.2, 2], ["camisa", Vector3(20, 0, 0), 0.35, 2], ["cola", Vector3(0, 0, 26), 0.0, 1]]],
				"run": [0.8, Salon._par("pata_*0", Vector3(34, 0, 0), 0.0, 1, 0.5) + Salon._par("pata_*1", Vector3(34, 0, 0), 0.12, 1, 0.5) + Salon._canas(2, Vector3(-30, 0, 0)) + [["cuerpo", Vector3(5, 0, 9), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cuello_a", Vector3(14, 0, 0), 0.2, 1], ["cuello_b", Vector3(-12, 0, 0), 0.25, 1], ["sabana", Vector3(56, 0, 0), 0.2, 2], ["camisa", Vector3(50, 0, 0), 0.3, 2], ["cola", Vector3(40, 0, 0), 0.0, 1]]],
			}
		&"fenec_teja": # trota liviano con las tejas que se levantan de a una, como escamas
			return {
				"idle": [3.0, _onda("cola_%d", 3, Vector3(0, 14, 0), 0.15) + [["oreja_i", Vector3(0, 30, 0), 0.1, 1], ["oreja_d", Vector3(0, -24, 0), 0.6, 1], ["cabeza", Vector3(4, 18, 0), 0.3, 1], ["teja_4", Vector3(-10, 0, 0), 0.2, 2], ["teja_7", Vector3(-10, 0, 0), 0.4, 2]]],
				"walk": [0.66, _pasos(2, Vector3(30, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + _onda("cola_%d", 3, Vector3(6, 12, 0), 0.12) + Salon._par("oreja_*", Vector3(-10, 0, 0), 0.2, 2) + [["cuerpo", Vector3(3, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cabeza", Vector3(-4, 0, 0), 0.2, 2], ["teja_1", Vector3(-14, 0, 0), 0.0, 1], ["teja_4", Vector3(-14, 0, 0), 0.2, 1], ["teja_7", Vector3(-14, 0, 0), 0.4, 1], ["teja_10", Vector3(-14, 0, 0), 0.6, 1]]],
				"run": [0.4, Salon._par("pata_*0", Vector3(48, 0, 0), 0.0, 1, 0.1) + Salon._par("pata_*1", Vector3(48, 0, 0), 0.5, 1, 0.1) + Salon._canas(2, Vector3(-36, 0, 0)) + Salon._par("oreja_*", Vector3(-40, 0, 0), 0.1, 1) + _onda("cola_%d", 3, Vector3(16, 0, 0), 0.1) + [["cuerpo", Vector3(12, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["teja_1", Vector3(-26, 0, 0), 0.0, 1], ["teja_4", Vector3(-26, 0, 0), 0.2, 1], ["teja_7", Vector3(-26, 0, 0), 0.4, 1]]],
			}
		&"hornero_nido": # pasea a pasos largos, muy derecho, sin que se le mueva la casa
			return {
				"idle": [3.4, [["cabeza", Vector3(0, 26, 0), 0.0, 1], ["mandibula", Vector3(-10, 0, 0), 0.1, 4], ["brasa", "e", 0.3, 0.0, 2], ["humito", "p", Vector3(0, 0.12, 0), 0.0, 1], ["humito", "e", 0.5, 0.1, 1], ["nido", Vector3(0, 0, 2), 0.2, 1], ["timonera_1", Vector3(10, 0, 0), 0.5, 2]]],
				"walk": [0.9, _pasos(1, Vector3(36, 0, 0)) + Salon._canas(1, Vector3(-30, 0, 0)) + [["cuerpo", Vector3(-2, 0, 4), 0.0, 1], ["cabeza", Vector3(-16, 0, 0), 0.1, 2], ["cabeza", "p", Vector3(0, 0, -0.05), 0.1, 2], ["nido", Vector3(0, 0, -4), 0.05, 1], ["humito", "e", 0.5, 0.0, 1], ["timonera_1", Vector3(8, 0, 0), 0.3, 2]]],
				"run": [0.46, _pasos(1, Vector3(54, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 34), 0.0, 2) + [["cuerpo", Vector3(10, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["nido", Vector3(0, 0, -7), 0.05, 1], ["cabeza", Vector3(-12, 0, 0), 0.1, 2], ["brasa", "e", 0.4, 0.0, 2]]],
			}
		&"lombriz_desague": # repta caño por caño: cada junta empuja a la de atrás
			return {
				"idle": [3.2, _onda("tramo_%d", 7, Vector3(0, 4, 0), 0.1) + [["cuerpo", Vector3(5, 10, 0), 0.0, 1], ["chorro", Vector3(8, 0, 0), 0.0, 3], ["chorro", "e", 0.3, 0.0, 2], ["junta_3", Vector3(0, 0, 20), 0.0, 1], ["garganta", "e", 0.1, 0.3, 1]]],
				"walk": [1.3, _onda("tramo_%d", 7, Vector3(0, 20, 0), 0.14) + [["cuerpo", Vector3(6, 14, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, -0.05), 0.0, 2], ["chorro", "e", 0.4, 0.0, 2]]],
				"run": [0.7, _onda("tramo_%d", 7, Vector3(6, 26, 0), 0.14) + [["cuerpo", Vector3(10, 20, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.09, -0.08), 0.0, 2], ["boca", Vector3(10, 0, 0), 0.2, 2], ["chorro", "e", 0.6, 0.0, 2]]],
			}
		&"saltamontes_escuadra": # mide el terreno con las manos y avanza a tirones; nunca apoya una pata sin ángulo recto
			return {
				"idle": [2.8, _onda("antena_%d", 6, Vector3(10, 0, 6), 0.1) + Salon._par("mandibula_*", Vector3(0, 0, 16), 0.0, 3) + Salon._fila("mano_*", 2, Vector3(6, 0, 0), 0.3) + Salon._par("tibia_*", Vector3(3, 0, 0), 0.5, 1) + Salon._par("elitro_*", Vector3(0, 4, -4), 0.4, 2) + [["cabeza", Vector3(0, 20, 0), 0.2, 1]]],
				"walk": [1.0, Salon._fila("mano_*", 2, Vector3(22, 0, 0), 0.25) + Salon._fila("codo_*", 2, Vector3(-16, 0, 0), 0.25) + Salon._par("muslo_*", Vector3(12, 0, 0), 0.0, 1, 0.5) + Salon._par("tibia_*", Vector3(-16, 0, 0), 0.1, 1, 0.5) + _onda("anillo_%d", 4, Vector3(4, 0, 0), 0.1) + [["cuerpo", Vector3(3, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.56, Salon._par("muslo_*", Vector3(34, 0, 0), 0.0, 1, 0.0) + Salon._par("tibia_*", Vector3(-46, 0, 0), 0.05, 1, 0.0) + Salon._par("elitro_*", Vector3(0, 20, -30), 0.1, 1) + Salon._fila("mano_*", 2, Vector3(34, 0, 0), 0.2) + _onda("anillo_%d", 4, Vector3(8, 0, 0), 0.1) + [["cuerpo", "p", Vector3(0, 0.34, 0), 0.1, 1], ["cuerpo", Vector3(-10, 0, 0), 0.2, 1]]],
			}
		&"tero_estaca": # da tres pasos, se frena y se agacha; el copete dice de qué humor está
			return {
				"idle": [2.8, [["cabeza", Vector3(0, 34, 0), 0.0, 1], ["copete", Vector3(-14, 0, 0), 0.1, 3], ["cola", Vector3(8, 0, 0), 0.2, 2], ["banderita", Vector3(0, 40, 0), 0.0, 3], ["cuerpo", Vector3(6, 0, 0), 0.5, 1], ["hilo", Vector3(6, 0, 0), 0.1, 2]]],
				"walk": [0.6, _pasos(1, Vector3(28, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + [["cabeza", Vector3(-10, 0, 0), 0.1, 2], ["cabeza", "p", Vector3(0, 0, -0.05), 0.1, 2], ["ovillo", Vector3(0, 0, 20), 0.0, 1], ["banderita", Vector3(0, 60, 0), 0.0, 2], ["cola", Vector3(6, 0, 0), 0.0, 1]]],
				"run": [0.4, _pasos(1, Vector3(44, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 60), 0.0, 2) + [["cuerpo", Vector3(16, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["hilo", Vector3(20, 0, 0), 0.1, 2], ["copete", Vector3(-24, 0, 0), 0.0, 1]]],
			}
		&"muro_rezagado": # se bambolea como un ropero que caminan entre dos; a cada paso se le corre una hilada
			return {
				"idle": [4.8, Salon._par("puntal_*", Vector3(4, 0, 0), 0.3, 1) + Salon._par("ceja_*", Vector3(0, 0, 5), 0.2, 1) + Salon._par("clavo_*", Vector3(0, 0, 4), 0.1, 1) + [["cuerpo", Vector3(0, 0, 1.5), 0.0, 1], ["almena_1", Vector3(0, 3, 0), 0.4, 1], ["porton", Vector3(0, 0, 3), 0.5, 1]]],
				"walk": [1.8, _pasos(1, Vector3(18, 0, 0)) + Salon._canas(1, Vector3(-8, 0, 0)) + [["cuerpo", Vector3(0, 8, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["puntal_i", Vector3(20, 0, 0), 0.0, 1], ["puntal_d", Vector3(20, 0, 0), 0.5, 1], ["almena_0", Vector3(0, 6, 3), 0.2, 1], ["almena_3", Vector3(0, -6, -3), 0.4, 1], ["hilera_2", Vector3(0, 3, 0), 0.2, 1], ["hilera_4", Vector3(0, -3, 0), 0.4, 1]]],
				"run": [1.0, _pasos(1, Vector3(28, 0, 0)) + Salon._canas(1, Vector3(-14, 0, 0)) + [["cuerpo", Vector3(6, 12, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["puntal_i", Vector3(36, 0, 0), 0.0, 1], ["puntal_d", Vector3(36, 0, 0), 0.5, 1], ["almena_1", Vector3(0, 0, 8), 0.2, 2], ["almena_2", Vector3(0, 0, -8), 0.3, 2], ["porton", Vector3(0, 0, 6), 0.0, 2]]],
			}
		&"capataz_primero": # pisa como quien inspecciona; el plomo cuelga derecho aunque él se incline
			return {
				"idle": [4.0, Salon._par("bigote_*", Vector3(0, 0, 8), 0.3, 2) + [["torso", Vector3(3, 0, 2), 0.0, 1], ["cabeza", Vector3(6, 24, 0), 0.1, 1], ["plomo", Vector3(0, 0, 6), 0.2, 1], ["cordel", Vector3(-3, 0, -2), 0.0, 1], ["antebrazo_d", Vector3(8, 0, 0), 0.4, 1], ["herramienta_1", Vector3(0, 0, 6), 0.1, 1], ["herramienta_3", Vector3(0, 0, -6), 0.2, 1]]],
				"walk": [1.4, _pasos(1, Vector3(26, 0, 0)) + Salon._canas(1, Vector3(-20, 0, 0)) + _onda("herramienta_%d", 5, Vector3(0, 0, 8), 0.1) + [["torso", Vector3(3, 8, 4), 0.0, 1], ["cabeza", Vector3(-3, -6, -3), 0.05, 1], ["brazo_i", Vector3(20, 0, 0), 0.0, 1], ["brazo_d", Vector3(8, 0, 0), 0.5, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cordel", Vector3(-20, 0, 0), 0.0, 1], ["plomo", Vector3(0, 0, 10), 0.2, 1], ["delantal", Vector3(16, 0, 0), 0.1, 2]]],
				"run": [0.76, _pasos(1, Vector3(42, 0, 0)) + Salon._canas(1, Vector3(-34, 0, 0)) + [["torso", Vector3(14, 12, 6), 0.0, 1], ["cabeza", Vector3(-12, -10, -4), 0.05, 1], ["brazo_i", Vector3(44, 0, 0), 0.0, 1], ["brazo_d", Vector3(16, 0, 8), 0.5, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cordel", Vector3(-44, 0, 0), 0.0, 1], ["delantal", Vector3(34, 0, 0), 0.1, 2], ["sombrero", Vector3(-6, 0, 0), 0.2, 2]]],
			}
		&"peon_arena": # camina cansado, apoyado en la pala; se le va arena a cada paso y le vuelve
			return {
				"idle": [3.6, [["torso", Vector3(5, 0, 2), 0.0, 1], ["cabeza", Vector3(10, 16, 0), 0.1, 1], ["chorrito", "e", 0.3, 0.0, 2], ["antebrazo_i", Vector3(-14, 0, 0), 0.2, 1], ["montoncito", "e", 0.15, 0.3, 1], ["sombrero", Vector3(0, 0, 4), 0.4, 1], ["monton_i0", "e", 0.06, 0.1, 1], ["monton_d0", "e", 0.06, 0.1, 1]]],
				"walk": [1.2, _pasos(1, Vector3(26, 0, 0)) + Salon._canas(1, Vector3(-22, 0, 0)) + [["torso", Vector3(4, 8, 3), 0.0, 1], ["cabeza", Vector3(6, -6, 0), 0.1, 1], ["brazo_i", Vector3(26, 0, 0), 0.0, 1], ["brazo_d", Vector3(10, 0, 0), 0.5, 1], ["monton_i0", "e", 0.12, 0.0, 2], ["monton_d0", "e", 0.12, 0.0, 2], ["chorrito", "e", 0.4, 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.66, _pasos(1, Vector3(44, 0, 0)) + Salon._canas(1, Vector3(-38, 0, 0)) + [["torso", Vector3(14, 12, 4), 0.0, 1], ["cabeza", Vector3(-8, 0, 0), 0.0, 1], ["brazo_i", Vector3(50, 0, 0), 0.0, 1], ["brazo_d", Vector3(20, 0, 14), 0.5, 1], ["pala", Vector3(0, 14, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["chorrito", "e", 0.6, 0.0, 2], ["sombrero", Vector3(-10, 0, 0), 0.1, 2]]],
			}
		&"zaranda_hambrienta": # se sacude sola de lado a lado, como cuando alguien la colaba
			return {
				"idle": [1.6, [["cuerpo", "p", Vector3(0.04, 0, 0), 0.0, 4], ["mandibula", Vector3(-10, 0, 0), 0.0, 1], ["lengua", Vector3(8, 0, 0), 0.2, 2], ["arenilla", "e", 0.4, 0.0, 2], ["piedra_1", Vector3(20, 30, 0), 0.0, 3], ["piedra_3", Vector3(-20, 30, 0), 0.2, 3], ["cuerpo", Vector3(3, 0, 0), 0.0, 1]]],
				"walk": [1.0, _pasos(2, Vector3(26, 0, 0)) + Salon._canas(2, Vector3(-20, 0, 0)) + Salon._par("mango_*", Vector3(0, 8, 0), 0.2, 1) + [["cuerpo", Vector3(0, 4, 5), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.03, 0), 0.0, 3], ["mandibula", Vector3(-14, 0, 0), 0.1, 2], ["lengua", Vector3(12, 0, 0), 0.2, 1], ["arenilla", "e", 0.5, 0.0, 3]]],
				"run": [0.56, _pasos(2, Vector3(42, 0, 0)) + Salon._canas(2, Vector3(-34, 0, 0)) + [["cuerpo", Vector3(-8, 0, 7), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["mandibula", Vector3(-26, 0, 0), 0.1, 2], ["lengua", Vector3(30, 0, 0), 0.2, 1], ["piedra_0", Vector3(0, 60, 0), 0.0, 1], ["piedra_2", Vector3(60, 0, 0), 0.3, 1], ["piedra_4", Vector3(0, 0, 60), 0.5, 1]]],
			}
		&"batea_revuelta": # rueda adelante de las dos patas flacas, y la mezcla se le va para el lado que dobla
			return {
				"idle": [3.0, Salon._par("brazo_*", Vector3(8, 0, 0), 0.1, 1) + [["cuello", Vector3(0, 10, 6), 0.0, 1], ["cabeza", Vector3(6, 0, -6), 0.1, 1], ["lomo_a", "e", 0.12, 0.2, 2], ["lomo_b", "e", 0.16, 0.5, 2], ["goteo_a", "e", 0.6, 0.0, 2], ["goteo_b", "e", 0.5, 0.4, 2]]],
				"walk": [1.1, _pasos(1, Vector3(24, 0, 0)) + Salon._canas(1, Vector3(-18, 0, 0)) + Salon._par("rueda_*", Vector3(120, 0, 0), 0.0, 1, 0.0) + [["cuerpo", Vector3(3, 0, 3), 0.0, 1], ["cuello", Vector3(8, 0, -8), 0.1, 1], ["cabeza", Vector3(-6, 0, 6), 0.2, 1], ["brazo_i", Vector3(20, 0, 0), 0.0, 1], ["brazo_d", Vector3(20, 0, 0), 0.5, 1], ["balde_gorro", Vector3(0, 0, 8), 0.2, 1]]],
				"run": [0.6, _pasos(1, Vector3(38, 0, 0)) + Salon._canas(1, Vector3(-30, 0, 0)) + Salon._par("rueda_*", Vector3(170, 0, 0), 0.0, 1, 0.0) + Salon._par("brazo_*", Vector3(34, 0, 0), 0.0, 1) + [["cuerpo", Vector3(5, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuello", Vector3(-14, 0, -12), 0.1, 1], ["cabeza", Vector3(10, 0, 10), 0.2, 1], ["balde_gorro", Vector3(-14, 0, 0), 0.1, 2]]],
			}
		&"cal_viva": # hierve: cada burbuja sube a su tiempo y el cuerpo se le hincha
			return {
				"idle": [2.2, Salon._par("bracito_*", Vector3(0, 0, 8), 0.0, 1) + [["hervor_a", "e", 0.14, 0.0, 1], ["hervor_b", "e", 0.18, 0.35, 1], ["hervor_c", "e", 0.22, 0.7, 1], ["grieta", "e", 0.3, 0.0, 2], ["vapor_0", "p", Vector3(0, 0.16, 0), 0.0, 1], ["vapor_1", "p", Vector3(0, 0.2, 0), 0.3, 1], ["vapor_2", "p", Vector3(0, 0.18, 0), 0.6, 1], ["pliegue", Vector3(0, 0, 3), 0.0, 1]]],
				"walk": [1.0, Salon._par("pie_*0", Vector3(30, 0, 0), 0.0, 1) + [["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cuerpo", Vector3(5, 8, 6), 0.0, 1], ["charco_cal", "e", 0.1, 0.1, 2], ["pie_i0", "p", Vector3(0, 0.05, -0.1), 0.0, 1], ["pie_d0", "p", Vector3(0, 0.05, -0.1), 0.5, 1], ["bracito_i", Vector3(34, 0, 0), 0.0, 1], ["bracito_d", Vector3(34, 0, 0), 0.5, 1], ["hervor_a", "e", 0.14, 0.0, 2], ["vapor_1", "p", Vector3(0, 0.2, 0), 0.0, 1]]],
				"run": [0.54, Salon._par("bracito_*", Vector3(-30, 0, 40), 0.0, 1) + [["cuerpo", "p", Vector3(0, 0.18, 0), 0.0, 1], ["cuerpo", Vector3(14, 0, 8), 0.0, 1], ["cuerpo", "e", 0.05, 0.25, 2], ["pie_i0", "p", Vector3(0, 0.08, -0.12), 0.0, 1], ["pie_d0", "p", Vector3(0, 0.08, -0.12), 0.0, 1], ["grieta", "e", 0.4, 0.0, 2], ["hervor_b", "e", 0.24, 0.2, 2], ["vapor_2", "p", Vector3(0, 0.2, 0), 0.0, 1]]],
			}
		&"hiena_escombro": # trota gacha, con el lomo de cascotes que castañetea; quieta, se ríe
			return {
				"idle": [2.6, Salon._par("oreja_*", Vector3(0, 0, 12), 0.4, 1) + [["cabeza", Vector3(-10, 0, 14), 0.0, 1], ["quijada", Vector3(-14, 0, 0), 0.0, 5], ["cascote_1", Vector3(6, 0, 6), 0.0, 5], ["cascote_3", Vector3(-6, 0, 6), 0.1, 5], ["cola", Vector3(0, 0, 16), 0.2, 2], ["cuello", Vector3(6, 0, 0), 0.0, 1]]],
				"walk": [0.96, _pasos(2, Vector3(26, 0, 0)) + Salon._canas(2, Vector3(-22, 0, 0)) + [["cuerpo", Vector3(3, 4, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2], ["cuello", Vector3(10, 0, 0), 0.2, 2], ["cabeza", Vector3(-8, 8, 0), 0.3, 1], ["cascote_0", Vector3(0, 0, 8), 0.0, 2], ["cascote_2", Vector3(0, 0, -8), 0.1, 2], ["cascote_4", Vector3(0, 0, 8), 0.2, 2], ["cola", Vector3(10, 0, 0), 0.0, 1]]],
				"run": [0.52, Salon._par("pata_*0", Vector3(46, 0, 0), 0.0, 1, 0.12) + Salon._par("pata_*1", Vector3(46, 0, 0), 0.45, 1, 0.12) + Salon._canas(2, Vector3(-36, 0, 0)) + [["cuerpo", Vector3(11, 0, 0), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.13, 0), 0.0, 1], ["cuello", Vector3(-14, 0, 0), 0.1, 1], ["quijada", Vector3(-20, 0, 0), 0.0, 2], ["cascote_1", Vector3(16, 0, 0), 0.2, 1], ["cascote_3", Vector3(16, 0, 0), 0.4, 1], ["cola", Vector3(40, 0, 0), 0.0, 1]]],
			}
		&"suricata_nivel": # va en dos patas, derecho como una vela, y corrige el nivel a cada paso
			return {
				"idle": [3.0, _onda("cola_%d", 3, Vector3(0, 10, 0), 0.1) + [["cabeza", Vector3(0, 50, 0), 0.0, 1], ["nivel", Vector3(0, 0, 4), 0.1, 1], ["burbuja", "p", Vector3(0.06, 0, 0), 0.35, 1], ["cuerpo", Vector3(0, 0, -3), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.5, 1]]],
				"walk": [0.66, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + _onda("cola_%d", 3, Vector3(8, 0, 0), 0.1) + Salon._par("brazo_*", Vector3(0, 0, 5), 0.1, 1) + [["cuerpo", Vector3(4, 0, 5), 0.0, 1], ["nivel", Vector3(0, 0, -9), 0.1, 1], ["burbuja", "p", Vector3(0.09, 0, 0), 0.3, 1], ["cabeza", Vector3(0, 0, -5), 0.0, 1]]],
				"run": [0.4, _pasos(1, Vector3(50, 0, 0)) + Salon._canas(1, Vector3(-44, 0, 0)) + _onda("cola_%d", 3, Vector3(14, 0, 0), 0.1) + [["cuerpo", Vector3(20, 0, 6), 0.0, 1], ["cabeza", Vector3(-16, 0, 0), 0.0, 1], ["nivel", Vector3(0, 0, -14), 0.1, 1], ["burbuja", "p", Vector3(0.12, 0, 0), 0.3, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2]]],
			}
		&"hormiguero_rodillo": # empuja el rodillo sin apuro, balanceando la trompa y la cola pesada
			return {
				"idle": [4.4, _onda("cola_%d", 4, Vector3(0, 8, 0), 0.1) + Salon._par("oreja_*", Vector3(0, 0, 20), 0.3, 3) + [["cuello", Vector3(6, 10, 0), 0.0, 1], ["trompa", Vector3(10, 0, 0), 0.2, 1], ["rodillo", Vector3(30, 0, 0), 0.0, 1], ["cuerpo", Vector3(2, 0, 0), 0.0, 1]]],
				"walk": [1.5, _pasos(2, Vector3(18, 0, 0)) + Salon._canas(2, Vector3(-14, 0, 0)) + _onda("cola_%d", 4, Vector3(4, 9, 0), 0.1) + [["rodillo", Vector3(130, 0, 0), 0.0, 1], ["cuerpo", Vector3(0, 3, 5), 0.0, 1], ["cuello", Vector3(0, -7, 0), 0.1, 1], ["crin", Vector3(0, 0, 6), 0.2, 1]]],
				"run": [0.8, _pasos(2, Vector3(30, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + _onda("cola_%d", 4, Vector3(10, 0, 0), 0.1) + [["rodillo", Vector3(170, 0, 0), 0.0, 1], ["cuerpo", Vector3(6, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["trompa", Vector3(8, 0, 0), 0.1, 2], ["crin", Vector3(0, 0, 12), 0.2, 2]]],
			}
		&"mecedora_dejada": # avanza hamacándose: cada vaivén la corre un poco para adelante
			return {
				"idle": [2.6, Salon._par("dedo_*1", Vector3(20, 0, 0), 0.0, 3) + [["cuerpo", Vector3(9, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0, -0.05), 0.25, 1], ["chal_caida", Vector3(-10, 0, 0), 0.1, 1], ["aguja_i", Vector3(0, 14, 0), 0.0, 3], ["aguja_d", Vector3(0, 14, 0), 0.1, 3], ["ovillo", Vector3(40, 0, 0), 0.0, 1]]],
				"walk": [0.9, Salon._par("apoyabrazo_*", Vector3(6, 0, 0), 0.2, 1) + [["cuerpo", Vector3(16, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, -0.1), 0.2, 1], ["chal_caida", Vector3(-20, 0, 0), 0.15, 1], ["aguja_i", Vector3(0, 20, 0), 0.0, 2], ["aguja_d", Vector3(0, 20, 0), 0.2, 2], ["tejido", Vector3(20, 0, 0), 0.2, 1]]],
				"run": [0.52, Salon._par("apoyabrazo_*", Vector3(12, 0, 0), 0.2, 1) + Salon._par("aguja_*", Vector3(0, 20, 0), 0.0, 2) + [["cuerpo", Vector3(26, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, -0.12), 0.2, 1], ["chal_caida", Vector3(-44, 0, 0), 0.15, 1], ["testera", Vector3(-8, 0, 0), 0.2, 1], ["tejido", Vector3(40, 0, 0), 0.2, 1]]],
			}
		&"fuente_cansada": # arrastra las tres patas de piedra; el agua se le vuelca de un plato al otro
			return {
				"idle": [3.4, Salon._par("parpado_*", Vector3(14, 0, 0), 0.4, 1) + Salon._par("brazo_*", Vector3(5, 0, 0), 0.2, 1) + [["columna", Vector3(2, 0, 2), 0.0, 1], ["cara", Vector3(6, 10, 0), 0.1, 1], ["agua_baja", Vector3(3, 0, 3), 0.2, 1], ["agua_alta", Vector3(-3, 0, 3), 0.3, 1], ["surtidor", "e", 0.4, 0.0, 2], ["chorro", "e", 0.3, 0.1, 2]]],
				"walk": [1.5, [["pata_0", Vector3(20, 0, 0), 0.0, 1], ["pata_1", Vector3(20, 0, 0), 0.33, 1], ["pata_2", Vector3(20, 0, 0), 0.66, 1], ["cuerpo", Vector3(3, 5, 4), 0.0, 2], ["columna", Vector3(-3, 0, -4), 0.1, 2], ["agua_baja", Vector3(5, 0, 5), 0.2, 2], ["agua_alta", Vector3(6, 0, -5), 0.3, 2], ["surtidor", "e", 0.5, 0.0, 3], ["brazo_i", Vector3(14, 0, 0), 0.0, 1], ["brazo_d", Vector3(14, 0, 0), 0.5, 1]]],
				"run": [0.8, Salon._par("brazo_*", Vector3(24, 0, 0), 0.0, 1) + [["pata_0", Vector3(32, 0, 0), 0.0, 1], ["pata_1", Vector3(32, 0, 0), 0.33, 1], ["pata_2", Vector3(32, 0, 0), 0.66, 1], ["cuerpo", Vector3(8, 8, 6), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 3], ["columna", Vector3(-6, 0, -7), 0.1, 2], ["agua_baja", Vector3(9, 0, 8), 0.2, 2], ["surtidor", "e", 0.8, 0.0, 3]]],
			}
		&"cardon_maceta": # el tacho anda a pasitos y el cactus se bambolea dos segundos después
			return {
				"idle": [3.8, Salon._par("codo_*", Vector3(0, 0, 5), 0.1, 1) + Salon._par("brazo_*", Vector3(0, 0, -5), 0.2, 1) + Salon._par("ceja_*", Vector3(0, 0, 8), 0.4, 2) + [["tallo", Vector3(0, 0, 3), 0.0, 1], ["flor", "e", 0.12, 0.3, 1], ["boca", Vector3(0, 0, 4), 0.5, 1]]],
				"walk": [0.9, _pasos(2, Vector3(30, 0, 0)) + Salon._par("codo_*", Vector3(0, 0, 8), 0.25, 1) + Salon._par("brazo_*", Vector3(0, 0, -10), 0.35, 1) + [["cuerpo", Vector3(0, 7, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["tallo", Vector3(4, 0, -9), 0.15, 1], ["flor", Vector3(0, 0, 14), 0.3, 1]]],
				"run": [0.5, _pasos(2, Vector3(46, 0, 0)) + Salon._par("codo_*", Vector3(20, 0, 12), 0.25, 1) + Salon._par("brazo_*", Vector3(-16, 0, -12), 0.35, 1) + [["cuerpo", Vector3(8, 10, 7), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["tallo", Vector3(-14, 0, -10), 0.15, 1], ["flor", Vector3(-20, 0, 0), 0.3, 1]]],
			}
		&"termita_viga": # vuela torcida: el peso de la viga la baja de la cola y ella la levanta a aletazos
			return {
				"idle": [1.8, Salon._par("ala_*", Vector3(0, 0, 34), 0.0, 9) + Salon._par("alita_*", Vector3(0, 0, 30), 0.1, 9) + Salon._par("mandibula_*", Vector3(0, 16, 0), 0.0, 2) + Salon._par("antena_*", Vector3(14, 0, 0), 0.0, 3) + _onda("abdomen_%d", 3, Vector3(6, 0, 0), 0.1) + Salon._fila("pata_*", 3, Vector3(0, 0, 10), 0.1) + [["cuerpo", Vector3(-7, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.2, 1]]],
				"walk": [1.1, Salon._par("ala_*", Vector3(0, 0, 40), 0.0, 7) + Salon._par("alita_*", Vector3(0, 0, 34), 0.1, 7) + _onda("abdomen_%d", 3, Vector3(9, 0, 0), 0.1) + Salon._fila("pata_*", 3, Vector3(10, 0, 8), 0.1) + [["cuerpo", Vector3(-9, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0.08, 0.14, 0), 0.2, 1], ["cabeza", Vector3(0, 14, 0), 0.3, 1]]],
				"run": [0.6, Salon._par("ala_*", Vector3(0, 0, 46), 0.0, 5) + Salon._par("alita_*", Vector3(0, 0, 40), 0.1, 5) + _onda("abdomen_%d", 3, Vector3(12, 0, 0), 0.1) + Salon._fila("pata_*", 3, Vector3(24, 0, 0), 0.1) + Salon._par("mandibula_*", Vector3(0, 24, 0), 0.0, 2) + [["cuerpo", Vector3(8, 0, 8), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.18, 0), 0.2, 1]]],
			}
	return {}

## En segundos reales: el golpe cae justo cuando se llena la marca (0,5 s el de cerca y 1 s el de las marcas que caminan).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"jerbo_balde": # gira en el aire, y la plomada de la cola pasa después que él
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(14, -40, 0), "p:cuerpo": Vector3(0, -0.14, 0), "pata_*0": Vector3(20, 0, 0), "cana_*0": Vector3(-24, 0, 0), "cola_0": Vector3(0, -30, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-8, 150, 0), "p:cuerpo": Vector3(0, 0.42, 0), "pata_*0": Vector3(-30, 0, 0), "cola_0": Vector3(-20, 40, 0), "cola_1": Vector3(0, 34, 0), "cola_2": Vector3(0, 30, 0)})], [0.66, Salon._am({"cuerpo": Vector3(0, 290, 0), "p:cuerpo": Vector3(0, 0.3, 0), "cola_0": Vector3(-20, 50, 0), "cola_1": Vector3(0, 40, 0), "cola_2": Vector3(0, 30, 0), "oreja_*": Vector3(0, 0, 40)})], [0.85, Salon._am({"cuerpo": Vector3(8, 360, 0), "p:cuerpo": Vector3(0, -0.1, 0), "cana_*0": Vector3(-20, 0, 0), "cola_0": Vector3(0, 10, 0)})], [1.55, {"cuerpo": Vector3(0, 360, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.2 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(30, 0, 0), "balde": Vector3(20, 0, 0), "oreja_*": Vector3(-30, 0, 0)})], [0.7, Salon._am({"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.16, 0), "cana_*0": Vector3(-26, 0, 0), "balde": Vector3(-10, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(46, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0), "balde": Vector3(40, 0, 0), "agua": Vector3(30, 0, 0), "pata_*0": Vector3(40, 0, 0)})], [1.5, Salon._am({"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.12, 0), "cana_*0": Vector3(-20, 0, 0), "e:agua": Vector3(0.05, 0.05, 0.05), "cabeza": Vector3(-20, 0, 0)})], [1.9, Salon._am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0), "pata_*0": Vector3(36, 0, 0), "e:agua": Vector3(0.05, 0.05, 0.05)})], [2.4, {"p:cuerpo": Vector3(0, -0.08, 0), "cabeza": Vector3(20, 30, 0), "e:agua": Vector3(0.4, 0.4, 0.4)}], [3.2 , {}]]]
		&"dromedario_azotea": # baja el cuello como una grúa y lo sube con un cabezazo
			o["attack_a"] = [2.0 , [[0.0, {}], [0.28, {"cuello_a": Vector3(24, 20, 0), "cuello_b": Vector3(-30, 10, 0), "cuerpo": Vector3(-3, 0, 0)}], [0.5, {"cuello_a": Vector3(-26, -14, 0), "cuello_b": Vector3(-50, -10, 0), "cabeza": Vector3(40, 0, 0), "cuerpo": Vector3(4, 0, 0), "labio": Vector3(30, 0, 0)}], [0.74, {"cuello_a": Vector3(-26, 16, 0), "cuello_b": Vector3(-46, 14, 0), "cabeza": Vector3(40, 0, 0), "cuerpo": Vector3(4, 0, 3)}], [0.98, Salon._am({"cuello_a": Vector3(20, 0, 0), "cuello_b": Vector3(10, 0, 0), "cabeza": Vector3(-30, 0, 0), "cuerpo": Vector3(-6, 0, 0), "pata_*0": Vector3(-10, 0, 0), "casita": Vector3(4, 0, 0)})], [1.4, {"cuello_a": Vector3(6, 0, 0), "cuello_b": Vector3(-6, 0, 0)}], [2.0 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 0, 8), "casita": Vector3(0, 0, 6), "sabana": Vector3(30, 0, 0)}], [0.75, {"cuerpo": Vector3(0, 0, -8), "casita": Vector3(0, 0, -6), "camisa": Vector3(30, 0, 0), "cuello_b": Vector3(16, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(-12, 0, 0), "pata_*0": Vector3(30, 0, 0), "cana_*0": Vector3(-50, 0, 0), "cuello_a": Vector3(16, 0, 0), "azotea": Vector3(-10, 0, 0), "sabana": Vector3(80, 0, 0), "camisa": Vector3(80, 0, 0)})], [1.4, {"cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "azotea": Vector3(0, 0, 0), "cuello_a": Vector3(-14, 0, 0), "sabana": Vector3(-30, 0, 0)}], [1.9, Salon._am({"cuerpo": Vector3(-9, 0, 0), "pata_*0": Vector3(24, 0, 0), "cana_*0": Vector3(-40, 0, 0), "azotea": Vector3(-10, 0, 0), "camisa": Vector3(70, 0, 0)})], [2.3, {"cuerpo": Vector3(5, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "azotea": Vector3(0, 0, 0), "cuello_b": Vector3(14, 0, 0)}], [3.0, {"cuello_a": Vector3(6, 20, 0), "labio": Vector3(24, 0, 0)}], [3.7 , {}]]]
		&"fenec_teja": # caza como en la arena: salta para arriba y cae de hocico, y después tira tierra
			o["attack_a"] = [1.7 , [[0.0, {}], [0.22, Salon._am({"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0.08), "cana_*0": Vector3(-20, 0, 0), "cana_*1": Vector3(20, 0, 0)})], [0.4, Salon._am({"cuerpo": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, 0.6, -0.2), "pata_*0": Vector3(50, 0, 0), "pata_*1": Vector3(-30, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(52, 0, 0), "p:cuerpo": Vector3(0, 0.26, -0.5), "pata_*0": Vector3(40, 0, 0), "pata_*1": Vector3(-50, 0, 0), "oreja_*": Vector3(-30, 0, 0), "cola_0": Vector3(40, 0, 0)})], [0.72, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(-20, 0, 0)}], [0.86, {"cuerpo": Vector3(20, 0, 0), "pata_i0": Vector3(-30, 0, 0), "pata_d0": Vector3(50, 0, 0)}], [1.0, {"cuerpo": Vector3(20, 0, 0), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(-30, 0, 0)}], [1.3, {"cuerpo": Vector3(-6, 20, 0), "teja_4": Vector3(-30, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(0, 0, 10), "oreja_*": Vector3(0, 30, 0)})], [0.6, {"cuerpo": Vector3(0, 0, -14), "teja_1": Vector3(-30, 0, 0), "teja_4": Vector3(-30, 0, 0)}], [0.8, {"cuerpo": Vector3(0, 0, 14), "teja_7": Vector3(-40, 0, 0), "teja_10": Vector3(-40, 0, 0), "teja_1": Vector3(-40, 0, 0)}], [1.0, {"cuerpo": Vector3(-10, 0, -16), "teja_3": Vector3(-80, 0, 0), "teja_4": Vector3(-80, 0, 0), "teja_5": Vector3(-80, 0, 0), "cola_0": Vector3(-40, 0, 0)}], [1.5, {"cuerpo": Vector3(0, 0, 14), "teja_6": Vector3(-80, 0, 0), "teja_7": Vector3(-80, 0, 0), "teja_8": Vector3(-80, 0, 0)}], [2.0, {"cuerpo": Vector3(0, 0, -14), "teja_9": Vector3(-80, 0, 0), "teja_10": Vector3(-80, 0, 0), "teja_11": Vector3(-80, 0, 0)}], [2.6, Salon._am({"cuerpo": Vector3(6, 0, 0), "cabeza": Vector3(-20, 0, 0), "oreja_*": Vector3(0, 0, 20)})], [3.3 , {}]]]
		&"hornero_nido": # pega con la pella de barro en el pico, y la vuelve a pegar para que agarre
			o["attack_a"] = [1.8 , [[0.0, {}], [0.26, Salon._am({"cabeza": Vector3(-34, 0, 0), "cuerpo": Vector3(-12, 0, 0), "ala_*": Vector3(0, 0, 20)})], [0.5, Salon._am({"cabeza": Vector3(44, 0, 0), "cuerpo": Vector3(26, 0, 0), "p:cabeza": Vector3(0, -0.04, -0.12), "ala_*": Vector3(0, 0, 50)})], [0.7, {"cabeza": Vector3(6, 24, 0), "cuerpo": Vector3(10, 0, 0), "mandibula": Vector3(-20, 0, 0)}], [0.9, {"cabeza": Vector3(44, -26, 0), "cuerpo": Vector3(26, -8, 0), "p:cabeza": Vector3(0, -0.04, -0.12), "e:pella": Vector3(1.5, 0.5, 1.5)}], [1.12, {"cabeza": Vector3(20, 20, 0), "cuerpo": Vector3(14, 0, 0)}], [1.3, {"cabeza": Vector3(40, 26, 0), "cuerpo": Vector3(22, 8, 0), "e:pella": Vector3(0.4, 0.4, 0.4)}], [1.8 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"cuerpo": Vector3(-10, 0, 0), "nido": Vector3(-10, 0, 0), "e:brasa": Vector3(1.6, 1.6, 1.6), "cabeza": Vector3(0, 60, 0)}], [0.75, Salon._am({"cuerpo": Vector3(-4, 0, 0), "nido": Vector3(10, 0, 0), "e:brasa": Vector3(2, 2, 2), "e:humito": Vector3(1.6, 1.6, 1.6), "ala_*": Vector3(0, 0, 40)})], [1.0, Salon._am({"cuerpo": Vector3(26, 0, 0), "nido": Vector3(26, 0, 0), "e:brasa": Vector3(2.6, 2.6, 2.6), "ala_*": Vector3(0, 0, 90), "cabeza": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0)})], [1.5, Salon._am({"cuerpo": Vector3(20, 20, 0), "nido": Vector3(20, 0, 0), "ala_*": Vector3(0, 0, 60), "e:brasa": Vector3(2, 2, 2)})], [2.0, Salon._am({"cuerpo": Vector3(20, -20, 0), "nido": Vector3(20, 0, 0), "ala_*": Vector3(0, 0, 90), "e:brasa": Vector3(2.4, 2.4, 2.4)})], [2.6, {"cuerpo": Vector3(0, 0, 0), "nido": Vector3(0, 0, 0), "cabeza": Vector3(10, 0, 0), "e:humito": Vector3(2, 2, 2), "e:brasa": Vector3(0.6, 0.6, 0.6)}], [3.5 , {}]]]
		&"lombriz_desague": # traga aire por el caño y suelta el tapón de golpe
			o["attack_a"] = [1.8 , [[0.0, {}], [0.3, {"cuerpo": Vector3(-24, 0, 0), "tramo_0": Vector3(20, 0, 0), "boca": Vector3(-14, 0, 0), "e:labio": Vector3(0.8, 0.8, 0.8), "e:garganta": Vector3(0.6, 0.6, 1)}], [0.5, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.2), "tramo_0": Vector3(-24, 0, 0), "e:labio": Vector3(1.2, 1.2, 1.2), "e:chorro": Vector3(2.4, 2.4, 2.4)}], [0.7, {"cuerpo": Vector3(20, 24, 0), "tramo_0": Vector3(-16, -14, 0), "e:chorro": Vector3(2.6, 2, 2.6)}], [0.92, {"cuerpo": Vector3(34, -20, 0), "tramo_0": Vector3(-28, 12, 0), "e:labio": Vector3(1.3, 1.3, 1.3)}], [1.3, {"cuerpo": Vector3(-8, 0, 0), "e:chorro": Vector3(0.3, 0.3, 0.3)}], [1.8 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.4, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "tramo_0": Vector3(-16, 0, 0)}], [0.7, {"cuerpo": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.1), "tramo_1": Vector3(20, 0, 0), "tramo_2": Vector3(-14, 0, 0)}], [1.0, {"cuerpo": Vector3(64, 0, 0), "p:cuerpo": Vector3(0, -0.3, -0.2), "tramo_0": Vector3(-30, 0, 0), "tramo_2": Vector3(30, 0, 0), "tramo_3": Vector3(-20, 0, 0), "boca": Vector3(20, 0, 0)}], [1.5, {"cuerpo": Vector3(60, 0, 14), "p:cuerpo": Vector3(0, -0.3, -0.2), "tramo_0": Vector3(-30, 0, 0), "tramo_3": Vector3(30, 0, 0), "tramo_4": Vector3(-20, 0, 0)}], [2.0, {"cuerpo": Vector3(60, 0, -14), "p:cuerpo": Vector3(0, -0.3, -0.2), "tramo_0": Vector3(-30, 0, 0), "tramo_4": Vector3(30, 0, 0), "tramo_5": Vector3(-20, 0, 0)}], [2.5, {"cuerpo": Vector3(-20, 0, 0), "tramo_0": Vector3(14, 0, 0), "e:chorro": Vector3(3, 3, 3), "boca": Vector3(-20, 0, 0)}], [3.0, {"cuerpo": Vector3(0, 30, 0), "e:chorro": Vector3(0.4, 0.4, 0.4)}], [3.6 , {}]]]
		&"saltamontes_escuadra": # cierra las dos tibias como un compás
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(-16, 0, 0), "muslo_*": Vector3(-14, 0, 0), "mano_*0": Vector3(30, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.3), "mano_*0": Vector3(60, 0, -40), "codo_*0": Vector3(-40, 0, 20), "mandibula_*": Vector3(0, 0, 26)})], [0.72, {"cuerpo": Vector3(10, -24, 0), "p:cuerpo": Vector3(0, 0.1, -0.3), "mano_i0": Vector3(80, 0, 30), "codo_i0": Vector3(-20, 0, 0), "mano_d0": Vector3(20, 0, -40)}], [0.96, {"cuerpo": Vector3(10, 24, 0), "p:cuerpo": Vector3(0, 0.1, -0.3), "mano_d0": Vector3(80, 0, -30), "codo_d0": Vector3(-20, 0, 0), "mano_i0": Vector3(20, 0, 40)}], [1.3, Salon._am({"cuerpo": Vector3(-4, 0, 0), "elitro_*": Vector3(0, 14, -20)})], [1.6 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(-10, 0, 0), "muslo_*": Vector3(-20, 0, 0), "tibia_*": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, -0.2, 0)})], [0.7, Salon._am({"cuerpo": Vector3(-20, 0, 0), "muslo_*": Vector3(-28, 0, 0), "tibia_*": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, -0.28, 0)})], [1.0, Salon._am({"cuerpo": Vector3(-30, 0, 0), "muslo_*": Vector3(60, 0, 0), "tibia_*": Vector3(-70, 0, 0), "p:cuerpo": Vector3(0, 1.3, 0), "elitro_*": Vector3(0, 60, -50)})], [1.5, Salon._am({"cuerpo": Vector3(0, 90, 0), "p:cuerpo": Vector3(0, 1.7, 0), "elitro_*": Vector3(0, 70, -20), "muslo_*": Vector3(30, 0, 0)})], [1.9, Salon._am({"cuerpo": Vector3(0, 180, 0), "p:cuerpo": Vector3(0, 1.5, 0), "elitro_*": Vector3(0, 60, -60)})], [2.3, Salon._am({"cuerpo": Vector3(20, 270, 0), "p:cuerpo": Vector3(0, 0.6, 0), "elitro_*": Vector3(0, 50, -20)})], [2.6, Salon._am({"cuerpo": Vector3(10, 360, 0), "p:cuerpo": Vector3(0, -0.24, 0), "muslo_*": Vector3(-26, 0, 0), "tibia_*": Vector3(30, 0, 0)})], [3.29, {"cuerpo": Vector3(0, 360, 0)}], [3.3 , {}]]]
		&"tero_estaca": # abre las alas y pega con los espolones, primero uno y después el otro
			o["attack_a"] = [1.5 , [[0.0, {}], [0.25, Salon._am({"cuerpo": Vector3(-20, 0, 0), "ala_*": Vector3(0, 0, 90), "copete": Vector3(30, 0, 0), "cabeza": Vector3(-10, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(10, 34, 0), "ala_d": Vector3(-60, 0, 60), "ala_i": Vector3(0, 0, -90), "p:cuerpo": Vector3(0, 0.1, -0.2), "pata_*0": Vector3(-10, 0, 0)})], [0.72, Salon._am({"cuerpo": Vector3(-6, 0, 0), "ala_*": Vector3(0, 0, 90), "p:cuerpo": Vector3(0, 0.16, -0.1)})], [0.9, {"cuerpo": Vector3(10, -34, 0), "ala_i": Vector3(-60, 0, -60), "ala_d": Vector3(0, 0, 90), "p:cuerpo": Vector3(0, 0.1, -0.2)}], [1.2, Salon._am({"cabeza": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, 20), "copete": Vector3(-20, 0, 0)})], [1.5 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.3, {"cuerpo": Vector3(34, 0, 0), "cabeza": Vector3(30, 0, 0)}], [0.5, Salon._am({"cuerpo": Vector3(-14, 0, 0), "cabeza": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 50), "copete": Vector3(40, 0, 0)})], [0.75, Salon._am({"cuerpo": Vector3(30, 0, 0), "cabeza": Vector3(40, 0, 0), "ala_*": Vector3(0, 0, 20)})], [1.0, Salon._am({"cuerpo": Vector3(46, 0, 0), "pata_*0": Vector3(-46, 0, 0), "cabeza": Vector3(44, 0, 0), "hilo": Vector3(-40, 0, 0), "ala_*": Vector3(0, 0, 70)})], [1.5, {"cuerpo": Vector3(-10, 50, 0), "ovillo": Vector3(180, 0, 0), "hilo": Vector3(-20, 0, 0), "copete": Vector3(30, 0, 0)}], [2.0, Salon._am({"cuerpo": Vector3(46, 0, 0), "pata_*0": Vector3(-46, 0, 0), "cabeza": Vector3(44, 0, 0), "ovillo": Vector3(360, 0, 0)})], [2.5, Salon._am({"cuerpo": Vector3(-20, 0, 0), "cabeza": Vector3(-40, 0, 0), "ala_*": Vector3(0, 0, 80)})], [3.3 , {}]]]
		&"muro_rezagado": # junta los dos puntales adelante y se deja caer de cara
			o["attack_a"] = [2.2 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(-10, 0, 0), "puntal_*": Vector3(-30, 0, -20)})], [0.5, Salon._am({"cuerpo": Vector3(8, 0, 0), "puntal_*": Vector3(70, 0, 26), "puno_*": Vector3(0, 0, 10)})], [0.75, Salon._am({"cuerpo": Vector3(-8, 0, 0), "puntal_*": Vector3(40, 0, -10), "ceja_*": Vector3(0, 0, -14)})], [1.0, Salon._am({"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.3), "puntal_*": Vector3(20, 0, -30), "pata_*0": Vector3(-24, 0, 0)})], [1.5, Salon._am({"cuerpo": Vector3(10, 0, 0), "puntal_*": Vector3(10, 0, -10)})], [2.2 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, Salon._am({"puntal_*": Vector3(0, 0, -60), "cuerpo": Vector3(0, 0, 4)})], [0.75, Salon._am({"puntal_*": Vector3(0, 0, -110), "cuerpo": Vector3(0, 0, -4), "ceja_*": Vector3(0, 0, -20)})], [1.0, Salon._am({"puntal_*": Vector3(0, 0, 20), "cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.12, 0), "almena_0": Vector3(0, 0, 14), "almena_3": Vector3(0, 0, -14)})], [1.4, Salon._am({"puntal_*": Vector3(60, 0, 0), "cuerpo": Vector3(6, 20, 0), "hilera_1": Vector3(0, 8, 0), "hilera_3": Vector3(0, -8, 0)})], [1.9, Salon._am({"puntal_*": Vector3(60, 0, 0), "cuerpo": Vector3(6, -20, 0), "hilera_2": Vector3(0, 8, 0), "hilera_4": Vector3(0, -8, 0)})], [2.5, Salon._am({"puntal_*": Vector3(0, 0, -50), "cuerpo": Vector3(-6, 0, 0), "porton": Vector3(0, 0, 20)})], [3.1, Salon._am({"puntal_*": Vector3(0, 0, 10), "cuerpo": Vector3(3, 0, 0)})], [3.8 , {}]]]
		&"capataz_primero": # un mazazo de arriba, y con el rebote uno de costado
			o["attack_a"] = [2.2 , [[0.0, {}], [0.3, {"torso": Vector3(-16, 20, 0), "brazo_d": Vector3(150, 0, 10), "antebrazo_d": Vector3(30, 0, 0), "maza": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [0.5, {"torso": Vector3(30, -10, 0), "brazo_d": Vector3(60, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "maza": Vector3(10, 0, 0), "pata_i0": Vector3(20, 0, 0)}], [0.8, {"torso": Vector3(6, 60, 0), "brazo_d": Vector3(70, 0, 60), "antebrazo_d": Vector3(-10, 0, 0), "maza": Vector3(0, 0, 0), "cuerpo": Vector3(0, 20, 0)}], [1.05, {"torso": Vector3(14, -70, 0), "brazo_d": Vector3(74, 0, 10), "antebrazo_d": Vector3(-20, 0, 0), "cuerpo": Vector3(0, -20, 0), "cabeza": Vector3(0, 40, 0), "brazo_i": Vector3(-30, 0, -20)}], [1.5, {"torso": Vector3(8, -30, 0), "brazo_d": Vector3(40, 0, 10)}], [2.2 , {}]]]
			o["attack_b"] = [4.0 , [[0.0, {}], [0.4, {"brazo_i": Vector3(130, 0, -20), "antebrazo_i": Vector3(10, 0, 0), "cabeza": Vector3(-20, 20, 0), "cordel": Vector3(-140, 0, 0)}], [0.75, {"brazo_i": Vector3(140, 0, -10), "torso": Vector3(-8, 10, 0), "cordel": Vector3(-150, 0, 0), "plomo": Vector3(0, 0, 20)}], [1.0, {"brazo_i": Vector3(70, 0, 0), "antebrazo_i": Vector3(-20, 0, 0), "torso": Vector3(12, 16, 0), "cordel": Vector3(-50, 0, 0), "quijada": Vector3(-24, 0, 0)}], [1.5, {"brazo_i": Vector3(74, 0, -40), "torso": Vector3(6, -30, 0), "cordel": Vector3(-60, 0, 0), "quijada": Vector3(-30, 0, 0), "cabeza": Vector3(0, -20, 0)}], [2.0, {"brazo_i": Vector3(74, 0, 30), "torso": Vector3(6, 30, 0), "cordel": Vector3(-60, 0, 0), "quijada": Vector3(-16, 0, 0)}], [2.6, {"brazo_d": Vector3(140, 0, 10), "torso": Vector3(-14, 0, 0), "maza": Vector3(-20, 0, 0)}], [3.0, {"brazo_d": Vector3(50, 0, 0), "torso": Vector3(28, 0, 0), "maza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0)}], [4.0 , {}]]]
		&"peon_arena": # clava la pala de punta y la levanta con todo lo que juntó
			o["attack_a"] = [1.8 , [[0.0, {}], [0.3, {"torso": Vector3(-10, 34, 0), "brazo_d": Vector3(20, 0, 20), "antebrazo_d": Vector3(60, 0, 0), "pala": Vector3(0, 0, 0), "brazo_i": Vector3(40, 0, 0)}], [0.5, {"torso": Vector3(30, -6, 0), "brazo_d": Vector3(66, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "pala": Vector3(14, 0, 0), "brazo_i": Vector3(70, 0, 20), "pata_i0": Vector3(30, 0, 0)}], [0.7, {"torso": Vector3(34, -6, 0), "brazo_d": Vector3(50, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "pala": Vector3(-16, 0, 0)}], [0.92, {"torso": Vector3(-14, 20, 0), "brazo_d": Vector3(110, 0, 10), "antebrazo_d": Vector3(20, 0, 0), "pala": Vector3(40, 0, 0), "e:montoncito": Vector3(2, 2, 2), "cabeza": Vector3(-20, 0, 0)}], [1.3, {"torso": Vector3(0, 0, 0), "brazo_d": Vector3(40, 0, 0), "e:montoncito": Vector3(0.2, 0.2, 0.2)}], [1.8 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.35, {"torso": Vector3(20, 40, 0), "brazo_d": Vector3(30, 0, 0), "pala": Vector3(20, 0, 0), "e:montoncito": Vector3(1.8, 1.8, 1.8)}], [0.7, {"torso": Vector3(0, 60, 0), "brazo_d": Vector3(70, 0, 30), "pala": Vector3(20, 0, 0), "e:montoncito": Vector3(2.2, 2.2, 2.2)}], [1.0, {"torso": Vector3(6, -50, 0), "brazo_d": Vector3(90, 0, 0), "pala": Vector3(30, 0, 0), "e:montoncito": Vector3(0.2, 0.2, 0.2), "cabeza": Vector3(0, 40, 0)}], [1.5, {"torso": Vector3(20, 40, 0), "brazo_d": Vector3(30, 0, 0), "pala": Vector3(20, 0, 0), "e:montoncito": Vector3(1.8, 1.8, 1.8)}], [1.9, {"torso": Vector3(6, -50, 0), "brazo_d": Vector3(90, 0, 0), "pala": Vector3(30, 0, 0), "e:montoncito": Vector3(0.2, 0.2, 0.2)}], [2.4, Salon._am({"torso": Vector3(26, 0, 0), "brazo_*": Vector3(20, 0, 0), "cabeza": Vector3(20, 0, 0), "e:chorrito": Vector3(1.6, 1.6, 1.6)})], [3.4 , {}]]]
		&"zaranda_hambrienta": # mastica: abre la tapa, cierra, y vuelve a cerrar con las piedras adentro
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"mandibula": Vector3(-34, 0, 0), "cuerpo": Vector3(-20, 0, 0), "lengua": Vector3(30, 0, 0), "pata_*0": Vector3(-10, 0, 0)})], [0.5, Salon._am({"mandibula": Vector3(26, 0, 0), "cuerpo": Vector3(18, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.3), "ceja_*": Vector3(0, 0, 14)})], [0.68, {"mandibula": Vector3(-30, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.24)}], [0.86, {"mandibula": Vector3(26, 0, 0), "cuerpo": Vector3(16, 0, 8), "p:cuerpo": Vector3(0, -0.06, -0.36), "piedra_1": Vector3(0, 90, 40), "piedra_3": Vector3(60, 0, 40)}], [1.06, {"mandibula": Vector3(20, 0, 0), "cuerpo": Vector3(14, 0, -10), "p:cuerpo": Vector3(0, -0.04, -0.3)}], [1.35, {"mandibula": Vector3(-10, 0, 0), "lengua": Vector3(-16, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, {"p:cuerpo": Vector3(0.1, 0, 0), "cuerpo": Vector3(0, 0, 6)}], [0.5, {"p:cuerpo": Vector3(-0.1, 0, 0), "cuerpo": Vector3(0, 0, -6)}], [0.7, {"p:cuerpo": Vector3(0.12, 0, 0), "cuerpo": Vector3(0, 0, 8), "e:arenilla": Vector3(1.4, 1.4, 1.4)}], [1.0, {"p:cuerpo": Vector3(-0.14, 0.06, 0), "cuerpo": Vector3(0, 0, -10), "e:arenilla": Vector3(2, 1.4, 2), "mandibula": Vector3(-20, 0, 0)}], [1.3, {"p:cuerpo": Vector3(0.14, 0.06, 0), "cuerpo": Vector3(0, 0, 10), "e:arenilla": Vector3(2, 1.4, 2)}], [1.6, {"p:cuerpo": Vector3(-0.14, 0.06, 0), "cuerpo": Vector3(0, 0, -10), "e:arenilla": Vector3(2.2, 1.4, 2.2)}], [1.9, {"p:cuerpo": Vector3(0.14, 0.06, 0), "cuerpo": Vector3(0, 0, 10), "e:arenilla": Vector3(2.2, 1.4, 2.2)}], [2.3, {"p:cuerpo": Vector3(0, 0.2, 0), "cuerpo": Vector3(-26, 0, 0), "mandibula": Vector3(-30, 0, 0), "malla": Vector3(-14, 0, 0)}], [2.7, {"p:cuerpo": Vector3(0, -0.08, 0), "cuerpo": Vector3(12, 0, 0), "mandibula": Vector3(20, 0, 0)}], [3.4 , {}]]]
		&"batea_revuelta": # tira la azada lejos y la trae arrastrando
			o["attack_a"] = [1.9 , [[0.0, {}], [0.28, {"cuello": Vector3(-16, 20, 0), "brazo_d": Vector3(110, 0, 20), "antebrazo_d": Vector3(30, 0, 0)}], [0.5, {"cuello": Vector3(26, -10, 0), "brazo_d": Vector3(50, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "azada": Vector3(20, 0, 0), "cabeza": Vector3(-16, 0, 0)}], [0.74, {"cuello": Vector3(20, -6, 0), "brazo_d": Vector3(20, 0, 0), "antebrazo_d": Vector3(20, 0, 0), "azada": Vector3(10, 0, 0)}], [1.0, {"cuello": Vector3(-14, 10, 0), "brazo_d": Vector3(-20, 0, 20), "antebrazo_d": Vector3(70, 0, 0), "brazo_i": Vector3(70, 0, 0), "antebrazo_i": Vector3(-20, 0, 0), "cabeza": Vector3(10, 0, 0)}], [1.4, {"brazo_i": Vector3(20, 0, 20), "cuello": Vector3(-4, 0, 0)}], [1.9 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.4, Salon._am({"cuello": Vector3(10, 0, 20), "cabeza": Vector3(0, 0, -20), "brazo_*": Vector3(30, 0, 30)})], [0.75, {"cuello": Vector3(10, 0, -20), "cabeza": Vector3(0, 0, 20), "e:lomo_a": Vector3(1.3, 1.6, 1.3)}], [1.0, Salon._am({"cuello": Vector3(-24, 0, 0), "brazo_*": Vector3(130, 0, 10), "e:boca": Vector3(1.6, 2, 1.4), "e:lomo_a": Vector3(0.6, 0.5, 0.6), "cuerpo": Vector3(-6, 0, 0)})], [1.5, Salon._am({"cuello": Vector3(30, 0, 0), "brazo_*": Vector3(30, 0, -10), "cuerpo": Vector3(6, 0, 0), "e:lomo_b": Vector3(1.6, 2, 1.6)})], [2.0, {"cuello": Vector3(-10, 30, 0), "brazo_i": Vector3(80, 0, -30), "e:boca": Vector3(1.4, 1.4, 1.2)}], [2.5, {"cuello": Vector3(-10, -30, 0), "brazo_d": Vector3(80, 0, 30), "e:lomo_a": Vector3(1.4, 1.8, 1.4)}], [3.0, Salon._am({"cuello": Vector3(16, 0, 0), "brazo_*": Vector3(10, 0, 0)})], [3.6 , {}]]]
		&"cal_viva": # cachetea con las dos manoplas y le salta un hervor en la cara
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"bracito_*": Vector3(20, 0, 70), "cuerpo": Vector3(-12, 0, 0), "e:cuerpo": Vector3(1.05, 0.95, 1.05)})], [0.5, Salon._am({"bracito_*": Vector3(50, 0, -34), "cuerpo": Vector3(12, 0, 0), "e:cuerpo": Vector3(0.96, 1.05, 0.96), "p:cuerpo": Vector3(0, 0, -0.2)})], [0.72, Salon._am({"bracito_*": Vector3(30, 0, 30), "cuerpo": Vector3(-10, 0, 0), "e:hervor_c": Vector3(1.8, 1.8, 1.8)})], [0.95, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.3), "e:hervor_c": Vector3(0.3, 0.3, 0.3), "e:grieta": Vector3(1.4, 3, 1), "e:boca": Vector3(1.6, 2, 1.4)}], [1.3, {"cuerpo": Vector3(-4, 0, 0), "e:cuerpo": Vector3(1.03, 0.97, 1.03)}], [1.7 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"e:cuerpo": Vector3(1.06, 0.9, 1.06), "e:hervor_a": Vector3(1.3, 1.3, 1.3)}], [0.7, {"e:cuerpo": Vector3(0.94, 1.1, 0.94), "e:hervor_b": Vector3(1.5, 1.6, 1.5), "cuerpo": Vector3(0, 0, 6)}], [1.0, Salon._am({"e:cuerpo": Vector3(1.12, 0.84, 1.12), "e:hervor_a": Vector3(0.4, 0.4, 0.4), "e:grieta": Vector3(1.6, 4, 1), "bracito_*": Vector3(0, 0, 90)})], [1.5, {"e:cuerpo": Vector3(0.94, 1.08, 0.94), "e:hervor_a": Vector3(1.5, 1.6, 1.5), "e:hervor_b": Vector3(0.4, 0.4, 0.4), "cuerpo": Vector3(0, 60, 0)}], [2.0, Salon._am({"e:cuerpo": Vector3(1.1, 0.86, 1.1), "e:hervor_b": Vector3(1.6, 1.6, 1.6), "e:hervor_c": Vector3(0.4, 0.4, 0.4), "cuerpo": Vector3(0, 120, 0), "bracito_*": Vector3(0, 0, 90)})], [2.6, {"e:cuerpo": Vector3(0.95, 1.06, 0.95), "e:hervor_c": Vector3(1.7, 1.7, 1.7), "cuerpo": Vector3(0, 60, 0)}], [3.1, {"e:cuerpo": Vector3(1.04, 0.95, 1.04)}], [3.5 , {}]]]
		&"hiena_escombro": # muerde, no suelta, y sacude para el lado que se te va el pie
			o["attack_a"] = [1.7 , [[0.0, {}], [0.26, {"cuello": Vector3(26, 0, 0), "quijada": Vector3(-30, 0, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.16)}], [0.5, Salon._am({"cuello": Vector3(-14, 0, 0), "quijada": Vector3(16, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.42), "pata_*0": Vector3(30, 0, 0)})], [0.68, {"cuello": Vector3(-10, 40, 0), "cabeza": Vector3(0, 20, 20), "quijada": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.36)}], [0.86, {"cuello": Vector3(-10, -44, 0), "cabeza": Vector3(0, -20, -20), "quijada": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.04, -0.36)}], [1.04, {"cuello": Vector3(-10, 40, 0), "cabeza": Vector3(0, 20, 20), "quijada": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [1.3, {"cuello": Vector3(10, 0, 0), "quijada": Vector3(-24, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.3, {"cabeza": Vector3(-30, 0, 0), "quijada": Vector3(-34, 0, 0), "cuello": Vector3(14, 0, 0)}], [0.5, {"cabeza": Vector3(-20, 0, 0), "quijada": Vector3(-6, 0, 0)}], [0.7, {"cabeza": Vector3(-34, 0, 0), "quijada": Vector3(-36, 0, 0), "cuello": Vector3(16, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.1), "cola": Vector3(40, 0, 0), "pata_*0": Vector3(30, 0, 0), "cana_*0": Vector3(-30, 0, 0)})], [1.4, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "cascote_0": Vector3(-60, 0, 0), "cascote_1": Vector3(-60, 0, 0)}], [1.8, Salon._am({"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0), "cascote_2": Vector3(-60, 0, 0), "pata_*0": Vector3(26, 0, 0), "cana_*0": Vector3(-26, 0, 0)})], [2.2, {"cuerpo": Vector3(18, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "cascote_3": Vector3(-60, 0, 0), "cascote_4": Vector3(-60, 0, 0)}], [2.7, {"cabeza": Vector3(-30, 0, 0), "quijada": Vector3(-34, 0, 0)}], [3.3 , {}]]]
		&"suricata_nivel": # pega con una punta de la regla y con la otra, como un remo
			o["attack_a"] = [1.5 , [[0.0, {}], [0.25, Salon._am({"nivel": Vector3(0, 40, 20), "cuerpo": Vector3(0, 30, 0), "brazo_*": Vector3(-10, 0, 0)})], [0.5, Salon._am({"nivel": Vector3(0, -50, -24), "cuerpo": Vector3(0, -34, -4), "p:burbuja": Vector3(-0.12, 0, 0), "brazo_*": Vector3(20, 0, 0)})], [0.74, Salon._am({"nivel": Vector3(0, 50, 24), "cuerpo": Vector3(0, 34, 4), "p:burbuja": Vector3(0.12, 0, 0), "brazo_*": Vector3(20, 0, 0)})], [0.95, Salon._am({"nivel": Vector3(60, 0, 0), "cuerpo": Vector3(18, 0, 0), "brazo_*": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)})], [1.2, {"nivel": Vector3(0, 0, 6)}], [1.5 , {}]]]
			o["attack_b"] = [3.2 , [[0.0, {}], [0.3, {"cuerpo": Vector3(-6, 0, 0), "nivel": Vector3(0, 0, 16), "cabeza": Vector3(0, 0, 10), "p:burbuja": Vector3(-0.1, 0, 0)}], [0.6, {"nivel": Vector3(0, 0, -12), "cabeza": Vector3(0, 0, -8), "p:burbuja": Vector3(0.1, 0, 0)}], [0.8, {"nivel": Vector3(0, 0, 6), "p:burbuja": Vector3(-0.05, 0, 0)}], [1.0, Salon._am({"nivel": Vector3(0, 0, 0), "brazo_*": Vector3(50, 0, 0), "cuerpo": Vector3(-14, 0, 0), "cabeza": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0)})], [1.5, Salon._am({"nivel": Vector3(0, 0, 30), "brazo_*": Vector3(50, 0, 0), "cuerpo": Vector3(0, 0, 14), "p:burbuja": Vector3(-0.13, 0, 0)})], [2.0, Salon._am({"nivel": Vector3(0, 0, -30), "brazo_*": Vector3(50, 0, 0), "cuerpo": Vector3(0, 0, -14), "p:burbuja": Vector3(0.13, 0, 0)})], [2.6, Salon._am({"nivel": Vector3(0, 0, 0), "cabeza": Vector3(20, 0, 0), "brazo_*": Vector3(10, 0, 0)})], [3.2 , {}]]]
		&"hormiguero_rodillo": # levanta el rodillo y lo deja caer; con el envión lo hace andar un metro más
			o["attack_a"] = [2.0 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(-16, 0, 0), "cuello": Vector3(30, 0, 0), "trompa": Vector3(24, 0, 0), "pata_*0": Vector3(16, 0, 0)})], [0.5, {"cuerpo": Vector3(8, 0, 0), "cuello": Vector3(-12, 0, 0), "trompa": Vector3(-8, 0, 0), "rodillo": Vector3(60, 0, 0)}], [0.72, Salon._am({"cuerpo": Vector3(4, 0, 0), "cuello": Vector3(-8, 0, 0), "rodillo": Vector3(160, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "pata_*1": Vector3(-20, 0, 0)})], [0.95, Salon._am({"cuerpo": Vector3(2, 0, 0), "cuello": Vector3(-6, 0, 0), "rodillo": Vector3(300, 0, 0), "p:cuerpo": Vector3(0, 0, -0.42), "pata_*1": Vector3(-28, 0, 0)})], [1.4, {"rodillo": Vector3(330, 0, 0), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.98, {"rodillo": Vector3(360, 0, 0)}], [2.0 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.1), "pata_*0": Vector3(50, 0, 10), "pata_*1": Vector3(34, 0, 0), "cola_0": Vector3(-30, 0, 0)})], [0.7, Salon._am({"cuerpo": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, 0.26, 0.16), "pata_*0": Vector3(70, 0, 50), "pata_*1": Vector3(50, 0, 0), "cola_0": Vector3(-40, 0, 0), "cuello": Vector3(30, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(8, 0, 0), "cuello": Vector3(-10, 0, 0), "pata_*0": Vector3(0, 0, 0), "rodillo": Vector3(90, 0, 0)})], [1.5, {"cuerpo": Vector3(4, 20, 0), "cuello": Vector3(0, 14, 0), "rodillo": Vector3(230, 0, 0), "cola_0": Vector3(0, -20, 0)}], [2.0, {"cuerpo": Vector3(4, -20, 0), "cuello": Vector3(0, -14, 0), "rodillo": Vector3(370, 0, 0), "cola_0": Vector3(0, 20, 0)}], [2.6, {"cuerpo": Vector3(4, 0, 0), "rodillo": Vector3(520, 0, 0), "trompa": Vector3(10, 0, 0)}], [3.2, {"cuello": Vector3(10, 0, 0), "rodillo": Vector3(640, 0, 0)}], [3.69, {"rodillo": Vector3(720, 0, 0)}], [3.7 , {}]]]
		&"mecedora_dejada": # se echa atrás hasta que casi se cae, y vuelve con los patines por delante
			o["attack_a"] = [1.7 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.1), "aguja_*": Vector3(30, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.18, -0.2), "chal_caida": Vector3(40, 0, 0), "mano_*": Vector3(30, 0, 0)})], [0.74, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.3), "aguja_*": Vector3(-40, 20, 0), "mano_*": Vector3(-30, 0, 0)})], [0.96, Salon._am({"cuerpo": Vector3(36, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.36), "aguja_*": Vector3(-10, -20, 0), "mano_*": Vector3(20, 0, 0), "e:mano_*": Vector3(1.3, 1.3, 1.3)})], [1.3, {"cuerpo": Vector3(-14, 0, 0), "chal_caida": Vector3(20, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.35, {"cuerpo": Vector3(16, 0, 0), "ovillo": Vector3(60, 0, 0)}], [0.7, {"cuerpo": Vector3(-20, 0, 0), "ovillo": Vector3(120, 0, 0), "p:ovillo": Vector3(0, 0.1, -0.1)}], [1.0, Salon._am({"cuerpo": Vector3(22, 0, 0), "p:ovillo": Vector3(0, 0.4, -0.9), "ovillo": Vector3(240, 0, 0), "mano_*": Vector3(-20, 0, 0)})], [1.4, {"cuerpo": Vector3(-16, 0, 0), "e:ovillo": Vector3(0.05, 0.05, 0.05), "aguja_i": Vector3(0, 30, 0), "aguja_d": Vector3(0, -30, 0)}], [1.8, {"cuerpo": Vector3(16, 0, 0), "e:ovillo": Vector3(0.05, 0.05, 0.05), "aguja_i": Vector3(0, -30, 0), "aguja_d": Vector3(0, 30, 0)}], [2.2, {"cuerpo": Vector3(-16, 0, 0), "e:ovillo": Vector3(0.05, 0.05, 0.05), "aguja_i": Vector3(0, 30, 0), "aguja_d": Vector3(0, -30, 0)}], [2.8, {"cuerpo": Vector3(8, 0, 0), "e:ovillo": Vector3(1.2, 1.2, 1.2)}], [3.4 , {}]]]
		&"fuente_cansada": # junta las manos en el plato y tira el agua, una vez y otra más corta
			o["attack_a"] = [1.9 , [[0.0, {}], [0.3, Salon._am({"brazo_*": Vector3(90, 0, -20), "antebrazo_*": Vector3(20, 0, 0), "cuerpo": Vector3(-6, 0, 0), "cara": Vector3(20, 0, 0)})], [0.5, Salon._am({"brazo_*": Vector3(60, 0, 20), "antebrazo_*": Vector3(-40, 0, 0), "cuerpo": Vector3(10, 0, 0), "agua_baja": Vector3(16, 0, 0), "cara": Vector3(-10, 0, 0), "e:chorro": Vector3(2, 2, 2)})], [0.74, Salon._am({"brazo_*": Vector3(90, 0, -20), "antebrazo_*": Vector3(20, 0, 0), "cuerpo": Vector3(-4, 0, 0), "agua_baja": Vector3(-8, 0, 0)})], [0.96, Salon._am({"brazo_*": Vector3(60, 0, 20), "antebrazo_*": Vector3(-40, 0, 0), "cuerpo": Vector3(9, 0, 0), "agua_baja": Vector3(12, 0, 0), "e:chorro": Vector3(1.6, 1.6, 1.6)})], [1.4, Salon._am({"cara": Vector3(20, 0, 0), "brazo_*": Vector3(10, 0, 0)})], [1.9 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(0, 0, 3), "e:surtidor": Vector3(0.3, 0.2, 0.3), "parpado_*": Vector3(30, 0, 0)})], [0.75, {"cuerpo": Vector3(0, 0, -3), "e:surtidor": Vector3(0.2, 0.1, 0.2), "e:chorro": Vector3(0.1, 0.1, 0.1), "columna": Vector3(6, 0, 0)}], [1.0, Salon._am({"columna": Vector3(-10, 0, 0), "e:surtidor": Vector3(2.4, 3.4, 2.4), "brazo_*": Vector3(0, 0, 80), "parpado_*": Vector3(-20, 0, 0)})], [1.5, Salon._am({"columna": Vector3(0, 120, 0), "e:surtidor": Vector3(2, 2.8, 2), "brazo_*": Vector3(0, 0, 90), "agua_alta": Vector3(0, 0, 10)})], [2.0, Salon._am({"columna": Vector3(0, 240, 0), "e:surtidor": Vector3(2.2, 3, 2.2), "brazo_*": Vector3(0, 0, 80), "agua_alta": Vector3(0, 0, -10)})], [2.6, Salon._am({"columna": Vector3(0, 360, 0), "e:surtidor": Vector3(1.2, 1, 1.2), "brazo_*": Vector3(0, 0, 30)})], [3.69, {"columna": Vector3(0, 360, 0)}], [3.7 , {}]]]
		&"cardon_maceta": # abraza con las dos ramas y pincha al soltar
			o["attack_a"] = [1.8 , [[0.0, {}], [0.3, Salon._am({"codo_*": Vector3(0, -40, 20), "brazo_*": Vector3(0, 0, 30), "tallo": Vector3(-10, 0, 0), "cuerpo": Vector3(-6, 0, 0)})], [0.5, Salon._am({"codo_*": Vector3(0, 74, 0), "brazo_*": Vector3(-50, 0, 0), "tallo": Vector3(16, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "boca": Vector3(0, 0, 20)})], [0.74, Salon._am({"codo_*": Vector3(0, 80, -10), "brazo_*": Vector3(-60, 0, -20), "tallo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.24), "e:puno_*": Vector3(1.2, 1.2, 1.2)})], [0.96, Salon._am({"codo_*": Vector3(0, -20, 30), "brazo_*": Vector3(0, 0, 40), "tallo": Vector3(-14, 0, 0), "e:puno_*": Vector3(1.4, 1.4, 1.4), "flor": Vector3(0, 0, 40)})], [1.35, {"tallo": Vector3(4, 0, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"tallo": Vector3(0, 0, 10), "cuerpo": Vector3(0, 0, -4), "e:flor": Vector3(1.3, 1.3, 1.3)}], [0.7, {"tallo": Vector3(0, 0, -10), "cuerpo": Vector3(0, 0, 4), "e:flor": Vector3(1.6, 1.6, 1.6)}], [1.0, Salon._am({"tallo": Vector3(-12, 0, 0), "codo_*": Vector3(0, 0, 40), "brazo_*": Vector3(0, 0, 50), "e:flor": Vector3(2.2, 2.2, 2.2), "p:cuerpo": Vector3(0, -0.04, 0)})], [1.5, Salon._am({"cuerpo": Vector3(0, 120, 0), "codo_*": Vector3(0, 0, 50), "brazo_*": Vector3(0, 0, 60), "e:petalo": Vector3(2, 2, 2)})], [2.0, Salon._am({"cuerpo": Vector3(0, 240, 0), "codo_*": Vector3(0, 0, 50), "brazo_*": Vector3(0, 0, 60)})], [2.5, Salon._am({"cuerpo": Vector3(0, 360, 0), "codo_*": Vector3(0, 0, 10), "brazo_*": Vector3(0, 0, 10), "tallo": Vector3(10, 0, 0)})], [3.1, {"cuerpo": Vector3(0, 360, 0), "tallo": Vector3(-6, 0, 0)}], [3.49, {"cuerpo": Vector3(0, 360, 0)}], [3.5 , {}]]]
		&"termita_viga": # embiste de punta, como un ariete, y muerde lo que quedó del otro lado
			o["attack_a"] = [1.6 , [[0.0, {}], [0.26, Salon._am({"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.4), "ala_*": Vector3(0, 0, 60), "mandibula_*": Vector3(0, -30, 0)})], [0.4, Salon._am({"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, -0.2, 0), "ala_*": Vector3(0, 0, -20), "mandibula_*": Vector3(0, -30, 0)})], [0.5, Salon._am({"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.6, -0.7), "ala_*": Vector3(0, 0, 60)})], [0.7, Salon._am({"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.6, -0.6), "mandibula_*": Vector3(0, 30, 0), "ala_*": Vector3(0, 0, -20)})], [0.9, Salon._am({"cuerpo": Vector3(6, 30, 0), "p:cuerpo": Vector3(0, -0.4, -0.4), "mandibula_*": Vector3(0, -20, 0), "ala_*": Vector3(0, 0, 60)})], [1.2, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.1), "ala_*": Vector3(0, 0, -20)})], [1.6 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "cuerpo": Vector3(-10, 0, 0), "ala_*": Vector3(0, 0, 60)})], [0.55, Salon._am({"p:cuerpo": Vector3(0, 0.7, 0), "cuerpo": Vector3(-20, 0, 0), "ala_*": Vector3(0, 0, -20)})], [0.8, Salon._am({"p:cuerpo": Vector3(0, 1.0, 0), "cuerpo": Vector3(-60, 0, 0), "ala_*": Vector3(0, 0, 60)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, 1.1, 0), "cuerpo": Vector3(-90, 0, 0), "ala_*": Vector3(0, 0, -20), "abdomen_0": Vector3(-20, 0, 0)})], [1.5, Salon._am({"p:cuerpo": Vector3(0, -0.35, 0), "cuerpo": Vector3(-90, 0, 0), "ala_*": Vector3(0, 0, 70), "alita_*": Vector3(0, 0, 60)})], [1.8, Salon._am({"p:cuerpo": Vector3(0, 0.7, 0), "cuerpo": Vector3(-90, 60, 0), "ala_*": Vector3(0, 0, -20)})], [2.1, Salon._am({"p:cuerpo": Vector3(0, -0.35, 0), "cuerpo": Vector3(-90, 120, 0), "ala_*": Vector3(0, 0, 70)})], [2.5, Salon._am({"p:cuerpo": Vector3(0, 0.5, 0), "cuerpo": Vector3(-40, 180, 0), "ala_*": Vector3(0, 0, -20)})], [2.9, Salon._am({"p:cuerpo": Vector3(0, 0.2, 0), "cuerpo": Vector3(0, 300, 0), "ala_*": Vector3(0, 0, 60)})], [3.39, {"cuerpo": Vector3(0, 360, 0)}], [3.4 , {}]]]
	return _comunes(o, "cuerpo", cae, echa)

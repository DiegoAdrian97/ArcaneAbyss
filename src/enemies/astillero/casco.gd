extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Astillero Inverso (Dimensión del Vacío): lo que quedó de los barcos que se botaron para arriba.
## Aparejo, lastre y tripulación que siguieron trabajando sin barco: madera morada, brea, alga y bronce de puerto.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"viga": ["madera_viga", "582c49", 0.85, 2.0, 1.0, 0.0], "tabla": ["madera_tabla", "7a4a60", 0.8, 2.0, 1.0, 0.0],
	"tabla_vieja": ["madera_tabla", "a08a92", 0.95, 2.2, 1.0, 0.0], "tabla_roja": ["madera_tabla", "8c2f3c", 0.75, 2.0, 1.0, 0.0],
	"caoba": ["madera_tabla", "4a1f22", 0.35, 1.8, 1.0, 0.0], "astilla": ["madera_viga", "c79a78", 0.95, 2.6, 1.0, 0.0],
	"brea": ["obsidiana", "271639", 0.3, 2.0, 1.0, 0.1], "bronce": ["bronce", "ffbc72", 0.3, 1.8, 1.0, 0.9],
	"laton": ["bronce", "e8c868", 0.2, 1.8, 1.0, 0.95], "verdin": ["bronce", "4f9a86", 0.7, 2.2, 1.0, 0.4],
	"cobre": ["bronce", "c8704a", 0.3, 1.6, 1.0, 0.9], "hierro": ["hierro", "3a3a4a", 0.5, 2.8, 1.0, 0.8],
	"acero": ["hierro", "aab4c4", 0.22, 2.8, 1.0, 0.95], "oxido": ["hierro", "8a4a34", 0.85, 2.6, 1.0, 0.4],
	"plomo": ["hierro", "6a6c7c", 0.7, 2.0, 1.0, 0.5], "cabo": ["paja", "c4a878", 0.9, 4.0, 1.0, 0.0],
	"cabo_negro": ["paja", "4a3a48", 0.9, 4.0, 1.0, 0.0], "vela": ["tela", "ece2ff", 0.92, 2.0, 1.0, 0.0],
	"vela_sucia": ["tela", "a99ab8", 0.95, 2.4, 1.0, 0.0], "vela_roja": ["tela", "a03048", 0.92, 2.2, 1.0, 0.0],
	"vela_ocre": ["tela", "c08a48", 0.92, 2.2, 1.0, 0.0], "marino": ["tela", "26305c", 0.85, 2.4, 1.0, 0.0],
	"calzon": ["tela", "d8d0dc", 0.9, 2.4, 1.0, 0.0], "luto": ["tela", "1c1626", 0.95, 2.4, 0.86, 0.0],
	"velo": ["tela", "3a2c4c", 0.95, 2.0, 0.55, 0.0], "forro": ["tela", "0e0b16", 1.0, 2.0, 1.0, 0.0],
	"arpillera": ["tela", "9c8468", 0.98, 3.4, 1.0, 0.0], "lona": ["cuero", "b8925c", 0.8, 2.2, 1.0, 0.0],
	"cuero": ["cuero", "5c3430", 0.6, 2.6, 1.0, 0.0], "goma": ["cuero", "26222e", 0.5, 2.6, 1.0, 0.0],
	"alga": ["cuero", "176370", 0.6, 2.6, 1.0, 0.0], "alga_clara": ["corteza", "4a9a80", 0.7, 2.6, 1.0, 0.0],
	"hueso": ["hueso", "f6ddac", 0.6, 2.4, 1.0, 0.0], "hueso_viejo": ["hueso", "b9a48c", 0.8, 2.4, 1.0, 0.0],
	"diente": ["colmillo", "f2e8d0", 0.35, 3.0, 1.0, 0.0], "sal": ["nieve", "f2eef6", 0.8, 2.4, 1.0, 0.0],
	"percebe": ["piedra_rustica", "c8bcc8", 0.9, 3.4, 1.0, 0.0], "gusano": ["piel_bicho", "e2c8c8", 0.3, 2.2, 1.0, 0.0],
	"gusano_rosa": ["piel_bicho", "c08a9c", 0.35, 2.4, 1.0, 0.0], "pez": ["piel_bicho", "2c3a5c", 0.25, 2.4, 1.0, 0.1],
	"pez_panza": ["piel_bicho", "8a90a8", 0.35, 2.4, 1.0, 0.0], "lengua": ["piel_bicho", "a03c5c", 0.3, 2.4, 1.0, 0.0],
	"aleta": ["membrana", "4a6a90", 0.5, 2.0, 0.8, 0.0], "pluma": ["plumas", "d8d4e0", 0.8, 2.4, 1.0, 0.0],
	"papel": ["cera", "f0e2bc", 0.85, 1.6, 1.0, 0.0], "vidrio": ["cristal", "c8f0f0", 0.05, 1.6, 0.4, 0.0],
	"agua": ["hielo", "3a90b0", 0.05, 1.6, 0.6, 0.0],
}
## clave -> [color, energía]
const LUCES := {"norte": ["64fff4", 4.0], "sur": ["ef6bff", 3.6], "ojo": ["ffe6a0", 4.0], "ojo_rojo": ["ff5a50", 3.6],
	"llama": ["ffb050", 3.6], "polvillo": ["c8ffe8", 1.8], "corona": ["f0d8ff", 4.5]}
const POR_AIRE: Array[StringName] = [&"boya_funebre", &"cometa_jarcia", &"farol_abismal", &"gaviota_clavos", &"raya_bodega", &"vigia_inverso"]
const RASTREROS: Array[StringName] = [&"cabrestante_viudo", &"cajon_naufrago", &"carena_hueso", &"grillete_gemelo", &"proa_huerfana",
	&"sierra_sorda", &"teredo_lunar"]

static var _varadero: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _varadero.has(especie):
		_varadero[especie] = _botar(especie)
	return _varadero[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "astillero_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"aguja_boreal": _aguja(l)
		&"almirante_hueco": _almirante(l)
		&"ancla_hambre": _ancla(l)
		&"boya_funebre": _boya(l)
		&"buzo_seco": _buzo(l)
		&"cabrestante_viudo": _cabrestante(l)
		&"cajon_naufrago": _cajon(l)
		&"carena_hueso": _carena(l)
		&"cometa_jarcia": _cometa(l)
		&"farol_abismal": _farol(l)
		&"gaviota_clavos": _gaviota(l)
		&"grillete_gemelo": _grillete(l)
		&"proa_huerfana": _proa(l)
		&"raya_bodega": _raya(l)
		&"rosa_hendida": _rosa(l)
		&"sierra_sorda": _sierra(l)
		&"teredo_lunar": _teredo(l)
		&"timon_suelto": _timon(l)
		&"vela_despierta": _vela(l)
		&"vigia_inverso": _vigia(l)

static func _botar(id: StringName) -> Array:
	var l: Array = []
	_tallar(id, l)
	return l


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## La bitácora de un barco que ya no tiene rumbo. Camina en tres puntas de compás y la aguja apunta adonde alguien no volvió.
static func _aguja(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.27, 0), NULO, "cono", [0.2, 0.33, 0.5, 8], "caoba")
	for k in 2:
		_q(l, "zuncho_%d" % k, "cuerpo", Vector3(0, -0.16 + 0.32 * k, 0), NULO, "toro", [0.2 + 0.08 * k, 0.27 + 0.08 * k], "laton")
	_q(l, "ventana", "cuerpo", Vector3(0, 0.02, -0.27), Vector3(90, 0, 0), "toro", [0.09, 0.13], "laton")
	_q(l, "hondo", "ventana", NULO, NULO, "cono", [0.1, 0.1, 0.04, 14], "forro")
	_q(l, "ojo", "ventana", Vector3(0, -0.02, 0), NULO, "esfera", [0.055, 0.05], "norte")
	_q(l, "brazo_*", "cuerpo", Vector3(0.26, 0.1, 0), NULO, "caja", [0.34, 0.05, 0.08], "laton", Vector3(0.14, 0, 0))
	_q(l, "bola_*", "brazo_*", Vector3(0.36, 0.03, 0), NULO, "esfera", [0.13], "tabla_roja")
	_q(l, "plato", "cuerpo", Vector3(0, 0.29, 0), NULO, "cono", [0.36, 0.44, 0.1, 18], "laton")
	_q(l, "carta", "plato", Vector3(0, 0.055, 0), NULO, "cono", [0.39, 0.39, 0.02, 18], "papel")
	for k in 8:
		_q(l, "viento_%d" % k, "carta", Vector3(sin(TAU * k / 8.0) * 0.25, 0.012, cos(TAU * k / 8.0) * 0.25), Vector3(0, 45 * k, 0), "caja", [0.03, 0.012, 0.22 if k % 2 == 0 else 0.12], "brea" if k % 2 == 0 else "tabla_roja")
	_q(l, "pivote", "plato", Vector3(0, 0.05, 0), NULO, "cono", [0.05, 0.02, 0.24, 8], "acero", Vector3(0, 0.12, 0))
	_q(l, "aguja", "pivote", Vector3(0, 0.25, 0), NULO, "esfera", [0.09, 0.1], "laton")
	_q(l, "norte", "aguja", Vector3(0, 0, -0.04), NULO, "prisma", [0.2, 0.92, 0.045], "tabla_roja", Vector3(0, 0, -0.44), Vector3(-90, 0, 0))
	_q(l, "filo_norte", "norte", Vector3(0, 0.03, 0), NULO, "prisma", [0.05, 0.8, 0.03], "norte", Vector3(0, 0, -0.42), Vector3(-90, 0, 0))
	_q(l, "sur", "aguja", Vector3(0, 0, 0.04), NULO, "prisma", [0.2, 0.74, 0.045], "acero", Vector3(0, 0, 0.35), Vector3(90, 0, 0))
	_q(l, "luna_sur", "sur", Vector3(0, 0, 0.42), NULO, "toro", [0.06, 0.1], "laton")
	_q(l, "cadera_compas", "cuerpo", Vector3(0, -0.28, 0), NULO, "cono", [0.13, 0.2, 0.12, 10], "laton")
	_tramo(l, "pata_*0", "cadera_compas", Vector3(0.11, -0.02, -0.07), Vector3(-10, 0, 14), 0.5, 0.05, 0.04, "laton")
	_q(l, "tornillo_*", "pata_*0", Vector3(0, -0.48, 0), NULO, "cono", [0.055, 0.055, 0.09, 8], "acero", NULO, Vector3(0, 0, 90))
	_tramo(l, "punta_*0", "pata_*0", Vector3(0, -0.48, 0), Vector3(6, 0, -8), 0.52, 0.035, 0.004, "acero")
	_tramo(l, "pata_t", "cadera_compas", Vector3(0, -0.02, 0.12), Vector3(16, 0, 0), 0.5, 0.05, 0.04, "laton")
	_tramo(l, "punta_t", "pata_t", Vector3(0, -0.48, 0), Vector3(-10, 0, 0), 0.52, 0.035, 0.004, "acero")
	_aro(l, "pivote", Vector3(0, 0.55, 0), 0.24)


## Nadie se lo puso nunca. El uniforme aprendió solo a pararse derecho y a dar órdenes que no entiende.
static func _almirante(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 1.02, 0), NULO, "cono", [0.25, 0.21, 0.24, 14], "calzon")
	_q(l, "muslo_*", "cadera", Vector3(0.12, -0.06, 0), NULO, "capsula", [0.105, 0.5], "calzon", Vector3(0, -0.2, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.44, 0), NULO, "cono", [0.085, 0.13, 0.46, 12], "goma", Vector3(0, -0.2, 0))
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.45, -0.06), NULO, "caja", [0.17, 0.14, 0.32], "goma")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), NULO, "cono", [0.23, 0.34, 0.68, 16], "marino", Vector3(0, 0.34, 0), NULO, Vector3(1.1, 1, 0.75))
	_q(l, "chaleco", "torso", Vector3(0, 0.34, -0.19), Vector3(4, 0, 0), "caja", [0.2, 0.62, 0.12], "calzon")
	_q(l, "solapa_*", "torso", Vector3(0.14, 0.4, -0.22), Vector3(4, -14, -5), "caja", [0.12, 0.6, 0.05], "marino")
	for k in 4:
		_q(l, "boton_*%d" % k, "solapa_*", Vector3(-0.01, -0.21 + 0.14 * k, -0.03), NULO, "esfera", [0.02], "laton")
	_q(l, "banda", "torso", Vector3(0, 0.36, -0.015), Vector3(0, 0, 38), "caja", [0.1, 0.86, 0.5], "vela_roja")
	_q(l, "faldon_*", "torso", Vector3(0.14, 0.06, 0.16), Vector3(12, 0, 5), "caja", [0.24, 0.78, 0.05], "marino", Vector3(0, -0.36, 0))
	_q(l, "ribete_*", "faldon_*", Vector3(0.1, -0.36, 0.028), NULO, "caja", [0.025, 0.76, 0.02], "laton")
	_q(l, "charretera_*", "torso", Vector3(0.36, 0.66, 0), Vector3(0, 0, -10), "cono", [0.15, 0.13, 0.05, 14], "laton")
	for k in 4:
		_q(l, "fleco_*%d" % k, "charretera_*", Vector3(0.12 * cos(-1.2 + 0.8 * k), -0.03, 0.12 * sin(-1.2 + 0.8 * k)), NULO, "cono", [0.022, 0.018, 0.13, 5], "laton", Vector3(0, -0.05, 0))
	_q(l, "cuello", "torso", Vector3(0, 0.68, 0.01), NULO, "cono", [0.16, 0.19, 0.18, 14], "marino", Vector3(0, 0.06, 0))
	_q(l, "hueco", "cuello", Vector3(0, 0.145, 0), NULO, "cono", [0.165, 0.165, 0.02, 14], "forro")
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, -0.02), NULO, "esfera", [0.12, 0.22], "velo")
	_q(l, "ojo_*", "cabeza", Vector3(0.05, 0.03, -0.09), NULO, "esfera", [0.026], "norte")
	_q(l, "bicornio", "cabeza", Vector3(0, 0.13, 0), Vector3(-4, 0, 0), "prisma", [0.78, 0.3, 0.2], "marino", Vector3(0, 0.08, 0))
	_q(l, "galon", "bicornio", Vector3(0, -0.06, 0), NULO, "caja", [0.8, 0.045, 0.22], "laton")
	_q(l, "escarapela", "bicornio", Vector3(0.12, 0.06, -0.08), Vector3(90, 0, 0), "cono", [0.06, 0.06, 0.05, 10], "vela_roja")
	_tramo(l, "brazo_*", "torso", Vector3(0.36, 0.6, 0), Vector3(4, 0, 8), 0.38, 0.1, 0.085, "marino")
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(24, 0, 0), "cono", [0.1, 0.08, 0.34, 12], "marino", Vector3(0, -0.14, 0))
	_q(l, "bocamanga_*", "antebrazo_*", Vector3(0, -0.26, 0), NULO, "toro", [0.07, 0.12], "laton")
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "esfera", [0.075, 0.17], "calzon")
	_q(l, "empunadura", "guante_d", Vector3(0, -0.03, 0), Vector3(-66, 0, 0), "cono", [0.022, 0.022, 0.2, 8], "laton")
	_q(l, "taza", "empunadura", Vector3(0, -0.1, 0), NULO, "cono", [0.09, 0.04, 0.05, 10], "laton")
	_q(l, "hoja", "empunadura", Vector3(0, -0.12, 0), NULO, "caja", [0.012, 0.92, 0.045], "acero", Vector3(0, -0.45, 0))
	_q(l, "catalejo", "guante_i", Vector3(0, -0.02, -0.05), Vector3(76, 0, 0), "cono", [0.055, 0.04, 0.24, 10], "caoba")
	_q(l, "tubo", "catalejo", Vector3(0, -0.2, 0), NULO, "cono", [0.065, 0.055, 0.2, 10], "laton")
	_q(l, "medalla_a", "torso", Vector3(-0.17, 0.5, -0.26), NULO, "cono", [0.035, 0.035, 0.02, 8], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "medalla_b", "torso", Vector3(-0.17, 0.41, -0.25), NULO, "cono", [0.035, 0.035, 0.02, 5], "cobre", NULO, Vector3(90, 0, 0))
	_aro(l, "bicornio", Vector3(0, 0.4, 0), 0.22)


## Un ancla dada vuelta. Camina con las uñas y tiene la boca en la cruz, donde antes se le agarraba el fondo del mar.
static func _ancla(l: Array) -> void:
	_q(l, "cruz", "raiz", Vector3(0, 1.56, 0), NULO, "esfera", [0.3, 0.52], "hierro", NULO, NULO, Vector3(1.25, 1, 1))
	_q(l, "ceja", "cruz", Vector3(0, 0.12, -0.2), Vector3(-14, 0, 0), "caja", [0.5, 0.12, 0.22], "oxido")
	_q(l, "ojo_*", "cruz", Vector3(0.15, 0.06, -0.265), NULO, "esfera", [0.045], "ojo_rojo")
	_q(l, "fauces", "cruz", Vector3(0, -0.12, -0.2), NULO, "esfera", [0.2, 0.18], "forro")
	_q(l, "mandibula", "cruz", Vector3(0, -0.18, -0.06), Vector3(-14, 0, 0), "caja", [0.5, 0.1, 0.36], "hierro", Vector3(0, -0.04, -0.13))
	for k in 3:
		_q(l, "diente_*%d" % k, "mandibula", Vector3(0.05 + 0.075 * k, 0.05, -0.28 + 0.05 * k), NULO, "cono", [0.032, 0.004, 0.13, 5], "diente")
		_q(l, "colmillo_*%d" % k, "cruz", Vector3(0.05 + 0.09 * k, -0.04, -0.29 + 0.03 * k), Vector3(6, 0, 0), "cono", [0.004, 0.03, 0.13, 5], "diente", Vector3(0, -0.03, 0))
	_q(l, "lengua_0", "mandibula", Vector3(0, 0.02, -0.12), Vector3(8, 0, 0), "capsula", [0.06, 0.32], "lengua", Vector3(0, 0, -0.1), Vector3(90, 0, 0))
	_q(l, "lengua_1", "lengua_0", Vector3(0, 0, -0.26), Vector3(-34, 0, 0), "capsula", [0.05, 0.28], "lengua", Vector3(0, 0, -0.09), Vector3(90, 0, 0))
	_q(l, "brazo_*", "cruz", Vector3(0.22, 0.02, 0), Vector3(0, 0, 58), "cono", [0.12, 0.16, 0.74, 9], "hierro", Vector3(0, -0.33, 0))
	_q(l, "ante_*", "brazo_*", Vector3(0, -0.66, 0), Vector3(0, 0, -42), "cono", [0.075, 0.12, 1.0, 9], "hierro", Vector3(0, -0.46, 0))
	_q(l, "codo_*", "ante_*", NULO, NULO, "esfera", [0.135], "oxido")
	_q(l, "pie_*", "ante_*", Vector3(0, -0.88, 0), Vector3(0, 0, -16))
	_q(l, "una_*", "pie_*", Vector3(-0.05, -0.02, 0), Vector3(0, 0, -10), "prisma", [0.42, 0.62, 0.1], "acero", Vector3(0, -0.02, 0), Vector3(180, 90, 0))
	_q(l, "pala_*", "pie_*", Vector3(-0.1, 0.06, 0), Vector3(0, 0, -10), "caja", [0.05, 0.28, 0.3], "oxido")
	_q(l, "cana", "cruz", Vector3(0, -0.2, 0.06), Vector3(4, 0, 0), "cono", [0.075, 0.12, 1.12, 10], "hierro", Vector3(0, -0.52, 0))
	for k in 2:
		_q(l, "zuncho_%d" % k, "cana", Vector3(0, -0.4 - 0.36 * k, 0), NULO, "toro", [0.075, 0.13], "oxido")
	_q(l, "cepo", "cana", Vector3(0, -0.9, 0), Vector3(0, 90, 0), "caja", [0.86, 0.15, 0.15], "viga")
	for k in 2:
		_q(l, "fleje_%d" % k, "cepo", Vector3(-0.28 + 0.56 * k, 0, 0), NULO, "caja", [0.06, 0.18, 0.18], "oxido")
	_q(l, "arganeo", "cana", Vector3(0, -1.14, 0), NULO, "toro", [0.1, 0.16], "acero", NULO, Vector3(90, 0, 0))
	for k in 5: # la cadena sube sola: del otro lado tira el cielo
		_q(l, "eslabon_%d" % k, "cruz" if k == 0 else "eslabon_%d" % (k - 1), Vector3(0, 0.3 if k == 0 else 0.17, 0), Vector3(0, 90, 0), "toro", [0.045, 0.085], "oxido", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.4))
	_q(l, "percebe_a", "ante_i", Vector3(-0.08, -0.3, 0.02), NULO, "cono", [0.07, 0.03, 0.1, 7], "percebe", NULO, Vector3(0, 0, 80))
	_q(l, "percebe_b", "ante_d", Vector3(0.09, -0.14, 0.03), NULO, "cono", [0.08, 0.035, 0.11, 7], "percebe", NULO, Vector3(0, 0, -80))
	_aro(l, "cruz", Vector3(0, 0.46, 0), 0.34)


## Suena sin que la toquen. Lleva puesto el crespón de cada tripulación y nunca se lo cambia.
static func _boya(l: Array) -> void:
	_q(l, "casco", "raiz", Vector3(0, 1.42, 0), NULO, "cono", [0.32, 0.5, 0.34, 16], "tabla_roja")
	_q(l, "faja", "casco", Vector3(0, 0.1, 0), NULO, "toro", [0.44, 0.57], "vela")
	_q(l, "quilla", "casco", Vector3(0, -0.32, 0), NULO, "cono", [0.07, 0.31, 0.34, 14], "oxido")
	_q(l, "lastre", "quilla", Vector3(0, -0.2, 0), NULO, "esfera", [0.13], "plomo")
	_q(l, "ojo_*", "casco", Vector3(0.17, 0.0, -0.385), NULO, "esfera", [0.055, 0.09], "sur")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.05, 0.005), Vector3(0, 0, -20), "caja", [0.15, 0.05, 0.08], "oxido")
	_q(l, "boca", "casco", Vector3(0, -0.12, -0.36), NULO, "caja", [0.2, 0.03, 0.06], "forro")
	_q(l, "cubierta", "casco", Vector3(0, 0.19, 0), NULO, "cono", [0.48, 0.44, 0.05, 16], "hierro")
	_q(l, "torre", "cubierta", Vector3(0, 0.02, 0))
	for k in 4:
		_q(l, "puntal_%d" % k, "torre", Vector3(0.36 * cos(TAU * (k + 0.5) / 4.0), 0, 0.36 * sin(TAU * (k + 0.5) / 4.0)), Vector3(-17 * sin(TAU * (k + 0.5) / 4.0), 0, 17 * cos(TAU * (k + 0.5) / 4.0)), "cono", [0.032, 0.026, 0.86, 6], "hierro", Vector3(0, 0.42, 0))
	_q(l, "anillo", "torre", Vector3(0, 0.44, 0), NULO, "toro", [0.2, 0.26], "hierro")
	_q(l, "techo", "torre", Vector3(0, 0.82, 0), NULO, "cono", [0.2, 0.08, 0.12, 10], "oxido")
	_q(l, "farol", "techo", Vector3(0, 0.12, 0), NULO, "esfera", [0.085, 0.18], "sur")
	_q(l, "campana", "torre", Vector3(0, 0.76, 0), NULO, "cono", [0.19, 0.08, 0.27, 16], "bronce", Vector3(0, -0.17, 0))
	_q(l, "labio", "campana", Vector3(0, -0.3, 0), NULO, "toro", [0.15, 0.22], "bronce")
	_q(l, "badajo", "campana", Vector3(0, -0.1, 0), NULO, "cono", [0.014, 0.014, 0.28, 5], "hierro", Vector3(0, -0.12, 0))
	_q(l, "maza", "badajo", Vector3(0, -0.27, 0), NULO, "esfera", [0.05], "hierro")
	_q(l, "crespon_*", "anillo", Vector3(0.23, 0, 0), Vector3(0, 0, 16), "caja", [0.03, 0.62, 0.15], "luto", Vector3(0, -0.28, 0))
	_q(l, "punta_*", "crespon_*", Vector3(0, -0.57, 0), Vector3(0, 0, 10), "prisma", [0.15, 0.3, 0.025], "luto", Vector3(0, -0.12, 0), Vector3(180, 90, 0))
	for k in 6:
		_q(l, "eslabon_%d" % k, "lastre" if k == 0 else "eslabon_%d" % (k - 1), Vector3(0, -0.14 if k == 0 else -0.13, 0), Vector3(0, 90, 6), "toro", [0.035, 0.068], "oxido", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.35))
	for k in 5:
		_q(l, "percebe_%d" % k, "casco", Vector3(0.38 * cos(1.0 + 1.1 * k), -0.13 + 0.03 * (k % 2), 0.38 * sin(1.0 + 1.1 * k)), NULO, "cono", [0.07, 0.03, 0.1, 6], "percebe")
	_aro(l, "techo", Vector3(0, 0.42, 0), 0.2)


## Escafandra de plomo y lona, llena hasta los ojos. Lo que mira por el vidrio no es el buzo: es el agua.
static func _buzo(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.95, 0), NULO, "esfera", [0.28, 0.4], "lona")
	_q(l, "cinto", "cadera", Vector3(0, 0.08, 0), NULO, "toro", [0.22, 0.31], "cuero")
	for k in 3:
		_q(l, "pesa_%d" % k, "cinto", Vector3(-0.17 + 0.17 * k, -0.04, -0.27 + 0.04 * absi(k - 1)), Vector3(0, 24 - 24 * k, 0), "caja", [0.13, 0.17, 0.08], "plomo")
	_q(l, "muslo_*", "cadera", Vector3(0.16, -0.08, 0), Vector3(0, 0, 4), "capsula", [0.14, 0.46], "lona", Vector3(0, -0.15, 0))
	_q(l, "pierna_*", "muslo_*", Vector3(0, -0.36, 0), Vector3(0, 0, -4), "capsula", [0.13, 0.42], "lona", Vector3(0, -0.13, 0))
	_q(l, "pie_*", "pierna_*", Vector3(0, -0.36, -0.06), NULO, "caja", [0.24, 0.2, 0.44], "cuero")
	_q(l, "suela_*", "pie_*", Vector3(0, -0.1, 0), NULO, "caja", [0.27, 0.08, 0.48], "plomo")
	_q(l, "torso", "cadera", Vector3(0, 0.16, 0), NULO, "esfera", [0.36, 0.72], "lona", Vector3(0, 0.2, 0), NULO, Vector3(1.05, 1, 0.85))
	_q(l, "peto", "torso", Vector3(0, 0.44, 0), NULO, "cono", [0.42, 0.24, 0.2, 18], "cobre", Vector3(0, 0.04, 0))
	for k in 8:
		_q(l, "perno_%d" % k, "peto", Vector3(0.36 * cos(TAU * k / 8.0), 0.03, 0.36 * sin(TAU * k / 8.0)), NULO, "esfera", [0.035], "laton")
	_q(l, "plomada", "torso", Vector3(0, 0.22, -0.31), Vector3(-6, 0, 0), "prisma", [0.24, 0.24, 0.08], "plomo", NULO, Vector3(0, 0, 180))
	_q(l, "cabeza", "peto", Vector3(0, 0.12, 0), NULO, "esfera", [0.29, 0.56], "cobre", Vector3(0, 0.22, 0))
	_q(l, "collar", "cabeza", Vector3(0, 0.02, 0), NULO, "toro", [0.18, 0.27], "laton")
	_q(l, "aro_vidrio", "cabeza", Vector3(0, 0.23, -0.25), Vector3(90, 0, 0), "toro", [0.13, 0.19], "laton")
	_q(l, "ola", "aro_vidrio", Vector3(0, -0.0, 0), NULO, "esfera", [0.145, 0.11], "agua")
	_q(l, "ojo", "ola", Vector3(0.02, -0.05, -0.02), NULO, "esfera", [0.04], "norte")
	for k in 2:
		_q(l, "reja_%d" % k, "aro_vidrio", Vector3(-0.05 + 0.1 * k, -0.06, 0), NULO, "cono", [0.012, 0.012, 0.32, 5], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "lateral_*", "cabeza", Vector3(0.26, 0.25, -0.04), Vector3(0, 0, 90), "toro", [0.07, 0.12], "laton")
	_q(l, "vidrio_*", "lateral_*", NULO, NULO, "esfera", [0.08, 0.05], "agua")
	_q(l, "valvula", "cabeza", Vector3(0.1, 0.46, 0.1), Vector3(0, 0, -16), "cono", [0.04, 0.05, 0.1, 8], "laton")
	for k in 5:
		_q(l, "manguera_%d" % k, "cabeza" if k == 0 else "manguera_%d" % (k - 1), Vector3(0, 0.34, 0.24) if k == 0 else Vector3(0, 0, 0.17), Vector3(-30 if k == 0 else 26, 6, 0), "cono", [0.05, 0.05, 0.2, 8], "goma" if k % 2 == 0 else "cabo_negro", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.34, 0.4, 0), Vector3(4, 0, 14), 0.4, 0.13, 0.115, "lona")
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(26, 0, -8), "capsula", [0.115, 0.42], "lona", Vector3(0, -0.14, 0))
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.34, 0), NULO, "esfera", [0.115, 0.2], "goma")
	for k in 3:
		_q(l, "dedo_*%d" % k, "guante_*", Vector3(-0.06 + 0.06 * k, -0.08, -0.03), Vector3(20, 0, 0), "capsula", [0.03, 0.14], "goma", Vector3(0, -0.04, 0))
	_q(l, "llave", "guante_d", Vector3(0, -0.06, -0.04), Vector3(70, 0, 0), "caja", [0.05, 0.5, 0.03], "acero", Vector3(0, -0.16, 0))
	_q(l, "quijada", "llave", Vector3(0, -0.42, 0), NULO, "prisma", [0.15, 0.13, 0.04], "acero")
	_aro(l, "cabeza", Vector3(0, 0.68, 0), 0.26)


## Seis barras y ningún marinero que las empuje. Enrolla y enrolla: en la otra punta, dice, viene él.
static func _cabrestante(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0), NULO, "cono", [0.3, 0.2, 0.56, 14], "viga")
	for k in 5:
		_q(l, "costilla_%d" % k, "cuerpo", Vector3(0.23 * cos(TAU * k / 5.0), 0, 0.23 * sin(TAU * k / 5.0)), Vector3(0, -72 * k, 10), "caja", [0.09, 0.54, 0.07], "tabla")
	_q(l, "zocalo", "cuerpo", Vector3(0, -0.3, 0), NULO, "cono", [0.4, 0.37, 0.1, 16], "hierro")
	for k in 6:
		_q(l, "linguete_%d" % k, "zocalo", Vector3(0.37 * cos(TAU * k / 6.0), 0.0, 0.37 * sin(TAU * k / 6.0)), Vector3(0, -60 * k, 0), "prisma", [0.13, 0.09, 0.07], "acero", NULO, Vector3(0, 0, -90))
	for k in 4:
		_q(l, "vuelta_%d" % k, "cuerpo", Vector3(0, -0.17 + 0.09 * k, 0), Vector3(3, 0, 2 * k), "toro", [0.22, 0.33 - 0.01 * k], "cabo")
	_q(l, "chicote_0", "cuerpo", Vector3(0.12, -0.12, 0.27), Vector3(-50, 20, 0), "cono", [0.045, 0.045, 0.34, 7], "cabo", Vector3(0, -0.15, 0))
	_q(l, "chicote_1", "chicote_0", Vector3(0, -0.3, 0), Vector3(-26, 0, 0), "cono", [0.03, 0.045, 0.4, 7], "cabo", Vector3(0, -0.18, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.37, 0), NULO, "cono", [0.4, 0.42, 0.2, 18], "viga")
	_q(l, "aro_cabeza", "cabeza", NULO, NULO, "toro", [0.39, 0.45], "laton")
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.01, -0.415), NULO, "esfera", [0.05, 0.07], "sur")
	_q(l, "lagrima_*", "ojo_*", Vector3(0, -0.05, -0.01), NULO, "cono", [0.02, 0.004, 0.1, 6], "agua", Vector3(0, -0.02, 0))
	for k in 3: # las barras de empuje, que ahora empujan solas
		_q(l, "pata_*%d" % k, "cabeza", Vector3(0.36 * cos(deg_to_rad(-46 + 46 * k)), 0, 0.36 * sin(deg_to_rad(-46 + 46 * k))), Vector3(0, 46 - 46 * k, 0), "cono", [0.05, 0.036, 0.6, 7], "tabla", Vector3(0.27, 0, 0), Vector3(0, 0, -90))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0.54, 0, 0), Vector3(0, 0, 10), "cono", [0.028, 0.045, 1.24, 7], "tabla", Vector3(0, -0.6, 0))
		_q(l, "nudo_*%d" % k, "cana_*%d" % k, NULO, NULO, "esfera", [0.075], "cabo")
		_q(l, "regaton_*%d" % k, "cana_*%d" % k, Vector3(0, -1.2, 0), NULO, "cono", [0.02, 0.045, 0.12, 7], "hierro")
	_q(l, "alianza", "pata_i0", Vector3(-0.3, 0, 0), Vector3(0, 0, 90), "toro", [0.045, 0.07], "laton")
	_q(l, "peineta", "cabeza", Vector3(0, 0.1, 0.02), Vector3(8, 0, 0), "prisma", [0.42, 0.34, 0.05], "caoba", Vector3(0, 0.14, 0))
	_q(l, "velo", "peineta", Vector3(0, 0.26, 0.01), Vector3(-8, 0, 0), "cono", [0.47, 0.06, 0.52, 12], "velo", Vector3(0, -0.24, 0.04))
	_q(l, "cola_velo", "velo", Vector3(0, -0.42, 0.42), Vector3(-10, 0, 0), "caja", [0.5, 0.62, 0.02], "velo", Vector3(0, -0.28, 0))
	_aro(l, "peineta", Vector3(0, 0.5, 0), 0.24)


## En la tapa dice "este lado arriba" y la flecha señala el piso. Adentro alguien le da la razón a los golpes.
static func _cajon(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 0.5, 0), NULO, "caja", [0.92, 0.08, 0.74], "viga", Vector3(0, -0.3, 0))
	for k in 3:
		_q(l, "frente_%d" % k, "caja", Vector3(0, -0.17 + 0.2 * k, -0.37), Vector3(0, 0, 1.5 * (k - 1)), "caja", [0.9, 0.185, 0.05], "tabla" if k != 1 else "tabla_vieja")
		_q(l, "fondo_%d" % k, "caja", Vector3(0, -0.17 + 0.2 * k, 0.37), NULO, "caja", [0.9, 0.185, 0.05], "tabla")
		_q(l, "costado_*%d" % k, "caja", Vector3(0.44, -0.17 + 0.2 * k, 0), NULO, "caja", [0.05, 0.185, 0.72], "tabla" if k != 0 else "tabla_vieja")
	_q(l, "esquina_*a", "caja", Vector3(0.44, -0.02, -0.38), NULO, "caja", [0.12, 0.66, 0.1], "viga")
	_q(l, "esquina_*b", "caja", Vector3(0.44, -0.02, 0.38), NULO, "caja", [0.12, 0.66, 0.1], "viga")
	_q(l, "pie_*a", "caja", Vector3(0.42, -0.4, -0.34), NULO, "caja", [0.18, 0.2, 0.18], "hierro")
	_q(l, "pie_*b", "caja", Vector3(0.42, -0.4, 0.34), NULO, "caja", [0.18, 0.2, 0.18], "hierro")
	_q(l, "flecha", "frente_1", Vector3(0.0, 0.0, -0.03), NULO, "prisma", [0.18, 0.16, 0.02], "tabla_roja", NULO, Vector3(0, 0, 180))
	_q(l, "asta_flecha", "frente_2", Vector3(0, -0.02, -0.03), NULO, "caja", [0.06, 0.2, 0.02], "tabla_roja")
	_q(l, "oscuro", "caja", Vector3(0, 0.2, 0), NULO, "caja", [0.82, 0.05, 0.64], "forro")
	_q(l, "ojo_*", "oscuro", Vector3(0.14, 0.08, -0.2), NULO, "esfera", [0.06], "ojo")
	for k in 4:
		_q(l, "clavo_*%d" % k, "frente_2", Vector3(0.05 + 0.105 * k, 0.09, 0), Vector3(0, 0, 4 * k - 6), "cono", [0.02, 0.003, 0.15, 5], "acero", Vector3(0, 0.05, 0))
	_q(l, "tapa", "caja", Vector3(0, 0.36, 0.38), Vector3(-26, 0, 0), "caja", [0.98, 0.07, 0.82], "tabla", Vector3(0, 0.0, -0.4))
	_q(l, "liston_*", "tapa", Vector3(0.3, 0.05, -0.4), NULO, "caja", [0.1, 0.05, 0.8], "viga")
	for k in 4:
		_q(l, "punta_*%d" % k, "tapa", Vector3(0.05 + 0.105 * k, -0.02, -0.76), NULO, "cono", [0.003, 0.02, 0.15, 5], "acero", Vector3(0, -0.06, 0))
	_q(l, "bisagra_*", "caja", Vector3(0.28, 0.33, 0.4), NULO, "cono", [0.04, 0.04, 0.14, 8], "oxido", NULO, Vector3(0, 0, 90))
	_q(l, "candado", "tapa", Vector3(0.1, -0.03, -0.82), Vector3(0, 0, 16), "caja", [0.12, 0.13, 0.05], "laton", Vector3(0, -0.05, 0))
	_tramo(l, "brazo_*", "oscuro", Vector3(0.34, 0.06, -0.12), Vector3(120, 0, 26), 0.36, 0.05, 0.045, "alga")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(-76, 0, -10), 0.36, 0.045, 0.035, "alga")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "esfera", [0.06, 0.11], "alga_clara")
	for k in 3:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.035 + 0.035 * k, -0.04, 0), Vector3(20, 0, -14 + 14 * k), "cono", [0.004, 0.016, 0.16, 5], "alga_clara", Vector3(0, -0.06, 0))
	_q(l, "soga", "caja", Vector3(-0.2, 0.0, 0), Vector3(90, 90, 0), "toro", [0.33, 0.4], "cabo", NULO, NULO, Vector3(1.03, 1, 0.86))
	_aro(l, "tapa", Vector3(0, 0.34, -0.4), 0.26)


## Las costillas de una nave que nunca tocó el agua. Como la hicieron al revés, abre los brazos para arriba cuando tiene hambre.
static func _carena(l: Array) -> void:
	_q(l, "quilla", "raiz", Vector3(0, 1.12, 0), NULO, "caja", [0.2, 0.24, 2.3], "hueso_viejo")
	_q(l, "sobrequilla", "quilla", Vector3(0, 0.14, 0), NULO, "caja", [0.12, 0.08, 2.1], "viga")
	for k in 5: # dos tramos por costilla: abren y vuelven a cerrar
		_q(l, "costilla_*%d" % k, "quilla", Vector3(0.08, 0.04, -0.86 + 0.42 * k), Vector3(4 * k - 8, 0, -52), "cono", [0.055, 0.045, 0.62 - 0.05 * absi(k - 2), 7], "hueso", Vector3(0, 0.29 - 0.02 * absi(k - 2), 0))
		_q(l, "punta_*%d" % k, "costilla_*%d" % k, Vector3(0, 0.58 - 0.05 * absi(k - 2), 0), Vector3(0, 0, 58), "cono", [0.045, 0.008, 0.66 - 0.06 * absi(k - 2), 7], "hueso", Vector3(0, 0.31, 0))
	for k in 2:
		_q(l, "forro_*%d" % k, "costilla_*%d" % (1 + 2 * k), Vector3(0.03, 0.34, 0.2), Vector3(0, 0, 4 * k), "caja", [0.05, 0.16, 0.72], "tabla_vieja")
	_q(l, "cuello", "quilla", Vector3(0, 0.02, -1.12), Vector3(24, 0, 0), "cono", [0.13, 0.1, 0.46, 8], "hueso_viejo", Vector3(0, 0, -0.18), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.4), Vector3(-34, 0, 0), "esfera", [0.24, 0.38], "hueso", Vector3(0, 0.05, -0.04))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.18), Vector3(-4, 0, 0), "cono", [0.17, 0.07, 0.62, 9], "hueso", Vector3(0, 0, -0.24), Vector3(-90, 0, 0))
	_q(l, "roda", "hocico", Vector3(0, 0.12, -0.28), Vector3(14, 0, 0), "prisma", [0.07, 0.24, 0.56], "viga")
	_q(l, "ollar_*", "hocico", Vector3(0.06, 0.05, -0.46), NULO, "esfera", [0.032], "forro")
	_q(l, "cuenca_*", "cabeza", Vector3(0.15, 0.08, -0.16), NULO, "esfera", [0.08], "forro")
	_q(l, "ojo_*", "cuenca_*", Vector3(0.02, 0, -0.06), NULO, "esfera", [0.034], "norte")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.11, -0.06), Vector3(-14, 0, 0), "caja", [0.22, 0.06, 0.66], "hueso_viejo", Vector3(0, -0.02, -0.3))
	for k in 4:
		_q(l, "diente_*%d" % k, "mandibula", Vector3(0.085, 0.03, -0.2 - 0.12 * k), NULO, "cono", [0.022, 0.003, 0.11, 5], "diente")
	for k in 2:
		_q(l, "cadera_*%d" % k, "quilla", Vector3(0.12, -0.02, -0.72 + 1.44 * k), NULO, "esfera", [0.14, 0.24], "hueso_viejo")
		_tramo(l, "pata_*%d" % k, "cadera_*%d" % k, Vector3(0.05, -0.02, 0), Vector3(16 - 32 * k, 0, 8), 0.58, 0.075, 0.055, "hueso")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.55, 0), Vector3(-26 + 52 * k, 0, -8), 0.54, 0.055, 0.045, "hueso_viejo")
		_q(l, "zarpa_*%d" % k, "cana_*%d" % k, Vector3(0, -0.52, -0.04), Vector3(10 - 20 * k, 0, 0), "caja", [0.16, 0.08, 0.26], "hueso")
	_q(l, "cola_0", "quilla", Vector3(0, 0.0, 1.12), Vector3(14, 0, 0), "cono", [0.1, 0.07, 0.46, 7], "hueso_viejo", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.4), Vector3(10, 0, 0), "cono", [0.07, 0.04, 0.46, 7], "hueso_viejo", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
	_q(l, "timon", "cola_1", Vector3(0, 0, 0.38), NULO, "caja", [0.05, 0.5, 0.34], "tabla_vieja", Vector3(0, 0, 0.12))
	_q(l, "palo", "sobrequilla", Vector3(0, 0.02, 0.1), Vector3(-7, 0, 5), "cono", [0.055, 0.035, 1.05, 8], "viga", Vector3(0, 0.5, 0))
	_q(l, "verga", "palo", Vector3(0, 0.82, 0), Vector3(0, 0, 14), "cono", [0.03, 0.03, 0.8, 7], "viga", NULO, Vector3(0, 0, 90))
	_q(l, "jiron", "verga", Vector3(0.12, -0.02, 0), NULO, "prisma", [0.46, 0.44, 0.02], "vela_sucia", Vector3(0, -0.2, 0), Vector3(180, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.44, 0), 0.24)


## Retazos de la vela mayor, cosidos por el viento. Todavía busca la mano que le soltó el hilo.
static func _cometa(l: Array) -> void:
	_q(l, "cruz", "raiz", Vector3(0, 1.86, 0), Vector3(-14, 0, 0), "cono", [0.03, 0.022, 1.72, 7], "viga")
	_q(l, "travesano_*", "cruz", Vector3(0, 0.26, 0), Vector3(0, -8, 0), "cono", [0.026, 0.014, 0.74, 7], "viga", Vector3(0.36, 0, 0), Vector3(0, 0, -90))
	_q(l, "atadura", "cruz", Vector3(0, 0.26, 0), NULO, "esfera", [0.06], "cabo")
	_q(l, "pano_alto_*", "travesano_*", Vector3(0, 0.02, 0.025), NULO, "prisma", [0.68, 0.58, 0.02], "vela", Vector3(0.33, 0.28, 0), NULO)
	_q(l, "pano_bajo_*", "travesano_*", Vector3(0, -0.02, 0.025), NULO, "prisma", [0.68, 1.06, 0.02], "vela_roja", Vector3(0.33, -0.52, 0), Vector3(180, 0, 0))
	_q(l, "parche", "cruz", Vector3(0, 0.26, 0.02), Vector3(0, 0, 45), "caja", [0.62, 0.62, 0.025], "vela_ocre")
	_q(l, "remiendo", "parche", Vector3(-0.16, -0.16, -0.016), Vector3(0, 0, 14), "caja", [0.24, 0.2, 0.01], "vela_sucia")
	_q(l, "ojo_*", "cruz", Vector3(0.15, 0.36, -0.01), Vector3(0, 0, -12), "esfera", [0.07, 0.1], "sur", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "ceja_*", "ojo_*", Vector3(0, 0.08, 0), Vector3(0, 0, -16), "caja", [0.2, 0.035, 0.03], "brea")
	_q(l, "boca", "cruz", Vector3(0, 0.1, -0.012), NULO, "caja", [0.34, 0.03, 0.03], "brea")
	for k in 5:
		_q(l, "punto_%d" % k, "boca", Vector3(-0.14 + 0.07 * k, 0, 0), Vector3(0, 0, 14 * (k % 2) - 7), "caja", [0.014, 0.11, 0.035], "cabo_negro")
	_q(l, "brida_*", "travesano_*", Vector3(0.6, 0, 0), Vector3(0, 50, -20), "cono", [0.01, 0.01, 0.7, 4], "cabo", Vector3(-0.33, 0, 0), Vector3(0, 0, 90))
	_q(l, "garra_*", "travesano_*", Vector3(0.68, 0, 0), Vector3(0, 0, -6), "caja", [0.09, 0.14, 0.08], "viga")
	_q(l, "roldana_*", "garra_*", Vector3(0, -0.02, 0), NULO, "cono", [0.05, 0.05, 0.1, 10], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "gancho_*", "garra_*", Vector3(0, -0.12, 0), NULO, "toro", [0.04, 0.066], "acero", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "cola_%d" % k, "cruz" if k == 0 else "cola_%d" % (k - 1), Vector3(0, -0.84, 0) if k == 0 else Vector3(0, -0.19, 0), Vector3(10, 0, 0), "cono", [0.012, 0.012, 0.21, 4], "cabo", Vector3(0, -0.095, 0))
		if k > 0:
			_q(l, "lazo_%d" % k, "cola_%d" % k, NULO, Vector3(0, 0, 20 * (k % 2) - 10), "prisma", [0.12, 0.13, 0.03], ["vela", "vela_roja", "vela_ocre"][k % 3], Vector3(-0.055, 0, 0), Vector3(0, 0, -90))
			_q(l, "mono_%d" % k, "cola_%d" % k, NULO, Vector3(0, 0, 20 * (k % 2) - 10), "prisma", [0.12, 0.13, 0.03], ["vela", "vela_roja", "vela_ocre"][k % 3], Vector3(0.055, 0, 0), Vector3(0, 0, 90))
	_q(l, "hilo_0", "cruz", Vector3(0, 0.1, -0.02), Vector3(58, 0, 0), "cono", [0.008, 0.008, 0.5, 4], "cabo", Vector3(0, -0.25, 0))
	_q(l, "hilo_1", "hilo_0", Vector3(0, -0.5, 0), Vector3(-40, 0, 0), "cono", [0.008, 0.008, 0.46, 4], "cabo", Vector3(0, -0.23, 0))
	_aro(l, "cruz", Vector3(0, 1.06, 0), 0.18)


## Vive donde el fondo se hace techo. La lámpara es de un barco que lo pescó, y ahora pesca él.
static func _farol(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, 0), NULO, "esfera", [0.46, 0.86], "pez", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "panza", "cuerpo", Vector3(0, -0.13, 0.04), NULO, "esfera", [0.42, 0.66], "pez_panza", NULO, NULO, Vector3(1, 1, 1.1))
	_q(l, "garganta", "cuerpo", Vector3(0, -0.06, -0.3), NULO, "esfera", [0.33, 0.42], "forro")
	_q(l, "belfo", "cuerpo", Vector3(0, 0.08, -0.34), Vector3(-8, 0, 0), "esfera", [0.37, 0.18], "pez", NULO, NULO, Vector3(1, 1, 0.75))
	_q(l, "mandibula", "cuerpo", Vector3(0, -0.2, -0.16), Vector3(-20, 0, 0), "esfera", [0.4, 0.2], "pez", Vector3(0, -0.04, -0.2), NULO, Vector3(1, 1, 0.95))
	for k in 4:
		_q(l, "diente_*%d" % k, "mandibula", Vector3(0.05 + 0.095 * k, 0.04, -0.52 + 0.035 * k * k), Vector3(6, 0, 4 * k), "cono", [0.026, 0.003, 0.24 - 0.02 * k, 5], "vidrio" if k % 2 == 1 else "diente", Vector3(0, 0.07, 0))
	for k in 3:
		_q(l, "colmillo_*%d" % k, "belfo", Vector3(0.08 + 0.1 * k, -0.02, -0.24 + 0.045 * k), NULO, "cono", [0.003, 0.024, 0.2, 5], "diente", Vector3(0, -0.08, 0))
	_q(l, "globo_*", "cuerpo", Vector3(0.29, 0.21, -0.28), NULO, "esfera", [0.1], "pez_panza")
	_q(l, "ojo_*", "globo_*", Vector3(0.03, 0.01, -0.07), NULO, "esfera", [0.05], "norte")
	_q(l, "cana_0", "cuerpo", Vector3(0, 0.38, -0.14), Vector3(20, 0, 0), "cono", [0.045, 0.034, 0.44, 7], "laton", Vector3(0, 0.2, 0))
	_q(l, "cana_1", "cana_0", Vector3(0, 0.41, 0), Vector3(-66, 0, 0), "cono", [0.034, 0.026, 0.42, 7], "laton", Vector3(0, 0.19, 0))
	_q(l, "cana_2", "cana_1", Vector3(0, 0.39, 0), Vector3(-54, 0, 0), "cono", [0.026, 0.018, 0.34, 7], "laton", Vector3(0, 0.16, 0))
	_q(l, "farol", "cana_2", Vector3(0, 0.33, 0), Vector3(100, 0, 0), "cono", [0.13, 0.06, 0.1, 8], "laton", Vector3(0, -0.03, 0))
	_q(l, "llama", "farol", Vector3(0, -0.2, 0), NULO, "esfera", [0.07, 0.17], "llama")
	_q(l, "fanal", "farol", Vector3(0, -0.2, 0), NULO, "cono", [0.1, 0.12, 0.24, 8], "vidrio")
	for k in 4:
		_q(l, "varilla_%d" % k, "farol", Vector3(0.105 * cos(TAU * k / 4.0), -0.2, 0.105 * sin(TAU * k / 4.0)), NULO, "cono", [0.01, 0.01, 0.26, 4], "laton")
	_q(l, "base_farol", "farol", Vector3(0, -0.33, 0), NULO, "cono", [0.07, 0.13, 0.05, 8], "laton")
	_q(l, "aleta_*", "cuerpo", Vector3(0.4, -0.08, 0.06), Vector3(0, -24, -14), "prisma", [0.36, 0.46, 0.025], "aleta", Vector3(0.2, 0, 0), Vector3(90, 0, -90))
	_q(l, "dorsal", "cuerpo", Vector3(0, 0.38, 0.2), Vector3(24, 0, 0), "prisma", [0.025, 0.36, 0.5], "aleta", Vector3(0, 0.1, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.0, 0.46), NULO, "cono", [0.22, 0.09, 0.42, 10], "pez", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.32), NULO, "prisma", [0.62, 0.42, 0.03], "aleta", Vector3(0, 0, 0.16), Vector3(-90, 0, 90))
	for k in 4:
		_q(l, "luz_*%d" % k, "cuerpo", Vector3(0.44 - 0.02 * k, -0.02 + 0.02 * k, -0.02 + 0.13 * k), NULO, "esfera", [0.028], "norte")
	_aro(l, "cuerpo", Vector3(0, 0.72, 0.1), 0.26)


## Le faltaban plumas y sobraban clavos. Donde anida, la cubierta se desarma sola.
static func _gaviota(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.45, 0), Vector3(6, 0, 0), "esfera", [0.19, 0.34], "pluma", NULO, NULO, Vector3(1, 1, 1.75))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.05, -0.2), Vector3(-10, 0, 0), "esfera", [0.15, 0.24], "acero")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.08, -0.26), Vector3(-34, 0, 0), "cono", [0.1, 0.075, 0.26, 9], "pluma", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.25, 0), Vector3(28, 0, 0), "esfera", [0.115, 0.21], "pluma", Vector3(0, 0.02, -0.03))
	_q(l, "ojo_*", "cabeza", Vector3(0.082, 0.05, -0.085), NULO, "esfera", [0.026], "ojo_rojo")
	_q(l, "pico", "cabeza", Vector3(0, 0.02, -0.12), NULO, "cono", [0.05, 0.012, 0.27, 6], "hierro", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "gancho", "pico", Vector3(0, -0.015, -0.22), NULO, "cono", [0.003, 0.018, 0.08, 5], "hierro", Vector3(0, -0.02, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.03, -0.11), Vector3(-8, 0, 0), "cono", [0.035, 0.01, 0.2, 6], "oxido", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "cresta_%d" % k, "cabeza", Vector3(0, 0.1, -0.05 + 0.055 * k), Vector3(26 + 14 * k, 0, 0), "cono", [0.013, 0.003, 0.15, 5], "acero", Vector3(0, 0.05, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.12, 0.08, -0.08), Vector3(0, 0, 14), "caja", [0.46, 0.05, 0.24], "pluma", Vector3(0.22, 0, 0.03))
	_q(l, "punta_*", "ala_*", Vector3(0.43, 0, 0), Vector3(0, -14, -18), "caja", [0.44, 0.04, 0.18], "pluma", Vector3(0.2, 0, 0.03))
	for k in 4: # las remeras son clavos de ribera, con la cabeza metida en el ala
		_q(l, "clavo_*%d" % k, "ala_*", Vector3(0.05 + 0.11 * k, -0.015, 0.1), Vector3(0, -4 * k, 0), "cono", [0.024, 0.003, 0.36, 5], "acero" if k % 2 == 0 else "oxido", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
		_q(l, "remera_*%d" % k, "punta_*", Vector3(0.06 + 0.1 * k, -0.012, 0.07), Vector3(0, -16 * k, 0), "cono", [0.022, 0.003, 0.34, 5], "oxido" if k % 2 == 0 else "acero", Vector3(0, 0, 0.15), Vector3(90, 0, 0))
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(-0.08 + 0.04 * k, 0.02, 0.26), Vector3(0, 18 * (k - 2), 0), "cono", [0.02, 0.003, 0.38, 5], "acero" if k % 2 == 0 else "hierro", Vector3(0, 0, 0.17), Vector3(90, 0, 0))
	_tramo(l, "pata_*", "cuerpo", Vector3(0.07, -0.13, 0.1), Vector3(-34, 0, 0), 0.2, 0.022, 0.014, "oxido")
	for k in 3:
		_q(l, "garra_*%d" % k, "pata_*", Vector3(0, -0.19, 0), Vector3(-20, 0, 30 * (k - 1)), "cono", [0.003, 0.012, 0.11, 4], "hierro", Vector3(0, -0.045, 0))
	_aro(l, "cabeza", Vector3(0, 0.26, 0), 0.12)


## Dos grilletes de una misma cadena. Uno persigue y el otro escapa; cuando se cansan, cambian.
static func _grillete(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.62, 0))
	for lado in 2:
		var g := "gemelo_%s" % ("i" if lado == 0 else "d")
		var s := -1 if lado == 0 else 1
		var mat := "acero" if lado == 0 else "oxido"
		_q(l, g, "cadera", Vector3(0.42 * s, 0, 0.16 * s), Vector3(0, 14 * s, 0))
		for j in 5: # la U del grillete, con la curva para arriba
			_q(l, "%s_u%d" % [g, j], g, Vector3(sin(deg_to_rad(-72.0 + 36.0 * j)) * 0.25, 0.1 + cos(deg_to_rad(-72.0 + 36.0 * j)) * 0.25, 0), Vector3(0, 0, 72 - 36 * j), "capsula", [0.075, 0.24], mat, NULO, Vector3(0, 0, 90))
		for j in 2:
			var x := -0.26 + 0.52 * j
			_q(l, "%s_pata%d" % [g, j], g, Vector3(x, 0.16, 0), NULO, "cono", [0.075, 0.07, 0.62, 9], mat, Vector3(0, -0.3, 0))
			_q(l, "%s_oreja%d" % [g, j], "%s_pata%d" % [g, j], Vector3(0, -0.62, 0), NULO, "esfera", [0.13, 0.24], mat)
		_q(l, "%s_perno" % g, g, Vector3(0, -0.46, 0), NULO, "cono", [0.05, 0.05, 0.78, 9], "laton", NULO, Vector3(0, 0, 90))
		_q(l, "%s_tuerca" % g, "%s_perno" % g, Vector3(0.4, 0, 0), NULO, "cono", [0.09, 0.09, 0.08, 6], "hierro", NULO, Vector3(0, 0, 90))
		_q(l, "%s_globo" % g, "%s_perno" % g, Vector3(0, 0.02, 0), NULO, "esfera", [0.14], "hueso")
		_q(l, "%s_ojo" % g, "%s_globo" % g, Vector3(0, 0.02, -0.1), NULO, "esfera", [0.07], "sur" if lado == 0 else "norte")
		_q(l, "%s_parpado" % g, "%s_globo" % g, Vector3(0, 0.03, 0.01), Vector3(26, 0, 0), "esfera", [0.152, 0.16], mat, Vector3(0, 0.07, 0))
	for k in 5: # cuelga entre los dos y ninguno la alcanza
		_q(l, "eslabon_%d" % k, "cadera", Vector3(-0.2 + 0.1 * k, 0.3 - 0.09 * (2 - absi(k - 2)), -0.08 + 0.04 * k), Vector3(0, 0, 26 * signf(k - 2)), "toro", [0.04, 0.082], "hierro", NULO, Vector3(90 * (k % 2), 0, 0), Vector3(1.35, 1, 1))
	_aro(l, "cadera", Vector3(0, 0.84, 0), 0.2)


## Se arrancó sola del casco. Tiene un hueco con clavos donde iba el mascarón y se lo muestra a todo el que mire.
static func _proa(l: Array) -> void:
	_q(l, "casco", "raiz", Vector3(0, 0.6, 0), Vector3(4, 0, 0), "caja", [0.16, 0.2, 1.5], "viga", Vector3(0, -0.42, 0.1))
	_q(l, "roda", "casco", Vector3(0, 0.08, -0.72), Vector3(-20, 0, 0), "caja", [0.15, 1.34, 0.2], "viga")
	for k in 5: # tracas: cada una sale un poco más que la de abajo
		_q(l, "traca_*%d" % k, "casco", Vector3(0.03, -0.38 + 0.21 * k, -0.7 - 0.045 * k), Vector3(0, -15 - 3.5 * k, 16), "caja", [0.055, 0.225, 1.5 - 0.1 * ((k * 2) % 3)], ["brea", "brea", "tabla", "tabla_roja", "tabla"][k], Vector3(0.02, 0, 0.72))
	_q(l, "cubierta", "casco", Vector3(0, 0.44, 0.08), NULO, "prisma", [0.86, 1.4, 0.05], "tabla_vieja", NULO, Vector3(-90, 0, 0))
	_q(l, "regala_*", "casco", Vector3(0.04, 0.56, -0.86), Vector3(0, -29, 0), "caja", [0.1, 0.08, 1.5], "caoba", Vector3(0, 0, 0.74))
	_q(l, "baupres", "casco", Vector3(0, 0.6, -0.78), Vector3(20, 0, 0), "cono", [0.085, 0.045, 1.15, 9], "viga", Vector3(0, 0, -0.42), Vector3(-90, 0, 0))
	_q(l, "zuncho", "baupres", Vector3(0, 0, -0.62), Vector3(90, 0, 0), "toro", [0.045, 0.085], "laton")
	_q(l, "foque", "baupres", Vector3(0, 0.02, -0.5), Vector3(0, 0, 0), "prisma", [0.6, 0.6, 0.018], "vela_sucia", Vector3(0, 0.26, 0.1), Vector3(0, 90, 0))
	_q(l, "escoben_*", "traca_*3", Vector3(0.04, 0.0, 0.3), Vector3(0, 0, 90), "toro", [0.07, 0.12], "oxido")
	_q(l, "ojo_*", "escoben_*", NULO, NULO, "esfera", [0.075, 0.06], "ojo_rojo")
	_q(l, "hueco", "roda", Vector3(0, 0.3, -0.09), NULO, "caja", [0.26, 0.36, 0.08], "forro")
	for k in 3:
		_q(l, "clavo_*%d" % k, "hueco", Vector3(0.1, -0.13 + 0.13 * k, -0.03), Vector3(0, -12, 0), "cono", [0.016, 0.003, 0.16, 5], "acero", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "belfo", "roda", Vector3(0, -0.12, -0.1), Vector3(8, 0, 0), "caja", [0.24, 0.08, 0.1], "caoba")
	_q(l, "mandibula", "roda", Vector3(0, -0.2, -0.08), Vector3(-12, 0, 0), "caja", [0.2, 0.09, 0.16], "tabla_roja")
	_q(l, "brazo_*", "casco", Vector3(0.42, 0.42, -0.16), Vector3(-26, 0, 40), "cono", [0.035, 0.035, 1.1, 8], "tabla_vieja", Vector3(0, -0.33, 0))
	_q(l, "pala_*", "brazo_*", Vector3(0, -0.84, 0), NULO, "caja", [0.05, 0.46, 0.2], "tabla_roja", Vector3(0, -0.14, 0))
	_q(l, "tolete_*", "brazo_*", NULO, NULO, "toro", [0.04, 0.08], "laton")
	for k in 3:
		_q(l, "cuaderna_*%d" % k, "casco", Vector3(0.04, -0.42, 0.24 + 0.24 * k), Vector3(0, 0, -30), "caja", [0.08, 0.92 - 0.18 * k, 0.08], "astilla", Vector3(0, 0.4 - 0.08 * k, 0))
	for k in 3:
		_q(l, "astilla_%d" % k, "casco", Vector3(-0.1 + 0.1 * k, -0.4 + 0.05 * (k % 2), 0.8), Vector3(10 - 14 * k, 8 - 8 * k, 0), "cono", [0.05, 0.004, 0.42, 4], "astilla", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "cabo", "baupres", Vector3(0, -0.03, -0.3), Vector3(-20, 0, 0), "cono", [0.016, 0.016, 0.46, 5], "cabo", Vector3(0, -0.22, 0))
	_q(l, "gaza", "cabo", Vector3(0, -0.48, 0), NULO, "toro", [0.05, 0.08], "cabo", NULO, Vector3(90, 0, 0))
	_aro(l, "casco", Vector3(0, 1.0, -0.1), 0.28)


## De día hace de saco. De noche descose las orillas, se sacude la sal y sale a planear por el techo de la bodega.
static func _raya(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.4, 0), NULO, "esfera", [0.42, 0.3], "arpillera", NULO, NULO, Vector3(1, 1, 1.35))
	_q(l, "lomo", "cuerpo", Vector3(0, 0.1, 0.04), NULO, "esfera", [0.24, 0.18], "arpillera", NULO, NULO, Vector3(1, 1, 1.6))
	for k in 4:
		_q(l, "costura_%d" % k, "cuerpo", Vector3(0, 0.19 - 0.012 * absi(2 * k - 3), -0.24 + 0.17 * k), Vector3(0, 20 - 40 * (k % 2), 0), "caja", [0.16, 0.02, 0.025], "cabo_negro")
	_q(l, "boca", "cuerpo", Vector3(0, -0.05, -0.48), NULO, "caja", [0.34, 0.07, 0.16], "forro")
	_q(l, "cuerno_*", "cuerpo", Vector3(0.2, -0.01, -0.44), Vector3(0, 10, 0), "cono", [0.07, 0.03, 0.34, 7], "arpillera", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "borla_*", "cuerno_*", Vector3(0, 0, -0.3), NULO, "esfera", [0.045, 0.07], "cabo")
	_q(l, "ojo_*", "cuerpo", Vector3(0.27, 0.07, -0.36), NULO, "esfera", [0.045], "norte")
	_q(l, "ala_*", "cuerpo", Vector3(0.28, 0.02, 0), Vector3(0, 0, 6), "caja", [0.44, 0.07, 0.86], "arpillera", Vector3(0.2, 0, 0.02))
	_q(l, "vuelo_*", "ala_*", Vector3(0.4, 0, 0), Vector3(0, -8, 6), "prisma", [0.8, 0.6, 0.05], "arpillera", Vector3(0.28, 0, 0.04), Vector3(90, 0, -90))
	_q(l, "remate_*", "vuelo_*", Vector3(0.54, 0, 0.05), Vector3(0, -20, 8), "cono", [0.05, 0.005, 0.3, 6], "cabo", Vector3(0.12, 0, 0), Vector3(0, 0, -90))
	for k in 3:
		_q(l, "puntada_*%d" % k, "ala_*", Vector3(0.1 + 0.13 * k, 0.03, 0.42), Vector3(0, 10 * k, 0), "caja", [0.02, 0.02, 0.12], "cabo_negro")
		_q(l, "sal_*%d" % k, "ala_*", Vector3(0.08 + 0.15 * k, 0.05, -0.2 + 0.2 * k), Vector3(10 * k, 30 * k, 0), "caja", [0.09, 0.07, 0.09], "sal")
	_q(l, "sello", "lomo", Vector3(0, 0.08, 0.1), NULO, "cono", [0.12, 0.12, 0.03, 14], "tabla_roja")
	_q(l, "branquia_*a", "cuerpo", Vector3(0.18, -0.12, -0.12), Vector3(0, 0, 10), "caja", [0.14, 0.03, 0.025], "forro")
	_q(l, "branquia_*b", "cuerpo", Vector3(0.18, -0.125, 0.0), Vector3(0, 0, 10), "caja", [0.14, 0.03, 0.025], "forro")
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.02, 0.52) if k == 0 else Vector3(0, 0, 0.23), NULO, "cono", [0.05 - 0.006 * k, 0.044 - 0.006 * k, 0.26, 7], "cabo", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "garfio", "cola_4", Vector3(0, 0, 0.23), NULO, "cono", [0.02, 0.02, 0.18, 6], "hierro", Vector3(0, 0, 0.06), Vector3(90, 0, 0))
	_q(l, "curva_garfio", "garfio", Vector3(0, 0.07, 0.13), NULO, "toro", [0.05, 0.085], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "punta_garfio", "curva_garfio", Vector3(0, 0.05, -0.05), Vector3(-50, 0, 0), "cono", [0.022, 0.002, 0.14, 5], "acero", Vector3(0, 0.05, 0))
	_aro(l, "lomo", Vector3(0, 0.3, 0), 0.24)


## De ocho vientos le quedan cinco. En la grieta por donde se fueron los otros tres todavía sopla.
static func _rosa(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 1.02, 0), NULO, "cono", [0.36, 0.36, 0.14, 20], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "aro_eje", "eje", Vector3(0, 0, -0.03), NULO, "toro", [0.31, 0.4], "verdin", NULO, Vector3(90, 0, 0))
	_q(l, "caratula", "eje", Vector3(0, 0, -0.08), NULO, "cono", [0.28, 0.28, 0.03, 18], "papel", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "caratula", Vector3(0.11, 0.06, -0.02), Vector3(0, 0, -10), "esfera", [0.045, 0.08], "sur")
	_q(l, "nariz", "caratula", Vector3(0, -0.02, -0.03), NULO, "prisma", [0.06, 0.18, 0.04], "tabla_roja")
	_q(l, "boca", "caratula", Vector3(0.02, -0.14, -0.018), Vector3(0, 0, 8), "caja", [0.2, 0.03, 0.02], "brea")
	for k in 5: # los vientos que quedan; el 1 y el 4 son los que pisan
		var ang: float = [0.0, 145.0, 90.0, 45.0, 215.0][k]
		var largo: float = [0.86, 0.94, 0.8, 0.52, 0.94][k]
		_q(l, "viento_%d" % k, "eje", Vector3(sin(deg_to_rad(ang)) * 0.3, cos(deg_to_rad(ang)) * 0.3, 0), Vector3(0, 0, -ang))
		_q(l, "claro_%d" % k, "viento_%d" % k, Vector3(-0.065, -0.04, 0), Vector3(0, 0, -5), "prisma", [0.16, largo, 0.09], "bronce", Vector3(0, largo * 0.5, 0))
		_q(l, "sombra_%d" % k, "viento_%d" % k, Vector3(0.065, -0.04, 0), Vector3(0, 0, 5), "prisma", [0.16, largo, 0.09], "verdin", Vector3(0, largo * 0.5, 0))
		_q(l, "letra_%d" % k, "viento_%d" % k, Vector3(0, 0.12, -0.05), NULO, "cono", [0.06, 0.06, 0.03, 10], "laton", NULO, Vector3(90, 0, 0))
	for k in 3: # muñones de los que se fueron
		var ang2: float = [270.0, 315.0, 180.0][k]
		_q(l, "munon_%d" % k, "eje", Vector3(sin(deg_to_rad(ang2)) * 0.36, cos(deg_to_rad(ang2)) * 0.36, 0), Vector3(0, 0, -ang2), "caja", [0.2, 0.14, 0.09], "oxido")
		_q(l, "filo_%d" % k, "munon_%d" % k, Vector3(0.03, 0.1, 0), Vector3(0, 0, 16 - 14 * k), "prisma", [0.09, 0.16, 0.07], "oxido")
	_q(l, "grieta_0", "eje", Vector3(-0.16, 0.12, -0.085), Vector3(0, 0, 50), "caja", [0.035, 0.3, 0.04], "norte")
	_q(l, "grieta_1", "eje", Vector3(-0.3, 0.17, -0.055), Vector3(0, 0, 96), "caja", [0.03, 0.18, 0.05], "norte")
	_q(l, "grieta_2", "eje", Vector3(-0.05, 0.0, -0.092), Vector3(0, 0, 14), "caja", [0.025, 0.16, 0.03], "norte")
	_q(l, "flor", "viento_0", Vector3(0, 0.8, 0), NULO, "prisma", [0.16, 0.2, 0.06], "laton")
	_q(l, "petalo_*", "flor", Vector3(0.06, -0.04, 0), Vector3(0, 0, -46), "cono", [0.045, 0.006, 0.2, 6], "laton", Vector3(0, 0.08, 0))
	_q(l, "contrapeso", "eje", Vector3(0, 0, 0.13), NULO, "cono", [0.2, 0.12, 0.16, 12], "plomo", NULO, Vector3(90, 0, 0))
	_q(l, "taco_1", "viento_1", Vector3(0, 0.84, 0), NULO, "esfera", [0.075, 0.12], "hierro")
	_q(l, "taco_4", "viento_4", Vector3(0, 0.84, 0), NULO, "esfera", [0.075, 0.12], "hierro")
	_aro(l, "flor", Vector3(0, 0.26, 0), 0.17)


## Una sierra de aserradero que aprendió a reptar. No hace ruido: se lo fue guardando, diente por diente.
static func _sierra(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.24, 0.1), NULO, "caja", [0.05, 0.3, 0.4], "acero")
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0, -0.18), Vector3(38, 0, 0), "caja", [0.05, 0.3, 0.42], "acero", Vector3(0, 0, -0.18))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0, -0.36), Vector3(22, 0, 0), "caja", [0.05, 0.28, 0.42], "acero", Vector3(0, 0, -0.18))
	_q(l, "cuello_2", "cuello_1", Vector3(0, 0, -0.36), Vector3(-16, 0, 0), "caja", [0.05, 0.27, 0.4], "acero", Vector3(0, 0, -0.17))
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0, 0.18 if k == 0 else 0.33), Vector3(0, 26 * (1 if k % 2 == 0 else -1), 0), "caja", [0.05, 0.3 - 0.012 * k, 0.38], "acero" if k % 2 == 1 else "oxido", Vector3(0, 0, 0.165))
	for q: Array in [["cuerpo", 0.0], ["cuello_0", -0.18], ["cuello_1", -0.18], ["cuello_2", -0.18], ["cola_0", 0.165], ["cola_1", 0.165], ["cola_2", 0.165], ["cola_3", 0.165]]:
		var tramo: String = q[0]
		for j in 2:
			_q(l, "diente_%s_%d" % [tramo, j], tramo, Vector3(0, 0.17, q[1] - 0.09 + 0.18 * j), Vector3(0, 7 - 14 * j, 0), "prisma", [0.17, 0.17, 0.045], "acero", NULO, Vector3(0, 90, 0))
	_q(l, "cabeza", "cuello_2", Vector3(0, 0, -0.34), Vector3(-44, 0, 0), "caja", [0.28, 0.16, 0.34], "caoba", Vector3(0, 0, -0.12))
	_q(l, "hocico", "cabeza", Vector3(0, -0.01, -0.28), NULO, "prisma", [0.28, 0.24, 0.13], "caoba", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.09, -0.02), Vector3(-16, 0, 0), "caja", [0.22, 0.05, 0.44], "hierro", Vector3(0, -0.02, -0.2))
	for k in 4:
		_q(l, "colmillo_*%d" % k, "mandibula", Vector3(0.09, 0.02, -0.1 - 0.09 * k), NULO, "cono", [0.02, 0.002, 0.09, 4], "acero")
	_q(l, "ojo_*", "cabeza", Vector3(0.12, 0.08, -0.16), NULO, "esfera", [0.04], "ojo")
	_q(l, "remache_*", "cabeza", Vector3(0.14, 0.0, -0.03), NULO, "cono", [0.045, 0.045, 0.04, 8], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "tapon_*", "cabeza", Vector3(0.14, 0.02, 0.03), Vector3(0, 0, -90), "cono", [0.05, 0.02, 0.1, 8], "sal", Vector3(0, 0.02, 0))
	_q(l, "asa", "cola_4", Vector3(0, 0.0, 0.34), NULO, "toro", [0.09, 0.15], "caoba", Vector3(0, 0, 0.1), Vector3(0, 0, 90))
	_q(l, "aserrin", "cuerpo", Vector3(0, -0.17, 0.1), NULO, "esfera", [0.2, 0.12], "astilla", NULO, NULO, Vector3(1, 1, 1.5))
	_aro(l, "cabeza", Vector3(0, 0.3, -0.05), 0.17)


## Gusano de casco, gordo de comer quillas. Lo que deja atrás es una galería y un polvo que alumbra.
static func _teredo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, 0.5), Vector3(-10, 0, 0), "esfera", [0.36, 0.68], "gusano")
	for k in 5:
		_q(l, "anillo_%d" % k, "cuerpo" if k == 0 else "anillo_%d" % (k - 1), Vector3(0, 0.2, -0.24) if k == 0 else Vector3(0, 0.23, 0), Vector3([26, 0, -12, -26, -34][k], 0, 0), "esfera", [0.345 - 0.022 * k, 0.4], "gusano" if k % 2 == 1 else "gusano_rosa", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "anillo_4", Vector3(0, 0.27, 0), Vector3(-18, 0, 0), "esfera", [0.22, 0.36], "gusano_rosa", Vector3(0, 0.06, 0))
	_q(l, "valva_*", "cabeza", Vector3(0.05, 0.14, 0), Vector3(0, 0, -10), "esfera", [0.24, 0.4], "hueso", Vector3(0.06, 0.05, 0), NULO, Vector3(0.62, 1, 1))
	for k in 3:
		_q(l, "estria_*%d" % k, "valva_*", Vector3(0.07, -0.05 + 0.1 * k, 0), Vector3(0, 0, 90), "toro", [0.15 - 0.025 * k, 0.185 - 0.025 * k], "acero", Vector3(0, -0.02 * k, 0), NULO, Vector3(1, 1, 1))
	_q(l, "broca", "cabeza", Vector3(0, 0.26, 0), NULO, "cono", [0.12, 0.01, 0.34, 8], "acero", Vector3(0, 0.13, 0))
	for k in 3:
		_q(l, "filete_%d" % k, "broca", Vector3(0, 0.04 + 0.085 * k, 0), Vector3(14, 0, 0), "toro", [0.075 - 0.02 * k, 0.12 - 0.025 * k], "laton")
	_q(l, "ojo_*a", "cabeza", Vector3(0.12, 0.06, -0.17), NULO, "esfera", [0.036], "sur")
	_q(l, "ojo_*b", "cabeza", Vector3(0.06, -0.02, -0.2), NULO, "esfera", [0.024], "sur")
	_q(l, "patita_*a", "anillo_2", Vector3(0.24, 0.1, -0.16), Vector3(-40, 0, -30), "cono", [0.004, 0.03, 0.2, 5], "hueso_viejo", Vector3(0, -0.08, 0))
	_q(l, "patita_*b", "anillo_3", Vector3(0.22, 0.1, -0.15), Vector3(-40, 0, -30), "cono", [0.004, 0.03, 0.18, 5], "hueso_viejo", Vector3(0, -0.07, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, -0.05, 0.28), Vector3(6, 0, 0), "esfera", [0.29, 0.52], "gusano_rosa", Vector3(0, 0, 0.12))
	_q(l, "cola_1", "cola_0", Vector3(0, -0.04, 0.32), NULO, "esfera", [0.22, 0.4], "gusano", Vector3(0, -0.01, 0.1))
	_q(l, "sifon_*", "cola_1", Vector3(0.07, 0.0, 0.26), Vector3(20, 14, 0), "cono", [0.06, 0.035, 0.34, 7], "gusano_rosa", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "paleta_*", "cola_1", Vector3(0.17, 0.02, 0.16), Vector3(0, 24, 0), "prisma", [0.12, 0.3, 0.03], "hueso", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "collar", "anillo_1", Vector3(0, 0.12, 0), Vector3(6, 0, 4), "caja", [0.94, 0.1, 0.62], "viga") # el tablón que se está comiendo
	_q(l, "mordisco", "collar", Vector3(0.44, 0.0, -0.1), Vector3(0, 30, 0), "caja", [0.2, 0.09, 0.26], "tabla_vieja")
	for k in 4:
		_q(l, "polvillo_%d" % k, "collar", Vector3(-0.34 + 0.21 * k, 0.06, -0.24 + 0.1 * (k % 2)), NULO, "esfera", [0.045, 0.06], "polvillo")
	_aro(l, "broca", Vector3(0, 0.5, 0), 0.18)


## Se soltó en plena virada y siguió virando. Va de cabilla en cabilla, siempre un cuarto antes de donde querías ir.
static func _timon(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 1.1, 0))
	_q(l, "rueda", "eje", NULO, NULO, "toro", [0.62, 0.76], "caoba", NULO, Vector3(90, 0, 0))
	_q(l, "llanta", "rueda", Vector3(0, 0, -0.045), NULO, "toro", [0.66, 0.72], "laton", NULO, Vector3(90, 0, 0))
	for k in 8:
		_q(l, "radio_%d" % k, "rueda", Vector3(0, 0, 0), Vector3(0, 0, 45 * k), "cono", [0.034, 0.045, 0.56, 7], "tabla", Vector3(0, -0.4, 0))
		_q(l, "cabilla_%d" % k, "radio_%d" % k, Vector3(0, -0.74, 0), NULO, "cono", [0.045, 0.03, 0.3, 8], "caoba", Vector3(0, -0.14, 0))
		_q(l, "pomo_%d" % k, "cabilla_%d" % k, Vector3(0, -0.3, 0), NULO, "esfera", [0.05], "laton" if k % 4 == 0 else "caoba")
	_q(l, "maza", "eje", NULO, NULO, "cono", [0.2, 0.22, 0.24, 14], "viga", NULO, Vector3(90, 0, 0))
	_q(l, "tapa", "maza", Vector3(0, 0, -0.13), NULO, "cono", [0.18, 0.14, 0.05, 14], "laton", NULO, Vector3(-90, 0, 0))
	_q(l, "ojo", "tapa", Vector3(0, 0, -0.03), NULO, "esfera", [0.1, 0.16], "norte")
	_q(l, "pupila", "ojo", Vector3(0, 0, -0.085), NULO, "caja", [0.022, 0.12, 0.03], "forro")
	_q(l, "parpado", "tapa", Vector3(0, 0.03, -0.02), Vector3(24, 0, 0), "esfera", [0.125, 0.14], "bronce", Vector3(0, 0.05, 0))
	_q(l, "barron", "eje", Vector3(0, 0.0, 0.14), NULO, "cono", [0.07, 0.07, 0.4, 10], "hierro", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "mecha", "barron", Vector3(0, 0, 0.3), Vector3(8, 0, 0), "caja", [0.12, 1.5, 0.13], "viga", Vector3(0, -0.16, 0))
	_q(l, "pala_timon", "mecha", Vector3(0, -0.42, 0.05), NULO, "caja", [0.08, 0.86, 0.44], "tabla_vieja", Vector3(0, 0, 0.24))
	for k in 3:
		_q(l, "herraje_%d" % k, "pala_timon", Vector3(0, -0.32 + 0.32 * k, 0.16), NULO, "caja", [0.11, 0.07, 0.5], "oxido")
	_q(l, "guardin_*", "maza", Vector3(0.12, 0.1, 0.06), Vector3(-30, 0, 30), "cono", [0.02, 0.02, 0.64, 5], "cabo", Vector3(0, -0.3, 0))
	_q(l, "alga", "pala_timon", Vector3(0, -0.42, 0.3), Vector3(14, 0, 0), "caja", [0.03, 0.3, 0.1], "alga", Vector3(0, -0.08, 0))
	_aro(l, "eje", Vector3(0, 1.24, 0), 0.2)


## Estuvo colgada cuarenta días sin viento. El día cuarenta y uno tomó aire por su cuenta y todavía lo tiene adentro.
static func _vela(l: Array) -> void:
	_q(l, "verga", "raiz", Vector3(0, 2.15, 0), NULO, "cono", [0.055, 0.055, 1.9, 9], "viga", NULO, Vector3(0, 0, 90))
	_q(l, "penol_*", "verga", Vector3(0.95, 0, 0), NULO, "cono", [0.055, 0.02, 0.2, 9], "laton", Vector3(0.06, 0, 0), Vector3(0, 0, -90))
	_q(l, "racamento", "verga", Vector3(0, 0, 0.02), Vector3(0, 0, 90), "toro", [0.05, 0.1], "hierro")
	_q(l, "mastelero", "verga", Vector3(0, -0.1, 0.12), Vector3(5, 0, 0), "cono", [0.05, 0.04, 1.7, 8], "viga", Vector3(0, 0.0, 0))
	_q(l, "gratil", "verga", Vector3(0, -0.04, -0.02), Vector3(6, 0, 0), "caja", [1.64, 0.36, 0.05], "vela", Vector3(0, -0.16, 0))
	_q(l, "bolsa", "gratil", Vector3(0, -0.34, 0), Vector3(2, 0, 0), "esfera", [0.84, 1.16], "vela", Vector3(0, -0.4, -0.02), NULO, Vector3(1, 1, 0.42))
	_q(l, "faja_roja", "bolsa", Vector3(0, -0.4, 0), NULO, "esfera", [0.85, 0.34], "vela_roja", Vector3(0, 0.22, -0.02), NULO, Vector3(0.96, 1, 0.43))
	_q(l, "pujamen", "bolsa", Vector3(0, -0.86, 0), Vector3(-14, 0, 0), "caja", [1.5, 0.52, 0.04], "vela", Vector3(0, -0.18, 0))
	for k in 5:
		_q(l, "jiron_%d" % k, "pujamen", Vector3(-0.6 + 0.3 * k, -0.42, 0), NULO, "prisma", [0.3, 0.36 - 0.08 * (k % 2), 0.03], "vela" if k % 2 == 0 else "vela_sucia", Vector3(0, -0.14 + 0.03 * (k % 2), 0), Vector3(180, 0, 0))
	_q(l, "ojo_*", "bolsa", Vector3(0.27, -0.24, -0.33), Vector3(0, -12, 10), "esfera", [0.1, 0.15], "norte", NULO, NULO, Vector3(1, 1, 0.45))
	_q(l, "ceja_*", "ojo_*", Vector3(0.0, 0.11, 0), Vector3(0, 0, 12), "caja", [0.26, 0.05, 0.05], "vela_sucia")
	_q(l, "boca", "bolsa", Vector3(0, -0.58, -0.33), Vector3(6, 0, 0), "esfera", [0.17, 0.2], "forro", NULO, NULO, Vector3(1, 1, 0.4))
	_q(l, "labio", "boca", Vector3(0, 0, -0.01), NULO, "toro", [0.13, 0.2], "cabo", NULO, Vector3(90, 0, 0))
	for k in 6: # los rizos: donde la achicaban cuando soplaba de más
		_q(l, "rizo_%d" % k, "gratil", Vector3(-0.65 + 0.26 * k, -0.28, -0.04), Vector3(8 * (k % 2), 0, 5 * (k % 3) - 5), "cono", [0.012, 0.012, 0.22, 4], "cabo", Vector3(0, -0.09, 0))
	_q(l, "brazo_*", "verga", Vector3(0.88, -0.03, 0), Vector3(-14, 0, 6), "cono", [0.02, 0.02, 0.66, 5], "cabo", Vector3(0, -0.32, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.64, 0), Vector3(26, 0, -4), "cono", [0.02, 0.02, 0.6, 5], "cabo", Vector3(0, -0.29, 0))
	_q(l, "moton_*", "antebrazo_*", Vector3(0, -0.66, 0), NULO, "esfera", [0.12, 0.3], "caoba", NULO, NULO, Vector3(0.7, 1, 1))
	_q(l, "roldana_*", "moton_*", NULO, NULO, "cono", [0.085, 0.085, 0.19, 12], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "parche", "bolsa", Vector3(-0.42, -0.62, -0.25), Vector3(0, 16, 12), "caja", [0.26, 0.24, 0.05], "vela_ocre")
	_aro(l, "mastelero", Vector3(0, 1.0, 0), 0.22)


## Se quedó de guardia cuando la cofa se dio vuelta. Cuelga de su propio palo y mira la cubierta, que ahora es el fondo.
static func _vigia(l: Array) -> void:
	_q(l, "palo", "raiz", Vector3(0, 2.6, 0), NULO, "cono", [0.07, 0.09, 0.8, 9], "viga")
	_q(l, "zuncho", "palo", Vector3(0, -0.28, 0), NULO, "toro", [0.07, 0.12], "hierro")
	_q(l, "cofa", "palo", Vector3(0, -0.4, 0), NULO, "cono", [0.46, 0.34, 0.5, 14], "tabla", Vector3(0, -0.2, 0))
	for k in 2:
		_q(l, "fleje_%d" % k, "cofa", Vector3(0, -0.06 - 0.3 * k, 0), NULO, "toro", [0.35 + 0.06 * k, 0.42 + 0.07 * k], "oxido")
	_q(l, "piso", "cofa", Vector3(0, 0.05, 0), NULO, "cono", [0.42, 0.42, 0.06, 14], "viga")
	_q(l, "hueco", "cofa", Vector3(0, -0.45, 0), NULO, "cono", [0.42, 0.42, 0.02, 14], "forro")
	for k in 3:
		_q(l, "obenque_%d" % k, "palo", Vector3(0.05 * cos(TAU * k / 3.0), 0.3, 0.05 * sin(TAU * k / 3.0)), Vector3(28 * sin(TAU * k / 3.0) * -1.0, 0, 28 * cos(TAU * k / 3.0)), "cono", [0.012, 0.012, 0.78, 4], "cabo", Vector3(0, -0.38, 0))
	_q(l, "torso", "cofa", Vector3(0, -0.4, 0), NULO, "cono", [0.19, 0.28, 0.56, 12], "marino", Vector3(0, -0.24, 0))
	_q(l, "capote_*", "torso", Vector3(0.18, -0.04, 0.12), Vector3(-10, -16, 14), "prisma", [0.36, 0.72, 0.03], "luto", Vector3(0, -0.3, 0), Vector3(180, 0, 0))
	_q(l, "cabeza", "torso", Vector3(0, -0.58, -0.02), NULO, "esfera", [0.17, 0.32], "gusano", Vector3(0, -0.1, 0))
	_q(l, "gorro", "cabeza", Vector3(0, -0.2, 0.01), NULO, "esfera", [0.18, 0.2], "vela_roja")
	_q(l, "borla", "gorro", Vector3(0, -0.13, 0), NULO, "esfera", [0.055], "sal")
	_q(l, "barba", "cabeza", Vector3(0, 0.0, -0.11), Vector3(12, 0, 0), "prisma", [0.24, 0.26, 0.1], "cabo", Vector3(0, 0.05, 0))
	_q(l, "ojo_i", "cabeza", Vector3(-0.07, -0.11, -0.15), NULO, "esfera", [0.032], "ojo")
	_q(l, "catalejo", "cabeza", Vector3(0.07, -0.11, -0.13), Vector3(-16, 0, 0), "cono", [0.045, 0.055, 0.32, 10], "caoba", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "tubo", "catalejo", Vector3(0, 0, -0.28), NULO, "cono", [0.055, 0.07, 0.28, 10], "laton", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "lente", "tubo", Vector3(0, 0, -0.26), NULO, "esfera", [0.062, 0.05], "sur")
	_tramo(l, "brazo_*", "torso", Vector3(0.24, -0.4, 0), Vector3(-20, 0, 30), 0.34, 0.07, 0.06, "marino")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.32, 0), Vector3(66, 0, -8), 0.32, 0.06, 0.05, "marino")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.33, 0), NULO, "esfera", [0.062, 0.12], "gusano")
	_q(l, "asta_*", "mano_*", Vector3(0, -0.02, 0), Vector3(-60, 0, 0), "cono", [0.014, 0.014, 0.62, 5], "tabla_vieja", Vector3(0, -0.22, 0))
	_q(l, "senal_i", "asta_i", Vector3(0, -0.4, 0.01), NULO, "caja", [0.02, 0.24, 0.3], "vela_roja", Vector3(0, 0, 0.14))
	_q(l, "senal_d", "asta_d", Vector3(0, -0.4, 0.01), NULO, "caja", [0.02, 0.24, 0.3], "vela_ocre", Vector3(0, 0, 0.14))
	_q(l, "cuadro_i", "senal_i", Vector3(0, 0, 0.14), NULO, "caja", [0.026, 0.1, 0.12], "vela")
	_q(l, "cuadro_d", "senal_d", Vector3(0, 0, 0.14), NULO, "caja", [0.026, 0.24, 0.08], "marino")
	_q(l, "gallardete", "palo", Vector3(0, 0.36, 0.04), NULO, "prisma", [0.18, 0.6, 0.015], "sur", Vector3(0, 0, 0.3), Vector3(0, 90, 90))
	_aro(l, "palo", Vector3(0, 0.56, 0), 0.22)


# --- Andares: cada uno camina como puede ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"aguja_boreal": # pivotea de punta en punta, como quien mide una carta
			var mide := func(a: float, gira: float) -> Array:
				return [["pata_i0", Vector3(a, 0, 0), 0.0, 1], ["pata_d0", Vector3(a, 0, 0), 0.33, 1], ["pata_t", Vector3(a, 0, 0), 0.66, 1], ["punta_i0", Vector3(-a * 0.6, 0, 0), 0.2, 1], ["punta_d0", Vector3(-a * 0.6, 0, 0), 0.53, 1],
					["aguja", Vector3(3, gira, 0), 0.0, 1], ["brazo_i", Vector3(0, 0, 5), 0.0, 2], ["brazo_d", Vector3(0, 0, 5), 0.0, 2]]
			return {
				"idle": [3.6, mide.call(0.0, 26.0) + [["aguja", Vector3(0, 7, 0), 0.0, 5], ["cuerpo", Vector3(0, 5, 1), 0.0, 1]]],
				"walk": [1.2, mide.call(15.0, 40.0) + [["cuerpo", Vector3(0, 9, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 3]]],
				"run": [0.62, mide.call(25.0, 14.0) + [["cuerpo", Vector3(-4, 14, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 3]]],
			}
		&"almirante_hueco": # paso de revista: la espalda no se mueve ni cuando el barco se inclina
			return {
				"idle": [3.8, [["torso", Vector3(2, 6, 0), 0.0, 1], ["cabeza", Vector3(0, 28, 0), 0.1, 1], ["cabeza", "p", Vector3(0, 0.04, 0), 0.0, 1], ["bicornio", Vector3(4, 0, 3), 0.2, 1], ["antebrazo_i", Vector3(26, 0, 0), 0.0, 1], ["faldon_i", Vector3(5, 0, 0), 0.0, 2], ["faldon_d", Vector3(5, 0, 0), 0.3, 2]]],
				"walk": [1.3, _bipedo(26, 16) + [["cadera", "p", Vector3(0.02, 0.03, 0), 0.0, 2], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["brazo_d", Vector3(8, 0, 0), 0.0, 1], ["faldon_i", Vector3(12, 0, 0), 0.1, 2], ["faldon_d", Vector3(12, 0, 0), 0.2, 2], ["bicornio", "p", Vector3(0, 0.02, 0), 0.2, 2]]],
				"run": [0.78, _bipedo(40, 30) + [["cadera", "p", Vector3(0.02, 0.06, 0), 0.0, 2], ["torso", Vector3(-12, 5, 0), 0.0, 1], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0.0, 1], ["faldon_i", Vector3(26, 0, 0), 0.1, 2], ["faldon_d", Vector3(26, 0, 0), 0.2, 2], ["cabeza", "p", Vector3(0, 0.03, 0.05), 0.0, 1]]],
			}
		&"ancla_hambre": # clava una uña, levanta la otra; la caña le cuelga entre las patas como una plomada
			var trepa := func(a: float, sube: float) -> Array:
				var o := [["cruz", Vector3(0, a * 0.7, a * 0.45), 0.0, 1], ["cruz", "p", Vector3(0, sube, 0), 0.0, 2], ["brazo_i", Vector3(a, 0, 0), 0.0, 1], ["brazo_d", Vector3(a, 0, 0), 0.5, 1], ["cana", Vector3(a * 0.7, 0, a * -0.5), 0.2, 1], ["cepo", Vector3(0, a, 0), 0.1, 1]]
				return o + _onda("eslabon_%d", 5, Vector3(5, 0, 7), 0.13)
			return {
				"idle": [3.0, trepa.call(3.0, 0.0) + [["mandibula", Vector3(-10, 0, 0), 0.0, 1], ["lengua_0", Vector3(8, 16, 0), 0.0, 2], ["lengua_1", Vector3(16, 12, 0), 0.2, 2]]],
				"walk": [1.4, trepa.call(16.0, 0.06) + [["mandibula", Vector3(-8, 0, 0), 0.0, 2]]],
				"run": [0.8, trepa.call(28.0, 0.12) + [["mandibula", Vector3(-18, 0, 0), 0.0, 1], ["lengua_0", Vector3(0, 26, 0), 0.0, 1]]],
			}
		&"boya_funebre": # se mece sobre un oleaje que quedó en otra parte
			var mece := func(a: float, alto: float) -> Array:
				return [["casco", Vector3(a, 0, a * 0.8), 0.0, 1], ["casco", "p", Vector3(0.05, alto, 0), 0.15, 1], ["campana", Vector3(a * -1.6, 0, a * -1.4), 0.1, 1], ["badajo", Vector3(a * 2.4, 0, a * 2.0), 0.3, 1], ["crespon_i", Vector3(a, 0, 8), 0.2, 2], ["crespon_d", Vector3(a, 0, 8), 0.5, 2],
					["punta_i", Vector3(0, 0, 14), 0.3, 2], ["punta_d", Vector3(0, 0, 14), 0.6, 2]] + _onda("eslabon_%d", 6, Vector3(a * 0.5, 0, 6), 0.1)
			return {
				"idle": [3.4, mece.call(7.0, 0.14)],
				"walk": [2.0, mece.call(12.0, 0.2) + [["parpado_i", Vector3(0, 0, 14), 0.0, 1], ["parpado_d", Vector3(0, 0, -14), 0.0, 1]]],
				"run": [1.1, mece.call(20.0, 0.24) + [["farol", "e", 0.5, 0.0, 2]]],
			}
		&"buzo_seco": # camina por el fondo aunque no haya: levanta la bota, espera, y la deja caer
			return {
				"idle": [3.6, [["torso", "e", 0.05, 0.0, 1], ["cabeza", Vector3(3, 12, 0), 0.0, 1], ["ola", Vector3(0, 0, 14), 0.0, 1], ["ojo", "p", Vector3(0.03, 0, 0.02), 0.0, 1], ["brazo_i", Vector3(4, 0, 4), 0.2, 1], ["brazo_d", Vector3(4, 0, -4), 0.2, 1]] + _onda("manguera_%d", 5, Vector3(6, 4, 0), 0.12)],
				"walk": [1.9, _bipedo(22, 26) + [["cadera", Vector3(0, 8, 6), 0.0, 1], ["cadera", "p", Vector3(0.05, 0.05, 0), 0.0, 2], ["torso", Vector3(6, -8, 0), 0.2, 1], ["brazo_i", Vector3(20, 0, 0), 0.55, 1], ["brazo_d", Vector3(20, 0, 0), 0.05, 1], ["ola", Vector3(0, 0, 24), 0.25, 1]] + _onda("manguera_%d", 5, Vector3(9, 6, 0), 0.12)],
				"run": [1.15, _bipedo(32, 34) + [["cadera", Vector3(0, 12, 8), 0.0, 1], ["cadera", "p", Vector3(0.06, 0.1, 0), 0.0, 2], ["torso", Vector3(-10, -10, 0), 0.2, 1], ["brazo_i", Vector3(36, 0, 0), 0.55, 1], ["brazo_d", Vector3(36, 0, 0), 0.05, 1], ["ola", Vector3(0, 0, 34), 0.25, 1]] + _onda("manguera_%d", 5, Vector3(14, 8, 0), 0.12)],
			}
		&"cabrestante_viudo": # el tambor gira despacio y las barras lo siguen: hasta quieto está recogiendo
			var recoge := func(a: float) -> Array:
				return [["cuerpo", Vector3(0, a, 0), 0.0, 1], ["chicote_0", Vector3(8, a, 0), 0.1, 1], ["chicote_1", Vector3(14, 0, 8), 0.25, 1], ["velo", Vector3(3, 0, 3), 0.0, 1], ["cola_velo", Vector3(12, 0, 5), 0.2, 1]]
			return {
				"idle": [4.0, recoge.call(7.0) + [["lagrima_i", "p", Vector3(0, -0.07, 0), 0.0, 1], ["lagrima_d", "p", Vector3(0, -0.07, 0), 0.3, 1], ["alianza", Vector3(60, 0, 0), 0.0, 1]]],
				"walk": [1.3, recoge.call(10.0) + _pasos(3, Vector3(0, 13, 7)) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.6, recoge.call(16.0) + _pasos(3, Vector3(0, 21, 9)) + [["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cola_velo", Vector3(26, 0, 0), 0.0, 2]]],
			}
		&"cajon_naufrago": # salta de esquina en esquina, y en cada salto la tapa se abre a espiar
			var brinca := func(alto: float, abre: float) -> Array:
				return [["caja", "p", Vector3(0, alto, 0), 0.0, 1], ["caja", Vector3(alto * 40.0, 0, alto * 26.0), 0.0, 1], ["tapa", Vector3(-abre, 0, 0), 0.1, 1], ["candado", Vector3(26, 0, 14), 0.0, 1], ["brazo_i", Vector3(abre * 0.8, 0, 0), 0.0, 1], ["brazo_d", Vector3(abre * 0.8, 0, 0), 0.3, 1]]
			return {
				"idle": [2.8, brinca.call(0.0, 12.0) + [["ojo_i", "p", Vector3(0.04, 0, 0), 0.0, 1], ["ojo_d", "p", Vector3(0.04, 0, 0), 0.0, 1], ["mano_i", Vector3(16, 0, 0), 0.0, 3], ["mano_d", Vector3(16, 0, 0), 0.4, 3]]],
				"walk": [0.9, brinca.call(0.16, 16.0)],
				"run": [0.56, brinca.call(0.34, 28.0) + [["antebrazo_i", Vector3(30, 0, 0), 0.0, 1], ["antebrazo_d", Vector3(30, 0, 0), 0.0, 1]]],
			}
		&"carena_hueso": # cruje en orden, de proa a popa, y las costillas respiran sin pulmones
			var respira := func(a: float, veces: int) -> Array:
				var o := [["cola_0", Vector3(4, 12, 0), 0.1, 1], ["cola_1", Vector3(5, 18, 0), 0.25, 1], ["palo", Vector3(0, 0, 3), 0.2, 1], ["jiron", Vector3(18, 0, 8), 0.0, 2]]
				for k in 5:
					o.append(["costilla_i%d" % k, Vector3(0, 0, a), k * 0.1, veces])
					o.append(["costilla_d%d" % k, Vector3(0, 0, -a), k * 0.1, veces])
				return o
			return {
				"idle": [4.2, respira.call(6.0, 1) + [["cuello", Vector3(5, 14, 0), 0.0, 1], ["mandibula", Vector3(-8, 0, 0), 0.0, 1]]],
				"walk": [1.7, respira.call(5.0, 1) + _pasos(2, Vector3(20, 0, 0)) + [["cana_i0", Vector3(-14, 0, 0), 0.25, 1], ["cana_d0", Vector3(-14, 0, 0), 0.75, 1], ["quilla", Vector3(0, 0, 4), 0.0, 1], ["cuello", Vector3(7, 0, 0), 0.0, 2]]],
				"run": [0.9, respira.call(10.0, 2) + _pasos(2, Vector3(34, 0, 0)) + [["cana_i1", Vector3(-22, 0, 0), 0.25, 1], ["cana_d1", Vector3(-22, 0, 0), 0.75, 1], ["quilla", Vector3(5, 0, 5), 0.0, 1], ["quilla", "p", Vector3(0, 0.1, 0), 0.0, 1], ["mandibula", Vector3(-16, 0, 0), 0.0, 1]]],
			}
		&"cometa_jarcia": # cabecea contra una racha que solo ella siente; la cola escribe ochos
			var remonta := func(a: float, alto: float) -> Array:
				return _onda("cola_%d", 6, Vector3(a * 0.4, 0, a), 0.13) + [["cruz", Vector3(a * 0.4, 0, a * 0.7), 0.0, 1], ["cruz", "p", Vector3(0.12, alto, 0), 0.1, 1], ["travesano_i", Vector3(0, a * 0.6, 0), 0.0, 2], ["travesano_d", Vector3(0, a * -0.6, 0), 0.0, 2], ["hilo_0", Vector3(a, 0, 8), 0.0, 1], ["hilo_1", Vector3(a * 1.5, 0, 12), 0.2, 1],
					["garra_i", Vector3(20, 0, 0), 0.0, 2], ["garra_d", Vector3(20, 0, 0), 0.4, 2]]
			return {
				"idle": [2.8, remonta.call(9.0, 0.16)],
				"walk": [1.6, remonta.call(14.0, 0.2) + [["cruz", Vector3(-6, 0, 0), 0.0, 1]]],
				"run": [0.85, remonta.call(22.0, 0.22) + [["cruz", Vector3(-16, 0, 0), 0.0, 1], ["pano_alto_i", "e", 0.08, 0.0, 3], ["pano_alto_d", "e", 0.08, 0.2, 3]]],
			}
		&"farol_abismal": # la luz va adelante, muy quieta; el resto del pez es lo que no se ve
			var nada := func(a: float, veces: int) -> Array:
				return [["cola_0", Vector3(0, a, 0), 0.0, veces], ["cola_1", Vector3(0, a * 1.4, 0), 0.2, veces], ["cuerpo", Vector3(0, a * -0.25, 0), 0.0, veces], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 1], ["aleta_i", Vector3(0, 0, 18), 0.0, veces], ["aleta_d", Vector3(0, 0, -18), 0.0, veces],
					["farol", Vector3(10, 0, 8), 0.1, 1], ["llama", "e", 0.35, 0.0, 3], ["cana_1", Vector3(7, 5, 0), 0.0, 1]]
			return {
				"idle": [3.2, nada.call(12.0, 1) + [["mandibula", Vector3(-12, 0, 0), 0.0, 1], ["globo_i", Vector3(0, 20, 0), 0.0, 1], ["globo_d", Vector3(0, 20, 0), 0.4, 1]]],
				"walk": [1.5, nada.call(22.0, 1) + [["mandibula", Vector3(-7, 0, 0), 0.0, 2]]],
				"run": [0.7, nada.call(34.0, 1) + [["mandibula", Vector3(-20, 0, 0), 0.0, 1], ["cana_0", Vector3(12, 0, 0), 0.0, 1]]],
			}
		&"gaviota_clavos": # cada aletazo suena a caja de ferramientas
			var bate := func(a: float, veces: int) -> Array:
				return [["ala_i", Vector3(0, 0, a), 0.0, veces], ["ala_d", Vector3(0, 0, -a), 0.0, veces], ["punta_i", Vector3(0, 0, a * 0.7), 0.18, veces], ["punta_d", Vector3(0, 0, a * -0.7), 0.18, veces], ["cuerpo", "p", Vector3(0, 0.16, 0), 0.25, 1], ["pata_i", Vector3(10, 0, 0), 0.0, 1], ["pata_d", Vector3(10, 0, 0), 0.4, 1]]
			return {
				"idle": [1.8, bate.call(26.0, 2) + [["cabeza", Vector3(0, 34, 0), 0.0, 1], ["mandibula", Vector3(-14, 0, 0), 0.0, 2]]],
				"walk": [1.2, bate.call(34.0, 2) + [["cuerpo", Vector3(0, 0, 10), 0.0, 1]]],
				"run": [0.64, bate.call(48.0, 2) + [["cuerpo", Vector3(-12, 0, 14), 0.0, 1], ["cuello", Vector3(-18, 0, 0), 0.0, 1]]],
			}
		&"grillete_gemelo": # uno salta, el otro llega adonde estaba; nunca pisan juntos
			var persigue := func(largo: float, alto: float, gira: float) -> Array:
				return [["gemelo_i", "p", Vector3(0, alto, largo), 0.0, 1], ["gemelo_d", "p", Vector3(0, alto, largo), 0.5, 1], ["gemelo_i", Vector3(gira, 0, 0), 0.0, 1], ["gemelo_d", Vector3(gira, 0, 0), 0.5, 1], ["gemelo_i_globo", Vector3(0, 30, 0), 0.0, 1], ["gemelo_d_globo", Vector3(0, 30, 0), 0.5, 1]] + _onda("eslabon_%d", 5, Vector3(10, 0, 16), 0.15)
			return {
				"idle": [2.8, persigue.call(0.0, 0.0, 0.0) + [["gemelo_i", Vector3(0, 14, 3), 0.0, 1], ["gemelo_d", Vector3(0, 14, 3), 0.4, 1], ["gemelo_i_parpado", Vector3(-22, 0, 0), 0.0, 3], ["gemelo_d_parpado", Vector3(-22, 0, 0), 0.5, 2]]],
				"walk": [1.0, persigue.call(0.24, 0.14, 12.0)],
				"run": [0.5, persigue.call(0.4, 0.26, 24.0)],
			}
		&"proa_huerfana": # rema en seco: hunde la quilla, tira de los remos y aparece un metro más allá
			var rema := func(a: float, avanza: float) -> Array:
				return [["brazo_i", Vector3(a, 0, 0), 0.0, 1], ["brazo_d", Vector3(a, 0, 0), 0.0, 1], ["brazo_i", Vector3(0, 0, a * -0.3), 0.25, 1], ["brazo_d", Vector3(0, 0, a * 0.3), 0.25, 1], ["pala_i", Vector3(0, a, 0), 0.25, 1], ["pala_d", Vector3(0, a, 0), 0.25, 1], ["casco", "p", Vector3(0, avanza * 0.3, avanza), 0.0, 1],
					["foque", Vector3(0, 12, 6), 0.0, 2], ["cabo", Vector3(14, 0, 14), 0.1, 1]]
			return {
				"idle": [3.6, rema.call(7.0, 0.0) + [["casco", Vector3(2, 6, 4), 0.0, 1], ["mandibula", Vector3(-10, 0, 0), 0.0, 1]]],
				"walk": [1.5, rema.call(24.0, 0.14) + [["casco", Vector3(4, 0, 3), 0.1, 1]]],
				"run": [0.8, rema.call(38.0, 0.24) + [["casco", Vector3(7, 0, 5), 0.1, 1], ["mandibula", Vector3(-16, 0, 0), 0.0, 1]]],
			}
		&"raya_bodega": # la ola le nace en el lomo y se le va por la punta de las alas
			var planea := func(a: float) -> Array:
				return [["ala_i", Vector3(0, 0, a), 0.0, 1], ["ala_d", Vector3(0, 0, -a), 0.0, 1], ["vuelo_i", Vector3(0, 0, a * 1.2), 0.82, 1], ["vuelo_d", Vector3(0, 0, a * -1.2), 0.82, 1], ["remate_i", Vector3(0, 0, a), 0.66, 1], ["remate_d", Vector3(0, 0, -a), 0.66, 1], ["cuerpo", "p", Vector3(0, 0.15, 0), 0.25, 1]] + _onda("cola_%d", 5, Vector3(6, 10, 0), 0.14)
			return {
				"idle": [3.0, planea.call(13.0) + [["cuerno_i", Vector3(0, 10, 0), 0.0, 2], ["cuerno_d", Vector3(0, -10, 0), 0.0, 2]]],
				"walk": [1.8, planea.call(20.0) + [["cuerpo", Vector3(4, 0, 6), 0.0, 1]]],
				"run": [0.9, planea.call(30.0) + [["cuerpo", Vector3(-8, 0, 10), 0.0, 1]]],
			}
		&"rosa_hendida": # va de punta en punta y el lado roto siempre queda corto
			var rueda := func(a: float, alto: float) -> Array:
				return [["eje", Vector3(0, a * 0.8, a), 0.0, 1], ["eje", "p", Vector3(0, alto, 0), 0.0, 2], ["viento_1", Vector3(0, 0, a * -0.7), 0.0, 1], ["viento_4", Vector3(0, 0, a * -0.7), 0.0, 1], ["viento_0", Vector3(0, 0, a * 0.5), 0.2, 1], ["contrapeso", Vector3(0, 0, a * -2.0), 0.0, 1]]
			return {
				"idle": [3.4, rueda.call(3.0, 0.0) + [["caratula", Vector3(0, 0, 10), 0.0, 1], ["viento_2", Vector3(0, 10, 0), 0.0, 2], ["grieta_0", "e", 0.5, 0.0, 2], ["grieta_1", "e", 0.5, 0.3, 2]]],
				"walk": [1.3, rueda.call(12.0, 0.07)],
				"run": [0.7, rueda.call(20.0, 0.16) + [["viento_2", Vector3(0, 24, 0), 0.0, 1], ["viento_3", Vector3(0, -24, 0), 0.0, 1]]],
			}
		&"sierra_sorda": # va y viene un palmo antes de avanzar, como si cortara el piso
			var serrucha := func(ancho: float, corre: float, veces: int) -> Array:
				return _onda("cola_%d", 5, Vector3(0, ancho, 0), 0.18) + [["cuerpo", "p", Vector3(0, 0, corre), 0.0, veces], ["cuello_0", Vector3(3, ancho * 0.5, 0), 0.0, 1], ["cuello_1", Vector3(5, ancho * -0.6, 0), 0.15, 1], ["cabeza", Vector3(0, ancho * 0.4, 4), 0.3, 1], ["asa", Vector3(0, 0, 14), 0.0, 1]]
			return {
				"idle": [3.0, serrucha.call(8.0, 0.0, 1) + [["mandibula", Vector3(-10, 0, 0), 0.0, 1], ["cabeza", Vector3(6, 0, 12), 0.0, 1]]],
				"walk": [1.1, serrucha.call(16.0, 0.09, 2)],
				"run": [0.55, serrucha.call(24.0, 0.15, 2) + [["mandibula", Vector3(-18, 0, 0), 0.0, 1]]],
			}
		&"teredo_lunar": # se encoge de atrás para adelante; la broca no para nunca
			var repta := func(a: float, veces: int) -> Array:
				var o := [["cuerpo", "e", a, 0.0, veces], ["cola_0", "e", a, 0.75, veces], ["cola_1", "e", a, 0.5, veces], ["broca", Vector3(0, 70, 0), 0.0, 2], ["valva_i", Vector3(0, 0, 9), 0.0, 2], ["valva_d", Vector3(0, 0, -9), 0.0, 2], ["patita_ia", Vector3(24, 0, 0), 0.0, 3], ["patita_da", Vector3(24, 0, 0), 0.3, 3], ["patita_ib", Vector3(24, 0, 0), 0.5, 3], ["patita_db", Vector3(24, 0, 0), 0.8, 3]]
				for k in 4:
					o.append(["polvillo_%d" % k, "p", Vector3(0, 0.2, 0), k * 0.23, 1])
				return o + _onda("anillo_%d", 5, Vector3(a * 40.0, 0, a * 30.0), 0.14)
			return {
				"idle": [3.2, repta.call(0.07, 1) + [["cabeza", Vector3(0, 0, 14), 0.0, 1], ["sifon_i", Vector3(0, 12, 0), 0.0, 2], ["sifon_d", Vector3(0, -12, 0), 0.3, 2]]],
				"walk": [1.4, repta.call(0.13, 1) + [["cuerpo", "p", Vector3(0, 0.0, 0.08), 0.0, 1]]],
				"run": [0.75, repta.call(0.2, 1) + [["cuerpo", "p", Vector3(0, 0.02, 0.15), 0.0, 1], ["anillo_1", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"timon_suelto": # rueda de una cabilla a la otra y la pala le corrige la cola
			var vira := func(a: float, alto: float) -> Array:
				return [["rueda", Vector3(0, 0, a), 0.0, 1], ["eje", "p", Vector3(a * 0.012, alto, 0), 0.0, 2], ["eje", Vector3(0, a * 0.4, a * -0.15), 0.25, 1], ["mecha", Vector3(0, a, 0), 0.1, 1], ["alga", Vector3(10, 0, 14), 0.0, 2], ["pupila", "p", Vector3(0.03, 0, 0), 0.0, 1], ["guardin_i", Vector3(10, 0, 6), 0.0, 2], ["guardin_d", Vector3(10, 0, 6), 0.3, 2]]
			return {
				"idle": [3.4, vira.call(9.0, 0.0) + [["parpado", Vector3(-20, 0, 0), 0.0, 3]]],
				"walk": [1.4, vira.call(24.0, 0.03)],
				"run": [0.7, vira.call(42.0, 0.06) + [["eje", Vector3(-8, 0, 0), 0.0, 1]]],
			}
		&"vela_despierta": # toma aire, se infla y el aire la lleva; los jirones llegan después
			var infla := func(a: float, corre: float) -> Array:
				return _onda("jiron_%d", 5, Vector3(a * 90.0, 0, 6), 0.17) + [["bolsa", "e", a, 0.0, 1], ["boca", "e", a * 2.5, 0.5, 1], ["pujamen", Vector3(a * 60.0, 0, 0), 0.2, 1], ["verga", Vector3(0, corre, corre * 0.5), 0.0, 1], ["verga", "p", Vector3(0.05, corre * 0.012, 0), 0.0, 1], ["brazo_i", Vector3(corre * 2.0, 0, 5), 0.1, 1], ["brazo_d", Vector3(corre * 2.0, 0, 5), 0.6, 1], ["antebrazo_i", Vector3(corre, 0, 0), 0.2, 1], ["antebrazo_d", Vector3(corre, 0, 0), 0.7, 1]] \
					+ _onda("rizo_%d", 6, Vector3(18, 0, 0), 0.1)
			return {
				"idle": [3.6, infla.call(0.12, 3.0)],
				"walk": [1.7, infla.call(0.16, 7.0) + [["gratil", Vector3(-6, 0, 0), 0.0, 1]]],
				"run": [0.95, infla.call(0.24, 11.0) + [["gratil", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"vigia_inverso": # se hamaca del cielo; el cuerpo cuelga y la vista queda clavada en vos
			var cuelga := func(a: float, corre: float) -> Array:
				return [["palo", Vector3(corre, 0, a), 0.0, 1], ["palo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["torso", Vector3(corre * 0.6, 0, a * 0.8), 0.15, 1], ["cabeza", Vector3(corre * -0.6, a, 0), 0.3, 1], ["capote_i", Vector3(10, 0, 6), 0.2, 2], ["capote_d", Vector3(10, 0, 6), 0.5, 2], ["gallardete", Vector3(0, 26, 0), 0.0, 2], ["borla", "p", Vector3(0.02, 0.02, 0), 0.0, 1]]
			return {
				"idle": [3.4, cuelga.call(6.0, 2.0) + [["tubo", "p", Vector3(0, 0, 0.08), 0.0, 1], ["cabeza", Vector3(0, 22, 0), 0.0, 1], ["antebrazo_i", Vector3(12, 0, 0), 0.0, 1]]],
				"walk": [1.8, cuelga.call(11.0, 6.0) + [["brazo_i", Vector3(14, 0, 0), 0.0, 1], ["brazo_d", Vector3(14, 0, 0), 0.5, 1]]],
				"run": [1.0, cuelga.call(8.0, 18.0) + [["brazo_i", Vector3(34, 0, 0), 0.0, 1], ["brazo_d", Vector3(34, 0, 0), 0.0, 1]]],
			}
	return {}


# --- Golpes: el gesto que avisa el ataque. La clave más fuerte cae cuando termina el windup de data. ---

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"aguja_boreal": # miente con el norte y pincha con el sur / la aguja se vuelve loca y se clava de golpe
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.45, {"cuerpo": Vector3(10, -24, 0), "aguja": Vector3(0, 60, 0)}], [0.7, {"cuerpo": Vector3(-28, 0, 0), "aguja": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.02, -0.25)}], [0.95, {"cuerpo": Vector3(-24, 30, 0), "aguja": Vector3(0, -130, 0), "p:cuerpo": Vector3(0, 0, -0.25)}], [1.5, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.3, {"aguja": Vector3(0, 100, 0)}], [0.55, {"aguja": Vector3(0, -20, 12), "p:aguja": Vector3(0, 0.1, 0)}], [0.8, {"aguja": Vector3(0, -110, 0), "p:aguja": Vector3(0, 0.16, 0)}], [1.1, {"aguja": Vector3(-24, 0, 0), "p:aguja": Vector3(0, 0.05, -0.1), "cuerpo": Vector3(-12, 0, 0)}], [1.7, {"aguja": Vector3(-24, 0, 0), "cuerpo": Vector3(-10, 0, 0)}], [2.2, {}]]]
		&"almirante_hueco": # amaga, estocada y pomo / levanta el sable y lo baja: fuego
			o["attack_a"] = [1.7, [[0.0, {}], [0.5, {"torso": Vector3(8, -26, 0), "brazo_d": Vector3(-34, 0, 20), "antebrazo_d": Vector3(80, 0, 0)}], [0.8, {"torso": Vector3(-18, 22, 0), "brazo_d": Vector3(74, 0, 0), "antebrazo_d": Vector3(-14, 0, 0), "p:cadera": Vector3(0, -0.07, -0.3), "muslo_d": Vector3(48, 0, 0), "pierna_d": Vector3(-34, 0, 0), "muslo_i": Vector3(-26, 0, 0)}],
				[1.1, {"torso": Vector3(-10, 10, 0), "brazo_d": Vector3(50, 0, 0), "antebrazo_d": Vector3(60, 0, 0), "p:cadera": Vector3(0, -0.06, -0.2), "muslo_d": Vector3(26, 0, 0), "pierna_d": Vector3(-20, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.5, {"brazo_i": Vector3(70, 0, 0), "antebrazo_i": Vector3(50, 0, 0), "cabeza": Vector3(0, -20, 0)}], [0.95, {"brazo_d": Vector3(140, 0, 10), "antebrazo_d": Vector3(-20, 0, 0), "torso": Vector3(10, 0, 0), "p:cabeza": Vector3(0, 0.12, 0)}], [1.3, {"brazo_d": Vector3(60, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "torso": Vector3(-14, 0, 0), "brazo_i": Vector3(-20, 0, -30)}],
				[2.1, {"brazo_d": Vector3(56, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "torso": Vector3(-10, 0, 0), "brazo_i": Vector3(-16, 0, -30)}], [2.8, {}]]]
		&"ancla_hambre": # cierra las dos uñas como quien aplaude / se para en una uña y tira la caña al cielo
			hit = "cruz"
			o["attack_a"] = [1.6, [[0.0, {}], [0.45, {"cruz": Vector3(16, 0, 0), "brazo_i": Vector3(30, 0, -26), "brazo_d": Vector3(30, 0, 26), "mandibula": Vector3(-26, 0, 0)}], [0.75, {"cruz": Vector3(-22, 0, 0), "p:cruz": Vector3(0, 0.05, -0.2), "brazo_i": Vector3(50, 0, 34), "brazo_d": Vector3(50, 0, -34), "mandibula": Vector3(-34, 0, 0), "lengua_0": Vector3(-10, 0, 0)}], [1.0, {"cruz": Vector3(-10, 0, 0), "brazo_i": Vector3(30, 0, 24), "brazo_d": Vector3(30, 0, -24)}], [1.6, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"cana": Vector3(-36, 0, 0), "cruz": Vector3(18, 0, 0), "p:cruz": Vector3(0, -0.14, 0)}], [1.2, {"cana": Vector3(104, 0, 0), "cruz": Vector3(-10, 0, 0), "p:cruz": Vector3(0, 0.22, 0), "mandibula": Vector3(-30, 0, 0), "eslabon_0": Vector3(20, 0, 0)}], [1.9, {"cana": Vector3(96, 0, 0), "cruz": Vector3(-14, 0, 0), "mandibula": Vector3(-30, 0, 0)}], [2.6, {}]]]
		&"boya_funebre": # dos campanadas / se da vuelta despacio, como si se hundiera para arriba
			hit = "casco"
			o["attack_a"] = [1.7, [[0.0, {}], [0.5, {"casco": Vector3(0, 0, -34), "campana": Vector3(0, 0, 50), "badajo": Vector3(0, 0, 30)}], [0.8, {"casco": Vector3(0, 0, 30), "campana": Vector3(0, 0, -50), "badajo": Vector3(0, 0, -40), "e:campana": Vector3(1.15, 1.15, 1.15)}], [1.15, {"casco": Vector3(0, 0, -22), "campana": Vector3(0, 0, 46), "badajo": Vector3(0, 0, 36), "e:campana": Vector3(1.1, 1.1, 1.1)}], [1.7, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"casco": Vector3(50, 0, 0), "p:casco": Vector3(0, 0.2, 0)}], [1.2, {"casco": Vector3(150, 0, 0), "p:casco": Vector3(0, 0.55, 0), "eslabon_0": Vector3(-30, 0, 0), "eslabon_1": Vector3(-30, 0, 0)}], [2.0, {"casco": Vector3(150, 40, 0), "p:casco": Vector3(0, 0.4, 0), "e:farol": Vector3(1.8, 1.8, 1.8)}], [2.35, {"casco": Vector3(60, 0, 0), "p:casco": Vector3(0, 0.2, 0)}], [2.6, {}]]]
		&"buzo_seco": # cabezazo de cobre / abre la válvula y suelta el lastre del cinto
			o["attack_a"] = [1.8, [[0.0, {}], [0.55, {"torso": Vector3(26, 0, 0), "cabeza": Vector3(20, 0, 0), "brazo_i": Vector3(-30, 0, 0), "brazo_d": Vector3(-30, 0, 0)}], [0.85, {"torso": Vector3(-44, 0, 0), "cabeza": Vector3(-26, 0, 0), "p:cadera": Vector3(0, -0.04, -0.28), "ola": Vector3(0, 0, 40), "muslo_d": Vector3(30, 0, 0), "muslo_i": Vector3(-14, 0, 0)}], [1.15, {"torso": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, 0), "ola": Vector3(0, 0, -40)}], [1.8, {}]]]
			o["attack_b"] = [2.5, [[0.0, {}], [0.5, {"brazo_d": Vector3(110, 0, -20), "antebrazo_d": Vector3(70, 0, 0), "cabeza": Vector3(-14, 0, 0)}], [1.1, {"brazo_d": Vector3(150, 0, -10), "antebrazo_d": Vector3(20, 0, 0), "torso": Vector3(18, 0, 0), "brazo_i": Vector3(40, 0, -40), "e:torso": Vector3(1.12, 1.08, 1.12), "p:pesa_1": Vector3(0, -0.12, -0.1)}], [1.8, {"torso": Vector3(12, 0, 0), "brazo_i": Vector3(40, 0, -40), "brazo_d": Vector3(60, 0, 20)}], [2.5, {}]]]
		&"cabrestante_viudo": # un cuarto de vuelta de barras / tensa el cabo hasta que se corta
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.45, {"cuerpo": Vector3(0, 40, 0), "p:cuerpo": Vector3(0, 0.06, 0)}], [0.7, {"cuerpo": Vector3(0, -50, 0), "p:cuerpo": Vector3(0, 0.02, 0), "velo": Vector3(0, 30, 0)}], [1.0, {"cuerpo": Vector3(0, -110, 0), "velo": Vector3(0, 40, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.5, {"cuerpo": Vector3(10, 30, 0), "chicote_0": Vector3(-30, 0, 0), "chicote_1": Vector3(-30, 0, 0)}], [0.95, {"cuerpo": Vector3(16, 60, 0), "p:cuerpo": Vector3(0, 0.05, 0.12), "chicote_0": Vector3(-46, 0, 0), "chicote_1": Vector3(-40, 0, 0)}], [1.2, {"cuerpo": Vector3(-14, -60, 0), "p:cuerpo": Vector3(0, 0.1, -0.1), "chicote_0": Vector3(60, 0, 0), "chicote_1": Vector3(60, 0, 0), "cola_velo": Vector3(50, 0, 0)}], [1.8, {"cuerpo": Vector3(-6, -80, 0), "chicote_0": Vector3(30, 0, 0)}], [2.4, {}]]]
		&"cajon_naufrago": # tapazo / se inclina para un lado y para el otro, y la carga se corre
			hit = "caja"
			o["attack_a"] = [1.2, [[0.0, {}], [0.3, {"tapa": Vector3(-60, 0, 0), "caja": Vector3(12, 0, 0)}], [0.5, {"tapa": Vector3(24, 0, 0), "caja": Vector3(-20, 0, 0), "p:caja": Vector3(0, 0.12, -0.35)}], [0.72, {"tapa": Vector3(-50, 0, 0), "caja": Vector3(-14, 0, 0), "p:caja": Vector3(0, 0.05, -0.25)}], [1.2, {}]]]
			o["attack_b"] = [2.3, [[0.0, {}], [0.55, {"caja": Vector3(0, 0, 22), "p:caja": Vector3(0, 0.18, 0), "tapa": Vector3(-30, 0, 0)}], [1.1, {"caja": Vector3(0, 0, -26), "p:caja": Vector3(0, 0.2, 0), "tapa": Vector3(-70, 0, 0), "brazo_i": Vector3(50, 0, 0), "brazo_d": Vector3(50, 0, 0)}], [1.7, {"caja": Vector3(0, 0, 22), "p:caja": Vector3(0, 0.18, 0), "tapa": Vector3(-60, 0, 0)}], [2.3, {}]]]
		&"carena_hueso": # abre el costillar y abraza / arquea la quilla hasta que cruje en el medio
			hit = "quilla"
			var abre := func(a: float) -> Dictionary:
				var d := {}
				for k in 5:
					d["costilla_i%d" % k] = Vector3(0, 0, a)
					d["costilla_d%d" % k] = Vector3(0, 0, -a)
				return d
			var con := func(pose: Dictionary, mas: Dictionary) -> Dictionary:
				pose.merge(mas)
				return pose
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, con.call(abre.call(30.0), {"quilla": Vector3(18, 0, 0), "p:quilla": Vector3(0, 0.1, 0.1), "pata_i0": Vector3(30, 0, 0), "pata_d0": Vector3(30, 0, 0)})], [0.9, con.call(abre.call(-34.0), {"quilla": Vector3(-8, 0, 0), "p:quilla": Vector3(0, 0, -0.3), "mandibula": Vector3(-30, 0, 0), "cuello": Vector3(-14, 0, 0)})], [1.3, con.call(abre.call(-26.0), {"p:quilla": Vector3(0, 0, -0.2)})], [1.9, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, con.call(abre.call(14.0), {"cuello": Vector3(-34, 0, 0), "cola_0": Vector3(30, 0, 0), "p:quilla": Vector3(0, 0.05, 0)})], [1.4, con.call(abre.call(40.0), {"cuello": Vector3(44, 0, 0), "cola_0": Vector3(-34, 0, 0), "cola_1": Vector3(-24, 0, 0), "p:quilla": Vector3(0, -0.06, 0), "mandibula": Vector3(-34, 0, 0), "palo": Vector3(0, 0, 20)})], [2.2, con.call(abre.call(30.0), {"cuello": Vector3(36, 0, 0), "cola_0": Vector3(-26, 0, 0), "mandibula": Vector3(-30, 0, 0)})], [3.0, {}]]]
		&"cometa_jarcia": # cruza el hilo de lado a lado / se pone de plano y suelta el viento que juntó
			hit = "cruz"
			o["attack_a"] = [1.1, [[0.0, {}], [0.3, {"cruz": Vector3(0, 40, -40), "p:cruz": Vector3(-0.3, 0.2, 0)}], [0.5, {"cruz": Vector3(-30, -30, 44), "p:cruz": Vector3(0.3, -0.2, -0.4), "hilo_0": Vector3(30, 0, 50)}], [0.75, {"cruz": Vector3(-40, 0, 0), "p:cruz": Vector3(0, -0.25, -0.5)}], [1.1, {}]]]
			o["attack_b"] = [2.1, [[0.0, {}], [0.6, {"cruz": Vector3(40, 0, 0), "p:cruz": Vector3(0, 0.4, 0.3), "travesano_i": Vector3(0, 24, 0), "travesano_d": Vector3(0, -24, 0)}], [1.0, {"cruz": Vector3(-30, 0, 0), "p:cruz": Vector3(0, 0.1, -0.2), "travesano_i": Vector3(0, -24, 0), "travesano_d": Vector3(0, 24, 0), "cola_0": Vector3(60, 0, 0), "cola_1": Vector3(30, 0, 0)}], [1.6, {"cruz": Vector3(-20, 0, 8), "p:cruz": Vector3(0, 0.15, -0.1), "cola_0": Vector3(50, 0, 0), "cola_1": Vector3(26, 0, 0)}], [2.1, {}]]]
		&"farol_abismal": # parpadea y ya mordió / apaga el cuerpo, deja la luz quieta y abre todo
			hit = "cuerpo"
			o["attack_a"] = [1.4, [[0.0, {}], [0.4, {"cana_0": Vector3(40, 0, 0), "e:llama": Vector3(2.0, 2.0, 2.0), "mandibula": Vector3(-20, 0, 0)}], [0.6, {"cana_0": Vector3(-20, 0, 0), "e:llama": Vector3(0.2, 0.2, 0.2), "mandibula": Vector3(-46, 0, 0), "cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2)}], [0.85, {"mandibula": Vector3(14, 0, 0), "cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.7)}], [1.4, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"cana_0": Vector3(-30, 0, 0), "cana_1": Vector3(20, 0, 0), "cana_2": Vector3(20, 0, 0), "e:llama": Vector3(1.6, 1.6, 1.6)}], [1.2, {"cana_0": Vector3(-50, 0, 0), "cana_1": Vector3(30, 0, 0), "cana_2": Vector3(30, 0, 0), "e:llama": Vector3(2.4, 2.4, 2.4), "mandibula": Vector3(-50, 0, 0), "belfo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.3)}], [2.05, {"cana_0": Vector3(-40, 0, 0), "cana_1": Vector3(30, 0, 0), "mandibula": Vector3(-46, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.1)}], [2.25, {"mandibula": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [2.6, {}]]]
		&"gaviota_clavos": # remacha con el pico / se sacude y se queda sin clavos
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.25, {"cuello": Vector3(34, 0, 0), "cuerpo": Vector3(20, 0, 0)}], [0.45, {"cuello": Vector3(-50, 0, 0), "cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.35, -0.2)}], [0.58, {"cuello": Vector3(10, 0, 0), "cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.3, -0.2)}], [0.72, {"cuello": Vector3(-50, 0, 0), "cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.35, -0.2)}], [0.85, {"cuello": Vector3(20, 0, 0), "cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, -0.25, -0.2)}], [1.0, {"cuello": Vector3(-56, 0, 0), "cuerpo": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, -0.4, -0.25)}], [1.3, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.5, {"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.5, 0), "ala_i": Vector3(0, 30, 40), "ala_d": Vector3(0, -30, -40)}], [0.9, {"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0.6, 0), "ala_i": Vector3(0, -20, -40), "ala_d": Vector3(0, 20, 40), "punta_i": Vector3(0, 0, -30), "punta_d": Vector3(0, 0, 30)}], [1.3, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.45, 0), "ala_i": Vector3(0, 0, 44), "ala_d": Vector3(0, 0, -44)}], [1.9, {}]]]
		&"grillete_gemelo": # uno se adelanta, el otro cierra / corren en ronda, cada uno para su lado
			hit = "cadera"
			o["attack_a"] = [1.2, [[0.0, {}], [0.3, {"gemelo_i": Vector3(24, 0, 0), "p:gemelo_i": Vector3(0, 0.1, 0.3), "gemelo_d": Vector3(20, 0, 0)}], [0.55, {"gemelo_i": Vector3(-40, -30, 0), "p:gemelo_i": Vector3(0.1, 0.22, -0.9), "gemelo_d": Vector3(-20, 30, 0), "p:gemelo_d": Vector3(-0.1, 0.1, -0.4)}], [0.8, {"gemelo_i": Vector3(0, -50, 0), "p:gemelo_i": Vector3(0.1, 0, -0.8), "gemelo_d": Vector3(0, 50, 0), "p:gemelo_d": Vector3(-0.1, 0, -0.6)}], [1.2, {}]]]
			o["attack_b"] = [2.2, [[0.0, {}], [0.5, {"cadera": Vector3(0, 60, 0), "p:gemelo_i": Vector3(-0.2, 0.1, 0), "p:gemelo_d": Vector3(0.2, 0.1, 0)}], [1.0, {"cadera": Vector3(0, -60, 0), "p:gemelo_i": Vector3(-0.3, 0.3, 0), "p:gemelo_d": Vector3(0.3, 0.3, 0), "gemelo_i": Vector3(-30, 0, 0), "gemelo_d": Vector3(-30, 0, 0)}], [1.6, {"cadera": Vector3(0, 60, 0), "p:gemelo_i": Vector3(-0.2, 0.1, 0), "p:gemelo_d": Vector3(0.2, 0.1, 0)}], [2.2, {}]]]
		&"proa_huerfana": # parte lo que tiene adelante / toma impulso con los dos remos y sale de bolina
			hit = "casco"
			o["attack_a"] = [1.5, [[0.0, {}], [0.45, {"casco": Vector3(24, 0, 0), "p:casco": Vector3(0, 0.3, 0.3), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 0)}], [0.7, {"casco": Vector3(-12, 0, 0), "p:casco": Vector3(0, 0.16, -0.5), "brazo_i": Vector3(-50, 0, 0), "brazo_d": Vector3(-50, 0, 0), "mandibula": Vector3(-24, 0, 0)}], [1.0, {"casco": Vector3(-6, 0, 0), "p:casco": Vector3(0, 0.06, -0.4)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.7, {"casco": Vector3(8, 0, -14), "p:casco": Vector3(0, 0.12, 0.5), "brazo_i": Vector3(60, 0, 0), "brazo_d": Vector3(60, 0, 0)}], [1.3, {"casco": Vector3(-6, 24, 16), "p:casco": Vector3(0, 0.16, -0.4), "brazo_i": Vector3(-50, 0, 0), "brazo_d": Vector3(-50, 0, 0), "foque": Vector3(0, 30, 0)}], [1.75, {"casco": Vector3(-4, -26, -16), "p:casco": Vector3(0, 0.16, -0.3), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 0), "foque": Vector3(0, -30, 0)}], [2.15, {"casco": Vector3(-4, 14, 10), "p:casco": Vector3(0, 0.1, -0.15)}], [2.6, {}]]]
		&"raya_bodega": # aletazo de un lado y del otro / sube, y cuando baja trae la marea
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.35, {"cuerpo": Vector3(0, 0, -40), "ala_i": Vector3(0, 0, -50), "vuelo_i": Vector3(0, 0, -30)}], [0.6, {"cuerpo": Vector3(-10, -24, 40), "ala_i": Vector3(0, 0, 40), "vuelo_i": Vector3(0, 0, 30), "ala_d": Vector3(0, 0, 40), "p:cuerpo": Vector3(0, -0.15, -0.3)}], [0.88, {"cuerpo": Vector3(-10, 24, -40), "ala_d": Vector3(0, 0, -40), "vuelo_d": Vector3(0, 0, -30), "p:cuerpo": Vector3(0, -0.15, -0.3)}], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"cuerpo": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, 0.6, 0.2), "ala_i": Vector3(0, 0, 40), "ala_d": Vector3(0, 0, -40)}], [1.1, {"cuerpo": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.1), "ala_i": Vector3(0, 0, -34), "ala_d": Vector3(0, 0, 34), "vuelo_i": Vector3(0, 0, -30), "vuelo_d": Vector3(0, 0, 30), "cola_0": Vector3(-40, 0, 0)}], [1.8, {"cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "ala_i": Vector3(0, 0, 20), "ala_d": Vector3(0, 0, -20)}], [2.4, {}]]]
		&"rosa_hendida": # clava la punta del este / gira y suelta los cinco vientos que le quedan
			hit = "eje"
			o["attack_a"] = [1.3, [[0.0, {}], [0.35, {"eje": Vector3(0, -40, 20), "viento_2": Vector3(0, -40, 0)}], [0.6, {"eje": Vector3(0, 74, -10), "viento_2": Vector3(0, 0, 0), "e:viento_2": Vector3(1, 1.4, 1), "p:eje": Vector3(0, 0, -0.35)}], [0.9, {"eje": Vector3(0, 60, 0), "p:eje": Vector3(0, 0, -0.2)}], [1.3, {}]]]
			o["attack_b"] = [2.3, [[0.0, {}], [0.45, {"eje": Vector3(0, 0, 60), "p:eje": Vector3(0, 0.35, 0)}], [0.8, {"eje": Vector3(0, 0, -50), "p:eje": Vector3(0, 0.45, 0)}], [1.1, {"eje": Vector3(-16, 0, 0), "p:eje": Vector3(0, 0.3, 0), "e:viento_0": Vector3(1, 1.25, 1), "e:viento_2": Vector3(1, 1.25, 1), "e:viento_3": Vector3(1, 1.3, 1), "e:grieta_0": Vector3(2, 1.2, 2), "e:grieta_1": Vector3(2, 1.2, 2)}], [1.7, {"eje": Vector3(-10, 0, 0), "p:eje": Vector3(0, 0.2, 0), "e:grieta_0": Vector3(1.6, 1.1, 1.6)}], [2.3, {}]]]
		&"sierra_sorda": # va, vuelve, y en las dos corta / se cruza entera y aserra el piso
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.3, {"p:cuerpo": Vector3(0, 0, 0.35), "cuello_0": Vector3(20, 0, 0), "mandibula": Vector3(-30, 0, 0)}], [0.5, {"p:cuerpo": Vector3(0, 0, -0.45), "cuello_0": Vector3(-26, 0, 0), "cuello_1": Vector3(-16, 0, 0), "mandibula": Vector3(-36, 0, 0)}], [0.85, {"p:cuerpo": Vector3(0, 0, 0.1), "cuello_0": Vector3(-20, 0, 0), "cuello_1": Vector3(-12, 0, 0), "mandibula": Vector3(6, 0, 0)}], [1.3, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.5, {"cuerpo": Vector3(0, 60, 0), "cuello_0": Vector3(-14, 20, 0)}], [1.0, {"cuerpo": Vector3(0, 80, 0), "cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-16, 0, 0), "p:cuerpo": Vector3(-0.4, 0, -0.2)}], [1.35, {"cuerpo": Vector3(0, 80, 0), "cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0.4, 0, -0.3)}], [1.7, {"cuerpo": Vector3(0, 80, 0), "cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-16, 0, 0), "p:cuerpo": Vector3(-0.4, 0, -0.4)}], [2.4, {}]]]
		&"teredo_lunar": # se atornilla en el lugar / se zambulle de cabeza y asoma abajo tuyo
			hit = "cuerpo"
			o["attack_a"] = [1.5, [[0.0, {}], [0.4, {"anillo_1": Vector3(20, 0, 0), "anillo_2": Vector3(16, 0, 0), "broca": Vector3(0, 120, 0)}], [0.65, {"anillo_1": Vector3(-20, 0, 0), "anillo_2": Vector3(-22, 0, 0), "anillo_3": Vector3(-14, 0, 0), "broca": Vector3(0, 0, 0), "e:broca": Vector3(1.3, 1.5, 1.3)}], [1.0, {"anillo_1": Vector3(-20, 0, 12), "anillo_2": Vector3(-22, 0, 0), "anillo_3": Vector3(-14, 0, 0), "broca": Vector3(0, -140, 0), "e:broca": Vector3(1.3, 1.5, 1.3)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.6, {"anillo_0": Vector3(14, 0, 0), "anillo_1": Vector3(20, 0, 0), "anillo_2": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0)}], [1.1, {"anillo_0": Vector3(-30, 0, 0), "anillo_1": Vector3(-30, 0, 0), "anillo_2": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.2), "e:cuerpo": Vector3(1.1, 0.85, 1.1)}], [2.0, {"anillo_0": Vector3(-26, 0, 8), "anillo_1": Vector3(-30, 0, 0), "anillo_2": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.2), "cola_0": Vector3(24, 0, 0)}], [2.6, {}]]]
		&"timon_suelto": # atropella, derrapa y pierde una cabilla / todo a la banda
			hit = "eje"
			o["attack_a"] = [1.4, [[0.0, {}], [0.35, {"eje": Vector3(16, 0, 0), "p:eje": Vector3(0, 0.05, 0.2), "rueda": Vector3(0, 0, -40)}], [0.6, {"eje": Vector3(-20, 30, 0), "p:eje": Vector3(0, 0.05, -0.5), "rueda": Vector3(0, 0, 60)}], [0.9, {"eje": Vector3(-8, 60, -14), "p:eje": Vector3(0.2, 0.05, -0.4), "rueda": Vector3(0, 0, 130)}], [1.4, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"rueda": Vector3(0, 0, -110), "mecha": Vector3(0, -40, 0), "eje": Vector3(0, 0, -8), "p:eje": Vector3(0, 0.04, 0)}], [1.1, {"rueda": Vector3(0, 0, 30), "mecha": Vector3(0, 46, 0), "eje": Vector3(-6, 0, 12), "p:eje": Vector3(0, 0.12, 0), "parpado": Vector3(-24, 0, 0)}], [1.7, {"rueda": Vector3(0, 0, 130), "mecha": Vector3(0, 50, 0), "eje": Vector3(-6, 0, 10), "p:eje": Vector3(0, 0.1, 0)}], [2.4, {}]]]
		&"vela_despierta": # envuelve y aprieta / se llena hasta crujir y suelta todo por la boca
			hit = "bolsa"
			o["attack_a"] = [1.5, [[0.0, {}], [0.4, {"brazo_i": Vector3(60, 0, -50), "brazo_d": Vector3(60, 0, 50), "gratil": Vector3(14, 0, 0)}], [0.7, {"brazo_i": Vector3(80, 0, 30), "brazo_d": Vector3(80, 0, -30), "antebrazo_i": Vector3(20, 0, 40), "antebrazo_d": Vector3(20, 0, -40), "gratil": Vector3(26, 0, 0), "pujamen": Vector3(30, 0, 0)}], [1.05, {"brazo_i": Vector3(70, 0, 40), "brazo_d": Vector3(70, 0, -40), "antebrazo_i": Vector3(30, 0, 60), "antebrazo_d": Vector3(30, 0, -60), "gratil": Vector3(10, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [2.6, [[0.0, {}], [0.8, {"e:bolsa": Vector3(1.1, 1.05, 1.9), "gratil": Vector3(-16, 0, 0), "verga": Vector3(0, 0, 0), "brazo_i": Vector3(-30, 0, 0), "brazo_d": Vector3(-30, 0, 0)}], [1.2, {"e:bolsa": Vector3(1.0, 1.0, 0.6), "e:boca": Vector3(1.7, 1.7, 1.7), "gratil": Vector3(22, 0, 0), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 0), "jiron_0": Vector3(50, 0, 0), "jiron_4": Vector3(50, 0, 0)}], [1.9, {"e:bolsa": Vector3(0.95, 1.0, 0.6), "e:boca": Vector3(1.5, 1.5, 1.5), "gratil": Vector3(16, 0, 0), "brazo_i": Vector3(30, 0, 0), "brazo_d": Vector3(30, 0, 0)}], [2.6, {}]]]
		&"vigia_inverso": # tres señales de banderas / extiende el catalejo y da vuelta el horizonte
			o["attack_a"] = [1.6, [[0.0, {}], [0.4, {"brazo_i": Vector3(0, 0, 60), "brazo_d": Vector3(100, 0, 0)}], [0.65, {"brazo_i": Vector3(100, 0, 0), "brazo_d": Vector3(0, 0, -60), "torso": Vector3(20, 0, 0)}], [0.9, {"brazo_i": Vector3(0, 0, -80), "brazo_d": Vector3(0, 0, 80), "torso": Vector3(20, 0, 0)}], [1.15, {"brazo_i": Vector3(120, 0, 0), "brazo_d": Vector3(120, 0, 0), "torso": Vector3(26, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.6, {"p:tubo": Vector3(0, 0, -0.14), "cabeza": Vector3(0, 0, -30), "torso": Vector3(24, 0, 0)}], [1.1, {"p:tubo": Vector3(0, 0, -0.18), "palo": Vector3(0, 0, 60), "p:palo": Vector3(0, 0.1, 0), "cabeza": Vector3(0, 0, 30), "e:lente": Vector3(2, 2, 2)}], [1.7, {"p:tubo": Vector3(0, 0, -0.18), "palo": Vector3(0, 0, -60), "p:palo": Vector3(0, 0.1, 0), "cabeza": Vector3(0, 0, -30), "e:lente": Vector3(2, 2, 2)}], [2.4, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

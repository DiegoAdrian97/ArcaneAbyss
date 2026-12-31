extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Los veinte bichos de El Hielo Prometido (Cordillera de Cristal). Treinta veranos de hielo para nadie, tirados en el mismo barranco:
## el frío se juntó y fue tomando la forma de lo que había en los cajones. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"acero": ["hierro", "c8d2d8", 0.2, 2.4, 1.0, 0.9], "agua_mansa": ["cristal", "7cc0dc", 0.02, 1.4, 0.7, 0.0],
	"ala": ["membrana", "dcf0fc", 0.1, 1.4, 0.42, 0.0], "alambre": ["hierro", "8c989e", 0.3, 2.6, 1.0, 0.9],
	"alce": ["pelaje", "7c5a3e", 0.95, 2.0, 1.0, 0.0], "alce_claro": ["pelaje", "b49a7a", 0.95, 2.2, 1.0, 0.0],
	"alce_osc": ["pelaje", "4c3626", 0.95, 2.0, 1.0, 0.0], "aserrin": ["pelaje", "e4c08c", 1.0, 2.6, 1.0, 0.0],
	"aserrin_osc": ["pelaje", "bc8c54", 1.0, 2.6, 1.0, 0.0], "azul": ["tela", "2c62a8", 0.5, 2.0, 1.0, 0.0],
	"barquillo": ["paja", "d8a050", 0.8, 2.6, 1.0, 0.0], "barquillo_osc": ["paja", "a86c30", 0.8, 2.6, 1.0, 0.0],
	"blanco": ["cera", "f2eee4", 0.5, 2.0, 1.0, 0.0], "budin": ["cera", "f4c87c", 0.35, 1.6, 1.0, 0.0],
	"budin_osc": ["cera", "e09c5c", 0.35, 1.6, 1.0, 0.0], "camaron": ["piel_bicho", "f0906c", 0.35, 1.8, 1.0, 0.0],
	"camaron_claro": ["piel_bicho", "f8c4a8", 0.4, 2.0, 1.0, 0.0], "camaron_osc": ["piel_bicho", "cc5a40", 0.35, 2.0, 1.0, 0.0],
	"camisa": ["tela", "a8b4bc", 0.95, 2.0, 1.0, 0.0], "caramelo": ["cera", "a8541c", 0.1, 1.8, 0.92, 0.0],
	"cedro": ["madera_viga", "9a6038", 0.7, 2.0, 1.0, 0.0], "chocolate": ["cera", "5c3420", 0.45, 1.6, 1.0, 0.0],
	"corcho": ["corteza", "c89a68", 0.95, 2.6, 1.0, 0.0], "corte": ["madera_tabla", "f0d6a4", 0.8, 2.8, 1.0, 0.0],
	"crema": ["cera", "f8ecd0", 0.55, 1.6, 1.0, 0.0], "cromo": ["hierro", "e6ecf0", 0.08, 1.6, 1.0, 1.0],
	"cuadrille": ["tela", "d47a78", 0.9, 2.4, 1.0, 0.0], "cuerno": ["colmillo", "e4d8b8", 0.4, 2.2, 1.0, 0.0],
	"cuero": ["cuero", "7a4c2e", 0.6, 2.2, 1.0, 0.0], "duela": ["madera_viga", "7e5836", 0.65, 1.8, 1.0, 0.0],
	"enlozado": ["cera", "f4f6f6", 0.15, 1.4, 1.0, 0.0], "escarcha": ["nieve", "e2f0fa", 0.8, 2.2, 1.0, 0.0],
	"estano": ["hierro", "aab2b6", 0.42, 2.0, 1.0, 0.75], "foca": ["cuero", "6c7c8a", 0.3, 1.8, 1.0, 0.0],
	"foca_clara": ["cuero", "b4c0c8", 0.4, 1.8, 1.0, 0.0], "frutilla": ["cera", "ee7a8c", 0.5, 1.8, 1.0, 0.0],
	"gloton": ["pelaje", "5a4232", 0.95, 2.0, 1.0, 0.0], "gloton_osc": ["pelaje", "32261e", 0.95, 2.2, 1.0, 0.0],
	"goma": ["cuero", "b4443c", 0.55, 1.8, 1.0, 0.0], "goma_osc": ["cuero", "8a302c", 0.55, 1.8, 1.0, 0.0],
	"guinda": ["cera", "c01c2c", 0.12, 2.0, 1.0, 0.0], "herrumbre": ["hierro", "94502c", 0.85, 2.6, 1.0, 0.3],
	"hielo": ["hielo", "bfe4f6", 0.08, 1.4, 0.72, 0.0], "hielo_vivo": ["hielo", "8cd0f4", 0.05, 1.8, 0.85, 0.0],
	"hierro": ["hierro", "4a5056", 0.5, 2.4, 1.0, 0.85], "hojalata": ["hierro", "9ab0ba", 0.35, 1.8, 1.0, 0.8],
	"hueco": ["tela", "0c1016", 1.0, 2.0, 1.0, 0.0], "jarabe": ["cera", "7c1c3c", 0.1, 2.0, 0.92, 0.0],
	"lana": ["pelaje", "8a5c3c", 1.0, 1.4, 1.0, 0.0], "lana_osc": ["pelaje", "5c3c28", 1.0, 1.6, 1.0, 0.0],
	"laton": ["bronce", "dcae4c", 0.26, 2.0, 1.0, 0.9], "limon": ["cera", "f0e070", 0.5, 1.8, 1.0, 0.0],
	"mercurio": ["cera", "e0221c", 0.2, 2.0, 1.0, 0.0], "narval": ["cuero", "7c90a6", 0.3, 1.4, 1.0, 0.0],
	"narval_claro": ["cuero", "d2dce4", 0.35, 1.4, 1.0, 0.0], "narval_osc": ["cuero", "44566a", 0.3, 1.6, 1.0, 0.0],
	"negro": ["cuero", "1e2226", 0.5, 2.0, 1.0, 0.0], "negro_brillo": ["cuero", "0c0e12", 0.05, 2.0, 1.0, 0.0],
	"nieve": ["nieve", "ffffff", 0.85, 1.6, 1.0, 0.0], "pano": ["tela", "eef2f2", 0.95, 2.0, 1.0, 0.0],
	"pano_azul": ["tela", "34588c", 0.95, 2.0, 1.0, 0.0], "pano_cel": ["tela", "b0d2e2", 0.9, 2.0, 1.0, 0.0],
	"pano_osc": ["tela", "3c4450", 0.95, 2.0, 1.0, 0.0], "papel": ["tela", "f4ead0", 0.95, 2.4, 1.0, 0.0],
	"pelaje": ["pelaje", "c8d4de", 0.95, 1.8, 1.0, 0.0], "pelaje_blanco": ["pelaje", "f0f4f6", 0.95, 2.0, 1.0, 0.0],
	"pelo_claro": ["pelaje", "d0b088", 0.95, 2.2, 1.0, 0.0], "pelusa": ["pelaje", "f0b83c", 1.0, 2.4, 1.0, 0.0],
	"pelusa_osc": ["pelaje", "3a3230", 1.0, 2.4, 1.0, 0.0], "piel": ["piel_bicho", "b89c84", 0.7, 2.0, 1.0, 0.0],
	"piel_fria": ["cuero", "a4b8c8", 0.6, 2.0, 1.0, 0.0], "roble": ["madera_viga", "64442c", 0.5, 1.4, 1.0, 0.0],
	"rojo": ["tela", "c4342c", 0.6, 2.0, 1.0, 0.0], "rosa": ["plumas", "f2a0a4", 0.8, 2.2, 1.0, 0.0],
	"rosa_osc": ["plumas", "d8606c", 0.8, 2.2, 1.0, 0.0], "soda": ["cristal", "9ce0ea", 0.05, 2.0, 0.6, 0.0],
	"soga": ["paja", "c4a266", 0.95, 3.0, 1.0, 0.0], "tabla": ["madera_tabla", "9c7c56", 0.85, 2.0, 1.0, 0.0],
	"tabla_pintada": ["madera_tabla", "eee8d8", 0.5, 1.8, 1.0, 0.0], "uva": ["cera", "7e4cac", 0.5, 1.8, 1.0, 0.0],
	"vapor": ["membrana", "f0f8ff", 0.9, 1.0, 0.3, 0.0], "verde": ["tela", "4a7a38", 0.7, 2.0, 1.0, 0.0],
	"vidrio": ["cristal", "d6ecf4", 0.05, 1.6, 0.4, 0.0], "vidrio_ambar": ["cristal", "b0641c", 0.08, 1.6, 0.62, 0.0],
	"vidrio_soda": ["cristal", "a4dce0", 0.05, 1.6, 0.38, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffd46a", 3.6], "ojo_rojo": ["ff5038", 3.6], "frio": ["8cdcff", 3.8], "frio_luz": ["bce8ff", 1.5], "brillo": ["fff2d0", 3.0], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"abejorro_granizo"]
const RASTREROS: Array[StringName] = [&"foca_barril", &"sorbetera_loca", &"carro_hielero", &"bolsa_fiebre", &"langostino_pica", &"narval_punzon", &"pangolin_rallador", &"budin_temblon", &"armino_aserrin"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "hielo_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"oso_escarchero": _oso(l)
		&"pinguino_sifon": _pinguino(l)
		&"foca_barril": _foca(l)
		&"sorbetera_loca": _sorbetera(l)
		&"barquillo_zancudo": _barquillo(l)
		&"carro_hielero": _carro(l)
		&"alce_serrador": _alce(l)
		&"flamenco_termometro": _flamenco(l)
		&"bolsa_fiebre": _bolsa(l)
		&"frasco_tos": _frasco(l)
		&"mamut_nevera": _mamut(l)
		&"langostino_pica": _langostino(l)
		&"narval_punzon": _narval(l)
		&"pangolin_rallador": _pangolin(l)
		&"abejorro_granizo": _abejorro(l)
		&"repartidor_vacio": _repartidor(l)
		&"dama_compresas": _dama(l)
		&"gloton_granizado": _gloton(l)
		&"budin_temblon": _budin(l)
		&"armino_aserrin": _armino(l)

## Un par de ojos con su aro de latón. `frente`: miran para adelante; si no, uno para cada lado.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", frente := true) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.75, r * 1.25], "laton", NULO, Vector3(90, 0, 0) if frente else Vector3(0, 0, 90))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## Durmió treinta inviernos en el barranco, encima de los cajones. La escarcha le creció sobre el pelo y ya no sabe cuál abriga.
static func _oso(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0.05), NULO, "esfera", [0.46, 0.86], "pelaje", NULO, NULO, Vector3(0.95, 1, 1.45))
	_q(l, "joroba", "cuerpo", Vector3(0, 0.24, -0.3), NULO, "esfera", [0.36, 0.6], "escarcha", NULO, NULO, Vector3(1, 0.9, 1.1))
	_q(l, "grupa", "cuerpo", Vector3(0, 0.02, 0.42), NULO, "esfera", [0.4, 0.76], "pelaje")
	_q(l, "panza", "cuerpo", Vector3(0, -0.2, 0.05), NULO, "esfera", [0.36, 0.5], "pelaje_blanco", NULO, NULO, Vector3(0.9, 1, 1.5))
	for k in 5:
		_q(l, "carambano_%d" % k, "cuerpo", Vector3(-0.24 + 0.12 * k, -0.36, -0.3 + 0.17 * k), Vector3(0, 0, 6 - 3 * k), "cono", [0.004, 0.035, 0.2 + 0.05 * (k % 3), 6], "hielo", Vector3(0, -0.1, 0))
		_q(l, "puas_%d" % k, "joroba", Vector3(-0.2 + 0.1 * k, 0.24 - 0.04 * absf(k - 2.0), 0.04 + 0.06 * (k % 2)), Vector3(-22, 0, 14 - 7 * k), "cono", [0.05, 0.006, 0.24, 5], "hielo", Vector3(0, 0.09, 0))
	_q(l, "cajon", "cuerpo", Vector3(0.06, 0.42, 0.26), Vector3(-10, 14, 8), "caja", [0.46, 0.26, 0.36], "tabla")
	for k in 2:
		_q(l, "fleje_%d" % k, "cajon", Vector3(0, 0, -0.12 + 0.24 * k), NULO, "caja", [0.48, 0.28, 0.035], "hierro")
		_q(l, "barra_%d" % k, "cajon", Vector3(-0.1 + 0.2 * k, 0.15, 0.02), Vector3(4, 8 * k, 3), "caja", [0.17, 0.18, 0.3], "hielo")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.08, -0.56), Vector3(-12, 0, 0), "cono", [0.27, 0.21, 0.32, 12], "pelaje_blanco", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.32), Vector3(14, 0, 0), "esfera", [0.215, 0.38], "pelaje_blanco", NULO, NULO, Vector3(1, 1, 1.08))
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.17), Vector3(-5, 0, 0), "cono", [0.12, 0.085, 0.24, 10], "pelaje_blanco", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.03, -0.2), NULO, "esfera", [0.045, 0.07], "negro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.12, -0.14), Vector3(-10, 0, 0), "caja", [0.13, 0.05, 0.22], "pelaje_blanco", Vector3(0, 0, -0.1))
	_q(l, "colmillo_*", "mandibula", Vector3(0.045, 0.02, -0.18), NULO, "cono", [0.014, 0.002, 0.07, 6], "hielo", Vector3(0, 0.035, 0))
	_q(l, "ceja_*", "cabeza", Vector3(0.09, 0.1, -0.15), Vector3(0, 0, -12), "caja", [0.1, 0.03, 0.05], "escarcha")
	_q(l, "oreja_*", "cabeza", Vector3(0.14, 0.15, 0.02), Vector3(0, 0, -16), "cono", [0.06, 0.05, 0.05, 10], "pelaje", NULO, Vector3(90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.085, 0.05, -0.175), 0.026, "frio")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.27, -0.12, -0.4 + 0.84 * k), Vector3(4 - 8 * k, 0, 2), 0.44, 0.17, 0.125, "pelaje")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.42, 0), Vector3(-8 + 14 * k, 0, -2), 0.36, 0.125, 0.11, "pelaje_blanco")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.38, -0.06), Vector3(4 - 6 * k, 0, 0), "caja", [0.24, 0.1, 0.3], "pelaje_blanco")
		_q(l, "unas_*%d" % k, "garra_*%d" % k, Vector3(0, -0.01, -0.17), NULO, "prisma", [0.2, 0.13, 0.05], "hielo_vivo", NULO, Vector3(-90, 0, 0))
	_q(l, "cola", "grupa", Vector3(0, 0.1, 0.36), NULO, "esfera", [0.09, 0.15], "pelaje_blanco")
	Salon._corona(l, "cabeza", Vector3(0, 0.3, 0), 0.15)


## Vidrio, malla de alambre y un cartucho de gas. Servía la soda en la mesa de los que esperaban el hielo.
static func _pinguino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.6, 0), NULO, "cono", [0.23, 0.2, 0.62, 16], "vidrio_soda")
	_q(l, "agua", "cuerpo", Vector3(0, -0.08, 0), NULO, "cono", [0.19, 0.185, 0.42, 14], "soda")
	for k in 4:
		_q(l, "malla_%d" % k, "cuerpo", Vector3(0, -0.24 + 0.16 * k, 0), NULO, "toro", [0.215 - 0.008 * k, 0.24 - 0.008 * k], "alambre")
	for k in 6:
		_q(l, "alambre_%d" % k, "cuerpo", NULO, Vector3(0, 60 * k, 0), "caja", [0.012, 0.6, 0.012], "alambre", Vector3(0, 0, -0.222))
	for k in 4:
		_q(l, "burbuja_%d" % k, "agua", Vector3(-0.07 + 0.05 * k, -0.1 + 0.07 * k, -0.1 + 0.05 * (k % 2)), NULO, "esfera", [0.018 + 0.006 * (k % 3)], "brillo")
	_q(l, "hombro", "cuerpo", Vector3(0, 0.31, 0), NULO, "cono", [0.2, 0.1, 0.14, 16], "vidrio_soda", Vector3(0, 0.06, 0))
	_q(l, "base", "cuerpo", Vector3(0, -0.32, 0), NULO, "cono", [0.25, 0.23, 0.08, 16], "cromo")
	_q(l, "pechera", "cuerpo", Vector3(0, -0.02, -0.215), Vector3(2, 0, 0), "caja", [0.2, 0.3, 0.02], "papel")
	_q(l, "letra_a", "pechera", Vector3(0, 0.07, -0.012), NULO, "caja", [0.13, 0.03, 0.01], "rojo")
	_q(l, "letra_b", "pechera", Vector3(0, -0.02, -0.012), NULO, "caja", [0.1, 0.02, 0.01], "azul")
	_q(l, "cabeza", "hombro", Vector3(0, 0.17, 0), NULO, "cono", [0.115, 0.1, 0.2, 14], "cromo", Vector3(0, 0.07, 0))
	_q(l, "cresta", "cabeza", Vector3(0, 0.18, 0), NULO, "esfera", [0.1, 0.12], "cromo")
	_q(l, "pico", "cabeza", Vector3(0, 0.08, -0.09), Vector3(-8, 0, 0), "cono", [0.045, 0.03, 0.26, 10], "laton", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "boquilla", "pico", Vector3(0, -0.01, -0.22), NULO, "cono", [0.03, 0.036, 0.07, 8], "laton", Vector3(0, -0.03, 0))
	_q(l, "gota", "boquilla", Vector3(0, -0.08, 0), NULO, "esfera", [0.022, 0.05], "soda")
	_q(l, "palanca", "cabeza", Vector3(0, 0.2, 0.06), Vector3(14, 0, 0), "caja", [0.05, 0.025, 0.34], "cromo", Vector3(0, 0.02, 0.1))
	_q(l, "perno", "cabeza", Vector3(0, 0.19, 0.05), NULO, "cono", [0.02, 0.02, 0.14, 8], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "cartucho", "cabeza", Vector3(0, 0.05, 0.12), Vector3(24, 0, 0), "cono", [0.035, 0.035, 0.18, 10], "rojo", Vector3(0, -0.03, 0.03))
	_ojo(l, "cabeza", Vector3(0.075, 0.13, -0.07), 0.024, "ojo")
	_q(l, "ala_*", "cuerpo", Vector3(0.24, 0.18, 0), Vector3(0, 0, 14), "caja", [0.035, 0.42, 0.17], "hojalata", Vector3(0.01, -0.19, 0))
	_q(l, "punta_*", "ala_*", Vector3(0.01, -0.38, 0.01), Vector3(8, 0, 6), "prisma", [0.16, 0.12, 0.03], "cromo", NULO, Vector3(180, 90, 0))
	_q(l, "pata_*0", "base", Vector3(0.11, -0.03, 0), NULO, "cono", [0.03, 0.035, 0.16, 8], "laton", Vector3(0, -0.08, 0))
	_q(l, "palma_*", "pata_*0", Vector3(0, -0.18, -0.06), NULO, "prisma", [0.2, 0.22, 0.035], "laton", NULO, Vector3(90, 180, 0))
	_q(l, "cola", "base", Vector3(0, 0.04, 0.23), Vector3(-24, 0, 0), "caja", [0.13, 0.03, 0.18], "hojalata", Vector3(0, 0, 0.08))
	Salon._corona(l, "cresta", Vector3(0, 0.14, 0), 0.13)


## Traía el agua de la laguna en un barril puesto. El agua se heló, el barril se le quedó, y ahora rueda mejor que camina.
static func _foca(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.42, 0.05), NULO, "cono", [0.3, 0.3, 0.4, 14], "duela", NULO, Vector3(-90, 0, 0))
	_q(l, "panza_a", "cuerpo", Vector3(0, 0, -0.28), NULO, "cono", [0.3, 0.24, 0.18, 14], "duela", NULO, Vector3(-90, 0, 0))
	_q(l, "panza_b", "cuerpo", Vector3(0, 0, 0.28), NULO, "cono", [0.24, 0.3, 0.18, 14], "duela", NULO, Vector3(-90, 0, 0))
	for k in 4:
		_q(l, "aro_%d" % k, "cuerpo", Vector3(0, 0, -0.33 + 0.22 * k), NULO, "toro", [0.27 + 0.03 * float(k % 3!=0), 0.3 + 0.03 * float(k % 3!=0)], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "tapon", "cuerpo", Vector3(0.12, 0.28, 0.05), Vector3(0, 0, -24), "cono", [0.05, 0.04, 0.08, 10], "corcho", Vector3(0, 0.02, 0))
	_q(l, "canilla", "cuerpo", Vector3(-0.29, -0.02, 0.12), NULO, "cono", [0.025, 0.025, 0.12, 8], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "helada", "cuerpo", Vector3(0, 0.26, 0.18), Vector3(0, 20, 0), "esfera", [0.17, 0.12], "escarcha")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.36), Vector3(34, 0, 0), "cono", [0.22, 0.15, 0.34, 12], "foca", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.32), Vector3(-28, 0, 0), "esfera", [0.17, 0.31], "foca", NULO, NULO, Vector3(1, 1, 1.1))
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.14), NULO, "esfera", [0.09, 0.13], "foca_clara")
	_q(l, "trufa", "hocico", Vector3(0, 0.03, -0.08), NULO, "esfera", [0.032, 0.045], "negro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.1, -0.08), Vector3(-8, 0, 0), "caja", [0.1, 0.03, 0.13], "foca_clara", Vector3(0, 0, -0.05))
	for k in 3:
		_q(l, "bigote_*%d" % k, "hocico", Vector3(0.06, -0.01 - 0.015 * k, -0.05), Vector3(0, -20 - 14 * k, -8 + 8 * k), "cono", [0.005, 0.002, 0.2, 5], "escarcha", Vector3(0.1, 0, 0), Vector3(0, 0, -90))
	_ojo(l, "cabeza", Vector3(0.09, 0.05, -0.12), 0.03, "negro_brillo")
	_q(l, "pelota", "cabeza", Vector3(0, 0.27, -0.05), NULO, "esfera", [0.15], "hielo_vivo")
	_q(l, "costura", "pelota", NULO, Vector3(20, 0, 30), "toro", [0.142, 0.158], "rojo")
	_q(l, "aleta_*0", "cuerpo", Vector3(0.27, -0.12, -0.2), Vector3(0, -14, -34), "caja", [0.34, 0.05, 0.18], "foca", Vector3(0.17, 0, 0))
	_q(l, "dedo_*", "aleta_*0", Vector3(0.33, 0, 0.02), Vector3(0, -18, 0), "prisma", [0.18, 0.16, 0.045], "foca", NULO, Vector3(90, -90, 0))
	_q(l, "cadera", "cuerpo", Vector3(0, -0.04, 0.42), Vector3(6, 0, 0), "cono", [0.2, 0.1, 0.3, 12], "foca", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "cola", "cadera", Vector3(0, 0, 0.28), Vector3(-10, 0, 0), "cono", [0.1, 0.06, 0.16, 10], "foca", Vector3(0, 0, 0.06), Vector3(90, 0, 0))
	_q(l, "timon_*", "cola", Vector3(0.05, 0, 0.12), Vector3(0, 24, 8), "prisma", [0.18, 0.3, 0.05], "foca", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.52, -0.05), 0.13)


## El balde de batir de Hipólita, el primero. Batió treinta años sin parar y en algún momento empezó a batirse sola.
static func _sorbetera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.27, 0.33, 0.56, 16], "duela")
	for k in 3:
		_q(l, "fleje_%d" % k, "cuerpo", Vector3(0, -0.2 + 0.2 * k, 0), NULO, "toro", [0.275 + 0.022 * k, 0.31 + 0.022 * k], "laton")
	_q(l, "hielo_picado", "cuerpo", Vector3(0, 0.27, 0), NULO, "cono", [0.31, 0.29, 0.08, 14], "escarcha")
	for k in 6:
		_q(l, "cascote_%d" % k, "hielo_picado", Vector3(0.23 * sin(k * 1.05), 0.05, 0.23 * cos(k * 1.05)), Vector3(20 * k, 35 * k, 12), "caja", [0.1, 0.09, 0.09], "hielo")
	_q(l, "tacho", "hielo_picado", Vector3(0, 0.04, 0), NULO, "cono", [0.18, 0.18, 0.24, 16], "estano", Vector3(0, 0.1, 0))
	_q(l, "tapa", "tacho", Vector3(0, 0.23, 0), NULO, "cono", [0.195, 0.15, 0.06, 16], "estano", Vector3(0, 0.02, 0))
	_ojo(l, "tacho", Vector3(0.08, 0.12, -0.165), 0.036, "ojo")
	_q(l, "labio", "tacho", Vector3(0, 0.01, -0.18), NULO, "caja", [0.2, 0.03, 0.03], "estano")
	_q(l, "lengua", "tacho", Vector3(0, 0, -0.17), Vector3(-18, 0, 0), "caja", [0.09, 0.02, 0.24], "frutilla", Vector3(0, 0, -0.1))
	_q(l, "baba", "lengua", Vector3(0, -0.02, -0.2), NULO, "esfera", [0.03, 0.09], "frutilla")
	_q(l, "travesano", "tapa", Vector3(0, 0.08, 0), NULO, "caja", [0.7, 0.05, 0.09], "hierro")
	_q(l, "pinon_a", "travesano", Vector3(0, 0.06, 0), NULO, "cono", [0.1, 0.1, 0.04, 10], "hierro")
	_q(l, "pinon_b", "travesano", Vector3(0.24, 0.07, 0), NULO, "cono", [0.09, 0.09, 0.035, 10], "herrumbre", NULO, Vector3(0, 0, 90))
	_q(l, "manija", "travesano", Vector3(0.36, 0.03, 0), NULO, "cono", [0.03, 0.03, 0.14, 8], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "brazo", "manija", Vector3(0.06, 0, 0), NULO, "caja", [0.035, 0.36, 0.05], "hierro", Vector3(0, 0.16, 0))
	_q(l, "puno", "brazo", Vector3(0.06, 0.32, 0), NULO, "cono", [0.035, 0.045, 0.15, 10], "cedro", NULO, Vector3(0, 0, 90))
	_q(l, "paleta_*", "cuerpo", Vector3(0.32, 0.05, 0), Vector3(0, 0, 18), "caja", [0.04, 0.4, 0.1], "cedro", Vector3(0.01, -0.18, 0))
	_q(l, "hoja_*", "paleta_*", Vector3(0.01, -0.4, 0), NULO, "prisma", [0.14, 0.16, 0.035], "estano", NULO, Vector3(180, 90, 0))
	for k in 3:
		_q(l, "pata_%d" % k, "cuerpo", Vector3(0.22 * sin(k * 2.094 + 1.047), -0.24, 0.22 * cos(k * 2.094 + 1.047)), Vector3(0, 120 * k + 60, 0), "cono", [0.04, 0.06, 0.36, 8], "hierro", Vector3(0, -0.16, 0))
		_q(l, "zapata_%d" % k, "pata_%d" % k, Vector3(0, -0.34, 0), NULO, "esfera", [0.065, 0.07], "herrumbre")
	_q(l, "chorro", "cuerpo", Vector3(0.1, 0.1, -0.3), Vector3(6, 0, 4), "caja", [0.05, 0.3, 0.02], "frutilla")
	_q(l, "chorro_b", "cuerpo", Vector3(-0.12, 0.14, -0.29), Vector3(6, 0, -3), "caja", [0.04, 0.2, 0.02], "limon")
	Salon._corona(l, "tapa", Vector3(0, 0.3, 0), 0.16)


## Tres bochas, un cucurucho de pico y dos barquillos larguísimos de patas. Si el sol le da mucho, se apura.
static func _barquillo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.32, 0), NULO, "esfera", [0.27, 0.46], "chocolate")
	_q(l, "bocha", "cuerpo", Vector3(0, 0.27, -0.02), NULO, "esfera", [0.235, 0.42], "crema")
	_q(l, "borde_a", "cuerpo", Vector3(0, 0.12, 0), NULO, "toro", [0.18, 0.27], "chocolate", NULO, NULO, Vector3(1, 0.8, 1))
	_q(l, "cabeza", "bocha", Vector3(0, 0.26, -0.04), NULO, "esfera", [0.2, 0.36], "frutilla")
	_q(l, "borde_b", "bocha", Vector3(0, 0.11, -0.02), NULO, "toro", [0.15, 0.225], "crema", NULO, NULO, Vector3(1, 0.8, 1))
	_q(l, "chorreo_*", "cuerpo", Vector3(0.2, -0.02, -0.16), NULO, "cono", [0.018, 0.035, 0.22, 8], "chocolate", Vector3(0, -0.08, 0))
	_q(l, "gota_*", "chorreo_*", Vector3(0, -0.2, 0), NULO, "esfera", [0.026, 0.06], "chocolate")
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.15), Vector3(-6, 0, 0), "cono", [0.12, 0.008, 0.5, 12], "barquillo", Vector3(0, 0, -0.22), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "panal_%d" % k, "pico", Vector3(0, 0, -0.06 - 0.12 * k), NULO, "toro", [0.088 - 0.029 * k, 0.112 - 0.029 * k], "barquillo_osc", NULO, Vector3(90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.11, 0.07, -0.13), 0.03, "ojo")
	_q(l, "guinda", "cabeza", Vector3(0, 0.2, 0), NULO, "esfera", [0.065], "guinda")
	_q(l, "cabo", "guinda", Vector3(0, 0.05, 0), Vector3(0, 0, 22), "cono", [0.008, 0.006, 0.16, 6], "verde", Vector3(0, 0.07, 0))
	_q(l, "oblea", "cabeza", Vector3(0.06, 0.12, 0.13), Vector3(26, 18, -14), "caja", [0.16, 0.3, 0.02], "barquillo", Vector3(0, 0.12, 0))
	for k in 5:
		_q(l, "confite_%d" % k, "cabeza", Vector3(0.15 * sin(k * 1.3 + 0.6), 0.12, 0.12 * cos(k * 1.3 + 0.6)), Vector3(30 * k, 50 * k, 0), "caja", [0.05, 0.016, 0.016], "azul")
	_q(l, "servilleta", "cuerpo", Vector3(0, -0.05, 0.2), Vector3(24, 0, 0), "prisma", [0.36, 0.3, 0.02], "papel", Vector3(0, -0.02, 0.08), Vector3(180, 0, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.12, -0.18, 0), Vector3(6, 0, 2), 0.6, 0.05, 0.045, "barquillo")
	_q(l, "nudo_*", "pata_*0", Vector3(0, -0.6, 0), NULO, "esfera", [0.062, 0.09], "chocolate")
	_tramo(l, "cana_*0", "nudo_*", NULO, Vector3(-10, 0, -2), 0.52, 0.042, 0.038, "barquillo")
	_q(l, "pie_*", "cana_*0", Vector3(0, -0.53, -0.05), Vector3(4, 0, 0), "prisma", [0.2, 0.24, 0.03], "barquillo_osc", NULO, Vector3(90, 180, 0))
	Salon._corona(l, "guinda", Vector3(0, 0.26, 0), 0.14)


## El primer carro de Telésforo. Lo dejó en el barranco cuando se le partió el eje, y el eje se arregló solo.
static func _carro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.86, 0.1), NULO, "caja", [0.84, 0.6, 1.06], "tabla_pintada")
	_q(l, "techo", "cuerpo", Vector3(0, 0.33, 0), NULO, "caja", [0.94, 0.07, 1.18], "tabla")
	_q(l, "alero_*", "cuerpo", Vector3(0.43, 0.3, 0), Vector3(0, 0, -20), "caja", [0.16, 0.03, 1.18], "tabla")
	_q(l, "nieve_techo", "techo", Vector3(0.06, 0.07, 0.1), NULO, "esfera", [0.4, 0.14], "nieve", NULO, NULO, Vector3(0.95, 1, 1.3))
	_q(l, "franja_*", "cuerpo", Vector3(0.425, 0.06, 0), NULO, "caja", [0.012, 0.16, 0.96], "azul")
	_q(l, "puerta", "cuerpo", Vector3(-0.3, 0, -0.54), NULO, "caja", [0.58, 0.48, 0.05], "tabla_pintada", Vector3(0.29, 0, 0))
	_q(l, "herraje", "puerta", Vector3(0.29, 0.1, -0.035), NULO, "caja", [0.5, 0.05, 0.02], "hierro")
	_q(l, "pestillo", "puerta", Vector3(0.54, 0, -0.04), Vector3(0, 0, 14), "caja", [0.05, 0.16, 0.03], "laton")
	_q(l, "frio", "cuerpo", Vector3(0, -0.02, -0.48), NULO, "caja", [0.66, 0.44, 0.06], "hueco")
	_q(l, "barra_a", "frio", Vector3(-0.15, -0.08, -0.03), NULO, "caja", [0.24, 0.24, 0.1], "hielo")
	_q(l, "barra_b", "frio", Vector3(0.14, -0.06, -0.04), Vector3(0, 0, 6), "caja", [0.22, 0.28, 0.1], "hielo")
	_q(l, "farol_*", "cuerpo", Vector3(0.47, 0.16, -0.5), NULO, "cono", [0.07, 0.06, 0.17, 8], "laton")
	_q(l, "luz_*", "farol_*", Vector3(0, 0, -0.04), NULO, "esfera", [0.055, 0.12], "ojo")
	_q(l, "pescante", "cuerpo", Vector3(0, -0.04, -0.68), NULO, "caja", [0.76, 0.06, 0.24], "cedro")
	_q(l, "eje", "cuerpo", Vector3(0, -0.44, 0.12), NULO, "cono", [0.04, 0.04, 1.06, 8], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "rueda_*", "cuerpo", Vector3(0.52, -0.44, 0.12), NULO, "toro", [0.34, 0.42], "cedro", NULO, Vector3(0, 0, 90))
	_q(l, "masa_*", "rueda_*", NULO, NULO, "cono", [0.08, 0.07, 0.12, 10], "hierro", NULO, Vector3(0, 0, 90))
	for k in 6:
		_q(l, "rayo_*%d" % k, "rueda_*", NULO, Vector3(60 * k, 0, 0), "caja", [0.035, 0.36, 0.05], "cedro", Vector3(0, 0.19, 0))
	_q(l, "vara_*", "cuerpo", Vector3(0.34, -0.26, -0.5), Vector3(-6, -4, 0), "cono", [0.045, 0.03, 1.05, 8], "cedro", Vector3(0, 0, -0.5), Vector3(-90, 0, 0))
	_q(l, "regaton_*", "vara_*", Vector3(0, 0, -1.02), NULO, "cono", [0.036, 0.006, 0.16, 8], "hierro", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "pie_*", "vara_*", Vector3(0, 0, -0.7), Vector3(8, 0, 3), "cono", [0.02, 0.03, 0.36, 8], "cedro", Vector3(0, -0.17, 0))
	_q(l, "campana", "cuerpo", Vector3(0, 0.26, -0.62), NULO, "cono", [0.09, 0.04, 0.11, 12], "laton")
	_q(l, "badajo", "campana", Vector3(0, -0.05, 0), NULO, "esfera", [0.025, 0.06], "hierro")
	_q(l, "cincha_*", "cuerpo", Vector3(0.22, -0.3, -0.55), Vector3(20, 0, 0), "caja", [0.05, 0.34, 0.015], "cuero", Vector3(0, -0.14, 0))
	Salon._corona(l, "techo", Vector3(0, 0.36, 0), 0.2)


## En vez de astas tiene los dos serruchos largos de la cuadrilla, los que se manejan de a dos. Le sobra un mango.
static func _alce(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.28, 0.05), NULO, "cono", [0.27, 0.31, 0.86, 12], "alce", NULO, Vector3(-90, 0, 0))
	_q(l, "grupa", "cuerpo", Vector3(0, 0.0, 0.42), NULO, "esfera", [0.28, 0.54], "alce")
	_q(l, "pecho", "cuerpo", Vector3(0, -0.0, -0.42), NULO, "esfera", [0.32, 0.6], "alce_osc")
	_q(l, "barba_lomo", "cuerpo", Vector3(0, 0.26, -0.36), Vector3(-8, 0, 0), "prisma", [0.12, 0.2, 0.7], "alce_osc")
	_q(l, "manta", "cuerpo", Vector3(0, 0.05, 0.12), NULO, "cono", [0.3, 0.32, 0.4, 14], "pano_azul", NULO, Vector3(-90, 0, 0))
	_q(l, "cuello", "pecho", Vector3(0, 0.16, -0.12), Vector3(-48, 0, 0), "cono", [0.2, 0.14, 0.56, 12], "alce_osc", Vector3(0, 0.24, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.54, -0.02), Vector3(26, 0, 0), "caja", [0.21, 0.22, 0.28], "alce", Vector3(0, 0, -0.05))
	_q(l, "hocico", "cabeza", Vector3(0, -0.05, -0.16), Vector3(-14, 0, 0), "cono", [0.11, 0.13, 0.36, 12], "alce", Vector3(0, 0, -0.15), Vector3(-90, 0, 0))
	_q(l, "belfo", "hocico", Vector3(0, -0.02, -0.32), NULO, "esfera", [0.12, 0.17], "alce_osc")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.13, -0.16), Vector3(-16, 0, 0), "caja", [0.12, 0.05, 0.3], "alce_osc", Vector3(0, 0, -0.13))
	_q(l, "papada", "cuello", Vector3(0, 0.36, -0.16), Vector3(30, 0, 0), "cono", [0.02, 0.06, 0.3, 8], "alce_osc", Vector3(0, -0.12, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.13, 0.08, 0.06), Vector3(0, -24, -58), "cono", [0.045, 0.01, 0.22, 8], "alce", Vector3(0, 0.09, 0))
	_ojo(l, "cabeza", Vector3(0.105, 0.04, -0.12), 0.028, "frio", false)
	_q(l, "asta_*", "cabeza", Vector3(0.09, 0.12, 0.02), Vector3(-14, -26, -52), "caja", [0.05, 0.12, 0.05], "hierro", Vector3(0, 0.04, 0))
	_q(l, "sierra_*", "asta_*", Vector3(0, 0.1, 0), Vector3(0, 0, -16), "caja", [0.98, 0.17, 0.014], "acero", Vector3(0.46, 0.05, 0))
	for k in 7:
		_q(l, "diente_*%d" % k, "sierra_*", Vector3(0.05 + 0.135 * k, 0.15, 0), NULO, "prisma", [0.11, 0.1, 0.014], "acero")
	_q(l, "mango_*", "sierra_*", Vector3(0.95, 0.03, 0), NULO, "cono", [0.028, 0.028, 0.26, 10], "cedro", Vector3(0, 0.1, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.1, -0.38 + 0.8 * k), Vector3(3 - 10 * k, 0, 2), 0.58, 0.11, 0.07, "alce")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.56, 0), Vector3(-5 + 16 * k, 0, -2), 0.52, 0.06, 0.045, "alce_claro")
		_q(l, "pezuna_*%d" % k, "cana_*%d" % k, Vector3(0, -0.53, -0.03), Vector3(2 - 6 * k, 0, 0), "cono", [0.075, 0.055, 0.1, 8], "cuerno")
	_q(l, "cola", "grupa", Vector3(0, 0.12, 0.26), Vector3(-30, 0, 0), "cono", [0.04, 0.02, 0.16, 8], "alce_claro", Vector3(0, -0.06, 0.02))
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0), 0.16)


## Lo mandaron al lazareto con los remedios. Mide la fiebre de los que ya no están enfermos y no entiende por qué da frío.
static func _flamenco(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.24, 0.04), NULO, "esfera", [0.25, 0.42], "rosa", NULO, NULO, Vector3(0.9, 1, 1.35))
	_q(l, "plumon_*", "cuerpo", Vector3(0.13, 0.02, 0.06), NULO, "esfera", [0.2, 0.34], "rosa_osc", NULO, NULO, Vector3(0.7, 1, 1.5))
	_q(l, "ala_*", "cuerpo", Vector3(0.22, 0.08, -0.1), Vector3(6, 4, -10), "caja", [0.04, 0.24, 0.44], "rosa_osc", Vector3(0, -0.02, 0.2))
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, -0.08 + 0.07 * k, 0.4), Vector3(0, 3 * k, 0), "prisma", [0.06, 0.26, 0.025], "negro", NULO, Vector3(90, 0, 0))
	_q(l, "cola", "cuerpo", Vector3(0, 0.05, 0.36), Vector3(22, 0, 0), "prisma", [0.24, 0.28, 0.05], "rosa_osc", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	for k in 4:
		_q(l, "cuello_%d" % k, "cuerpo" if k == 0 else "cuello_%d" % (k - 1), Vector3(0, 0.1, -0.28) if k == 0 else Vector3(0, 0.24, 0), Vector3([-34, -20, 14, 42][k], 0, 0), "cono", [0.05, 0.046, 0.26, 10], "vidrio", Vector3(0, 0.12, 0))
		_q(l, "mercurio_%d" % k, "cuello_%d" % k, Vector3(0, 0.0, 0), NULO, "cono", [0.022, 0.022, 0.25, 8], "mercurio", Vector3(0, 0.12, 0))
		_q(l, "grado_%d" % k, "cuello_%d" % k, Vector3(0, 0.12, 0), NULO, "toro", [0.046, 0.056], "negro")
	_q(l, "cabeza", "cuello_3", Vector3(0, 0.28, -0.01), Vector3(-26, 0, 0), "esfera", [0.105, 0.19], "rosa", NULO, NULO, Vector3(0.9, 1, 1.2))
	_q(l, "pico", "cabeza", Vector3(0, -0.02, -0.1), Vector3(-10, 0, 0), "cono", [0.05, 0.045, 0.16, 10], "blanco", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "bulbo", "pico", Vector3(0, -0.02, -0.15), Vector3(-44, 0, 0), "cono", [0.05, 0.03, 0.17, 10], "negro", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.1), Vector3(-24, 0, 0), "caja", [0.06, 0.025, 0.18], "blanco", Vector3(0, 0, -0.08))
	_ojo(l, "cabeza", Vector3(0.085, 0.03, -0.06), 0.022, "ojo_rojo", false)
	_q(l, "escala", "cuerpo", Vector3(0, -0.0, -0.33), Vector3(10, 0, 0), "caja", [0.11, 0.3, 0.02], "papel")
	for k in 4:
		_q(l, "raya_%d" % k, "escala", Vector3(0.02, -0.1 + 0.065 * k, -0.012), NULO, "caja", [0.05 + 0.02 * (k % 2), 0.01, 0.01], "negro")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.16, 0.02), Vector3(6, 0, 0), 0.52, 0.036, 0.03, "vidrio")
	_q(l, "hilo_*", "pata_*0", Vector3(0, -0.02, 0), NULO, "cono", [0.014, 0.014, 0.48, 6], "mercurio", Vector3(0, -0.24, 0))
	_q(l, "nudo_*", "pata_*0", Vector3(0, -0.53, 0), NULO, "esfera", [0.05], "rosa_osc")
	_tramo(l, "cana_*0", "nudo_*", NULO, Vector3(-10, 0, 0), 0.5, 0.03, 0.026, "vidrio")
	_q(l, "palma_*", "cana_*0", Vector3(0, -0.52, -0.06), Vector3(4, 0, 0), "prisma", [0.2, 0.22, 0.025], "rosa_osc", NULO, Vector3(90, 180, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.22, 0), 0.12)


## La bolsa de hielo que se ponía en la frente. Se le acabaron las frentes. Es toda goma, agua y buenas intenciones.
static func _bolsa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.47, 0), NULO, "esfera", [0.44, 0.62], "goma")
	_q(l, "pliegue_a", "cuerpo", Vector3(0, 0.16, 0), NULO, "toro", [0.27, 0.37], "goma_osc", NULO, NULO, Vector3(1, 0.9, 1))
	_q(l, "pliegue_b", "cuerpo", Vector3(0, 0.26, 0), NULO, "toro", [0.17, 0.27], "goma", NULO, NULO, Vector3(1, 0.9, 1))
	_q(l, "panza", "cuerpo", Vector3(0, -0.08, -0.06), NULO, "esfera", [0.42, 0.42], "cuadrille")
	_q(l, "lomo_agua", "cuerpo", Vector3(0, -0.04, 0.08), NULO, "esfera", [0.4, 0.44], "goma_osc")
	_q(l, "parche", "cuerpo", Vector3(-0.24, 0.12, -0.3), Vector3(-20, 34, 12), "caja", [0.16, 0.13, 0.02], "papel")
	_q(l, "cruz_a", "parche", Vector3(0, 0, -0.014), NULO, "caja", [0.1, 0.028, 0.01], "rojo")
	_q(l, "cruz_b", "parche", Vector3(0, 0, -0.014), NULO, "caja", [0.028, 0.1, 0.01], "rojo")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.3, 0), NULO, "cono", [0.17, 0.15, 0.1, 14], "laton", Vector3(0, 0.04, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.11, 0), NULO, "cono", [0.19, 0.18, 0.1, 12], "corcho", Vector3(0, 0.04, 0))
	for k in 8:
		_q(l, "muesca_%d" % k, "cabeza", Vector3(0, 0.04, 0), Vector3(0, 45 * k, 0), "caja", [0.03, 0.09, 0.02], "cuero", Vector3(0, 0, -0.185))
	_q(l, "perilla", "cabeza", Vector3(0, 0.1, 0), NULO, "esfera", [0.07, 0.08], "laton")
	_ojo(l, "cuerpo", Vector3(0.15, 0.12, -0.385), 0.045, "ojo")
	_q(l, "venda", "cuerpo", Vector3(0, 0.2, -0.04), Vector3(14, 0, 6), "toro", [0.36, 0.4], "pano")
	_q(l, "lazo", "cuerpo", Vector3(0.3, 0.24, 0.16), Vector3(0, 30, -20), "prisma", [0.14, 0.18, 0.04], "pano")
	for k in 3:
		_q(l, "cubo_%d" % k, "cuerpo", Vector3(-0.16 + 0.16 * k, -0.02 + 0.05 * (k % 2), -0.36), Vector3(12 * k, 24 * k, 18), "caja", [0.09, 0.09, 0.06], "hielo")
	_q(l, "brazo_*", "cuerpo", Vector3(0.4, 0.0, -0.05), Vector3(0, 0, 24), "cono", [0.07, 0.05, 0.24, 10], "goma", Vector3(0, -0.1, 0))
	_q(l, "manopla_*", "brazo_*", Vector3(0, -0.24, -0.02), NULO, "esfera", [0.085, 0.12], "goma_osc")
	_q(l, "pata_*0", "cuerpo", Vector3(0.19, -0.22, -0.02), NULO, "cono", [0.09, 0.1, 0.18, 10], "goma_osc", Vector3(0, -0.08, 0))
	_q(l, "pie_*", "pata_*0", Vector3(0, -0.18, -0.06), NULO, "esfera", [0.13, 0.13], "goma", NULO, NULO, Vector3(1, 1, 1.4))
	Salon._corona(l, "perilla", Vector3(0, 0.22, 0), 0.16)


## Jarabe para la tos, tomar cada seis horas. Nadie volvió a toser, y él sigue corriendo atrás de la gente con la cuchara.
static func _frasco(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.84, 0), NULO, "caja", [0.5, 0.72, 0.32], "vidrio_ambar")
	_q(l, "jarabe", "cuerpo", Vector3(0, -0.1, 0), NULO, "caja", [0.42, 0.46, 0.25], "jarabe")
	_q(l, "canto_*", "cuerpo", Vector3(0.25, 0, 0), NULO, "cono", [0.16, 0.16, 0.72, 12], "vidrio_ambar", NULO, NULO, Vector3(0.6, 1, 1))
	_q(l, "etiqueta", "cuerpo", Vector3(0, -0.04, -0.166), NULO, "caja", [0.4, 0.4, 0.014], "papel")
	for k in 4:
		_q(l, "renglon_%d" % k, "etiqueta", Vector3(-0.04 + 0.02 * (k % 2), 0.02 - 0.055 * k, -0.01), NULO, "caja", [0.26 - 0.04 * (k % 2), 0.014, 0.01], "negro")
	_q(l, "cruz_a", "etiqueta", Vector3(0, 0.12, -0.01), NULO, "caja", [0.12, 0.035, 0.01], "rojo")
	_q(l, "cruz_b", "etiqueta", Vector3(0, 0.12, -0.012), NULO, "caja", [0.035, 0.12, 0.01], "rojo")
	_q(l, "hombro", "cuerpo", Vector3(0, 0.36, 0), NULO, "cono", [0.24, 0.12, 0.12, 16], "vidrio_ambar", Vector3(0, 0.05, 0), NULO, Vector3(1, 1, 0.7))
	_q(l, "cabeza", "hombro", Vector3(0, 0.11, 0), NULO, "cono", [0.11, 0.11, 0.16, 14], "vidrio_ambar", Vector3(0, 0.07, 0))
	_q(l, "labio", "cabeza", Vector3(0, 0.14, 0), NULO, "toro", [0.1, 0.135], "vidrio_ambar")
	_q(l, "corcho", "cabeza", Vector3(0, 0.17, 0), NULO, "cono", [0.09, 0.115, 0.14, 12], "corcho", Vector3(0, 0.04, 0))
	_q(l, "hilo", "corcho", Vector3(0, 0.0, 0), NULO, "toro", [0.1, 0.12], "soga")
	_ojo(l, "cuerpo", Vector3(0.11, 0.25, -0.165), 0.036, "ojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.11, 0.32, -0.17), Vector3(0, 0, -14), "caja", [0.1, 0.022, 0.02], "negro")
	_q(l, "boca", "cuerpo", Vector3(0, 0.17, -0.166), NULO, "caja", [0.13, 0.02, 0.012], "negro")
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.29, 0.18, 0), Vector3(4, 0, 16), 0.26, 0.045, 0.038, "estano")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.25, 0), Vector3(34, 0, -10), 0.24, 0.038, 0.032, "estano")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.25, 0), NULO, "esfera", [0.05], "estano")
	_q(l, "mango", "mano_d", Vector3(0, -0.02, -0.02), Vector3(-24, 0, 0), "caja", [0.045, 0.022, 0.62], "cromo", Vector3(0, 0, -0.24))
	_q(l, "cuchara", "mango", Vector3(0, 0, -0.62), NULO, "esfera", [0.12, 0.08], "cromo", NULO, NULO, Vector3(1, 1, 1.35))
	_q(l, "dosis", "cuchara", Vector3(0, 0.022, 0), NULO, "esfera", [0.09, 0.05], "jarabe", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "prospecto", "mano_i", Vector3(0.0, -0.06, -0.03), Vector3(10, 14, 0), "caja", [0.16, 0.22, 0.012], "papel", Vector3(0, -0.08, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.13, -0.34, 0), Vector3(3, 0, 2), 0.22, 0.06, 0.05, "estano")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.21, 0), Vector3(-5, 0, -2), 0.18, 0.05, 0.042, "estano")
	_q(l, "pie_*", "cana_*0", Vector3(0, -0.21, -0.05), NULO, "caja", [0.12, 0.08, 0.24], "corcho")
	_q(l, "gotera", "cuerpo", Vector3(0.2, 0.34, -0.15), NULO, "caja", [0.03, 0.2, 0.02], "jarabe", Vector3(0, -0.07, 0))
	Salon._corona(l, "corcho", Vector3(0, 0.24, 0), 0.15)


## Treinta años de hielo tirado al mismo pozo hicieron una sola cosa. Le pusieron puerta porque todo lo que guarda frío tiene puerta.
static func _mamut(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.72, 0.1), NULO, "caja", [1.3, 1.22, 1.7], "roble")
	_q(l, "marco", "cuerpo", NULO, NULO, "caja", [1.36, 0.12, 1.76], "laton")
	_q(l, "techo", "cuerpo", Vector3(0, 0.62, 0.02), NULO, "esfera", [0.72, 0.42], "nieve", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "joroba", "cuerpo", Vector3(0, 0.6, -0.5), NULO, "esfera", [0.52, 0.7], "escarcha")
	for k in 6:
		_q(l, "bloque_%d" % k, "cuerpo", Vector3(-0.42 + 0.17 * k, 0.72 + 0.05 * (k % 2), 0.15 + 0.2 * (k % 3)), Vector3(8 * k, 31 * k, 6), "caja", [0.28, 0.24, 0.26], "hielo")
	_q(l, "flanco_*", "cuerpo", Vector3(0.655, -0.08, 0.1), NULO, "caja", [0.03, 0.8, 1.2], "lana")
	_q(l, "fleco_*", "flanco_*", Vector3(0.02, -0.38, 0), NULO, "prisma", [1.2, 0.4, 0.06], "lana", Vector3(0, -0.12, 0), Vector3(180, 90, 0))
	_q(l, "bisagra_*", "cuerpo", Vector3(0.67, 0.36, 0.5), NULO, "cono", [0.04, 0.04, 0.2, 8], "laton")
	_q(l, "puerta", "cuerpo", Vector3(-0.5, -0.06, -0.87), NULO, "caja", [1.0, 0.92, 0.08], "roble", Vector3(0.5, 0, 0))
	_q(l, "chapa_a", "puerta", Vector3(0.5, 0.3, -0.05), NULO, "caja", [0.4, 0.12, 0.02], "laton")
	_q(l, "chapa_b", "puerta", Vector3(0.5, -0.3, -0.05), NULO, "caja", [0.86, 0.05, 0.02], "laton")
	_q(l, "manilla", "puerta", Vector3(0.92, 0, -0.07), Vector3(0, 0, 20), "caja", [0.07, 0.28, 0.05], "laton")
	_q(l, "interior", "cuerpo", Vector3(0, -0.06, -0.78), NULO, "caja", [0.92, 0.84, 0.12], "frio_luz")
	for k in 3:
		_q(l, "estante_%d" % k, "interior", Vector3(0, -0.26 + 0.26 * k, -0.05), NULO, "caja", [0.88, 0.03, 0.12], "estano")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.3, -0.86), Vector3(-8, 0, 0), "cono", [0.42, 0.32, 0.34, 14], "lana", Vector3(0, 0.08, -0.1), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.1, -0.36), Vector3(8, 0, 0), "esfera", [0.44, 0.84], "lana", NULO, NULO, Vector3(0.95, 1, 1))
	_q(l, "frente", "cabeza", Vector3(0, 0.24, -0.1), NULO, "esfera", [0.36, 0.46], "escarcha")
	_q(l, "copete", "cabeza", Vector3(0, 0.44, 0.02), Vector3(-14, 0, 0), "cono", [0.2, 0.04, 0.24, 10], "lana_osc", Vector3(0, 0.08, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.38, 0.08, 0.06), Vector3(0, 18, -10), "caja", [0.05, 0.44, 0.32], "lana_osc", Vector3(0.03, -0.14, 0.08))
	_ojo(l, "cabeza", Vector3(0.2, 0.06, -0.37), 0.05, "frio")
	for k in 5:
		_q(l, "trompa_%d" % k, "cabeza" if k == 0 else "trompa_%d" % (k - 1), Vector3(0, -0.1, -0.4) if k == 0 else Vector3(0, -0.2, 0), Vector3((24 if k == 0 else -13), 0, 0), "cono", [0.1 - 0.012 * k, 0.115 - 0.012 * k, 0.23, 12], "goma", Vector3(0, -0.1, 0))
		_q(l, "anillo_%d" % k, "trompa_%d" % k, Vector3(0, -0.1, 0), NULO, "toro", [0.095 - 0.012 * k, 0.125 - 0.012 * k], "laton")
	_q(l, "canilla", "trompa_4", Vector3(0, -0.22, 0), NULO, "cono", [0.05, 0.07, 0.1, 10], "cromo")
	_q(l, "gota", "canilla", Vector3(0, -0.1, 0), NULO, "esfera", [0.035, 0.08], "hielo_vivo")
	_q(l, "colmillo_*", "cabeza", Vector3(0.24, -0.22, -0.26), Vector3(-24, 8, 10), "cono", [0.075, 0.06, 0.6, 10], "cromo", Vector3(0, 0, -0.28), Vector3(-90, 0, 0))
	_q(l, "gancho_*", "colmillo_*", Vector3(0, 0, -0.58), Vector3(52, -30, 0), "cono", [0.06, 0.012, 0.56, 10], "cromo", Vector3(0, 0, -0.25), Vector3(-90, 0, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.42, -0.5, -0.52 + 1.06 * k), Vector3(2 - 4 * k, 0, 1), 0.64, 0.24, 0.2, "lana")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.62, 0), Vector3(-4 + 8 * k, 0, -1), 0.48, 0.2, 0.22, "lana_osc")
		_q(l, "zapata_*%d" % k, "cana_*%d" % k, Vector3(0, -0.5, 0), Vector3(2 - 4 * k, 0, 0), "cono", [0.25, 0.22, 0.12, 12], "laton")
		_q(l, "unas_*%d" % k, "zapata_*%d" % k, Vector3(0, 0, -0.2), NULO, "caja", [0.3, 0.08, 0.08], "hielo")
	_q(l, "cola", "cuerpo", Vector3(0, 0.2, 0.87), Vector3(-16, 0, 0), "cono", [0.03, 0.05, 0.6, 8], "lana_osc", Vector3(0, -0.28, 0))
	Salon._corona(l, "copete", Vector3(0, 0.4, 0), 0.28)


## El rostro de este langostino es un picahielo. Vivía adentro de una barra y salió por el único lado que sabía.
static func _langostino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, -0.1), Vector3(7, 0, 0), "cono", [0.2, 0.23, 0.58, 12], "camaron", NULO, Vector3(-90, 0, 0))
	_q(l, "caparazon", "cuerpo", Vector3(0, 0.07, -0.02), NULO, "esfera", [0.23, 0.36], "camaron_osc", NULO, NULO, Vector3(0.92, 1, 1.5))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.08, -0.33), Vector3(-10, 0, 0), "esfera", [0.17, 0.28], "camaron")
	_q(l, "mango", "cabeza", Vector3(0, 0.09, -0.1), Vector3(-4, 0, 0), "cono", [0.055, 0.045, 0.24, 10], "cedro", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "virola", "mango", Vector3(0, 0, -0.19), NULO, "cono", [0.05, 0.045, 0.06, 10], "laton", NULO, Vector3(-90, 0, 0))
	_q(l, "pico", "mango", Vector3(0, 0, -0.2), NULO, "cono", [0.026, 0.003, 0.72, 8], "acero", Vector3(0, 0, -0.35), Vector3(-90, 0, 0))
	_q(l, "tallo_*", "cabeza", Vector3(0.11, 0.09, -0.08), Vector3(-30, 0, -32), "cono", [0.016, 0.02, 0.15, 6], "camaron_osc", Vector3(0, 0.07, 0))
	_q(l, "ojito_*", "tallo_*", Vector3(0, 0.16, 0), NULO, "esfera", [0.042], "ojo_rojo")
	for k in 2:
		_q(l, "antena_*%d" % k, "cabeza", Vector3(0.06, 0.04, -0.15), Vector3(0, -26 - 22 * k, 14 + 10 * k), "cono", [0.012, 0.003, 0.95, 6], "camaron_osc", Vector3(0, 0, -0.46), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "barbita_*%d" % k, "cabeza", Vector3(0.04 + 0.03 * k, -0.1, -0.12 + 0.04 * k), Vector3(20, 0, 6), "cono", [0.004, 0.016, 0.18, 6], "camaron_claro", Vector3(0, -0.08, 0))
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0, 0.27) if k == 0 else Vector3(0, 0, 0.16), Vector3((-18 if k == 0 else -20), 0, 0), "cono", [0.2 - 0.026 * k, 0.185 - 0.026 * k, 0.18, 12], "camaron", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
		_q(l, "anillo_%d" % k, "cola_%d" % k, Vector3(0, 0.01, 0.02), NULO, "toro", [0.165 - 0.026 * k, 0.21 - 0.026 * k], "camaron_osc", NULO, Vector3(90, 0, 0))
	_q(l, "abanico", "cola_4", Vector3(0, 0, 0.18), NULO, "prisma", [0.1, 0.28, 0.03], "camaron_osc", Vector3(0, 0, 0.1), Vector3(-90, 0, 0))
	_q(l, "palma_*", "cola_4", Vector3(0.05, 0, 0.16), Vector3(0, 32, 0), "prisma", [0.13, 0.28, 0.025], "camaron_claro", Vector3(0, 0, 0.12), Vector3(-90, 0, 0))
	for k in 4:
		Salon._zanca(l, k, Vector3(0.15, -0.08, -0.2 + 0.13 * k), 30 - 22 * k, 40.0, 0.34, 0.74, 0.03, "camaron_osc")
	_q(l, "pinza_*", "cabeza", Vector3(0.13, -0.05, -0.08), Vector3(-6, -16, 0), "cono", [0.03, 0.024, 0.34, 8], "camaron_osc", Vector3(0, 0, -0.16), Vector3(-90, 0, 0))
	_q(l, "dedo_*", "pinza_*", Vector3(0, 0.02, -0.33), Vector3(10, 0, 0), "prisma", [0.05, 0.2, 0.035], "acero", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.4, 0.02), 0.13)


## Subió por un agujero de la laguna detrás del ruido de las sierras. El cuerno le sirve de barreno y de brújula.
static func _narval(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.45, -0.05), Vector3(-3, 0, 0), "esfera", [0.42, 0.76], "narval", NULO, NULO, Vector3(0.92, 1, 1.7))
	_q(l, "vientre", "cuerpo", Vector3(0, -0.12, -0.02), NULO, "esfera", [0.38, 0.6], "narval_claro", NULO, NULO, Vector3(0.92, 1, 1.7))
	for k in 7:
		_q(l, "mancha_%d" % k, "cuerpo", Vector3(0.3 * sin(k * 2.4), 0.27 + 0.04 * cos(k * 1.7), -0.42 + 0.14 * k), Vector3(0, 40 * k, 20 * sin(k * 2.4)), "esfera", [0.08 + 0.02 * (k % 3), 0.06], "narval_osc")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.58), Vector3(5, 0, 0), "esfera", [0.31, 0.58], "narval")
	_q(l, "melon", "cabeza", Vector3(0, 0.1, -0.14), NULO, "esfera", [0.21, 0.34], "narval_claro")
	_q(l, "boca", "cabeza", Vector3(0, -0.13, -0.2), Vector3(-6, 0, 0), "caja", [0.24, 0.03, 0.18], "narval_osc")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.17, -0.16), Vector3(-6, 0, 0), "caja", [0.24, 0.07, 0.24], "narval_claro")
	_q(l, "cuerno", "cabeza", Vector3(0.04, 0.02, -0.28), Vector3(7, -2, 0), "cono", [0.055, 0.006, 1.45, 10], "cuerno", Vector3(0, 0, -0.7), Vector3(-90, 0, 0))
	for k in 8:
		_q(l, "rosca_%d" % k, "cuerno", Vector3(0, 0, -0.08 - 0.15 * k), Vector3(0, 16, 0), "toro", [0.05 - 0.0052 * k, 0.068 - 0.0055 * k], "laton", NULO, Vector3(90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.27, 0.05, -0.12), 0.032, "negro_brillo", false)
	_q(l, "espiraculo", "cabeza", Vector3(0, 0.27, 0.1), NULO, "cono", [0.05, 0.04, 0.03, 10], "hueco")
	_q(l, "vapor", "espiraculo", Vector3(0, 0.04, 0), NULO, "cono", [0.03, 0.09, 0.24, 8], "vapor", Vector3(0, 0.12, 0))
	_q(l, "aleta_*0", "cuerpo", Vector3(0.32, -0.2, -0.24), Vector3(0, -20, -24), "caja", [0.4, 0.05, 0.2], "narval_osc", Vector3(0.2, 0, 0.02))
	_q(l, "canto_*", "aleta_*0", Vector3(0.4, 0, 0.02), Vector3(0, -14, 0), "prisma", [0.2, 0.16, 0.045], "narval_osc", NULO, Vector3(90, -90, 0))
	_q(l, "cadera", "cuerpo", Vector3(0, 0, 0.55), Vector3(5, 0, 0), "cono", [0.27, 0.13, 0.42, 12], "narval", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
	_q(l, "cola", "cadera", Vector3(0, 0, 0.38), Vector3(8, 0, 0), "cono", [0.13, 0.07, 0.26, 10], "narval_osc", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "timon_*", "cola", Vector3(0.04, 0, 0.22), Vector3(0, 38, 6), "caja", [0.36, 0.045, 0.2], "narval_osc", Vector3(0.17, 0, 0.02))
	_q(l, "cresta", "cuerpo", Vector3(0, 0.37, 0.1), NULO, "prisma", [0.05, 0.1, 0.6], "narval_osc")
	_q(l, "costra_*", "cuerpo", Vector3(0.24, 0.2, 0.16), Vector3(0, 20, -30), "esfera", [0.14, 0.08], "escarcha")
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0), 0.16)


## Cada escama es una chapa de rallar. Donde se rasca, nieva; donde se duerme, mañana hay granizado.
static func _pangolin(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.32, 0.5], "piel", NULO, NULO, Vector3(0.95, 1, 1.6))
	for k in 5:
		_q(l, "coraza_%d" % k, "cuerpo", Vector3(0, 0.07 - 0.012 * absf(k - 2.0), -0.38 + 0.19 * k), Vector3(-16, 0, 0), "cono", [0.36 - 0.03 * absf(k - 2.0), 0.25, 0.24, 12], "estano", NULO, Vector3(-90, 0, 0))
		_q(l, "filo_%d" % k, "coraza_%d" % k, Vector3(0, 0.0, 0.11), NULO, "toro", [0.31 - 0.03 * absf(k - 2.0), 0.35 - 0.03 * absf(k - 2.0)], "acero", NULO, Vector3(90, 0, 0))
		for j in 3:
			_q(l, "rallo_%d" % (k * 3 + j), "coraza_%d" % k, Vector3((j - 1) * 0.15, 0.29 - 0.03 * absf(k - 2.0) - 0.03 * absf(j - 1.0), 0.03), Vector3(-34, 0, -24 * (j - 1)), "prisma", [0.08, 0.11, 0.03], "acero")
	_q(l, "cuello", "cuerpo", Vector3(0, 0, -0.44), Vector3(-8, 0, 0), "cono", [0.2, 0.13, 0.24, 12], "estano", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.0, -0.24), Vector3(-4, 0, 0), "cono", [0.13, 0.045, 0.36, 12], "piel", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "casco", "cabeza", Vector3(0, 0.05, -0.02), Vector3(-10, 0, 0), "esfera", [0.13, 0.16], "estano", NULO, NULO, Vector3(0.95, 1, 1.4))
	_q(l, "trufa", "cabeza", Vector3(0, 0, -0.31), NULO, "esfera", [0.045], "negro")
	_q(l, "lengua", "cabeza", Vector3(0, -0.02, -0.28), Vector3(-10, 0, 0), "cono", [0.016, 0.008, 0.34, 6], "frutilla", Vector3(0, 0, -0.15), Vector3(-90, 0, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.1, 0.06, 0.04), Vector3(0, 0, -30), "esfera", [0.045, 0.07], "piel")
	_ojo(l, "cabeza", Vector3(0.085, 0.03, -0.1), 0.02, "ojo", false)
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.22, -0.1, -0.3 + 0.62 * k), Vector3(10 - 18 * k, 0, 3), 0.22, 0.085, 0.065, "piel")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.21, 0), Vector3(-14 + 26 * k, 0, -3), 0.16, 0.062, 0.055, "estano")
		_q(l, "garras_*%d" % k, "cana_*%d" % k, Vector3(0, -0.15, -0.05), Vector3(4 - 8 * k, 0, 0), "prisma", [0.13, 0.16, 0.05], "cuerno", NULO, Vector3(-90, 0, 0))
	for k in 5:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, -0.02, 0.46) if k == 0 else Vector3(0, 0, 0.2), Vector3((10 if k == 0 else 3), 0, 0), "cono", [0.24 - 0.04 * k, 0.2 - 0.04 * k, 0.24, 10], "estano", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
		_q(l, "ralla_%d" % k, "cola_%d" % k, Vector3(0, 0.18 - 0.034 * k, 0.06), Vector3(-34, 0, 0), "prisma", [0.09, 0.12, 0.03], "acero")
	Salon._corona(l, "casco", Vector3(0, 0.24, 0), 0.13)


## Un granizo gordo como un melón que nunca terminó de caer. Junta escarcha en las patas y la lleva a un panal que nadie encontró.
static func _abejorro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.45, 0), NULO, "esfera", [0.26, 0.46], "pelusa")
	_q(l, "nuca", "cuerpo", Vector3(0, 0.06, -0.06), NULO, "esfera", [0.24, 0.4], "escarcha")
	for k in 3:
		_q(l, "abdomen_%d" % k, "cuerpo" if k == 0 else "abdomen_%d" % (k - 1), Vector3(0, -0.05, 0.24) if k == 0 else Vector3(0, -0.02, 0.2), Vector3((-14 if k == 0 else -12), 0, 0), "esfera", [0.29 - 0.05 * k, 0.5 - 0.09 * k], ["hielo", "pelusa_osc", "hielo"][k], Vector3(0, 0, 0.08))
		_q(l, "banda_%d" % k, "abdomen_%d" % k, Vector3(0, 0, 0.0), NULO, "toro", [0.24 - 0.05 * k, 0.3 - 0.05 * k], "pelusa", NULO, Vector3(90, 0, 0))
	_q(l, "aguijon", "abdomen_2", Vector3(0, -0.02, 0.22), Vector3(-8, 0, 0), "cono", [0.07, 0.004, 0.5, 8], "hielo_vivo", Vector3(0, 0, 0.22), Vector3(90, 0, 0))
	_q(l, "puas_*", "abdomen_2", Vector3(0.06, 0, 0.2), Vector3(0, 24, 0), "cono", [0.03, 0.003, 0.2, 6], "hielo", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.0, -0.27), Vector3(-6, 0, 0), "esfera", [0.16, 0.28], "pelusa_osc")
	_q(l, "globo_*", "cabeza", Vector3(0.1, 0.03, -0.06), NULO, "esfera", [0.08, 0.14], "vidrio")
	_ojo(l, "cabeza", Vector3(0.1, 0.03, -0.1), 0.036, "frio")
	_q(l, "mandibula_*", "cabeza", Vector3(0.05, -0.09, -0.11), Vector3(0, 14, 0), "prisma", [0.05, 0.12, 0.035], "cuerno", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "antena_*", "cabeza", Vector3(0.06, 0.12, -0.08), Vector3(-34, 0, -22), "cono", [0.012, 0.01, 0.18, 6], "negro", Vector3(0, 0.08, 0))
	_q(l, "punta_*", "antena_*", Vector3(0, 0.17, -0.0), Vector3(-50, 0, 0), "cono", [0.012, 0.022, 0.12, 6], "escarcha", Vector3(0, 0.05, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.13, 0.18, -0.04), Vector3(6, 10, 16), "caja", [0.66, 0.012, 0.28], "ala", Vector3(0.34, 0, 0.02))
	_q(l, "nervio_*", "ala_*", Vector3(0.0, 0.004, -0.1), NULO, "caja", [0.66, 0.018, 0.02], "hielo", Vector3(0.34, 0, 0))
	_q(l, "alita_*", "cuerpo", Vector3(0.13, 0.14, 0.12), Vector3(2, -16, 8), "caja", [0.42, 0.012, 0.2], "ala", Vector3(0.22, 0, 0.02))
	for k in 3:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.14, -0.16, -0.12 + 0.12 * k), Vector3(16 - 20 * k, 0, 18), "cono", [0.02, 0.026, 0.22, 6], "pelusa_osc", Vector3(0, -0.1, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.21, 0), Vector3(-24 + 18 * k, 0, -24), "cono", [0.014, 0.02, 0.2, 6], "negro", Vector3(0, -0.09, 0))
	_q(l, "cesta_*", "cana_*2", Vector3(0, -0.14, 0.02), NULO, "esfera", [0.055, 0.1], "nieve")
	Salon._corona(l, "cabeza", Vector3(0, 0.32, 0), 0.13)


## Delantal de cuero, tenaza al hombro y, donde iba la cabeza, la última barra que no le quisieron recibir.
static func _repartidor(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.0, 0), NULO, "cono", [0.17, 0.18, 0.2, 12], "pano_osc")
	_q(l, "faja", "cuerpo", Vector3(0, 0.1, 0), NULO, "cono", [0.185, 0.18, 0.1, 12], "cuero")
	_q(l, "torso", "cuerpo", Vector3(0, 0.14, 0), Vector3(-6, 0, 0), "cono", [0.17, 0.25, 0.46, 12], "camisa", Vector3(0, 0.22, 0), NULO, Vector3(1, 1, 0.76))
	_q(l, "delantal", "cuerpo", Vector3(0, 0.1, -0.15), Vector3(5, 0, 0), "caja", [0.36, 0.62, 0.03], "cuero", Vector3(0, -0.26, -0.03))
	_q(l, "pechera", "torso", Vector3(0, 0.2, -0.18), Vector3(-5, 0, 0), "caja", [0.3, 0.36, 0.03], "cuero")
	_q(l, "tirante_*", "torso", Vector3(0.1, 0.4, -0.02), Vector3(0, 0, 8), "caja", [0.04, 0.05, 0.36], "cuero")
	_q(l, "hombrera", "torso", Vector3(0.22, 0.44, 0), Vector3(0, 0, -14), "caja", [0.26, 0.07, 0.32], "lana_osc")
	_q(l, "cuello", "torso", Vector3(0, 0.45, 0), NULO, "cono", [0.09, 0.08, 0.1, 10], "camisa", Vector3(0, 0.03, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.24, -0.01), Vector3(0, 8, 0), "caja", [0.32, 0.3, 0.32], "hielo")
	_q(l, "nucleo", "cabeza", NULO, NULO, "caja", [0.2, 0.18, 0.2], "frio_luz")
	_q(l, "veta_*", "cabeza", Vector3(0.06, -0.02, -0.165), Vector3(0, 0, 22), "caja", [0.012, 0.2, 0.01], "escarcha")
	_ojo(l, "cabeza", Vector3(0.075, 0.03, -0.168), 0.03, "frio")
	_q(l, "charquito", "cabeza", Vector3(0, -0.15, 0), NULO, "cono", [0.19, 0.15, 0.05, 12], "agua_mansa")
	_q(l, "gorra", "cabeza", Vector3(0.03, 0.16, 0.02), Vector3(-4, 0, -6), "cono", [0.17, 0.16, 0.08, 14], "pano_osc", Vector3(0, 0.03, 0))
	_q(l, "visera", "gorra", Vector3(0, 0.01, -0.16), Vector3(-10, 0, 0), "caja", [0.24, 0.02, 0.14], "cuero", Vector3(0, 0, -0.04))
	_tramo(l, "brazo_*", "torso", Vector3(0.27, 0.38, 0), Vector3(5, 0, 9), 0.32, 0.075, 0.06, "camisa")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(30, 0, -6), 0.28, 0.058, 0.045, "piel_fria")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.31, 0), NULO, "caja", [0.08, 0.12, 0.1], "cuero")
	_q(l, "tenaza", "mano_d", Vector3(0, -0.05, -0.03), Vector3(-20, 0, 0), "esfera", [0.045], "hierro")
	_q(l, "brazo_a", "tenaza", NULO, Vector3(0, 14, 0), "caja", [0.03, 0.05, 0.46], "hierro", Vector3(0, 0, -0.22))
	_q(l, "brazo_b", "tenaza", NULO, Vector3(0, -14, 0), "caja", [0.03, 0.05, 0.46], "hierro", Vector3(0, 0, -0.22))
	_q(l, "una_a", "brazo_a", Vector3(0, 0, -0.44), Vector3(0, -50, 0), "cono", [0.022, 0.003, 0.18, 8], "acero", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "una_b", "brazo_b", Vector3(0, 0, -0.44), Vector3(0, 50, 0), "cono", [0.022, 0.003, 0.18, 8], "acero", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "barra", "tenaza", Vector3(0, -0.05, -0.52), Vector3(0, 20, 0), "caja", [0.24, 0.34, 0.2], "hielo")
	_q(l, "libreta", "mano_i", Vector3(0, -0.08, -0.03), Vector3(20, 0, 0), "caja", [0.14, 0.2, 0.03], "papel", Vector3(0, -0.06, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.06, 0), Vector3(2, 0, 2), 0.42, 0.1, 0.075, "pano_osc")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.41, 0), Vector3(-5, 0, -1), 0.38, 0.075, 0.055, "pano_osc")
	_q(l, "bota_*", "cana_*0", Vector3(0, -0.42, -0.06), Vector3(3, 0, -1), "caja", [0.14, 0.14, 0.32], "cuero")
	Salon._corona(l, "gorra", Vector3(0, 0.2, 0), 0.17)


## Paños fríos puestos uno encima del otro hasta que tuvieron forma de quien los ponía. Todavía se inclina a tocar frentes.
static func _dama(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.95, 0), NULO, "cono", [0.19, 0.16, 0.2, 14], "pano")
	_q(l, "falda", "cuerpo", Vector3(0, -0.04, 0), NULO, "cono", [0.4, 0.19, 0.86, 16], "pano", Vector3(0, -0.42, 0))
	for k in 3:
		_q(l, "pliegue_%d" % k, "falda", Vector3(0, -0.2 - 0.26 * k, 0), Vector3(4 * k, 30 * k, 3), "toro", [0.2 + 0.07 * k, 0.27 + 0.07 * k], "pano_cel", NULO, NULO, Vector3(1, 0.8, 1))
	for k in 6:
		_q(l, "punta_%d" % k, "falda", Vector3(0.33 * sin(k * 1.047), -0.72, 0.33 * cos(k * 1.047)), Vector3(0, 60 * k, 0), "prisma", [0.24, 0.3, 0.03], "pano_cel", NULO, Vector3(180, 0, 0))
	_q(l, "torso", "cuerpo", Vector3(0, 0.1, 0), Vector3(-3, 0, 0), "cono", [0.14, 0.2, 0.4, 14], "pano_cel", Vector3(0, 0.2, 0), NULO, Vector3(1, 1, 0.74))
	_q(l, "cruce_a", "torso", Vector3(0, 0.2, -0.13), Vector3(-4, 0, 34), "caja", [0.09, 0.46, 0.03], "pano")
	_q(l, "cruce_b", "torso", Vector3(0, 0.2, -0.14), Vector3(-4, 0, -34), "caja", [0.09, 0.46, 0.03], "pano")
	_q(l, "broche", "torso", Vector3(0, 0.24, -0.17), NULO, "cono", [0.045, 0.045, 0.02, 12], "rojo", NULO, Vector3(90, 0, 0))
	_q(l, "cuello", "torso", Vector3(0, 0.4, 0), NULO, "cono", [0.07, 0.06, 0.12, 10], "pano", Vector3(0, 0.04, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.01), Vector3(-4, 0, 0), "esfera", [0.145, 0.32], "pano_cel")
	_q(l, "velo", "cabeza", Vector3(0, 0.05, 0.05), NULO, "esfera", [0.18, 0.36], "pano")
	_q(l, "caida", "velo", Vector3(0, -0.1, 0.12), Vector3(8, 0, 0), "caja", [0.28, 0.5, 0.03], "pano", Vector3(0, -0.2, 0))
	_q(l, "venda", "cabeza", Vector3(0, 0.05, -0.0), Vector3(8, 0, 0), "toro", [0.13, 0.165], "pano_cel")
	_ojo(l, "cabeza", Vector3(0.055, 0.0, -0.132), 0.024, "frio")
	_q(l, "palangana", "cabeza", Vector3(0, 0.2, 0.0), NULO, "cono", [0.13, 0.24, 0.13, 16], "enlozado", Vector3(0, 0.04, 0))
	_q(l, "borde", "palangana", Vector3(0, 0.105, 0), NULO, "toro", [0.225, 0.255], "azul")
	_q(l, "agua", "palangana", Vector3(0, 0.08, 0), NULO, "cono", [0.21, 0.21, 0.02, 16], "agua_mansa")
	_q(l, "pano_colgado", "palangana", Vector3(0.2, 0.08, -0.1), Vector3(0, 40, 0), "caja", [0.16, 0.22, 0.02], "pano", Vector3(0, -0.09, -0.03))
	_tramo(l, "brazo_*", "torso", Vector3(0.22, 0.34, 0), Vector3(8, 0, 14), 0.3, 0.06, 0.05, "pano")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.29, 0), Vector3(36, 0, -8), 0.28, 0.05, 0.04, "pano_cel")
	_q(l, "manga_*", "antebrazo_*", Vector3(0, -0.2, 0.02), Vector3(-20, 0, 0), "prisma", [0.2, 0.36, 0.03], "pano", Vector3(0, -0.08, 0.04), Vector3(180, 0, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.3, 0), NULO, "esfera", [0.05, 0.11], "piel_fria")
	for k in 3:
		_q(l, "latigo_%d" % k, "mano_d" if k == 0 else "latigo_%d" % (k - 1), Vector3(0, -0.04, -0.03) if k == 0 else Vector3(0, 0, -0.26), Vector3((-30 if k == 0 else 8), 0, 0), "caja", [0.12 - 0.02 * k, 0.03, 0.28], "pano_cel", Vector3(0, 0, -0.13))
	_q(l, "goteo", "latigo_2", Vector3(0, -0.05, -0.26), NULO, "esfera", [0.03, 0.08], "agua_mansa")
	_q(l, "frasquito", "mano_i", Vector3(0, -0.1, -0.02), NULO, "cono", [0.04, 0.04, 0.12, 10], "vidrio_ambar")
	Salon._corona(l, "palangana", Vector3(0, 0.24, 0), 0.18)


## Se comió el postre de los mil doscientos chicos, con los moldes y todo. Tiene tres gustos en el lomo y ninguno se mezcla.
static func _gloton(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.56, 0.02), NULO, "esfera", [0.31, 0.54], "gloton", NULO, NULO, Vector3(1, 1, 1.5))
	_q(l, "raspado_a", "cuerpo", Vector3(0, 0.16, -0.26), NULO, "esfera", [0.24, 0.32], "frutilla", NULO, NULO, Vector3(1.05, 1, 1))
	_q(l, "raspado_b", "cuerpo", Vector3(0, 0.2, 0.02), NULO, "esfera", [0.25, 0.34], "limon", NULO, NULO, Vector3(1.05, 1, 1))
	_q(l, "raspado_c", "cuerpo", Vector3(0, 0.16, 0.29), NULO, "esfera", [0.24, 0.32], "uva", NULO, NULO, Vector3(1.05, 1, 1))
	_q(l, "franja_*", "cuerpo", Vector3(0.27, 0.0, 0.02), NULO, "caja", [0.05, 0.12, 0.8], "pelo_claro")
	_q(l, "panza", "cuerpo", Vector3(0, -0.12, -0.02), NULO, "esfera", [0.29, 0.4], "pelo_claro", NULO, NULO, Vector3(1, 1, 1.4))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.4), Vector3(-6, 0, 0), "cono", [0.24, 0.19, 0.22, 12], "gloton", Vector3(0, 0, -0.07), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.03, -0.24), Vector3(6, 0, 0), "esfera", [0.2, 0.32], "gloton", NULO, NULO, Vector3(1.05, 1, 1.05))
	_q(l, "antifaz", "cabeza", Vector3(0, 0.05, -0.08), NULO, "esfera", [0.17, 0.2], "pelo_claro")
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.17), Vector3(-6, 0, 0), "cono", [0.11, 0.08, 0.17, 10], "gloton_osc", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.03, -0.15), NULO, "esfera", [0.04, 0.06], "negro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.1, -0.12), Vector3(-22, 0, 0), "caja", [0.17, 0.045, 0.24], "gloton_osc", Vector3(0, 0, -0.1))
	for k in 3:
		_q(l, "diente_*%d" % k, "mandibula", Vector3(0.02 + 0.028 * k, 0.03, -0.19 + 0.05 * k), NULO, "cono", [0.013, 0.002, 0.06, 6], "hielo", Vector3(0, 0.02, 0))
	_q(l, "colmillo_*", "hocico", Vector3(0.055, -0.06, -0.1), NULO, "cono", [0.004, 0.017, 0.09, 6], "cuerno", Vector3(0, -0.04, 0))
	_q(l, "lengua", "mandibula", Vector3(0, 0.03, -0.1), Vector3(-8, 0, 0), "caja", [0.09, 0.015, 0.22], "uva", Vector3(0, 0, -0.08))
	_q(l, "oreja_*", "cabeza", Vector3(0.14, 0.13, 0.03), Vector3(0, 0, -24), "esfera", [0.055, 0.09], "gloton_osc")
	_ojo(l, "cabeza", Vector3(0.08, 0.06, -0.16), 0.025, "ojo_rojo")
	_q(l, "cucurucho", "cabeza", Vector3(0.02, 0.15, 0.05), Vector3(16, 0, -10), "cono", [0.13, 0.01, 0.32, 12], "papel", Vector3(0, 0.14, 0))
	_q(l, "raya", "cucurucho", Vector3(0, 0.06, 0), NULO, "toro", [0.095, 0.12], "azul")
	_q(l, "cucharita", "cuerpo", Vector3(0.12, 0.34, 0.1), Vector3(-20, 30, -24), "caja", [0.025, 0.3, 0.012], "cromo", Vector3(0, 0.12, 0))
	_q(l, "pala", "cucharita", Vector3(0, 0.28, 0), NULO, "esfera", [0.04, 0.07], "cromo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.22, -0.1, -0.32 + 0.64 * k), Vector3(8 - 16 * k, 0, 4), 0.26, 0.105, 0.08, "gloton")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-12 + 24 * k, 0, -4), 0.18, 0.08, 0.07, "gloton_osc")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.17, -0.05), Vector3(4 - 8 * k, 0, 0), "caja", [0.17, 0.08, 0.2], "gloton_osc")
		_q(l, "unas_*%d" % k, "garra_*%d" % k, Vector3(0, -0.01, -0.13), NULO, "prisma", [0.15, 0.1, 0.035], "cuerno", NULO, Vector3(-90, 0, 0))
	_q(l, "cola_0", "cuerpo", Vector3(0, 0.04, 0.44), Vector3(26, 0, 0), "cono", [0.09, 0.14, 0.26, 10], "gloton_osc", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.24), Vector3(-14, 0, 0), "cono", [0.14, 0.03, 0.26, 10], "gloton", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	Salon._corona(l, "cucurucho", Vector3(0, 0.42, 0), 0.13)


## Lo desmoldaron para una fiesta que se suspendió porque ya nadie estaba enfermo. Tiembla de ganas de que alguien lo corte.
static func _budin(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.16, 0), NULO, "cono", [0.52, 0.62, 0.09, 20], "enlozado")
	_q(l, "filete", "cuerpo", Vector3(0, 0.04, 0), NULO, "toro", [0.58, 0.64], "azul")
	_q(l, "base", "cuerpo", Vector3(0, 0.05, 0), NULO, "cono", [0.5, 0.44, 0.26, 18], "budin", Vector3(0, 0.13, 0))
	for k in 10:
		_q(l, "gajo_%d" % k, "base", Vector3(0.44 * sin(k * 0.6283), 0.12, 0.44 * cos(k * 0.6283)), Vector3(7 * cos(k * 0.6283), 0, -7 * sin(k * 0.6283)), "capsula", [0.09, 0.32], "budin")
	_q(l, "medio", "base", Vector3(0, 0.26, 0), NULO, "cono", [0.42, 0.34, 0.24, 18], "budin_osc", Vector3(0, 0.11, 0))
	for k in 8:
		_q(l, "gajito_%d" % k, "medio", Vector3(0.34 * sin(k * 0.7854 + 0.3), 0.1, 0.34 * cos(k * 0.7854 + 0.3)), Vector3(8 * cos(k * 0.7854 + 0.3), 0, -8 * sin(k * 0.7854 + 0.3)), "capsula", [0.075, 0.28], "budin_osc")
	_q(l, "cabeza", "medio", Vector3(0, 0.23, 0), NULO, "cono", [0.31, 0.22, 0.2, 16], "budin", Vector3(0, 0.09, 0))
	_q(l, "caramelo", "cabeza", Vector3(0, 0.18, 0), NULO, "cono", [0.27, 0.21, 0.05, 16], "caramelo", Vector3(0, 0.02, 0))
	for k in 5:
		_q(l, "hilo_%d" % k, "caramelo", Vector3(0.24 * sin(k * 1.257 + 0.5), 0, 0.24 * cos(k * 1.257 + 0.5)), NULO, "cono", [0.03, 0.04, 0.12 + 0.08 * (k % 3), 8], "caramelo", Vector3(0, -0.05 - 0.04 * (k % 3), 0))
	_q(l, "crema_a", "caramelo", Vector3(0, 0.05, 0), NULO, "esfera", [0.14, 0.16], "crema")
	_q(l, "crema_b", "crema_a", Vector3(0.02, 0.08, 0), NULO, "cono", [0.08, 0.01, 0.13, 10], "crema", Vector3(0, 0.04, 0))
	_q(l, "guinda", "crema_a", Vector3(-0.07, 0.09, -0.04), NULO, "esfera", [0.045], "guinda")
	_ojo(l, "cabeza", Vector3(0.1, 0.07, -0.27), 0.036, "ojo")
	_q(l, "boca", "medio", Vector3(0, 0.15, -0.36), Vector3(6, 0, 0), "caja", [0.24, 0.05, 0.05], "caramelo")
	for k in 4:
		_q(l, "fruta_%d" % k, "base", Vector3(0.36 * sin(k * 1.6 + 0.4), 0.2, 0.36 * cos(k * 1.6 + 0.4)), Vector3(30 * k, 20 * k, 0), "esfera", [0.06, 0.1], ["guinda", "limon", "uva", "frutilla"][k])
	_q(l, "velita", "cabeza", Vector3(0.1, 0.24, 0.08), Vector3(6, 0, -8), "cono", [0.018, 0.018, 0.2, 8], "pano_cel", Vector3(0, 0.09, 0))
	_q(l, "llama", "velita", Vector3(0, 0.2, 0), NULO, "cono", [0.02, 0.002, 0.08, 6], "brillo", Vector3(0, 0.04, 0))
	_q(l, "cuchillo", "cuerpo", Vector3(0.5, 0.1, 0.1), Vector3(0, -20, 6), "caja", [0.03, 0.05, 0.5], "cromo", Vector3(0.02, 0, -0.1))
	_q(l, "mango_c", "cuchillo", Vector3(0.02, 0, 0.22), NULO, "caja", [0.04, 0.06, 0.2], "cedro")
	for k in 4:
		_q(l, "pata_%d" % k, "cuerpo", Vector3(0.36 * sin(k * 1.5708 + 0.7854), -0.02, 0.36 * cos(k * 1.5708 + 0.7854)), NULO, "cono", [0.05, 0.07, 0.12, 8], "estano", Vector3(0, -0.06, 0))
	Salon._corona(l, "crema_b", Vector3(0, 0.2, 0), 0.15)


## Todo el aserrín de cien años de cortar, con frío adentro y ganas de correr. Guarda el hielo mejor que nadie.
static func _armino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, -0.1), NULO, "cono", [0.15, 0.16, 0.34, 12], "aserrin", NULO, Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "lomo_%d" % k, "cuerpo" if k == 0 else "lomo_%d" % (k - 1), Vector3(0, 0, 0.16) if k == 0 else Vector3(0, 0, 0.2), Vector3((6 if k == 0 else -4), 0, 0), "esfera", [0.17 - 0.006 * k, 0.33], ["aserrin", "aserrin_osc", "aserrin"][k], Vector3(0, 0, 0.08))
		_q(l, "viruta_%d" % k, "lomo_%d" % k, Vector3(0.04 - 0.04 * k, 0.16, 0.08), Vector3(20 * k, 40 * k, 0), "toro", [0.04, 0.065], "corte", NULO, Vector3(0, 0, 90))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.16), Vector3(30, 0, 0), "cono", [0.14, 0.105, 0.34, 12], "aserrin", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "babero", "cuello", Vector3(0, -0.05, -0.12), NULO, "esfera", [0.11, 0.2], "nieve", NULO, NULO, Vector3(1, 1, 1.4))
	_q(l, "cabeza", "cuello", Vector3(0, 0.0, -0.3), Vector3(-28, 0, 0), "esfera", [0.125, 0.21], "aserrin", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "hocico", "cabeza", Vector3(0, -0.025, -0.12), Vector3(-4, 0, 0), "cono", [0.07, 0.04, 0.13, 10], "nieve", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "trufa", "hocico", Vector3(0, 0.02, -0.11), NULO, "esfera", [0.022], "negro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.065, -0.09), Vector3(-12, 0, 0), "caja", [0.07, 0.02, 0.12], "nieve", Vector3(0, 0, -0.05))
	_q(l, "oreja_*", "cabeza", Vector3(0.085, 0.09, 0.01), Vector3(0, 0, -14), "esfera", [0.04, 0.08], "aserrin_osc")
	for k in 2:
		_q(l, "bigote_*%d" % k, "hocico", Vector3(0.03, -0.01, -0.06), Vector3(0, -24 - 18 * k, -6 + 10 * k), "cono", [0.004, 0.001, 0.15, 5], "corte", Vector3(0.07, 0, 0), Vector3(0, 0, -90))
	_ojo(l, "cabeza", Vector3(0.06, 0.03, -0.105), 0.018, "ojo")
	_q(l, "astilla_*", "cuerpo", Vector3(0.1, 0.12, 0.02), Vector3(-40, 0, -24), "cono", [0.02, 0.003, 0.2, 5], "corte", Vector3(0, 0.08, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.08, -0.04), Vector3(8, 0, 3), 0.2, 0.055, 0.04, "aserrin")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.19, 0), Vector3(-12, 0, -3), 0.18, 0.038, 0.032, "aserrin_osc")
	_q(l, "mano_*0", "cana_*0", Vector3(0, -0.18, -0.03), Vector3(4, 0, 0), "caja", [0.07, 0.05, 0.11], "nieve")
	_tramo(l, "pata_*1", "lomo_2", Vector3(0.1, -0.08, 0.06), Vector3(-12, 0, 3), 0.2, 0.07, 0.045, "aserrin")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.19, 0), Vector3(22, 0, -3), 0.18, 0.042, 0.032, "aserrin_osc")
	_q(l, "mano_*1", "cana_*1", Vector3(0, -0.18, -0.03), Vector3(-10, 0, 0), "caja", [0.07, 0.05, 0.13], "nieve")
	for k in 4:
		_q(l, "cola_%d" % k, "lomo_2" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.03, 0.2) if k == 0 else Vector3(0, 0, 0.15), Vector3((20 if k == 0 else -8), 0, 0), "cono", [0.045 + 0.02 * k, 0.055 + 0.02 * k, 0.18, 10], ["aserrin", "aserrin", "aserrin_osc", "negro"][k], Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "pincel", "cola_3", Vector3(0, 0, 0.14), NULO, "cono", [0.11, 0.01, 0.18, 10], "negro", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.24, 0), 0.11)


# --- Movimientos ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"oso_escarchero": # pisa hondo y bambolea los cajones; quieto, se duerme parado
			return {
				"idle": [4.4, Salon._par("oreja_*", Vector3(0, 0, 14), 0.6, 3) + [["cuerpo", Vector3(2, 0, 2), 0.0, 1], ["cabeza", Vector3(14, 0, 0), 0.1, 1], ["mandibula", Vector3(-8, 0, 0), 0.4, 1], ["joroba", Vector3(4, 0, 0), 0.05, 1], ["cuerpo", "e", 0.02, 0.0, 1], ["cajon", Vector3(3, 0, 3), 0.2, 1]]],
				"walk": [1.5, _pasos(2, Vector3(22, 0, 3)) + Salon._canas(2, Vector3(-20, 0, 0)) + [["cuerpo", Vector3(0, 4, 6), 0.0, 1], ["cuerpo", "p", Vector3(0.04, 0.03, 0), 0.0, 2], ["cabeza", Vector3(6, -6, 0), 0.15, 1], ["cajon", Vector3(4, 0, -6), 0.2, 1]]],
				"run": [0.74, Salon._par("pata_*0", Vector3(38, 0, 0), 0.0, 1, 0.1) + Salon._par("pata_*1", Vector3(38, 0, 0), 0.5, 1, 0.1) + Salon._canas(2, Vector3(-30, 0, 0)) + [["cuerpo", Vector3(10, 0, 0), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cabeza", Vector3(-8, 0, 0), 0.0, 1], ["cajon", Vector3(-10, 0, 4), 0.2, 1]]],
			}
		&"pinguino_sifon": # las burbujas suben siempre; al andar se sacude de lado a lado y pierde una gota
			return {
				"idle": [2.6, Salon._par("ala_*", Vector3(0, 0, 6), 0.0, 1) + [["burbuja_0", "p", Vector3(0, 0.14, 0), 0.0, 1], ["burbuja_1", "p", Vector3(0, 0.12, 0), 0.3, 1], ["burbuja_2", "p", Vector3(0, 0.1, 0), 0.6, 1], ["cabeza", Vector3(0, 30, 0), 0.0, 1], ["gota", "e", 0.6, 0.2, 1], ["palanca", Vector3(4, 0, 0), 0.0, 2]]],
				"walk": [0.8, _pasos(1, Vector3(26, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 16), 0.0, 2) + [["cuerpo", Vector3(0, 0, 13), 0.0, 1], ["cabeza", Vector3(0, 0, -11), 0.0, 1], ["agua", Vector3(0, 0, -9), 0.1, 1], ["burbuja_1", "p", Vector3(0, 0.12, 0), 0.2, 1], ["gota", "e", 0.8, 0.0, 2]]],
				"run": [0.4, _pasos(1, Vector3(42, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 40), 0.0, 1) + [["cuerpo", Vector3(-8, 0, 18), 0.0, 1], ["cabeza", Vector3(6, 0, -14), 0.0, 1], ["agua", Vector3(0, 0, -14), 0.1, 1], ["cola", Vector3(16, 0, 0), 0.0, 2]]],
			}
		&"foca_barril": # camina a los tirones, con el barril adelantándose; la pelota no se le cae nunca
			return {
				"idle": [3.0, Salon._par("timon_*", Vector3(0, 8, 0), 0.0, 2) + Salon._par("bigote_*0", Vector3(0, 6, 0), 0.0, 4) + [["cabeza", Vector3(6, 14, 0), 0.0, 1], ["pelota", Vector3(0, 100, 0), 0.0, 1], ["pelota", "p", Vector3(0.02, 0.03, 0), 0.0, 2], ["cola", Vector3(8, 0, 0), 0.0, 1]]],
				"walk": [1.0, Salon._par("aleta_*0", Vector3(0, 34, 16), 0.0, 1) + [["cuerpo", "p", Vector3(0, 0.09, -0.05), 0.0, 2], ["cuerpo", Vector3(9, 0, 3), 0.0, 1], ["cuello", Vector3(-12, 0, 0), 0.2, 1], ["cadera", Vector3(16, 0, 0), 0.35, 1], ["pelota", Vector3(100, 0, 0), 0.0, 1], ["pelota", "p", Vector3(0, 0.06, 0), 0.2, 2]]],
				"run": [0.5, Salon._par("aleta_*0", Vector3(0, 48, 26), 0.0, 1) + [["cuerpo", "p", Vector3(0, 0.16, -0.08), 0.0, 1], ["cuerpo", Vector3(15, 0, 5), 0.0, 1], ["cuello", Vector3(-18, 0, 0), 0.2, 1], ["cadera", Vector3(26, 0, 0), 0.35, 1], ["cola", Vector3(20, 0, 0), 0.5, 1], ["pelota", Vector3(120, 0, 0), 0.0, 1]]],
			}
		&"sorbetera_loca": # la manija no para: despacio quieta, como loca corriendo
			return {
				"idle": [1.8, [["travesano", Vector3(0, 100, 0), 0.0, 1], ["hielo_picado", "e", 0.05, 0.0, 3], ["lengua", Vector3(6, 14, 0), 0.0, 1], ["cuerpo", Vector3(2, 0, 2), 0.0, 2], ["baba", "e", 0.5, 0.2, 1]]],
				"walk": [0.9, Salon._par("paleta_*", Vector3(0, 0, 14), 0.0, 3) + [["travesano", Vector3(0, 120, 0), 0.0, 1], ["pata_0", Vector3(24, 0, 0), 0.0, 1], ["pata_1", Vector3(24, 0, 0), 0.33, 1], ["pata_2", Vector3(24, 0, 0), 0.66, 1], ["cuerpo", Vector3(3, 8, 6), 0.0, 3], ["lengua", Vector3(14, 0, 0), 0.1, 3]]],
				"run": [0.5, Salon._par("paleta_*", Vector3(20, 0, 30), 0.0, 2) + [["travesano", Vector3(0, 140, 0), 0.0, 2], ["pata_0", Vector3(38, 0, 0), 0.0, 1], ["pata_1", Vector3(38, 0, 0), 0.33, 1], ["pata_2", Vector3(38, 0, 0), 0.66, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 3], ["cuerpo", Vector3(-6, 14, 8), 0.0, 1]]],
			}
		&"barquillo_zancudo": # camina en cámara lenta y las bochas se le corren; corriendo, chorrea
			return {
				"idle": [3.4, [["bocha", Vector3(0, 0, 5), 0.0, 1], ["cabeza", Vector3(4, 24, -6), 0.1, 1], ["pata_i0", Vector3(30, 0, 0), 0.0, 1], ["cana_i0", Vector3(-44, 0, 0), 0.0, 1], ["gota_i", "e", 0.6, 0.0, 1], ["gota_d", "e", 0.6, 0.5, 1], ["oblea", Vector3(0, 0, 6), 0.2, 1]]],
				"walk": [1.6, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + [["bocha", Vector3(3, 0, 8), 0.1, 1], ["cabeza", Vector3(10, 0, -8), 0.2, 2], ["cuerpo", Vector3(0, 0, -4), 0.0, 1], ["servilleta", Vector3(14, 0, 0), 0.0, 2]]],
				"run": [0.7, _pasos(1, Vector3(48, 0, 0)) + Salon._canas(1, Vector3(-60, 0, 0)) + Salon._par("chorreo_*", Vector3(20, 0, 0), 0.0, 2) + [["bocha", Vector3(8, 0, 10), 0.1, 1], ["cabeza", Vector3(-14, 0, -8), 0.0, 1], ["cuerpo", Vector3(-8, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["servilleta", Vector3(34, 0, 0), 0.0, 2]]],
			}
		&"carro_hielero": # rueda de verdad: las ruedas giran con el paso y la campana avisa que llega
			return {
				"idle": [3.6, Salon._par("farol_*", Vector3(0, 0, 6), 0.1, 1) + Salon._par("cincha_*", Vector3(8, 0, 0), 0.2, 1) + Salon._par("vara_*", Vector3(1.5, 0, 0), 0.0, 1) + [["campana", Vector3(0, 0, 10), 0.0, 2], ["badajo", Vector3(0, 0, 20), 0.1, 2], ["puerta", Vector3(0, -5, 0), 0.0, 1]]],
				"walk": [1.2, Salon._par("pie_*", Vector3(26, 0, 0), 0.0, 1, 0.5) + Salon._par("cincha_*", Vector3(20, 0, 0), 0.0, 1) + [["rueda_i", Vector3(120, 0, 0), 0.0, 1], ["rueda_d", Vector3(120, 0, 0), 0.0, 1], ["cuerpo", Vector3(2, 0, 2), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["campana", Vector3(0, 0, 24), 0.0, 2]]],
				"run": [0.6, Salon._par("pie_*", Vector3(44, 0, 0), 0.0, 1, 0.5) + Salon._par("cincha_*", Vector3(44, 0, 0), 0.0, 1) + [["rueda_i", Vector3(170, 0, 0), 0.0, 1], ["rueda_d", Vector3(170, 0, 0), 0.0, 1], ["cuerpo", Vector3(4, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["campana", Vector3(0, 0, 46), 0.0, 2], ["puerta", Vector3(0, -24, 0), 0.2, 1]]],
			}
		&"alce_serrador": # las sierras cimbran a cada paso; quieto prueba los dientes contra el aire
			return {
				"idle": [4.0, Salon._par("oreja_*", Vector3(0, 20, 0), 0.3, 2) + [["cuello", Vector3(5, 12, 0), 0.0, 1], ["cabeza", Vector3(4, 0, 5), 0.1, 1], ["sierra_i", Vector3(0, 0, 3), 0.0, 6], ["sierra_d", Vector3(0, 0, 3), 0.5, 6], ["papada", Vector3(10, 0, 8), 0.2, 1], ["belfo", Vector3(0, 6, 0), 0.0, 4]]],
				"walk": [1.3, _pasos(2, Vector3(26, 0, 0)) + Salon._canas(2, Vector3(-28, 0, 0)) + [["cuello", Vector3(7, 0, 0), 0.0, 2], ["cabeza", Vector3(-5, 0, 0), 0.1, 2], ["papada", Vector3(18, 0, 0), 0.2, 2], ["sierra_i", Vector3(0, 0, 4), 0.1, 4], ["sierra_d", Vector3(0, 0, 4), 0.3, 4], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.62, Salon._par("pata_*0", Vector3(44, 0, 0), 0.0, 1, 0.1) + Salon._par("pata_*1", Vector3(44, 0, 0), 0.5, 1, 0.1) + Salon._canas(2, Vector3(-46, 0, 0)) + [["cuerpo", Vector3(8, 0, 0), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 1], ["cuello", Vector3(16, 0, 0), 0.0, 1], ["papada", Vector3(34, 0, 0), 0.1, 1], ["sierra_i", Vector3(0, 0, 6), 0.0, 4], ["sierra_d", Vector3(0, 0, 6), 0.3, 4]]],
			}
		&"flamenco_termometro": # el mercurio sube y baja solo, y a él se le estira el cuello con cada grado
			return {
				"idle": [4.6, _onda("cuello_%d", 4, Vector3(4, 3, 3), 0.1) + [["pata_d0", Vector3(40, 0, 0), 0.0, 1], ["cana_d0", Vector3(-96, 0, 0), 0.0, 1], ["cabeza", Vector3(8, 0, 0), 0.4, 1], ["mercurio_3", "e", 0.3, 0.0, 1], ["mercurio_2", "e", 0.2, 0.1, 1], ["mandibula", Vector3(-8, 0, 0), 0.0, 3], ["cola", Vector3(6, 0, 0), 0.0, 2]]],
				"walk": [1.5, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-46, 0, 0)) + _onda("cuello_%d", 4, Vector3(9, 0, 0), 0.08) + [["cabeza", Vector3(-14, 0, 0), 0.2, 1], ["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.66, _pasos(1, Vector3(46, 0, 0)) + Salon._canas(1, Vector3(-66, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 50), 0.0, 2) + [["cuello_0", Vector3(-18, 0, 0), 0.0, 1], ["cuello_1", Vector3(-10, 0, 0), 0.0, 1], ["cuerpo", Vector3(-8, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2]]],
			}
		&"bolsa_fiebre": # toda agua: se le mueve la panza un rato después que las patas
			return {
				"idle": [3.0, Salon._par("brazo_*", Vector3(0, 0, 8), 0.1, 1) + [["cuerpo", "e", 0.04, 0.0, 1], ["panza", Vector3(0, 0, 8), 0.15, 1], ["cuello", Vector3(4, 8, 0), 0.0, 1], ["lomo_agua", Vector3(0, 0, -8), 0.3, 1], ["lazo", Vector3(10, 0, 0), 0.2, 2], ["pliegue_a", Vector3(0, 0, 3), 0.1, 1]]],
				"walk": [0.9, _pasos(1, Vector3(30, 0, 0)) + Salon._par("brazo_*", Vector3(18, 0, 0), 0.5, 1, 0.5) + [["cuerpo", Vector3(0, 0, 11), 0.0, 1], ["panza", Vector3(0, 0, -16), 0.12, 1], ["lomo_agua", Vector3(0, 0, -12), 0.2, 1], ["cuerpo", "e", 0.05, 0.0, 2], ["cuello", Vector3(0, 0, -8), 0.1, 1]]],
				"run": [0.46, _pasos(1, Vector3(46, 0, 0)) + Salon._par("brazo_*", Vector3(0, 0, 50), 0.0, 1) + [["cuerpo", Vector3(-8, 0, 14), 0.0, 1], ["cuerpo", "e", 0.1, 0.0, 2], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["panza", Vector3(14, 0, -14), 0.12, 1], ["lazo", Vector3(40, 0, 0), 0.0, 2]]],
			}
		&"frasco_tos": # cuida la cuchara: camina derecho para no volcar la dosis
			return {
				"idle": [3.8, Salon._par("ceja_*", Vector3(0, 0, 10), 0.0, 2) + [["cuerpo", Vector3(0, 8, 2), 0.0, 1], ["brazo_d", Vector3(6, 0, 0), 0.0, 1], ["mango", Vector3(4, 0, 0), 0.1, 1], ["jarabe", Vector3(0, 0, 5), 0.2, 1], ["brazo_i", Vector3(20, 0, 0), 0.3, 1], ["prospecto", Vector3(10, 0, 0), 0.0, 4]]],
				"walk": [0.9, _pasos(1, Vector3(28, 0, 0)) + Salon._canas(1, Vector3(-30, 0, 0)) + [["cuerpo", Vector3(0, 0, 5), 0.0, 1], ["brazo_d", Vector3(-4, 0, 0), 0.0, 2], ["jarabe", Vector3(0, 0, -10), 0.15, 1], ["brazo_i", Vector3(24, 0, 0), 0.0, 1]]],
				"run": [0.44, _pasos(1, Vector3(48, 0, 0)) + Salon._canas(1, Vector3(-54, 0, 0)) + [["cuerpo", Vector3(-10, 0, 7), 0.0, 1], ["brazo_d", Vector3(20, 0, 0), 0.0, 1], ["brazo_i", Vector3(50, 0, 0), 0.5, 1], ["jarabe", Vector3(0, 0, -14), 0.15, 1], ["prospecto", Vector3(50, 0, 0), 0.0, 2], ["corcho", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
		&"mamut_nevera": # cada paso hace sonar los estantes; la puerta respira frío
			return {
				"idle": [4.8, _onda("trompa_%d", 5, Vector3(7, 6, 0), 0.08) + Salon._par("oreja_*", Vector3(0, 14, 0), 0.0, 2) + Salon._par("fleco_*", Vector3(4, 0, 0), 0.1, 1) + [["puerta", Vector3(0, -6, 0), 0.0, 1], ["cabeza", Vector3(4, 6, 0), 0.0, 1], ["interior", "e", 0.05, 0.0, 2], ["cola", Vector3(0, 0, 16), 0.0, 2]]],
				"walk": [1.9, _pasos(2, Vector3(17, 0, 2)) + Salon._canas(2, Vector3(-16, 0, 0)) + _onda("trompa_%d", 5, Vector3(8, 0, 5), 0.08) + Salon._par("oreja_*", Vector3(0, 24, 0), 0.0, 2) + Salon._par("fleco_*", Vector3(10, 0, 0), 0.0, 1) + [["cuerpo", Vector3(0, 2, 2), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.04, 0), 0.0, 2], ["cabeza", Vector3(6, 0, 0), 0.1, 2], ["puerta", Vector3(0, -10, 0), 0.2, 1]]],
				"run": [1.0, _pasos(2, Vector3(28, 0, 2)) + Salon._canas(2, Vector3(-30, 0, 0)) + _onda("trompa_%d", 5, Vector3(12, 0, 8), 0.1) + Salon._par("oreja_*", Vector3(0, 44, 0), 0.0, 1) + [["cuerpo", Vector3(3, 2, 3), 0.0, 1], ["cuerpo", "p", Vector3(0.03, 0.1, 0), 0.0, 2], ["cabeza", Vector3(-9, 0, 0), 0.0, 2], ["puerta", Vector3(0, -26, 0), 0.2, 1], ["cola", Vector3(30, 0, 0), 0.0, 1]]],
			}
		&"langostino_pica": # va de costado, tanteando el hielo con el pico y peinándolo con las antenas
			return {
				"idle": [2.8, Salon._par("antena_*0", Vector3(8, 14, 0), 0.0, 1) + Salon._par("antena_*1", Vector3(6, -12, 0), 0.3, 1) + _onda("cola_%d", 5, Vector3(4, 0, 0), 0.1) + Salon._par("tallo_*", Vector3(0, 0, 12), 0.2, 1) + Salon._fila("barbita_*", 3, Vector3(14, 0, 0), 0.1) + Salon._par("pinza_*", Vector3(6, 8, 0), 0.2, 1) + [["mango", Vector3(-6, 0, 0), 0.0, 3]]],
				"walk": [0.8, Salon._fila("pata_*", 4, Vector3(0, 16, 9), 0.25) + Salon._canas(4, Vector3(0, 0, 10)) + Salon._par("antena_*0", Vector3(10, 20, 0), 0.0, 1) + _onda("cola_%d", 5, Vector3(6, 4, 0), 0.1) + Salon._fila("barbita_*", 3, Vector3(20, 0, 0), 0.1) + [["cuerpo", Vector3(0, 4, 3), 0.0, 1]]],
				"run": [0.42, Salon._fila("pata_*", 4, Vector3(0, 26, 12), 0.25) + Salon._canas(4, Vector3(0, 0, 14)) + Salon._par("antena_*0", Vector3(-20, 30, 0), 0.0, 1) + Salon._par("antena_*1", Vector3(-20, 30, 0), 0.2, 1) + _onda("cola_%d", 5, Vector3(12, 0, 0), 0.08) + [["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"narval_punzon": # nada sobre la nieve: la ola le empieza en la cabeza y le sale por la cola
			return {
				"idle": [3.6, Salon._par("aleta_*0", Vector3(0, 6, 8), 0.1, 1) + [["cuerno", Vector3(2, 3, 0), 0.0, 1], ["vapor", "e", 0.7, 0.0, 1], ["cola", Vector3(9, 0, 0), 0.2, 1], ["cadera", Vector3(5, 0, 0), 0.1, 1], ["mandibula", Vector3(-6, 0, 0), 0.5, 1], ["cuerpo", Vector3(1, 0, 2), 0.0, 1]]],
				"walk": [1.1, Salon._par("aleta_*0", Vector3(0, 30, 12), 0.0, 1) + [["cabeza", Vector3(6, 0, 0), 0.0, 1], ["cuerpo", Vector3(5, 0, 2), 0.12, 1], ["cadera", Vector3(16, 0, 0), 0.35, 1], ["cola", Vector3(24, 0, 0), 0.5, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.1, 1], ["cuerno", Vector3(-5, 0, 0), 0.0, 1], ["vapor", "e", 0.6, 0.3, 1]]],
				"run": [0.56, Salon._par("aleta_*0", Vector3(0, 46, 22), 0.0, 1) + [["cabeza", Vector3(9, 0, 0), 0.0, 1], ["cuerpo", Vector3(9, 0, 3), 0.12, 1], ["cadera", Vector3(24, 0, 0), 0.35, 1], ["cola", Vector3(36, 0, 0), 0.5, 1], ["cuerpo", "p", Vector3(0, 0.16, 0), 0.1, 1], ["cuerno", Vector3(-8, 0, 0), 0.0, 1]]],
			}
		&"pangolin_rallador": # camina en dos tiempos, arrastrando la cola, y se va rallando solo
			return {
				"idle": [3.4, _onda("coraza_%d", 5, Vector3(4, 0, 0), 0.1) + _onda("cola_%d", 5, Vector3(0, 7, 0), 0.1) + Salon._par("oreja_*", Vector3(0, 0, 20), 0.0, 2) + [["lengua", Vector3(0, 14, 0), 0.0, 3], ["lengua", "p", Vector3(0, 0, 0.12), 0.0, 3], ["cabeza", Vector3(8, 16, 0), 0.0, 1]]],
				"walk": [1.1, _pasos(2, Vector3(24, 0, 3)) + Salon._canas(2, Vector3(-22, 0, 0)) + _onda("coraza_%d", 5, Vector3(5, 0, 3), 0.12) + _onda("cola_%d", 5, Vector3(0, 10, 0), 0.1) + [["cabeza", Vector3(6, -8, 0), 0.0, 1], ["cuerpo", Vector3(0, 5, 3), 0.0, 1]]],
				"run": [0.5, _pasos(2, Vector3(38, 0, 3)) + Salon._canas(2, Vector3(-34, 0, 0)) + _onda("coraza_%d", 5, Vector3(9, 0, 0), 0.1) + _onda("cola_%d", 5, Vector3(8, 6, 0), 0.1) + [["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["cabeza", Vector3(-10, 0, 0), 0.0, 1]]],
			}
		&"abejorro_granizo": # zumba bajo y pesado; cada tanto se cae un palmo y se acuerda de volar
			return {
				"idle": [1.6, Salon._par("ala_*", Vector3(0, 0, 36), 0.0, 10) + Salon._par("alita_*", Vector3(0, 0, 30), 0.1, 10) + _onda("abdomen_%d", 3, Vector3(5, 0, 0), 0.15) + Salon._fila("pata_*", 3, Vector3(8, 0, 0), 0.1) + Salon._par("antena_*", Vector3(10, 0, 10), 0.0, 2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(4, 8, 0), 0.0, 1]]],
				"walk": [1.0, Salon._par("ala_*", Vector3(0, 0, 40), 0.0, 7) + Salon._par("alita_*", Vector3(0, 0, 34), 0.1, 7) + _onda("abdomen_%d", 3, Vector3(8, 0, 0), 0.12) + Salon._fila("pata_*", 3, Vector3(14, 0, 0), 0.1) + [["cuerpo", "p", Vector3(0.08, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 12), 0.25, 1]]],
				"run": [0.56, Salon._par("ala_*", Vector3(0, 0, 44), 0.0, 5) + Salon._par("alita_*", Vector3(0, 0, 38), 0.1, 5) + _onda("abdomen_%d", 3, Vector3(12, 0, 0), 0.1) + Salon._fila("pata_*", 3, Vector3(26, 0, 0), 0.1) + Salon._par("mandibula_*", Vector3(0, 16, 0), 0.0, 2) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.0, 1], ["cuerpo", Vector3(-14, 0, 8), 0.0, 1]]],
			}
		&"repartidor_vacio": # repite el reparto: mira la libreta, busca el número, sigue
			return {
				"idle": [4.2, [["brazo_i", Vector3(34, 0, 0), 0.0, 1], ["antebrazo_i", Vector3(30, 0, 0), 0.05, 1], ["cabeza", Vector3(14, -20, 0), 0.05, 1], ["torso", Vector3(2, 6, 0), 0.0, 1], ["nucleo", "e", 0.12, 0.0, 2], ["barra", Vector3(0, 10, 0), 0.2, 1], ["charquito", "e", 0.15, 0.0, 1]]],
				"walk": [1.1, _pasos(1, Vector3(28, 0, 0)) + Salon._canas(1, Vector3(-34, 0, 0)) + [["torso", Vector3(0, -9, 5), 0.0, 1], ["brazo_i", Vector3(26, 0, 0), 0.5, 1], ["brazo_d", Vector3(8, 0, 0), 0.0, 1], ["cabeza", Vector3(0, 8, -5), 0.0, 1], ["barra", Vector3(10, 0, 8), 0.2, 2], ["delantal", Vector3(12, 0, 0), 0.0, 2]]],
				"run": [0.56, _pasos(1, Vector3(46, 0, 0)) + Salon._canas(1, Vector3(-58, 0, 0)) + [["torso", Vector3(-10, -14, 0), 0.0, 1], ["brazo_i", Vector3(52, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0.0, 1], ["cabeza", Vector3(8, 0, 8), 0.1, 2], ["barra", Vector3(26, 0, 14), 0.2, 1], ["delantal", Vector3(34, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"dama_compresas": # flota apenas: los pliegues se mueven a destiempo, como ropa tendida
			return {
				"idle": [4.0, _onda("pliegue_%d", 3, Vector3(5, 0, 5), 0.15) + _onda("latigo_%d", 3, Vector3(10, 8, 0), 0.12) + [["cabeza", Vector3(-10, 10, 6), 0.0, 1], ["brazo_d", Vector3(16, 0, 0), 0.1, 1], ["agua", Vector3(0, 20, 0), 0.0, 1], ["caida", Vector3(6, 0, 4), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1]]],
				"walk": [1.4, _onda("pliegue_%d", 3, Vector3(9, 0, 8), 0.12) + _onda("punta_%d", 6, Vector3(10, 0, 0), 0.16) + _onda("latigo_%d", 3, Vector3(14, 14, 0), 0.12) + Salon._par("manga_*", Vector3(18, 0, 0), 0.2, 1) + [["torso", Vector3(0, 5, 3), 0.0, 1], ["cabeza", Vector3(0, -5, 0), 0.0, 1], ["caida", Vector3(16, 0, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
				"run": [0.7, _onda("pliegue_%d", 3, Vector3(15, 0, 10), 0.12) + Salon._par("brazo_*", Vector3(-26, 0, 14), 0.0, 1) + _onda("latigo_%d", 3, Vector3(26, 18, 0), 0.1) + _onda("punta_%d", 6, Vector3(24, 0, 0), 0.16) + [["falda", Vector3(-12, 0, 0), 0.0, 1], ["torso", Vector3(-10, 8, 0), 0.0, 1], ["caida", Vector3(44, 0, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2]]],
			}
		&"gloton_granizado": # anda oliendo, con la lengua afuera; corriendo galopa y se le vuela el cucurucho
			return {
				"idle": [2.2, Salon._par("oreja_*", Vector3(0, 0, 18), 0.0, 3) + [["cabeza", Vector3(12, 18, 0), 0.0, 1], ["lengua", Vector3(0, 20, 0), 0.0, 2], ["cola_0", Vector3(0, 24, 0), 0.0, 2], ["cuerpo", "e", 0.03, 0.0, 2], ["cucurucho", Vector3(4, 0, 8), 0.1, 1], ["hocico", Vector3(5, 0, 0), 0.0, 5]]],
				"walk": [0.85, _pasos(2, Vector3(28, 0, 4)) + Salon._canas(2, Vector3(-28, 0, 0)) + [["cuerpo", Vector3(0, 5, 6), 0.0, 1], ["cabeza", Vector3(8, -6, 0), 0.0, 2], ["cola_0", Vector3(0, 18, 0), 0.2, 1], ["cucurucho", Vector3(6, 0, -8), 0.1, 1], ["cucharita", Vector3(0, 0, 14), 0.1, 2]]],
				"run": [0.44, Salon._par("pata_*0", Vector3(48, 0, 0), 0.0, 1, 0.08) + Salon._par("pata_*1", Vector3(48, 0, 0), 0.5, 1, 0.08) + Salon._canas(2, Vector3(-44, 0, 0)) + [["cuerpo", Vector3(14, 0, 0), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cola_0", Vector3(26, 0, 0), 0.0, 1], ["cucurucho", Vector3(24, 0, 0), 0.1, 1], ["lengua", Vector3(24, 0, 0), 0.0, 2], ["mandibula", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"budin_temblon": # tiembla siempre; para moverse, resbala el plato y el budín llega después
			return {
				"idle": [1.6, [["base", Vector3(3, 0, 3), 0.0, 2], ["medio", Vector3(4, 0, 4), 0.1, 2], ["cabeza", Vector3(6, 8, 5), 0.2, 2], ["crema_a", Vector3(8, 0, 8), 0.3, 2], ["medio", "e", 0.03, 0.1, 2], ["velita", Vector3(0, 0, 6), 0.0, 3], ["llama", "e", 0.4, 0.0, 5]]],
				"walk": [0.9, [["cuerpo", "p", Vector3(0, 0.05, -0.06), 0.0, 1], ["cuerpo", Vector3(4, 0, 0), 0.0, 1], ["base", Vector3(8, 0, 0), 0.15, 1], ["medio", Vector3(9, 0, 0), 0.25, 1], ["cabeza", Vector3(10, 0, 0), 0.35, 1], ["crema_a", Vector3(12, 0, 0), 0.45, 1], ["pata_0", Vector3(16, 0, 0), 0.0, 1], ["pata_1", Vector3(16, 0, 0), 0.5, 1], ["pata_2", Vector3(16, 0, 0), 0.0, 1], ["pata_3", Vector3(16, 0, 0), 0.5, 1]]],
				"run": [0.46, [["cuerpo", "p", Vector3(0, 0.14, -0.08), 0.0, 1], ["cuerpo", Vector3(8, 0, 0), 0.0, 1], ["base", Vector3(12, 0, 0), 0.15, 1], ["medio", Vector3(14, 0, 0), 0.25, 1], ["cabeza", Vector3(16, 0, 0), 0.35, 1], ["base", "e", 0.08, 0.2, 1], ["medio", "e", 0.08, 0.3, 1], ["crema_a", Vector3(18, 0, 0), 0.45, 1], ["velita", Vector3(30, 0, 0), 0.0, 1]]],
			}
		&"armino_aserrin": # corre como un resorte: se junta y se estira, y va perdiendo virutas
			return {
				"idle": [1.9, _onda("cola_%d", 4, Vector3(0, 12, 0), 0.1) + Salon._par("oreja_*", Vector3(0, 0, 14), 0.0, 3) + [["cuello", Vector3(10, 0, 0), 0.0, 2], ["cabeza", Vector3(0, 44, 0), 0.0, 1], ["hocico", Vector3(4, 0, 0), 0.0, 6], ["lomo_0", Vector3(4, 0, 0), 0.0, 2]]],
				"walk": [0.7, _pasos(2, Vector3(28, 0, 0)) + Salon._canas(2, Vector3(-26, 0, 0)) + _onda("cola_%d", 4, Vector3(6, 10, 0), 0.1) + [["lomo_0", Vector3(12, 0, 0), 0.0, 1], ["lomo_1", Vector3(-14, 0, 0), 0.1, 1], ["lomo_2", Vector3(10, 0, 0), 0.2, 1], ["cuello", Vector3(-8, 0, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1]]],
				"run": [0.36, Salon._par("pata_*0", Vector3(52, 0, 0), 0.0, 1, 0.05) + Salon._par("pata_*1", Vector3(52, 0, 0), 0.5, 1, 0.05) + Salon._canas(2, Vector3(-40, 0, 0)) + _onda("cola_%d", 4, Vector3(14, 0, 0), 0.1) + [["lomo_0", Vector3(26, 0, 0), 0.25, 1], ["lomo_1", Vector3(-28, 0, 0), 0.25, 1], ["lomo_2", Vector3(22, 0, 0), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.1, 1], ["cuello", Vector3(-14, 0, 0), 0.0, 1]]],
			}
	return {}

## En segundos reales: el golpe cae justo cuando se llena la marca (0,5 s el de cerca y 1 s el de las placas).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"oso_escarchero": # un zarpazo de cada lado y la caída con todo el peso
			o["attack_a"] = [2.0 , [[0.0, {}], [0.3, {"cuerpo": Vector3(8, 16, 0), "pata_d0": Vector3(60, 0, 30), "cana_d0": Vector3(-30, 0, 0), "cabeza": Vector3(0, 20, 0)}], [0.5, {"cuerpo": Vector3(-4, -18, -6), "pata_d0": Vector3(50, 0, -34), "garra_d0": Vector3(30, 0, 0), "cabeza": Vector3(0, -10, 0), "mandibula": Vector3(-24, 0, 0)}], [0.62, {"cuerpo": Vector3(2, -10, 4), "pata_i0": Vector3(60, 0, -30), "pata_d0": Vector3(0, 0, 0)}], [0.78, {"cuerpo": Vector3(-4, 18, 6), "pata_i0": Vector3(50, 0, 34), "garra_i0": Vector3(30, 0, 0)}], [1.08, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "pata_*0": Vector3(60, 0, 0), "cana_*0": Vector3(-40, 0, 0), "pata_*1": Vector3(-28, 0, 0), "cabeza": Vector3(-20, 0, 0)})], [1.3, Salon._am({"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.12, -0.4), "pata_*0": Vector3(30, 0, 10), "cana_*0": Vector3(-10, 0, 0), "pata_*1": Vector3(14, 0, 0), "mandibula": Vector3(-30, 0, 0), "cajon": Vector3(-20, 0, 0)})], [2.0 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.4, {"cuerpo": Vector3(4, 0, 0), "cabeza": Vector3(30, 0, 0), "joroba": Vector3(10, 0, 0)}], [0.8, {"cuerpo": Vector3(0, 40, 0), "cabeza": Vector3(20, 20, 0), "pata_d0": Vector3(30, 0, 0)}], [1.0, {"cuerpo": Vector3(6, 60, 0), "cabeza": Vector3(-30, 0, 0), "mandibula": Vector3(-34, 0, 0)}], [1.6, {"cuerpo": Vector3(2, -60, 4), "cabeza": Vector3(10, -20, 0), "pata_i0": Vector3(30, 0, 0), "cajon": Vector3(0, 0, 14)}], [2.2, Salon._am({"cuerpo": Vector3(22, 0, 0), "p:cuerpo": Vector3(0, 0.22, 0), "pata_*0": Vector3(44, 0, 8), "cana_*0": Vector3(-36, 0, 0), "cabeza": Vector3(-34, 0, 0), "mandibula": Vector3(-40, 0, 0)})], [2.75, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0), "pata_*0": Vector3(8, 0, 24), "cabeza": Vector3(16, 0, 0), "joroba": Vector3(-14, 0, 0), "cajon": Vector3(-24, 0, 0)})], [3.4 , {}]]]
		&"pinguino_sifon": # aprieta la palanca y barre con el pico, hasta que se queda sin gas
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"palanca": Vector3(-10, 0, 0), "cabeza": Vector3(10, 50, 0), "cuerpo": Vector3(4, 14, 0), "ala_*": Vector3(0, 0, 30)})], [0.5, Salon._am({"palanca": Vector3(26, 0, 0), "cabeza": Vector3(-10, 44, 0), "cuerpo": Vector3(-6, 14, 0), "ala_*": Vector3(0, 0, 50), "e:gota": Vector3(3, 3, 3)})], [0.72, Salon._am({"palanca": Vector3(26, 0, 0), "cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-8, 0, 0), "ala_*": Vector3(0, 0, 50), "e:gota": Vector3(3, 3, 3)})], [0.97, Salon._am({"palanca": Vector3(24, 0, 0), "cabeza": Vector3(-14, -46, 0), "cuerpo": Vector3(-8, -14, 0), "ala_*": Vector3(0, 0, 44), "e:gota": Vector3(2, 2, 2)})], [1.25, Salon._am({"palanca": Vector3(0, 0, 0), "cabeza": Vector3(20, -20, 0), "ala_*": Vector3(0, 0, 10)})], [1.7 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(10, 0, 0), "ala_*": Vector3(0, 0, 70), "cabeza": Vector3(-10, 0, 0)})], [0.7, Salon._am({"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.15), "ala_*": Vector3(20, 0, 90), "pata_*0": Vector3(-20, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(-84, 0, 0), "p:cuerpo": Vector3(0, -0.3, -0.3), "cabeza": Vector3(70, 0, 0), "ala_*": Vector3(0, 0, 34), "pata_*0": Vector3(-60, 0, 0)})], [1.5, Salon._am({"cuerpo": Vector3(-88, 0, 10), "p:cuerpo": Vector3(0, -0.36, -0.7), "cabeza": Vector3(74, 0, 0), "ala_*": Vector3(-30, 0, 50), "pata_*0": Vector3(-70, 0, 0)})], [2.1, Salon._am({"cuerpo": Vector3(-86, 0, -10), "p:cuerpo": Vector3(0, -0.36, -0.7), "cabeza": Vector3(74, 0, 0), "ala_*": Vector3(30, 0, 50), "pata_*0": Vector3(-60, 0, 0)})], [2.7, Salon._am({"cuerpo": Vector3(-86, 0, 0), "p:cuerpo": Vector3(0, -0.34, -0.5), "cabeza": Vector3(60, 0, 0), "ala_*": Vector3(0, 0, 20), "palanca": Vector3(26, 0, 0)})], [3.3 , {}]]]
		&"foca_barril": # rueda con el barril: una vuelta entera y el hocico adelante
			o["attack_a"] = [1.75 , [[0.0, {}], [0.28, Salon._am({"cuello": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.04, 0.2), "aleta_*0": Vector3(0, -30, 20), "cuerpo": Vector3(6, 0, 0)})], [0.5, Salon._am({"cuello": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.2), "cuerpo": Vector3(-6, 0, 60), "aleta_*0": Vector3(0, 0, 60)})], [0.74, Salon._am({"cuello": Vector3(-34, 0, 0), "p:cuerpo": Vector3(0, 0.08, -0.32), "cuerpo": Vector3(-4, 0, 180), "aleta_*0": Vector3(0, 0, 70), "cola": Vector3(0, 0, 40)})], [0.98, Salon._am({"cuello": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.4), "cuerpo": Vector3(0, 0, 300), "aleta_*0": Vector3(0, 0, 50)})], [1.12, {"cuerpo": Vector3(0, 0, 360), "cuello": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [1.3, {"cuerpo": Vector3(0, 0, 360), "cuello": Vector3(16, 0, 0), "cola": Vector3(-20, 0, 0)}], [1.74, {"cuerpo": Vector3(0, 0, 360)}], [1.75 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"cabeza": Vector3(20, 0, 0), "p:pelota": Vector3(0, -0.02, 0), "cuello": Vector3(16, 0, 0)}], [0.75, {"cabeza": Vector3(-24, 0, 0), "cuello": Vector3(-20, 0, 0), "p:pelota": Vector3(0, 0.3, 0)}], [1.0, Salon._am({"cabeza": Vector3(30, 0, 0), "cuello": Vector3(24, 0, 0), "p:pelota": Vector3(0, 1.3, -0.9), "aleta_*0": Vector3(0, 0, 40)})], [1.35, Salon._am({"cabeza": Vector3(36, 0, 0), "cuello": Vector3(20, 0, 0), "p:pelota": Vector3(0, 2.4, -2.6), "e:pelota": Vector3(0.01, 0.01, 0.01), "aleta_*0": Vector3(0, 20, -10)})], [2.0, Salon._am({"cuello": Vector3(14, 0, 0), "aleta_*0": Vector3(0, -34, -20), "e:pelota": Vector3(0.01, 0.01, 0.01), "p:pelota": Vector3(0, 1.4, 0), "cola": Vector3(-30, 0, 0)})], [2.4, Salon._am({"cuello": Vector3(10, 0, 0), "aleta_*0": Vector3(0, 34, -10), "e:pelota": Vector3(0.01, 0.01, 0.01), "p:pelota": Vector3(0, 1.4, 0)})], [2.9, Salon._am({"cabeza": Vector3(14, 0, 0), "cuello": Vector3(8, 0, 0), "p:pelota": Vector3(0, 0.7, 0), "e:pelota": Vector3(1.1, 1.1, 1.1), "aleta_*0": Vector3(0, -34, -20)})], [3.15, {"cabeza": Vector3(-14, 0, 0), "p:pelota": Vector3(0, -0.04, 0)}], [3.5 , {}]]]
		&"sorbetera_loca": # revolea la manija en redondo, con el balde entero girando atrás
			o["attack_a"] = [1.9 , [[0.0, {}], [0.3, Salon._am({"travesano": Vector3(0, -60, 0), "cuerpo": Vector3(0, -20, 0), "paleta_*": Vector3(0, 0, 10)})], [0.5, Salon._am({"travesano": Vector3(0, 20, 0), "cuerpo": Vector3(0, 0, -10), "brazo": Vector3(0, 0, -80), "paleta_*": Vector3(0, 0, 50)})], [0.72, Salon._am({"travesano": Vector3(0, 140, 0), "cuerpo": Vector3(0, 60, -12), "brazo": Vector3(0, 0, -88), "paleta_*": Vector3(0, 0, 70)})], [0.94, Salon._am({"travesano": Vector3(0, 280, 0), "cuerpo": Vector3(0, 120, -12), "brazo": Vector3(0, 0, -88), "paleta_*": Vector3(0, 0, 70)})], [1.12, {"travesano": Vector3(0, 400, 0), "cuerpo": Vector3(0, 160, -8), "brazo": Vector3(0, 0, -80), "lengua": Vector3(30, 0, 0)}], [1.4, {"travesano": Vector3(0, 380, 0), "cuerpo": Vector3(0, 80, 8), "brazo": Vector3(0, 0, -20), "lengua": Vector3(-30, 0, 0)}], [1.89, {"travesano": Vector3(0, 360, 0), "cuerpo": Vector3(0, 8, 0)}], [1.9 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"tapa": Vector3(20, 0, 0), "lengua": Vector3(-40, 0, 0), "e:hielo_picado": Vector3(1, 1.4, 1)}], [0.7, {"tapa": Vector3(0, 0, 0), "travesano": Vector3(0, 120, 0), "cuerpo": Vector3(0, 0, 8)}], [1.0, Salon._am({"travesano": Vector3(0, 270, 0), "cuerpo": Vector3(0, 0, -8), "p:cuerpo": Vector3(0, 0.05, 0), "paleta_*": Vector3(0, 0, 40)})], [1.4, Salon._am({"travesano": Vector3(0, 420, 0), "cuerpo": Vector3(6, 0, 6), "e:tacho": Vector3(1.1, 0.9, 1.1), "paleta_*": Vector3(0, 0, 60)})], [1.8, Salon._am({"travesano": Vector3(0, 570, 0), "cuerpo": Vector3(-6, 0, -6), "e:tacho": Vector3(0.94, 1.12, 0.94), "paleta_*": Vector3(0, 0, 40)})], [2.3, Salon._am({"travesano": Vector3(0, 720, 0), "cuerpo": Vector3(6, 0, -6), "e:tacho": Vector3(1.12, 0.9, 1.12), "paleta_*": Vector3(0, 0, 60)})], [2.8, {"travesano": Vector3(0, 870, 0), "tapa": Vector3(30, 0, 0), "lengua": Vector3(-60, 0, 0), "e:hielo_picado": Vector3(1.1, 2, 1.1), "p:cuerpo": Vector3(0, -0.05, 0)}], [3.2, {"travesano": Vector3(0, 1000, 0)}], [3.49, {"travesano": Vector3(0, 1080, 0)}], [3.5 , {}]]]
		&"barquillo_zancudo": # toma altura y clava el pico derecho para abajo; se le despega con un tirón
			o["attack_a"] = [1.65 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(12, 0, 0), "bocha": Vector3(14, 0, 0), "cabeza": Vector3(26, 0, 0), "pata_*0": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0.1)})], [0.5, Salon._am({"cuerpo": Vector3(-34, 0, 0), "bocha": Vector3(-26, 0, 0), "cabeza": Vector3(-24, 0, 0), "pata_*0": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, -0.3, -0.35), "cana_*0": Vector3(0, 0, 0), "oblea": Vector3(-30, 0, 0)})], [0.72, Salon._am({"cuerpo": Vector3(-34, 0, 0), "bocha": Vector3(-30, 0, 6), "cabeza": Vector3(-24, 0, 8), "pata_*0": Vector3(34, 0, 0), "p:cuerpo": Vector3(0, -0.32, -0.35)})], [0.9, Salon._am({"cuerpo": Vector3(-24, 0, 0), "bocha": Vector3(-20, 0, -10), "cabeza": Vector3(-10, 0, -14), "pata_*0": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, -0.2, -0.2)})], [1.15, Salon._am({"cuerpo": Vector3(14, 0, 0), "bocha": Vector3(16, 0, 0), "cabeza": Vector3(20, 0, 0), "pata_*0": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, 0.02, 0.15)})], [1.65 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 0, 10), "bocha": Vector3(0, 0, 12), "cabeza": Vector3(0, 0, 14), "pata_d0": Vector3(20, 0, 0), "cana_d0": Vector3(-30, 0, 0)}], [0.7, {"cuerpo": Vector3(0, 0, -12), "bocha": Vector3(0, 0, -14), "cabeza": Vector3(0, 0, -14), "pata_i0": Vector3(20, 0, 0), "cana_i0": Vector3(-30, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(6, 0, 0), "bocha": Vector3(8, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:chorreo_*": Vector3(1.2, 2.4, 1.2), "p:cuerpo": Vector3(0, -0.06, 0)})], [1.5, Salon._am({"cuerpo": Vector3(0, 0, -20), "bocha": Vector3(0, 0, -26), "cabeza": Vector3(0, 0, 24), "pata_*0": Vector3(0, 0, 0), "e:chorreo_*": Vector3(1.2, 2.8, 1.2)})], [2.0, Salon._am({"cuerpo": Vector3(0, 0, 20), "bocha": Vector3(0, 0, 28), "cabeza": Vector3(0, 0, -24), "e:chorreo_*": Vector3(1, 2.2, 1)})], [2.5, Salon._am({"cuerpo": Vector3(8, 0, 0), "bocha": Vector3(-10, 0, 0), "cabeza": Vector3(24, 0, 0), "e:chorreo_*": Vector3(1, 1.4, 1), "p:cuerpo": Vector3(0, 0.06, 0)})], [3.4 , {}]]]
		&"carro_hielero": # recula, baja las varas y embiste; al frenar, el pescante sigue de largo
			o["attack_a"] = [1.75 , [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, 0.04, 0.4), "cuerpo": Vector3(7, 0, 0), "vara_*": Vector3(-8, 0, 0), "rueda_i": Vector3(60, 0, 0), "rueda_d": Vector3(60, 0, 0), "puerta": Vector3(0, -10, 0)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0, -0.5), "cuerpo": Vector3(-5, 0, 0), "vara_*": Vector3(4, 0, 0), "rueda_i": Vector3(-120, 0, 0), "rueda_d": Vector3(-120, 0, 0), "campana": Vector3(40, 0, 0)})], [0.7, Salon._am({"p:cuerpo": Vector3(0, 0, -0.4), "cuerpo": Vector3(-2, 0, 0), "vara_*": Vector3(2, -10, 0), "rueda_i": Vector3(-110, 0, 0), "rueda_d": Vector3(-110, 0, 0)})], [0.92, Salon._am({"p:cuerpo": Vector3(0, 0.1, -0.55), "cuerpo": Vector3(-16, 0, 0), "vara_*": Vector3(16, -14, 0), "pescante": Vector3(-20, 0, 0), "campana": Vector3(-50, 0, 0), "puerta": Vector3(0, -34, 0)})], [1.25, {"p:cuerpo": Vector3(0, 0.02, -0.2), "cuerpo": Vector3(4, 0, 0), "campana": Vector3(30, 0, 0)}], [1.75 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, Salon._am({"campana": Vector3(0, 0, 50), "cuerpo": Vector3(0, 0, 3), "farol_*": Vector3(0, 0, 20)})], [0.7, Salon._am({"campana": Vector3(0, 0, -50), "cuerpo": Vector3(0, 0, -3), "farol_*": Vector3(0, 0, -10)})], [1.0, Salon._am({"puerta": Vector3(0, -110, 0), "cuerpo": Vector3(-9, 0, 0), "vara_*": Vector3(9, 0, 0), "campana": Vector3(0, 0, 40)})], [1.3, Salon._am({"puerta": Vector3(0, -120, 0), "cuerpo": Vector3(-10, 0, 0), "p:barra_a": Vector3(0, 0, -0.6), "e:barra_a": Vector3(0.05, 0.05, 0.05), "vara_*": Vector3(10, 0, 0)})], [1.7, Salon._am({"puerta": Vector3(0, -116, 0), "cuerpo": Vector3(-13, 0, 0), "p:barra_b": Vector3(0, 0, -0.6), "e:barra_b": Vector3(0.05, 0.05, 0.05), "e:barra_a": Vector3(0.05, 0.05, 0.05), "vara_*": Vector3(13, 0, 0)})], [2.3, Salon._am({"puerta": Vector3(0, -120, 0), "cuerpo": Vector3(-7, 0, 4), "e:barra_a": Vector3(0.05, 0.05, 0.05), "e:barra_b": Vector3(0.05, 0.05, 0.05), "vara_*": Vector3(7, 0, 0), "campana": Vector3(0, 0, -40)})], [3.1, Salon._am({"puerta": Vector3(0, -10, 0), "cuerpo": Vector3(5, 0, 0), "e:barra_a": Vector3(0.6, 0.6, 0.6), "e:barra_b": Vector3(0.6, 0.6, 0.6), "vara_*": Vector3(-5, 0, 0)})], [3.7 , {}]]]
		&"alce_serrador": # baja el testuz y asierra: entra, sale, entra y sale
			o["attack_a"] = [1.85 , [[0.0, {}], [0.3, Salon._am({"cuello": Vector3(-34, 0, 0), "cabeza": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0.25), "pata_*0": Vector3(16, 0, 0)})], [0.5, Salon._am({"cuello": Vector3(-60, 20, 0), "cabeza": Vector3(-24, 0, 20), "p:cuerpo": Vector3(0, -0.1, -0.3), "pata_*0": Vector3(-12, 0, 0), "sierra_*": Vector3(0, 0, -8)})], [0.67, Salon._am({"cuello": Vector3(-54, -14, 0), "cabeza": Vector3(-24, 0, -14), "p:cuerpo": Vector3(0, -0.08, 0.1), "pata_*0": Vector3(8, 0, 0), "sierra_*": Vector3(0, 0, 6)})], [0.84, Salon._am({"cuello": Vector3(-62, 20, 0), "cabeza": Vector3(-24, 0, 22), "p:cuerpo": Vector3(0, -0.1, -0.4), "pata_*0": Vector3(-14, 0, 0), "sierra_*": Vector3(0, 0, -10)})], [1.01, Salon._am({"cuello": Vector3(-54, -14, 0), "cabeza": Vector3(-24, 0, -14), "p:cuerpo": Vector3(0, -0.08, 0.1), "sierra_*": Vector3(0, 0, 8)})], [1.3, {"cuello": Vector3(10, 0, 0), "cabeza": Vector3(10, 0, 0), "papada": Vector3(-30, 0, 0)}], [1.85 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.4, {"cuello": Vector3(-40, 40, 0), "cabeza": Vector3(-20, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_d0": Vector3(-50, 0, 0)}], [0.7, {"cuello": Vector3(-46, -40, 0), "cabeza": Vector3(-20, 0, 0), "pata_i0": Vector3(30, 0, 0), "cana_i0": Vector3(-50, 0, 0)}], [1.0, Salon._am({"cuello": Vector3(-66, 0, 0), "cabeza": Vector3(-30, 0, 0), "cuerpo": Vector3(-8, 0, 0), "pata_*0": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, -0.08, -0.1), "sierra_*": Vector3(0, 0, -16)})], [1.35, Salon._am({"cuello": Vector3(-66, 0, 0), "cabeza": Vector3(-30, 0, 80), "cuerpo": Vector3(-8, 0, 0), "sierra_*": Vector3(0, 0, 10), "p:cuerpo": Vector3(0, -0.08, -0.3)})], [1.7, Salon._am({"cuello": Vector3(-62, 0, 0), "cabeza": Vector3(-30, 0, 80), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.08, 0.1), "sierra_*": Vector3(0, 0, -10)})], [2.1, Salon._am({"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, 0), "pata_*0": Vector3(50, 0, 0), "cana_*0": Vector3(-70, 0, 0), "cuerpo": Vector3(18, 0, 0), "p:cuerpo": Vector3(0, 0.18, 0), "pata_*1": Vector3(-18, 0, 0)})], [2.9, Salon._am({"cuello": Vector3(-46, 0, 0), "cabeza": Vector3(-20, 0, 0), "pata_*0": Vector3(0, 0, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.2), "papada": Vector3(40, 0, 0)})], [3.6 , {}]]]
		&"flamenco_termometro": # picotea en escala: cada picotazo sale desde más atrás y llega más lejos
			o["attack_a"] = [1.7 , [[0.0, {}], [0.3, Salon._am({"cuello_0": Vector3(30, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(-20, 0, 0), "cabeza": Vector3(20, 0, 0), "cuerpo": Vector3(6, 0, 0), "pata_*0": Vector3(-6, 0, 0)})], [0.5, Salon._am({"cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(-10, 0, 0), "cuello_2": Vector3(-20, 0, 0), "cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-6, 0, 0), "pata_*0": Vector3(6, 0, 0)})], [0.57, {"cuello_0": Vector3(0, 0, 0), "cuello_1": Vector3(10, 0, 0)}], [0.64, Salon._am({"cuello_0": Vector3(-46, 0, 0), "cuello_1": Vector3(-16, 0, 0), "cuello_2": Vector3(-10, 0, 0), "cabeza": Vector3(-16, 0, 0), "cuerpo": Vector3(-10, 0, 0), "pata_*0": Vector3(10, 0, 0)})], [0.78, Salon._am({"cuello_0": Vector3(-60, 0, 0), "cuello_1": Vector3(-10, 0, 0), "cuello_2": Vector3(-10, 0, 0), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(-16, 0, 0), "pata_*0": Vector3(16, 0, 0)})], [0.92, Salon._am({"cuello_0": Vector3(-76, 0, 0), "cuello_1": Vector3(10, 0, 0), "cuello_2": Vector3(-14, 0, 0), "cuello_3": Vector3(-40, 0, 0), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(-22, 0, 0), "pata_*0": Vector3(22, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.2), "mandibula": Vector3(-30, 0, 0)})], [1.25, {"cuello_0": Vector3(16, 0, 0), "cabeza": Vector3(10, 0, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, {"cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(-10, 0, 0), "cuello_3": Vector3(-30, 0, 0), "cabeza": Vector3(20, 0, 0)}], [1.0, Salon._am({"cuello_0": Vector3(34, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(-14, 0, 0), "cuello_3": Vector3(-42, 0, 0), "cabeza": Vector3(60, 0, 0), "ala_*": Vector3(0, 0, 60), "p:cuerpo": Vector3(0, 0.05, 0)})], [1.5, Salon._am({"cuello_0": Vector3(36, 0, 0), "cuello_1": Vector3(18, 0, 0), "cuello_2": Vector3(-14, 0, 0), "cuello_3": Vector3(-40, 0, 0), "cabeza": Vector3(66, 0, 0), "ala_*": Vector3(0, 0, 90), "e:mercurio_3": Vector3(1.5, 1.2, 1.5), "e:mercurio_2": Vector3(1.5, 1, 1.5)})], [2.4, Salon._am({"cuello_0": Vector3(-20, 0, 0), "cuello_1": Vector3(10, 0, 0), "cabeza": Vector3(-10, 0, 0), "ala_*": Vector3(0, 0, 40), "e:mercurio_1": Vector3(1.5, 1, 1.5)})], [2.6, Salon._am({"cuello_0": Vector3(-60, 0, 0), "cuello_1": Vector3(0, 0, 0), "cuello_3": Vector3(-20, 0, 0), "cabeza": Vector3(-20, 0, 0), "ala_*": Vector3(0, 0, 10), "cuerpo": Vector3(-10, 0, 0), "pata_*0": Vector3(10, 0, 0)})], [3.3, Salon._am({"cuello_0": Vector3(-30, 0, 0), "cuello_1": Vector3(16, 0, 0), "mandibula": Vector3(-24, 0, 0), "ala_*": Vector3(0, 0, 24)})], [3.7 , {}]]]
		&"bolsa_fiebre": # se junta, salta y se sienta encima; el agua sale para los costados
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"e:cuerpo": Vector3(1.16, 0.76, 1.16), "brazo_*": Vector3(0, 0, -10), "cuello": Vector3(10, 0, 0)})], [0.4, Salon._am({"e:cuerpo": Vector3(0.84, 1.3, 0.84), "p:cuerpo": Vector3(0, 0.6, -0.3), "brazo_*": Vector3(0, 0, 90), "pata_*0": Vector3(30, 0, 0)})], [0.5, Salon._am({"e:cuerpo": Vector3(1.34, 0.6, 1.34), "p:cuerpo": Vector3(0, -0.14, -0.5), "brazo_*": Vector3(0, 0, 60), "pata_*0": Vector3(70, 0, 20), "cuello": Vector3(0, 0, 0)})], [0.72, Salon._am({"e:cuerpo": Vector3(0.94, 1.12, 0.94), "p:cuerpo": Vector3(0, 0.05, -0.4), "brazo_*": Vector3(0, 0, 30)})], [0.95, Salon._am({"e:cuerpo": Vector3(1.24, 0.8, 1.24), "p:cuerpo": Vector3(0, -0.06, -0.4), "brazo_*": Vector3(0, 0, 70), "panza": Vector3(0, 0, 14)})], [1.25, {"e:cuerpo": Vector3(0.97, 1.05, 0.97), "p:cuerpo": Vector3(0, 0, -0.2), "panza": Vector3(0, 0, -10)}], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.4, Salon._am({"e:cuerpo": Vector3(1.06, 1.06, 1.06), "brazo_*": Vector3(0, 0, 60), "cuello": Vector3(0, 60, 0)})], [0.7, Salon._am({"e:cuerpo": Vector3(1.14, 1.14, 1.14), "brazo_*": Vector3(20, 0, 100), "cuello": Vector3(0, 200, 0)})], [1.0, Salon._am({"e:cuerpo": Vector3(1.24, 1.2, 1.24), "brazo_*": Vector3(0, 0, 130), "cuello": Vector3(0, 350, 0), "p:cuello": Vector3(0, 0.08, 0)})], [1.7, Salon._am({"e:cuerpo": Vector3(1.2, 1.24, 1.2), "cuello": Vector3(14, 360, 0), "p:cuello": Vector3(0, 0.12, 0), "brazo_*": Vector3(0, 0, 120), "panza": Vector3(0, 0, 10)})], [2.45, Salon._am({"e:cuerpo": Vector3(0.84, 0.88, 0.84), "cuello": Vector3(-6, 360, 0), "brazo_*": Vector3(0, 0, 20), "panza": Vector3(0, 0, -14)})], [3.0, {"e:cuerpo": Vector3(1.1, 0.94, 1.1), "cuello": Vector3(0, 360, 0)}], [3.39, {"cuello": Vector3(0, 360, 0)}], [3.4 , {}]]]
		&"frasco_tos": # abran la boca: baja la cuchara, la arrastra y remata con el revés
			o["attack_a"] = [1.95 , [[0.0, {}], [0.28, Salon._am({"brazo_d": Vector3(130, 0, 20), "antebrazo_d": Vector3(20, 0, 0), "cuerpo": Vector3(8, -16, 0), "pata_*0": Vector3(-8, 0, 0), "ceja_*": Vector3(0, 0, -20)})], [0.5, Salon._am({"brazo_d": Vector3(50, 0, -10), "antebrazo_d": Vector3(-10, 0, 0), "mango": Vector3(-24, 0, 0), "cuerpo": Vector3(-16, 14, 0), "pata_*0": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.03, -0.2)})], [0.85, {"brazo_d": Vector3(30, 0, -10), "antebrazo_d": Vector3(40, 0, 0), "mango": Vector3(10, 0, 0), "cuerpo": Vector3(-4, 8, 0), "p:cuerpo": Vector3(0, 0, 0.05)}], [1.08, {"brazo_d": Vector3(60, 0, 60), "antebrazo_d": Vector3(20, 0, 0), "cuerpo": Vector3(0, -46, 0), "mango": Vector3(0, 0, 60)}], [1.3, {"brazo_d": Vector3(60, 0, -50), "antebrazo_d": Vector3(10, 0, 0), "cuerpo": Vector3(-4, 56, 0), "mango": Vector3(0, 0, 60), "brazo_i": Vector3(-30, 0, 0)}], [1.6, {"brazo_d": Vector3(20, 0, 0), "cuerpo": Vector3(0, 10, 0)}], [1.95 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.4, {"brazo_i": Vector3(80, 0, -20), "antebrazo_i": Vector3(40, 0, 0), "prospecto": Vector3(30, 0, 0), "cuerpo": Vector3(0, 10, 0)}], [0.7, Salon._am({"brazo_i": Vector3(80, 0, -20), "antebrazo_i": Vector3(40, 0, 0), "ceja_*": Vector3(0, 0, 24), "cuerpo": Vector3(0, -6, 0)})], [1.0, {"brazo_d": Vector3(170, 0, 10), "mango": Vector3(40, 0, 0), "cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0)}], [1.5, {"brazo_d": Vector3(90, 0, 0), "mango": Vector3(-10, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [1.9, {"brazo_d": Vector3(90, 0, 60), "mango": Vector3(-10, 0, 0), "cuerpo": Vector3(0, -80, 0), "jarabe": Vector3(0, 0, 14)}], [2.3, {"brazo_d": Vector3(90, 0, 60), "mango": Vector3(-10, 0, 0), "cuerpo": Vector3(0, -170, 0), "jarabe": Vector3(0, 0, -14)}], [2.7, {"brazo_d": Vector3(90, 0, 60), "mango": Vector3(-10, 0, 0), "cuerpo": Vector3(0, -260, 0), "jarabe": Vector3(0, 0, 14)}], [3.2, Salon._am({"brazo_d": Vector3(140, 0, 0), "mango": Vector3(20, 0, 0), "cuerpo": Vector3(-8, -350, 0), "pata_*0": Vector3(8, 0, 0)})], [3.89, {"cuerpo": Vector3(0, -360, 0)}], [3.9 , {}]]]
		&"mamut_nevera": # cierra los colmillos como la tenaza de agarrar barras y pisa, una pata y la otra
			o["attack_a"] = [2.2 , [[0.0, {}], [0.3, Salon._am({"cabeza": Vector3(20, 0, 0), "colmillo_*": Vector3(0, -40, 0), "trompa_0": Vector3(40, 0, 0), "trompa_1": Vector3(30, 0, 0), "cuerpo": Vector3(2, 0, 0)})], [0.5, Salon._am({"cabeza": Vector3(-14, 0, 0), "colmillo_*": Vector3(0, -6, 0), "gancho_*": Vector3(0, -10, 0), "trompa_0": Vector3(50, 0, 0), "trompa_1": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)})], [0.72, Salon._am({"cabeza": Vector3(-20, 0, 0), "colmillo_*": Vector3(0, 20, 0), "gancho_*": Vector3(0, 16, 0), "trompa_0": Vector3(60, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35), "oreja_*": Vector3(0, 40, 0)})], [1.05, {"cabeza": Vector3(14, 0, 0), "cuerpo": Vector3(8, 0, 3), "pata_i0": Vector3(50, 0, 0), "cana_i0": Vector3(-50, 0, 0)}], [1.23, {"cabeza": Vector3(0, 0, 0), "cuerpo": Vector3(-3, 0, -3), "pata_d0": Vector3(50, 0, 0), "cana_d0": Vector3(-50, 0, 0), "pata_i0": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.2)}], [1.47, {"cuerpo": Vector3(-4, 0, 3), "p:cuerpo": Vector3(0, -0.08, -0.2), "pata_d0": Vector3(0, 0, 0), "puerta": Vector3(0, -24, 0)}], [1.8, {"cabeza": Vector3(6, 0, 0)}], [2.2 , {}]]]
			o["attack_b"] = [4.0 , [[0.0, {}], [0.4, Salon._am({"puerta": Vector3(0, -12, 0), "cabeza": Vector3(24, 0, 0), "trompa_0": Vector3(30, 0, 0), "oreja_*": Vector3(0, 40, 0)})], [0.7, {"puerta": Vector3(0, -4, 0), "cabeza": Vector3(30, 0, 0), "cuerpo": Vector3(5, 0, 0), "trompa_0": Vector3(60, 0, 0), "trompa_1": Vector3(40, 0, 0), "trompa_2": Vector3(30, 0, 0)}], [1.0, Salon._am({"puerta": Vector3(0, -120, 0), "cabeza": Vector3(34, 30, 0), "cuerpo": Vector3(8, 0, 0), "pata_*0": Vector3(20, 0, 0), "cana_*0": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.1), "e:interior": Vector3(1.1, 1.1, 1.6)})], [1.7, {"puerta": Vector3(0, -132, 0), "cabeza": Vector3(34, -30, 0), "cuerpo": Vector3(8, 0, 0), "e:interior": Vector3(1.1, 1.1, 2), "trompa_0": Vector3(60, 0, 20)}], [2.3, Salon._am({"puerta": Vector3(0, -120, 0), "cabeza": Vector3(20, 0, 0), "cuerpo": Vector3(14, 0, 0), "pata_*0": Vector3(34, 0, 0), "cana_*0": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.22, 0.1)})], [2.7, Salon._am({"puerta": Vector3(0, -60, 0), "cabeza": Vector3(-16, 0, 0), "cuerpo": Vector3(-5, 0, 0), "pata_*0": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.1), "bloque_0": Vector3(0, 0, 30), "bloque_3": Vector3(0, 0, -30)})], [3.3, {"puerta": Vector3(0, 6, 0), "cabeza": Vector3(4, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [4.0 , {}]]]
		&"langostino_pica": # dos pinchazos con el pico y un coletazo que le da la vuelta entera
			o["attack_a"] = [1.75 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(14, 0, 0), "cabeza": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.02, 0.25), "pinza_*": Vector3(0, -30, 0)})], [0.5, {"cuerpo": Vector3(-8, -6, 0), "cabeza": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0.1, 0, -0.45), "cola_0": Vector3(20, 0, 0)}], [0.6, {"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.1), "cabeza": Vector3(8, 0, 0)}], [0.7, {"cuerpo": Vector3(-8, 6, 0), "cabeza": Vector3(-6, 0, 0), "p:cuerpo": Vector3(-0.1, 0, -0.45), "cola_0": Vector3(20, 0, 0)}], [0.88, {"cuerpo": Vector3(0, -60, 0), "cola_0": Vector3(26, 0, 0), "cola_1": Vector3(20, 0, 0), "cola_2": Vector3(20, 0, 0)}], [1.05, Salon._am({"cuerpo": Vector3(0, 70, 0), "cola_0": Vector3(20, -30, 0), "cola_1": Vector3(20, -20, 0), "cola_2": Vector3(20, -20, 0), "cola_3": Vector3(20, 0, 0), "palma_*": Vector3(0, 30, 0)})], [1.35, {"cuerpo": Vector3(0, 20, 0), "cola_0": Vector3(0, 10, 0)}], [1.75 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.4, Salon._am({"cabeza": Vector3(30, 0, 0), "cuerpo": Vector3(10, 0, 0), "antena_*0": Vector3(-40, 0, 0), "tallo_*": Vector3(0, 0, -20)})], [0.7, {"cabeza": Vector3(-10, 0, 0), "cuerpo": Vector3(-4, 0, 0)}], [1.0, {"cabeza": Vector3(-30, 14, 0), "cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.1)}], [1.15, {"cabeza": Vector3(16, -10, 0), "cuerpo": Vector3(4, 0, 0)}], [1.3, {"cabeza": Vector3(-32, -14, 0), "cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.1)}], [1.45, {"cabeza": Vector3(16, 8, 0), "cuerpo": Vector3(4, 0, 0)}], [1.6, {"cabeza": Vector3(-32, 18, 0), "cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.1)}], [1.75, {"cabeza": Vector3(16, -18, 0), "cuerpo": Vector3(4, 0, 0)}], [1.9, {"cabeza": Vector3(-34, 0, 0), "cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.15)}], [2.4, Salon._am({"cabeza": Vector3(-34, 0, 0), "cuerpo": Vector3(-14, 0, 0), "pinza_*": Vector3(0, -40, 0)})], [2.95, Salon._am({"cabeza": Vector3(26, 0, 0), "cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0.2), "cola_0": Vector3(-30, 0, 0), "cola_1": Vector3(-20, 0, 0), "antena_*0": Vector3(30, 0, 0)})], [3.4 , {}]]]
		&"narval_punzon": # apunta, entra y gira sobre sí mismo para que la rosca agarre
			o["attack_a"] = [1.7 , [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, 0.02, 0.4), "cabeza": Vector3(-4, 0, 0), "cadera": Vector3(20, 0, 0), "aleta_*0": Vector3(0, -30, 10)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0.02, -0.45), "cuerpo": Vector3(0, 0, 40), "cadera": Vector3(-6, 0, 0), "cola": Vector3(-20, 0, 0), "aleta_*0": Vector3(0, 40, 0)})], [0.66, Salon._am({"p:cuerpo": Vector3(0, 0.1, -0.55), "cuerpo": Vector3(0, 0, 170), "aleta_*0": Vector3(0, 40, 0)})], [0.82, {"p:cuerpo": Vector3(0, 0.08, -0.55), "cuerpo": Vector3(0, 0, 320), "cola": Vector3(20, 0, 0)}], [1.0, {"p:cuerpo": Vector3(0, 0.02, -0.35), "cuerpo": Vector3(0, 0, 360)}], [1.3, {"cuerpo": Vector3(4, 0, 360), "cadera": Vector3(12, 0, 0)}], [1.69, {"cuerpo": Vector3(0, 0, 360)}], [1.7 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.1), "cola": Vector3(30, 0, 0), "cuerno": Vector3(0, 0, 0)}], [0.75, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "cadera": Vector3(-20, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, -0.7, -0.2), "cola": Vector3(-40, 0, 0), "aleta_*0": Vector3(0, 40, 0)})], [1.4, {"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -1.1, -0.2)}], [1.9, Salon._am({"cuerpo": Vector3(50, 30, 0), "p:cuerpo": Vector3(0, 0.1, 0), "cadera": Vector3(-20, 0, 0), "aleta_*0": Vector3(0, -20, 40)})], [2.3, {"cuerpo": Vector3(-50, 40, 0), "p:cuerpo": Vector3(0, -0.6, 0), "cola": Vector3(-40, 0, 0)}], [2.6, {"cuerpo": Vector3(0, -40, 0), "p:cuerpo": Vector3(0, -1.1, 0)}], [3.05, Salon._am({"cuerpo": Vector3(54, -30, 0), "p:cuerpo": Vector3(0, 0.2, 0), "cabeza": Vector3(10, 0, 0), "aleta_*0": Vector3(0, -20, 50)})], [3.4, {"cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.04, 0), "cadera": Vector3(10, 0, 0)}], [3.8 , {}]]]
		&"pangolin_rallador": # se enrolla y pasa rodando de un lado al otro, tres veces
			o["attack_a"] = [1.8 , [[0.0, {}], [0.28, Salon._am({"cuello": Vector3(-50, 0, 0), "cabeza": Vector3(-60, 0, 0), "cola_0": Vector3(-40, 0, 0), "cola_1": Vector3(-40, 0, 0), "cola_2": Vector3(-40, 0, 0), "pata_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(60, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0.1)})], [0.5, Salon._am({"cuerpo": Vector3(0, 90, 90), "p:cuerpo": Vector3(-0.4, -0.1, -0.2), "cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-50, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0)})], [0.72, Salon._am({"cuerpo": Vector3(0, 90, 240), "p:cuerpo": Vector3(0.5, -0.1, -0.4), "cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-50, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0)})], [0.94, Salon._am({"cuerpo": Vector3(0, 90, 80), "p:cuerpo": Vector3(-0.5, -0.1, -0.6), "cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-50, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0)})], [1.3, {"cuerpo": Vector3(0, 20, 0), "p:cuerpo": Vector3(0, 0, -0.2), "cuello": Vector3(-10, 0, 0), "cabeza": Vector3(10, 0, 0), "cola_0": Vector3(10, 0, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"cola_0": Vector3(0, 30, 0), "cola_1": Vector3(0, 30, 0), "cabeza": Vector3(-20, 0, 0), "cuerpo": Vector3(0, 0, 6)}], [0.75, {"cola_0": Vector3(0, -30, 0), "cola_1": Vector3(0, -30, 0), "cuerpo": Vector3(0, 0, -6), "cabeza": Vector3(-20, 0, 0)}], [1.0, Salon._am({"cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "cola_3": Vector3(-40, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0), "cuerpo": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0)})], [1.3, Salon._am({"cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "cola_3": Vector3(-40, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0), "cuerpo": Vector3(-200, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0)})], [1.6, Salon._am({"cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "cola_3": Vector3(-40, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0), "cuerpo": Vector3(-340, 0, 0), "p:cuerpo": Vector3(0, 0.15, 0)})], [1.9, Salon._am({"cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "cola_3": Vector3(-40, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0), "cuerpo": Vector3(-480, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0)})], [2.15, Salon._am({"cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-70, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-50, 0, 0), "cola_2": Vector3(-50, 0, 0), "cola_3": Vector3(-40, 0, 0), "pata_*0": Vector3(-70, 0, 0), "pata_*1": Vector3(70, 0, 0), "cuerpo": Vector3(-600, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0)})], [2.4, Salon._am({"cuerpo": Vector3(-706, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0), "pata_*0": Vector3(40, 0, 30), "pata_*1": Vector3(-40, 0, 30), "cola_0": Vector3(30, 0, 0), "cabeza": Vector3(20, 0, 0)})], [3.0, {"cuerpo": Vector3(-724, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0)}], [3.49, {"cuerpo": Vector3(-720, 0, 0)}], [3.5 , {}]]]
		&"abejorro_granizo": # dobla el abdomen por abajo, pincha y se arranca el aguijón
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.2), "abdomen_0": Vector3(-20, 0, 0), "abdomen_1": Vector3(-20, 0, 0), "ala_*": Vector3(0, 0, 50)})], [0.4, Salon._am({"cuerpo": Vector3(50, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.1), "abdomen_0": Vector3(40, 0, 0), "ala_*": Vector3(0, 0, -30)})], [0.5, Salon._am({"cuerpo": Vector3(66, 0, 0), "p:cuerpo": Vector3(0, -0.5, -0.4), "abdomen_0": Vector3(40, 0, 0), "abdomen_1": Vector3(30, 0, 0), "abdomen_2": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, 50)})], [0.66, Salon._am({"cuerpo": Vector3(66, 0, 0), "p:cuerpo": Vector3(0, -0.5, -0.4), "abdomen_0": Vector3(40, 0, 0), "abdomen_1": Vector3(30, 0, 0), "abdomen_2": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, -30)})], [0.85, Salon._am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.3), "e:aguijon": Vector3(0.05, 0.05, 0.05), "ala_*": Vector3(0, 0, 50)})], [1.05, Salon._am({"cuerpo": Vector3(0, 0, 14), "p:cuerpo": Vector3(0, 0.15, 0.2), "e:aguijon": Vector3(0.05, 0.05, 0.05), "ala_*": Vector3(0, 0, -30)})], [1.4, Salon._am({"e:aguijon": Vector3(0.8, 0.8, 0.8), "ala_*": Vector3(0, 0, 40)})], [1.6 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, 0.4, 0), "ala_*": Vector3(0, 0, 50), "cuerpo": Vector3(10, 0, 0)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0.5, 0), "ala_*": Vector3(0, 0, -30), "cuerpo": Vector3(0, 60, 0)})], [0.75, Salon._am({"p:cuerpo": Vector3(0, 0.6, 0), "ala_*": Vector3(0, 0, 50), "cuerpo": Vector3(0, 140, 0), "cana_*2": Vector3(0, 0, -30)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, 0.65, 0), "cuerpo": Vector3(0, 230, 0), "ala_*": Vector3(0, 0, -30), "pata_*2": Vector3(0, 0, 50), "e:cesta_*": Vector3(2, 2, 2)})], [1.4, Salon._am({"p:cuerpo": Vector3(0, 0.6, 0), "cuerpo": Vector3(0, 360, 0), "ala_*": Vector3(0, 0, 50), "pata_*2": Vector3(0, 0, 60), "e:cesta_*": Vector3(0.3, 0.3, 0.3)})], [1.9, Salon._am({"p:cuerpo": Vector3(0, 0.6, 0), "cuerpo": Vector3(0, 480, 0), "ala_*": Vector3(0, 0, -30), "abdomen_0": Vector3(-20, 0, 0), "e:cesta_*": Vector3(0.3, 0.3, 0.3)})], [2.5, Salon._am({"p:cuerpo": Vector3(0, 0.35, 0), "cuerpo": Vector3(10, 640, 0), "ala_*": Vector3(0, 0, 50), "abdomen_0": Vector3(20, 0, 0), "e:cesta_*": Vector3(0.5, 0.5, 0.5)})], [3.0, Salon._am({"p:cuerpo": Vector3(0, 0.1, 0), "cuerpo": Vector3(0, 716, 0), "ala_*": Vector3(0, 0, -20)})], [3.39, {"cuerpo": Vector3(0, 720, 0)}], [3.4 , {}]]]
		&"repartidor_vacio": # abre la tenaza, la cierra adelante y suelta la barra un paso más allá
			o["attack_a"] = [1.95 , [[0.0, {}], [0.28, {"brazo_d": Vector3(70, 0, 30), "antebrazo_d": Vector3(30, 0, 0), "brazo_a": Vector3(0, 40, 0), "brazo_b": Vector3(0, -40, 0), "torso": Vector3(6, -30, 0)}], [0.5, {"brazo_d": Vector3(80, 0, -14), "antebrazo_d": Vector3(-10, 0, 0), "brazo_a": Vector3(0, -8, 0), "brazo_b": Vector3(0, 8, 0), "torso": Vector3(-14, 16, 0), "pata_i0": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.25)}], [0.75, {"brazo_d": Vector3(100, 0, -10), "antebrazo_d": Vector3(10, 0, 0), "brazo_a": Vector3(0, -8, 0), "brazo_b": Vector3(0, 8, 0), "torso": Vector3(4, 4, 0), "brazo_i": Vector3(70, 0, -20)}], [0.98, {"brazo_d": Vector3(150, 0, -10), "antebrazo_d": Vector3(20, 0, 0), "torso": Vector3(12, 0, 0), "cabeza": Vector3(16, 0, 0), "brazo_i": Vector3(130, 0, -20)}], [1.15, {"brazo_d": Vector3(50, 0, -10), "antebrazo_d": Vector3(-10, 0, 0), "brazo_a": Vector3(0, 30, 0), "brazo_b": Vector3(0, -30, 0), "p:barra": Vector3(0, -0.5, -0.4), "torso": Vector3(-24, 0, 0), "pata_d0": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, -0.08, -0.35)}], [1.5, {"brazo_a": Vector3(0, 16, 0), "brazo_b": Vector3(0, -16, 0), "e:barra": Vector3(0.1, 0.1, 0.1), "torso": Vector3(0, 0, 0)}], [1.95 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.35, {"brazo_i": Vector3(80, 0, 0), "antebrazo_i": Vector3(50, 0, 0), "cabeza": Vector3(20, -20, 0)}], [0.7, {"brazo_d": Vector3(100, 0, -10), "torso": Vector3(0, 10, 0), "cabeza": Vector3(0, 20, 0)}], [1.0, {"brazo_d": Vector3(70, 0, -10), "antebrazo_d": Vector3(20, 0, 0), "torso": Vector3(-10, 10, 0)}], [1.25, {"brazo_d": Vector3(110, 0, 40), "torso": Vector3(4, -50, 0), "pata_i0": Vector3(20, 0, 0)}], [1.6, {"brazo_d": Vector3(60, 0, 40), "torso": Vector3(-12, -50, 0), "e:barra": Vector3(0.1, 0.1, 0.1), "pata_i0": Vector3(20, 0, 0)}], [1.95, {"brazo_d": Vector3(110, 0, -40), "torso": Vector3(4, 50, 0), "pata_d0": Vector3(20, 0, 0)}], [2.3, {"brazo_d": Vector3(60, 0, -40), "torso": Vector3(-12, 50, 0), "e:barra": Vector3(0.1, 0.1, 0.1), "pata_d0": Vector3(20, 0, 0)}], [2.75, {"brazo_d": Vector3(110, 0, 40), "torso": Vector3(4, -50, 0)}], [3.1, {"brazo_d": Vector3(60, 0, 0), "torso": Vector3(-16, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:barra": Vector3(0.1, 0.1, 0.1), "brazo_i": Vector3(20, 0, 20)}], [3.5, {"cabeza": Vector3(-14, 0, 0), "torso": Vector3(-6, 0, 0), "e:barra": Vector3(0.7, 0.7, 0.7)}], [3.9 , {}]]]
		&"dama_compresas": # un latigazo de paño, el revés, y lo escurre de punta
			o["attack_a"] = [1.85 , [[0.0, {}], [0.28, {"brazo_d": Vector3(60, 0, 80), "antebrazo_d": Vector3(-10, 0, 0), "torso": Vector3(4, -36, 0), "latigo_0": Vector3(30, 0, 0), "latigo_1": Vector3(30, 40, 0)}], [0.5, {"brazo_d": Vector3(80, 0, -20), "antebrazo_d": Vector3(-20, 0, 0), "torso": Vector3(-10, 34, 0), "latigo_0": Vector3(20, 20, 0), "latigo_1": Vector3(0, 30, 0), "latigo_2": Vector3(0, 30, 0)}], [0.64, {"brazo_d": Vector3(80, 0, -50), "torso": Vector3(-6, 46, 0), "latigo_1": Vector3(20, -40, 0)}], [0.77, {"brazo_d": Vector3(80, 0, 50), "antebrazo_d": Vector3(-20, 0, 0), "torso": Vector3(-10, -34, 0), "latigo_0": Vector3(20, -20, 0), "latigo_1": Vector3(0, -30, 0), "latigo_2": Vector3(0, -30, 0), "falda": Vector3(0, -14, 0)}], [1.0, Salon._am({"brazo_d": Vector3(70, 0, 0), "brazo_i": Vector3(70, 0, 0), "antebrazo_*": Vector3(40, 0, -20), "torso": Vector3(4, 0, 0), "latigo_0": Vector3(40, 0, 0)})], [1.2, Salon._am({"brazo_d": Vector3(74, 0, -10), "brazo_i": Vector3(74, 0, 10), "antebrazo_*": Vector3(-10, 0, -30), "torso": Vector3(-18, 0, 0), "latigo_0": Vector3(16, 0, 60), "latigo_1": Vector3(0, 0, 60), "e:goteo": Vector3(3, 3, 3)})], [1.45, Salon._am({"brazo_*": Vector3(50, 0, 0), "torso": Vector3(-14, 0, 0), "e:goteo": Vector3(2, 2, 2)})], [1.85 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, Salon._am({"brazo_*": Vector3(150, 0, -10), "torso": Vector3(4, 0, 0), "cabeza": Vector3(10, 0, 0)})], [0.7, Salon._am({"brazo_*": Vector3(160, 0, -20), "palangana": Vector3(14, 0, 0), "cabeza": Vector3(6, 0, 0)})], [1.0, Salon._am({"brazo_*": Vector3(80, 0, 60), "palangana": Vector3(-34, 0, 0), "cabeza": Vector3(-10, 0, 0), "torso": Vector3(-10, 0, 0), "e:agua": Vector3(1, 3, 1)})], [1.5, Salon._am({"brazo_*": Vector3(70, 0, 84), "palangana": Vector3(0, 0, 0), "torso": Vector3(-6, 30, 0), "latigo_0": Vector3(40, 0, 0)})], [2.0, Salon._am({"brazo_*": Vector3(70, 0, 84), "torso": Vector3(-6, -30, 0), "latigo_0": Vector3(40, 0, 0), "caida": Vector3(30, 0, 0)})], [2.45, Salon._am({"brazo_*": Vector3(100, 0, 20), "torso": Vector3(-24, 0, 0), "cabeza": Vector3(-20, 0, 0), "falda": Vector3(8, 0, 0)})], [2.8, Salon._am({"brazo_*": Vector3(60, 0, 70), "torso": Vector3(6, 0, 0), "latigo_0": Vector3(30, 0, 0)})], [3.3, Salon._am({"brazo_*": Vector3(60, 0, 0), "torso": Vector3(-20, 0, 0), "cabeza": Vector3(-14, 0, 0)})], [3.8 , {}]]]
		&"gloton_granizado": # tres mordiscos caminados, sin masticar
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, {"cuello": Vector3(20, 0, 0), "cabeza": Vector3(14, 0, 0), "mandibula": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0.15), "cola_0": Vector3(30, 0, 0)}], [0.44, {"cuello": Vector3(-10, 0, 0), "mandibula": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15)}], [0.5, {"cuello": Vector3(-16, -10, 0), "mandibula": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "pata_i0": Vector3(30, 0, 0), "pata_d1": Vector3(30, 0, 0)}], [0.62, {"cuello": Vector3(4, 0, 0), "mandibula": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, 0.04, -0.35)}], [0.69, {"cuello": Vector3(-18, 14, 0), "mandibula": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0, -0.45), "pata_d0": Vector3(30, 0, 0), "pata_i1": Vector3(30, 0, 0)}], [0.81, {"cuello": Vector3(4, 0, 0), "mandibula": Vector3(-50, 0, 0), "p:cuerpo": Vector3(0, 0.04, -0.55)}], [0.88, {"cuello": Vector3(-22, 0, 0), "cabeza": Vector3(-10, 0, 20), "mandibula": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0, -0.65), "pata_i0": Vector3(30, 0, 0)}], [1.2, {"cuello": Vector3(16, 0, 0), "mandibula": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3), "lengua": Vector3(30, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, {"cuerpo": Vector3(-8, 0, 0), "cabeza": Vector3(-20, 0, 0), "lengua": Vector3(-30, 0, 0)}], [0.7, {"cuerpo": Vector3(0, 0, 20), "cola_0": Vector3(0, 30, 0), "e:raspado_a": Vector3(1.1, 1.2, 1.1)}], [1.0, {"cuerpo": Vector3(0, 0, -24), "cola_0": Vector3(0, -30, 0), "e:raspado_b": Vector3(1.1, 1.4, 1.1), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(-40, 0, 0)}], [1.3, {"cuerpo": Vector3(0, 0, 24), "e:raspado_c": Vector3(1.1, 1.4, 1.1), "cola_0": Vector3(0, 30, 0)}], [1.6, {"cuerpo": Vector3(0, 0, -24), "e:raspado_a": Vector3(0.9, 0.6, 0.9), "cola_0": Vector3(0, -30, 0)}], [2.0, {"cuerpo": Vector3(0, 0, 18), "e:raspado_a": Vector3(0.9, 0.6, 0.9), "e:raspado_b": Vector3(0.9, 0.6, 0.9)}], [2.5, {"cuerpo": Vector3(0, 0, 0), "cabeza": Vector3(26, 0, 0), "cuello": Vector3(14, 0, 0), "mandibula": Vector3(-50, 0, 0), "lengua": Vector3(-30, 0, 0), "e:raspado_a": Vector3(0.9, 0.6, 0.9), "e:raspado_b": Vector3(0.9, 0.6, 0.9), "e:raspado_c": Vector3(0.9, 0.6, 0.9)}], [3.0, {"cabeza": Vector3(-10, 0, 0), "mandibula": Vector3(-14, 0, 0), "lengua": Vector3(20, 0, 0)}], [3.5 , {}]]]
		&"budin_temblon": # se aplasta, y el temblor le sube del plato a la guinda y vuelve a bajar
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, {"e:base": Vector3(0.9, 1.2, 0.9), "e:medio": Vector3(0.92, 1.16, 0.92), "p:cuerpo": Vector3(0, 0.12, 0)}], [0.5, {"e:base": Vector3(1.24, 0.6, 1.24), "e:medio": Vector3(1.16, 0.7, 1.16), "e:cabeza": Vector3(1.1, 0.8, 1.1), "p:cuerpo": Vector3(0, -0.04, 0)}], [0.65, {"e:base": Vector3(0.94, 1.1, 0.94), "e:medio": Vector3(1.2, 0.7, 1.2), "e:cabeza": Vector3(0.9, 1.2, 0.9)}], [0.8, {"e:base": Vector3(1.1, 0.86, 1.1), "e:medio": Vector3(0.9, 1.2, 0.9), "e:cabeza": Vector3(1.24, 0.7, 1.24), "crema_a": Vector3(0, 0, 24)}], [0.95, {"e:base": Vector3(0.96, 1.04, 0.96), "e:medio": Vector3(1.1, 0.9, 1.1), "crema_a": Vector3(0, 0, -24)}], [1.12, {"e:base": Vector3(1.26, 0.62, 1.26), "e:medio": Vector3(1.2, 0.7, 1.2), "e:cabeza": Vector3(1.14, 0.8, 1.14)}], [1.35, {"e:base": Vector3(0.94, 1.08, 0.94), "e:medio": Vector3(0.95, 1.06, 0.95)}], [1.7 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.4, {"cabeza": Vector3(0, 40, 0), "medio": Vector3(0, 20, 0), "e:llama": Vector3(2, 2, 2)}], [0.7, {"cabeza": Vector3(0, -40, 0), "medio": Vector3(0, -20, 0), "cuchillo": Vector3(0, 0, 40), "p:cuchillo": Vector3(0, 0.4, 0)}], [1.0, {"p:cuchillo": Vector3(-0.5, 1.1, 0), "cuchillo": Vector3(-70, 0, 0), "cabeza": Vector3(14, 0, 0), "e:llama": Vector3(3, 3, 3)}], [1.4, {"p:cuchillo": Vector3(-0.5, 0.7, -0.1), "cuchillo": Vector3(-80, 40, 0), "cuerpo": Vector3(0, 40, 0)}], [1.8, {"p:cuchillo": Vector3(-0.5, 1.1, 0), "cuchillo": Vector3(-80, 80, 0), "cuerpo": Vector3(0, 120, 0), "base": Vector3(4, 0, 4)}], [2.1, {"p:cuchillo": Vector3(-0.5, 0.7, -0.1), "cuchillo": Vector3(-80, 120, 0), "cuerpo": Vector3(0, 190, 0)}], [2.5, {"p:cuchillo": Vector3(-0.5, 1.1, 0), "cuchillo": Vector3(-70, 160, 0), "cuerpo": Vector3(0, 280, 0), "medio": Vector3(-6, 0, 6)}], [3.1, {"e:base": Vector3(1.12, 0.8, 1.12), "e:medio": Vector3(1.08, 0.86, 1.08), "cuerpo": Vector3(0, 350, 0), "e:llama": Vector3(0.1, 0.1, 0.1)}], [3.69, {"cuerpo": Vector3(0, 360, 0)}], [3.7 , {}]]]
		&"armino_aserrin": # tres tiros en zigzag y vuelve por el medio, todo en un segundo
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, {"lomo_0": Vector3(30, 0, 0), "lomo_1": Vector3(-40, 0, 0), "lomo_2": Vector3(20, 0, 0), "cuello": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0.15)}], [0.5, Salon._am({"cuerpo": Vector3(0, -46, 0), "p:cuerpo": Vector3(0.4, 0.06, -0.35), "lomo_0": Vector3(-10, 20, 0), "cuello": Vector3(-20, 0, 0), "pata_*0": Vector3(50, 0, 0), "pata_*1": Vector3(-40, 0, 0), "mandibula": Vector3(-30, 0, 0)})], [0.63, Salon._am({"cuerpo": Vector3(0, 46, 0), "p:cuerpo": Vector3(-0.4, 0.06, -0.7), "lomo_0": Vector3(-10, -24, 0), "cuello": Vector3(-20, 0, 0), "pata_*0": Vector3(-30, 0, 0), "pata_*1": Vector3(40, 0, 0)})], [0.76, Salon._am({"cuerpo": Vector3(0, -46, 0), "p:cuerpo": Vector3(0.4, 0.06, -1.0), "lomo_0": Vector3(-10, 24, 0), "cuello": Vector3(-20, 0, 0), "pata_*0": Vector3(50, 0, 0), "pata_*1": Vector3(-40, 0, 0), "mandibula": Vector3(-30, 0, 0)})], [0.88, {"cuerpo": Vector3(0, -120, 0), "p:cuerpo": Vector3(0.1, 0.12, -1.0), "lomo_0": Vector3(0, 40, 0), "lomo_1": Vector3(0, 30, 0)}], [1.0, Salon._am({"cuerpo": Vector3(0, -180, 0), "p:cuerpo": Vector3(0, 0.05, -0.3), "pata_*0": Vector3(50, 0, 0), "pata_*1": Vector3(-40, 0, 0), "cola_0": Vector3(-30, 0, 0)})], [1.3, {"cuerpo": Vector3(0, -320, 0), "lomo_0": Vector3(0, 20, 0)}], [1.59, {"cuerpo": Vector3(0, -360, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.4, Salon._am({"cuello": Vector3(50, 0, 0), "cabeza": Vector3(-20, 0, 0), "lomo_0": Vector3(-30, 0, 0), "pata_*0": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0)})], [0.7, {"cuello": Vector3(-30, 0, 0), "pata_i0": Vector3(50, 0, 0), "pata_d0": Vector3(-20, 0, 0)}], [1.0, {"cuello": Vector3(-30, 0, 0), "pata_i0": Vector3(-30, 0, 0), "pata_d0": Vector3(50, 0, 0), "cola_0": Vector3(30, 0, 0)}], [1.2, Salon._am({"cuerpo": Vector3(0, 165, 0), "pata_*1": Vector3(-50, 0, 0), "cana_*1": Vector3(30, 0, 0), "cola_0": Vector3(40, 0, 0), "cola_1": Vector3(20, 0, 0)})], [1.4, Salon._am({"cuerpo": Vector3(0, 180, 0), "pata_*1": Vector3(40, 0, 0), "cana_*1": Vector3(-30, 0, 0)})], [1.6, Salon._am({"cuerpo": Vector3(0, 190, 0), "pata_*1": Vector3(-50, 0, 0), "cola_0": Vector3(40, 20, 0)})], [1.8, Salon._am({"cuerpo": Vector3(0, 170, 0), "pata_*1": Vector3(40, 0, 0), "cola_0": Vector3(40, -20, 0)})], [2.0, Salon._am({"cuerpo": Vector3(0, 180, 0), "pata_*1": Vector3(-50, 0, 0)})], [2.5, {"cuerpo": Vector3(0, 300, 0), "lomo_0": Vector3(20, 0, 0), "cuello": Vector3(30, 0, 0)}], [3.0, Salon._am({"cuerpo": Vector3(0, 360, 0), "cuello": Vector3(50, 0, 0), "lomo_0": Vector3(-20, 0, 0), "cabeza": Vector3(-30, 0, 0), "oreja_*": Vector3(0, 0, -14)})], [3.49, {"cuerpo": Vector3(0, 360, 0)}], [3.5 , {}]]]
	return _comunes(o, "cuerpo", cae, echa)

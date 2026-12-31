extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Los veinte bichos de Los Señuelos (Marjal de los Ecos). Zacarías Quiroz talló un pueblo entero para engañar al eco, y al eco le
## gustó tanto que también creyó en los patos. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"cedro": ["madera_viga", "9a6640", 0.7, 2.0, 1.0, 0.0], "balsa": ["madera_tabla", "dcc096", 0.8, 2.2, 1.0, 0.0],
	"corte": ["madera_tabla", "f0d6a4", 0.75, 2.8, 1.0, 0.0], "tabla": ["madera_tabla", "8a6a48", 0.85, 2.0, 1.0, 0.0],
	"mojada": ["madera_viga", "4c3e32", 0.45, 2.0, 1.0, 0.0], "verdin": ["madera_viga", "5e6c44", 0.8, 2.0, 1.0, 0.0],
	"barniz": ["madera_tabla", "a4562a", 0.2, 1.8, 1.0, 0.0], "corteza": ["corteza_muerta", "6e5a46", 0.95, 1.8, 1.0, 0.0],
	"verde": ["madera_tabla", "24664a", 0.3, 1.8, 1.0, 0.1], "blanco": ["madera_tabla", "efe8d6", 0.5, 2.0, 1.0, 0.0],
	"negro": ["madera_tabla", "26282c", 0.45, 2.0, 1.0, 0.0], "rojo": ["madera_tabla", "b63a2a", 0.4, 2.0, 1.0, 0.0],
	"ocre": ["madera_tabla", "dc9a30", 0.45, 2.0, 1.0, 0.0], "azul": ["madera_tabla", "2e6a9c", 0.35, 2.0, 1.0, 0.0],
	"gris": ["madera_tabla", "8e989e", 0.55, 2.0, 1.0, 0.0], "pardo": ["madera_tabla", "745034", 0.55, 2.0, 1.0, 0.0],
	"canela": ["madera_tabla", "b8763e", 0.55, 2.0, 1.0, 0.0], "rosado": ["madera_tabla", "dc9c8a", 0.55, 2.0, 1.0, 0.0],
	"hierro": ["hierro", "464a4e", 0.5, 2.4, 1.0, 0.85], "acero": ["hierro", "bcc6cc", 0.22, 2.4, 1.0, 0.9],
	"plomo": ["hierro", "7c8088", 0.65, 2.0, 1.0, 0.6], "laton": ["bronce", "d8a846", 0.28, 2.0, 1.0, 0.9],
	"herrumbre": ["hierro", "8e4e2c", 0.85, 2.6, 1.0, 0.3], "cromo": ["hierro", "e4eaf0", 0.08, 1.6, 1.0, 1.0],
	"soga": ["paja", "c4a266", 0.95, 3.0, 1.0, 0.0], "mimbre": ["paja", "b08448", 0.85, 2.6, 1.0, 0.0],
	"junco": ["paja", "7a8c44", 0.9, 2.2, 1.0, 0.0], "junco_seco": ["paja", "c4ac68", 0.95, 2.2, 1.0, 0.0],
	"totora": ["pelaje", "5c3a22", 1.0, 3.0, 1.0, 0.0], "lona": ["tela", "8c8a62", 0.95, 1.8, 1.0, 0.0],
	"trapo": ["tela", "e6dcc4", 0.95, 2.0, 1.0, 0.0], "pano_rojo": ["tela", "a83c30", 0.95, 2.2, 1.0, 0.0],
	"cuero": ["cuero", "7c4c2c", 0.6, 2.2, 1.0, 0.0], "goma": ["cuero", "2a2a2c", 0.6, 2.2, 1.0, 0.0],
	"pelo": ["pelaje", "6e4c30", 0.95, 2.4, 1.0, 0.0], "pelo_claro": ["pelaje", "c4a47c", 0.95, 2.4, 1.0, 0.0],
	"caparazon": ["piel_bicho", "5a5c38", 0.6, 1.8, 1.0, 0.0], "piel": ["piel_bicho", "88885a", 0.6, 2.2, 1.0, 0.0],
	"lapiz": ["tela", "4c4a4c", 0.9, 2.0, 1.0, 0.0], "hueco": ["tela", "0d0e12", 1.0, 2.0, 1.0, 0.0],
	"cuerno": ["colmillo", "d8c49c", 0.4, 2.2, 1.0, 0.0], "membrana": ["membrana", "d8ccaa", 0.3, 1.4, 0.55, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffd05c", 3.6], "ojo_rojo": ["ff5038", 3.6], "ojo_verde": ["7cf08c", 3.2], "onda": ["58e0c8", 3.4], "mecha": ["ffb050", 4.4],
	"corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"mosquito_barreno", &"martin_plomada", &"carpa_cuchara"]
const RASTREROS: Array[StringName] = [&"bote_emboscado", &"nasa_hambrienta", &"tortuga_tocon", &"anguila_viruta", &"cangrejo_cepillo", &"rana_trompo"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "senuelos_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"pato_senuelo": _pato(l)
		&"ganso_trapo": _ganso(l)
		&"garza_plana": _garza(l)
		&"perro_cobrador": _perro(l)
		&"escopeta_zancuda": _escopeta(l)
		&"bote_emboscado": _bote(l)
		&"reclamo_ronco": _reclamo(l)
		&"juncal_andante": _juncal(l)
		&"rana_trompo": _rana(l)
		&"carpa_cuchara": _carpa(l)
		&"nasa_hambrienta": _nasa(l)
		&"coipo_formon": _coipo(l)
		&"mosquito_barreno": _mosquito(l)
		&"vecino_sin_pintar": _vecino(l)
		&"martin_plomada": _martin(l)
		&"tortuga_tocon": _tortuga(l)
		&"anguila_viruta": _anguila(l)
		&"trofeo_ofendido": _trofeo(l)
		&"cangrejo_cepillo": _cangrejo(l)
		&"carpincho_tablon": _carpincho(l)

## Un ojo de vidrio como los que se compran por docena: aro de latón y pupila de luz.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", gira := 90.0) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.7, r * 1.25], "laton", NULO, Vector3(0, 0, gira))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## El pato que flota en la puerta de todos los puestos de caza. Este cortó la soga y se llevó el plomo.
static func _pato(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.56, 0.04), NULO, "esfera", [0.36, 0.52], "pardo", NULO, NULO, Vector3(0.92, 1, 1.5))
	_q(l, "costado_*", "cuerpo", Vector3(0.12, -0.02, 0.02), NULO, "esfera", [0.25, 0.4], "gris", NULO, NULO, Vector3(0.95, 1, 1.75))
	_q(l, "junta", "cuerpo", Vector3(0, -0.03, 0), NULO, "toro", [0.33, 0.365], "corte", NULO, NULO, Vector3(0.93, 0.7, 1.5))
	_q(l, "pecho", "cuerpo", Vector3(0, 0.02, -0.34), NULO, "esfera", [0.23, 0.42], "canela")
	_q(l, "quilla", "cuerpo", Vector3(0, -0.27, 0.04), NULO, "caja", [0.05, 0.12, 0.72], "mojada")
	_q(l, "lastre", "quilla", Vector3(0, -0.06, 0.16), NULO, "caja", [0.09, 0.05, 0.3], "plomo")
	_q(l, "ala_*", "cuerpo", Vector3(0.27, 0.1, -0.12), Vector3(4, 5, -12), "caja", [0.05, 0.24, 0.56], "pardo", Vector3(0, 0, 0.24))
	_q(l, "espejuelo_*", "ala_*", Vector3(0.03, 0.02, 0.3), NULO, "caja", [0.02, 0.1, 0.22], "azul")
	for k in 3:
		_q(l, "pluma_*%d" % k, "ala_*", Vector3(0, -0.06 + 0.07 * k, 0.5), Vector3(0, 4 * k, 0), "prisma", [0.06, 0.2, 0.03], "negro", NULO, Vector3(90, 0, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.12, -0.4), Vector3(-12, 0, 0), "cono", [0.15, 0.1, 0.3, 14], "verde", Vector3(0, 0.12, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.03, 0), NULO, "toro", [0.12, 0.165], "blanco")
	_q(l, "cabeza", "cuello", Vector3(0, 0.33, -0.02), Vector3(12, 0, 0), "esfera", [0.165, 0.31], "verde", NULO, NULO, Vector3(0.9, 1, 1.15))
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.15), Vector3(-4, 0, 0), "caja", [0.13, 0.045, 0.26], "ocre", Vector3(0, 0, -0.11))
	_q(l, "una", "pico", Vector3(0, -0.005, -0.24), NULO, "caja", [0.05, 0.055, 0.04], "negro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.06, -0.14), Vector3(-10, 0, 0), "caja", [0.11, 0.03, 0.22], "ocre", Vector3(0, 0, -0.1))
	_ojo(l, "cabeza", Vector3(0.125, 0.05, -0.06), 0.032)
	_q(l, "cola", "cuerpo", Vector3(0, 0.08, 0.5), Vector3(24, 0, 0), "prisma", [0.34, 0.34, 0.05], "blanco", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "rulo_*", "cola", Vector3(0.04, 0.05, -0.02), Vector3(-20, 0, 0), "toro", [0.04, 0.07], "negro", NULO, Vector3(0, 0, 90))
	_q(l, "pata_*0", "cuerpo", Vector3(0.14, -0.2, 0.02), Vector3(4, 0, 2), "cono", [0.025, 0.035, 0.34, 8], "ocre", Vector3(0, -0.15, 0))
	_q(l, "palma_*", "pata_*0", Vector3(0, -0.34, -0.06), Vector3(-4, 0, -2), "prisma", [0.24, 0.26, 0.035], "ocre", NULO, Vector3(90, 180, 0))
	for k in 3: # la soga cortada, con el plomo todavía en la punta
		_q(l, "cuerda_%d" % k, "pecho" if k == 0 else "cuerda_%d" % (k - 1), Vector3(0.0, -0.1, -0.2) if k == 0 else Vector3(0, -0.12, 0), Vector3(20 if k == 0 else -6, 0, 0), "cono", [0.016, 0.016, 0.13, 6], "soga", Vector3(0, -0.06, 0))
	_q(l, "plomada", "cuerda_2", Vector3(0, -0.13, 0), NULO, "cono", [0.055, 0.03, 0.1, 10], "plomo", Vector3(0, -0.02, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.27, 0), 0.13)


## Ganso de manga de viento: tres aros, una lona pintada y una estaca. Se infla cuando se enoja.
static func _ganso(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.02, 0.1), Vector3(4, 0, 0), "cono", [0.34, 0.3, 0.5, 14], "trapo", NULO, Vector3(90, 0, 0))
	for k in 3:
		_q(l, "aro_%d" % k, "cuerpo", Vector3(0, 0, -0.27 + 0.27 * k), NULO, "toro", [0.3 + 0.03 * (k % 2), 0.35 + 0.03 * (k % 2)], "mimbre", NULO, Vector3(90, 0, 0))
	_q(l, "manga_0", "cuerpo", Vector3(0, 0, 0.26), Vector3(-6, 0, 0), "cono", [0.3, 0.2, 0.32, 12], "trapo", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "manga_1", "manga_0", Vector3(0, 0, 0.29), Vector3(-10, 0, 0), "cono", [0.2, 0.1, 0.3, 12], "gris", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	for k in 3:
		_q(l, "fleco_%d" % k, "manga_1", Vector3(-0.07 + 0.07 * k, -0.02, 0.26), Vector3(0, -10 + 10 * k, 0), "caja", [0.05, 0.02, 0.26], "negro", Vector3(0, 0, 0.12))
	_q(l, "pechera", "cuerpo", Vector3(0, -0.02, -0.3), NULO, "esfera", [0.29, 0.54], "trapo", NULO, NULO, Vector3(1, 1, 0.8))
	_q(l, "remiendo_*", "cuerpo", Vector3(0.315, 0.05, -0.06), Vector3(0, 0, -8), "caja", [0.02, 0.2, 0.18], "lona")
	for k in 3:
		_q(l, "puntada_*%d" % k, "remiendo_*", Vector3(0.012, 0.1 - 0.1 * k, 0.09), Vector3(0, 0, 0), "caja", [0.01, 0.015, 0.05], "pano_rojo")
	for k in 4: # el cuello son duelas de barril: se estira y se encoge
		_q(l, "cuello_%d" % k, "pechera" if k == 0 else "cuello_%d" % (k - 1), Vector3(0, 0.12, -0.12) if k == 0 else Vector3(0, 0.2, 0), Vector3([-28, 10, 10, 6][k], 0, 0), "cono", [0.1 - 0.012 * k, 0.09 - 0.012 * k, 0.23, 10], "negro", Vector3(0, 0.1, 0))
		_q(l, "zuncho_%d" % k, "cuello_%d" % k, Vector3(0, 0.2, 0), NULO, "toro", [0.075 - 0.01 * k, 0.1 - 0.01 * k], "laton")
	_q(l, "cabeza", "cuello_3", Vector3(0, 0.24, -0.02), Vector3(4, 0, 0), "esfera", [0.12, 0.22], "negro", NULO, NULO, Vector3(0.9, 1, 1.35))
	_q(l, "mejilla_*", "cabeza", Vector3(0.075, -0.03, 0.0), NULO, "esfera", [0.05, 0.12], "blanco")
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.13), Vector3(-6, 0, 0), "cono", [0.055, 0.025, 0.24, 8], "goma", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.06, -0.12), Vector3(-10, 0, 0), "caja", [0.07, 0.025, 0.19], "goma", Vector3(0, 0, -0.08))
	_ojo(l, "cabeza", Vector3(0.095, 0.04, -0.06), 0.026, "ojo_rojo")
	_q(l, "ala_*", "cuerpo", Vector3(0.28, 0.16, -0.12), Vector3(0, 6, -28), "caja", [0.05, 0.05, 0.5], "mimbre", Vector3(0, 0, 0.2))
	_q(l, "vela_*", "ala_*", Vector3(0.02, -0.02, 0.2), Vector3(0, 0, 4), "caja", [0.02, 0.44, 0.52], "trapo", Vector3(0, -0.2, 0))
	_q(l, "borde_*", "vela_*", Vector3(0, -0.42, 0), NULO, "caja", [0.03, 0.05, 0.54], "gris")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.15, -0.26, 0.06), Vector3(4, 0, 2), 0.4, 0.03, 0.026, "tabla")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.38, 0), Vector3(-10, 0, 0), 0.36, 0.026, 0.02, "tabla")
	_q(l, "taco_*", "cana_*0", Vector3(0, -0.34, -0.04), Vector3(2, 0, -2), "caja", [0.12, 0.05, 0.22], "goma")
	Salon._corona(l, "cabeza", Vector3(0, 0.2, 0), 0.12)


## Garza recortada en tabla de una pulgada. De costado es un cuadro; de frente, una raya con dos ojos.
static func _garza(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.28, 0.06), Vector3(10, 0, 0), "esfera", [0.34, 0.5], "gris", NULO, NULO, Vector3(0.12, 1, 1.4))
	_q(l, "filo", "cuerpo", NULO, NULO, "toro", [0.31, 0.345], "corte", NULO, Vector3(0, 0, 90), Vector3(0.74, 1.6, 1.4))
	_q(l, "ala_*", "cuerpo", Vector3(0.05, 0.05, -0.12), Vector3(-6, 0, 0), "prisma", [0.34, 0.74, 0.03], "azul", Vector3(0, -0.04, 0.3), Vector3(0, 90, 90))
	for k in 3: # las plumas, dibujadas con gubia
		_q(l, "raya_*%d" % k, "ala_*", Vector3(0.012, 0.05 - 0.07 * k, 0.24 + 0.05 * k), Vector3(8 * k, 0, 0), "caja", [0.012, 0.02, 0.4], "negro")
	_q(l, "listones_*", "cuerpo", Vector3(0.05, -0.12, 0.02), Vector3(0, 0, 0), "caja", [0.03, 0.05, 0.62], "tabla")
	_q(l, "cola", "cuerpo", Vector3(0, -0.04, 0.44), Vector3(-14, 0, 0), "caja", [0.04, 0.16, 0.36], "gris", Vector3(0, 0, 0.14))
	_q(l, "cuello_0", "cuerpo", Vector3(0, 0.1, -0.4), Vector3(-46, 0, 0), "caja", [0.05, 0.4, 0.13], "gris", Vector3(0, 0.17, 0))
	_q(l, "bisagra_0", "cuello_0", NULO, NULO, "cono", [0.055, 0.055, 0.09, 12], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "cuello_1", "cuello_0", Vector3(0, 0.35, 0), Vector3(66, 0, 0), "caja", [0.046, 0.4, 0.11], "blanco", Vector3(0, 0.17, 0))
	_q(l, "bisagra_1", "cuello_1", NULO, NULO, "cono", [0.05, 0.05, 0.08, 12], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "cuello_2", "cuello_1", Vector3(0, 0.35, 0), Vector3(-26, 0, 0), "caja", [0.042, 0.32, 0.095], "gris", Vector3(0, 0.13, 0))
	_q(l, "bisagra_2", "cuello_2", NULO, NULO, "cono", [0.045, 0.045, 0.075, 12], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "cabeza", "cuello_2", Vector3(0, 0.29, 0), Vector3(4, 0, 0), "esfera", [0.11, 0.2], "blanco", NULO, NULO, Vector3(0.36, 1, 1.4))
	_q(l, "ceja_*", "cabeza", Vector3(0.036, 0.055, 0.0), Vector3(6, 0, 0), "caja", [0.02, 0.035, 0.24], "negro")
	_q(l, "copete", "cabeza", Vector3(0, 0.06, 0.12), Vector3(-20, 0, 0), "prisma", [0.05, 0.34, 0.03], "negro", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "pico", "cabeza", Vector3(0, 0.0, -0.12), Vector3(-4, 0, 0), "prisma", [0.04, 0.56, 0.055], "ocre", Vector3(0, 0, -0.26), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.035, -0.12), Vector3(-7, 0, 0), "prisma", [0.035, 0.46, 0.035], "ocre", Vector3(0, 0, -0.21), Vector3(-90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.045, 0.015, -0.05), 0.026)
	_q(l, "eje", "cuerpo", Vector3(0, -0.18, 0.02), NULO, "cono", [0.03, 0.03, 0.26, 10], "hierro", NULO, Vector3(0, 0, 90))
	_tramo(l, "pata_*0", "eje", Vector3(0.11, 0, 0), Vector3(-12, 0, 0), 0.58, 0.02, 0.018, "hierro")
	_q(l, "rodilla_*", "pata_*0", Vector3(0, -0.57, 0), NULO, "esfera", [0.04], "laton")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.57, 0), Vector3(6, 0, 0), 0.54, 0.018, 0.015, "hierro")
	for k in 3:
		_q(l, "dedo_*%d" % k, "cana_*0", Vector3(0, -0.52, 0), Vector3(-4, -28 + 28 * k, 0), "caja", [0.025, 0.02, 0.2], "hierro", Vector3(0, 0, -0.09))
	Salon._corona(l, "cabeza", Vector3(0, 0.22, 0), 0.12)


## El perro que trae lo que cayó. Es de listones y clavijas, y no sabe que el pato que trae en la boca también es de madera.
static func _perro(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.68, 0.0), NULO, "cono", [0.2, 0.23, 0.66, 12], "canela", NULO, Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "duela_%d" % k, "cuerpo", Vector3(0, 0, -0.22 + 0.22 * k), NULO, "toro", [0.205, 0.235], "cedro", NULO, Vector3(90, 0, 0))
	_q(l, "grupa", "cuerpo", Vector3(0, 0.02, 0.32), NULO, "esfera", [0.215, 0.42], "canela")
	_q(l, "pecho", "cuerpo", Vector3(0, 0.0, -0.33), NULO, "esfera", [0.25, 0.48], "canela", NULO, NULO, Vector3(0.95, 1, 0.9))
	_q(l, "babero", "pecho", Vector3(0, -0.1, -0.12), Vector3(-14, 0, 0), "prisma", [0.24, 0.34, 0.12], "blanco", NULO, Vector3(0, 0, 180))
	_q(l, "cuello", "pecho", Vector3(0, 0.12, -0.08), Vector3(-34, 0, 0), "cono", [0.16, 0.12, 0.34, 12], "canela", Vector3(0, 0.13, 0))
	_q(l, "collar", "cuello", Vector3(0, 0.14, 0), Vector3(6, 0, 0), "toro", [0.12, 0.17], "cuero")
	_q(l, "chapa", "collar", Vector3(0, -0.07, -0.15), Vector3(10, 0, 0), "cono", [0.045, 0.045, 0.015, 12], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.33, -0.03), Vector3(30, 0, 0), "caja", [0.23, 0.2, 0.24], "canela", Vector3(0, 0, -0.03))
	_q(l, "hocico", "cabeza", Vector3(0, -0.02, -0.14), Vector3(-3, 0, 0), "caja", [0.13, 0.11, 0.26], "blanco", Vector3(0, 0, -0.11))
	_q(l, "trufa", "hocico", Vector3(0, 0.05, -0.23), NULO, "esfera", [0.04], "negro")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.08, -0.12), Vector3(-22, 0, 0), "caja", [0.12, 0.04, 0.26], "canela", Vector3(0, 0, -0.12))
	_q(l, "presa", "mandibula", Vector3(0, 0.07, -0.18), Vector3(0, 90, 0), "esfera", [0.075, 0.13], "verdin", NULO, NULO, Vector3(1, 1, 1.9))
	_q(l, "presa_cuello", "presa", Vector3(0, -0.02, -0.13), Vector3(24, 0, 0), "cono", [0.02, 0.03, 0.16, 8], "verde", Vector3(0, -0.07, 0))
	_q(l, "presa_cabeza", "presa_cuello", Vector3(0, -0.16, 0), NULO, "esfera", [0.042], "verde")
	_q(l, "presa_pico", "presa_cabeza", Vector3(0, -0.03, -0.03), Vector3(-50, 0, 0), "caja", [0.035, 0.015, 0.08], "ocre", Vector3(0, 0, -0.03))
	_q(l, "oreja_*", "cabeza", Vector3(0.115, 0.07, 0.02), Vector3(0, 0, 12), "caja", [0.03, 0.24, 0.15], "pardo", Vector3(0.01, -0.1, 0))
	_ojo(l, "cabeza", Vector3(0.1, 0.045, -0.15), 0.026, "ojo", 60.0)
	for k in 2:
		_q(l, "clavija_*%d" % k, "cuerpo", Vector3(0.21, -0.06, -0.3 + 0.62 * k), NULO, "cono", [0.055, 0.055, 0.07, 12], "corte", NULO, Vector3(0, 0, 90))
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.18, -0.06, -0.3 + 0.62 * k), Vector3(6 - 18 * k, 0, 2), 0.32, 0.075, 0.05, "canela")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.31, 0), Vector3(-8 + 26 * k, 0, 0), 0.27, 0.045, 0.035, "cedro")
		_q(l, "mano_*%d" % k, "cana_*%d" % k, Vector3(0, -0.265, -0.03), Vector3(2 - 8 * k, 0, -2), "caja", [0.1, 0.06, 0.16], "blanco")
	_q(l, "cola_0", "grupa", Vector3(0, 0.1, 0.16), Vector3(-42, 0, 0), "cono", [0.035, 0.045, 0.3, 8], "canela", Vector3(0, 0, 0.13), Vector3(-90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.27), Vector3(-20, 0, 0), "cono", [0.045, 0.01, 0.3, 8], "blanco", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.24, 0), 0.13)


## Escopeta patera: un caño de tres metros que se apoyaba en el bote. El bote se hundió y le quedaron las tres horquetas.
static func _escopeta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.22, 0.2), Vector3(-2, 0, 0), "caja", [0.2, 0.24, 0.56], "barniz")
	_q(l, "chapa_*", "cuerpo", Vector3(0.105, 0.02, -0.04), NULO, "caja", [0.02, 0.16, 0.36], "laton")
	_q(l, "tornillo_*", "chapa_*", Vector3(0.01, 0.0, -0.12), NULO, "cono", [0.025, 0.025, 0.02, 8], "acero", NULO, Vector3(0, 0, 90))
	_q(l, "cano", "cuerpo", Vector3(0, 0.1, -0.24), NULO, "cono", [0.085, 0.07, 1.5, 16], "hierro", Vector3(0, 0, -0.72), Vector3(-90, 0, 0))
	for k in 3:
		_q(l, "abrazadera_%d" % k, "cano", Vector3(0, 0, -0.2 - 0.46 * k), NULO, "toro", [0.07, 0.105], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "boca", "cano", Vector3(0, 0, -1.46), NULO, "cono", [0.075, 0.12, 0.14, 16], "laton", NULO, Vector3(-90, 0, 0))
	_q(l, "anima", "boca", Vector3(0, 0, -0.065), NULO, "cono", [0.085, 0.085, 0.02, 14], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "mira", "cano", Vector3(0, 0.1, -1.38), NULO, "esfera", [0.022], "ojo_rojo")
	_q(l, "guardamano", "cuerpo", Vector3(0, -0.02, -0.28), Vector3(3, 0, 0), "caja", [0.13, 0.1, 0.7], "barniz", Vector3(0, 0, -0.32))
	_q(l, "percutor", "cuerpo", Vector3(0, 0.14, 0.12), Vector3(-24, 0, 0), "caja", [0.05, 0.26, 0.07], "acero", Vector3(0, 0.1, 0))
	_q(l, "pedernal", "percutor", Vector3(0, 0.22, -0.05), NULO, "prisma", [0.05, 0.1, 0.05], "plomo", NULO, Vector3(-90, 0, 0))
	_q(l, "cazoleta", "cuerpo", Vector3(0, 0.13, -0.12), NULO, "cono", [0.05, 0.07, 0.05, 12], "laton")
	_q(l, "chispa", "cazoleta", Vector3(0, 0.03, 0), NULO, "esfera", [0.03], "mecha")
	_ojo(l, "cuerpo", Vector3(0.115, 0.06, -0.14), 0.036, "ojo_rojo")
	_q(l, "gatillo", "cuerpo", Vector3(0, -0.13, 0.04), Vector3(14, 0, 0), "caja", [0.025, 0.12, 0.03], "acero", Vector3(0, -0.05, 0))
	_q(l, "guardamonte", "cuerpo", Vector3(0, -0.15, 0.04), NULO, "toro", [0.08, 0.1], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "culata", "cuerpo", Vector3(0, -0.02, 0.26), Vector3(-16, 0, 0), "caja", [0.15, 0.2, 0.4], "barniz", Vector3(0, 0, 0.18))
	_q(l, "cantonera", "culata", Vector3(0, -0.02, 0.4), Vector3(6, 0, 0), "caja", [0.17, 0.34, 0.06], "goma")
	_q(l, "correa_0", "culata", Vector3(0, -0.12, 0.2), Vector3(10, 0, 0), "caja", [0.05, 0.36, 0.015], "cuero", Vector3(0, -0.17, 0))
	_q(l, "correa_1", "correa_0", Vector3(0, -0.34, 0), Vector3(24, 0, 0), "caja", [0.05, 0.28, 0.015], "cuero", Vector3(0, -0.13, 0))
	_q(l, "cartuchera", "cuerpo", Vector3(0, -0.14, 0.2), NULO, "caja", [0.24, 0.12, 0.16], "cuero")
	for k in 3:
		_q(l, "cartucho_%d" % k, "cartuchera", Vector3(-0.07 + 0.07 * k, 0.05, -0.06), NULO, "cono", [0.026, 0.026, 0.1, 10], "rojo")
	_q(l, "horqueta", "guardamano", Vector3(0, -0.06, -0.42), NULO, "toro", [0.07, 0.1], "hierro", Vector3(0, 0.04, 0), Vector3(90, 0, 0))
	_tramo(l, "pata_0", "horqueta", NULO, Vector3(12, 0, 0), 0.62, 0.045, 0.035, "mojada")
	_tramo(l, "cana_0", "pata_0", Vector3(0, -0.6, 0), Vector3(-12, 0, 0), 0.5, 0.035, 0.022, "mojada")
	_q(l, "regaton_0", "cana_0", Vector3(0, -0.5, 0), Vector3(2, 0, 0), "cono", [0.05, 0.03, 0.08, 8], "hierro")
	_tramo(l, "pata_*1", "cuerpo", Vector3(0.09, -0.1, 0.14), Vector3(-14, 0, 14), 0.62, 0.045, 0.035, "mojada")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.6, 0), Vector3(10, 0, -10), 0.5, 0.035, 0.022, "mojada")
	_q(l, "regaton_*1", "cana_*1", Vector3(0, -0.5, 0), Vector3(6, 0, -4), "cono", [0.05, 0.03, 0.08, 8], "hierro")
	Salon._corona(l, "percutor", Vector3(0, 0.44, 0), 0.13)


## El bote que se disfraza de mata de juncos para esperar patos. Nunca vino nadie a buscarlo y siguió esperando, cada vez mejor.
static func _bote(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0), NULO, "esfera", [0.5, 0.56], "mojada", NULO, NULO, Vector3(0.95, 1, 2.0))
	_q(l, "borda_*", "cuerpo", Vector3(0.41, 0.09, 0), Vector3(0, 0, -10), "caja", [0.07, 0.12, 1.5], "verdin")
	_q(l, "quilla", "cuerpo", Vector3(0, -0.24, 0), NULO, "caja", [0.08, 0.1, 1.5], "tabla")
	_q(l, "roda", "cuerpo", Vector3(0, 0.1, -0.94), Vector3(-26, 0, 0), "caja", [0.09, 0.42, 0.12], "tabla")
	_q(l, "argolla", "roda", Vector3(0, 0.14, -0.08), NULO, "toro", [0.045, 0.07], "hierro", NULO, Vector3(0, 0, 90))
	_q(l, "popa", "cuerpo", Vector3(0, 0.08, 0.86), Vector3(10, 0, 0), "caja", [0.6, 0.32, 0.08], "verdin")
	_q(l, "tapa", "cuerpo", Vector3(0, 0.2, 0.7), Vector3(-10, 0, 0), "caja", [0.72, 0.06, 1.36], "tabla", Vector3(0, 0.02, -0.66))
	_q(l, "bisagra_*", "tapa", Vector3(0.24, 0.02, -0.02), NULO, "caja", [0.08, 0.05, 0.12], "herrumbre")
	_q(l, "oscuro", "cuerpo", Vector3(0, 0.14, -0.1), NULO, "esfera", [0.36, 0.24], "hueco", NULO, NULO, Vector3(0.95, 1, 1.8))
	_q(l, "aro_*", "oscuro", Vector3(0.13, 0.07, -0.56), NULO, "toro", [0.04, 0.062], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "oscuro", Vector3(0.13, 0.07, -0.57), NULO, "esfera", [0.044], "ojo_verde")
	for k in 4: # los juncos atados a la tapa: por ahí se lo confunde con la orilla
		_q(l, "mata_*%d" % k, "tapa", Vector3(0.24 - 0.03 * (k % 2), 0.04, -0.14 - 0.34 * k), Vector3(6 - 6 * k, 0, -14), "cono", [0.07, 0.15, 0.4 + 0.06 * (k % 2), 7], "junco" if k % 2 == 0 else "junco_seco", Vector3(0, 0.2, 0))
	for k in 3:
		_q(l, "junco_%d" % k, "tapa", Vector3(-0.08 + 0.09 * k, 0.04, -0.3 - 0.36 * k), Vector3(5 * k - 6, 0, 8 - 8 * k), "cono", [0.014, 0.01, 0.74, 6], "junco", Vector3(0, 0.35, 0))
		_q(l, "totora_%d" % k, "junco_%d" % k, Vector3(0, 0.68, 0), NULO, "capsula", [0.035, 0.2], "totora")
	for k in 2: # los cuatro remos: antes eran dos, los otros los encontró
		_q(l, "tolete_*%d" % k, "cuerpo", Vector3(0.45, 0.17, -0.42 + 0.84 * k), NULO, "toro", [0.03, 0.055], "hierro", NULO, Vector3(90, 0, 0))
		_q(l, "pata_*%d" % k, "tolete_*%d" % k, NULO, Vector3(8 - 16 * k, 0, 40), "cono", [0.032, 0.036, 0.62, 8], "tabla", Vector3(0, -0.2, 0))
		_q(l, "pala_*%d" % k, "pata_*%d" % k, Vector3(0, -0.52, 0), Vector3(0, 0, -30), "caja", [0.05, 0.32, 0.19], "corte", Vector3(0, -0.12, 0))
	_q(l, "red", "popa", Vector3(0.1, 0.1, 0.08), Vector3(0, 0, 10), "esfera", [0.17, 0.26], "soga", NULO, NULO, Vector3(1.2, 1, 0.8))
	Salon._corona(l, "roda", Vector3(0, 0.5, 0.1), 0.18)


## El reclamo de pato, de los que se soplan. Llamó tanto tiempo que se quedó ronco y ahora sale a buscar en persona.
static func _reclamo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.73, 0.06), Vector3(6, 0, 0), "cono", [0.22, 0.27, 0.62, 18], "barniz", NULO, Vector3(-90, 0, 0))
	_q(l, "banda", "cuerpo", Vector3(0, 0, -0.27), NULO, "cono", [0.285, 0.285, 0.09, 18], "laton", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "anillo_%d" % k, "cuerpo", Vector3(0, 0, 0.02 + 0.16 * k), NULO, "toro", [0.215, 0.255], "negro", NULO, Vector3(90, 0, 0))
	_q(l, "bocina", "cuerpo", Vector3(0, 0, -0.3), NULO, "cono", [0.18, 0.31, 0.38, 18], "cedro", Vector3(0, 0, -0.17), Vector3(-90, 0, 0))
	_q(l, "labio", "bocina", Vector3(0, 0, -0.36), NULO, "toro", [0.255, 0.33], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "garganta", "bocina", Vector3(0, 0, -0.35), NULO, "cono", [0.26, 0.26, 0.02, 18], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "lengueta", "garganta", Vector3(0, -0.1, 0.03), Vector3(8, 0, 0), "caja", [0.16, 0.02, 0.3], "cuerno", Vector3(0, 0, -0.12))
	_q(l, "corcho", "garganta", Vector3(0, -0.17, 0.0), NULO, "caja", [0.2, 0.09, 0.1], "balsa")
	_q(l, "boquilla", "cuerpo", Vector3(0, 0, 0.3), Vector3(-4, 0, 0), "cono", [0.17, 0.1, 0.26, 16], "cedro", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "embocadura", "boquilla", Vector3(0, 0, 0.26), NULO, "toro", [0.07, 0.12], "laton", NULO, Vector3(90, 0, 0))
	_ojo(l, "cuerpo", Vector3(0.19, 0.19, -0.16), 0.045, "ojo", 50.0)
	_q(l, "parpado_*", "cuerpo", Vector3(0.19, 0.235, -0.16), Vector3(0, 0, -36), "caja", [0.13, 0.03, 0.13], "barniz")
	for k in 3: # el cordón, con dos reclamos más chicos que hacen coro
		_q(l, "cordon_%d" % k, "boquilla" if k == 0 else "cordon_%d" % (k - 1), Vector3(0, 0.08, 0.16) if k == 0 else Vector3(0, 0, 0.2), Vector3([-24, 26, 24][k], 0, 0), "cono", [0.018, 0.018, 0.22, 6], "soga", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "chico_*", "cordon_2", Vector3(0.05, -0.02, 0.18), Vector3(-60, 0, 16), "cono", [0.045, 0.06, 0.2, 10], "ocre", Vector3(0, -0.08, 0))
	_q(l, "aro_*0", "chico_*", Vector3(0, -0.08, 0), NULO, "toro", [0.045, 0.066], "laton")
	_q(l, "fuelle_*", "cuerpo", Vector3(0.17, -0.18, 0.06), Vector3(0, 0, 10), "cono", [0.09, 0.11, 0.1, 10], "cuero", Vector3(0, -0.04, 0))
	for k in 2:
		_q(l, "pliegue_*%d" % k, "fuelle_*", Vector3(0, -0.1 - 0.07 * k, 0), NULO, "cono", [0.1 - 0.02 * k, 0.07, 0.07, 10], "cuero" if k == 1 else "pano_rojo")
	_tramo(l, "pata_*0", "fuelle_*", Vector3(0, -0.19, 0), Vector3(24, 0, -6), 0.2, 0.05, 0.045, "cedro")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.19, 0), Vector3(-36, 0, -4), 0.17, 0.045, 0.035, "cedro")
	_q(l, "pie_*", "cana_*0", Vector3(0, -0.15, -0.05), Vector3(6, 0, 0), "prisma", [0.24, 0.3, 0.05], "ocre", NULO, Vector3(90, 180, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.46, -0.1), 0.17)


## Un cazador se tapó de juncos para que no lo vieran. Lo logró: adentro ya no hay nadie.
static func _juncal(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0), NULO, "cono", [0.42, 0.24, 0.95, 12], "junco_seco", Vector3(0, 0.1, 0))
	_q(l, "faja", "cuerpo", Vector3(0, -0.02, 0), NULO, "toro", [0.34, 0.42], "soga")
	for k in 5: # capa de afuera, por lados
		var a := 0.5 + 0.55 * k
		_q(l, "haz_*%d" % k, "cuerpo", Vector3(0.36 * sin(a), 0.1, -0.36 * cos(a)), Vector3(-9.0 * cos(a), 0, -9.0 * sin(a)), "cono", [0.12, 0.035, 0.95, 6], "junco" if k % 2 == 0 else "junco_seco", Vector3(0, 0.02, 0))
	for k in 3:
		_q(l, "junco_*%d" % k, "cuerpo", Vector3(0.14 + 0.06 * k, 0.5, 0.12 - 0.1 * k), Vector3(8 - 8 * k, 0, -10 - 6 * k), "cono", [0.016, 0.01, 0.78, 6], "junco", Vector3(0, 0.37, 0))
		_q(l, "totora_*%d" % k, "junco_*%d" % k, Vector3(0, 0.74, 0), NULO, "capsula", [0.04, 0.24], "totora")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.66, -0.06), NULO, "esfera", [0.19, 0.38], "junco_seco")
	_q(l, "hueco_cara", "cabeza", Vector3(0, -0.02, -0.12), NULO, "esfera", [0.12, 0.22], "hueco")
	_q(l, "ojo_*", "hueco_cara", Vector3(0.045, 0.02, -0.1), NULO, "esfera", [0.024], "onda")
	_q(l, "sombrero", "cabeza", Vector3(0, 0.12, 0), Vector3(-8, 0, 4), "cono", [0.32, 0.3, 0.03, 18], "lona")
	_q(l, "copa", "sombrero", Vector3(0, 0.08, 0), NULO, "cono", [0.18, 0.15, 0.17, 14], "lona")
	_q(l, "cinta", "sombrero", Vector3(0, 0.03, 0), NULO, "toro", [0.165, 0.19], "cuero")
	_q(l, "pluma", "copa", Vector3(0.15, 0.0, 0.02), Vector3(10, 0, -22), "caja", [0.02, 0.26, 0.06], "azul", Vector3(0, 0.12, 0))
	_tramo(l, "brazo_*", "cuerpo", Vector3(0.27, 0.42, -0.04), Vector3(14, 0, 14), 0.4, 0.09, 0.07, "junco")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(28, 0, -8), 0.38, 0.08, 0.05, "junco_seco")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.4, 0), NULO, "esfera", [0.06, 0.13], "cuero")
	_q(l, "hoz", "mano_d", Vector3(0, -0.02, -0.02), Vector3(-10, 0, 0), "cono", [0.02, 0.02, 0.26, 8], "cedro", Vector3(0, 0, -0.06), Vector3(90, 0, 0))
	_q(l, "filo", "hoz", Vector3(0, 0.02, -0.2), Vector3(0, 0, 0), "toro", [0.17, 0.21], "acero", Vector3(0, 0.14, 0), Vector3(0, 0, 90), Vector3(1, 0.4, 1))
	_q(l, "patito", "mano_i", Vector3(0, -0.05, -0.06), Vector3(0, 0, 0), "esfera", [0.07, 0.12], "verdin", Vector3(0, -0.05, 0), NULO, Vector3(1, 1, 1.6))
	_tramo(l, "pata_*0", "raiz", Vector3(0.15, 0.6, 0), Vector3(3, 0, 2), 0.34, 0.1, 0.08, "lona")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.32, 0), Vector3(-5, 0, 0), 0.24, 0.1, 0.085, "goma")
	_q(l, "bota_*", "cana_*0", Vector3(0, -0.235, -0.05), Vector3(2, 0, -2), "caja", [0.15, 0.09, 0.3], "goma")
	Salon._corona(l, "copa", Vector3(0, 0.26, 0), 0.15)


## Rana y trompo a la vez. Croa cuando está quieta, así que trata de no estarlo.
static func _rana(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.56, 0), NULO, "esfera", [0.4, 0.42], "verde", NULO, NULO, Vector3(1, 1, 1.05))
	_q(l, "trompo", "cuerpo", Vector3(0, -0.06, 0), NULO, "cono", [0.07, 0.37, 0.36, 18], "ocre", Vector3(0, -0.14, 0))
	for k in 3:
		_q(l, "surco_%d" % k, "trompo", Vector3(0, 0.0 - 0.1 * k, 0), NULO, "toro", [0.31 - 0.08 * k, 0.36 - 0.08 * k], "soga" if k % 2 == 0 else "rojo")
	_q(l, "pua", "trompo", Vector3(0, -0.32, 0), NULO, "cono", [0.012, 0.05, 0.18, 10], "acero", Vector3(0, -0.08, 0))
	_q(l, "lomo", "cuerpo", Vector3(0, 0.1, 0.04), NULO, "esfera", [0.31, 0.3], "verdin")
	for k in 3:
		_q(l, "verruga_*%d" % k, "lomo", Vector3(0.08 + 0.05 * k, 0.12 - 0.03 * k, -0.06 + 0.11 * k), NULO, "esfera", [0.04, 0.05], "verde")
	_q(l, "labio", "cuerpo", Vector3(0, 0.0, -0.05), NULO, "toro", [0.35, 0.4], "corte", NULO, NULO, Vector3(1, 0.7, 1.03))
	_q(l, "papo", "cuerpo", Vector3(0, -0.06, -0.3), NULO, "esfera", [0.17, 0.26], "membrana")
	_q(l, "bulto_*", "cuerpo", Vector3(0.18, 0.17, -0.2), NULO, "esfera", [0.105], "verde")
	_q(l, "aro_*", "bulto_*", Vector3(0.05, 0.03, -0.07), Vector3(0, -32, 0), "toro", [0.045, 0.075], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "bulto_*", Vector3(0.05, 0.03, -0.07), NULO, "esfera", [0.052], "ojo")
	_q(l, "manija", "lomo", Vector3(0, 0.14, 0.02), NULO, "cono", [0.045, 0.03, 0.18, 10], "cedro", Vector3(0, 0.08, 0))
	_q(l, "perilla", "manija", Vector3(0, 0.18, 0), NULO, "esfera", [0.05], "rojo")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.27, -0.06, -0.16), Vector3(14, 0, 34), 0.24, 0.06, 0.045, "verde")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.23, 0), Vector3(-6, 0, -34), 0.25, 0.045, 0.03, "verdin")
	_q(l, "palma_*0", "cana_*0", Vector3(0, -0.24, -0.05), Vector3(-8, 0, 0), "prisma", [0.18, 0.2, 0.04], "ocre", NULO, Vector3(90, 180, 0))
	_tramo(l, "pata_*1", "cuerpo", Vector3(0.28, -0.04, 0.16), Vector3(56, -20, 40), 0.32, 0.08, 0.055, "verde")
	_tramo(l, "cana_*1", "pata_*1", Vector3(0, -0.3, 0), Vector3(-112, 0, -10), 0.36, 0.055, 0.035, "verdin")
	_q(l, "palma_*1", "cana_*1", Vector3(0, -0.34, 0), Vector3(56, 20, -10), "prisma", [0.2, 0.3, 0.04], "ocre", Vector3(0, -0.01, -0.1), Vector3(90, 180, 0))
	_q(l, "cordel_0", "trompo", Vector3(0.2, 0.0, 0.26), Vector3(-10, 30, 0), "cono", [0.014, 0.014, 0.26, 6], "soga", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
	_q(l, "cordel_1", "cordel_0", Vector3(0, 0, 0.25), Vector3(-20, 20, 0), "cono", [0.014, 0.014, 0.22, 6], "soga", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	Salon._corona(l, "manija", Vector3(0, 0.34, 0), 0.15)


## Una cuchara de pescar del tamaño de lo que quería pescar. Nada en el aire, a medio metro de donde estaría el agua.
static func _carpa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.1, 0), NULO, "esfera", [0.36, 0.66], "cromo", NULO, NULO, Vector3(0.36, 1, 1.75))
	_q(l, "concavo", "cuerpo", Vector3(0.05, 0.0, 0.0), NULO, "esfera", [0.3, 0.54], "laton", NULO, NULO, Vector3(0.34, 1, 1.75))
	_q(l, "franja_*", "cuerpo", Vector3(0.085, 0.04, 0.02), Vector3(0, 0, 0), "caja", [0.03, 0.12, 0.86], "rojo")
	for k in 4:
		_q(l, "escama_*%d" % k, "cuerpo", Vector3(0.115 - 0.008 * k, -0.08 - 0.03 * (k % 2), -0.24 + 0.16 * k), Vector3(0, 0, 8), "cono", [0.07, 0.07, 0.02, 12], "acero", NULO, Vector3(0, 0, 90))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.5), NULO, "esfera", [0.22, 0.42], "ocre", NULO, NULO, Vector3(0.62, 1, 1.1))
	_q(l, "branquia_*", "cabeza", Vector3(0.1, -0.02, 0.1), Vector3(0, 12, 0), "toro", [0.12, 0.155], "rojo", NULO, Vector3(0, 0, 90), Vector3(1, 0.7, 0.7))
	_ojo(l, "cabeza", Vector3(0.125, 0.06, -0.08), 0.042)
	_q(l, "boca", "cabeza", Vector3(0, -0.04, -0.21), NULO, "toro", [0.055, 0.095], "rosado", NULO, Vector3(90, 0, 0))
	_q(l, "bigote_*", "cabeza", Vector3(0.07, -0.08, -0.19), Vector3(30, 0, 24), "cono", [0.006, 0.014, 0.2, 6], "ocre", Vector3(0, -0.09, 0))
	_q(l, "argolla", "cabeza", Vector3(0, 0.17, -0.12), NULO, "toro", [0.035, 0.055], "hierro", NULO, Vector3(0, 0, 90))
	for k in 3: # el hilo sigue tirante, y nadie vio nunca la caña
		_q(l, "hilo_%d" % k, "argolla" if k == 0 else "hilo_%d" % (k - 1), Vector3(0, 0.05, 0) if k == 0 else Vector3(0, 0.26, 0), Vector3(-10 if k == 0 else 6, 0, 0), "cono", [0.008, 0.008, 0.27, 5], "trapo", Vector3(0, 0.13, 0))
	_q(l, "dorsal", "cuerpo", Vector3(0, 0.3, 0.0), Vector3(-8, 0, 0), "prisma", [0.5, 0.24, 0.03], "rojo", Vector3(0, 0.08, 0.04), Vector3(0, 90, 0))
	_q(l, "aleta_*", "cuerpo", Vector3(0.1, -0.16, -0.26), Vector3(0, 20, 34), "prisma", [0.2, 0.3, 0.03], "rojo", Vector3(0, -0.14, 0.04), Vector3(180, 90, 0))
	_q(l, "eslabon_0", "cuerpo", Vector3(0, 0, 0.62), NULO, "toro", [0.04, 0.065], "hierro", Vector3(0, 0, 0.03), Vector3(0, 0, 90))
	_q(l, "cola_0", "eslabon_0", Vector3(0, 0, 0.08), NULO, "esfera", [0.13, 0.24], "cromo", Vector3(0, 0, 0.14), NULO, Vector3(0.4, 1, 1.4))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.3), NULO, "toro", [0.03, 0.05], "hierro", Vector3(0, 0, 0.02), Vector3(0, 0, 90))
	_q(l, "timon_a", "cola_1", Vector3(0, 0.04, 0.05), Vector3(-34, 0, 0), "prisma", [0.16, 0.34, 0.03], "rojo", Vector3(0, 0.0, 0.14), Vector3(0, 90, 90))
	_q(l, "timon_b", "cola_1", Vector3(0, -0.04, 0.05), Vector3(34, 0, 0), "prisma", [0.16, 0.34, 0.03], "rojo", Vector3(0, 0.0, 0.14), Vector3(0, 90, 90))
	_q(l, "cana", "cuerpo", Vector3(0, -0.3, 0.12), Vector3(-10, 0, 0), "cono", [0.02, 0.02, 0.26, 8], "acero", Vector3(0, -0.12, 0))
	for k in 3: # la potera: tres anzuelos en uno
		_q(l, "anzuelo_%d" % k, "cana", Vector3(0, -0.24, 0), Vector3(0, 120 * k, 0), "toro", [0.075, 0.1], "acero", Vector3(0, 0, -0.085), Vector3(0, 0, 90))
		_q(l, "punta_%d" % k, "anzuelo_%d" % k, Vector3(0, 0.02, -0.172), Vector3(6, 0, 0), "cono", [0.02, 0.002, 0.13, 6], "acero", Vector3(0, 0.05, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.36, 0), 0.15)


## Nasa de mimbre: lo que entra no sale. Aprendió a caminar cuando dejaron de tirarla al agua.
static func _nasa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.65, 0.05), Vector3(-6, 0, 0), "cono", [0.44, 0.27, 0.8, 14], "mimbre", NULO, Vector3(90, 180, 0))
	for k in 4:
		_q(l, "aro_%d" % k, "cuerpo", Vector3(0, 0, -0.38 + 0.25 * k), NULO, "toro", [0.42 - 0.055 * k, 0.47 - 0.055 * k], "cedro", NULO, Vector3(90, 0, 0))
	for k in 6: # las varillas, por fuera del tejido
		var a := TAU * k / 6.0
		_q(l, "varilla_%d" % k, "cuerpo", Vector3(0.375 * cos(a), 0.375 * sin(a), 0.0), Vector3(12.0 * sin(a), -12.0 * cos(a), 0), "caja", [0.035, 0.035, 0.84], "corte")
	_q(l, "embudo", "cuerpo", Vector3(0, 0, -0.38), NULO, "cono", [0.36, 0.14, 0.26, 14], "junco_seco", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "hondo", "embudo", Vector3(0, 0, 0.0), NULO, "cono", [0.3, 0.3, 0.02, 14], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "hondo", Vector3(0.11, 0.08, -0.03), NULO, "esfera", [0.04], "ojo_verde")
	for k in 7: # las varas del embudo apuntan para adentro: son los dientes
		var a := TAU * k / 7.0 + 0.2
		_q(l, "diente_%d" % k, "embudo", Vector3(0.37 * cos(a), 0.37 * sin(a), -0.03), Vector3(24.0 * sin(a), -24.0 * cos(a), 0), "cono", [0.022, 0.004, 0.2, 6], "corte", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "tapa", "cuerpo", Vector3(0, 0, 0.42), NULO, "cono", [0.25, 0.23, 0.05, 14], "tabla", NULO, Vector3(90, 0, 0))
	_q(l, "manija", "tapa", Vector3(0, 0.04, 0.04), NULO, "toro", [0.06, 0.085], "soga", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "soga_%d" % k, "manija" if k == 0 else "soga_%d" % (k - 1), Vector3(0, -0.04, 0.06) if k == 0 else Vector3(0, 0, 0.17), Vector3([18, 10, -14][k], 0, 0), "cono", [0.018, 0.018, 0.19, 6], "soga", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_q(l, "boya", "soga_2", Vector3(0, 0, 0.2), NULO, "esfera", [0.085, 0.16], "rojo")
	for k in 3:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.3 - 0.05 * k, -0.18, -0.28 + 0.28 * k), Vector3(10 - 8 * k, 0, 30), 0.26, 0.035, 0.03, "cedro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-6 + 8 * k, 0, -32), 0.24, 0.03, 0.014, "corte")
	Salon._corona(l, "cuerpo", Vector3(0, 0.62, -0.2), 0.18)


## Coipo carpintero. Los dientes son dos formones de media pulgada y el delantal se lo ganó.
static func _coipo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.545, 0.12), Vector3(-10, 0, 0), "esfera", [0.33, 0.6], "pelo", NULO, NULO, Vector3(0.95, 1, 1.35))
	_q(l, "anca", "cuerpo", Vector3(0, -0.02, 0.26), NULO, "esfera", [0.31, 0.56], "pelo")
	_q(l, "hombros", "cuerpo", Vector3(0, 0.05, -0.3), NULO, "esfera", [0.26, 0.46], "pelo")
	for k in 3:
		_q(l, "cerda_*%d" % k, "cuerpo", Vector3(0.1 + 0.03 * (k % 2), 0.27 - 0.03 * k, -0.18 + 0.2 * k), Vector3(38, 0, -16), "prisma", [0.09, 0.2, 0.04], "pelo", Vector3(0, 0.05, 0))
	_q(l, "delantal", "hombros", Vector3(0, -0.12, -0.16), Vector3(16, 0, 0), "caja", [0.38, 0.34, 0.04], "cuero", Vector3(0, -0.08, 0))
	_q(l, "bolsillo", "delantal", Vector3(0, -0.12, -0.03), NULO, "caja", [0.24, 0.14, 0.03], "cuero")
	_q(l, "lapiz", "bolsillo", Vector3(0.07, 0.1, 0), Vector3(0, 0, -8), "cono", [0.015, 0.015, 0.18, 6], "ocre")
	_q(l, "regla", "bolsillo", Vector3(-0.06, 0.09, 0), Vector3(0, 0, 6), "caja", [0.04, 0.2, 0.01], "corte")
	_q(l, "tirante", "hombros", Vector3(0, 0.02, 0.02), Vector3(14, 0, 0), "toro", [0.235, 0.27], "cuero", NULO, Vector3(90, 0, 0), Vector3(1, 1, 0.92))
	_q(l, "cabeza", "hombros", Vector3(0, 0.12, -0.24), Vector3(12, 0, 0), "esfera", [0.2, 0.36], "pelo", NULO, NULO, Vector3(0.95, 1, 1.2))
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.18), NULO, "esfera", [0.12, 0.2], "pelo_claro")
	_q(l, "nariz", "hocico", Vector3(0, 0.05, -0.1), NULO, "esfera", [0.035, 0.05], "goma")
	_q(l, "formon_*", "hocico", Vector3(0.035, -0.05, -0.09), Vector3(-10, 0, 0), "caja", [0.055, 0.24, 0.03], "ocre", Vector3(0, -0.1, 0))
	_q(l, "bisel_*", "formon_*", Vector3(0, -0.22, 0), NULO, "prisma", [0.055, 0.07, 0.03], "acero", NULO, Vector3(180, 0, 0))
	_q(l, "bigote_*", "hocico", Vector3(0.09, 0.0, -0.05), Vector3(0, -12, -8), "caja", [0.24, 0.008, 0.008], "blanco", Vector3(0.12, 0, 0))
	_q(l, "bigote_*b", "hocico", Vector3(0.09, -0.02, -0.04), Vector3(0, 6, -20), "caja", [0.2, 0.008, 0.008], "blanco", Vector3(0.1, 0, 0))
	_q(l, "oreja_*", "cabeza", Vector3(0.14, 0.12, 0.05), Vector3(0, 0, -30), "esfera", [0.05, 0.1], "pelo_claro", NULO, NULO, Vector3(1, 1, 0.5))
	_ojo(l, "cabeza", Vector3(0.14, 0.06, -0.13), 0.027, "ojo", 62.0)
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.19 + 0.04 * k, -0.12, -0.3 + 0.58 * k), Vector3(18 - 30 * k, 0, 6), 0.2, 0.085 + 0.03 * k, 0.05, "pelo")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.19, 0), Vector3(-10 + 42 * k, 0, -4), 0.18, 0.05, 0.035, "pelo")
		_q(l, "mano_*%d" % k, "cana_*%d" % k, Vector3(0, -0.165, -0.04), Vector3(2 - 4 * k, 0, -2), "caja", [0.12, 0.045, 0.2 + 0.08 * k], "goma")
	_q(l, "cola_0", "anca", Vector3(0, 0.0, 0.26), Vector3(16, 0, 0), "cono", [0.06, 0.05, 0.2, 8], "pelo", Vector3(0, 0, 0.09), Vector3(90, 0, 0))
	_q(l, "cola_1", "cola_0", Vector3(0, 0, 0.19), Vector3(-10, 0, 0), "caja", [0.08, 0.025, 0.36], "acero", Vector3(0, 0, 0.17))
	_q(l, "cola_2", "cola_1", Vector3(0, 0, 0.35), Vector3(-14, 0, 0), "prisma", [0.08, 0.2, 0.025], "hierro", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.33, 0), 0.14)


## Un berbiquí con alas. El mosquito fue lo único que Quiroz talló por bronca.
static func _mosquito(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.42, 0), Vector3(-14, 0, 0), "esfera", [0.19, 0.34], "cedro", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "giba", "cuerpo", Vector3(0, 0.1, 0.04), NULO, "esfera", [0.15, 0.26], "barniz")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.0, -0.25), Vector3(20, 0, 0), "esfera", [0.12, 0.23], "cedro")
	_q(l, "faceta_*", "cabeza", Vector3(0.085, 0.03, -0.04), NULO, "esfera", [0.075, 0.14], "ojo_rojo")
	_q(l, "engarce_*", "cabeza", Vector3(0.075, 0.03, -0.035), Vector3(0, -20, 0), "toro", [0.06, 0.085], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "antena_*", "cabeza", Vector3(0.05, 0.09, -0.06), Vector3(-34, 0, -24), "cono", [0.01, 0.004, 0.32, 5], "goma", Vector3(0, 0.15, 0))
	_q(l, "mandril", "cabeza", Vector3(0, -0.04, -0.11), Vector3(-24, 0, 0), "cono", [0.065, 0.04, 0.14, 10], "hierro", Vector3(0, 0, -0.05), Vector3(-90, 0, 0))
	_q(l, "mecha", "mandril", Vector3(0, 0, -0.12), NULO, "cono", [0.026, 0.012, 0.6, 8], "acero", Vector3(0, 0, -0.28), Vector3(-90, 0, 0))
	for k in 5: # la rosca de la mecha
		_q(l, "rosca_%d" % k, "mecha", Vector3(0, 0, -0.08 - 0.1 * k), Vector3(18, 0, 0), "toro", [0.022 - 0.002 * k, 0.05 - 0.005 * k], "acero", NULO, Vector3(90, 0, 0))
	_q(l, "manivela", "giba", Vector3(0, 0.12, 0.0), NULO, "cono", [0.02, 0.02, 0.16, 8], "hierro", Vector3(0, 0.07, 0))
	_q(l, "codo", "manivela", Vector3(0, 0.15, 0), Vector3(0, 0, 0), "caja", [0.03, 0.03, 0.2], "hierro", Vector3(0, 0, 0.09))
	_q(l, "puno", "codo", Vector3(0, 0.0, 0.18), NULO, "cono", [0.045, 0.035, 0.14, 10], "barniz", Vector3(0, 0.07, 0))
	for k in 4: # el abdomen, de carreteles
		_q(l, "abdomen_%d" % k, "cuerpo" if k == 0 else "abdomen_%d" % (k - 1), Vector3(0, -0.03, 0.2) if k == 0 else Vector3(0, 0, 0.18), Vector3([14, 12, 14, 12][k], 0, 0), "cono", [0.1 - 0.015 * k, 0.085 - 0.018 * k, 0.17, 10], "corte" if k % 2 == 0 else "pano_rojo", Vector3(0, 0, 0.08), Vector3(90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.1, 0.17, 0.0), Vector3(0, 24, 24), "caja", [0.74, 0.01, 0.2], "membrana", Vector3(0.38, 0, 0.02))
	_q(l, "nervio_*", "ala_*", Vector3(0, 0, -0.08), NULO, "caja", [0.76, 0.02, 0.018], "goma", Vector3(0.38, 0, 0))
	_q(l, "alita_*", "cuerpo", Vector3(0.09, 0.14, 0.1), Vector3(0, -18, 14), "caja", [0.44, 0.01, 0.13], "membrana", Vector3(0.22, 0, 0.02))
	for k in 3:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.1, -0.1, -0.12 + 0.13 * k), Vector3(14 - 14 * k, 0, 62), "cono", [0.012, 0.016, 0.34, 6], "goma", Vector3(0, -0.16, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(0, 0, -72), "cono", [0.006, 0.012, 0.44, 6], "goma", Vector3(0, -0.21, 0))
	Salon._corona(l, "giba", Vector3(0, 0.46, 0), 0.14)


## Quiroz dejó un vecino a medio hacer: las marcas del lápiz, el pincel seco y ninguna cara. Anda buscando cuál le toca.
static func _vecino(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0), NULO, "cono", [0.15, 0.17, 0.2, 12], "balsa")
	_q(l, "eje_*", "cuerpo", Vector3(0.12, -0.05, 0), NULO, "esfera", [0.085], "corte")
	_q(l, "cintura", "cuerpo", Vector3(0, 0.12, 0), NULO, "esfera", [0.12], "corte")
	_q(l, "torso", "cintura", Vector3(0, 0.05, 0), Vector3(-4, 0, 0), "cono", [0.14, 0.22, 0.42, 12], "balsa", Vector3(0, 0.21, 0), NULO, Vector3(1, 1, 0.75))
	_q(l, "trazo_v", "torso", Vector3(0, 0.24, -0.155), Vector3(-10, 0, 0), "caja", [0.012, 0.36, 0.012], "lapiz")
	for k in 3:
		_q(l, "trazo_%d" % k, "torso", Vector3(0, 0.12 + 0.12 * k, -0.135 - 0.014 * k), Vector3(-10, 0, 0), "caja", [0.2 + 0.05 * k, 0.012, 0.012], "lapiz")
	_q(l, "etiqueta", "torso", Vector3(0.13, 0.3, -0.13), Vector3(-10, -26, 6), "caja", [0.09, 0.13, 0.01], "trapo")
	_q(l, "cuello", "torso", Vector3(0, 0.42, 0), NULO, "cono", [0.055, 0.05, 0.12, 10], "corte", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.01), Vector3(4, 0, 0), "esfera", [0.135, 0.31], "balsa", NULO, NULO, Vector3(0.95, 1, 1.05))
	_q(l, "cruz_v", "cabeza", Vector3(0, 0.0, -0.138), NULO, "caja", [0.01, 0.24, 0.014], "lapiz")
	_q(l, "cruz_h", "cabeza", Vector3(0, 0.02, -0.136), NULO, "caja", [0.2, 0.01, 0.016], "lapiz")
	_q(l, "ojo_d", "cabeza", Vector3(0.055, 0.02, -0.128), NULO, "esfera", [0.026], "onda") # le alcanzó la pintura para uno
	_q(l, "circulo", "cabeza", Vector3(-0.055, 0.02, -0.127), Vector3(0, 20, 0), "toro", [0.022, 0.03], "lapiz", NULO, Vector3(90, 0, 0))
	_q(l, "viruta", "cabeza", Vector3(0.03, 0.15, 0.02), Vector3(0, 0, 20), "toro", [0.03, 0.055], "corte", Vector3(0, 0.03, 0), Vector3(0, 0, 90))
	_q(l, "hombro_*", "torso", Vector3(0.24, 0.36, 0), NULO, "esfera", [0.08], "corte")
	_tramo(l, "brazo_*", "hombro_*", Vector3(0.01, -0.03, 0), Vector3(6, 0, 8), 0.3, 0.06, 0.05, "balsa")
	_q(l, "codo_*", "brazo_*", Vector3(0, -0.32, 0), NULO, "esfera", [0.055], "corte")
	_tramo(l, "antebrazo_*", "codo_*", Vector3(0, -0.03, 0), Vector3(26, 0, -6), 0.27, 0.05, 0.038, "balsa")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "caja", [0.05, 0.13, 0.1], "balsa")
	_q(l, "pincel", "mano_d", Vector3(0, -0.03, -0.02), Vector3(-6, 0, 0), "cono", [0.02, 0.026, 0.62, 8], "rojo", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "virola", "pincel", Vector3(0, 0, -0.48), NULO, "cono", [0.032, 0.036, 0.08, 10], "laton", NULO, Vector3(-90, 0, 0))
	_q(l, "cerdas", "virola", Vector3(0, 0, -0.04), NULO, "cono", [0.045, 0.012, 0.18, 10], "pelo", Vector3(0, 0, -0.08), Vector3(-90, 0, 0))
	_q(l, "gota", "cerdas", Vector3(0, 0, -0.12), NULO, "esfera", [0.034, 0.08], "azul")
	_q(l, "tacho", "mano_i", Vector3(0, -0.2, 0), NULO, "cono", [0.085, 0.1, 0.16, 12], "hierro")
	_q(l, "asa", "tacho", Vector3(0, 0.08, 0), NULO, "toro", [0.085, 0.1], "hierro", NULO, Vector3(90, 90, 0))
	_q(l, "pintura", "tacho", Vector3(0, 0.075, 0), NULO, "cono", [0.085, 0.085, 0.02, 12], "azul")
	_tramo(l, "pata_*0", "eje_*", Vector3(0, -0.04, 0), Vector3(2, 0, 3), 0.4, 0.075, 0.06, "balsa")
	_q(l, "rodilla_*", "pata_*0", Vector3(0, -0.42, 0), NULO, "esfera", [0.062], "corte")
	_tramo(l, "cana_*0", "rodilla_*", Vector3(0, -0.02, 0), Vector3(-4, 0, 0), 0.36, 0.058, 0.04, "balsa")
	_q(l, "pie_*", "cana_*0", Vector3(0, -0.4, -0.06), Vector3(2, 0, -3), "caja", [0.1, 0.08, 0.26], "corte")
	Salon._corona(l, "cabeza", Vector3(0, 0.27, 0), 0.14)


## Martín pescador de plomada: Quiroz lo usaba para aplomar paredes. Las paredes se terminaron y él sigue buscando la vertical.
static func _martin(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.2, 0), Vector3(18, 0, 0), "esfera", [0.22, 0.4], "azul", NULO, NULO, Vector3(0.95, 1, 1.4))
	_q(l, "panza", "cuerpo", Vector3(0, -0.06, -0.06), NULO, "esfera", [0.19, 0.32], "canela", NULO, NULO, Vector3(0.95, 1, 1.35))
	_q(l, "collar", "cuerpo", Vector3(0, 0.05, -0.23), Vector3(-10, 0, 0), "toro", [0.14, 0.185], "blanco", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.09, -0.34), Vector3(-10, 0, 0), "esfera", [0.18, 0.33], "azul", NULO, NULO, Vector3(0.95, 1, 1.1))
	for k in 4: # el copete despeinado, a golpes de gubia
		_q(l, "copete_%d" % k, "cabeza", Vector3(0, 0.13 - 0.02 * k, -0.04 + 0.07 * k), Vector3(18 + 16 * k, 0, 0), "prisma", [0.045, 0.2 - 0.02 * k, 0.05], "azul" if k % 2 == 0 else "negro", Vector3(0, 0.07, 0))
	_q(l, "bigotera_*", "cabeza", Vector3(0.12, -0.05, -0.05), Vector3(0, -8, 0), "caja", [0.05, 0.07, 0.2], "blanco")
	_ojo(l, "cabeza", Vector3(0.145, 0.045, -0.08), 0.032)
	_q(l, "pico", "cabeza", Vector3(0, 0.0, -0.17), Vector3(-3, 0, 0), "cono", [0.055, 0.03, 0.34, 8], "goma", Vector3(0, 0, -0.16), Vector3(-90, 0, 0))
	_q(l, "plomada", "pico", Vector3(0, 0, -0.3), NULO, "cono", [0.075, 0.075, 0.12, 12], "laton", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "punta", "plomada", Vector3(0, 0, -0.12), NULO, "cono", [0.075, 0.003, 0.24, 12], "plomo", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.055, -0.16), Vector3(-12, 0, 0), "cono", [0.035, 0.008, 0.26, 6], "rojo", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "ala_*", "cuerpo", Vector3(0.17, 0.08, -0.08), Vector3(0, 8, 10), "caja", [0.36, 0.035, 0.32], "azul", Vector3(0.17, 0, 0.06))
	_q(l, "mano_*", "ala_*", Vector3(0.35, 0, 0), Vector3(0, 14, 8), "caja", [0.32, 0.03, 0.26], "negro", Vector3(0.15, 0, 0.06))
	for k in 4:
		_q(l, "remera_*%d" % k, "mano_*", Vector3(0.05 + 0.08 * k, -0.005, 0.12), Vector3(0, 8 + 12 * k, 0), "caja", [0.07, 0.018, 0.3], "azul" if k % 2 == 0 else "blanco", Vector3(0, 0, 0.13))
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(-0.06 + 0.06 * k, 0.0, 0.26), Vector3(-8, -9 + 9 * k, 0), "caja", [0.07, 0.02, 0.3], "azul", Vector3(0, 0, 0.13))
	_q(l, "hilo_0", "cuerpo", Vector3(0, 0.0, 0.3), Vector3(-46, 0, 0), "cono", [0.008, 0.008, 0.3, 5], "pano_rojo", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "hilo_1", "hilo_0", Vector3(0, 0, 0.29), Vector3(30, 0, 0), "cono", [0.008, 0.008, 0.3, 5], "pano_rojo", Vector3(0, 0, 0.14), Vector3(90, 0, 0))
	_q(l, "carretel", "hilo_1", Vector3(0, 0, 0.3), NULO, "cono", [0.06, 0.06, 0.1, 10], "corte", NULO, Vector3(0, 0, 90))
	_q(l, "pata_*0", "cuerpo", Vector3(0.08, -0.17, 0.08), Vector3(30, 0, 4), "cono", [0.014, 0.018, 0.12, 6], "rojo", Vector3(0, -0.05, 0))
	for k in 3:
		_q(l, "garra_*%d" % k, "pata_*0", Vector3(0, -0.11, 0), Vector3(-10, -30 + 30 * k, 0), "cono", [0.01, 0.003, 0.09, 5], "goma", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.36, 0), 0.14)


## Tortuga con un tocón por caparazón. El hacha ya estaba clavada cuando se despertó, y es lo único de lo que no quiere hablar.
static func _tortuga(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.4, 0.04), NULO, "esfera", [0.52, 0.4], "caparazon", NULO, NULO, Vector3(1, 1, 1.16))
	_q(l, "tocon", "cuerpo", Vector3(0, 0.02, 0.02), NULO, "cono", [0.53, 0.4, 0.46, 14], "corteza", Vector3(0, 0.21, 0))
	_q(l, "corte", "tocon", Vector3(0, 0.45, 0), NULO, "cono", [0.385, 0.385, 0.03, 18], "corte")
	for k in 3: # los anillos: cuarenta, dice ella
		_q(l, "anillo_%d" % k, "corte", Vector3(0, 0.014, 0), NULO, "toro", [0.08 + 0.1 * k, 0.1 + 0.1 * k], "cedro", NULO, NULO, Vector3(1, 0.5, 1))
	for k in 6:
		var a := TAU * k / 6.0 + 0.35
		_q(l, "raiz_%d" % k, "tocon", Vector3(0.46 * cos(a), 0.06, 0.46 * sin(a)), Vector3(30.0 * sin(a), 0, -30.0 * cos(a)), "cono", [0.1, 0.05, 0.28, 7], "corteza", Vector3(0, 0, 0))
	_q(l, "brote", "corte", Vector3(-0.2, 0.0, 0.14), Vector3(0, 0, 10), "cono", [0.014, 0.008, 0.2, 5], "junco", Vector3(0, 0.1, 0))
	_q(l, "hoja_*", "brote", Vector3(0.02, 0.18, 0), Vector3(0, 0, -50), "prisma", [0.07, 0.14, 0.015], "junco", Vector3(0, 0.05, 0))
	for k in 2:
		_q(l, "hongo_%d" % k, "tocon", Vector3(0.44, 0.14 + 0.12 * k, -0.1 + 0.16 * k), Vector3(0, 0, -8), "cono", [0.1 - 0.02 * k, 0.03, 0.05, 10], "ocre")
	_q(l, "hacha", "corte", Vector3(0.12, 0.02, 0.06), Vector3(-26, 24, -10), "cono", [0.03, 0.026, 0.56, 8], "tabla", Vector3(0, 0.26, 0.0))
	_q(l, "cabo", "hacha", Vector3(0, 0.54, 0), NULO, "esfera", [0.04], "pano_rojo")
	_q(l, "hoja_hacha", "hacha", Vector3(0, 0.05, -0.06), NULO, "caja", [0.05, 0.16, 0.26], "hierro")
	_q(l, "filo_hacha", "hoja_hacha", Vector3(0, -0.02, -0.15), NULO, "prisma", [0.05, 0.08, 0.19], "acero", NULO, Vector3(-90, 0, 0))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.04, -0.5), Vector3(-24, 0, 0), "cono", [0.13, 0.1, 0.3, 12], "piel", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.0, -0.3), Vector3(20, 0, 0), "esfera", [0.15, 0.26], "piel", NULO, NULO, Vector3(0.95, 1, 1.25))
	_q(l, "pico", "cabeza", Vector3(0, -0.01, -0.15), NULO, "cono", [0.09, 0.02, 0.14, 8], "cuerno", Vector3(0, 0, -0.04), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.075, -0.05), Vector3(-6, 0, 0), "caja", [0.15, 0.045, 0.24], "cuerno", Vector3(0, 0, -0.08))
	_ojo(l, "cabeza", Vector3(0.12, 0.045, -0.08), 0.028)
	_q(l, "ceja_*", "cabeza", Vector3(0.11, 0.09, -0.08), Vector3(10, 0, -16), "caja", [0.1, 0.03, 0.12], "corteza")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.38, -0.08, -0.32 + 0.66 * k), Vector3(10 - 20 * k, 0, 26), 0.2, 0.115, 0.1, "piel")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0.0, -0.2, 0), Vector3(-10 + 20 * k, 0, -26), "cono", [0.12, 0.105, 0.14, 10], "piel", Vector3(0, -0.05, 0))
		for j in 2:
			_q(l, "una_*%d%d" % [k, j], "pie_*%d" % k, Vector3(-0.04 + 0.08 * j, -0.1, -0.11), NULO, "cono", [0.02, 0.004, 0.08, 6], "cuerno", Vector3(0, 0, -0.02), Vector3(-90, 0, 0))
	_q(l, "cola", "cuerpo", Vector3(0, -0.06, 0.56), Vector3(12, 0, 0), "cono", [0.06, 0.008, 0.26, 8], "piel", Vector3(0, 0, 0.11), Vector3(90, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.27, 0), 0.14)


## Una sola viruta, sacada de un solo golpe de cepillo largo. Nunca dejó de enroscarse.
static func _anguila(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.27, -0.3), NULO, "toro", [0.17, 0.25], "corte", NULO, Vector3(90, 0, 0), Vector3(1, 2.6, 1))
	_q(l, "veta_0", "cuerpo", Vector3(0, 0, -0.1), NULO, "toro", [0.165, 0.258], "cedro", NULO, Vector3(90, 0, 0), Vector3(1, 1.2, 1))
	for k in 7:
		var r := 0.235 - 0.024 * k
		_q(l, "aro_%d" % k, "cuerpo" if k == 0 else "aro_%d" % (k - 1), Vector3(0, -0.012 if k == 0 else -0.024, 0.2 - 0.008 * k), Vector3([2, -3, 3, -3, 3, -4, -6][k], 0, 0), "toro", [r - 0.075 + 0.006 * k, r], "corte" if k % 2 == 1 else "balsa", NULO, Vector3(90, 0, 0), Vector3(1, 2.6, 1))
		_q(l, "veta_%d" % (k + 1), "aro_%d" % k, Vector3(0, 0, -0.08), NULO, "toro", [r - 0.072 + 0.006 * k, r + 0.006], "cedro", NULO, Vector3(90, 0, 0), Vector3(1, 1.2, 1))
	_q(l, "rizo", "aro_6", Vector3(0, 0.02, 0.05), Vector3(-30, 0, 0), "caja", [0.07, 0.012, 0.24], "corte", Vector3(0, 0, 0.1))
	_q(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.14), Vector3(-34, 0, 0), "cono", [0.2, 0.13, 0.3, 12], "balsa", Vector3(0, 0, -0.12), Vector3(-90, 0, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0, -0.3), Vector3(34, 0, 0), "caja", [0.22, 0.14, 0.3], "cedro", Vector3(0, 0.02, -0.06))
	_q(l, "hocico", "cabeza", Vector3(0, 0.0, -0.2), Vector3(-6, 0, 0), "prisma", [0.21, 0.22, 0.1], "cedro", Vector3(0, 0.01, -0.1), Vector3(-90, 0, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.065, 0.04), Vector3(-8, 0, 0), "caja", [0.17, 0.04, 0.36], "corte", Vector3(0, 0, -0.18))
	for k in 3:
		_q(l, "diente_*%d" % k, "mandibula", Vector3(0.065, 0.02, -0.16 - 0.08 * k), NULO, "prisma", [0.03, 0.06, 0.03], "acero", Vector3(0, 0.02, 0))
	_ojo(l, "cabeza", Vector3(0.112, 0.045, -0.1), 0.03, "ojo_verde")
	_q(l, "aleta_*", "cuello", Vector3(0.13, 0.0, -0.06), Vector3(0, -34, 12), "caja", [0.22, 0.012, 0.13], "corte", Vector3(0.1, 0, 0.02))
	for k in 3: # el lomo se le levanta en rulos finos
		_q(l, "rulo_%d" % k, "cuerpo" if k == 0 else "aro_%d" % (2 * k - 1), Vector3(0, 0.25 - 0.035 * k, 0), Vector3(0, 20 - 20 * k, 0), "toro", [0.045, 0.06], "balsa", Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 2.0, 1))
	Salon._corona(l, "cabeza", Vector3(0, 0.27, 0), 0.13)


## Trofeo de caza que se bajó de la pared, se puso las botas del dueño y salió a buscar el resto.
static func _trofeo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0.1), Vector3(-4, 0, 0), "cono", [0.42, 0.42, 0.08, 8], "barniz", NULO, Vector3(90, 0, 0), Vector3(0.85, 1, 1.1))
	_q(l, "moldura", "cuerpo", Vector3(0, 0, -0.03), NULO, "toro", [0.33, 0.38], "laton", NULO, Vector3(90, 0, 0), Vector3(0.85, 1, 1.1))
	_q(l, "remate", "cuerpo", Vector3(0, -0.44, 0), NULO, "prisma", [0.36, 0.2, 0.08], "barniz", NULO, Vector3(180, 0, 0))
	_q(l, "chapa", "cuerpo", Vector3(0, -0.34, -0.055), NULO, "caja", [0.24, 0.08, 0.02], "laton")
	_q(l, "gancho", "cuerpo", Vector3(0, 0.42, 0.04), NULO, "toro", [0.04, 0.06], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "liston_*", "cuerpo", Vector3(0.12, -0.02, 0.06), NULO, "caja", [0.06, 0.7, 0.04], "tabla")
	_q(l, "cuello", "cuerpo", Vector3(0, -0.02, -0.04), Vector3(42, 0, 0), "cono", [0.27, 0.15, 0.5, 12], "pelo", Vector3(0, 0, -0.23), Vector3(-90, 0, 0))
	_q(l, "crin", "cuello", Vector3(0, 0.17, -0.2), Vector3(-14, 0, 0), "caja", [0.05, 0.1, 0.42], "pelo_claro")
	_q(l, "cabeza", "cuello", Vector3(0, 0.02, -0.48), Vector3(-34, 0, 0), "esfera", [0.16, 0.29], "pelo", NULO, NULO, Vector3(0.9, 1, 1.25))
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.15), Vector3(-6, 0, 0), "cono", [0.105, 0.06, 0.24, 10], "pelo_claro", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "nariz", "hocico", Vector3(0, 0.03, -0.21), NULO, "esfera", [0.05, 0.07], "goma")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.1, -0.12), Vector3(-6, 0, 0), "caja", [0.09, 0.04, 0.24], "pelo_claro", Vector3(0, 0, -0.1))
	_ojo(l, "cabeza", Vector3(0.125, 0.04, -0.08), 0.033, "ojo", 70.0)
	_q(l, "oreja_*", "cabeza", Vector3(0.12, 0.08, 0.08), Vector3(0, 0, -66), "prisma", [0.1, 0.24, 0.04], "pelo", Vector3(0, 0.1, 0))
	_q(l, "asta_*", "cabeza", Vector3(0.06, 0.13, 0.03), Vector3(20, 0, -28), "cono", [0.036, 0.028, 0.34, 8], "cuerno", Vector3(0, 0.16, 0))
	_q(l, "asta_*b", "asta_*", Vector3(0, 0.32, 0), Vector3(-34, 0, 18), "cono", [0.028, 0.012, 0.34, 8], "cuerno", Vector3(0, 0.16, 0))
	for k in 3:
		_q(l, "candil_*%d" % k, "asta_*" if k == 0 else "asta_*b", Vector3(0, [0.12, 0.05, 0.18][k], -0.01), Vector3(-58, 0, 10 - 14 * k), "cono", [0.02, 0.003, 0.2 - 0.02 * k, 6], "cuerno", Vector3(0, 0.09, 0))
	_q(l, "sombrero", "asta_i", Vector3(0, 0.36, 0), Vector3(12, 0, 16), "cono", [0.17, 0.16, 0.02, 14], "cuero")
	_q(l, "copa", "sombrero", Vector3(0, 0.06, 0), NULO, "cono", [0.1, 0.085, 0.11, 12], "cuero")
	_tramo(l, "pata_*0", "raiz", Vector3(0.14, 0.62, 0.1), Vector3(2, 0, 2), 0.28, 0.06, 0.05, "tabla")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.27, 0), Vector3(-4, 0, 0), 0.3, 0.095, 0.075, "goma")
	_q(l, "vuelta_*", "cana_*0", Vector3(0, -0.02, 0), NULO, "toro", [0.075, 0.11], "cuero")
	_q(l, "bota_*", "cana_*0", Vector3(0, -0.29, -0.06), Vector3(2, 0, -2), "caja", [0.14, 0.11, 0.32], "goma")
	Salon._corona(l, "cabeza", Vector3(0, 0.44, 0), 0.16)


## Cepillo de carpintero con pinzas de prensa. Camina de costado porque a favor de la veta es más fácil.
static func _cangrejo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.4, 0), NULO, "caja", [0.36, 0.2, 0.86], "cedro")
	_q(l, "suela", "cuerpo", Vector3(0, -0.12, 0), NULO, "caja", [0.38, 0.05, 0.9], "acero")
	_q(l, "costado_*", "cuerpo", Vector3(0.19, 0.0, 0.0), NULO, "caja", [0.03, 0.13, 0.74], "barniz")
	_q(l, "boca", "cuerpo", Vector3(0, 0.1, -0.06), NULO, "caja", [0.24, 0.03, 0.18], "hueco")
	_q(l, "hierro", "cuerpo", Vector3(0, 0.02, 0.04), Vector3(40, 0, 0), "caja", [0.22, 0.46, 0.025], "acero", Vector3(0, 0.17, 0))
	_q(l, "cuna", "hierro", Vector3(0, 0.12, -0.05), Vector3(-6, 0, 0), "prisma", [0.2, 0.3, 0.06], "corte", NULO, Vector3(180, 0, 0))
	_q(l, "rueda", "hierro", Vector3(0, 0.26, 0.04), NULO, "cono", [0.06, 0.06, 0.04, 12], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "viruta_0", "boca", Vector3(0, 0.03, -0.02), Vector3(-20, 0, 0), "toro", [0.06, 0.08], "corte", Vector3(0, 0.07, 0), Vector3(0, 0, 90), Vector3(1, 6, 1))
	_q(l, "viruta_1", "viruta_0", Vector3(0, 0.13, -0.02), Vector3(-30, 0, 0), "toro", [0.04, 0.055], "balsa", Vector3(0, 0.05, 0), Vector3(0, 0, 90), Vector3(1, 7, 1))
	_q(l, "pomo", "cuerpo", Vector3(0, 0.1, -0.33), NULO, "cono", [0.05, 0.035, 0.1, 10], "barniz", Vector3(0, 0.04, 0))
	_q(l, "bola", "pomo", Vector3(0, 0.13, 0), NULO, "esfera", [0.07, 0.12], "barniz")
	_q(l, "mango", "cuerpo", Vector3(0, 0.1, 0.32), Vector3(14, 0, 0), "caja", [0.06, 0.26, 0.09], "barniz", Vector3(0, 0.12, 0))
	_q(l, "cuerno", "mango", Vector3(0, 0.25, 0.0), Vector3(60, 0, 0), "cono", [0.045, 0.012, 0.14, 8], "barniz", Vector3(0, 0.05, 0))
	_q(l, "tallo_*", "cuerpo", Vector3(0.12, 0.1, -0.4), Vector3(-16, 0, -10), "cono", [0.018, 0.018, 0.18, 6], "hierro", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "tallo_*", Vector3(0, 0.19, 0), NULO, "esfera", [0.045], "ojo")
	_q(l, "aro_*", "tallo_*", Vector3(0, 0.19, -0.01), NULO, "toro", [0.036, 0.06], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.18, -0.02, -0.34), Vector3(0, -34, 0), "cono", [0.045, 0.05, 0.3, 8], "hierro", Vector3(0.13, 0, 0), Vector3(0, 0, -90))
	_q(l, "pinza_*", "brazo_*", Vector3(0.28, 0, 0), Vector3(0, 40, 0), "caja", [0.05, 0.07, 0.34], "hierro", Vector3(0.05, 0, -0.14))
	_q(l, "quijada_*", "pinza_*", Vector3(0.0, 0, -0.32), NULO, "caja", [0.16, 0.1, 0.05], "hierro")
	_q(l, "tope_*", "pinza_*", Vector3(-0.02, 0, -0.08), NULO, "caja", [0.15, 0.09, 0.05], "herrumbre")
	_q(l, "tornillo_*", "tope_*", Vector3(-0.02, 0, 0.02), NULO, "cono", [0.018, 0.018, 0.28, 8], "acero", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
	_q(l, "palanca_*", "tornillo_*", Vector3(0, 0, 0.23), NULO, "cono", [0.013, 0.013, 0.18, 6], "barniz", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.18, -0.02, -0.12 + 0.2 * k), Vector3(0, 12 - 14 * k, -62), "cono", [0.035, 0.028, 0.26, 7], "cedro", Vector3(0, 0.12, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, 0.25, 0), Vector3(0, 0, -112), "cono", [0.028, 0.008, 0.52, 7], "corte", Vector3(0, 0.25, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.62, -0.1), 0.16)


## Carpincho entero, de un solo tablón de escuadra. Lleva un patito en el lomo y no se dio cuenta, o le da lo mismo.
static func _carpincho(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.74, 0.08), NULO, "caja", [0.5, 0.52, 1.0], "canela")
	_q(l, "testa", "cuerpo", Vector3(0, 0, 0.505), NULO, "caja", [0.49, 0.51, 0.02], "corte")
	for k in 3:
		_q(l, "anillo_%d" % k, "testa", Vector3(0, 0, 0.01), NULO, "toro", [0.05 + 0.08 * k, 0.065 + 0.08 * k], "cedro", NULO, Vector3(90, 0, 0), Vector3(1, 0.6, 1))
	_q(l, "lomo", "cuerpo", Vector3(0, 0.27, 0.02), NULO, "caja", [0.42, 0.06, 0.86], "pardo")
	_q(l, "chaflan_*", "cuerpo", Vector3(0.24, 0.24, 0), Vector3(0, 0, 45), "caja", [0.07, 0.07, 0.98], "pardo")
	for k in 3:
		_q(l, "grieta_*%d" % k, "cuerpo", Vector3(0.253, 0.1 - 0.13 * k, -0.1 + 0.14 * k), Vector3(3 - 3 * k, 0, 0), "caja", [0.01, 0.018, 0.46], "mojada")
	_q(l, "cuello", "cuerpo", Vector3(0, 0.1, -0.48), Vector3(-14, 0, 0), "caja", [0.38, 0.4, 0.28], "canela", Vector3(0, 0.02, -0.08))
	_q(l, "cabeza", "cuello", Vector3(0, 0.1, -0.2), Vector3(14, 0, 0), "caja", [0.34, 0.36, 0.5], "canela", Vector3(0, 0, -0.2))
	_q(l, "morro", "cabeza", Vector3(0, -0.02, -0.46), NULO, "caja", [0.3, 0.3, 0.08], "pardo")
	_q(l, "narina_*", "morro", Vector3(0.07, 0.08, -0.04), Vector3(0, 0, 18), "caja", [0.04, 0.06, 0.02], "hueco")
	_q(l, "mandibula", "cabeza", Vector3(0, -0.2, -0.1), Vector3(-3, 0, 0), "caja", [0.26, 0.06, 0.36], "corte", Vector3(0, 0, -0.16))
	_q(l, "incisivo_*", "cabeza", Vector3(0.04, -0.2, -0.45), NULO, "caja", [0.06, 0.12, 0.03], "ocre")
	_ojo(l, "cabeza", Vector3(0.172, 0.1, -0.1), 0.034)
	_q(l, "parpado_*", "cabeza", Vector3(0.18, 0.135, -0.1), Vector3(0, 0, -14), "caja", [0.05, 0.03, 0.12], "pardo")
	_q(l, "oreja_*", "cabeza", Vector3(0.13, 0.19, 0.0), Vector3(-10, 0, -14), "prisma", [0.1, 0.12, 0.05], "pardo", Vector3(0, 0.03, 0))
	for k in 2:
		_q(l, "espiga_*%d" % k, "cuerpo", Vector3(0.25, -0.16, -0.34 + 0.7 * k), NULO, "caja", [0.04, 0.12, 0.12], "corte")
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.17, -0.2, -0.34 + 0.7 * k), Vector3(3 - 6 * k, 0, 0), "caja", [0.16, 0.28, 0.18], "canela", Vector3(0, -0.12, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.25, 0), Vector3(-6 + 12 * k, 0, 0), "caja", [0.13, 0.22, 0.14], "pardo", Vector3(0, -0.1, 0))
		_q(l, "mano_*%d" % k, "cana_*%d" % k, Vector3(0, -0.245, -0.04), Vector3(3 - 6 * k, 0, 0), "caja", [0.17, 0.08, 0.24], "mojada")
	_q(l, "pato", "lomo", Vector3(0, 0.1, 0.12), Vector3(0, 24, 0), "esfera", [0.12, 0.17], "gris", NULO, NULO, Vector3(0.95, 1, 1.45))
	_q(l, "pato_cuello", "pato", Vector3(0, 0.05, -0.12), Vector3(-8, 0, 0), "cono", [0.045, 0.035, 0.12, 8], "verde", Vector3(0, 0.05, 0))
	_q(l, "pato_cabeza", "pato_cuello", Vector3(0, 0.13, -0.01), NULO, "esfera", [0.055, 0.1], "verde")
	_q(l, "pato_pico", "pato_cabeza", Vector3(0, -0.01, -0.05), NULO, "caja", [0.045, 0.018, 0.09], "ocre", Vector3(0, 0, -0.03))
	_q(l, "pato_ojo_*", "pato_cabeza", Vector3(0.042, 0.02, -0.02), NULO, "esfera", [0.011], "ojo")
	Salon._corona(l, "cabeza", Vector3(0, 0.42, -0.1), 0.17)


# --- Andar ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"pato_senuelo": # anda a los tumbos, como pato, y el plomo le va golpeando el talón
			var plomo := func(a: float, veces: int) -> Array:
				return [["cuerda_0", Vector3(a * 0.5, 0, a), 0.1, veces], ["cuerda_1", Vector3(0, 0, a), 0.25, veces], ["cuerda_2", Vector3(0, 0, a), 0.4, veces]]
			return {
				"idle": [3.4, plomo.call(8.0, 1) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1], ["cuerpo", Vector3(3, 0, 4), 0.0, 1], ["cabeza", Vector3(0, 42, 0), 0.0, 1], ["mandibula", Vector3(-10, 0, 0), 0.0, 4], ["cola", Vector3(0, 0, 14), 0.0, 3]]],
				"walk": [0.95, plomo.call(18.0, 1) + _pasos(1, Vector3(26, 0, 0)) + [["cuerpo", Vector3(0, 6, 11), 0.0, 1], ["cuello", Vector3(12, 0, 0), 0.0, 2], ["cola", Vector3(0, 12, 0), 0.0, 1]]],
				"run": [0.5, plomo.call(30.0, 1) + _pasos(1, Vector3(40, 0, 0)) + Salon._par("ala_*", Vector3(0, 12, 26), 0.0, 1) + [["cuerpo", Vector3(-6, 8, 13), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["cuello", Vector3(-18, 0, 0), 0.0, 1], ["mandibula", Vector3(-16, 0, 0), 0.0, 1]]],
			}
		&"ganso_trapo": # la manga se llena y se vacía sola, y el cuello llega siempre después
			var sopla := func(a: float, veces: int) -> Array:
				return [["manga_0", Vector3(a * 0.6, a, 0), 0.0, veces], ["manga_1", Vector3(a, a, 0), 0.2, veces], ["cuerpo", "e", 0.05, 0.0, veces], ["fleco_0", Vector3(a, 0, 0), 0.4, veces], ["fleco_1", Vector3(a, 0, 0), 0.5, veces], ["fleco_2", Vector3(a, 0, 0), 0.6, veces]]
			return {
				"idle": [3.8, sopla.call(12.0, 1) + _onda("cuello_%d", 4, Vector3(5, 7, 0), 0.12) + Salon._par("vela_*", Vector3(0, 0, 10), 0.0, 2) + [["cabeza", Vector3(8, 0, 0), 0.3, 1]]],
				"walk": [1.3, sopla.call(18.0, 1) + _pasos(1, Vector3(26, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + _onda("cuello_%d", 4, Vector3(8, 0, 3), 0.1) + [["cuerpo", Vector3(0, 0, 6), 0.0, 1]]],
				"run": [0.65, sopla.call(26.0, 2) + _pasos(1, Vector3(40, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, 40), 0.0, 1) + [["cuello_0", Vector3(-26, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 2], ["mandibula", Vector3(-20, 0, 0), 0.0, 2]]],
			}
		&"garza_plana": # gira de perfil a frente: quieta casi desaparece
			var bisagra := func(a: float, veces: int) -> Array:
				return [["cuello_0", Vector3(a, 0, 0), 0.0, veces], ["cuello_1", Vector3(-a * 1.6, 0, 0), 0.0, veces], ["cuello_2", Vector3(a * 0.8, 0, 0), 0.0, veces]]
			return {
				"idle": [4.4, bisagra.call(5.0, 1) + [["cuerpo", Vector3(0, 28, 0), 0.0, 1], ["cabeza", Vector3(0, -30, 0), 0.0, 1], ["pata_i0", Vector3(22, 0, 0), 0.0, 1], ["cana_i0", Vector3(-30, 0, 0), 0.0, 1]]],
				"walk": [1.7, bisagra.call(11.0, 2) + _pasos(1, Vector3(28, 0, 0)) + Salon._canas(1, Vector3(-30, 0, 0)) + [["cuerpo", Vector3(0, 9, 0), 0.0, 1]]],
				"run": [0.75, bisagra.call(18.0, 1) + _pasos(1, Vector3(42, 0, 0)) + Salon._canas(1, Vector3(-42, 0, 0)) + Salon._par("ala_*", Vector3(0, 0, -34), 0.0, 2) + [["cuerpo", Vector3(-10, 14, 0), 0.0, 1], ["cola", Vector3(12, 0, 0), 0.0, 2]]],
			}
		&"perro_cobrador": # trota orgulloso, con el pato en alto; quieto espera que se lo saquen
			return {
				"idle": [2.0, [["cola_0", Vector3(0, 34, 0), 0.0, 3], ["cola_1", Vector3(0, 26, 0), 0.12, 3], ["grupa", Vector3(0, 7, 0), 0.0, 3], ["cabeza", Vector3(6, 0, 16), 0.0, 1], ["presa_cuello", Vector3(0, 0, 16), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.012, 0), 0.0, 2]] + Salon._par("oreja_*", Vector3(0, 0, 8), 0.1, 1)],
				"walk": [0.9, _pasos(2, Vector3(28, 0, 0)) + Salon._canas(2, Vector3(-26, 0, 0)) + [["cola_0", Vector3(0, 24, 0), 0.0, 2], ["cuello", Vector3(-6, 0, 0), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["presa_cuello", Vector3(18, 0, 14), 0.1, 2]] + Salon._par("oreja_*", Vector3(0, 0, 16), 0.0, 2)],
				"run": [0.48, [["pata_i0", Vector3(46, 0, 0), 0.0, 1], ["pata_d0", Vector3(46, 0, 0), 0.08, 1], ["pata_i1", Vector3(46, 0, 0), 0.5, 1], ["pata_d1", Vector3(46, 0, 0), 0.58, 1], ["cuerpo", Vector3(11, 0, 0), 0.25, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cola_0", Vector3(24, 0, 0), 0.0, 1], ["presa_cuello", Vector3(30, 0, 0), 0.1, 1]] + Salon._canas(2, Vector3(-36, 0, 0)) + Salon._par("oreja_*", Vector3(0, 0, 42), 0.0, 1)],
			}
		&"escopeta_zancuda": # camina en trípode y va oliendo con el caño
			var martilla := func(a: float, veces: int) -> Array:
				return [["percutor", Vector3(a, 0, 0), 0.0, veces], ["gatillo", Vector3(a, 0, 0), 0.1, veces], ["correa_0", Vector3(12, 0, 10), 0.2, 1], ["correa_1", Vector3(12, 0, 10), 0.35, 1]]
			var tres := func(a: float) -> Array:
				return [["pata_0", Vector3(a, 0, 0), 0.0, 1], ["cana_0", Vector3(-a, 0, 0), 0.25, 1], ["pata_i1", Vector3(a, 0, 0), 0.33, 1], ["cana_i1", Vector3(-a, 0, 0), 0.58, 1], ["pata_d1", Vector3(a, 0, 0), 0.67, 1], ["cana_d1", Vector3(-a, 0, 0), 0.92, 1]]
			return {
				"idle": [3.6, martilla.call(6.0, 1) + [["cano", Vector3(5, 12, 0), 0.0, 1], ["chispa", "e", 1.0, 0.0, 5], ["culata", Vector3(4, 0, 0), 0.3, 1]]],
				"walk": [1.5, martilla.call(8.0, 2) + tres.call(20.0) + [["cuerpo", "p", Vector3(0.03, 0.03, 0), 0.0, 3], ["cuerpo", Vector3(2, 6, 3), 0.0, 1]]],
				"run": [0.8, martilla.call(14.0, 2) + tres.call(34.0) + [["cuerpo", "p", Vector3(0.04, 0.08, 0), 0.0, 3], ["cuerpo", Vector3(5, 8, 5), 0.0, 1], ["cano", Vector3(6, 0, 0), 0.2, 2]]],
			}
		&"bote_emboscado": # quieto no se mueve nada, salvo los ojos; cuando nadie mira, rema en tierra
			var rema := func(a: float, alza: float) -> Array:
				var o := []
				for k in 2:
					o += Salon._par("pata_*%d" % k, Vector3(a, 0, 0), 0.5 * k, 1) + Salon._par("pata_*%d" % k, Vector3(0, 0, alza), 0.5 * k + 0.25, 1)
				return o
			return {
				"idle": [4.6, [["tapa", Vector3(3, 0, 0), 0.0, 1], ["oscuro", Vector3(0, 22, 0), 0.0, 1], ["ojo_i", "e", -0.8, 0.0, 3], ["ojo_d", "e", -0.8, 0.0, 3], ["junco_0", Vector3(4, 0, 6), 0.0, 1], ["junco_1", Vector3(4, 0, 6), 0.15, 1], ["junco_2", Vector3(4, 0, 6), 0.3, 1]]],
				"walk": [1.6, rema.call(26.0, 12.0) + [["cuerpo", "p", Vector3(0, 0.05, 0.06), 0.0, 2], ["cuerpo", Vector3(3, 0, 0), 0.0, 2], ["tapa", Vector3(4, 0, 0), 0.2, 2], ["red", Vector3(8, 0, 0), 0.3, 2]]],
				"run": [0.7, rema.call(38.0, 18.0) + [["cuerpo", "p", Vector3(0, 0.12, 0.08), 0.0, 1], ["cuerpo", Vector3(7, 0, 0), 0.0, 1], ["tapa", Vector3(12, 0, 0), 0.2, 1], ["junco_0", Vector3(-16, 0, 0), 0.1, 1], ["junco_1", Vector3(-16, 0, 0), 0.2, 1], ["junco_2", Vector3(-16, 0, 0), 0.3, 1]]],
			}
		&"reclamo_ronco": # va a los saltitos sobre los fuelles, y en cada caída se le escapa un cuac
			var salta := func(y: float, veces: int) -> Array:
				return Salon._par("fuelle_*", Vector3(-10, 0, 0), 0.0, veces) + [["cuerpo", "p", Vector3(0, y, 0), 0.0, veces], ["lengueta", Vector3(16, 0, 0), 0.25, veces * 2], ["chico_i", Vector3(18, 0, 20), 0.1, veces], ["chico_d", Vector3(18, 0, 20), 0.3, veces]] + _onda("cordon_%d", 3, Vector3(10, 8, 0), 0.12)
			return {
				"idle": [3.0, salta.call(0.02, 1) + [["cuerpo", Vector3(7, 18, 0), 0.0, 1], ["bocina", "e", 0.12, 0.0, 2]] + Salon._par("parpado_*", Vector3(0, 0, 12), 0.0, 1)],
				"walk": [0.9, salta.call(0.14, 1) + Salon._par("pata_*0", Vector3(26, 0, 0), 0.0) + Salon._par("cana_*0", Vector3(-30, 0, 0), 0.0) + [["cuerpo", Vector3(8, 0, 0), 0.25, 1]]],
				"run": [0.5, salta.call(0.3, 1) + Salon._par("pata_*0", Vector3(44, 0, 0), 0.0) + Salon._par("cana_*0", Vector3(-50, 0, 0), 0.0) + [["cuerpo", Vector3(14, 0, 0), 0.25, 1], ["bocina", "e", 0.2, 0.0, 1]]],
			}
		&"juncal_andante": # se mece con un viento que no sopla para nadie más
			var mece := func(a: float, veces: int) -> Array:
				var o := []
				for k in 5:
					o += Salon._par("haz_*%d" % k, Vector3(a * 0.4, 0, a * 0.4), 0.1 * k, veces)
				for k in 3:
					o += Salon._par("junco_*%d" % k, Vector3(a, 0, a), 0.12 * k, veces)
				return o
			return {
				"idle": [4.2, mece.call(6.0, 1) + [["cuerpo", Vector3(2, 0, 3), 0.0, 1], ["cabeza", Vector3(0, 30, 0), 0.0, 1], ["patito", Vector3(0, 40, 0), 0.0, 1]] + Salon._par("brazo_*", Vector3(5, 0, 0), 0.0)],
				"walk": [1.4, mece.call(9.0, 1) + _pasos(1, Vector3(26, 0, 0)) + Salon._canas(1, Vector3(-24, 0, 0)) + [["cuerpo", Vector3(-3, 8, 5), 0.0, 1], ["patito", Vector3(20, 0, 0), 0.0, 2]] + Salon._par("brazo_*", Vector3(20, 0, 0), 0.0, 1, 0.5)],
				"run": [0.7, mece.call(16.0, 1) + _pasos(1, Vector3(42, 0, 0)) + Salon._canas(1, Vector3(-40, 0, 0)) + [["cuerpo", Vector3(-10, 10, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["sombrero", Vector3(10, 0, 0), 0.0, 2]] + Salon._par("brazo_*", Vector3(38, 0, 0), 0.0, 1, 0.5)],
			}
		&"rana_trompo": # quieta cabecea como trompo cansado; andando, gira y salta
			return {
				"idle": [2.4, [["cuerpo", Vector3(6, 0, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 6), 0.25, 1], ["papo", "e", 0.6, 0.0, 3], ["cordel_0", Vector3(8, 10, 0), 0.0, 1], ["cordel_1", Vector3(8, 14, 0), 0.2, 1]] + Salon._par("bulto_*", Vector3(10, 0, 0), 0.0, 1)],
				"walk": [0.8, [["cuerpo", "p", Vector3(0, 0.16, 0), 0.0, 1], ["trompo", Vector3(0, 120, 0), 0.0, 1], ["cuerpo", Vector3(10, 0, 0), 0.25, 1], ["cordel_0", Vector3(0, 30, 0), 0.1, 1]] + Salon._par("pata_*1", Vector3(-40, 0, 0), 0.0) + Salon._par("cana_*1", Vector3(50, 0, 0), 0.0) + Salon._par("pata_*0", Vector3(24, 0, 0), 0.0)],
				"run": [0.55, [["cuerpo", "p", Vector3(0, 0.42, 0), 0.0, 1], ["trompo", Vector3(0, 160, 0), 0.0, 1], ["cuerpo", Vector3(16, 0, 0), 0.25, 1], ["cordel_0", Vector3(0, 46, 0), 0.1, 1], ["papo", "e", 0.4, 0.0, 1]] + Salon._par("pata_*1", Vector3(-58, 0, 0), 0.0) + Salon._par("cana_*1", Vector3(76, 0, 0), 0.0) + Salon._par("pata_*0", Vector3(40, 0, 0), 0.0)],
			}
		&"carpa_cuchara": # cabecea y brilla, como si alguien recogiera la línea de a tirones
			var nada := func(a: float, veces: int) -> Array:
				return [["cuerpo", Vector3(0, a, a * 0.8), 0.0, veces], ["cola_0", Vector3(0, -a * 1.6, 0), 0.15, veces], ["cola_1", Vector3(0, -a * 1.8, 0), 0.3, veces], ["cana", Vector3(a, 0, a), 0.3, veces], ["hilo_0", Vector3(6, 0, 4), 0.0, 1]] + Salon._par("aleta_*", Vector3(0, 0, a), 0.0, veces)
			return {
				"idle": [2.8, nada.call(9.0, 1) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 1], ["boca", "e", 0.5, 0.0, 3]] + Salon._par("bigote_*", Vector3(14, 0, 0), 0.0, 2)],
				"walk": [1.1, nada.call(16.0, 1) + [["cuerpo", "p", Vector3(0, 0.1, 0.05), 0.0, 1], ["boca", "e", 0.4, 0.0, 2]]],
				"run": [0.55, nada.call(26.0, 1) + [["cuerpo", "p", Vector3(0.05, 0.14, 0.1), 0.0, 1], ["dorsal", Vector3(-12, 0, 0), 0.0, 1]] + Salon._par("branquia_*", Vector3(0, 14, 0), 0.0, 2)],
			}
		&"nasa_hambrienta": # respira por el embudo; las seis patas se turnan para no hacer ruido
			return {
				"idle": [3.2, [["embudo", "e", 0.14, 0.0, 1], ["cuerpo", Vector3(3, 0, 2), 0.0, 1], ["hondo", Vector3(0, 0, 10), 0.0, 1]] + _onda("soga_%d", 3, Vector3(5, 10, 0), 0.15)],
				"walk": [1.2, _pasos(3, Vector3(20, 0, 0)) + Salon._canas(3, Vector3(-16, 0, 0)) + _onda("soga_%d", 3, Vector3(6, 16, 0), 0.15) + [["cuerpo", Vector3(0, 5, 5), 0.0, 1], ["boya", Vector3(0, 60, 0), 0.0, 1]]],
				"run": [0.6, _pasos(3, Vector3(34, 0, 0)) + Salon._canas(3, Vector3(-28, 0, 0)) + _onda("soga_%d", 3, Vector3(16, 22, 0), 0.15) + [["cuerpo", Vector3(4, 8, 7), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["embudo", "e", 0.2, 0.0, 2]]],
			}
		&"coipo_formon": # roe el aire, mide con un ojo y sigue
			var roe := func(a: float, veces: int) -> Array:
				return Salon._par("formon_*", Vector3(a, 0, 0), 0.0, veces, 0.5) + Salon._par("bigote_*", Vector3(0, 10, 0), 0.0, veces) + [["cola_1", Vector3(0, a * 1.4, 0), 0.1, 1], ["cola_2", Vector3(0, a * 1.8, 0), 0.25, 1]]
			return {
				"idle": [2.6, roe.call(9.0, 5) + [["cabeza", Vector3(4, 0, 20), 0.0, 1], ["cuerpo", "e", 0.03, 0.0, 1], ["mano_d0", Vector3(20, 0, 0), 0.0, 4]] + Salon._par("oreja_*", Vector3(0, 0, 16), 0.3, 2)],
				"walk": [0.9, roe.call(8.0, 2) + _pasos(2, Vector3(26, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + [["cuerpo", Vector3(0, 8, 0), 0.0, 1], ["hombros", Vector3(0, -10, 0), 0.0, 1], ["delantal", Vector3(12, 0, 0), 0.0, 2]]],
				"run": [0.46, roe.call(14.0, 1) + _pasos(2, Vector3(42, 0, 0)) + Salon._canas(2, Vector3(-38, 0, 0)) + [["cuerpo", Vector3(9, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 1], ["delantal", Vector3(34, 0, 0), 0.0, 1], ["cola_0", Vector3(-16, 0, 0), 0.0, 1]]],
			}
		&"mosquito_barreno": # la manivela gira sola mientras elige dónde
			var zumba := func(a: float, veces: int) -> Array:
				return Salon._par("ala_*", Vector3(0, 0, a), 0.0, veces) + Salon._par("alita_*", Vector3(0, 0, -a), 0.0, veces) + [["manivela", Vector3(0, 100, 0), 0.0, 1], ["mecha", Vector3(0, 0, 100), 0.0, 1]] + _onda("abdomen_%d", 4, Vector3(5, 0, 0), 0.12)
			return {
				"idle": [1.4, zumba.call(34.0, 9) + [["cuerpo", "p", Vector3(0.08, 0.06, 0.06), 0.0, 1], ["cabeza", Vector3(0, 20, 8), 0.0, 1]] + Salon._fila("pata_*", 3, Vector3(8, 0, 0), 0.15)],
				"walk": [0.9, zumba.call(38.0, 7) + [["cuerpo", "p", Vector3(0.12, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(4, 0, 10), 0.25, 1]] + Salon._fila("pata_*", 3, Vector3(12, 0, 0), 0.15)],
				"run": [0.5, zumba.call(42.0, 5) + [["cuerpo", "p", Vector3(0.1, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(-12, 0, 12), 0.25, 1]] + Salon._fila("pata_*", 3, Vector3(24, 0, 0), 0.1)],
			}
		&"vecino_sin_pintar": # se mueve como le enseñaron los que miraba por la ventana: casi bien
			return {
				"idle": [4.0, [["torso", Vector3(2, 14, 0), 0.0, 1], ["cabeza", Vector3(0, -40, 14), 0.0, 1], ["brazo_d", Vector3(18, 0, 0), 0.0, 1], ["antebrazo_d", Vector3(26, 0, 0), 0.1, 1], ["pincel", Vector3(16, 0, 0), 0.0, 3], ["tacho", Vector3(10, 0, 0), 0.0, 2], ["gota", "e", 0.7, 0.0, 1]]],
				"walk": [1.5, [["pata_i0", Vector3(24, 0, 0), 0.0, 1], ["pata_d0", Vector3(24, 0, 0), 0.5, 1], ["cana_i0", Vector3(-30, 0, 0), 0.25, 1], ["cana_d0", Vector3(-30, 0, 0), 0.75, 1], ["torso", Vector3(0, -12, 0), 0.0, 1], ["cabeza", Vector3(0, 12, 0), 0.0, 1], ["brazo_i", Vector3(20, 0, 0), 0.0, 1], ["brazo_d", Vector3(20, 0, 0), 0.0, 1], ["tacho", Vector3(18, 0, 0), 0.2, 1]]],
				"run": [0.7, [["pata_i0", Vector3(44, 0, 0), 0.0, 1], ["pata_d0", Vector3(44, 0, 0), 0.5, 1], ["cana_i0", Vector3(-52, 0, 0), 0.25, 1], ["cana_d0", Vector3(-52, 0, 0), 0.75, 1], ["torso", Vector3(-12, -20, 0), 0.0, 1], ["cabeza", Vector3(0, 0, 24), 0.0, 1], ["brazo_i", Vector3(44, 0, 0), 0.5, 1], ["brazo_d", Vector3(44, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"martin_plomada": # el cuerpo se mueve y la plomada no: siempre cuelga derecha
			var vuela := func(a: float, veces: int) -> Array:
				return Salon._par("ala_*", Vector3(0, 0, a), 0.0, veces) + Salon._par("mano_*", Vector3(0, 0, a * 0.8), 0.15, veces) + [["cola_0", Vector3(8, 0, 0), 0.0, veces], ["cola_2", Vector3(8, 0, 0), 0.0, veces], ["hilo_0", Vector3(0, 16, 0), 0.0, 1], ["hilo_1", Vector3(0, 22, 0), 0.2, 1], ["carretel", Vector3(100, 0, 0), 0.0, 1]]
			return {
				"idle": [1.8, vuela.call(38.0, 4) + [["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 1], ["cabeza", Vector3(-14, 18, 0), 0.0, 1], ["mandibula", Vector3(-10, 0, 0), 0.0, 2]]],
				"walk": [0.9, vuela.call(42.0, 2) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(6, 0, 0), 0.0, 1]]],
				"run": [0.5, vuela.call(50.0, 1) + [["cuerpo", "p", Vector3(0.05, 0.12, 0), 0.0, 1], ["cuerpo", Vector3(-8, 0, 12), 0.0, 1], ["copete_0", Vector3(20, 0, 0), 0.0, 2], ["copete_1", Vector3(20, 0, 0), 0.1, 2]]],
			}
		&"tortuga_tocon": # un paso, y el hacha tiembla; otro paso, y vuelve a temblar
			return {
				"idle": [4.4, [["cuello", "p", Vector3(0, 0, 0.09), 0.0, 1], ["cabeza", Vector3(6, 24, 0), 0.0, 1], ["mandibula", Vector3(-10, 0, 0), 0.0, 2], ["hacha", Vector3(2, 0, 2), 0.0, 6], ["brote", Vector3(8, 0, 8), 0.0, 1]]],
				"walk": [2.0, _pasos(2, Vector3(20, 10, 0)) + [["cuerpo", Vector3(2, 0, 5), 0.0, 1], ["hacha", Vector3(4, 0, 4), 0.1, 6], ["cuello", Vector3(6, 0, 0), 0.0, 2], ["brote", Vector3(12, 0, 12), 0.0, 2], ["cola", Vector3(0, 20, 0), 0.0, 1]]],
				"run": [1.0, _pasos(2, Vector3(32, 16, 0)) + [["cuerpo", Vector3(4, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["hacha", Vector3(7, 0, 7), 0.1, 5], ["cuello", Vector3(-10, 0, 0), 0.0, 2], ["mandibula", Vector3(-18, 0, 0), 0.0, 1]]],
			}
		&"anguila_viruta": # se enrosca y se desenrosca: avanza lo que se estira
			var rosca := func(a: float, vuelta: float, t: float) -> Array:
				return _onda("aro_%d", 7, Vector3(0, a, vuelta), t) + [["rizo", Vector3(20, 0, 0), 0.6, 2]]
			return {
				"idle": [3.2, rosca.call(6.0, 14.0, 0.12) + [["cuello", Vector3(8, 16, 0), 0.0, 1], ["mandibula", Vector3(-8, 0, 0), 0.0, 3]] + Salon._par("aleta_*", Vector3(0, 0, 14), 0.0, 2)],
				"walk": [1.2, rosca.call(17.0, 22.0, 0.15) + [["cuerpo", Vector3(0, 12, 0), 0.75, 1], ["cuello", Vector3(0, -18, 0), 0.75, 1], ["cuerpo", "p", Vector3(0.05, 0, 0), 0.0, 1]]],
				"run": [0.6, rosca.call(25.0, 40.0, 0.17) + [["cuerpo", Vector3(0, 18, 0), 0.75, 1], ["cuello", Vector3(-10, -24, 0), 0.75, 1], ["mandibula", Vector3(-20, 0, 0), 0.0, 1]] + Salon._par("aleta_*", Vector3(0, 0, 30), 0.0, 2)],
			}
		&"trofeo_ofendido": # las botas llegan primero; el marco se hamaca como si todavía colgara del clavo
			return {
				"idle": [3.6, [["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["gancho", Vector3(0, 0, 20), 0.1, 1], ["cabeza", Vector3(5, 26, 0), 0.0, 1], ["mandibula", Vector3(0, 8, 0), 0.0, 4], ["sombrero", Vector3(0, 0, 8), 0.2, 1]] + Salon._par("oreja_*", Vector3(18, 0, 10), 0.0, 2, 0.4)],
				"walk": [1.2, _pasos(1, Vector3(30, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + [["cuerpo", Vector3(0, 0, 11), 0.0, 1], ["cuello", Vector3(8, 0, 0), 0.0, 2], ["sombrero", Vector3(0, 0, 14), 0.1, 1]]],
				"run": [0.6, _pasos(1, Vector3(48, 0, 0)) + Salon._canas(1, Vector3(-46, 0, 0)) + [["cuerpo", Vector3(-10, 0, 9), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["cuello", Vector3(-22, 0, 0), 0.0, 1], ["mandibula", Vector3(-14, 0, 0), 0.0, 1]]],
			}
		&"cangrejo_cepillo": # se hamaca a favor de la veta y la viruta le va creciendo
			var gira := func(a: float, veces: int) -> Array:
				return Salon._par("tornillo_*", Vector3(0, 0, a), 0.0, veces) + [["viruta_0", Vector3(14, 0, 0), 0.0, 1], ["viruta_1", Vector3(20, 0, 0), 0.2, 1], ["hierro", "p", Vector3(0, 0.02, 0), 0.0, 2]]
			return {
				"idle": [2.8, gira.call(100.0, 1) + Salon._par("pinza_*", Vector3(0, 14, 0), 0.0, 1, 0.5) + Salon._par("tallo_*", Vector3(10, 0, 10), 0.0, 1, 0.4) + [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 1]]],
				"walk": [0.8, gira.call(60.0, 1) + _pasos(3, Vector3(0, 8, 14)) + Salon._canas(3, Vector3(0, 0, 12)) + [["cuerpo", "p", Vector3(0.07, 0.03, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 4), 0.0, 1]] + Salon._par("brazo_*", Vector3(0, 10, 0), 0.0, 1, 0.5)],
				"run": [0.42, gira.call(100.0, 1) + _pasos(3, Vector3(0, 14, 20)) + Salon._canas(3, Vector3(0, 0, 18)) + [["cuerpo", "p", Vector3(0.12, 0.06, 0), 0.0, 1], ["cuerpo", Vector3(0, 6, 7), 0.0, 1]] + Salon._par("brazo_*", Vector3(0, 0, 26), 0.0, 1)],
			}
		&"carpincho_tablon": # camina como si flotara, y el patito cabecea atrás
			var viaja := func(a: float, veces: int) -> Array:
				return [["pato", Vector3(a * 0.6, 0, a), 0.15, veces], ["pato_cuello", Vector3(-a, 0, 0), 0.3, veces], ["pato_cabeza", Vector3(0, a * 3.0, 0), 0.0, 1]]
			return {
				"idle": [5.0, viaja.call(5.0, 1) + [["cabeza", Vector3(3, 8, 0), 0.0, 1], ["mandibula", Vector3(0, 7, 0), 0.0, 5], ["cuerpo", "e", 0.02, 0.0, 1]] + Salon._par("oreja_*", Vector3(20, 0, 14), 0.2, 3, 0.3) + Salon._par("parpado_*", Vector3(0, 0, 16), 0.0, 1)],
				"walk": [1.5, viaja.call(9.0, 1) + _pasos(2, Vector3(22, 0, 0)) + Salon._canas(2, Vector3(-18, 0, 0)) + [["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["cuello", Vector3(5, 0, 0), 0.0, 2]]],
				"run": [0.62, viaja.call(18.0, 1) + _pasos(2, Vector3(38, 0, 0)) + Salon._canas(2, Vector3(-32, 0, 0)) + [["cuerpo", Vector3(6, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.25, 1], ["cuello", Vector3(-9, 0, 0), 0.0, 1]] + Salon._par("oreja_*", Vector3(-30, 0, 0), 0.0, 1)],
			}
	return {}


static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "cuerpo"
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"pato_senuelo": # revolea el plomo de la soga por abajo de la panza, ida y vuelta
			o["attack_a"] = [1.75, [[0.0, {}], [0.28, {"cuerpo": Vector3(0, 40, 14), "cuello": Vector3(0, -30, 0), "cuerda_0": Vector3(40, 0, 60), "cuerda_1": Vector3(30, 0, 40), "cola": Vector3(0, 20, 0)}], [0.5, {"cuerpo": Vector3(-6, 50, -10), "cuerda_0": Vector3(-60, 0, 70), "cuerda_1": Vector3(-20, 0, 60), "cuerda_2": Vector3(0, 0, 40), "pata_d0": Vector3(20, 0, 0)}], [0.78, Salon._am({"cuerpo": Vector3(-6, -60, 10), "cuerda_0": Vector3(-60, 0, -70), "cuerda_1": Vector3(-20, 0, -60), "cuerda_2": Vector3(0, 0, -40), "ala_*": Vector3(0, 0, 24)})], [0.95, {"cuerpo": Vector3(-10, -66, 12), "p:cuerpo": Vector3(0, 0.04, -0.1), "cuerda_0": Vector3(-70, 0, -70), "cuerda_1": Vector3(0, 0, -50)}], [1.28, Salon._am({"cuerpo": Vector3(-10, 60, -14), "p:cuerpo": Vector3(0, 0.04, -0.2), "cuerda_0": Vector3(-70, 0, 70), "cuerda_1": Vector3(-10, 0, 70), "cuerda_2": Vector3(0, 0, 60), "ala_*": Vector3(0, 0, 40), "mandibula": Vector3(-24, 0, 0)})], [1.75, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.4, Salon._am({"cuello": Vector3(16, 0, 0), "cabeza": Vector3(0, 60, 0), "ala_*": Vector3(0, 0, 20)})], [0.75, Salon._am({"cuello": Vector3(16, 0, 0), "cabeza": Vector3(0, -60, 0), "ala_*": Vector3(0, 0, 20)})], [1.0, Salon._am({"cuello": Vector3(30, 0, 0), "cabeza": Vector3(-20, 0, 0), "mandibula": Vector3(-34, 0, 0), "ala_*": Vector3(0, 0, 70), "p:cuerpo": Vector3(0, 0.08, 0)})], [1.35, Salon._am({"cuello": Vector3(10, 0, 0), "mandibula": Vector3(-4, 0, 0), "ala_*": Vector3(0, 0, 30)})], [1.7, Salon._am({"cuello": Vector3(24, 0, 0), "mandibula": Vector3(-34, 0, 0), "ala_*": Vector3(0, 0, 60)})], [2.1, {"cuello": Vector3(4, 0, 0), "mandibula": Vector3(-4, 0, 0), "cabeza": Vector3(0, 30, 0)}], [2.7, {"cuello": Vector3(20, 0, 0), "mandibula": Vector3(-30, 0, 0), "cola": Vector3(0, 0, 30), "cabeza": Vector3(0, -30, 0)}], [3.6, {}]]]
		&"ganso_trapo": # el cuello se destraba duela por duela y vuelve de un tirón con lo que agarró
			o["attack_a"] = [1.8, [[0.0, {}], [0.3, Salon._am({"cuello_0": Vector3(34, 0, 0), "cuello_1": Vector3(30, 0, 0), "cuello_2": Vector3(-20, 0, 0), "cuello_3": Vector3(-30, 0, 0), "cuerpo": Vector3(8, 0, 0), "pata_*0": Vector3(-8, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-10, 0, 0), "pata_*0": Vector3(10, 0, 0), "cuello_0": Vector3(-40, 0, 0), "cuello_1": Vector3(26, 0, 0), "cuello_2": Vector3(-10, 0, 0)})], [0.62, Salon._am({"cuerpo": Vector3(-16, 0, 0), "pata_*0": Vector3(16, 0, 0), "cuello_0": Vector3(-52, 0, 0), "cuello_1": Vector3(-14, 0, 0), "cuello_2": Vector3(-6, 0, 0), "mandibula": Vector3(-20, 0, 0)})], [0.75, Salon._am({"cuerpo": Vector3(-18, 0, 0), "pata_*0": Vector3(18, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25), "cuello_0": Vector3(-56, 0, 0), "cuello_1": Vector3(-10, 0, 0), "cuello_2": Vector3(4, 0, 0), "cabeza": Vector3(36, 0, 0), "mandibula": Vector3(-34, 0, 0), "ala_*": Vector3(0, 0, 20)})], [1.12, Salon._am({"cuerpo": Vector3(12, 0, 0), "pata_*0": Vector3(-12, 0, 0), "cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(20, 0, 0), "cuello_2": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, 0), "ala_*": Vector3(0, 0, 46)})], [1.8, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.45, Salon._am({"e:cuerpo": Vector3(1.12, 1.12, 1), "cuello_0": Vector3(20, 0, 0), "manga_0": Vector3(16, 0, 0), "ala_*": Vector3(0, 0, 30)})], [1.0, Salon._am({"e:cuerpo": Vector3(1.28, 1.28, 1.05), "cuello_0": Vector3(-20, 0, 0), "cabeza": Vector3(14, 0, 0), "mandibula": Vector3(-40, 0, 0), "ala_*": Vector3(0, 0, 80), "manga_0": Vector3(-20, 0, 0), "manga_1": Vector3(-24, 0, 0)})], [1.5, Salon._am({"e:cuerpo": Vector3(0.86, 0.86, 1.12), "cuello_0": Vector3(-34, 0, 0), "ala_*": Vector3(0, 0, 60), "manga_0": Vector3(20, 0, 0), "manga_1": Vector3(34, 0, 0), "fleco_0": Vector3(40, 0, 0), "fleco_1": Vector3(40, 0, 0), "fleco_2": Vector3(40, 0, 0)})], [2.4, Salon._am({"e:cuerpo": Vector3(0.9, 0.9, 1.08), "p:cuerpo": Vector3(0, 0.05, 0.12), "cuello_0": Vector3(-28, 0, 0), "cuello_1": Vector3(0, 16, 0), "ala_*": Vector3(0, 0, 72), "manga_0": Vector3(24, 0, 0), "manga_1": Vector3(30, 0, 0), "fleco_0": Vector3(50, 0, 0), "fleco_1": Vector3(44, 0, 0), "fleco_2": Vector3(50, 0, 0)})], [2.9, Salon._am({"cuello_0": Vector3(10, 0, 0), "ala_*": Vector3(0, 0, 16), "manga_0": Vector3(-10, 0, 0)})], [3.6, {}]]]
		&"garza_plana": # entra de canto y, ya adentro, se da vuelta de plano como una puerta
			o["attack_a"] = [1.7, [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(10, 0, 0), "pata_*0": Vector3(-10, 0, 0), "cuello_0": Vector3(30, 0, 0), "cuello_1": Vector3(-40, 0, 0), "cuello_2": Vector3(20, 0, 0), "ala_*": Vector3(0, 0, 10)})], [0.5, Salon._am({"cuerpo": Vector3(-16, 0, 0), "pata_*0": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "cuello_0": Vector3(-50, 0, 0), "cuello_1": Vector3(10, 0, 0), "cuello_2": Vector3(6, 0, 0), "cabeza": Vector3(30, 0, 0), "ala_*": Vector3(0, 0, -10)})], [0.8, Salon._am({"cuerpo": Vector3(-6, 0, 0), "pata_*0": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "cuello_0": Vector3(-20, 0, 0), "ala_*": Vector3(0, 0, -10)})], [1.0, Salon._am({"cuerpo": Vector3(-4, 88, 0), "p:cuerpo": Vector3(0, 0.04, -0.5), "ala_*": Vector3(0, 0, 60), "cuello_0": Vector3(-10, 0, 0), "cabeza": Vector3(0, -60, 0), "cola": Vector3(0, 20, 0)})], [1.7, {}]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.45, Salon._am({"cuerpo": Vector3(0, 86, 0), "ala_*": Vector3(0, 0, 30), "cuello_0": Vector3(10, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(0, 90, 0), "ala_*": Vector3(0, 0, 70), "cuello_0": Vector3(20, 0, 0), "cuello_1": Vector3(-10, 0, 0), "copete": Vector3(20, 0, 0)})], [1.4, Salon._am({"cuerpo": Vector3(0, 4, 0), "ala_*": Vector3(0, 0, -20)})], [1.5, Salon._am({"cuerpo": Vector3(-12, 0, 0), "pata_*0": Vector3(12, 0, 0), "cuello_0": Vector3(-40, 0, 0), "cabeza": Vector3(24, 0, 0), "ala_*": Vector3(0, 0, -24)})], [1.85, Salon._am({"cuerpo": Vector3(-12, -14, 0), "pata_*0": Vector3(12, 0, 0), "cuello_0": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 10)})], [2.2, Salon._am({"cuerpo": Vector3(-12, 14, 0), "pata_*0": Vector3(12, 0, 0), "cuello_0": Vector3(-46, 0, 0), "cabeza": Vector3(28, 0, 0), "ala_*": Vector3(0, 0, -24)})], [2.55, Salon._am({"cuerpo": Vector3(-8, -14, 0), "pata_*0": Vector3(8, 0, 0), "cuello_0": Vector3(-44, 0, 0), "cabeza": Vector3(28, 0, 0), "ala_*": Vector3(0, 0, 20)})], [3.0, {"cuerpo": Vector3(0, 40, 0), "cuello_0": Vector3(10, 0, 0)}], [3.7, {}]]]
		&"perro_cobrador": # sacude la presa tres veces y la suelta de un cabezazo
			o["attack_a"] = [1.85, [[0.0, {}], [0.3, Salon._am({"p:cuerpo": Vector3(0, -0.03, 0.2), "cuello": Vector3(-20, 0, 0), "pecho": Vector3(-10, 0, 0), "cola_0": Vector3(0, 30, 0), "pata_*0": Vector3(16, 0, 0)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0, -0.35), "cuello": Vector3(-20, 44, 0), "cabeza": Vector3(0, 20, 20), "presa_cuello": Vector3(0, 50, 0), "oreja_*": Vector3(0, 0, 30)})], [0.68, Salon._am({"p:cuerpo": Vector3(0, 0, -0.35), "cuello": Vector3(-20, -44, 0), "cabeza": Vector3(0, -20, -20), "presa_cuello": Vector3(0, -50, 0), "oreja_*": Vector3(0, 0, -10)})], [0.86, Salon._am({"p:cuerpo": Vector3(0, 0, -0.35), "cuello": Vector3(-20, 44, 0), "cabeza": Vector3(0, 20, 20), "presa_cuello": Vector3(0, 50, 0), "oreja_*": Vector3(0, 0, 30)})], [1.12, {"p:cuerpo": Vector3(0, 0.02, -0.2), "cuello": Vector3(-40, 0, 0), "cabeza": Vector3(-20, 0, 0), "presa_cuello": Vector3(-30, 0, 0)}], [1.35, Salon._am({"p:cuerpo": Vector3(0, 0.06, -0.4), "cuerpo": Vector3(10, 0, 0), "cuello": Vector3(44, 0, 0), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(-40, 0, 0), "presa_cuello": Vector3(40, 0, 0), "pata_*0": Vector3(30, 0, 0), "cana_*0": Vector3(-40, 0, 0)})], [1.85, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.4, {"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(0, 40, 0), "cola_0": Vector3(0, 40, 0)}], [0.7, {"cuello": Vector3(20, 0, 0), "cabeza": Vector3(0, -30, 0), "cola_0": Vector3(0, -40, 0)}], [1.0, Salon._am({"cuello": Vector3(30, 0, 0), "mandibula": Vector3(-24, 0, 0), "pecho": Vector3(8, 0, 0), "cola_0": Vector3(30, 0, 0), "oreja_*": Vector3(0, 0, 30)})], [1.45, {"p:cuerpo": Vector3(0, 0, -0.2), "cuerpo": Vector3(-6, 24, 0), "cuello": Vector3(-10, 0, 0), "pata_i0": Vector3(40, 0, 0), "pata_d0": Vector3(-30, 0, 0), "pata_i1": Vector3(-30, 0, 0), "pata_d1": Vector3(40, 0, 0)}], [1.95, Salon._am({"p:cuerpo": Vector3(0, 0.06, -0.2), "cuerpo": Vector3(4, -24, 0), "pata_i0": Vector3(-30, 0, 0), "pata_d0": Vector3(40, 0, 0), "pata_i1": Vector3(40, 0, 0), "pata_d1": Vector3(-30, 0, 0), "oreja_*": Vector3(0, 0, 40)})], [2.5, {"p:cuerpo": Vector3(0, 0.02, -0.1), "cuerpo": Vector3(0, 20, 0), "pata_i0": Vector3(36, 0, 0), "pata_d0": Vector3(-30, 0, 0), "pata_i1": Vector3(-30, 0, 0), "pata_d1": Vector3(36, 0, 0)}], [2.95, {"cuello": Vector3(-34, 0, 0), "cabeza": Vector3(16, 0, 0), "presa_cuello": Vector3(30, 0, 0), "cola_0": Vector3(0, 40, 0)}], [3.2, {"cuello": Vector3(-10, 0, 0), "cola_0": Vector3(0, -40, 0)}], [3.6, {}]]]
		&"escopeta_zancuda": # deja caer el caño y, con el rebote, revolea la culata por los dos lados
			o["attack_a"] = [1.8, [[0.0, {}], [0.3, {"cano": Vector3(34, 0, 0), "percutor": Vector3(30, 0, 0), "culata": Vector3(-20, 0, 0), "cuerpo": Vector3(4, 0, 0)}], [0.5, {"cano": Vector3(-36, 0, 0), "percutor": Vector3(-20, 0, 0), "culata": Vector3(14, 0, 0), "cuerpo": Vector3(-6, 0, 0), "correa_0": Vector3(40, 0, 0), "correa_1": Vector3(30, 0, 0)}], [0.82, {"cuerpo": Vector3(4, -60, 0), "cano": Vector3(-10, 0, 0), "culata": Vector3(30, 0, 0), "correa_0": Vector3(0, 0, 50)}], [1.05, {"cuerpo": Vector3(4, 50, 0), "cano": Vector3(-14, 0, 0), "culata": Vector3(-26, 0, 0), "correa_0": Vector3(0, 0, -60), "correa_1": Vector3(0, 0, -40)}], [1.25, {"cuerpo": Vector3(4, -50, 0), "cano": Vector3(-14, 0, 0), "culata": Vector3(-26, 0, 0), "correa_0": Vector3(0, 0, 60), "correa_1": Vector3(0, 0, 40)}], [1.8, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.4, {"cano": Vector3(10, 24, 0), "percutor": Vector3(20, 0, 0)}], [0.7, {"cano": Vector3(4, -20, 0), "percutor": Vector3(34, 0, 0), "gatillo": Vector3(10, 0, 0)}], [1.0, {"cano": Vector3(0, 0, 0), "percutor": Vector3(50, 0, 0), "e:chispa": Vector3(2.4, 2.4, 2.4), "culata": Vector3(-6, 0, 0)}], [1.5, {"cano": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.03, 0.25), "percutor": Vector3(-20, 0, 0), "gatillo": Vector3(-24, 0, 0), "e:chispa": Vector3(4, 4, 4), "culata": Vector3(-24, 0, 0), "correa_0": Vector3(-50, 0, 0)}], [1.75, {"cano": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.1), "percutor": Vector3(20, 0, 0), "correa_0": Vector3(20, 0, 0)}], [2.0, {"cano": Vector3(20, 12, 0), "p:cuerpo": Vector3(0, 0.02, 0.18), "percutor": Vector3(-20, 0, 0), "e:chispa": Vector3(3, 3, 3), "correa_0": Vector3(-30, 0, 0)}], [2.4, {"cano": Vector3(16, -12, 0), "percutor": Vector3(-20, 0, 0), "e:chispa": Vector3(3, 3, 3)}], [3.4, {}]]]
		&"bote_emboscado": # cuatro remazos cruzados, uno por remo, y la tapa que se golpea en cada uno
			o["attack_a"] = [1.85, [[0.0, {}], [0.3, Salon._am({"tapa": Vector3(16, 0, 0), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40), "p:cuerpo": Vector3(0, 0.08, 0)})], [0.5, {"cuerpo": Vector3(0, -14, -6), "tapa": Vector3(4, 0, 0), "pata_i0": Vector3(60, 0, 10)}], [0.7, {"cuerpo": Vector3(0, -10, 8), "tapa": Vector3(14, 0, 0), "pata_i0": Vector3(0, 0, 0), "pata_d1": Vector3(-60, 0, 10)}], [0.9, {"cuerpo": Vector3(0, 14, 6), "tapa": Vector3(4, 0, 0), "pata_d1": Vector3(0, 0, 0), "pata_d0": Vector3(60, 0, 10)}], [1.1, {"cuerpo": Vector3(0, 10, -8), "tapa": Vector3(14, 0, 0), "pata_d0": Vector3(0, 0, 0), "pata_i1": Vector3(-60, 0, 10)}], [1.4, {"p:cuerpo": Vector3(0, 0.02, 0.05), "tapa": Vector3(8, 0, 0), "red": Vector3(14, 0, 0)}], [1.85, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.5, {"p:cuerpo": Vector3(0, -0.02, 0), "tapa": Vector3(-2, 0, 0), "junco_0": Vector3(-10, 0, 0), "junco_1": Vector3(-10, 0, 0), "junco_2": Vector3(-10, 0, 0)}], [1.0, Salon._am({"tapa": Vector3(52, 0, 0), "e:ojo_*": Vector3(1.5, 1.5, 1.5), "oscuro": Vector3(-10, 0, 0), "junco_0": Vector3(30, 0, 0), "junco_1": Vector3(20, 0, 0), "junco_2": Vector3(30, 0, 0)})], [1.4, Salon._am({"tapa": Vector3(46, 0, 0), "e:ojo_*": Vector3(1.2, 1.2, 1.2), "pata_*0": Vector3(30, 0, 20), "pata_*1": Vector3(-30, 0, 20)})], [1.55, Salon._am({"tapa": Vector3(20, 0, 0), "pata_*0": Vector3(-44, 0, -6), "pata_*1": Vector3(44, 0, -6), "cuerpo": Vector3(0, 16, 0)})], [2.1, Salon._am({"tapa": Vector3(40, 0, 0), "e:ojo_*": Vector3(1.5, 1.5, 1.5), "pata_*0": Vector3(30, 0, 20), "pata_*1": Vector3(-30, 0, 20), "cuerpo": Vector3(0, -6, 0)})], [2.3, Salon._am({"tapa": Vector3(4, 0, 0), "pata_*0": Vector3(-44, 0, -6), "pata_*1": Vector3(44, 0, -6), "cuerpo": Vector3(0, -18, 0), "red": Vector3(20, 0, 0)})], [3.4, {}]]]
		&"reclamo_ronco": # tres graznidos seguidos: en cada uno se dobla más y abre más la bocina
			o["attack_a"] = [1.75, [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(20, 0, 0), "e:bocina": Vector3(0.8, 0.8, 1.1), "fuelle_*": Vector3(20, 0, 0), "pata_*0": Vector3(-6, 0, 0), "lengueta": Vector3(20, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-14, 0, 0), "e:bocina": Vector3(1, 1, 1.4), "fuelle_*": Vector3(-16, 0, 0), "lengueta": Vector3(-20, 0, 0), "chico_*": Vector3(0, 0, 30)})], [0.63, Salon._am({"cuerpo": Vector3(4, 0, 0), "e:bocina": Vector3(0.9, 0.9, 0.9), "fuelle_*": Vector3(14, 0, 0), "lengueta": Vector3(14, 0, 0)})], [0.78, Salon._am({"cuerpo": Vector3(-24, 0, 0), "pata_*0": Vector3(12, 0, 0), "e:bocina": Vector3(1.25, 1.25, 1.2), "fuelle_*": Vector3(-20, 0, 0), "lengueta": Vector3(-24, 0, 0), "chico_*": Vector3(0, 0, 50)})], [0.92, Salon._am({"cuerpo": Vector3(2, 0, 0), "e:bocina": Vector3(0.95, 0.95, 0.95), "fuelle_*": Vector3(16, 0, 0), "lengueta": Vector3(14, 0, 0)})], [1.06, Salon._am({"cuerpo": Vector3(-34, 0, 0), "pata_*0": Vector3(20, 0, 0), "e:bocina": Vector3(1.6, 1.6, 1), "fuelle_*": Vector3(-24, 0, 0), "lengueta": Vector3(-30, 0, 0), "chico_*": Vector3(0, 0, 70), "parpado_*": Vector3(0, 0, -14)})], [1.75, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.4, Salon._am({"cuerpo": Vector3(14, 0, 0), "fuelle_*": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0), "parpado_*": Vector3(0, 0, 10)})], [1.0, Salon._am({"cuerpo": Vector3(34, 0, 0), "e:bocina": Vector3(1.4, 1.4, 1.4), "fuelle_*": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0), "chico_*": Vector3(0, 0, 60), "lengueta": Vector3(-20, 0, 0)})], [1.4, {"cuerpo": Vector3(24, -40, 0), "e:bocina": Vector3(1, 1, 1), "lengueta": Vector3(16, 0, 0), "cordon_0": Vector3(20, 0, 0)}], [1.55, {"cuerpo": Vector3(30, -60, 0), "e:bocina": Vector3(1.5, 1.5, 1.5), "lengueta": Vector3(-24, 0, 0)}], [2.0, {"cuerpo": Vector3(30, 60, 0), "e:bocina": Vector3(1.5, 1.5, 1.5), "lengueta": Vector3(-24, 0, 0), "cordon_0": Vector3(0, 0, 30)}], [2.45, {"cuerpo": Vector3(36, 0, 0), "e:bocina": Vector3(1.7, 1.7, 1.7), "lengueta": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.15, 0)}], [2.9, Salon._am({"cuerpo": Vector3(-6, 0, 0), "e:bocina": Vector3(0.8, 0.8, 0.8), "fuelle_*": Vector3(14, 0, 0)})], [3.6, {}]]]
		&"juncal_andante": # la hoz trae para adentro y los haces se cierran de golpe, como quien ata una gavilla
			o["attack_a"] = [1.75, [[0.0, {}], [0.3, {"cuerpo": Vector3(4, -30, 0), "brazo_d": Vector3(20, 0, -70), "antebrazo_d": Vector3(-20, 0, 0), "mano_d": Vector3(0, 0, -20), "cabeza": Vector3(0, 30, 0)}], [0.5, {"cuerpo": Vector3(-8, -10, 0), "brazo_d": Vector3(70, 0, -50), "antebrazo_d": Vector3(10, 0, 0), "hoz": Vector3(0, 0, 30)}], [0.68, {"cuerpo": Vector3(-12, 40, 0), "brazo_d": Vector3(64, 0, 40), "antebrazo_d": Vector3(-50, 0, 0), "hoz": Vector3(0, 0, -30), "cabeza": Vector3(0, -30, 0)}], [0.95, Salon._am({"cuerpo": Vector3(6, 0, 0), "brazo_*": Vector3(40, 0, -70), "antebrazo_*": Vector3(20, 0, 0), "sombrero": Vector3(10, 0, 0)})], [1.2, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0), "brazo_*": Vector3(80, 0, 24), "antebrazo_*": Vector3(40, 0, 0), "junco_*0": Vector3(0, 0, 16), "junco_*1": Vector3(0, 0, 16), "junco_*2": Vector3(0, 0, 16), "sombrero": Vector3(-14, 0, 0)})], [1.75, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.4, {"cuerpo": Vector3(0, 24, 0), "brazo_i": Vector3(60, 0, 10), "antebrazo_i": Vector3(30, 0, 0), "patito": Vector3(0, 40, 0)}], [1.0, Salon._am({"cuerpo": Vector3(-10, 30, 0), "brazo_i": Vector3(80, 0, -20), "antebrazo_i": Vector3(10, 0, 0), "cabeza": Vector3(0, 20, 0), "pata_i0": Vector3(16, 0, 0), "junco_*1": Vector3(-14, 0, 0)})], [1.5, {"cuerpo": Vector3(-6, -34, 0), "pata_i0": Vector3(-24, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_d0": Vector3(-30, 0, 0), "brazo_d": Vector3(30, 0, -20), "cabeza": Vector3(0, -20, 0)}], [1.74, Salon._am({"cuerpo": Vector3(-6, -20, 0), "pata_i0": Vector3(30, 0, 0), "pata_d0": Vector3(-24, 0, 0), "cana_i0": Vector3(-30, 0, 0), "junco_*0": Vector3(0, 0, 14)})], [1.98, Salon._am({"cuerpo": Vector3(-6, -6, 0), "pata_i0": Vector3(-24, 0, 0), "pata_d0": Vector3(30, 0, 0), "cana_d0": Vector3(-30, 0, 0), "junco_*0": Vector3(0, 0, -14)})], [2.22, Salon._am({"cuerpo": Vector3(-6, 8, 0), "pata_i0": Vector3(30, 0, 0), "pata_d0": Vector3(-24, 0, 0), "cana_i0": Vector3(-30, 0, 0), "junco_*0": Vector3(0, 0, 14)})], [2.46, {"cuerpo": Vector3(-10, 20, 0), "pata_i0": Vector3(-24, 0, 0), "pata_d0": Vector3(30, 0, 0), "brazo_d": Vector3(60, 0, 10)}], [2.9, {"cuerpo": Vector3(2, 0, 0), "cabeza": Vector3(10, 0, 0)}], [3.4, {}]]]
		&"rana_trompo": # baila sobre la púa: cada cuarto de vuelta cae un poco más allá
			o["attack_a"] = [1.9, [[0.0, {}], [0.25, Salon._am({"p:trompo": Vector3(0, -0.04, 0.05), "trompo": Vector3(0, -40, 0), "pata_*1": Vector3(10, 0, 0), "papo": Vector3(10, 0, 0)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, 0.05, -0.2), "trompo": Vector3(0, 100, 10), "e:papo": Vector3(1.3, 1.3, 1.3), "pata_*0": Vector3(0, 0, 30), "pata_*1": Vector3(0, 0, 30)})], [0.8, Salon._am({"p:cuerpo": Vector3(-0.35, 0.12, -0.45), "trompo": Vector3(0, 240, -12), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40)})], [0.97, Salon._am({"p:cuerpo": Vector3(0, 0.05, -0.8), "trompo": Vector3(0, 380, 12), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40)})], [1.14, Salon._am({"p:cuerpo": Vector3(0.35, 0.12, -0.45), "trompo": Vector3(0, 520, -12), "pata_*0": Vector3(0, 0, 40), "pata_*1": Vector3(0, 0, 40)})], [1.31, {"p:cuerpo": Vector3(0, 0.02, -0.1), "trompo": Vector3(0, 660, 8), "e:papo": Vector3(1.4, 1.4, 1.4), "cordel_0": Vector3(0, 0, 60)}], [1.9, {"trompo": Vector3(0, 720, 0)}]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.5, {"trompo": Vector3(0, -120, 0), "e:papo": Vector3(1.5, 1.5, 1.5), "manija": Vector3(0, 90, 0), "p:cuerpo": Vector3(0, -0.03, 0)}], [1.0, Salon._am({"trompo": Vector3(0, 0, 0), "e:papo": Vector3(0.8, 0.8, 0.8), "p:cuerpo": Vector3(0, 0.14, 0), "pata_*0": Vector3(0, 0, 30), "manija": Vector3(0, 0, 0)})], [1.45, Salon._am({"trompo": Vector3(0, 140, 8), "pata_*0": Vector3(0, 0, 36), "pata_*1": Vector3(0, 0, 30), "cordel_0": Vector3(0, 0, 40)})], [1.9, Salon._am({"trompo": Vector3(0, 280, -8), "pata_*0": Vector3(0, 0, 36), "pata_*1": Vector3(0, 0, 30), "cordel_0": Vector3(0, 0, 60)})], [2.35, Salon._am({"trompo": Vector3(0, 420, 8), "pata_*0": Vector3(0, 0, 36), "pata_*1": Vector3(0, 0, 30), "cordel_0": Vector3(0, 0, 60)})], [2.9, Salon._am({"trompo": Vector3(0, 560, -12), "pata_*0": Vector3(0, 0, 20), "e:papo": Vector3(1.3, 1.3, 1.3)})], [3.3, {"trompo": Vector3(0, 690, 16)}], [3.7, {"trompo": Vector3(0, 720, 0)}]]]
		&"carpa_cuchara": # revolea la potera abierta y pega el tirón con todo el cuerpo
			o["attack_a"] = [1.7, [[0.0, {}], [0.3, {"cuerpo": Vector3(0, 30, 0), "cabeza": Vector3(0, -20, 0), "cola_0": Vector3(0, 30, 0), "cola_1": Vector3(0, 30, 0), "hilo_0": Vector3(-50, 0, 0)}], [0.5, {"cuerpo": Vector3(-10, -24, 0), "cabeza": Vector3(-6, 0, 0), "hilo_0": Vector3(70, 0, 0), "hilo_1": Vector3(20, 0, 0), "cola_0": Vector3(0, -34, 0), "cola_1": Vector3(0, -30, 0), "boca": Vector3(0, 0, 0), "e:boca": Vector3(1.4, 1.4, 1.4)}], [0.78, Salon._am({"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.1, 0.15), "hilo_0": Vector3(30, 0, 0), "hilo_1": Vector3(-40, 0, 0), "branquia_*": Vector3(0, 20, 0)})], [0.95, Salon._am({"cuerpo": Vector3(-14, 24, 0), "hilo_0": Vector3(76, 0, 0), "hilo_1": Vector3(10, 0, 0), "cola_0": Vector3(0, 34, 0), "cola_1": Vector3(0, 30, 0), "aleta_*": Vector3(0, 0, 30), "e:boca": Vector3(1.4, 1.4, 1.4)})], [1.7, {}]]]
			o["attack_b"] = [3.5, [[0.0, {}], [0.5, Salon._am({"cuerpo": Vector3(0, 0, 60), "aleta_*": Vector3(0, 0, 30), "cola_0": Vector3(0, 20, 0)})], [1.0, Salon._am({"cuerpo": Vector3(0, 0, 84), "p:cuerpo": Vector3(0, 0.12, 0), "e:boca": Vector3(1.3, 1.3, 1.3), "aleta_*": Vector3(0, 0, 50), "bigote_*": Vector3(0, 30, 0), "dorsal": Vector3(0, 0, 10)})], [1.5, {"cuerpo": Vector3(0, 0, 70), "hilo_0": Vector3(60, 0, 0), "cola_0": Vector3(0, 30, 0), "cola_1": Vector3(0, 20, 0)}], [1.95, {"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.35), "hilo_0": Vector3(-40, 0, 0), "hilo_1": Vector3(-30, 0, 0), "e:boca": Vector3(1.5, 1.5, 1.5), "cola_0": Vector3(0, -30, 0), "cola_1": Vector3(0, -30, 0)}], [2.3, {"cuerpo": Vector3(20, 20, 0), "p:cuerpo": Vector3(0, 0.08, 0.45), "hilo_0": Vector3(-50, 0, 0), "cola_0": Vector3(0, 40, 0), "cola_1": Vector3(0, 30, 0)}], [2.65, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, 0.1), "e:boca": Vector3(1.6, 1.6, 1.6), "cola_0": Vector3(0, -30, 0), "branquia_*": Vector3(0, 24, 0)})], [3.5, {}]]]
		&"nasa_hambrienta": # aspira por el embudo, cierra las varas y escupe lo que no le gustó
			o["attack_a"] = [1.85, [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(12, 0, 0), "embudo": Vector3(0, 0, 0), "e:embudo": Vector3(1.25, 1.25, 0.8), "tapa": Vector3(14, 0, 0), "pata_*0": Vector3(-10, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-8, 0, 0), "e:embudo": Vector3(1.4, 1.4, 1), "e:hondo": Vector3(1.4, 1.4, 1), "soga_0": Vector3(30, 0, 0), "boya": Vector3(20, 0, 0), "pata_*0": Vector3(8, 0, 0)})], [0.92, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, 0, -0.35), "e:embudo": Vector3(0.6, 0.6, 1.3), "pata_*0": Vector3(24, 0, 0), "pata_*1": Vector3(14, 0, 0), "diente_0": Vector3(20, 0, 0), "diente_1": Vector3(20, 0, 0), "diente_2": Vector3(20, 0, 0), "diente_3": Vector3(20, 0, 0)})], [1.3, {"cuerpo": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0.04, 0.1), "e:embudo": Vector3(1.35, 1.35, 0.9), "tapa": Vector3(-20, 0, 0), "soga_0": Vector3(-40, 0, 0), "soga_1": Vector3(-30, 0, 0)}], [1.85, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.5, {"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0), "e:embudo": Vector3(1.2, 1.2, 0.8), "tapa": Vector3(20, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(36, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0), "e:embudo": Vector3(1.5, 1.5, 1.1), "e:hondo": Vector3(1.4, 1.4, 1), "pata_*2": Vector3(-10, 0, 0), "soga_0": Vector3(30, 0, 0)})], [1.55, {"cuerpo": Vector3(30, 0, 14), "p:cuerpo": Vector3(0, 0.12, 0), "e:embudo": Vector3(1.3, 1.3, 1), "boya": Vector3(0, 0, 30)}], [1.95, {"cuerpo": Vector3(22, 0, -14), "p:cuerpo": Vector3(0, 0.1, 0), "e:embudo": Vector3(1.1, 1.1, 1), "boya": Vector3(0, 0, -30)}], [2.3, {"cuerpo": Vector3(14, 0, 14), "p:cuerpo": Vector3(0, 0.07, 0), "e:embudo": Vector3(0.9, 0.9, 1), "boya": Vector3(0, 0, 30)}], [2.7, Salon._am({"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15), "e:embudo": Vector3(0.55, 0.55, 1.2), "tapa": Vector3(-10, 0, 0), "pata_*0": Vector3(16, 0, 0)})], [3.6, {}]]]
		&"coipo_formon": # tac tac, tac tac, tac tac: avanza un paso por cada par de formones
			o["attack_a"] = [1.75, [[0.0, {}], [0.3, Salon._am({"cabeza": Vector3(26, 0, 0), "hombros": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.12), "mano_*0": Vector3(-20, 0, 0), "cola_0": Vector3(0, 20, 0)})], [0.5, Salon._am({"cabeza": Vector3(-30, 0, 0), "hombros": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.1), "formon_*": Vector3(-10, 0, 0), "cola_0": Vector3(0, -20, 0)})], [0.62, Salon._am({"cabeza": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.2), "formon_*": Vector3(10, 0, 0), "pata_i0": Vector3(20, 0, 0), "pata_d1": Vector3(20, 0, 0)})], [0.74, Salon._am({"cabeza": Vector3(-32, 0, 0), "hombros": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "formon_*": Vector3(-10, 0, 0), "cola_0": Vector3(0, 20, 0)})], [0.86, Salon._am({"cabeza": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.5), "formon_*": Vector3(10, 0, 0), "pata_d0": Vector3(20, 0, 0), "pata_i1": Vector3(20, 0, 0)})], [0.98, Salon._am({"cabeza": Vector3(-36, 0, 0), "hombros": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, 0, -0.65), "formon_*": Vector3(-14, 0, 0), "cola_0": Vector3(0, -24, 0), "delantal": Vector3(20, 0, 0)})], [1.3, Salon._am({"cabeza": Vector3(10, 0, 0), "bigote_*": Vector3(0, 20, 0), "p:cuerpo": Vector3(0, 0, -0.3)})], [1.75, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.4, Salon._am({"cabeza": Vector3(-20, 30, 0), "bigote_*": Vector3(0, 14, 0)})], [0.75, Salon._am({"cabeza": Vector3(-20, -30, 0), "bigote_*": Vector3(0, -14, 0)})], [1.0, Salon._am({"hombros": Vector3(20, 0, 0), "cabeza": Vector3(20, 0, 0), "pata_*0": Vector3(50, 0, 0), "cana_*0": Vector3(-60, 0, 0), "cola_0": Vector3(-14, 0, 0), "formon_*": Vector3(-12, 0, 0)})], [1.7, Salon._am({"hombros": Vector3(-12, 0, 0), "cabeza": Vector3(-30, 0, 0), "pata_*0": Vector3(-4, 0, 0), "formon_*": Vector3(12, 0, 0), "anca": Vector3(-4, 0, 0), "cola_0": Vector3(-30, 0, 0)})], [2.1, Salon._am({"hombros": Vector3(22, 0, 0), "cabeza": Vector3(20, 0, 0), "pata_*0": Vector3(50, 0, 0), "cana_*0": Vector3(-60, 0, 0), "formon_*": Vector3(-12, 0, 0)})], [2.65, Salon._am({"hombros": Vector3(-14, 0, 0), "cabeza": Vector3(-34, 0, 0), "pata_*0": Vector3(-4, 0, 0), "formon_*": Vector3(12, 0, 0), "cola_0": Vector3(-30, 0, 0), "delantal": Vector3(16, 0, 0)})], [3.1, {"cabeza": Vector3(0, 24, 0)}], [3.6, {}]]]
		&"mosquito_barreno": # apoya la mecha y le da a la manivela: cinco vueltas en el mismo agujero
			o["attack_a"] = [1.75, [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(24, 0, 0), "cabeza": Vector3(-20, 0, 0), "manivela": Vector3(0, 0, -60), "pata_*0": Vector3(20, 0, 0), "abdomen_0": Vector3(-14, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-22, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.25), "cabeza": Vector3(10, 0, 0), "manivela": Vector3(0, 0, 60), "mandril": Vector3(0, 0, 90), "pata_*0": Vector3(-30, 0, 0)})], [0.63, Salon._am({"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.12, -0.3), "cabeza": Vector3(10, 0, 0), "manivela": Vector3(0, 0, 180), "mandril": Vector3(0, 0, 220), "pata_*0": Vector3(-30, 0, 0)})], [0.76, Salon._am({"cuerpo": Vector3(-26, 0, 0), "p:cuerpo": Vector3(0, -0.14, -0.36), "cabeza": Vector3(10, 0, 0), "manivela": Vector3(0, 0, 300), "mandril": Vector3(0, 0, 350), "pata_*0": Vector3(-30, 0, 0)})], [0.89, Salon._am({"cuerpo": Vector3(-28, 0, 0), "p:cuerpo": Vector3(0, -0.16, -0.42), "cabeza": Vector3(10, 0, 0), "manivela": Vector3(0, 0, 420), "mandril": Vector3(0, 0, 480), "pata_*0": Vector3(-34, 0, 0)})], [1.02, Salon._am({"cuerpo": Vector3(-32, 0, 0), "p:cuerpo": Vector3(0, -0.18, -0.5), "cabeza": Vector3(12, 0, 0), "manivela": Vector3(0, 0, 540), "mandril": Vector3(0, 0, 610), "pata_*0": Vector3(-40, 0, 0), "abdomen_0": Vector3(20, 0, 0), "abdomen_1": Vector3(20, 0, 0)})], [1.4, {"cuerpo": Vector3(-8, 0, 0), "manivela": Vector3(0, 0, 630), "mandril": Vector3(0, 0, 665)}], [1.75, {"manivela": Vector3(0, 0, 720), "mandril": Vector3(0, 0, 720)}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.5, Salon._am({"cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "antena_*": Vector3(20, 0, 0), "abdomen_0": Vector3(-20, 0, 0), "abdomen_1": Vector3(-16, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0.4, 0), "mandril": Vector3(0, 0, 140), "ala_*": Vector3(0, 0, 30), "antena_*": Vector3(-20, 0, 0)})], [1.65, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0.3, -0.1, -0.4), "mandril": Vector3(0, 0, 280), "abdomen_0": Vector3(20, 0, 0)}], [1.85, {"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0.2, 0.3, 0), "mandril": Vector3(0, 0, 400)}], [2.0, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(-0.3, -0.1, -0.4), "mandril": Vector3(0, 0, 540), "abdomen_0": Vector3(20, 0, 0)}], [2.35, {"cuerpo": Vector3(-30, 0, 0), "p:cuerpo": Vector3(0.3, 0, -0.4), "mandril": Vector3(0, 0, 680), "abdomen_0": Vector3(10, 0, 0)}], [2.7, {"cuerpo": Vector3(-40, 0, 0), "p:cuerpo": Vector3(-0.2, -0.1, -0.4), "mandril": Vector3(0, 0, 820), "abdomen_0": Vector3(20, 0, 0)}], [3.05, {"cuerpo": Vector3(-44, 0, 0), "p:cuerpo": Vector3(0, -0.15, -0.5), "mandril": Vector3(0, 0, 960)}], [3.4, {"mandril": Vector3(0, 0, 1080)}]]]
		&"vecino_sin_pintar": # tacha: un trazo de cada lado y la gota que cae después
			hit = "cintura"
			o["attack_a"] = [1.75, [[0.0, {}], [0.3, {"torso": Vector3(6, -34, 0), "brazo_d": Vector3(120, 0, -40), "antebrazo_d": Vector3(20, 0, 0), "pincel": Vector3(-20, 0, 0), "cabeza": Vector3(0, 30, 0)}], [0.5, {"torso": Vector3(-16, 40, 0), "brazo_d": Vector3(50, 0, 40), "antebrazo_d": Vector3(10, 0, 0), "pincel": Vector3(20, 0, 0), "pata_d0": Vector3(20, 0, 0), "pata_i0": Vector3(-16, 0, 0)}], [0.64, {"torso": Vector3(-6, 50, 0), "brazo_d": Vector3(110, 0, 50), "antebrazo_d": Vector3(20, 0, 0)}], [0.78, {"torso": Vector3(-18, -36, 0), "brazo_d": Vector3(46, 0, -30), "antebrazo_d": Vector3(10, 0, 0), "pincel": Vector3(-10, 0, 0), "pata_i0": Vector3(20, 0, 0), "pata_d0": Vector3(-16, 0, 0)}], [1.15, {"torso": Vector3(-20, 0, 0), "brazo_d": Vector3(70, 0, 0), "antebrazo_d": Vector3(20, 0, 0), "pincel": Vector3(-40, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:gota": Vector3(2.2, 2.2, 2.2)}], [1.75, {}]]]
			o["attack_b"] = [3.5, [[0.0, {}], [0.4, {"torso": Vector3(4, 20, 0), "brazo_i": Vector3(60, 0, 0), "antebrazo_i": Vector3(40, 0, 0), "cabeza": Vector3(-24, 0, 0)}], [0.75, {"brazo_d": Vector3(70, 0, 0), "antebrazo_d": Vector3(30, 0, 0), "pincel": Vector3(20, 0, 0), "cabeza": Vector3(-20, 20, 0)}], [1.0, {"torso": Vector3(8, 0, 0), "brazo_d": Vector3(100, 0, 0), "antebrazo_d": Vector3(0, 0, 0), "pincel": Vector3(-10, 0, 0), "cabeza": Vector3(0, 0, 20), "tacho": Vector3(20, 0, 0)}], [1.55, {"torso": Vector3(-10, 30, 0), "brazo_d": Vector3(70, 0, 40), "antebrazo_d": Vector3(20, 0, 0), "pincel": Vector3(30, 0, 0), "tacho": Vector3(-20, 0, 0)}], [2.15, {"torso": Vector3(-10, -30, 0), "brazo_d": Vector3(70, 0, -40), "antebrazo_d": Vector3(20, 0, 0), "pincel": Vector3(-30, 0, 0), "tacho": Vector3(20, 0, 0)}], [2.75, {"torso": Vector3(-14, 30, 0), "brazo_d": Vector3(80, 0, 40), "antebrazo_d": Vector3(10, 0, 0), "pincel": Vector3(30, 0, 0), "e:gota": Vector3(2, 2, 2)}], [3.1, {"cabeza": Vector3(0, 0, -20)}], [3.5, {}]]]
		&"martin_plomada": # sube un poco, cierra las alas y baja derecho, con el plomo adelante
			o["attack_a"] = [1.6, [[0.0, {}], [0.35, Salon._am({"p:cuerpo": Vector3(0, 0.35, 0.1), "cuerpo": Vector3(20, 0, 0), "ala_*": Vector3(0, 0, 50), "cola_0": Vector3(-14, 0, 0), "carretel": Vector3(-90, 0, 0)})], [0.5, Salon._am({"p:cuerpo": Vector3(0, -0.36, -0.5), "cuerpo": Vector3(-74, 0, 0), "ala_*": Vector3(0, 0, -40), "mano_*": Vector3(0, 0, -30), "cabeza": Vector3(20, 0, 0), "plomada": Vector3(0, 0, 40), "cola_0": Vector3(10, 0, 0)})], [0.7, Salon._am({"p:cuerpo": Vector3(0, -0.38, -0.5), "cuerpo": Vector3(-70, 0, 0), "ala_*": Vector3(0, 0, -20), "cabeza": Vector3(20, 0, 0)})], [0.9, Salon._am({"p:cuerpo": Vector3(0, -0.1, -0.2), "cuerpo": Vector3(10, 0, 0), "ala_*": Vector3(0, 0, 60), "mano_*": Vector3(0, 0, 20), "copete_0": Vector3(-20, 0, 0), "copete_1": Vector3(-20, 0, 0), "cola_0": Vector3(-20, 0, 0)})], [1.6, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.45, Salon._am({"p:cuerpo": Vector3(0, 0.5, 0), "cuerpo": Vector3(20, 0, 0), "ala_*": Vector3(0, 0, 40), "carretel": Vector3(-140, 0, 0), "hilo_0": Vector3(20, 0, 0)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, 1.3, 0), "cuerpo": Vector3(-20, 0, 0), "ala_*": Vector3(0, 0, 60), "cabeza": Vector3(-40, 0, 0), "copete_0": Vector3(-20, 0, 0), "copete_1": Vector3(-14, 0, 0), "carretel": Vector3(-280, 0, 0)})], [1.35, Salon._am({"p:cuerpo": Vector3(0, 1.4, 0), "cuerpo": Vector3(-84, 0, 0), "ala_*": Vector3(0, 0, -40), "mano_*": Vector3(0, 0, -30), "carretel": Vector3(-280, 0, 0)})], [1.6, Salon._am({"p:cuerpo": Vector3(0, -0.1, -0.2), "cuerpo": Vector3(-88, 0, 0), "ala_*": Vector3(0, 0, -44), "mano_*": Vector3(0, 0, -30), "carretel": Vector3(-140, 0, 0)})], [2.15, Salon._am({"p:cuerpo": Vector3(0, -0.2, 0), "cuerpo": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 70), "mano_*": Vector3(0, 0, 20), "cola_0": Vector3(-20, 0, 0)})], [2.7, Salon._am({"p:cuerpo": Vector3(0, 0.1, 0), "cuerpo": Vector3(14, 0, 0), "ala_*": Vector3(0, 0, -20), "cabeza": Vector3(0, 40, 0)})], [3.4, {}]]]
		&"tortuga_tocon": # corcovea y el hacha clavada baja sola; después se acomoda y pisa
			o["attack_a"] = [1.85, [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.03, 0.1), "hacha": Vector3(26, 0, 0), "cuello": Vector3(16, 0, 0), "brote": Vector3(20, 0, 0), "pata_*0": Vector3(-10, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0.03, -0.15), "hacha": Vector3(-70, 0, 0), "cuello": Vector3(-10, 0, 0), "brote": Vector3(-30, 0, 0), "pata_*0": Vector3(12, 0, 0)})], [0.75, {"cuerpo": Vector3(-4, 0, 0), "hacha": Vector3(-40, 0, 0), "cuello": Vector3(0, 0, 0), "mandibula": Vector3(-14, 0, 0)}], [0.95, Salon._am({"p:cuerpo": Vector3(0, 0.16, 0), "hacha": Vector3(10, 0, 0), "pata_*0": Vector3(0, 0, 14), "pata_*1": Vector3(0, 0, 14), "cuello": Vector3(14, 0, 0), "brote": Vector3(0, 0, 20)})], [1.1, Salon._am({"p:cuerpo": Vector3(0, -0.05, 0), "hacha": Vector3(-10, 0, 0), "pata_*0": Vector3(0, 0, -6), "pata_*1": Vector3(0, 0, -6), "cuello": Vector3(-12, 0, 0), "mandibula": Vector3(-24, 0, 0), "brote": Vector3(0, 0, -26)})], [1.85, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.4, {"cuello": Vector3(20, 0, 0), "cabeza": Vector3(0, 30, 0), "hacha": Vector3(14, 0, 0)}], [1.0, Salon._am({"cuerpo": Vector3(8, 0, 0), "cuello": Vector3(24, 0, 0), "mandibula": Vector3(-30, 0, 0), "hacha": Vector3(40, 0, 0), "pata_*0": Vector3(24, 0, 0), "brote": Vector3(20, 0, 0)})], [1.4, Salon._am({"cuerpo": Vector3(-8, 0, 0), "hacha": Vector3(-30, 0, 0), "pata_*0": Vector3(-10, 0, 0), "cuello": Vector3(-14, 0, 0), "brote": Vector3(-20, 0, 0)})], [1.7, {"cuerpo": Vector3(-6, 0, 5), "hacha": Vector3(-26, 0, 0), "pata_i0": Vector3(-14, 0, 0), "pata_d0": Vector3(10, 0, 0), "cuello": Vector3(-10, 16, 0)}], [2.1, {"cuerpo": Vector3(-6, 0, -5), "hacha": Vector3(-26, 0, 0), "pata_d0": Vector3(-14, 0, 0), "pata_i0": Vector3(10, 0, 0), "cuello": Vector3(-10, -16, 0)}], [2.5, {"cuerpo": Vector3(-4, 0, 0), "hacha": Vector3(-10, 0, 0), "cuello": Vector3(6, 0, 0), "tocon": Vector3(0, 0, 4)}], [3.0, {"cuello": Vector3(10, 0, 0), "mandibula": Vector3(-20, 0, 0)}], [3.6, {}]]]
		&"anguila_viruta": # se enrosca sobre sí misma, aprieta, y se desenrosca de un saque
			o["attack_a"] = [1.8, [[0.0, {}], [0.3, {"aro_1": Vector3(0, -20, 0), "aro_2": Vector3(0, -20, 0), "aro_3": Vector3(0, -20, 0), "cuello": Vector3(16, 0, 0), "rizo": Vector3(20, 0, 0)}], [0.5, Salon._am({"cuerpo": Vector3(0, 60, 0), "aro_1": Vector3(0, 40, 0), "aro_2": Vector3(0, 40, 0), "aro_3": Vector3(0, 40, 0), "aro_4": Vector3(0, 40, 0), "cuello": Vector3(0, -40, 0), "aleta_*": Vector3(0, 0, 20)})], [0.85, Salon._am({"cuerpo": Vector3(0, 180, 0), "aro_1": Vector3(0, 54, 0), "aro_2": Vector3(0, 54, 0), "aro_3": Vector3(0, 54, 0), "aro_4": Vector3(0, 54, 0), "aro_5": Vector3(0, 40, 0), "cuello": Vector3(10, -50, 0), "mandibula": Vector3(-24, 0, 0), "aleta_*": Vector3(0, 0, 34)})], [1.05, {"cuerpo": Vector3(0, 250, 0), "p:cuerpo": Vector3(0, 0.08, 0), "aro_1": Vector3(0, 30, 0), "aro_2": Vector3(0, 30, 0), "aro_3": Vector3(0, 30, 0), "cuello": Vector3(20, 0, 0)}], [1.22, {"cuerpo": Vector3(0, 330, 0), "aro_1": Vector3(0, -10, 0), "aro_2": Vector3(0, -10, 0), "aro_3": Vector3(0, -10, 0), "rizo": Vector3(-8, 0, 0), "cuello": Vector3(6, 0, 0), "mandibula": Vector3(-34, 0, 0)}], [1.8, {"cuerpo": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [3.5, [[0.0, {}], [0.45, {"cuello": Vector3(24, 0, 0), "mandibula": Vector3(-20, 0, 0), "aro_1": Vector3(0, 20, 0), "aro_2": Vector3(0, -20, 0), "rizo": Vector3(20, 0, 0)}], [1.0, Salon._am({"cuello": Vector3(-6, 0, 0), "cabeza": Vector3(-6, 0, 0), "aleta_*": Vector3(0, 0, 50), "rizo": Vector3(-10, 0, 0)})], [1.45, {"cuello": Vector3(0, 34, 0), "aro_1": Vector3(0, -30, 0), "aro_2": Vector3(0, -30, 0), "aro_3": Vector3(0, 24, 0), "aro_4": Vector3(0, 24, 0), "aro_5": Vector3(0, -20, 0)}], [1.75, {"cuello": Vector3(0, -34, 0), "aro_1": Vector3(0, 30, 0), "aro_2": Vector3(0, 30, 0), "aro_3": Vector3(0, -24, 0), "aro_4": Vector3(0, -24, 0), "aro_5": Vector3(0, 20, 0)}], [2.05, {"cuello": Vector3(0, 34, 0), "aro_1": Vector3(0, -30, 0), "aro_2": Vector3(0, -30, 0), "aro_3": Vector3(0, 24, 0), "aro_4": Vector3(0, 24, 0), "aro_5": Vector3(0, -20, 0)}], [2.4, {"cuello": Vector3(0, -34, 0), "aro_1": Vector3(0, 30, 0), "aro_2": Vector3(0, 30, 0), "aro_3": Vector3(0, -24, 0), "aro_4": Vector3(0, -24, 0), "mandibula": Vector3(-30, 0, 0)}], [2.9, {"cuello": Vector3(16, 0, 0), "rizo": Vector3(30, 0, 0)}], [3.5, {}]]]
		&"trofeo_ofendido": # baja la cornamenta torcida, embiste y abre las puntas de un cabeceo
			o["attack_a"] = [1.6, [[0.0, {}], [0.3, {"cuello": Vector3(30, 0, 0), "cabeza": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, 0.15), "pata_d0": Vector3(20, 0, 0), "cana_d0": Vector3(-30, 0, 0), "gancho": Vector3(0, 0, 20)}], [0.5, {"cuello": Vector3(-46, 0, 0), "cabeza": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.02, -0.4), "pata_d0": Vector3(-14, 0, 0), "pata_i0": Vector3(16, 0, 0), "sombrero": Vector3(-10, 0, 0)}], [0.74, Salon._am({"cuello": Vector3(-30, 0, 24), "cabeza": Vector3(-24, 0, 0), "asta_i": Vector3(0, 0, 14), "asta_d": Vector3(0, 0, -14), "p:cuerpo": Vector3(0, 0, -0.55), "oreja_*": Vector3(0, 0, 20), "mandibula": Vector3(-24, 0, 0)})], [1.05, {"cuello": Vector3(10, 0, 0), "cabeza": Vector3(14, 0, 0), "sombrero": Vector3(20, 0, 0), "gancho": Vector3(0, 0, -20)}], [1.6, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.45, {"pata_i0": Vector3(30, 0, 0), "cana_i0": Vector3(-40, 0, 0), "cuello": Vector3(-10, 0, 0), "cabeza": Vector3(0, 20, 0)}], [1.0, Salon._am({"cuello": Vector3(20, 0, 0), "cabeza": Vector3(10, 0, 0), "mandibula": Vector3(-34, 0, 0), "oreja_*": Vector3(0, 0, 24), "p:cuerpo": Vector3(0, 0.04, 0), "gancho": Vector3(0, 0, 30)})], [1.55, {"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, 0), "pata_i0": Vector3(-20, 0, 0), "pata_d0": Vector3(26, 0, 0), "cana_d0": Vector3(-30, 0, 0)}], [1.9, {"cuello": Vector3(-24, 0, 0), "cabeza": Vector3(-10, 0, 8), "pata_i0": Vector3(26, 0, 0), "pata_d0": Vector3(-20, 0, 0), "cana_i0": Vector3(-30, 0, 0)}], [2.25, {"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, -8), "pata_i0": Vector3(-20, 0, 0), "pata_d0": Vector3(26, 0, 0), "cana_d0": Vector3(-30, 0, 0)}], [2.6, {"cuello": Vector3(-24, 0, 0), "cabeza": Vector3(-10, 0, 8), "pata_i0": Vector3(26, 0, 0), "pata_d0": Vector3(-20, 0, 0), "cana_i0": Vector3(-30, 0, 0)}], [2.95, {"cuello": Vector3(-40, 0, 0), "cabeza": Vector3(-20, 0, 0), "pata_d0": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "sombrero": Vector3(-14, 0, 0)}], [3.6, {}]]]
		&"cangrejo_cepillo": # arrima las dos prensas y da tres vueltas de tornillo
			o["attack_a"] = [1.8, [[0.0, {}], [0.3, Salon._am({"brazo_*": Vector3(0, -40, 0), "pinza_*": Vector3(0, -20, 0), "cuerpo": Vector3(6, 0, 0), "tallo_*": Vector3(-10, 0, 0)})], [0.5, Salon._am({"brazo_*": Vector3(0, -10, 0), "pinza_*": Vector3(0, 0, 0), "tornillo_*": Vector3(0, 0, 90), "tope_*": Vector3(0, 10, 0), "cuerpo": Vector3(-4, 0, 0)})], [0.8, Salon._am({"brazo_*": Vector3(0, 14, 0), "pinza_*": Vector3(0, 10, 0), "tornillo_*": Vector3(0, 0, 220), "tope_*": Vector3(0, 20, 0), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15)})], [1.1, Salon._am({"brazo_*": Vector3(0, 34, 0), "pinza_*": Vector3(0, 20, 0), "tornillo_*": Vector3(0, 0, 350), "tope_*": Vector3(0, 30, 0), "cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0.03, -0.25), "tallo_*": Vector3(-20, 0, 0)})], [1.8, Salon._am({"tornillo_*": Vector3(0, 0, 360)})]]]
			o["attack_b"] = [3.7, [[0.0, {}], [0.45, Salon._am({"brazo_*": Vector3(20, 0, 0), "cuerpo": Vector3(-6, 0, 0), "viruta_0": Vector3(20, 0, 0)})], [1.0, Salon._am({"brazo_*": Vector3(30, -20, 0), "cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0.08, 0.15), "viruta_0": Vector3(-30, 0, 0), "tallo_*": Vector3(16, 0, 0)})], [1.5, {"cuerpo": Vector3(-6, 0, -7), "p:cuerpo": Vector3(0.15, 0, -0.3), "viruta_0": Vector3(40, 0, 0), "viruta_1": Vector3(30, 0, 0), "pata_i0": Vector3(0, 20, 0), "pata_i1": Vector3(0, 20, 0)}], [1.75, {"cuerpo": Vector3(-6, 0, 7), "p:cuerpo": Vector3(-0.15, 0, 0.1), "viruta_0": Vector3(-20, 0, 0), "pata_d0": Vector3(0, 20, 0), "pata_d1": Vector3(0, 20, 0)}], [2.05, {"cuerpo": Vector3(-6, 0, -7), "p:cuerpo": Vector3(0.15, 0, -0.3), "viruta_0": Vector3(40, 0, 0), "viruta_1": Vector3(30, 0, 0), "pata_i0": Vector3(0, 20, 0)}], [2.3, {"cuerpo": Vector3(-6, 0, 7), "p:cuerpo": Vector3(-0.15, 0, 0.1), "viruta_0": Vector3(-20, 0, 0), "pata_d0": Vector3(0, 20, 0)}], [2.6, {"cuerpo": Vector3(-6, 0, -7), "p:cuerpo": Vector3(0.15, 0, -0.3), "viruta_0": Vector3(44, 0, 0), "viruta_1": Vector3(40, 0, 0)}], [2.85, {"cuerpo": Vector3(-6, 0, 7), "p:cuerpo": Vector3(-0.15, 0, 0.1), "viruta_0": Vector3(-20, 0, 0)}], [3.2, Salon._am({"brazo_*": Vector3(10, 0, 0), "tallo_*": Vector3(-14, 0, 0)})], [3.7, {}]]]
		&"carpincho_tablon": # empuja con el morro y se acuesta de costado, sin mirar quién estaba
			o["attack_a"] = [1.95, [[0.0, {}], [0.35, {"cuello": Vector3(14, 0, 0), "cabeza": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, 0.12), "pato": Vector3(0, 20, 0)}], [0.5, Salon._am({"cuello": Vector3(-16, 0, 0), "cabeza": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3), "pata_*0": Vector3(16, 0, 0), "pato": Vector3(-10, 0, 0)})], [0.85, Salon._am({"cuello": Vector3(6, 0, 0), "cabeza": Vector3(0, 30, 0), "parpado_*": Vector3(0, 0, -20), "pato_cabeza": Vector3(0, 40, 0)})], [1.1, {"cuerpo": Vector3(0, 0, 64), "p:cuerpo": Vector3(-0.3, 0.02, 0), "pata_i0": Vector3(0, 0, -40), "pata_d0": Vector3(0, 0, 30), "pata_i1": Vector3(0, 0, -40), "pata_d1": Vector3(0, 0, 30), "cuello": Vector3(0, 0, -20), "pato": Vector3(0, 0, -50), "pato_cuello": Vector3(0, 0, -20)}], [1.45, Salon._am({"cuerpo": Vector3(0, 0, 60), "p:cuerpo": Vector3(-0.3, 0.02, 0), "pata_i0": Vector3(0, 0, -20), "pata_d0": Vector3(0, 0, 20), "pata_i1": Vector3(0, 0, -20), "pata_d1": Vector3(0, 0, 20), "parpado_*": Vector3(0, 0, -30), "pato": Vector3(0, 0, -50)})], [1.95, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.5, Salon._am({"mandibula": Vector3(-34, 0, 0), "cabeza": Vector3(20, 0, 0), "cuello": Vector3(16, 0, 0), "oreja_*": Vector3(-20, 0, 0)})], [1.0, Salon._am({"p:cuerpo": Vector3(0, -0.12, 0), "pata_*0": Vector3(60, 0, 0), "cana_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(-60, 0, 0), "cana_*1": Vector3(60, 0, 0), "cabeza": Vector3(-14, 0, 0), "parpado_*": Vector3(0, 0, -34)})], [1.55, Salon._am({"p:cuerpo": Vector3(0, -0.1, 0), "pata_*0": Vector3(60, 0, 0), "cana_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(-60, 0, 0), "cana_*1": Vector3(60, 0, 0), "cabeza": Vector3(-10, 0, 0), "parpado_*": Vector3(0, 0, -34), "e:lomo": Vector3(1.03, 1.03, 1.03), "pato": Vector3(0, 40, 0), "pato_cabeza": Vector3(0, 30, 0)})], [2.05, Salon._am({"p:cuerpo": Vector3(0, -0.12, 0), "pata_*0": Vector3(60, 0, 0), "cana_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(-60, 0, 0), "cana_*1": Vector3(60, 0, 0), "cabeza": Vector3(-14, 0, 0), "parpado_*": Vector3(0, 0, -34), "pato": Vector3(0, 80, 0)})], [2.55, Salon._am({"p:cuerpo": Vector3(0, -0.1, 0), "pata_*0": Vector3(60, 0, 0), "cana_*0": Vector3(-60, 0, 0), "pata_*1": Vector3(-60, 0, 0), "cana_*1": Vector3(60, 0, 0), "cabeza": Vector3(-10, 20, 0), "oreja_*": Vector3(20, 0, 0), "pato": Vector3(0, 40, 0), "pato_cuello": Vector3(-30, 0, 0)})], [3.0, Salon._am({"p:cuerpo": Vector3(0, -0.04, 0), "pata_*0": Vector3(20, 0, 0), "cana_*0": Vector3(-20, 0, 0), "pata_*1": Vector3(-20, 0, 0), "cana_*1": Vector3(20, 0, 0), "mandibula": Vector3(-30, 0, 0), "cabeza": Vector3(14, 0, 0)})], [3.6, {}]]]
	return _comunes(o, hit, cae, echa)

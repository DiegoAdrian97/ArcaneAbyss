extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de los invitados del Palacio de la Última Pieza (Reino Sumergido): los muebles, la vajilla y la ropa a los que la reina
## enseñó a bailar cuando se quedó sin gente, y los bichos del mar que se les metieron adentro por educación.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"oro": ["oro", "dcae4c", 0.26, 1.8, 1.0, 0.95], "oro_verde": ["bronce", "7f9a62", 0.55, 2.2, 1.0, 0.7],
	"plata": ["hierro", "d4dadd", 0.18, 2.4, 1.0, 0.95], "hierro": ["hierro", "4a5054", 0.5, 2.6, 1.0, 0.85],
	"loza": ["marmol_aguja", "f0ece2", 0.14, 1.2, 1.0, 0.0], "loza_azul": ["marmol_aguja", "3e6ea8", 0.16, 1.2, 1.0, 0.0],
	"cristal": ["cristal", "cfeef2", 0.05, 1.5, 0.55, 0.0], "azogue": ["hielo", "c4dce2", 0.04, 1.0, 1.0, 0.9],
	"vino": ["cristal", "8c1f38", 0.08, 1.4, 0.8, 0.0], "agua": ["cristal", "3aa8a8", 0.06, 1.4, 0.55, 0.0],
	"cera": ["cera", "f2e6c4", 0.6, 2.4, 1.0, 0.0], "caoba": ["madera_tabla", "6e3322", 0.35, 1.8, 1.0, 0.0],
	"nogal": ["madera_viga", "57402c", 0.45, 2.0, 1.0, 0.0], "podrida": ["madera_viga", "4c5548", 0.9, 2.2, 1.0, 0.0],
	"laca": ["madera_tabla", "1f2226", 0.12, 1.6, 1.0, 0.0], "marfil": ["colmillo", "efe6cc", 0.3, 2.2, 1.0, 0.0],
	"terciopelo": ["tela", "8c2436", 0.95, 2.0, 1.0, 0.0], "terciopelo_azul": ["tela", "243f6e", 0.95, 2.0, 1.0, 0.0],
	"raso": ["tela", "e0c4b4", 0.45, 2.4, 1.0, 0.0], "lino": ["tela", "e8e6dc", 0.9, 2.4, 1.0, 0.0],
	"pano_negro": ["tela", "26262c", 0.9, 2.4, 1.0, 0.0], "tul": ["tela", "b8dcdc", 0.8, 2.4, 0.5, 0.0],
	"seda_verde": ["tela", "3f8a7a", 0.5, 2.2, 1.0, 0.0], "encaje": ["tela", "f4efe4", 0.85, 5.0, 0.85, 0.0],
	"pulpo": ["piel_bicho", "8a4a78", 0.3, 2.6, 1.0, 0.0], "ventosa": ["piel_bicho", "e2b0b8", 0.4, 3.0, 1.0, 0.0],
	"cascara": ["piel_bicho", "c2542e", 0.3, 2.4, 1.0, 0.0], "cascara_azul": ["piel_bicho", "2f4f78", 0.28, 2.4, 1.0, 0.0],
	"escama": ["piel_bicho", "4a8c94", 0.22, 3.2, 1.0, 0.25], "escama_rosa": ["piel_bicho", "d88a86", 0.25, 3.2, 1.0, 0.2],
	"lomo": ["cuero", "5c6a70", 0.35, 2.2, 1.0, 0.0], "vientre": ["cuero", "d8d0be", 0.5, 2.2, 1.0, 0.0],
	"tortuga": ["piel_bicho", "5e7a4a", 0.5, 2.6, 1.0, 0.0], "morsa": ["cuero", "8a5e4a", 0.6, 2.4, 1.0, 0.0],
	"morena": ["piel_bicho", "8c8a34", 0.25, 3.0, 1.0, 0.0], "coral": ["piel_bicho", "e0665a", 0.6, 3.4, 1.0, 0.0],
	"nacar": ["marmol_aguja", "e8d8d4", 0.12, 1.4, 1.0, 0.2], "membrana": ["membrana", "6ec0b8", 0.4, 2.0, 0.7, 0.0],
	"colmillo": ["colmillo", "f2e8d0", 0.3, 2.6, 1.0, 0.0], "pluma": ["plumas", "e6e2ea", 0.8, 2.2, 1.0, 0.0],
	"polvo": ["nieve", "f2d4cc", 0.95, 2.0, 1.0, 0.0], "hueco": ["tela", "0c1014", 1.0, 2.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"llama": ["ffb45a", 3.6], "ojo": ["ffe9a8", 4.0], "ojo_verde": ["7affd8", 4.0], "ojo_coral": ["ff7a68", 3.8],
	"fulgor": ["6ee8e0", 1.8], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"raya_alfombra", &"medusa_mirinaque", &"pez_abanico", &"lenguado_espejo", &"globo_polvera"]
const RASTREROS: Array[StringName] = [&"arana_caireles", &"pulpo_candelabro", &"cangrejo_sopera", &"langosta_clavecin", &"tortuga_mesa",
	&"nautilo_gramofono", &"copa_anemona", &"biombo_caminante"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "salon_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"arana_caireles": _arana_caireles(l)
		&"pulpo_candelabro": _pulpo(l)
		&"cangrejo_sopera": _cangrejo_sopera(l)
		&"raya_alfombra": _raya(l)
		&"morena_cortina": _morena(l)
		&"lacayo_percha": _lacayo(l)
		&"caballito_trono": _caballito(l)
		&"langosta_clavecin": _langosta(l)
		&"chelo_espada": _chelo(l)
		&"medusa_mirinaque": _medusa_falda(l)
		&"pez_abanico": _abanico(l)
		&"tortuga_mesa": _tortuga_mesa(l)
		&"lenguado_espejo": _lenguado(l)
		&"pareja_vals": _pareja(l)
		&"nautilo_gramofono": _nautilo(l)
		&"copa_anemona": _copa(l)
		&"morsa_mayordomo": _morsa(l)
		&"globo_polvera": _globo(l)
		&"biombo_caminante": _biombo(l)
		&"armario_ballenato": _armario(l)


## La marca de los élite: un aro de luz que solo ellos muestran.
static func _corona(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)

## Una vela con su llama: vela_<n> y llama_<n>.
static func _vela(l: Array, n: String, p: String, at: Vector3, rot := NULO, alto := 0.18) -> void:
	_q(l, "vela_" + n, p, at, rot, "cono", [0.034, 0.03, alto, 8], "cera", Vector3(0, alto * 0.5, 0))
	_q(l, "llama_" + n, "vela_" + n, Vector3(0, alto, 0), NULO, "cono", [0.026, 0.002, 0.1, 6], "llama", Vector3(0, 0.05, 0))

## Pata de bicho con caparazón: el primer tramo sube hacia afuera y el segundo baja hasta el piso. `rumbo` positivo, hacia adelante.
static func _zanca(l: Array, k: int, at: Vector3, rumbo: float, sube: float, l0: float, l1: float, r: float, mat: String) -> void:
	_q(l, "pata_*%d" % k, "cuerpo", at, Vector3(0, rumbo, -sube), "cono", [r, r * 0.8, l0, 8], mat, Vector3(0, l0 * 0.5, 0))
	_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, l0, 0), Vector3(0, 0, sube - 160.0), "cono", [r * 0.8, r * 0.2, l1, 8], mat, Vector3(0, l1 * 0.5, 0))


## La lámpara del salón. Se cayó en el último compás y desde entonces camina en puntas de cristal, para no despertar a nadie.
static func _arana_caireles(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.88, 0), NULO, "esfera", [0.3, 0.46], "cristal")
	_q(l, "alma", "cuerpo", NULO, NULO, "cono", [0.1, 0.13, 0.5, 8], "oro")
	_q(l, "aro_bajo", "cuerpo", Vector3(0, -0.08, 0), NULO, "toro", [0.3, 0.36], "oro")
	_q(l, "aro_alto", "cuerpo", Vector3(0, 0.2, 0), NULO, "toro", [0.17, 0.22], "oro")
	_q(l, "pinia", "cuerpo", Vector3(0, -0.28, 0), NULO, "cono", [0.01, 0.1, 0.22, 6], "cristal")
	_q(l, "tallo", "cuerpo", Vector3(0, 0.24, 0), NULO, "cono", [0.09, 0.03, 0.42, 8], "oro", Vector3(0, 0.2, 0))
	for k in 3: # la cadena, que quedó cortada
		_q(l, "cadena_%d" % k, "tallo" if k == 0 else "cadena_%d" % (k - 1), Vector3(0, 0.42 if k == 0 else 0.11, 0), Vector3(12, 0, 0), "toro", [0.03, 0.05], "oro_verde", Vector3(0, 0.05, 0), Vector3(90, 90 * (k % 2), 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.02, -0.34), NULO, "esfera", [0.17, 0.28], "oro")
	for k in 3:
		_q(l, "ojo_*%d" % k, "cabeza", Vector3(0.035 + 0.045 * k, 0.03 + 0.03 * k, -0.14 + 0.03 * k), NULO, "esfera", [0.024 + 0.006 * (k % 2)], "ojo")
	_q(l, "quelicero_*", "cabeza", Vector3(0.06, -0.08, -0.12), Vector3(-160, 0, -8), "cono", [0.04, 0.006, 0.22, 6], "cristal", Vector3(0, 0.1, 0))
	for k in 4:
		_zanca(l, k, Vector3(0.2, 0.02, -0.2 + 0.13 * k), 56.0 - 36.0 * k, 52.0, 0.56, 1.3, 0.04, "oro")
		_vela(l, "*%d" % k, "pata_*%d" % k, Vector3(0, 0.55, 0), Vector3(0, 0, 52))
		_q(l, "cairel_*%d" % k, "cana_*%d" % k, Vector3(0, 0.42, 0), Vector3(0, 0, 0), "prisma", [0.09, 0.22, 0.05], "cristal", Vector3(-0.07, 0, 0))
	_corona(l, "tallo", Vector3(0, 0.75, 0), 0.2)


## Se metió en el aparador por un camarón y salió con los dos candelabros buenos. No los suelta ni para dormir.
static func _pulpo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.56, 0), NULO, "esfera", [0.34, 0.5], "pulpo")
	_q(l, "manto", "cuerpo", Vector3(0, 0.2, 0.1), Vector3(18, 0, 0), "esfera", [0.4, 0.86], "pulpo", Vector3(0, 0.34, 0))
	for k in 3:
		_q(l, "lunar_*%d" % k, "manto", Vector3(0.2 + 0.08 * (k % 2), 0.2 + 0.18 * k, -0.24 + 0.12 * k), NULO, "esfera", [0.05, 0.07], "ventosa")
	_q(l, "ceja_*", "cuerpo", Vector3(0.17, 0.24, -0.22), Vector3(0, 0, -16), "capsula", [0.05, 0.2], "pulpo", NULO, Vector3(0, 0, 90))
	_q(l, "ojo_*", "cuerpo", Vector3(0.17, 0.16, -0.26), NULO, "esfera", [0.075], "ojo")
	_q(l, "pupila_*", "ojo_*", Vector3(0, 0, -0.06), NULO, "caja", [0.09, 0.022, 0.03], "hueco")
	_q(l, "sifon", "cuerpo", Vector3(0, -0.06, -0.3), Vector3(-70, 0, 0), "cono", [0.07, 0.045, 0.16, 8], "ventosa", Vector3(0, 0.06, 0))
	for k in 3: # los seis que le quedan libres para andar
		_q(l, "pata_*%d" % k, "cuerpo", Vector3(0.2, -0.1, -0.16 + 0.17 * k), Vector3(0, 44 - 44 * k, -112), "cono", [0.12, 0.08, 0.5, 9], "pulpo", Vector3(0, 0.22, 0))
		_q(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, 0.46, 0), Vector3(0, 0, -30), "cono", [0.08, 0.05, 0.36, 8], "pulpo", Vector3(0, 0.16, 0))
		_q(l, "rulo_*%d" % k, "cana_*%d" % k, Vector3(0, 0.34, 0), Vector3(0, 0, 84), "cono", [0.05, 0.012, 0.3, 7], "pulpo", Vector3(0, 0.13, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.28, 0.08, -0.12), Vector3(0, 20, -78), "cono", [0.1, 0.07, 0.46, 9], "pulpo", Vector3(0, 0.2, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, 0.42, 0), Vector3(-16, 0, 66), "cono", [0.07, 0.05, 0.5, 8], "pulpo", Vector3(0, 0.22, 0))
	_q(l, "candelabro_*", "antebrazo_*", Vector3(0, 0.48, -0.02), Vector3(16, 0, 12), "cono", [0.05, 0.03, 0.36, 8], "oro", Vector3(0, 0.1, 0))
	_q(l, "travesano_*", "candelabro_*", Vector3(0, 0.26, 0), NULO, "caja", [0.44, 0.04, 0.05], "oro")
	for k in 3:
		_vela(l, "*%d" % k, "travesano_*", Vector3(0.2 * (k - 1), 0.02 if k != 1 else 0.06, 0))
	_corona(l, "manto", Vector3(0, 0.95, 0), 0.2)


## Sopera de la vajilla de los domingos. Adentro hay un cangrejo, o adentro del cangrejo hay sopa. Nadie levantó la tapa para ver.
static func _cangrejo_sopera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.3, 0.56, 0.42, 20], "loza", NULO, NULO, Vector3(1.15, 1, 0.9))
	_q(l, "guarda", "cuerpo", Vector3(0, 0.02, 0), NULO, "cono", [0.45, 0.49, 0.1, 20], "loza_azul", NULO, NULO, Vector3(1.15, 1, 0.9))
	_q(l, "borde", "cuerpo", Vector3(0, 0.21, 0), NULO, "toro", [0.5, 0.58], "oro", NULO, NULO, Vector3(1.15, 1, 0.9))
	_q(l, "sopa", "cuerpo", Vector3(0, 0.17, 0), NULO, "cono", [0.5, 0.5, 0.04, 18], "vino", NULO, NULO, Vector3(1.15, 1, 0.9))
	_q(l, "tapa", "cuerpo", Vector3(0, 0.22, 0.42), Vector3(-10, 0, 0), "esfera", [0.55, 0.56], "loza", Vector3(0, 0.06, -0.42), NULO, Vector3(1.15, 1, 0.9))
	_q(l, "aro_tapa", "tapa", Vector3(0, 0.22, -0.42), NULO, "toro", [0.34, 0.39], "oro", NULO, NULO, Vector3(1.15, 1, 0.9))
	_q(l, "pomo", "tapa", Vector3(0, 0.36, -0.42), NULO, "esfera", [0.08, 0.18], "oro")
	_q(l, "asa_*", "cuerpo", Vector3(0.62, 0.06, 0), Vector3(90, 0, 0), "toro", [0.09, 0.14], "loza_azul")
	for k in 3:
		_q(l, "vapor_%d" % k, "cuerpo", Vector3(0.16 * (k - 1), 0.3 + 0.1 * k, -0.42), NULO, "esfera", [0.06 + 0.02 * k], "tul")
		_zanca(l, k, Vector3(0.24, -0.16, -0.12 + 0.16 * k), 24.0 - 32.0 * k, 64.0, 0.46, 0.66, 0.06, "cascara")
	_q(l, "peduncu_*", "cuerpo", Vector3(0.14, -0.02, -0.42), Vector3(-34, 0, -10), "cono", [0.03, 0.022, 0.28, 7], "cascara", Vector3(0, 0.13, 0))
	_q(l, "ojo_*", "peduncu_*", Vector3(0, 0.29, 0), NULO, "esfera", [0.055], "ojo_coral")
	_q(l, "brazo_*", "cuerpo", Vector3(0.34, -0.1, -0.3), Vector3(-34, -10, -76), "cono", [0.08, 0.06, 0.4, 8], "cascara", Vector3(0, 0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, 0.38, 0), Vector3(-60, 0, 74), "cono", [0.07, 0.1, 0.32, 8], "cascara", Vector3(0, 0.14, 0))
	_q(l, "pinza", "antebrazo_d", Vector3(0, 0.3, 0), NULO, "esfera", [0.13, 0.36], "cascara", Vector3(0, 0.12, 0), NULO, Vector3(1, 1, 0.7))
	_q(l, "dedo", "pinza", Vector3(-0.09, 0.14, 0), Vector3(0, 0, 14), "cono", [0.07, 0.008, 0.32, 6], "cascara", Vector3(0, 0.13, 0))
	_q(l, "cucharon", "antebrazo_i", Vector3(0, 0.28, 0), Vector3(-10, 0, 0), "cono", [0.026, 0.02, 0.74, 7], "plata", Vector3(0, 0.3, 0))
	_q(l, "cazo", "cucharon", Vector3(0, 0.68, 0), Vector3(40, 0, 0), "cono", [0.1, 0.17, 0.14, 12], "plata")
	_corona(l, "pomo", Vector3(0, 0.24, 0), 0.16)


## La alfombra del pasillo real. Dentro del dibujo había una raya, y cuando el agua subió se acordó.
static func _raya(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.78, 0), NULO, "caja", [0.86, 0.09, 1.5], "terciopelo")
	_q(l, "lomo", "cuerpo", Vector3(0, 0.05, -0.12), NULO, "esfera", [0.34, 0.2], "lomo", NULO, NULO, Vector3(1, 1, 1.7))
	_q(l, "panza", "cuerpo", Vector3(0, -0.05, 0), NULO, "caja", [0.8, 0.02, 1.4], "vientre")
	for k in 3:
		_q(l, "rombo_%d" % k, "cuerpo", Vector3(0, 0.05, -0.46 + 0.46 * k), Vector3(0, 45, 0), "caja", [0.24, 0.24 if k == 1 else 0.02, 0.24], "oro")
	_q(l, "guarda_*", "cuerpo", Vector3(0.4, 0.05, 0), NULO, "caja", [0.05, 0.02, 1.5], "oro")
	_q(l, "ala_*", "cuerpo", Vector3(0.43, 0, -0.05), Vector3(0, 0, 8), "caja", [0.5, 0.07, 1.24], "terciopelo", Vector3(0.24, 0, 0))
	_q(l, "dibujo_*", "ala_*", Vector3(0.24, 0.04, 0), Vector3(0, 45, 0), "caja", [0.26, 0.02, 0.26], "terciopelo_azul")
	_q(l, "punta_*", "ala_*", Vector3(0.48, 0, 0.06), Vector3(0, 0, -14), "prisma", [0.92, 0.46, 0.05], "terciopelo", Vector3(0.22, 0, 0), Vector3(90, -90, 0))
	_q(l, "borla_*", "punta_*", Vector3(0.44, 0, 0), Vector3(0, 0, -84), "cono", [0.02, 0.06, 0.2, 8], "oro", Vector3(0, -0.06, 0), Vector3(0, 0, -90))
	_q(l, "hocico", "cuerpo", Vector3(0, 0, -0.75), NULO, "prisma", [0.8, 0.34, 0.08], "terciopelo", Vector3(0, 0, -0.14), Vector3(-90, 0, 0))
	_q(l, "cuerno_*", "hocico", Vector3(0.18, -0.01, -0.22), Vector3(-80, -14, 0), "cono", [0.05, 0.02, 0.26, 6], "lomo", Vector3(0, 0.1, 0))
	_q(l, "ojo_*", "cuerpo", Vector3(0.22, 0.12, -0.56), NULO, "esfera", [0.055], "ojo_verde")
	_q(l, "agalla_*", "panza", Vector3(0.18, -0.02, -0.4), Vector3(0, 20, 0), "caja", [0.16, 0.015, 0.03], "coral")
	for k in 5:
		_q(l, "fleco_%d" % k, "cuerpo", Vector3(-0.34 + 0.17 * k, 0, 0.74), Vector3(96, 0, 0), "cono", [0.02, 0.035, 0.24, 5], "oro", Vector3(0, 0.1, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.02, 0.72) if k == 0 else Vector3(0, 0.38, 0), Vector3(84, 0, 0) if k == 0 else Vector3(6, 0, 0), "cono", [0.06 - 0.013 * k, 0.047 - 0.013 * k, 0.4, 7], "lomo", Vector3(0, 0.19, 0))
	_q(l, "aguijon", "cola_2", Vector3(0, 0.2, -0.03), Vector3(-24, 0, 0), "cono", [0.022, 0.003, 0.22, 5], "colmillo", Vector3(0, 0.1, 0))
	_corona(l, "lomo", Vector3(0, 0.34, 0), 0.22)


## El cortinado del palco de la reina, con barral y todo. Lo que asoma entre los pliegues no es la función.
static func _morena(l: Array) -> void:
	_q(l, "barral", "raiz", Vector3(0, 2.3, 0), NULO, "cono", [0.045, 0.045, 1.9, 10], "oro", NULO, Vector3(0, 0, 90))
	_q(l, "remate_*", "barral", Vector3(0.98, 0, 0), NULO, "esfera", [0.09], "oro")
	_q(l, "bambalina", "barral", Vector3(0, -0.14, -0.05), NULO, "caja", [1.74, 0.26, 0.14], "terciopelo")
	for k in 5:
		_q(l, "onda_%d" % k, "bambalina", Vector3(-0.68 + 0.34 * k, -0.12, -0.02), NULO, "cono", [0.02, 0.17, 0.18, 8], "terciopelo", Vector3(0, -0.06, 0), NULO, Vector3(1, 1, 0.5))
	for k in 4: # cuatro paños por lado; el ruedo es lo que camina
		_q(l, "pliegue_*%d" % k, "barral", Vector3(0.12 + 0.21 * k, -0.06, 0.04 * (k % 2)), Vector3(0, 0, 1.5 * k), "cono", [0.17, 0.09, 2.18, 8], "terciopelo", Vector3(0, -1.1, 0))
		_q(l, "ruedo_*%d" % k, "pliegue_*%d" % k, Vector3(0, -2.14, 0), NULO, "cono", [0.185, 0.18, 0.08, 8], "oro_verde")
	_q(l, "alzapano_*", "barral", Vector3(0.62, -1.24, -0.06), Vector3(0, 0, 24), "toro", [0.2, 0.25], "oro")
	_q(l, "borlon_*", "alzapano_*", Vector3(0.06, -0.06, -0.2), Vector3(0, 0, -24), "cono", [0.07, 0.03, 0.26, 8], "oro", Vector3(0, -0.12, 0))
	_q(l, "cuello_0", "barral", Vector3(0, -1.0, 0.05), Vector3(-68, 0, 0), "cono", [0.2, 0.17, 0.42, 10], "morena", Vector3(0, 0.18, 0))
	for k in range(1, 4):
		_q(l, "cuello_%d" % k, "cuello_%d" % (k - 1), Vector3(0, 0.34, 0), Vector3([24, -20, -24][k - 1], 0, 0), "cono", [0.17 - 0.008 * k, 0.16 - 0.008 * k, 0.38, 10], "morena", Vector3(0, 0.16, 0))
	_q(l, "aleta", "cuello_1", Vector3(0, 0.16, 0.16), NULO, "caja", [0.02, 0.5, 0.16], "membrana")
	_q(l, "cabeza", "cuello_3", Vector3(0, 0.34, 0), Vector3(-2, 0, 0), "esfera", [0.18, 0.4], "morena", Vector3(0, 0.06, 0))
	_q(l, "hocico", "cabeza", Vector3(0, 0.24, 0.03), NULO, "cono", [0.13, 0.05, 0.24, 8], "morena", Vector3(0, 0.06, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, 0.14, -0.1), Vector3(-26, 0, 0), "cono", [0.1, 0.04, 0.32, 8], "morena", Vector3(0, 0.12, 0), NULO, Vector3(1, 1, 0.55))
	for k in 2:
		_q(l, "diente_*%d" % k, "hocico", Vector3(0.05, 0.02 + 0.09 * k, -0.07), Vector3(-84, 0, 0), "cono", [0.013, 0.002, 0.1, 5], "colmillo", Vector3(0, 0.04, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.16, 0.05), NULO, "esfera", [0.036], "ojo")
	_corona(l, "barral", Vector3(0, 0.3, 0), 0.24)


## Tomaba los abrigos en la puerta. Como nadie volvió a pedir el suyo, se los fue poniendo.
static func _lacayo(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.98, 0), NULO, "caja", [0.24, 0.12, 0.18], "nogal")
	_tramo(l, "muslo_*", "cadera", Vector3(0.1, -0.02, 0), Vector3(5, 0, 2), 0.46, 0.055, 0.04, "nogal")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.46, 0), Vector3(-10, 0, -2), 0.44, 0.045, 0.035, "nogal")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.44, -0.05), Vector3(5, 0, 0), "caja", [0.1, 0.08, 0.26], "laca")
	_q(l, "hebilla_*", "zapato_*", Vector3(0, 0.04, -0.07), NULO, "caja", [0.07, 0.03, 0.06], "oro")
	_q(l, "torso", "cadera", Vector3(0, 0.06, 0), Vector3(-3, 0, 0), "cono", [0.04, 0.04, 0.72, 8], "nogal", Vector3(0, 0.34, 0))
	_q(l, "librea", "torso", Vector3(0, 0.42, 0), NULO, "cono", [0.2, 0.3, 0.56, 12], "terciopelo_azul", NULO, NULO, Vector3(1, 1, 0.62))
	_q(l, "chaleco", "librea", Vector3(0, -0.02, -0.12), NULO, "caja", [0.2, 0.5, 0.12], "raso")
	for k in 3:
		_q(l, "boton_%d" % k, "chaleco", Vector3(0, 0.16 - 0.15 * k, -0.07), NULO, "esfera", [0.022], "oro")
	_q(l, "faldon_*", "librea", Vector3(0.11, -0.26, 0.1), Vector3(12, 0, 5), "caja", [0.19, 0.56, 0.04], "terciopelo_azul", Vector3(0, -0.26, 0))
	_q(l, "hombro_*", "torso", Vector3(0.0, 0.76, 0), Vector3(0, 0, -72), "cono", [0.05, 0.04, 0.38, 8], "caoba", Vector3(0, 0.18, 0))
	_q(l, "charretera_*", "hombro_*", Vector3(0, 0.36, 0), Vector3(0, 0, 72), "cono", [0.12, 0.08, 0.08, 10], "oro")
	_q(l, "brazo_*", "hombro_*", Vector3(0, 0.36, 0), Vector3(-6, 0, 80), "cono", [0.1, 0.085, 0.38, 9], "terciopelo_azul", Vector3(0, -0.17, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.36, 0), Vector3(34, 0, 0), "cono", [0.1, 0.07, 0.34, 9], "terciopelo_azul", Vector3(0, -0.16, 0))
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "cono", [0.11, 0.09, 0.07, 9], "encaje")
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.4, 0), NULO, "esfera", [0.07, 0.16], "lino")
	_q(l, "garfio_0", "torso", Vector3(0, 0.74, 0), NULO, "cono", [0.024, 0.024, 0.24, 7], "plata", Vector3(0, 0.12, 0))
	for k in range(1, 5): # el gancho de la percha, que le hace de cabeza
		_q(l, "garfio_%d" % k, "garfio_%d" % (k - 1), Vector3(0, 0.24 if k == 1 else 0.12, 0), Vector3(-52 if k > 1 else 34, 0, 0), "cono", [0.024, 0.022, 0.14, 7], "plata", Vector3(0, 0.06, 0))
	_q(l, "monio", "garfio_0", Vector3(0, 0.03, -0.05), NULO, "prisma", [0.2, 0.12, 0.05], "terciopelo")
	_q(l, "ojo_*", "garfio_0", Vector3(0.045, 0.2, -0.01), NULO, "esfera", [0.036], "ojo_verde")
	_q(l, "galera", "garfio_2", Vector3(0, 0.1, 0.02), Vector3(18, 0, 6), "cono", [0.13, 0.15, 0.24, 14], "pano_negro", Vector3(0, 0.14, 0))
	_q(l, "ala_galera", "galera", Vector3(0, 0.02, 0), NULO, "cono", [0.22, 0.22, 0.025, 16], "pano_negro")
	_q(l, "cinta", "galera", Vector3(0, 0.06, 0), NULO, "cono", [0.137, 0.14, 0.05, 14], "terciopelo")
	_corona(l, "galera", Vector3(0, 0.45, 0), 0.17)


## El trono de recambio. El caballito vive en el respaldo y se sienta en él mismo, que es lo que haría cualquiera.
static func _caballito(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.66, 0.06), NULO, "caja", [0.86, 0.14, 0.78], "caoba")
	_q(l, "almohadon", "cuerpo", Vector3(0, 0.12, -0.02), NULO, "caja", [0.74, 0.12, 0.66], "terciopelo")
	_q(l, "friso", "cuerpo", Vector3(0, -0.02, -0.4), NULO, "caja", [0.8, 0.08, 0.04], "oro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.36, -0.04, -0.31 + 0.62 * k), Vector3(8 if k == 0 else -8, 0, 5), 0.34, 0.075, 0.05, "oro")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(-14 if k == 0 else 14, 0, -5), 0.24, 0.05, 0.035, "oro")
		_q(l, "garra_*%d" % k, "cana_*%d" % k, Vector3(0, -0.23, 0), NULO, "esfera", [0.075, 0.12], "caoba")
	_q(l, "respaldo", "cuerpo", Vector3(0, 0.06, 0.36), Vector3(10, 0, 0), "caja", [0.78, 1.26, 0.1], "caoba", Vector3(0, 0.62, 0))
	_q(l, "tapiz", "respaldo", Vector3(0, 0.62, -0.06), NULO, "caja", [0.58, 0.98, 0.04], "terciopelo")
	_q(l, "columna_*", "respaldo", Vector3(0.39, 0.62, 0), NULO, "cono", [0.06, 0.045, 1.34, 9], "oro")
	_q(l, "pomo_*", "columna_*", Vector3(0, 0.72, 0), NULO, "esfera", [0.08], "nacar")
	_q(l, "copete", "respaldo", Vector3(0, 1.36, 0), NULO, "prisma", [0.6, 0.3, 0.1], "oro")
	_q(l, "brazal_*", "cuerpo", Vector3(0.42, 0.36, -0.04), NULO, "caja", [0.11, 0.08, 0.7], "oro")
	_q(l, "poste_*", "brazal_*", Vector3(0, -0.15, -0.28), NULO, "cono", [0.05, 0.04, 0.3, 8], "caoba")
	_q(l, "grupa", "almohadon", Vector3(0, 0.1, 0.06), Vector3(4, 0, 0), "cono", [0.2, 0.27, 0.5, 12], "escama_rosa", Vector3(0, 0.22, 0))
	for k in 3:
		_q(l, "anillo_%d" % k, "grupa", Vector3(0, 0.06 + 0.16 * k, 0), NULO, "toro", [0.19 + 0.03 * k, 0.24 + 0.03 * k], "escama_rosa")
	for k in 4: # la cola, enroscada sobre el borde del asiento
		_q(l, "cola_%d" % k, "grupa" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.06, -0.12) if k == 0 else Vector3(0, 0.24, 0), Vector3(-104, 0, 0) if k == 0 else Vector3(-44, 0, 0), "cono", [0.13 - 0.026 * k, 0.1 - 0.024 * k, 0.28, 9], "escama_rosa", Vector3(0, 0.12, 0))
	_q(l, "cuello", "grupa", Vector3(0, 0.44, 0), Vector3(-18, 0, 0), "cono", [0.24, 0.13, 0.46, 11], "escama_rosa", Vector3(0, 0.2, 0))
	_q(l, "aleta", "grupa", Vector3(0, 0.3, 0.22), Vector3(20, 0, 0), "prisma", [0.36, 0.3, 0.03], "membrana", NULO, Vector3(0, 90, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.44, 0), Vector3(-2, 0, 0), "esfera", [0.17, 0.32], "escama_rosa")
	_q(l, "hocico", "cabeza", Vector3(0, -0.04, -0.12), Vector3(-104, 0, 0), "cono", [0.075, 0.06, 0.36, 9], "escama_rosa", Vector3(0, 0.16, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.04, -0.07), NULO, "esfera", [0.045], "ojo")
	for k in 3:
		_q(l, "puntal_%d" % k, "cabeza", Vector3(0.09 * (k - 1), 0.13, 0.02), Vector3(0, 0, -18 * (k - 1)), "cono", [0.035, 0.006, 0.2 + 0.06 * (k % 2), 5], "oro", Vector3(0, 0.08, 0))
	_corona(l, "copete", Vector3(0, 0.34, 0), 0.22)


## El clavecín bueno, que nadie afina. La langosta aprendió a tocarlo desde adentro y todavía le sale mejor que al titular.
static func _langosta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.67, 0), NULO, "caja", [0.98, 0.26, 1.0], "laca")
	_q(l, "cola_caja", "cuerpo", Vector3(-0.12, 0, 0.5), NULO, "caja", [0.72, 0.24, 0.62], "laca", Vector3(0, 0, 0.3))
	_q(l, "filete", "cuerpo", Vector3(0, 0.1, -0.02), NULO, "caja", [1.0, 0.03, 1.02], "oro")
	_q(l, "teclado", "cuerpo", Vector3(0, -0.02, -0.56), NULO, "caja", [0.86, 0.1, 0.2], "caoba")
	_q(l, "tecla_*", "teclado", Vector3(0.21, 0.06, -0.01), NULO, "caja", [0.4, 0.03, 0.18], "marfil")
	for k in 4:
		_q(l, "sostenido_%d" % k, "teclado", Vector3(-0.3 + 0.2 * k, 0.085, 0.03), NULO, "caja", [0.035, 0.03, 0.1], "laca")
	_q(l, "tapa", "cuerpo", Vector3(-0.48, 0.14, 0.05), Vector3(0, 0, 52), "caja", [0.96, 0.03, 1.05], "laca", Vector3(0.48, 0, 0))
	_q(l, "pintura", "tapa", Vector3(0.48, -0.02, 0), NULO, "caja", [0.82, 0.02, 0.9], "seda_verde")
	_q(l, "cuerdas", "cuerpo", Vector3(-0.05, 0.135, 0.2), NULO, "caja", [0.72, 0.02, 1.1], "oro")
	_q(l, "atril", "cuerpo", Vector3(0, 0.12, -0.4), Vector3(18, 0, 0), "caja", [0.44, 0.28, 0.025], "caoba", Vector3(0, 0.14, 0))
	_q(l, "partitura", "atril", Vector3(0, 0.15, -0.02), NULO, "caja", [0.34, 0.22, 0.015], "lino")
	_q(l, "cabeza", "cuerpo", Vector3(0, -0.1, -0.6), NULO, "esfera", [0.17, 0.26], "cascara_azul", NULO, NULO, Vector3(1, 1, 1.3))
	_q(l, "rostro", "cabeza", Vector3(0, 0.03, -0.2), Vector3(-84, 0, 0), "cono", [0.05, 0.005, 0.2, 6], "cascara_azul", Vector3(0, 0.09, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.12, 0.08, -0.14), NULO, "esfera", [0.04], "ojo")
	_q(l, "antena_*", "cabeza", Vector3(0.07, 0.05, -0.18), Vector3(-52, -26, 0), "cono", [0.02, 0.004, 1.05, 6], "cascara", Vector3(0, 0.5, 0))
	for k in 3:
		_zanca(l, k, Vector3(0.42, -0.08, -0.22 + 0.3 * k), 26.0 - 30.0 * k, 58.0, 0.38, 0.82, 0.05, "cascara_azul")
	_q(l, "brazo_*", "cuerpo", Vector3(0.44, -0.08, -0.42), Vector3(-52, -26, -52), "cono", [0.075, 0.06, 0.42, 8], "cascara_azul", Vector3(0, 0.19, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, 0.4, 0), Vector3(-20, 0, 62), "cono", [0.065, 0.1, 0.3, 8], "cascara_azul", Vector3(0, 0.13, 0))
	_q(l, "pinza_*", "antebrazo_*", Vector3(0, 0.28, 0), NULO, "esfera", [0.14, 0.44], "cascara", Vector3(0, 0.16, 0), NULO, Vector3(1, 1, 0.6))
	_q(l, "dedo_*", "pinza_*", Vector3(-0.1, 0.16, 0), Vector3(0, 0, 16), "cono", [0.065, 0.008, 0.34, 6], "cascara", Vector3(0, 0.14, 0))
	for k in 3:
		_q(l, "cola_%d" % k, "cola_caja" if k == 0 else "cola_%d" % (k - 1), Vector3(0.06, -0.02, 0.58) if k == 0 else Vector3(0, 0, 0.24), Vector3(12, 0, 0), "esfera", [0.24 - 0.04 * k, 0.26 - 0.03 * k], "cascara_azul", Vector3(0, 0, 0.12))
	_q(l, "timon_*", "cola_2", Vector3(0.03, 0, 0.24), Vector3(0, 30, 0), "caja", [0.16, 0.03, 0.34], "cascara", Vector3(0, 0, 0.14))
	_corona(l, "atril", Vector3(0, 0.5, 0), 0.2)


## El violonchelo del solista. Un pez espada se quedó a escucharlo de cerca, tan de cerca que ya no se sabe cuál toca a cuál.
static func _chelo(l: Array) -> void:
	_q(l, "pica", "raiz", Vector3(0, 0.02, 0), NULO, "cono", [0.008, 0.026, 0.52, 7], "hierro", Vector3(0, 0.26, 0))
	_q(l, "cuerpo", "pica", Vector3(0, 0.5, 0), Vector3(6, 0, 0), "cono", [0.31, 0.29, 0.22, 16], "caoba", Vector3(0, 0.28, 0), Vector3(90, 0, 0))
	_q(l, "hombros", "cuerpo", Vector3(0, 0.72, 0), NULO, "cono", [0.24, 0.23, 0.22, 16], "caoba", NULO, Vector3(90, 0, 0))
	_q(l, "cintura", "cuerpo", Vector3(0, 0.52, 0), NULO, "caja", [0.32, 0.26, 0.2], "caoba")
	_q(l, "canto_bajo", "cuerpo", Vector3(0, 0.28, -0.11), NULO, "toro", [0.28, 0.31], "nogal", NULO, Vector3(90, 0, 0))
	_q(l, "canto_alto", "cuerpo", Vector3(0, 0.72, -0.11), NULO, "toro", [0.21, 0.24], "nogal", NULO, Vector3(90, 0, 0))
	_q(l, "efe_*", "cuerpo", Vector3(0.13, 0.5, -0.12), Vector3(0, 0, 10), "caja", [0.025, 0.24, 0.02], "hueco")
	_q(l, "puente", "cuerpo", Vector3(0, 0.42, -0.15), NULO, "caja", [0.14, 0.08, 0.08], "marfil")
	_q(l, "cordal", "cuerpo", Vector3(0, 0.2, -0.14), NULO, "prisma", [0.12, 0.3, 0.03], "laca", NULO, Vector3(0, 0, 180))
	_q(l, "mango", "hombros", Vector3(0, 0.2, -0.08), Vector3(-4, 0, 0), "caja", [0.08, 0.6, 0.07], "nogal", Vector3(0, 0.24, 0))
	_q(l, "diapason", "mango", Vector3(0, 0.12, -0.05), NULO, "caja", [0.07, 0.82, 0.03], "laca")
	_q(l, "cuerda_*", "cuerpo", Vector3(0.022, 0.72, -0.19), NULO, "caja", [0.008, 1.2, 0.008], "plata")
	_q(l, "cabeza", "mango", Vector3(0, 0.56, 0), Vector3(4, 0, 0), "esfera", [0.15, 0.28], "escama", Vector3(0, 0.03, -0.02), NULO, Vector3(0.9, 1, 1.35))
	_q(l, "espada", "cabeza", Vector3(0, 0.02, -0.2), Vector3(-88, 0, 0), "cono", [0.05, 0.004, 0.86, 7], "plata", Vector3(0, 0.42, 0), NULO, Vector3(1, 1, 0.5))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.12), Vector3(-98, 0, 0), "cono", [0.05, 0.01, 0.24, 7], "escama", Vector3(0, 0.1, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.12, 0.05, -0.1), NULO, "esfera", [0.045], "ojo_verde")
	_q(l, "voluta", "cabeza", Vector3(0, 0.17, 0.08), NULO, "toro", [0.035, 0.09], "nogal", NULO, Vector3(0, 0, 90))
	_q(l, "clavija_*", "mango", Vector3(0.09, 0.42, 0), Vector3(0, 0, 90), "cono", [0.018, 0.03, 0.14, 7], "marfil")
	_q(l, "vela_dorsal", "cuerpo", Vector3(0, 0.6, 0.1), Vector3(-90, 0, 0), "prisma", [0.6, 0.42, 0.03], "membrana", Vector3(0, -0.2, 0), Vector3(180, 90, 0))
	_q(l, "cola", "cuerpo", Vector3(0, 0.1, 0.12), Vector3(118, 0, 0), "cono", [0.12, 0.04, 0.5, 9], "escama", Vector3(0, 0.22, 0))
	_q(l, "timon_*", "cola", Vector3(0, 0.44, 0), Vector3(0, 0, -34), "prisma", [0.14, 0.4, 0.03], "escama", Vector3(0, 0.17, 0))
	_q(l, "brazo_*", "hombros", Vector3(0.21, 0.06, 0), Vector3(-10, 0, 34), "cono", [0.06, 0.05, 0.38, 8], "escama", Vector3(0, -0.17, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.35, 0), Vector3(70, 0, -10), "cono", [0.05, 0.04, 0.36, 8], "escama", Vector3(0, -0.16, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.34, 0), NULO, "prisma", [0.15, 0.18, 0.04], "membrana")
	_q(l, "arco", "mano_d", Vector3(0, -0.02, 0), Vector3(4, 0, 74), "cono", [0.016, 0.01, 1.05, 6], "caoba", Vector3(0, 0.34, 0))
	_q(l, "cerda", "arco", Vector3(0, 0.34, -0.035), NULO, "caja", [0.012, 0.98, 0.008], "lino")
	_corona(l, "cabeza", Vector3(0, 0.42, 0), 0.16)


## El vestido con el que la hija de la reina debutó. Se infló de agua, se infló de orgullo y se fue flotando sin ella.
static func _medusa_falda(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.22, 0), NULO, "esfera", [0.34, 0.5], "tul")
	_q(l, "falda", "cuerpo", Vector3(0, 0.02, 0), NULO, "cono", [0.74, 0.17, 0.62, 18], "tul", Vector3(0, -0.24, 0))
	_q(l, "luz", "cuerpo", Vector3(0, -0.1, 0), NULO, "esfera", [0.14, 0.24], "fulgor")
	for k in 3: # los aros del mirinaque
		_q(l, "aro_%d" % k, "falda", Vector3(0, -0.12 - 0.2 * k, 0), NULO, "toro", [0.33 + 0.19 * k, 0.36 + 0.19 * k], "marfil")
	for k in 3:
		_q(l, "ballena_*%d" % k, "falda", Vector3(0.12, 0.06, 0), Vector3(0, 60 - 60 * k, 42), "cono", [0.014, 0.014, 0.82, 5], "marfil", Vector3(0, -0.41, 0))
	_q(l, "corse", "cuerpo", Vector3(0, 0.12, 0), NULO, "cono", [0.13, 0.2, 0.42, 14], "raso", Vector3(0, 0.18, 0), NULO, Vector3(1, 1, 0.72))
	_q(l, "escote", "corse", Vector3(0, 0.38, 0), NULO, "toro", [0.15, 0.22], "encaje", NULO, NULO, Vector3(1, 1, 0.72))
	for k in 3:
		_q(l, "lazo_%d" % k, "corse", Vector3(0, 0.06 + 0.12 * k, -0.14), NULO, "caja", [0.14 - 0.02 * k, 0.025, 0.02], "terciopelo")
	_q(l, "campana", "corse", Vector3(0, 0.44, 0), NULO, "esfera", [0.24, 0.34], "membrana", Vector3(0, 0.08, 0))
	_q(l, "ojo_*", "campana", Vector3(0.09, 0.08, -0.17), NULO, "esfera", [0.042], "ojo_verde")
	_q(l, "tiara", "campana", Vector3(0, 0.2, 0), NULO, "toro", [0.12, 0.15], "plata")
	_q(l, "manga_*", "corse", Vector3(0.2, 0.3, 0), Vector3(0, 0, 30), "esfera", [0.12, 0.2], "tul")
	_q(l, "brazo_*", "manga_*", Vector3(0.02, -0.06, 0), Vector3(20, 0, 14), "cono", [0.035, 0.05, 0.4, 8], "membrana", Vector3(0, -0.2, 0))
	_q(l, "guante_*", "brazo_*", Vector3(0, -0.4, 0), Vector3(30, 0, 0), "cono", [0.03, 0.05, 0.24, 8], "raso", Vector3(0, -0.1, 0))
	for k in 4:
		_q(l, "hilo_*%d" % k, "falda", Vector3(0.1 + 0.05 * (k % 2), -0.3, -0.21 + 0.14 * k), Vector3(0, 0, 4), "cono", [0.02, 0.035, 0.5, 6], "membrana", Vector3(0, -0.22, 0))
		_q(l, "punta_*%d" % k, "hilo_*%d" % k, Vector3(0, -0.46, 0), NULO, "cono", [0.004, 0.02, 0.36 - 0.04 * k, 6], "fulgor", Vector3(0, -0.13, 0))
	_corona(l, "tiara", Vector3(0, 0.24, 0), 0.2)


## Un abanico de nácar que alguien cerró de golpe en una discusión. No perdonó el gesto.
static func _abanico(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.1, 0), NULO, "esfera", [0.2, 0.42], "escama_rosa", NULO, NULO, Vector3(0.85, 1, 2.0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0, -0.32), NULO, "esfera", [0.17, 0.32], "nacar", NULO, NULO, Vector3(0.9, 1, 1.1))
	_q(l, "labio", "cabeza", Vector3(0, -0.04, -0.18), NULO, "toro", [0.03, 0.07], "coral", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.05, -0.08), NULO, "esfera", [0.055], "ojo_coral")
	_q(l, "pestania_*", "ojo_*", Vector3(0.02, 0.05, 0), Vector3(0, 0, -40), "prisma", [0.1, 0.09, 0.02], "laca", Vector3(0, 0.03, 0))
	_q(l, "clavo", "cuerpo", Vector3(0, 0.02, 0.36), NULO, "cono", [0.07, 0.07, 0.16, 12], "oro", NULO, Vector3(0, 0, 90))
	for k in 9: # las varillas: el abanico es la cola y se abre desde el clavo
		_q(l, "varilla_%d" % k, "clavo", Vector3(-0.04 + 0.01 * k, 0, 0), Vector3(90 - 20 * (k - 4), 0, 0), "caja", [0.02, 0.86, 0.05], "nacar", Vector3(0, 0.44, 0))
		if k < 8:
			_q(l, "pais_%d" % k, "varilla_%d" % k, Vector3(0.006, 0.62, 0), Vector3(-10, 0, 0), "caja", [0.012, 0.42, 0.27], "raso" if k % 2 == 0 else "encaje", Vector3(0, 0, -0.11))
	_q(l, "aleta_*", "cuerpo", Vector3(0.15, -0.04, -0.12), Vector3(0, -24, -34), "prisma", [0.3, 0.42, 0.02], "membrana", Vector3(0, 0.18, 0))
	_q(l, "varita_*", "aleta_*", Vector3(0, 0.2, 0), NULO, "cono", [0.012, 0.005, 0.46, 5], "nacar")
	for k in 3:
		_q(l, "cresta_%d" % k, "cuerpo", Vector3(0, 0.17, -0.2 + 0.17 * k), Vector3(24, 0, 0), "prisma", [0.2, 0.22 - 0.03 * k, 0.02], "membrana", Vector3(0, 0.06, 0), Vector3(0, 90, 0))
	_q(l, "cordon", "clavo", Vector3(0, -0.04, 0), Vector3(12, 0, 0), "cono", [0.012, 0.012, 0.34, 5], "oro", Vector3(0, -0.17, 0))
	_q(l, "borla", "cordon", Vector3(0, -0.34, 0), NULO, "cono", [0.07, 0.025, 0.24, 8], "terciopelo", Vector3(0, -0.1, 0))
	_corona(l, "cuerpo", Vector3(0, 0.62, -0.1), 0.18)


## La mesa del rincón, puesta para dos. La tortuga la lleva encima hace años y nunca volcó una copa sin querer.
static func _tortuga_mesa(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, 0), NULO, "esfera", [0.52, 0.42], "tortuga", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "plastron", "cuerpo", Vector3(0, -0.12, 0), NULO, "cono", [0.4, 0.5, 0.12, 14], "vientre", NULO, NULO, Vector3(1, 1, 1.2))
	_q(l, "pie_mesa", "cuerpo", Vector3(0, 0.18, 0), NULO, "cono", [0.3, 0.12, 0.26, 12], "caoba", Vector3(0, 0.12, 0))
	_q(l, "tabla", "pie_mesa", Vector3(0, 0.26, 0), NULO, "cono", [0.8, 0.8, 0.06, 24], "caoba")
	_q(l, "mantel", "tabla", Vector3(0, 0.04, 0), NULO, "cono", [0.83, 0.82, 0.03, 24], "lino")
	for k in 4: # las caídas del mantel, a los cuatro lados
		_q(l, "caida_%d" % k, "mantel", NULO, Vector3(0, 90 * k + 45, 0), "caja", [0.86, 0.34, 0.03], "lino", Vector3(0, -0.15, -0.76), Vector3(-8, 0, 0))
		_q(l, "puntilla_%d" % k, "caida_%d" % k, Vector3(0, -0.31, -0.79), NULO, "caja", [0.86, 0.07, 0.02], "encaje")
	_q(l, "plato_*", "mantel", Vector3(0.36, 0.03, 0.08), NULO, "cono", [0.12, 0.19, 0.04, 16], "loza")
	_q(l, "copa_*", "mantel", Vector3(0.3, 0.02, -0.32), NULO, "cono", [0.07, 0.012, 0.13, 10], "cristal", Vector3(0, 0.06, 0))
	_q(l, "caliz_*", "copa_*", Vector3(0, 0.12, 0), NULO, "cono", [0.03, 0.075, 0.14, 10], "vino", Vector3(0, 0.07, 0))
	_q(l, "tenedor", "mantel", Vector3(-0.6, 0.03, 0.05), Vector3(-90, 0, 0), "cono", [0.016, 0.03, 0.42, 6], "plata")
	_q(l, "cuchillo", "mantel", Vector3(0.6, 0.03, 0.05), Vector3(-90, 0, 0), "caja", [0.04, 0.44, 0.016], "plata")
	_vela(l, "0", "mantel", Vector3(0, 0.02, 0.02), NULO, 0.28)
	_q(l, "palmatoria", "mantel", Vector3(0, 0.03, 0.02), NULO, "cono", [0.12, 0.06, 0.06, 12], "plata")
	_q(l, "cuello", "cuerpo", Vector3(0, 0, -0.52), Vector3(-58, 0, 0), "cono", [0.17, 0.12, 0.42, 10], "tortuga", Vector3(0, 0.18, 0))
	_q(l, "servilleta", "cuello", Vector3(0, 0.26, -0.06), Vector3(62, 0, 0), "prisma", [0.3, 0.3, 0.04], "lino", Vector3(0, -0.12, -0.06), Vector3(0, 0, 180))
	_q(l, "cabeza", "cuello", Vector3(0, 0.42, 0), Vector3(54, 0, 0), "esfera", [0.17, 0.27], "tortuga", NULO, NULO, Vector3(0.95, 1, 1.25))
	_q(l, "pico", "cabeza", Vector3(0, -0.02, -0.16), Vector3(-104, 0, 0), "cono", [0.1, 0.02, 0.16, 8], "marfil", Vector3(0, 0.06, 0))
	_q(l, "mandibula", "cabeza", Vector3(0, -0.09, -0.06), Vector3(-92, 0, 0), "cono", [0.1, 0.04, 0.18, 8], "tortuga", Vector3(0, 0.06, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.13, 0.05, -0.1), NULO, "esfera", [0.04], "ojo")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.4, -0.04, -0.36 + 0.74 * k), Vector3(14 if k == 0 else -14, 0, 20), 0.26, 0.15, 0.12, "tortuga")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.24, 0), Vector3(-14 if k == 0 else 14, 0, -20), 0.16, 0.12, 0.15, "tortuga")
	_q(l, "colita", "cuerpo", Vector3(0, -0.04, 0.6), Vector3(108, 0, 0), "cono", [0.08, 0.01, 0.26, 7], "tortuga", Vector3(0, 0.1, 0))
	_corona(l, "mantel", Vector3(0, 0.75, 0), 0.24)


## El espejo de la antesala. El lenguado se acostó del lado del reflejo, y lo que muestra es siempre un minuto tarde.
static func _lenguado(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.06, 0), Vector3(-8, 0, 0), "cono", [0.5, 0.5, 0.07, 24], "nogal", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.5))
	_q(l, "luna", "cuerpo", Vector3(0, 0, -0.045), NULO, "cono", [0.43, 0.43, 0.03, 24], "azogue", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.52))
	_q(l, "marco", "cuerpo", Vector3(0, 0, -0.03), NULO, "toro", [0.43, 0.53], "oro", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.5))
	_q(l, "lomo", "cuerpo", Vector3(0, 0, 0.06), NULO, "esfera", [0.44, 0.22], "lomo", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.5))
	for k in 6: # la aleta corrida, partida en gajos para que ondule
		_q(l, "gajo_*%d" % k, "cuerpo", Vector3([0.3, 0.44, 0.51, 0.51, 0.44, 0.3][k], [-0.64, -0.42, -0.15, 0.15, 0.42, 0.64][k], 0.02), Vector3(0, 0, [-142, -118, -98, -82, -62, -38][k]), "prisma", [0.3, 0.2, 0.025], "membrana", Vector3(0, 0.07, 0))
	_q(l, "copete", "cuerpo", Vector3(0, 0.78, -0.03), NULO, "prisma", [0.34, 0.2, 0.07], "oro", Vector3(0, 0.05, 0))
	_q(l, "caracola", "copete", Vector3(0, 0.12, -0.02), NULO, "esfera", [0.07, 0.12], "nacar")
	_q(l, "ojo_a", "luna", Vector3(0.06, 0.4, -0.04), NULO, "esfera", [0.075, 0.12], "ojo_verde")
	_q(l, "ojo_b", "luna", Vector3(0.22, 0.3, -0.04), NULO, "esfera", [0.055, 0.09], "ojo_verde")
	_q(l, "ceja_a", "ojo_a", Vector3(0, 0.09, -0.01), Vector3(0, 0, 12), "caja", [0.16, 0.03, 0.05], "lomo")
	_q(l, "ceja_b", "ojo_b", Vector3(0, 0.07, -0.01), Vector3(0, 0, -20), "caja", [0.13, 0.03, 0.05], "lomo")
	_q(l, "boca", "luna", Vector3(-0.14, 0.22, -0.02), Vector3(0, 0, 28), "caja", [0.2, 0.035, 0.03], "coral")
	_q(l, "rajadura_0", "luna", Vector3(-0.1, -0.2, -0.018), Vector3(0, 0, 24), "caja", [0.012, 0.5, 0.01], "hueco")
	_q(l, "rajadura_1", "luna", Vector3(0.06, -0.28, -0.018), Vector3(0, 0, -44), "caja", [0.01, 0.32, 0.01], "hueco")
	_q(l, "cola_0", "cuerpo", Vector3(0, -0.72, 0.03), Vector3(14, 0, 0), "cono", [0.07, 0.15, 0.2, 9], "lomo", Vector3(0, -0.06, 0), NULO, Vector3(1, 1, 0.4))
	_q(l, "cola_1", "cola_0", Vector3(0, -0.14, 0), Vector3(16, 0, 0), "prisma", [0.36, 0.24, 0.03], "membrana", Vector3(0, -0.06, 0))
	_corona(l, "copete", Vector3(0, 0.36, 0), 0.2)


## Un frac y un vestido que siguieron solos cuando se fueron sus dueños. Bailan mejor así: ya nadie se pisa.
static func _pareja(l: Array) -> void:
	_q(l, "eje", "raiz", Vector3(0, 0.0, 0), NULO, "cono", [0.34, 0.34, 0.02, 18], "agua", Vector3(0, 0.03, 0))
	_q(l, "falda", "eje", Vector3(0, 0.96, -0.24), NULO, "cono", [0.56, 0.12, 0.9, 16], "seda_verde", Vector3(0, -0.42, 0))
	_q(l, "volado_0", "falda", Vector3(0, -0.42, 0), NULO, "toro", [0.32, 0.4], "encaje")
	_q(l, "volado_1", "falda", Vector3(0, -0.8, 0), NULO, "toro", [0.5, 0.58], "encaje")
	_q(l, "talle_a", "falda", Vector3(0, 0, 0), Vector3(-7, 0, 0), "cono", [0.12, 0.18, 0.42, 12], "seda_verde", Vector3(0, 0.2, 0), NULO, Vector3(1, 1, 0.75))
	_q(l, "escote", "talle_a", Vector3(0, 0.4, 0), NULO, "toro", [0.13, 0.19], "encaje", NULO, NULO, Vector3(1, 1, 0.75))
	_q(l, "cuello_a", "talle_a", Vector3(0, 0.4, 0), NULO, "cono", [0.05, 0.045, 0.16, 8], "agua", Vector3(0, 0.06, 0))
	_q(l, "cara_a", "cuello_a", Vector3(0, 0.26, 0), Vector3(-4, 0, 10), "esfera", [0.12, 0.3], "agua")
	_q(l, "peluca", "cara_a", Vector3(0, 0.12, 0.05), NULO, "cono", [0.13, 0.08, 0.34, 10], "pluma", Vector3(0, 0.1, 0))
	_q(l, "antifaz_a", "cara_a", Vector3(0, 0.03, -0.1), NULO, "caja", [0.22, 0.08, 0.05], "oro")
	_q(l, "ojoa_*", "antifaz_a", Vector3(0.05, 0, -0.03), NULO, "esfera", [0.022], "ojo_coral")
	_q(l, "cadera", "eje", Vector3(0, 0.94, 0.26), NULO, "cono", [0.13, 0.14, 0.16, 10], "pano_negro")
	_tramo(l, "muslo_*", "cadera", Vector3(0.08, -0.04, 0), Vector3(3, 0, 2), 0.46, 0.085, 0.07, "pano_negro")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.45, 0), Vector3(-6, 0, -2), 0.38, 0.07, 0.055, "pano_negro")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.4, -0.04), Vector3(3, 0, 0), "caja", [0.09, 0.07, 0.24], "laca")
	_q(l, "talle_b", "cadera", Vector3(0, 0.06, 0), Vector3(4, 0, 0), "cono", [0.14, 0.22, 0.52, 12], "pano_negro", Vector3(0, 0.25, 0), NULO, Vector3(1, 1, 0.7))
	_q(l, "pechera", "talle_b", Vector3(0, 0.3, -0.12), NULO, "prisma", [0.2, 0.4, 0.06], "lino", NULO, Vector3(0, 0, 180))
	_q(l, "colafrac_*", "talle_b", Vector3(0.07, 0.02, 0.12), Vector3(10, 0, 3), "caja", [0.12, 0.66, 0.03], "pano_negro", Vector3(0, -0.3, 0))
	_q(l, "cuello_b", "talle_b", Vector3(0, 0.5, 0), NULO, "cono", [0.09, 0.09, 0.09, 10], "lino", Vector3(0, 0.03, 0))
	_q(l, "cara_b", "cuello_b", Vector3(0, 0.2, 0), Vector3(-4, 0, -10), "esfera", [0.12, 0.3], "agua")
	_q(l, "antifaz_b", "cara_b", Vector3(0, 0.03, 0.1), NULO, "caja", [0.22, 0.07, 0.05], "plata")
	_q(l, "ojob_*", "antifaz_b", Vector3(0.05, 0, 0.03), NULO, "esfera", [0.022], "ojo_verde")
	_q(l, "bicornio", "cara_b", Vector3(0, 0.14, 0), NULO, "prisma", [0.44, 0.18, 0.12], "pano_negro", Vector3(0, 0.05, 0))
	# una mano en el talle del otro y la otra agarrada en alto, al costado
	_q(l, "brazoa", "talle_a", Vector3(0.16, 0.36, 0), Vector3(-6, 0, -66), "cono", [0.045, 0.04, 0.5, 8], "raso", Vector3(0, 0.23, 0))
	_q(l, "brazob", "talle_b", Vector3(0.2, 0.42, 0), Vector3(-84, 0, -34), "cono", [0.07, 0.05, 0.74, 8], "pano_negro", Vector3(0, 0.36, 0))
	_q(l, "enlace", "brazoa", Vector3(0, 0.5, 0), NULO, "esfera", [0.07], "lino")
	_q(l, "abrazoa", "talle_a", Vector3(-0.15, 0.36, 0), Vector3(82, 26, 0), "cono", [0.045, 0.035, 0.46, 8], "raso", Vector3(0, 0.22, 0))
	_q(l, "abrazob", "talle_b", Vector3(-0.2, 0.36, -0.02), Vector3(-94, -26, 0), "cono", [0.07, 0.05, 0.46, 8], "pano_negro", Vector3(0, 0.22, 0))
	_corona(l, "cara_a", Vector3(0, 0.55, 0.05), 0.17)


## El gramófono que trajeron de un naufragio más nuevo. Reproduce una sola pieza, y siempre le falta el final.
static func _nautilo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.26, 0), NULO, "esfera", [0.34, 0.36], "vientre", NULO, NULO, Vector3(1, 1, 1.5))
	_q(l, "manto", "cuerpo", Vector3(0, -0.14, 0), NULO, "cono", [0.42, 0.34, 0.12, 14], "coral", NULO, NULO, Vector3(1, 1, 1.4))
	_q(l, "concha", "cuerpo", Vector3(0, 0.52, 0.16), NULO, "cono", [0.52, 0.52, 0.34, 20], "nacar", NULO, Vector3(0, 0, 90))
	_q(l, "vuelta_0", "concha", NULO, NULO, "toro", [0.36, 0.56], "cascara", NULO, Vector3(0, 0, 90))
	_q(l, "vuelta_1", "concha", Vector3(0, 0.02, 0.04), NULO, "cono", [0.3, 0.3, 0.42, 16], "nacar", NULO, Vector3(0, 0, 90))
	for k in 5: # las franjas
		_q(l, "franja_%d" % k, "concha", NULO, Vector3(-30 + 42 * k, 0, 0), "caja", [0.37, 0.2, 0.06], "cascara", Vector3(0, 0.44, 0))
	_q(l, "disco_*", "concha", Vector3(0.23, 0, 0.04), NULO, "cono", [0.24, 0.24, 0.03, 20], "laca", NULO, Vector3(0, 0, 90))
	_q(l, "etiqueta_*", "disco_*", Vector3(0.02, 0, 0), NULO, "cono", [0.08, 0.08, 0.02, 12], "terciopelo", NULO, Vector3(0, 0, 90))
	_q(l, "codo", "concha", Vector3(0, 0.42, 0.04), Vector3(-16, 0, 0), "cono", [0.07, 0.05, 0.36, 10], "oro", Vector3(0, 0.17, 0))
	_q(l, "codo_1", "codo", Vector3(0, 0.34, 0), Vector3(-52, 0, 0), "cono", [0.055, 0.09, 0.28, 10], "oro", Vector3(0, 0.12, 0))
	_q(l, "bocina", "codo_1", Vector3(0, 0.24, 0), Vector3(-18, 0, 0), "cono", [0.09, 0.42, 0.5, 18], "oro", Vector3(0, 0.24, 0))
	_q(l, "garganta", "bocina", Vector3(0, 0.485, 0), NULO, "cono", [0.36, 0.38, 0.03, 18], "hueco")
	_q(l, "labio", "bocina", Vector3(0, 0.49, 0), NULO, "toro", [0.39, 0.45], "oro_verde")
	_q(l, "manivela", "concha", Vector3(0.24, -0.26, 0.1), Vector3(0, 0, -90), "cono", [0.02, 0.02, 0.22, 6], "hierro", Vector3(0, 0.08, 0))
	_q(l, "mango", "manivela", Vector3(0, 0.18, 0), Vector3(90, 0, 0), "cono", [0.018, 0.03, 0.2, 7], "caoba", Vector3(0, 0.08, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.42), NULO, "esfera", [0.24, 0.36], "vientre")
	_q(l, "capucha", "cabeza", Vector3(0, 0.14, 0.02), Vector3(16, 0, 0), "esfera", [0.24, 0.16], "cascara")
	_q(l, "ojo_*", "cabeza", Vector3(0.2, 0.05, -0.08), NULO, "esfera", [0.07], "ojo")
	_q(l, "pupila_*", "ojo_*", Vector3(0.05, 0, -0.03), NULO, "esfera", [0.028], "hueco")
	for k in 4:
		_q(l, "bigote_*%d" % k, "cabeza", Vector3(0.05 + 0.04 * k, -0.05 - 0.02 * (k % 2), -0.18), Vector3(-104, -10 - 13 * k, 0), "cono", [0.045, 0.028, 0.3, 7], "vientre", Vector3(0, 0.13, 0))
		_q(l, "zarcillo_*%d" % k, "bigote_*%d" % k, Vector3(0, 0.27, 0), Vector3(34, 0, 0), "cono", [0.028, 0.006, 0.28, 6], "coral", Vector3(0, 0.12, 0))
	_q(l, "pua", "cabeza", Vector3(0, -0.02, -0.2), Vector3(-80, 0, 0), "cono", [0.03, 0.003, 0.4, 6], "plata", Vector3(0, 0.18, 0))
	_corona(l, "concha", Vector3(0, 0.95, 0.35), 0.2)


## Copa de brindis de un litro y medio. La anémona brinda por cualquier cosa, y después brinda por haber brindado.
static func _copa(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.04, 0), NULO, "cono", [0.42, 0.36, 0.06, 22], "cristal")
	_q(l, "realce", "pie", Vector3(0, 0.05, 0), NULO, "cono", [0.3, 0.05, 0.1, 16], "cristal")
	_q(l, "tallo", "pie", Vector3(0, 0.06, 0), NULO, "cono", [0.045, 0.04, 0.58, 10], "cristal", Vector3(0, 0.28, 0))
	_q(l, "nudo", "tallo", Vector3(0, 0.3, 0), NULO, "esfera", [0.08, 0.12], "oro")
	_q(l, "cuerpo", "tallo", Vector3(0, 0.56, 0), NULO, "cono", [0.08, 0.4, 0.34, 20], "cristal", Vector3(0, 0.17, 0))
	_q(l, "caliz", "cuerpo", Vector3(0, 0.34, 0), NULO, "cono", [0.4, 0.44, 0.28, 20], "cristal", Vector3(0, 0.14, 0))
	_q(l, "vino", "cuerpo", Vector3(0, 0.3, 0), NULO, "cono", [0.32, 0.4, 0.22, 20], "vino", Vector3(0, 0.02, 0))
	_q(l, "borde", "caliz", Vector3(0, 0.28, 0), NULO, "toro", [0.41, 0.46], "oro")
	_q(l, "anemona", "cuerpo", Vector3(0, 0.38, 0), NULO, "cono", [0.22, 0.32, 0.3, 14], "coral", Vector3(0, 0.12, 0))
	_q(l, "boca", "anemona", Vector3(0, 0.28, 0), NULO, "toro", [0.08, 0.17], "ventosa")
	_q(l, "ojo_*", "cuerpo", Vector3(0.14, 0.3, -0.33), NULO, "esfera", [0.06], "ojo_coral")
	for k in 5: # la corona de tentáculos: dos vueltas
		_q(l, "dedo_*%d" % k, "anemona", Vector3(0.24 * sin(deg_to_rad(18 + 36 * k)), 0.24, -0.24 * cos(deg_to_rad(18 + 36 * k))), Vector3(0, 90 - (18 + 36 * k), -38), "cono", [0.045, 0.03, 0.3, 7], "coral", Vector3(0, 0.13, 0))
		_q(l, "yema_*%d" % k, "dedo_*%d" % k, Vector3(0, 0.28, 0), Vector3(0, 0, -24), "cono", [0.03, 0.045, 0.2, 7], "ventosa", Vector3(0, 0.08, 0))
	_q(l, "rodaja", "borde", Vector3(-0.36, 0.06, -0.24), Vector3(0, 34, 0), "cono", [0.13, 0.13, 0.03, 14], "cera", NULO, Vector3(90, 0, 0))
	_q(l, "escudo", "caliz", Vector3(0, 0.1, -0.41), NULO, "caja", [0.14, 0.16, 0.03], "oro")
	_corona(l, "anemona", Vector3(0, 0.85, 0), 0.24)


## El mayordomo. Es el único que sabe que la fiesta terminó, y no piensa ser él quien se lo diga a la señora.
static func _morsa(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.62, 0), NULO, "esfera", [0.46, 0.7], "morsa")
	_tramo(l, "muslo_*", "cadera", Vector3(0.22, -0.16, 0), Vector3(4, 0, 4), 0.26, 0.19, 0.15, "pano_negro")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.24, 0), Vector3(-6, 0, -4), 0.18, 0.15, 0.13, "pano_negro")
	_q(l, "aleton_*", "pierna_*", Vector3(0, -0.17, -0.08), Vector3(2, 0, 0), "caja", [0.26, 0.07, 0.42], "morsa")
	_q(l, "torso", "cadera", Vector3(0, 0.2, 0), Vector3(-4, 0, 0), "esfera", [0.5, 0.98], "morsa", Vector3(0, 0.3, 0))
	_q(l, "chaleco", "torso", Vector3(0, 0.22, -0.1), NULO, "esfera", [0.44, 0.84], "lino")
	_q(l, "frac_*", "torso", Vector3(0.22, 0.34, 0.06), Vector3(0, 0, 4), "esfera", [0.33, 0.86], "pano_negro")
	_q(l, "faldon_*", "torso", Vector3(0.16, 0.02, 0.36), Vector3(14, 0, 4), "caja", [0.26, 0.66, 0.04], "pano_negro", Vector3(0, -0.28, 0))
	for k in 3:
		_q(l, "boton_%d" % k, "chaleco", Vector3(0, 0.2 - 0.17 * k, -0.43 + 0.02 * absi(k - 1)), NULO, "esfera", [0.03], "oro")
	_q(l, "monio", "torso", Vector3(0, 0.68, -0.34), NULO, "caja", [0.12, 0.09, 0.1], "laca")
	_q(l, "ala_monio_*", "monio", Vector3(0.1, 0, 0), Vector3(0, 0, 90), "prisma", [0.16, 0.16, 0.05], "laca")
	_q(l, "cabeza", "torso", Vector3(0, 0.84, -0.06), NULO, "esfera", [0.31, 0.56], "morsa")
	_q(l, "belfo_*", "cabeza", Vector3(0.1, -0.08, -0.25), NULO, "esfera", [0.14, 0.22], "vientre")
	_q(l, "nariz", "cabeza", Vector3(0, 0.02, -0.33), NULO, "esfera", [0.07, 0.09], "laca")
	_q(l, "colmillo_*", "belfo_*", Vector3(0.0, -0.06, -0.06), Vector3(-6, 0, 3), "cono", [0.012, 0.04, 0.44, 8], "colmillo", Vector3(0, -0.2, 0))
	_q(l, "bigote_*", "belfo_*", Vector3(0.06, 0.02, -0.09), Vector3(0, -20, -64), "prisma", [0.06, 0.34, 0.05], "pluma", Vector3(0, 0.12, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.14, 0.1, -0.25), NULO, "esfera", [0.036], "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.14, 0.18, -0.25), Vector3(0, 0, -14), "caja", [0.15, 0.04, 0.06], "pluma")
	_q(l, "raya", "cabeza", Vector3(0, 0.25, 0.02), NULO, "caja", [0.3, 0.06, 0.34], "laca")
	_q(l, "brazo_*", "torso", Vector3(0.44, 0.56, 0), Vector3(-6, 0, 20), "cono", [0.13, 0.15, 0.42, 9], "pano_negro", Vector3(0, -0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(66, 0, -14), "cono", [0.1, 0.13, 0.38, 9], "pano_negro", Vector3(0, -0.16, 0))
	_q(l, "aleta_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "esfera", [0.12, 0.26], "lino", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "bandeja", "aleta_d", Vector3(0, -0.06, -0.1), Vector3(-62, 0, 0), "cono", [0.36, 0.42, 0.05, 20], "plata")
	_q(l, "campana_plato", "bandeja", Vector3(0, 0.04, 0), NULO, "esfera", [0.24, 0.34], "plata")
	_q(l, "perilla", "campana_plato", Vector3(0, 0.19, 0), NULO, "esfera", [0.04], "oro")
	_q(l, "servilleta", "antebrazo_i", Vector3(0, -0.2, -0.1), Vector3(-64, 0, 0), "caja", [0.26, 0.42, 0.03], "lino", Vector3(0, -0.14, 0))
	_corona(l, "cabeza", Vector3(0, 0.58, 0), 0.22)


## La polvera del tocador grande. Se infla cuando se ofende, y se ofende cuando no la miran.
static func _globo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.08, 0), NULO, "esfera", [0.42, 0.72], "escama_rosa")
	_q(l, "panza", "cuerpo", Vector3(0, -0.1, -0.02), NULO, "esfera", [0.39, 0.6], "vientre")
	_q(l, "estuche", "cuerpo", Vector3(0, 0.02, 0), NULO, "toro", [0.39, 0.46], "oro")
	_q(l, "bisagra", "cuerpo", Vector3(0, 0.1, 0.42), NULO, "cono", [0.045, 0.045, 0.24, 8], "oro_verde", NULO, Vector3(0, 0, 90))
	_q(l, "tapa", "bisagra", Vector3(0, 0.02, 0.02), Vector3(72, 0, 0), "cono", [0.42, 0.42, 0.06, 22], "oro", Vector3(0, 0, -0.42))
	_q(l, "espejito", "tapa", Vector3(0, -0.035, -0.42), NULO, "cono", [0.35, 0.35, 0.02, 22], "azogue")
	_q(l, "monograma", "tapa", Vector3(0, 0.04, -0.42), NULO, "cono", [0.13, 0.13, 0.03, 6], "nacar")
	_q(l, "talco", "cuerpo", Vector3(0, 0.26, -0.02), NULO, "esfera", [0.33, 0.28], "polvo")
	_q(l, "cisne", "talco", Vector3(0.06, 0.14, -0.04), Vector3(0, 0, -14), "esfera", [0.19, 0.2], "pluma", Vector3(0, 0.05, 0))
	_q(l, "lazo", "cisne", Vector3(0, 0.15, 0), NULO, "toro", [0.03, 0.06], "terciopelo", Vector3(0, 0.02, 0), Vector3(90, 0, 0))
	_q(l, "boca", "cuerpo", Vector3(0, -0.06, -0.4), NULO, "toro", [0.04, 0.1], "coral", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cuerpo", Vector3(0.24, 0.12, -0.31), NULO, "esfera", [0.09], "ojo")
	_q(l, "pupila_*", "ojo_*", Vector3(0.02, 0, -0.07), NULO, "esfera", [0.035], "hueco")
	for k in 6: # las púas, que son horquillas
		_q(l, "pua_*%d" % k, "cuerpo", Vector3([0.38, 0.4, 0.36, 0.26, 0.28, 0.16][k], [-0.02, -0.1, -0.12, -0.24, -0.24, -0.3][k], [-0.16, 0.06, 0.24, -0.14, 0.12, 0.0][k]), Vector3([-16, 0, 20, -20, 16, 0][k], 0, [-84, -100, -104, -132, -134, -158][k]), "cono", [0.03, 0.004, 0.2, 6], "marfil", Vector3(0, 0.08, 0))
	_q(l, "aleta_*", "cuerpo", Vector3(0.4, 0.04, 0.08), Vector3(0, 20, -78), "prisma", [0.22, 0.26, 0.025], "membrana", Vector3(0, 0.1, 0))
	_q(l, "cola", "cuerpo", Vector3(0, -0.04, 0.38), Vector3(94, 0, 0), "cono", [0.11, 0.05, 0.22, 8], "escama_rosa", Vector3(0, 0.08, 0))
	_q(l, "timon", "cola", Vector3(0, 0.18, 0), NULO, "prisma", [0.28, 0.24, 0.025], "membrana", Vector3(0, 0.06, 0), Vector3(180, 90, 0))
	_corona(l, "cisne", Vector3(0, 0.45, 0), 0.18)


## El biombo del cuarto de vestir. Detrás siempre hay alguien cambiándose. Ese alguien es el biombo.
static func _biombo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.08, 0), NULO, "cono", [0.045, 0.045, 1.9, 8], "laca")
	for k in 2: # dos hojas para cada lado, en zigzag
		var p := "cuerpo" if k == 0 else "hoja_*0"
		var y := 34.0 if k == 0 else -68.0
		_q(l, "hoja_*%d" % k, p, Vector3(0.02, 0, 0) if k == 0 else Vector3(0.6, 0, 0), Vector3(0, y, 0), "caja", [0.58, 1.74, 0.05], "laca", Vector3(0.3, 0, 0))
		_q(l, "seda_*%d" % k, "hoja_*%d" % k, Vector3(0.3, 0.02, 0), NULO, "caja", [0.47, 1.46, 0.07], "raso" if k == 0 else "seda_verde")
		_q(l, "friso_*%d" % k, "hoja_*%d" % k, Vector3(0.3, 0.88, 0), NULO, "caja", [0.58, 0.07, 0.09], "oro")
		_q(l, "zocalo_*%d" % k, "hoja_*%d" % k, Vector3(0.3, -0.86, 0), NULO, "caja", [0.58, 0.07, 0.09], "oro")
		_q(l, "pata_*%d" % k, "hoja_*%d" % k, Vector3(0.3 + 0.2 * k, -0.88, 0), NULO, "cono", [0.045, 0.075, 0.2, 8], "oro", Vector3(0, -0.09, 0))
		_q(l, "rama_*%d" % k, "seda_*%d" % k, Vector3(-0.06, -0.2, -0.045), Vector3(0, 0, -16), "caja", [0.03, 0.9, 0.02], "coral")
		_q(l, "flor_*%d" % k, "rama_*%d" % k, Vector3(0.05, 0.42, 0), NULO, "esfera", [0.08, 0.05], "nacar", NULO, Vector3(90, 0, 0))
		_q(l, "perla_*%d" % k, "rama_*%d" % k, Vector3(-0.05, 0.12, 0), NULO, "esfera", [0.05, 0.04], "terciopelo", NULO, Vector3(90, 0, 0))
	_q(l, "remate", "cuerpo", Vector3(0, 0.98, 0), NULO, "esfera", [0.1, 0.18], "nacar")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.5, -0.02), NULO, "esfera", [0.15, 0.42], "hueco", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "ojo_*", "cabeza", Vector3(0.06, 0.06, -0.07), Vector3(0, 0, 14), "esfera", [0.03, 0.08], "ojo_verde")
	_q(l, "dedos_*", "hoja_*1", Vector3(0.6, 0.18, 0), Vector3(0, 0, 0), "caja", [0.08, 0.2, 0.12], "lino")
	_q(l, "bata", "hoja_d1", Vector3(0.36, 0.86, 0.07), Vector3(4, 0, 6), "caja", [0.36, 0.86, 0.05], "terciopelo_azul", Vector3(0, -0.4, 0))
	_q(l, "media", "hoja_i0", Vector3(-0.34, 0.9, -0.06), Vector3(0, 0, -5), "caja", [0.09, 0.7, 0.03], "encaje", Vector3(0, -0.32, 0))
	_corona(l, "remate", Vector3(0, 0.25, 0), 0.2)


## El guardarropa del ala sur, donde una ballena chica buscó un lugar tranquilo. Come abrigos. Prefiere los de piel.
static func _armario(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.34, 0.1), NULO, "caja", [1.5, 1.9, 0.9], "nogal")
	_q(l, "cornisa", "cuerpo", Vector3(0, 1.0, 0), NULO, "caja", [1.72, 0.14, 1.06], "caoba")
	_q(l, "fronton", "cornisa", Vector3(0, 0.22, -0.1), NULO, "prisma", [1.3, 0.34, 0.5], "caoba")
	_q(l, "chorro", "fronton", Vector3(0, 0.16, 0), NULO, "cono", [0.06, 0.14, 0.34, 10], "tul", Vector3(0, 0.14, 0))
	_q(l, "zocalo", "cuerpo", Vector3(0, -0.98, 0), NULO, "caja", [1.66, 0.16, 1.02], "caoba")
	_q(l, "garganta", "cuerpo", Vector3(0, 0.02, -0.42), NULO, "caja", [1.26, 1.66, 0.12], "hueco")
	_q(l, "lengua", "cuerpo", Vector3(0, -0.76, -0.38), Vector3(0, 0, 0), "esfera", [0.4, 0.26], "ventosa", Vector3(0, 0, -0.1), NULO, Vector3(1, 1, 1.0))
	for k in 5: # las barbas de la ballena cuelgan del barral, entre los abrigos
		_q(l, "barba_%d" % k, "cuerpo", Vector3(-0.48 + 0.24 * k, 0.8, -0.46), NULO, "prisma", [0.2, 0.5 + 0.16 * (k % 2), 0.05], "marfil", Vector3(0, -0.26, 0), Vector3(0, 0, 180))
	_q(l, "hoja_*", "cuerpo", Vector3(0.75, 0, -0.45), Vector3(0, -38, 0), "caja", [0.74, 1.72, 0.07], "caoba", Vector3(-0.37, 0, 0))
	_q(l, "luna_*", "hoja_*", Vector3(-0.37, 0.12, -0.04), NULO, "caja", [0.5, 1.2, 0.02], "azogue")
	_q(l, "moldura_*", "hoja_*", Vector3(-0.37, -0.66, -0.045), NULO, "caja", [0.54, 0.24, 0.03], "oro")
	_q(l, "tirador_*", "hoja_*", Vector3(-0.68, -0.1, -0.07), NULO, "toro", [0.03, 0.06], "oro", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "cuerpo", Vector3(0.77, 0.42, -0.16), NULO, "esfera", [0.1, 0.17], "ojo_verde")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.1, 0), NULO, "caja", [0.14, 0.09, 0.26], "lomo")
	_q(l, "aleta_*", "cuerpo", Vector3(0.75, -0.42, 0.08), Vector3(0, 14, 36), "esfera", [0.17, 0.84], "lomo", Vector3(0, -0.36, 0), NULO, Vector3(0.5, 1, 1.4))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "zocalo", Vector3(0.56, -0.04, -0.32 + 0.66 * k), NULO, 0.3, 0.15, 0.09, "caoba")
	_q(l, "lomo", "cuerpo", Vector3(0, -0.1, 0.5), NULO, "esfera", [0.6, 1.3], "lomo", NULO, NULO, Vector3(1, 1, 0.8))
	for k in 3:
		_q(l, "cola_%d" % k, "lomo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, -0.3, 0.3) if k == 0 else Vector3(0, 0.4, 0), Vector3(100, 0, 0) if k == 0 else Vector3(-26, 0, 0), "cono", [0.36 - 0.1 * k, 0.26 - 0.09 * k, 0.46, 11], "lomo", Vector3(0, 0.2, 0))
	_q(l, "timon_*", "cola_2", Vector3(0.02, 0.36, 0), Vector3(0, 0, -62), "prisma", [0.3, 0.62, 0.08], "lomo", Vector3(0, 0.24, 0))
	for k in 2:
		_q(l, "abrigo_%d" % k, "cuerpo", Vector3(-0.3 + 0.62 * k, 0.7, -0.36), Vector3(-4, 0, 0), "caja", [0.3, 0.98, 0.18], "terciopelo" if k == 0 else "terciopelo_azul", Vector3(0, -0.5, -0.02))
	_corona(l, "fronton", Vector3(0, 0.55, 0), 0.3)


# --- Andares ---

## Lo mismo para los dos lados, espejado. Con `corrido` el izquierdo va atrasado esa parte del ciclo.
static func _par(n: String, v: Vector3, fase := 0.0, veces := 1, corrido := 0.0) -> Array:
	return [[n.replace("*", "d"), v, fase, veces], [n.replace("*", "i"), Vector3(v.x, -v.y, -v.z), fase + corrido, veces]]

## Una fila de piezas a los dos lados (nombre_i0, nombre_d0…) que ondula de adelante para atrás.
static func _fila(n: String, cuantas: int, v: Vector3, atraso: float) -> Array:
	var o := []
	for k in cuantas:
		o += _par(n + str(k), v, k * atraso)
	return o

## Las cañas acompañan a las patas: se doblan cuando la pata está en el aire.
static func _canas(pares: int, v: Vector3) -> Array:
	var o := []
	for k in pares:
		o += _par("cana_*%d" % k, v, 0.25 if k % 2 == 0 else 0.75, 1, 0.5)
	return o

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"arana_caireles": # en puntas y tintineando: cada cairel llega un poco después que su pata
			var tintinea := func(a: float) -> Array:
				return _fila("cairel_*", 4, Vector3(a, 0, a * 0.6), 0.13) + _onda("cadena_%d", 3, Vector3(a * 0.5, 0, a), 0.15)
			return {
				"idle": [2.6, tintinea.call(12.0) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 1], ["cuerpo", Vector3(0, 6, 2), 0.0, 1], ["cabeza", Vector3(6, 10, 0), 0.2, 1]] + _par("quelicero_*", Vector3(10, 0, 0), 0.0, 3)],
				"walk": [0.9, tintinea.call(20.0) + _pasos(4, Vector3(16, 0, 7)) + _canas(4, Vector3(0, 0, 9)) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
				"run": [0.46, tintinea.call(32.0) + _pasos(4, Vector3(26, 0, 5)) + _canas(4, Vector3(0, 0, 6)) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cuerpo", Vector3(-3, 0, 3), 0.0, 1]]],
			}
		&"pulpo_candelabro": # los brazos quietos para que no se apaguen las velas; de la cintura para abajo, un lío
			var lleva := func(a: float) -> Array:
				return _par("antebrazo_*", Vector3(a, 0, a), 0.1, 1, 0.5) + _par("candelabro_*", Vector3(-a, 0, -a), 0.1, 1, 0.5)
			return {
				"idle": [3.2, lleva.call(5.0) + _fila("rulo_*", 3, Vector3(0, 0, 26), 0.2) + [["manto", Vector3(4, 0, 3), 0.0, 1], ["manto", "e", 0.06, 0.0, 1], ["sifon", Vector3(8, 0, 0), 0.0, 2]]],
				"walk": [1.2, lleva.call(4.0) + _pasos(3, Vector3(24, 0, 6)) + _fila("rulo_*", 3, Vector3(0, 0, 38), 0.33) + [["manto", Vector3(6, 0, 5), 0.2, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.6, lleva.call(9.0) + _pasos(3, Vector3(38, 0, 8)) + _fila("rulo_*", 3, Vector3(0, 0, 50), 0.33) + [["manto", Vector3(12, 0, 0), 0.0, 2], ["cuerpo", Vector3(-5, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2]]],
			}
		&"cangrejo_sopera": # de costado, con la tapa golpeteando como olla al fuego
			var hierve := func(a: float) -> Array:
				return [["tapa", Vector3(a, 0, 0), 0.0, 3], ["vapor_0", "p", Vector3(0.03, 0.14, 0), 0.0, 1], ["vapor_1", "p", Vector3(0.03, 0.18, 0), 0.3, 1], ["vapor_2", "p", Vector3(0.03, 0.22, 0), 0.6, 1]] + _par("peduncu_*", Vector3(6, 0, a * 3.0), 0.0, 1, 0.4)
			return {
				"idle": [2.4, hierve.call(3.0) + [["cucharon", Vector3(8, 0, 12), 0.0, 1], ["dedo", Vector3(0, 0, 14), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1]]],
				"walk": [0.8, hierve.call(5.0) + _pasos(3, Vector3(5, 0, 10)) + _canas(3, Vector3(0, 0, 8)) + [["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["cuerpo", "p", Vector3(0.05, 0.03, 0), 0.0, 2]]],
				"run": [0.4, hierve.call(9.0) + _pasos(3, Vector3(10, 0, 14)) + _canas(3, Vector3(0, 0, 12)) + [["cuerpo", Vector3(0, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0.08, 0.05, 0), 0.0, 2], ["antebrazo_d", Vector3(0, 0, 16), 0.0, 1]]],
			}
		&"raya_alfombra": # la onda le entra por el hocico y le sale por los flecos
			var ondea := func(a: float) -> Array:
				return _par("ala_*", Vector3(a * 0.3, 0, a), 0.0) + _par("punta_*", Vector3(0, 0, a * 1.4), 0.86) + _onda("cola_%d", 4, Vector3(a * 0.5, 0, a * 0.7), 0.12) + _onda("fleco_%d", 5, Vector3(a * 1.2, 0, 0), 0.2)
			return {
				"idle": [2.8, ondea.call(10.0) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.25, 1], ["hocico", Vector3(8, 0, 0), 0.1, 1]]],
				"walk": [1.5, ondea.call(20.0) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.25, 1], ["cuerpo", Vector3(5, 0, 3), 0.0, 1]]],
				"run": [0.7, ondea.call(30.0) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.25, 1], ["cuerpo", Vector3(8, 0, 0), 0.1, 1], ["hocico", Vector3(12, 0, 0), 0.2, 1]]],
			}
		&"morena_cortina": # camina corriéndose por el barral, paño por paño
			var corre := func(a: float) -> Array:
				return _fila("pliegue_*", 4, Vector3(a, 0, a * 0.5), 0.14) + _onda("onda_%d", 5, Vector3(a, 0, a), 0.2) + _par("borlon_*", Vector3(a * 1.5, 0, a * 2.0), 0.2)
			var acecha := func(a: float) -> Array:
				return _onda("cuello_%d", 4, Vector3(a, a * 1.3, 0), 0.18) + [["mandibula", Vector3(-10, 0, 0), 0.0, 2]]
			return {
				"idle": [3.4, corre.call(2.5) + acecha.call(6.0) + [["cabeza", Vector3(0, 14, 8), 0.4, 1]]],
				"walk": [1.3, corre.call(8.0) + acecha.call(5.0) + [["barral", Vector3(0, 6, 3), 0.0, 1], ["barral", "p", Vector3(0.05, 0.02, 0), 0.0, 1]]],
				"run": [0.7, corre.call(13.0) + acecha.call(8.0) + [["barral", Vector3(-6, 8, 5), 0.0, 1], ["barral", "p", Vector3(0.06, 0.05, 0), 0.0, 2]]],
			}
		&"lacayo_percha": # tieso, con el paso de quien lleva bandeja aunque no la lleve
			return {
				"idle": [3.0, [["torso", Vector3(2, 0, 2), 0.0, 1], ["garfio_0", Vector3(0, 24, 0), 0.0, 1], ["galera", Vector3(8, 0, 6), 0.2, 1], ["antebrazo_i", Vector3(8, 0, 0), 0.0, 1]] + _par("faldon_*", Vector3(4, 0, 2), 0.2)],
				"walk": [1.0, _bipedo(26, 10) + [["cadera", "p", Vector3(0, 0.04, 0), 0.0, 2], ["torso", Vector3(0, 7, 0), 0.0, 1], ["galera", Vector3(6, 0, 4), 0.1, 2], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(8, 0, 0), 0.0, 1]] + _par("faldon_*", Vector3(12, 0, 0), 0.1, 1, 0.5)],
				"run": [0.58, _bipedo(42, 26) + [["cadera", "p", Vector3(0, 0.08, 0), 0.0, 2], ["torso", Vector3(-10, 10, 0), 0.0, 1], ["galera", Vector3(14, 0, 8), 0.1, 2], ["garfio_0", Vector3(12, 0, 0), 0.0, 2], ["brazo_i", Vector3(40, 0, 0), 0.5, 1], ["brazo_d", Vector3(40, 0, 0), 0.0, 1]] + _par("faldon_*", Vector3(24, 0, 4), 0.1, 1, 0.5)],
			}
		&"caballito_trono": # el trono galopa en silla; el caballito se deja llevar, como corresponde
			var reina := func(a: float) -> Array:
				return _onda("cola_%d", 4, Vector3(a, 0, 0), 0.15) + [["cuello", Vector3(a, 0, 0), 0.0, 1], ["hocico", Vector3(-a * 0.5, 0, 0), 0.2, 1], ["aleta", Vector3(0, 0, a * 4.0), 0.0, 3]]
			return {
				"idle": [3.6, reina.call(5.0) + [["cabeza", Vector3(0, 20, 0), 0.0, 1], ["respaldo", Vector3(1, 0, 0), 0.0, 1]]],
				"walk": [1.2, reina.call(6.0) + _pasos(2, Vector3(16, 0, 0)) + _canas(2, Vector3(12, 0, 0)) + [["cuerpo", Vector3(0, 0, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
				"run": [0.6, reina.call(9.0) + _par("pata_*0", Vector3(30, 0, 0), 0.0) + _par("pata_*1", Vector3(30, 0, 0), 0.45) + _par("cana_*0", Vector3(18, 0, 0), 0.25) + _par("cana_*1", Vector3(18, 0, 0), 0.7) + [["cuerpo", Vector3(9, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.13, 0), 0.0, 1]]],
			}
		&"langosta_clavecin": # toca mientras anda: las teclas bajan solas y la tapa marca el compás
			var toca := func(a: float) -> Array:
				return [["tecla_i", "p", Vector3(0, -0.02, 0), 0.0, 3], ["tecla_d", "p", Vector3(0, -0.02, 0), 0.5, 2], ["tapa", Vector3(0, 0, a), 0.0, 1]] + _par("antena_*", Vector3(a * 2.0, a * 3.0, 0), 0.0, 1, 0.35) + _onda("cola_%d", 3, Vector3(a * 1.4, 0, 0), 0.15)
			return {
				"idle": [2.6, toca.call(4.0) + _par("dedo_*", Vector3(0, 0, 14), 0.0, 2, 0.5) + _par("antebrazo_*", Vector3(6, 0, 8), 0.0, 1, 0.5)],
				"walk": [0.9, toca.call(5.0) + _pasos(3, Vector3(20, 0, 5)) + _canas(3, Vector3(0, 0, 9)) + [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.45, toca.call(9.0) + _pasos(3, Vector3(28, 0, 5)) + _canas(3, Vector3(0, 0, 8)) + [["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cuerpo", Vector3(4, 0, 3), 0.0, 1]] + _par("brazo_*", Vector3(12, 0, 10), 0.0)],
			}
		&"chelo_espada": # un solo pie: salta sobre la pica y se afina en el aire
			var suena := func(a: float) -> Array:
				return [["antebrazo_d", Vector3(0, 0, a * 2.0), 0.0, 1], ["arco", Vector3(0, 0, -a), 0.0, 1], ["vela_dorsal", Vector3(0, 0, a), 0.2, 2], ["cola", Vector3(0, 0, a * 1.6), 0.3, 1], ["mandibula", Vector3(-6, 0, 0), 0.0, 2]]
			return {
				"idle": [2.4, suena.call(8.0) + [["pica", Vector3(0, 10, 4), 0.0, 1], ["cabeza", Vector3(5, 8, 0), 0.2, 1]]],
				"walk": [0.8, suena.call(5.0) + [["pica", "p", Vector3(0, 0.16, 0), 0.0, 1], ["pica", Vector3(6, 12, 3), 0.0, 1], ["cabeza", Vector3(6, 0, 0), 0.4, 1]]],
				"run": [0.46, suena.call(9.0) + [["pica", "p", Vector3(0, 0.34, 0), 0.0, 1], ["pica", Vector3(10, 18, 6), 0.0, 1], ["cabeza", Vector3(8, 0, 0), 0.4, 1], ["brazo_i", Vector3(0, 0, -26), 0.0, 1]]],
			}
		&"medusa_mirinaque": # se cierra para subir y se abre para caer; el corsé, siempre derecho
			var late := func(a: float) -> Array:
				return [["falda", "e", a * 0.012, 0.0, 1], ["aro_0", "p", Vector3(0, a * 0.004, 0), 0.0, 1], ["aro_2", "p", Vector3(0, a * 0.006, 0), 0.3, 1], ["campana", "e", a * 0.008, 0.5, 1]] + _fila("hilo_*", 4, Vector3(a, 0, a * 0.8), 0.15) + _fila("punta_*", 4, Vector3(a * 1.6, 0, a), 0.15)
			return {
				"idle": [2.6, late.call(10.0) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.25, 1], ["cuerpo", Vector3(3, 14, 3), 0.0, 1]] + _par("brazo_*", Vector3(10, 0, 14), 0.2)],
				"walk": [1.6, late.call(15.0) + [["cuerpo", "p", Vector3(0, 0.22, 0), 0.25, 1], ["cuerpo", Vector3(6, 0, 4), 0.0, 1]] + _par("brazo_*", Vector3(18, 0, 10), 0.2, 1, 0.5)],
				"run": [0.8, late.call(22.0) + [["cuerpo", "p", Vector3(0, 0.2, 0), 0.25, 1], ["cuerpo", Vector3(-12, 0, 5), 0.0, 1]] + _par("guante_*", Vector3(24, 0, 0), 0.0)],
			}
		&"pez_abanico": # se abanica: la cola se abre y se cierra varilla por varilla
			var abanica := func(a: float) -> Array:
				var o := []
				for k in 9:
					o.append(["varilla_%d" % k, Vector3((k - 4) * a, 0, 0), 0.0, 1])
				return o + _par("aleta_*", Vector3(0, 26, 0), 0.0, 3) + [["cordon", Vector3(a * 6.0, 0, a * 5.0), 0.2, 1]]
			return {
				"idle": [1.9, abanica.call(2.2) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.25, 1], ["cuerpo", Vector3(3, 10, 0), 0.0, 1], ["labio", "e", 0.3, 0.0, 2]]],
				"walk": [1.0, abanica.call(3.4) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.25, 1], ["cuerpo", Vector3(0, 12, 5), 0.0, 1]]],
				"run": [0.42, abanica.call(5.0) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0.25, 1], ["cuerpo", Vector3(-6, 16, 8), 0.0, 1]] + _onda("cresta_%d", 3, Vector3(0, 0, 14), 0.2)],
			}
		&"tortuga_mesa": # despacio, para no volcar; todo lo de arriba tiembla igual
			var tiembla := func(a: float) -> Array:
				return _par("copa_*", Vector3(a, 0, a), 0.0, 3, 0.3) + _onda("caida_%d", 4, Vector3(a * 0.6, 0, 0), 0.25) + [["llama_0", Vector3(a * 3.0, 0, a * 3.0), 0.0, 2], ["tenedor", Vector3(0, 0, a * 2.0), 0.0, 3], ["servilleta", Vector3(a, 0, 0), 0.0, 1]]
			return {
				"idle": [4.0, tiembla.call(1.5) + [["cuello", Vector3(5, 12, 0), 0.0, 1], ["mandibula", Vector3(8, 0, 0), 0.0, 3], ["colita", Vector3(0, 0, 18), 0.0, 3]]],
				"walk": [1.8, tiembla.call(3.0) + _pasos(2, Vector3(20, 0, 0)) + _canas(2, Vector3(10, 0, 0)) + [["cuerpo", Vector3(1, 0, 3), 0.0, 1], ["cuello", Vector3(8, 0, 0), 0.0, 2]]],
				"run": [1.0, tiembla.call(6.0) + _pasos(2, Vector3(30, 0, 0)) + _canas(2, Vector3(16, 0, 0)) + [["cuerpo", Vector3(3, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cuello", Vector3(-10, 0, 0), 0.0, 1], ["colita", Vector3(0, 0, 30), 0.0, 2]]],
			}
		&"lenguado_espejo": # nada de canto, con la aleta corrida haciendo todo el trabajo
			var nada := func(a: float) -> Array:
				return _fila("gajo_*", 6, Vector3(a, 0, a * 0.3), 0.16) + [["cola_0", Vector3(a * 0.7, 0, 0), 0.3, 1], ["cola_1", Vector3(a, 0, 0), 0.5, 1]]
			return {
				"idle": [2.6, nada.call(16.0) + [["cuerpo", "p", Vector3(0.03, 0.12, 0), 0.25, 1], ["cuerpo", Vector3(4, 8, 4), 0.0, 1], ["ojo_a", Vector3(0, 0, 40), 0.0, 1], ["ceja_b", Vector3(0, 0, 14), 0.0, 3]]],
				"walk": [1.3, nada.call(26.0) + [["cuerpo", "p", Vector3(0, 0.14, 0), 0.25, 1], ["cuerpo", Vector3(6, 14, 6), 0.0, 1]]],
				"run": [0.6, nada.call(36.0) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.25, 1], ["cuerpo", Vector3(-16, 0, 10), 0.0, 1]]],
			}
		&"pareja_vals": # un, dos, tres: tres subidas por vuelta y la falda siempre atrás del compás
			var gira := func(a: float) -> Array:
				return [["falda", Vector3(a * 0.5, 0, a * 0.6), 0.2, 1], ["volado_1", Vector3(a, 0, a), 0.35, 1], ["cara_a", Vector3(0, 0, a), 0.1, 1], ["cara_b", Vector3(0, 0, a), 0.6, 1], ["eje", "p", Vector3(0, 0.035, 0), 0.0, 3]] + _par("colafrac_*", Vector3(a * 1.6, 0, 0), 0.2, 1, 0.4)
			return {
				"idle": [3.0, gira.call(5.0) + [["eje", Vector3(0, 24, 0), 0.0, 1]] + _bipedo(6, 5)],
				"walk": [1.5, gira.call(8.0) + _bipedo(16, 14) + [["eje", Vector3(0, 50, 0), 0.0, 1], ["eje", Vector3(0, 0, 4), 0.25, 1]]],
				"run": [0.75, gira.call(13.0) + _bipedo(26, 22) + [["eje", Vector3(0, 70, 0), 0.0, 1], ["eje", Vector3(0, 0, 7), 0.25, 1]]],
			}
		&"nautilo_gramofono": # se arrastra de a tirones; el disco no para nunca
			var suena := func(a: float) -> Array:
				return [["disco_i", Vector3(120, 0, 0), 0.0, 1], ["disco_d", Vector3(120, 0, 0), 0.0, 1], ["manivela", Vector3(0, 110, 0), 0.2, 1], ["bocina", "e", a * 0.008, 0.0, 4], ["codo_1", Vector3(a * 0.5, 0, a * 0.4), 0.0, 2]] + _fila("bigote_*", 4, Vector3(a, a, 0), 0.2) + _fila("zarcillo_*", 4, Vector3(a * 1.8, 0, 0), 0.2)
			return {
				"idle": [2.6, suena.call(8.0) + [["concha", Vector3(2, 0, 2), 0.0, 1], ["cabeza", Vector3(3, 9, 0), 0.0, 1]]],
				"walk": [1.4, suena.call(13.0) + [["cuerpo", "p", Vector3(0, 0, 0.09), 0.0, 1], ["manto", "e", 0.1, 0.0, 1], ["concha", Vector3(7, 0, 0), 0.25, 1], ["cabeza", Vector3(6, 0, 0), 0.0, 1]]],
				"run": [0.7, suena.call(18.0) + [["cuerpo", "p", Vector3(0, 0.04, 0.14), 0.0, 1], ["manto", "e", 0.16, 0.0, 1], ["concha", Vector3(12, 0, 5), 0.25, 1], ["cabeza", Vector3(-8, 0, 0), 0.0, 1]]],
			}
		&"copa_anemona": # va haciendo equilibrio sobre el canto del pie, como copa que alguien empujó
			var bebe := func(a: float) -> Array:
				return _fila("dedo_*", 5, Vector3(a, 0, a), 0.12) + _fila("yema_*", 5, Vector3(a * 1.4, 0, a), 0.12) + [["vino", Vector3(a * 0.5, 0, a * 0.5), 0.2, 1], ["boca", "e", 0.2, 0.0, 2]]
			return {
				"idle": [2.8, bebe.call(12.0) + [["cuerpo", Vector3(3, 0, 3), 0.0, 1], ["tallo", Vector3(1, 0, 2), 0.2, 1]]],
				"walk": [1.0, bebe.call(16.0) + [["pie", Vector3(9, 0, 0), 0.0, 1], ["pie", Vector3(0, 0, 9), 0.25, 1], ["pie", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cuerpo", Vector3(-6, 0, -6), 0.1, 1]]],
				"run": [0.5, bebe.call(24.0) + [["pie", Vector3(14, 0, 0), 0.0, 1], ["pie", Vector3(0, 0, 14), 0.25, 1], ["pie", "p", Vector3(0, 0.2, 0), 0.0, 1], ["cuerpo", Vector3(-10, 0, 0), 0.1, 1]]],
			}
		&"morsa_mayordomo": # la panza va por su lado y la bandeja no se entera
			return {
				"idle": [3.8, [["torso", "e", 0.025, 0.0, 1], ["cabeza", Vector3(3, 12, 0), 0.0, 1], ["servilleta", Vector3(5, 0, 0), 0.2, 1], ["campana_plato", Vector3(3, 0, 0), 0.0, 3]] + _par("bigote_*", Vector3(0, 0, 8), 0.0, 3)],
				"walk": [1.5, _bipedo(18, 12) + [["cadera", Vector3(0, 6, 8), 0.0, 1], ["cadera", "p", Vector3(0, 0.03, 0), 0.0, 2], ["torso", Vector3(0, -4, -10), 0.05, 1], ["cabeza", Vector3(0, 0, 4), 0.1, 1], ["bandeja", Vector3(0, 0, 6), 0.0, 1]] + _par("faldon_*", Vector3(8, 0, 0), 0.1, 1, 0.5)],
				"run": [0.8, _bipedo(28, 20) + [["cadera", Vector3(0, 8, 12), 0.0, 1], ["cadera", "p", Vector3(0, 0.06, 0), 0.0, 2], ["torso", Vector3(-8, -6, -14), 0.05, 1], ["campana_plato", Vector3(8, 0, 6), 0.0, 3], ["brazo_i", Vector3(24, 0, 0), 0.5, 1]] + _par("faldon_*", Vector3(18, 0, 0), 0.1, 1, 0.5)],
			}
		&"globo_polvera": # rebota sin tocar el piso; a cada rebote se le escapa un poco de talco
			var infla := func(a: float) -> Array:
				return [["cuerpo", "e", a * 0.01, 0.0, 1], ["talco", "p", Vector3(0, a * 0.004, 0), 0.2, 1], ["cisne", Vector3(a, 0, a), 0.3, 1], ["tapa", Vector3(a * 0.8, 0, 0), 0.4, 1], ["boca", "e", 0.35, 0.0, 2]] + _par("aleta_*", Vector3(0, 34, 0), 0.0, 4)
			return {
				"idle": [2.2, infla.call(6.0) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.25, 1], ["cola", Vector3(0, 0, 18), 0.0, 1]] + _par("pupila_*", Vector3(0, 40, 0), 0.0)],
				"walk": [1.0, infla.call(8.0) + [["cuerpo", "p", Vector3(0, 0.2, 0), 0.0, 1], ["cuerpo", Vector3(5, 0, 7), 0.0, 1], ["cola", Vector3(0, 0, 28), 0.0, 2]]],
				"run": [0.5, infla.call(12.0) + [["cuerpo", "p", Vector3(0, 0.26, 0), 0.0, 1], ["cuerpo", Vector3(-10, 0, 10), 0.0, 1], ["cola", Vector3(0, 0, 38), 0.0, 2]]],
			}
		&"biombo_caminante": # se pliega y se despliega: con eso avanza, y con eso se tapa
			var pliega := func(a: float) -> Array:
				return _par("hoja_*0", Vector3(0, a, 0), 0.0) + _par("hoja_*1", Vector3(0, -a * 2.0, 0), 0.0)
			return {
				"idle": [3.4, pliega.call(4.0) + [["cabeza", "p", Vector3(0.03, 0.05, 0), 0.0, 1], ["cabeza", Vector3(0, 0, 10), 0.3, 1], ["bata", Vector3(3, 0, 3), 0.2, 1], ["media", Vector3(5, 0, 5), 0.4, 1]]],
				"walk": [1.2, pliega.call(15.0) + [["cuerpo", Vector3(2, 7, 2), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["bata", Vector3(7, 0, 4), 0.2, 1]]],
				"run": [0.55, pliega.call(22.0) + [["cuerpo", Vector3(-7, 10, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["bata", Vector3(16, 0, 6), 0.2, 1], ["media", Vector3(20, 0, 0), 0.0, 2]]],
			}
		&"armario_ballenato": # cada paso cruje; respira por las puertas y de vez en cuando le sale el chorro
			var respira := func(a: float) -> Array:
				return _par("hoja_*", Vector3(0, a, 0), 0.0) + _onda("barba_%d", 5, Vector3(a * 0.5, 0, a * 0.2), 0.15) + _onda("cola_%d", 3, Vector3(a, 0, 0), 0.16) + [["chorro", "e", 0.5, 0.0, 1], ["abrigo_0", Vector3(a * 0.3, 0, 0), 0.0, 1], ["abrigo_1", Vector3(a * 0.3, 0, 0), 0.5, 1]] + _par("aleta_*", Vector3(0, 0, a), 0.2)
			return {
				"idle": [4.2, respira.call(8.0) + _par("parpado_*", Vector3(0, 0, 8), 0.0, 3)],
				"walk": [1.7, respira.call(10.0) + _pasos(2, Vector3(18, 0, 0)) + [["cuerpo", Vector3(1, 3, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
				"run": [0.95, respira.call(16.0) + _pasos(2, Vector3(28, 0, 0)) + [["cuerpo", Vector3(4, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2]]],
			}
	return {}


# --- Golpes: segundos reales, con el golpe donde vence el `windup` de la ficha ---

## Abre las claves con "*" en las dos de los costados, espejadas.
static func _am(d: Dictionary) -> Dictionary:
	var o := {}
	for k: String in d:
		if not "*" in k:
			o[k] = d[k]
			continue
		var v: Vector3 = d[k]
		o[k.replace("*", "d")] = v
		if "p:" in k:
			o[k.replace("*", "i")] = Vector3(-v.x, v.y, v.z)
		elif "e:" in k:
			o[k.replace("*", "i")] = v
		else:
			o[k.replace("*", "i")] = Vector3(v.x, -v.y, -v.z)
	return o

static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "cuerpo"
	match id:
		&"arana_caireles": # sacude un lado, el otro y se clava de frente / gira sobre sí misma y recoge los rayos
			o["attack_a"] = [1.6, [[0.0, {}], [0.4, {"cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0.1), "pata_i0": Vector3(0, 0, 26), "pata_d0": Vector3(0, 0, -26)}], [0.55, {"cuerpo": Vector3(-4, 0, -7), "p:cuerpo": Vector3(0, 0.05, -0.06), "cana_d0": Vector3(0, 0, 20)}], [0.73, {"cuerpo": Vector3(-4, 0, 7), "p:cuerpo": Vector3(0, 0.05, -0.06), "cana_i0": Vector3(0, 0, -20)}], [0.91, {"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0.08, -0.2), "quelicero_i": Vector3(40, 0, 0), "quelicero_d": Vector3(40, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.7, _am({"cuerpo": Vector3(0, -50, 0), "p:cuerpo": Vector3(0, -0.06, 0), "pata_*0": Vector3(0, 0, 8), "pata_*3": Vector3(0, 0, 8)})], [1.0, _am({"cuerpo": Vector3(0, 40, 0), "p:cuerpo": Vector3(0, 0.12, 0), "vela_*0": Vector3(0, 0, -40), "vela_*1": Vector3(0, 0, -40), "vela_*2": Vector3(0, 0, -40), "vela_*3": Vector3(0, 0, -40)})],
				[1.5, _am({"cuerpo": Vector3(0, 60, 0), "p:cuerpo": Vector3(0, 0.12, 0), "vela_*0": Vector3(0, 0, -30), "vela_*2": Vector3(0, 0, -30)})], [2.4, {"cuerpo": Vector3(0, -30, 0), "p:cuerpo": Vector3(0, -0.1, 0), "tallo": Vector3(0, 0, 14)}], [3.4, {}]]]
		&"pulpo_candelabro": # cachetada, cachetada y las dos juntas / planta las velas y las va llamando con cada mano
			o["attack_a"] = [1.9, [[0.0, {}], [0.36, {"cuerpo": Vector3(0, 24, 0), "brazo_d": Vector3(0, 30, -30)}], [0.5, {"cuerpo": Vector3(0, -24, 0), "brazo_i": Vector3(-40, 0, 40), "brazo_d": Vector3(-60, 0, 40)}], [0.85, {"cuerpo": Vector3(0, 24, 0), "brazo_i": Vector3(-60, 0, -40), "brazo_d": Vector3(-30, 0, -30)}], [1.1, _am({"brazo_*": Vector3(20, 0, 60), "p:cuerpo": Vector3(0, 0.1, 0)})], [1.3, _am({"brazo_*": Vector3(-70, 0, 10), "antebrazo_*": Vector3(-30, 0, 0), "cuerpo": Vector3(-14, 0, 0)})], [1.9, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.7, _am({"brazo_*": Vector3(20, 0, 50), "manto": Vector3(16, 0, 0), "e:manto": Vector3(1.15, 0.9, 1.15)})], [1.0, _am({"brazo_*": Vector3(-60, 0, -10), "manto": Vector3(-14, 0, 0), "e:manto": Vector3(0.9, 1.15, 0.9)})], [2.1, {"brazo_d": Vector3(-30, 0, 60), "manto": Vector3(0, 0, 10)}], [2.5, {"brazo_i": Vector3(-30, 0, -60), "manto": Vector3(0, 0, -10)}],
				[2.9, {"brazo_d": Vector3(-30, 0, 60), "manto": Vector3(0, 0, 10)}], [3.3, {"brazo_i": Vector3(-30, 0, -60)}], [4.0, {}]]]
		&"cangrejo_sopera": # revuelve y arrima / se inclina, vuelca, y después sorbe levantando el borde
			o["attack_a"] = [1.7, [[0.0, {}], [0.42, {"brazo_i": Vector3(10, 60, 0), "cuerpo": Vector3(0, 18, 0), "cucharon": Vector3(20, 0, 0)}], [0.6, {"brazo_i": Vector3(-10, -40, 0), "cuerpo": Vector3(0, -16, 0), "cucharon": Vector3(-20, 0, 0)}], [1.0, {"brazo_i": Vector3(30, 0, 0), "antebrazo_i": Vector3(40, 0, 0), "cuerpo": Vector3(8, 0, 0), "brazo_d": Vector3(-30, 0, 0), "dedo": Vector3(0, 0, 30)}], [1.7, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.65, {"cuerpo": Vector3(16, 0, 0), "tapa": Vector3(6, 0, 0)}], [0.95, _am({"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.1), "tapa": Vector3(44, 0, 0), "pata_*2": Vector3(0, 0, -14)})], [1.45, {"cuerpo": Vector3(-22, 0, 0), "p:cuerpo": Vector3(0, 0.06, -0.1), "tapa": Vector3(50, 0, 0)}], [2.3, _am({"cuerpo": Vector3(14, 0, 0), "tapa": Vector3(26, 0, 0), "peduncu_*": Vector3(-16, 0, 0)})], [3.0, {"cuerpo": Vector3(8, 0, 0), "tapa": Vector3(-2, 0, 0)}], [3.6, {}]]]
		&"raya_alfombra": # la sacuden como para sacarle la tierra / se despliega cuan larga es y se enrolla
			o["attack_a"] = [1.5, [[0.0, {}], [0.36, _am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.2), "ala_*": Vector3(0, 0, 34)})], [0.5, _am({"cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "ala_*": Vector3(0, 0, -34), "punta_*": Vector3(0, 0, -40)})], [0.72, _am({"cuerpo": Vector3(8, 0, 0), "ala_*": Vector3(0, 0, 24), "punta_*": Vector3(0, 0, 36)})], [0.95, _am({"ala_*": Vector3(0, 0, -18), "punta_*": Vector3(0, 0, -24)})], [1.5, {}]]]
			o["attack_b"] = [3.3, [[0.0, {}], [0.65, _am({"cuerpo": Vector3(28, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.3), "hocico": Vector3(40, 0, 0), "cola_0": Vector3(-30, 0, 0)})], [0.9, _am({"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.5), "hocico": Vector3(-6, 0, 0), "ala_*": Vector3(0, 0, -8)})], [1.6, {"p:cuerpo": Vector3(0, -0.1, -0.5), "cola_0": Vector3(8, 0, 0)}],
				[2.4, _am({"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.3), "hocico": Vector3(70, 0, 0), "ala_*": Vector3(0, 0, 60), "punta_*": Vector3(0, 0, 60)})], [3.3, {}]]]
		&"morena_cortina": # se guarda, asoma, muerde y muerde al irse / corre el telón, espera y lo abre de un tirón
			hit = "barral"
			o["attack_a"] = [1.6, [[0.0, {}], [0.42, {"cuello_0": Vector3(50, 0, 0), "cuello_2": Vector3(30, 0, 0), "cabeza": Vector3(-30, 0, 0), "mandibula": Vector3(-10, 0, 0)}], [0.55, {"cuello_0": Vector3(-14, 0, 0), "cuello_2": Vector3(-8, 0, 0), "cuello_3": Vector3(10, 0, 0), "mandibula": Vector3(24, 0, 0), "p:cuello_0": Vector3(0, 0, -0.3)}], [0.8, {"cuello_0": Vector3(24, 0, 0), "mandibula": Vector3(-24, 0, 0)}], [1.0, {"cuello_0": Vector3(4, 0, 0), "mandibula": Vector3(20, 0, 0), "cabeza": Vector3(-12, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.7, _am({"pliegue_*3": Vector3(0, 0, 16), "pliegue_*2": Vector3(0, 0, 12), "pliegue_*1": Vector3(0, 0, 8), "cuello_0": Vector3(40, 0, 0)})], [1.0, _am({"pliegue_*3": Vector3(0, 0, -16), "pliegue_*2": Vector3(0, 0, -11), "pliegue_*1": Vector3(0, 0, -6), "cuello_0": Vector3(60, 0, 0), "cuello_1": Vector3(30, 0, 0)})], [2.2, _am({"pliegue_*3": Vector3(0, 0, -16), "pliegue_*2": Vector3(0, 0, -11), "cuello_0": Vector3(56, 0, 0)})],
				[2.6, _am({"pliegue_*3": Vector3(0, 0, 24), "pliegue_*2": Vector3(0, 0, 18), "pliegue_*1": Vector3(0, 0, 12), "cuello_0": Vector3(-6, 0, 0), "mandibula": Vector3(-26, 0, 0), "cabeza": Vector3(16, 0, 0)})], [3.4, {}]]]
		&"lacayo_percha": # engancha, tira para sí y da con el hombro / saca la galera, saluda y la manda a pasear
			hit = "torso"
			o["attack_a"] = [1.6, [[0.0, {}], [0.4, {"torso": Vector3(10, 0, 0), "garfio_0": Vector3(30, 0, 0), "brazo_d": Vector3(-20, 0, 0)}], [0.55, {"torso": Vector3(-34, 0, 0), "garfio_0": Vector3(-40, 0, 0), "muslo_i": Vector3(24, 0, 0), "p:cadera": Vector3(0, -0.04, 0)}], [0.8, {"torso": Vector3(14, 0, 0), "garfio_0": Vector3(24, 0, 0)}], [0.95, {"torso": Vector3(-16, 40, 0), "brazo_d": Vector3(70, 0, 0), "antebrazo_d": Vector3(20, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.6, {"brazo_d": Vector3(120, 0, 30), "antebrazo_d": Vector3(50, 0, 0), "torso": Vector3(4, -20, 0)}], [0.9, {"brazo_d": Vector3(70, 0, 0), "torso": Vector3(-12, 30, 0), "p:galera": Vector3(0, 0.1, -0.4), "e:galera": Vector3(0.05, 0.05, 0.05)}], [1.6, {"brazo_d": Vector3(80, 0, 20), "torso": Vector3(-4, 10, 0), "e:galera": Vector3(0.05, 0.05, 0.05), "garfio_0": Vector3(0, 40, 0)}],
				[2.6, {"brazo_d": Vector3(110, 0, 20), "antebrazo_d": Vector3(40, 0, 0), "torso": Vector3(6, -16, 0), "e:galera": Vector3(1.15, 1.15, 1.15)}], [3.4, {}]]]
		&"caballito_trono": # se para de patas y se sienta de golpe / saluda con la corona y suelta la espiral de la cola
			o["attack_a"] = [1.8, [[0.0, {}], [0.45, _am({"cuerpo": Vector3(24, 0, 0), "p:cuerpo": Vector3(0, 0.36, 0.1), "pata_*0": Vector3(30, 0, 0)})], [0.65, _am({"cuerpo": Vector3(-4, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0), "pata_*0": Vector3(0, 0, 10), "pata_*1": Vector3(0, 0, 10), "cuello": Vector3(-20, 0, 0)})], [1.0, _am({"p:cuerpo": Vector3(0, -0.03, -0.05), "brazal_*": Vector3(-14, 0, 0), "cuello": Vector3(10, 0, 0)})], [1.8, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.7, {"cuello": Vector3(26, 0, 0), "cabeza": Vector3(20, 0, 0), "cola_0": Vector3(-30, 0, 0), "cola_1": Vector3(-20, 0, 0), "grupa": Vector3(8, 0, 0)}], [1.0, {"cuello": Vector3(-30, 0, 0), "cabeza": Vector3(-10, 0, 0), "cola_0": Vector3(50, 0, 0), "cola_1": Vector3(40, 0, 0), "cola_2": Vector3(40, 0, 0), "cola_3": Vector3(40, 0, 0)}], [1.9, {"cuello": Vector3(-10, 30, 0), "cola_0": Vector3(50, 0, 0), "cola_1": Vector3(40, 0, 0), "cola_2": Vector3(40, 0, 0)}],
				[2.9, {"cuello": Vector3(6, -30, 0), "cola_1": Vector3(-14, 0, 0), "cola_2": Vector3(-20, 0, 0)}], [3.6, {}]]]
		&"langosta_clavecin": # un acorde con cada pinza / la escala entera, para arriba y para abajo
			o["attack_a"] = [1.5, [[0.0, {}], [0.34, {"brazo_i": Vector3(40, 0, -20), "cuerpo": Vector3(4, 8, 0), "dedo_i": Vector3(0, 0, -20)}], [0.5, {"brazo_i": Vector3(-34, 0, 10), "cuerpo": Vector3(-3, -8, 0), "p:tecla_i": Vector3(0, -0.03, 0), "brazo_d": Vector3(40, 0, 20)}], [0.9, {"brazo_d": Vector3(-34, 0, -10), "cuerpo": Vector3(-3, 8, 0), "p:tecla_d": Vector3(0, -0.03, 0)}], [1.5, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.65, _am({"brazo_*": Vector3(46, 0, 0), "tapa": Vector3(0, 0, -30), "cabeza": Vector3(14, 0, 0)})], [0.95, _am({"brazo_*": Vector3(-20, 20, 0), "tapa": Vector3(0, 0, 14), "cuerpo": Vector3(0, 10, 0)})], [1.8, _am({"brazo_*": Vector3(-20, -14, 0), "tapa": Vector3(0, 0, 14), "cuerpo": Vector3(0, -10, 0)})], [2.4, {"brazo_i": Vector3(-24, 30, 0), "brazo_d": Vector3(-24, 30, 0), "cuerpo": Vector3(0, -12, 0)}],
				[3.3, {"brazo_i": Vector3(-24, -30, 0), "brazo_d": Vector3(-24, -30, 0), "cuerpo": Vector3(0, 12, 0), "tapa": Vector3(0, 0, -20)}], [3.8, {}]]]
		&"chelo_espada": # estocada y raspa al volver / una pasada larga de arco y la misma nota de regreso
			o["attack_a"] = [1.5, [[0.0, {}], [0.42, {"pica": Vector3(18, 0, 0), "cabeza": Vector3(-10, 0, 0), "p:pica": Vector3(0, 0, 0.2)}], [0.55, {"pica": Vector3(-34, 0, 0), "cabeza": Vector3(30, 0, 0), "p:pica": Vector3(0, 0, -0.35)}], [0.8, {"pica": Vector3(-26, 0, 0), "cabeza": Vector3(24, 24, 0), "p:pica": Vector3(0, 0, -0.2)}], [0.98, {"pica": Vector3(-10, 0, 0), "cabeza": Vector3(14, -24, 0)}], [1.5, {}]]]
			o["attack_b"] = [3.3, [[0.0, {}], [0.65, {"pica": Vector3(4, -50, 0), "brazo_d": Vector3(0, 0, 60), "arco": Vector3(0, 0, -20)}], [0.95, {"pica": Vector3(-6, -30, 0), "brazo_d": Vector3(40, 0, 50), "arco": Vector3(0, 0, -30)}], [1.6, {"pica": Vector3(-6, 46, 0), "brazo_d": Vector3(40, 0, -10)}], [2.2, {"pica": Vector3(-10, 50, 0), "brazo_d": Vector3(60, 0, -10), "cabeza": Vector3(14, 0, 0)}], [2.9, {"pica": Vector3(-10, -40, 0), "brazo_d": Vector3(40, 0, 60)}], [3.3, {}]]]
		&"medusa_mirinaque": # infla la enagua y la deja caer / una vuelta entera con todos los volados y otra para el otro lado
			o["attack_a"] = [1.5, [[0.0, {}], [0.36, _am({"e:falda": Vector3(0.75, 1.15, 0.75), "p:cuerpo": Vector3(0, 0.2, 0), "brazo_*": Vector3(0, 0, 30)})], [0.5, _am({"e:falda": Vector3(1.4, 0.75, 1.4), "p:cuerpo": Vector3(0, -0.06, 0), "brazo_*": Vector3(0, 0, 80)})], [0.9, _am({"e:falda": Vector3(0.8, 1.1, 0.8), "hilo_*0": Vector3(30, 0, 0), "hilo_*3": Vector3(-30, 0, 0)})], [1.5, {}]]]
			o["attack_b"] = [3.6, [[0.0, {}], [0.7, _am({"cuerpo": Vector3(0, -60, 0), "e:falda": Vector3(0.7, 1.2, 0.7), "brazo_*": Vector3(0, 0, 110)})], [1.0, _am({"cuerpo": Vector3(0, 30, 0), "e:falda": Vector3(1.3, 0.85, 1.3), "brazo_*": Vector3(0, 0, 70)})], [1.7, _am({"cuerpo": Vector3(0, 120, 0), "e:falda": Vector3(1.45, 0.7, 1.45), "brazo_*": Vector3(0, 0, 70)})], [2.5, _am({"cuerpo": Vector3(0, 20, 0), "e:falda": Vector3(1.1, 0.95, 1.1), "brazo_*": Vector3(0, 0, 40)})], [3.0, _am({"cuerpo": Vector3(0, -30, 0), "e:falda": Vector3(0.7, 1.2, 0.7), "brazo_*": Vector3(40, 0, 0)})], [3.6, {}]]]
		&"pez_abanico": # se abanica una vez, muy ofendido / se abre en redondo y se cierra de golpe
			o["attack_a"] = [1.3, [[0.0, {}], [0.32, {"cuerpo": Vector3(0, 70, 0), "varilla_0": Vector3(-14, 0, 0), "varilla_8": Vector3(14, 0, 0)}], [0.45, {"cuerpo": Vector3(0, 10, 10), "p:cuerpo": Vector3(0, 0, -0.2), "varilla_0": Vector3(-14, 0, 0), "varilla_8": Vector3(14, 0, 0)}], [0.76, {"cuerpo": Vector3(0, -80, 0), "p:cuerpo": Vector3(0, 0, -0.1)}], [1.3, {}]]]
			o["attack_b"] = [3.2, [[0.0, {}], [0.6, {"cuerpo": Vector3(40, 0, 0), "varilla_0": Vector3(-70, 0, 0), "varilla_1": Vector3(-52, 0, 0), "varilla_2": Vector3(-35, 0, 0), "varilla_3": Vector3(-17, 0, 0), "varilla_5": Vector3(17, 0, 0), "varilla_6": Vector3(35, 0, 0), "varilla_7": Vector3(52, 0, 0), "varilla_8": Vector3(70, 0, 0)}], [0.9, _am({"cuerpo": Vector3(-20, 0, 0), "varilla_0": Vector3(16, 0, 0), "varilla_8": Vector3(-16, 0, 0), "aleta_*": Vector3(0, 0, -30)})],
				[1.7, {"cuerpo": Vector3(-10, 100, 0), "varilla_0": Vector3(16, 0, 0), "varilla_8": Vector3(-16, 0, 0)}], [2.6, {"cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.2), "varilla_0": Vector3(-60, 0, 0), "varilla_1": Vector3(-45, 0, 0), "varilla_2": Vector3(-30, 0, 0), "varilla_6": Vector3(30, 0, 0), "varilla_7": Vector3(45, 0, 0), "varilla_8": Vector3(60, 0, 0)}], [3.2, {}]]]
		&"tortuga_mesa": # empuja con el canto de la mesa / se sacude los platos y recoge el mantel con la boca
			o["attack_a"] = [1.8, [[0.0, {}], [0.45, _am({"cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.18), "cuello": Vector3(30, 0, 0)})], [0.6, _am({"cuerpo": Vector3(-9, 0, 0), "p:cuerpo": Vector3(0, 0.04, -0.3), "cuello": Vector3(-16, 0, 0), "copa_*": Vector3(-26, 0, 0), "pata_*1": Vector3(-20, 0, 0)})], [1.0, {"cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.02, -0.2), "tenedor": Vector3(20, 0, 0), "cuchillo": Vector3(20, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.75, _am({"cuerpo": Vector3(0, 0, 8), "p:cuerpo": Vector3(0, 0.04, 0), "cuello": Vector3(20, 0, 0)})], [1.05, _am({"cuerpo": Vector3(0, 0, -8), "p:cuerpo": Vector3(0, 0.04, 0), "p:plato_*": Vector3(0.2, 0.3, 0), "copa_*": Vector3(0, 0, -30)})], [1.5, _am({"cuello": Vector3(-24, 0, 0), "mandibula": Vector3(24, 0, 0)})], [2.55, _am({"cuerpo": Vector3(6, 0, 0), "p:cuerpo": Vector3(0, 0.02, 0.2), "cuello": Vector3(36, 0, 0), "caida_0": Vector3(-20, 0, 0), "caida_3": Vector3(-20, 0, 0)})], [3.4, {}]]]
		&"lenguado_espejo": # cae de panza y se endereza / inclina el reflejo a un lado y lo da vuelta
			o["attack_a"] = [1.7, [[0.0, {}], [0.42, {"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.4, 0.1)}], [0.6, _am({"cuerpo": Vector3(-74, 0, 0), "p:cuerpo": Vector3(0, -0.86, -0.4), "gajo_*2": Vector3(-20, 0, 0), "gajo_*3": Vector3(-20, 0, 0)})], [0.95, {"cuerpo": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, -0.7, -0.3)}], [1.7, {}]]]
			o["attack_b"] = [3.1, [[0.0, {}], [0.65, {"cuerpo": Vector3(0, 0, 40), "p:cuerpo": Vector3(0, 0.2, 0), "ojo_a": Vector3(0, 0, 60)}], [0.95, {"cuerpo": Vector3(-10, 30, 50), "p:cuerpo": Vector3(0.2, 0.2, 0)}], [1.9, {"cuerpo": Vector3(0, 20, 60), "p:cuerpo": Vector3(0.2, 0.24, 0)}], [2.3, {"cuerpo": Vector3(-10, -30, -60), "p:cuerpo": Vector3(-0.2, 0.2, 0)}], [3.1, {}]]]
		&"pareja_vals": # media vuelta, media vuelta, media vuelta / un, dos, tres, y otra vez pero para atrás
			hit = "eje"
			o["attack_a"] = [1.6, [[0.0, {}], [0.34, {"eje": Vector3(0, -40, 0)}], [0.5, {"eje": Vector3(0, 60, 6), "falda": Vector3(0, 0, -14)}], [0.78, {"eje": Vector3(0, 180, 6), "falda": Vector3(0, 0, -20)}], [1.06, {"eje": Vector3(0, 300, 0), "falda": Vector3(0, 0, -10)}], [1.35, {"eje": Vector3(0, 360, 0)}], [1.6, {"eje": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [4.4, [[0.0, {}], [0.6, _am({"talle_a": Vector3(-26, 0, 0), "talle_b": Vector3(-20, 0, 0), "eje": Vector3(0, -30, 0)})], [0.9, {"eje": Vector3(0, 60, 5), "p:eje": Vector3(0, 0.05, 0)}], [1.4, {"eje": Vector3(0, 170, 5), "falda": Vector3(0, 0, -18)}], [1.9, {"eje": Vector3(0, 280, 5), "falda": Vector3(0, 0, -18)}], [2.3, {"eje": Vector3(0, 360, 0), "talle_a": Vector3(-22, 0, 0)}],
				[2.9, {"eje": Vector3(0, 250, -5), "falda": Vector3(0, 0, 18)}], [3.5, {"eje": Vector3(0, 130, -5), "falda": Vector3(0, 0, 18)}], [4.0, {"eje": Vector3(0, 20, 0), "falda": Vector3(0, 0, 8)}], [4.4, {}]]]
		&"nautilo_gramofono": # baja la púa y la hace saltar / apunta la bocina para arriba y se raya
			o["attack_a"] = [1.6, [[0.0, {}], [0.36, {"cabeza": Vector3(24, 0, 0), "pua": Vector3(40, 0, 0), "concha": Vector3(8, 0, 0)}], [0.5, {"cabeza": Vector3(-10, 0, 0), "pua": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15), "concha": Vector3(-8, 0, 0)}], [0.7, {"cabeza": Vector3(4, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [1.3, {"cabeza": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3), "bocina": Vector3(-10, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [4.0, [[0.0, {}], [0.7, {"codo_1": Vector3(40, 0, 0), "manivela": Vector3(0, 140, 0), "cabeza": Vector3(-16, 0, 0)}], [1.0, {"codo_1": Vector3(-10, 0, 0), "e:bocina": Vector3(1.2, 1.1, 1.2), "manivela": Vector3(0, 280, 0)}], [1.9, {"codo_1": Vector3(0, 40, 0), "manivela": Vector3(0, 400, 0)}], [2.4, {"codo_1": Vector3(0, -40, 0), "e:bocina": Vector3(1.15, 1.0, 1.15), "manivela": Vector3(0, 290, 0)}], [2.9, {"codo_1": Vector3(0, 30, 0), "manivela": Vector3(0, 170, 0)}],
				[3.4, {"codo_1": Vector3(0, -20, 0), "e:bocina": Vector3(1.15, 1.0, 1.15), "manivela": Vector3(0, 50, 0)}], [4.0, {}]]]
		&"copa_anemona": # se inclina y derrama / levanta la copa, brinda y choca
			o["attack_a"] = [1.6, [[0.0, {}], [0.4, {"tallo": Vector3(16, 0, 0), "vino": Vector3(-12, 0, 0)}], [0.55, _am({"tallo": Vector3(-46, 0, 0), "vino": Vector3(24, 0, 0), "dedo_*0": Vector3(0, 0, -30), "dedo_*1": Vector3(0, 0, -30)})], [0.95, {"tallo": Vector3(-40, 0, 0), "vino": Vector3(20, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.65, _am({"p:pie": Vector3(0, 0.1, 0), "pie": Vector3(10, 0, 0), "dedo_*0": Vector3(0, 0, 30), "dedo_*2": Vector3(0, 0, 30), "dedo_*4": Vector3(0, 0, 30)})], [0.95, _am({"p:pie": Vector3(0, 0.5, 0), "dedo_*0": Vector3(0, 0, -40), "dedo_*1": Vector3(0, 0, -40), "dedo_*2": Vector3(0, 0, -40), "dedo_*3": Vector3(0, 0, -40), "dedo_*4": Vector3(0, 0, -40)})], [1.3, {"tallo": Vector3(0, 0, 16)}], [2.2, {"tallo": Vector3(0, 0, -20), "vino": Vector3(0, 0, 14)}],
				[2.6, _am({"tallo": Vector3(-20, 0, 0), "dedo_*0": Vector3(0, 0, 34), "dedo_*2": Vector3(0, 0, 34)})], [3.4, {}]]]
		&"morsa_mayordomo": # una reverencia con los colmillos y el codo al enderezarse / destapa el plato y pasa la bandeja
			hit = "torso"
			o["attack_a"] = [1.9, [[0.0, {}], [0.45, {"torso": Vector3(12, 0, 0), "cabeza": Vector3(16, 0, 0), "brazo_i": Vector3(-20, 0, 0)}], [0.65, {"torso": Vector3(-36, 0, 0), "cabeza": Vector3(-24, 0, 0), "brazo_i": Vector3(50, 0, 30), "p:cadera": Vector3(0, -0.02, 0.1)}], [1.05, {"torso": Vector3(-20, -20, 0), "cabeza": Vector3(-6, 0, 0)}], [1.25, {"torso": Vector3(4, 44, 0), "brazo_i": Vector3(0, 0, -60)}], [1.9, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.75, {"brazo_i": Vector3(90, 40, 0), "torso": Vector3(4, -20, 0), "campana_plato": Vector3(-10, 0, 0)}], [1.05, {"brazo_i": Vector3(120, 0, -20), "p:campana_plato": Vector3(0, 0.5, 0.1), "torso": Vector3(-8, 10, 0), "brazo_d": Vector3(20, 0, 0)}], [1.7, {"p:campana_plato": Vector3(0, 0.5, 0.1), "brazo_i": Vector3(110, 0, -20), "brazo_d": Vector3(26, 0, 0), "torso": Vector3(-6, 30, 0)}],
				[2.5, {"torso": Vector3(-4, -44, 0), "brazo_d": Vector3(30, 0, 30), "p:campana_plato": Vector3(0, 0.2, 0)}], [3.4, {}]]]
		&"globo_polvera": # tres respiros, cada uno más grande / estornuda para adelante y aspira
			o["attack_a"] = [1.8, [[0.0, {}], [0.36, {"e:cuerpo": Vector3(0.85, 0.85, 0.85)}], [0.5, {"e:cuerpo": Vector3(1.15, 1.15, 1.15), "tapa": Vector3(10, 0, 0)}], [0.65, {"e:cuerpo": Vector3(1.0, 1.0, 1.0)}], [0.8, {"e:cuerpo": Vector3(1.3, 1.3, 1.3), "tapa": Vector3(16, 0, 0)}], [0.95, {"e:cuerpo": Vector3(1.15, 1.15, 1.15)}], [1.1, _am({"e:cuerpo": Vector3(1.5, 1.45, 1.5), "tapa": Vector3(24, 0, 0), "p:cisne": Vector3(0, 0.2, 0)})], [1.8, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.65, {"cuerpo": Vector3(30, 0, 0), "e:cuerpo": Vector3(1.25, 1.25, 1.25), "tapa": Vector3(-50, 0, 0)}], [0.95, {"cuerpo": Vector3(-24, 0, 0), "e:cuerpo": Vector3(0.85, 0.85, 1.0), "p:cuerpo": Vector3(0, 0, 0.3), "tapa": Vector3(10, 0, 0), "e:boca": Vector3(2.0, 1.0, 2.0)}], [1.8, {"cuerpo": Vector3(-8, 0, 0), "e:boca": Vector3(1.6, 1.0, 1.6), "p:cuerpo": Vector3(0, 0.1, 0.1)}], [2.6, _am({"cuerpo": Vector3(6, 0, 0), "e:cuerpo": Vector3(1.35, 1.35, 1.35), "e:boca": Vector3(2.0, 1.0, 2.0), "aleta_*": Vector3(0, -40, 0)})], [3.4, {}]]]
		&"biombo_caminante": # cierra las hojas como un libro / se despliega entero y las hojas se van y vuelven
			o["attack_a"] = [1.5, [[0.0, {}], [0.36, _am({"hoja_*0": Vector3(0, -46, 0), "hoja_*1": Vector3(0, 60, 0), "cuerpo": Vector3(6, 0, 0)})], [0.5, _am({"hoja_*0": Vector3(0, 10, 0), "hoja_*1": Vector3(0, 70, 0), "cuerpo": Vector3(-4, 0, 0)})], [0.8, _am({"hoja_*0": Vector3(0, 48, 0), "hoja_*1": Vector3(0, 74, 0), "cuerpo": Vector3(-8, 0, 0), "p:cabeza": Vector3(0, 0.2, 0)})], [1.5, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.6, _am({"hoja_*0": Vector3(0, 44, 0), "hoja_*1": Vector3(0, -80, 0)})], [0.9, _am({"hoja_*0": Vector3(0, -34, 0), "hoja_*1": Vector3(0, 68, 0), "p:cuerpo": Vector3(0, 0.05, -0.2), "p:cabeza": Vector3(0, -0.2, 0)})], [1.8, _am({"hoja_*0": Vector3(0, -30, 0), "hoja_*1": Vector3(0, 60, 0), "cuerpo": Vector3(0, 0, 4)})], [2.6, _am({"hoja_*0": Vector3(0, 40, 0), "hoja_*1": Vector3(0, -76, 0), "cuerpo": Vector3(-6, 0, 0), "p:cabeza": Vector3(0, 0.24, 0)})], [3.4, {}]]]
		&"armario_ballenato": # portazo doble y tragada / escupe el guardarropa y lo vuelve a aspirar
			o["attack_a"] = [1.9, [[0.0, {}], [0.45, _am({"hoja_*": Vector3(0, 38, 0), "cuerpo": Vector3(6, 0, 0)})], [0.65, _am({"hoja_*": Vector3(0, -80, 0), "cuerpo": Vector3(-5, 0, 0), "p:cuerpo": Vector3(0, 0, -0.12), "aleta_*": Vector3(0, 0, 30)})], [1.1, _am({"hoja_*": Vector3(0, 30, 0), "cuerpo": Vector3(-9, 0, 0), "p:cuerpo": Vector3(0, 0.03, -0.3), "p:lengua": Vector3(0, 0, -0.3)})], [1.9, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.8, _am({"hoja_*": Vector3(0, 34, 0), "cuerpo": Vector3(9, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0.1), "e:lomo": Vector3(1.2, 1.1, 1.2)})], [1.1, _am({"hoja_*": Vector3(0, -86, 0), "cuerpo": Vector3(-8, 0, 0), "p:abrigo_0": Vector3(0, 0, -0.5), "p:abrigo_1": Vector3(0, 0, -0.5), "e:chorro": Vector3(1.8, 2.6, 1.8), "p:lengua": Vector3(0, 0, -0.3)})], [2.0, _am({"hoja_*": Vector3(0, -80, 0), "cuerpo": Vector3(4, 0, 0), "abrigo_0": Vector3(24, 0, 0), "abrigo_1": Vector3(24, 0, 0)})],
				[3.0, _am({"hoja_*": Vector3(0, 32, 0), "cuerpo": Vector3(6, 0, 0), "e:lomo": Vector3(1.15, 1.1, 1.15), "cola_0": Vector3(-20, 0, 0)})], [3.8, {}]]]
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)

extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Las veinte criaturas de La Kermés de la Última Rifa (Pantano de las Almas): los juegos, los premios y los que cobraban la entrada,
## sesenta años después de la noche en que tenían que irse. Mismo armado y animaciones en código que las otras zonas.

const Salon := preload("res://src/enemies/ultima_pieza/cuerpo_salon.gd") ## patas de bicho, corona y filas de piezas

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"acero": ["hierro", "c4ccd0", 0.22, 2.2, 1.0, 0.9], "agua": ["membrana", "5cb4d8", 0.08, 1.2, 0.42, 0.0],
	"aleta": ["membrana", "ffb070", 0.2, 1.8, 0.75, 0.0], "azucar": ["tela", "f8b4d8", 1.0, 2.0, 1.0, 0.0],
	"azucar_c": ["tela", "fcd4ec", 1.0, 2.2, 1.0, 0.0], "azucar_l": ["tela", "c8a4f0", 1.0, 2.0, 1.0, 0.0],
	"bolsa": ["membrana", "e0f4fc", 0.1, 1.4, 0.4, 0.0], "bronce": ["bronce", "c8963c", 0.3, 2.0, 1.0, 0.9],
	"bronce_p": ["bronce", "b09450", 0.4, 2.0, 1.0, 0.7], "bronce_v": ["bronce", "5c8c64", 0.45, 2.0, 1.0, 0.6],
	"caja_ama": ["madera_tabla", "f0b83c", 0.45, 1.8, 1.0, 0.0], "caja_azul": ["madera_tabla", "3468b4", 0.45, 1.8, 1.0, 0.0],
	"caramelo": ["membrana", "f05c9c", 0.12, 1.4, 0.8, 0.0], "carton": ["cuero", "ecc4a0", 0.7, 1.4, 1.0, 0.0],
	"carton_c": ["cera", "a8d4dc", 0.85, 1.2, 1.0, 0.0], "chapa_amarilla": ["hierro", "f0c444", 0.35, 2.0, 1.0, 0.4],
	"chapa_azul": ["hierro", "3c78b8", 0.35, 2.0, 1.0, 0.5], "chapa_roja": ["hierro", "d03c34", 0.3, 2.0, 1.0, 0.5],
	"chapa_verde": ["hierro", "3c9470", 0.35, 2.0, 1.0, 0.5], "cinta_adh": ["cera", "d8c890", 0.4, 2.0, 1.0, 0.0],
	"cinta_o": ["tela", "e8b43c", 0.35, 2.2, 1.0, 0.0], "cinta_roja": ["tela", "d43444", 0.4, 2.4, 1.0, 0.0],
	"cuero": ["cuero", "6c3c28", 0.6, 2.2, 1.0, 0.0], "cuero_c": ["cuero", "e0a884", 0.7, 2.0, 1.0, 0.0],
	"escama": ["piel_bicho", "f07c2c", 0.25, 2.4, 1.0, 0.0], "escama_c": ["piel_bicho", "fcc880", 0.3, 2.2, 1.0, 0.0],
	"espejo": ["hierro", "e8f4fc", 0.05, 1.0, 1.0, 1.0], "felpa": ["pelaje", "c88c54", 0.98, 1.8, 1.0, 0.0],
	"felpa_c": ["pelaje", "f0d8ac", 0.98, 2.0, 1.0, 0.0], "globo_ama": ["cera", "f4c83c", 0.12, 1.0, 1.0, 0.0],
	"globo_azul": ["cera", "3c8cdc", 0.12, 1.0, 1.0, 0.0], "globo_osc": ["cera", "942030", 0.25, 1.0, 1.0, 0.0],
	"globo_rojo": ["cera", "dc2c3c", 0.1, 1.0, 1.0, 0.0], "globo_verde": ["cera", "4cb464", 0.12, 1.0, 1.0, 0.0],
	"goma": ["cuero", "24242c", 0.85, 1.8, 1.0, 0.0], "hierro": ["hierro", "4c4a50", 0.55, 2.4, 1.0, 0.85],
	"hilo": ["paja", "e8e0cc", 0.9, 3.0, 1.0, 0.0], "hueco": ["tela", "0c0610", 1.0, 2.0, 1.0, 0.0],
	"laca_azul": ["cera", "2c5cb0", 0.16, 1.6, 1.0, 0.0], "laca_blanca": ["cera", "f8f0e4", 0.2, 1.6, 1.0, 0.0],
	"laca_naranja": ["cera", "f08c2c", 0.2, 1.6, 1.0, 0.0], "laca_roja": ["cera", "d02c38", 0.18, 1.6, 1.0, 0.0],
	"lona_azul": ["tela", "3c70b0", 0.9, 1.6, 1.0, 0.0], "lona_crema": ["tela", "f4e8cc", 0.9, 1.6, 1.0, 0.0],
	"lona_roja": ["tela", "cc3c3c", 0.9, 1.6, 1.0, 0.0], "madera_osc": ["madera_viga", "5a3c2c", 0.8, 1.8, 1.0, 0.0],
	"madera_vieja": ["madera_tabla", "a47c54", 0.9, 2.0, 1.0, 0.0], "maiz": ["cera", "fcecb4", 0.85, 2.2, 1.0, 0.0],
	"marfil": ["colmillo", "f4e8cc", 0.35, 2.0, 1.0, 0.0], "negro": ["cuero", "18161c", 0.5, 2.0, 1.0, 0.0],
	"oro": ["oro", "e8b840", 0.22, 1.8, 1.0, 0.95], "pantalon": ["tela", "7c4c8c", 0.9, 2.0, 1.0, 0.0],
	"papel": ["cera", "f0ead8", 1.0, 2.0, 1.0, 0.0], "papel_a": ["cera", "2c8c94", 0.25, 1.4, 1.0, 0.0],
	"papel_r": ["cera", "b8285c", 0.25, 1.4, 1.0, 0.0], "pelaje_m": ["pelaje", "6c4430", 0.95, 2.2, 1.0, 0.0],
	"pelo_p": ["pelaje", "38241c", 0.9, 2.0, 1.0, 0.0], "pluma_roja": ["plumas", "e04c4c", 0.85, 2.2, 1.0, 0.0],
	"raso_rojo": ["tela", "b02840", 0.4, 2.0, 1.0, 0.0], "raso_verde": ["tela", "2c8c5c", 0.4, 2.0, 1.0, 0.0],
	"rubor": ["cuero", "e47c80", 0.6, 2.0, 1.0, 0.0], "saco": ["tela", "2c2c44", 0.8, 2.0, 1.0, 0.0],
	"soga": ["paja", "c8a468", 0.95, 3.0, 1.0, 0.0], "tabla_roja": ["madera_tabla", "b8382c", 0.55, 1.8, 1.0, 0.0],
	"tela_cuad": ["tela", "7c9cd0", 0.95, 3.4, 1.0, 0.0], "verde_c": ["cera", "b4dc6c", 0.25, 1.6, 1.0, 0.0],
	"verde_g": ["cera", "5cb048", 0.22, 1.6, 1.0, 0.0], "vidrio": ["membrana", "f0fcff", 0.05, 1.0, 0.22, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["fff0a0", 3.4], "ojo_rojo": ["ff5040", 3.6], "foco": ["ffcf5a", 3.2], "azul": ["5fa8ff", 3.2], "fatuo": ["7cffc8", 3.0], "rosa_l": ["ff7cc0", 3.0], "naranja_v": ["ff8c2c", 4.0], "corona": ["fff0c8", 4.5]}
const POR_AIRE: Array[StringName] = [&"globo_rencoroso", &"pez_bolsita"]
const RASTREROS: Array[StringName] = [&"pochoclera_furiosa", &"autito_chocador", &"gusano_loco", &"guirnalda_viva", &"pulpo_sillas", &"sapo_tejero", &"premio_mayor"]

static var _lista: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _lista.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_lista[especie] = l
	return _lista[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "kermes_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _al_aviso(_atacar(especie))


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"caballito_desbocado": _caballito(l)
		&"pato_hojalata": _pato(l)
		&"globo_rencoroso": _globo(l)
		&"copo_pegajoso": _copo(l)
		&"pochoclera_furiosa": _pochoclera(l)
		&"payaso_resorte": _payaso(l)
		&"zancudo_feria": _zancudo(l)
		&"pulpo_sillas": _pulpo(l)
		&"autito_chocador": _autito(l)
		&"ruleta_tramposa": _ruleta(l)
		&"cabezudo_bailon": _cabezudo(l)
		&"pez_bolsita": _pez(l)
		&"sapo_tejero": _sapo(l)
		&"gusano_loco": _gusano(l)
		&"campanazo_forzudo": _campanazo(l)
		&"guirnalda_viva": _guirnalda(l)
		&"cartel_asomado": _cartel(l)
		&"mono_platillero": _mono(l)
		&"peluche_remendado": _peluche(l)
		&"premio_mayor": _premio(l)

## Un par de ojos con su aro de bronce. `frente`: miran para adelante; si no, uno para cada lado.
static func _ojo(l: Array, p: String, at: Vector3, r: float, luz := "ojo", frente := true) -> void:
	_q(l, "aro_*", p, at, NULO, "toro", [r * 0.75, r * 1.25], "bronce", NULO, Vector3(90, 0, 0) if frente else Vector3(0, 0, 90))
	_q(l, "ojo_*", p, at, NULO, "esfera", [r], luz)


## Dio tantas vueltas alrededor del mismo palo que un día mordió el palo. Desde entonces va derecho y no le gusta.
static func _caballito(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.02, 0.04), NULO, "esfera", [0.3, 0.6], "laca_blanca", NULO, NULO, Vector3(0.85, 1, 1.7))
	_q(l, "cincha", "cuerpo", Vector3(0, 0, 0.02), NULO, "toro", [0.27, 0.31], "laca_roja", NULO, Vector3(90, 0, 0), Vector3(0.92, 1, 1))
	_q(l, "silla", "cuerpo", Vector3(0, 0.3, 0.06), Vector3(-6, 0, 0), "caja", [0.36, 0.08, 0.46], "laca_azul")
	_q(l, "borren", "silla", Vector3(0, 0.08, 0.2), Vector3(-20, 0, 0), "prisma", [0.3, 0.16, 0.06], "oro")
	_q(l, "borren_a", "silla", Vector3(0, 0.07, -0.2), Vector3(14, 0, 0), "prisma", [0.2, 0.14, 0.06], "oro")
	_q(l, "cano", "cuerpo", Vector3(0, 0.12, 0.06), Vector3(4, 0, 3), "cono", [0.035, 0.035, 2.0, 12], "bronce", Vector3(0, 0.42, 0))
	for k in 7:
		_q(l, "filete_%d" % k, "cano", Vector3(0.04 * sin(k * 1.2), -0.3 + 0.24 * k, 0.04 * cos(k * 1.2)), Vector3(0, -69 * k, 24), "caja", [0.02, 0.2, 0.012], "laca_roja")
	_q(l, "punta", "cano", Vector3(0, 1.42, 0), Vector3(0, 0, 20), "cono", [0.0, 0.045, 0.16, 8], "hierro")
	_q(l, "pecho", "cuerpo", Vector3(0, 0.02, -0.42), NULO, "esfera", [0.24, 0.5], "laca_blanca")
	_q(l, "cascabel_0", "pecho", Vector3(0, -0.1, -0.23), NULO, "esfera", [0.045], "oro")
	_q(l, "cascabel_1", "pecho", Vector3(-0.12, -0.04, -0.2), NULO, "esfera", [0.04], "oro")
	_q(l, "cascabel_2", "pecho", Vector3(0.12, -0.04, -0.2), NULO, "esfera", [0.04], "oro")
	_q(l, "cuello", "pecho", Vector3(0, 0.16, -0.06), Vector3(-32, 0, 0), "cono", [0.12, 0.2, 0.56, 12], "laca_blanca", Vector3(0, 0.24, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.52, -0.02), Vector3(66, 0, 0), "esfera", [0.14, 0.3], "laca_blanca", NULO, NULO, Vector3(0.9, 1, 1.1))
	_q(l, "morro", "cabeza", Vector3(0, -0.02, -0.2), NULO, "cono", [0.085, 0.12, 0.32, 12], "laca_blanca", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "belfo", "morro", Vector3(0, 0.0, -0.23), NULO, "esfera", [0.085, 0.14], "rubor")
	_q(l, "quijada", "cabeza", Vector3(0, -0.1, -0.12), Vector3(-12, 0, 0), "caja", [0.12, 0.05, 0.3], "laca_blanca", Vector3(0, 0, -0.1))
	for k in 4:
		_q(l, "diente_%d" % k, "morro", Vector3(-0.045 + 0.03 * k, -0.07, -0.24), Vector3(8, 0, 0), "caja", [0.026, 0.05, 0.03], "marfil")
	_q(l, "oreja_*", "cabeza", Vector3(0.07, 0.13, 0.04), Vector3(-20, 0, -14), "prisma", [0.07, 0.17, 0.04], "laca_blanca", Vector3(0, 0.07, 0))
	_ojo(l, "cabeza", Vector3(0.115, 0.04, -0.05), 0.036, "ojo_rojo", false)
	_q(l, "bocado", "morro", Vector3(0, -0.03, -0.1), NULO, "toro", [0.1, 0.122], "oro", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "crin_%d" % k, "cuello", Vector3(0, 0.02 + 0.09 * k, 0.13 - 0.012 * k), Vector3(30 + 8 * k, 0, 12 - 8 * (k % 3)), "prisma", [0.07, 0.26, 0.1], ["laca_roja","oro"][k%2], Vector3(0, 0.05, 0.05))
	_q(l, "penacho", "cabeza", Vector3(0, 0.16, 0.02), Vector3(-14, 0, 0), "prisma", [0.09, 0.3, 0.03], "pluma_roja", Vector3(0, 0.12, 0))
	for k in 4:
		_q(l, "cola_%d" % k, "cuerpo" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.12, 0.48) if k == 0 else Vector3(0, -0.16, 0.01), Vector3((38 if k == 0 else -12), 0, 6 - 4 * k), "cono", [0.075 - 0.014 * k, 0.085 - 0.014 * k, 0.2, 8], ["laca_roja","oro"][k%2], Vector3(0, -0.08, 0.0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.16, -0.14, -0.42 + 0.84 * k), Vector3(-14 + 20 * k, 0, 2), 0.46, 0.085, 0.055, "laca_blanca")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.44, 0), Vector3(14 - 20 * k, 0, -2), 0.4, 0.052, 0.038, "laca_blanca")
		_q(l, "vaso_*%d" % k, "cana_*%d" % k, Vector3(0, -0.4, 0), NULO, "cono", [0.045, 0.07, 0.08, 10], "oro")
	Salon._corona(l, "cabeza", Vector3(0, 0.42, 0), 0.14)


## Setenta años de perdigones y ni uno le pegó en el centro. Se bajó del riel para enseñarle a alguien a apuntar.
static func _pato(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0.02), NULO, "esfera", [0.27, 0.46], "chapa_amarilla", NULO, NULO, Vector3(0.8, 1, 1.45))
	_q(l, "costura", "cuerpo", NULO, NULO, "toro", [0.285, 0.3], "acero", NULO, Vector3(0, 0, 90), Vector3(1, 0.95, 1.45))
	for k in 3:
		_q(l, "blanco_*%d" % k, "cuerpo", Vector3(0.2 + 0.012 * k, 0.0, 0.04), Vector3(0, 0, 90), "cono", [0.17 - 0.055 * k, 0.17 - 0.055 * k, 0.02, 18], ["laca_blanca","laca_roja","laca_blanca"][k])
	for k in 5:
		_q(l, "hoyo_%d" % k, "cuerpo", Vector3(-0.19 + 0.02 * (k % 2), 0.1 - 0.07 * k, -0.18 + 0.09 * ((k * 2) % 5)), Vector3(0, 0, 90), "cono", [0.022, 0.022, 0.06, 8], "hueco")
	_q(l, "pechera", "cuerpo", Vector3(0, 0.06, -0.3), NULO, "esfera", [0.18, 0.32], "chapa_amarilla")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.4, -0.36), NULO, "esfera", [0.17, 0.32], "chapa_verde")
	_q(l, "cinta", "cabeza", Vector3(0, -0.15, 0.01), NULO, "toro", [0.1, 0.135], "laca_blanca")
	_q(l, "pico_alto", "cabeza", Vector3(0, 0.0, -0.13), Vector3(4, 0, 0), "prisma", [0.18, 0.26, 0.05], "laca_naranja", Vector3(0, 0, -0.1), Vector3(-90, 0, 0))
	_q(l, "pico_bajo", "cabeza", Vector3(0, -0.05, -0.12), Vector3(-6, 0, 0), "prisma", [0.15, 0.22, 0.04], "laca_naranja", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.12, 0.05, -0.08), 0.034, "ojo", false)
	_q(l, "ceja_*", "cabeza", Vector3(0.125, 0.1, -0.09), Vector3(0, 0, -20), "caja", [0.02, 0.02, 0.1], "hierro")
	_q(l, "ala_*", "cuerpo", Vector3(0.24, 0.08, 0.04), Vector3(0, 0, 8), "prisma", [0.36, 0.3, 0.03], "chapa_verde", Vector3(0, -0.08, 0.04), Vector3(180, 90, 0))
	_q(l, "remache_*", "ala_*", Vector3(0.02, 0.02, 0.0), NULO, "esfera", [0.026], "acero")
	for k in 3:
		_q(l, "cola_%d" % k, "cuerpo", Vector3(-0.07 + 0.07 * k, 0.12, 0.34), Vector3(54, 0, 8 - 8 * k), "prisma", [0.09, 0.24, 0.02], ["chapa_verde","chapa_amarilla","chapa_verde"][k], Vector3(0, 0.09, 0))
	_q(l, "llave", "cuerpo", Vector3(0, 0.2, 0.14), NULO, "cono", [0.02, 0.02, 0.16, 8], "bronce", Vector3(0, 0.06, 0))
	_q(l, "aleta_*", "llave", Vector3(0.0, 0.16, 0), NULO, "toro", [0.03, 0.055], "bronce", Vector3(0.05, 0, 0), Vector3(90, 0, 0))
	_q(l, "carro", "cuerpo", Vector3(0, -0.3, 0), NULO, "caja", [0.24, 0.12, 0.66], "hierro")
	for k in 3:
		_q(l, "rueda_*%d" % k, "carro", Vector3(0.14, -0.13, -0.24 + 0.24 * k), NULO, "cono", [0.13, 0.13, 0.05, 14], "laca_roja", NULO, Vector3(0, 0, 90))
		_q(l, "maza_*%d" % k, "rueda_*%d" % k, Vector3(0.03, 0, 0), NULO, "caja", [0.012, 0.2, 0.03], "oro")
	for k in 5:
		_q(l, "eslabon_%d" % k, "carro" if k == 0 else "eslabon_%d" % (k - 1), Vector3(0, 0.0, 0.36) if k == 0 else Vector3(0, -0.0, 0.09), Vector3((20 if k == 0 else -4), 0, 90 * (k % 2)), "toro", [0.02, 0.045], "hierro", Vector3(0, 0, 0.04), NULO, Vector3(1, 1, 1.3))
	Salon._corona(l, "cabeza", Vector3(0, 0.32, 0), 0.13)


## Un nene lo soltó sin querer. Él no lo ve así.
static func _globo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.75, 0), NULO, "esfera", [0.38, 0.92], "globo_rojo")
	_q(l, "brillo_g", "cuerpo", Vector3(-0.2, 0.2, -0.24), Vector3(0, 0, 24), "esfera", [0.05, 0.16], "laca_blanca")
	_q(l, "nudo", "cuerpo", Vector3(0, -0.47, 0), NULO, "cono", [0.03, 0.075, 0.09, 10], "globo_osc")
	_q(l, "aro_n", "nudo", Vector3(0, -0.04, 0), NULO, "toro", [0.03, 0.06], "globo_osc")
	_ojo(l, "cuerpo", Vector3(0.14, 0.08, -0.34), 0.055, "ojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.15, 0.18, -0.345), Vector3(14, 0, -26), "caja", [0.16, 0.03, 0.03], "negro")
	_q(l, "boca", "cuerpo", Vector3(0, -0.12, -0.345), Vector3(-14, 0, 0), "toro", [0.05, 0.075], "globo_osc", NULO, Vector3(90, 0, 0), Vector3(1.7, 1, 1))
	for k in 5:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.08 + 0.04 * k, 0.02, -0.02), NULO, "prisma", [0.035, 0.05, 0.02], "marfil", NULO, Vector3(180, 0, 0))
	_q(l, "parche", "cuerpo", Vector3(0.24, 0.2, -0.21), Vector3(24, -48, 20), "caja", [0.13, 0.13, 0.012], "cinta_adh")
	_q(l, "parche_b", "cuerpo", Vector3(0.24, 0.2, -0.212), Vector3(24, -48, -40), "caja", [0.05, 0.17, 0.014], "cinta_adh")
	for k in 9:
		_q(l, "hilo_%d" % k, "nudo" if k == 0 else "hilo_%d" % (k - 1), Vector3(0, -0.05, 0) if k == 0 else Vector3(0, -0.11, 0), Vector3((6 if k == 0 else 3 - 6 * (k % 2)), 0, 5 - 10 * (k % 2)), "cono", [0.008, 0.008, 0.12, 6], "hilo", Vector3(0, -0.05, 0))
	_q(l, "muneca", "hilo_8", Vector3(0, -0.12, 0), NULO, "toro", [0.05, 0.07], "cinta_roja", NULO, Vector3(0, 0, 20))
	_q(l, "mono_c", "muneca", Vector3(0, 0.02, -0.05), NULO, "prisma", [0.12, 0.07, 0.03], "cinta_roja")
	for k in 3:
		_q(l, "globito_%d" % k, "cuerpo", Vector3(0.3 * sin(k * 2.09 + 0.5), -0.44 - 0.06 * k, 0.3 * cos(k * 2.09 + 0.5)), NULO, "esfera", [0.13, 0.32], ["globo_ama","globo_azul","globo_verde"][k])
		_q(l, "pitu_%d" % k, "globito_%d" % k, Vector3(0, -0.16, 0), NULO, "cono", [0.012, 0.03, 0.04, 8], "globo_osc")
		_q(l, "piolin_%d" % k, "globito_%d" % k, Vector3(0, -0.17, 0), Vector3(0, 0, (k - 1) * 16), "cono", [0.006, 0.006, 0.5, 5], "hilo", Vector3(0, -0.24, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.3, -0.16, -0.1), Vector3(20, 0, 34), "cono", [0.02, 0.026, 0.34, 8], "hilo", Vector3(0, -0.16, 0))
	_q(l, "mano_*", "brazo_*", Vector3(0, -0.34, 0), NULO, "esfera", [0.07, 0.13], "globo_rojo")
	Salon._corona(l, "cuerpo", Vector3(0, 0.66, 0), 0.17)


## Azúcar, aire y sesenta años de mosquitos. Abraza a todo el mundo y no sabe soltar.
static func _copo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.98, 0), NULO, "esfera", [0.4, 0.74], "azucar")
	for k in 8:
		_q(l, "rizo_%d" % k, "cuerpo", Vector3(0.3 * sin(k * 0.785), -0.16 + 0.11 * (k % 4), 0.3 * cos(k * 0.785)), NULO, "esfera", [0.19 - 0.02 * (k % 3), 0.32], ["azucar","azucar_c","azucar_l"][k%3])
	_q(l, "mona", "cuerpo", Vector3(0, 0.36, 0.02), NULO, "esfera", [0.24, 0.34], "azucar_c")
	_q(l, "rulo_a", "mona", Vector3(0.06, 0.16, 0), Vector3(0, 0, -24), "cono", [0.02, 0.12, 0.24, 10], "azucar", Vector3(0, 0.06, 0))
	_q(l, "rulo_b", "rulo_a", Vector3(0.02, 0.18, 0), Vector3(0, 0, -60), "cono", [0.0, 0.03, 0.14, 8], "azucar_l", Vector3(0, 0.05, 0))
	_q(l, "palo", "cuerpo", Vector3(0, -0.3, 0), NULO, "cono", [0.035, 0.035, 0.66, 10], "papel", Vector3(0, -0.3, 0))
	_q(l, "taco", "palo", Vector3(0, -0.62, 0), NULO, "cono", [0.05, 0.09, 0.07, 12], "caramelo")
	for k in 3:
		_q(l, "cinta_p%d" % k, "palo", Vector3(0, -0.16 - 0.14 * k, 0), Vector3(0, 0, 16), "toro", [0.028, 0.044], "laca_roja")
	_ojo(l, "cuerpo", Vector3(0.13, 0.04, -0.36), 0.048, "ojo")
	_q(l, "boca", "cuerpo", Vector3(0, -0.12, -0.37), Vector3(-10, 0, 0), "esfera", [0.1, 0.12], "hueco")
	_q(l, "baba", "boca", Vector3(0.0, -0.06, -0.02), NULO, "cono", [0.02, 0.008, 0.16, 8], "caramelo", Vector3(0, -0.06, 0))
	_q(l, "lengua", "boca", Vector3(0, -0.02, -0.05), Vector3(12, 0, 0), "caja", [0.08, 0.02, 0.14], "rubor", Vector3(0, 0, -0.03))
	for k in 3:
		_q(l, "brazo_*%d" % k, "cuerpo" if k == 0 else "brazo_*%d" % (k - 1), Vector3(0.34, -0.02, -0.06) if k == 0 else Vector3(0, -0.17, 0), Vector3((10 if k == 0 else 16), 0, (62 if k == 0 else -18)), "cono", [0.075 - 0.014 * k, 0.055 - 0.014 * k, 0.2, 8], ["azucar","azucar_c","azucar_l"][k], Vector3(0, -0.09, 0))
	_q(l, "hebra_*", "brazo_*2", Vector3(0, -0.18, 0), Vector3(0, 0, -20), "cono", [0.02, 0.004, 0.24, 6], "caramelo", Vector3(0, -0.1, 0))
	for k in 4:
		_q(l, "mosquito_%d" % k, "cuerpo", Vector3(0.42 * sin(k * 1.57 + 0.4), 0.02 + 0.12 * (k % 2), 0.42 * cos(k * 1.57 + 0.4)), NULO, "esfera", [0.022], "negro")
		_q(l, "alita_%d" % k, "mosquito_%d" % k, Vector3(0, 0.02, 0), Vector3(0, 40 * k, 0), "caja", [0.08, 0.004, 0.025], "vidrio")
	Salon._corona(l, "mona", Vector3(0, 0.46, 0), 0.15)


## Le echaron un puño de maíz y la dejaron prendida. Todavía queda un grano que no saltó, y es el que la tiene así.
static func _pochoclera(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0.0), NULO, "caja", [0.62, 0.36, 0.5], "chapa_roja")
	_q(l, "zocalo", "cuerpo", Vector3(0, -0.19, 0), NULO, "caja", [0.68, 0.05, 0.56], "oro")
	_q(l, "panel", "cuerpo", Vector3(0, 0.02, -0.256), NULO, "caja", [0.42, 0.2, 0.012], "laca_blanca")
	for k in 4:
		_q(l, "raya_%d" % k, "cuerpo", Vector3(-0.24 + 0.16 * k, 0.0, 0.256), NULO, "caja", [0.07, 0.34, 0.012], "laca_blanca")
	_q(l, "vitrina", "cuerpo", Vector3(0, 0.4, 0), NULO, "caja", [0.56, 0.46, 0.44], "vidrio")
	for k in 7:
		_q(l, "pochoclo_%d" % k, "vitrina", Vector3(-0.18 + 0.06 * k, -0.16 + 0.05 * (k % 3), -0.12 + 0.08 * (k % 4)), Vector3(40 * k, 30 * k, 0), "esfera", [0.07, 0.11], "maiz")
	_q(l, "olla", "vitrina", Vector3(0, 0.1, 0), NULO, "cono", [0.12, 0.09, 0.14, 12], "acero")
	_q(l, "tapa_o", "olla", Vector3(0, 0.07, 0.1), Vector3(-18, 0, 0), "cono", [0.03, 0.125, 0.04, 12], "acero", Vector3(0, 0.02, -0.1))
	_q(l, "poste_*", "vitrina", Vector3(0.27, 0, -0.21), NULO, "caja", [0.03, 0.46, 0.03], "oro")
	_q(l, "poste_t*", "vitrina", Vector3(0.27, 0, 0.21), NULO, "caja", [0.03, 0.46, 0.03], "oro")
	_q(l, "techo", "cuerpo", Vector3(0, 0.65, 0.22), NULO, "caja", [0.7, 0.05, 0.56], "chapa_roja", Vector3(0, 0.02, -0.22))
	for k in 6:
		_q(l, "feston_%d" % k, "techo", Vector3(-0.29 + 0.116 * k, -0.02, -0.5), NULO, "prisma", [0.11, 0.12, 0.02], ["laca_blanca","chapa_roja"][k%2], NULO, Vector3(180, 0, 0))
	_q(l, "colmillo_*", "techo", Vector3(0.18, -0.06, -0.46), NULO, "cono", [0.03, 0.0, 0.12, 8], "marfil", Vector3(0, -0.05, 0))
	_q(l, "chimenea", "techo", Vector3(0.2, 0.05, -0.12), NULO, "cono", [0.04, 0.05, 0.18, 10], "hierro", Vector3(0, 0.08, 0))
	_q(l, "gorrito", "techo", Vector3(0, 0.05, -0.22), NULO, "cono", [0.06, 0.22, 0.12, 12], "laca_blanca", Vector3(0, 0.05, 0))
	_q(l, "bolita", "gorrito", Vector3(0, 0.13, 0), NULO, "esfera", [0.05], "maiz")
	_ojo(l, "cuerpo", Vector3(0.16, 0.1, -0.262), 0.05, "foco")
	_q(l, "ceja_*", "cuerpo", Vector3(0.16, 0.19, -0.265), Vector3(0, 0, -22), "caja", [0.16, 0.035, 0.03], "hierro")
	_q(l, "boca", "cuerpo", Vector3(0, -0.06, -0.264), NULO, "caja", [0.3, 0.08, 0.012], "hueco")
	for k in 5:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.11 + 0.055 * k, 0.03, -0.008), NULO, "prisma", [0.045, 0.05, 0.014], "maiz", NULO, Vector3(180, 0, 0))
	_q(l, "manija", "cuerpo", Vector3(0, 0.12, 0.3), Vector3(30, 0, 0), "caja", [0.5, 0.03, 0.03], "madera_vieja", Vector3(0, 0, 0.16))
	_q(l, "barra_*", "manija", Vector3(0.22, 0, 0.08), NULO, "caja", [0.03, 0.03, 0.2], "hierro")
	_q(l, "rueda_*", "cuerpo", Vector3(0.36, -0.26, 0.08), NULO, "cono", [0.34, 0.34, 0.05, 18], "laca_roja", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "rayo_*%d" % k, "rueda_*", Vector3(0.02, 0, 0), Vector3(60 * k, 0, 0), "caja", [0.03, 0.62, 0.035], "oro")
	_q(l, "rueda_a", "cuerpo", Vector3(0, -0.44, -0.2), NULO, "cono", [0.14, 0.14, 0.06, 14], "laca_roja", NULO, Vector3(0, 0, 90))
	_q(l, "horq", "cuerpo", Vector3(0, -0.3, -0.2), NULO, "caja", [0.1, 0.2, 0.04], "hierro")
	Salon._corona(l, "techo", Vector3(0, 0.46, -0.22), 0.17)


## Lo apretaron en la caja a las doce menos cinco y nadie dio manija a las doce. Cuando saltó ya no quedaba nadie para asustar.
static func _payaso(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.36, 0.02), NULO, "caja", [0.66, 0.6, 0.66], "caja_azul")
	for k in 4:
		_q(l, "cara_%d" % k, "cuerpo", Vector3(0.336 * sin(k * 1.5708), 0, 0.336 * cos(k * 1.5708)), Vector3(0, 90 * k, 0), "caja", [0.4, 0.4, 0.012], ["laca_roja","caja_ama"][k%2], NULO, Vector3(0, 0, 45))
	_q(l, "canto_*", "cuerpo", Vector3(0.32, 0.0, -0.32), NULO, "caja", [0.06, 0.64, 0.06], "oro")
	_q(l, "canto_t*", "cuerpo", Vector3(0.32, 0.0, 0.32), NULO, "caja", [0.06, 0.64, 0.06], "oro")
	_q(l, "fondo", "cuerpo", Vector3(0, 0.29, 0), NULO, "caja", [0.56, 0.03, 0.56], "hueco")
	_q(l, "tapa", "cuerpo", Vector3(0, 0.31, 0.32), Vector3(-112, 0, 0), "caja", [0.68, 0.05, 0.68], "caja_azul", Vector3(0, 0, -0.33))
	_q(l, "manija", "cuerpo", Vector3(0.36, -0.02, 0.0), NULO, "cono", [0.025, 0.025, 0.12, 8], "bronce", NULO, Vector3(0, 0, 90))
	_q(l, "codo_m", "manija", Vector3(0.06, -0.08, 0), NULO, "caja", [0.03, 0.2, 0.04], "bronce")
	_q(l, "perilla", "codo_m", Vector3(0.06, -0.09, 0), NULO, "esfera", [0.05], "laca_roja")
	_q(l, "zapata_*", "cuerpo", Vector3(0.24, -0.32, -0.1), NULO, "esfera", [0.13, 0.08], "laca_roja", NULO, NULO, Vector3(1, 1, 1.7))
	for k in 6:
		_q(l, "resorte_%d" % k, "cuerpo" if k == 0 else "resorte_%d" % (k - 1), Vector3(0, 0.3, 0) if k == 0 else Vector3(0, 0.1, 0), Vector3((-4 if k == 0 else 2), 0, 4 - 8 * (k % 2)), "toro", [0.115, 0.15], "acero")
		_q(l, "tirante_%d" % k, "resorte_%d" % k, Vector3(0.13 - 0.26 * (k % 2), 0.05, 0), Vector3(12, 0, (k % 2) * 6 - 3), "cono", [0.014, 0.014, 0.13, 6], "acero")
	_q(l, "torso", "resorte_5", Vector3(0, 0.08, 0), NULO, "cono", [0.13, 0.21, 0.36, 12], "raso_verde", Vector3(0, 0.14, 0))
	for k in 3:
		_q(l, "pompon_%d" % k, "torso", Vector3(0, 0.06 + 0.09 * k, -0.18 + 0.02 * k), NULO, "esfera", [0.045], "laca_roja")
	_q(l, "gorguera", "torso", Vector3(0, 0.32, 0), NULO, "cono", [0.1, 0.27, 0.06, 16], "laca_blanca")
	_q(l, "cabeza", "torso", Vector3(0, 0.48, 0), NULO, "esfera", [0.18, 0.36], "laca_blanca")
	_q(l, "narizon", "cabeza", Vector3(0, -0.01, -0.19), NULO, "esfera", [0.06], "laca_roja")
	_ojo(l, "cabeza", Vector3(0.075, 0.06, -0.155), 0.036, "ojo_rojo")
	_q(l, "rombo_*", "cabeza", Vector3(0.075, 0.07, -0.158), NULO, "caja", [0.05, 0.16, 0.01], "raso_verde")
	_q(l, "sonrisa", "cabeza", Vector3(0, -0.09, -0.152), Vector3(-16, 0, 0), "caja", [0.19, 0.055, 0.02], "laca_roja")
	_q(l, "dentadura", "sonrisa", Vector3(0, 0.0, -0.008), NULO, "caja", [0.15, 0.025, 0.014], "marfil")
	_q(l, "mota_*", "cabeza", Vector3(0.18, 0.05, 0.03), NULO, "esfera", [0.13, 0.22], "laca_naranja")
	_q(l, "gorro", "cabeza", Vector3(0.04, 0.16, 0.01), Vector3(0, 0, -16), "cono", [0.0, 0.13, 0.36, 12], "caja_ama", Vector3(0, 0.14, 0))
	_q(l, "borla", "gorro", Vector3(0, 0.33, 0), NULO, "esfera", [0.05], "laca_blanca")
	_q(l, "brazo_*", "torso", Vector3(0.15, 0.26, 0), Vector3(20, 0, 48), "cono", [0.05, 0.07, 0.3, 10], "raso_verde", Vector3(0, -0.13, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.28, 0), Vector3(34, 0, -20), "cono", [0.045, 0.05, 0.28, 10], "raso_verde", Vector3(0, -0.12, 0))
	_q(l, "guante_*", "antebrazo_*", Vector3(0, -0.28, 0), NULO, "esfera", [0.09, 0.15], "laca_blanca")
	for k in 3:
		_q(l, "dedo_*%d" % k, "guante_*", Vector3(-0.05 + 0.05 * k, -0.08, -0.02), Vector3(10, 0, -14 + 14 * k), "cono", [0.022, 0.028, 0.1, 8], "laca_blanca", Vector3(0, -0.03, 0))
	Salon._corona(l, "gorro", Vector3(0, 0.56, 0), 0.13)


## Se subió a los zancos para ver el final de la fila. Todavía no lo ve, así que sigue subiendo.
static func _zancudo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 2.28, 0), NULO, "cono", [0.15, 0.17, 0.3, 12], "pantalon")
	_q(l, "torso", "cuerpo", Vector3(0, 0.14, 0), NULO, "cono", [0.14, 0.15, 0.42, 12], "saco", Vector3(0, 0.2, 0))
	_q(l, "faldon_*", "torso", Vector3(0.08, 0.02, 0.13), Vector3(14, 0, -6), "prisma", [0.14, 0.44, 0.03], "saco", Vector3(0, -0.16, 0), Vector3(180, 0, 0))
	_q(l, "chaleco", "torso", Vector3(0, 0.2, -0.115), NULO, "caja", [0.16, 0.34, 0.05], "raso_verde")
	for k in 3:
		_q(l, "boton_%d" % k, "chaleco", Vector3(0, 0.1 - 0.1 * k, -0.03), NULO, "esfera", [0.018], "oro")
	_q(l, "mono", "torso", Vector3(0, 0.4, -0.12), NULO, "prisma", [0.16, 0.07, 0.04], "laca_roja")
	_q(l, "cabeza", "torso", Vector3(0, 0.56, 0), Vector3(6, 0, 0), "esfera", [0.12, 0.27], "marfil")
	_q(l, "narizota", "cabeza", Vector3(0, 0.0, -0.12), NULO, "cono", [0.012, 0.034, 0.18, 8], "rubor", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "bigote_*", "cabeza", Vector3(0.05, -0.055, -0.115), Vector3(0, 0, -16), "cono", [0.006, 0.022, 0.16, 8], "negro", Vector3(0.06, 0, 0), Vector3(0, 0, -90))
	_ojo(l, "cabeza", Vector3(0.046, 0.04, -0.1), 0.024, "ojo")
	_q(l, "galera", "cabeza", Vector3(0, 0.1, 0.0), Vector3(-8, 0, 4), "cono", [0.12, 0.1, 0.36, 14], "saco", Vector3(0, 0.17, 0))
	_q(l, "ala_g", "galera", Vector3(0, 0.0, 0), NULO, "cono", [0.19, 0.19, 0.02, 16], "saco")
	_q(l, "cinta_g", "galera", Vector3(0, 0.05, 0), NULO, "toro", [0.095, 0.112], "laca_roja")
	_q(l, "brazo_*", "torso", Vector3(0.16, 0.36, 0), Vector3(10, 0, 26), "cono", [0.04, 0.055, 0.4, 10], "saco", Vector3(0, -0.18, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(26, 0, -14), "cono", [0.032, 0.04, 0.4, 10], "saco", Vector3(0, -0.18, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.4, 0), NULO, "esfera", [0.05, 0.13], "laca_blanca")
	_q(l, "baston", "mano_d", Vector3(0, -0.04, -0.02), Vector3(60, 0, 0), "cono", [0.016, 0.016, 1.0, 8], "madera_osc", Vector3(0, -0.24, 0))
	_q(l, "pomo", "baston", Vector3(0, 0.28, 0), NULO, "esfera", [0.036], "oro")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.1, 0), Vector3(-4, 0, 5), 1.12, 0.11, 0.13, "pantalon")
	for k in 4:
		_q(l, "franja_*%d" % k, "pata_*0", Vector3(0, -0.14 - 0.26 * k, 0), NULO, "toro", [0.1 + 0.006 * k, 0.122 + 0.006 * k], "laca_blanca")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -1.08, 0), Vector3(8, 0, -5), 1.06, 0.045, 0.038, "madera_vieja")
	_q(l, "estribo_*", "cana_*0", Vector3(0, -0.12, -0.05), NULO, "caja", [0.1, 0.04, 0.18], "madera_osc")
	for k in 3:
		_q(l, "soga_*%d" % k, "cana_*0", Vector3(0, -0.2 - 0.3 * k, 0), NULO, "toro", [0.036, 0.056], "soga")
	_q(l, "taco_*", "cana_*0", Vector3(0, -1.05, 0), NULO, "cono", [0.045, 0.065, 0.08, 10], "hierro")
	Salon._corona(l, "galera", Vector3(0, 0.56, 0), 0.14)


## Las sillas voladoras se cansaron de volver siempre al mismo lugar. Se soltaron de la feria, no del centro.
static func _pulpo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.0, 0), NULO, "cono", [0.2, 0.28, 0.9, 14], "chapa_azul")
	for k in 6:
		_q(l, "varilla_%d" % k, "cuerpo", Vector3(0.245 * sin(k * 1.047), 0, 0.245 * cos(k * 1.047)), Vector3(-5 * cos(k * 1.047), 0, 5 * sin(k * 1.047)), "caja", [0.03, 0.84, 0.03], "oro")
	_q(l, "espejo_*", "cuerpo", Vector3(0.17, 0.12, -0.17), Vector3(0, -45, 0), "caja", [0.15, 0.3, 0.02], "espejo")
	_ojo(l, "cuerpo", Vector3(0.1, 0.2, -0.235), 0.045, "ojo")
	_q(l, "boca", "cuerpo", Vector3(0, -0.12, -0.245), NULO, "caja", [0.2, 0.09, 0.03], "hueco")
	_q(l, "labio", "boca", Vector3(0, -0.05, -0.01), NULO, "caja", [0.24, 0.03, 0.04], "oro")
	_q(l, "techo", "cuerpo", Vector3(0, 0.5, 0), NULO, "cono", [0.72, 0.24, 0.16, 18], "lona_roja", Vector3(0, 0.04, 0))
	for k in 9:
		_q(l, "gajo_%d" % k, "techo", Vector3(0.69 * sin(k * 0.698), 0.05, 0.69 * cos(k * 0.698)), Vector3(0, 40 * k, 0), "prisma", [0.42, 0.2, 0.03], ["lona_crema","lona_azul","lona_crema"][k%3], NULO, Vector3(180, 0, 0))
	_q(l, "aguja", "techo", Vector3(0, 0.12, 0), NULO, "cono", [0.1, 0.5, 0.24, 14], "lona_crema", Vector3(0, 0.1, 0))
	_q(l, "bolon", "aguja", Vector3(0, 0.26, 0), NULO, "esfera", [0.07], "foco")
	for k in 6:
		_q(l, "cadena_%d" % k, "techo", Vector3(0.62 * sin(k * 1.047 + 0.5), 0.04, 0.62 * cos(k * 1.047 + 0.5)), Vector3(0, 60 * k + 28.6, 0), "cono", [0.01, 0.01, 0.62, 6], "hierro", Vector3(0, -0.31, 0))
		_q(l, "silla_%d" % k, "cadena_%d" % k, Vector3(0, -0.62, 0), NULO, "caja", [0.2, 0.03, 0.18], ["laca_roja","caja_ama","raso_verde"][k%3])
		_q(l, "respaldo_%d" % k, "silla_%d" % k, Vector3(0, 0.1, 0.08), NULO, "caja", [0.2, 0.2, 0.02], ["laca_roja","caja_ama","raso_verde"][k%3])
	_q(l, "falda", "cuerpo", Vector3(0, -0.44, 0), NULO, "cono", [0.28, 0.38, 0.12, 14], "oro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "falda", Vector3(0.24, 0.0, -0.2 + 0.4 * k), Vector3(24 - 48 * k, 0, 30), 0.34, 0.07, 0.05, "chapa_azul")
		_tramo(l, "cana_*%d" % k, "pata_*%d" % k, Vector3(0, -0.32, 0), Vector3(-24 + 48 * k, 0, -30), 0.22, 0.05, 0.06, "oro")
		_q(l, "plato_*%d" % k, "cana_*%d" % k, Vector3(0, -0.21, 0), NULO, "cono", [0.07, 0.11, 0.05, 12], "hierro")
	Salon._corona(l, "aguja", Vector3(0, 0.6, 0), 0.2)


## Frenar no estaba en el juego, así que nunca le pusieron con qué.
static func _autito(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.34, 0.04), NULO, "caja", [0.74, 0.26, 1.0], "chapa_roja")
	_q(l, "trompa", "cuerpo", Vector3(0, 0.0, -0.5), NULO, "esfera", [0.36, 0.27], "chapa_roja")
	_q(l, "goma_a", "cuerpo", Vector3(0, -0.08, 0), NULO, "caja", [0.92, 0.15, 1.16], "goma")
	_q(l, "goma_t", "trompa", Vector3(0, -0.08, -0.06), NULO, "cono", [0.44, 0.44, 0.15, 18], "goma")
	_q(l, "moldura_*", "cuerpo", Vector3(0.378, 0.06, -0.04), NULO, "caja", [0.02, 0.05, 0.9], "acero")
	_q(l, "numero_*", "cuerpo", Vector3(0.378, -0.0, 0.24), NULO, "caja", [0.016, 0.18, 0.2], "laca_blanca")
	_q(l, "parrilla", "trompa", Vector3(0, -0.0, -0.33), Vector3(8, 0, 0), "caja", [0.34, 0.1, 0.06], "acero")
	for k in 5:
		_q(l, "barrote_%d" % k, "parrilla", Vector3(-0.13 + 0.065 * k, -0.01, -0.03), Vector3(6, 0, 0), "cono", [0.02, 0.006, 0.12, 6], "marfil", Vector3(0, -0.02, 0))
	_q(l, "faro_*", "trompa", Vector3(0.19, 0.09, -0.24), NULO, "cono", [0.075, 0.055, 0.1, 12], "acero", NULO, Vector3(-90, 0, 0))
	_ojo(l, "trompa", Vector3(0.19, 0.09, -0.29), 0.055, "foco")
	_q(l, "ceja_*", "trompa", Vector3(0.19, 0.17, -0.25), Vector3(0, 0, -18), "caja", [0.17, 0.03, 0.08], "chapa_roja")
	_q(l, "parabrisas", "cuerpo", Vector3(0, 0.2, -0.24), Vector3(-24, 0, 0), "caja", [0.6, 0.2, 0.02], "vidrio")
	_q(l, "asiento", "cuerpo", Vector3(0, 0.16, 0.28), NULO, "caja", [0.56, 0.1, 0.3], "cuero")
	_q(l, "respaldo", "cuerpo", Vector3(0, 0.3, 0.44), Vector3(-10, 0, 0), "caja", [0.58, 0.34, 0.1], "cuero")
	_q(l, "volante", "cuerpo", Vector3(0, 0.24, -0.06), Vector3(52, 0, 0), "toro", [0.09, 0.12], "negro")
	_q(l, "eje_v", "volante", Vector3(0, -0.06, 0), NULO, "cono", [0.015, 0.02, 0.14, 8], "acero")
	_q(l, "aleta_*", "cuerpo", Vector3(0.32, 0.2, 0.42), Vector3(-10, 0, 0), "prisma", [0.3, 0.2, 0.04], "chapa_roja", NULO, Vector3(0, 90, 0))
	_q(l, "pertiga", "cuerpo", Vector3(0, 0.12, 0.5), Vector3(-8, 0, 0), "cono", [0.022, 0.03, 1.2, 8], "hierro", Vector3(0, 0.58, 0))
	_q(l, "patin", "pertiga", Vector3(0, 1.18, 0), Vector3(8, 0, 0), "caja", [0.08, 0.02, 0.26], "bronce")
	_q(l, "chispa_0", "patin", Vector3(0, 0.05, 0.04), NULO, "prisma", [0.05, 0.14, 0.02], "azul")
	_q(l, "chispa_1", "patin", Vector3(0, 0.05, -0.08), Vector3(0, 60, 20), "prisma", [0.04, 0.11, 0.02], "azul")
	_q(l, "trapo", "pertiga", Vector3(0, 0.96, 0.02), NULO, "prisma", [0.24, 0.36, 0.012], "laca_roja", Vector3(0, 0, 0.16), Vector3(90, 0, 90))
	_q(l, "rueda_*0", "cuerpo", Vector3(0.24, -0.24, -0.34), NULO, "cono", [0.09, 0.09, 0.08, 12], "goma", NULO, Vector3(0, 0, 90))
	_q(l, "rueda_*1", "cuerpo", Vector3(0.24, -0.24, 0.36), NULO, "cono", [0.09, 0.09, 0.08, 12], "goma", NULO, Vector3(0, 0, 90))
	Salon._corona(l, "cuerpo", Vector3(0, 0.9, -0.1), 0.18)


## Tiene doce números y siempre sale el trece. Si se lo hacés notar, gira de nuevo.
static func _ruleta(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.7, 0.12), NULO, "caja", [0.16, 0.9, 0.1], "madera_osc")
	_q(l, "rueda", "cuerpo", Vector3(0, 0.7, -0.12), NULO, "cono", [0.66, 0.66, 0.08, 24], "madera_vieja", NULO, Vector3(90, 0, 0))
	_q(l, "llanta", "rueda", NULO, NULO, "toro", [0.62, 0.7], "oro", NULO, Vector3(90, 0, 0))
	for k in 12:
		_q(l, "gajo_%d" % k, "rueda", Vector3(0.4 * sin(k * 0.5236), 0.4 * cos(k * 0.5236), -0.045), Vector3(0, 0, -30 * k), "prisma", [0.24, 0.42, 0.012], ["laca_roja","laca_blanca","caja_azul","caja_ama"][k%4], NULO, Vector3(180, 0, 0))
		_q(l, "clavo_%d" % k, "rueda", Vector3(0.62 * sin(k * 0.5236 + 0.26), 0.62 * cos(k * 0.5236 + 0.26), -0.06), NULO, "cono", [0.014, 0.014, 0.08, 6], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "mazo", "rueda", Vector3(0, 0, -0.07), NULO, "cono", [0.16, 0.16, 0.08, 16], "oro", NULO, Vector3(90, 0, 0))
	_ojo(l, "mazo", Vector3(0.06, 0.03, -0.05), 0.034, "ojo_rojo")
	_q(l, "boca", "mazo", Vector3(0, -0.07, -0.045), NULO, "caja", [0.14, 0.035, 0.02], "hueco")
	_q(l, "lengueta", "cuerpo", Vector3(0, 1.44, -0.16), NULO, "prisma", [0.09, 0.24, 0.05], "laca_roja", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	_q(l, "perno", "cuerpo", Vector3(0, 1.46, -0.1), NULO, "cono", [0.03, 0.03, 0.16, 8], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "puente", "cuerpo", Vector3(0, 1.2, 0.04), Vector3(4, 0, 0), "caja", [0.09, 0.66, 0.05], "madera_osc")
	_q(l, "mono", "puente", Vector3(0, 0.36, 0), NULO, "prisma", [0.3, 0.12, 0.05], "laca_roja")
	_q(l, "brazo_*", "cuerpo", Vector3(0.08, 0.5, 0.0), Vector3(10, 0, 62), "cono", [0.03, 0.035, 0.62, 8], "madera_osc", Vector3(0, -0.29, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.6, 0), Vector3(40, 0, -50), "cono", [0.025, 0.03, 0.4, 8], "madera_osc", Vector3(0, -0.18, 0))
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.4, 0), NULO, "esfera", [0.075, 0.12], "laca_blanca")
	_q(l, "ficha_0", "mano_d", Vector3(0, -0.05, -0.06), Vector3(70, 0, 0), "cono", [0.07, 0.07, 0.02, 12], "laca_roja")
	_q(l, "ficha_1", "mano_d", Vector3(0.02, -0.05, -0.09), Vector3(60, 20, 0), "cono", [0.07, 0.07, 0.02, 12], "caja_azul")
	_q(l, "bolsa", "cuerpo", Vector3(-0.1, -0.18, 0.12), NULO, "esfera", [0.13, 0.24], "cuero")
	for k in 1:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.05, -0.36, -0.03), Vector3(14, 0, 24), 0.36, 0.045, 0.035, "madera_osc")
		_q(l, "pie_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(-14, 0, -24), "caja", [0.12, 0.06, 0.24], "hierro", Vector3(0, 0.01, -0.04))
	_tramo(l, "pata_t0", "cuerpo", Vector3(0, -0.32, 0.05), Vector3(-36, 0, 0), 0.42, 0.045, 0.035, "madera_osc")
	Salon._corona(l, "cuerpo", Vector3(0, 1.86, -0.06), 0.2)


## Abajo de la cabeza había un muchacho. Un verano se la sacaron y la cabeza siguió bailando.
static func _cabezudo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.66, 0), NULO, "cono", [0.13, 0.2, 0.36, 12], "raso_verde")
	_q(l, "faja", "cuerpo", Vector3(0, -0.12, 0), NULO, "toro", [0.17, 0.225], "laca_roja")
	_q(l, "cascabel_*", "faja", Vector3(0.15, -0.03, -0.16), NULO, "esfera", [0.04], "oro")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.52, 0), Vector3(4, 0, 0), "esfera", [0.44, 0.86], "carton", NULO, NULO, Vector3(1, 1, 0.92))
	_q(l, "papada", "cabeza", Vector3(0, -0.3, -0.18), NULO, "esfera", [0.26, 0.26], "carton")
	_q(l, "nariz", "cabeza", Vector3(0, 0.0, -0.42), NULO, "esfera", [0.12, 0.2], "rubor")
	_q(l, "cachete_*", "cabeza", Vector3(0.25, -0.08, -0.32), NULO, "esfera", [0.1], "rubor")
	_ojo(l, "cabeza", Vector3(0.16, 0.12, -0.36), 0.06, "ojo")
	_q(l, "ceja_*", "cabeza", Vector3(0.16, 0.24, -0.345), Vector3(14, 0, 12), "caja", [0.18, 0.05, 0.05], "pelo_p")
	_q(l, "bigote_*", "cabeza", Vector3(0.1, -0.11, -0.41), Vector3(0, 0, 14), "prisma", [0.12, 0.22, 0.05], "pelo_p", Vector3(0.06, 0, 0), Vector3(0, 0, -90))
	_q(l, "boca", "cabeza", Vector3(0, -0.22, -0.385), Vector3(-12, 0, 0), "caja", [0.24, 0.08, 0.03], "hueco")
	for k in 5:
		_q(l, "diente_%d" % k, "boca", Vector3(-0.09 + 0.045 * k, 0.022, -0.01), NULO, "caja", [0.036, 0.035, 0.014], "marfil")
	_q(l, "jopo", "cabeza", Vector3(0, 0.38, -0.12), Vector3(-30, 0, 0), "esfera", [0.2, 0.2], "pelo_p")
	for k in 4:
		_q(l, "rajadura_%d" % k, "cabeza", Vector3(0.32 + 0.02 * (k % 2), 0.24 - 0.06 * k, -0.2), Vector3(0, -55, 24 - 48 * (k % 2)), "caja", [0.012, 0.08, 0.014], "negro")
	_q(l, "patilla_*", "cabeza", Vector3(0.4, -0.02, -0.08), Vector3(0, 0, 4), "caja", [0.05, 0.26, 0.14], "pelo_p")
	_q(l, "bonete", "cabeza", Vector3(0.1, 0.4, 0.04), Vector3(0, 0, -14), "cono", [0.0, 0.16, 0.3, 12], "caja_ama", Vector3(0, 0.12, 0))
	_q(l, "moto", "bonete", Vector3(0, 0.28, 0), NULO, "esfera", [0.045], "laca_roja")
	_q(l, "brazo_*", "cuerpo", Vector3(0.15, 0.12, 0), Vector3(0, 0, 64), "cono", [0.045, 0.06, 0.24, 10], "raso_verde", Vector3(0, -0.1, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.22, 0), Vector3(30, 0, 40), "cono", [0.035, 0.045, 0.22, 10], "marfil", Vector3(0, -0.1, 0))
	_q(l, "maraca_*", "antebrazo_*", Vector3(0, -0.24, 0), NULO, "esfera", [0.08, 0.17], "laca_roja", Vector3(0, -0.08, 0))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.1, -0.14, 0), Vector3(0, 0, 4), 0.24, 0.09, 0.075, "pantalon")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.22, 0), Vector3(0, 0, -4), 0.22, 0.06, 0.05, "laca_blanca")
	_q(l, "zapato_*", "cana_*0", Vector3(0, -0.21, -0.04), NULO, "esfera", [0.08, 0.1], "laca_roja", NULO, NULO, Vector3(1, 1, 1.7))
	Salon._corona(l, "cabeza", Vector3(0, 0.86, 0), 0.19)


## Se lo ganaron embocando una argolla y se lo olvidaron colgado de un poste. Ahora la bolsa lo pasea a él.
static func _pez(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.35, 0), NULO, "esfera", [0.38, 0.78], "agua")
	_q(l, "fondo_b", "cuerpo", Vector3(0, -0.2, 0), NULO, "esfera", [0.36, 0.44], "agua")
	_q(l, "cogote", "cuerpo", Vector3(0, 0.4, 0), NULO, "cono", [0.2, 0.09, 0.16, 12], "bolsa", Vector3(0, 0.02, 0))
	_q(l, "nudo_b", "cogote", Vector3(0, -0.05, 0), NULO, "toro", [0.05, 0.1], "cinta_roja")
	for k in 6:
		_q(l, "pliegue_%d" % k, "cogote", Vector3(0.1 * sin(k * 1.047), 0.13, 0.1 * cos(k * 1.047)), Vector3(16 * cos(k * 1.047), 60 * k, -16 * sin(k * 1.047)), "prisma", [0.1, 0.16, 0.01], "bolsa")
	_q(l, "asa_b", "nudo_b", Vector3(0, 0.12, 0.0), NULO, "toro", [0.1, 0.118], "cinta_roja", NULO, Vector3(90, 0, 0))
	_q(l, "pez", "cuerpo", Vector3(0, -0.04, 0), NULO, "esfera", [0.17, 0.26], "escama", NULO, NULO, Vector3(0.8, 1, 1.45))
	_q(l, "panza", "pez", Vector3(0, -0.05, -0.02), NULO, "esfera", [0.14, 0.18], "escama_c", NULO, NULO, Vector3(0.8, 1, 1.4))
	_q(l, "hocico", "pez", Vector3(0, -0.0, -0.22), NULO, "toro", [0.03, 0.06], "rubor", NULO, Vector3(90, 0, 0))
	_ojo(l, "pez", Vector3(0.115, 0.05, -0.13), 0.05, "ojo", false)
	for k in 2:
		_q(l, "lomera_%d" % k, "pez", Vector3(0, 0.12 - 0.02 * k, -0.02 + 0.1 * k), Vector3(-34, 0, 0), "prisma", [0.18, 0.16, 0.012], "aleta", NULO, Vector3(0, 90, 0))
	_q(l, "aleta_*", "pez", Vector3(0.12, -0.05, -0.04), Vector3(0, -30, -30), "prisma", [0.12, 0.18, 0.012], "aleta", Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	for k in 3:
		_q(l, "velo_%d" % k, "pez", Vector3(0, 0.02, 0.22), Vector3(0, 0, -40 + 40 * k), "prisma", [0.16, 0.34, 0.012], "aleta", Vector3(0, 0, 0.12), Vector3(-90, 0, 90))
	for k in 5:
		_q(l, "burbuja_%d" % k, "cuerpo", Vector3(0.2 * sin(k * 1.257), -0.24 + 0.12 * (k % 4), 0.2 * cos(k * 1.257)), NULO, "esfera", [0.024 + 0.008 * (k % 2)], "vidrio")
	_q(l, "piedra_0", "cuerpo", Vector3(-0.08, -0.36, 0.03), NULO, "esfera", [0.06], "caja_azul")
	_q(l, "piedra_1", "cuerpo", Vector3(0.06, -0.37, -0.05), NULO, "esfera", [0.05], "caja_ama")
	_q(l, "gota_*", "cuerpo", Vector3(0.14, -0.42, 0.04), NULO, "cono", [0.0, 0.035, 0.1, 8], "agua")
	Salon._corona(l, "cuerpo", Vector3(0, 0.86, 0), 0.17)


## Con la boca abierta le emboqué una ficha, dijo alguien. El sapo dice que no y se la guarda.
static func _sapo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.46, 0.04), NULO, "esfera", [0.42, 0.56], "bronce_v", NULO, NULO, Vector3(1, 1, 1.15))
	_q(l, "panza", "cuerpo", Vector3(0, -0.08, -0.12), NULO, "esfera", [0.34, 0.42], "bronce_p")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.2, -0.32), Vector3(-14, 0, 0), "esfera", [0.33, 0.32], "bronce_v", NULO, NULO, Vector3(1.1, 1, 1))
	_q(l, "quijada", "cabeza", Vector3(0, -0.05, -0.04), Vector3(22, 0, 0), "esfera", [0.3, 0.16], "bronce_p", Vector3(0, 0, -0.03), NULO, Vector3(1.1, 1, 1))
	_q(l, "garganta", "cabeza", Vector3(0, -0.02, -0.16), NULO, "esfera", [0.2, 0.12], "hueco")
	_q(l, "lengua", "garganta", Vector3(0, -0.02, -0.08), Vector3(8, 0, 0), "caja", [0.12, 0.025, 0.26], "rubor", Vector3(0, 0, -0.08))
	_q(l, "ficha_l", "lengua", Vector3(0, 0.025, -0.18), NULO, "cono", [0.055, 0.055, 0.02, 14], "oro")
	_q(l, "parpado_*", "cabeza", Vector3(0.2, 0.13, -0.04), NULO, "esfera", [0.105, 0.19], "bronce_v")
	_ojo(l, "cabeza", Vector3(0.215, 0.15, -0.12), 0.055, "ojo")
	for k in 5:
		_q(l, "verruga_%d" % k, "cuerpo", Vector3(-0.22 + 0.11 * k, 0.24 - 0.05 * ((k * 2) % 3), 0.04 + 0.07 * (k % 3)), NULO, "esfera", [0.045], "bronce_p")
	for k in 3:
		_q(l, "fichero_%d" % k, "cuerpo", Vector3(-0.16 + 0.16 * k, 0.24, 0.22), Vector3(20, 0, 0), "cono", [0.055, 0.06, 0.03, 12], "hueco")
		_q(l, "numero_%d" % k, "fichero_%d" % k, Vector3(0, 0.0, 0.07), NULO, "caja", [0.07, 0.012, 0.045], "laca_blanca")
	_q(l, "peana", "cuerpo", Vector3(0, -0.27, 0.02), NULO, "cono", [0.3, 0.36, 0.08, 16], "madera_osc")
	_q(l, "muslo_*", "cuerpo", Vector3(0.32, -0.08, 0.2), Vector3(0, -24, 0), "esfera", [0.17, 0.34], "bronce_v", NULO, NULO, Vector3(1, 1, 1.3))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.26, -0.08, -0.24), Vector3(-10, 0, 14), 0.32, 0.075, 0.055, "bronce_v")
	_q(l, "palma_*", "pata_*0", Vector3(0, -0.33, -0.05), Vector3(10, 0, -14), "caja", [0.17, 0.05, 0.2], "bronce_p")
	_tramo(l, "pata_*1", "muslo_*", Vector3(0.04, -0.08, 0.06), Vector3(24, 0, 8), 0.28, 0.09, 0.06, "bronce_v")
	_q(l, "palmeta_*", "pata_*1", Vector3(0, -0.27, -0.07), Vector3(-24, 24, -8), "caja", [0.18, 0.05, 0.32], "bronce_p")
	Salon._corona(l, "cabeza", Vector3(0, 0.52, 0.06), 0.17)


## Tren de cuatro vagones que gira en ocho. Un día le sacaron la vía y no se dio por enterado.
static func _gusano(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.44, -0.3), NULO, "esfera", [0.34, 0.62], "verde_g", NULO, NULO, Vector3(1, 1, 1.1))
	_q(l, "trompa", "cuerpo", Vector3(0, -0.06, -0.32), NULO, "esfera", [0.2, 0.26], "verde_c")
	_q(l, "sonrisa", "cuerpo", Vector3(0, -0.12, -0.44), Vector3(-10, 0, 0), "caja", [0.3, 0.07, 0.05], "hueco")
	for k in 6:
		_q(l, "diente_%d" % k, "sonrisa", Vector3(-0.12 + 0.048 * k, 0.02, -0.02), NULO, "caja", [0.04, 0.035, 0.014], "marfil")
	_ojo(l, "cuerpo", Vector3(0.15, 0.14, -0.28), 0.085, "ojo")
	_q(l, "parpado_*", "cuerpo", Vector3(0.15, 0.23, -0.27), Vector3(16, 0, -10), "caja", [0.2, 0.05, 0.12], "verde_g")
	_q(l, "antena_*", "cuerpo", Vector3(0.12, 0.28, -0.08), Vector3(10, 0, -16), "cono", [0.014, 0.02, 0.3, 8], "hierro", Vector3(0, 0.13, 0))
	_q(l, "bocha_*", "antena_*", Vector3(0, 0.3, 0), NULO, "esfera", [0.055], "foco")
	_q(l, "llanta_*", "cuerpo", Vector3(0.26, -0.3, 0.02), NULO, "cono", [0.12, 0.12, 0.08, 12], "goma", NULO, Vector3(0, 0, 90))
	_q(l, "galera_g", "cuerpo", Vector3(0, 0.32, 0.02), Vector3(-8, 0, 6), "cono", [0.13, 0.15, 0.14, 12], "laca_roja", Vector3(0, 0.04, 0))
	for k in 4:
		_q(l, "vagon_%d" % k, "cuerpo" if k == 0 else "vagon_%d" % (k - 1), Vector3(0, -0.04, 0.36) if k == 0 else Vector3(0, 0, 0.42), NULO, "esfera", [0.3 - 0.02 * k, 0.5 - 0.03 * k], ["laca_roja","caja_ama","caja_azul","verde_g"][k], Vector3(0, 0, 0.12))
		_q(l, "asiento_%d" % k, "vagon_%d" % k, Vector3(0, 0.2 - 0.01 * k, 0.12), NULO, "caja", [0.34, 0.1, 0.26], "cuero")
		_q(l, "barral_%d" % k, "vagon_%d" % k, Vector3(0, 0.32 - 0.01 * k, 0.02), NULO, "cono", [0.014, 0.014, 0.36, 8], "acero", NULO, Vector3(0, 0, 90))
		_q(l, "paral_*%d" % k, "vagon_%d" % k, Vector3(0.17, 0.26 - 0.01 * k, 0.03), NULO, "cono", [0.012, 0.014, 0.14, 6], "acero")
		_q(l, "rodado_*%d" % k, "vagon_%d" % k, Vector3(0.22 - 0.01 * k, -0.27, 0.12), NULO, "cono", [0.1, 0.1, 0.07, 12], "goma", NULO, Vector3(0, 0, 90))
		_q(l, "estrella_*%d" % k, "vagon_%d" % k, Vector3(0.285 - 0.018 * k, 0.02, 0.12), Vector3(0, 0, -90), "prisma", [0.13, 0.13, 0.02], "laca_blanca")
	_q(l, "cola_g", "vagon_3", Vector3(0, 0.02, 0.34), Vector3(60, 0, 0), "cono", [0.0, 0.07, 0.3, 8], "verde_g", Vector3(0, 0.12, 0))
	Salon._corona(l, "cuerpo", Vector3(0, 0.68, 0.02), 0.18)


## Pide fuerza y nunca dice cuánta. Pasaron nueve forzudos y la campana de arriba está nueva.
static func _campanazo(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.62, 0.1), NULO, "caja", [0.36, 0.8, 0.2], "tabla_roja")
	_q(l, "tabla", "cuerpo", Vector3(0, 0.98, 0), NULO, "caja", [0.32, 1.4, 0.12], "laca_blanca")
	for k in 7:
		_q(l, "marca_%d" % k, "tabla", Vector3(-0.09, -0.56 + 0.17 * k, -0.064), NULO, "caja", [0.08 + 0.012 * k, 0.03, 0.012], ["verde_g","verde_g","verde_g","caja_ama","caja_ama","caja_ama","laca_roja"][k])
	_q(l, "riel", "tabla", Vector3(0.07, 0.0, -0.07), NULO, "caja", [0.05, 1.36, 0.03], "hierro")
	_q(l, "taco_r", "riel", Vector3(0, -0.5, -0.03), NULO, "caja", [0.1, 0.09, 0.05], "oro")
	_q(l, "marco_*", "tabla", Vector3(0.17, 0, 0), NULO, "caja", [0.04, 1.42, 0.16], "oro")
	_q(l, "remate", "tabla", Vector3(0, 0.76, 0), NULO, "prisma", [0.44, 0.2, 0.14], "tabla_roja")
	_q(l, "campana", "remate", Vector3(0, 0.24, -0.02), NULO, "cono", [0.05, 0.19, 0.2, 16], "oro")
	_q(l, "borde_c", "campana", Vector3(0, -0.1, 0), NULO, "toro", [0.16, 0.2], "bronce")
	_q(l, "badajo", "campana", Vector3(0, -0.13, 0), NULO, "esfera", [0.045], "hierro")
	_ojo(l, "cuerpo", Vector3(0.09, 0.2, -0.115), 0.046, "ojo_rojo")
	_q(l, "ceja_*", "cuerpo", Vector3(0.09, 0.29, -0.12), Vector3(0, 0, -20), "caja", [0.14, 0.04, 0.04], "negro")
	_q(l, "mostacho_*", "cuerpo", Vector3(0.07, 0.05, -0.12), Vector3(0, 0, -14), "cono", [0.0, 0.045, 0.22, 8], "negro", Vector3(0.06, 0, 0), Vector3(0, 0, -90))
	_q(l, "boca", "cuerpo", Vector3(0, -0.05, -0.11), NULO, "caja", [0.16, 0.05, 0.02], "hueco")
	_q(l, "hombro_*", "cuerpo", Vector3(0.24, 0.34, 0), NULO, "esfera", [0.12], "cuero_c")
	_q(l, "brazo_*", "hombro_*", Vector3(0.06, -0.02, 0), Vector3(16, 0, 24), "cono", [0.085, 0.11, 0.36, 12], "cuero_c", Vector3(0, -0.16, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.34, 0), Vector3(44, 0, -20), "cono", [0.065, 0.085, 0.34, 12], "cuero_c", Vector3(0, -0.15, 0))
	_q(l, "muneq_*", "antebrazo_*", Vector3(0, -0.27, 0), NULO, "toro", [0.055, 0.085], "laca_roja")
	_q(l, "puno_*", "antebrazo_*", Vector3(0, -0.36, 0), NULO, "esfera", [0.095], "cuero_c")
	_q(l, "mango", "puno_d", Vector3(0, 0.0, -0.0), Vector3(20, 0, 0), "cono", [0.028, 0.028, 1.0, 8], "madera_vieja", Vector3(0, 0.2, 0))
	_q(l, "maza", "mango", Vector3(0, 0.72, 0), NULO, "cono", [0.15, 0.15, 0.34, 14], "madera_osc", NULO, Vector3(90, 0, 0))
	_q(l, "zuncho_*", "mango", Vector3(0.0, 0.72, -0.12), NULO, "toro", [0.135, 0.16], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "base", "cuerpo", Vector3(0, -0.42, 0), NULO, "caja", [0.6, 0.1, 0.46], "madera_osc")
	_q(l, "yunque", "base", Vector3(0, 0.08, -0.16), NULO, "cono", [0.1, 0.12, 0.08, 14], "goma")
	_tramo(l, "pata_*0", "base", Vector3(0.18, 0.0, 0), Vector3(0, 0, 6), 0.18, 0.08, 0.07, "tabla_roja")
	_q(l, "bota_*", "pata_*0", Vector3(0, -0.15, -0.05), Vector3(0, 0, -6), "caja", [0.18, 0.09, 0.3], "negro")
	Salon._corona(l, "campana", Vector3(0, 0.4, 0), 0.19)


## Trescientas lamparitas en serie. Si se quema una se apagan todas, y ella vive con ese miedo.
static func _guirnalda(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.3, -0.3), NULO, "cono", [0.1, 0.12, 0.26, 12], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.02, -0.2), NULO, "esfera", [0.17, 0.3], "foco")
	_q(l, "rosca", "cabeza", Vector3(0, 0, 0.13), NULO, "cono", [0.09, 0.1, 0.1, 12], "acero", NULO, Vector3(90, 0, 0))
	_ojo(l, "cabeza", Vector3(0.07, 0.04, -0.14), 0.034, "ojo_rojo")
	_q(l, "filamento", "cabeza", Vector3(0, -0.05, -0.14), NULO, "toro", [0.025, 0.045], "naranja_v", NULO, Vector3(90, 0, 0), Vector3(1.6, 1, 1))
	_q(l, "ficha_*", "cabeza", Vector3(0.04, -0.12, -0.1), Vector3(20, 0, 0), "cono", [0.014, 0.018, 0.14, 8], "bronce", Vector3(0, -0.05, 0))
	for k in 10:
		_q(l, "cable_%d" % k, "cuerpo" if k == 0 else "cable_%d" % (k - 1), Vector3(0, 0, 0.12) if k == 0 else Vector3(0, 0, 0.24), Vector3((-14 if k == 0 else [0,-12,10,18,6,-14,-12,8,10,4][k]), [24,-40,-46,30,52,44,-38,-50,36,30][k], 0), "cono", [0.03 - 0.0012 * k, 0.031 - 0.0012 * k, 0.26, 8], "negro", Vector3(0, 0, 0.12), Vector3(90, 0, 0))
		_q(l, "porta_%d" % k, "cable_%d" % k, Vector3(0, 0.05, 0.14), Vector3(0, 0, [24,-24][k % 2]), "cono", [0.03, 0.036, 0.07, 8], "negro")
		_q(l, "foco_%d" % k, "porta_%d" % k, Vector3(0, 0.09, 0), NULO, "esfera", [0.06, 0.14], ["foco","azul","fatuo","rosa_l"][k%4])
		_q(l, "porta_b%d" % k, "cable_%d" % k, Vector3(0, -0.05, 0.04), Vector3(0, 0, [-30,30][k % 2]), "cono", [0.03, 0.03, 0.06, 8], "negro")
		_q(l, "foco_b%d" % k, "porta_b%d" % k, Vector3(0, -0.08, 0), NULO, "esfera", [0.05, 0.11], ["rosa_l","foco","azul","fatuo"][k%4])
	_q(l, "enchufe", "cable_9", Vector3(0, 0, 0.25), NULO, "caja", [0.12, 0.08, 0.14], "negro", Vector3(0, 0, 0.05))
	_q(l, "pata_e*", "enchufe", Vector3(0.03, 0, 0.14), NULO, "caja", [0.014, 0.03, 0.08], "bronce")
	for k in 3:
		_q(l, "banderin_%d" % k, "cable_%d" % k, Vector3(0, -0.04, 0.2), NULO, "prisma", [0.16, 0.2, 0.012], ["laca_roja","caja_ama","caja_azul"][k], Vector3(0, -0.08, 0), Vector3(180, 0, 0))
	Salon._corona(l, "cabeza", Vector3(0, 0.32, 0), 0.13)


## Meté la cara acá y sacate una foto. Alguno la metió, sonó el flash y la cara no volvió a salir.
static func _cartel(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.1, 0.0), NULO, "caja", [1.3, 1.7, 0.07], "carton_c")
	_q(l, "marco_a", "cuerpo", Vector3(0, 0.88, 0), NULO, "caja", [1.42, 0.09, 0.1], "tabla_roja")
	_q(l, "marco_b", "cuerpo", Vector3(0, -0.88, 0), NULO, "caja", [1.42, 0.09, 0.1], "tabla_roja")
	_q(l, "marco_*", "cuerpo", Vector3(0.68, 0, 0), NULO, "caja", [0.08, 1.8, 0.1], "tabla_roja")
	_q(l, "torso_f", "cuerpo", Vector3(-0.3, -0.12, -0.045), NULO, "prisma", [0.46, 0.7, 0.02], "cuero_c", NULO, Vector3(180, 0, 0))
	_q(l, "malla_f", "cuerpo", Vector3(-0.3, -0.42, -0.05), NULO, "caja", [0.34, 0.34, 0.022], "caja_azul")
	_q(l, "pierna_f0", "cuerpo", Vector3(-0.39, -0.7, -0.045), NULO, "caja", [0.13, 0.3, 0.02], "cuero_c")
	_q(l, "pierna_f1", "cuerpo", Vector3(-0.21, -0.7, -0.045), NULO, "caja", [0.13, 0.3, 0.02], "cuero_c")
	_q(l, "pesa_b", "cuerpo", Vector3(-0.3, 0.62, -0.05), NULO, "caja", [0.6, 0.035, 0.02], "hierro")
	_q(l, "pesa_0", "cuerpo", Vector3(-0.57, 0.62, -0.055), NULO, "cono", [0.1, 0.1, 0.03, 14], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "pesa_1", "cuerpo", Vector3(-0.05, 0.62, -0.055), NULO, "cono", [0.1, 0.1, 0.03, 14], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "torso_s", "cuerpo", Vector3(0.32, -0.12, -0.045), NULO, "prisma", [0.3, 0.44, 0.02], "rubor", NULO, Vector3(180, 0, 0))
	_q(l, "cola_s", "cuerpo", Vector3(0.32, -0.46, -0.05), NULO, "prisma", [0.32, 0.62, 0.024], "verde_g", NULO, Vector3(180, 0, 0))
	_q(l, "aleta_s", "cuerpo", Vector3(0.32, -0.76, -0.05), NULO, "prisma", [0.42, 0.18, 0.024], "verde_c")
	_q(l, "pelo_s", "cuerpo", Vector3(0.32, 0.34, -0.04), NULO, "cono", [0.27, 0.27, 0.024, 18], "pelo_p", NULO, Vector3(90, 0, 0))
	_q(l, "hoyo_0", "cuerpo", Vector3(-0.3, 0.34, -0.05), NULO, "cono", [0.17, 0.17, 0.03, 18], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "hoyo_1", "cuerpo", Vector3(0.32, 0.34, -0.054), NULO, "cono", [0.17, 0.17, 0.03, 18], "hueco", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "hoyo_0", Vector3(0, 0, -0.07), NULO, "esfera", [0.135, 0.28], "marfil")
	_ojo(l, "cabeza", Vector3(0.05, 0.03, -0.11), 0.028, "ojo")
	_q(l, "nariz_c", "cabeza", Vector3(0, -0.03, -0.135), NULO, "esfera", [0.03, 0.06], "rubor")
	_q(l, "boca_c", "cabeza", Vector3(0, -0.09, -0.11), NULO, "esfera", [0.035, 0.05], "hueco")
	_q(l, "otra", "hoyo_1", Vector3(0, 0, -0.07), NULO, "esfera", [0.13, 0.27], "marfil")
	_q(l, "ojo_b*", "otra", Vector3(0.05, 0.03, -0.11), NULO, "esfera", [0.028], "ojo_rojo")
	_q(l, "nariz_b", "otra", Vector3(0, -0.03, -0.13), NULO, "esfera", [0.026, 0.06], "rubor")
	_q(l, "boca_b", "otra", Vector3(0, -0.09, -0.11), NULO, "esfera", [0.03, 0.06], "hueco")
	_q(l, "manito_*", "cuerpo", Vector3(0.66, 0.1, -0.08), NULO, "esfera", [0.07, 0.12], "marfil")
	for k in 3:
		_q(l, "dedito_*%d" % k, "manito_*", Vector3(-0.04, -0.04 + 0.04 * k, -0.03), Vector3(0, 30, 0), "cono", [0.016, 0.02, 0.1, 6], "marfil", Vector3(-0.03, 0, 0), Vector3(0, 0, 90))
	_q(l, "flash", "cuerpo", Vector3(0, 0.98, -0.04), NULO, "caja", [0.22, 0.14, 0.14], "negro")
	_q(l, "lente", "flash", Vector3(0, 0.0, -0.08), NULO, "cono", [0.055, 0.065, 0.05, 14], "foco", NULO, Vector3(90, 0, 0))
	_q(l, "puntal_*", "cuerpo", Vector3(0.5, -0.3, 0.2), Vector3(-22, 0, 0), "caja", [0.06, 1.2, 0.05], "madera_vieja", Vector3(0, -0.02, 0.0))
	_q(l, "pata_*0", "cuerpo", Vector3(0.52, -0.88, 0), NULO, "caja", [0.13, 0.24, 0.1], "madera_vieja", Vector3(0, -0.1, 0))
	Salon._corona(l, "flash", Vector3(0, 0.36, 0), 0.19)


## Le dieron cuerda un domingo de 1911. La llave gira para el otro lado, así que en realidad le están sacando.
static func _mono(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.5, 0.02), NULO, "cono", [0.16, 0.22, 0.42, 12], "raso_rojo")
	_q(l, "chaleco", "cuerpo", Vector3(0, 0.0, -0.0), NULO, "cono", [0.175, 0.235, 0.3, 12], "caja_ama")
	for k in 3:
		_q(l, "botonc_%d" % k, "chaleco", Vector3(0, 0.1 - 0.09 * k, -0.2 - 0.012 * k), NULO, "esfera", [0.022], "oro")
	_q(l, "llave", "cuerpo", Vector3(0, 0.04, 0.22), NULO, "cono", [0.022, 0.022, 0.14, 8], "bronce", Vector3(0, 0, 0.05), Vector3(90, 0, 0))
	_q(l, "oreja_l*", "llave", Vector3(0.07, 0, 0.12), NULO, "toro", [0.04, 0.07], "bronce", NULO, Vector3(90, 0, 0))
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.38, -0.02), NULO, "esfera", [0.19, 0.36], "pelaje_m")
	_q(l, "jeta", "cabeza", Vector3(0, -0.05, -0.13), NULO, "esfera", [0.13, 0.2], "cuero_c")
	_q(l, "dentadura", "jeta", Vector3(0, -0.02, -0.12), Vector3(-8, 0, 0), "caja", [0.17, 0.07, 0.03], "marfil")
	_q(l, "encia", "jeta", Vector3(0, 0.025, -0.118), NULO, "caja", [0.19, 0.03, 0.03], "rubor")
	_q(l, "encia_b", "dentadura", Vector3(0, -0.045, 0.0), NULO, "caja", [0.19, 0.025, 0.03], "rubor")
	_q(l, "nariz_*", "jeta", Vector3(0.022, 0.07, -0.1), NULO, "esfera", [0.014], "negro")
	_ojo(l, "cabeza", Vector3(0.075, 0.06, -0.145), 0.044, "ojo_rojo")
	_q(l, "oreja_*", "cabeza", Vector3(0.19, 0.02, 0.0), NULO, "cono", [0.075, 0.075, 0.03, 14], "cuero_c", NULO, Vector3(90, 0, 0))
	_q(l, "fez", "cabeza", Vector3(0, 0.19, 0), Vector3(0, 0, 8), "cono", [0.075, 0.1, 0.15, 14], "raso_rojo", Vector3(0, 0.04, 0))
	_q(l, "borla", "fez", Vector3(0.05, 0.11, 0), Vector3(0, 0, -50), "cono", [0.01, 0.014, 0.14, 6], "oro", Vector3(0, 0.06, 0))
	_q(l, "brazo_*", "cuerpo", Vector3(0.16, 0.16, -0.02), Vector3(36, 0, 34), "cono", [0.045, 0.055, 0.24, 10], "pelaje_m", Vector3(0, -0.1, 0))
	_q(l, "antebrazo_*", "brazo_*", Vector3(0, -0.22, 0), Vector3(52, 0, -10), "cono", [0.04, 0.045, 0.24, 10], "pelaje_m", Vector3(0, -0.1, 0))
	_q(l, "platillo_*", "antebrazo_*", Vector3(-0.03, -0.26, 0), Vector3(0, 0, -8), "cono", [0.24, 0.24, 0.018, 20], "oro", NULO, Vector3(0, 0, 90))
	_q(l, "cupula_*", "platillo_*", Vector3(0.03, 0, 0), NULO, "esfera", [0.08], "bronce", NULO, NULO, Vector3(0.6, 1, 1))
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.12, -0.18, -0.02), Vector3(34, 0, 14), 0.2, 0.075, 0.06, "caja_ama")
	_tramo(l, "cana_*0", "pata_*0", Vector3(0, -0.18, 0), Vector3(-46, 0, -10), 0.16, 0.05, 0.045, "pelaje_m")
	_q(l, "pie_*", "cana_*0", Vector3(0, -0.14, -0.05), Vector3(12, 0, -4), "caja", [0.11, 0.05, 0.22], "cuero_c")
	for k in 5:
		_q(l, "rabo_%d" % k, "cuerpo" if k == 0 else "rabo_%d" % (k - 1), Vector3(0, -0.14, 0.2) if k == 0 else Vector3(0, 0, 0.13), Vector3((10 if k == 0 else -26), 0, 0), "cono", [0.022, 0.026, 0.15, 8], "pelaje_m", Vector3(0, 0, 0.06), Vector3(90, 0, 0))
	Salon._corona(l, "fez", Vector3(0, 0.34, 0), 0.12)


## Fue premio cuatro veces y cuatro veces lo devolvieron. Cada familia le cosió algo antes de dejarlo.
static func _peluche(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 0.92, 0.0), NULO, "esfera", [0.5, 0.94], "felpa", NULO, NULO, Vector3(1, 1, 0.88))
	_q(l, "panza", "cuerpo", Vector3(0, -0.06, -0.16), NULO, "esfera", [0.38, 0.66], "felpa_c")
	_q(l, "remiendo_0", "cuerpo", Vector3(0.26, 0.14, -0.36), Vector3(-8, -34, 14), "caja", [0.24, 0.24, 0.03], "tela_cuad")
	_q(l, "remiendo_1", "cuerpo", Vector3(-0.3, -0.2, -0.3), Vector3(8, 40, -10), "caja", [0.2, 0.26, 0.03], "raso_verde")
	for k in 5:
		_q(l, "costura_%d" % k, "cuerpo", Vector3(-0.02 + 0.012 * (k % 2), 0.26 - 0.13 * k, -0.475 + 0.02 * absi(k - 2)), Vector3(0, 0, 70 - 140 * (k % 2)), "caja", [0.09, 0.016, 0.02], "negro")
	_q(l, "relleno", "cuerpo", Vector3(-0.42, 0.16, -0.1), Vector3(0, 0, 60), "esfera", [0.09, 0.18], "maiz")
	_q(l, "cabeza", "cuerpo", Vector3(0, 0.62, -0.06), Vector3(6, 0, 0), "esfera", [0.38, 0.66], "felpa")
	_q(l, "hocico", "cabeza", Vector3(0, -0.08, -0.3), NULO, "esfera", [0.18, 0.24], "felpa_c")
	_q(l, "trufa", "hocico", Vector3(0, 0.05, -0.16), NULO, "esfera", [0.06, 0.08], "negro")
	_q(l, "puntada", "hocico", Vector3(0, -0.05, -0.165), NULO, "caja", [0.012, 0.1, 0.02], "negro")
	_q(l, "puntada_h", "hocico", Vector3(0, -0.1, -0.14), Vector3(0, 0, 8), "caja", [0.16, 0.014, 0.03], "negro")
	_q(l, "ojo_u", "cabeza", Vector3(0.15, 0.08, -0.32), NULO, "esfera", [0.055], "ojo")
	_q(l, "boton_o", "cabeza", Vector3(-0.15, 0.08, -0.32), Vector3(-6, 18, 0), "cono", [0.075, 0.075, 0.025, 14], "caja_azul", NULO, Vector3(90, 0, 0))
	_q(l, "hilo_o", "boton_o", Vector3(0, -0.0, -0.018), Vector3(0, 0, 45), "caja", [0.07, 0.012, 0.012], "laca_blanca")
	_q(l, "hilo_p", "boton_o", Vector3(0, -0.0, -0.018), Vector3(0, 0, -45), "caja", [0.07, 0.012, 0.012], "laca_blanca")
	_q(l, "oreja_i0", "cabeza", Vector3(-0.27, 0.26, 0.02), Vector3(0, 0, 26), "cono", [0.14, 0.14, 0.09, 14], "felpa", NULO, Vector3(90, 0, 0))
	_q(l, "oreja_d0", "cabeza", Vector3(0.27, 0.26, 0.02), Vector3(0, 0, -26), "cono", [0.14, 0.14, 0.09, 14], "tela_cuad", NULO, Vector3(90, 0, 0))
	_q(l, "mono_p", "cabeza", Vector3(0, -0.34, -0.24), Vector3(20, 0, 0), "prisma", [0.36, 0.16, 0.07], "laca_roja")
	_q(l, "etiqueta", "cuerpo", Vector3(0.3, -0.42, 0.2), Vector3(0, -40, 10), "caja", [0.14, 0.2, 0.01], "papel")
	_q(l, "brazo_*", "cuerpo", Vector3(0.42, 0.22, -0.04), Vector3(14, 0, 40), "capsula", [0.15, 0.62], "felpa", Vector3(0, -0.22, 0))
	_q(l, "palma_*", "brazo_*", Vector3(0, -0.44, -0.08), NULO, "esfera", [0.1, 0.16], "felpa_c")
	_q(l, "venda_*", "brazo_*", Vector3(0, -0.18, 0), NULO, "toro", [0.13, 0.165], "laca_blanca")
	_tramo(l, "pata_*0", "cuerpo", Vector3(0.24, -0.34, -0.02), Vector3(-4, 0, 6), 0.5, 0.2, 0.17, "felpa")
	_q(l, "planta_*", "pata_*0", Vector3(0, -0.5, -0.06), Vector3(4, 0, -6), "esfera", [0.2, 0.16], "felpa_c", NULO, NULO, Vector3(1, 1, 1.3))
	Salon._corona(l, "cabeza", Vector3(0, 0.62, 0), 0.22)


## Seis metros de cinta, papel del bueno y adentro nada. Tanta gente esperó verlo abierto que la nada se hizo la importante.
static func _premio(l: Array) -> void:
	_q(l, "cuerpo", "raiz", Vector3(0, 1.3, 0.0), NULO, "caja", [1.5, 1.3, 1.5], "papel_r")
	for k in 4:
		_q(l, "banda_%d" % k, "cuerpo", Vector3(0.756 * sin(k * 1.5708), 0, 0.756 * cos(k * 1.5708)), Vector3(0, 90 * k, 0), "caja", [0.26, 1.31, 0.014], "cinta_o")
		_q(l, "lunar_%d" % k, "cuerpo", Vector3(0.755 * sin(k * 1.5708) + 0.45 * cos(k * 1.5708), 0.3, 0.755 * cos(k * 1.5708) - 0.45 * sin(k * 1.5708)), Vector3(0, 90 * k, 0), "cono", [0.11, 0.11, 0.012, 14], "laca_blanca", NULO, Vector3(90, 0, 0))
		_q(l, "lunar_b%d" % k, "cuerpo", Vector3(0.755 * sin(k * 1.5708) - 0.42 * cos(k * 1.5708), -0.34, 0.755 * cos(k * 1.5708) + 0.42 * sin(k * 1.5708)), Vector3(0, 90 * k, 0), "cono", [0.14, 0.14, 0.012, 14], "laca_blanca", NULO, Vector3(90, 0, 0))
	_q(l, "boca", "cuerpo", Vector3(0, 0.56, 0), NULO, "caja", [1.36, 0.2, 1.36], "hueco")
	_q(l, "adentro", "boca", Vector3(0, 0.06, 0), NULO, "toro", [0.3, 0.42], "fatuo")
	for k in 7:
		_q(l, "colmillo_%d" % k, "boca", Vector3(-0.54 + 0.18 * k, 0.1, -0.7), NULO, "prisma", [0.16, 0.24, 0.04], "marfil")
	_q(l, "tapa", "cuerpo", Vector3(0, 0.68, 0.76), Vector3(12, 0, 0), "caja", [1.66, 0.28, 1.66], "papel_a", Vector3(0, 0.13, -0.78))
	_q(l, "banda_t", "tapa", Vector3(0, 0.13, -0.78), NULO, "caja", [0.28, 0.29, 1.68], "cinta_o")
	_q(l, "banda_u", "tapa", Vector3(0, 0.13, -0.78), NULO, "caja", [1.68, 0.29, 0.28], "cinta_o")
	for k in 7:
		_q(l, "colmillo_t%d" % k, "tapa", Vector3(-0.54 + 0.18 * k, -0.1, -1.54), NULO, "prisma", [0.16, 0.24, 0.04], "marfil", NULO, Vector3(180, 0, 0))
	_q(l, "nudo_m", "tapa", Vector3(0, 0.36, -0.78), NULO, "esfera", [0.18, 0.26], "cinta_o")
	_q(l, "lazo_*", "nudo_m", Vector3(0.08, 0.04, 0), Vector3(0, 0, -24), "toro", [0.16, 0.36], "cinta_o", Vector3(0.3, 0, 0), Vector3(90, 0, 0))
	_q(l, "punta_*", "nudo_m", Vector3(0.1, -0.02, -0.12), Vector3(-60, -30, 0), "prisma", [0.18, 0.5, 0.03], "cinta_o", Vector3(0, 0.2, 0))
	_ojo(l, "tapa", Vector3(0.36, 0.13, -1.62), 0.1, "ojo_rojo")
	_q(l, "ceja_*", "tapa", Vector3(0.36, 0.29, -1.63), Vector3(0, 0, -22), "caja", [0.34, 0.06, 0.05], "cinta_o")
	_q(l, "tarjeta", "tapa", Vector3(-0.6, 0.02, -1.64), Vector3(-6, 0, 14), "caja", [0.3, 0.42, 0.012], "papel", Vector3(0, -0.2, 0))
	for k in 3:
		_q(l, "letra_%d" % k, "tarjeta", Vector3(0, -0.1 - 0.09 * k, -0.01), NULO, "caja", [0.2 - 0.04 * k, 0.02, 0.008], "negro")
	for k in 5:
		_q(l, "brazo_*%d" % k, "cuerpo" if k == 0 else "brazo_*%d" % (k - 1), Vector3(0.76, 0.2, -0.2) if k == 0 else Vector3(0, -0.3, 0), Vector3((20 if k == 0 else 18), 0, (56 if k == 0 else -14)), "caja", [0.2 - 0.014 * k, 0.32, 0.05], ["cinta_o","papel_a"][k%2], Vector3(0, -0.14, 0))
	_q(l, "mano_*", "brazo_*4", Vector3(0, -0.34, 0), Vector3(10, 0, -10), "cono", [0.05, 0.09, 0.1, 10], "papel_a")
	for k in 4:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(0.07 * sin(k * 1.57), -0.06, 0.07 * cos(k * 1.57)), Vector3(-16 * cos(k * 1.57), 0, 16 * sin(k * 1.57)), "cono", [0.03, 0.0, 0.26, 8], "oro", Vector3(0, -0.11, 0))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "cuerpo", Vector3(0.52, -0.6, -0.5 + 1.0 * k), Vector3(10 - 20 * k, 0, 8), 0.62, 0.14, 0.11, "oro")
		_q(l, "garra_*%d" % k, "pata_*%d" % k, Vector3(0, -0.6, -0.03), Vector3(-10 + 20 * k, 0, -8), "esfera", [0.17, 0.2], "oro", NULO, NULO, Vector3(1, 1, 1.3))
	Salon._corona(l, "tapa", Vector3(0, 1.0, -0.78), 0.34)


# --- Movimientos ---

static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"caballito_desbocado": # sube y baja como cuando tenía el palo en el piso, y corcovea para sacárselo
			return {
				"idle": [2.4, Salon._par("oreja_*", Vector3(-16, 0, 0), 0.4, 2) + [["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 1], ["cabeza", Vector3(8, 14, 0), 0.2, 1], ["cola_0", Vector3(0, 0, 24), 0.3, 1], ["pata_i0", Vector3(30, 0, 0), 0.5, 2], ["cana_i0", Vector3(-40, 0, 0), 0.5, 2], ["cano", Vector3(3, 0, 2), 0.1, 1]]],
				"walk": [0.9, _pasos(2, Vector3(26, 0, 0)) + Salon._canas(2, Vector3(-24, 0, 0)) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cuerpo", Vector3(5, 0, 0), 0.1, 2], ["cuello", Vector3(-8, 0, 0), 0.2, 2], ["cola_0", Vector3(14, 0, 10), 0.3, 1], ["crin_1", Vector3(0, 0, 10), 0.2, 2], ["penacho", Vector3(14, 0, 0), 0.3, 2]]],
				"run": [0.5, Salon._par("pata_*0", Vector3(46, 0, 0), 0.0, 1, 0.12) + Salon._par("pata_*1", Vector3(46, 0, 0), 0.45, 1, 0.12) + Salon._par("cana_*0", Vector3(-50, 0, 0), 0.25, 1, 0.12) + Salon._par("cana_*1", Vector3(-40, 0, 0), 0.7, 1, 0.12) + [["cuerpo", Vector3(12, 0, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.22, 0), 0.1, 1], ["cuello", Vector3(-16, 0, 0), 0.2, 1], ["cola_0", Vector3(30, 0, 0), 0.4, 1], ["cola_1", Vector3(20, 0, 0), 0.5, 1], ["cano", Vector3(6, 0, 0), 0.3, 1]]],
			}
		&"pato_hojalata": # avanza derechito, como si el riel siguiera ahí, y se da vuelta de golpe
			return {
				"idle": [2.8, [["cabeza", Vector3(0, 24, 0), 0.0, 2], ["llave", Vector3(0, 60, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 3), 0.1, 3], ["eslabon_0", Vector3(0, 12, 0), 0.2, 1], ["pico_bajo", Vector3(-10, 0, 0), 0.4, 4], ["rueda_i0", Vector3(8, 0, 0), 0.0, 3], ["rueda_d0", Vector3(8, 0, 0), 0.0, 3]]],
				"walk": [0.8, Salon._par("rueda_*0", Vector3(-160, 0, 0), 0.0, 1, 0.0) + Salon._par("rueda_*1", Vector3(-160, 0, 0), 0.0, 1, 0.0) + Salon._par("rueda_*2", Vector3(-160, 0, 0), 0.0, 1, 0.0) + [["cuerpo", Vector3(0, 0, 7), 0.0, 2], ["llave", Vector3(0, 170, 0), 0.0, 1], ["cabeza", Vector3(-8, 0, 0), 0.1, 2], ["eslabon_0", Vector3(0, 20, 0), 0.2, 1], ["eslabon_2", Vector3(0, 20, 0), 0.4, 1], ["cola_1", Vector3(8, 0, 0), 0.1, 2]]],
				"run": [0.44, Salon._par("rueda_*0", Vector3(-175, 0, 0), 0.0, 1, 0.0) + Salon._par("rueda_*1", Vector3(-175, 0, 0), 0.0, 1, 0.0) + Salon._par("rueda_*2", Vector3(-175, 0, 0), 0.0, 1, 0.0) + Salon._par("ala_*", Vector3(0, 0, 50), 0.0, 2) + [["cuerpo", Vector3(8, 0, 10), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 4], ["llave", Vector3(0, 178, 0), 0.0, 1], ["cabeza", Vector3(-14, 0, 0), 0.1, 2], ["eslabon_0", Vector3(0, 30, 0), 0.2, 1], ["pico_bajo", Vector3(-18, 0, 0), 0.1, 2]]],
			}
		&"globo_rencoroso": # el hilo llega tarde a todo, y los tres chiquitos se chocan entre sí
			return {
				"idle": [3.4, _onda("hilo_%d", 9, Vector3(4, 0, 8), 0.08) + Salon._par("brazo_*", Vector3(0, 0, 12), 0.3, 1) + [["cuerpo", "p", Vector3(0.05, 0.14, 0), 0.1, 1], ["cuerpo", Vector3(0, 8, 5), 0.0, 1], ["globito_0", Vector3(0, 0, 12), 0.2, 1], ["globito_1", Vector3(0, 0, 12), 0.4, 1], ["globito_2", Vector3(0, 0, 12), 0.6, 1], ["boca", Vector3(0, 0, 4), 0.0, 2]]],
				"walk": [1.3, _onda("hilo_%d", 9, Vector3(9, 0, 6), 0.07) + Salon._par("brazo_*", Vector3(20, 0, 10), 0.1, 1) + [["cuerpo", Vector3(8, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0.08, 0.1, 0), 0.2, 1], ["globito_0", Vector3(16, 0, 0), 0.2, 1], ["globito_1", Vector3(16, 0, 0), 0.3, 1], ["globito_2", Vector3(16, 0, 0), 0.4, 1]]],
				"run": [0.7, _onda("hilo_%d", 9, Vector3(16, 0, 8), 0.07) + Salon._par("brazo_*", Vector3(44, 0, 10), 0.1, 1) + [["cuerpo", Vector3(20, 0, 10), 0.0, 1], ["cuerpo", "p", Vector3(0.1, 0.16, 0), 0.2, 1], ["globito_0", Vector3(34, 0, 0), 0.2, 1], ["globito_1", Vector3(30, 0, 0), 0.3, 1], ["globito_2", Vector3(34, 0, 0), 0.4, 1], ["cuerpo", "e", 0.05, 0.0, 2]]],
			}
		&"copo_pegajoso": # salta sobre el palito con los brazos abiertos, buscando a quién
			return {
				"idle": [3.2, Salon._par("brazo_*0", Vector3(0, 0, 10), 0.1, 1) + Salon._par("brazo_*1", Vector3(0, 0, 14), 0.2, 1) + [["cuerpo", Vector3(0, 10, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2], ["mona", Vector3(0, 0, 6), 0.2, 1], ["rulo_a", Vector3(0, 0, 16), 0.3, 1], ["cuerpo", "e", 0.03, 0.0, 2], ["baba", "e", 0.3, 0.2, 1], ["rizo_3", Vector3(0, 20, 0), 0.3, 1]]],
				"walk": [0.72, Salon._par("brazo_*0", Vector3(0, 0, 20), 0.1, 1) + Salon._par("brazo_*1", Vector3(0, 0, 20), 0.25, 1) + [["cuerpo", "p", Vector3(0, 0.16, 0), 0.1, 1], ["cuerpo", Vector3(8, 0, 6), 0.2, 1], ["palo", Vector3(-8, 0, 0), 0.3, 1], ["mona", Vector3(10, 0, 0), 0.3, 1], ["rulo_a", Vector3(-16, 0, 0), 0.4, 1], ["cuerpo", "e", 0.05, 0.35, 1], ["lengua", Vector3(10, 0, 0), 0.2, 1]]],
				"run": [0.44, Salon._par("brazo_*0", Vector3(40, 0, 10), 0.1, 1) + Salon._par("brazo_*1", Vector3(0, 0, 30), 0.25, 1) + Salon._par("hebra_*", Vector3(20, 0, 0), 0.4, 1) + [["cuerpo", "p", Vector3(0, 0.28, 0), 0.1, 1], ["cuerpo", Vector3(18, 0, 8), 0.2, 1], ["palo", Vector3(-14, 0, 0), 0.3, 1], ["mona", Vector3(18, 0, 0), 0.3, 1], ["cuerpo", "e", 0.08, 0.35, 1]]],
			}
		&"pochoclera_furiosa": # las ruedas grandes van adelante de la idea, y la tapa golpea con cada bache
			return {
				"idle": [2.0, [["tapa_o", Vector3(16, 0, 0), 0.0, 3], ["techo", Vector3(2, 0, 0), 0.1, 2], ["olla", Vector3(0, 0, 6), 0.2, 3], ["pochoclo_2", "p", Vector3(0, 0.12, 0), 0.0, 3], ["pochoclo_5", "p", Vector3(0, 0.14, 0), 0.3, 3], ["chimenea", "e", 0.12, 0.0, 2], ["bolita", Vector3(0, 0, 20), 0.2, 1], ["manija", Vector3(5, 0, 0), 0.4, 1]]],
				"walk": [0.9, Salon._par("rueda_*", Vector3(-150, 0, 0), 0.0, 1, 0.0) + [["rueda_a", Vector3(-300, 0, 0), 0.0, 1], ["cuerpo", Vector3(2, 0, 3), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 3], ["techo", Vector3(4, 0, 0), 0.1, 3], ["pochoclo_0", "p", Vector3(0, 0.1, 0), 0.1, 3], ["pochoclo_4", "p", Vector3(0, 0.12, 0), 0.4, 3], ["manija", Vector3(8, 0, 0), 0.2, 2], ["olla", Vector3(0, 0, 10), 0.3, 2]]],
				"run": [0.5, Salon._par("rueda_*", Vector3(-170, 0, 0), 0.0, 1, 0.0) + [["rueda_a", Vector3(-340, 0, 0), 0.0, 1], ["cuerpo", Vector3(5, 0, 5), 0.0, 2], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 3], ["techo", Vector3(9, 0, 0), 0.1, 3], ["pochoclo_1", "p", Vector3(0, 0.16, 0), 0.1, 3], ["pochoclo_3", "p", Vector3(0, 0.18, 0), 0.4, 3], ["pochoclo_6", "p", Vector3(0, 0.18, 0), 0.6, 3], ["manija", Vector3(14, 0, 0), 0.2, 2], ["gorrito", Vector3(10, 0, 0), 0.2, 3]]],
			}
		&"payaso_resorte": # la caja va a los saltitos y el payaso llega un rato después
			return {
				"idle": [2.8, _onda("resorte_%d", 6, Vector3(0, 0, 5), 0.08) + Salon._par("brazo_*", Vector3(0, 0, 10), 0.3, 1) + [["torso", Vector3(0, 14, 0), 0.4, 1], ["cabeza", Vector3(0, 20, 8), 0.5, 1], ["manija", Vector3(30, 0, 0), 0.0, 1], ["borla", Vector3(0, 0, 20), 0.6, 2], ["tapa", Vector3(6, 0, 0), 0.1, 2]]],
				"walk": [0.8, _onda("resorte_%d", 6, Vector3(7, 0, 0), 0.06) + Salon._par("brazo_*", Vector3(20, 0, 12), 0.4, 1) + Salon._par("zapata_*", Vector3(-20, 0, 0), 0.2, 1) + [["cuerpo", "p", Vector3(0, 0.13, 0), 0.1, 1], ["cuerpo", Vector3(5, 0, 0), 0.2, 1], ["torso", Vector3(8, 0, 0), 0.5, 1], ["cabeza", Vector3(-14, 0, 0), 0.6, 1], ["tapa", Vector3(14, 0, 0), 0.3, 1]]],
				"run": [0.46, _onda("resorte_%d", 6, Vector3(11, 0, 0), 0.06) + Salon._par("brazo_*", Vector3(60, 0, 20), 0.4, 1) + Salon._par("zapata_*", Vector3(-40, 0, 0), 0.2, 1) + [["cuerpo", "p", Vector3(0, 0.24, 0), 0.1, 1], ["cuerpo", Vector3(12, 0, 0), 0.2, 1], ["torso", Vector3(12, 0, 0), 0.5, 1], ["cabeza", Vector3(-20, 0, 0), 0.6, 1], ["tapa", Vector3(26, 0, 0), 0.3, 1]]],
			}
		&"zancudo_feria": # una pata, una pausa, la otra: a esa altura no conviene apurarse
			return {
				"idle": [4.0, Salon._par("faldon_*", Vector3(8, 0, 0), 0.3, 1) + [["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["torso", Vector3(0, 12, 0), 0.2, 1], ["cabeza", Vector3(8, 26, 0), 0.3, 1], ["pata_i0", Vector3(3, 0, -3), 0.0, 1], ["pata_d0", Vector3(3, 0, 3), 0.5, 1], ["baston", Vector3(10, 0, 0), 0.2, 1], ["galera", Vector3(0, 0, 5), 0.4, 2]]],
				"walk": [1.7, _pasos(1, Vector3(22, 0, 0)) + Salon._canas(1, Vector3(-26, 0, 0)) + Salon._par("brazo_*", Vector3(22, 0, 0), 0.5, 1, 0.5) + Salon._par("faldon_*", Vector3(16, 0, 0), 0.2, 2) + [["cuerpo", Vector3(3, 0, 5), 0.0, 1], ["torso", Vector3(0, 8, -5), 0.1, 1], ["cabeza", Vector3(6, 0, 0), 0.2, 2], ["baston", Vector3(20, 0, 0), 0.1, 1]]],
				"run": [0.95, _pasos(1, Vector3(36, 0, 0)) + Salon._canas(1, Vector3(-46, 0, 0)) + Salon._par("brazo_*", Vector3(50, 0, 0), 0.5, 1, 0.5) + Salon._par("faldon_*", Vector3(36, 0, 0), 0.2, 2) + [["cuerpo", Vector3(8, 0, 7), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["torso", Vector3(8, 10, -7), 0.1, 1], ["galera", Vector3(-10, 0, 0), 0.2, 2]]],
			}
		&"pulpo_sillas": # gira despacito aunque esté quieto, y las sillas vacías le van atrás
			return {
				"idle": [5.0, Salon._fila("pata_*", 2, Vector3(0, 0, 3), 0.3) + [["techo", Vector3(0, 170, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 2), 0.2, 1], ["silla_0", Vector3(8, 0, 0), 0.1, 3], ["silla_2", Vector3(8, 0, 0), 0.3, 3], ["silla_4", Vector3(8, 0, 0), 0.5, 3], ["bolon", "e", 0.15, 0.0, 3]]],
				"walk": [1.4, Salon._fila("pata_*", 2, Vector3(18, 0, 8), 0.5) + Salon._fila("cana_*", 2, Vector3(-12, 0, 0), 0.55) + [["techo", Vector3(0, 175, 0), 0.0, 1], ["cuerpo", Vector3(0, 0, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cadena_0", Vector3(-10, 0, 0), 0.1, 1], ["cadena_1", Vector3(-10, 0, 0), 0.2, 1], ["cadena_2", Vector3(-10, 0, 0), 0.3, 1], ["cadena_3", Vector3(-10, 0, 0), 0.4, 1], ["cadena_4", Vector3(-10, 0, 0), 0.5, 1], ["cadena_5", Vector3(-10, 0, 0), 0.6, 1]]],
				"run": [0.8, Salon._fila("pata_*", 2, Vector3(30, 0, 14), 0.5) + Salon._fila("cana_*", 2, Vector3(-20, 0, 0), 0.55) + [["techo", Vector3(0, 178, 0), 0.0, 1], ["cuerpo", Vector3(5, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cadena_0", Vector3(-24, 0, 0), 0.1, 2], ["cadena_1", Vector3(-24, 0, 0), 0.2, 2], ["cadena_2", Vector3(-24, 0, 0), 0.3, 2], ["cadena_3", Vector3(-24, 0, 0), 0.4, 2], ["cadena_4", Vector3(-24, 0, 0), 0.5, 2], ["cadena_5", Vector3(-24, 0, 0), 0.6, 2]]],
			}
		&"autito_chocador": # no sabe estar quieto: patina, toca bocina y el trole chispea
			return {
				"idle": [1.8, Salon._par("faro_*", Vector3(0, 6, 0), 0.2, 1) + [["cuerpo", Vector3(0, 6, 2), 0.0, 2], ["volante", Vector3(0, 50, 0), 0.0, 1], ["patin", Vector3(0, 20, 0), 0.2, 1], ["chispa_0", "e", 0.4, 0.0, 4], ["chispa_1", "e", 0.4, 0.3, 3], ["trapo", Vector3(0, 16, 0), 0.3, 2], ["trompa", Vector3(2, 0, 0), 0.1, 4]]],
				"walk": [0.8, Salon._par("rueda_*0", Vector3(-170, 0, 0), 0.0, 1, 0.0) + Salon._par("rueda_*1", Vector3(-170, 0, 0), 0.0, 1, 0.0) + [["cuerpo", Vector3(0, 10, 4), 0.0, 1], ["volante", Vector3(0, 80, 0), 0.1, 1], ["pertiga", Vector3(6, 0, 4), 0.3, 1], ["trapo", Vector3(0, 20, 0), 0.4, 2], ["chispa_0", "e", 0.5, 0.0, 3], ["chispa_1", "e", 0.5, 0.2, 4]]],
				"run": [0.42, Salon._par("rueda_*0", Vector3(-178, 0, 0), 0.0, 1, 0.0) + Salon._par("rueda_*1", Vector3(-178, 0, 0), 0.0, 1, 0.0) + [["cuerpo", Vector3(-4, 14, 7), 0.0, 1], ["cuerpo", "p", Vector3(0.06, 0.02, 0), 0.0, 1], ["pertiga", Vector3(16, 0, 8), 0.3, 1], ["trapo", Vector3(0, 34, 0), 0.4, 2], ["volante", Vector3(0, 120, 0), 0.1, 1], ["chispa_0", "e", 0.7, 0.0, 3], ["chispa_1", "e", 0.7, 0.2, 4]]],
			}
		&"ruleta_tramposa": # camina en tres patas, y con cada paso avanza un número
			return {
				"idle": [3.0, [["rueda", Vector3(0, 0, 30), 0.0, 1], ["lengueta", Vector3(0, 0, 12), 0.0, 6], ["brazo_i", Vector3(0, 0, 8), 0.2, 1], ["brazo_d", Vector3(14, 0, 0), 0.4, 1], ["antebrazo_d", Vector3(20, 0, 0), 0.3, 2], ["cuerpo", Vector3(0, 0, 2), 0.1, 1], ["bolsa", Vector3(0, 0, 10), 0.3, 1]]],
				"walk": [1.0, Salon._par("pata_*0", Vector3(20, 0, 0), 0.0, 1, 0.5) + Salon._par("brazo_*", Vector3(16, 0, 0), 0.5, 1, 0.5) + [["rueda", Vector3(0, 0, -160), 0.0, 1], ["lengueta", Vector3(0, 0, 16), 0.0, 6], ["pata_t0", Vector3(16, 0, 0), 0.25, 2], ["cuerpo", Vector3(0, 0, 5), 0.0, 1], ["bolsa", Vector3(0, 0, 18), 0.2, 1], ["puente", Vector3(2, 0, 0), 0.1, 2]]],
				"run": [0.56, Salon._par("pata_*0", Vector3(36, 0, 0), 0.0, 1, 0.5) + Salon._par("brazo_*", Vector3(40, 0, 0), 0.5, 1, 0.5) + [["rueda", Vector3(0, 0, -176), 0.0, 1], ["lengueta", Vector3(0, 0, 24), 0.0, 6], ["pata_t0", Vector3(30, 0, 0), 0.25, 2], ["cuerpo", Vector3(5, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["bolsa", Vector3(0, 0, 30), 0.2, 1]]],
			}
		&"cabezudo_bailon": # la cabeza manda y las piernitas corren abajo para que no se caiga
			return {
				"idle": [1.8, Salon._par("brazo_*", Vector3(0, 0, 20), 0.1, 2) + Salon._par("maraca_*", Vector3(30, 0, 0), 0.0, 4) + [["cabeza", Vector3(4, 0, 9), 0.0, 1], ["cuerpo", Vector3(0, 0, -6), 0.0, 1], ["pata_i0", Vector3(20, 0, 0), 0.0, 2], ["cana_i0", Vector3(-24, 0, 0), 0.0, 2], ["papada", Vector3(6, 0, 0), 0.2, 2], ["bonete", Vector3(0, 0, 10), 0.3, 1]]],
				"walk": [0.7, _pasos(1, Vector3(34, 0, 10)) + Salon._canas(1, Vector3(-30, 0, 0)) + Salon._par("brazo_*", Vector3(0, 0, 30), 0.1, 2) + Salon._par("maraca_*", Vector3(40, 0, 0), 0.0, 4) + [["cabeza", Vector3(6, 0, 14), 0.1, 1], ["cuerpo", Vector3(0, 0, -10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["moto", Vector3(0, 0, 30), 0.4, 1], ["papada", Vector3(10, 0, 0), 0.2, 2]]],
				"run": [0.42, _pasos(1, Vector3(56, 0, 0)) + Salon._canas(1, Vector3(-46, 0, 0)) + Salon._par("brazo_*", Vector3(30, 0, 50), 0.1, 2) + Salon._par("maraca_*", Vector3(50, 0, 0), 0.0, 4) + [["cabeza", Vector3(14, 0, 16), 0.15, 1], ["cuerpo", Vector3(8, 0, -12), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["bonete", Vector3(-10, 0, 14), 0.3, 1], ["papada", Vector3(16, 0, 0), 0.2, 2]]],
			}
		&"pez_bolsita": # el pez nada contra el plástico y la bolsa va para donde él empuja
			return {
				"idle": [2.4, Salon._par("aleta_*", Vector3(0, 0, 24), 0.0, 3) + [["cuerpo", "p", Vector3(0, 0.08, 0), 0.1, 1], ["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["pez", Vector3(0, 40, 6), 0.2, 1], ["velo_0", Vector3(0, 24, 0), 0.0, 3], ["velo_1", Vector3(0, 24, 0), 0.1, 3], ["velo_2", Vector3(0, 24, 0), 0.2, 3], ["burbuja_1", "p", Vector3(0, 0.24, 0), 0.0, 1], ["burbuja_3", "p", Vector3(0, 0.2, 0), 0.5, 1], ["asa_b", Vector3(0, 0, 14), 0.3, 1]]],
				"walk": [0.9, Salon._par("aleta_*", Vector3(0, 0, 34), 0.0, 2) + [["cuerpo", Vector3(8, 0, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.1, 1], ["pez", "p", Vector3(0, 0.03, -0.05), 0.0, 2], ["pez", Vector3(0, 14, 0), 0.0, 2], ["velo_0", Vector3(0, 34, 0), 0.0, 2], ["velo_1", Vector3(0, 34, 0), 0.1, 2], ["velo_2", Vector3(0, 34, 0), 0.2, 2], ["cogote", Vector3(-10, 0, 0), 0.2, 1], ["burbuja_0", "p", Vector3(0, 0.24, 0), 0.0, 1], ["fondo_b", "e", 0.06, 0.0, 2]]],
				"run": [0.5, [["cuerpo", Vector3(18, 0, 10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.1, 1], ["pez", "p", Vector3(0, 0.02, -0.09), 0.0, 2], ["pez", Vector3(-8, 20, 0), 0.0, 2], ["velo_0", Vector3(0, 46, 0), 0.0, 2], ["velo_1", Vector3(0, 46, 0), 0.1, 2], ["velo_2", Vector3(0, 46, 0), 0.2, 2], ["cogote", Vector3(-24, 0, 0), 0.2, 1], ["fondo_b", "e", 0.1, 0.0, 2], ["cuerpo", "e", 0.04, 0.2, 2]]],
			}
		&"sapo_tejero": # un salto corto, un rato quieto, y la boca siempre abierta por las dudas
			return {
				"idle": [3.4, Salon._par("parpado_*", Vector3(20, 0, 0), 0.4, 2) + [["garganta", Vector3(0, 0, 0), 0.0, 1], ["garganta", "e", 0.12, 0.0, 2], ["quijada", Vector3(8, 0, 0), 0.1, 2], ["cabeza", Vector3(0, 10, 0), 0.2, 1], ["panza", "e", 0.04, 0.0, 2], ["lengua", Vector3(6, 0, 0), 0.3, 2]]],
				"walk": [0.9, Salon._par("pata_*0", Vector3(36, 0, 0), 0.3, 1, 0.0) + Salon._par("pata_*1", Vector3(-50, 0, 0), 0.1, 1, 0.0) + Salon._par("palmeta_*", Vector3(30, 0, 0), 0.1, 1, 0.0) + Salon._par("muslo_*", Vector3(-20, 0, 0), 0.1, 1, 0.0) + [["cuerpo", "p", Vector3(0, 0.2, -0.04), 0.1, 1], ["cuerpo", Vector3(12, 0, 0), 0.2, 1], ["cabeza", Vector3(-10, 0, 0), 0.3, 1], ["quijada", Vector3(12, 0, 0), 0.4, 1]]],
				"run": [0.56, Salon._par("pata_*0", Vector3(60, 0, 0), 0.3, 1, 0.0) + Salon._par("pata_*1", Vector3(-70, 0, 0), 0.1, 1, 0.0) + Salon._par("palmeta_*", Vector3(50, 0, 0), 0.1, 1, 0.0) + Salon._par("muslo_*", Vector3(-30, 0, 0), 0.1, 1, 0.0) + [["cuerpo", "p", Vector3(0, 0.42, -0.06), 0.1, 1], ["cuerpo", Vector3(20, 0, 0), 0.2, 1], ["cabeza", Vector3(-16, 0, 0), 0.3, 1], ["quijada", Vector3(18, 0, 0), 0.4, 1]]],
			}
		&"gusano_loco": # sube y baja lomas que no están, y cada vagón repite lo que hizo el de adelante
			return {
				"idle": [2.6, _onda("vagon_%d", 4, Vector3(3, 8, 0), 0.14) + Salon._par("parpado_*", Vector3(24, 0, 0), 0.4, 2) + Salon._par("antena_*", Vector3(0, 0, 14), 0.1, 2) + [["cuerpo", Vector3(0, 8, 0), 0.0, 1], ["ojo_i", Vector3(0, 30, 0), 0.2, 1], ["ojo_d", Vector3(0, 30, 0), 0.2, 1], ["bocha_i", "e", 0.2, 0.0, 2], ["bocha_d", "e", 0.2, 0.5, 2], ["galera_g", Vector3(0, 0, 6), 0.3, 1]]],
				"walk": [1.0, _onda("vagon_%d", 4, Vector3(9, 10, 0), 0.16) + Salon._par("antena_*", Vector3(20, 0, 0), 0.3, 1) + Salon._par("llanta_*", Vector3(-170, 0, 0), 0.0, 1, 0.0) + [["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 1], ["cuerpo", Vector3(8, 8, 0), 0.1, 1], ["galera_g", Vector3(-10, 0, 0), 0.2, 1], ["cola_g", Vector3(20, 0, 0), 0.7, 1]]],
				"run": [0.56, _onda("vagon_%d", 4, Vector3(14, 14, 0), 0.16) + Salon._par("antena_*", Vector3(44, 0, 0), 0.3, 1) + Salon._par("llanta_*", Vector3(-178, 0, 0), 0.0, 1, 0.0) + [["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 1], ["cuerpo", Vector3(12, 12, 0), 0.1, 1], ["galera_g", Vector3(-24, 0, 0), 0.2, 1], ["cola_g", Vector3(30, 0, 0), 0.7, 1]]],
			}
		&"campanazo_forzudo": # anda a los pasitos con la torre encima, y la campana avisa que viene
			return {
				"idle": [3.0, Salon._par("mostacho_*", Vector3(0, 0, 12), 0.4, 2) + [["taco_r", "p", Vector3(0, 0.3, 0), 0.0, 2], ["campana", Vector3(0, 0, 5), 0.2, 2], ["badajo", Vector3(0, 0, 16), 0.3, 2], ["brazo_i", Vector3(0, 0, 8), 0.1, 1], ["antebrazo_i", Vector3(16, 0, 0), 0.2, 1], ["mango", Vector3(6, 0, 0), 0.3, 1], ["cuerpo", Vector3(0, 0, 1.5), 0.0, 1]]],
				"walk": [1.1, _pasos(1, Vector3(26, 0, 0)) + [["cuerpo", Vector3(0, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["campana", Vector3(0, 0, 12), 0.2, 1], ["badajo", Vector3(0, 0, 34), 0.3, 1], ["brazo_i", Vector3(24, 0, 0), 0.5, 1], ["brazo_d", Vector3(14, 0, 0), 0.0, 1], ["taco_r", "p", Vector3(0, 0.24, 0), 0.1, 2], ["tabla", Vector3(0, 0, -2), 0.1, 1]]],
				"run": [0.6, _pasos(1, Vector3(42, 0, 0)) + [["cuerpo", Vector3(6, 0, 9), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.09, 0), 0.0, 2], ["campana", Vector3(0, 0, 20), 0.2, 1], ["badajo", Vector3(0, 0, 50), 0.3, 1], ["brazo_i", Vector3(50, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0.0, 1], ["taco_r", "p", Vector3(0, 0.6, 0), 0.1, 2], ["tabla", Vector3(0, 0, -3), 0.1, 1]]],
			}
		&"guirnalda_viva": # se arrastra en zigzag, y la luz le corre por el cable de una punta a la otra
			return {
				"idle": [3.0, _onda("cable_%d", 10, Vector3(0, 5, 0), 0.1) + [["cabeza", Vector3(0, 14, 8), 0.1, 1], ["foco_0", "e", 0.3, 0.0, 2], ["foco_2", "e", 0.3, 0.2, 2], ["foco_4", "e", 0.3, 0.4, 2], ["foco_6", "e", 0.3, 0.6, 2], ["foco_8", "e", 0.3, 0.8, 2], ["filamento", "e", 0.2, 0.0, 5], ["cuerpo", Vector3(8, 0, 0), 0.2, 1]]],
				"walk": [1.1, _onda("cable_%d", 10, Vector3(0, 20, 0), 0.12) + [["cuerpo", Vector3(0, 12, 0), 0.0, 1], ["cabeza", Vector3(0, -12, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["foco_1", "e", 0.4, 0.1, 2], ["foco_3", "e", 0.4, 0.3, 2], ["foco_5", "e", 0.4, 0.5, 2], ["foco_7", "e", 0.4, 0.7, 2], ["enchufe", Vector3(0, 24, 0), 0.2, 1]]],
				"run": [0.6, _onda("cable_%d", 10, Vector3(0, 28, 0), 0.12) + [["cuerpo", Vector3(10, 16, 0), 0.0, 1], ["cabeza", Vector3(-6, -16, 0), 0.1, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["foco_1", "e", 0.5, 0.1, 2], ["foco_4", "e", 0.5, 0.4, 2], ["foco_7", "e", 0.5, 0.7, 2], ["enchufe", Vector3(0, 34, 0), 0.2, 1]]],
			}
		&"cartel_asomado": # camina esquina por esquina como un ropero que se muda solo
			return {
				"idle": [3.6, [["cabeza", Vector3(0, 26, 0), 0.1, 1], ["otra", Vector3(0, -26, 0), 0.3, 1], ["manito_i", "p", Vector3(0, 0.05, 0), 0.0, 2], ["lente", "e", 0.1, 0.2, 2], ["cuerpo", Vector3(0, 0, 1), 0.2, 1], ["nariz_c", Vector3(10, 0, 0), 0.1, 3], ["boca_b", Vector3(0, 0, 20), 0.4, 2]]],
				"walk": [1.0, Salon._par("puntal_*", Vector3(6, 0, 0), 0.2, 1) + [["cuerpo", Vector3(0, 16, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cabeza", Vector3(0, 0, 14), 0.2, 1], ["otra", Vector3(0, 0, 14), 0.4, 1], ["dedito_i0", Vector3(0, 0, 16), 0.1, 2], ["dedito_d1", Vector3(0, 0, 16), 0.3, 2], ["flash", Vector3(0, 0, 3), 0.1, 2]]],
				"run": [0.56, Salon._par("puntal_*", Vector3(14, 0, 0), 0.2, 1) + Salon._par("manito_*", Vector3(0, 0, 20), 0.1, 1) + [["cuerpo", Vector3(-6, 24, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.1, 0), 0.0, 2], ["cabeza", Vector3(0, 0, 24), 0.2, 1], ["otra", Vector3(0, 0, 24), 0.4, 1], ["flash", Vector3(0, 0, 6), 0.1, 2]]],
			}
		&"mono_platillero": # se le aflojan los platillos cuando no mira nadie, y tiembla entre golpe y golpe
			return {
				"idle": [1.6, Salon._par("brazo_*", Vector3(0, 0, 22), 0.0, 2) + _onda("rabo_%d", 5, Vector3(0, 14, 0), 0.1) + [["cabeza", Vector3(0, 16, 0), 0.1, 1], ["llave", Vector3(0, 0, 90), 0.0, 1], ["dentadura", Vector3(10, 0, 0), 0.0, 4], ["cuerpo", Vector3(0, 0, 3), 0.0, 2], ["fez", Vector3(0, 0, 6), 0.3, 2]]],
				"walk": [0.64, _pasos(1, Vector3(40, 0, 0)) + Salon._canas(1, Vector3(-34, 0, 0)) + Salon._par("brazo_*", Vector3(0, 0, 30), 0.1, 2) + _onda("rabo_%d", 5, Vector3(0, 18, 0), 0.1) + [["cuerpo", Vector3(0, 0, 12), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 2], ["cabeza", Vector3(0, 0, -10), 0.1, 1], ["llave", Vector3(0, 0, 170), 0.0, 1], ["borla", Vector3(0, 0, 30), 0.2, 2]]],
				"run": [0.4, _pasos(1, Vector3(60, 0, 0)) + Salon._canas(1, Vector3(-50, 0, 0)) + Salon._par("brazo_*", Vector3(0, 0, 46), 0.1, 2) + _onda("rabo_%d", 5, Vector3(0, 24, 0), 0.1) + [["cuerpo", Vector3(14, 0, 14), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.16, 0), 0.0, 2], ["cabeza", Vector3(-10, 0, -12), 0.1, 1], ["llave", Vector3(0, 0, 176), 0.0, 1], ["dentadura", Vector3(14, 0, 0), 0.0, 4]]],
			}
		&"peluche_remendado": # camina arrastrando las patas, abrazado al aire que le quedó de la última nena
			return {
				"idle": [4.0, Salon._par("brazo_*", Vector3(10, 0, 0), 0.2, 1) + [["cabeza", Vector3(6, 12, 8), 0.0, 1], ["panza", "e", 0.03, 0.0, 2], ["cuerpo", Vector3(0, 0, 2), 0.3, 1], ["oreja_i0", Vector3(0, 0, 8), 0.4, 2], ["etiqueta", Vector3(20, 0, 0), 0.1, 2], ["mono_p", Vector3(0, 0, 6), 0.2, 1]]],
				"walk": [1.3, _pasos(1, Vector3(22, 0, 0)) + Salon._par("brazo_*", Vector3(26, 0, 0), 0.5, 1, 0.5) + Salon._par("planta_*", Vector3(-14, 0, 0), 0.1, 1, 0.5) + [["cuerpo", Vector3(0, 8, 8), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.05, 0), 0.0, 2], ["cabeza", Vector3(4, 0, -10), 0.15, 1], ["etiqueta", Vector3(30, 0, 0), 0.2, 2]]],
				"run": [0.74, _pasos(1, Vector3(40, 0, 0)) + Salon._par("brazo_*", Vector3(40, 0, 20), 0.5, 1, 0.5) + [["cuerpo", Vector3(10, 8, 10), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.12, 0), 0.0, 2], ["cabeza", Vector3(-8, 0, -12), 0.15, 1], ["etiqueta", Vector3(50, 0, 0), 0.2, 2], ["relleno", Vector3(0, 0, 20), 0.1, 2]]],
			}
		&"premio_mayor": # el paquete camina con cuidado de no volcar la nada que lleva adentro
			return {
				"idle": [4.2, Salon._par("lazo_*", Vector3(0, 0, 10), 0.2, 1) + Salon._par("punta_*", Vector3(10, 0, 0), 0.3, 1) + Salon._fila("brazo_*", 5, Vector3(6, 0, 6), 0.08) + [["tapa", Vector3(9, 0, 0), 0.1, 1], ["adentro", "e", 0.12, 0.0, 2], ["tarjeta", Vector3(8, 0, 6), 0.2, 2], ["cuerpo", Vector3(0, 0, 1.5), 0.3, 1]]],
				"walk": [1.5, _pasos(2, Vector3(20, 0, 0)) + Salon._par("lazo_*", Vector3(0, 0, 16), 0.2, 2) + Salon._fila("brazo_*", 5, Vector3(12, 0, 4), 0.08) + Salon._par("garra_*0", Vector3(-12, 0, 0), 0.1, 1, 0.5) + [["cuerpo", Vector3(0, 4, 4), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.07, 0), 0.0, 2], ["tapa", Vector3(7, 0, 0), 0.1, 2], ["tarjeta", Vector3(20, 0, 0), 0.2, 2]]],
				"run": [0.85, _pasos(2, Vector3(34, 0, 0)) + Salon._par("lazo_*", Vector3(0, 0, 28), 0.2, 2) + Salon._fila("brazo_*", 5, Vector3(20, 0, 6), 0.08) + [["cuerpo", Vector3(6, 5, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.14, 0), 0.0, 2], ["tapa", Vector3(15, 0, 0), 0.1, 2], ["tarjeta", Vector3(36, 0, 0), 0.2, 2]]],
			}
	return {}

## En segundos reales: el golpe cae justo cuando se llena la marca (0,5 s el de cerca y 1 s el de las marcas que caminan).
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var cae := Vector3(0, -0.95, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	match id:
		&"caballito_desbocado": # se planta de atrás, corcovea y baja con las dos manos
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.1), "pata_*0": Vector3(50, 0, 0), "cana_*0": Vector3(-70, 0, 0), "cuello": Vector3(16, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-12, 0, 0), "p:cuerpo": Vector3(0, -0.08, -0.3), "pata_*0": Vector3(20, 0, 0), "cana_*0": Vector3(0, 0, 0), "cuello": Vector3(-20, 0, 0)})], [0.72, Salon._am({"cuerpo": Vector3(-28, 0, 0), "p:cuerpo": Vector3(0, 0.14, -0.1), "pata_*1": Vector3(-60, 0, 0), "cana_*1": Vector3(-10, 0, 0), "cuello": Vector3(-26, 0, 0), "cola_0": Vector3(60, 0, 0)})], [0.95, Salon._am({"cuerpo": Vector3(-20, 0, 0), "pata_*1": Vector3(-80, 0, 0), "cola_0": Vector3(70, 0, 0)})], [1.25, {"cuerpo": Vector3(8, 0, 0), "cuello": Vector3(10, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, {"cuerpo": Vector3(-10, 0, 0), "cabeza": Vector3(20, 0, 0), "pata_i0": Vector3(40, 0, 0), "cana_i0": Vector3(-60, 0, 0)}], [0.65, Salon._am({"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "pata_*0": Vector3(70, 0, 10), "cana_*0": Vector3(-80, 0, 0), "cuello": Vector3(14, 0, 0)})], [1.0, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.2), "pata_*0": Vector3(-20, 0, 0), "cabeza": Vector3(-10, 0, 0)})], [1.4, Salon._am({"cuerpo": Vector3(10, 90, 0), "p:cuerpo": Vector3(0, 0.25, 0), "pata_*0": Vector3(30, 0, 0), "pata_*1": Vector3(-30, 0, 0)})], [1.8, Salon._am({"cuerpo": Vector3(-10, 180, 0), "p:cuerpo": Vector3(0, 0, 0), "pata_*0": Vector3(-20, 0, 0), "pata_*1": Vector3(20, 0, 0)})], [2.2, Salon._am({"cuerpo": Vector3(10, 270, 0), "p:cuerpo": Vector3(0, 0.25, 0), "pata_*0": Vector3(30, 0, 0), "pata_*1": Vector3(-30, 0, 0)})], [2.7, {"cuerpo": Vector3(0, 360, 0), "cuello": Vector3(12, 0, 0)}], [3.39, {"cuerpo": Vector3(0, 360, 0)}], [3.4 , {}]]]
		&"pato_hojalata": # se cae de costado como si le hubieran dado, y vuelve parado con el pico adelante
			o["attack_a"] = [1.5 , [[0.0, {}], [0.28, {"cuerpo": Vector3(0, 0, 60), "cabeza": Vector3(0, 0, 14), "ala_i": Vector3(0, 0, -40)}], [0.5, {"cuerpo": Vector3(10, 0, -10), "p:cuerpo": Vector3(0, 0, -0.35), "cabeza": Vector3(30, 0, 0), "pico_bajo": Vector3(-20, 0, 0)}], [0.62, {"cuerpo": Vector3(0, 0, -70), "cabeza": Vector3(-10, 0, 0), "pico_bajo": Vector3(0, 0, 0)}], [0.82, {"cuerpo": Vector3(14, 0, 6), "p:cuerpo": Vector3(0, 0, -0.45), "cabeza": Vector3(34, 0, 0), "pico_bajo": Vector3(-26, 0, 0)}], [1.1, {"cuerpo": Vector3(0, 0, 10), "llave": Vector3(0, 180, 0)}], [1.5 , {}]]]
			o["attack_b"] = [3.2 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(0, 90, 0), "ala_*": Vector3(0, 0, 30)})], [0.6, {"cuerpo": Vector3(0, 90, 60)}], [0.8, {"cuerpo": Vector3(0, 90, 0), "llave": Vector3(0, 360, 0), "cabeza": Vector3(0, -60, 0)}], [1.0, Salon._am({"cuerpo": Vector3(-10, 90, 0), "cabeza": Vector3(0, -80, 0), "pico_bajo": Vector3(-30, 0, 0), "ala_*": Vector3(0, 0, 70)})], [1.45, {"cuerpo": Vector3(0, 90, 70), "cabeza": Vector3(0, -40, 0)}], [1.9, {"cuerpo": Vector3(-10, 90, 0), "cabeza": Vector3(0, -80, 0), "pico_bajo": Vector3(-30, 0, 0)}], [2.35, {"cuerpo": Vector3(0, 90, -70), "cabeza": Vector3(0, -40, 0)}], [2.8, {"cuerpo": Vector3(0, 20, 0), "llave": Vector3(0, 720, 0)}], [3.19, {"llave": Vector3(0, 720, 0)}], [3.2 , {}]]]
		&"globo_rencoroso": # se infla, aprieta los dientes y pega el panzazo
			o["attack_a"] = [1.6 , [[0.0, {}], [0.3, Salon._am({"e:cuerpo": Vector3(1.2, 1.1, 1.2), "p:cuerpo": Vector3(0, 0.2, 0.2), "boca": Vector3(0, 0, 10), "brazo_*": Vector3(0, 0, 60)})], [0.5, Salon._am({"e:cuerpo": Vector3(1.05, 0.8, 1.15), "p:cuerpo": Vector3(0, -0.9, -0.5), "cuerpo": Vector3(20, 0, 0), "brazo_*": Vector3(40, 0, 10)})], [0.7, {"e:cuerpo": Vector3(0.9, 1.15, 0.9), "p:cuerpo": Vector3(0, -0.2, 0.3), "cuerpo": Vector3(-24, 0, 0)}], [0.95, {"e:cuerpo": Vector3(1.1, 0.95, 1.1), "p:cuerpo": Vector3(0, -0.5, -0.2), "cuerpo": Vector3(10, 0, 14)}], [1.25, {"e:cuerpo": Vector3(0.96, 1.04, 0.96), "cuerpo": Vector3(-6, 0, -8)}], [1.6 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.35, {"e:cuerpo": Vector3(0.9, 0.95, 0.9), "cuerpo": Vector3(-10, 0, 0)}], [0.7, Salon._am({"e:cuerpo": Vector3(1.25, 1.2, 1.25), "p:cuerpo": Vector3(0, 0.35, 0), "cuerpo": Vector3(-20, 0, 0), "brazo_*": Vector3(0, 0, 70)})], [1.0, {"e:cuerpo": Vector3(0.8, 1.1, 0.8), "cuerpo": Vector3(30, 0, 0), "e:boca": Vector3(1.6, 2.2, 1.6), "p:cuerpo": Vector3(0, 0.2, 0.2)}], [1.4, {"e:cuerpo": Vector3(0.85, 1, 0.85), "cuerpo": Vector3(20, 120, 20), "e:boca": Vector3(1.6, 2.2, 1.6), "p:cuerpo": Vector3(0.3, 0.3, 0)}], [1.9, {"e:cuerpo": Vector3(0.8, 0.95, 0.8), "cuerpo": Vector3(20, 240, -20), "e:boca": Vector3(1.6, 2.2, 1.6), "p:cuerpo": Vector3(-0.3, 0.1, 0)}], [2.4, {"e:cuerpo": Vector3(0.75, 0.9, 0.75), "cuerpo": Vector3(10, 360, 0), "e:boca": Vector3(1.2, 1.4, 1.2)}], [2.9, {"e:cuerpo": Vector3(1.05, 1.05, 1.05), "cuerpo": Vector3(0, 360, 0)}], [3.49, {"cuerpo": Vector3(0, 360, 0)}], [3.5 , {}]]]
		&"copo_pegajoso": # abre los brazos hasta atrás y los cierra; después no puede despegarlos
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"brazo_*0": Vector3(-30, 0, 60), "brazo_*1": Vector3(0, 0, 30), "cuerpo": Vector3(-14, 0, 0)})], [0.5, Salon._am({"brazo_*0": Vector3(70, 0, -10), "brazo_*1": Vector3(0, 0, -60), "brazo_*2": Vector3(0, 0, -40), "cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.25)})], [0.75, Salon._am({"brazo_*0": Vector3(74, 0, -20), "brazo_*1": Vector3(0, 0, -70), "brazo_*2": Vector3(0, 0, -50), "e:cuerpo": Vector3(1.1, 0.9, 1.1), "cuerpo": Vector3(10, 0, 0)})], [1.0, Salon._am({"brazo_*0": Vector3(74, 0, -10), "brazo_*1": Vector3(0, 0, -56), "e:cuerpo": Vector3(0.95, 1.06, 0.95), "cuerpo": Vector3(-8, 0, 0)})], [1.2, Salon._am({"brazo_*0": Vector3(40, 0, 30), "brazo_*1": Vector3(0, 0, 10), "cuerpo": Vector3(-16, 0, 0), "hebra_*": Vector3(0, 0, 60)})], [1.7 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(0, -40, 0), "brazo_*0": Vector3(0, 0, 30)})], [0.6, Salon._am({"cuerpo": Vector3(0, 60, 0), "brazo_*0": Vector3(0, 0, 60), "e:hebra_*": Vector3(1.5, 2, 1.5)})], [0.8, Salon._am({"cuerpo": Vector3(0, 160, 0), "brazo_*0": Vector3(0, 0, 60), "e:hebra_*": Vector3(1.5, 2.6, 1.5)})], [1.0, Salon._am({"cuerpo": Vector3(0, 260, 0), "brazo_*0": Vector3(0, 0, 60), "p:cuerpo": Vector3(0, 0.1, 0), "e:hebra_*": Vector3(1.6, 3.2, 1.6)})], [1.4, Salon._am({"cuerpo": Vector3(0, 480, 0), "brazo_*0": Vector3(0, 0, 64), "e:hebra_*": Vector3(1.6, 3.4, 1.6), "e:cuerpo": Vector3(0.95, 1, 0.95)})], [1.8, Salon._am({"cuerpo": Vector3(0, 700, 0), "brazo_*0": Vector3(0, 0, 64), "e:hebra_*": Vector3(1.4, 2.4, 1.4), "e:cuerpo": Vector3(0.9, 1, 0.9)})], [2.3, Salon._am({"cuerpo": Vector3(10, 740, 8), "brazo_*0": Vector3(0, 0, 10), "e:cuerpo": Vector3(0.9, 1.02, 0.9)})], [2.8, {"cuerpo": Vector3(-6, 720, 0)}], [3.39, {"cuerpo": Vector3(0, 720, 0)}], [3.4 , {}]]]
		&"pochoclera_furiosa": # baja el techo como una mandíbula: un mordisco largo y otro corto
			o["attack_a"] = [1.5 , [[0.0, {}], [0.28, {"techo": Vector3(34, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, 0.15)}], [0.5, {"techo": Vector3(-12, 0, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4)}], [0.66, {"techo": Vector3(26, 0, 0), "cuerpo": Vector3(2, 0, 0), "p:cuerpo": Vector3(0, 0, -0.3)}], [0.84, {"techo": Vector3(-12, 0, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.45)}], [1.15, {"techo": Vector3(8, 0, 0), "cuerpo": Vector3(0, 0, 4), "tapa_o": Vector3(30, 0, 0)}], [1.5 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.3, {"cuerpo": Vector3(0, 0, 3), "tapa_o": Vector3(30, 0, 0), "olla": Vector3(0, 0, 10)}], [0.5, {"cuerpo": Vector3(0, 0, -4), "tapa_o": Vector3(0, 0, 0), "olla": Vector3(0, 0, -10)}], [0.7, {"cuerpo": Vector3(0, 0, 5), "tapa_o": Vector3(40, 0, 0), "e:olla": Vector3(1.2, 1.2, 1.2)}], [1.0, {"cuerpo": Vector3(-6, 0, 0), "techo": Vector3(50, 0, 0), "tapa_o": Vector3(90, 0, 0), "e:olla": Vector3(1.4, 1.4, 1.4), "p:pochoclo_1": Vector3(0, 0.6, 0), "p:pochoclo_4": Vector3(0, 0.7, 0)}], [1.4, {"cuerpo": Vector3(0, 0, -4), "techo": Vector3(40, 0, 0), "p:pochoclo_0": Vector3(0, 0.7, 0), "p:pochoclo_3": Vector3(0, 0.6, 0)}], [1.8, {"cuerpo": Vector3(0, 0, 4), "techo": Vector3(52, 0, 0), "p:pochoclo_2": Vector3(0, 0.7, 0), "p:pochoclo_5": Vector3(0, 0.7, 0)}], [2.3, {"cuerpo": Vector3(0, 0, -3), "techo": Vector3(40, 0, 0), "p:pochoclo_6": Vector3(0, 0.7, 0), "e:olla": Vector3(1.2, 1.2, 1.2)}], [2.9, {"techo": Vector3(-6, 0, 0), "cuerpo": Vector3(0, 0, 0)}], [3.6 , {}]]]
		&"payaso_resorte": # el resorte lo tira entero para adelante: cabezazo y vuelta a la caja
			o["attack_a"] = [1.6 , [[0.0, {}], [0.26, Salon._am({"resorte_0": Vector3(10, 0, 0), "resorte_1": Vector3(10, 0, 0), "resorte_2": Vector3(10, 0, 0), "torso": Vector3(14, 0, 0), "e:resorte_0": Vector3(1.1, 0.6, 1.1), "brazo_*": Vector3(-20, 0, 30)})], [0.5, Salon._am({"resorte_0": Vector3(-24, 0, 0), "resorte_1": Vector3(-18, 0, 0), "resorte_2": Vector3(-12, 0, 0), "resorte_3": Vector3(-10, 0, 0), "e:resorte_0": Vector3(0.95, 1.9, 0.95), "torso": Vector3(-20, 0, 0), "cabeza": Vector3(-10, 0, 0), "brazo_*": Vector3(60, 0, 0)})], [0.7, {"resorte_0": Vector3(14, 0, 0), "resorte_1": Vector3(10, 0, 0), "torso": Vector3(16, 0, 0), "cabeza": Vector3(20, 0, 0), "e:resorte_0": Vector3(1, 1.1, 1)}], [0.86, Salon._am({"resorte_0": Vector3(-18, 0, 0), "resorte_1": Vector3(-14, 0, 0), "resorte_2": Vector3(-10, 0, 0), "e:resorte_0": Vector3(1, 1.4, 1), "torso": Vector3(-14, 0, 0), "brazo_*": Vector3(70, 0, -10)})], [1.05, {"resorte_0": Vector3(8, 0, 0), "torso": Vector3(8, 0, 0)}], [1.3, {"resorte_0": Vector3(-4, 0, 0), "torso": Vector3(-4, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.35, {"e:resorte_0": Vector3(1.1, 0.2, 1.1), "e:torso": Vector3(0.8, 0.6, 0.8), "tapa": Vector3(80, 0, 0), "manija": Vector3(180, 0, 0)}], [0.75, {"e:resorte_0": Vector3(1.1, 0.1, 1.1), "e:torso": Vector3(0.7, 0.5, 0.7), "tapa": Vector3(110, 0, 0), "manija": Vector3(540, 0, 0), "cuerpo": Vector3(0, 0, 4)}], [1.0, Salon._am({"e:resorte_0": Vector3(0.95, 2.6, 0.95), "e:torso": Vector3(1.1, 1.1, 1.1), "tapa": Vector3(-20, 0, 0), "manija": Vector3(720, 0, 0), "brazo_*": Vector3(0, 0, 90), "cuerpo": Vector3(0, 0, -3)})], [1.35, Salon._am({"e:resorte_0": Vector3(1, 1.6, 1), "brazo_*": Vector3(0, 0, 70), "cabeza": Vector3(0, 40, 0), "manija": Vector3(720, 0, 0)})], [1.75, Salon._am({"e:resorte_0": Vector3(1, 2.2, 1), "torso": Vector3(0, 60, 0), "brazo_*": Vector3(0, 0, 90), "manija": Vector3(720, 0, 0)})], [2.2, Salon._am({"e:resorte_0": Vector3(1, 1.5, 1), "torso": Vector3(0, -60, 0), "brazo_*": Vector3(0, 0, 80), "manija": Vector3(720, 0, 0)})], [2.8, {"torso": Vector3(10, 0, 0), "cabeza": Vector3(-14, 0, 0), "manija": Vector3(720, 0, 0)}], [3.49, {"manija": Vector3(720, 0, 0)}], [3.5 , {}]]]
		&"zancudo_feria": # levanta un zanco hasta el pecho y lo clava como una estaca; después barre con el bastón
			o["attack_a"] = [1.9 , [[0.0, {}], [0.28, Salon._am({"pata_d0": Vector3(70, 0, 0), "cana_d0": Vector3(-80, 0, 0), "cuerpo": Vector3(-8, 0, -6), "brazo_*": Vector3(0, 0, 40)})], [0.5, {"pata_d0": Vector3(26, 0, 0), "cana_d0": Vector3(0, 0, 0), "cuerpo": Vector3(12, 0, -4), "p:cuerpo": Vector3(0, -0.12, -0.1)}], [0.78, {"pata_d0": Vector3(14, 0, 0), "cuerpo": Vector3(6, -30, 0), "brazo_d": Vector3(40, 0, 60), "torso": Vector3(0, -40, 0)}], [1.0, {"cuerpo": Vector3(16, 20, 0), "brazo_d": Vector3(60, 0, -30), "torso": Vector3(14, 50, 0), "baston": Vector3(-30, 0, 0)}], [1.4, {"torso": Vector3(0, 10, 0), "cabeza": Vector3(10, 0, 0)}], [1.9 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.35, {"cuerpo": Vector3(-6, 0, 8), "galera": Vector3(-30, 0, 0), "brazo_i": Vector3(120, 0, 20)}], [0.7, {"cuerpo": Vector3(-10, 0, 0), "pata_i0": Vector3(60, 0, 0), "cana_i0": Vector3(-60, 0, 0), "brazo_i": Vector3(140, 0, 0)}], [1.0, {"cuerpo": Vector3(10, 0, 4), "pata_i0": Vector3(10, 0, 0), "brazo_i": Vector3(60, 0, 20), "torso": Vector3(16, 0, 0)}], [1.35, {"cuerpo": Vector3(-6, 0, -6), "pata_d0": Vector3(60, 0, 0), "cana_d0": Vector3(-60, 0, 0), "torso": Vector3(0, 20, 0)}], [1.65, {"cuerpo": Vector3(10, 0, -4), "pata_d0": Vector3(10, 0, 0), "torso": Vector3(14, 0, 0)}], [2.0, {"cuerpo": Vector3(-6, 0, 6), "pata_i0": Vector3(60, 0, 0), "cana_i0": Vector3(-60, 0, 0), "torso": Vector3(0, -20, 0)}], [2.3, {"cuerpo": Vector3(10, 0, 4), "pata_i0": Vector3(10, 0, 0), "torso": Vector3(16, 0, 0)}], [2.9, {"torso": Vector3(40, 0, 0), "brazo_i": Vector3(50, 0, 40), "cabeza": Vector3(-20, 0, 0)}], [3.7 , {}]]]
		&"pulpo_sillas": # arranca de golpe: las sillas se abren y pasan volando a la altura de la cara
			o["attack_a"] = [1.8 , [[0.0, {}], [0.28, {"techo": Vector3(0, -50, 0), "cuerpo": Vector3(0, 0, -4), "cadena_0": Vector3(10, 0, 0), "cadena_3": Vector3(10, 0, 0)}], [0.5, {"techo": Vector3(0, 60, 0), "cadena_0": Vector3(-60, 0, 0), "cadena_1": Vector3(-60, 0, 0), "cadena_2": Vector3(-60, 0, 0), "cadena_3": Vector3(-60, 0, 0), "cadena_4": Vector3(-60, 0, 0), "cadena_5": Vector3(-60, 0, 0)}], [0.8, {"techo": Vector3(0, 240, 0), "cadena_0": Vector3(-76, 0, 0), "cadena_1": Vector3(-76, 0, 0), "cadena_2": Vector3(-76, 0, 0), "cadena_3": Vector3(-76, 0, 0), "cadena_4": Vector3(-76, 0, 0), "cadena_5": Vector3(-76, 0, 0), "cuerpo": Vector3(0, 0, 4)}], [1.1, {"techo": Vector3(0, 420, 0), "cadena_0": Vector3(-70, 0, 0), "cadena_1": Vector3(-70, 0, 0), "cadena_2": Vector3(-70, 0, 0), "cadena_3": Vector3(-70, 0, 0), "cadena_4": Vector3(-70, 0, 0), "cadena_5": Vector3(-70, 0, 0)}], [1.45, {"techo": Vector3(0, 600, 0), "cadena_0": Vector3(-30, 0, 0), "cadena_1": Vector3(-30, 0, 0), "cadena_2": Vector3(-30, 0, 0), "cadena_3": Vector3(-30, 0, 0), "cadena_4": Vector3(-30, 0, 0), "cadena_5": Vector3(-30, 0, 0)}], [1.79, {"techo": Vector3(0, 720, 0)}], [1.8 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.4, {"techo": Vector3(0, 60, 0), "cuerpo": Vector3(0, 0, 4), "e:bolon": Vector3(1.4, 1.4, 1.4)}], [0.75, {"techo": Vector3(0, 180, 0), "cadena_0": Vector3(-30, 0, 0), "cadena_2": Vector3(-30, 0, 0), "cadena_4": Vector3(-30, 0, 0), "cuerpo": Vector3(0, 0, -4)}], [1.0, {"techo": Vector3(0, 320, 0), "cadena_0": Vector3(-60, 0, 0), "cadena_1": Vector3(-40, 0, 0), "cadena_2": Vector3(-60, 0, 0), "cadena_3": Vector3(-40, 0, 0), "cadena_4": Vector3(-60, 0, 0), "cadena_5": Vector3(-40, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0)}], [1.5, {"techo": Vector3(0, 680, 0), "cadena_0": Vector3(-84, 0, 0), "cadena_1": Vector3(-60, 0, 0), "cadena_2": Vector3(-84, 0, 0), "cadena_3": Vector3(-60, 0, 0), "cadena_4": Vector3(-84, 0, 0), "cadena_5": Vector3(-60, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0)}], [2.1, {"techo": Vector3(0, 1080, 0), "cadena_0": Vector3(-60, 0, 0), "cadena_1": Vector3(-84, 0, 0), "cadena_2": Vector3(-60, 0, 0), "cadena_3": Vector3(-84, 0, 0), "cadena_4": Vector3(-60, 0, 0), "cadena_5": Vector3(-84, 0, 0), "e:bolon": Vector3(1.6, 1.6, 1.6)}], [2.8, {"techo": Vector3(0, 1320, 0), "cadena_0": Vector3(-20, 0, 0), "cadena_3": Vector3(-20, 0, 0), "cuerpo": Vector3(0, 0, 5)}], [3.79, {"techo": Vector3(0, 1440, 0)}], [3.8 , {}]]]
		&"autito_chocador": # retrocede un metro, choca de frente y rebota torcido
			o["attack_a"] = [1.5 , [[0.0, {}], [0.3, {"p:cuerpo": Vector3(0, 0, 0.4), "cuerpo": Vector3(-6, 0, 0), "pertiga": Vector3(-14, 0, 0), "volante": Vector3(0, -60, 0)}], [0.5, {"p:cuerpo": Vector3(0, 0.05, -0.6), "cuerpo": Vector3(8, 0, 0), "pertiga": Vector3(24, 0, 0), "respaldo": Vector3(-14, 0, 0)}], [0.62, {"p:cuerpo": Vector3(0, 0.16, -0.2), "cuerpo": Vector3(-12, 24, 8), "pertiga": Vector3(-20, 0, 10)}], [0.84, {"p:cuerpo": Vector3(0.1, 0.0, -0.45), "cuerpo": Vector3(4, -30, -6), "pertiga": Vector3(16, 0, -10), "volante": Vector3(0, 90, 0)}], [1.1, {"p:cuerpo": Vector3(0, 0.06, 0), "cuerpo": Vector3(-4, -10, 3)}], [1.5 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.3, {"cuerpo": Vector3(0, -30, 0), "volante": Vector3(0, -120, 0), "e:chispa_0": Vector3(2, 2, 2)}], [0.7, {"cuerpo": Vector3(0, 40, 0), "volante": Vector3(0, 160, 0), "p:cuerpo": Vector3(0, 0, 0.4), "e:chispa_1": Vector3(2, 2, 2)}], [1.0, {"cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "pertiga": Vector3(30, 0, 0), "e:chispa_0": Vector3(2.4, 2.4, 2.4)}], [1.4, {"cuerpo": Vector3(-8, 130, 10), "p:cuerpo": Vector3(0, 0.14, 0), "pertiga": Vector3(-20, 0, 14)}], [1.8, {"cuerpo": Vector3(6, 130, -6), "p:cuerpo": Vector3(0, 0, 0), "pertiga": Vector3(24, 0, 0), "e:chispa_1": Vector3(2.4, 2.4, 2.4)}], [2.2, {"cuerpo": Vector3(-8, 250, 10), "p:cuerpo": Vector3(0, 0.14, 0), "pertiga": Vector3(-20, 0, -14)}], [2.7, {"cuerpo": Vector3(0, 360, 0), "pertiga": Vector3(8, 0, 0)}], [3.29, {"cuerpo": Vector3(0, 360, 0)}], [3.3 , {}]]]
		&"ruleta_tramposa": # hace girar la rueda y la rueda lo tira a él para adelante, de canto
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, {"rueda": Vector3(0, 0, 80), "brazo_d": Vector3(60, 0, -20), "cuerpo": Vector3(8, 30, 0)}], [0.5, Salon._am({"rueda": Vector3(0, 0, -120), "cuerpo": Vector3(-14, -80, 0), "p:cuerpo": Vector3(0, 0, -0.4), "brazo_*": Vector3(0, 0, 20)})], [0.72, {"rueda": Vector3(0, 0, -300), "cuerpo": Vector3(-20, -84, 8), "p:cuerpo": Vector3(0, 0, -0.55)}], [0.92, {"rueda": Vector3(0, 0, -480), "cuerpo": Vector3(-14, -80, -8), "p:cuerpo": Vector3(0, 0, -0.3), "lengueta": Vector3(0, 0, 40)}], [1.25, {"rueda": Vector3(0, 0, -650), "cuerpo": Vector3(6, -10, 0)}], [1.59, {"rueda": Vector3(0, 0, -720)}], [1.6 , {}]]]
			o["attack_b"] = [3.7 , [[0.0, {}], [0.3, {"brazo_d": Vector3(100, 0, -40), "rueda": Vector3(0, 0, 40), "lengueta": Vector3(0, 0, -20)}], [0.55, {"brazo_d": Vector3(20, 0, 10), "rueda": Vector3(0, 0, -160), "lengueta": Vector3(0, 0, 30)}], [0.8, {"rueda": Vector3(0, 0, -420), "lengueta": Vector3(0, 0, -20), "cuerpo": Vector3(0, 0, 5)}], [1.0, Salon._am({"rueda": Vector3(0, 0, -600), "lengueta": Vector3(0, 0, 30), "cuerpo": Vector3(0, 0, -5), "brazo_*": Vector3(0, 0, 40)})], [1.5, Salon._am({"rueda": Vector3(0, 0, -900), "lengueta": Vector3(0, 0, -20), "cuerpo": Vector3(0, 0, 5), "brazo_*": Vector3(0, 0, 50)})], [2.0, {"rueda": Vector3(0, 0, -1040), "lengueta": Vector3(0, 0, 26)}], [2.5, Salon._am({"rueda": Vector3(0, 0, -1080), "lengueta": Vector3(0, 0, 0), "brazo_*": Vector3(80, 0, 0), "cuerpo": Vector3(-8, 0, 0)})], [3.1, Salon._am({"rueda": Vector3(0, 0, -1080), "brazo_*": Vector3(20, 0, 40)})], [3.69, {"rueda": Vector3(0, 0, -1080)}], [3.7 , {}]]]
		&"cabezudo_bailon": # toma carrera con la cabeza y la deja caer; después pega con el cachete
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, Salon._am({"cabeza": Vector3(30, 0, 0), "cuerpo": Vector3(14, 0, 0), "brazo_*": Vector3(0, 0, 60)})], [0.5, Salon._am({"cabeza": Vector3(-34, 0, 0), "cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.05, -0.3), "brazo_*": Vector3(-30, 0, 20)})], [0.75, {"cabeza": Vector3(0, -20, 40), "cuerpo": Vector3(0, 0, 14), "p:cuerpo": Vector3(0, 0, -0.2)}], [0.95, {"cabeza": Vector3(-10, 20, -46), "cuerpo": Vector3(0, 0, -18), "p:cuerpo": Vector3(0, 0, -0.25), "brazo_i": Vector3(0, 0, 80)}], [1.3, {"cabeza": Vector3(10, 0, 14)}], [1.7 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.3, Salon._am({"cabeza": Vector3(0, 0, 30), "pata_d0": Vector3(40, 0, 20), "maraca_*": Vector3(60, 0, 0), "brazo_*": Vector3(0, 0, 60)})], [0.6, Salon._am({"cabeza": Vector3(0, 0, -30), "pata_i0": Vector3(40, 0, 20), "maraca_*": Vector3(-60, 0, 0), "brazo_*": Vector3(0, 0, 60)})], [0.8, Salon._am({"cabeza": Vector3(0, 0, 20), "cuerpo": Vector3(0, 90, 0), "maraca_*": Vector3(60, 0, 0)})], [1.0, Salon._am({"cabeza": Vector3(0, 0, -20), "cuerpo": Vector3(0, 180, 0), "p:cuerpo": Vector3(0, 0.2, 0), "brazo_*": Vector3(0, 0, 90)})], [1.4, Salon._am({"cabeza": Vector3(10, 0, 30), "cuerpo": Vector3(0, 270, 0), "maraca_*": Vector3(60, 0, 0), "brazo_*": Vector3(0, 0, 60)})], [1.8, Salon._am({"cabeza": Vector3(10, 0, -30), "cuerpo": Vector3(0, 360, 0), "p:cuerpo": Vector3(0, 0.2, 0), "maraca_*": Vector3(-60, 0, 0), "brazo_*": Vector3(0, 0, 90)})], [2.3, Salon._am({"cabeza": Vector3(-20, 0, 30), "cuerpo": Vector3(0, 450, 0), "maraca_*": Vector3(60, 0, 0)})], [2.8, {"cabeza": Vector3(-20, 0, -20), "cuerpo": Vector3(0, 540, 0), "p:cuerpo": Vector3(0, 0.16, 0)}], [3.2, {"cuerpo": Vector3(0, 680, 0)}], [3.59, {"cuerpo": Vector3(0, 720, 0)}], [3.6 , {}]]]
		&"pez_bolsita": # toma carrera adentro de la bolsa y pega contra el plástico: dos chapuzones
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, {"p:pez": Vector3(0, 0, 0.14), "p:cuerpo": Vector3(0, 0.15, 0.2), "cuerpo": Vector3(-16, 0, 0)}], [0.5, {"p:pez": Vector3(0, 0, -0.16), "p:cuerpo": Vector3(0, -0.7, -0.5), "cuerpo": Vector3(30, 0, 0), "e:cuerpo": Vector3(1.05, 0.86, 1.12)}], [0.68, {"p:pez": Vector3(0, 0, 0.12), "p:cuerpo": Vector3(0, -0.3, -0.2), "cuerpo": Vector3(-10, 0, 0), "e:cuerpo": Vector3(0.95, 1.1, 0.95)}], [0.86, Salon._am({"p:pez": Vector3(0, 0, -0.16), "p:cuerpo": Vector3(0, -0.7, -0.6), "cuerpo": Vector3(30, 0, 0), "e:cuerpo": Vector3(1.08, 0.84, 1.12), "e:gota_*": Vector3(1.8, 2.4, 1.8)})], [1.2, {"cuerpo": Vector3(-8, 0, 6), "e:cuerpo": Vector3(0.97, 1.05, 0.97)}], [1.6 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.35, {"pez": Vector3(0, 180, 0), "p:cuerpo": Vector3(0, 0.3, 0), "e:cuerpo": Vector3(1.05, 1.05, 1.05)}], [0.7, {"pez": Vector3(0, 540, 0), "cuerpo": Vector3(0, 0, 10), "p:cuerpo": Vector3(0, 0.4, 0), "e:cuerpo": Vector3(1.14, 1.05, 1.14)}], [1.0, Salon._am({"pez": Vector3(0, 720, 0), "cuerpo": Vector3(0, 0, -6), "p:cuerpo": Vector3(0, 0.3, 0), "e:gota_*": Vector3(2, 3.4, 2), "e:cuerpo": Vector3(0.92, 1.05, 0.92)})], [1.5, Salon._am({"pez": Vector3(0, 1080, 0), "cuerpo": Vector3(0, 60, 10), "e:gota_*": Vector3(2, 3.4, 2), "e:cuerpo": Vector3(0.88, 1, 0.88)})], [2.0, Salon._am({"pez": Vector3(0, 1440, 0), "cuerpo": Vector3(0, -60, -10), "e:gota_*": Vector3(2, 3.4, 2), "e:cuerpo": Vector3(0.84, 0.98, 0.84)})], [2.6, {"pez": Vector3(0, 1620, 0), "e:cuerpo": Vector3(0.9, 1, 0.9), "cuerpo": Vector3(0, 0, 6)}], [3.29, {"pez": Vector3(0, 1800, 0)}], [3.3 , {}]]]
		&"sapo_tejero": # escupe la lengua con la ficha pegada, y la trae de vuelta de un tirón
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, {"cabeza": Vector3(16, 0, 0), "quijada": Vector3(-10, 0, 0), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, -0.05, 0.1)}], [0.5, {"cabeza": Vector3(-10, 0, 0), "quijada": Vector3(30, 0, 0), "e:lengua": Vector3(1.2, 1.4, 8), "p:cuerpo": Vector3(0, 0, -0.1)}], [0.74, {"cabeza": Vector3(-10, 14, 0), "quijada": Vector3(30, 0, 0), "e:lengua": Vector3(1.2, 1.4, 8)}], [0.95, {"cabeza": Vector3(20, 0, 0), "quijada": Vector3(20, 0, 0), "e:lengua": Vector3(1, 1, 1), "p:cuerpo": Vector3(0, 0.05, 0.12), "cuerpo": Vector3(12, 0, 0)}], [1.25, {"quijada": Vector3(-10, 0, 0), "e:garganta": Vector3(1.2, 1.3, 1.2)}], [1.6 , {}]]]
			o["attack_b"] = [3.4 , [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.12, 0), "muslo_*": Vector3(20, 0, 0)})], [0.7, Salon._am({"cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0.9, 0), "pata_*0": Vector3(-30, 0, 0), "pata_*1": Vector3(-60, 0, 0), "quijada": Vector3(30, 0, 0)})], [1.0, {"cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, -0.12, 0), "quijada": Vector3(36, 0, 0), "e:garganta": Vector3(1.5, 1.6, 1.5)}], [1.35, {"cabeza": Vector3(20, 0, 0), "quijada": Vector3(40, 0, 0), "e:lengua": Vector3(1.4, 1.4, 2.4), "fichero_0": Vector3(-30, 0, 0)}], [1.75, {"cabeza": Vector3(20, 30, 0), "quijada": Vector3(20, 0, 0), "fichero_1": Vector3(-30, 0, 0)}], [2.1, {"cabeza": Vector3(20, -30, 0), "quijada": Vector3(40, 0, 0), "e:lengua": Vector3(1.4, 1.4, 2.4), "fichero_2": Vector3(-30, 0, 0)}], [2.7, {"cabeza": Vector3(0, 0, 0), "quijada": Vector3(-10, 0, 0)}], [3.4 , {}]]]
		&"gusano_loco": # frena de golpe y los vagones se le vienen encima: barre con la cola
			o["attack_a"] = [1.7 , [[0.0, {}], [0.28, {"cuerpo": Vector3(0, 30, 0), "vagon_0": Vector3(0, 30, 0), "vagon_1": Vector3(0, 30, 0), "vagon_2": Vector3(0, 30, 0), "vagon_3": Vector3(0, 20, 0)}], [0.5, {"cuerpo": Vector3(0, -20, 0), "vagon_0": Vector3(0, -10, 0), "vagon_1": Vector3(0, 20, 0), "vagon_2": Vector3(0, 30, 0), "vagon_3": Vector3(0, 30, 0), "p:cuerpo": Vector3(0, 0, -0.2)}], [0.72, {"cuerpo": Vector3(0, -50, 0), "vagon_0": Vector3(0, -40, 0), "vagon_1": Vector3(0, -30, 0), "vagon_2": Vector3(0, 0, 0), "vagon_3": Vector3(0, 20, 0)}], [0.96, {"cuerpo": Vector3(0, -60, 0), "vagon_0": Vector3(0, -46, 0), "vagon_1": Vector3(0, -44, 0), "vagon_2": Vector3(0, -40, 0), "vagon_3": Vector3(0, -30, 0), "cola_g": Vector3(0, 0, -50)}], [1.3, {"cuerpo": Vector3(0, -20, 0), "vagon_0": Vector3(0, -10, 0), "vagon_1": Vector3(0, -14, 0)}], [1.7 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.35, Salon._am({"cuerpo": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0), "vagon_0": Vector3(-20, 0, 0), "antena_*": Vector3(-20, 0, 0)})], [0.7, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.6, 0.1), "vagon_0": Vector3(-30, 0, 0), "vagon_1": Vector3(-10, 0, 0)}], [1.0, {"cuerpo": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2), "vagon_0": Vector3(24, 0, 0), "vagon_1": Vector3(-24, 0, 0)}], [1.4, {"cuerpo": Vector3(0, 30, 0), "vagon_0": Vector3(10, 30, 0), "vagon_1": Vector3(20, 20, 0), "vagon_2": Vector3(-20, 0, 0)}], [1.9, {"cuerpo": Vector3(0, -30, 0), "vagon_0": Vector3(0, -30, 0), "vagon_1": Vector3(10, -30, 0), "vagon_2": Vector3(20, -20, 0), "vagon_3": Vector3(-20, 0, 0)}], [2.4, {"cuerpo": Vector3(0, 30, 0), "vagon_0": Vector3(0, 30, 0), "vagon_1": Vector3(0, 30, 0), "vagon_2": Vector3(0, 30, 0), "vagon_3": Vector3(20, 20, 0)}], [3.0, Salon._am({"cuerpo": Vector3(0, 0, 0), "vagon_0": Vector3(0, -14, 0), "vagon_2": Vector3(0, -14, 0), "parpado_*": Vector3(30, 0, 0)})], [3.8 , {}]]]
		&"campanazo_forzudo": # levanta la maza con las dos manos y se la da a su propia base
			o["attack_a"] = [2.0 , [[0.0, {}], [0.3, Salon._am({"brazo_*": Vector3(150, 0, -10), "antebrazo_*": Vector3(30, 0, 0), "mango": Vector3(60, 0, 0), "cuerpo": Vector3(10, 0, 0)})], [0.5, Salon._am({"brazo_*": Vector3(30, 0, -20), "antebrazo_*": Vector3(-10, 0, 0), "mango": Vector3(-60, 0, 0), "cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, -0.06, -0.15)})], [0.7, Salon._am({"brazo_*": Vector3(30, 0, -20), "mango": Vector3(-60, 0, 0), "p:taco_r": Vector3(0, 1.05, 0), "cuerpo": Vector3(-12, 0, 0)})], [0.86, {"p:taco_r": Vector3(0, 1.1, 0), "campana": Vector3(0, 0, 30), "badajo": Vector3(0, 0, -50), "cuerpo": Vector3(0, 0, 4)}], [1.1, {"campana": Vector3(0, 0, -26), "badajo": Vector3(0, 0, 40), "cuerpo": Vector3(0, 0, -4), "p:taco_r": Vector3(0, 0.5, 0)}], [1.5, {"campana": Vector3(0, 0, 14)}], [2.0 , {}]]]
			o["attack_b"] = [3.9 , [[0.0, {}], [0.35, {"brazo_d": Vector3(130, 0, 0), "mango": Vector3(40, 0, 0), "cuerpo": Vector3(6, 0, 0)}], [0.7, Salon._am({"brazo_*": Vector3(160, 0, 0), "mango": Vector3(70, 0, 0), "cuerpo": Vector3(14, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0)})], [1.0, Salon._am({"brazo_*": Vector3(20, 0, -20), "mango": Vector3(-60, 0, 0), "cuerpo": Vector3(-18, 0, 0), "p:cuerpo": Vector3(0, -0.1, 0)})], [1.3, Salon._am({"p:taco_r": Vector3(0, 0.4, 0), "cuerpo": Vector3(-10, 0, 0), "brazo_*": Vector3(20, 0, 0)})], [1.7, {"p:taco_r": Vector3(0, 0.75, 0), "cuerpo": Vector3(0, 0, 3)}], [2.1, Salon._am({"p:taco_r": Vector3(0, 1.12, 0), "campana": Vector3(0, 0, 34), "badajo": Vector3(0, 0, -60), "e:campana": Vector3(1.2, 1.2, 1.2), "brazo_*": Vector3(0, 0, 90)})], [2.5, Salon._am({"campana": Vector3(0, 0, -30), "badajo": Vector3(0, 0, 50), "brazo_*": Vector3(0, 0, 100)})], [3.1, {"campana": Vector3(0, 0, 16), "p:taco_r": Vector3(0, 0.2, 0)}], [3.9 , {}]]]
		&"guirnalda_viva": # levanta la cabeza como una cobra, pica con las dos patitas y da corriente
			o["attack_a"] = [1.6 , [[0.0, {}], [0.28, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0.1), "cabeza": Vector3(-20, 0, 0), "cable_0": Vector3(-20, 0, 0)}], [0.5, {"cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.6), "cabeza": Vector3(14, 0, 0), "e:filamento": Vector3(1.8, 1.8, 1.8)}], [0.64, {"cuerpo": Vector3(-24, 0, 8), "p:cuerpo": Vector3(0, -0.1, -0.6), "e:cabeza": Vector3(1.25, 1.25, 1.25), "e:foco_0": Vector3(1.8, 1.8, 1.8)}], [0.78, {"cuerpo": Vector3(-24, 0, -8), "p:cuerpo": Vector3(0, -0.1, -0.6), "e:cabeza": Vector3(0.9, 0.9, 0.9), "e:foco_1": Vector3(1.8, 1.8, 1.8), "e:foco_2": Vector3(1.8, 1.8, 1.8)}], [0.95, {"cuerpo": Vector3(-10, 0, 4), "p:cuerpo": Vector3(0, 0, -0.2), "e:cabeza": Vector3(1.2, 1.2, 1.2), "e:foco_3": Vector3(1.8, 1.8, 1.8), "e:foco_4": Vector3(1.8, 1.8, 1.8)}], [1.25, {"cuerpo": Vector3(10, 0, 0)}], [1.6 , {}]]]
			o["attack_b"] = [3.6 , [[0.0, {}], [0.35, {"e:cabeza": Vector3(0.4, 0.4, 0.4), "cuerpo": Vector3(-10, 0, 0), "e:foco_0": Vector3(0.3, 0.3, 0.3), "e:foco_1": Vector3(0.3, 0.3, 0.3)}], [0.7, {"e:cabeza": Vector3(0.3, 0.3, 0.3), "cuerpo": Vector3(-10, 0, 0), "e:foco_2": Vector3(0.3, 0.3, 0.3), "e:foco_4": Vector3(0.3, 0.3, 0.3), "e:foco_6": Vector3(0.3, 0.3, 0.3)}], [1.0, {"cuerpo": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, 0.4, 0), "e:cabeza": Vector3(1.5, 1.5, 1.5), "e:foco_0": Vector3(1.9, 1.9, 1.9), "cabeza": Vector3(-30, 0, 0)}], [1.4, {"cuerpo": Vector3(36, 30, 0), "p:cuerpo": Vector3(0, 0.4, 0), "e:foco_2": Vector3(1.9, 1.9, 1.9), "e:foco_3": Vector3(1.9, 1.9, 1.9), "cabeza": Vector3(-30, 0, 0)}], [1.8, {"cuerpo": Vector3(36, -30, 0), "p:cuerpo": Vector3(0, 0.4, 0), "e:foco_5": Vector3(1.9, 1.9, 1.9), "e:foco_6": Vector3(1.9, 1.9, 1.9), "cabeza": Vector3(-30, 0, 0)}], [2.3, {"cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.3, 0), "e:foco_8": Vector3(1.9, 1.9, 1.9), "e:foco_9": Vector3(1.9, 1.9, 1.9), "e:cabeza": Vector3(1.3, 1.3, 1.3)}], [2.9, {"cuerpo": Vector3(6, 0, 0), "e:filamento": Vector3(1.6, 1.6, 1.6)}], [3.6 , {}]]]
		&"cartel_asomado": # se deja caer de cara y se vuelve a levantar haciéndose el distraído
			o["attack_a"] = [1.9 , [[0.0, {}], [0.28, Salon._am({"cuerpo": Vector3(12, 0, 0), "puntal_*": Vector3(20, 0, 0), "cabeza": Vector3(20, 0, 0), "otra": Vector3(20, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-74, 0, 0), "p:cuerpo": Vector3(0, -0.7, -0.5), "puntal_*": Vector3(-20, 0, 0)})], [0.85, {"cuerpo": Vector3(-76, 0, 0), "p:cuerpo": Vector3(0, -0.7, -0.5), "cabeza": Vector3(0, 0, 30), "otra": Vector3(0, 0, -30)}], [1.2, Salon._am({"cuerpo": Vector3(-40, 0, 6), "p:cuerpo": Vector3(0, -0.35, -0.3), "manito_*": Vector3(0, 0, 30)})], [1.55, {"cuerpo": Vector3(8, 0, 0)}], [1.9 , {}]]]
			o["attack_b"] = [3.5 , [[0.0, {}], [0.35, {"cuerpo": Vector3(0, 20, 0), "cabeza": Vector3(0, -20, 0), "otra": Vector3(0, -20, 0)}], [0.7, {"cuerpo": Vector3(0, 0, 0), "e:lente": Vector3(0.6, 0.6, 0.6), "flash": Vector3(10, 0, 0), "p:cabeza": Vector3(0, 0, 0.04), "p:otra": Vector3(0, 0, 0.04)}], [1.0, {"e:lente": Vector3(2.4, 2.4, 2.4), "flash": Vector3(-6, 0, 0), "cuerpo": Vector3(-6, 0, 0), "e:ojo_i": Vector3(1.6, 1.6, 1.6), "e:ojo_d": Vector3(1.6, 1.6, 1.6)}], [1.35, {"e:lente": Vector3(0.7, 0.7, 0.7), "cuerpo": Vector3(0, 40, 0)}], [1.7, {"e:lente": Vector3(2.4, 2.4, 2.4), "cuerpo": Vector3(-6, 40, 0)}], [2.05, {"e:lente": Vector3(0.7, 0.7, 0.7), "cuerpo": Vector3(0, -40, 0)}], [2.4, {"e:lente": Vector3(2.4, 2.4, 2.4), "cuerpo": Vector3(-6, -40, 0)}], [2.9, {"cuerpo": Vector3(0, 0, 4), "cabeza": Vector3(0, 0, -20), "otra": Vector3(0, 0, 20)}], [3.5 , {}]]]
		&"mono_platillero": # abre los brazos y aplaude con los platillos: uno, dos, y el tercero más fuerte
			o["attack_a"] = [1.4 , [[0.0, {}], [0.26, Salon._am({"brazo_*": Vector3(0, 0, 60), "cuerpo": Vector3(-8, 0, 0), "cabeza": Vector3(10, 0, 0)})], [0.5, Salon._am({"brazo_*": Vector3(20, 0, -26), "cuerpo": Vector3(8, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15)})], [0.6, Salon._am({"brazo_*": Vector3(0, 0, 40), "cuerpo": Vector3(0, 0, 0), "p:cuerpo": Vector3(0, 0, -0.15)})], [0.72, Salon._am({"brazo_*": Vector3(20, 0, -26), "cuerpo": Vector3(10, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.25)})], [0.82, Salon._am({"brazo_*": Vector3(0, 0, 64), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.1, -0.25)})], [0.96, Salon._am({"brazo_*": Vector3(26, 0, -28), "cuerpo": Vector3(16, 0, 0), "p:cuerpo": Vector3(0, 0, -0.4), "dentadura": Vector3(20, 0, 0)})], [1.15, Salon._am({"brazo_*": Vector3(0, 0, 30), "cuerpo": Vector3(0, 0, 6)})], [1.4 , {}]]]
			o["attack_b"] = [3.3 , [[0.0, {}], [0.3, Salon._am({"brazo_*": Vector3(80, 0, 40), "cuerpo": Vector3(-10, 0, 0)})], [0.6, Salon._am({"brazo_*": Vector3(100, 0, 60), "p:cuerpo": Vector3(0, 0.2, 0), "cabeza": Vector3(14, 0, 0), "llave": Vector3(0, 0, 200)})], [1.0, Salon._am({"brazo_*": Vector3(60, 0, -26), "p:cuerpo": Vector3(0, 0, 0), "cabeza": Vector3(-10, 0, 0), "dentadura": Vector3(24, 0, 0), "llave": Vector3(0, 0, 360)})], [1.2, Salon._am({"brazo_*": Vector3(60, 0, 40), "cuerpo": Vector3(0, 0, 6), "llave": Vector3(0, 0, 440)})], [1.4, Salon._am({"brazo_*": Vector3(60, 0, -26), "cuerpo": Vector3(0, 0, -6), "llave": Vector3(0, 0, 520)})], [1.6, Salon._am({"brazo_*": Vector3(60, 0, 40), "cuerpo": Vector3(0, 0, 6), "llave": Vector3(0, 0, 600)})], [1.8, Salon._am({"brazo_*": Vector3(60, 0, -26), "cuerpo": Vector3(0, 0, -6), "llave": Vector3(0, 0, 680)})], [2.3, Salon._am({"brazo_*": Vector3(0, 0, 70), "cuerpo": Vector3(-14, 0, 0), "cabeza": Vector3(20, 0, 0), "llave": Vector3(0, 0, 720)})], [2.9, {"cabeza": Vector3(0, 30, 0), "llave": Vector3(0, 0, 720)}], [3.29, {"llave": Vector3(0, 0, 720)}], [3.3 , {}]]]
		&"peluche_remendado": # se deja caer sentado y pega con los dos brazos, como quien pide upa
			o["attack_a"] = [2.0 , [[0.0, {}], [0.3, Salon._am({"cuerpo": Vector3(12, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0.1), "brazo_*": Vector3(150, 0, 0), "cabeza": Vector3(14, 0, 0)})], [0.5, Salon._am({"cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.38, -0.2), "pata_*0": Vector3(70, 0, 14), "brazo_*": Vector3(50, 0, -30)})], [0.85, Salon._am({"cuerpo": Vector3(-10, 0, 0), "p:cuerpo": Vector3(0, -0.38, -0.2), "pata_*0": Vector3(70, 0, 14), "brazo_*": Vector3(74, 0, -44), "cabeza": Vector3(-10, 0, 0)})], [1.1, Salon._am({"cuerpo": Vector3(-4, 0, 8), "p:cuerpo": Vector3(0, -0.38, -0.1), "pata_*0": Vector3(70, 0, 14), "brazo_*": Vector3(80, 0, -50)})], [1.6, Salon._am({"p:cuerpo": Vector3(0, -0.1, 0), "pata_*0": Vector3(20, 0, 0)})], [2.0 , {}]]]
			o["attack_b"] = [3.8 , [[0.0, {}], [0.35, Salon._am({"brazo_*": Vector3(0, 0, 70), "cabeza": Vector3(20, 0, 0), "cuerpo": Vector3(8, 0, 0)})], [0.7, Salon._am({"brazo_*": Vector3(20, 0, 100), "cabeza": Vector3(26, 0, 0), "p:cuerpo": Vector3(0, 0.12, 0), "pata_d0": Vector3(30, 0, 0)})], [1.0, Salon._am({"brazo_*": Vector3(80, 0, -50), "cuerpo": Vector3(-16, 0, 0), "p:cuerpo": Vector3(0, -0.1, -0.2), "cabeza": Vector3(-14, 0, 0), "e:relleno": Vector3(1.8, 1.8, 1.8)})], [1.5, Salon._am({"brazo_*": Vector3(80, 0, -54), "cuerpo": Vector3(-10, 20, 0), "e:cuerpo": Vector3(0.94, 1.04, 0.94)})], [2.0, Salon._am({"brazo_*": Vector3(80, 0, -54), "cuerpo": Vector3(-10, -20, 0), "e:cuerpo": Vector3(0.94, 1.04, 0.94), "e:relleno": Vector3(2.2, 2.2, 2.2)})], [2.5, Salon._am({"brazo_*": Vector3(0, 0, 60), "cuerpo": Vector3(10, 0, 0)})], [3.1, Salon._am({"cabeza": Vector3(-20, 0, 14), "brazo_*": Vector3(10, 0, 0)})], [3.8 , {}]]]
		&"premio_mayor": # cruza las dos cintas de un latigazo y cierra la tapa de un golpe
			o["attack_a"] = [2.2 , [[0.0, {}], [0.3, Salon._am({"brazo_*0": Vector3(-30, 0, 50), "brazo_*1": Vector3(-20, 0, 20), "tapa": Vector3(34, 0, 0), "cuerpo": Vector3(8, 0, 0)})], [0.5, Salon._am({"brazo_*0": Vector3(70, 0, -20), "brazo_*1": Vector3(20, 0, -40), "brazo_*2": Vector3(20, 0, -30), "cuerpo": Vector3(-8, 0, 0), "tapa": Vector3(20, 0, 0), "p:cuerpo": Vector3(0, 0, -0.2)})], [0.72, Salon._am({"brazo_*0": Vector3(60, 0, -50), "brazo_*1": Vector3(10, 0, -50), "brazo_*2": Vector3(0, 0, -30), "cuerpo": Vector3(-4, 0, 4), "tapa": Vector3(44, 0, 0)})], [1.0, Salon._am({"tapa": Vector3(-12, 0, 0), "cuerpo": Vector3(-14, 0, 0), "p:cuerpo": Vector3(0, -0.15, -0.35), "brazo_*0": Vector3(20, 0, 20)})], [1.3, {"tapa": Vector3(10, 0, 0), "cuerpo": Vector3(0, 0, -3)}], [1.7, {"tapa": Vector3(-4, 0, 0)}], [2.2 , {}]]]
			o["attack_b"] = [4.2 , [[0.0, {}], [0.4, Salon._am({"tapa": Vector3(20, 0, 0), "brazo_*0": Vector3(0, 0, 60), "cuerpo": Vector3(4, 0, 0), "e:adentro": Vector3(1.2, 2, 1.2)})], [0.75, Salon._am({"tapa": Vector3(70, 0, 0), "brazo_*0": Vector3(0, 0, 90), "brazo_*1": Vector3(0, 0, 20), "e:adentro": Vector3(1.4, 3, 1.4), "p:cuerpo": Vector3(0, -0.08, 0)})], [1.0, Salon._am({"tapa": Vector3(104, 0, 0), "brazo_*0": Vector3(0, 0, 100), "brazo_*1": Vector3(0, 0, 30), "e:adentro": Vector3(1.7, 5, 1.7), "cuerpo": Vector3(-6, 0, 0), "p:cuerpo": Vector3(0, 0.05, 0)})], [1.6, Salon._am({"tapa": Vector3(100, 0, 0), "e:adentro": Vector3(1.5, 4, 1.5), "cuerpo": Vector3(0, 30, 3), "brazo_*0": Vector3(0, 0, 90), "lazo_*": Vector3(0, 0, 30)})], [2.2, Salon._am({"tapa": Vector3(104, 0, 0), "e:adentro": Vector3(1.8, 6, 1.8), "cuerpo": Vector3(0, -30, -3), "brazo_*0": Vector3(0, 0, 100), "lazo_*": Vector3(0, 0, -20)})], [2.8, Salon._am({"tapa": Vector3(96, 0, 0), "e:adentro": Vector3(1.5, 4, 1.5), "cuerpo": Vector3(0, 0, 3), "brazo_*0": Vector3(40, 0, 40)})], [3.3, {"tapa": Vector3(-6, 0, 0), "cuerpo": Vector3(-8, 0, 0), "p:cuerpo": Vector3(0, -0.14, 0)}], [3.7, {"tapa": Vector3(6, 0, 0)}], [4.2 , {}]]]
	return _comunes(o, "cuerpo", cae, echa)

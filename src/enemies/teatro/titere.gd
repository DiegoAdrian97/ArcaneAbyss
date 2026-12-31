extends "res://src/enemies/calcinada/cuerpo_calcinada.gd"
## Cuerpos de las criaturas del Teatro de las Sombras (Ciudad de las Agujas): títeres, vestuario y utilería de una sala que
## cerró con la función empezada. Cada uno se mueve como lo que es: a hilo, a resorte, a rueda o a empujones.
## El armado, las mallas y las animaciones vienen de la Vidriera y de la Costra; acá están sus materiales, sus recetas y sus poses.

## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const PINTURAS := {
	"terciopelo": ["tela", "8e1b2c", 0.95, 2.0, 1.0, 0.0], "terciopelo_hondo": ["tela", "4d0f1c", 0.95, 2.0, 1.0, 0.0],
	"terciopelo_azul": ["tela", "24305e", 0.95, 2.0, 1.0, 0.0], "terciopelo_verde": ["tela", "2c5140", 0.95, 2.0, 1.0, 0.0],
	"seda": ["tela", "b892c8", 0.35, 1.4, 1.0, 0.0], "seda_clara": ["tela", "ead9ea", 0.35, 1.4, 1.0, 0.0],
	"seda_rosa": ["tela", "d98fa0", 0.4, 1.6, 1.0, 0.0], "encaje": ["tela", "f0e6d6", 0.95, 5.0, 0.72, 0.0],
	"luto": ["tela", "17131b", 0.95, 2.2, 1.0, 0.0], "velo": ["tela", "201a2a", 0.95, 5.0, 0.6, 0.0],
	"lino": ["tela", "d8c9a8", 0.95, 2.6, 1.0, 0.0], "guante": ["tela", "f2efe8", 0.8, 3.0, 1.0, 0.0],
	"rayado": ["tela", "33353f", 0.9, 4.0, 1.0, 0.0], "mostaza": ["tela", "c08a2e", 0.95, 2.2, 1.0, 0.0],
	"papel": ["revoque", "ece2c8", 0.92, 1.2, 1.0, 0.0], "papel_viejo": ["revoque", "c9b68c", 0.95, 1.6, 1.0, 0.0],
	"tinta": ["obsidiana", "13121c", 0.15, 1.6, 1.0, 0.1], "boleto": ["revoque", "d6a15a", 0.9, 1.4, 1.0, 0.0],
	"porcelana": ["marmol_aguja", "f3ece2", 0.15, 1.2, 1.0, 0.0], "colorete": ["cera", "c8433f", 0.5, 1.6, 1.0, 0.0],
	"maquillaje": ["revoque", "f6f3ee", 0.7, 1.2, 1.0, 0.0], "cera": ["cera", "efe2bd", 0.4, 1.6, 1.0, 0.0],
	"cobre": ["bronce", "b86a3c", 0.28, 1.8, 1.0, 0.95], "verdin": ["bronce", "5f9484", 0.7, 2.0, 1.0, 0.4],
	"laton": ["bronce", "d4ac50", 0.2, 1.8, 1.0, 0.95], "oro": ["oro", "e4b94a", 0.22, 1.6, 1.0, 1.0],
	"plata": ["hierro", "d5dae0", 0.12, 2.4, 1.0, 1.0], "hierro": ["hierro", "34363d", 0.5, 2.6, 1.0, 0.8],
	"acero": ["hierro", "a7aeb6", 0.22, 2.6, 1.0, 0.95], "alambre": ["hierro", "787c84", 0.35, 3.0, 1.0, 0.9],
	"ebano": ["madera_viga", "1e1512", 0.25, 2.2, 1.0, 0.0], "caoba": ["madera_tabla", "6a2f20", 0.3, 1.8, 1.0, 0.0],
	"arce": ["madera_tabla", "b5672c", 0.18, 1.6, 1.0, 0.0], "pino": ["madera_tabla", "ab8455", 0.8, 2.0, 1.0, 0.0],
	"tablon": ["madera_viga", "6d5238", 0.9, 1.6, 1.0, 0.0], "mimbre": ["paja", "b98f52", 0.9, 4.0, 1.0, 0.0],
	"mimbre_oscuro": ["paja", "7c5a30", 0.9, 4.0, 1.0, 0.0], "soga": ["paja", "bda271", 0.95, 5.0, 1.0, 0.0],
	"cerda": ["pelaje", "e4d8bd", 0.9, 4.0, 1.0, 0.0], "pelambre": ["pelaje", "6b4a30", 0.95, 3.0, 1.0, 0.0],
	"parche": ["piel_bicho", "dcc7a0", 0.6, 1.8, 1.0, 0.0], "cuero": ["cuero", "6f452c", 0.6, 2.4, 1.0, 0.0],
	"cuero_negro": ["cuero", "1e1a1b", 0.4, 2.4, 1.0, 0.0], "arena": ["tela", "8d7a5c", 0.95, 3.0, 1.0, 0.0],
	"hueso": ["hueso", "e2d9c4", 0.5, 2.2, 1.0, 0.0], "vidrio": ["cristal", "d8ecff", 0.04, 1.4, 0.42, 0.0],
	"hollin": ["ceniza", "2b272b", 1.0, 2.0, 1.0, 0.0], "humo": ["membrana", "5a5162", 0.95, 1.4, 0.55, 0.0],
	"humo_claro": ["membrana", "8c8298", 0.95, 1.4, 0.4, 0.0], "negrura": ["obsidiana", "0a0710", 0.6, 1.4, 1.0, 0.0],
	"negrura_fina": ["tela", "150c22", 0.95, 2.4, 0.82, 0.0], "hueco": ["roca", "08070b", 1.0, 1.0, 1.0, 0.0],
}
## clave -> [color, energía]
const LUCES := {"ojo": ["ffd98a", 4.0], "ojo_rojo": ["ff4c38", 3.8], "ojo_frio": ["b6d6ff", 4.0], "ojo_verde": ["7affc0", 3.8],
	"foco": ["ffe6b0", 5.0], "llama": ["ff9a3c", 4.6], "sombra": ["9a4cff", 3.0], "iris": ["58c8ff", 3.4], "corona": ["ffe9c4", 4.5]}
const POR_AIRE: Array[StringName] = [&"libreto_suelto", &"mascara_humo"]
const RASTREROS: Array[StringName] = [&"candileja_fugaz", &"escotilla_mimo", &"platea_dentada", &"timbal_parche", &"nudo_italiano"]

static var _utileria: Dictionary = {} ## especie -> Array de piezas


func _piezas() -> Array:
	if not _utileria.has(especie):
		var l: Array = []
		_tallar(especie, l)
		_utileria[especie] = l
	return _utileria[especie]

func _pintura(key: String) -> Material:
	return _material(key, LUCES, PINTURAS, "teatro_")

func _andares() -> Dictionary:
	return _pasear(especie)

func _golpes() -> Dictionary:
	return _atacar(especie)


# --- Piezas ---

static func _tallar(id: StringName, l: Array) -> void:
	_pz(l, "raiz", "", NULO)
	match id:
		&"aplauso_hueco": _aplauso(l)
		&"boletero_cobre": _boletero(l)
		&"candileja_fugaz": _candileja(l)
		&"clave_de_pico": _grulla(l)
		&"contrapeso_seda": _contrapesa(l)
		&"dama_abanico": _dama(l)
		&"escotilla_mimo": _escotilla(l)
		&"fagot_viudo": _fagot(l)
		&"farandula_doble": _farandula(l)
		&"libreto_suelto": _libreto(l)
		&"mascara_humo": _mascara(l)
		&"monoculo_iris": _monoculo(l)
		&"nudo_italiano": _nudo(l)
		&"percha_curva": _percha(l)
		&"platea_dentada": _platea(l)
		&"primera_sombra": _primera(l)
		&"sastre_mimbre": _sastre(l)
		&"telonero_roto": _telonero(l)
		&"timbal_parche": _timbal(l)
		&"tramoya_violin": _tramoya(l)

## La marca de los élite: un aro de luz que solo ellos muestran.
static func _aro(l: Array, padre: String, at: Vector3, r: float) -> void:
	_pz(l, "corona", padre, at, NULO, "toro", [r, r * 1.25], "corona", NULO, NULO, Vector3.ONE, ELITE)


## Un punto a `ang` grados alrededor de la pieza, a `r` del eje; quien gire lo mismo en Y queda mirando para afuera.
static func _giro(ang: float, r: float, alto: float) -> Vector3:
	return Vector3(-sin(deg_to_rad(ang)) * r, alto, -cos(deg_to_rad(ang)) * r)


## Dos guantes de gala que quedaron aplaudiendo: caminan con el índice y el mayor, y por el puño abierto se ve que no hay nadie.
static func _aplauso(l: Array) -> void:
	_q(l, "guante_*", "raiz", Vector3(0.42, 0.98, 0), Vector3(0, -38, 0), "capsula", [0.2, 0.52], "guante", NULO, NULO, Vector3(0.56, 1, 1))
	for k in 2:
		var dedo: String = ["indice", "mayor"][k]
		_tramo(l, dedo + "_*", "guante_*", Vector3(0, -0.19, -0.12 + 0.2 * k), Vector3(5 - 8 * k, 0, 0), 0.38, 0.078, 0.066, "guante")
		_tramo(l, "falange_%s_*" % dedo, dedo + "_*", Vector3(0, -0.37, 0), Vector3(-9 + 14 * k, 0, 0), 0.33, 0.066, 0.056, "guante")
		_q(l, "yema_%s_*" % dedo, "falange_%s_*" % dedo, Vector3(0, -0.33, 0), NULO, "esfera", [0.062], "guante")
	_tramo(l, "anular_*", "guante_*", Vector3(0, -0.12, 0.17), Vector3(-52, 0, 0), 0.22, 0.066, 0.05, "guante")
	_tramo(l, "menique_*", "guante_*", Vector3(0, -0.02, 0.18), Vector3(-92, 0, 0), 0.19, 0.056, 0.042, "guante")
	_tramo(l, "pulgar_*", "guante_*", Vector3(0, 0.05, -0.15), Vector3(104, 0, 0), 0.22, 0.07, 0.06, "guante")
	_tramo(l, "unia_*", "pulgar_*", Vector3(0, -0.21, 0), Vector3(38, 0, 0), 0.15, 0.06, 0.045, "guante")
	for k in 3:
		_q(l, "costura_*%d" % k, "guante_*", Vector3(0.108, 0.0, -0.1 + 0.1 * k), Vector3(0, 0, 0), "capsula", [0.012, 0.3 - 0.05 * absi(k - 1)], "tinta")
	_q(l, "puno_*", "guante_*", Vector3(0, 0.2, 0), NULO, "cono", [0.14, 0.24, 0.3, 18], "guante", Vector3(0, 0.15, 0))
	_q(l, "hueco_*", "puno_*", Vector3(0, 0.297, 0), NULO, "cono", [0.215, 0.215, 0.012, 18], "hueco")
	_q(l, "vuelta_*", "puno_*", Vector3(0, 0.29, 0), NULO, "toro", [0.205, 0.265], "terciopelo")
	_q(l, "boton_*", "puno_*", Vector3(0.17, 0.08, 0), NULO, "esfera", [0.035], "oro")
	# El cordón que los une, para que ninguno se vaya sin el otro, con el programa de la función.
	_q(l, "cordon", "raiz", Vector3(0, 1.44, 0), NULO, "cono", [0.017, 0.017, 0.46, 8], "oro", NULO, Vector3(0, 0, 90))
	_q(l, "programa", "cordon", Vector3(0, -0.01, 0), Vector3(4, 0, -5), "caja", [0.2, 0.3, 0.02], "papel", Vector3(0, -0.15, 0))
	_q(l, "titulo", "programa", Vector3(0, -0.07, -0.012), NULO, "caja", [0.14, 0.04, 0.008], "terciopelo")
	_q(l, "letras", "programa", Vector3(0, -0.18, -0.012), NULO, "caja", [0.13, 0.1, 0.006], "tinta")
	_aro(l, "cordon", Vector3(0, 0.4, 0), 0.2)


## La boletería que aprendió a caminar: cuerpo de caja registradora, ventanilla con reja por boca y una pinza de picar por mano.
static func _boletero(l: Array) -> void:
	_q(l, "caja", "raiz", Vector3(0, 0.62, 0), NULO, "cono", [0.34, 0.31, 0.82, 18], "cobre", Vector3(0, 0.41, 0))
	for k in 2:
		_q(l, "zuncho_%d" % k, "caja", Vector3(0, 0.05 + 0.72 * k, 0), NULO, "toro", [0.31 - 0.02 * k, 0.37 - 0.02 * k], "laton")
	_tramo(l, "muslo_*", "caja", Vector3(0.16, 0.04, 0), Vector3(4, 0, 4), 0.32, 0.08, 0.07, "verdin")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.31, 0), Vector3(-6, 0, -4), 0.28, 0.055, 0.05, "acero")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.28, -0.05), Vector3(2, 0, 0), "caja", [0.17, 0.1, 0.32], "cuero_negro", Vector3(0, -0.01, 0))
	_q(l, "ventanilla", "caja", Vector3(0, 0.44, -0.3), NULO, "caja", [0.38, 0.32, 0.08], "caoba")
	_q(l, "fondo", "ventanilla", Vector3(0, 0, -0.035), NULO, "caja", [0.3, 0.24, 0.02], "hueco")
	for k in 5:
		_q(l, "barrote_%d" % k, "ventanilla", Vector3(-0.12 + 0.06 * k, 0, -0.045), NULO, "cono", [0.01, 0.01, 0.26, 6], "laton")
	_q(l, "bandeja", "ventanilla", Vector3(0, -0.17, -0.09), Vector3(-6, 0, 0), "caja", [0.34, 0.03, 0.2], "laton")
	for k in 3:
		_q(l, "moneda_%d" % k, "bandeja", Vector3(-0.09 + 0.08 * k, 0.025, 0.02 * (k % 2)), Vector3(0, 0, 8 * k - 8), "cono", [0.035, 0.035, 0.024, 12], "oro")
	# El rollo de boletos a la espalda, que cuelga por el costado como una cola.
	_q(l, "rollo", "caja", Vector3(0, 0.5, 0.38), NULO, "cono", [0.18, 0.18, 0.22, 18], "boleto", NULO, Vector3(0, 0, 90))
	_q(l, "tira_0", "rollo", Vector3(0, -0.12, 0.13), Vector3(-10, 0, 0), "caja", [0.15, 0.3, 0.012], "boleto", Vector3(0, -0.15, 0))
	_q(l, "tira_1", "tira_0", Vector3(0, -0.3, 0), Vector3(-16, 0, 6), "caja", [0.15, 0.3, 0.012], "papel_viejo", Vector3(0, -0.15, 0))
	_tramo(l, "brazo_*", "caja", Vector3(0.33, 0.66, 0), Vector3(14, 0, 16), 0.3, 0.065, 0.055, "cobre")
	_q(l, "hombro_*", "caja", Vector3(0.33, 0.68, 0), NULO, "esfera", [0.1], "laton")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.3, 0), Vector3(56, 0, -10), 0.28, 0.05, 0.045, "acero")
	_q(l, "mano_i", "antebrazo_i", Vector3(0, -0.3, 0), NULO, "caja", [0.14, 0.1, 0.05], "guante")
	_q(l, "talon", "mano_i", Vector3(0, -0.06, -0.02), Vector3(20, 0, 0), "caja", [0.12, 0.16, 0.035], "terciopelo", Vector3(0, -0.04, 0))
	for k in 2:
		_q(l, "pinza_%d" % k, "antebrazo_d", Vector3(0, -0.27, 0), Vector3(-14 + 28 * k, 0, 0), "caja", [0.06, 0.26, 0.05], "acero", Vector3(0, -0.12, 0))
	_q(l, "cuello", "caja", Vector3(0, 0.82, 0), NULO, "cono", [0.12, 0.1, 0.1, 12], "acero", Vector3(0, 0.04, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.08, 0), NULO, "cono", [0.17, 0.15, 0.24, 16], "cobre", Vector3(0, 0.12, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.065, 0.15, -0.145), NULO, "esfera", [0.032], "ojo")
	_q(l, "ranura", "cabeza", Vector3(0, 0.05, -0.16), NULO, "caja", [0.14, 0.025, 0.03], "hueco")
	_q(l, "bigote_*", "cabeza", Vector3(0.05, 0.085, -0.17), Vector3(0, 0, -16), "capsula", [0.018, 0.13], "tinta", Vector3(0.03, 0, 0), Vector3(0, 0, 90))
	_q(l, "gorra", "cabeza", Vector3(0, 0.23, 0), Vector3(-4, 0, 0), "cono", [0.17, 0.19, 0.11, 16], "terciopelo", Vector3(0, 0.05, 0))
	_q(l, "visera", "gorra", Vector3(0, 0.01, -0.17), Vector3(-10, 0, 0), "caja", [0.24, 0.02, 0.14], "cuero_negro")
	_aro(l, "gorra", Vector3(0, 0.24, 0), 0.14)


## Una luz de borde de escenario que salió a buscar a quién alumbrar. Corre con dos zapatillas de baile que no hacen juego.
static func _candileja(l: Array) -> void:
	_q(l, "lata", "raiz", Vector3(0, 0.42, 0), NULO, "cono", [0.2, 0.26, 0.16, 14], "laton", Vector3(0, 0.08, 0))
	_q(l, "borde", "lata", Vector3(0, 0.16, 0), NULO, "toro", [0.23, 0.28], "cobre")
	_q(l, "aceite", "lata", Vector3(0, 0.155, 0), NULO, "cono", [0.235, 0.235, 0.012, 14], "cera")
	_q(l, "vela", "lata", Vector3(0, 0.15, -0.04), NULO, "cono", [0.07, 0.06, 0.2, 12], "cera", Vector3(0, 0.1, 0))
	_q(l, "chorreado", "vela", Vector3(0.05, 0.1, -0.03), NULO, "capsula", [0.022, 0.15], "cera")
	_q(l, "llama", "vela", Vector3(0, 0.2, 0), NULO, "cono", [0.055, 0.004, 0.2, 9], "llama", Vector3(0, 0.09, 0))
	_q(l, "corazon", "llama", Vector3(0, 0.03, 0), NULO, "esfera", [0.05], "foco")
	# La concha: siete gajos en abanico que hacen de pantalla y de cara.
	_q(l, "concha", "lata", Vector3(0, 0.12, 0.16), Vector3(-8, 0, 0), "cono", [0.07, 0.07, 0.36, 10], "cobre", NULO, Vector3(0, 0, 90))
	for k in 7:
		_q(l, "gajo_%d" % k, "concha", NULO, Vector3(0, 0, 66 - 22 * k), "prisma", [0.19, 0.5, 0.035], "laton" if k % 2 == 0 else "cobre", Vector3(0, 0.25, 0), Vector3(180, 0, 0))
		_q(l, "perla_%d" % k, "gajo_%d" % k, Vector3(0, 0.5, 0), NULO, "esfera", [0.05], "laton")
	_q(l, "ojo_*", "lata", Vector3(0.1, 0.08, -0.235), NULO, "esfera", [0.036], "ojo")
	_tramo(l, "muslo_*", "lata", Vector3(0.11, 0.01, 0), Vector3(12, 0, 6), 0.2, 0.03, 0.026, "alambre")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.2, 0), Vector3(-22, 0, -6), 0.18, 0.026, 0.024, "alambre")
	_q(l, "zapatilla_i", "pierna_i", Vector3(0, -0.18, -0.04), Vector3(10, 0, 0), "capsula", [0.055, 0.22], "seda_rosa", NULO, Vector3(90, 0, 0))
	_q(l, "zapatilla_d", "pierna_d", Vector3(0, -0.18, -0.04), Vector3(10, 0, 0), "capsula", [0.055, 0.22], "cuero_negro", NULO, Vector3(90, 0, 0))
	_q(l, "cinta", "pierna_i", Vector3(0, -0.12, 0), Vector3(0, 0, 14), "toro", [0.022, 0.045], "seda_rosa")
	_q(l, "lazo", "cinta", Vector3(0, 0, 0.04), Vector3(-30, 0, 0), "caja", [0.05, 0.16, 0.012], "seda_rosa", Vector3(0, -0.07, 0))
	_q(l, "cable", "lata", Vector3(0, 0.04, 0.2), Vector3(-50, 0, 0), "cono", [0.012, 0.018, 0.3, 7], "cuero_negro", Vector3(0, -0.15, 0))
	_q(l, "enchufe", "cable", Vector3(0, -0.3, 0), NULO, "caja", [0.06, 0.08, 0.05], "ebano")
	_aro(l, "concha", Vector3(0, 0.7, 0), 0.16)


## Una clave de sol con hambre: grulla de bronce parada en una sola pata de plata. Las alas son pentagramas y las plumas, corcheas.
static func _grulla(l: Array) -> void:
	_tramo(l, "pata", "raiz", Vector3(0, 0.92, 0), Vector3(4, 0, 0), 0.46, 0.034, 0.028, "plata")
	_q(l, "rodilla", "pata", Vector3(0, -0.46, 0), Vector3(-8, 0, 0), "esfera", [0.048], "plata")
	_tramo(l, "canilla", "rodilla", NULO, NULO, 0.43, 0.028, 0.024, "plata")
	for k in 4:
		_q(l, "garra_%d" % k, "canilla", Vector3(0, -0.43, 0), Vector3(4, 90 * k + 45, 0), "cono", [0.03, 0.006, 0.2, 7], "plata", Vector3(0, 0, -0.09), Vector3(-90, 0, 0))
	# La espiral: tres aros, uno adentro del otro, y el palo que los cruza.
	_q(l, "panza", "raiz", Vector3(0, 1.1, 0), Vector3(-6, 0, 0), "toro", [0.23, 0.31], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "vuelta", "panza", Vector3(0.05, -0.04, -0.01), NULO, "toro", [0.12, 0.19], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "centro", "panza", Vector3(0.05, -0.03, -0.01), NULO, "esfera", [0.125], "oro", NULO, NULO, Vector3(1, 1, 0.6))
	_q(l, "palo", "panza", Vector3(0, 0, 0), Vector3(0, 0, -4), "cono", [0.03, 0.026, 0.76, 9], "laton", Vector3(0, 0.06, 0))
	_q(l, "bola", "palo", Vector3(0, -0.33, 0), NULO, "esfera", [0.07], "laton")
	_q(l, "cuello", "palo", Vector3(0, 0.42, 0), Vector3(10, 0, 0), "cono", [0.045, 0.034, 0.34, 10], "laton", Vector3(0, 0.16, 0))
	_q(l, "ojal", "cuello", Vector3(0, 0.42, 0), NULO, "toro", [0.075, 0.13], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "cabeza", "cuello", Vector3(0, 0.46, -0.1), Vector3(-6, 0, 0), "esfera", [0.1], "oro", NULO, NULO, Vector3(0.8, 0.9, 1.2))
	_q(l, "pico", "cabeza", Vector3(0, 0, -0.1), NULO, "cono", [0.045, 0.004, 0.44, 8], "ebano", Vector3(0, 0, -0.2), Vector3(-90, 0, 0))
	_q(l, "quijada", "cabeza", Vector3(0, -0.035, -0.09), Vector3(-5, 0, 0), "cono", [0.03, 0.004, 0.34, 7], "ebano", Vector3(0, 0, -0.16), Vector3(-90, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.075, 0.03, -0.05), NULO, "esfera", [0.024], "ojo")
	for k in 3:
		_q(l, "copete_%d" % k, "cabeza", Vector3(0, 0.05, 0.05), Vector3(28 + 26 * k, 0, 0), "cono", [0.014, 0.004, 0.2, 6], "ebano", Vector3(0, 0.1, 0))
	_q(l, "ala_*", "panza", Vector3(0.2, 0.16, 0.05), Vector3(0, 0, -24), "cono", [0.02, 0.02, 0.36, 8], "laton", Vector3(0, -0.12, 0))
	for k in 5:
		_q(l, "linea_*%d" % k, "ala_*", Vector3(0.0, 0.03 - 0.065 * k, 0), Vector3(0, -34, 0), "cono", [0.008, 0.008, 0.62 - 0.06 * k, 6], "tinta", Vector3(0.3 - 0.03 * k, 0, 0), Vector3(0, 0, 90))
	for k in 3:
		_q(l, "corchea_*%d" % k, "linea_*%d" % (k + 1), Vector3(0.16 + 0.13 * k, 0, 0), Vector3(0, 0, 20), "esfera", [0.045], "ebano", NULO, NULO, Vector3(1.3, 0.9, 0.7))
	_q(l, "cola", "panza", Vector3(0, -0.12, 0.05), Vector3(-34, 0, 0), "caja", [0.16, 0.4, 0.014], "papel", Vector3(0, -0.12, 0.03))
	_aro(l, "cabeza", Vector3(0, 0.36, 0.02), 0.12)


## Una bolsa de arena forrada en seda, con la forma de la actriz que reemplazó. Duerme parada; el gancho y la roldana la llevan.
static func _contrapesa(l: Array) -> void:
	_q(l, "bolsa", "raiz", Vector3(0, 0.0, 0), NULO, "cono", [0.36, 0.42, 0.34, 20], "seda", Vector3(0, 0.17, 0))
	_q(l, "vientre", "bolsa", Vector3(0, 0.32, 0), NULO, "cono", [0.42, 0.25, 0.42, 20], "seda", Vector3(0, 0.2, 0))
	_q(l, "faja", "vientre", Vector3(0, 0.39, 0), NULO, "toro", [0.21, 0.29], "soga")
	_q(l, "busto", "vientre", Vector3(0, 0.4, 0), Vector3(-4, 0, 3), "cono", [0.24, 0.29, 0.34, 18], "seda_clara", Vector3(0, 0.16, 0), NULO, Vector3(1, 1, 0.8))
	for k in 6:
		_q(l, "pliegue_%d" % k, "bolsa", _giro(60.0 * k + 30.0, 0.375, 0.02), Vector3(-5, 60 * k + 30, 0), "capsula", [0.035, 0.36], "seda", Vector3(0, 0.17, 0))
	_q(l, "remiendo", "vientre", Vector3(0.12, 0.16, -0.33), Vector3(-22, -16, 8), "caja", [0.2, 0.16, 0.03], "arena")
	for k in 3:
		_q(l, "puntada_%d" % k, "remiendo", Vector3(-0.07 + 0.07 * k, 0.07, -0.016), Vector3(0, 0, 14), "capsula", [0.008, 0.06], "tinta")
	_q(l, "chorro", "bolsa", Vector3(-0.3, 0.12, -0.22), Vector3(14, 20, -8), "cono", [0.07, 0.02, 0.14, 8], "arena", Vector3(0, -0.04, -0.02))
	_tramo(l, "brazo_*", "busto", Vector3(0.24, 0.26, 0), Vector3(14, 0, 14), 0.32, 0.07, 0.055, "seda_clara")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.31, 0), Vector3(30, 0, -26), 0.28, 0.055, 0.045, "seda_clara")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.3, 0), NULO, "capsula", [0.045, 0.14], "porcelana")
	_q(l, "cuello", "busto", Vector3(0, 0.31, 0), Vector3(0, 0, 10), "cono", [0.08, 0.07, 0.14, 12], "porcelana", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, 0), Vector3(-6, 0, 14), "esfera", [0.17], "porcelana", Vector3(0, 0.12, 0), NULO, Vector3(0.88, 1.08, 0.92))
	_q(l, "parpado_*", "cabeza", Vector3(0.06, 0.13, -0.146), Vector3(0, 0, -8), "capsula", [0.012, 0.075], "tinta", NULO, Vector3(0, 0, 90))
	_q(l, "boca", "cabeza", Vector3(0, 0.04, -0.142), NULO, "esfera", [0.026], "colorete", NULO, NULO, Vector3(1.3, 0.7, 0.6))
	_q(l, "mejilla_*", "cabeza", Vector3(0.085, 0.075, -0.125), NULO, "esfera", [0.03], "seda_rosa", NULO, NULO, Vector3(1, 1, 0.5))
	_q(l, "rodete", "cabeza", Vector3(0, 0.25, 0.08), NULO, "esfera", [0.11], "ebano")
	_q(l, "melena", "cabeza", Vector3(0, 0.15, 0.03), NULO, "esfera", [0.175], "ebano", Vector3(0, 0.01, 0.01), NULO, Vector3(0.94, 1.0, 0.9))
	_q(l, "gancho", "cabeza", Vector3(0, 0.3, 0), Vector3(0, 0, -18), "toro", [0.045, 0.075], "hierro", Vector3(0, 0.02, 0), Vector3(90, 0, 0))
	_q(l, "cabo_0", "gancho", Vector3(0, 0.07, 0), NULO, "cono", [0.016, 0.016, 0.36, 7], "soga", Vector3(0, 0.18, 0))
	_q(l, "roldana", "cabo_0", Vector3(-0.1, 0.38, 0), NULO, "cono", [0.12, 0.12, 0.06, 16], "caoba", NULO, Vector3(90, 0, 0))
	_q(l, "eje_roldana", "roldana", NULO, NULO, "cono", [0.03, 0.03, 0.12, 8], "hierro", NULO, Vector3(90, 0, 0))
	_q(l, "cabo_1", "roldana", Vector3(-0.115, 0, 0), Vector3(0, 0, -4), "cono", [0.016, 0.016, 0.72, 7], "soga", Vector3(0, -0.36, 0))
	_q(l, "pesa", "cabo_1", Vector3(0, -0.72, 0), NULO, "cono", [0.11, 0.09, 0.2, 12], "hierro", Vector3(0, -0.08, 0))
	_aro(l, "roldana", Vector3(0, 0.3, 0), 0.15)

## Una dama de palco hecha de abanicos: la pollera se abre en varillas, el cuello es otro abanico, y detrás del que lleva en la mano hay otra cara.
static func _dama(l: Array) -> void:
	_q(l, "cintura", "raiz", Vector3(0, 1.02, 0), NULO, "cono", [0.17, 0.13, 0.16, 16], "terciopelo_verde", Vector3(0, 0.02, 0))
	_q(l, "mirinaque", "cintura", Vector3(0, -0.02, 0.03), NULO, "cono", [0.36, 0.13, 0.8, 18], "luto", Vector3(0, -0.4, 0))
	for k in 9:
		var orden := absi(k - 4)
		_q(l, "varilla_%d" % k, "cintura", Vector3(0, 0, -0.14 - 0.012 * (4 - orden)), Vector3(17 - 1.5 * orden, 0, 17.0 * (k - 4)), "prisma", [0.3, 0.94, 0.02], "seda_clara" if k % 2 == 0 else "terciopelo_verde", Vector3(0, -0.47, 0))
		if k % 2 == 0:
			_q(l, "canita_%d" % k, "varilla_%d" % k, Vector3(0, -0.45, -0.014), NULO, "caja", [0.022, 0.9, 0.014], "caoba")
	_q(l, "zapato_*", "raiz", Vector3(0.12, 0.045, -0.2), NULO, "capsula", [0.045, 0.2], "terciopelo", NULO, Vector3(90, 0, 0))
	_q(l, "tobillo_*", "zapato_*", Vector3(0, 0.02, 0.06), Vector3(-10, 0, 0), "cono", [0.032, 0.05, 0.36, 9], "guante", Vector3(0, 0.17, 0))
	_q(l, "torso", "cintura", Vector3(0, 0.1, 0), Vector3(-3, 0, 0), "cono", [0.13, 0.2, 0.34, 16], "terciopelo_verde", Vector3(0, 0.15, 0), NULO, Vector3(1.05, 1, 0.8))
	for k in 2:
		_q(l, "cordon_%d" % k, "torso", Vector3(0, 0.08 + 0.12 * k, -0.135 - 0.02 * k), Vector3(0, 0, 0), "cono", [0.009, 0.009, 0.12, 6], "oro", NULO, Vector3(0, 0, 90))
	# La gola: un abanico abierto detrás de la cabeza.
	for k in 5:
		_q(l, "gola_%d" % k, "torso", Vector3(0, 0.26, 0.12), Vector3(12, 0, 30.0 * (2 - k)), "prisma", [0.23, 0.42, 0.018], "encaje", Vector3(0, 0.21, 0), Vector3(180, 0, 0))
	_q(l, "cuello", "torso", Vector3(0, 0.31, -0.02), NULO, "cono", [0.06, 0.05, 0.14, 12], "maquillaje", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, -0.01), NULO, "esfera", [0.14], "maquillaje", Vector3(0, 0.1, 0), NULO, Vector3(0.85, 1.12, 0.9))
	_q(l, "ojo_*", "cabeza", Vector3(0.05, 0.12, -0.115), NULO, "esfera", [0.02], "ojo_verde", NULO, NULO, Vector3(1.4, 0.8, 0.7))
	_q(l, "boca", "cabeza", Vector3(0, 0.03, -0.114), NULO, "esfera", [0.02], "colorete", NULO, NULO, Vector3(1.1, 0.8, 0.7))
	_q(l, "peinado", "cabeza", Vector3(0, 0.17, 0.04), Vector3(-8, 0, 0), "cono", [0.13, 0.1, 0.24, 14], "ebano", Vector3(0, 0.08, 0))
	_q(l, "peineta", "peinado", Vector3(0, 0.18, 0.03), Vector3(-6, 0, 0), "prisma", [0.24, 0.18, 0.02], "oro", Vector3(0, 0.05, 0), Vector3(180, 0, 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.19, 0.25, 0), Vector3(16, 0, 20), 0.28, 0.055, 0.045, "terciopelo_verde")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.28, 0), Vector3(64, 0, -22), 0.27, 0.045, 0.036, "guante")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.29, 0), NULO, "esfera", [0.045], "guante")
	# El abanico de la mano derecha se abre desde un solo clavo, y tiene la otra cara pintada.
	_q(l, "clavo", "mano_d", Vector3(0, -0.03, -0.02), Vector3(-78, 0, 0), "esfera", [0.028], "oro")
	for k in 5:
		_q(l, "pliegue_%d" % k, "clavo", Vector3(0, 0, -0.008 * k), Vector3(0, 0, 21.0 * (2 - k)), "prisma", [0.15, 0.38, 0.01], "seda_rosa" if k % 2 == 0 else "seda_clara", Vector3(0, 0.19, 0), Vector3(180, 0, 0))
	_q(l, "otro_ojo_*", "clavo", Vector3(0.07, 0.24, -0.044), NULO, "esfera", [0.022], "ojo_rojo", NULO, NULO, Vector3(1.5, 0.7, 0.6))
	_q(l, "otra_boca", "clavo", Vector3(0, 0.14, -0.044), NULO, "capsula", [0.012, 0.09], "colorete", NULO, Vector3(0, 0, 90))
	_aro(l, "peinado", Vector3(0, 0.46, 0), 0.13)


## La trampa del escenario, con un mimo que se quedó a vivir adentro. Se arrastra con las manos y, cerrada, es un tablón más.
static func _escotilla(l: Array) -> void:
	_q(l, "marco", "raiz", Vector3(0, 0.1, 0.1), NULO, "caja", [0.96, 0.05, 0.96], "hueco", Vector3(0, -0.03, 0))
	for k in 4:
		_q(l, "larguero_%d" % k, "marco", _giro(90.0 * k, 0.52, 0.0), Vector3(0, 90 * k, 0), "caja", [1.16, 0.16, 0.12], "tablon")
		_q(l, "herraje_%d" % k, "marco", _giro(90.0 * k + 45.0, 0.735, 0.09), Vector3(0, 90 * k, 0), "caja", [0.16, 0.025, 0.16], "hierro")
	_q(l, "tapa", "marco", Vector3(0, 0.1, 0.46), Vector3(46, 0, 0), "caja", [0.98, 0.05, 0.06], "hierro")
	for k in 5:
		_q(l, "tabla_%d" % k, "tapa", Vector3(-0.392 + 0.196 * k, 0.0, -0.48), Vector3(0, 0, 1.5 * (k % 2)), "caja", [0.188, 0.055, 0.96], "tablon" if k % 2 == 0 else "pino")
	for k in 2:
		_q(l, "traviesa_%d" % k, "tapa", Vector3(0, -0.05, -0.24 - 0.48 * k), NULO, "caja", [0.9, 0.06, 0.09], "tablon")
	_q(l, "argolla", "tapa", Vector3(0, 0.03, -0.84), Vector3(20, 0, 0), "toro", [0.06, 0.09], "hierro", Vector3(0, 0.01, 0))
	# El mimo asoma del foso hasta el pecho.
	_q(l, "pecho", "marco", Vector3(0, -0.02, -0.08), Vector3(-14, 0, 0), "cono", [0.2, 0.17, 0.3, 14], "guante", Vector3(0, 0.14, 0), NULO, Vector3(1.1, 1, 0.8))
	for k in 3:
		_q(l, "raya_%d" % k, "pecho", Vector3(0, 0.07 + 0.08 * k, 0), NULO, "cono", [0.2 - 0.008 * k, 0.198 - 0.008 * k, 0.036, 14], "tinta", NULO, NULO, Vector3(1.1, 1, 0.8))
	_q(l, "cuello", "pecho", Vector3(0, 0.28, 0), NULO, "cono", [0.07, 0.06, 0.12, 10], "maquillaje", Vector3(0, 0.03, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.08, -0.02), Vector3(12, 0, 0), "esfera", [0.15], "maquillaje", Vector3(0, 0.1, 0), NULO, Vector3(0.9, 1.08, 0.92))
	_q(l, "ojo_*", "cabeza", Vector3(0.055, 0.13, -0.126), NULO, "esfera", [0.024], "ojo")
	_q(l, "lagrima_*", "cabeza", Vector3(0.055, 0.075, -0.13), NULO, "prisma", [0.022, 0.09, 0.02], "tinta", NULO, Vector3(180, 0, 0))
	_q(l, "boca", "cabeza", Vector3(0, 0.02, -0.112), NULO, "capsula", [0.014, 0.08], "colorete", NULO, Vector3(0, 0, 90))
	_q(l, "boina", "cabeza", Vector3(0.03, 0.22, 0.01), Vector3(0, 0, -16), "cono", [0.12, 0.17, 0.06, 16], "luto")
	_q(l, "rabito", "boina", Vector3(0, 0.03, 0), NULO, "capsula", [0.012, 0.06], "luto", Vector3(0, 0.02, 0))
	_tramo(l, "brazo_*", "pecho", Vector3(0.19, 0.2, -0.03), Vector3(98, 0, 30), 0.36, 0.06, 0.05, "rayado")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.35, 0), Vector3(-34, 0, -20), 0.26, 0.05, 0.042, "rayado")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.27, 0), Vector3(-50, 0, -4), "caja", [0.13, 0.08, 0.16], "guante", Vector3(0, -0.02, -0.03))
	for k in 3:
		_q(l, "dedo_*%d" % k, "mano_*", Vector3(-0.045 + 0.045 * k, -0.03, -0.1), Vector3(-8, 0, 0), "capsula", [0.02, 0.13], "guante", Vector3(0, 0, -0.04), Vector3(90, 0, 0))
	_aro(l, "cabeza", Vector3(0, 0.42, 0), 0.13)


## El fagot que perdió a su dúo: dos tubos de arce pegados, uno que canta y otro que calla, con el velo puesto al revés.
static func _fagot(l: Array) -> void:
	_q(l, "bota", "raiz", Vector3(0, 0.62, 0), Vector3(-6, 0, 0), "cono", [0.14, 0.17, 0.36, 16], "arce", Vector3(0, 0.18, 0))
	_q(l, "casquillo", "bota", NULO, NULO, "cono", [0.12, 0.15, 0.09, 16], "plata")
	_tramo(l, "muslo_*", "bota", Vector3(0.09, 0.02, 0), Vector3(12, 0, 6), 0.32, 0.055, 0.045, "luto")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.31, 0), Vector3(-10, 0, -6), 0.29, 0.045, 0.036, "luto")
	_q(l, "zapato_*", "pierna_*", Vector3(0, -0.28, -0.05), Vector3(4, 0, 0), "caja", [0.1, 0.07, 0.27], "cuero_negro")
	_q(l, "torso", "bota", Vector3(0.05, 0.34, 0), NULO, "cono", [0.1, 0.085, 0.66, 14], "arce", Vector3(0, 0.33, 0))
	_q(l, "tubo_mudo", "bota", Vector3(-0.09, 0.34, 0.03), NULO, "cono", [0.065, 0.055, 0.5, 12], "ebano", Vector3(0, 0.25, 0))
	_q(l, "grieta", "tubo_mudo", Vector3(-0.02, 0.4, -0.055), Vector3(0, 0, 12), "caja", [0.014, 0.18, 0.012], "hueco")
	for k in 3:
		_q(l, "virola_%d" % k, "torso", Vector3(0, 0.02 + 0.31 * k, 0), NULO, "cono", [0.108 - 0.007 * k, 0.108 - 0.007 * k, 0.045, 14], "plata")
	for k in 5:
		_q(l, "llave_%d" % k, "torso", Vector3(0.0, 0.1 + 0.11 * k, -0.095), Vector3(80, 0, 0), "cono", [0.032, 0.032, 0.025, 10], "plata")
	_q(l, "varilla", "torso", Vector3(0.07, 0.32, -0.075), NULO, "cono", [0.009, 0.009, 0.5, 6], "plata")
	_q(l, "pabellon", "torso", Vector3(0, 0.66, 0), Vector3(-5, 0, 0), "cono", [0.08, 0.12, 0.32, 16], "arce", Vector3(0, 0.15, 0))
	_q(l, "aro_marfil", "pabellon", Vector3(0, 0.31, 0), NULO, "toro", [0.095, 0.14], "hueso")
	_q(l, "garganta", "pabellon", Vector3(0, 0.312, 0), NULO, "cono", [0.1, 0.1, 0.01, 14], "hueco")
	# El tudel de plata sale en ese y termina en la caña doble: con eso habla y con eso pincha.
	_q(l, "tudel", "torso", Vector3(-0.02, 0.6, -0.07), Vector3(52, 0, 0), "cono", [0.02, 0.026, 0.3, 9], "plata", Vector3(0, 0.0, -0.13), Vector3(90, 0, 0))
	_q(l, "codo", "tudel", Vector3(0, 0, -0.27), Vector3(-72, 0, 0), "cono", [0.016, 0.021, 0.24, 9], "plata", Vector3(0, 0, -0.11), Vector3(90, 0, 0))
	_q(l, "lengua", "codo", Vector3(0, 0, -0.23), NULO, "prisma", [0.055, 0.15, 0.022], "mimbre", Vector3(0, 0, -0.06), Vector3(90, 0, 0))
	_q(l, "ojo_*", "pabellon", Vector3(0.06, 0.13, -0.092), NULO, "esfera", [0.024], "ojo_frio")
	_q(l, "velo", "pabellon", Vector3(0, 0.33, 0.02), Vector3(-10, 0, 0), "cono", [0.25, 0.13, 0.46, 14], "velo", Vector3(0, -0.2, 0.06))
	_q(l, "tocado", "pabellon", Vector3(0, 0.33, 0.02), NULO, "toro", [0.11, 0.17], "luto")
	_q(l, "rosa_seca", "tocado", Vector3(0.13, 0.03, -0.05), NULO, "esfera", [0.05], "terciopelo_hondo")
	_tramo(l, "brazo_*", "torso", Vector3(0.09, 0.52, 0), Vector3(18, 0, 24), 0.32, 0.042, 0.034, "luto")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.32, 0), Vector3(56, 0, -30), 0.3, 0.034, 0.028, "luto")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.32, 0), NULO, "capsula", [0.035, 0.13], "guante")
	_q(l, "panuelo", "mano_i", Vector3(0, -0.05, 0), Vector3(-60, 0, 0), "caja", [0.17, 0.2, 0.012], "encaje", Vector3(0, -0.1, 0))
	_q(l, "crespon", "bota", Vector3(-0.03, 0.4, 0), Vector3(0, 0, 6), "toro", [0.13, 0.17], "luto")
	_q(l, "cinta", "crespon", Vector3(-0.15, 0, 0.03), Vector3(-6, 0, -8), "caja", [0.05, 0.42, 0.012], "luto", Vector3(0, -0.2, 0))
	_aro(l, "tocado", Vector3(0, 0.24, 0), 0.13)


## Dos bailarines pegados por la espalda en una sola pollera: el claro ensaya tus pasos y el oscuro los hace antes que vos.
static func _farandula(l: Array) -> void:
	_q(l, "pollera", "raiz", Vector3(0, 0.88, 0), NULO, "cono", [0.44, 0.15, 0.34, 20], "terciopelo", Vector3(0, -0.12, 0))
	for k in 8:
		_q(l, "volado_%d" % k, "pollera", _giro(45.0 * k, 0.4, -0.27), Vector3(-10, 45 * k, 0), "caja", [0.34, 0.1, 0.02], "oro" if k % 2 == 0 else "seda_clara", Vector3(0, -0.02, 0))
	for k in 2:
		var tela: String = ["seda_clara", "negrura_fina"][k]
		var cara: String = ["porcelana", "negrura"][k]
		var frente := Vector3(0, 180 * k, 0)
		_tramo(l, "pata_*%d" % k, "pollera", Vector3(0.11, -0.12, -0.13 + 0.26 * k), Vector3(6 - 12 * k, 0, 4), 0.38, 0.055, 0.045, tela)
		_tramo(l, "tobillo_*%d" % k, "pata_*%d" % k, Vector3(0, -0.37, 0), Vector3(-6 + 12 * k, 0, -4), 0.33, 0.045, 0.034, tela)
		_q(l, "punta_*%d" % k, "tobillo_*%d" % k, Vector3(0, -0.32, 0), NULO, "cono", [0.02, 0.042, 0.1, 9], "terciopelo" if k == 0 else "negrura")
		_q(l, "torso_%d" % k, "pollera", Vector3(0, 0.04, -0.07 + 0.14 * k), frente, "cono", [0.12, 0.17, 0.42, 14], tela, Vector3(0, 0.2, 0), NULO, Vector3(1.05, 1, 0.62))
		_q(l, "cabeza_%d" % k, "torso_%d" % k, Vector3(0, 0.48, -0.03), NULO, "esfera", [0.13], cara, Vector3(0, 0.09, 0), NULO, Vector3(0.88, 1.1, 0.9))
		_q(l, "gola_%d" % k, "torso_%d" % k, Vector3(0, 0.41, -0.01), NULO, "cono", [0.17, 0.09, 0.07, 12], "encaje" if k == 0 else "velo", Vector3(0, 0.02, 0))
		_q(l, "ojo_*%d" % k, "cabeza_%d" % k, Vector3(0.045, 0.11, -0.108), NULO, "esfera", [0.021], "ojo" if k == 0 else "sombra")
		_q(l, "gorro_*%d" % k, "cabeza_%d" % k, Vector3(0.05, 0.18, 0), Vector3(0, 0, -38), "cono", [0.08, 0.012, 0.26, 10], ["mostaza", "negrura_fina"][k], Vector3(0, 0.12, 0))
		_q(l, "cascabel_*%d" % k, "gorro_*%d" % k, Vector3(0, 0.26, 0), NULO, "esfera", [0.03], "oro")
		_tramo(l, "brazo_*%d" % k, "torso_%d" % k, Vector3(0.16, 0.36, 0), Vector3(20, 0, 62), 0.3, 0.045, 0.036, tela)
		_tramo(l, "mano_*%d" % k, "brazo_*%d" % k, Vector3(0, -0.3, 0), Vector3(30, 0, 44), 0.26, 0.036, 0.024, tela)
	_aro(l, "cabeza_0", Vector3(0, 0.5, 0.1), 0.15)


## El libreto original, sin las páginas que se comió. Aletea con las tapas, lee con los anteojos del apuntador y corrige con la pluma.
static func _libreto(l: Array) -> void:
	_q(l, "lomo", "raiz", Vector3(0, 1.3, 0), Vector3(-24, 0, 0), "cono", [0.05, 0.05, 0.72, 10], "cuero")
	for k in 3:
		_q(l, "nervio_%d" % k, "lomo", Vector3(0, -0.24 + 0.24 * k, 0), NULO, "toro", [0.045, 0.066], "oro")
	_q(l, "tapa_*", "lomo", Vector3(0.03, 0, 0), Vector3(0, 24, 0), "caja", [0.52, 0.74, 0.028], "terciopelo_hondo", Vector3(0.26, 0, 0))
	_q(l, "canto_*", "tapa_*", Vector3(0.5, 0.35, 0), Vector3(0, 0, 45), "caja", [0.13, 0.06, 0.04], "laton", Vector3(-0.02, 0, 0))
	_q(l, "canto_bajo_*", "tapa_*", Vector3(0.5, -0.35, 0), Vector3(0, 0, -45), "caja", [0.13, 0.06, 0.04], "laton", Vector3(-0.02, 0, 0))
	for k in 3:
		_q(l, "hoja_*%d" % k, "lomo", Vector3(0.02, 0, -0.02 - 0.014 * k), Vector3(0, 14 - 16 * k, 0), "caja", [0.46 - 0.02 * k, 0.66, 0.012], "papel" if k != 1 else "papel_viejo", Vector3(0.24, 0, 0))
	for k in 5:
		_q(l, "renglon_*%d" % k, "hoja_*2", Vector3(0.22 - 0.02 * (k % 2), 0.0 - 0.06 * k + 0.02, -0.008), NULO, "caja", [0.3 - 0.05 * (k % 3), 0.018, 0.006], "tinta")
	_q(l, "roto", "hoja_d2", Vector3(0.4, -0.31, 0), Vector3(0, 0, 24), "prisma", [0.18, 0.14, 0.014], "papel_viejo", Vector3(0, -0.02, 0), Vector3(180, 0, 0))
	# La cara: los anteojos apoyados en la doble página, con dos letras que miran.
	_q(l, "puente", "lomo", Vector3(0, 0.2, -0.1), NULO, "capsula", [0.012, 0.13], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "aro_*", "puente", Vector3(0.12, 0, -0.01), Vector3(0, -8, 0), "toro", [0.07, 0.09], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "ojo_*", "aro_*", Vector3(0, 0, 0.0), NULO, "esfera", [0.036], "ojo")
	_q(l, "patilla_*", "aro_*", Vector3(0.08, 0, 0), Vector3(0, -14, 0), "cono", [0.007, 0.007, 0.16, 6], "laton", Vector3(0, 0, 0.07), Vector3(90, 0, 0))
	_q(l, "senalador", "lomo", Vector3(0, -0.35, -0.02), Vector3(20, 0, 0), "caja", [0.06, 0.34, 0.01], "terciopelo", Vector3(0, -0.16, 0))
	_q(l, "senalador_1", "senalador", Vector3(0, -0.33, 0), Vector3(14, 0, 6), "prisma", [0.06, 0.24, 0.01], "terciopelo", Vector3(0, -0.11, 0))
	_q(l, "pluma", "lomo", Vector3(0, 0.36, 0.02), Vector3(18, 0, -22), "cono", [0.012, 0.006, 0.42, 7], "hueso", Vector3(0, 0.18, 0))
	_q(l, "barba_*", "pluma", Vector3(0.0, 0.24, 0), Vector3(0, 20, 0), "prisma", [0.13, 0.28, 0.008], "cerda", Vector3(0.03, 0, 0))
	_aro(l, "lomo", Vector3(0, 0.62, 0), 0.15)

## La máscara que se quedó con la respiración del último que la usó. Atrás no hay cabeza: hay un actor entero, de humo.
static func _mascara(l: Array) -> void:
	_q(l, "cara", "raiz", Vector3(0, 1.55, -0.06), Vector3(-4, 0, 0), "esfera", [0.27], "porcelana", NULO, NULO, Vector3(0.86, 1.2, 0.34))
	_q(l, "frente", "cara", Vector3(0, 0.17, -0.05), NULO, "esfera", [0.17], "porcelana", NULO, NULO, Vector3(1.1, 0.7, 0.42))
	_q(l, "nariz", "cara", Vector3(0, -0.01, -0.085), Vector3(-14, 0, 0), "prisma", [0.075, 0.2, 0.09], "porcelana")
	_q(l, "cuenca_*", "cara", Vector3(0.095, 0.06, -0.075), Vector3(0, 0, -12), "esfera", [0.056], "hueco", NULO, NULO, Vector3(1.35, 0.75, 0.6))
	_q(l, "ojo_*", "cuenca_*", Vector3(0, 0, -0.03), NULO, "esfera", [0.02], "ojo")
	_q(l, "ceja_*", "cara", Vector3(0.1, 0.14, -0.1), Vector3(0, 0, 16), "capsula", [0.015, 0.14], "oro", NULO, Vector3(0, 0, 90))
	_q(l, "boca", "cara", Vector3(0, -0.15, -0.07), NULO, "esfera", [0.062], "hueco", NULO, NULO, Vector3(1.5, 0.9, 0.6))
	_q(l, "labio", "boca", Vector3(0, -0.045, -0.02), NULO, "capsula", [0.018, 0.15], "colorete", NULO, Vector3(0, 0, 90))
	_q(l, "lagrima", "cara", Vector3(0.1, -0.05, -0.088), NULO, "prisma", [0.03, 0.14, 0.02], "oro", NULO, Vector3(180, 0, 0))
	_q(l, "grieta", "cara", Vector3(-0.1, 0.16, -0.11), Vector3(0, 0, 24), "caja", [0.01, 0.2, 0.02], "hollin")
	_q(l, "orla", "cara", Vector3(0, 0.02, 0.05), NULO, "toro", [0.2, 0.26], "oro", NULO, Vector3(90, 0, 0), Vector3(1, 1, 1.32))
	for k in 5:
		_q(l, "rayo_%d" % k, "cara", Vector3(0, 0.06, 0.05), Vector3(0, 0, 26.0 * (2 - k)), "prisma", [0.09, 0.2, 0.025], "terciopelo" if k % 2 == 0 else "oro", Vector3(0, 0.36, 0))
	_q(l, "liston_*", "cara", Vector3(0.21, 0.0, 0.04), Vector3(-34, 0, 12), "caja", [0.05, 0.5, 0.01], "terciopelo", Vector3(0, -0.24, 0))
	# El actor de humo: nuca, pecho, faldones que se deshacen y dos mangas sin manos.
	_q(l, "nuca", "cara", Vector3(0, 0.0, 0.16), NULO, "esfera", [0.2], "humo", NULO, NULO, Vector3(0.95, 1.15, 1))
	_q(l, "pecho", "raiz", Vector3(0, 1.28, 0.12), Vector3(6, 0, 0), "cono", [0.2, 0.12, 0.34, 14], "humo", Vector3(0, -0.12, 0), NULO, Vector3(1.2, 1, 0.8))
	_q(l, "faldon_0", "pecho", Vector3(0, -0.26, 0.01), Vector3(8, 0, 0), "cono", [0.17, 0.21, 0.3, 12], "humo", Vector3(0, -0.13, 0))
	_q(l, "faldon_1", "faldon_0", Vector3(0, -0.25, 0.01), Vector3(12, 0, 0), "cono", [0.11, 0.17, 0.28, 11], "humo_claro", Vector3(0, -0.12, 0))
	_q(l, "faldon_2", "faldon_1", Vector3(0, -0.23, 0.01), Vector3(16, 0, 0), "cono", [0.03, 0.11, 0.28, 10], "humo_claro", Vector3(0, -0.12, 0))
	_tramo(l, "manga_*", "pecho", Vector3(0.2, 0.0, 0), Vector3(28, 0, 26), 0.36, 0.08, 0.1, "humo")
	_tramo(l, "puno_*", "manga_*", Vector3(0, -0.34, 0), Vector3(40, 0, -16), 0.26, 0.1, 0.14, "humo_claro")
	_q(l, "voluta_*", "puno_*", Vector3(0, -0.26, 0), NULO, "esfera", [0.09], "humo_claro")
	_q(l, "corazon", "pecho", Vector3(0, -0.1, 0), NULO, "esfera", [0.06], "llama")
	_aro(l, "cara", Vector3(0, 0.58, 0.04), 0.15)


## Los prismáticos de un palco que quedaron mirando solos. El ojo grande es un diafragma: cuando se cierra, lo que mira se prende.
static func _monoculo(l: Array) -> void:
	_q(l, "nudo", "raiz", Vector3(0, 0.95, 0), NULO, "esfera", [0.1], "laton")
	for k in 3:
		_q(l, "zanco_%d" % k, "nudo", NULO, Vector3(0, 120 * k + 60, 0), "", [], "")
		_q(l, "tubo_%d" % k, "zanco_%d" % k, Vector3(0, -0.03, -0.05), Vector3(24, 0, 0), "cono", [0.026, 0.034, 0.56, 9], "ebano", Vector3(0, -0.27, 0))
		_q(l, "vara_%d" % k, "tubo_%d" % k, Vector3(0, -0.52, 0), NULO, "cono", [0.017, 0.022, 0.42, 8], "laton", Vector3(0, -0.19, 0))
		_q(l, "regaton_%d" % k, "vara_%d" % k, Vector3(0, -0.4, 0), NULO, "cono", [0.012, 0.034, 0.07, 9], "hierro", Vector3(0, -0.01, 0))
	_q(l, "cuello", "nudo", Vector3(0, 0.07, 0), NULO, "cono", [0.045, 0.04, 0.22, 10], "laton", Vector3(0, 0.09, 0))
	_q(l, "cuerpo", "cuello", Vector3(0, 0.36, 0.04), Vector3(4, 0, 0), "cono", [0.2, 0.17, 0.42, 20], "ebano", NULO, Vector3(90, 0, 0))
	_q(l, "funda", "cuerpo", Vector3(0, 0, 0.02), NULO, "cono", [0.195, 0.185, 0.18, 20], "terciopelo_azul", NULO, Vector3(90, 0, 0))
	_q(l, "bocel", "cuerpo", Vector3(0, 0, -0.22), NULO, "toro", [0.18, 0.24], "laton", NULO, Vector3(90, 0, 0))
	_q(l, "lente", "cuerpo", Vector3(0, 0, -0.2), NULO, "esfera", [0.18], "vidrio", NULO, NULO, Vector3(1, 1, 0.35))
	_q(l, "iris", "cuerpo", Vector3(0, 0, -0.225), NULO, "cono", [0.115, 0.115, 0.02, 20], "iris", NULO, Vector3(90, 0, 0))
	_q(l, "pupila", "iris", Vector3(0, 0, -0.012), NULO, "cono", [0.05, 0.05, 0.02, 14], "hueco", NULO, Vector3(90, 0, 0))
	for k in 6:
		_q(l, "hoja_%d" % k, "cuerpo", Vector3(0, 0, -0.245), Vector3(0, 0, 60 * k), "prisma", [0.14, 0.12, 0.012], "laton" if k % 2 == 0 else "cobre", Vector3(0.02, 0.135, 0), Vector3(180, 0, 0))
	# El otro tubo quedó tuerto, con la tapa puesta.
	_q(l, "ocular", "cuerpo", Vector3(0.27, 0.02, 0.02), NULO, "cono", [0.085, 0.075, 0.3, 14], "ebano", NULO, Vector3(90, 0, 0))
	_q(l, "tapon", "ocular", Vector3(0, 0, -0.16), NULO, "cono", [0.09, 0.09, 0.04, 14], "cuero_negro", NULO, Vector3(90, 0, 0))
	_q(l, "puente", "cuerpo", Vector3(0.19, 0.02, 0.02), NULO, "caja", [0.12, 0.05, 0.08], "laton")
	_q(l, "rueda", "puente", Vector3(0, 0.05, 0), NULO, "cono", [0.05, 0.05, 0.06, 14], "laton")
	_q(l, "parpado", "cuerpo", Vector3(0, 0.17, -0.2), Vector3(-14, 0, 0), "caja", [0.4, 0.025, 0.2], "cuero_negro", Vector3(0, 0.02, -0.08))
	_q(l, "mango", "cuerpo", Vector3(-0.17, -0.05, 0.02), Vector3(10, 0, 32), "cono", [0.02, 0.026, 0.42, 9], "hueso", Vector3(0, -0.2, 0))
	_q(l, "borla", "mango", Vector3(0, -0.42, 0), NULO, "cono", [0.05, 0.02, 0.14, 10], "oro", Vector3(0, -0.05, 0))
	_q(l, "cadenita", "ocular", Vector3(0.05, -0.07, 0.06), Vector3(-6, 0, 8), "cono", [0.009, 0.009, 0.4, 6], "oro", Vector3(0, -0.19, 0))
	_q(l, "programa", "cadenita", Vector3(0, -0.38, 0), NULO, "caja", [0.13, 0.18, 0.012], "papel", Vector3(0, -0.08, 0))
	_aro(l, "cuerpo", Vector3(0, 0.44, 0), 0.15)


## Un nudo que aprendió a atar solo: tres lazadas gordas y cuatro cabos deshilachados que usa de patas.
static func _nudo(l: Array) -> void:
	_q(l, "bola", "raiz", Vector3(0, 0.66, 0), NULO, "toro", [0.12, 0.34], "soga", NULO, Vector3(78, 0, 0))
	_q(l, "vuelta_0", "bola", NULO, Vector3(0, 0, 60), "toro", [0.13, 0.33], "soga", NULO, Vector3(20, 0, 0))
	_q(l, "vuelta_1", "bola", NULO, Vector3(0, 0, -60), "toro", [0.13, 0.33], "mimbre", NULO, Vector3(20, 0, 0))
	_q(l, "ahorque", "bola", Vector3(0, 0, 0), NULO, "esfera", [0.2], "soga")
	_q(l, "ojo_*", "bola", Vector3(0.09, 0.05, -0.215), NULO, "esfera", [0.04], "ojo")
	_q(l, "parpado_*", "ojo_*", Vector3(0, 0.03, -0.004), Vector3(0, 0, -14), "capsula", [0.022, 0.12], "soga", NULO, Vector3(0, 0, 90))
	_q(l, "mordaza", "bola", Vector3(0, -0.1, -0.2), NULO, "capsula", [0.03, 0.26], "terciopelo", NULO, Vector3(0, 0, 90))
	# Las orejas del moño, que se aprietan cuando escucha.
	_q(l, "oreja_*", "bola", Vector3(0.2, 0.2, 0.04), Vector3(0, 14, -42), "toro", [0.1, 0.17], "soga", Vector3(0, 0.12, 0), Vector3(90, 0, 0), Vector3(1, 1, 1.25))
	for k in 2:
		_tramo(l, "pata_*%d" % k, "bola", Vector3(0.2, -0.1, -0.14 + 0.28 * k), Vector3(14 - 28 * k, 0, 48), 0.36, 0.068, 0.058, "soga")
		_tramo(l, "cabo_*%d" % k, "pata_*%d" % k, Vector3(0, -0.35, 0), Vector3(-10 + 20 * k, 0, -40), 0.24, 0.058, 0.05, "soga")
		_q(l, "forro_*%d" % k, "cabo_*%d" % k, Vector3(0, -0.2, 0), NULO, "cono", [0.058, 0.058, 0.05, 10], "terciopelo" if k == 0 else "cuero")
		_q(l, "fleco_*%d" % k, "cabo_*%d" % k, Vector3(0, -0.24, 0), NULO, "cono", [0.1, 0.048, 0.1, 9], "mimbre", Vector3(0, -0.03, 0))
	for k in 3:
		_q(l, "cola_%d" % k, "bola" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.12, 0.26) if k == 0 else Vector3(0, 0, 0.27), Vector3(24 - 20 * k, 0, 0), "cono", [0.052 - 0.007 * k, 0.046 - 0.007 * k, 0.3, 9], "soga", Vector3(0, 0, 0.13), Vector3(90, 0, 0))
	_q(l, "lazo", "cola_2", Vector3(0, 0, 0.27), Vector3(0, 0, 0), "toro", [0.1, 0.15], "soga", Vector3(0, 0, 0.1))
	_q(l, "etiqueta", "bola", Vector3(-0.22, -0.1, -0.18), Vector3(0, 30, 10), "caja", [0.13, 0.18, 0.012], "papel_viejo", Vector3(0, -0.09, -0.02))
	_aro(l, "bola", Vector3(0, 0.62, 0), 0.15)


## El perchero del camarín que ya nadie visita: ganchos por dedos, una percha por hombros y el sobretodo sin dueño encima.
static func _percha(l: Array) -> void:
	_q(l, "pie", "raiz", Vector3(0, 0.34, 0), NULO, "esfera", [0.08], "caoba")
	for k in 4:
		_q(l, "pata_%s%d" % ["i" if k % 2 == 0 else "d", floori(k / 2.0)], "pie", Vector3(0, 0, 0), Vector3(0, float([40, -40, 140, -140][k]), 0), "", [], "")
		_q(l, "curva_%d" % k, "pata_%s%d" % ["i" if k % 2 == 0 else "d", floori(k / 2.0)], NULO, Vector3(52, 0, 0), "cono", [0.032, 0.042, 0.4, 9], "caoba", Vector3(0, -0.19, 0))
		_q(l, "taco_%d" % k, "curva_%d" % k, Vector3(0, -0.4, 0), Vector3(-52, 0, 0), "cono", [0.055, 0.04, 0.12, 10], "laton", Vector3(0, -0.03, 0))
	_q(l, "palo", "pie", Vector3(0, 0.05, 0), Vector3(2, 0, 0), "cono", [0.042, 0.034, 1.12, 12], "caoba", Vector3(0, 0.54, 0))
	for k in 3:
		_q(l, "anillo_%d" % k, "palo", Vector3(0, 0.1 + 0.42 * k, 0), NULO, "toro", [0.032, 0.062], "laton")
	_q(l, "hombros", "palo", Vector3(0, 1.0, 0), NULO, "cono", [0.032, 0.032, 0.3, 9], "arce", NULO, Vector3(0, 0, 90))
	_q(l, "ala_*", "hombros", Vector3(0.13, 0, 0), Vector3(0, 0, -20), "cono", [0.034, 0.026, 0.3, 9], "arce", Vector3(0.13, 0, 0), Vector3(0, 0, 90))
	_q(l, "abrigo", "hombros", Vector3(0, 0.02, 0.01), NULO, "cono", [0.3, 0.2, 0.86, 16], "rayado", Vector3(0, -0.4, 0.01), NULO, Vector3(1.15, 1, 0.62))
	_q(l, "forro", "abrigo", Vector3(0, -0.4, -0.13), Vector3(3, 0, 0), "prisma", [0.2, 0.74, 0.1], "terciopelo_hondo")
	_q(l, "solapa_*", "abrigo", Vector3(0.085, -0.1, -0.135), Vector3(6, 0, 16), "caja", [0.1, 0.32, 0.03], "luto")
	for k in 3:
		_q(l, "boton_%d" % k, "abrigo", Vector3(0.12, -0.36 - 0.13 * k, -0.17 - 0.007 * k), NULO, "esfera", [0.024], "laton")
	_tramo(l, "manga_*", "ala_*", Vector3(0.23, 0, 0), Vector3(12, 0, 24), 0.4, 0.085, 0.075, "rayado")
	_tramo(l, "puno_*", "manga_*", Vector3(0, -0.38, 0), Vector3(34, 0, -8), 0.32, 0.076, 0.082, "rayado")
	_q(l, "gancho_*", "puno_*", Vector3(0, -0.3, 0), NULO, "cono", [0.014, 0.018, 0.2, 7], "acero", Vector3(0, -0.08, 0))
	_q(l, "garfio_*", "gancho_*", Vector3(0, -0.23, -0.05), NULO, "toro", [0.045, 0.072], "acero", NULO, Vector3(0, 0, 90))
	# Por cabeza, el gancho grande de la percha, con dos bolas de latón que miran.
	_q(l, "cuello", "palo", Vector3(0, 1.08, 0), NULO, "cono", [0.026, 0.02, 0.24, 9], "acero", Vector3(0, 0.1, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.32, -0.02), NULO, "toro", [0.1, 0.145], "acero", NULO, Vector3(0, 0, 90))
	_q(l, "punta", "cabeza", Vector3(0, -0.04, -0.13), Vector3(20, 0, 0), "cono", [0.022, 0.006, 0.15, 8], "acero", Vector3(0, -0.04, 0), Vector3(180, 0, 0))
	_q(l, "ojo_*", "cabeza", Vector3(0.035, 0.06, -0.1), NULO, "esfera", [0.034], "ojo_rojo")
	_q(l, "galera", "cabeza", Vector3(0, 0.12, 0.02), Vector3(-10, 0, 12), "cono", [0.2, 0.2, 0.025, 16], "luto", Vector3(0, 0.02, 0))
	_q(l, "copa", "galera", Vector3(0, 0.03, 0), NULO, "cono", [0.115, 0.13, 0.2, 16], "luto", Vector3(0, 0.09, 0))
	_q(l, "cinta", "copa", Vector3(0, 0.03, 0), NULO, "cono", [0.121, 0.122, 0.04, 16], "terciopelo")
	_aro(l, "copa", Vector3(0, 0.36, 0), 0.14)


## Tres butacas de la primera fila unidas por los brazos. El asiento es la mandíbula de abajo y el respaldo la de arriba.
static func _platea(l: Array) -> void:
	_q(l, "tirante", "raiz", Vector3(0, 0.3, 0.08), NULO, "caja", [1.56, 0.08, 0.12], "hierro")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "tirante", Vector3(0.62, 0.02, -0.12 + 0.26 * k), Vector3(8 - 16 * k, 0, 6), 0.26, 0.045, 0.034, "hierro")
		_q(l, "garra_*%d" % k, "pata_*%d" % k, Vector3(0, -0.27, -0.02), Vector3(-8 + 16 * k, 0, -6), "esfera", [0.062], "laton", NULO, NULO, Vector3(1, 0.7, 1.3))
	for k in 3:
		var x := -0.5 + 0.5 * k
		_q(l, "respaldo_%d" % k, "tirante", Vector3(x, 0.1, 0.14), Vector3(8, 0, 0), "caja", [0.44, 0.7, 0.11], "terciopelo", Vector3(0, 0.36, 0))
		_q(l, "copete_%d" % k, "respaldo_%d" % k, Vector3(0, 0.71, 0), NULO, "cono", [0.22, 0.22, 0.12, 18], "caoba", NULO, Vector3(90, 0, 0), Vector3(1, 1, 0.7))
		_q(l, "asiento_%d" % k, "tirante", Vector3(x, 0.1, 0.06), Vector3(4, 0, 0), "caja", [0.42, 0.13, 0.46], "terciopelo", Vector3(0, 0.02, -0.22))
		_q(l, "lengua_%d" % k, "asiento_%d" % k, Vector3(0, 0.09, -0.2), NULO, "caja", [0.28, 0.025, 0.32], "terciopelo_hondo")
		for j in 3:
			_q(l, "diente_%d%d" % [k, j], "asiento_%d" % k, Vector3(-0.13 + 0.13 * j, 0.08, -0.4), Vector3(-6, 0, 0), "cono", [0.036, 0.004, 0.14, 6], "hueso", Vector3(0, 0.06, 0))
			_q(l, "colmillo_%d%d" % [k, j], "respaldo_%d" % k, Vector3(-0.13 + 0.13 * j, 0.56, -0.05), Vector3(-60, 0, 0), "cono", [0.034, 0.004, 0.14, 6], "hueso", Vector3(0, 0.05, 0))
	for k in 4:
		_q(l, "brazo_%d" % k, "tirante", Vector3(-0.75 + 0.5 * k, 0.32, -0.1), NULO, "caja", [0.07, 0.05, 0.46], "caoba")
		_q(l, "montante_%d" % k, "brazo_%d" % k, Vector3(0, -0.14, 0.14), NULO, "caja", [0.05, 0.28, 0.08], "caoba")
	_q(l, "ojo_*", "respaldo_1", Vector3(0.1, 0.4, -0.065), NULO, "esfera", [0.04], "ojo_rojo")
	_aro(l, "respaldo_1", Vector3(0, 1.12, 0), 0.17)

## La primera actriz de la compañía es una sombra. No tiene cara propia: lleva colgadas las de todos los papeles que sabe.
static func _primera(l: Array) -> void:
	_q(l, "charco", "raiz", Vector3(0, 0.02, 0.05), NULO, "cono", [0.62, 0.56, 0.03, 24], "negrura")
	_q(l, "vestido", "raiz", Vector3(0, 0.03, 0), NULO, "cono", [0.5, 0.3, 0.6, 20], "negrura_fina", Vector3(0, 0.3, 0))
	_q(l, "talle", "vestido", Vector3(0, 0.58, 0), Vector3(-2, 0, 0), "cono", [0.3, 0.14, 0.64, 18], "negrura", Vector3(0, 0.32, 0))
	for k in 4:
		_q(l, "tabla_%d" % k, "vestido", _giro(90.0 * k + 45.0, 0.4, 0.3), Vector3(-17, 90 * k + 45, 0), "caja", [0.13, 0.62, 0.03], "luto")
	for k in 4:
		_q(l, "cola_%d" % k, "vestido" if k == 0 else "cola_%d" % (k - 1), Vector3(0, 0.06, 0.4) if k == 0 else Vector3(0, 0, 0.34), Vector3(-3 if k == 0 else 0, 0, 0), "caja", [0.72 - 0.12 * k, 0.03, 0.38], "negrura_fina", Vector3(0, 0, 0.17))
	_q(l, "torso", "talle", Vector3(0, 0.62, 0), Vector3(4, 0, 0), "cono", [0.13, 0.22, 0.42, 16], "negrura", Vector3(0, 0.2, 0), NULO, Vector3(1.1, 1, 0.7))
	_q(l, "escote", "torso", Vector3(0, 0.37, -0.02), NULO, "toro", [0.17, 0.215], "sombra", NULO, NULO, Vector3(1.15, 0.6, 0.72))
	# Las caras de los otros papeles, atadas a la cintura.
	for k in 5:
		_q(l, "hilo_%d" % k, "talle", _giro(36.0 * (k - 2), 0.17, 0.5), Vector3(-14, 36 * (k - 2), 0), "cono", [0.006, 0.006, 0.24 + 0.05 * (k % 2), 5], "oro", Vector3(0, -0.12, 0))
		_q(l, "papel_%d" % k, "hilo_%d" % k, Vector3(0, -0.3 - 0.05 * (k % 2), -0.02), Vector3(6, 0, 8 - 4 * k), "esfera", [0.085], ["maquillaje", "oro", "porcelana", "colorete", "verdin"][k], NULO, NULO, Vector3(0.85, 1.15, 0.35))
		_q(l, "mueca_%d" % k, "papel_%d" % k, Vector3(0, -0.035, -0.027), Vector3(0, 0, 180 * (k % 2)), "prisma", [0.07, 0.035, 0.014], "hueco")
	_q(l, "cuello", "torso", Vector3(0, 0.38, 0), NULO, "cono", [0.06, 0.045, 0.22, 10], "negrura", Vector3(0, 0.09, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.2, -0.01), NULO, "esfera", [0.135], "negrura", Vector3(0, 0.1, 0), NULO, Vector3(0.82, 1.2, 0.88))
	_q(l, "ojo_*", "cabeza", Vector3(0.048, 0.12, -0.105), Vector3(0, 0, 14), "esfera", [0.026], "ojo", NULO, NULO, Vector3(1.5, 0.45, 0.6))
	_q(l, "pelo", "cabeza", Vector3(0, 0.14, 0.03), NULO, "esfera", [0.14], "luto", NULO, NULO, Vector3(0.95, 1, 0.9))
	for k in 5:
		_q(l, "pluma_%d" % k, "pelo", Vector3(0, 0.06, 0.02), Vector3(-6, 0, 30.0 * (2 - k)), "prisma", [0.09, 0.34 - 0.04 * absi(k - 2), 0.02], "negrura_fina", Vector3(0, 0.22 - 0.012 * absi(k - 2), 0))
	_tramo(l, "brazo_*", "torso", Vector3(0.22, 0.36, 0), Vector3(12, 0, 18), 0.42, 0.055, 0.04, "negrura")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.42, 0), Vector3(36, 0, -10), 0.4, 0.04, 0.03, "negrura")
	_q(l, "palma_*", "antebrazo_*", Vector3(0, -0.42, 0), NULO, "esfera", [0.045], "negrura")
	for k in 2:
		_q(l, "dedo_*%d" % k, "palma_*", Vector3(-0.02 + 0.04 * k, -0.03, 0), Vector3(8, 0, -9 + 18 * k), "cono", [0.004, 0.014, 0.22, 6], "negrura", Vector3(0, -0.1, 0))
	_q(l, "guinda_i", "palma_i", Vector3(0, -0.05, -0.02), NULO, "cono", [0.018, 0.018, 0.5, 8], "terciopelo", Vector3(0, -0.2, 0))
	_q(l, "borla", "guinda_i", Vector3(0, -0.44, 0), NULO, "cono", [0.06, 0.025, 0.16, 10], "oro", Vector3(0, -0.07, 0))
	_aro(l, "cabeza", Vector3(0, 0.62, 0), 0.17)


## Un maniquí de mimbre que aprendió el oficio mirando. Leyó mal el molde: se cosió dos botas del pie izquierdo.
static func _sastre(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.92, 0), NULO, "cono", [0.19, 0.15, 0.2, 14], "mimbre")
	for k in 2:
		var c: String = ["i", "d"][k]
		_tramo(l, "muslo_" + c, "cadera", Vector3(-0.1 + 0.2 * k, -0.06, 0), Vector3(8, 0, 0), 0.4, 0.07, 0.05, "mimbre_oscuro")
		_tramo(l, "pierna_" + c, "muslo_" + c, Vector3(0, -0.4, 0), Vector3(-12, 0, 0), 0.36, 0.05, 0.04, "mimbre")
		_q(l, "bota_" + c, "pierna_" + c, Vector3(0, -0.34, -0.02), Vector3(4, 0, 0), "cono", [0.07, 0.075, 0.18, 12], "cuero", Vector3(0, 0.04, 0))
		_q(l, "punta_" + c, "bota_" + c, Vector3(-0.02, -0.055, -0.1), Vector3(0, 24, 0), "caja", [0.13, 0.09, 0.22], "cuero", Vector3(0, 0.0, -0.02)) # las dos doblan para el mismo lado
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-6, 0, 0), "cono", [0.14, 0.23, 0.52, 16], "mimbre", Vector3(0, 0.26, 0), NULO, Vector3(1.05, 1, 0.8))
	for k in 5:
		_q(l, "trenza_%d" % k, "torso", Vector3(0, 0.03 + 0.115 * k, 0), NULO, "toro", [0.135 + 0.018 * k, 0.17 + 0.018 * k], "mimbre_oscuro", NULO, NULO, Vector3(1.05, 1, 0.8))
	_q(l, "hueco", "torso", Vector3(0.03, 0.27, -0.13), Vector3(0, 0, 12), "caja", [0.13, 0.2, 0.09], "hueco")
	_q(l, "corazon", "hueco", Vector3(0, 0, -0.05), NULO, "esfera", [0.05], "terciopelo")
	for k in 3:
		_q(l, "alfiler_%d" % k, "corazon", NULO, Vector3(-60 - 20 * k, 40 * (k - 1), 0), "cono", [0.005, 0.005, 0.12, 5], "plata", Vector3(0, 0.08, 0))
	_q(l, "centimetro_*", "torso", Vector3(0.12, 0.52, -0.13), Vector3(4, 0, -5), "caja", [0.05, 0.6, 0.01], "mostaza", Vector3(0, -0.27, -0.045))
	_q(l, "cuello", "torso", Vector3(0, 0.52, 0), NULO, "cono", [0.06, 0.05, 0.14, 10], "arce", Vector3(0, 0.05, 0))
	_q(l, "cabeza", "cuello", Vector3(0, 0.12, 0), Vector3(-4, 0, 0), "esfera", [0.15], "mimbre", Vector3(0, 0.13, 0), NULO, Vector3(0.85, 1.12, 0.9))
	for k in 2:
		_q(l, "cruz_%d" % k, "cabeza", Vector3(0, 0.13, 0), Vector3(0, 90 * k, 0), "toro", [0.125, 0.15], "mimbre_oscuro", NULO, Vector3(90, 0, 0), Vector3(0.95, 1, 1.15))
	_q(l, "ojo_*", "cabeza", Vector3(0.055, 0.15, -0.128), NULO, "cono", [0.032, 0.032, 0.02, 12], "ojo_verde", NULO, Vector3(90, 0, 0))
	_q(l, "dedal", "cabeza", Vector3(0, 0.27, 0), Vector3(-6, 0, 10), "cono", [0.12, 0.085, 0.16, 14], "plata", Vector3(0, 0.05, 0))
	_q(l, "borde_dedal", "dedal", Vector3(0, -0.02, 0), NULO, "toro", [0.105, 0.14], "plata")
	_tramo(l, "brazo_*", "torso", Vector3(0.24, 0.45, 0), Vector3(16, 0, 16), 0.38, 0.052, 0.042, "mimbre")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.38, 0), Vector3(56, 0, -14), 0.34, 0.042, 0.034, "mimbre_oscuro")
	_q(l, "alfiletero", "antebrazo_i", Vector3(0, -0.27, 0), NULO, "esfera", [0.075], "terciopelo_verde", NULO, NULO, Vector3(1, 0.7, 1))
	_q(l, "tiza", "antebrazo_i", Vector3(0, -0.39, 0), NULO, "cono", [0.02, 0.03, 0.13, 8], "maquillaje")
	_q(l, "perno", "antebrazo_d", Vector3(0, -0.36, 0), NULO, "cono", [0.032, 0.032, 0.05, 10], "laton", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "filo_%d" % k, "perno", Vector3(0, 0, -0.008 + 0.016 * k), Vector3(0, 0, -13 + 26 * k), "prisma", [0.07, 0.42, 0.014], "acero", Vector3(0, -0.21, 0), Vector3(180, 0, 0))
	_aro(l, "dedal", Vector3(0, 0.3, 0), 0.13)


## El telonero que se cosió al telón: hombros de levantar decorado, la tela le nace de la espalda y barre la sala atrás de él.
static func _telonero(l: Array) -> void:
	_q(l, "cadera", "raiz", Vector3(0, 0.86, 0), NULO, "caja", [0.46, 0.24, 0.3], "rayado")
	_tramo(l, "muslo_*", "cadera", Vector3(0.14, -0.08, 0), Vector3(8, 0, 4), 0.36, 0.115, 0.095, "rayado")
	_tramo(l, "pierna_*", "muslo_*", Vector3(0, -0.36, 0), Vector3(-12, 0, -4), 0.34, 0.09, 0.075, "rayado")
	_q(l, "borcego_*", "pierna_*", Vector3(0, -0.33, -0.05), Vector3(4, 0, 0), "caja", [0.19, 0.15, 0.36], "cuero")
	_q(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-10, 0, 0), "cono", [0.25, 0.38, 0.62, 16], "arena", Vector3(0, 0.3, 0), NULO, Vector3(1.05, 1, 0.72))
	_q(l, "tirador_*", "torso", Vector3(0.15, 0.32, -0.225), Vector3(9, 0, 5), "caja", [0.05, 0.58, 0.02], "cuero")
	_q(l, "costura", "torso", Vector3(0, 0.36, -0.235), Vector3(9, 0, 16), "caja", [0.02, 0.5, 0.02], "terciopelo")
	for k in 4:
		_q(l, "punto_%d" % k, "costura", Vector3(0, -0.18 + 0.12 * k, -0.01), Vector3(0, 0, 70), "capsula", [0.011, 0.12], "oro")
	_q(l, "hombro_*", "torso", Vector3(0.39, 0.52, 0), NULO, "esfera", [0.16], "terciopelo")
	_tramo(l, "brazo_*", "torso", Vector3(0.42, 0.5, 0), Vector3(12, 0, 12), 0.42, 0.1, 0.085, "arena")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.41, 0), Vector3(34, 0, -10), 0.38, 0.09, 0.07, "parche")
	_q(l, "mano_*", "antebrazo_*", Vector3(0, -0.41, 0), NULO, "caja", [0.15, 0.17, 0.11], "cuero")
	_q(l, "cuerda_0", "mano_d", Vector3(0, -0.06, -0.02), Vector3(-18, 0, 0), "cono", [0.022, 0.024, 0.34, 8], "soga", Vector3(0, -0.15, 0))
	_q(l, "cuerda_1", "cuerda_0", Vector3(0, -0.31, 0), Vector3(-56, 0, 0), "cono", [0.02, 0.022, 0.34, 8], "soga", Vector3(0, -0.16, 0))
	_q(l, "nudo", "cuerda_1", Vector3(0, -0.34, 0), NULO, "esfera", [0.05], "soga")
	# La cabeza asoma de la capucha de terciopelo; la argolla es la del telón.
	_q(l, "cabeza", "torso", Vector3(0, 0.62, -0.06), Vector3(8, 0, 0), "esfera", [0.15], "parche", Vector3(0, 0.1, 0), NULO, Vector3(0.9, 1.05, 0.95))
	_q(l, "capucha", "cabeza", Vector3(0, 0.13, 0.05), NULO, "esfera", [0.2], "terciopelo", NULO, NULO, Vector3(1, 1.1, 0.95))
	_q(l, "ojo_*", "cabeza", Vector3(0.055, 0.12, -0.132), NULO, "esfera", [0.024], "ojo_rojo")
	_q(l, "boca", "cabeza", Vector3(0, 0.025, -0.128), NULO, "capsula", [0.012, 0.12], "hueco", NULO, Vector3(0, 0, 90))
	for k in 3:
		_q(l, "sutura_%d" % k, "boca", Vector3(-0.04 + 0.04 * k, 0, -0.008), NULO, "capsula", [0.007, 0.05], "oro")
	# El telón: cinco paños que cuelgan de una vara atravesada y se arrastran.
	_q(l, "barral", "torso", Vector3(0, 0.62, 0.2), NULO, "cono", [0.03, 0.03, 1.24, 9], "laton", NULO, Vector3(0, 0, 90))
	_q(l, "remate_*", "barral", Vector3(0.63, 0, 0), NULO, "esfera", [0.055], "laton")
	for k in 5:
		_q(l, "pano_%d" % k, "barral", Vector3(-0.46 + 0.23 * k, 0, 0.0), Vector3(-6, 0, 2 * (2 - k)), "cono", [0.14, 0.09, 0.78, 10], "terciopelo" if k % 2 == 0 else "terciopelo_hondo", Vector3(0, -0.38, 0), NULO, Vector3(1, 1, 0.55))
		_q(l, "ruedo_%d" % k, "pano_%d" % k, Vector3(0, -0.74, 0), Vector3(-4, 0, 0), "cono", [0.17, 0.14, 0.62 - 0.08 * absi(k - 1), 10], "terciopelo" if k % 2 == 0 else "terciopelo_hondo", Vector3(0, -0.29 + 0.04 * absi(k - 1), 0), NULO, Vector3(1, 1, 0.55))
	_q(l, "fleco", "ruedo_2", Vector3(0, -0.52, 0), NULO, "cono", [0.18, 0.17, 0.08, 10], "oro", NULO, NULO, Vector3(1, 1, 0.6))
	_aro(l, "capucha", Vector3(0, 0.38, -0.04), 0.16)


## Un timbal que se acuerda del animal que le prestó el cuero: le volvieron las pezuñas, la cola y las ganas de embestir.
static func _timbal(l: Array) -> void:
	_q(l, "caldera", "raiz", Vector3(0, 0.87, 0), Vector3(-14, 0, 0), "esfera", [0.46], "cobre", NULO, NULO, Vector3(1, 0.9, 1))
	_q(l, "cuerpo", "caldera", Vector3(0, 0.02, 0), NULO, "cono", [0.44, 0.48, 0.3, 24], "cobre", Vector3(0, 0.15, 0))
	_q(l, "aro", "cuerpo", Vector3(0, 0.3, 0), NULO, "toro", [0.45, 0.54], "laton")
	_q(l, "parche", "cuerpo", Vector3(0, 0.31, 0), NULO, "cono", [0.47, 0.46, 0.04, 24], "parche")
	_q(l, "mancha", "parche", Vector3(0.14, 0.022, 0.12), Vector3(0, 30, 0), "cono", [0.17, 0.16, 0.012, 9], "pelambre", NULO, NULO, Vector3(1.3, 1, 0.8))
	for k in 6:
		_q(l, "torniquete_%d" % k, "aro", _giro(60.0 * k + 30.0, 0.5, 0.0), Vector3(0, 60 * k + 30, 0), "cono", [0.018, 0.018, 0.32, 7], "laton", Vector3(0, -0.13, -0.02))
		_q(l, "mariposa_%d" % k, "torniquete_%d" % k, Vector3(0, 0.04, -0.02), NULO, "caja", [0.09, 0.03, 0.02], "laton")
	for k in 2:
		_tramo(l, "pata_*%d" % k, "caldera", Vector3(0.28, -0.2, -0.22 + 0.44 * k), Vector3(14 + 8 * k, 0, 6), 0.34, 0.1, 0.06, "pelambre")
		_tramo(l, "canilla_*%d" % k, "pata_*%d" % k, Vector3(0, -0.33, 0), Vector3(-14, 0, -6), 0.24, 0.055, 0.045, "pelambre")
		_q(l, "pezuna_*%d" % k, "canilla_*%d" % k, Vector3(0, -0.25, -0.01), Vector3(14 - 8 * k, 0, 0), "cono", [0.075, 0.055, 0.1, 9], "ebano")
	# La cara está en la panza de cobre, bajo un flequillo de cuero crudo.
	_q(l, "testuz", "caldera", Vector3(0, 0.04, -0.42), Vector3(10, 0, 0), "esfera", [0.2], "pelambre", NULO, NULO, Vector3(1.1, 1, 0.7))
	_q(l, "hocico", "testuz", Vector3(0, -0.12, -0.08), Vector3(16, 0, 0), "cono", [0.12, 0.1, 0.18, 12], "cuero", Vector3(0, 0, -0.06), Vector3(-90, 0, 0))
	_q(l, "narina_*", "hocico", Vector3(0.045, 0.02, -0.15), NULO, "esfera", [0.022], "hueco")
	_q(l, "ojo_*", "testuz", Vector3(0.12, 0.05, -0.115), NULO, "esfera", [0.034], "ojo_rojo")
	_q(l, "oreja_*", "testuz", Vector3(0.18, 0.06, 0), Vector3(0, 0, -100), "cono", [0.05, 0.01, 0.2, 8], "pelambre", Vector3(0, 0.08, 0))
	_q(l, "baqueta_*", "testuz", Vector3(0.1, 0.14, 0), Vector3(-24, 0, -34), "cono", [0.02, 0.016, 0.42, 8], "arce", Vector3(0, 0.18, 0))
	_q(l, "maza_*", "baqueta_*", Vector3(0, 0.41, 0), NULO, "esfera", [0.08], "guante")
	_q(l, "cola", "caldera", Vector3(0, 0.05, 0.44), Vector3(28, 0, 0), "cono", [0.02, 0.035, 0.4, 8], "pelambre", Vector3(0, -0.18, 0.02))
	_q(l, "mechon", "cola", Vector3(0, -0.4, 0.02), NULO, "cono", [0.02, 0.06, 0.18, 8], "cerda", Vector3(0, -0.05, 0))
	_aro(l, "parche", Vector3(0, 0.42, 0), 0.2)


## La máquina que mueve el cielo de la sala, armada con un violín de tres metros: las clavijas tiran sogas y el arco es el brazo.
static func _tramoya(l: Array) -> void:
	_q(l, "carro", "raiz", Vector3(0, 0.26, 0), NULO, "caja", [0.7, 0.12, 0.5], "tablon")
	for k in 2:
		_q(l, "rueda_*%d" % k, "carro", Vector3(0.38, -0.11, -0.18 + 0.36 * k), NULO, "cono", [0.15, 0.15, 0.07, 16], "hierro", NULO, Vector3(0, 0, 90))
		_q(l, "maza_*%d" % k, "rueda_*%d" % k, Vector3(0.03, 0, 0), NULO, "caja", [0.03, 0.2, 0.05], "laton")
	_q(l, "caja", "carro", Vector3(0, 0.08, 0), Vector3(-5, 0, 0), "cono", [0.37, 0.37, 0.18, 24], "arce", Vector3(0, 0.34, 0), Vector3(90, 0, 0))
	_q(l, "talle", "caja", Vector3(0, 0.7, 0), NULO, "caja", [0.42, 0.34, 0.17], "arce")
	_q(l, "hombros", "caja", Vector3(0, 1.0, 0), NULO, "cono", [0.29, 0.29, 0.18, 22], "arce", NULO, Vector3(90, 0, 0))
	for k in 2:
		_q(l, "filete_%d" % k, "caja", Vector3(0, 0.34 + 0.66 * k, -0.09), NULO, "toro", [0.335 - 0.08 * k, 0.36 - 0.08 * k], "ebano", NULO, Vector3(90, 0, 0))
	_q(l, "efe_*", "caja", Vector3(0.16, 0.66, -0.092), Vector3(0, 0, 10), "capsula", [0.022, 0.3], "hueco")
	_q(l, "ojo_*", "efe_*", Vector3(0, 0.13, -0.012), NULO, "esfera", [0.034], "ojo")
	_q(l, "puente", "caja", Vector3(0, 0.52, -0.13), NULO, "prisma", [0.24, 0.12, 0.1], "pino")
	_q(l, "cordal", "caja", Vector3(0, 0.24, -0.115), NULO, "prisma", [0.15, 0.34, 0.05], "ebano", NULO, Vector3(180, 0, 0))
	_q(l, "mastil", "caja", Vector3(0, 1.24, -0.02), Vector3(-4, 0, 0), "caja", [0.12, 0.86, 0.09], "ebano", Vector3(0, 0.38, -0.02))
	for k in 4:
		_q(l, "cuerda_%d" % k, "caja", Vector3(-0.045 + 0.03 * k, 0.56, -0.18), Vector3(4, 0, 0), "cono", [0.005, 0.005, 1.4, 5], "plata", Vector3(0, 0.7, -0.01))
	_q(l, "clavijero", "mastil", Vector3(0, 0.8, 0), Vector3(12, 0, 0), "caja", [0.13, 0.3, 0.1], "caoba", Vector3(0, 0.14, 0))
	for k in 4:
		var s := -1.0 if k % 2 == 0 else 1.0
		_q(l, "clavija_%d" % k, "clavijero", Vector3(s * 0.12, 0.06 + 0.06 * k, 0), NULO, "cono", [0.02, 0.026, 0.16, 8], "ebano", NULO, Vector3(0, 0, 90))
		_q(l, "aleta_%d" % k, "clavija_%d" % k, Vector3(s * 0.09, 0, 0), NULO, "esfera", [0.045], "ebano", NULO, NULO, Vector3(0.8, 1.2, 0.45))
	_q(l, "voluta", "clavijero", Vector3(0, 0.34, -0.03), NULO, "cono", [0.1, 0.1, 0.12, 16], "caoba", NULO, Vector3(0, 0, 90))
	_q(l, "caracol_*", "voluta", Vector3(0.065, 0, 0), NULO, "cono", [0.05, 0.05, 0.03, 12], "oro", NULO, Vector3(0, 0, 90))
	# La polea del techo y el arco, que son sus brazos.
	_tramo(l, "brazo_*", "hombros", Vector3(0.27, 0.05, 0), Vector3(20, 0, 34), 0.4, 0.045, 0.036, "hierro")
	_tramo(l, "antebrazo_*", "brazo_*", Vector3(0, -0.4, 0), Vector3(50, 0, -30), 0.34, 0.036, 0.03, "hierro")
	_q(l, "garra", "antebrazo_i", Vector3(0, -0.36, 0), NULO, "cono", [0.1, 0.1, 0.06, 14], "caoba", NULO, Vector3(0, 0, 90))
	_q(l, "soga", "garra", Vector3(0, -0.02, -0.08), Vector3(-50, 0, 0), "cono", [0.016, 0.016, 0.36, 7], "soga", Vector3(0, -0.18, 0))
	_q(l, "bolsita", "soga", Vector3(0, -0.36, 0), NULO, "cono", [0.08, 0.04, 0.17, 10], "arena", Vector3(0, -0.06, 0))
	_q(l, "arco", "antebrazo_d", Vector3(0, -0.36, 0), Vector3(-6, 0, 0), "cono", [0.015, 0.02, 1.1, 8], "caoba", Vector3(0, -0.36, 0))
	_q(l, "crin", "arco", Vector3(0, -0.36, -0.05), NULO, "caja", [0.012, 1.02, 0.02], "cerda")
	_q(l, "nuez", "arco", Vector3(0, 0.1, -0.03), NULO, "caja", [0.03, 0.1, 0.08], "ebano")
	_q(l, "talon_arco", "arco", Vector3(0, -0.86, -0.03), NULO, "caja", [0.025, 0.08, 0.07], "ebano")
	_aro(l, "voluta", Vector3(0, 0.3, 0), 0.13)


# --- Animaciones ---

## Andares: [articulación, grados, fase, veces] | [art, "p", metros, fase, veces] | [art, "e", cuánto, fase, veces].
static func _pasear(id: StringName) -> Dictionary:
	match id:
		&"aplauso_hueco": # cada guante camina con dos dedos; el otro par marca el compás
			var dedos := func(a: float, b: float) -> Array: return [["indice_i", Vector3(a, 0, 0), 0, 1], ["mayor_i", Vector3(a, 0, 0), 0.5, 1], ["indice_d", Vector3(a, 0, 0), 0.5, 1], ["mayor_d", Vector3(a, 0, 0), 0, 1], ["falange_indice_i", Vector3(-b, 0, 0), 0.25, 1], ["falange_mayor_i", Vector3(-b, 0, 0), 0.75, 1], ["falange_indice_d", Vector3(-b, 0, 0), 0.75, 1], ["falange_mayor_d", Vector3(-b, 0, 0), 0.25, 1]]
			return {"idle": [2.2, [["menique_i", Vector3(16, 0, 0), 0, 2], ["anular_i", Vector3(12, 0, 0), 0.12, 2], ["menique_d", Vector3(16, 0, 0), 0.5, 2], ["anular_d", Vector3(12, 0, 0), 0.62, 2], ["pulgar_i", Vector3(10, 0, 0), 0.3, 1], ["pulgar_d", Vector3(10, 0, 0), 0.8, 1], ["programa", Vector3(6, 0, 5), 0, 1], ["guante_i", Vector3(0, 6, 3), 0, 1], ["guante_d", Vector3(0, 6, -3), 0.4, 1]]],
				"walk": [0.95, dedos.call(24.0, 22.0) + [["guante_i", "p", Vector3(0, 0.03, 0), 0, 1], ["guante_d", "p", Vector3(0, 0.03, 0), 0.25, 1], ["guante_i", Vector3(0, 0, 5), 0.2, 1], ["guante_d", Vector3(0, 0, 5), 0.7, 1], ["cordon", Vector3(0, 0, 6), 0.2, 1], ["programa", Vector3(16, 0, 8), 0.1, 1]]],
				"run": [0.5, dedos.call(38.0, 34.0) + [["guante_i", "p", Vector3(0, 0.08, 0), 0, 1], ["guante_d", "p", Vector3(0, 0.08, 0), 0.25, 1], ["guante_i", Vector3(8, 0, 6), 0.2, 1], ["guante_d", Vector3(8, 0, 6), 0.7, 1], ["cordon", Vector3(0, 0, 11), 0.2, 1], ["programa", Vector3(38, 0, 10), 0.1, 1]]]}
		&"boletero_cobre": # mecanismo de feria: pasos iguales, cabeza a saltitos y la tira de boletos atrás
			return {"idle": [3.0, [["cabeza", Vector3(0, 28, 0), 0, 1], ["pinza_0", Vector3(9, 0, 0), 0, 4], ["pinza_1", Vector3(-9, 0, 0), 0, 4], ["moneda_1", "p", Vector3(0, 0.03, 0), 0, 2], ["tira_0", Vector3(4, 0, 4), 0, 1], ["tira_1", Vector3(6, 0, 6), 0.2, 1], ["rollo", Vector3(20, 0, 0), 0, 1]]],
				"walk": [1.1, _bipedo(20, 20) + [["caja", "p", Vector3(0, 0.025, 0), 0, 1], ["caja", Vector3(0, 7, 2), 0.25, 1], ["cabeza", Vector3(0, -7, 4), 0.25, 1], ["brazo_i", Vector3(14, 0, 0), 0.5, 1], ["brazo_d", Vector3(14, 0, 0), 0, 1], ["rollo", Vector3(60, 0, 0), 0, 1], ["tira_0", Vector3(10, 0, 6), 0.1, 1], ["tira_1", Vector3(14, 0, 8), 0.3, 1]]],
				"run": [0.62, _bipedo(34, 34) + [["caja", "p", Vector3(0, 0.05, 0), 0, 1], ["caja", Vector3(3, 11, 3), 0.25, 1], ["cabeza", Vector3(0, -11, 0), 0.25, 1], ["gorra", "p", Vector3(0, 0.03, 0), 0.1, 2], ["moneda_0", "p", Vector3(0, 0.06, 0), 0, 1], ["moneda_2", "p", Vector3(0, 0.06, 0), 0.25, 1], ["brazo_i", Vector3(26, 0, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0, 1], ["rollo", Vector3(90, 0, 0), 0, 1], ["tira_0", Vector3(24, 0, 8), 0.1, 1], ["tira_1", Vector3(26, 0, 10), 0.3, 1]]]}
		&"candileja_fugaz": # puntas de pie: corre de a saltitos y la llama se le va para atrás
			return {"idle": [1.8, [["llama", "e", 0.35, 0, 3], ["llama", Vector3(6, 0, 8), 0.1, 2], ["concha", Vector3(5, 0, 0), 0, 1], ["lata", Vector3(0, 16, 0), 0.3, 1], ["lazo", Vector3(8, 0, 6), 0.2, 1], ["enchufe", Vector3(0, 0, 14), 0, 1]]],
				"walk": [0.7, _bipedo(28, 32) + [["lata", "p", Vector3(0, 0.05, 0), 0, 1], ["lata", Vector3(4, 8, 5), 0.25, 1], ["llama", Vector3(16, 0, 8), 0.2, 1], ["llama", "e", 0.3, 0, 2], ["concha", Vector3(7, 0, 0), 0.3, 1], ["cable", Vector3(12, 14, 0), 0.4, 1]]],
				"run": [0.38, _bipedo(46, 48) + [["lata", "p", Vector3(0, 0.11, 0), 0, 1], ["lata", Vector3(6, 6, 7), 0.25, 1], ["llama", Vector3(34, 0, 10), 0.2, 1], ["llama", "e", 0.6, 0, 2], ["concha", Vector3(14, 0, 0), 0.3, 1], ["cable", Vector3(20, 26, 0), 0.4, 1], ["lazo", Vector3(40, 0, 0), 0.3, 1]]]}
		&"clave_de_pico": # una sola pata: salta como metrónomo, con el cuello un tiempo atrás
			var alas := func(a: float) -> Array: return [["ala_i", Vector3(0, 0, -a), 0, 1], ["ala_d", Vector3(0, 0, a), 0, 1]]
			return {"idle": [2.4, alas.call(5.0) + [["palo", Vector3(0, 0, 10), 0, 1], ["cabeza", Vector3(0, 18, -10), 0, 1], ["quijada", Vector3(-7, 0, 0), 0.5, 2], ["vuelta", Vector3(0, 0, 40), 0, 1], ["cola", Vector3(5, 0, 4), 0.3, 1]]],
				"walk": [0.8, alas.call(20.0) + [["raiz", "p", Vector3(0, 0.14, 0), 0, 1], ["pata", Vector3(14, 0, 0), 0.25, 1], ["rodilla", Vector3(-20, 0, 0), 0.1, 1], ["cuello", Vector3(10, 0, 0), 0.4, 1], ["cabeza", Vector3(-9, 0, 0), 0.4, 1], ["cola", Vector3(14, 0, 0), 0.5, 1]]],
				"run": [0.46, alas.call(40.0) + [["raiz", "p", Vector3(0, 0.3, 0), 0, 1], ["pata", Vector3(26, 0, 0), 0.25, 1], ["rodilla", Vector3(-34, 0, 0), 0.1, 1], ["palo", Vector3(-6, 0, 0), 0.2, 1], ["cuello", Vector3(16, 0, 0), 0.4, 1], ["cabeza", Vector3(-14, 0, 0), 0.4, 1], ["cola", Vector3(24, 0, 0), 0.5, 1]]]}
		&"contrapeso_seda": # la pesa baja y ella sube: avanza a balanceos, sin despertarse
			return {"idle": [4.4, [["busto", Vector3(2, 0, 3), 0, 1], ["cabeza", Vector3(0, 0, 7), 0.15, 1], ["busto", "e", 0.04, 0, 1], ["roldana", Vector3(0, 0, 14), 0, 1], ["cabo_1", Vector3(3, 0, 3), 0.3, 1], ["brazo_i", Vector3(4, 0, 0), 0.2, 1], ["brazo_d", Vector3(4, 0, 0), 0.5, 1]]],
				"walk": [1.5, [["bolsa", "p", Vector3(0, 0.12, 0), 0, 1], ["bolsa", Vector3(3, 14, 5), 0.25, 1], ["busto", Vector3(4, 0, -7), 0.35, 1], ["cabeza", Vector3(6, 0, 10), 0.5, 1], ["roldana", Vector3(0, 0, 50), 0, 1], ["cabo_1", Vector3(10, 0, 6), 0.4, 1], ["cabo_1", "p", Vector3(0, -0.1, 0), 0, 1], ["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0.5, 1]]],
				"run": [0.9, [["bolsa", "p", Vector3(0, 0.26, 0), 0, 1], ["bolsa", Vector3(6, 20, 8), 0.25, 1], ["busto", Vector3(7, 0, -10), 0.35, 1], ["cabeza", Vector3(12, 0, 14), 0.5, 1], ["roldana", Vector3(0, 0, 90), 0, 1], ["cabo_1", Vector3(22, 0, 8), 0.4, 1], ["cabo_1", "p", Vector3(0, -0.18, 0), 0, 1], ["brazo_i", Vector3(30, 0, 0), 0.5, 1], ["brazo_d", Vector3(30, 0, 0), 0.5, 1]]]}
		&"dama_abanico": # se desliza sin mostrar los pies; lo que camina es la pollera, varilla por varilla
			var ola := func(a: float) -> Array: return _onda("varilla_%d", 9, Vector3(a, 0, 0), 0.11)
			return {"idle": [3.6, ola.call(3.0) + [["antebrazo_d", Vector3(8, 0, 10), 0, 2], ["clavo", Vector3(0, 0, 9), 0.1, 2], ["cabeza", Vector3(0, 12, 6), 0, 1], ["torso", Vector3(2, 0, 2), 0, 1], ["gola_0", Vector3(0, 0, 4), 0, 1], ["gola_4", Vector3(0, 0, -4), 0, 1]]],
				"walk": [1.3, ola.call(10.0) + [["zapato_i", "p", Vector3(0, 0.03, 0.1), 0, 1], ["zapato_d", "p", Vector3(0, 0.03, -0.1), 0, 1], ["cintura", Vector3(0, 6, 3), 0.25, 1], ["torso", Vector3(2, -5, -3), 0.25, 1], ["antebrazo_d", Vector3(6, 0, 10), 0, 2], ["cabeza", Vector3(0, 0, 5), 0.4, 1]]],
				"run": [0.75, ola.call(18.0) + [["zapato_i", "p", Vector3(0, 0.05, 0.2), 0, 1], ["zapato_d", "p", Vector3(0, 0.05, -0.2), 0, 1], ["cintura", "p", Vector3(0, 0.03, 0), 0, 1], ["cintura", Vector3(4, 10, 4), 0.25, 1], ["brazo_i", Vector3(20, 0, 8), 0.5, 1], ["antebrazo_d", Vector3(12, 0, 14), 0, 2], ["peinado", Vector3(8, 0, 0), 0.4, 1]]]}
		&"escotilla_mimo": # se tira de las manos por el piso y la tapa le palmotea en la nuca
			return {"idle": [3.8, [["tapa", Vector3(-12, 0, 0), 0, 1], ["cabeza", Vector3(0, 26, 0), 0, 1], ["mano_i", Vector3(10, 0, 0), 0.2, 1], ["mano_d", Vector3(10, 0, 0), 0.7, 1], ["dedo_i1", Vector3(14, 0, 0), 0, 3], ["dedo_d1", Vector3(14, 0, 0), 0.5, 3], ["boina", Vector3(0, 0, 4), 0.3, 1]]],
				"walk": [1.4, [["brazo_i", Vector3(4, 0, 18), 0, 1], ["brazo_d", Vector3(4, 0, 18), 0, 1], ["antebrazo_i", Vector3(6, 0, 8), 0.1, 1], ["antebrazo_d", Vector3(6, 0, 8), 0.1, 1], ["marco", "p", Vector3(0, 0.02, -0.07), 0, 2], ["marco", Vector3(0, 5, 0), 0.25, 1], ["pecho", Vector3(2, 0, 4), 0.25, 1], ["cabeza", Vector3(-6, 0, -6), 0.25, 1], ["tapa", Vector3(10, 0, 0), 0.3, 2]]],
				"run": [0.7, [["brazo_i", Vector3(5, 0, 26), 0, 1], ["brazo_d", Vector3(5, 0, -26), 0, 1], ["antebrazo_i", Vector3(8, 0, 0), 0.1, 1], ["antebrazo_d", Vector3(8, 0, 0), 0.1, 1], ["marco", "p", Vector3(0, 0.1, -0.12), 0, 1], ["pecho", Vector3(5, 0, 0), 0.25, 1], ["cabeza", Vector3(-12, 0, 0), 0.25, 1], ["tapa", Vector3(26, 0, 0), 0.3, 1]]]}
		&"fagot_viudo": # paso de entierro: arrastra, para, arrastra; cuando corre el velo se le levanta
			return {"idle": [4.8, [["torso", Vector3(3, 0, 3), 0, 1], ["codo", Vector3(-8, 0, 0), 0.2, 1], ["llave_0", "p", Vector3(0, 0, -0.012), 0, 3], ["llave_2", "p", Vector3(0, 0, -0.012), 0.3, 3], ["llave_4", "p", Vector3(0, 0, -0.012), 0.6, 3], ["velo", Vector3(3, 0, 3), 0.3, 1], ["antebrazo_i", Vector3(24, 0, -10), 0, 1], ["panuelo", Vector3(12, 0, 0), 0.2, 2]]],
				"walk": [1.9, _bipedo(17, 14) + [["bota", Vector3(-3, 4, 3), 0.25, 1], ["bota", "p", Vector3(0, 0.02, 0), 0, 1], ["torso", Vector3(4, 0, -3), 0.4, 1], ["codo", Vector3(-10, 0, 0), 0.5, 2], ["velo", Vector3(8, 0, 4), 0.5, 1], ["cinta", Vector3(14, 0, 0), 0.5, 1], ["panuelo", Vector3(18, 0, 6), 0.3, 1]]],
				"run": [0.95, _bipedo(30, 28) + [["bota", Vector3(4, 8, 4), 0.25, 1], ["bota", "p", Vector3(0, 0.05, 0), 0, 1], ["torso", Vector3(8, 0, -5), 0.4, 1], ["codo", Vector3(-22, 0, 0), 0.5, 1], ["velo", Vector3(20, 0, 6), 0.5, 1], ["cinta", Vector3(36, 0, 0), 0.5, 1], ["brazo_i", Vector3(20, 0, 0), 0.5, 1], ["brazo_d", Vector3(20, 0, 0), 0, 1], ["panuelo", Vector3(40, 0, 6), 0.3, 1]]]}
		&"farandula_doble": # vals de cuatro piernas: siempre girando un poco, y el oscuro un cuarto de compás adelantado
			var brazos := func(a: float) -> Array: return [["brazo_i0", Vector3(0, 0, -a), 0, 1], ["brazo_d0", Vector3(0, 0, a), 0, 1], ["brazo_i1", Vector3(0, 0, -a), 0.75, 1], ["brazo_d1", Vector3(0, 0, a), 0.75, 1]]
			return {"idle": [3.0, brazos.call(9.0) + [["pollera", Vector3(0, 24, 0), 0, 1], ["cabeza_0", Vector3(0, 0, 10), 0, 1], ["cabeza_1", Vector3(0, 0, 10), 0.75, 1], ["torso_0", Vector3(3, 0, 0), 0.2, 1], ["torso_1", Vector3(3, 0, 0), 0.95, 1]]],
				"walk": [1.1, _pasos(2, Vector3(20, 0, 0)) + brazos.call(20.0) + [["pollera", Vector3(0, 40, 4), 0, 1], ["pollera", "p", Vector3(0, 0.05, 0), 0, 1], ["cabeza_0", Vector3(0, -26, 8), 0.1, 1], ["cabeza_1", Vector3(0, -26, 8), 0.85, 1], ["tobillo_i0", Vector3(-14, 0, 0), 0.2, 1], ["tobillo_d0", Vector3(-14, 0, 0), 0.7, 1], ["tobillo_i1", Vector3(-14, 0, 0), 0.7, 1], ["tobillo_d1", Vector3(-14, 0, 0), 0.2, 1]]],
				"run": [0.62, _pasos(2, Vector3(32, 0, 0)) + brazos.call(34.0) + [["pollera", Vector3(5, 64, 6), 0, 1], ["pollera", "p", Vector3(0, 0.12, 0), 0, 1], ["cabeza_0", Vector3(0, -40, 12), 0.1, 1], ["cabeza_1", Vector3(0, -40, 12), 0.85, 1], ["gorro_i0", Vector3(0, 0, 20), 0.3, 1], ["gorro_d0", Vector3(0, 0, -20), 0.3, 1]]]}
		&"libreto_suelto": # aletea con las tapas; cuando apura, las hojas se le pasan solas
			var tapas := func(a: float, n: int) -> Array: return [["tapa_i", Vector3(0, a, 0), 0, n], ["tapa_d", Vector3(0, -a, 0), 0, n], ["hoja_i0", Vector3(0, a * 0.8, 0), 0.92, n], ["hoja_d0", Vector3(0, -a * 0.8, 0), 0.92, n], ["hoja_i1", Vector3(0, a * 0.6, 0), 0.84, n], ["hoja_d1", Vector3(0, -a * 0.6, 0), 0.84, n]]
			return {"idle": [2.6, tapas.call(12.0, 2) + [["raiz", "p", Vector3(0, 0.1, 0), 0, 1], ["hoja_d2", Vector3(0, -30, 0), 0.2, 1], ["puente", "p", Vector3(0, 0.03, 0), 0, 1], ["pluma", Vector3(8, 0, 10), 0, 2], ["senalador", Vector3(14, 0, 8), 0.2, 1], ["senalador_1", Vector3(18, 0, 8), 0.4, 1]]],
				"walk": [1.0, tapas.call(26.0, 1) + [["raiz", "p", Vector3(0.05, 0.14, 0), 0.25, 1], ["lomo", Vector3(8, 0, 6), 0.25, 1], ["pluma", Vector3(14, 0, 0), 0.4, 1], ["senalador", Vector3(20, 0, 10), 0.3, 1], ["senalador_1", Vector3(26, 0, 10), 0.5, 1]]],
				"run": [0.5, tapas.call(42.0, 1) + [["raiz", "p", Vector3(0, 0.2, 0), 0.25, 1], ["lomo", Vector3(16, 0, 10), 0.25, 1], ["hoja_i2", Vector3(0, 40, 0), 0.7, 1], ["hoja_d2", Vector3(0, -40, 0), 0.7, 1], ["pluma", Vector3(24, 0, 0), 0.4, 1], ["senalador", Vector3(38, 0, 0), 0.3, 1], ["senalador_1", Vector3(40, 0, 0), 0.5, 1]]]}
		&"mascara_humo": # respira: el cuerpo se le infla y se le vacía, y la cara siempre llega un poco antes
			var cola := func(a: float) -> Array: return _onda("faldon_%d", 3, Vector3(a, 0, a * 0.7), 0.16)
			return {"idle": [3.4, cola.call(8.0) + [["raiz", "p", Vector3(0, 0.07, 0), 0, 1], ["pecho", "e", 0.16, 0, 1], ["nuca", "e", 0.1, 0.1, 1], ["boca", "e", 0.4, 0.5, 1], ["liston_i", Vector3(9, 0, 6), 0.2, 1], ["liston_d", Vector3(9, 0, 6), 0.6, 1], ["cara", Vector3(0, 10, 4), 0, 1], ["voluta_i", "e", 0.4, 0, 1], ["voluta_d", "e", 0.4, 0.5, 1]]],
				"walk": [1.6, cola.call(14.0) + [["raiz", "p", Vector3(0.06, 0.06, 0), 0, 1], ["cara", Vector3(-6, 12, 6), 0, 1], ["cara", "p", Vector3(0, 0, -0.05), 0, 1], ["manga_i", Vector3(16, 0, 0), 0.3, 1], ["manga_d", Vector3(16, 0, 0), 0.8, 1], ["liston_i", Vector3(18, 0, 6), 0.4, 1], ["liston_d", Vector3(18, 0, 6), 0.7, 1]]],
				"run": [0.8, cola.call(24.0) + [["raiz", "p", Vector3(0.1, 0.1, 0), 0, 1], ["pecho", Vector3(-8, 0, 0), 0, 1], ["pecho", "e", 0.2, 0, 2], ["cara", Vector3(-10, 0, 12), 0, 1], ["cara", "p", Vector3(0, 0, -0.1), 0, 1], ["manga_i", Vector3(34, 0, 0), 0.3, 1], ["manga_d", Vector3(34, 0, 0), 0.3, 1], ["liston_i", Vector3(34, 0, 10), 0.4, 1], ["liston_d", Vector3(34, 0, 10), 0.6, 1]]]}
		&"monoculo_iris": # trípode: adelanta de a una pata y el ojo no se mueve de lo que mira
			var patas := func(a: float) -> Array: return [["tubo_0", Vector3(a, 0, 0), 0, 1], ["tubo_1", Vector3(a, 0, 0), 0.33, 1], ["tubo_2", Vector3(a, 0, 0), 0.67, 1]]
			var hojas := func(a: float) -> Array: return _onda("hoja_%d", 6, Vector3(0, 0, a), 0.0)
			return {"idle": [3.2, hojas.call(14.0) + [["cuerpo", Vector3(5, 18, 0), 0, 1], ["pupila", "e", 0.5, 0, 1], ["rueda", Vector3(0, 60, 0), 0, 1], ["borla", Vector3(8, 0, 10), 0.3, 1], ["programa", Vector3(10, 0, 6), 0.2, 1], ["parpado", Vector3(-10, 0, 0), 0.5, 1]]],
				"walk": [1.2, patas.call(8.0) + hojas.call(6.0) + [["nudo", "p", Vector3(0, 0.05, 0), 0, 3], ["nudo", Vector3(3, 0, 5), 0, 1], ["cuello", Vector3(-3, 0, -5), 0, 1], ["borla", Vector3(18, 0, 10), 0.3, 1], ["programa", Vector3(18, 0, 8), 0.2, 1]]],
				"run": [0.62, patas.call(14.0) + hojas.call(18.0) + [["nudo", "p", Vector3(0, 0.12, 0), 0, 3], ["nudo", Vector3(5, 0, 8), 0, 1], ["cuello", Vector3(-5, 0, -8), 0, 1], ["borla", Vector3(36, 0, 14), 0.3, 1], ["programa", Vector3(36, 0, 12), 0.2, 1], ["pupila", "e", 0.6, 0, 1]]]}
		&"nudo_italiano": # se aprieta y se afloja a cada paso; la cola va tanteando qué atar
			return {"idle": [2.8, _onda("cola_%d", 3, Vector3(10, 18, 0), 0.14) + [["vuelta_0", "e", 0.08, 0, 1], ["vuelta_1", "e", 0.08, 0.5, 1], ["oreja_i", Vector3(0, 0, 10), 0, 1], ["oreja_d", Vector3(0, 0, -10), 0.2, 1], ["lazo", Vector3(0, 40, 0), 0, 1], ["etiqueta", Vector3(6, 0, 10), 0.3, 1]]],
				"walk": [0.9, _pasos(2, Vector3(20, 0, 10)) + _onda("cola_%d", 3, Vector3(6, 24, 0), 0.14) + [["bola", "p", Vector3(0, 0.05, 0), 0, 2], ["bola", Vector3(0, 0, 6), 0.25, 1], ["bola", "e", 0.05, 0, 2], ["oreja_i", Vector3(14, 0, 6), 0.2, 2], ["oreja_d", Vector3(14, 0, -6), 0.2, 2]]],
				"run": [0.48, _pasos(2, Vector3(34, 0, 12)) + _onda("cola_%d", 3, Vector3(10, 34, 0), 0.14) + [["bola", "p", Vector3(0, 0.12, 0), 0, 1], ["bola", Vector3(8, 0, 8), 0.25, 1], ["bola", "e", 0.1, 0, 2], ["oreja_i", Vector3(30, 0, 6), 0.2, 1], ["oreja_d", Vector3(30, 0, -6), 0.2, 1]]]}
		&"percha_curva": # patitas cortas y rápidas abajo, y arriba un sobretodo que hace como que no camina
			return {"idle": [3.8, [["palo", Vector3(1.5, 0, 2), 0, 1], ["cabeza", Vector3(0, 24, 0), 0.1, 1], ["manga_i", Vector3(5, 0, 3), 0.2, 1], ["manga_d", Vector3(5, 0, -3), 0.6, 1], ["garfio_i", Vector3(20, 0, 0), 0, 2], ["garfio_d", Vector3(20, 0, 0), 0.5, 2], ["abrigo", Vector3(2, 0, 2), 0.4, 1]]],
				"walk": [0.8, _pasos(2, Vector3(0, 24, 0)) + [["pie", "p", Vector3(0, 0.02, 0), 0, 2], ["palo", Vector3(3, 0, 5), 0.25, 1], ["abrigo", Vector3(8, 0, 6), 0.45, 1], ["manga_i", Vector3(18, 0, 0), 0.5, 1], ["manga_d", Vector3(18, 0, 0), 0, 1], ["cabeza", Vector3(0, 0, -5), 0.25, 1]]],
				"run": [0.42, _pasos(2, Vector3(0, 36, 0)) + [["pie", "p", Vector3(0, 0.05, 0), 0, 2], ["palo", Vector3(5, 0, 8), 0.25, 1], ["abrigo", Vector3(18, 0, 8), 0.45, 1], ["manga_i", Vector3(40, 0, -10), 0.5, 1], ["manga_d", Vector3(40, 0, 10), 0, 1], ["galera", "p", Vector3(0, 0.04, 0), 0.2, 1], ["cabeza", Vector3(0, 0, -8), 0.25, 1]]]}
		&"platea_dentada": # la fila avanza a tarascones: una butaca por vez, de izquierda a derecha
			var bocas := func(a: float, atraso: float) -> Array: return [["asiento_0", Vector3(a, 0, 0), 0, 1], ["asiento_1", Vector3(a, 0, 0), atraso, 1], ["asiento_2", Vector3(a, 0, 0), atraso * 2.0, 1], ["respaldo_0", Vector3(a * 0.3, 0, 0), 0, 1], ["respaldo_1", Vector3(a * 0.3, 0, 0), atraso, 1], ["respaldo_2", Vector3(a * 0.3, 0, 0), atraso * 2.0, 1]]
			return {"idle": [3.6, bocas.call(9.0, 0.2) + [["ojo_i", "e", 0.3, 0, 1], ["ojo_d", "e", 0.3, 0.1, 1], ["tirante", "p", Vector3(0, 0.01, 0), 0, 1]]],
				"walk": [1.2, _pasos(2, Vector3(18, 0, 0)) + bocas.call(12.0, 0.33) + [["tirante", Vector3(0, 5, 3), 0.25, 1], ["tirante", "p", Vector3(0, 0.03, 0), 0, 2]]],
				"run": [0.66, _pasos(2, Vector3(28, 0, 0)) + bocas.call(20.0, 0.0) + [["tirante", Vector3(4, 0, 0), 0.25, 1], ["tirante", "p", Vector3(0, 0.12, 0), 0, 1]]]}
		&"primera_sombra": # no da pasos: la cola se estira, espera, y ella ya está más cerca
			var cola := func(a: float) -> Array: return _onda("cola_%d", 4, Vector3(0, a, 0), 0.14)
			return {"idle": [5.0, cola.call(6.0) + [["talle", Vector3(2, 0, 2), 0, 1], ["cabeza", Vector3(0, 14, 6), 0.1, 1], ["brazo_i", Vector3(5, 0, -4), 0, 1], ["brazo_d", Vector3(5, 0, 4), 0.4, 1], ["hilo_0", Vector3(6, 0, 6), 0, 1], ["hilo_2", Vector3(6, 0, 6), 0.3, 1], ["hilo_4", Vector3(6, 0, 6), 0.6, 1], ["charco", "e", 0.12, 0, 1]]],
				"walk": [2.0, cola.call(14.0) + [["vestido", "p", Vector3(0, 0, -0.08), 0, 1], ["talle", Vector3(-4, 4, 0), 0.2, 1], ["torso", Vector3(3, -5, 0), 0.3, 1], ["brazo_i", Vector3(10, 0, -6), 0.5, 1], ["brazo_d", Vector3(10, 0, 6), 0, 1], ["hilo_1", Vector3(12, 0, 6), 0.2, 1], ["hilo_3", Vector3(12, 0, 6), 0.6, 1], ["charco", "e", 0.2, 0.5, 1]]],
				"run": [1.0, cola.call(26.0) + [["vestido", "p", Vector3(0, 0, -0.16), 0, 1], ["talle", Vector3(-8, 0, 3), 0.2, 1], ["brazo_i", Vector3(-20, 0, -14), 0.5, 1], ["brazo_d", Vector3(-20, 0, 14), 0, 1], ["hilo_0", Vector3(22, 0, 8), 0.2, 1], ["hilo_2", Vector3(22, 0, 8), 0.4, 1], ["hilo_4", Vector3(22, 0, 8), 0.6, 1], ["pluma_2", Vector3(14, 0, 0), 0.3, 1]]]}
		&"sastre_mimbre": # con dos pies izquierdos se va siempre de costado y se corrige
			return {"idle": [3.0, [["torso", Vector3(2, 10, 0), 0, 1], ["cabeza", Vector3(0, 20, 12), 0.1, 1], ["filo_0", Vector3(0, 0, -12), 0, 2], ["filo_1", Vector3(0, 0, 12), 0, 2], ["centimetro_i", Vector3(5, 0, 4), 0.2, 1], ["centimetro_d", Vector3(5, 0, 4), 0.5, 1], ["antebrazo_i", Vector3(14, 0, 0), 0.3, 1]]],
				"walk": [1.1, _bipedo(24, 24) + [["cadera", Vector3(0, 12, 5), 0.25, 1], ["cadera", "p", Vector3(0.05, 0.03, 0), 0, 1], ["torso", Vector3(3, -14, -6), 0.3, 1], ["cabeza", Vector3(0, 0, 9), 0.4, 1], ["brazo_i", Vector3(18, 0, 0), 0.5, 1], ["brazo_d", Vector3(10, 0, 0), 0, 1], ["centimetro_i", Vector3(14, 0, 6), 0.4, 1], ["centimetro_d", Vector3(14, 0, 6), 0.6, 1]]],
				"run": [0.6, _bipedo(38, 38) + [["cadera", Vector3(0, 18, 8), 0.25, 1], ["cadera", "p", Vector3(0.08, 0.06, 0), 0, 1], ["torso", Vector3(5, -20, -9), 0.3, 1], ["cabeza", Vector3(0, 0, 14), 0.4, 1], ["filo_0", Vector3(0, 0, -20), 0, 2], ["filo_1", Vector3(0, 0, 20), 0, 2], ["brazo_i", Vector3(32, 0, 0), 0.5, 1], ["centimetro_i", Vector3(34, 0, 8), 0.4, 1], ["centimetro_d", Vector3(34, 0, 8), 0.6, 1]]]}
		&"telonero_roto": # cinchando: cada paso arrastra el telón, y los paños llegan de a uno
			var tela := func(a: float) -> Array: return _onda("pano_%d", 5, Vector3(a, 0, a * 0.3), 0.12) + _onda("ruedo_%d", 5, Vector3(a, 0, 0), 0.12)
			return {"idle": [4.6, tela.call(2.5) + [["torso", Vector3(2.5, 0, 1), 0, 1], ["cabeza", Vector3(5, 0, 4), 0.2, 1], ["brazo_i", Vector3(4, 0, 0), 0.1, 1], ["brazo_d", Vector3(4, 0, 0), 0.6, 1], ["cuerda_0", Vector3(5, 0, 5), 0.3, 1]]],
				"walk": [1.7, _bipedo(20, 18) + tela.call(6.0) + [["cadera", "p", Vector3(0, 0.03, 0), 0, 1], ["torso", Vector3(-4, 6, 4), 0.25, 1], ["cabeza", Vector3(4, 0, -4), 0.3, 1], ["brazo_i", Vector3(14, 0, 0), 0.5, 1], ["brazo_d", Vector3(14, 0, 0), 0, 1], ["cuerda_0", Vector3(12, 0, 0), 0.2, 1], ["cuerda_1", Vector3(10, 0, 8), 0.35, 1]]],
				"run": [1.05, _bipedo(28, 28) + tela.call(10.0) + [["cadera", "p", Vector3(0, 0.06, 0), 0, 1], ["torso", Vector3(-6, 9, 6), 0.25, 1], ["brazo_i", Vector3(26, 0, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0, 1], ["cuerda_0", Vector3(24, 0, 0), 0.2, 1], ["cuerda_1", Vector3(20, 0, 14), 0.35, 1]]]}
		&"timbal_parche": # trote de bicho pesado; el parche queda temblando un rato después de cada pisada
			return {"idle": [2.6, [["parche", "e", 0.025, 0, 3], ["testuz", Vector3(8, 0, 4), 0, 1], ["oreja_i", Vector3(0, 0, 22), 0, 2], ["oreja_d", Vector3(0, 0, -22), 0.3, 2], ["cola", Vector3(8, 0, 24), 0, 1], ["mechon", Vector3(10, 0, 20), 0.2, 1], ["baqueta_i", Vector3(4, 0, 4), 0.2, 1], ["baqueta_d", Vector3(4, 0, -4), 0.7, 1]]],
				"walk": [1.0, _pasos(2, Vector3(20, 0, 0)) + [["caldera", "p", Vector3(0, 0.03, 0), 0, 2], ["caldera", Vector3(2, 0, 4), 0.25, 1], ["testuz", Vector3(8, 0, 0), 0.2, 2], ["baqueta_i", Vector3(10, 0, 0), 0.3, 2], ["baqueta_d", Vector3(10, 0, 0), 0.4, 2], ["parche", "e", 0.03, 0, 2], ["cola", Vector3(6, 0, 16), 0, 1]]],
				"run": [0.52, [["pata_i0", Vector3(34, 0, 0), 0, 1], ["pata_d0", Vector3(34, 0, 0), 0.08, 1], ["pata_i1", Vector3(34, 0, 0), 0.5, 1], ["pata_d1", Vector3(34, 0, 0), 0.58, 1], ["canilla_i0", Vector3(-24, 0, 0), 0.2, 1], ["canilla_d0", Vector3(-24, 0, 0), 0.28, 1], ["canilla_i1", Vector3(-24, 0, 0), 0.7, 1], ["canilla_d1", Vector3(-24, 0, 0), 0.78, 1], ["caldera", "p", Vector3(0, 0.1, 0), 0, 1], ["caldera", Vector3(9, 0, 0), 0.25, 1], ["testuz", Vector3(-10, 0, 0), 0.25, 1], ["cola", Vector3(30, 0, 0), 0.2, 1], ["baqueta_i", Vector3(16, 0, 0), 0.3, 1], ["baqueta_d", Vector3(16, 0, 0), 0.35, 1]]]}
		&"tramoya_violin": # rueda sobre el carro; arranca y frena de golpe, y la caja se queda cabeceando
			var ruedas := func(a: float) -> Array: return [["rueda_i0", Vector3(a, 0, 0), 0, 1], ["rueda_d0", Vector3(a, 0, 0), 0, 1], ["rueda_i1", Vector3(a, 0, 0), 0, 1], ["rueda_d1", Vector3(a, 0, 0), 0, 1]]
			return {"idle": [3.6, [["caja", Vector3(1.5, 0, 2), 0, 1], ["clavija_0", Vector3(40, 0, 0), 0, 1], ["clavija_1", Vector3(40, 0, 0), 0.25, 1], ["clavija_2", Vector3(40, 0, 0), 0.5, 1], ["clavija_3", Vector3(40, 0, 0), 0.75, 1], ["cuerda_0", "p", Vector3(0.004, 0, 0), 0, 5], ["cuerda_2", "p", Vector3(0.004, 0, 0), 0, 6], ["antebrazo_d", Vector3(10, 0, 0), 0.2, 1], ["soga", Vector3(6, 0, 8), 0.3, 1]]],
				"walk": [1.5, ruedas.call(110.0) + [["carro", "p", Vector3(0, 0.012, -0.05), 0, 2], ["caja", Vector3(6, 0, 3), 0.3, 1], ["mastil", Vector3(2, 0, 0), 0.4, 1], ["clavijero", Vector3(6, 0, 0), 0.5, 1], ["brazo_d", Vector3(14, 0, 0), 0.2, 1], ["brazo_i", Vector3(14, 0, 0), 0.7, 1], ["soga", Vector3(18, 0, 10), 0.4, 1]]],
				"run": [0.8, ruedas.call(140.0) + [["carro", "p", Vector3(0, 0.04, -0.08), 0, 2], ["carro", Vector3(3, 5, 0), 0.25, 1], ["caja", Vector3(9, 0, 5), 0.3, 1], ["mastil", Vector3(3, 0, 0), 0.4, 1], ["clavijero", Vector3(12, 0, 0), 0.5, 1], ["brazo_d", Vector3(26, 0, 0), 0.2, 1], ["brazo_i", Vector3(26, 0, 0), 0.7, 1], ["soga", Vector3(36, 0, 14), 0.4, 1]]]}
	return {}


## Gestos: el golpe cae en t = 1.0. Primero el de cerca, después el de lejos.
static func _atacar(id: StringName) -> Dictionary:
	var o := {}
	var hit := "torso"
	match id:
		&"aplauso_hueco": # barre una palma y después la otra / dos palmas y a la tercera se abren
			hit = "cordon"
			o["attack_a"] = [1.7, [[0.0, {}], [0.55, {"guante_i": Vector3(0, 60, -20), "p:guante_i": Vector3(-0.35, 0.1, 0.1), "guante_d": Vector3(0, 0, 8)}], [1.0, {"guante_i": Vector3(0, -40, 60), "p:guante_i": Vector3(0.3, -0.25, -0.6), "guante_d": Vector3(0, -60, 20), "p:guante_d": Vector3(0.4, 0.1, 0)}], [1.4, {"guante_d": Vector3(0, 40, -60), "p:guante_d": Vector3(-0.3, -0.25, -0.8), "guante_i": Vector3(0, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.6, {"p:guante_i": Vector3(-0.35, 0.35, -0.1), "p:guante_d": Vector3(0.35, 0.35, -0.1), "guante_i": Vector3(0, -40, 20), "guante_d": Vector3(0, 40, -20)}], [1.0, {"p:guante_i": Vector3(0.28, 0.3, -0.3), "p:guante_d": Vector3(-0.28, 0.3, -0.3), "guante_i": Vector3(0, -40, 0), "guante_d": Vector3(0, 40, 0), "programa": Vector3(50, 0, 0)}], [1.4, {"p:guante_i": Vector3(-0.3, 0.35, -0.1), "p:guante_d": Vector3(0.3, 0.35, -0.1)}],
				[1.8, {"p:guante_i": Vector3(0.28, 0.3, -0.3), "p:guante_d": Vector3(-0.28, 0.3, -0.3), "guante_i": Vector3(0, -40, 0), "guante_d": Vector3(0, 40, 0)}], [2.4, {"p:guante_i": Vector3(-0.7, 0.2, 0), "p:guante_d": Vector3(0.7, 0.2, 0), "guante_i": Vector3(0, 60, 40), "guante_d": Vector3(0, -60, -40)}], [3.0, {}]]]
		&"boletero_cobre": # pica con la derecha, sella con la izquierda / le da a la manivela del vuelto y escupe monedas
			hit = "caja"
			o["attack_a"] = [1.6, [[0.0, {}], [0.55, {"caja": Vector3(4, -26, 0), "brazo_d": Vector3(60, 0, 20), "pinza_0": Vector3(-26, 0, 0), "pinza_1": Vector3(26, 0, 0)}], [1.0, {"caja": Vector3(-12, 24, 0), "brazo_d": Vector3(70, 0, -10), "antebrazo_d": Vector3(-46, 0, 0), "pinza_0": Vector3(12, 0, 0), "pinza_1": Vector3(-12, 0, 0), "brazo_i": Vector3(-20, 0, 0)}], [1.3, {"caja": Vector3(-14, -26, 0), "brazo_i": Vector3(76, 0, 10), "antebrazo_i": Vector3(-40, 0, 0), "talon": Vector3(40, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [2.7, [[0.0, {}], [0.7, {"caja": Vector3(8, 0, 0), "cabeza": Vector3(14, 0, 0), "rollo": Vector3(120, 0, 0), "brazo_i": Vector3(20, 0, -40), "brazo_d": Vector3(20, 0, 40), "bandeja": Vector3(16, 0, 0)}], [1.0, {"caja": Vector3(-18, 0, 0), "cabeza": Vector3(-8, 0, 0), "bandeja": Vector3(-30, 0, 0), "p:moneda_0": Vector3(-0.2, 0.1, -0.5), "p:moneda_2": Vector3(0.2, 0.1, -0.5), "p:moneda_1": Vector3(0, 0.2, -0.3), "p:gorra": Vector3(0, 0.12, 0), "brazo_i": Vector3(60, 0, -50), "brazo_d": Vector3(60, 0, 50)}],
				[1.9, {"caja": Vector3(-10, 0, 0), "brazo_i": Vector3(50, 0, -20), "brazo_d": Vector3(50, 0, 20), "rollo": Vector3(-20, 0, 0), "bandeja": Vector3(-14, 0, 0)}], [2.7, {}]]]
		&"candileja_fugaz": # dos guiños y la concha abierta / se para en puntas y alumbra el camino
			hit = "lata"
			o["attack_a"] = [1.5, [[0.0, {}], [0.45, {"concha": Vector3(20, 0, 0), "e:llama": Vector3(0.4, 0.4, 0.4), "p:lata": Vector3(0, -0.04, 0.05), "muslo_i": Vector3(24, 0, 0), "muslo_d": Vector3(24, 0, 0), "pierna_i": Vector3(-40, 0, 0), "pierna_d": Vector3(-40, 0, 0)}], [0.7, {"e:llama": Vector3(1.6, 1.6, 1.6)}], [0.85, {"e:llama": Vector3(0.3, 0.3, 0.3), "concha": Vector3(10, 0, 0)}], [1.0, {"lata": Vector3(-16, 0, 0), "concha": Vector3(-16, 0, 0), "e:llama": Vector3(2.6, 2.4, 2.6), "e:concha": Vector3(1.2, 1.2, 1)}], [1.5, {}]]]
			o["attack_b"] = [2.4, [[0.0, {}], [0.7, {"p:lata": Vector3(0, -0.05, 0), "muslo_i": Vector3(30, 0, 0), "muslo_d": Vector3(30, 0, 0), "pierna_i": Vector3(-52, 0, 0), "pierna_d": Vector3(-52, 0, 0), "e:llama": Vector3(0.3, 0.2, 0.3), "e:concha": Vector3(0.7, 0.7, 1)}], [1.0, {"p:lata": Vector3(0, 0.3, 0), "lata": Vector3(8, 0, 0), "e:llama": Vector3(2, 3.4, 2), "e:concha": Vector3(1.35, 1.35, 1), "cable": Vector3(-50, 0, 0)}], [1.7, {"p:lata": Vector3(0, 0.12, 0), "lata": Vector3(4, 90, 0), "e:llama": Vector3(1.6, 2.4, 1.6), "e:concha": Vector3(1.2, 1.2, 1)}], [2.4, {}]]]
		&"clave_de_pico": # tres picotazos a destiempo / abre el pentagrama y canta para arriba
			hit = "palo"
			o["attack_a"] = [1.7, [[0.0, {}], [0.6, {"palo": Vector3(16, 0, 0), "cuello": Vector3(30, 0, 0), "cabeza": Vector3(-20, 0, 0), "ala_i": Vector3(0, 0, -30), "ala_d": Vector3(0, 0, 30)}], [1.0, {"palo": Vector3(-46, 0, 0), "cuello": Vector3(-50, 0, 0), "cabeza": Vector3(10, 0, 0), "panza": Vector3(-14, 0, 0), "cola": Vector3(-30, 0, 0)}], [1.25, {"palo": Vector3(-14, 0, 0), "cuello": Vector3(-6, 0, 0)}], [1.45, {"palo": Vector3(-40, 0, 0), "cuello": Vector3(-60, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"palo": Vector3(-20, 0, 0), "cuello": Vector3(-40, 0, 0), "ala_i": Vector3(0, 0, 30), "ala_d": Vector3(0, 0, -30), "p:raiz": Vector3(0, 0.02, 0)}], [1.0, {"palo": Vector3(16, 0, 0), "cuello": Vector3(20, 0, 0), "cabeza": Vector3(46, 0, 0), "quijada": Vector3(-34, 0, 0), "ala_i": Vector3(0, 0, -86), "ala_d": Vector3(0, 0, 86), "vuelta": Vector3(0, 0, 90)}], [1.6, {"palo": Vector3(12, 0, 14), "cuello": Vector3(16, 0, 0), "cabeza": Vector3(40, 0, 0), "quijada": Vector3(-10, 0, 0), "ala_i": Vector3(0, 0, -50), "ala_d": Vector3(0, 0, 50)}], [2.1, {"palo": Vector3(12, 0, -14), "cuello": Vector3(16, 0, 0), "cabeza": Vector3(44, 0, 0), "quijada": Vector3(-34, 0, 0), "ala_i": Vector3(0, 0, -86), "ala_d": Vector3(0, 0, 86)}], [2.8, {}]]]
		&"contrapeso_seda": # se balancea entera de lado a lado / la pesa tira, sube, y cae a plomo
			hit = "bolsa"
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, {"bolsa": Vector3(0, 30, -20), "p:bolsa": Vector3(0, 0.12, 0), "busto": Vector3(0, 20, -10), "brazo_i": Vector3(30, 0, -50), "p:cabo_1": Vector3(0, -0.1, 0)}], [1.0, {"bolsa": Vector3(-10, -40, 24), "p:bolsa": Vector3(0, 0.16, -0.1), "busto": Vector3(-8, -30, 14), "brazo_i": Vector3(70, 0, 0), "brazo_d": Vector3(40, 0, 60), "cabeza": Vector3(0, 0, 24), "cabo_1": Vector3(0, 0, -40)}], [1.35, {"bolsa": Vector3(-8, 40, -22), "p:bolsa": Vector3(0, 0.13, -0.1), "busto": Vector3(-6, 30, -12), "brazo_i": Vector3(40, 0, -60), "brazo_d": Vector3(70, 0, 0), "cabeza": Vector3(0, 0, -20), "cabo_1": Vector3(0, 0, 40)}], [1.8, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, {"p:bolsa": Vector3(0, 0.75, 0), "cabeza": Vector3(-10, 0, 0), "roldana": Vector3(0, 0, 140), "p:cabo_1": Vector3(0, -0.4, 0), "brazo_i": Vector3(0, 0, -40), "brazo_d": Vector3(0, 0, 40)}], [1.0, {"p:bolsa": Vector3(0, 0, 0), "e:bolsa": Vector3(1.12, 0.86, 1.12), "cabeza": Vector3(-24, 0, 10), "roldana": Vector3(0, 0, 0), "p:cabo_1": Vector3(0, 0.3, 0), "brazo_i": Vector3(20, 0, -80), "brazo_d": Vector3(20, 0, 80)}], [1.7, {"p:bolsa": Vector3(0, 0.5, 0), "roldana": Vector3(0, 0, 120), "p:cabo_1": Vector3(0, -0.3, 0)}], [2.0, {"p:bolsa": Vector3(0, 0, 0), "e:bolsa": Vector3(1.1, 0.88, 1.1)}], [2.8, {}]]]
		&"dama_abanico": # toca con el abanico cerrado y cachetea con el abierto / se abre entera y se cierra varilla por varilla
			var cerrado := {}
			var abierta := {"torso": Vector3(8, 0, 0), "brazo_i": Vector3(30, 0, -70), "brazo_d": Vector3(30, 0, 70), "cabeza": Vector3(-10, 0, 0)}
			var doblada := {"torso": Vector3(-14, 0, 0), "brazo_i": Vector3(50, 0, -10), "brazo_d": Vector3(50, 0, 10), "cabeza": Vector3(10, 0, 0)}
			for k in 9:
				abierta["varilla_%d" % k] = Vector3(16, 0, 7.0 * (k - 4))
				doblada["varilla_%d" % k] = Vector3(4, 0, -12.0 * (k - 4))
			for k in 5:
				cerrado["pliegue_%d" % k] = Vector3(0, 0, -19.0 * (2 - k))
			for k in 5:
				abierta["gola_%d" % k] = Vector3(-14, 0, 8.0 * (2 - k))
			var toque := {"torso": Vector3(-10, -20, 0), "brazo_d": Vector3(56, 0, -20), "antebrazo_d": Vector3(-30, 0, 0), "clavo": Vector3(20, 0, 0)}
			toque.merge(cerrado)
			hit = "torso"
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, cerrado], [1.0, toque], [1.2, {"torso": Vector3(-4, 40, 0), "brazo_d": Vector3(40, 0, 70), "clavo": Vector3(0, 0, 0)}], [1.45, {"torso": Vector3(-10, -36, 0), "brazo_d": Vector3(60, 0, -60), "antebrazo_d": Vector3(-20, 0, 0), "cintura": Vector3(0, -20, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.7, doblada], [1.0, abierta], [1.5, abierta], [2.1, doblada], [2.8, {}]]]
		&"escotilla_mimo": # la tapa salta y cae / imita una pared, se hunde y cierra
			hit = "pecho"
			o["attack_a"] = [1.7, [[0.0, {}], [0.6, {"tapa": Vector3(-40, 0, 0), "p:pecho": Vector3(0, -0.12, 0.05), "brazo_i": Vector3(24, 0, 0), "brazo_d": Vector3(24, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [1.0, {"tapa": Vector3(80, 0, 0), "p:marco": Vector3(0, 0.12, -0.2), "p:pecho": Vector3(0, 0.1, 0), "brazo_i": Vector3(50, 0, 0), "brazo_d": Vector3(50, 0, 0)}], [1.4, {"tapa": Vector3(-38, 0, 0), "p:marco": Vector3(0, 0, -0.35), "p:pecho": Vector3(0, -0.14, 0), "brazo_i": Vector3(26, 0, 0), "brazo_d": Vector3(26, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.6, {"brazo_i": Vector3(60, 0, -10), "brazo_d": Vector3(60, 0, 10), "mano_i": Vector3(90, 0, 0), "mano_d": Vector3(90, 0, 0), "p:pecho": Vector3(0, 0.12, 0), "tapa": Vector3(20, 0, 0)}], [1.0, {"brazo_i": Vector3(40, 0, -60), "brazo_d": Vector3(40, 0, 60), "mano_i": Vector3(90, 0, 0), "mano_d": Vector3(90, 0, 0), "p:pecho": Vector3(0, 0.16, 0), "cabeza": Vector3(0, 0, 30), "tapa": Vector3(60, 0, 0)}], [1.5, {"p:pecho": Vector3(0, -0.2, 0.05), "brazo_i": Vector3(38, 0, 0), "brazo_d": Vector3(38, 0, 0), "tapa": Vector3(-42, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [2.0, {"p:pecho": Vector3(0, 0.12, 0), "tapa": Vector3(50, 0, 0), "cabeza": Vector3(0, 0, -30), "brazo_i": Vector3(50, 0, -40), "brazo_d": Vector3(50, 0, 40)}], [2.8, {}]]]
		&"fagot_viudo": # se agacha y sopla por la caña / toma aire y toca con el tubo entero
			hit = "torso"
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, {"torso": Vector3(18, 0, 0), "codo": Vector3(-20, 0, 0), "e:pabellon": Vector3(1.25, 1.05, 1.25), "brazo_i": Vector3(30, 0, 0), "brazo_d": Vector3(30, 0, 0)}], [1.0, {"bota": Vector3(-10, 0, 0), "torso": Vector3(-34, 0, 0), "codo": Vector3(16, 0, 0), "e:lengua": Vector3(1.5, 1.5, 1.4), "velo": Vector3(-26, 0, 0), "muslo_i": Vector3(26, 0, 0), "pierna_i": Vector3(-16, 0, 0)}], [1.35, {"torso": Vector3(-28, 0, 0), "codo": Vector3(10, 0, 0), "e:lengua": Vector3(1.3, 1.3, 1.6)}], [1.8, {}]]]
			var digita := {"torso": Vector3(-8, 14, 0), "brazo_i": Vector3(56, 0, 26), "brazo_d": Vector3(40, 0, -26), "antebrazo_i": Vector3(20, 0, 0), "antebrazo_d": Vector3(20, 0, 0), "velo": Vector3(-20, 0, 0), "e:pabellon": Vector3(1.3, 1.1, 1.3)}
			var contesta: Dictionary = digita.duplicate()
			contesta["torso"] = Vector3(-8, -14, 0)
			contesta["e:pabellon"] = Vector3(1, 1, 1)
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"torso": Vector3(20, 0, 0), "e:torso": Vector3(1.15, 0.96, 1.15), "codo": Vector3(-14, 0, 0), "brazo_i": Vector3(40, 0, 26), "brazo_d": Vector3(30, 0, -26)}], [1.0, digita], [1.4, contesta], [1.8, digita], [2.3, {"torso": Vector3(-30, 0, 0), "velo": Vector3(-40, 0, 0), "e:pabellon": Vector3(1.4, 1.1, 1.4)}], [3.0, {}]]]
		&"farandula_doble": # el cuadrado del vals / se quedan quietos, copian la pose y la devuelven dada vuelta
			hit = "pollera"
			o["attack_a"] = [1.9, [[0.0, {}], [0.6, {"pollera": Vector3(0, -40, 0), "brazo_i0": Vector3(0, 0, 30), "brazo_d0": Vector3(0, 0, -30), "pata_i0": Vector3(20, 0, 0)}], [1.0, {"pollera": Vector3(0, 60, 0), "p:pollera": Vector3(0, 0.05, -0.2), "pata_i0": Vector3(46, 0, 0), "tobillo_i0": Vector3(-20, 0, 0), "brazo_i0": Vector3(30, 0, -20), "brazo_d1": Vector3(30, 0, 20)}], [1.2, {"pollera": Vector3(0, 160, 0), "p:pollera": Vector3(0.1, 0.05, -0.1), "pata_d0": Vector3(40, 0, 0)}], [1.4, {"pollera": Vector3(0, 260, 0), "p:pollera": Vector3(0, 0.05, 0), "pata_i1": Vector3(-40, 0, 0)}], [1.9, {"pollera": Vector3(0, 360, 0)}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.6, {"torso_0": Vector3(-12, 0, 0), "torso_1": Vector3(-12, 0, 0), "cabeza_0": Vector3(0, 30, 0), "cabeza_1": Vector3(0, -30, 0)}], [1.0, {"brazo_i0": Vector3(0, 0, -50), "brazo_d0": Vector3(50, 0, 0), "brazo_i1": Vector3(50, 0, 0), "brazo_d1": Vector3(0, 0, 50), "cabeza_0": Vector3(0, 0, 26), "cabeza_1": Vector3(0, 0, -26), "torso_0": Vector3(-14, 0, 0), "torso_1": Vector3(10, 0, 0)}],
				[1.8, {"brazo_i0": Vector3(0, 0, -50), "brazo_d0": Vector3(50, 0, 0), "brazo_i1": Vector3(50, 0, 0), "brazo_d1": Vector3(0, 0, 50), "cabeza_0": Vector3(0, 0, 26)}], [2.3, {"pollera": Vector3(0, 140, 0), "brazo_i1": Vector3(0, 0, -60), "brazo_d1": Vector3(60, 0, 0), "cabeza_1": Vector3(0, 0, 30), "e:cabeza_1": Vector3(1.2, 1.2, 1.2)}], [3.0, {"pollera": Vector3(0, 0, 0)}]]]
		&"libreto_suelto": # subraya con el canto y llama con la pluma / pasa las páginas y arranca una
			hit = "lomo"
			o["attack_a"] = [1.7, [[0.0, {}], [0.55, {"lomo": Vector3(20, 0, 60), "tapa_i": Vector3(0, -40, 0), "tapa_d": Vector3(0, 40, 0), "p:raiz": Vector3(0, 0.1, 0.1)}], [1.0, {"lomo": Vector3(-30, 0, 90), "tapa_i": Vector3(0, 20, 0), "tapa_d": Vector3(0, -20, 0), "p:raiz": Vector3(0, -0.55, -0.4), "senalador": Vector3(40, 0, 0)}], [1.35, {"lomo": Vector3(-50, 0, 0), "p:raiz": Vector3(0, -0.2, -0.4), "pluma": Vector3(-120, 0, 0), "tapa_i": Vector3(0, -30, 0), "tapa_d": Vector3(0, 30, 0)}], [1.7, {}]]]
			o["attack_b"] = [2.8, [[0.0, {}], [0.4, {"hoja_d2": Vector3(0, -60, 0), "tapa_i": Vector3(0, -10, 0), "tapa_d": Vector3(0, 10, 0)}], [0.7, {"hoja_d2": Vector3(0, -120, 0), "hoja_d1": Vector3(0, -60, 0), "p:raiz": Vector3(0, 0.12, 0)}], [1.0, {"hoja_d2": Vector3(0, -140, 0), "hoja_d1": Vector3(0, -120, 0), "hoja_d0": Vector3(0, -60, 0), "lomo": Vector3(-20, 0, 0), "tapa_i": Vector3(0, 40, 0), "tapa_d": Vector3(0, -40, 0), "pluma": Vector3(-60, 0, 0), "e:puente": Vector3(1.3, 1.3, 1)}], [1.9, {"lomo": Vector3(-10, 0, 0), "p:raiz": Vector3(0, 0.16, 0), "e:puente": Vector3(1.3, 1.3, 1)}], [2.3, {"lomo": Vector3(-26, 0, 0), "tapa_i": Vector3(0, -60, 0), "tapa_d": Vector3(0, 60, 0)}], [2.8, {}]]]
		&"mascara_humo": # aspira hondo y suelta el hollín / se da vuelta y al volver tiene otra cara
			hit = "cara"
			o["attack_a"] = [1.8, [[0.0, {}], [0.65, {"cara": Vector3(24, 0, 0), "p:cara": Vector3(0, 0.06, 0.12), "e:boca": Vector3(0.6, 0.6, 1), "e:pecho": Vector3(1.5, 1.15, 1.5), "manga_i": Vector3(-30, 0, -30), "manga_d": Vector3(-30, 0, 30)}], [1.0, {"cara": Vector3(-24, 0, 0), "p:cara": Vector3(0, -0.02, -0.25), "e:boca": Vector3(1.9, 2.4, 1.4), "e:pecho": Vector3(0.75, 0.95, 0.75), "manga_i": Vector3(50, 0, 0), "manga_d": Vector3(50, 0, 0)}], [1.4, {"cara": Vector3(-16, 0, 0), "p:cara": Vector3(0, 0, -0.2), "e:boca": Vector3(1.6, 2, 1.3), "e:pecho": Vector3(0.7, 0.95, 0.7)}], [1.8, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.45, {"cara": Vector3(0, 90, 0), "manga_i": Vector3(40, 0, 0), "manga_d": Vector3(40, 0, 0)}], [0.7, {"cara": Vector3(0, 180, 0), "e:cara": Vector3(1.1, 1.1, 1.1)}], [1.0, {"cara": Vector3(0, 320, 0), "e:cara": Vector3(1.3, 1.3, 1.3), "manga_i": Vector3(30, 0, -80), "manga_d": Vector3(30, 0, 80), "p:raiz": Vector3(0, 0.2, 0), "e:corazon": Vector3(2.2, 2.2, 2.2)}], [2.0, {"cara": Vector3(0, 360, 14), "e:cara": Vector3(1.2, 1.2, 1.2), "manga_i": Vector3(30, 0, -60), "manga_d": Vector3(30, 0, 60), "p:raiz": Vector3(0, 0.12, 0)}], [3.0, {"cara": Vector3(0, 360, 0)}]]]
		&"monoculo_iris": # baja la lente como un martillo / abre las hojas y las va cerrando hasta quemar
			hit = "cuello"
			var fina := {"cuerpo": Vector3(-16, 0, 0), "e:pupila": Vector3(0.4, 0.4, 1), "e:iris": Vector3(0.6, 0.6, 1.4)}
			var ancha := {"cuerpo": Vector3(6, 0, 0), "e:pupila": Vector3(1.8, 1.8, 1), "e:iris": Vector3(1.35, 1.35, 1)}
			for k in 6:
				fina["p:hoja_%d" % k] = Vector3(-sin(TAU * k / 6.0) * -0.05, cos(TAU * k / 6.0) * -0.05, 0)
				ancha["hoja_%d" % k] = Vector3(0, 0, 38)
			o["attack_a"] = [1.7, [[0.0, {}], [0.6, {"nudo": Vector3(8, 0, 0), "cuello": Vector3(16, 0, 0), "cuerpo": Vector3(30, 0, 0), "p:cuerpo": Vector3(0, 0.2, 0)}], [1.0, {"cuello": Vector3(-64, 0, 0), "cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.36, 0), "e:iris": Vector3(1.5, 1.5, 1), "borla": Vector3(60, 0, 0)}], [1.35, {"cuello": Vector3(-60, 0, 0), "cuerpo": Vector3(-24, 0, 0), "p:cuerpo": Vector3(0, 0.32, 0), "e:iris": Vector3(1.6, 1.6, 2)}], [1.7, {}]]]
			o["attack_b"] = [3.4, [[0.0, {}], [0.7, ancha], [1.0, {"cuerpo": Vector3(-10, 0, 0), "e:iris": Vector3(1.2, 1.2, 1.2), "rueda": Vector3(0, 120, 0), "parpado": Vector3(20, 0, 0)}], [2.4, fina], [2.8, {"cuerpo": Vector3(10, 0, 0), "e:iris": Vector3(1.6, 1.6, 2)}], [3.4, {}]]]
		&"nudo_italiano": # revolea la cola por encima y tira el lazo / aplaude con las orejas
			hit = "bola"
			o["attack_a"] = [1.6, [[0.0, {}], [0.6, {"bola": Vector3(-8, 0, 0), "cola_0": Vector3(-60, 0, 0), "cola_1": Vector3(-40, 0, 0), "cola_2": Vector3(-20, 0, 0), "lazo": Vector3(0, 90, 0)}], [1.0, {"bola": Vector3(-14, 0, 0), "p:bola": Vector3(0, 0.08, -0.2), "cola_0": Vector3(-120, 0, 0), "cola_1": Vector3(-46, 0, 0), "cola_2": Vector3(30, 0, 0), "e:lazo": Vector3(2, 1.4, 2), "oreja_i": Vector3(-20, 0, 0), "oreja_d": Vector3(-20, 0, 0)}], [1.25, {"cola_0": Vector3(-100, 0, 0), "cola_1": Vector3(-30, 0, 0), "e:lazo": Vector3(0.8, 1, 0.8), "p:bola": Vector3(0, 0, 0.1)}], [1.6, {}]]]
			var abre := {"p:bola": Vector3(0, 0.1, 0), "oreja_i": Vector3(0, 0, 40), "oreja_d": Vector3(0, 0, -40), "e:bola": Vector3(1.15, 1.15, 1.15)}
			var junta := {"p:bola": Vector3(0, 0.04, 0), "oreja_i": Vector3(0, 0, -46), "oreja_d": Vector3(0, 0, 46), "e:bola": Vector3(0.88, 0.92, 0.88)}
			o["attack_b"] = [3.4, [[0.0, {}], [0.75, abre], [1.0, junta], [1.15, abre], [1.3, junta], [2.0, abre], [2.2, junta], [2.9, abre], [3.05, junta], [3.4, {}]]]
		&"percha_curva": # estira el gancho por encima del hombro y rastrilla / abre el sobretodo y se pone a girar
			hit = "palo"
			o["attack_a"] = [1.6, [[0.0, {}], [0.6, {"palo": Vector3(8, -20, 0), "manga_d": Vector3(100, 0, 10), "puno_d": Vector3(30, 0, 0)}], [1.0, {"palo": Vector3(-26, 10, 0), "manga_d": Vector3(86, 0, -10), "puno_d": Vector3(-40, 0, 0), "abrigo": Vector3(20, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [1.3, {"palo": Vector3(-4, 16, 0), "manga_d": Vector3(20, 0, 0), "puno_d": Vector3(60, 0, 0)}], [1.6, {}]]]
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, {"palo": Vector3(6, -40, 0), "manga_i": Vector3(40, 0, 40), "manga_d": Vector3(40, 0, -40), "p:galera": Vector3(0, -0.02, 0)}], [1.0, {"palo": Vector3(0, 50, 0), "manga_i": Vector3(0, 0, -80), "manga_d": Vector3(0, 0, 80), "solapa_i": Vector3(0, 60, 0), "solapa_d": Vector3(0, -60, 0), "e:abrigo": Vector3(1.4, 0.95, 1.4)}], [1.5, {"palo": Vector3(0, 180, 0), "manga_i": Vector3(0, 0, -84), "manga_d": Vector3(0, 0, 84), "e:abrigo": Vector3(1.4, 0.92, 1.4)}], [2.0, {"palo": Vector3(0, 310, 0), "manga_i": Vector3(0, 0, -84), "manga_d": Vector3(0, 0, 84), "e:abrigo": Vector3(1.4, 0.92, 1.4)}], [2.5, {"palo": Vector3(0, 400, 0), "manga_i": Vector3(0, 0, -40), "manga_d": Vector3(0, 0, 40)}], [3.0, {"palo": Vector3(0, 360, 0)}]]]
		&"platea_dentada": # las tres bocas se abren y muerden a la vez / la fila entera se para, espera y se cierra
			hit = "tirante"
			var boca := func(x: float, y: float) -> Dictionary: return {"asiento_0": Vector3(x, 0, 0), "asiento_1": Vector3(x, 0, 0), "asiento_2": Vector3(x, 0, 0), "respaldo_0": Vector3(y, 0, 0), "respaldo_1": Vector3(y, 0, 0), "respaldo_2": Vector3(y, 0, 0)}
			var muerde: Dictionary = boca.call(34.0, -40.0)
			muerde["p:tirante"] = Vector3(0, 0.08, -0.45)
			muerde["pata_i0"] = Vector3(30, 0, 0)
			muerde["pata_d0"] = Vector3(30, 0, 0)
			o["attack_a"] = [1.6, [[0.0, {}], [0.65, boca.call(-26.0, 22.0)], [1.0, muerde], [1.2, boca.call(-10.0, 6.0)], [1.6, {}]]]
			var parada: Dictionary = boca.call(60.0, 0.0)
			parada["p:tirante"] = Vector3(0, 0.16, 0)
			parada["e:ojo_i"] = Vector3(1.8, 1.8, 1.8)
			parada["e:ojo_d"] = Vector3(1.8, 1.8, 1.8)
			o["attack_b"] = [3.0, [[0.0, {}], [0.7, boca.call(-20.0, 16.0)], [1.0, parada], [1.9, parada], [2.3, muerde], [3.0, {}]]]
		&"primera_sombra": # la reverencia manda la sombra adelante / levanta los brazos, saluda a cada lado y hace mutis
			o["attack_a"] = [1.9, [[0.0, {}], [0.65, {"talle": Vector3(8, 0, 0), "brazo_i": Vector3(10, 0, -70), "brazo_d": Vector3(10, 0, 70), "cabeza": Vector3(10, 0, 0)}], [1.0, {"talle": Vector3(-34, 0, 0), "torso": Vector3(-30, 0, 0), "cabeza": Vector3(-20, 0, 0), "brazo_i": Vector3(-20, 0, -80), "brazo_d": Vector3(90, 0, -20), "cola_0": Vector3(0, 0, 0), "e:charco": Vector3(1.6, 1, 1.6), "hilo_1": Vector3(40, 0, 0), "hilo_2": Vector3(40, 0, 0), "hilo_3": Vector3(40, 0, 0)}], [1.35, {"talle": Vector3(-30, 0, 0), "torso": Vector3(-26, 0, 0), "brazo_i": Vector3(-20, 0, -80), "brazo_d": Vector3(86, 0, -20), "e:charco": Vector3(1.7, 1, 1.7)}], [1.9, {}]]]
			o["attack_b"] = [3.8, [[0.0, {}], [0.7, {"brazo_i": Vector3(40, 0, 20), "brazo_d": Vector3(40, 0, -20), "torso": Vector3(-12, 0, 0), "cabeza": Vector3(-24, 0, 0), "e:charco": Vector3(0.7, 1, 0.7)}], [1.0, {"brazo_i": Vector3(0, 0, -112), "brazo_d": Vector3(0, 0, 112), "torso": Vector3(10, 0, 0), "cabeza": Vector3(16, 0, 0), "e:charco": Vector3(2, 1, 2), "p:papel_0": Vector3(-0.1, 0.2, 0), "p:papel_4": Vector3(0.1, 0.2, 0)}], [1.7, {"talle": Vector3(-6, 40, 0), "brazo_i": Vector3(0, 0, -100), "brazo_d": Vector3(60, 0, 20)}], [2.4, {"talle": Vector3(-6, -40, 0), "brazo_i": Vector3(60, 0, -20), "brazo_d": Vector3(0, 0, 100)}], [3.0, {"talle": Vector3(-26, 0, 0), "torso": Vector3(-26, 0, 0), "brazo_i": Vector3(-10, 0, -70), "brazo_d": Vector3(-10, 0, 70), "e:charco": Vector3(2.2, 1, 2.2)}], [3.8, {}]]]
		&"sastre_mimbre": # toma hombros, largo y cintura / clava la tijera y traza el molde con la tiza
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, {"torso": Vector3(4, -24, 0), "brazo_i": Vector3(20, 0, -60), "brazo_d": Vector3(20, 0, 60), "filo_0": Vector3(0, 0, -16), "filo_1": Vector3(0, 0, 16)}], [1.0, {"torso": Vector3(-14, 0, 0), "brazo_i": Vector3(70, 0, 20), "brazo_d": Vector3(70, 0, -20), "antebrazo_i": Vector3(-40, 0, 0), "antebrazo_d": Vector3(-40, 0, 0), "centimetro_i": Vector3(60, 0, 0), "centimetro_d": Vector3(60, 0, 0)}], [1.3, {"torso": Vector3(-24, 0, 0), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(84, 0, 0), "antebrazo_d": Vector3(-40, 0, 0), "filo_0": Vector3(0, 0, 12), "filo_1": Vector3(0, 0, -12)}], [1.8, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.7, {"torso": Vector3(10, 0, 0), "brazo_d": Vector3(120, 0, 0), "antebrazo_d": Vector3(20, 0, 0), "cabeza": Vector3(-10, 0, 0)}], [1.0, {"torso": Vector3(-34, 0, 0), "brazo_d": Vector3(36, 0, 0), "antebrazo_d": Vector3(-30, 0, 0), "muslo_i": Vector3(30, 0, 0), "pierna_i": Vector3(-26, 0, 0), "filo_0": Vector3(0, 0, -20), "filo_1": Vector3(0, 0, 20)}], [1.5, {"torso": Vector3(-20, 34, 0), "brazo_i": Vector3(60, 0, -50), "antebrazo_i": Vector3(-20, 0, 0)}], [2.0, {"torso": Vector3(-20, -34, 0), "brazo_i": Vector3(70, 0, 30), "antebrazo_i": Vector3(-20, 0, 0), "filo_0": Vector3(0, 0, 12), "filo_1": Vector3(0, 0, -12)}], [2.9, {}]]]
		&"telonero_roto": # cuerazo por encima del hombro / tira del cabo con todo el cuerpo y baja el telón
			o["attack_a"] = [1.8, [[0.0, {}], [0.6, {"torso": Vector3(10, -26, 0), "brazo_d": Vector3(-60, 0, 30), "cuerda_0": Vector3(-60, 0, 0), "cuerda_1": Vector3(-20, 0, 0)}], [1.0, {"torso": Vector3(-16, 30, 0), "brazo_d": Vector3(80, 0, -10), "antebrazo_d": Vector3(-30, 0, 0), "cuerda_0": Vector3(30, 0, 0), "cuerda_1": Vector3(56, 0, 0), "muslo_i": Vector3(24, 0, 0), "pierna_i": Vector3(-18, 0, 0)}], [1.4, {"torso": Vector3(-10, 40, 0), "brazo_d": Vector3(50, 0, -40), "cuerda_0": Vector3(0, 0, -40), "cuerda_1": Vector3(40, 0, 0)}], [1.8, {}]]]
			o["attack_b"] = [2.9, [[0.0, {}], [0.7, {"torso": Vector3(12, 0, 0), "brazo_i": Vector3(140, 0, 0), "brazo_d": Vector3(140, 0, 0), "antebrazo_i": Vector3(-20, 0, 0), "antebrazo_d": Vector3(-20, 0, 0), "cabeza": Vector3(16, 0, 0), "p:barral": Vector3(0, 0.12, 0)}], [1.0, {"cadera": Vector3(-6, 0, 0), "p:cadera": Vector3(0, -0.02, 0), "torso": Vector3(-30, 0, 0), "brazo_i": Vector3(30, 0, 0), "brazo_d": Vector3(30, 0, 0), "muslo_i": Vector3(28, 0, 0), "muslo_d": Vector3(-8, 0, 0), "pierna_i": Vector3(-22, 0, 0), "pierna_d": Vector3(-12, 0, 0), "pano_0": Vector3(-20, 0, -14), "pano_4": Vector3(-20, 0, 14), "p:barral": Vector3(0, 0.2, 0)}], [1.9, {"torso": Vector3(-18, 0, 0), "brazo_i": Vector3(40, 0, 0), "brazo_d": Vector3(40, 0, 0), "pano_0": Vector3(-10, 0, -8), "pano_4": Vector3(-10, 0, 8)}], [2.9, {}]]]
		&"timbal_parche": # redobla con las dos baquetas y remata en silencio / se para en dos patas y se deja caer cinco veces
			hit = "caldera"
			o["attack_a"] = [1.9, [[0.0, {}], [0.5, {"baqueta_i": Vector3(40, 0, 0), "baqueta_d": Vector3(0, 0, 0)}], [0.7, {"baqueta_i": Vector3(-40, 0, 0), "baqueta_d": Vector3(40, 0, 0)}], [0.85, {"baqueta_i": Vector3(40, 0, 0), "baqueta_d": Vector3(-40, 0, 0)}], [1.0, {"baqueta_i": Vector3(-46, 0, 0), "baqueta_d": Vector3(30, 0, 0), "caldera": Vector3(-6, 0, 0), "testuz": Vector3(-12, 0, 0)}], [1.15, {"baqueta_i": Vector3(30, 0, 0), "baqueta_d": Vector3(-46, 0, 0)}], [1.5, {"baqueta_i": Vector3(50, 0, 0), "baqueta_d": Vector3(50, 0, 0), "caldera": Vector3(10, 0, 0), "pata_i0": Vector3(20, 0, 0), "pata_d0": Vector3(20, 0, 0)}], [1.9, {}]]]
			var alza := {"caldera": Vector3(26, 0, 0), "p:caldera": Vector3(0, 0.2, 0.05), "pata_i0": Vector3(40, 0, 0), "pata_d0": Vector3(40, 0, 0), "canilla_i0": Vector3(-50, 0, 0), "canilla_d0": Vector3(-50, 0, 0), "pata_i1": Vector3(-26, 0, 0), "pata_d1": Vector3(-26, 0, 0), "baqueta_i": Vector3(40, 0, 0), "baqueta_d": Vector3(40, 0, 0)}
			var cae_ := {"caldera": Vector3(-8, 0, 0), "p:caldera": Vector3(0, 0.03, 0), "e:parche": Vector3(1.05, 2.5, 1.05), "baqueta_i": Vector3(-46, 0, 0), "baqueta_d": Vector3(-46, 0, 0), "testuz": Vector3(-14, 0, 0)}
			o["attack_b"] = [4.2, [[0.0, {}], [0.7, alza], [1.0, cae_], [1.25, {"caldera": Vector3(8, 0, 0)}], [1.5, cae_], [1.75, {"caldera": Vector3(8, 0, 0)}], [2.0, cae_], [2.6, alza], [2.85, cae_], [3.2, cae_], [4.2, {}]]]
		&"tramoya_violin": # pellizca el aire con la garra / apoya el arco y toca las cuatro, y una más
			hit = "caja"
			o["attack_a"] = [1.6, [[0.0, {}], [0.6, {"caja": Vector3(6, 20, 0), "brazo_i": Vector3(60, 0, -30), "antebrazo_i": Vector3(30, 0, 0)}], [1.0, {"caja": Vector3(-12, -16, 0), "brazo_i": Vector3(56, 0, 10), "antebrazo_i": Vector3(-40, 0, 0), "soga": Vector3(60, 0, 0), "clavijero": Vector3(-14, 0, 0)}], [1.15, {"caja": Vector3(-8, -6, 0), "brazo_i": Vector3(40, 0, -20)}], [1.3, {"caja": Vector3(-12, 10, 0), "brazo_i": Vector3(60, 0, -10), "antebrazo_i": Vector3(-40, 0, 0), "soga": Vector3(60, 0, 0)}], [1.6, {}]]]
			var talon := {"caja": Vector3(-4, 0, 8), "brazo_d": Vector3(60, 0, -30), "antebrazo_d": Vector3(40, 0, -40), "arco": Vector3(0, 0, -60), "clavija_0": Vector3(80, 0, 0), "clavija_2": Vector3(80, 0, 0)}
			var punta := {"caja": Vector3(-4, 0, -8), "brazo_d": Vector3(40, 0, 20), "antebrazo_d": Vector3(50, 0, -30), "arco": Vector3(0, 0, -70), "clavija_1": Vector3(-80, 0, 0), "clavija_3": Vector3(-80, 0, 0)}
			o["attack_b"] = [3.2, [[0.0, {}], [0.7, {"caja": Vector3(6, 0, 0), "brazo_d": Vector3(100, 0, 20), "arco": Vector3(0, 0, -30), "brazo_i": Vector3(110, 0, 0)}], [1.0, talon], [1.35, punta], [1.7, talon], [2.05, punta], [2.5, {"caja": Vector3(-16, 0, 0), "brazo_d": Vector3(110, 0, 0), "arco": Vector3(30, 0, 0), "clavijero": Vector3(-20, 0, 0)}], [3.2, {}]]]
	var cae := Vector3(0, -1.2, 0) if id in POR_AIRE else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in RASTREROS else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)
